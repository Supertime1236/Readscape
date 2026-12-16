import 'dart:convert';

import 'package:drift/drift.dart';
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
    await (_db.delete(_db.stories)..where((t) => t.id.equals(id))).go();
    await _enqueue('story', id, 'delete');
  }

  @override
  Future<Story?> findBySourceUrl(String url) async {
    final row =
        await (_db.select(_db.stories)..where((t) => t.sourceUrl.equals(url))).getSingleOrNull();
    return row == null ? null : storyFromRow(row);
  }

  Future<void> _enqueue(String type, String id, String op) async {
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

class DriftExportRepository implements ExportRepository {
  DriftExportRepository(this._stories);
  final StoryRepository _stories;

  @override
  Future<String> exportLibraryJson() async {
    final all = await _stories.getAll();
    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'stories': all
          .map(
            (s) => {
              'id': s.id,
              'title': s.title,
              'alternativeTitles': s.alternativeTitles,
              'cover': s.cover,
              'author': s.author,
              'artist': s.artist,
              'status': s.status.name,
              'totalChapters': s.totalChapters,
              'currentChapter': s.currentChapter,
              'lastReadChapter': s.lastReadChapter,
              'lastReadAt': s.lastReadAt?.toIso8601String(),
              'rating': s.rating,
              'tags': s.tags,
              'notes': s.notes,
              'sourceWebsite': s.sourceWebsite,
              'sourceUrl': s.sourceUrl,
              'favorite': s.favorite,
              'perStoryDailyLimit': s.perStoryDailyLimit,
              'customStatusLabel': s.customStatusLabel,
              'notionPageId': s.notionPageId,
            },
          )
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  @override
  Future<void> importLibraryJson(String json) async {
    final raw = jsonDecode(json) as Map<String, dynamic>;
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