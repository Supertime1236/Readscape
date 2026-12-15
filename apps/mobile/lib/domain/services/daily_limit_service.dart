class DailyLimitDecision {
  const DailyLimitDecision({
    required this.chaptersRead,
    required this.chapterLimit,
    required this.minutesRead,
    required this.minutesLimit,
    required this.resetAt,
  });

  final int chaptersRead;
  final int chapterLimit;
  final int minutesRead;
  final int minutesLimit;
  final DateTime resetAt;

  bool get chapterUnlimited => chapterLimit <= 0;
  bool get timeUnlimited => minutesLimit <= 0;

  bool get chapterAllowed => chapterUnlimited || chaptersRead < chapterLimit;
  bool get timeAllowed => timeUnlimited || minutesRead < minutesLimit;
  bool get allowed => chapterAllowed && timeAllowed;

  int get remaining =>
      chapterUnlimited ? 0 : (chapterLimit - chaptersRead).clamp(0, chapterLimit);
  int get remainingMinutes =>
      timeUnlimited ? 0 : (minutesLimit - minutesRead).clamp(0, minutesLimit);

  bool get atChapterLimit => !chapterUnlimited && chaptersRead >= chapterLimit;
  bool get atTimeLimit => !timeUnlimited && minutesRead >= minutesLimit;
  bool get atLimit => atChapterLimit || atTimeLimit;

  String get chapterSummary {
    if (chapterUnlimited) return 'Hôm nay ${chaptersRead} chapters (không giới hạn)';
    return 'Hôm nay $chaptersRead/$chapterLimit chapters';
  }

  String get timeSummary {
    if (timeUnlimited) return 'Đã đọc $minutesRead phút (không giới hạn thời gian)';
    return 'Đã đọc $minutesRead/$minutesLimit phút';
  }

  String get stopReason {
    if (atChapterLimit && atTimeLimit) {
      return 'Hôm nay bạn đã hết hạn chapter và hết thời gian đọc.';
    }
    if (atTimeLimit) {
      return 'Hôm nay bạn đã hết thời gian đọc đã đặt.';
    }
    if (atChapterLimit) {
      return 'Hôm nay bạn đã hoàn thành giới hạn chapter.';
    }
    return '';
  }
}

class DailyLimitService {
  const DailyLimitService();

  DailyLimitDecision evaluate({
    required int chaptersRead,
    required int chapterLimit,
    required int minutesRead,
    required int minutesLimit,
    required DateTime now,
  }) {
    final resetAt = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    return DailyLimitDecision(
      chaptersRead: chaptersRead,
      chapterLimit: chapterLimit,
      minutesRead: minutesRead,
      minutesLimit: minutesLimit,
      resetAt: resetAt,
    );
  }

  int effectiveLimit({required int globalLimit, int? storyLimit}) {
    if (storyLimit != null && storyLimit > 0) {
      return storyLimit < globalLimit ? storyLimit : globalLimit;
    }
    return globalLimit;
  }
}
