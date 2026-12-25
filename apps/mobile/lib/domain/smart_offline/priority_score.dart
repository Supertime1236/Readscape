import 'dart:math' as math;

/// Hoạt động đọc của một bộ truyện trong 30 ngày gần nhất.
class ReadingActivity {
  const ReadingActivity({
    this.lastValidReadAt,
    this.validSessions30d = 0,
    this.chaptersRead30d = 0,
    this.openedSessions30d = 0,
  });

  /// Lần đọc hợp lệ gần nhất (không tính lần mở rồi thoát ngay).
  final DateTime? lastValidReadAt;
  final int validSessions30d;
  final int chaptersRead30d;

  /// Số lần mở truyện, kể cả lần không đọc gì. Dùng để tính mức "đọc tiếp sau khi mở".
  final int openedSessions30d;
}

class PriorityBreakdown {
  const PriorityBreakdown({
    required this.recency,
    required this.frequency,
    required this.chapters,
    required this.engagement,
    required this.score,
  });

  final double recency;
  final double frequency;
  final double chapters;
  final double engagement;
  final double score;
}

/// P = 0.4R + 0.3F + 0.2C + 0.1E, thang 0 đến 100. Mọi thành phần đều trong suốt và tính lại được.
class PriorityScorer {
  const PriorityScorer();

  static const halfLifeDays = 7.0;

  /// 15 phiên đọc hợp lệ trong 30 ngày (khoảng một ngày cách một ngày) là tối đa.
  static const frequencySaturation = 15;

  /// 30 chapter trong 30 ngày (một chapter mỗi ngày) là tối đa.
  static const chapterSaturation = 30;

  /// R = 100 * 2^(-d/7), d là số ngày kể từ lần đọc hợp lệ gần nhất.
  double recency(DateTime? lastValidReadAt, DateTime now) {
    if (lastValidReadAt == null) return 0;
    final days = math.max(0, now.difference(lastValidReadAt).inMinutes) / 1440.0;
    return 100 * math.pow(2, -days / halfLifeDays).toDouble();
  }

  PriorityBreakdown score(ReadingActivity a, DateTime now) {
    final double r = recency(a.lastValidReadAt, now);
    final double f = math.min(100.0, a.validSessions30d * 100 / frequencySaturation);
    final double c = math.min(100.0, a.chaptersRead30d * 100 / chapterSaturation);
    final double e = a.openedSessions30d <= 0
        ? 0.0
        : 100.0 * math.min(1.0, a.validSessions30d / a.openedSessions30d);
    final p = (0.4 * r + 0.3 * f + 0.2 * c + 0.1 * e).clamp(0.0, 100.0).toDouble();
    return PriorityBreakdown(recency: r, frequency: f, chapters: c, engagement: e, score: p);
  }
}
