import 'package:flutter/material.dart';

import '../../domain/models/story.dart';
import 'status_badge.dart';
import 'story_avatar.dart';
import 'soft_glass.dart';

class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    required this.story,
    required this.onTap,
    this.onOpenTab,
  });

  final Story story;
  final VoidCallback onTap;
  final VoidCallback? onOpenTab;

  @override
  Widget build(BuildContext context) {
    final chapter = story.lastReadChapter ?? story.currentChapter;
    final chapterText = [
      if (chapter != null) 'Chap $chapter',
      if (story.totalChapters != null) '/ ${story.totalChapters}',
    ].join(' ');

    return SoftCard(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: StoryAvatar(story: story),
        title: Text(
          story.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusBadge(status: story.status),
              if ((story.customStatusLabel ?? '').isNotEmpty)
                LabelBadge(label: story.customStatusLabel!),
              if (chapterText.isNotEmpty)
                Text(chapterText, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onOpenTab != null)
              IconButton(
                tooltip: 'Mở tab đọc',
                icon: const Icon(Icons.tab),
                onPressed: onOpenTab,
              ),
            if (story.favorite) const Icon(Icons.favorite, size: 18, color: Color(0xFFFF4D8D)),
          ],
        ),
      ),
    );
  }
}