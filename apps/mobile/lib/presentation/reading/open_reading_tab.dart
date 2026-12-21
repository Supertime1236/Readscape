import 'package:flutter/material.dart';

import '../../domain/models/story.dart';
import 'in_app_browser_screen.dart';
import 'online_search_screen.dart';

Future<void> openReadingTab(BuildContext context, Story story) async {
  if ((story.sourceUrl ?? '').trim().isEmpty) {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Chưa có link'),
        content: const Text(
          'Bộ này chưa có Source URL. Tìm bản đọc online, thêm URL, hoặc Share từ Chrome rồi mở tab đọc trong app.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đóng')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => OnlineSearchScreen(story: story)),
              );
            },
            child: const Text('Tìm online'),
          ),
        ],
      ),
    );
    return;
  }
  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => InAppBrowserScreen(initialStory: story)),
  );
}