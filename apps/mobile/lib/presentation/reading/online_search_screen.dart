import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/online_sources_provider.dart';
import '../../core/di/providers.dart';
import '../../domain/models/story.dart';
import 'in_app_browser_screen.dart';

/// Tìm bộ truyện trên các trang đọc online. Chọn một trang để mở, khi thoát ra
/// app tự lưu link trang đang xem làm link đọc cho lần sau.
class OnlineSearchScreen extends ConsumerStatefulWidget {
  const OnlineSearchScreen({super.key, required this.story});

  final Story story;

  @override
  ConsumerState<OnlineSearchScreen> createState() => _OnlineSearchScreenState();
}

class _OnlineSearchScreenState extends ConsumerState<OnlineSearchScreen> {
  late final TextEditingController _text = TextEditingController(text: widget.story.title);
  late String _query = widget.story.title;
  SearchKind _kind = SearchKind.manhwa;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String _lastStart = '';

  /// Mở bằng trình duyệt đọc chính của app, nên dùng nguyên các tính năng sẵn có:
  /// chống chuyển web, tắt quảng cáo, nhớ vị trí... Khi thoát, link đang xem được lưu.
  Future<void> _open(OnlineSource s) async {
    _lastStart = s.url;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InAppBrowserScreen(
          initialStory: widget.story,
          startUrl: s.url,
          searchMode: true,
          onExitUrl: _saveExitUrl,
        ),
      ),
    );
  }

  /// Trang kết quả tìm kiếm không phải link đọc, bỏ qua.
  bool _worthSaving(String url) {
    final u = Uri.tryParse(url);
    if (u == null || !(u.scheme == 'http' || u.scheme == 'https')) return false;
    if (url == _lastStart) return false;
    if (u.host.contains('google.') && u.path == '/search') return false;
    return true;
  }

  Future<void> _saveExitUrl(String url) async {
    if (!_worthSaving(url) || !mounted) return;
    final stories = ref.read(storiesProvider).valueOrNull ?? const <Story>[];
    final latest = stories.firstWhere((s) => s.id == widget.story.id, orElse: () => widget.story);
    final old = (latest.sourceUrl ?? '').trim();
    if (old == url) return;

    if (old.isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Thay link đọc?'),
          content: Text('Bộ này đang có link:\n$old\n\nLưu trang vừa xem làm link đọc mới?\n$url'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Giữ link cũ')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Lưu link mới')),
          ],
        ),
      );
      if (replace != true) return;
    }
    final host = Uri.tryParse(url)?.host.replaceFirst(RegExp(r'^www\.'), '');
    await ref.read(storyRepositoryProvider).upsert(
          latest.copyWith(sourceUrl: url, sourceWebsite: host, updatedAt: DateTime.now()),
        );
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text('Đã lưu link ($host) cho lần đọc sau.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final official = ref.watch(anilistSourcesProvider((query: _query, kind: _kind)));
    final templates = _query.trim().isEmpty ? const <OnlineSource>[] : searchTemplates(_kind, _query);

    return Scaffold(
      appBar: AppBar(title: const Text('Tìm bản đọc online')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          TextField(
            controller: _text,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              labelText: 'Tên truyện',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(99))),
            ),
            onSubmitted: (v) => setState(() => _query = v.trim()),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final k in SearchKind.values)
                ChoiceChip(
                  label: Text(k.label),
                  selected: _kind == k,
                  onSelected: (_) => setState(() => _kind = k),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Có bộ này trên', style: Theme.of(context).textTheme.titleMedium),
          official.when(
            loading: () => const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator()),
            error: (_, _) => const SizedBox.shrink(),
            data: (list) => list.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Chưa tìm thấy trang chính thức nào cho bộ này. Thử các trang bên dưới.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                : Column(
                    children: [
                      for (final s in list)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.verified_outlined),
                          title: Text(s.name),
                          subtitle: Text(s.host),
                          trailing: const Icon(Icons.open_in_new),
                          onTap: () => _open(s),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 12),
          Text('Tìm trên các trang', style: Theme.of(context).textTheme.titleMedium),
          for (final s in templates)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.travel_explore),
              title: Text(s.name),
              subtitle: Text(s.host),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => _open(s),
            ),
        ],
      ),
    );
  }
}