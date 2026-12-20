import '../models/enums.dart';

/// One row (page) from a queried Notion database, flattened into plain
/// Dart values keyed by the Notion property name (exactly as it appears
/// as a column title in Notion).
class NotionRow {
  NotionRow({
    required this.pageId,
    required this.pageUrl,
    required this.properties,
    this.lastEdited,
  });

  final String pageId;
  final String pageUrl;
  final Map<String, dynamic> properties;

  /// When the page was last edited in Notion (`last_edited_time`). Used to
  /// decide which side wins when both changed the same field.
  final DateTime? lastEdited;

  String? text(String key) {
    final v = properties[key];
    if (v == null) return null;
    if (v is String) return v.trim().isEmpty ? null : v.trim();
    if (v is num) return v.toString();
    return null;
  }

  List<String> multiText(String key) {
    final v = properties[key];
    if (v is List) {
      return v.whereType<String>().map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }
    if (v is String && v.trim().isNotEmpty) return [v.trim()];
    return const [];
  }

  double? number(String key) {
    final v = properties[key];
    if (v is num) return v.toDouble();
    if (v is String) {
      // Falls back to counting star characters for a "★★★☆☆"-style select value.
      final starCount = '★'.allMatches(v).length;
      if (starCount > 0) return starCount.toDouble();
      return double.tryParse(v.trim());
    }
    return null;
  }
}

/// Which Notion column (by exact title) maps to which piece of data.
/// Defaults are pre-filled to match the user's "Manhwa/Manhua Track" template.
class NotionFieldMapping {
  const NotionFieldMapping({
    this.titleProp = 'Title',
    this.statusProp = 'Status',
    this.finalStatusProp = 'Final status',
    this.categoryProp = 'Category',
    this.chaptersProp = 'Chapters',
    this.genresProp = 'Genres',
    this.platformProp = 'Platform',
    this.ratingProp = 'Valuation',
    this.urlProp = 'URL',
  });

  final String titleProp;
  final String statusProp;
  final String finalStatusProp;
  final String categoryProp;
  final String chaptersProp;
  final String genresProp;
  final String platformProp;
  final String ratingProp;
  /// Cột kiểu URL chứa link đọc truyện.
  final String urlProp;

  Map<String, dynamic> toJson() => {
        'titleProp': titleProp,
        'statusProp': statusProp,
        'finalStatusProp': finalStatusProp,
        'categoryProp': categoryProp,
        'chaptersProp': chaptersProp,
        'genresProp': genresProp,
        'platformProp': platformProp,
        'ratingProp': ratingProp,
        'urlProp': urlProp,
      };

  factory NotionFieldMapping.fromJson(Map<String, dynamic> json) {
    const d = NotionFieldMapping();
    return NotionFieldMapping(
      titleProp: json['titleProp'] as String? ?? d.titleProp,
      statusProp: json['statusProp'] as String? ?? d.statusProp,
      finalStatusProp: json['finalStatusProp'] as String? ?? d.finalStatusProp,
      categoryProp: json['categoryProp'] as String? ?? d.categoryProp,
      chaptersProp: json['chaptersProp'] as String? ?? d.chaptersProp,
      genresProp: json['genresProp'] as String? ?? d.genresProp,
      platformProp: json['platformProp'] as String? ?? d.platformProp,
      ratingProp: json['ratingProp'] as String? ?? d.ratingProp,
      urlProp: json['urlProp'] as String? ?? d.urlProp,
    );
  }

