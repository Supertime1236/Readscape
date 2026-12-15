import '../models/enums.dart';
import '../models/records.dart';
import '../models/story.dart';

class ReadingStats {
  const ReadingStats({
    required this.chaptersThisWeek,
    required this.averagePerDay,
    required this.streak,
    required this.unfinished,
    required this.dropped,
    required this.completed,
    required this.favoriteTags,
  });

  final int chaptersThisWeek;
  final double averagePerDay;
  final int streak;
  final int unfinished;
  final int dropped;
  final int completed;
  final List<String> favoriteTags;
}

class StatsCalculator {
  const StatsCalculator();

  ReadingStats compute({
    required List<Story> stories,
    required List<DailyReadingRecord> records,
    required DateTime today,
  }) {
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final week = records.where((r) => !r.date.isBefore(DateTime(weekStart.year, weekStart.month, weekStart.day)));
    final chaptersWeek = week.fold<int>(0, (a, b) => a + b.chaptersRead);
    final last7 = records.take(7).toList();
    final avg = last7.isEmpty
        ? 0.0
        : last7.fold<int>(0, (a, b) => a + b.chaptersRead) / last7.length;

    var streak = 0;
    var cursor = DateTime(today.year, today.month, today.day);
    final byDate = {for (final r in records) DateTime(r.date.year, r.date.month, r.date.day): r};
    while (true) {
      final rec = byDate[cursor];
      if (rec == null || rec.chaptersRead <= 0) break;
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    final tags = <String, int>{};
    for (final s in stories) {
      for (final t in s.tags) {
        tags[t] = (tags[t] ?? 0) + 1;
      }
    }
    final fav = tags.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return ReadingStats(
      chaptersThisWeek: chaptersWeek,
      averagePerDay: avg,
      streak: streak,
      unfinished: stories.where((s) => s.status == StoryStatus.reading).length,
      dropped: stories.where((s) => s.status == StoryStatus.dropped).length,
      completed: stories.where((s) => s.status == StoryStatus.completed).length,
      favoriteTags: fav.take(5).map((e) => e.key).toList(),
    );
  }
}
