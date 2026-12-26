import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../core/time/clock.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/records.dart';
import '../../domain/models/story.dart';
import '../../domain/repositories/repositories.dart';
import '../local/app_database.dart';

const _uuid = Uuid();

class DriftStoryRepository implements StoryRepository {
  DriftStoryRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Story>> watchAll() {
    return (_db.select(_db.stories)..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch()
        .map((rows) => rows.map(storyFromRow).toList());
  }

  @override
  Future<List<Story>> getAll() async {
    final rows = await _db.select(_db.stories).get();
    return rows.map(storyFromRow).toList();
  }

  @override
  Future<Story?> getById(String id) async {
    final row = await (_db.select(_db.stories)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : storyFromRow(row);
  }

  @override
  Future<void> upsert(Story story) async {
    await _db.into(_db.stories).insertOnConflictUpdate(storyToCompanion(story));
    await _enqueue('story', story.id, 'upsert');
  }

  @override
  Future<void> delete(String id) async {
    await _db.transaction(() async {
      final characterIds = (await (_db.select(_db.characters)..where((t) => t.storyId.equals(id))).get())
          .map((c) => c.id)
          .toList();
      await (_db.delete(_db.characterEvents)..where((t) => t.characterId.isIn(characterIds))).go();
      await (_db.delete(_db.characters)..where((t) => t.storyId.equals(id))).go();
      await (_db.delete(_db.chapters)..where((t) => t.storyId.equals(id))).go();
      await (_db.delete(_db.readingSessions)..where((t) => t.storyId.equals(id))).go();
      await (_db.delete(_db.readingHistory)..where((t) => t.storyId.equals(id))).go();
      await (_db.delete(_db.dailyLimits)..where((t) => t.storyId.equals(id))).go();
      await (_db.delete(_db.bookmarks)..where((t) => t.storyId.equals(id))).go();
      await (_db.delete(_db.aiSummaries)..where((t) => t.storyId.equals(id))).go();
      await (_db.delete(_db.readingQueue)..where((t) => t.storyId.equals(id))).go();
      await (_db.delete(_db.stories)..where((t) => t.id.equals(id))).go();
    });
    await _enqueue('story', id, 'delete');
  }

  @override
  Future<Story?> findBySourceUrl(String url) async {
    final row = await (_db.select(_db.stories)
          ..where((t) => t.sourceUrl.equals(url))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : storyFromRow(row);
  }

  Future<void> _enqueue(String type, String id, String op) async {
    // Mỗi mục chỉ giữ thay đổi mới nhất, bảng không phình mãi.
    await (_db.delete(_db.syncState)
          ..where((t) => t.entityType.equals(type) & t.entityId.equals(id)))
        .go();
    await _db.into(_db.syncState).insert(
          SyncStateCompanion.insert(
            id: _uuid.v4(),
            entityType: type,
            entityId: id,
            op: op,
            payloadJson: '{}',
            updatedAt: DateTime.now(),
          ),
        );
  }
}

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);
  final AppDatabase _db;
  static const _id = 'default';

  @override
  Stream<UserSettings> watch() {
    return (_db.select(_db.userSettingsRows)..where((t) => t.id.equals(_id)))
        .watch()
        .map((rows) => rows.isEmpty ? UserSettings.defaults : settingsFromRow(rows.first));
  }

  @override
  Future<UserSettings> get() async {
    final row =
        await (_db.select(_db.userSettingsRows)..where((t) => t.id.equals(_id))).getSingleOrNull();
    if (row == null) {
      await save(UserSettings.defaults);
      return UserSettings.defaults;
    }
    return settingsFromRow(row);
  }

  @override
  Future<void> save(UserSettings settings) async {
    await _db.into(_db.userSettingsRows).insertOnConflictUpdate(
          UserSettingsRowsCompanion.insert(
            id: _id,
            dailyChapterLimit: settings.dailyChapterLimit,
            readingDetection: settings.readingDetection,
            allowAiMetadata: settings.allowAiMetadata,
            allowAiPageText: settings.allowAiPageText,
            allowCloudAi: settings.allowCloudAi,
            aiProviderId: settings.aiProviderId,
            aiModel: settings.aiModel,
            chapterConfidenceThreshold: settings.chapterConfidenceThreshold,
            autoMarkMinDwellSeconds: settings.autoMarkMinDwellSeconds,
            cloudAiEndpoint: Value(settings.cloudAiEndpoint),
            cloudAiKey: Value(settings.cloudAiKey),
            dailyMinutesLimit: Value(settings.dailyMinutesLimit),
            autoPushNotion: Value(settings.autoPushNotion),
          ),
        );
  }

  @override
  Future<void> clearCloudKey() async {
    await (_db.update(_db.userSettingsRows)..where((t) => t.id.equals(_id))).write(
      const UserSettingsRowsCompanion(cloudAiKey: Value('')),
    );
  }
}

class DriftDailyRecordRepository implements DailyRecordRepository {
  DriftDailyRecordRepository(this._db);
  final AppDatabase _db;