  NotionFieldMapping copyWith({
    String? titleProp,
    String? statusProp,
    String? finalStatusProp,
    String? categoryProp,
    String? chaptersProp,
    String? genresProp,
    String? platformProp,
    String? ratingProp,
    String? urlProp,
  }) {
    return NotionFieldMapping(
      titleProp: titleProp ?? this.titleProp,
      statusProp: statusProp ?? this.statusProp,
      finalStatusProp: finalStatusProp ?? this.finalStatusProp,
      categoryProp: categoryProp ?? this.categoryProp,
      chaptersProp: chaptersProp ?? this.chaptersProp,
      genresProp: genresProp ?? this.genresProp,
      platformProp: platformProp ?? this.platformProp,
      ratingProp: ratingProp ?? this.ratingProp,
      urlProp: urlProp ?? this.urlProp,
    );
  }
}

/// Best-guess mapping from the user's own Notion "Status" column values
/// to the app's [StoryStatus]. Editable later from the sync screen.
const kDefaultStatusMapping = <String, StoryStatus>{
  'Ongoing': StoryStatus.reading,
  'Chờ chap mới': StoryStatus.reading,
  'Completed': StoryStatus.completed,
  'Not started': StoryStatus.planToRead,
  "I'll watch later": StoryStatus.planToRead,
  'Drop': StoryStatus.dropped,
};

/// Same, but for the "Final status" column, which the user described as
/// the primary/authoritative status of a series.
const kDefaultFinalStatusMapping = <String, StoryStatus>{
  'Continue': StoryStatus.reading,
  'Ongoing sidestories': StoryStatus.reading,
  'Completed (Main story)': StoryStatus.completed,
  'Fully completed': StoryStatus.completed,
  'Hiatus': StoryStatus.onHold,
  'Unknown': StoryStatus.onHold,
  'Drop': StoryStatus.dropped,
};

class NotionConfig {
  const NotionConfig({
    this.token,
    this.databaseId,
    this.fieldMapping = const NotionFieldMapping(),
    this.statusMapping = kDefaultStatusMapping,
    this.finalStatusMapping = kDefaultFinalStatusMapping,
    this.includedCategories = const {'Manga'},
    this.lastSyncedAt,
    this.propertyTypes = const {},
    this.workspaceName,
    this.databaseTitle,
  });

  final String? token;
  final String? databaseId;
  /// Tên workspace Notion đã kết nối (chỉ để hiển thị).
  final String? workspaceName;
  /// Tên database đã chọn (chỉ để hiển thị).
  final String? databaseTitle;
  final NotionFieldMapping fieldMapping;
  final Map<String, StoryStatus> statusMapping;
  final Map<String, StoryStatus> finalStatusMapping;
  final Set<String> includedCategories;
  final DateTime? lastSyncedAt;
  /// Notion property name → type (`number`, `select`, `status`, ...).
  final Map<String, String> propertyTypes;

  bool get isConfigured => (token?.isNotEmpty ?? false) && (databaseId?.isNotEmpty ?? false);

