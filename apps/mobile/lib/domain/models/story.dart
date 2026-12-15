import 'enums.dart';

class Story {
  const Story({
    required this.id,
    required this.title,
    this.alternativeTitles = const [],
    this.cover,
    this.author,
    this.artist,
    this.status = StoryStatus.planToRead,
    this.customStatusLabel,
    this.totalChapters,
    this.currentChapter,
    this.lastReadChapter,
    this.lastReadAt,
    this.rating,
    this.tags = const [],
    this.notes,
    this.sourceWebsite,
    this.sourceUrl,
    this.readingProgress,
    this.favorite = false,
    required this.createdAt,
    required this.updatedAt,
    this.perStoryDailyLimit,
    this.notionPageId,
  });

  final String id;
  final String title;
  final List<String> alternativeTitles;
  final String? cover;
  final String? author;
  final String? artist;
  final StoryStatus status;
  /// Verbatim original status label from an external source (e.g. Notion's
  /// exact "Ongoing sidestories" text), kept separate from [status] so
  /// nothing gets squeezed into the app's fixed 5-value enum.
  final String? customStatusLabel;
  final int? totalChapters;
  final int? currentChapter;
  final int? lastReadChapter;
  final DateTime? lastReadAt;
  final double? rating;
  final List<String> tags;
  final String? notes;
  final String? sourceWebsite;
  final String? sourceUrl;
  final double? readingProgress;
  final bool favorite;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? perStoryDailyLimit;
  /// Notion page UUID when this story was imported/linked. Used to push progress back.
  final String? notionPageId;

  int get spoilerBoundary => lastReadChapter ?? currentChapter ?? 0;

  double get computedProgress {
    if (readingProgress != null) return readingProgress!;
    final total = totalChapters;
    final current = lastReadChapter ?? currentChapter;
    if (total == null || total <= 0 || current == null) return 0;
    return (current / total).clamp(0, 1);
  }

  Story copyWith({
    String? title,
    List<String>? alternativeTitles,
    String? cover,
    String? author,
    String? artist,
    StoryStatus? status,
    String? customStatusLabel,
    bool clearCustomStatusLabel = false,
    int? totalChapters,
    bool clearTotalChapters = false,
    int? currentChapter,
    bool clearCurrentChapter = false,
    int? lastReadChapter,
    bool clearLastReadChapter = false,
    DateTime? lastReadAt,
    double? rating,
    List<String>? tags,
    String? notes,
    String? sourceWebsite,
    String? sourceUrl,
    double? readingProgress,
    bool? favorite,
    DateTime? updatedAt,
    int? perStoryDailyLimit,
    bool clearPerStoryLimit = false,
    String? notionPageId,
    bool clearNotionPageId = false,
  }) {
    return Story(
      id: id,
      title: title ?? this.title,
      alternativeTitles: alternativeTitles ?? this.alternativeTitles,
      cover: cover ?? this.cover,
      author: author ?? this.author,
      artist: artist ?? this.artist,
      status: status ?? this.status,
      customStatusLabel: clearCustomStatusLabel
          ? null
          : (customStatusLabel ?? this.customStatusLabel),
      totalChapters: clearTotalChapters ? null : (totalChapters ?? this.totalChapters),
      currentChapter:
          clearCurrentChapter ? null : (currentChapter ?? this.currentChapter),
      lastReadChapter:
          clearLastReadChapter ? null : (lastReadChapter ?? this.lastReadChapter),
      lastReadAt: lastReadAt ?? this.lastReadAt,
      rating: rating ?? this.rating,
      tags: tags ?? this.tags,
      notes: notes ?? this.notes,
      sourceWebsite: sourceWebsite ?? this.sourceWebsite,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      readingProgress: readingProgress ?? this.readingProgress,
      favorite: favorite ?? this.favorite,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      perStoryDailyLimit:
          clearPerStoryLimit ? null : (perStoryDailyLimit ?? this.perStoryDailyLimit),
      notionPageId: clearNotionPageId ? null : (notionPageId ?? this.notionPageId),
    );
  }
}