  @override
  Future<DailyReadingRecord> getOrCreate(DateTime day) async {
    final key = day.dateKey;
    final row =
        await (_db.select(_db.dailyReadingRecords)..where((t) => t.date.equals(key))).getSingleOrNull();
    if (row != null) return _map(row);
    await _db.into(_db.dailyReadingRecords).insert(
          DailyReadingRecordsCompanion.insert(date: key),
        );
    return DailyReadingRecord(date: day.startOfLocalDay, chaptersRead: 0, minutesRead: 0, booksRead: 0);
  }

  @override
  Future<void> save(DailyReadingRecord record) async {
    await _db.into(_db.dailyReadingRecords).insertOnConflictUpdate(
          DailyReadingRecordsCompanion.insert(
            date: record.date.dateKey,
            chaptersRead: Value(record.chaptersRead),
            minutesRead: Value(record.minutesRead),
            booksRead: Value(record.booksRead),
            lastBook: Value(record.lastBook),
            lastChapter: Value(record.lastChapter),
          ),
        );
  }

  @override
  Stream<DailyReadingRecord> watch(DateTime day) {
    final key = day.dateKey;
    return (_db.select(_db.dailyReadingRecords)..where((t) => t.date.equals(key))).watch().map((rows) {
      if (rows.isEmpty) {
        return DailyReadingRecord(
          date: day.startOfLocalDay,
          chaptersRead: 0,
          minutesRead: 0,
          booksRead: 0,
        );
      }
      return _map(rows.first);
    });
  }

  @override
  Future<List<DailyReadingRecord>> recent(int days) async {
    final rows = await (_db.select(_db.dailyReadingRecords)
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(days))
        .get();
    return rows.map(_map).toList();
  }

  DailyReadingRecord _map(DailyReadingRecordRow row) {
    final parts = row.date.split('-');
    final date = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    return DailyReadingRecord(
      date: date,
      chaptersRead: row.chaptersRead,
      minutesRead: row.minutesRead,
      booksRead: row.booksRead,
      lastBook: row.lastBook,
      lastChapter: row.lastChapter,
    );
  }
}

class DriftHistoryRepository implements HistoryRepository {
  DriftHistoryRepository(this._db);
  final AppDatabase _db;

  @override
  Future<void> add(ReadingHistoryEntry entry) async {
    await _db.into(_db.readingHistory).insert(
          ReadingHistoryCompanion.insert(
            id: entry.id,
            storyId: entry.storyId,
            chapter: entry.chapter,
            readAt: entry.readAt,
            source: entry.source,
            url: Value(entry.url),
          ),
        );
  }

  @override
  Future<List<ReadingHistoryEntry>> forStory(String storyId) async {
    final rows = await (_db.select(_db.readingHistory)
          ..where((t) => t.storyId.equals(storyId))
          ..orderBy([(t) => OrderingTerm.desc(t.readAt)]))
        .get();
    return rows
        .map(
          (r) => ReadingHistoryEntry(
            id: r.id,
            storyId: r.storyId,
            chapter: r.chapter,
            readAt: r.readAt,
            source: r.source,
            url: r.url,
          ),
        )
        .toList();
  }

