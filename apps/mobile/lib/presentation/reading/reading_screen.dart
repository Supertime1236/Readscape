// lib/presentation/reading/reading_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/notion_sync_controller.dart';
import '../../application/reading_timer_controller.dart';
import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';
import '../../domain/services/daily_limit_service.dart';
import '../library/story_detail_screen.dart';
import '../widgets/ai_assistant_panel.dart';
import '../widgets/story_avatar.dart';
import 'open_reading_tab.dart';

class ReadingScreen extends ConsumerStatefulWidget {
  const ReadingScreen({super.key});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  String? _banner;

  Future<void> _pickStory(List<Story> stories) async {
    final picked = await showModalBottomSheet<Story>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (sheetContext, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Đổi bộ đang đọc', style: Theme.of(sheetContext).textTheme.titleMedium),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                children: stories.map((s) {
                  final chapter = s.lastReadChapter ?? s.currentChapter;
                  return ListTile(
                    title: Text(s.title),
                    subtitle: Text(
                      '${s.status.label}${chapter != null ? ' · Chapter $chapter' : ''}',
                    ),
                    onTap: () => Navigator.pop(sheetContext, s),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null) {
      ref.read(activeStoryIdProvider.notifier).state = picked.id;
      await ref.read(libraryControllerProvider.notifier).save(
        picked.copyWith(status: StoryStatus.reading),
      );
    }
  }

  Future<void> _markRead(Story story, int chapter) async {
    final result = await ref.read(readingServiceProvider).confirmChapterRead(
          story: story,
          chapter: chapter,
          source: 'manual',
        );
    if (!mounted) return;
    setState(
      () => _banner = result.message ?? (result.ok ? 'Đã đánh dấu chapter $chapter.' : result.message),
    );
    if (!result.ok && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result.message ?? 'Không thể đánh dấu.')));
      return;
    }
    final updated = result.story ?? story;
    await _maybePushNotion(updated);
  }

  Future<void> _maybePushNotion(Story story) async {
    final settings = await ref.read(settingsRepositoryProvider).get();
    if (!settings.autoPushNotion || (story.notionPageId ?? '').isEmpty) return;
    final pushed = await ref.read(notionSyncControllerProvider.notifier).pushStory(story);
    if (!mounted) return;
    if (pushed.message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pushed.message!)));
    }
  }

  Future<void> _adjustChapter(Story story, int delta) async {
    final current = story.lastReadChapter ?? story.currentChapter ?? 0;
    final next = current + delta < 0 ? 0 : current + delta;
    await ref.read(libraryControllerProvider.notifier).save(
          story.copyWith(currentChapter: next, lastReadChapter: next),
        );
  }

  Future<void> _goNext(Story story, int chapter, int next, DailyLimitDecision decision) async {
    if (decision.atLimit) return;
    final result = await ref.read(readingServiceProvider).confirmChapterRead(
          story: story,
          chapter: chapter,
          source: 'manual',
        );
    if (!mounted) return;
    setState(
      () => _banner = result.message ?? (result.ok ? 'Đã đánh dấu chapter $chapter.' : result.message),
    );
    if (!result.ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result.message ?? 'Không thể đánh dấu.')));
      return;
    }
    final after = result.decision;
    if (after.atLimit) return;
    final updated = result.story ?? story;
    await ref.read(libraryControllerProvider.notifier).save(
          updated.copyWith(
            currentChapter: next,
            status: StoryStatus.reading,
          ),
        );
    await _maybePushNotion(result.story ?? updated);
  }

  @override
  Widget build(BuildContext context) {
    final stories = ref.watch(storiesProvider).valueOrNull ?? const <Story>[];
    final settings = ref.watch(settingsProvider).valueOrNull;
    final today = ref.watch(todayRecordProvider).valueOrNull;
    final queue = ref.watch(queueProvider).valueOrNull ?? const [];
    final story = ref.watch(currentStoryProvider);
    final timer = ref.watch(readingTimerProvider);
    final decision = const DailyLimitService().evaluate(
      chaptersRead: today?.chaptersRead ?? 0,
      chapterLimit: settings?.dailyChapterLimit ?? 6,
      minutesRead: today?.minutesRead ?? 0,
      minutesLimit: settings?.dailyMinutesLimit ?? 60,
      now: DateTime.now(),
    );
    final chapter = story?.lastReadChapter ?? story?.currentChapter;
    final next = (chapter ?? 0) + 1;
    final mm = (timer.seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (timer.seconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đọc truyện'),
        actions: [
          IconButton(
            tooltip: 'Đặt lại đồng hồ về 00:00',
            onPressed: timer.seconds == 0
                ? null
                : () => ref.read(readingTimerProvider.notifier).reset(),
            icon: const Icon(Icons.restart_alt),
          ),
          IconButton(
            tooltip: 'Đổi bộ đang đọc',
            onPressed: stories.isEmpty ? null : () => _pickStory(stories),
            icon: const Icon(Icons.swap_horiz),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_banner != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _banner!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          if (story == null)
            const Text('Chưa chọn truyện. Mở Thư viện để bắt đầu.')
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    StoryAvatar(story: story, size: 64),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            story.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Chapter ${chapter ?? 0} • ${story.status.label}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Đồng hồ: $mm:$ss • ${decision.chapterSummary}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            decision.timeSummary,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: decision.atTimeLimit
                  ? null
                  : () async {
                      if (timer.running) {
                        ref.read(readingTimerProvider.notifier).pause();
                        return;
                      }
                      final started = await ref.read(readingTimerProvider.notifier).start();
                      if (!started && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(decision.stopReason)),
                        );
                      }
                    },
              icon: Icon(timer.running ? Icons.pause_circle : Icons.play_circle_fill),
              label: Text(
                decision.atTimeLimit
                    ? 'Hết thời gian hôm nay'
                    : timer.running
                        ? 'Dừng đồng hồ'
                        : (timer.seconds == 0 ? 'Bắt đầu đồng hồ' : 'Tiếp tục đồng hồ'),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () => openReadingTab(context, story),
              icon: const Icon(Icons.tab),
              label: const Text('Mở tab đọc trong app'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: chapter == null || chapter <= 0 ? null : () => _adjustChapter(story, -1),
                    icon: const Icon(Icons.remove),
                    label: const Text('-1'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _adjustChapter(story, 1),
                    icon: const Icon(Icons.add),
                    label: const Text('+1'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: chapter == null ? null : () => _markRead(story, chapter),
              child: Text(chapter == null ? 'Chưa có chapter' : 'Đã đọc chap $chapter'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: decision.atLimit || chapter == null
                  ? null
                  : () => _goNext(story, chapter, next, decision),
              child: Text(decision.atLimit ? 'Chap tiếp theo (đã khóa)' : 'Chap tiếp theo: $next'),
            ),
            const SizedBox(height: 12),
            if (decision.remaining == 1 && !decision.atLimit)
              Text('Bạn còn 1 chapter nữa hôm nay.', style: Theme.of(context).textTheme.bodyMedium),
            if (decision.atLimit)
              Text(
                '${decision.stopReason} Mở lại lúc '
                '${TimeOfDay.fromDateTime(decision.resetAt).format(context)}.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            const SizedBox(height: 16),
            Text('Trạng thái bộ truyện', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if ((story.customStatusLabel ?? '').trim().isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Notion: ${story.customStatusLabel!.trim()}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ] else ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: StoryStatus.values.map((status) {
                  final selected = story.status == status;
                  return ChoiceChip(
                    label: Text(status.label),
                    selected: selected,
                    onSelected: (_) {
                      ref.read(activeStoryIdProvider.notifier).state = story.id;
                      ref.read(libraryControllerProvider.notifier).save(
                        story.copyWith(status: status),
                      );
                    },
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 16),
            AiAssistantPanel(story: story),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => StoryDetailScreen(storyId: story.id)),
              ),
              child: const Text('Chi tiết truyện'),
            ),
          ],
          const SizedBox(height: 24),
          Text('Hàng đợi hôm nay', style: Theme.of(context).textTheme.titleLarge),
          Text(
            decision.chapterUnlimited
                ? 'Chapter không giới hạn • ${decision.timeSummary}'
                : 'Còn ${decision.remaining} / ${decision.chapterLimit} chapter • ${decision.timeSummary}',
          ),
          ...queue.map((item) {
            final s = stories.where((e) => e.id == item.storyId).firstOrNull;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s?.title ?? item.storyId),
              subtitle: Text('Chapter ${item.targetChapter ?? '—'}'),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => ref.read(queueRepositoryProvider).remove(item.id),
              ),
            );
          }),
          if (decision.atLimit)
            const Text('Hàng đợi vẫn giữ. Không tự chuyển chapter mới cho đến ngày mai hoặc khi bạn nới hạn mức.'),
        ],
      ),
    );
  }
}