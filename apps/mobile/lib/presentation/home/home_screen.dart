import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../application/cover_providers.dart';
import '../../application/new_series_provider.dart';
import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';
import '../../domain/services/daily_limit_service.dart';
import '../library/story_detail_screen.dart';
import '../reading/open_reading_tab.dart';
import '../theme.dart';
import '../widgets/ai_assistant_panel.dart';
import '../widgets/cover_art.dart';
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
              if (continueStory == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text('Chưa có truyện đang đọc. Thêm từ Thư viện.'),
                )
              else
                _HeroCard(
                  story: continueStory,
                  chapter: chapter,
                  onRead: () {
                    ref.read(activeStoryIdProvider.notifier).state = continueStory.id;
                    openReadingTab(context, continueStory);
                  },
                  onOpen: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => StoryDetailScreen(storyId: continueStory.id)),
                  ),
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoChip(icon: Icons.menu_book_rounded, text: decision.chapterSummary),
                  _InfoChip(icon: Icons.timer_outlined, text: decision.timeSummary),
                ],
              ),
              if (decision.atLimit)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${decision.stopReason} Mở lại lúc ${DateFormat.Hm().format(decision.resetAt)}.',
                    style: TextStyle(color: scheme.secondary),
                  ),
                ),
              const _NewSeriesStrip(),
              const SizedBox(height: 8),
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


class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: scheme.secondary),
            const SizedBox(width: 6),
            Flexible(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}

/// Thẻ lớn "Tiếp tục đọc": ảnh bìa thật nếu có, không thì ảnh bìa tự vẽ có mặt trời trôi nhẹ.
class _HeroCard extends ConsumerWidget {
  const _HeroCard({
    required this.story,
    required this.chapter,
    required this.onRead,
    required this.onOpen,
  });

  final Story story;
  final int? chapter;
  final VoidCallback onRead;

  /// Bấm vào ảnh bìa để mở hồ sơ truyện.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cover = ref.watch(storyCoverProvider(story.coverKey)).valueOrNull;
    final total = story.totalChapters;
    final progress = (chapter != null && total != null && total > 0) ? (chapter! / total).clamp(0.0, 1.0) : null;
    return GestureDetector(
      onTap: onOpen,
      child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 260,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (cover != null)
              CachedNetworkImage(
                imageUrl: cover,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                alignment: Alignment.topCenter,
                errorWidget: (_, _, _) => CoverArt(seed: story.title, animated: true),
              )
            else
              CoverArt(seed: story.title, animated: true),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xE6140A2B)],
                  stops: [0.35, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tiếp tục đọc', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    story.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          height: 1.05,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Chapter ${chapter ?? '—'}${chapter != null ? ' → tiếp theo ${chapter! + 1}' : ''}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(99),
                      color: Brand.sun,
                      backgroundColor: Colors.white24,
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Brand.sun, foregroundColor: Brand.ink),
                    onPressed: onRead,
                    child: const Text('Đọc tiếp'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ));
  }
}

/// Dải "Truyện mới cho bạn" lấy từ AniList. Ẩn đi nếu không tải được.
class _NewSeriesStrip extends ConsumerWidget {
  const _NewSeriesStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(newSeriesProvider).valueOrNull ?? const <NewSeries>[];
    if (list.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text('Truyện mới cho bạn', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        SizedBox(
          height: 232,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => _NewSeriesCard(item: list[i]),
          ),
        ),
      ],
    );
  }
}

class _NewSeriesCard extends StatelessWidget {
  const _NewSeriesCard({required this.item});

  final NewSeries item;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 124,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: item.url == null
            ? null
            : () => launchUrl(Uri.parse(item.url!), mode: LaunchMode.externalApplication),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 160,
              width: 124,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: item.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => CoverArt(seed: item.title),
                      errorWidget: (_, _, _) => CoverArt(seed: item.title),
                    ),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: Brand.sun, borderRadius: BorderRadius.circular(99)),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          child: Text(
                            'Mới',
                            style: TextStyle(color: Brand.ink, fontWeight: FontWeight.w800, fontSize: 11),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, height: 1.2),
            ),
            if (item.genres.isNotEmpty)
              Text(
                item.genres.join(', '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}