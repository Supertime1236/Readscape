import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';
import '../../domain/services/anilist_service.dart';
import '../incoming/incoming_url.dart';
import '../reading/online_search_screen.dart';
import '../theme.dart';
import '../widgets/soft_glass.dart';

/// Trang thêm truyện trượt từ dưới lên.
Route<void> addStoryRoute({String? url, String? title}) => PageRouteBuilder<void>(
      pageBuilder: (_, _, _) =>
          GlassBackground(child: AddStoryScreen(prefillUrl: url, prefillTitle: title)),
      transitionsBuilder: (_, a, _, child) => SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero)
            .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
        child: child,
      ),
    );

Future<void> openAddStoryFromIncoming(BuildContext context, IncomingUrl incoming) =>
    Navigator.of(context).push(addStoryRoute(url: incoming.url, title: incoming.title));

class AddStoryScreen extends ConsumerStatefulWidget {
  const AddStoryScreen({super.key, this.prefillUrl, this.prefillTitle});

  final String? prefillUrl;
  final String? prefillTitle;

  @override
  ConsumerState<AddStoryScreen> createState() => _AddStoryScreenState();
}

class _AddStoryScreenState extends ConsumerState<AddStoryScreen> {
  final _title = TextEditingController();
  final _url = TextEditingController();
  final _author = TextEditingController();
  final _chapter = TextEditingController();
  final _total = TextEditingController(); // chỉ đọc, lấy từ thư viện hoặc AniList
  StoryStatus _status = StoryStatus.planToRead;
  String? _hint;
  Story? _matchedStory;
  Set<int> _filled = {}; // ô vừa được tự điền
  bool _searching = false;
  bool _dirty = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _url.text = widget.prefillUrl ?? '';
    _title.text = widget.prefillTitle ?? '';
    if (_url.text.isNotEmpty || _title.text.isNotEmpty) _dirty = true;
    if (_url.text.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _parseUrl());
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _url, _author, _chapter, _total]) {
      c.dispose();
    }
    super.dispose();
  }

    Future<Story?> _findExistingStory(String rawUrl, String? detectedTitle) async {
    final repo = ref.read(storyRepositoryProvider);
    final byUrl = await repo.findBySourceUrl(rawUrl);
    if (byUrl != null) return byUrl;

    final titleToMatch = (_title.text.trim().isNotEmpty ? _title.text : detectedTitle)?.trim();
    if (titleToMatch == null || titleToMatch.isEmpty) return null;
    final stories = ref.read(storiesProvider).valueOrNull ?? const <Story>[];
    for (final s in stories) {
      if (s.title.trim().toLowerCase() == titleToMatch.toLowerCase()) return s;
    }
    return null;
  }

  Future<void> _parseUrl() async {
    final raw = _url.text.trim();
    if (raw.isEmpty) return;
    final before = [_title.text, _chapter.text, _total.text, _author.text];
    try {
      final importer = ref.read(urlImportServiceProvider);
      final result = importer.import(rawUrl: raw, pageTitle: _title.text.trim().isEmpty ? null : _title.text);
      final existing = await _findExistingStory(raw, result.metadata.title);
      if (!mounted) return;
      setState(() {
        _matchedStory = existing;
        if (existing != null) {
          // Prefer the library's own title/chapter as the base — the URL
          // detection only fills in the parts it's confident about below.
          _title.text = existing.title;
          _chapter.text = '${existing.lastReadChapter ?? existing.currentChapter ?? ''}';
          _author.text = existing.author ?? _author.text;
          _total.text = '${existing.totalChapters ?? ''}';
        } else if ((result.metadata.title ?? '').isNotEmpty && _title.text.isEmpty) {
          _title.text = result.metadata.title!;
        }
        if (result.detection.chapter != null) {
          _chapter.text = '${result.detection.chapter}';
        }
        _status = StoryStatus.reading;
        final after = [_title.text, _chapter.text, _total.text, _author.text];
        _filled = {
          for (var i = 0; i < after.length; i++)
            if (after[i] != before[i]) i,
        };
        final chapterInfo = result.needsChapterConfirmation
            ? 'Bạn đang đọc chapter nào? (độ tin cậy ${(result.detection.confidence * 100).round()}%)'
            : 'Nhận diện chapter ${result.detection.chapter} từ ${result.detection.source}.';
        _hint = existing != null
            ? 'Đã có "${existing.title}" trong thư viện — lưu sẽ CẬP NHẬT bộ này, không tạo mới.\n$chapterInfo'
            : chapterInfo;
      });
      await _lookupTotal();
    } catch (e) {
      if (mounted) {
        setState(() => _hint = 'Không nhận diện được URL này. Kiểm tra lại link hoặc nhập tay.');
      }
    }
  }

  /// Chỉ nhận số của truyện trùng đúng tên; không đoán.
  Future<void> _lookupTotal() async {
    final title = _title.text.trim();
    if (title.isEmpty || _total.text.isNotEmpty || !mounted) return;
    setState(() => _searching = true);
    int? total;
    try {
      total = await ref.read(aniListServiceProvider).findTotalChapters(title);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _searching = false;
      if (total != null && _title.text.trim() == title) _total.text = '$total';
    });
  }

  Future<Story?> _persist() async {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _hint = 'Nhập tên truyện trước khi lưu.');
      return null;
    }
    final url = _url.text.trim();
    final library = ref.read(libraryControllerProvider.notifier);
    final old = _matchedStory;
    if (old == null) {
      return library.createManual(
        title: title,
        author: _author.text,
        currentChapter: int.tryParse(_chapter.text),
        totalChapters: int.tryParse(_total.text),
        status: _status,
        sourceUrl: url.isEmpty ? null : url,
      );
    }
    // Truyện đã có: cập nhật đúng bản ghi đó, kể cả khi ô URL bị xoá.
    final chapter = int.tryParse(_chapter.text);
    final updated = old.copyWith(
      title: title,
      author: _author.text.trim().isEmpty ? old.author : _author.text.trim(),
      currentChapter: chapter ?? old.currentChapter,
      lastReadChapter: chapter ?? old.lastReadChapter,
      totalChapters: int.tryParse(_total.text) ?? old.totalChapters,
      status: _status,
      sourceUrl: url.isEmpty ? old.sourceUrl : url,
      sourceWebsite: url.isEmpty ? old.sourceWebsite : Uri.tryParse(url)?.host,
    );
    await library.save(updated);
    return updated;
  }

  Future<void> _save({bool search = false}) async {
    if (_saving) return;
    setState(() => _saving = true);
    final story = await _persist();
    if (!mounted) return;
    setState(() => _saving = false);
    if (story == null) return;
    setState(() => _dirty = false);
    final navigator = Navigator.of(context);
    ref.read(shellTabIndexProvider.notifier).state = 1;
    navigator.popUntil((r) => r.isFirst);
    if (search) {
      navigator.push(MaterialPageRoute<void>(builder: (_) => OnlineSearchScreen(story: story)));
    }
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rời trang?'),
        content: const Text('Thông tin chưa lưu sẽ mất.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Sửa tiếp')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Rời trang')),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  Widget _card(String title, List<Widget> children) => Card(
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              for (final c in children) ...[const SizedBox(height: 12), c],
            ],
          ),
        ),
      );

  Widget _field(TextEditingController c, String label,
      {int? index, bool number = false, bool locked = false, String? hint}) {
    final filled = index != null && _filled.contains(index);
    return TextField(
      controller: c,
      readOnly: locked,
      keyboardType: number ? TextInputType.number : null,
      onChanged: (_) => setState(() {
        _dirty = true;
        _filled.remove(index);
      }),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        floatingLabelBehavior: hint == null ? null : FloatingLabelBehavior.always,
        filled: filled || locked,
        fillColor: filled ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.16) : null,
        suffixIcon: locked ? const Icon(Icons.lock_outline, size: 18) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Thêm truyện')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _card('Nguồn truyện', [
              _field(_url, 'Dán URL (tùy chọn)'),
              OutlinedButton(onPressed: _parseUrl, child: const Text('Nhận diện từ URL')),
              if (_matchedStory != null)
                const Chip(avatar: Icon(Icons.info_outline), label: Text('Truyện đã tồn tại')),
              if (_hint != null) Text(_hint!),
            ]),
            _card('Thông tin cơ bản', [
              _field(_title, 'Tên truyện', index: 0),
              _field(_author, 'Tác giả', index: 3),
            ]),
            _card('Tiến độ đọc', [
              _field(_chapter, 'Chap hiện tại', index: 1, number: true),
              _field(_total, 'Tổng số chap',
                  index: 2,
                  locked: true,
                  hint: _searching ? 'Đang tìm...' : 'Chưa xác định'),
              TextButton.icon(
                onPressed: _searching ? null : _lookupTotal,
                icon: const Icon(Icons.search),
                label: const Text('Tìm tổng số chap'),
              ),
              Wrap(spacing: 8, children: [
                for (final s in StoryStatus.values)
                  ChoiceChip(
                    label: Text(s.label),
                    selected: _status == s,
                    onSelected: (_) => setState(() {
                      _status = s;
                      _dirty = true;
                    }),
                  ),
              ]),
            ]),
          ],
        ),
        // Luôn nhìn thấy, và đẩy lên trên bàn phím.
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8 + MediaQuery.viewInsetsOf(context).bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Brand.violet, Color(0xFF2F7BEA)]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: _saving ? null : _save,
                    child: const Text('Lưu'),
                  ),
                ),
                TextButton.icon(
                  onPressed: _saving ? null : () => _save(search: true),
                  icon: Icon(Icons.travel_explore, color: scheme.primary),
                  label: const Text('Lưu và tìm trên web'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
