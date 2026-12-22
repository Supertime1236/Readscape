import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';
import '../incoming/incoming_url.dart';
import '../reading/online_search_screen.dart';

class AddStorySheet extends ConsumerStatefulWidget {
  const AddStorySheet({super.key, this.prefillUrl, this.prefillTitle});

  final String? prefillUrl;
  final String? prefillTitle;

  @override
  ConsumerState<AddStorySheet> createState() => _AddStorySheetState();
}

class _AddStorySheetState extends ConsumerState<AddStorySheet> {
  final _title = TextEditingController();
  final _url = TextEditingController();
  final _author = TextEditingController();
  final _chapter = TextEditingController();
  final _total = TextEditingController();
  StoryStatus _status = StoryStatus.planToRead;
  String? _hint;
  // Set by _parseUrl() when the URL/title matches something already in the
  // library, so _save() updates that story's chapter instead of creating a
  // duplicate entry every time a chapter link gets shared back to the app.
  Story? _matchedStory;

  @override
  void initState() {
    super.initState();
    _url.text = widget.prefillUrl ?? '';
    _title.text = widget.prefillTitle ?? '';
    if (_url.text.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _parseUrl());
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _url.dispose();
    _author.dispose();
    _chapter.dispose();
    _total.dispose();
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
        } else if ((result.metadata.title ?? '').isNotEmpty && _title.text.isEmpty) {
          _title.text = result.metadata.title!;
        }
        if (result.detection.chapter != null) {
          _chapter.text = '${result.detection.chapter}';
        }
        _status = StoryStatus.reading;
        final chapterInfo = result.needsChapterConfirmation
            ? 'Bạn đang đọc chapter nào? (độ tin cậy ${(result.detection.confidence * 100).round()}%)'
            : 'Nhận diện chapter ${result.detection.chapter} từ ${result.detection.source}.';
        _hint = existing != null
            ? 'Đã có "${existing.title}" trong thư viện — lưu sẽ CẬP NHẬT bộ này, không tạo mới.\n$chapterInfo'
            : chapterInfo;
      });
    } catch (e) {
      setState(() => _hint = 'Không parse được URL. Vẫn có thể lưu thủ công.');
    }
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final rawUrl = _url.text.trim();

    if (_matchedStory != null && rawUrl.isNotEmpty) {
      // Rebuild the import result bound to the matched story so
      // applyUrlImport() updates it in place instead of creating a
      // duplicate entry.
      final importer = ref.read(urlImportServiceProvider);
      final result = importer.import(rawUrl: rawUrl, pageTitle: title, matched: _matchedStory);
      await ref.read(libraryControllerProvider.notifier).applyUrlImport(
            result: result,
            title: title,
            chapter: int.tryParse(_chapter.text),
            status: _status,
          );
    } else {
      await ref.read(libraryControllerProvider.notifier).createManual(
            title: title,
            author: _author.text,
            currentChapter: int.tryParse(_chapter.text),
            totalChapters: int.tryParse(_total.text),
            status: _status,
            sourceUrl: rawUrl.isEmpty ? null : rawUrl,
          );
    }
    if (mounted) Navigator.pop(context);
  }

  /// Lưu truyện (chưa cần link) rồi mở màn tìm bản đọc online cho đúng bộ này.
  Future<void> _saveAndSearch() async {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _hint = 'Nhập tên truyện trước khi tìm trên web.');
      return;
    }
    final story = _matchedStory ??
        await ref.read(libraryControllerProvider.notifier).createManual(
              title: title,
              author: _author.text,
              currentChapter: int.tryParse(_chapter.text),
              totalChapters: int.tryParse(_total.text),
              status: _status,
            );
    if (!mounted) return;
    final rootNav = Navigator.of(context, rootNavigator: true);
    Navigator.pop(context);
    await rootNav.push(MaterialPageRoute<void>(builder: (_) => OnlineSearchScreen(story: story)));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Thêm truyện', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: _url,
              decoration: const InputDecoration(
                labelText: 'Dán URL (tùy chọn)',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _parseUrl(),
            ),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _parseUrl, child: const Text('Nhận diện từ URL')),
            if (_hint != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_hint!)),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Tên truyện', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _author,
              decoration: const InputDecoration(labelText: 'Tác giả', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chapter,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Chapter hiện tại', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _total,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Tổng chapter', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<StoryStatus>(
              initialValue: _status,
              items: StoryStatus.values
                  .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                  .toList(),
              onChanged: (v) => setState(() => _status = v ?? _status),
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Trạng thái'),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Lưu')),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _saveAndSearch,
              icon: const Icon(Icons.travel_explore),
              label: const Text('Lưu và tìm bản đọc trên web'),
          ),
          ],
        ),
      ),
    );
  }
}

Future<void> openAddStoryFromIncoming(BuildContext context, IncomingUrl incoming) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => AddStorySheet(prefillUrl: incoming.url, prefillTitle: incoming.title),
  );
}