import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/di/providers.dart';
import '../data/local/notion_sync_base_store.dart';
import '../domain/models/enums.dart';
import '../domain/models/story.dart';
import '../domain/notion/notion_models.dart';
import '../domain/notion/notion_service.dart';
import '../domain/services/status_guesser.dart';
import '../domain/services/title_match.dart';

class NotionSyncResult {
  const NotionSyncResult({
    required this.at,
    this.pulled = 0,
    this.pushed = 0,
    this.created = 0,
    this.conflicts = 0,
    this.failed = 0,
    this.error,
  });

  final DateTime at;

  /// Stories updated in the app from Notion.
  final int pulled;

  /// Stories updated in Notion from the app.
  final int pushed;

  /// Brand-new stories created in the app from Notion rows.
  final int created;

  /// Fields that BOTH sides had changed since the last sync.
  final int conflicts;

  /// Stories whose update could not be sent to Notion.
  final int failed;
  final String? error;

  bool get ok => error == null;
  bool get changedAnything => pulled + pushed + created > 0;

  String get summary {
    if (error != null) return error!;
    final parts = <String>[
      if (created > 0) '$created bộ mới từ Notion',
      if (pulled > 0) '$pulled bộ cập nhật từ Notion',
      if (pushed > 0) '$pushed bộ đẩy lên Notion',
      if (conflicts > 0) '$conflicts chỗ hai bên cùng sửa (đã lấy bản mới hơn)',
      if (failed > 0) '$failed bộ đẩy lỗi, sẽ thử lại lần sau',
    ];
    return parts.isEmpty ? 'Đã khớp, không có gì thay đổi.' : parts.join(' · ');
  }
}

class _Decision<T extends Object> {
  const _Decision({this.value, this.pull = false, this.push = false, this.conflict = false});

  /// The value both sides should end up with.
  final T? value;
  final bool pull;
  final bool push;
  final bool conflict;
}

/// Decides one field. [base] is the value right after the last sync.
///
/// * only one side changed since then -> that side wins (no clock needed);
/// * both changed to different values  -> the more recently edited side wins;
/// * one side is empty                 -> the other side fills it in.
_Decision<T> _merge<T extends Object>({
  required T? app,
  required T? notion,
  required T? base,
  required bool hasBase,
  required bool notionNewer,
}) {
  if (app == notion) return _Decision<T>(value: app);
  if (notion == null) return _Decision<T>(value: app, push: true);
  if (app == null) return _Decision<T>(value: notion, pull: true);

  if (hasBase) {
    final appChanged = app != base;
    final notionChanged = notion != base;
    if (notionChanged && !appChanged) return _Decision<T>(value: notion, pull: true);
    if (appChanged && !notionChanged) return _Decision<T>(value: app, push: true);
  }
  return notionNewer
      ? _Decision<T>(value: notion, pull: true, conflict: true)
      : _Decision<T>(value: app, push: true, conflict: true);
}

String _pageKey(String id) => id.replaceAll('-', '').toLowerCase();

/// Keeps the app and the Notion database in step, in both directions.
///
/// Synced fields: the chapter you're on, the reading Status and the link. For every
/// story linked to a Notion page it compares both sides against the snapshot
/// taken at the last sync, so a change made in Notion while the app was closed
/// is pulled, a change made in the app is pushed, and only a genuine
/// double edit needs the "newest wins" tie-break.
class NotionTwoWaySync {
  NotionTwoWaySync(this._ref);

  final Ref _ref;
  bool _running = false;
  DateTime? _lastFinished;

  bool get isRunning => _running;

  /// For automatic triggers (app start/resume, timer, after edits): does
  /// nothing if a sync just ran, or if Notion isn't connected.
  Future<NotionSyncResult?> syncIfDue({Duration minGap = const Duration(minutes: 2)}) async {
    final last = _lastFinished;
    if (_running || (last != null && DateTime.now().difference(last) < minGap)) return null;
    final config = await _ref.read(notionConfigStoreProvider).load();
    if (!config.isConfigured) return null;
    return sync();
  }

  Future<NotionSyncResult> sync() async {
    if (_running) {
      return NotionSyncResult(at: DateTime.now(), error: 'Đang đồng bộ, vui lòng đợi một chút.');
    }
    _running = true;
    try {
      final result = await _run();
      _ref.read(notionSyncLastResultProvider.notifier).state = result;
      return result;
    } catch (e) {
      final result = NotionSyncResult(at: DateTime.now(), error: 'Lỗi đồng bộ: $e');
      _ref.read(notionSyncLastResultProvider.notifier).state = result;
      return result;
    } finally {
      _running = false;
      _lastFinished = DateTime.now();
    }
  }