  @override
  Future<void> deleteAll() async {
    await _db.delete(_db.readingHistory).go();
  }
}

class DriftQueueRepository implements QueueRepository {
  DriftQueueRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<QueueItem>> watch() {
    return (_db.select(_db.readingQueue)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch()
        .map(
          (rows) => rows
              .map(
                (r) => QueueItem(
                  id: r.id,
                  storyId: r.storyId,
                  sortOrder: r.sortOrder,
                  targetChapter: r.targetChapter,
                  forDate: r.forDate == null ? null : DateTime.tryParse(r.forDate!),
                ),
              )
              .toList(),
        );
  }

  @override
  Future<List<QueueItem>> getAll() async {
    final rows = await (_db.select(_db.readingQueue)
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    return rows
        .map(
          (r) => QueueItem(
            id: r.id,
            storyId: r.storyId,
            sortOrder: r.sortOrder,
            targetChapter: r.targetChapter,
          ),
        )
        .toList();
  }

  @override
  Future<void> replace(List<QueueItem> items) async {
    await _db.transaction(() async {
      await _db.delete(_db.readingQueue).go();
      for (final item in items) {
        await add(item);
      }
    });
  }

  @override
  Future<void> add(QueueItem item) async {
    await _db.into(_db.readingQueue).insertOnConflictUpdate(
          ReadingQueueCompanion.insert(
            id: item.id,
            storyId: item.storyId,
            sortOrder: item.sortOrder,
            targetChapter: Value(item.targetChapter),
            forDate: Value(item.forDate?.dateKey),
          ),
        );
  }

  @override
  Future<void> remove(String id) async {
    await (_db.delete(_db.readingQueue)..where((t) => t.id.equals(id))).go();
  }
}

class DriftSessionRepository implements SessionRepository {
  DriftSessionRepository(this._db);
  final AppDatabase _db;

  @override
  Future<void> upsert(ReadingSession session) async {
    await _db.into(_db.readingSessions).insertOnConflictUpdate(
          ReadingSessionsCompanion.insert(
            id: session.id,
            userId: Value(session.userId),
            storyId: session.storyId,
            chapter: Value(session.chapter),
            url: Value(session.url),
            device: session.device,
            startedAt: session.startedAt,
            lastSeenAt: session.lastSeenAt,
            completed: Value(session.completed),
            source: session.source,
          ),
        );
  }

  @override
  Future<List<ReadingSession>> forStory(String storyId) async {
    final rows =
        await (_db.select(_db.readingSessions)..where((t) => t.storyId.equals(storyId))).get();
    return rows
        .map(
          (r) => ReadingSession(
            id: r.id,
            userId: r.userId,
            storyId: r.storyId,
            chapter: r.chapter,
            url: r.url,
            device: r.device,
            startedAt: r.startedAt,
            lastSeenAt: r.lastSeenAt,
            completed: r.completed,
            source: r.source,
          ),
        )
        .toList();
  }
}

class DriftCharacterRepository implements CharacterRepository {
  DriftCharacterRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<StoryCharacter>> watchForStory(String storyId) {
    return (_db.select(_db.characters)..where((t) => t.storyId.equals(storyId))).watch().map(
          (rows) => rows
              .map(
                (r) => StoryCharacter(
                  id: r.id,
                  storyId: r.storyId,
                  name: r.name,
                  firstAppearance: r.firstAppearance,
                  relationships: r.relationships,
                  importantEvents: r.importantEvents,
                  lastSeenChapter: r.lastSeenChapter,
                  imageUrl: r.imageUrl,
                  role: r.role,
                  personality: r.personality,
                  description: r.description,
                  age: r.age,
                  appearance: r.appearance,
                  notes: r.notes,
                ),
              )
              .toList(),
        );
  }

  @override
  Future<void> upsert(StoryCharacter character) async {
    await _db.into(_db.characters).insertOnConflictUpdate(
          CharactersCompanion.insert(
            id: character.id,
            storyId: character.storyId,
            name: character.name,
            firstAppearance: Value(character.firstAppearance),
            relationships: Value(character.relationships),
            importantEvents: Value(character.importantEvents),
            lastSeenChapter: Value(character.lastSeenChapter),
            imageUrl: Value(character.imageUrl),
            role: Value(character.role),
            personality: Value(character.personality),
            description: Value(character.description),
            age: Value(character.age),
            appearance: Value(character.appearance),
            notes: Value(character.notes),
          ),
        );
  }

  @override
  Future<void> delete(String characterId) async {
    await (_db.delete(_db.characters)..where((t) => t.id.equals(characterId))).go();
  }

  @override
  Future<void> addEvent(CharacterEvent event) async {
    await _db.into(_db.characterEvents).insert(
          CharacterEventsCompanion.insert(
            id: event.id,
            characterId: event.characterId,
            chapter: event.chapter,
            summary: event.summary,
            kind: Value(event.kind),
          ),
        );
  }

  @override
  Future<List<CharacterEvent>> eventsFor(String characterId, {required int spoilerBoundary}) async {
    final rows = await (_db.select(_db.characterEvents)
          ..where((t) => t.characterId.equals(characterId) & t.chapter.isSmallerOrEqualValue(spoilerBoundary)))
        .get();
    return rows
        .map(
          (r) => CharacterEvent(
            id: r.id,
            characterId: r.characterId,
            chapter: r.chapter,
            summary: r.summary,
            kind: r.kind,
          ),
        )
        .toList();
  }
}

class DriftBookmarkRepository implements BookmarkRepository {
  DriftBookmarkRepository(this._db);
  final AppDatabase _db;

  StoryBookmark _map(BookmarkRow r) => StoryBookmark(
        id: r.id,
        storyId: r.storyId,
        chapter: r.chapter,
        percent: r.percent,
        note: r.note,
        url: r.url,
        createdAt: r.createdAt,
      );

  SimpleSelectStatement<$BookmarksTable, BookmarkRow> _query(String storyId) {
    return _db.select(_db.bookmarks)
      ..where((t) => t.storyId.equals(storyId))
      ..orderBy([(t) => OrderingTerm.asc(t.chapter), (t) => OrderingTerm.asc(t.percent)]);
  }

  @override
  Stream<List<StoryBookmark>> watchForStory(String storyId) =>
      _query(storyId).watch().map((rows) => rows.map(_map).toList());

  @override
  Future<List<StoryBookmark>> forStory(String storyId) async =>
      (await _query(storyId).get()).map(_map).toList();

  @override
  Future<void> add(StoryBookmark b) async {
    await _db.into(_db.bookmarks).insertOnConflictUpdate(
          BookmarksCompanion.insert(
            id: b.id,
            storyId: b.storyId,
            chapter: Value(b.chapter),
            percent: Value(b.percent),
            note: Value(b.note),
            url: Value(b.url),
            createdAt: b.createdAt,
          ),
        );
  }

  @override
  Future<void> delete(String id) async {
    await (_db.delete(_db.bookmarks)..where((t) => t.id.equals(id))).go();
  }
}

/// Full backup / restore as one JSON file.
///
/// Version 2 holds stories, characters (and their events), reading history,
/// reading sessions, scene bookmarks, and the things the in-app browser keeps
/// in SharedPreferences (scroll position per chapter, where to resume each
/// story). Settings and API keys are NOT included. Restoring merges: rows with
/// the same id are replaced, everything else on the phone stays.
/// Version 1 files (stories only) can still be restored.
class DriftExportRepository implements ExportRepository {
  DriftExportRepository(this._db, this._stories);
  final AppDatabase _db;
  final StoryRepository _stories;

  static const _scrollKey = 'bl_scroll_ratios';
  static const _resumePrefix = 'bl_resume_';

  @override
  Future<String> exportLibraryJson() async {
    final prefs = await SharedPreferences.getInstance();
    final scroll = prefs.getString(_scrollKey);
    final payload = <String, Object?>{
      'app': 'readscape',
      'version': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'stories': [for (final r in await _db.select(_db.stories).get()) r.toJson()],
      'characters': [for (final r in await _db.select(_db.characters).get()) r.toJson()],
      'characterEvents': [for (final r in await _db.select(_db.characterEvents).get()) r.toJson()],
      'readingHistory': [for (final r in await _db.select(_db.readingHistory).get()) r.toJson()],
      'readingSessions': [for (final r in await _db.select(_db.readingSessions).get()) r.toJson()],
      'bookmarks': [for (final r in await _db.select(_db.bookmarks).get()) r.toJson()],
      'scrollPositions': scroll == null ? <String, Object?>{} : jsonDecode(scroll),
      'resumeUrls': {
        for (final k in prefs.getKeys())
          if (k.startsWith(_resumePrefix) && prefs.getString(k) != null) k: prefs.getString(k),
      },
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  @override
  Future<void> importLibraryJson(String json) async {
    final raw = jsonDecode(json) as Map<String, dynamic>;
    if ((raw['version'] as num?) != 2) {
      await _importV1(raw);
      return;
    }

    List<Map<String, dynamic>> rows(String key) =>
        [for (final m in (raw[key] as List?) ?? const []) m as Map<String, dynamic>];

    await _db.transaction(() async {
      await _db.batch((b) {
        for (final m in rows('stories')) {
          b.insert(_db.stories, StoryRow.fromJson(m), mode: InsertMode.insertOrReplace);
        }
        for (final m in rows('characters')) {
          b.insert(_db.characters, CharacterRow.fromJson(m), mode: InsertMode.insertOrReplace);
        }
        for (final m in rows('characterEvents')) {
          b.insert(_db.characterEvents, CharacterEventRow.fromJson(m), mode: InsertMode.insertOrReplace);
        }
        for (final m in rows('readingHistory')) {
          b.insert(_db.readingHistory, ReadingHistoryRow.fromJson(m), mode: InsertMode.insertOrReplace);
        }
        for (final m in rows('readingSessions')) {
          b.insert(_db.readingSessions, ReadingSessionRow.fromJson(m), mode: InsertMode.insertOrReplace);
        }
        for (final m in rows('bookmarks')) {
          b.insert(_db.bookmarks, BookmarkRow.fromJson(m), mode: InsertMode.insertOrReplace);
        }
      });
    });

    final prefs = await SharedPreferences.getInstance();
    final scroll = raw['scrollPositions'];
    if (scroll is Map && scroll.isNotEmpty) {
      final current = prefs.getString(_scrollKey);
      final merged = <String, dynamic>{
        if (current != null) ...(jsonDecode(current) as Map<String, dynamic>),
        ...scroll.cast<String, dynamic>(),
      };
      await prefs.setString(_scrollKey, jsonEncode(merged));
    }
    final resume = raw['resumeUrls'];
    if (resume is Map) {
      for (final e in resume.entries) {
        final key = '${e.key}';
        if (key.startsWith(_resumePrefix) && e.value is String) {
          await prefs.setString(key, e.value as String);
        }
      }
    }
  }

  /// Old backups: a list of stories with a handful of fields.
  Future<void> _importV1(Map<String, dynamic> raw) async {
    final list = raw['stories'] as List<dynamic>? ?? [];
    for (final item in list) {
      final m = item as Map<String, dynamic>;
      final now = DateTime.now();
      await _stories.upsert(
        Story(
          id: (m['id'] as String?) ?? _uuid.v4(),
          title: m['title'] as String? ?? 'Untitled',
          alternativeTitles: ((m['alternativeTitles'] as List?) ?? []).map((e) => '$e').toList(),
          cover: m['cover'] as String?,
          author: m['author'] as String?,
          artist: m['artist'] as String?,
          status: StoryStatus.values.firstWhere(
            (e) => e.name == m['status'],
            orElse: () => StoryStatus.planToRead,
          ),
          totalChapters: m['totalChapters'] as int?,
          currentChapter: m['currentChapter'] as int?,
          lastReadChapter: m['lastReadChapter'] as int?,
          lastReadAt: DateTime.tryParse(m['lastReadAt'] as String? ?? ''),
          rating: (m['rating'] as num?)?.toDouble(),
          tags: ((m['tags'] as List?) ?? []).map((e) => '$e').toList(),
          notes: m['notes'] as String?,
          sourceWebsite: m['sourceWebsite'] as String?,
          sourceUrl: m['sourceUrl'] as String?,
          favorite: m['favorite'] as bool? ?? false,
          createdAt: now,
          updatedAt: now,
          perStoryDailyLimit: m['perStoryDailyLimit'] as int?,
          customStatusLabel: m['customStatusLabel'] as String?,
          notionPageId: m['notionPageId'] as String?,
        ),
      );
    }
  }
}