  NotionConfig copyWith({
    String? token,
    bool clearToken = false,
    String? databaseId,
    String? databaseTitle,
    bool clearDatabase = false,
    String? workspaceName,
    NotionFieldMapping? fieldMapping,
    Map<String, StoryStatus>? statusMapping,
    Map<String, StoryStatus>? finalStatusMapping,
    Set<String>? includedCategories,
    DateTime? lastSyncedAt,
    Map<String, String>? propertyTypes,
  }) {
    return NotionConfig(
      token: clearToken ? null : (token ?? this.token),
      databaseId: clearDatabase ? null : (databaseId ?? this.databaseId),
      databaseTitle: clearDatabase ? null : (databaseTitle ?? this.databaseTitle),
      workspaceName: clearToken ? null : (workspaceName ?? this.workspaceName),
      fieldMapping: fieldMapping ?? this.fieldMapping,
      statusMapping: statusMapping ?? this.statusMapping,
      finalStatusMapping: finalStatusMapping ?? this.finalStatusMapping,
      includedCategories: includedCategories ?? this.includedCategories,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      propertyTypes: propertyTypes ?? this.propertyTypes,
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'databaseId': databaseId,
        'databaseTitle': databaseTitle,
        'workspaceName': workspaceName,
        'fieldMapping': fieldMapping.toJson(),
        'statusMapping': statusMapping.map((k, v) => MapEntry(k, v.name)),
        'finalStatusMapping': finalStatusMapping.map((k, v) => MapEntry(k, v.name)),
        'includedCategories': includedCategories.toList(),
        'lastSyncedAt': lastSyncedAt?.toIso8601String(),
        'propertyTypes': propertyTypes,
      };

  factory NotionConfig.fromJson(Map<String, dynamic> json) {
    StoryStatus parseStatus(String name) => StoryStatus.values.firstWhere(
          (s) => s.name == name,
          orElse: () => StoryStatus.planToRead,
        );
    final rawStatusMap = json['statusMapping'] as Map<String, dynamic>?;
    final rawFinalMap = json['finalStatusMapping'] as Map<String, dynamic>?;
    return NotionConfig(
      token: json['token'] as String?,
      databaseId: json['databaseId'] as String?,
      databaseTitle: json['databaseTitle'] as String?,
      workspaceName: json['workspaceName'] as String?,
      fieldMapping: json['fieldMapping'] is Map<String, dynamic>
          ? NotionFieldMapping.fromJson(json['fieldMapping'] as Map<String, dynamic>)
          : const NotionFieldMapping(),
      statusMapping: rawStatusMap == null
          ? kDefaultStatusMapping
          : rawStatusMap.map((k, v) => MapEntry(k, parseStatus(v as String))),
      finalStatusMapping: rawFinalMap == null
          ? kDefaultFinalStatusMapping
          : rawFinalMap.map((k, v) => MapEntry(k, parseStatus(v as String))),
      includedCategories:
          (json['includedCategories'] as List?)?.map((e) => e.toString()).toSet() ?? {'Manga'},
      lastSyncedAt:
          json['lastSyncedAt'] != null ? DateTime.tryParse(json['lastSyncedAt'] as String) : null,
      propertyTypes: (json['propertyTypes'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v.toString())) ??
          const {},
    );
  }
}

/// Một database mà người dùng đã cấp quyền cho app (kết quả của Notion search).
class NotionDatabaseInfo {
  const NotionDatabaseInfo({
    required this.id,
    required this.title,
    this.url,
    this.lastEdited,
    this.propertyNames = const [],
  });

  final String id;
  final String title;
  final String? url;
  final DateTime? lastEdited;
  final List<String> propertyNames;

  /// Số cột của mẫu "Manhwa/Manhua Track" mà database này có.
  int matchScore(NotionFieldMapping m) {
    final wanted = {
      m.titleProp,
      m.statusProp,
      m.finalStatusProp,
      m.categoryProp,
      m.chaptersProp,
      m.genresProp,
      m.platformProp,
      m.ratingProp,
    };
    return wanted.where(propertyNames.contains).length;
  }

  static const int mappingColumnCount = 8;
}

String? reverseNotionStatus({
  required StoryStatus status,
  required String? customLabel,
  required Map<String, StoryStatus> mapping,
}) {
  final label = customLabel?.trim();
  if (label != null && label.isNotEmpty && mapping.containsKey(label)) {
    return label;
  }
  for (final entry in mapping.entries) {
    if (entry.value == status) return entry.key;
  }
  return null;
}

Map<String, dynamic> notionPropertyPayload({
  required String type,
  required Object? value,
}) {
  if (value == null) return const {};
  switch (type) {
    case 'number':
      final n = value is num ? value : num.tryParse('$value');
      return n == null ? const {} : {'number': n};
    case 'select':
      return {'select': {'name': '$value'}};
    case 'status':
      return {'status': {'name': '$value'}};
    case 'rich_text':
      return {
        'rich_text': [
          {
            'type': 'text',
            'text': {'content': '$value'},
          }
        ],
      };
    case 'url':
      return {'url': '$value'};
    default:
      return const {};
  }
}