import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../core/time/clock.dart';
import '../../domain/ai/ai_service.dart';
import '../../domain/models/records.dart';
import '../../domain/models/story.dart';
import '../../domain/services/stats_calculator.dart';
import '../theme.dart';
import '../widgets/soft_glass.dart';
import 'taste_card.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  String? _aiReport;
  bool _busy = false;

  Future<void> _report(ReadingStats stats) async {
    setState(() => _busy = true);
    try {
      final settings = await ref.read(settingsRepositoryProvider).get();
      if (!settings.allowAiMetadata) {
        setState(() {
          _busy = false;
          _aiReport = 'Bật AI metadata trong Cài đặt để tạo báo cáo.';
        });
        return;
      }
      final preferred = settings.allowCloudAi ? settings.aiProviderId : 'local';
      final answer = await ref.read(aiServiceProvider).run(preferred, (p) {
        return p.answerQuestion(
          AIContext(
            story: 'thống kê đọc',
            currentChapter: 0,
            spoilerBoundary: 0,
            readChapters: const [],
            userQuestion:
                'Viết 3-4 câu tiếng Việt, nhẹ nhàng, không gây áp lực, từ số liệu: '
                'tuần này ${stats.chaptersThisWeek} chap, trung bình ${stats.averagePerDay.toStringAsFixed(1)} chap/ngày, '
                'chuỗi ${stats.streak} ngày, đang dở ${stats.unfinished}, hoàn thành ${stats.completed}, bỏ ${stats.dropped}. '
                'Không bịa thể loại hay nội dung truyện.',
          ),
        );
      });
      if (mounted) {
        setState(() {
          _busy = false;
          _aiReport = answer.text;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _aiReport = 'Không tạo được báo cáo: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final stories = ref.watch(storiesProvider).valueOrNull ?? const <Story>[];
    final today = ref.watch(todayRecordProvider).valueOrNull;
    final settings = ref.watch(settingsProvider).valueOrNull;

    return FutureBuilder<List<DailyReadingRecord>>(
      future: ref.watch(dailyRepositoryProvider).recent(30),
      builder: (context, snap) {
        final records = snap.data ?? (today == null ? const <DailyReadingRecord>[] : <DailyReadingRecord>[today]);
        final stats = const StatsCalculator().compute(
          stories: stories,
          records: records,
          today: DateTime.now().startOfLocalDay,
        );
        return Scaffold(
          appBar: AppBar(title: const Text('Thống kê'), actions: [
            TextButton(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const TasteCardScreen())),
              child: const Text('Thẻ gu đọc'),
            ),
          ]),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 140),
            children: [
              _StreakCard(
                streak: stats.streak,
                week: stats.chaptersThisWeek,
                average: stats.averagePerDay,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _StatTile(value: '${stats.unfinished}', label: 'Đang đọc dở')),
                  const SizedBox(width: 10),
                  Expanded(child: _StatTile(value: '${stats.dropped}', label: 'Đã bỏ')),
                  const SizedBox(width: 10),
                  Expanded(child: _StatTile(value: '${stats.completed}', label: 'Hoàn thành')),
                ],
              ),
              if (stats.favoriteTags.isNotEmpty) ...[
                const SizedBox(height: 12),
                _Panel(
                  title: 'Tags hay đọc',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final t in stats.favoriteTags) Chip(label: Text(t))],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _Panel(
                title: 'Hôm nay',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      settings?.dailyChapterLimit == 0
                          ? '${today?.chaptersRead ?? 0} chapters (không giới hạn)'
                          : '${today?.chaptersRead ?? 0} / ${settings?.dailyChapterLimit ?? 6} chapters',
                    ),
                    const SizedBox(height: 4),
                    Text(
                      settings?.dailyMinutesLimit == 0
                          ? '${today?.minutesRead ?? 0} phút (không giới hạn)'
                          : '${today?.minutesRead ?? 0} / ${settings?.dailyMinutesLimit ?? 60} phút',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _GradientButton(
                busy: _busy,
                label: _busy ? 'Đang viết…' : 'AI tóm tắt thống kê',
                onTap: _busy ? null : () => _report(stats),
              ),
              if (_aiReport != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: SoftCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SelectableText(_aiReport!),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streak, required this.week, required this.average});

  final int streak;
  final int week;
  final double average;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Brand.magenta, Brand.violet],
        ),
        boxShadow: [BoxShadow(color: Brand.magenta.withValues(alpha: 0.35), blurRadius: 28, offset: const Offset(0, 10))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Chuỗi ngày đọc', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                Text(
                  '$streak',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 84,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -2,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$week chap tuần này', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                '${average.toStringAsFixed(1)} chap/ngày',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: glassDecoration(context, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: glassDecoration(context, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({required this.label, required this.busy, required this.onTap});

  final String label;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.7 : 1,
      child: Material(
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Brand.magenta, Brand.violet]),
          ),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 52,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  else
                    const Icon(Icons.auto_awesome, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}