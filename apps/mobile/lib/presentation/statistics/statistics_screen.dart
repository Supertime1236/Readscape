import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../core/time/clock.dart';
import '../../domain/ai/ai_service.dart';
import '../../domain/models/records.dart';
import '../../domain/models/story.dart';
import '../../domain/services/stats_calculator.dart';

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
          appBar: AppBar(title: const Text('Thống kê')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _tile(context, 'Chapters tuần này', '${stats.chaptersThisWeek}'),
              _tile(context, 'Trung bình / ngày (7 ngày)', stats.averagePerDay.toStringAsFixed(1)),
              _tile(context, 'Chuỗi ngày đọc', '${stats.streak}'),
              _tile(context, 'Đang đọc dở', '${stats.unfinished}'),
              _tile(context, 'Đã bỏ', '${stats.dropped}'),
              _tile(context, 'Hoàn thành', '${stats.completed}'),
              if (stats.favoriteTags.isNotEmpty)
                _tile(context, 'Tags hay đọc', stats.favoriteTags.join(', ')),
              const SizedBox(height: 8),
              Text(
                settings?.dailyChapterLimit == 0
                    ? 'Hôm nay: ${today?.chaptersRead ?? 0} chapters (không giới hạn)'
                    : 'Hôm nay: ${today?.chaptersRead ?? 0} / ${settings?.dailyChapterLimit ?? 6} chapters',
              ),
              Text(
                settings?.dailyMinutesLimit == 0
                    ? 'Thời gian đọc: ${today?.minutesRead ?? 0} phút (không giới hạn)'
                    : 'Thời gian đọc: ${today?.minutesRead ?? 0} / ${settings?.dailyMinutesLimit ?? 60} phút',
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: _busy ? null : () => _report(stats),
                icon: _busy
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.auto_awesome),
                label: Text(_busy ? 'Đang viết…' : 'AI tóm tắt thống kê'),
              ),
              if (_aiReport != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Card(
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

  Widget _tile(BuildContext context, String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label),
            const SizedBox(width: 16),
            // Giá trị dài (vd. danh sách tags) tự xuống dòng thay vì ép nhãn thành cột chữ.
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}