  Future<NotionSyncResult> _run() async {
    final started = DateTime.now();
    final configStore = _ref.read(notionConfigStoreProvider);
    var config = await configStore.load();
    if (!config.isConfigured) {
      return NotionSyncResult(
        at: started,
        error: 'Chưa kết nối Notion. Vào màn Đồng bộ Notion để nhập Token và Database ID.',
      );
    }
    final token = config.token!;
    final databaseId = config.databaseId!;
    final service = _ref.read(notionServiceProvider);
    final repo = _ref.read(storyRepositoryProvider);
    final baseStore = _ref.read(notionSyncBaseStoreProvider);

    List<NotionRow> rows;
    try {
      rows = await service.queryDatabase(token: token, databaseId: databaseId);
    } on NotionApiException catch (e) {
      return NotionSyncResult(
        at: started,
        error: e.statusCode == 401
            ? 'Token Notion không hợp lệ hoặc đã bị thu hồi.'
            : e.statusCode == 404
                ? 'Không tìm thấy database Notion. Kiểm tra Database ID và đã kết nối '
                    'integration vào database chưa (··· → Connections).'
                : 'Lỗi Notion (${e.statusCode}): ${e.message}',
      );
    }

    // Property types are needed to build a correct update payload.
    var types = config.propertyTypes;
    if (types.isEmpty) {
      try {
        types = await service.retrievePropertyTypes(token: token, databaseId: databaseId);
        config = config.copyWith(propertyTypes: types);
      } catch (_) {}
    }

    final mapping = config.fieldMapping;

    // Chưa có cột link thì đọc lại cấu trúc database, vẫn chưa có thì tạo.
    if (!types.containsKey(mapping.urlProp)) {
      try {
        types = await service.retrievePropertyTypes(token: token, databaseId: databaseId);
        if (!types.containsKey(mapping.urlProp)) {
          await service.createUrlProperty(
            token: token,
            databaseId: databaseId,
            name: mapping.urlProp,
          );
          types = {...types, mapping.urlProp: 'url'};
        }
        config = config.copyWith(propertyTypes: types);
      } catch (_) {
        // Không đủ quyền sửa database: vẫn đồng bộ các trường còn lại.
      }
    }
    final urlType = types[mapping.urlProp];
    final canPushUrl = urlType == 'url' || urlType == 'rich_text';

    final stories = await repo.getAll();
    final bases = await baseStore.load();

    // A Status text is only pushed if it's a real Notion Status option;
    // otherwise (e.g. a "Final status" label kept on the story) we'd create
    // junk options in your database.
    final knownStatuses = <String>{
      ...config.statusMapping.keys,
      for (final r in rows)
        if (r.text(mapping.statusProp) != null) r.text(mapping.statusProp)!,
    };

    final byPage = <String, Story>{
      for (final s in stories)
        if (s.notionPageId != null && s.notionPageId!.isNotEmpty) _pageKey(s.notionPageId!): s,
    };
    final byTitle = <String, Story>{};
    for (final s in stories) {
      if (s.notionPageId == null || s.notionPageId!.isEmpty) {
        byTitle.putIfAbsent(normalizeTitle(s.title), () => s);
      }
    }

    var pulled = 0, pushed = 0, created = 0, conflicts = 0, failed = 0;

    for (final row in rows) {
      final title = row.text(mapping.titleProp);
      if (title == null) continue;
      final category = row.text(mapping.categoryProp);
      if (config.includedCategories.isNotEmpty &&
          category != null &&
          !config.includedCategories.contains(category)) {
        continue;
      }

      final titleKey = normalizeTitle(title);
      final story = byPage[_pageKey(row.pageId)] ?? byTitle[titleKey];
      final notionChapter = row.number(mapping.chaptersProp)?.round();
      final notionStatus = row.text(mapping.statusProp);

      // ---- a Notion row the app doesn't have yet -> create it
      if (story == null) {
        final finalStatus = row.text(mapping.finalStatusProp);
        final label = notionStatus ?? finalStatus;
        final StoryStatus derived;
        if (notionStatus != null && config.statusMapping.containsKey(notionStatus)) {
          derived = config.statusMapping[notionStatus]!;
        } else if (finalStatus != null && config.finalStatusMapping.containsKey(finalStatus)) {
          derived = config.finalStatusMapping[finalStatus]!;
        } else if (label != null) {
          derived = guessStoryStatus(label);
        } else {
          derived = StoryStatus.planToRead;
        }
        final now = DateTime.now();
        final platform = row.text(mapping.platformProp);
        final fresh = Story(
          id: const Uuid().v4(),
          title: title,
          status: derived,
          customStatusLabel: label,
          currentChapter: notionChapter,
          lastReadChapter: notionChapter,
          rating: row.number(mapping.ratingProp),
          tags: row.multiText(mapping.genresProp),
          notes: [
            'Nhập từ Notion (Manhwa/Manhua Track).',
            if (category != null) 'Category: $category',
            if (platform != null) 'Platform: $platform',
            if (row.pageUrl.isNotEmpty) 'Notion page: ${row.pageUrl}',
          ].join('\n'),
          createdAt: now,
          updatedAt: now,
          notionPageId: row.pageId,
          sourceUrl: row.text(mapping.urlProp),
          sourceWebsite: Uri.tryParse(row.text(mapping.urlProp) ?? '')?.host,
        );
        await repo.upsert(fresh);
        bases[fresh.id] = NotionSyncBase(
          chapter: notionChapter,
          status: notionStatus,
          url: row.text(mapping.urlProp),
        );
        created++;
        continue;
      }
      byTitle.remove(titleKey);

      // ---- a story linked to this row -> merge field by field
      final base = bases[story.id];
      final hasBase = base != null;
      final notionNewer = row.lastEdited != null && row.lastEdited!.isAfter(story.updatedAt);

      final appChapter = story.lastReadChapter ?? story.currentChapter;
      final storyLabel = story.customStatusLabel?.trim();
      final appStatus =
          (storyLabel != null && storyLabel.isNotEmpty && knownStatuses.contains(storyLabel))
              ? storyLabel
              : null;

      final chapter = _merge<int>(
        app: appChapter,
        notion: notionChapter,
        base: base?.chapter,
        hasBase: hasBase,
        notionNewer: notionNewer,
      );
      final status = _merge<String>(
        app: appStatus,
        notion: notionStatus,
        base: base?.status,
        hasBase: hasBase,
        notionNewer: notionNewer,
      );
      if (chapter.conflict) conflicts++;
      if (status.conflict) conflicts++;

      // pull into the app
      var updated = story;
      var fieldsPulled = false;
      if (chapter.pull && chapter.value != null) {
        updated = updated.copyWith(currentChapter: chapter.value, lastReadChapter: chapter.value);
        fieldsPulled = true;
      }
      if (status.pull && status.value != null) {
        final s = status.value!;
        updated = updated.copyWith(
          customStatusLabel: s,
          status: config.statusMapping[s] ?? guessStoryStatus(s),
        );
        fieldsPulled = true;
      }
      // Link đọc: bên nào đổi sau lần đồng bộ trước thì lấy bên đó.
      final rawUrl = (story.sourceUrl ?? '').trim();
      final url = _merge<String>(
        app: rawUrl.isEmpty ? null : rawUrl,
        notion: row.text(mapping.urlProp),
        base: base?.url,
        hasBase: base?.url != null,
        notionNewer: notionNewer,
      );
      if (url.conflict) conflicts++;
      if (url.pull && url.value != null) {
        updated = updated.copyWith(
          sourceUrl: url.value,
          sourceWebsite: Uri.tryParse(url.value!)?.host,
        );
        fieldsPulled = true;
      }
      final needsLink = story.notionPageId == null || story.notionPageId!.isEmpty;
      if (needsLink) updated = updated.copyWith(notionPageId: row.pageId);
      if (fieldsPulled || needsLink) {
        await repo.upsert(updated);
        if (fieldsPulled) pulled++;
      }

      // push to Notion
      final properties = <String, dynamic>{};
      if (chapter.push && chapter.value != null) {
        properties[mapping.chaptersProp] = notionPropertyPayload(
          type: types[mapping.chaptersProp] ?? 'number',
          value: chapter.value,
        );
      }
      final statusType = types[mapping.statusProp];
      if (status.push && status.value != null && statusType != null) {
        properties[mapping.statusProp] = notionPropertyPayload(
          type: statusType,
          value: status.value,
        );
      }

      if (url.push && url.value != null && canPushUrl) {
        properties[mapping.urlProp] = notionPropertyPayload(type: urlType!, value: url.value);
      }

      var pushOk = true;
      if (properties.isNotEmpty) {
        try {
          await service.updatePageProperties(
            token: token,
            pageId: row.pageId,
            properties: properties,
          );
          pushed++;
          // Notion allows ~3 requests/second.
          await Future<void>.delayed(const Duration(milliseconds: 350));
        } catch (_) {
          failed++;
          pushOk = false;
        }
      }

      // Remember what both sides agree on now (kept unchanged if the push
      // failed, so it is retried next time).
      if (pushOk) {
        bases[story.id] = NotionSyncBase(
          chapter: chapter.value,
          status: statusType == null && status.push ? base?.status : status.value,
          url: !canPushUrl && url.push ? base?.url : url.value,
        );
      }
    }

    await baseStore.save(bases);
    await configStore.save(config.copyWith(lastSyncedAt: DateTime.now()));

    return NotionSyncResult(
      at: started,
      pulled: pulled,
      pushed: pushed,
      created: created,
      conflicts: conflicts,
      failed: failed,
    );
  }
}

final notionSyncBaseStoreProvider = Provider<NotionSyncBaseStore>((ref) => NotionSyncBaseStore());

final notionTwoWaySyncProvider = Provider<NotionTwoWaySync>((ref) => NotionTwoWaySync(ref));

/// The outcome of the most recent sync, for the UI to show.
final notionSyncLastResultProvider = StateProvider<NotionSyncResult?>((ref) => null);