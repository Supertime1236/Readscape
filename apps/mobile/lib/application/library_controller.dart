import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/di/providers.dart';
import '../domain/models/enums.dart';
import '../domain/models/records.dart';
import '../domain/models/story.dart';
import '../domain/services/url_import_service.dart';

class LibraryController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<Story> createManual({
    required String title,
    String? author,
    int? currentChapter,
    int? totalChapters,
    StoryStatus status = StoryStatus.planToRead,
    String? sourceUrl,
    String? notes,
  }) async {
    final now = DateTime.now();
    final story = Story(
      id: const Uuid().v4(),
      title: title.trim(),
      author: author?.trim().isEmpty ?? true ? null : author!.trim(),
      currentChapter: currentChapter,
      lastReadChapter: currentChapter,
      totalChapters: totalChapters,
      status: status,
      sourceUrl: sourceUrl,
      sourceWebsite: sourceUrl == null ? null : Uri.tryParse(sourceUrl)?.host,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );
    await ref.read(storyRepositoryProvider).upsert(story);
    return story;
  }

  Future<Story> applyUrlImport({
    required UrlImportResult result,
    required String title,
    int? chapter,
    StoryStatus status = StoryStatus.reading,
  }) async {
    final existing = result.matchedStory;
    final now = DateTime.now();
    if (existing != null) {
      final updated = existing.copyWith(
        title: title,
        currentChapter: chapter ?? existing.currentChapter,
        sourceUrl: result.url.toString(),
        sourceWebsite: result.metadata.siteName ?? existing.sourceWebsite,
        status: status,
        updatedAt: now,
      );
      await ref.read(storyRepositoryProvider).upsert(updated);
      return updated;
    }
    return createManual(
      title: title,
      currentChapter: chapter,
      status: status,
      sourceUrl: result.url.toString(),
    );
  }

  Future<void> save(Story story) async {
    await ref.read(storyRepositoryProvider).upsert(story.copyWith(updatedAt: DateTime.now()));
  }

  Future<void> delete(String id) async {
    await ref.read(storyRepositoryProvider).delete(id);
  }

  Future<void> addToQueue(Story story) async {
    final current = await ref.read(queueRepositoryProvider).getAll();
    await ref.read(queueRepositoryProvider).add(
          QueueItem(
            id: const Uuid().v4(),
            storyId: story.id,
            sortOrder: current.length,
            targetChapter: (story.lastReadChapter ?? story.currentChapter ?? 0) + 1,
          ),
        );
  }
}
