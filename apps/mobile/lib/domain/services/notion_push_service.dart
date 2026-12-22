import '../models/story.dart';
import '../notion/notion_models.dart';
import '../notion/notion_service.dart';

class NotionPushResult {
  const NotionPushResult({required this.ok, this.message});

  final bool ok;
  final String? message;
}

class NotionPushService {
  const NotionPushService(this._api);

  final NotionService _api;

  /// Xoá link đọc ở cột URL trên Notion (nếu có), để lần đồng bộ sau không kéo ngược về app.
  Future<void> clearUrl({required NotionConfig config, required Story story}) async {
    final pageId = story.notionPageId;
    if (!config.isConfigured || pageId == null || pageId.isEmpty) return;
    final urlProp = config.fieldMapping.urlProp;
    if (config.propertyTypes[urlProp] != 'url') return;
    try {
      await _api.updatePageProperties(
        token: config.token!,
        pageId: pageId,
        properties: {urlProp: {'url': null}},
      );
    } catch (_) {}
  }

  Future<NotionPushResult> pushStory({
    required NotionConfig config,
    required Story story,
  }) async {
    if (!config.isConfigured) {
      return const NotionPushResult(ok: false, message: 'Chưa kết nối Notion.');
    }
    final pageId = story.notionPageId;
    if (pageId == null || pageId.isEmpty) {
      return const NotionPushResult(
        ok: false,
        message: 'Truyện này chưa gắn với một hàng Notion. Hãy nhập lại từ Notion.',
      );
    }

    final mapping = config.fieldMapping;
    final types = config.propertyTypes;
    final properties = <String, dynamic>{};

    final chapter = story.lastReadChapter ?? story.currentChapter;
    if (chapter != null) {
      final type = types[mapping.chaptersProp] ?? 'number';
      properties.addAll({
        mapping.chaptersProp: notionPropertyPayload(type: type, value: chapter),
      });
    }

    final statusName = reverseNotionStatus(
      status: story.status,
      customLabel: story.customStatusLabel,
      mapping: config.statusMapping,
    );
    if (statusName != null) {
      final type = types[mapping.statusProp] ?? 'select';
      final payload = notionPropertyPayload(type: type, value: statusName);
      if (payload.isNotEmpty) {
        properties[mapping.statusProp] = payload;
      }
    }

    final url = (story.sourceUrl ?? '').trim();
    if (url.isNotEmpty && types[mapping.urlProp] == 'url') {
      properties[mapping.urlProp] = notionPropertyPayload(type: 'url', value: url);
    }

    properties.removeWhere((_, v) => v is Map && v.isEmpty);
    if (properties.isEmpty) {
      return const NotionPushResult(ok: false, message: 'Không có trường nào để cập nhật.');
    }

    try {
      await _api.updatePageProperties(
        token: config.token!,
        pageId: pageId,
        properties: properties,
      );
      return const NotionPushResult(ok: true, message: 'Đã cập nhật Notion.');
    } on NotionApiException catch (e) {
      return NotionPushResult(
        ok: false,
        message: 'Không đẩy được lên Notion (${e.statusCode}): ${e.message}',
      );
    } catch (e) {
      return NotionPushResult(ok: false, message: 'Không đẩy được lên Notion: $e');
    }
  }
}