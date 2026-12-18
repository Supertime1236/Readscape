import '../../domain/models/records.dart';
import '../../domain/models/story.dart';

abstract class StoryRepository {
  Stream<List<Story>> watchAll();
  Future<List<Story>> getAll();
  Future<Story?> getById(String id);
  Future<void> upsert(Story story);
  Future<void> delete(String id);
  Future<Story?> findBySourceUrl(String url);
}

abstract class SettingsRepository {
  Stream<UserSettings> watch();
  Future<UserSettings> get();
  Future<void> save(UserSettings settings);
  Future<void> clearCloudKey();
}

abstract class DailyRecordRepository {
  Future<DailyReadingRecord> getOrCreate(DateTime day);
  Future<void> save(DailyReadingRecord record);
  Stream<DailyReadingRecord> watch(DateTime day);
  Future<List<DailyReadingRecord>> recent(int days);
}

abstract class HistoryRepository {
  Future<void> add(ReadingHistoryEntry entry);
  Future<List<ReadingHistoryEntry>> forStory(String storyId);
  Future<void> deleteAll();
}

abstract class QueueRepository {
  Stream<List<QueueItem>> watch();
  Future<List<QueueItem>> getAll();
  Future<void> replace(List<QueueItem> items);
  Future<void> add(QueueItem item);
  Future<void> remove(String id);
}

abstract class SessionRepository {
  Future<void> upsert(ReadingSession session);
  Future<List<ReadingSession>> forStory(String storyId);
}

abstract class CharacterRepository {
  Stream<List<StoryCharacter>> watchForStory(String storyId);
  Future<void> upsert(StoryCharacter character);
  Future<void> delete(String characterId);
  Future<void> addEvent(CharacterEvent event);
  Future<List<CharacterEvent>> eventsFor(String characterId, {required int spoilerBoundary});
}

abstract class BookmarkRepository {
  Stream<List<StoryBookmark>> watchForStory(String storyId);
  Future<List<StoryBookmark>> forStory(String storyId);
  Future<void> add(StoryBookmark bookmark);
  Future<void> delete(String id);
}

abstract class ExportRepository {
  Future<String> exportLibraryJson();
  Future<void> importLibraryJson(String json);
}