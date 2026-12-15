import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';
import '../../domain/services/daily_limit_service.dart';
import '../library/story_detail_screen.dart';
import '../reading/open_reading_tab.dart';
import '../widgets/ai_assistant_panel.dart';
import '../widgets/story_avatar.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting(DateTime now) {
    final h = now.hour;
    if (h < 12) return 'Chào buổi sáng';
    if (h < 18) return 'Chào buổi chiều';
    return 'Chào buổi tối';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(storiesProvider).valueOrNull ?? const <Story>[];
    final settings = ref.watch(settingsProvider).valueOrNull;
    final today = ref.watch(todayRecordProvider).valueOrNull;
    final continueStory = ref.watch(currentStoryProvider);
    final decision = const DailyLimitService().evaluate(
      chaptersRead: today?.chaptersRead ?? 0,
      chapterLimit: settings?.dailyChapterLimit ?? 6,
      minutesRead: today?.minutesRead ?? 0,
      minutesLimit: settings?.dailyMinutesLimit ?? 60,
      now: DateTime.now(),
    );

    final recent = [...stories]
      ..sort((a, b) => (b.lastReadAt ?? b.updatedAt).compareTo(a.lastReadAt ?? a.updatedAt));
    final stale = stories.where((s) {
      if (s.status != StoryStatus.reading) return false;
      final at = s.lastReadAt ?? s.updatedAt;
      return DateTime.now().difference(at).inDays >= 14;
    }).toList();

    final chapter = continueStory?.lastReadChapter ?? continueStory?.currentChapter;
    final scheme = Theme.of(context).colorScheme;

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(title: Text(_greeting(DateTime.now()))),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.list(
            children: [
              Card(
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        decision.chapterSummary,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: decision.chapterUnlimited
                            ? 0
                            : (decision.chaptersRead / decision.chapterLimit).clamp(0, 1),
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(99),
                        color: scheme.primary,
                        backgroundColor: scheme.onPrimaryContainer.withValues(alpha: 0.2),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        decision.timeSummary,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: decision.timeUnlimited
                            ? 0
                            : (decision.minutesRead / decision.minutesLimit).clamp(0, 1),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(99),
                        color: scheme.tertiary,
                        backgroundColor: scheme.onPrimaryContainer.withValues(alpha: 0.2),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        decision.atLimit
                            ? '${decision.stopReason} Mở lại lúc ${DateFormat.Hm().format(decision.resetAt)}.'
                            : decision.remaining == 1 && !decision.chapterUnlimited
                                ? 'Bạn còn 1 chapter hôm nay.'
                                : !decision.timeUnlimited && decision.remainingMinutes <= 10
                                    ? 'Còn ${decision.remainingMinutes} phút đọc hôm nay.'
                                    : decision.chapterUnlimited
                                        ? 'Còn ${decision.remainingMinutes} phút hôm nay.'
                                        : 'Còn ${decision.remaining} chapter hôm nay.',
                        style: TextStyle(color: scheme.onPrimaryContainer),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text('Tiếp tục đọc', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (continueStory == null)
                const Text('Chưa có truyện đang đọc. Thêm từ Thư viện.')
              else
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    leading: StoryAvatar(story: continueStory, size: 56),
                    title: Text(continueStory.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      'Chapter ${chapter ?? '—'}${chapter != null ? ' → tiếp theo ${chapter + 1}' : ''}',
                    ),
                    trailing: FilledButton(
                      onPressed: () {
                        ref.read(activeStoryIdProvider.notifier).state = continueStory.id;
                        openReadingTab(context, continueStory);
                      },
                      child: const Text('Mở tab'),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              AiAssistantPanel(story: continueStory, compact: true),
              const SizedBox(height: 16),
              Text('Đọc gần đây', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              ...recent.take(5).map(
                    (s) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: StoryAvatar(story: s, size: 40),
                      title: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        s.lastReadAt == null
                            ? s.status.label
                            : 'Chap ${s.lastReadChapter ?? '—'} · ${DateFormat.MMMd().format(s.lastReadAt!)}',
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => StoryDetailScreen(storyId: s.id)),
                      ),
                    ),
                  ),
              if (stale.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Lâu chưa đọc', style: Theme.of(context).textTheme.titleLarge),
                ...stale.take(5).map(
                      (s) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.title),
                        subtitle: Text(
                          'Lần cuối: ${DateFormat.yMMMd().format(s.lastReadAt ?? s.updatedAt)}',
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => StoryDetailScreen(storyId: s.id)),
                        ),
                      ),
                    ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
