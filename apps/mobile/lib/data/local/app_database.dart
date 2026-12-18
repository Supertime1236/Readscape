import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/models/enums.dart';
import '../../domain/models/records.dart';
import '../../domain/models/story.dart';

part 'app_database.g.dart';

@DataClassName('StoryRow')
class Stories extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get alternativeTitlesJson => text().withDefault(const Constant('[]'))();
  TextColumn get cover => text().nullable()();
  TextColumn get author => text().nullable()();
  TextColumn get artist => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('planToRead'))();
  // Verbatim original status label from an external source (e.g. the exact
  // "Ongoing sidestories" text from Notion), kept as-is instead of being
  // squeezed into the fixed [status] enum. Used to build filter chips that
  // reflect the user's own categories rather than the app's 5 presets.
  TextColumn get customStatusLabel => text().nullable()();
  TextColumn get notionPageId => text().nullable()();
  IntColumn get totalChapters => integer().nullable()();
  IntColumn get currentChapter => integer().nullable()();
  IntColumn get lastReadChapter => integer().nullable()();
  DateTimeColumn get lastReadAt => dateTime().nullable()();
  RealColumn get rating => real().nullable()();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get notes => text().nullable()();
  TextColumn get sourceWebsite => text().nullable()();
  TextColumn get sourceUrl => text().nullable()();
  RealColumn get readingProgress => real().nullable()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get perStoryDailyLimit => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ChapterRow')
