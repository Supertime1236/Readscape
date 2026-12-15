import '../models/enums.dart';

/// Best-effort guess of a [StoryStatus] from an arbitrary free-text label
/// (Vietnamese or English), used only as a *fallback* when a value isn't
/// already in the user's own status-mapping table.
///
/// This is plain keyword matching, not a call to a language model — this
/// project doesn't have a real AI backend wired up yet (see
/// `domain/ai/ai_service.dart`: `CloudAIProvider` is a stub with no actual
/// network call implemented, precisely so no API key ever gets hard-coded
/// into the app). If you configure your own Cloud AI endpoint/key in
/// Settings later, this function is the natural place to swap in a real
/// model call instead — it already isolates "guess a status from text" as
/// one small, single-purpose function.
StoryStatus guessStoryStatus(String rawLabel) {
  final t = rawLabel.toLowerCase();
  bool has(List<String> needles) => needles.any(t.contains);

  if (has(['drop', 'bỏ'])) return StoryStatus.dropped;
  if (has(['hiatus', 'tạm dừng', 'tạm ngưng', 'pause', 'unknown', 'không rõ'])) {
    return StoryStatus.onHold;
  }
  if (has(['fully completed', 'completed', 'complete', 'hoàn thành', 'kết thúc', 'end'])) {
    return StoryStatus.completed;
  }
  if (has([
    'ongoing',
    'continue',
    'reading',
    'đang đọc',
    'đang ra',
    'chờ chap',
    'sidestories',
  ])) {
    return StoryStatus.reading;
  }
  if (has(['not started', 'later', 'plan', 'chưa đọc', 'muốn đọc', 'watch later'])) {
    return StoryStatus.planToRead;
  }
  return StoryStatus.planToRead;
}
