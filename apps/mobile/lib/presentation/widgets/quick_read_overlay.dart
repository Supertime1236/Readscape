import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';

class QuickReadOverlay extends ConsumerStatefulWidget {
  const QuickReadOverlay({super.key});

  @override
  ConsumerState<QuickReadOverlay> createState() => _QuickReadOverlayState();
}

class _QuickReadOverlayState extends ConsumerState<QuickReadOverlay> {
  bool _expanded = false;

  static Story? _pickCurrent(List<Story> stories, String? activeId) {
    if (activeId != null) {
      final picked = stories.where((s) => s.id == activeId).firstOrNull;
      if (picked != null) return picked;
    }
    final reading = stories
        .where((s) => s.status == StoryStatus.reading)
        .toList()
      ..sort((a, b) => (b.lastReadAt ?? b.updatedAt).compareTo(a.lastReadAt ?? a.updatedAt));
    if (reading.isNotEmpty) return reading.first;
    if (stories.isNotEmpty) return stories.first;
    return null;
  }

  Future<void> _adjustChapter(Story story, int delta) async {
    final current = story.lastReadChapter ?? story.currentChapter ?? 0;
    final next = current + delta < 0 ? 0 : current + delta;
    await ref.read(libraryControllerProvider.notifier).save(
      story.copyWith(
        currentChapter: next,
        lastReadChapter: next,
        status: StoryStatus.reading,
      ),
    );
    if (mounted) {
      setState(() => _expanded = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stories = ref.watch(storiesProvider).valueOrNull ?? const <Story>[];
    final activeId = ref.watch(activeStoryIdProvider);
    final story = _pickCurrent(stories, activeId);

    if (story == null) {
      return const SizedBox.shrink();
    }

    final chapter = story.lastReadChapter ?? story.currentChapter ?? 0;
    final title = story.title;
    final badge = story.customStatusLabel?.trim().isNotEmpty == true
        ? story.customStatusLabel!.trim()
        : story.status.label;

    return Positioned(
      top: MediaQuery.of(context).padding.top + 8,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => setState(() => _expanded = !_expanded),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeInOut,
            padding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: _expanded ? 12 : 10,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.75),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Text(
                        title.isNotEmpty ? title[0].toUpperCase() : 'T',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Chap $chapter · $badge',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      size: 20,
                    ),
                  ],
                ),
                if (_expanded) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonal(
                          onPressed: () => _adjustChapter(story, -1),
                          child: const Text('-1 Chap'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _adjustChapter(story, 1),
                          child: const Text('+1 Chap'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
