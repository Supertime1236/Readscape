import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/di/providers.dart';
import '../../domain/models/story.dart';
import '../../domain/services/notion_push_service.dart';
import '../reading/online_search_screen.dart';

/// Menu quản lý link đọc của một bộ: tìm online, sửa link, xoá link.
/// Đặt vào `actions` của AppBar màn chi tiết truyện.
class StoryLinkMenu extends ConsumerWidget {
  const StoryLinkMenu({super.key, required this.story});

  final Story story;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = (story.sourceUrl ?? '').trim();
    final has = url.isNotEmpty;
    final host = Uri.tryParse(url)?.host.replaceFirst(RegExp(r'^www\.'), '') ?? '';

    return PopupMenuButton<String>(
      tooltip: 'Link đọc',
      icon: Icon(has ? Icons.link : Icons.link_off),
      onSelected: (v) {
        switch (v) {
          case 'search':
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => OnlineSearchScreen(story: story)),
            );
          case 'edit':
            _edit(context, ref, url);
          case 'clear':
            _clear(context, ref, url);
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'search', child: Text('Tìm bản đọc online')),
        PopupMenuItem(value: 'edit', child: Text(has ? 'Sửa link' : 'Thêm link')),
        if (has) PopupMenuItem(value: 'clear', child: Text('Xoá link ($host)')),
      ],
    );
  }

  Future<void> _save(WidgetRef ref, String url) async {
    final host = url.isEmpty ? null : Uri.tryParse(url)?.host.replaceFirst(RegExp(r'^www\.'), '');
    final stories = ref.read(storiesProvider).valueOrNull ?? const <Story>[];
    final latest = stories.firstWhere((s) => s.id == story.id, orElse: () => story);
    // Link rỗng nghĩa là "không có link": mọi nơi trong app đều coi chuỗi rỗng như null.
    await ref.read(storyRepositoryProvider).upsert(
          latest.copyWith(sourceUrl: url, sourceWebsite: host ?? '', updatedAt: DateTime.now()),
        );
    // Quên luôn điểm đọc dở đã nhớ, nếu không tab đọc sẽ mở lại link cũ.
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('bl_resume_${story.id}');
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, String current) async {
    final c = TextEditingController(text: current);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Link đọc'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(hintText: 'https://...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Huỷ')),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Lưu')),
        ],
      ),
    );
    c.dispose();
    if (result == null) return;
    final ok = result.isEmpty || (Uri.tryParse(result)?.hasScheme ?? false);
    if (!ok) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Link không hợp lệ, cần bắt đầu bằng http:// hoặc https://.')),
        );
      }
      return;
    }
    await _save(ref, result);
  }

  Future<void> _clear(BuildContext context, WidgetRef ref, String old) async {
    final messenger = ScaffoldMessenger.of(context);
    await _save(ref, '');
    // Xoá cả cột URL trên Notion để lần đồng bộ sau không kéo link cũ về lại.
    final config = await ref.read(notionConfigStoreProvider).load();
    await NotionPushService(ref.read(notionServiceProvider)).clearUrl(config: config, story: story);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text('Đã xoá link đọc của bộ này.'),
          action: SnackBarAction(label: 'Hoàn tác', onPressed: () => _save(ref, old)),
        ),
      );
  }
}