class SpoilerBoundary {
  const SpoilerBoundary(this.userReadUpTo);

  final int userReadUpTo;

  bool allowsChapter(int chapter) => chapter <= userReadUpTo;

  bool allowsEvent({required int chapter}) => allowsChapter(chapter);

  String refusalMessage() =>
      'Bạn chưa đọc đến chapter đó. Tôi có thể giải thích phần bạn đã đọc.';

  Map<String, Object> promptContext({
    required String story,
    required int currentChapter,
    required List<int> readChapters,
  }) {
    return {
      'story': story,
      'currentChapter': currentChapter,
      'spoilerBoundary': userReadUpTo,
      'USER_READ_UP_TO': userReadUpTo,
      'readChapters': readChapters.where(allowsChapter).toList(),
    };
  }
}