class Chapters extends Table {
  TextColumn get id => text()();
  TextColumn get storyId => text()();
  IntColumn get number => integer()();
  TextColumn get title => text().nullable()();
  TextColumn get url => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ReadingSessionRow')
class ReadingSessions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get storyId => text()();
  IntColumn get chapter => integer().nullable()();
  TextColumn get url => text().nullable()();
  TextColumn get device => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get lastSeenAt => dateTime()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  TextColumn get source => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ReadingHistoryRow')
class ReadingHistory extends Table {
  TextColumn get id => text()();
  TextColumn get storyId => text()();
  IntColumn get chapter => integer()();
  DateTimeColumn get readAt => dateTime()();
  TextColumn get source => text()();
  TextColumn get url => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('DailyLimitRow')
class DailyLimits extends Table {
  TextColumn get id => text()();
  TextColumn get storyId => text().nullable()();
  IntColumn get chapterLimit => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('DailyReadingRecordRow')
class DailyReadingRecords extends Table {
  TextColumn get date => text()();
  IntColumn get chaptersRead => integer().withDefault(const Constant(0))();
  IntColumn get minutesRead => integer().withDefault(const Constant(0))();
  IntColumn get booksRead => integer().withDefault(const Constant(0))();
  TextColumn get lastBook => text().nullable()();
  IntColumn get lastChapter => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {date};
}

@DataClassName('CharacterRow')
class Characters extends Table {
  TextColumn get id => text()();
  TextColumn get storyId => text()();
  TextColumn get name => text()();
  IntColumn get firstAppearance => integer().nullable()();
  TextColumn get relationships => text().nullable()();
  TextColumn get importantEvents => text().nullable()();
  IntColumn get lastSeenChapter => integer().nullable()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get role => text().nullable()();
  TextColumn get personality => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get age => text().nullable()();
  TextColumn get appearance => text().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CharacterEventRow')
class CharacterEvents extends Table {
  TextColumn get id => text()();
  TextColumn get characterId => text()();
  IntColumn get chapter => integer()();
  TextColumn get summary => text()();
  TextColumn get kind => text().withDefault(const Constant('known'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('BookmarkRow')
class Bookmarks extends Table {
  TextColumn get id => text()();
  TextColumn get storyId => text()();
  IntColumn get chapter => integer().nullable()();
  // 0..100: how far down the chapter the scene is.
  IntColumn get percent => integer().withDefault(const Constant(0))();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get url => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AiSummaryRow')
class AiSummaries extends Table {
  TextColumn get id => text()();
  TextColumn get storyId => text()();
  IntColumn get upToChapter => integer()();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('QueueRow')
class ReadingQueue extends Table {
  TextColumn get id => text()();
  TextColumn get storyId => text()();
  IntColumn get sortOrder => integer()();
  IntColumn get targetChapter => integer().nullable()();
  TextColumn get forDate => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('DeviceRow')
class Devices extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get kind => text()();
  DateTimeColumn get lastSeenAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SyncStateRow')
class SyncState extends Table {
  TextColumn get id => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get op => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get pending => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('UserSettingsRow')
class UserSettingsRows extends Table {
  TextColumn get id => text()();
  IntColumn get dailyChapterLimit => integer()();
  TextColumn get readingDetection => text()();
  BoolColumn get allowAiMetadata => boolean()();
  BoolColumn get allowAiPageText => boolean()();
  BoolColumn get allowCloudAi => boolean()();
  TextColumn get aiProviderId => text()();
  TextColumn get aiModel => text()();
  RealColumn get chapterConfidenceThreshold => real()();
  IntColumn get autoMarkMinDwellSeconds => integer()();
  TextColumn get cloudAiEndpoint => text().withDefault(const Constant(''))();
  TextColumn get cloudAiKey => text().withDefault(const Constant(''))();

  IntColumn get dailyMinutesLimit => integer().withDefault(const Constant(60))();
  BoolColumn get autoPushNotion => boolean().withDefault(const Constant(false))();

  @override
  String get tableName => 'user_settings';

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Stories,
    Chapters,
    ReadingSessions,
    ReadingHistory,
    DailyLimits,
    DailyReadingRecords,
    Characters,
    CharacterEvents,
    Bookmarks,
    AiSummaries,
    ReadingQueue,
    Devices,
    SyncState,
    UserSettingsRows,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'bl_reader'));

  @override
  int get schemaVersion => 12;

  /// Adds [column] to [table] only if the table doesn't already have it.
  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo<Table, dynamic> table,
    GeneratedColumn column,
  ) async {
    final rows = await customSelect('PRAGMA table_info(${table.actualTableName})').get();
    final exists = rows.any((r) => r.read<String>('name') == column.name);
    if (!exists) await m.addColumn(table, column);
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          // Every column added since version 1 is checked here and only added
          // if it is really missing, so this is safe to run on a database that
          // already has some of them (for example one upgraded by another
          // build of the app). That is why it is one idempotent block and not
          // a chain of `from < N` steps.
          if (from < 10) {
            await _addColumnIfMissing(m, stories, stories.customStatusLabel);
            await _addColumnIfMissing(m, stories, stories.notionPageId);
            await _addColumnIfMissing(m, characters, characters.imageUrl);
            await _addColumnIfMissing(m, characters, characters.role);
            await _addColumnIfMissing(m, characters, characters.personality);
            await _addColumnIfMissing(m, characters, characters.description);
            await _addColumnIfMissing(m, userSettingsRows, userSettingsRows.dailyMinutesLimit);
            await _addColumnIfMissing(m, userSettingsRows, userSettingsRows.autoPushNotion);
            // Characters imported from AniList before roles existed kept
            // their role as text in `relationships`; move it to `role`.
            await customStatement(
              "UPDATE characters SET role = 'main' "
              "WHERE role IS NULL AND relationships = 'Nhân vật chính'",
            );
            await customStatement(
              "UPDATE characters SET role = 'supporting' "
              "WHERE role IS NULL AND relationships = 'Phụ'",
            );
          }
          if (from < 11) {
            await _addColumnIfMissing(m, characters, characters.age);
            await _addColumnIfMissing(m, characters, characters.appearance);
            await _addColumnIfMissing(m, characters, characters.notes);
          }
          if (from < 12) {
            final exists = await customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'bookmarks'",
            ).get();
            if (exists.isEmpty) await m.createTable(bookmarks);
          }
        },
      );
}

List<String> decodeStringList(String json) {
  try {
    final raw = jsonDecode(json);
    if (raw is List) {
      return raw.map((e) => '$e').toList();
    }
  } catch (_) {}
  return const [];
}

String encodeStringList(List<String> items) => jsonEncode(items);

Story storyFromRow(StoryRow row) {
  return Story(
    id: row.id,
    title: row.title,
    alternativeTitles: decodeStringList(row.alternativeTitlesJson),
    cover: row.cover,
    author: row.author,
    artist: row.artist,
    status: StoryStatus.values.firstWhere(
      (e) => e.name == row.status,
      orElse: () => StoryStatus.planToRead,
    ),
    customStatusLabel: row.customStatusLabel,
    notionPageId: row.notionPageId,
    totalChapters: row.totalChapters,
    currentChapter: row.currentChapter,
    lastReadChapter: row.lastReadChapter,
    lastReadAt: row.lastReadAt,
    rating: row.rating,
    tags: decodeStringList(row.tagsJson),
    notes: row.notes,
    sourceWebsite: row.sourceWebsite,
    sourceUrl: row.sourceUrl,
    readingProgress: row.readingProgress,
    favorite: row.favorite,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    perStoryDailyLimit: row.perStoryDailyLimit,
  );
}

StoriesCompanion storyToCompanion(Story story) {
  return StoriesCompanion(
    id: Value(story.id),
    title: Value(story.title),
    alternativeTitlesJson: Value(encodeStringList(story.alternativeTitles)),
    cover: Value(story.cover),
    author: Value(story.author),
    artist: Value(story.artist),
    status: Value(story.status.name),
    customStatusLabel: Value(story.customStatusLabel),
    notionPageId: Value(story.notionPageId),
    totalChapters: Value(story.totalChapters),
    currentChapter: Value(story.currentChapter),
    lastReadChapter: Value(story.lastReadChapter),
    lastReadAt: Value(story.lastReadAt),
    rating: Value(story.rating),
    tagsJson: Value(encodeStringList(story.tags)),
    notes: Value(story.notes),
    sourceWebsite: Value(story.sourceWebsite),
    sourceUrl: Value(story.sourceUrl),
    readingProgress: Value(story.readingProgress),
    favorite: Value(story.favorite),
    createdAt: Value(story.createdAt),
    updatedAt: Value(story.updatedAt),
    perStoryDailyLimit: Value(story.perStoryDailyLimit),
  );
}

UserSettings settingsFromRow(UserSettingsRow row) {
  return UserSettings(
    dailyChapterLimit: row.dailyChapterLimit,
    readingDetection: row.readingDetection,
    allowAiMetadata: row.allowAiMetadata,
    allowAiPageText: row.allowAiPageText,
    allowCloudAi: row.allowCloudAi,
    aiProviderId: row.aiProviderId,
    aiModel: row.aiModel,
    chapterConfidenceThreshold: row.chapterConfidenceThreshold,
    autoMarkMinDwellSeconds: row.autoMarkMinDwellSeconds,
    cloudAiEndpoint: row.cloudAiEndpoint,
    cloudAiKey: row.cloudAiKey,
    dailyMinutesLimit: row.dailyMinutesLimit,
    autoPushNotion: row.autoPushNotion,
  );
}