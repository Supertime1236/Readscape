// ignore_for_file: prefer_initializing_formals
// Reason: constructor uses public named parameters (stories, daily, ...) that
// intentionally differ from the private backing fields (_stories, _daily, ...).
// Switching to `required this._stories` would rename the parameter to `_stories`,
// which cannot be referenced from other libraries (e.g. providers.dart), breaking
// every call site. Keep the explicit assignment instead.
import 'package:uuid/uuid.dart';

import '../../core/time/clock.dart';
import '../models/records.dart';
import '../models/story.dart';
import '../repositories/repositories.dart';
import 'daily_limit_service.dart';

class MarkReadResult {
  const MarkReadResult({
    required this.ok,
    required this.decision,
    this.message,
    this.story,
  });

  final bool ok;
  final DailyLimitDecision decision;
  final String? message;
  final Story? story;
}

class ReadingService {
  ReadingService({
    required StoryRepository stories,
    required DailyRecordRepository daily,
    required HistoryRepository history,
    required SessionRepository sessions,
    required SettingsRepository settings,
    required Clock clock,
    DailyLimitService limits = const DailyLimitService(),
  })  : _stories = stories,
        _daily = daily,
        _history = history,
        _sessions = sessions,
        _settings = settings,
        _clock = clock,
        _limits = limits;

  final StoryRepository _stories;
  final DailyRecordRepository _daily;
  final HistoryRepository _history;
  final SessionRepository _sessions;
  final SettingsRepository _settings;
  final Clock _clock;
  final DailyLimitService _limits;
  final _uuid = const Uuid();

  Future<DailyLimitDecision> todayDecision({Story? story}) async {
    final settings = await _settings.get();
    final record = await _daily.getOrCreate(_clock.now());
    final limit = _limits.effectiveLimit(
      globalLimit: settings.dailyChapterLimit,
      storyLimit: story?.perStoryDailyLimit,
    );
    return _limits.evaluate(
      chaptersRead: record.chaptersRead,
      chapterLimit: limit,
      minutesRead: record.minutesRead,
      minutesLimit: settings.dailyMinutesLimit,
      now: _clock.now(),
    );
  }

  /// Ghi nhận một chapter đã đọc: lịch sử, số chapter hôm nay, phiên đọc, tiến độ truyện.
  ///
  /// [enforceLimit] = true (mặc định, màn Đọc): hết giới hạn thì KHÔNG ghi nhận và trả `ok: false`.
  /// [enforceLimit] = false (tab trình duyệt trong app): trang web không chặn được việc bạn
  /// đang đọc, nên vẫn ghi nhận đủ (thống kê đúng) và chỉ trả [MarkReadResult.message]
  /// để app cảnh báo đã hết giới hạn.
  Future<MarkReadResult> confirmChapterRead({
    required Story story,
    required int chapter,
    required String source,
    String? url,
    bool enforceLimit = true,
  }) async {
    final settings = await _settings.get();
    final now = _clock.now();
    final record = await _daily.getOrCreate(now);
    final limit = _limits.effectiveLimit(
      globalLimit: settings.dailyChapterLimit,
      storyLimit: story.perStoryDailyLimit,
    );
    var decision = _limits.evaluate(
      chaptersRead: record.chaptersRead,
      chapterLimit: limit,
      minutesRead: record.minutesRead,
      minutesLimit: settings.dailyMinutesLimit,
      now: now,
    );

    final previous = await _history.forStory(story.id);
    final already = previous.any((e) => e.chapter == chapter);
    final newForToday = !already;

    if (enforceLimit && newForToday && !decision.allowed) {
      return MarkReadResult(
        ok: false,
        decision: decision,
        message: decision.stopReason.isEmpty
            ? 'Hôm nay bạn đã hoàn thành giới hạn đọc.'
            : decision.stopReason,
        story: story,
      );
    }

    if (newForToday) {
      final books = record.booksRead + (record.lastBook == story.title ? 0 : 1);
      await _daily.save(
        DailyReadingRecord(
          date: record.date,
          chaptersRead: record.chaptersRead + 1,
          minutesRead: record.minutesRead,
          booksRead: books == 0 ? 1 : books,
          lastBook: story.title,
          lastChapter: chapter,
        ),
      );
      decision = _limits.evaluate(
        chaptersRead: record.chaptersRead + 1,
        chapterLimit: limit,
        minutesRead: record.minutesRead,
        minutesLimit: settings.dailyMinutesLimit,
        now: now,
      );
      await _history.add(
        ReadingHistoryEntry(
          id: _uuid.v4(),
          storyId: story.id,
          chapter: chapter,
          readAt: now,
          source: source,
          url: url ?? story.sourceUrl,
        ),
      );
    }

    final updated = story.copyWith(
      currentChapter: chapter,
      lastReadChapter: chapter,
      lastReadAt: now,
      status: story.status,
      updatedAt: now,
      sourceUrl: url ?? story.sourceUrl,
    );
    await _stories.upsert(updated);
    await _sessions.upsert(
      ReadingSession(
        id: '${story.id}-android',
        storyId: story.id,
        chapter: chapter,
        url: url ?? story.sourceUrl,
        device: 'android',
        startedAt: story.lastReadAt ?? now,
        lastSeenAt: now,
        completed: true,
        source: source,
      ),
    );

    String? message;
    if (decision.atLimit) {
      message = decision.stopReason;
    } else if (!decision.chapterUnlimited && decision.remaining == 1) {
      message = 'Bạn còn 1 chapter hôm nay.';
    } else if (!decision.timeUnlimited && decision.remainingMinutes <= 5) {
      message = 'Bạn còn khoảng ${decision.remainingMinutes} phút đọc hôm nay.';
    }

    return MarkReadResult(ok: true, decision: decision, message: message, story: updated);
  }

  Future<void> addMinutes(int minutes) async {
    if (minutes <= 0) return;
    final record = await _daily.getOrCreate(_clock.now());
    await _daily.save(
      DailyReadingRecord(
        date: record.date,
        chaptersRead: record.chaptersRead,
        minutesRead: record.minutesRead + minutes,
        booksRead: record.booksRead,
        lastBook: record.lastBook,
        lastChapter: record.lastChapter,
      ),
    );
  }
}
