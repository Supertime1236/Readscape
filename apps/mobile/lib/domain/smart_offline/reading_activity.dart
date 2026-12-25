import 'dart:math' as math;

import 'priority_score.dart';

class SessionLite {
  const SessionLite({
    required this.storyId,
    required this.startedAt,
    required this.lastSeenAt,
    this.completed = false,
  });

  final String storyId;
  final DateTime startedAt;
  final DateTime lastSeenAt;
  final bool completed;
}

class HistoryLite {
  const HistoryLite({required this.storyId, required this.chapter, required this.readAt});

  final String storyId;
  final int chapter;
  final DateTime readAt;
}

/// Quy tắc phiên đọc hợp lệ. Thời gian mở màn hình KHÔNG tự nó là đọc.
/// Một phiên hợp lệ khi có ít nhất một dấu hiệu đọc thật:
///  - đã đánh dấu hoàn thành chapter trong phiên, hoặc
///  - có chapter được ghi vào lịch sử đọc trong khoảng phiên, hoặc
///  - ở lại tối thiểu [minDwell] (tính tối đa [maxCredit] để phiên treo máy không được thưởng).
class ValidSessionRules {
  const ValidSessionRules({
    this.minDwell = const Duration(minutes: 2),
    this.maxCredit = const Duration(minutes: 30),
    this.historyGrace = const Duration(minutes: 2),
  });

  final Duration minDwell;
  final Duration maxCredit;
  final Duration historyGrace;

  Duration dwell(SessionLite s) {
    final d = s.lastSeenAt.difference(s.startedAt);
    if (d.isNegative) return Duration.zero;
    return d > maxCredit ? maxCredit : d;
  }

  bool isValid(SessionLite s, List<HistoryLite> history) {
    if (s.completed) return true;
    final from = s.startedAt;
    final to = s.lastSeenAt.add(historyGrace);
    final readSomething = history.any(
      (h) => h.storyId == s.storyId && !h.readAt.isBefore(from) && !h.readAt.isAfter(to),
    );
    if (readSomething) return true;
    return dwell(s) >= minDwell;
  }
}

/// Gom phiên đọc và lịch sử của MỘT bộ truyện thành [ReadingActivity].
ReadingActivity buildActivity({
  required String storyId,
  required List<SessionLite> sessions,
  required List<HistoryLite> history,
  required DateTime now,
  ValidSessionRules rules = const ValidSessionRules(),
  int windowDays = 30,
}) {
  final since = now.subtract(Duration(days: windowDays));
  final mySessions = sessions.where((s) => s.storyId == storyId).toList();
  final myHistory = history.where((h) => h.storyId == storyId).toList();

  DateTime? last;
  void bump(DateTime t) {
    if (t.isAfter(now)) return;
    if (last == null || t.isAfter(last!)) last = t;
  }

  var opened = 0;
  var valid = 0;
  for (final s in mySessions) {
    final ok = rules.isValid(s, myHistory);
    if (ok) bump(s.lastSeenAt);
    if (s.startedAt.isBefore(since)) continue;
    opened++;
    if (ok) valid++;
  }
  for (final h in myHistory) {
    bump(h.readAt);
  }

  final chapters = <int>{
    for (final h in myHistory)
      if (!h.readAt.isBefore(since) && !h.readAt.isAfter(now)) h.chapter,
  };

  return ReadingActivity(
    lastValidReadAt: last,
    validSessions30d: valid,
    chaptersRead30d: chapters.length,
    openedSessions30d: math.max(opened, valid),
  );
}
