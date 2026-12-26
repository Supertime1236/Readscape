class DailyReadingRecord {
  const DailyReadingRecord({
    required this.date,
    required this.chaptersRead,
    required this.minutesRead,
    required this.booksRead,
    this.lastBook,
    this.lastChapter,
  });

  /// Local calendar date at start of day.
  final DateTime date;
  final int chaptersRead;
  final int minutesRead;
  final int booksRead;
  final String? lastBook;
  final int? lastChapter;
}

class UserSettings {
  const UserSettings({
    required this.dailyChapterLimit,
    required this.readingDetection,
    required this.allowAiMetadata,
    required this.allowAiPageText,
    required this.allowCloudAi,
    required this.aiProviderId,
    required this.aiModel,
    required this.chapterConfidenceThreshold,
    required this.autoMarkMinDwellSeconds,
    this.cloudAiEndpoint = '',
    this.dailyMinutesLimit = 60,
    this.autoPushNotion = false,
    this.cloudAiKey = '',
  });

  final int dailyChapterLimit;
  final String readingDetection;
  final bool allowAiMetadata;
  final bool allowAiPageText;
  final bool allowCloudAi;
  final String aiProviderId;
  final String aiModel;
  final double chapterConfidenceThreshold;
  final int autoMarkMinDwellSeconds;
  final String cloudAiEndpoint;
  final String cloudAiKey;

  /// Minutes of reading allowed per day; 0 means no limit.
  final int dailyMinutesLimit;

  /// Push reading progress to Notion automatically.
  final bool autoPushNotion;

  static const defaults = UserSettings(
    dailyChapterLimit: 6,
    readingDetection: 'manual',
    allowAiMetadata: true,
    allowAiPageText: false,
    allowCloudAi: false,
    aiProviderId: 'cloud',
    aiModel: 'on-device-notes',
    chapterConfidenceThreshold: 0.8,
    autoMarkMinDwellSeconds: 90,
  );

  UserSettings copyWith({
    int? dailyChapterLimit,
    String? readingDetection,
    bool? allowAiMetadata,
    bool? allowAiPageText,
    bool? allowCloudAi,
    String? aiProviderId,
    String? aiModel,
    double? chapterConfidenceThreshold,
    int? autoMarkMinDwellSeconds,
    String? cloudAiEndpoint,
    String? cloudAiKey,
    int? dailyMinutesLimit,
    bool? autoPushNotion,
  }) {
    return UserSettings(
      dailyChapterLimit: dailyChapterLimit ?? this.dailyChapterLimit,
      readingDetection: readingDetection ?? this.readingDetection,
      allowAiMetadata: allowAiMetadata ?? this.allowAiMetadata,
      allowAiPageText: allowAiPageText ?? this.allowAiPageText,
      allowCloudAi: allowCloudAi ?? this.allowCloudAi,
      aiProviderId: aiProviderId ?? this.aiProviderId,
      aiModel: aiModel ?? this.aiModel,
      chapterConfidenceThreshold:
          chapterConfidenceThreshold ?? this.chapterConfidenceThreshold,
      autoMarkMinDwellSeconds:
          autoMarkMinDwellSeconds ?? this.autoMarkMinDwellSeconds,
      cloudAiEndpoint: cloudAiEndpoint ?? this.cloudAiEndpoint,
      cloudAiKey: cloudAiKey ?? this.cloudAiKey,
      dailyMinutesLimit: dailyMinutesLimit ?? this.dailyMinutesLimit,
      autoPushNotion: autoPushNotion ?? this.autoPushNotion,
    );
  }
}

class QueueItem {
  const QueueItem({
    required this.id,
    required this.storyId,
    required this.sortOrder,
    this.targetChapter,
    this.forDate,
  });

  final String id;
  final String storyId;
  final int sortOrder;
  final int? targetChapter;
  final DateTime? forDate;
}

class ReadingSession {
  const ReadingSession({
    required this.id,
    this.userId,
    required this.storyId,
    this.chapter,
    this.url,
    required this.device,
    required this.startedAt,
    required this.lastSeenAt,
    required this.completed,
    required this.source,
  });

  final String id;
  final String? userId;
  final String storyId;
  final int? chapter;
  final String? url;
  final String device;
  final DateTime startedAt;
  final DateTime lastSeenAt;
  final bool completed;
  final String source;
}

class StoryCharacter {
  const StoryCharacter({
    required this.id,
    required this.storyId,
    required this.name,
    this.firstAppearance,
    this.relationships,
    this.importantEvents,
    this.lastSeenChapter,
    this.imageUrl,
    this.role,
    this.personality,
    this.description,
    this.age,
    this.appearance,
    this.notes,
  });

  final String id;
  final String storyId;
  final String name;
  final int? firstAppearance;

  /// Who they are to the other characters (e.g. "Người yêu của X, đồng nghiệp của Y").
  final String? relationships;
  final String? importantEvents;
  final int? lastSeenChapter;
  final String? imageUrl;

  /// 'main', 'supporting' or 'minor' (null for characters added by hand
  /// before roles existed).
  final String? role;
  final String? personality;
  final String? description;
  final String? age;
  final String? appearance;

  /// The reader's own notes; never filled by AI.
  final String? notes;

  StoryCharacter copyWith({
    String? name,
    int? firstAppearance,
    String? relationships,
    String? importantEvents,
    int? lastSeenChapter,
    String? imageUrl,
    bool clearImageUrl = false,
    String? role,
    String? personality,
    String? description,
    String? age,
    String? appearance,
    String? notes,
  }) {
    return StoryCharacter(
      id: id,
      storyId: storyId,
      name: name ?? this.name,
      firstAppearance: firstAppearance ?? this.firstAppearance,
      relationships: relationships ?? this.relationships,
      importantEvents: importantEvents ?? this.importantEvents,
      lastSeenChapter: lastSeenChapter ?? this.lastSeenChapter,
      imageUrl: clearImageUrl ? null : (imageUrl ?? this.imageUrl),
      role: role ?? this.role,
      personality: personality ?? this.personality,
      description: description ?? this.description,
      age: age ?? this.age,
      appearance: appearance ?? this.appearance,
      notes: notes ?? this.notes,
    );
  }
}

class CharacterEvent {
  const CharacterEvent({
    required this.id,
    required this.characterId,
    required this.chapter,
    required this.summary,
    required this.kind,
  });

  final String id;
  final String characterId;
  final int chapter;
  final String summary;
  final String kind;
}

class ReadingHistoryEntry {
  const ReadingHistoryEntry({
    required this.id,
    required this.storyId,
    required this.chapter,
    required this.readAt,
    required this.source,
    this.url,
  });

  final String id;
  final String storyId;
  final int chapter;
  final DateTime readAt;
  final String source;
  final String? url;
}

class DeviceProgressView {
  const DeviceProgressView({
    required this.device,
    required this.chapter,
    required this.lastSeenAt,
    required this.confirmed,
  });

  final String device;
  final int chapter;
  final DateTime lastSeenAt;
  final bool confirmed;
}

/// A scene the reader flagged while reading: "Chap 26 · 65%" plus a short note.
class StoryBookmark {
  const StoryBookmark({
    required this.id,
    required this.storyId,
    this.chapter,
    this.percent = 0,
    this.note = '',
    this.url,
    required this.createdAt,
  });

  final String id;
  final String storyId;
  final int? chapter;

  /// 0..100, how far down the chapter the scene is.
  final int percent;
  final String note;
  final String? url;
  final DateTime createdAt;

  String get label => '${chapter == null ? 'Trang' : 'Chap $chapter'} · $percent%';
}