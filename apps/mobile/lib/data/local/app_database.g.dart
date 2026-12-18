// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StoriesTable extends Stories with TableInfo<$StoriesTable, StoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alternativeTitlesJsonMeta =
      const VerificationMeta('alternativeTitlesJson');
  @override
  late final GeneratedColumn<String> alternativeTitlesJson =
      GeneratedColumn<String>(
        'alternative_titles_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _coverMeta = const VerificationMeta('cover');
  @override
  late final GeneratedColumn<String> cover = GeneratedColumn<String>(
    'cover',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('planToRead'),
  );
  static const VerificationMeta _customStatusLabelMeta = const VerificationMeta(
    'customStatusLabel',
  );
  @override
  late final GeneratedColumn<String> customStatusLabel =
      GeneratedColumn<String>(
        'custom_status_label',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _notionPageIdMeta = const VerificationMeta(
    'notionPageId',
  );
  @override
  late final GeneratedColumn<String> notionPageId = GeneratedColumn<String>(
    'notion_page_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalChaptersMeta = const VerificationMeta(
    'totalChapters',
  );
  @override
  late final GeneratedColumn<int> totalChapters = GeneratedColumn<int>(
    'total_chapters',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentChapterMeta = const VerificationMeta(
    'currentChapter',
  );
  @override
  late final GeneratedColumn<int> currentChapter = GeneratedColumn<int>(
    'current_chapter',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReadChapterMeta = const VerificationMeta(
    'lastReadChapter',
  );
  @override
  late final GeneratedColumn<int> lastReadChapter = GeneratedColumn<int>(
    'last_read_chapter',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReadAtMeta = const VerificationMeta(
    'lastReadAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReadAt = GeneratedColumn<DateTime>(
    'last_read_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<double> rating = GeneratedColumn<double>(
    'rating',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceWebsiteMeta = const VerificationMeta(
    'sourceWebsite',
  );
  @override
  late final GeneratedColumn<String> sourceWebsite = GeneratedColumn<String>(
    'source_website',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readingProgressMeta = const VerificationMeta(
    'readingProgress',
  );
  @override
  late final GeneratedColumn<double> readingProgress = GeneratedColumn<double>(
    'reading_progress',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _perStoryDailyLimitMeta =
      const VerificationMeta('perStoryDailyLimit');
  @override
  late final GeneratedColumn<int> perStoryDailyLimit = GeneratedColumn<int>(
    'per_story_daily_limit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    alternativeTitlesJson,
    cover,
    author,
    artist,
    status,
    customStatusLabel,
    notionPageId,
    totalChapters,
    currentChapter,
    lastReadChapter,
    lastReadAt,
    rating,
    tagsJson,
    notes,
    sourceWebsite,
    sourceUrl,
    readingProgress,
    favorite,
    createdAt,
    updatedAt,
    perStoryDailyLimit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stories';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('alternative_titles_json')) {
      context.handle(
        _alternativeTitlesJsonMeta,
        alternativeTitlesJson.isAcceptableOrUnknown(
          data['alternative_titles_json']!,
          _alternativeTitlesJsonMeta,
        ),
      );
    }
    if (data.containsKey('cover')) {
      context.handle(
        _coverMeta,
        cover.isAcceptableOrUnknown(data['cover']!, _coverMeta),
      );
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('custom_status_label')) {
      context.handle(
        _customStatusLabelMeta,
        customStatusLabel.isAcceptableOrUnknown(
          data['custom_status_label']!,
          _customStatusLabelMeta,
        ),
      );
    }
    if (data.containsKey('notion_page_id')) {
      context.handle(
        _notionPageIdMeta,
        notionPageId.isAcceptableOrUnknown(
          data['notion_page_id']!,
          _notionPageIdMeta,
        ),
      );
    }
    if (data.containsKey('total_chapters')) {
      context.handle(
        _totalChaptersMeta,
        totalChapters.isAcceptableOrUnknown(
          data['total_chapters']!,
          _totalChaptersMeta,
        ),
      );
    }
    if (data.containsKey('current_chapter')) {
      context.handle(
        _currentChapterMeta,
        currentChapter.isAcceptableOrUnknown(
          data['current_chapter']!,
          _currentChapterMeta,
        ),
      );
    }
    if (data.containsKey('last_read_chapter')) {
      context.handle(
        _lastReadChapterMeta,
        lastReadChapter.isAcceptableOrUnknown(
          data['last_read_chapter']!,
          _lastReadChapterMeta,
        ),
      );
    }
    if (data.containsKey('last_read_at')) {
      context.handle(
        _lastReadAtMeta,
        lastReadAt.isAcceptableOrUnknown(
          data['last_read_at']!,
          _lastReadAtMeta,
        ),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('source_website')) {
      context.handle(
        _sourceWebsiteMeta,
        sourceWebsite.isAcceptableOrUnknown(
          data['source_website']!,
          _sourceWebsiteMeta,
        ),
      );
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('reading_progress')) {
      context.handle(
        _readingProgressMeta,
        readingProgress.isAcceptableOrUnknown(
          data['reading_progress']!,
          _readingProgressMeta,
        ),
      );
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('per_story_daily_limit')) {
      context.handle(
        _perStoryDailyLimitMeta,
        perStoryDailyLimit.isAcceptableOrUnknown(
          data['per_story_daily_limit']!,
          _perStoryDailyLimitMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      alternativeTitlesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alternative_titles_json'],
      )!,
      cover: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover'],
      ),
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      customStatusLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_status_label'],
      ),
      notionPageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notion_page_id'],
      ),
      totalChapters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_chapters'],
      ),
      currentChapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_chapter'],
      ),
      lastReadChapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_read_chapter'],
      ),
      lastReadAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_read_at'],
      ),
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rating'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      sourceWebsite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_website'],
      ),
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      readingProgress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reading_progress'],
      ),
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      perStoryDailyLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}per_story_daily_limit'],
      ),
    );
  }

  @override
  $StoriesTable createAlias(String alias) {
    return $StoriesTable(attachedDatabase, alias);
  }
}

class StoryRow extends DataClass implements Insertable<StoryRow> {
  final String id;
  final String title;
  final String alternativeTitlesJson;
  final String? cover;
  final String? author;
  final String? artist;
  final String status;
  final String? customStatusLabel;
  final String? notionPageId;
  final int? totalChapters;
  final int? currentChapter;
  final int? lastReadChapter;
  final DateTime? lastReadAt;
  final double? rating;
  final String tagsJson;
  final String? notes;
  final String? sourceWebsite;
  final String? sourceUrl;
  final double? readingProgress;
  final bool favorite;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? perStoryDailyLimit;
  const StoryRow({
    required this.id,
    required this.title,
    required this.alternativeTitlesJson,
    this.cover,
    this.author,
    this.artist,
    required this.status,
    this.customStatusLabel,
    this.notionPageId,
    this.totalChapters,
    this.currentChapter,
    this.lastReadChapter,
    this.lastReadAt,
    this.rating,
    required this.tagsJson,
    this.notes,
    this.sourceWebsite,
    this.sourceUrl,
    this.readingProgress,
    required this.favorite,
    required this.createdAt,
    required this.updatedAt,
    this.perStoryDailyLimit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['alternative_titles_json'] = Variable<String>(alternativeTitlesJson);
    if (!nullToAbsent || cover != null) {
      map['cover'] = Variable<String>(cover);
    }
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || customStatusLabel != null) {
      map['custom_status_label'] = Variable<String>(customStatusLabel);
    }
    if (!nullToAbsent || notionPageId != null) {
      map['notion_page_id'] = Variable<String>(notionPageId);
    }
    if (!nullToAbsent || totalChapters != null) {
      map['total_chapters'] = Variable<int>(totalChapters);
    }
    if (!nullToAbsent || currentChapter != null) {
      map['current_chapter'] = Variable<int>(currentChapter);
    }
    if (!nullToAbsent || lastReadChapter != null) {
      map['last_read_chapter'] = Variable<int>(lastReadChapter);
    }
    if (!nullToAbsent || lastReadAt != null) {
      map['last_read_at'] = Variable<DateTime>(lastReadAt);
    }
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<double>(rating);
    }
    map['tags_json'] = Variable<String>(tagsJson);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || sourceWebsite != null) {
      map['source_website'] = Variable<String>(sourceWebsite);
    }
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || readingProgress != null) {
      map['reading_progress'] = Variable<double>(readingProgress);
    }
    map['favorite'] = Variable<bool>(favorite);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || perStoryDailyLimit != null) {
      map['per_story_daily_limit'] = Variable<int>(perStoryDailyLimit);
    }
    return map;
  }

  StoriesCompanion toCompanion(bool nullToAbsent) {
    return StoriesCompanion(
      id: Value(id),
      title: Value(title),
      alternativeTitlesJson: Value(alternativeTitlesJson),
      cover: cover == null && nullToAbsent
          ? const Value.absent()
          : Value(cover),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      artist: artist == null && nullToAbsent
          ? const Value.absent()
          : Value(artist),
      status: Value(status),
      customStatusLabel: customStatusLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(customStatusLabel),
      notionPageId: notionPageId == null && nullToAbsent
          ? const Value.absent()
          : Value(notionPageId),
      totalChapters: totalChapters == null && nullToAbsent
          ? const Value.absent()
          : Value(totalChapters),
      currentChapter: currentChapter == null && nullToAbsent
          ? const Value.absent()
          : Value(currentChapter),
      lastReadChapter: lastReadChapter == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadChapter),
      lastReadAt: lastReadAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadAt),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      tagsJson: Value(tagsJson),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      sourceWebsite: sourceWebsite == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceWebsite),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      readingProgress: readingProgress == null && nullToAbsent
          ? const Value.absent()
          : Value(readingProgress),
      favorite: Value(favorite),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      perStoryDailyLimit: perStoryDailyLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(perStoryDailyLimit),
    );
  }

  factory StoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      alternativeTitlesJson: serializer.fromJson<String>(
        json['alternativeTitlesJson'],
      ),
      cover: serializer.fromJson<String?>(json['cover']),
      author: serializer.fromJson<String?>(json['author']),
      artist: serializer.fromJson<String?>(json['artist']),
      status: serializer.fromJson<String>(json['status']),
      customStatusLabel: serializer.fromJson<String?>(
        json['customStatusLabel'],
      ),
      notionPageId: serializer.fromJson<String?>(json['notionPageId']),
      totalChapters: serializer.fromJson<int?>(json['totalChapters']),
      currentChapter: serializer.fromJson<int?>(json['currentChapter']),
      lastReadChapter: serializer.fromJson<int?>(json['lastReadChapter']),
      lastReadAt: serializer.fromJson<DateTime?>(json['lastReadAt']),
      rating: serializer.fromJson<double?>(json['rating']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      notes: serializer.fromJson<String?>(json['notes']),
      sourceWebsite: serializer.fromJson<String?>(json['sourceWebsite']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      readingProgress: serializer.fromJson<double?>(json['readingProgress']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      perStoryDailyLimit: serializer.fromJson<int?>(json['perStoryDailyLimit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'alternativeTitlesJson': serializer.toJson<String>(alternativeTitlesJson),
      'cover': serializer.toJson<String?>(cover),
      'author': serializer.toJson<String?>(author),
      'artist': serializer.toJson<String?>(artist),
      'status': serializer.toJson<String>(status),
      'customStatusLabel': serializer.toJson<String?>(customStatusLabel),
      'notionPageId': serializer.toJson<String?>(notionPageId),
      'totalChapters': serializer.toJson<int?>(totalChapters),
      'currentChapter': serializer.toJson<int?>(currentChapter),
      'lastReadChapter': serializer.toJson<int?>(lastReadChapter),
      'lastReadAt': serializer.toJson<DateTime?>(lastReadAt),
      'rating': serializer.toJson<double?>(rating),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'notes': serializer.toJson<String?>(notes),
      'sourceWebsite': serializer.toJson<String?>(sourceWebsite),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'readingProgress': serializer.toJson<double?>(readingProgress),
      'favorite': serializer.toJson<bool>(favorite),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'perStoryDailyLimit': serializer.toJson<int?>(perStoryDailyLimit),
    };
  }

  StoryRow copyWith({
    String? id,
    String? title,
    String? alternativeTitlesJson,
    Value<String?> cover = const Value.absent(),
    Value<String?> author = const Value.absent(),
    Value<String?> artist = const Value.absent(),
    String? status,
    Value<String?> customStatusLabel = const Value.absent(),
    Value<String?> notionPageId = const Value.absent(),
    Value<int?> totalChapters = const Value.absent(),
    Value<int?> currentChapter = const Value.absent(),
    Value<int?> lastReadChapter = const Value.absent(),
    Value<DateTime?> lastReadAt = const Value.absent(),
    Value<double?> rating = const Value.absent(),
    String? tagsJson,
    Value<String?> notes = const Value.absent(),
    Value<String?> sourceWebsite = const Value.absent(),
    Value<String?> sourceUrl = const Value.absent(),
    Value<double?> readingProgress = const Value.absent(),
    bool? favorite,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<int?> perStoryDailyLimit = const Value.absent(),
  }) => StoryRow(
    id: id ?? this.id,
    title: title ?? this.title,
    alternativeTitlesJson: alternativeTitlesJson ?? this.alternativeTitlesJson,
    cover: cover.present ? cover.value : this.cover,
    author: author.present ? author.value : this.author,
    artist: artist.present ? artist.value : this.artist,
    status: status ?? this.status,
    customStatusLabel: customStatusLabel.present
        ? customStatusLabel.value
        : this.customStatusLabel,
    notionPageId: notionPageId.present ? notionPageId.value : this.notionPageId,
    totalChapters: totalChapters.present
        ? totalChapters.value
        : this.totalChapters,
    currentChapter: currentChapter.present
        ? currentChapter.value
        : this.currentChapter,
    lastReadChapter: lastReadChapter.present
        ? lastReadChapter.value
        : this.lastReadChapter,
    lastReadAt: lastReadAt.present ? lastReadAt.value : this.lastReadAt,
    rating: rating.present ? rating.value : this.rating,
    tagsJson: tagsJson ?? this.tagsJson,
    notes: notes.present ? notes.value : this.notes,
    sourceWebsite: sourceWebsite.present
        ? sourceWebsite.value
        : this.sourceWebsite,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    readingProgress: readingProgress.present
        ? readingProgress.value
        : this.readingProgress,
    favorite: favorite ?? this.favorite,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    perStoryDailyLimit: perStoryDailyLimit.present
        ? perStoryDailyLimit.value
        : this.perStoryDailyLimit,
  );
  StoryRow copyWithCompanion(StoriesCompanion data) {
    return StoryRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      alternativeTitlesJson: data.alternativeTitlesJson.present
          ? data.alternativeTitlesJson.value
          : this.alternativeTitlesJson,
      cover: data.cover.present ? data.cover.value : this.cover,
      author: data.author.present ? data.author.value : this.author,
      artist: data.artist.present ? data.artist.value : this.artist,
      status: data.status.present ? data.status.value : this.status,
      customStatusLabel: data.customStatusLabel.present
          ? data.customStatusLabel.value
          : this.customStatusLabel,
      notionPageId: data.notionPageId.present
          ? data.notionPageId.value
          : this.notionPageId,
      totalChapters: data.totalChapters.present
          ? data.totalChapters.value
          : this.totalChapters,
      currentChapter: data.currentChapter.present
          ? data.currentChapter.value
          : this.currentChapter,
      lastReadChapter: data.lastReadChapter.present
          ? data.lastReadChapter.value
          : this.lastReadChapter,
      lastReadAt: data.lastReadAt.present
          ? data.lastReadAt.value
          : this.lastReadAt,
      rating: data.rating.present ? data.rating.value : this.rating,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      notes: data.notes.present ? data.notes.value : this.notes,
      sourceWebsite: data.sourceWebsite.present
          ? data.sourceWebsite.value
          : this.sourceWebsite,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      readingProgress: data.readingProgress.present
          ? data.readingProgress.value
          : this.readingProgress,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      perStoryDailyLimit: data.perStoryDailyLimit.present
          ? data.perStoryDailyLimit.value
          : this.perStoryDailyLimit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('alternativeTitlesJson: $alternativeTitlesJson, ')
          ..write('cover: $cover, ')
          ..write('author: $author, ')
          ..write('artist: $artist, ')
          ..write('status: $status, ')
          ..write('customStatusLabel: $customStatusLabel, ')
          ..write('notionPageId: $notionPageId, ')
          ..write('totalChapters: $totalChapters, ')
          ..write('currentChapter: $currentChapter, ')
          ..write('lastReadChapter: $lastReadChapter, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('rating: $rating, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('notes: $notes, ')
          ..write('sourceWebsite: $sourceWebsite, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('readingProgress: $readingProgress, ')
          ..write('favorite: $favorite, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('perStoryDailyLimit: $perStoryDailyLimit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    alternativeTitlesJson,
    cover,
    author,
    artist,
    status,
    customStatusLabel,
    notionPageId,
    totalChapters,
    currentChapter,
    lastReadChapter,
    lastReadAt,
    rating,
    tagsJson,
    notes,
    sourceWebsite,
    sourceUrl,
    readingProgress,
    favorite,
    createdAt,
    updatedAt,
    perStoryDailyLimit,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.alternativeTitlesJson == this.alternativeTitlesJson &&
          other.cover == this.cover &&
          other.author == this.author &&
          other.artist == this.artist &&
          other.status == this.status &&
          other.customStatusLabel == this.customStatusLabel &&
          other.notionPageId == this.notionPageId &&
          other.totalChapters == this.totalChapters &&
          other.currentChapter == this.currentChapter &&
          other.lastReadChapter == this.lastReadChapter &&
          other.lastReadAt == this.lastReadAt &&
          other.rating == this.rating &&
          other.tagsJson == this.tagsJson &&
          other.notes == this.notes &&
          other.sourceWebsite == this.sourceWebsite &&
          other.sourceUrl == this.sourceUrl &&
          other.readingProgress == this.readingProgress &&
          other.favorite == this.favorite &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.perStoryDailyLimit == this.perStoryDailyLimit);
}

class StoriesCompanion extends UpdateCompanion<StoryRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> alternativeTitlesJson;
  final Value<String?> cover;
  final Value<String?> author;
  final Value<String?> artist;
  final Value<String> status;
  final Value<String?> customStatusLabel;
  final Value<String?> notionPageId;
  final Value<int?> totalChapters;
  final Value<int?> currentChapter;
  final Value<int?> lastReadChapter;
  final Value<DateTime?> lastReadAt;
  final Value<double?> rating;
  final Value<String> tagsJson;
  final Value<String?> notes;
  final Value<String?> sourceWebsite;
  final Value<String?> sourceUrl;
  final Value<double?> readingProgress;
  final Value<bool> favorite;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int?> perStoryDailyLimit;
  final Value<int> rowid;
  const StoriesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.alternativeTitlesJson = const Value.absent(),
    this.cover = const Value.absent(),
    this.author = const Value.absent(),
    this.artist = const Value.absent(),
    this.status = const Value.absent(),
    this.customStatusLabel = const Value.absent(),
    this.notionPageId = const Value.absent(),
    this.totalChapters = const Value.absent(),
    this.currentChapter = const Value.absent(),
    this.lastReadChapter = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.notes = const Value.absent(),
    this.sourceWebsite = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.readingProgress = const Value.absent(),
    this.favorite = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.perStoryDailyLimit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoriesCompanion.insert({
    required String id,
    required String title,
    this.alternativeTitlesJson = const Value.absent(),
    this.cover = const Value.absent(),
    this.author = const Value.absent(),
    this.artist = const Value.absent(),
    this.status = const Value.absent(),
    this.customStatusLabel = const Value.absent(),
    this.notionPageId = const Value.absent(),
    this.totalChapters = const Value.absent(),
    this.currentChapter = const Value.absent(),
    this.lastReadChapter = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.notes = const Value.absent(),
    this.sourceWebsite = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.readingProgress = const Value.absent(),
    this.favorite = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.perStoryDailyLimit = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<StoryRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? alternativeTitlesJson,
    Expression<String>? cover,
    Expression<String>? author,
    Expression<String>? artist,
    Expression<String>? status,
    Expression<String>? customStatusLabel,
    Expression<String>? notionPageId,
    Expression<int>? totalChapters,
    Expression<int>? currentChapter,
    Expression<int>? lastReadChapter,
    Expression<DateTime>? lastReadAt,
    Expression<double>? rating,
    Expression<String>? tagsJson,
    Expression<String>? notes,
    Expression<String>? sourceWebsite,
    Expression<String>? sourceUrl,
    Expression<double>? readingProgress,
    Expression<bool>? favorite,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? perStoryDailyLimit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (alternativeTitlesJson != null)
        'alternative_titles_json': alternativeTitlesJson,
      if (cover != null) 'cover': cover,
      if (author != null) 'author': author,
      if (artist != null) 'artist': artist,
      if (status != null) 'status': status,
      if (customStatusLabel != null) 'custom_status_label': customStatusLabel,
      if (notionPageId != null) 'notion_page_id': notionPageId,
      if (totalChapters != null) 'total_chapters': totalChapters,
      if (currentChapter != null) 'current_chapter': currentChapter,
      if (lastReadChapter != null) 'last_read_chapter': lastReadChapter,
      if (lastReadAt != null) 'last_read_at': lastReadAt,
      if (rating != null) 'rating': rating,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (notes != null) 'notes': notes,
      if (sourceWebsite != null) 'source_website': sourceWebsite,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (readingProgress != null) 'reading_progress': readingProgress,
      if (favorite != null) 'favorite': favorite,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (perStoryDailyLimit != null)
        'per_story_daily_limit': perStoryDailyLimit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? alternativeTitlesJson,
    Value<String?>? cover,
    Value<String?>? author,
    Value<String?>? artist,
    Value<String>? status,
    Value<String?>? customStatusLabel,
    Value<String?>? notionPageId,
    Value<int?>? totalChapters,
    Value<int?>? currentChapter,
    Value<int?>? lastReadChapter,
    Value<DateTime?>? lastReadAt,
    Value<double?>? rating,
    Value<String>? tagsJson,
    Value<String?>? notes,
    Value<String?>? sourceWebsite,
    Value<String?>? sourceUrl,
    Value<double?>? readingProgress,
    Value<bool>? favorite,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int?>? perStoryDailyLimit,
    Value<int>? rowid,
  }) {
    return StoriesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      alternativeTitlesJson:
          alternativeTitlesJson ?? this.alternativeTitlesJson,
      cover: cover ?? this.cover,
      author: author ?? this.author,
      artist: artist ?? this.artist,
      status: status ?? this.status,
      customStatusLabel: customStatusLabel ?? this.customStatusLabel,
      notionPageId: notionPageId ?? this.notionPageId,
      totalChapters: totalChapters ?? this.totalChapters,
      currentChapter: currentChapter ?? this.currentChapter,
      lastReadChapter: lastReadChapter ?? this.lastReadChapter,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      rating: rating ?? this.rating,
      tagsJson: tagsJson ?? this.tagsJson,
      notes: notes ?? this.notes,
      sourceWebsite: sourceWebsite ?? this.sourceWebsite,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      readingProgress: readingProgress ?? this.readingProgress,
      favorite: favorite ?? this.favorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      perStoryDailyLimit: perStoryDailyLimit ?? this.perStoryDailyLimit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (alternativeTitlesJson.present) {
      map['alternative_titles_json'] = Variable<String>(
        alternativeTitlesJson.value,
      );
    }
    if (cover.present) {
      map['cover'] = Variable<String>(cover.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (customStatusLabel.present) {
      map['custom_status_label'] = Variable<String>(customStatusLabel.value);
    }
    if (notionPageId.present) {
      map['notion_page_id'] = Variable<String>(notionPageId.value);
    }
    if (totalChapters.present) {
      map['total_chapters'] = Variable<int>(totalChapters.value);
    }
    if (currentChapter.present) {
      map['current_chapter'] = Variable<int>(currentChapter.value);
    }
    if (lastReadChapter.present) {
      map['last_read_chapter'] = Variable<int>(lastReadChapter.value);
    }
    if (lastReadAt.present) {
      map['last_read_at'] = Variable<DateTime>(lastReadAt.value);
    }
    if (rating.present) {
      map['rating'] = Variable<double>(rating.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (sourceWebsite.present) {
      map['source_website'] = Variable<String>(sourceWebsite.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (readingProgress.present) {
      map['reading_progress'] = Variable<double>(readingProgress.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (perStoryDailyLimit.present) {
      map['per_story_daily_limit'] = Variable<int>(perStoryDailyLimit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoriesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('alternativeTitlesJson: $alternativeTitlesJson, ')
          ..write('cover: $cover, ')
          ..write('author: $author, ')
          ..write('artist: $artist, ')
          ..write('status: $status, ')
          ..write('customStatusLabel: $customStatusLabel, ')
          ..write('notionPageId: $notionPageId, ')
          ..write('totalChapters: $totalChapters, ')
          ..write('currentChapter: $currentChapter, ')
          ..write('lastReadChapter: $lastReadChapter, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('rating: $rating, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('notes: $notes, ')
          ..write('sourceWebsite: $sourceWebsite, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('readingProgress: $readingProgress, ')
          ..write('favorite: $favorite, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('perStoryDailyLimit: $perStoryDailyLimit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChaptersTable extends Chapters
    with TableInfo<$ChaptersTable, ChapterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storyIdMeta = const VerificationMeta(
    'storyId',
  );
  @override
  late final GeneratedColumn<String> storyId = GeneratedColumn<String>(
    'story_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, storyId, number, title, url];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('story_id')) {
      context.handle(
        _storyIdMeta,
        storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChapterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
    );
  }

  @override
  $ChaptersTable createAlias(String alias) {
    return $ChaptersTable(attachedDatabase, alias);
  }
}

class ChapterRow extends DataClass implements Insertable<ChapterRow> {
  final String id;
  final String storyId;
  final int number;
  final String? title;
  final String? url;
  const ChapterRow({
    required this.id,
    required this.storyId,
    required this.number,
    this.title,
    this.url,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['story_id'] = Variable<String>(storyId);
    map['number'] = Variable<int>(number);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    return map;
  }

  ChaptersCompanion toCompanion(bool nullToAbsent) {
    return ChaptersCompanion(
      id: Value(id),
      storyId: Value(storyId),
      number: Value(number),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
    );
  }

  factory ChapterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterRow(
      id: serializer.fromJson<String>(json['id']),
      storyId: serializer.fromJson<String>(json['storyId']),
      number: serializer.fromJson<int>(json['number']),
      title: serializer.fromJson<String?>(json['title']),
      url: serializer.fromJson<String?>(json['url']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storyId': serializer.toJson<String>(storyId),
      'number': serializer.toJson<int>(number),
      'title': serializer.toJson<String?>(title),
      'url': serializer.toJson<String?>(url),
    };
  }

  ChapterRow copyWith({
    String? id,
    String? storyId,
    int? number,
    Value<String?> title = const Value.absent(),
    Value<String?> url = const Value.absent(),
  }) => ChapterRow(
    id: id ?? this.id,
    storyId: storyId ?? this.storyId,
    number: number ?? this.number,
    title: title.present ? title.value : this.title,
    url: url.present ? url.value : this.url,
  );
  ChapterRow copyWithCompanion(ChaptersCompanion data) {
    return ChapterRow(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      number: data.number.present ? data.number.value : this.number,
      title: data.title.present ? data.title.value : this.title,
      url: data.url.present ? data.url.value : this.url,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterRow(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('url: $url')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, storyId, number, title, url);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterRow &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.number == this.number &&
          other.title == this.title &&
          other.url == this.url);
}

class ChaptersCompanion extends UpdateCompanion<ChapterRow> {
  final Value<String> id;
  final Value<String> storyId;
  final Value<int> number;
  final Value<String?> title;
  final Value<String?> url;
  final Value<int> rowid;
  const ChaptersCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.number = const Value.absent(),
    this.title = const Value.absent(),
    this.url = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChaptersCompanion.insert({
    required String id,
    required String storyId,
    required int number,
    this.title = const Value.absent(),
    this.url = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storyId = Value(storyId),
       number = Value(number);
  static Insertable<ChapterRow> custom({
    Expression<String>? id,
    Expression<String>? storyId,
    Expression<int>? number,
    Expression<String>? title,
    Expression<String>? url,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (number != null) 'number': number,
      if (title != null) 'title': title,
      if (url != null) 'url': url,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChaptersCompanion copyWith({
    Value<String>? id,
    Value<String>? storyId,
    Value<int>? number,
    Value<String?>? title,
    Value<String?>? url,
    Value<int>? rowid,
  }) {
    return ChaptersCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      number: number ?? this.number,
      title: title ?? this.title,
      url: url ?? this.url,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<String>(storyId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingSessionsTable extends ReadingSessions
    with TableInfo<$ReadingSessionsTable, ReadingSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _storyIdMeta = const VerificationMeta(
    'storyId',
  );
  @override
  late final GeneratedColumn<String> storyId = GeneratedColumn<String>(
    'story_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
    'chapter',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceMeta = const VerificationMeta('device');
  @override
  late final GeneratedColumn<String> device = GeneratedColumn<String>(
    'device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeenAt = GeneratedColumn<DateTime>(
    'last_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    storyId,
    chapter,
    url,
    device,
    startedAt,
    lastSeenAt,
    completed,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('story_id')) {
      context.handle(
        _storyIdMeta,
        storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('device')) {
      context.handle(
        _deviceMeta,
        device.isAcceptableOrUnknown(data['device']!, _deviceMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      storyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_id'],
      )!,
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter'],
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      device: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen_at'],
      )!,
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $ReadingSessionsTable createAlias(String alias) {
    return $ReadingSessionsTable(attachedDatabase, alias);
  }
}

class ReadingSessionRow extends DataClass
    implements Insertable<ReadingSessionRow> {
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
  const ReadingSessionRow({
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
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['story_id'] = Variable<String>(storyId);
    if (!nullToAbsent || chapter != null) {
      map['chapter'] = Variable<int>(chapter);
    }
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    map['device'] = Variable<String>(device);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['last_seen_at'] = Variable<DateTime>(lastSeenAt);
    map['completed'] = Variable<bool>(completed);
    map['source'] = Variable<String>(source);
    return map;
  }

  ReadingSessionsCompanion toCompanion(bool nullToAbsent) {
    return ReadingSessionsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      storyId: Value(storyId),
      chapter: chapter == null && nullToAbsent
          ? const Value.absent()
          : Value(chapter),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      device: Value(device),
      startedAt: Value(startedAt),
      lastSeenAt: Value(lastSeenAt),
      completed: Value(completed),
      source: Value(source),
    );
  }

  factory ReadingSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingSessionRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      storyId: serializer.fromJson<String>(json['storyId']),
      chapter: serializer.fromJson<int?>(json['chapter']),
      url: serializer.fromJson<String?>(json['url']),
      device: serializer.fromJson<String>(json['device']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      lastSeenAt: serializer.fromJson<DateTime>(json['lastSeenAt']),
      completed: serializer.fromJson<bool>(json['completed']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'storyId': serializer.toJson<String>(storyId),
      'chapter': serializer.toJson<int?>(chapter),
      'url': serializer.toJson<String?>(url),
      'device': serializer.toJson<String>(device),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'lastSeenAt': serializer.toJson<DateTime>(lastSeenAt),
      'completed': serializer.toJson<bool>(completed),
      'source': serializer.toJson<String>(source),
    };
  }

  ReadingSessionRow copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? storyId,
    Value<int?> chapter = const Value.absent(),
    Value<String?> url = const Value.absent(),
    String? device,
    DateTime? startedAt,
    DateTime? lastSeenAt,
    bool? completed,
    String? source,
  }) => ReadingSessionRow(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    storyId: storyId ?? this.storyId,
    chapter: chapter.present ? chapter.value : this.chapter,
    url: url.present ? url.value : this.url,
    device: device ?? this.device,
    startedAt: startedAt ?? this.startedAt,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    completed: completed ?? this.completed,
    source: source ?? this.source,
  );
  ReadingSessionRow copyWithCompanion(ReadingSessionsCompanion data) {
    return ReadingSessionRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      url: data.url.present ? data.url.value : this.url,
      device: data.device.present ? data.device.value : this.device,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
      completed: data.completed.present ? data.completed.value : this.completed,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSessionRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('storyId: $storyId, ')
          ..write('chapter: $chapter, ')
          ..write('url: $url, ')
          ..write('device: $device, ')
          ..write('startedAt: $startedAt, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('completed: $completed, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    storyId,
    chapter,
    url,
    device,
    startedAt,
    lastSeenAt,
    completed,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingSessionRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.storyId == this.storyId &&
          other.chapter == this.chapter &&
          other.url == this.url &&
          other.device == this.device &&
          other.startedAt == this.startedAt &&
          other.lastSeenAt == this.lastSeenAt &&
          other.completed == this.completed &&
          other.source == this.source);
}

class ReadingSessionsCompanion extends UpdateCompanion<ReadingSessionRow> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> storyId;
  final Value<int?> chapter;
  final Value<String?> url;
  final Value<String> device;
  final Value<DateTime> startedAt;
  final Value<DateTime> lastSeenAt;
  final Value<bool> completed;
  final Value<String> source;
  final Value<int> rowid;
  const ReadingSessionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.storyId = const Value.absent(),
    this.chapter = const Value.absent(),
    this.url = const Value.absent(),
    this.device = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.completed = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingSessionsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String storyId,
    this.chapter = const Value.absent(),
    this.url = const Value.absent(),
    required String device,
    required DateTime startedAt,
    required DateTime lastSeenAt,
    this.completed = const Value.absent(),
    required String source,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storyId = Value(storyId),
       device = Value(device),
       startedAt = Value(startedAt),
       lastSeenAt = Value(lastSeenAt),
       source = Value(source);
  static Insertable<ReadingSessionRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? storyId,
    Expression<int>? chapter,
    Expression<String>? url,
    Expression<String>? device,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? lastSeenAt,
    Expression<bool>? completed,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (storyId != null) 'story_id': storyId,
      if (chapter != null) 'chapter': chapter,
      if (url != null) 'url': url,
      if (device != null) 'device': device,
      if (startedAt != null) 'started_at': startedAt,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (completed != null) 'completed': completed,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingSessionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? storyId,
    Value<int?>? chapter,
    Value<String?>? url,
    Value<String>? device,
    Value<DateTime>? startedAt,
    Value<DateTime>? lastSeenAt,
    Value<bool>? completed,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return ReadingSessionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      storyId: storyId ?? this.storyId,
      chapter: chapter ?? this.chapter,
      url: url ?? this.url,
      device: device ?? this.device,
      startedAt: startedAt ?? this.startedAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      completed: completed ?? this.completed,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<String>(storyId.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (device.present) {
      map['device'] = Variable<String>(device.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSessionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('storyId: $storyId, ')
          ..write('chapter: $chapter, ')
          ..write('url: $url, ')
          ..write('device: $device, ')
          ..write('startedAt: $startedAt, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('completed: $completed, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingHistoryTable extends ReadingHistory
    with TableInfo<$ReadingHistoryTable, ReadingHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storyIdMeta = const VerificationMeta(
    'storyId',
  );
  @override
  late final GeneratedColumn<String> storyId = GeneratedColumn<String>(
    'story_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
    'chapter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<DateTime> readAt = GeneratedColumn<DateTime>(
    'read_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storyId,
    chapter,
    readAt,
    source,
    url,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('story_id')) {
      context.handle(
        _storyIdMeta,
        storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterMeta);
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    } else if (isInserting) {
      context.missing(_readAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_id'],
      )!,
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter'],
      )!,
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}read_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
    );
  }

  @override
  $ReadingHistoryTable createAlias(String alias) {
    return $ReadingHistoryTable(attachedDatabase, alias);
  }
}

class ReadingHistoryRow extends DataClass
    implements Insertable<ReadingHistoryRow> {
  final String id;
  final String storyId;
  final int chapter;
  final DateTime readAt;
  final String source;
  final String? url;
  const ReadingHistoryRow({
    required this.id,
    required this.storyId,
    required this.chapter,
    required this.readAt,
    required this.source,
    this.url,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['story_id'] = Variable<String>(storyId);
    map['chapter'] = Variable<int>(chapter);
    map['read_at'] = Variable<DateTime>(readAt);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    return map;
  }

  ReadingHistoryCompanion toCompanion(bool nullToAbsent) {
    return ReadingHistoryCompanion(
      id: Value(id),
      storyId: Value(storyId),
      chapter: Value(chapter),
      readAt: Value(readAt),
      source: Value(source),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
    );
  }

  factory ReadingHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingHistoryRow(
      id: serializer.fromJson<String>(json['id']),
      storyId: serializer.fromJson<String>(json['storyId']),
      chapter: serializer.fromJson<int>(json['chapter']),
      readAt: serializer.fromJson<DateTime>(json['readAt']),
      source: serializer.fromJson<String>(json['source']),
      url: serializer.fromJson<String?>(json['url']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storyId': serializer.toJson<String>(storyId),
      'chapter': serializer.toJson<int>(chapter),
      'readAt': serializer.toJson<DateTime>(readAt),
      'source': serializer.toJson<String>(source),
      'url': serializer.toJson<String?>(url),
    };
  }

  ReadingHistoryRow copyWith({
    String? id,
    String? storyId,
    int? chapter,
    DateTime? readAt,
    String? source,
    Value<String?> url = const Value.absent(),
  }) => ReadingHistoryRow(
    id: id ?? this.id,
    storyId: storyId ?? this.storyId,
    chapter: chapter ?? this.chapter,
    readAt: readAt ?? this.readAt,
    source: source ?? this.source,
    url: url.present ? url.value : this.url,
  );
  ReadingHistoryRow copyWithCompanion(ReadingHistoryCompanion data) {
    return ReadingHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      source: data.source.present ? data.source.value : this.source,
      url: data.url.present ? data.url.value : this.url,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingHistoryRow(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('chapter: $chapter, ')
          ..write('readAt: $readAt, ')
          ..write('source: $source, ')
          ..write('url: $url')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, storyId, chapter, readAt, source, url);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingHistoryRow &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.chapter == this.chapter &&
          other.readAt == this.readAt &&
          other.source == this.source &&
          other.url == this.url);
}

class ReadingHistoryCompanion extends UpdateCompanion<ReadingHistoryRow> {
  final Value<String> id;
  final Value<String> storyId;
  final Value<int> chapter;
  final Value<DateTime> readAt;
  final Value<String> source;
  final Value<String?> url;
  final Value<int> rowid;
  const ReadingHistoryCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.chapter = const Value.absent(),
    this.readAt = const Value.absent(),
    this.source = const Value.absent(),
    this.url = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingHistoryCompanion.insert({
    required String id,
    required String storyId,
    required int chapter,
    required DateTime readAt,
    required String source,
    this.url = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storyId = Value(storyId),
       chapter = Value(chapter),
       readAt = Value(readAt),
       source = Value(source);
  static Insertable<ReadingHistoryRow> custom({
    Expression<String>? id,
    Expression<String>? storyId,
    Expression<int>? chapter,
    Expression<DateTime>? readAt,
    Expression<String>? source,
    Expression<String>? url,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (chapter != null) 'chapter': chapter,
      if (readAt != null) 'read_at': readAt,
      if (source != null) 'source': source,
      if (url != null) 'url': url,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? storyId,
    Value<int>? chapter,
    Value<DateTime>? readAt,
    Value<String>? source,
    Value<String?>? url,
    Value<int>? rowid,
  }) {
    return ReadingHistoryCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      chapter: chapter ?? this.chapter,
      readAt: readAt ?? this.readAt,
      source: source ?? this.source,
      url: url ?? this.url,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<String>(storyId.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<DateTime>(readAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingHistoryCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('chapter: $chapter, ')
          ..write('readAt: $readAt, ')
          ..write('source: $source, ')
          ..write('url: $url, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyLimitsTable extends DailyLimits
    with TableInfo<$DailyLimitsTable, DailyLimitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyLimitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storyIdMeta = const VerificationMeta(
    'storyId',
  );
  @override
  late final GeneratedColumn<String> storyId = GeneratedColumn<String>(
    'story_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterLimitMeta = const VerificationMeta(
    'chapterLimit',
  );
  @override
  late final GeneratedColumn<int> chapterLimit = GeneratedColumn<int>(
    'chapter_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, storyId, chapterLimit];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_limits';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyLimitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('story_id')) {
      context.handle(
        _storyIdMeta,
        storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta),
      );
    }
    if (data.containsKey('chapter_limit')) {
      context.handle(
        _chapterLimitMeta,
        chapterLimit.isAcceptableOrUnknown(
          data['chapter_limit']!,
          _chapterLimitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterLimitMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyLimitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyLimitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_id'],
      ),
      chapterLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_limit'],
      )!,
    );
  }

  @override
  $DailyLimitsTable createAlias(String alias) {
    return $DailyLimitsTable(attachedDatabase, alias);
  }
}

class DailyLimitRow extends DataClass implements Insertable<DailyLimitRow> {
  final String id;
  final String? storyId;
  final int chapterLimit;
  const DailyLimitRow({
    required this.id,
    this.storyId,
    required this.chapterLimit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || storyId != null) {
      map['story_id'] = Variable<String>(storyId);
    }
    map['chapter_limit'] = Variable<int>(chapterLimit);
    return map;
  }

  DailyLimitsCompanion toCompanion(bool nullToAbsent) {
    return DailyLimitsCompanion(
      id: Value(id),
      storyId: storyId == null && nullToAbsent
          ? const Value.absent()
          : Value(storyId),
      chapterLimit: Value(chapterLimit),
    );
  }

  factory DailyLimitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyLimitRow(
      id: serializer.fromJson<String>(json['id']),
      storyId: serializer.fromJson<String?>(json['storyId']),
      chapterLimit: serializer.fromJson<int>(json['chapterLimit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storyId': serializer.toJson<String?>(storyId),
      'chapterLimit': serializer.toJson<int>(chapterLimit),
    };
  }

  DailyLimitRow copyWith({
    String? id,
    Value<String?> storyId = const Value.absent(),
    int? chapterLimit,
  }) => DailyLimitRow(
    id: id ?? this.id,
    storyId: storyId.present ? storyId.value : this.storyId,
    chapterLimit: chapterLimit ?? this.chapterLimit,
  );
  DailyLimitRow copyWithCompanion(DailyLimitsCompanion data) {
    return DailyLimitRow(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      chapterLimit: data.chapterLimit.present
          ? data.chapterLimit.value
          : this.chapterLimit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyLimitRow(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('chapterLimit: $chapterLimit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, storyId, chapterLimit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyLimitRow &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.chapterLimit == this.chapterLimit);
}

class DailyLimitsCompanion extends UpdateCompanion<DailyLimitRow> {
  final Value<String> id;
  final Value<String?> storyId;
  final Value<int> chapterLimit;
  final Value<int> rowid;
  const DailyLimitsCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.chapterLimit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyLimitsCompanion.insert({
    required String id,
    this.storyId = const Value.absent(),
    required int chapterLimit,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       chapterLimit = Value(chapterLimit);
  static Insertable<DailyLimitRow> custom({
    Expression<String>? id,
    Expression<String>? storyId,
    Expression<int>? chapterLimit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (chapterLimit != null) 'chapter_limit': chapterLimit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyLimitsCompanion copyWith({
    Value<String>? id,
    Value<String?>? storyId,
    Value<int>? chapterLimit,
    Value<int>? rowid,
  }) {
    return DailyLimitsCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      chapterLimit: chapterLimit ?? this.chapterLimit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<String>(storyId.value);
    }
    if (chapterLimit.present) {
      map['chapter_limit'] = Variable<int>(chapterLimit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyLimitsCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('chapterLimit: $chapterLimit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyReadingRecordsTable extends DailyReadingRecords
    with TableInfo<$DailyReadingRecordsTable, DailyReadingRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyReadingRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chaptersReadMeta = const VerificationMeta(
    'chaptersRead',
  );
  @override
  late final GeneratedColumn<int> chaptersRead = GeneratedColumn<int>(
    'chapters_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _minutesReadMeta = const VerificationMeta(
    'minutesRead',
  );
  @override
  late final GeneratedColumn<int> minutesRead = GeneratedColumn<int>(
    'minutes_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _booksReadMeta = const VerificationMeta(
    'booksRead',
  );
  @override
  late final GeneratedColumn<int> booksRead = GeneratedColumn<int>(
    'books_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastBookMeta = const VerificationMeta(
    'lastBook',
  );
  @override
  late final GeneratedColumn<String> lastBook = GeneratedColumn<String>(
    'last_book',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastChapterMeta = const VerificationMeta(
    'lastChapter',
  );
  @override
  late final GeneratedColumn<int> lastChapter = GeneratedColumn<int>(
    'last_chapter',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    chaptersRead,
    minutesRead,
    booksRead,
    lastBook,
    lastChapter,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_reading_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyReadingRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('chapters_read')) {
      context.handle(
        _chaptersReadMeta,
        chaptersRead.isAcceptableOrUnknown(
          data['chapters_read']!,
          _chaptersReadMeta,
        ),
      );
    }
    if (data.containsKey('minutes_read')) {
      context.handle(
        _minutesReadMeta,
        minutesRead.isAcceptableOrUnknown(
          data['minutes_read']!,
          _minutesReadMeta,
        ),
      );
    }
    if (data.containsKey('books_read')) {
      context.handle(
        _booksReadMeta,
        booksRead.isAcceptableOrUnknown(data['books_read']!, _booksReadMeta),
      );
    }
    if (data.containsKey('last_book')) {
      context.handle(
        _lastBookMeta,
        lastBook.isAcceptableOrUnknown(data['last_book']!, _lastBookMeta),
      );
    }
    if (data.containsKey('last_chapter')) {
      context.handle(
        _lastChapterMeta,
        lastChapter.isAcceptableOrUnknown(
          data['last_chapter']!,
          _lastChapterMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  DailyReadingRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyReadingRecordRow(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      chaptersRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapters_read'],
      )!,
      minutesRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes_read'],
      )!,
      booksRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}books_read'],
      )!,
      lastBook: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_book'],
      ),
      lastChapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_chapter'],
      ),
    );
  }

  @override
  $DailyReadingRecordsTable createAlias(String alias) {
    return $DailyReadingRecordsTable(attachedDatabase, alias);
  }
}

class DailyReadingRecordRow extends DataClass
    implements Insertable<DailyReadingRecordRow> {
  final String date;
  final int chaptersRead;
  final int minutesRead;
  final int booksRead;
  final String? lastBook;
  final int? lastChapter;
  const DailyReadingRecordRow({
    required this.date,
    required this.chaptersRead,
    required this.minutesRead,
    required this.booksRead,
    this.lastBook,
    this.lastChapter,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['chapters_read'] = Variable<int>(chaptersRead);
    map['minutes_read'] = Variable<int>(minutesRead);
    map['books_read'] = Variable<int>(booksRead);
    if (!nullToAbsent || lastBook != null) {
      map['last_book'] = Variable<String>(lastBook);
    }
    if (!nullToAbsent || lastChapter != null) {
      map['last_chapter'] = Variable<int>(lastChapter);
    }
    return map;
  }

  DailyReadingRecordsCompanion toCompanion(bool nullToAbsent) {
    return DailyReadingRecordsCompanion(
      date: Value(date),
      chaptersRead: Value(chaptersRead),
      minutesRead: Value(minutesRead),
      booksRead: Value(booksRead),
      lastBook: lastBook == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBook),
      lastChapter: lastChapter == null && nullToAbsent
          ? const Value.absent()
          : Value(lastChapter),
    );
  }

  factory DailyReadingRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyReadingRecordRow(
      date: serializer.fromJson<String>(json['date']),
      chaptersRead: serializer.fromJson<int>(json['chaptersRead']),
      minutesRead: serializer.fromJson<int>(json['minutesRead']),
      booksRead: serializer.fromJson<int>(json['booksRead']),
      lastBook: serializer.fromJson<String?>(json['lastBook']),
      lastChapter: serializer.fromJson<int?>(json['lastChapter']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'chaptersRead': serializer.toJson<int>(chaptersRead),
      'minutesRead': serializer.toJson<int>(minutesRead),
      'booksRead': serializer.toJson<int>(booksRead),
      'lastBook': serializer.toJson<String?>(lastBook),
      'lastChapter': serializer.toJson<int?>(lastChapter),
    };
  }

  DailyReadingRecordRow copyWith({
    String? date,
    int? chaptersRead,
    int? minutesRead,
    int? booksRead,
    Value<String?> lastBook = const Value.absent(),
    Value<int?> lastChapter = const Value.absent(),
  }) => DailyReadingRecordRow(
    date: date ?? this.date,
    chaptersRead: chaptersRead ?? this.chaptersRead,
    minutesRead: minutesRead ?? this.minutesRead,
    booksRead: booksRead ?? this.booksRead,
    lastBook: lastBook.present ? lastBook.value : this.lastBook,
    lastChapter: lastChapter.present ? lastChapter.value : this.lastChapter,
  );
  DailyReadingRecordRow copyWithCompanion(DailyReadingRecordsCompanion data) {
    return DailyReadingRecordRow(
      date: data.date.present ? data.date.value : this.date,
      chaptersRead: data.chaptersRead.present
          ? data.chaptersRead.value
          : this.chaptersRead,
      minutesRead: data.minutesRead.present
          ? data.minutesRead.value
          : this.minutesRead,
      booksRead: data.booksRead.present ? data.booksRead.value : this.booksRead,
      lastBook: data.lastBook.present ? data.lastBook.value : this.lastBook,
      lastChapter: data.lastChapter.present
          ? data.lastChapter.value
          : this.lastChapter,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyReadingRecordRow(')
          ..write('date: $date, ')
          ..write('chaptersRead: $chaptersRead, ')
          ..write('minutesRead: $minutesRead, ')
          ..write('booksRead: $booksRead, ')
          ..write('lastBook: $lastBook, ')
          ..write('lastChapter: $lastChapter')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    date,
    chaptersRead,
    minutesRead,
    booksRead,
    lastBook,
    lastChapter,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyReadingRecordRow &&
          other.date == this.date &&
          other.chaptersRead == this.chaptersRead &&
          other.minutesRead == this.minutesRead &&
          other.booksRead == this.booksRead &&
          other.lastBook == this.lastBook &&
          other.lastChapter == this.lastChapter);
}

class DailyReadingRecordsCompanion
    extends UpdateCompanion<DailyReadingRecordRow> {
  final Value<String> date;
  final Value<int> chaptersRead;
  final Value<int> minutesRead;
  final Value<int> booksRead;
  final Value<String?> lastBook;
  final Value<int?> lastChapter;
  final Value<int> rowid;
  const DailyReadingRecordsCompanion({
    this.date = const Value.absent(),
    this.chaptersRead = const Value.absent(),
    this.minutesRead = const Value.absent(),
    this.booksRead = const Value.absent(),
    this.lastBook = const Value.absent(),
    this.lastChapter = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyReadingRecordsCompanion.insert({
    required String date,
    this.chaptersRead = const Value.absent(),
    this.minutesRead = const Value.absent(),
    this.booksRead = const Value.absent(),
    this.lastBook = const Value.absent(),
    this.lastChapter = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date);
  static Insertable<DailyReadingRecordRow> custom({
    Expression<String>? date,
    Expression<int>? chaptersRead,
    Expression<int>? minutesRead,
    Expression<int>? booksRead,
    Expression<String>? lastBook,
    Expression<int>? lastChapter,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (chaptersRead != null) 'chapters_read': chaptersRead,
      if (minutesRead != null) 'minutes_read': minutesRead,
      if (booksRead != null) 'books_read': booksRead,
      if (lastBook != null) 'last_book': lastBook,
      if (lastChapter != null) 'last_chapter': lastChapter,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyReadingRecordsCompanion copyWith({
    Value<String>? date,
    Value<int>? chaptersRead,
    Value<int>? minutesRead,
    Value<int>? booksRead,
    Value<String?>? lastBook,
    Value<int?>? lastChapter,
    Value<int>? rowid,
  }) {
    return DailyReadingRecordsCompanion(
      date: date ?? this.date,
      chaptersRead: chaptersRead ?? this.chaptersRead,
      minutesRead: minutesRead ?? this.minutesRead,
      booksRead: booksRead ?? this.booksRead,
      lastBook: lastBook ?? this.lastBook,
      lastChapter: lastChapter ?? this.lastChapter,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (chaptersRead.present) {
      map['chapters_read'] = Variable<int>(chaptersRead.value);
    }
    if (minutesRead.present) {
      map['minutes_read'] = Variable<int>(minutesRead.value);
    }
    if (booksRead.present) {
      map['books_read'] = Variable<int>(booksRead.value);
    }
    if (lastBook.present) {
      map['last_book'] = Variable<String>(lastBook.value);
    }
    if (lastChapter.present) {
      map['last_chapter'] = Variable<int>(lastChapter.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyReadingRecordsCompanion(')
          ..write('date: $date, ')
          ..write('chaptersRead: $chaptersRead, ')
          ..write('minutesRead: $minutesRead, ')
          ..write('booksRead: $booksRead, ')
          ..write('lastBook: $lastBook, ')
          ..write('lastChapter: $lastChapter, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CharactersTable extends Characters
    with TableInfo<$CharactersTable, CharacterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CharactersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storyIdMeta = const VerificationMeta(
    'storyId',
  );
  @override
  late final GeneratedColumn<String> storyId = GeneratedColumn<String>(
    'story_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstAppearanceMeta = const VerificationMeta(
    'firstAppearance',
  );
  @override
  late final GeneratedColumn<int> firstAppearance = GeneratedColumn<int>(
    'first_appearance',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _relationshipsMeta = const VerificationMeta(
    'relationships',
  );
  @override
  late final GeneratedColumn<String> relationships = GeneratedColumn<String>(
    'relationships',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importantEventsMeta = const VerificationMeta(
    'importantEvents',
  );
  @override
  late final GeneratedColumn<String> importantEvents = GeneratedColumn<String>(
    'important_events',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSeenChapterMeta = const VerificationMeta(
    'lastSeenChapter',
  );
  @override
  late final GeneratedColumn<int> lastSeenChapter = GeneratedColumn<int>(
    'last_seen_chapter',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personalityMeta = const VerificationMeta(
    'personality',
  );
  @override
  late final GeneratedColumn<String> personality = GeneratedColumn<String>(
    'personality',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<String> age = GeneratedColumn<String>(
    'age',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appearanceMeta = const VerificationMeta(
    'appearance',
  );
  @override
  late final GeneratedColumn<String> appearance = GeneratedColumn<String>(
    'appearance',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storyId,
    name,
    firstAppearance,
    relationships,
    importantEvents,
    lastSeenChapter,
    imageUrl,
    role,
    personality,
    description,
    age,
    appearance,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'characters';
  @override
  VerificationContext validateIntegrity(
    Insertable<CharacterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('story_id')) {
      context.handle(
        _storyIdMeta,
        storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('first_appearance')) {
      context.handle(
        _firstAppearanceMeta,
        firstAppearance.isAcceptableOrUnknown(
          data['first_appearance']!,
          _firstAppearanceMeta,
        ),
      );
    }
    if (data.containsKey('relationships')) {
      context.handle(
        _relationshipsMeta,
        relationships.isAcceptableOrUnknown(
          data['relationships']!,
          _relationshipsMeta,
        ),
      );
    }
    if (data.containsKey('important_events')) {
      context.handle(
        _importantEventsMeta,
        importantEvents.isAcceptableOrUnknown(
          data['important_events']!,
          _importantEventsMeta,
        ),
      );
    }
    if (data.containsKey('last_seen_chapter')) {
      context.handle(
        _lastSeenChapterMeta,
        lastSeenChapter.isAcceptableOrUnknown(
          data['last_seen_chapter']!,
          _lastSeenChapterMeta,
        ),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('personality')) {
      context.handle(
        _personalityMeta,
        personality.isAcceptableOrUnknown(
          data['personality']!,
          _personalityMeta,
        ),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    }
    if (data.containsKey('appearance')) {
      context.handle(
        _appearanceMeta,
        appearance.isAcceptableOrUnknown(data['appearance']!, _appearanceMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CharacterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CharacterRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      firstAppearance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_appearance'],
      ),
      relationships: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relationships'],
      ),
      importantEvents: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}important_events'],
      ),
      lastSeenChapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen_chapter'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      ),
      personality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}personality'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}age'],
      ),
      appearance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appearance'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $CharactersTable createAlias(String alias) {
    return $CharactersTable(attachedDatabase, alias);
  }
}

class CharacterRow extends DataClass implements Insertable<CharacterRow> {
  final String id;
  final String storyId;
  final String name;
  final int? firstAppearance;
  final String? relationships;
  final String? importantEvents;
  final int? lastSeenChapter;
  final String? imageUrl;
  final String? role;
  final String? personality;
  final String? description;
  final String? age;
  final String? appearance;
  final String? notes;
  const CharacterRow({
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
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['story_id'] = Variable<String>(storyId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || firstAppearance != null) {
      map['first_appearance'] = Variable<int>(firstAppearance);
    }
    if (!nullToAbsent || relationships != null) {
      map['relationships'] = Variable<String>(relationships);
    }
    if (!nullToAbsent || importantEvents != null) {
      map['important_events'] = Variable<String>(importantEvents);
    }
    if (!nullToAbsent || lastSeenChapter != null) {
      map['last_seen_chapter'] = Variable<int>(lastSeenChapter);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || role != null) {
      map['role'] = Variable<String>(role);
    }
    if (!nullToAbsent || personality != null) {
      map['personality'] = Variable<String>(personality);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || age != null) {
      map['age'] = Variable<String>(age);
    }
    if (!nullToAbsent || appearance != null) {
      map['appearance'] = Variable<String>(appearance);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  CharactersCompanion toCompanion(bool nullToAbsent) {
    return CharactersCompanion(
      id: Value(id),
      storyId: Value(storyId),
      name: Value(name),
      firstAppearance: firstAppearance == null && nullToAbsent
          ? const Value.absent()
          : Value(firstAppearance),
      relationships: relationships == null && nullToAbsent
          ? const Value.absent()
          : Value(relationships),
      importantEvents: importantEvents == null && nullToAbsent
          ? const Value.absent()
          : Value(importantEvents),
      lastSeenChapter: lastSeenChapter == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeenChapter),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      role: role == null && nullToAbsent ? const Value.absent() : Value(role),
      personality: personality == null && nullToAbsent
          ? const Value.absent()
          : Value(personality),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      age: age == null && nullToAbsent ? const Value.absent() : Value(age),
      appearance: appearance == null && nullToAbsent
          ? const Value.absent()
          : Value(appearance),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory CharacterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CharacterRow(
      id: serializer.fromJson<String>(json['id']),
      storyId: serializer.fromJson<String>(json['storyId']),
      name: serializer.fromJson<String>(json['name']),
      firstAppearance: serializer.fromJson<int?>(json['firstAppearance']),
      relationships: serializer.fromJson<String?>(json['relationships']),
      importantEvents: serializer.fromJson<String?>(json['importantEvents']),
      lastSeenChapter: serializer.fromJson<int?>(json['lastSeenChapter']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      role: serializer.fromJson<String?>(json['role']),
      personality: serializer.fromJson<String?>(json['personality']),
      description: serializer.fromJson<String?>(json['description']),
      age: serializer.fromJson<String?>(json['age']),
      appearance: serializer.fromJson<String?>(json['appearance']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storyId': serializer.toJson<String>(storyId),
      'name': serializer.toJson<String>(name),
      'firstAppearance': serializer.toJson<int?>(firstAppearance),
      'relationships': serializer.toJson<String?>(relationships),
      'importantEvents': serializer.toJson<String?>(importantEvents),
      'lastSeenChapter': serializer.toJson<int?>(lastSeenChapter),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'role': serializer.toJson<String?>(role),
      'personality': serializer.toJson<String?>(personality),
      'description': serializer.toJson<String?>(description),
      'age': serializer.toJson<String?>(age),
      'appearance': serializer.toJson<String?>(appearance),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  CharacterRow copyWith({
    String? id,
    String? storyId,
    String? name,
    Value<int?> firstAppearance = const Value.absent(),
    Value<String?> relationships = const Value.absent(),
    Value<String?> importantEvents = const Value.absent(),
    Value<int?> lastSeenChapter = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> role = const Value.absent(),
    Value<String?> personality = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> age = const Value.absent(),
    Value<String?> appearance = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => CharacterRow(
    id: id ?? this.id,
    storyId: storyId ?? this.storyId,
    name: name ?? this.name,
    firstAppearance: firstAppearance.present
        ? firstAppearance.value
        : this.firstAppearance,
    relationships: relationships.present
        ? relationships.value
        : this.relationships,
    importantEvents: importantEvents.present
        ? importantEvents.value
        : this.importantEvents,
    lastSeenChapter: lastSeenChapter.present
        ? lastSeenChapter.value
        : this.lastSeenChapter,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    role: role.present ? role.value : this.role,
    personality: personality.present ? personality.value : this.personality,
    description: description.present ? description.value : this.description,
    age: age.present ? age.value : this.age,
    appearance: appearance.present ? appearance.value : this.appearance,
    notes: notes.present ? notes.value : this.notes,
  );
  CharacterRow copyWithCompanion(CharactersCompanion data) {
    return CharacterRow(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      name: data.name.present ? data.name.value : this.name,
      firstAppearance: data.firstAppearance.present
          ? data.firstAppearance.value
          : this.firstAppearance,
      relationships: data.relationships.present
          ? data.relationships.value
          : this.relationships,
      importantEvents: data.importantEvents.present
          ? data.importantEvents.value
          : this.importantEvents,
      lastSeenChapter: data.lastSeenChapter.present
          ? data.lastSeenChapter.value
          : this.lastSeenChapter,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      role: data.role.present ? data.role.value : this.role,
      personality: data.personality.present
          ? data.personality.value
          : this.personality,
      description: data.description.present
          ? data.description.value
          : this.description,
      age: data.age.present ? data.age.value : this.age,
      appearance: data.appearance.present
          ? data.appearance.value
          : this.appearance,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CharacterRow(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('name: $name, ')
          ..write('firstAppearance: $firstAppearance, ')
          ..write('relationships: $relationships, ')
          ..write('importantEvents: $importantEvents, ')
          ..write('lastSeenChapter: $lastSeenChapter, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('role: $role, ')
          ..write('personality: $personality, ')
          ..write('description: $description, ')
          ..write('age: $age, ')
          ..write('appearance: $appearance, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storyId,
    name,
    firstAppearance,
    relationships,
    importantEvents,
    lastSeenChapter,
    imageUrl,
    role,
    personality,
    description,
    age,
    appearance,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CharacterRow &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.name == this.name &&
          other.firstAppearance == this.firstAppearance &&
          other.relationships == this.relationships &&
          other.importantEvents == this.importantEvents &&
          other.lastSeenChapter == this.lastSeenChapter &&
          other.imageUrl == this.imageUrl &&
          other.role == this.role &&
          other.personality == this.personality &&
          other.description == this.description &&
          other.age == this.age &&
          other.appearance == this.appearance &&
          other.notes == this.notes);
}

class CharactersCompanion extends UpdateCompanion<CharacterRow> {
  final Value<String> id;
  final Value<String> storyId;
  final Value<String> name;
  final Value<int?> firstAppearance;
  final Value<String?> relationships;
  final Value<String?> importantEvents;
  final Value<int?> lastSeenChapter;
  final Value<String?> imageUrl;
  final Value<String?> role;
  final Value<String?> personality;
  final Value<String?> description;
  final Value<String?> age;
  final Value<String?> appearance;
  final Value<String?> notes;
  final Value<int> rowid;
  const CharactersCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.name = const Value.absent(),
    this.firstAppearance = const Value.absent(),
    this.relationships = const Value.absent(),
    this.importantEvents = const Value.absent(),
    this.lastSeenChapter = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.role = const Value.absent(),
    this.personality = const Value.absent(),
    this.description = const Value.absent(),
    this.age = const Value.absent(),
    this.appearance = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CharactersCompanion.insert({
    required String id,
    required String storyId,
    required String name,
    this.firstAppearance = const Value.absent(),
    this.relationships = const Value.absent(),
    this.importantEvents = const Value.absent(),
    this.lastSeenChapter = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.role = const Value.absent(),
    this.personality = const Value.absent(),
    this.description = const Value.absent(),
    this.age = const Value.absent(),
    this.appearance = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storyId = Value(storyId),
       name = Value(name);
  static Insertable<CharacterRow> custom({
    Expression<String>? id,
    Expression<String>? storyId,
    Expression<String>? name,
    Expression<int>? firstAppearance,
    Expression<String>? relationships,
    Expression<String>? importantEvents,
    Expression<int>? lastSeenChapter,
    Expression<String>? imageUrl,
    Expression<String>? role,
    Expression<String>? personality,
    Expression<String>? description,
    Expression<String>? age,
    Expression<String>? appearance,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (name != null) 'name': name,
      if (firstAppearance != null) 'first_appearance': firstAppearance,
      if (relationships != null) 'relationships': relationships,
      if (importantEvents != null) 'important_events': importantEvents,
      if (lastSeenChapter != null) 'last_seen_chapter': lastSeenChapter,
      if (imageUrl != null) 'image_url': imageUrl,
      if (role != null) 'role': role,
      if (personality != null) 'personality': personality,
      if (description != null) 'description': description,
      if (age != null) 'age': age,
      if (appearance != null) 'appearance': appearance,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CharactersCompanion copyWith({
    Value<String>? id,
    Value<String>? storyId,
    Value<String>? name,
    Value<int?>? firstAppearance,
    Value<String?>? relationships,
    Value<String?>? importantEvents,
    Value<int?>? lastSeenChapter,
    Value<String?>? imageUrl,
    Value<String?>? role,
    Value<String?>? personality,
    Value<String?>? description,
    Value<String?>? age,
    Value<String?>? appearance,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return CharactersCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      name: name ?? this.name,
      firstAppearance: firstAppearance ?? this.firstAppearance,
      relationships: relationships ?? this.relationships,
      importantEvents: importantEvents ?? this.importantEvents,
      lastSeenChapter: lastSeenChapter ?? this.lastSeenChapter,
      imageUrl: imageUrl ?? this.imageUrl,
      role: role ?? this.role,
      personality: personality ?? this.personality,
      description: description ?? this.description,
      age: age ?? this.age,
      appearance: appearance ?? this.appearance,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<String>(storyId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (firstAppearance.present) {
      map['first_appearance'] = Variable<int>(firstAppearance.value);
    }
    if (relationships.present) {
      map['relationships'] = Variable<String>(relationships.value);
    }
    if (importantEvents.present) {
      map['important_events'] = Variable<String>(importantEvents.value);
    }
    if (lastSeenChapter.present) {
      map['last_seen_chapter'] = Variable<int>(lastSeenChapter.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (personality.present) {
      map['personality'] = Variable<String>(personality.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (age.present) {
      map['age'] = Variable<String>(age.value);
    }
    if (appearance.present) {
      map['appearance'] = Variable<String>(appearance.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CharactersCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('name: $name, ')
          ..write('firstAppearance: $firstAppearance, ')
          ..write('relationships: $relationships, ')
          ..write('importantEvents: $importantEvents, ')
          ..write('lastSeenChapter: $lastSeenChapter, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('role: $role, ')
          ..write('personality: $personality, ')
          ..write('description: $description, ')
          ..write('age: $age, ')
          ..write('appearance: $appearance, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CharacterEventsTable extends CharacterEvents
    with TableInfo<$CharacterEventsTable, CharacterEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CharacterEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _characterIdMeta = const VerificationMeta(
    'characterId',
  );
  @override
  late final GeneratedColumn<String> characterId = GeneratedColumn<String>(
    'character_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
    'chapter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('known'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    characterId,
    chapter,
    summary,
    kind,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'character_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<CharacterEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('character_id')) {
      context.handle(
        _characterIdMeta,
        characterId.isAcceptableOrUnknown(
          data['character_id']!,
          _characterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_characterIdMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CharacterEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CharacterEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      characterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character_id'],
      )!,
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $CharacterEventsTable createAlias(String alias) {
    return $CharacterEventsTable(attachedDatabase, alias);
  }
}

class CharacterEventRow extends DataClass
    implements Insertable<CharacterEventRow> {
  final String id;
  final String characterId;
  final int chapter;
  final String summary;
  final String kind;
  const CharacterEventRow({
    required this.id,
    required this.characterId,
    required this.chapter,
    required this.summary,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['character_id'] = Variable<String>(characterId);
    map['chapter'] = Variable<int>(chapter);
    map['summary'] = Variable<String>(summary);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  CharacterEventsCompanion toCompanion(bool nullToAbsent) {
    return CharacterEventsCompanion(
      id: Value(id),
      characterId: Value(characterId),
      chapter: Value(chapter),
      summary: Value(summary),
      kind: Value(kind),
    );
  }

  factory CharacterEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CharacterEventRow(
      id: serializer.fromJson<String>(json['id']),
      characterId: serializer.fromJson<String>(json['characterId']),
      chapter: serializer.fromJson<int>(json['chapter']),
      summary: serializer.fromJson<String>(json['summary']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'characterId': serializer.toJson<String>(characterId),
      'chapter': serializer.toJson<int>(chapter),
      'summary': serializer.toJson<String>(summary),
      'kind': serializer.toJson<String>(kind),
    };
  }

  CharacterEventRow copyWith({
    String? id,
    String? characterId,
    int? chapter,
    String? summary,
    String? kind,
  }) => CharacterEventRow(
    id: id ?? this.id,
    characterId: characterId ?? this.characterId,
    chapter: chapter ?? this.chapter,
    summary: summary ?? this.summary,
    kind: kind ?? this.kind,
  );
  CharacterEventRow copyWithCompanion(CharacterEventsCompanion data) {
    return CharacterEventRow(
      id: data.id.present ? data.id.value : this.id,
      characterId: data.characterId.present
          ? data.characterId.value
          : this.characterId,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      summary: data.summary.present ? data.summary.value : this.summary,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CharacterEventRow(')
          ..write('id: $id, ')
          ..write('characterId: $characterId, ')
          ..write('chapter: $chapter, ')
          ..write('summary: $summary, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, characterId, chapter, summary, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CharacterEventRow &&
          other.id == this.id &&
          other.characterId == this.characterId &&
          other.chapter == this.chapter &&
          other.summary == this.summary &&
          other.kind == this.kind);
}

class CharacterEventsCompanion extends UpdateCompanion<CharacterEventRow> {
  final Value<String> id;
  final Value<String> characterId;
  final Value<int> chapter;
  final Value<String> summary;
  final Value<String> kind;
  final Value<int> rowid;
  const CharacterEventsCompanion({
    this.id = const Value.absent(),
    this.characterId = const Value.absent(),
    this.chapter = const Value.absent(),
    this.summary = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CharacterEventsCompanion.insert({
    required String id,
    required String characterId,
    required int chapter,
    required String summary,
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       characterId = Value(characterId),
       chapter = Value(chapter),
       summary = Value(summary);
  static Insertable<CharacterEventRow> custom({
    Expression<String>? id,
    Expression<String>? characterId,
    Expression<int>? chapter,
    Expression<String>? summary,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (characterId != null) 'character_id': characterId,
      if (chapter != null) 'chapter': chapter,
      if (summary != null) 'summary': summary,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CharacterEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? characterId,
    Value<int>? chapter,
    Value<String>? summary,
    Value<String>? kind,
    Value<int>? rowid,
  }) {
    return CharacterEventsCompanion(
      id: id ?? this.id,
      characterId: characterId ?? this.characterId,
      chapter: chapter ?? this.chapter,
      summary: summary ?? this.summary,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (characterId.present) {
      map['character_id'] = Variable<String>(characterId.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CharacterEventsCompanion(')
          ..write('id: $id, ')
          ..write('characterId: $characterId, ')
          ..write('chapter: $chapter, ')
          ..write('summary: $summary, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, BookmarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storyIdMeta = const VerificationMeta(
    'storyId',
  );
  @override
  late final GeneratedColumn<String> storyId = GeneratedColumn<String>(
    'story_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
    'chapter',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _percentMeta = const VerificationMeta(
    'percent',
  );
  @override
  late final GeneratedColumn<int> percent = GeneratedColumn<int>(
    'percent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storyId,
    chapter,
    percent,
    note,
    url,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookmarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('story_id')) {
      context.handle(
        _storyIdMeta,
        storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    }
    if (data.containsKey('percent')) {
      context.handle(
        _percentMeta,
        percent.isAcceptableOrUnknown(data['percent']!, _percentMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookmarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookmarkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_id'],
      )!,
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter'],
      ),
      percent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}percent'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class BookmarkRow extends DataClass implements Insertable<BookmarkRow> {
  final String id;
  final String storyId;
  final int? chapter;
  final int percent;
  final String note;
  final String? url;
  final DateTime createdAt;
  const BookmarkRow({
    required this.id,
    required this.storyId,
    this.chapter,
    required this.percent,
    required this.note,
    this.url,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['story_id'] = Variable<String>(storyId);
    if (!nullToAbsent || chapter != null) {
      map['chapter'] = Variable<int>(chapter);
    }
    map['percent'] = Variable<int>(percent);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      storyId: Value(storyId),
      chapter: chapter == null && nullToAbsent
          ? const Value.absent()
          : Value(chapter),
      percent: Value(percent),
      note: Value(note),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      createdAt: Value(createdAt),
    );
  }

  factory BookmarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookmarkRow(
      id: serializer.fromJson<String>(json['id']),
      storyId: serializer.fromJson<String>(json['storyId']),
      chapter: serializer.fromJson<int?>(json['chapter']),
      percent: serializer.fromJson<int>(json['percent']),
      note: serializer.fromJson<String>(json['note']),
      url: serializer.fromJson<String?>(json['url']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storyId': serializer.toJson<String>(storyId),
      'chapter': serializer.toJson<int?>(chapter),
      'percent': serializer.toJson<int>(percent),
      'note': serializer.toJson<String>(note),
      'url': serializer.toJson<String?>(url),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BookmarkRow copyWith({
    String? id,
    String? storyId,
    Value<int?> chapter = const Value.absent(),
    int? percent,
    String? note,
    Value<String?> url = const Value.absent(),
    DateTime? createdAt,
  }) => BookmarkRow(
    id: id ?? this.id,
    storyId: storyId ?? this.storyId,
    chapter: chapter.present ? chapter.value : this.chapter,
    percent: percent ?? this.percent,
    note: note ?? this.note,
    url: url.present ? url.value : this.url,
    createdAt: createdAt ?? this.createdAt,
  );
  BookmarkRow copyWithCompanion(BookmarksCompanion data) {
    return BookmarkRow(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      percent: data.percent.present ? data.percent.value : this.percent,
      note: data.note.present ? data.note.value : this.note,
      url: data.url.present ? data.url.value : this.url,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkRow(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('chapter: $chapter, ')
          ..write('percent: $percent, ')
          ..write('note: $note, ')
          ..write('url: $url, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, storyId, chapter, percent, note, url, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookmarkRow &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.chapter == this.chapter &&
          other.percent == this.percent &&
          other.note == this.note &&
          other.url == this.url &&
          other.createdAt == this.createdAt);
}

class BookmarksCompanion extends UpdateCompanion<BookmarkRow> {
  final Value<String> id;
  final Value<String> storyId;
  final Value<int?> chapter;
  final Value<int> percent;
  final Value<String> note;
  final Value<String?> url;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.chapter = const Value.absent(),
    this.percent = const Value.absent(),
    this.note = const Value.absent(),
    this.url = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookmarksCompanion.insert({
    required String id,
    required String storyId,
    this.chapter = const Value.absent(),
    this.percent = const Value.absent(),
    this.note = const Value.absent(),
    this.url = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storyId = Value(storyId),
       createdAt = Value(createdAt);
  static Insertable<BookmarkRow> custom({
    Expression<String>? id,
    Expression<String>? storyId,
    Expression<int>? chapter,
    Expression<int>? percent,
    Expression<String>? note,
    Expression<String>? url,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (chapter != null) 'chapter': chapter,
      if (percent != null) 'percent': percent,
      if (note != null) 'note': note,
      if (url != null) 'url': url,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookmarksCompanion copyWith({
    Value<String>? id,
    Value<String>? storyId,
    Value<int?>? chapter,
    Value<int>? percent,
    Value<String>? note,
    Value<String?>? url,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      chapter: chapter ?? this.chapter,
      percent: percent ?? this.percent,
      note: note ?? this.note,
      url: url ?? this.url,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<String>(storyId.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (percent.present) {
      map['percent'] = Variable<int>(percent.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('chapter: $chapter, ')
          ..write('percent: $percent, ')
          ..write('note: $note, ')
          ..write('url: $url, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiSummariesTable extends AiSummaries
    with TableInfo<$AiSummariesTable, AiSummaryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiSummariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storyIdMeta = const VerificationMeta(
    'storyId',
  );
  @override
  late final GeneratedColumn<String> storyId = GeneratedColumn<String>(
    'story_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _upToChapterMeta = const VerificationMeta(
    'upToChapter',
  );
  @override
  late final GeneratedColumn<int> upToChapter = GeneratedColumn<int>(
    'up_to_chapter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storyId,
    upToChapter,
    body,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_summaries';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiSummaryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('story_id')) {
      context.handle(
        _storyIdMeta,
        storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('up_to_chapter')) {
      context.handle(
        _upToChapterMeta,
        upToChapter.isAcceptableOrUnknown(
          data['up_to_chapter']!,
          _upToChapterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_upToChapterMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiSummaryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiSummaryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_id'],
      )!,
      upToChapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}up_to_chapter'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AiSummariesTable createAlias(String alias) {
    return $AiSummariesTable(attachedDatabase, alias);
  }
}

class AiSummaryRow extends DataClass implements Insertable<AiSummaryRow> {
  final String id;
  final String storyId;
  final int upToChapter;
  final String body;
  final DateTime createdAt;
  const AiSummaryRow({
    required this.id,
    required this.storyId,
    required this.upToChapter,
    required this.body,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['story_id'] = Variable<String>(storyId);
    map['up_to_chapter'] = Variable<int>(upToChapter);
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AiSummariesCompanion toCompanion(bool nullToAbsent) {
    return AiSummariesCompanion(
      id: Value(id),
      storyId: Value(storyId),
      upToChapter: Value(upToChapter),
      body: Value(body),
      createdAt: Value(createdAt),
    );
  }

  factory AiSummaryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiSummaryRow(
      id: serializer.fromJson<String>(json['id']),
      storyId: serializer.fromJson<String>(json['storyId']),
      upToChapter: serializer.fromJson<int>(json['upToChapter']),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storyId': serializer.toJson<String>(storyId),
      'upToChapter': serializer.toJson<int>(upToChapter),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AiSummaryRow copyWith({
    String? id,
    String? storyId,
    int? upToChapter,
    String? body,
    DateTime? createdAt,
  }) => AiSummaryRow(
    id: id ?? this.id,
    storyId: storyId ?? this.storyId,
    upToChapter: upToChapter ?? this.upToChapter,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
  );
  AiSummaryRow copyWithCompanion(AiSummariesCompanion data) {
    return AiSummaryRow(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      upToChapter: data.upToChapter.present
          ? data.upToChapter.value
          : this.upToChapter,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiSummaryRow(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('upToChapter: $upToChapter, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, storyId, upToChapter, body, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiSummaryRow &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.upToChapter == this.upToChapter &&
          other.body == this.body &&
          other.createdAt == this.createdAt);
}

class AiSummariesCompanion extends UpdateCompanion<AiSummaryRow> {
  final Value<String> id;
  final Value<String> storyId;
  final Value<int> upToChapter;
  final Value<String> body;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AiSummariesCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.upToChapter = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiSummariesCompanion.insert({
    required String id,
    required String storyId,
    required int upToChapter,
    required String body,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storyId = Value(storyId),
       upToChapter = Value(upToChapter),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<AiSummaryRow> custom({
    Expression<String>? id,
    Expression<String>? storyId,
    Expression<int>? upToChapter,
    Expression<String>? body,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (upToChapter != null) 'up_to_chapter': upToChapter,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiSummariesCompanion copyWith({
    Value<String>? id,
    Value<String>? storyId,
    Value<int>? upToChapter,
    Value<String>? body,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AiSummariesCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      upToChapter: upToChapter ?? this.upToChapter,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<String>(storyId.value);
    }
    if (upToChapter.present) {
      map['up_to_chapter'] = Variable<int>(upToChapter.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiSummariesCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('upToChapter: $upToChapter, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingQueueTable extends ReadingQueue
    with TableInfo<$ReadingQueueTable, QueueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storyIdMeta = const VerificationMeta(
    'storyId',
  );
  @override
  late final GeneratedColumn<String> storyId = GeneratedColumn<String>(
    'story_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetChapterMeta = const VerificationMeta(
    'targetChapter',
  );
  @override
  late final GeneratedColumn<int> targetChapter = GeneratedColumn<int>(
    'target_chapter',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _forDateMeta = const VerificationMeta(
    'forDate',
  );
  @override
  late final GeneratedColumn<String> forDate = GeneratedColumn<String>(
    'for_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storyId,
    sortOrder,
    targetChapter,
    forDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<QueueRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('story_id')) {
      context.handle(
        _storyIdMeta,
        storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('target_chapter')) {
      context.handle(
        _targetChapterMeta,
        targetChapter.isAcceptableOrUnknown(
          data['target_chapter']!,
          _targetChapterMeta,
        ),
      );
    }
    if (data.containsKey('for_date')) {
      context.handle(
        _forDateMeta,
        forDate.isAcceptableOrUnknown(data['for_date']!, _forDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QueueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueueRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      targetChapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_chapter'],
      ),
      forDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}for_date'],
      ),
    );
  }

  @override
  $ReadingQueueTable createAlias(String alias) {
    return $ReadingQueueTable(attachedDatabase, alias);
  }
}

class QueueRow extends DataClass implements Insertable<QueueRow> {
  final String id;
  final String storyId;
  final int sortOrder;
  final int? targetChapter;
  final String? forDate;
  const QueueRow({
    required this.id,
    required this.storyId,
    required this.sortOrder,
    this.targetChapter,
    this.forDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['story_id'] = Variable<String>(storyId);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || targetChapter != null) {
      map['target_chapter'] = Variable<int>(targetChapter);
    }
    if (!nullToAbsent || forDate != null) {
      map['for_date'] = Variable<String>(forDate);
    }
    return map;
  }

  ReadingQueueCompanion toCompanion(bool nullToAbsent) {
    return ReadingQueueCompanion(
      id: Value(id),
      storyId: Value(storyId),
      sortOrder: Value(sortOrder),
      targetChapter: targetChapter == null && nullToAbsent
          ? const Value.absent()
          : Value(targetChapter),
      forDate: forDate == null && nullToAbsent
          ? const Value.absent()
          : Value(forDate),
    );
  }

  factory QueueRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueueRow(
      id: serializer.fromJson<String>(json['id']),
      storyId: serializer.fromJson<String>(json['storyId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      targetChapter: serializer.fromJson<int?>(json['targetChapter']),
      forDate: serializer.fromJson<String?>(json['forDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storyId': serializer.toJson<String>(storyId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'targetChapter': serializer.toJson<int?>(targetChapter),
      'forDate': serializer.toJson<String?>(forDate),
    };
  }

  QueueRow copyWith({
    String? id,
    String? storyId,
    int? sortOrder,
    Value<int?> targetChapter = const Value.absent(),
    Value<String?> forDate = const Value.absent(),
  }) => QueueRow(
    id: id ?? this.id,
    storyId: storyId ?? this.storyId,
    sortOrder: sortOrder ?? this.sortOrder,
    targetChapter: targetChapter.present
        ? targetChapter.value
        : this.targetChapter,
    forDate: forDate.present ? forDate.value : this.forDate,
  );
  QueueRow copyWithCompanion(ReadingQueueCompanion data) {
    return QueueRow(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      targetChapter: data.targetChapter.present
          ? data.targetChapter.value
          : this.targetChapter,
      forDate: data.forDate.present ? data.forDate.value : this.forDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueueRow(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('targetChapter: $targetChapter, ')
          ..write('forDate: $forDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, storyId, sortOrder, targetChapter, forDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueueRow &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.sortOrder == this.sortOrder &&
          other.targetChapter == this.targetChapter &&
          other.forDate == this.forDate);
}

class ReadingQueueCompanion extends UpdateCompanion<QueueRow> {
  final Value<String> id;
  final Value<String> storyId;
  final Value<int> sortOrder;
  final Value<int?> targetChapter;
  final Value<String?> forDate;
  final Value<int> rowid;
  const ReadingQueueCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.targetChapter = const Value.absent(),
    this.forDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingQueueCompanion.insert({
    required String id,
    required String storyId,
    required int sortOrder,
    this.targetChapter = const Value.absent(),
    this.forDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storyId = Value(storyId),
       sortOrder = Value(sortOrder);
  static Insertable<QueueRow> custom({
    Expression<String>? id,
    Expression<String>? storyId,
    Expression<int>? sortOrder,
    Expression<int>? targetChapter,
    Expression<String>? forDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (targetChapter != null) 'target_chapter': targetChapter,
      if (forDate != null) 'for_date': forDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingQueueCompanion copyWith({
    Value<String>? id,
    Value<String>? storyId,
    Value<int>? sortOrder,
    Value<int?>? targetChapter,
    Value<String?>? forDate,
    Value<int>? rowid,
  }) {
    return ReadingQueueCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      sortOrder: sortOrder ?? this.sortOrder,
      targetChapter: targetChapter ?? this.targetChapter,
      forDate: forDate ?? this.forDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<String>(storyId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (targetChapter.present) {
      map['target_chapter'] = Variable<int>(targetChapter.value);
    }
    if (forDate.present) {
      map['for_date'] = Variable<String>(forDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingQueueCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('targetChapter: $targetChapter, ')
          ..write('forDate: $forDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DevicesTable extends Devices with TableInfo<$DevicesTable, DeviceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeenAt = GeneratedColumn<DateTime>(
    'last_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, kind, lastSeenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeviceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeviceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen_at'],
      )!,
    );
  }

  @override
  $DevicesTable createAlias(String alias) {
    return $DevicesTable(attachedDatabase, alias);
  }
}

class DeviceRow extends DataClass implements Insertable<DeviceRow> {
  final String id;
  final String name;
  final String kind;
  final DateTime lastSeenAt;
  const DeviceRow({
    required this.id,
    required this.name,
    required this.kind,
    required this.lastSeenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['last_seen_at'] = Variable<DateTime>(lastSeenAt);
    return map;
  }

  DevicesCompanion toCompanion(bool nullToAbsent) {
    return DevicesCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      lastSeenAt: Value(lastSeenAt),
    );
  }

  factory DeviceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      lastSeenAt: serializer.fromJson<DateTime>(json['lastSeenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'lastSeenAt': serializer.toJson<DateTime>(lastSeenAt),
    };
  }

  DeviceRow copyWith({
    String? id,
    String? name,
    String? kind,
    DateTime? lastSeenAt,
  }) => DeviceRow(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
  );
  DeviceRow copyWithCompanion(DevicesCompanion data) {
    return DeviceRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('lastSeenAt: $lastSeenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, kind, lastSeenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.lastSeenAt == this.lastSeenAt);
}

class DevicesCompanion extends UpdateCompanion<DeviceRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> kind;
  final Value<DateTime> lastSeenAt;
  final Value<int> rowid;
  const DevicesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DevicesCompanion.insert({
    required String id,
    required String name,
    required String kind,
    required DateTime lastSeenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       kind = Value(kind),
       lastSeenAt = Value(lastSeenAt);
  static Insertable<DeviceRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<DateTime>? lastSeenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DevicesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? kind,
    Value<DateTime>? lastSeenAt,
    Value<int>? rowid,
  }) {
    return DevicesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevicesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pendingMeta = const VerificationMeta(
    'pending',
  );
  @override
  late final GeneratedColumn<bool> pending = GeneratedColumn<bool>(
    'pending',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    op,
    payloadJson,
    updatedAt,
    pending,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('pending')) {
      context.handle(
        _pendingMeta,
        pending.isAcceptableOrUnknown(data['pending']!, _pendingMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      pending: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending'],
      )!,
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final String id;
  final String entityType;
  final String entityId;
  final String op;
  final String payloadJson;
  final DateTime updatedAt;
  final bool pending;
  const SyncStateRow({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.op,
    required this.payloadJson,
    required this.updatedAt,
    required this.pending,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['op'] = Variable<String>(op);
    map['payload_json'] = Variable<String>(payloadJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['pending'] = Variable<bool>(pending);
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      op: Value(op),
      payloadJson: Value(payloadJson),
      updatedAt: Value(updatedAt),
      pending: Value(pending),
    );
  }

  factory SyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      op: serializer.fromJson<String>(json['op']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      pending: serializer.fromJson<bool>(json['pending']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'op': serializer.toJson<String>(op),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'pending': serializer.toJson<bool>(pending),
    };
  }

  SyncStateRow copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? op,
    String? payloadJson,
    DateTime? updatedAt,
    bool? pending,
  }) => SyncStateRow(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    op: op ?? this.op,
    payloadJson: payloadJson ?? this.payloadJson,
    updatedAt: updatedAt ?? this.updatedAt,
    pending: pending ?? this.pending,
  );
  SyncStateRow copyWithCompanion(SyncStateCompanion data) {
    return SyncStateRow(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      op: data.op.present ? data.op.value : this.op,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      pending: data.pending.present ? data.pending.value : this.pending,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('pending: $pending')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    op,
    payloadJson,
    updatedAt,
    pending,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.op == this.op &&
          other.payloadJson == this.payloadJson &&
          other.updatedAt == this.updatedAt &&
          other.pending == this.pending);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> op;
  final Value<String> payloadJson;
  final Value<DateTime> updatedAt;
  final Value<bool> pending;
  final Value<int> rowid;
  const SyncStateCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.op = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.pending = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String op,
    required String payloadJson,
    required DateTime updatedAt,
    this.pending = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       op = Value(op),
       payloadJson = Value(payloadJson),
       updatedAt = Value(updatedAt);
  static Insertable<SyncStateRow> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? op,
    Expression<String>? payloadJson,
    Expression<DateTime>? updatedAt,
    Expression<bool>? pending,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (op != null) 'op': op,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (pending != null) 'pending': pending,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateCompanion copyWith({
    Value<String>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? op,
    Value<String>? payloadJson,
    Value<DateTime>? updatedAt,
    Value<bool>? pending,
    Value<int>? rowid,
  }) {
    return SyncStateCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      op: op ?? this.op,
      payloadJson: payloadJson ?? this.payloadJson,
      updatedAt: updatedAt ?? this.updatedAt,
      pending: pending ?? this.pending,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (pending.present) {
      map['pending'] = Variable<bool>(pending.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('pending: $pending, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserSettingsRowsTable extends UserSettingsRows
    with TableInfo<$UserSettingsRowsTable, UserSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyChapterLimitMeta = const VerificationMeta(
    'dailyChapterLimit',
  );
  @override
  late final GeneratedColumn<int> dailyChapterLimit = GeneratedColumn<int>(
    'daily_chapter_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingDetectionMeta = const VerificationMeta(
    'readingDetection',
  );
  @override
  late final GeneratedColumn<String> readingDetection = GeneratedColumn<String>(
    'reading_detection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allowAiMetadataMeta = const VerificationMeta(
    'allowAiMetadata',
  );
  @override
  late final GeneratedColumn<bool> allowAiMetadata = GeneratedColumn<bool>(
    'allow_ai_metadata',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_ai_metadata" IN (0, 1))',
    ),
  );
  static const VerificationMeta _allowAiPageTextMeta = const VerificationMeta(
    'allowAiPageText',
  );
  @override
  late final GeneratedColumn<bool> allowAiPageText = GeneratedColumn<bool>(
    'allow_ai_page_text',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_ai_page_text" IN (0, 1))',
    ),
  );
  static const VerificationMeta _allowCloudAiMeta = const VerificationMeta(
    'allowCloudAi',
  );
  @override
  late final GeneratedColumn<bool> allowCloudAi = GeneratedColumn<bool>(
    'allow_cloud_ai',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_cloud_ai" IN (0, 1))',
    ),
  );
  static const VerificationMeta _aiProviderIdMeta = const VerificationMeta(
    'aiProviderId',
  );
  @override
  late final GeneratedColumn<String> aiProviderId = GeneratedColumn<String>(
    'ai_provider_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aiModelMeta = const VerificationMeta(
    'aiModel',
  );
  @override
  late final GeneratedColumn<String> aiModel = GeneratedColumn<String>(
    'ai_model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterConfidenceThresholdMeta =
      const VerificationMeta('chapterConfidenceThreshold');
  @override
  late final GeneratedColumn<double> chapterConfidenceThreshold =
      GeneratedColumn<double>(
        'chapter_confidence_threshold',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _autoMarkMinDwellSecondsMeta =
      const VerificationMeta('autoMarkMinDwellSeconds');
  @override
  late final GeneratedColumn<int> autoMarkMinDwellSeconds =
      GeneratedColumn<int>(
        'auto_mark_min_dwell_seconds',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _cloudAiEndpointMeta = const VerificationMeta(
    'cloudAiEndpoint',
  );
  @override
  late final GeneratedColumn<String> cloudAiEndpoint = GeneratedColumn<String>(
    'cloud_ai_endpoint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _cloudAiKeyMeta = const VerificationMeta(
    'cloudAiKey',
  );
  @override
  late final GeneratedColumn<String> cloudAiKey = GeneratedColumn<String>(
    'cloud_ai_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dailyMinutesLimitMeta = const VerificationMeta(
    'dailyMinutesLimit',
  );
  @override
  late final GeneratedColumn<int> dailyMinutesLimit = GeneratedColumn<int>(
    'daily_minutes_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _autoPushNotionMeta = const VerificationMeta(
    'autoPushNotion',
  );
  @override
  late final GeneratedColumn<bool> autoPushNotion = GeneratedColumn<bool>(
    'auto_push_notion',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_push_notion" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dailyChapterLimit,
    readingDetection,
    allowAiMetadata,
    allowAiPageText,
    allowCloudAi,
    aiProviderId,
    aiModel,
    chapterConfidenceThreshold,
    autoMarkMinDwellSeconds,
    cloudAiEndpoint,
    cloudAiKey,
    dailyMinutesLimit,
    autoPushNotion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('daily_chapter_limit')) {
      context.handle(
        _dailyChapterLimitMeta,
        dailyChapterLimit.isAcceptableOrUnknown(
          data['daily_chapter_limit']!,
          _dailyChapterLimitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyChapterLimitMeta);
    }
    if (data.containsKey('reading_detection')) {
      context.handle(
        _readingDetectionMeta,
        readingDetection.isAcceptableOrUnknown(
          data['reading_detection']!,
          _readingDetectionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_readingDetectionMeta);
    }
    if (data.containsKey('allow_ai_metadata')) {
      context.handle(
        _allowAiMetadataMeta,
        allowAiMetadata.isAcceptableOrUnknown(
          data['allow_ai_metadata']!,
          _allowAiMetadataMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_allowAiMetadataMeta);
    }
    if (data.containsKey('allow_ai_page_text')) {
      context.handle(
        _allowAiPageTextMeta,
        allowAiPageText.isAcceptableOrUnknown(
          data['allow_ai_page_text']!,
          _allowAiPageTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_allowAiPageTextMeta);
    }
    if (data.containsKey('allow_cloud_ai')) {
      context.handle(
        _allowCloudAiMeta,
        allowCloudAi.isAcceptableOrUnknown(
          data['allow_cloud_ai']!,
          _allowCloudAiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_allowCloudAiMeta);
    }
    if (data.containsKey('ai_provider_id')) {
      context.handle(
        _aiProviderIdMeta,
        aiProviderId.isAcceptableOrUnknown(
          data['ai_provider_id']!,
          _aiProviderIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_aiProviderIdMeta);
    }
    if (data.containsKey('ai_model')) {
      context.handle(
        _aiModelMeta,
        aiModel.isAcceptableOrUnknown(data['ai_model']!, _aiModelMeta),
      );
    } else if (isInserting) {
      context.missing(_aiModelMeta);
    }
    if (data.containsKey('chapter_confidence_threshold')) {
      context.handle(
        _chapterConfidenceThresholdMeta,
        chapterConfidenceThreshold.isAcceptableOrUnknown(
          data['chapter_confidence_threshold']!,
          _chapterConfidenceThresholdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterConfidenceThresholdMeta);
    }
    if (data.containsKey('auto_mark_min_dwell_seconds')) {
      context.handle(
        _autoMarkMinDwellSecondsMeta,
        autoMarkMinDwellSeconds.isAcceptableOrUnknown(
          data['auto_mark_min_dwell_seconds']!,
          _autoMarkMinDwellSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_autoMarkMinDwellSecondsMeta);
    }
    if (data.containsKey('cloud_ai_endpoint')) {
      context.handle(
        _cloudAiEndpointMeta,
        cloudAiEndpoint.isAcceptableOrUnknown(
          data['cloud_ai_endpoint']!,
          _cloudAiEndpointMeta,
        ),
      );
    }
    if (data.containsKey('cloud_ai_key')) {
      context.handle(
        _cloudAiKeyMeta,
        cloudAiKey.isAcceptableOrUnknown(
          data['cloud_ai_key']!,
          _cloudAiKeyMeta,
        ),
      );
    }
    if (data.containsKey('daily_minutes_limit')) {
      context.handle(
        _dailyMinutesLimitMeta,
        dailyMinutesLimit.isAcceptableOrUnknown(
          data['daily_minutes_limit']!,
          _dailyMinutesLimitMeta,
        ),
      );
    }
    if (data.containsKey('auto_push_notion')) {
      context.handle(
        _autoPushNotionMeta,
        autoPushNotion.isAcceptableOrUnknown(
          data['auto_push_notion']!,
          _autoPushNotionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dailyChapterLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_chapter_limit'],
      )!,
      readingDetection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading_detection'],
      )!,
      allowAiMetadata: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_ai_metadata'],
      )!,
      allowAiPageText: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_ai_page_text'],
      )!,
      allowCloudAi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_cloud_ai'],
      )!,
      aiProviderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_provider_id'],
      )!,
      aiModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_model'],
      )!,
      chapterConfidenceThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chapter_confidence_threshold'],
      )!,
      autoMarkMinDwellSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}auto_mark_min_dwell_seconds'],
      )!,
      cloudAiEndpoint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cloud_ai_endpoint'],
      )!,
      cloudAiKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cloud_ai_key'],
      )!,
      dailyMinutesLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_minutes_limit'],
      )!,
      autoPushNotion: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_push_notion'],
      )!,
    );
  }

  @override
  $UserSettingsRowsTable createAlias(String alias) {
    return $UserSettingsRowsTable(attachedDatabase, alias);
  }
}

class UserSettingsRow extends DataClass implements Insertable<UserSettingsRow> {
  final String id;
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
  final int dailyMinutesLimit;
  final bool autoPushNotion;
  const UserSettingsRow({
    required this.id,
    required this.dailyChapterLimit,
    required this.readingDetection,
    required this.allowAiMetadata,
    required this.allowAiPageText,
    required this.allowCloudAi,
    required this.aiProviderId,
    required this.aiModel,
    required this.chapterConfidenceThreshold,
    required this.autoMarkMinDwellSeconds,
    required this.cloudAiEndpoint,
    required this.cloudAiKey,
    required this.dailyMinutesLimit,
    required this.autoPushNotion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['daily_chapter_limit'] = Variable<int>(dailyChapterLimit);
    map['reading_detection'] = Variable<String>(readingDetection);
    map['allow_ai_metadata'] = Variable<bool>(allowAiMetadata);
    map['allow_ai_page_text'] = Variable<bool>(allowAiPageText);
    map['allow_cloud_ai'] = Variable<bool>(allowCloudAi);
    map['ai_provider_id'] = Variable<String>(aiProviderId);
    map['ai_model'] = Variable<String>(aiModel);
    map['chapter_confidence_threshold'] = Variable<double>(
      chapterConfidenceThreshold,
    );
    map['auto_mark_min_dwell_seconds'] = Variable<int>(autoMarkMinDwellSeconds);
    map['cloud_ai_endpoint'] = Variable<String>(cloudAiEndpoint);
    map['cloud_ai_key'] = Variable<String>(cloudAiKey);
    map['daily_minutes_limit'] = Variable<int>(dailyMinutesLimit);
    map['auto_push_notion'] = Variable<bool>(autoPushNotion);
    return map;
  }

  UserSettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsRowsCompanion(
      id: Value(id),
      dailyChapterLimit: Value(dailyChapterLimit),
      readingDetection: Value(readingDetection),
      allowAiMetadata: Value(allowAiMetadata),
      allowAiPageText: Value(allowAiPageText),
      allowCloudAi: Value(allowCloudAi),
      aiProviderId: Value(aiProviderId),
      aiModel: Value(aiModel),
      chapterConfidenceThreshold: Value(chapterConfidenceThreshold),
      autoMarkMinDwellSeconds: Value(autoMarkMinDwellSeconds),
      cloudAiEndpoint: Value(cloudAiEndpoint),
      cloudAiKey: Value(cloudAiKey),
      dailyMinutesLimit: Value(dailyMinutesLimit),
      autoPushNotion: Value(autoPushNotion),
    );
  }

  factory UserSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSettingsRow(
      id: serializer.fromJson<String>(json['id']),
      dailyChapterLimit: serializer.fromJson<int>(json['dailyChapterLimit']),
      readingDetection: serializer.fromJson<String>(json['readingDetection']),
      allowAiMetadata: serializer.fromJson<bool>(json['allowAiMetadata']),
      allowAiPageText: serializer.fromJson<bool>(json['allowAiPageText']),
      allowCloudAi: serializer.fromJson<bool>(json['allowCloudAi']),
      aiProviderId: serializer.fromJson<String>(json['aiProviderId']),
      aiModel: serializer.fromJson<String>(json['aiModel']),
      chapterConfidenceThreshold: serializer.fromJson<double>(
        json['chapterConfidenceThreshold'],
      ),
      autoMarkMinDwellSeconds: serializer.fromJson<int>(
        json['autoMarkMinDwellSeconds'],
      ),
      cloudAiEndpoint: serializer.fromJson<String>(json['cloudAiEndpoint']),
      cloudAiKey: serializer.fromJson<String>(json['cloudAiKey']),
      dailyMinutesLimit: serializer.fromJson<int>(json['dailyMinutesLimit']),
      autoPushNotion: serializer.fromJson<bool>(json['autoPushNotion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dailyChapterLimit': serializer.toJson<int>(dailyChapterLimit),
      'readingDetection': serializer.toJson<String>(readingDetection),
      'allowAiMetadata': serializer.toJson<bool>(allowAiMetadata),
      'allowAiPageText': serializer.toJson<bool>(allowAiPageText),
      'allowCloudAi': serializer.toJson<bool>(allowCloudAi),
      'aiProviderId': serializer.toJson<String>(aiProviderId),
      'aiModel': serializer.toJson<String>(aiModel),
      'chapterConfidenceThreshold': serializer.toJson<double>(
        chapterConfidenceThreshold,
      ),
      'autoMarkMinDwellSeconds': serializer.toJson<int>(
        autoMarkMinDwellSeconds,
      ),
      'cloudAiEndpoint': serializer.toJson<String>(cloudAiEndpoint),
      'cloudAiKey': serializer.toJson<String>(cloudAiKey),
      'dailyMinutesLimit': serializer.toJson<int>(dailyMinutesLimit),
      'autoPushNotion': serializer.toJson<bool>(autoPushNotion),
    };
  }

  UserSettingsRow copyWith({
    String? id,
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
  }) => UserSettingsRow(
    id: id ?? this.id,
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
  UserSettingsRow copyWithCompanion(UserSettingsRowsCompanion data) {
    return UserSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      dailyChapterLimit: data.dailyChapterLimit.present
          ? data.dailyChapterLimit.value
          : this.dailyChapterLimit,
      readingDetection: data.readingDetection.present
          ? data.readingDetection.value
          : this.readingDetection,
      allowAiMetadata: data.allowAiMetadata.present
          ? data.allowAiMetadata.value
          : this.allowAiMetadata,
      allowAiPageText: data.allowAiPageText.present
          ? data.allowAiPageText.value
          : this.allowAiPageText,
      allowCloudAi: data.allowCloudAi.present
          ? data.allowCloudAi.value
          : this.allowCloudAi,
      aiProviderId: data.aiProviderId.present
          ? data.aiProviderId.value
          : this.aiProviderId,
      aiModel: data.aiModel.present ? data.aiModel.value : this.aiModel,
      chapterConfidenceThreshold: data.chapterConfidenceThreshold.present
          ? data.chapterConfidenceThreshold.value
          : this.chapterConfidenceThreshold,
      autoMarkMinDwellSeconds: data.autoMarkMinDwellSeconds.present
          ? data.autoMarkMinDwellSeconds.value
          : this.autoMarkMinDwellSeconds,
      cloudAiEndpoint: data.cloudAiEndpoint.present
          ? data.cloudAiEndpoint.value
          : this.cloudAiEndpoint,
      cloudAiKey: data.cloudAiKey.present
          ? data.cloudAiKey.value
          : this.cloudAiKey,
      dailyMinutesLimit: data.dailyMinutesLimit.present
          ? data.dailyMinutesLimit.value
          : this.dailyMinutesLimit,
      autoPushNotion: data.autoPushNotion.present
          ? data.autoPushNotion.value
          : this.autoPushNotion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsRow(')
          ..write('id: $id, ')
          ..write('dailyChapterLimit: $dailyChapterLimit, ')
          ..write('readingDetection: $readingDetection, ')
          ..write('allowAiMetadata: $allowAiMetadata, ')
          ..write('allowAiPageText: $allowAiPageText, ')
          ..write('allowCloudAi: $allowCloudAi, ')
          ..write('aiProviderId: $aiProviderId, ')
          ..write('aiModel: $aiModel, ')
          ..write('chapterConfidenceThreshold: $chapterConfidenceThreshold, ')
          ..write('autoMarkMinDwellSeconds: $autoMarkMinDwellSeconds, ')
          ..write('cloudAiEndpoint: $cloudAiEndpoint, ')
          ..write('cloudAiKey: $cloudAiKey, ')
          ..write('dailyMinutesLimit: $dailyMinutesLimit, ')
          ..write('autoPushNotion: $autoPushNotion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dailyChapterLimit,
    readingDetection,
    allowAiMetadata,
    allowAiPageText,
    allowCloudAi,
    aiProviderId,
    aiModel,
    chapterConfidenceThreshold,
    autoMarkMinDwellSeconds,
    cloudAiEndpoint,
    cloudAiKey,
    dailyMinutesLimit,
    autoPushNotion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSettingsRow &&
          other.id == this.id &&
          other.dailyChapterLimit == this.dailyChapterLimit &&
          other.readingDetection == this.readingDetection &&
          other.allowAiMetadata == this.allowAiMetadata &&
          other.allowAiPageText == this.allowAiPageText &&
          other.allowCloudAi == this.allowCloudAi &&
          other.aiProviderId == this.aiProviderId &&
          other.aiModel == this.aiModel &&
          other.chapterConfidenceThreshold == this.chapterConfidenceThreshold &&
          other.autoMarkMinDwellSeconds == this.autoMarkMinDwellSeconds &&
          other.cloudAiEndpoint == this.cloudAiEndpoint &&
          other.cloudAiKey == this.cloudAiKey &&
          other.dailyMinutesLimit == this.dailyMinutesLimit &&
          other.autoPushNotion == this.autoPushNotion);
}

class UserSettingsRowsCompanion extends UpdateCompanion<UserSettingsRow> {
  final Value<String> id;
  final Value<int> dailyChapterLimit;
  final Value<String> readingDetection;
  final Value<bool> allowAiMetadata;
  final Value<bool> allowAiPageText;
  final Value<bool> allowCloudAi;
  final Value<String> aiProviderId;
  final Value<String> aiModel;
  final Value<double> chapterConfidenceThreshold;
  final Value<int> autoMarkMinDwellSeconds;
  final Value<String> cloudAiEndpoint;
  final Value<String> cloudAiKey;
  final Value<int> dailyMinutesLimit;
  final Value<bool> autoPushNotion;
  final Value<int> rowid;
  const UserSettingsRowsCompanion({
    this.id = const Value.absent(),
    this.dailyChapterLimit = const Value.absent(),
    this.readingDetection = const Value.absent(),
    this.allowAiMetadata = const Value.absent(),
    this.allowAiPageText = const Value.absent(),
    this.allowCloudAi = const Value.absent(),
    this.aiProviderId = const Value.absent(),
    this.aiModel = const Value.absent(),
    this.chapterConfidenceThreshold = const Value.absent(),
    this.autoMarkMinDwellSeconds = const Value.absent(),
    this.cloudAiEndpoint = const Value.absent(),
    this.cloudAiKey = const Value.absent(),
    this.dailyMinutesLimit = const Value.absent(),
    this.autoPushNotion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserSettingsRowsCompanion.insert({
    required String id,
    required int dailyChapterLimit,
    required String readingDetection,
    required bool allowAiMetadata,
    required bool allowAiPageText,
    required bool allowCloudAi,
    required String aiProviderId,
    required String aiModel,
    required double chapterConfidenceThreshold,
    required int autoMarkMinDwellSeconds,
    this.cloudAiEndpoint = const Value.absent(),
    this.cloudAiKey = const Value.absent(),
    this.dailyMinutesLimit = const Value.absent(),
    this.autoPushNotion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dailyChapterLimit = Value(dailyChapterLimit),
       readingDetection = Value(readingDetection),
       allowAiMetadata = Value(allowAiMetadata),
       allowAiPageText = Value(allowAiPageText),
       allowCloudAi = Value(allowCloudAi),
       aiProviderId = Value(aiProviderId),
       aiModel = Value(aiModel),
       chapterConfidenceThreshold = Value(chapterConfidenceThreshold),
       autoMarkMinDwellSeconds = Value(autoMarkMinDwellSeconds);
  static Insertable<UserSettingsRow> custom({
    Expression<String>? id,
    Expression<int>? dailyChapterLimit,
    Expression<String>? readingDetection,
    Expression<bool>? allowAiMetadata,
    Expression<bool>? allowAiPageText,
    Expression<bool>? allowCloudAi,
    Expression<String>? aiProviderId,
    Expression<String>? aiModel,
    Expression<double>? chapterConfidenceThreshold,
    Expression<int>? autoMarkMinDwellSeconds,
    Expression<String>? cloudAiEndpoint,
    Expression<String>? cloudAiKey,
    Expression<int>? dailyMinutesLimit,
    Expression<bool>? autoPushNotion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dailyChapterLimit != null) 'daily_chapter_limit': dailyChapterLimit,
      if (readingDetection != null) 'reading_detection': readingDetection,
      if (allowAiMetadata != null) 'allow_ai_metadata': allowAiMetadata,
      if (allowAiPageText != null) 'allow_ai_page_text': allowAiPageText,
      if (allowCloudAi != null) 'allow_cloud_ai': allowCloudAi,
      if (aiProviderId != null) 'ai_provider_id': aiProviderId,
      if (aiModel != null) 'ai_model': aiModel,
      if (chapterConfidenceThreshold != null)
        'chapter_confidence_threshold': chapterConfidenceThreshold,
      if (autoMarkMinDwellSeconds != null)
        'auto_mark_min_dwell_seconds': autoMarkMinDwellSeconds,
      if (cloudAiEndpoint != null) 'cloud_ai_endpoint': cloudAiEndpoint,
      if (cloudAiKey != null) 'cloud_ai_key': cloudAiKey,
      if (dailyMinutesLimit != null) 'daily_minutes_limit': dailyMinutesLimit,
      if (autoPushNotion != null) 'auto_push_notion': autoPushNotion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserSettingsRowsCompanion copyWith({
    Value<String>? id,
    Value<int>? dailyChapterLimit,
    Value<String>? readingDetection,
    Value<bool>? allowAiMetadata,
    Value<bool>? allowAiPageText,
    Value<bool>? allowCloudAi,
    Value<String>? aiProviderId,
    Value<String>? aiModel,
    Value<double>? chapterConfidenceThreshold,
    Value<int>? autoMarkMinDwellSeconds,
    Value<String>? cloudAiEndpoint,
    Value<String>? cloudAiKey,
    Value<int>? dailyMinutesLimit,
    Value<bool>? autoPushNotion,
    Value<int>? rowid,
  }) {
    return UserSettingsRowsCompanion(
      id: id ?? this.id,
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
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dailyChapterLimit.present) {
      map['daily_chapter_limit'] = Variable<int>(dailyChapterLimit.value);
    }
    if (readingDetection.present) {
      map['reading_detection'] = Variable<String>(readingDetection.value);
    }
    if (allowAiMetadata.present) {
      map['allow_ai_metadata'] = Variable<bool>(allowAiMetadata.value);
    }
    if (allowAiPageText.present) {
      map['allow_ai_page_text'] = Variable<bool>(allowAiPageText.value);
    }
    if (allowCloudAi.present) {
      map['allow_cloud_ai'] = Variable<bool>(allowCloudAi.value);
    }
    if (aiProviderId.present) {
      map['ai_provider_id'] = Variable<String>(aiProviderId.value);
    }
    if (aiModel.present) {
      map['ai_model'] = Variable<String>(aiModel.value);
    }
    if (chapterConfidenceThreshold.present) {
      map['chapter_confidence_threshold'] = Variable<double>(
        chapterConfidenceThreshold.value,
      );
    }
    if (autoMarkMinDwellSeconds.present) {
      map['auto_mark_min_dwell_seconds'] = Variable<int>(
        autoMarkMinDwellSeconds.value,
      );
    }
    if (cloudAiEndpoint.present) {
      map['cloud_ai_endpoint'] = Variable<String>(cloudAiEndpoint.value);
    }
    if (cloudAiKey.present) {
      map['cloud_ai_key'] = Variable<String>(cloudAiKey.value);
    }
    if (dailyMinutesLimit.present) {
      map['daily_minutes_limit'] = Variable<int>(dailyMinutesLimit.value);
    }
    if (autoPushNotion.present) {
      map['auto_push_notion'] = Variable<bool>(autoPushNotion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsRowsCompanion(')
          ..write('id: $id, ')
          ..write('dailyChapterLimit: $dailyChapterLimit, ')
          ..write('readingDetection: $readingDetection, ')
          ..write('allowAiMetadata: $allowAiMetadata, ')
          ..write('allowAiPageText: $allowAiPageText, ')
          ..write('allowCloudAi: $allowCloudAi, ')
          ..write('aiProviderId: $aiProviderId, ')
          ..write('aiModel: $aiModel, ')
          ..write('chapterConfidenceThreshold: $chapterConfidenceThreshold, ')
          ..write('autoMarkMinDwellSeconds: $autoMarkMinDwellSeconds, ')
          ..write('cloudAiEndpoint: $cloudAiEndpoint, ')
          ..write('cloudAiKey: $cloudAiKey, ')
          ..write('dailyMinutesLimit: $dailyMinutesLimit, ')
          ..write('autoPushNotion: $autoPushNotion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StoriesTable stories = $StoriesTable(this);
  late final $ChaptersTable chapters = $ChaptersTable(this);
  late final $ReadingSessionsTable readingSessions = $ReadingSessionsTable(
    this,
  );
  late final $ReadingHistoryTable readingHistory = $ReadingHistoryTable(this);
  late final $DailyLimitsTable dailyLimits = $DailyLimitsTable(this);
  late final $DailyReadingRecordsTable dailyReadingRecords =
      $DailyReadingRecordsTable(this);
  late final $CharactersTable characters = $CharactersTable(this);
  late final $CharacterEventsTable characterEvents = $CharacterEventsTable(
    this,
  );
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $AiSummariesTable aiSummaries = $AiSummariesTable(this);
  late final $ReadingQueueTable readingQueue = $ReadingQueueTable(this);
  late final $DevicesTable devices = $DevicesTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $UserSettingsRowsTable userSettingsRows = $UserSettingsRowsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    stories,
    chapters,
    readingSessions,
    readingHistory,
    dailyLimits,
    dailyReadingRecords,
    characters,
    characterEvents,
    bookmarks,
    aiSummaries,
    readingQueue,
    devices,
    syncState,
    userSettingsRows,
  ];
}

typedef $$StoriesTableCreateCompanionBuilder =
    StoriesCompanion Function({
      required String id,
      required String title,
      Value<String> alternativeTitlesJson,
      Value<String?> cover,
      Value<String?> author,
      Value<String?> artist,
      Value<String> status,
      Value<String?> customStatusLabel,
      Value<String?> notionPageId,
      Value<int?> totalChapters,
      Value<int?> currentChapter,
      Value<int?> lastReadChapter,
      Value<DateTime?> lastReadAt,
      Value<double?> rating,
      Value<String> tagsJson,
      Value<String?> notes,
      Value<String?> sourceWebsite,
      Value<String?> sourceUrl,
      Value<double?> readingProgress,
      Value<bool> favorite,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int?> perStoryDailyLimit,
      Value<int> rowid,
    });
typedef $$StoriesTableUpdateCompanionBuilder =
    StoriesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> alternativeTitlesJson,
      Value<String?> cover,
      Value<String?> author,
      Value<String?> artist,
      Value<String> status,
      Value<String?> customStatusLabel,
      Value<String?> notionPageId,
      Value<int?> totalChapters,
      Value<int?> currentChapter,
      Value<int?> lastReadChapter,
      Value<DateTime?> lastReadAt,
      Value<double?> rating,
      Value<String> tagsJson,
      Value<String?> notes,
      Value<String?> sourceWebsite,
      Value<String?> sourceUrl,
      Value<double?> readingProgress,
      Value<bool> favorite,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int?> perStoryDailyLimit,
      Value<int> rowid,
    });

class $$StoriesTableFilterComposer
    extends Composer<_$AppDatabase, $StoriesTable> {
  $$StoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alternativeTitlesJson => $composableBuilder(
    column: $table.alternativeTitlesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cover => $composableBuilder(
    column: $table.cover,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customStatusLabel => $composableBuilder(
    column: $table.customStatusLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notionPageId => $composableBuilder(
    column: $table.notionPageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalChapters => $composableBuilder(
    column: $table.totalChapters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentChapter => $composableBuilder(
    column: $table.currentChapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReadChapter => $composableBuilder(
    column: $table.lastReadChapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceWebsite => $composableBuilder(
    column: $table.sourceWebsite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get readingProgress => $composableBuilder(
    column: $table.readingProgress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get perStoryDailyLimit => $composableBuilder(
    column: $table.perStoryDailyLimit,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $StoriesTable> {
  $$StoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alternativeTitlesJson => $composableBuilder(
    column: $table.alternativeTitlesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cover => $composableBuilder(
    column: $table.cover,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customStatusLabel => $composableBuilder(
    column: $table.customStatusLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notionPageId => $composableBuilder(
    column: $table.notionPageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalChapters => $composableBuilder(
    column: $table.totalChapters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentChapter => $composableBuilder(
    column: $table.currentChapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReadChapter => $composableBuilder(
    column: $table.lastReadChapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceWebsite => $composableBuilder(
    column: $table.sourceWebsite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get readingProgress => $composableBuilder(
    column: $table.readingProgress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get perStoryDailyLimit => $composableBuilder(
    column: $table.perStoryDailyLimit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoriesTable> {
  $$StoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get alternativeTitlesJson => $composableBuilder(
    column: $table.alternativeTitlesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cover =>
      $composableBuilder(column: $table.cover, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get customStatusLabel => $composableBuilder(
    column: $table.customStatusLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notionPageId => $composableBuilder(
    column: $table.notionPageId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalChapters => $composableBuilder(
    column: $table.totalChapters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentChapter => $composableBuilder(
    column: $table.currentChapter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastReadChapter => $composableBuilder(
    column: $table.lastReadChapter,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get sourceWebsite => $composableBuilder(
    column: $table.sourceWebsite,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<double> get readingProgress => $composableBuilder(
    column: $table.readingProgress,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get perStoryDailyLimit => $composableBuilder(
    column: $table.perStoryDailyLimit,
    builder: (column) => column,
  );
}

class $$StoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoriesTable,
          StoryRow,
          $$StoriesTableFilterComposer,
          $$StoriesTableOrderingComposer,
          $$StoriesTableAnnotationComposer,
          $$StoriesTableCreateCompanionBuilder,
          $$StoriesTableUpdateCompanionBuilder,
          (StoryRow, BaseReferences<_$AppDatabase, $StoriesTable, StoryRow>),
          StoryRow,
          PrefetchHooks Function()
        > {
  $$StoriesTableTableManager(_$AppDatabase db, $StoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> alternativeTitlesJson = const Value.absent(),
                Value<String?> cover = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> customStatusLabel = const Value.absent(),
                Value<String?> notionPageId = const Value.absent(),
                Value<int?> totalChapters = const Value.absent(),
                Value<int?> currentChapter = const Value.absent(),
                Value<int?> lastReadChapter = const Value.absent(),
                Value<DateTime?> lastReadAt = const Value.absent(),
                Value<double?> rating = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> sourceWebsite = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<double?> readingProgress = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> perStoryDailyLimit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoriesCompanion(
                id: id,
                title: title,
                alternativeTitlesJson: alternativeTitlesJson,
                cover: cover,
                author: author,
                artist: artist,
                status: status,
                customStatusLabel: customStatusLabel,
                notionPageId: notionPageId,
                totalChapters: totalChapters,
                currentChapter: currentChapter,
                lastReadChapter: lastReadChapter,
                lastReadAt: lastReadAt,
                rating: rating,
                tagsJson: tagsJson,
                notes: notes,
                sourceWebsite: sourceWebsite,
                sourceUrl: sourceUrl,
                readingProgress: readingProgress,
                favorite: favorite,
                createdAt: createdAt,
                updatedAt: updatedAt,
                perStoryDailyLimit: perStoryDailyLimit,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String> alternativeTitlesJson = const Value.absent(),
                Value<String?> cover = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> customStatusLabel = const Value.absent(),
                Value<String?> notionPageId = const Value.absent(),
                Value<int?> totalChapters = const Value.absent(),
                Value<int?> currentChapter = const Value.absent(),
                Value<int?> lastReadChapter = const Value.absent(),
                Value<DateTime?> lastReadAt = const Value.absent(),
                Value<double?> rating = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> sourceWebsite = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<double?> readingProgress = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int?> perStoryDailyLimit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoriesCompanion.insert(
                id: id,
                title: title,
                alternativeTitlesJson: alternativeTitlesJson,
                cover: cover,
                author: author,
                artist: artist,
                status: status,
                customStatusLabel: customStatusLabel,
                notionPageId: notionPageId,
                totalChapters: totalChapters,
                currentChapter: currentChapter,
                lastReadChapter: lastReadChapter,
                lastReadAt: lastReadAt,
                rating: rating,
                tagsJson: tagsJson,
                notes: notes,
                sourceWebsite: sourceWebsite,
                sourceUrl: sourceUrl,
                readingProgress: readingProgress,
                favorite: favorite,
                createdAt: createdAt,
                updatedAt: updatedAt,
                perStoryDailyLimit: perStoryDailyLimit,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoriesTable,
      StoryRow,
      $$StoriesTableFilterComposer,
      $$StoriesTableOrderingComposer,
      $$StoriesTableAnnotationComposer,
      $$StoriesTableCreateCompanionBuilder,
      $$StoriesTableUpdateCompanionBuilder,
      (StoryRow, BaseReferences<_$AppDatabase, $StoriesTable, StoryRow>),
      StoryRow,
      PrefetchHooks Function()
    >;
typedef $$ChaptersTableCreateCompanionBuilder =
    ChaptersCompanion Function({
      required String id,
      required String storyId,
      required int number,
      Value<String?> title,
      Value<String?> url,
      Value<int> rowid,
    });
typedef $$ChaptersTableUpdateCompanionBuilder =
    ChaptersCompanion Function({
      Value<String> id,
      Value<String> storyId,
      Value<int> number,
      Value<String?> title,
      Value<String?> url,
      Value<int> rowid,
    });

class $$ChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storyId =>
      $composableBuilder(column: $table.storyId, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);
}

class $$ChaptersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChaptersTable,
          ChapterRow,
          $$ChaptersTableFilterComposer,
          $$ChaptersTableOrderingComposer,
          $$ChaptersTableAnnotationComposer,
          $$ChaptersTableCreateCompanionBuilder,
          $$ChaptersTableUpdateCompanionBuilder,
          (
            ChapterRow,
            BaseReferences<_$AppDatabase, $ChaptersTable, ChapterRow>,
          ),
          ChapterRow,
          PrefetchHooks Function()
        > {
  $$ChaptersTableTableManager(_$AppDatabase db, $ChaptersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storyId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChaptersCompanion(
                id: id,
                storyId: storyId,
                number: number,
                title: title,
                url: url,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storyId,
                required int number,
                Value<String?> title = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChaptersCompanion.insert(
                id: id,
                storyId: storyId,
                number: number,
                title: title,
                url: url,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChaptersTable,
      ChapterRow,
      $$ChaptersTableFilterComposer,
      $$ChaptersTableOrderingComposer,
      $$ChaptersTableAnnotationComposer,
      $$ChaptersTableCreateCompanionBuilder,
      $$ChaptersTableUpdateCompanionBuilder,
      (ChapterRow, BaseReferences<_$AppDatabase, $ChaptersTable, ChapterRow>),
      ChapterRow,
      PrefetchHooks Function()
    >;
typedef $$ReadingSessionsTableCreateCompanionBuilder =
    ReadingSessionsCompanion Function({
      required String id,
      Value<String?> userId,
      required String storyId,
      Value<int?> chapter,
      Value<String?> url,
      required String device,
      required DateTime startedAt,
      required DateTime lastSeenAt,
      Value<bool> completed,
      required String source,
      Value<int> rowid,
    });
typedef $$ReadingSessionsTableUpdateCompanionBuilder =
    ReadingSessionsCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String> storyId,
      Value<int?> chapter,
      Value<String?> url,
      Value<String> device,
      Value<DateTime> startedAt,
      Value<DateTime> lastSeenAt,
      Value<bool> completed,
      Value<String> source,
      Value<int> rowid,
    });

class $$ReadingSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get storyId =>
      $composableBuilder(column: $table.storyId, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$ReadingSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingSessionsTable,
          ReadingSessionRow,
          $$ReadingSessionsTableFilterComposer,
          $$ReadingSessionsTableOrderingComposer,
          $$ReadingSessionsTableAnnotationComposer,
          $$ReadingSessionsTableCreateCompanionBuilder,
          $$ReadingSessionsTableUpdateCompanionBuilder,
          (
            ReadingSessionRow,
            BaseReferences<
              _$AppDatabase,
              $ReadingSessionsTable,
              ReadingSessionRow
            >,
          ),
          ReadingSessionRow,
          PrefetchHooks Function()
        > {
  $$ReadingSessionsTableTableManager(
    _$AppDatabase db,
    $ReadingSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> storyId = const Value.absent(),
                Value<int?> chapter = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String> device = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> lastSeenAt = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingSessionsCompanion(
                id: id,
                userId: userId,
                storyId: storyId,
                chapter: chapter,
                url: url,
                device: device,
                startedAt: startedAt,
                lastSeenAt: lastSeenAt,
                completed: completed,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String storyId,
                Value<int?> chapter = const Value.absent(),
                Value<String?> url = const Value.absent(),
                required String device,
                required DateTime startedAt,
                required DateTime lastSeenAt,
                Value<bool> completed = const Value.absent(),
                required String source,
                Value<int> rowid = const Value.absent(),
              }) => ReadingSessionsCompanion.insert(
                id: id,
                userId: userId,
                storyId: storyId,
                chapter: chapter,
                url: url,
                device: device,
                startedAt: startedAt,
                lastSeenAt: lastSeenAt,
                completed: completed,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingSessionsTable,
      ReadingSessionRow,
      $$ReadingSessionsTableFilterComposer,
      $$ReadingSessionsTableOrderingComposer,
      $$ReadingSessionsTableAnnotationComposer,
      $$ReadingSessionsTableCreateCompanionBuilder,
      $$ReadingSessionsTableUpdateCompanionBuilder,
      (
        ReadingSessionRow,
        BaseReferences<_$AppDatabase, $ReadingSessionsTable, ReadingSessionRow>,
      ),
      ReadingSessionRow,
      PrefetchHooks Function()
    >;
typedef $$ReadingHistoryTableCreateCompanionBuilder =
    ReadingHistoryCompanion Function({
      required String id,
      required String storyId,
      required int chapter,
      required DateTime readAt,
      required String source,
      Value<String?> url,
      Value<int> rowid,
    });
typedef $$ReadingHistoryTableUpdateCompanionBuilder =
    ReadingHistoryCompanion Function({
      Value<String> id,
      Value<String> storyId,
      Value<int> chapter,
      Value<DateTime> readAt,
      Value<String> source,
      Value<String?> url,
      Value<int> rowid,
    });

class $$ReadingHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingHistoryTable> {
  $$ReadingHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingHistoryTable> {
  $$ReadingHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingHistoryTable> {
  $$ReadingHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storyId =>
      $composableBuilder(column: $table.storyId, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);
}

class $$ReadingHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingHistoryTable,
          ReadingHistoryRow,
          $$ReadingHistoryTableFilterComposer,
          $$ReadingHistoryTableOrderingComposer,
          $$ReadingHistoryTableAnnotationComposer,
          $$ReadingHistoryTableCreateCompanionBuilder,
          $$ReadingHistoryTableUpdateCompanionBuilder,
          (
            ReadingHistoryRow,
            BaseReferences<
              _$AppDatabase,
              $ReadingHistoryTable,
              ReadingHistoryRow
            >,
          ),
          ReadingHistoryRow,
          PrefetchHooks Function()
        > {
  $$ReadingHistoryTableTableManager(
    _$AppDatabase db,
    $ReadingHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storyId = const Value.absent(),
                Value<int> chapter = const Value.absent(),
                Value<DateTime> readAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingHistoryCompanion(
                id: id,
                storyId: storyId,
                chapter: chapter,
                readAt: readAt,
                source: source,
                url: url,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storyId,
                required int chapter,
                required DateTime readAt,
                required String source,
                Value<String?> url = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingHistoryCompanion.insert(
                id: id,
                storyId: storyId,
                chapter: chapter,
                readAt: readAt,
                source: source,
                url: url,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingHistoryTable,
      ReadingHistoryRow,
      $$ReadingHistoryTableFilterComposer,
      $$ReadingHistoryTableOrderingComposer,
      $$ReadingHistoryTableAnnotationComposer,
      $$ReadingHistoryTableCreateCompanionBuilder,
      $$ReadingHistoryTableUpdateCompanionBuilder,
      (
        ReadingHistoryRow,
        BaseReferences<_$AppDatabase, $ReadingHistoryTable, ReadingHistoryRow>,
      ),
      ReadingHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$DailyLimitsTableCreateCompanionBuilder =
    DailyLimitsCompanion Function({
      required String id,
      Value<String?> storyId,
      required int chapterLimit,
      Value<int> rowid,
    });
typedef $$DailyLimitsTableUpdateCompanionBuilder =
    DailyLimitsCompanion Function({
      Value<String> id,
      Value<String?> storyId,
      Value<int> chapterLimit,
      Value<int> rowid,
    });

class $$DailyLimitsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyLimitsTable> {
  $$DailyLimitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterLimit => $composableBuilder(
    column: $table.chapterLimit,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyLimitsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyLimitsTable> {
  $$DailyLimitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterLimit => $composableBuilder(
    column: $table.chapterLimit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyLimitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyLimitsTable> {
  $$DailyLimitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storyId =>
      $composableBuilder(column: $table.storyId, builder: (column) => column);

  GeneratedColumn<int> get chapterLimit => $composableBuilder(
    column: $table.chapterLimit,
    builder: (column) => column,
  );
}

class $$DailyLimitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyLimitsTable,
          DailyLimitRow,
          $$DailyLimitsTableFilterComposer,
          $$DailyLimitsTableOrderingComposer,
          $$DailyLimitsTableAnnotationComposer,
          $$DailyLimitsTableCreateCompanionBuilder,
          $$DailyLimitsTableUpdateCompanionBuilder,
          (
            DailyLimitRow,
            BaseReferences<_$AppDatabase, $DailyLimitsTable, DailyLimitRow>,
          ),
          DailyLimitRow,
          PrefetchHooks Function()
        > {
  $$DailyLimitsTableTableManager(_$AppDatabase db, $DailyLimitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyLimitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyLimitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyLimitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> storyId = const Value.absent(),
                Value<int> chapterLimit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyLimitsCompanion(
                id: id,
                storyId: storyId,
                chapterLimit: chapterLimit,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> storyId = const Value.absent(),
                required int chapterLimit,
                Value<int> rowid = const Value.absent(),
              }) => DailyLimitsCompanion.insert(
                id: id,
                storyId: storyId,
                chapterLimit: chapterLimit,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyLimitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyLimitsTable,
      DailyLimitRow,
      $$DailyLimitsTableFilterComposer,
      $$DailyLimitsTableOrderingComposer,
      $$DailyLimitsTableAnnotationComposer,
      $$DailyLimitsTableCreateCompanionBuilder,
      $$DailyLimitsTableUpdateCompanionBuilder,
      (
        DailyLimitRow,
        BaseReferences<_$AppDatabase, $DailyLimitsTable, DailyLimitRow>,
      ),
      DailyLimitRow,
      PrefetchHooks Function()
    >;
typedef $$DailyReadingRecordsTableCreateCompanionBuilder =
    DailyReadingRecordsCompanion Function({
      required String date,
      Value<int> chaptersRead,
      Value<int> minutesRead,
      Value<int> booksRead,
      Value<String?> lastBook,
      Value<int?> lastChapter,
      Value<int> rowid,
    });
typedef $$DailyReadingRecordsTableUpdateCompanionBuilder =
    DailyReadingRecordsCompanion Function({
      Value<String> date,
      Value<int> chaptersRead,
      Value<int> minutesRead,
      Value<int> booksRead,
      Value<String?> lastBook,
      Value<int?> lastChapter,
      Value<int> rowid,
    });

class $$DailyReadingRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyReadingRecordsTable> {
  $$DailyReadingRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chaptersRead => $composableBuilder(
    column: $table.chaptersRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutesRead => $composableBuilder(
    column: $table.minutesRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get booksRead => $composableBuilder(
    column: $table.booksRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastBook => $composableBuilder(
    column: $table.lastBook,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastChapter => $composableBuilder(
    column: $table.lastChapter,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyReadingRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyReadingRecordsTable> {
  $$DailyReadingRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chaptersRead => $composableBuilder(
    column: $table.chaptersRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutesRead => $composableBuilder(
    column: $table.minutesRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get booksRead => $composableBuilder(
    column: $table.booksRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastBook => $composableBuilder(
    column: $table.lastBook,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastChapter => $composableBuilder(
    column: $table.lastChapter,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyReadingRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyReadingRecordsTable> {
  $$DailyReadingRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get chaptersRead => $composableBuilder(
    column: $table.chaptersRead,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minutesRead => $composableBuilder(
    column: $table.minutesRead,
    builder: (column) => column,
  );

  GeneratedColumn<int> get booksRead =>
      $composableBuilder(column: $table.booksRead, builder: (column) => column);

  GeneratedColumn<String> get lastBook =>
      $composableBuilder(column: $table.lastBook, builder: (column) => column);

  GeneratedColumn<int> get lastChapter => $composableBuilder(
    column: $table.lastChapter,
    builder: (column) => column,
  );
}

class $$DailyReadingRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyReadingRecordsTable,
          DailyReadingRecordRow,
          $$DailyReadingRecordsTableFilterComposer,
          $$DailyReadingRecordsTableOrderingComposer,
          $$DailyReadingRecordsTableAnnotationComposer,
          $$DailyReadingRecordsTableCreateCompanionBuilder,
          $$DailyReadingRecordsTableUpdateCompanionBuilder,
          (
            DailyReadingRecordRow,
            BaseReferences<
              _$AppDatabase,
              $DailyReadingRecordsTable,
              DailyReadingRecordRow
            >,
          ),
          DailyReadingRecordRow,
          PrefetchHooks Function()
        > {
  $$DailyReadingRecordsTableTableManager(
    _$AppDatabase db,
    $DailyReadingRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyReadingRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyReadingRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DailyReadingRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<int> chaptersRead = const Value.absent(),
                Value<int> minutesRead = const Value.absent(),
                Value<int> booksRead = const Value.absent(),
                Value<String?> lastBook = const Value.absent(),
                Value<int?> lastChapter = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyReadingRecordsCompanion(
                date: date,
                chaptersRead: chaptersRead,
                minutesRead: minutesRead,
                booksRead: booksRead,
                lastBook: lastBook,
                lastChapter: lastChapter,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                Value<int> chaptersRead = const Value.absent(),
                Value<int> minutesRead = const Value.absent(),
                Value<int> booksRead = const Value.absent(),
                Value<String?> lastBook = const Value.absent(),
                Value<int?> lastChapter = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyReadingRecordsCompanion.insert(
                date: date,
                chaptersRead: chaptersRead,
                minutesRead: minutesRead,
                booksRead: booksRead,
                lastBook: lastBook,
                lastChapter: lastChapter,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyReadingRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyReadingRecordsTable,
      DailyReadingRecordRow,
      $$DailyReadingRecordsTableFilterComposer,
      $$DailyReadingRecordsTableOrderingComposer,
      $$DailyReadingRecordsTableAnnotationComposer,
      $$DailyReadingRecordsTableCreateCompanionBuilder,
      $$DailyReadingRecordsTableUpdateCompanionBuilder,
      (
        DailyReadingRecordRow,
        BaseReferences<
          _$AppDatabase,
          $DailyReadingRecordsTable,
          DailyReadingRecordRow
        >,
      ),
      DailyReadingRecordRow,
      PrefetchHooks Function()
    >;
typedef $$CharactersTableCreateCompanionBuilder =
    CharactersCompanion Function({
      required String id,
      required String storyId,
      required String name,
      Value<int?> firstAppearance,
      Value<String?> relationships,
      Value<String?> importantEvents,
      Value<int?> lastSeenChapter,
      Value<String?> imageUrl,
      Value<String?> role,
      Value<String?> personality,
      Value<String?> description,
      Value<String?> age,
      Value<String?> appearance,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$CharactersTableUpdateCompanionBuilder =
    CharactersCompanion Function({
      Value<String> id,
      Value<String> storyId,
      Value<String> name,
      Value<int?> firstAppearance,
      Value<String?> relationships,
      Value<String?> importantEvents,
      Value<int?> lastSeenChapter,
      Value<String?> imageUrl,
      Value<String?> role,
      Value<String?> personality,
      Value<String?> description,
      Value<String?> age,
      Value<String?> appearance,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$CharactersTableFilterComposer
    extends Composer<_$AppDatabase, $CharactersTable> {
  $$CharactersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstAppearance => $composableBuilder(
    column: $table.firstAppearance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relationships => $composableBuilder(
    column: $table.relationships,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importantEvents => $composableBuilder(
    column: $table.importantEvents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeenChapter => $composableBuilder(
    column: $table.lastSeenChapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appearance => $composableBuilder(
    column: $table.appearance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CharactersTableOrderingComposer
    extends Composer<_$AppDatabase, $CharactersTable> {
  $$CharactersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstAppearance => $composableBuilder(
    column: $table.firstAppearance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relationships => $composableBuilder(
    column: $table.relationships,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importantEvents => $composableBuilder(
    column: $table.importantEvents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeenChapter => $composableBuilder(
    column: $table.lastSeenChapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appearance => $composableBuilder(
    column: $table.appearance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CharactersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CharactersTable> {
  $$CharactersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storyId =>
      $composableBuilder(column: $table.storyId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get firstAppearance => $composableBuilder(
    column: $table.firstAppearance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relationships => $composableBuilder(
    column: $table.relationships,
    builder: (column) => column,
  );

  GeneratedColumn<String> get importantEvents => $composableBuilder(
    column: $table.importantEvents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSeenChapter => $composableBuilder(
    column: $table.lastSeenChapter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<String> get appearance => $composableBuilder(
    column: $table.appearance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$CharactersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CharactersTable,
          CharacterRow,
          $$CharactersTableFilterComposer,
          $$CharactersTableOrderingComposer,
          $$CharactersTableAnnotationComposer,
          $$CharactersTableCreateCompanionBuilder,
          $$CharactersTableUpdateCompanionBuilder,
          (
            CharacterRow,
            BaseReferences<_$AppDatabase, $CharactersTable, CharacterRow>,
          ),
          CharacterRow,
          PrefetchHooks Function()
        > {
  $$CharactersTableTableManager(_$AppDatabase db, $CharactersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CharactersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CharactersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CharactersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storyId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> firstAppearance = const Value.absent(),
                Value<String?> relationships = const Value.absent(),
                Value<String?> importantEvents = const Value.absent(),
                Value<int?> lastSeenChapter = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> role = const Value.absent(),
                Value<String?> personality = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> age = const Value.absent(),
                Value<String?> appearance = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CharactersCompanion(
                id: id,
                storyId: storyId,
                name: name,
                firstAppearance: firstAppearance,
                relationships: relationships,
                importantEvents: importantEvents,
                lastSeenChapter: lastSeenChapter,
                imageUrl: imageUrl,
                role: role,
                personality: personality,
                description: description,
                age: age,
                appearance: appearance,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storyId,
                required String name,
                Value<int?> firstAppearance = const Value.absent(),
                Value<String?> relationships = const Value.absent(),
                Value<String?> importantEvents = const Value.absent(),
                Value<int?> lastSeenChapter = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> role = const Value.absent(),
                Value<String?> personality = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> age = const Value.absent(),
                Value<String?> appearance = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CharactersCompanion.insert(
                id: id,
                storyId: storyId,
                name: name,
                firstAppearance: firstAppearance,
                relationships: relationships,
                importantEvents: importantEvents,
                lastSeenChapter: lastSeenChapter,
                imageUrl: imageUrl,
                role: role,
                personality: personality,
                description: description,
                age: age,
                appearance: appearance,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CharactersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CharactersTable,
      CharacterRow,
      $$CharactersTableFilterComposer,
      $$CharactersTableOrderingComposer,
      $$CharactersTableAnnotationComposer,
      $$CharactersTableCreateCompanionBuilder,
      $$CharactersTableUpdateCompanionBuilder,
      (
        CharacterRow,
        BaseReferences<_$AppDatabase, $CharactersTable, CharacterRow>,
      ),
      CharacterRow,
      PrefetchHooks Function()
    >;
typedef $$CharacterEventsTableCreateCompanionBuilder =
    CharacterEventsCompanion Function({
      required String id,
      required String characterId,
      required int chapter,
      required String summary,
      Value<String> kind,
      Value<int> rowid,
    });
typedef $$CharacterEventsTableUpdateCompanionBuilder =
    CharacterEventsCompanion Function({
      Value<String> id,
      Value<String> characterId,
      Value<int> chapter,
      Value<String> summary,
      Value<String> kind,
      Value<int> rowid,
    });

class $$CharacterEventsTableFilterComposer
    extends Composer<_$AppDatabase, $CharacterEventsTable> {
  $$CharacterEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get characterId => $composableBuilder(
    column: $table.characterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CharacterEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $CharacterEventsTable> {
  $$CharacterEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get characterId => $composableBuilder(
    column: $table.characterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CharacterEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CharacterEventsTable> {
  $$CharacterEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get characterId => $composableBuilder(
    column: $table.characterId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$CharacterEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CharacterEventsTable,
          CharacterEventRow,
          $$CharacterEventsTableFilterComposer,
          $$CharacterEventsTableOrderingComposer,
          $$CharacterEventsTableAnnotationComposer,
          $$CharacterEventsTableCreateCompanionBuilder,
          $$CharacterEventsTableUpdateCompanionBuilder,
          (
            CharacterEventRow,
            BaseReferences<
              _$AppDatabase,
              $CharacterEventsTable,
              CharacterEventRow
            >,
          ),
          CharacterEventRow,
          PrefetchHooks Function()
        > {
  $$CharacterEventsTableTableManager(
    _$AppDatabase db,
    $CharacterEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CharacterEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CharacterEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CharacterEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> characterId = const Value.absent(),
                Value<int> chapter = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CharacterEventsCompanion(
                id: id,
                characterId: characterId,
                chapter: chapter,
                summary: summary,
                kind: kind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String characterId,
                required int chapter,
                required String summary,
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CharacterEventsCompanion.insert(
                id: id,
                characterId: characterId,
                chapter: chapter,
                summary: summary,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CharacterEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CharacterEventsTable,
      CharacterEventRow,
      $$CharacterEventsTableFilterComposer,
      $$CharacterEventsTableOrderingComposer,
      $$CharacterEventsTableAnnotationComposer,
      $$CharacterEventsTableCreateCompanionBuilder,
      $$CharacterEventsTableUpdateCompanionBuilder,
      (
        CharacterEventRow,
        BaseReferences<_$AppDatabase, $CharacterEventsTable, CharacterEventRow>,
      ),
      CharacterEventRow,
      PrefetchHooks Function()
    >;
typedef $$BookmarksTableCreateCompanionBuilder =
    BookmarksCompanion Function({
      required String id,
      required String storyId,
      Value<int?> chapter,
      Value<int> percent,
      Value<String> note,
      Value<String?> url,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$BookmarksTableUpdateCompanionBuilder =
    BookmarksCompanion Function({
      Value<String> id,
      Value<String> storyId,
      Value<int?> chapter,
      Value<int> percent,
      Value<String> note,
      Value<String?> url,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$BookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get percent => $composableBuilder(
    column: $table.percent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get percent => $composableBuilder(
    column: $table.percent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storyId =>
      $composableBuilder(column: $table.storyId, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<int> get percent =>
      $composableBuilder(column: $table.percent, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTable,
          BookmarkRow,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (
            BookmarkRow,
            BaseReferences<_$AppDatabase, $BookmarksTable, BookmarkRow>,
          ),
          BookmarkRow,
          PrefetchHooks Function()
        > {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storyId = const Value.absent(),
                Value<int?> chapter = const Value.absent(),
                Value<int> percent = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                storyId: storyId,
                chapter: chapter,
                percent: percent,
                note: note,
                url: url,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storyId,
                Value<int?> chapter = const Value.absent(),
                Value<int> percent = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> url = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => BookmarksCompanion.insert(
                id: id,
                storyId: storyId,
                chapter: chapter,
                percent: percent,
                note: note,
                url: url,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTable,
      BookmarkRow,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (
        BookmarkRow,
        BaseReferences<_$AppDatabase, $BookmarksTable, BookmarkRow>,
      ),
      BookmarkRow,
      PrefetchHooks Function()
    >;
typedef $$AiSummariesTableCreateCompanionBuilder =
    AiSummariesCompanion Function({
      required String id,
      required String storyId,
      required int upToChapter,
      required String body,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$AiSummariesTableUpdateCompanionBuilder =
    AiSummariesCompanion Function({
      Value<String> id,
      Value<String> storyId,
      Value<int> upToChapter,
      Value<String> body,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$AiSummariesTableFilterComposer
    extends Composer<_$AppDatabase, $AiSummariesTable> {
  $$AiSummariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get upToChapter => $composableBuilder(
    column: $table.upToChapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AiSummariesTableOrderingComposer
    extends Composer<_$AppDatabase, $AiSummariesTable> {
  $$AiSummariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get upToChapter => $composableBuilder(
    column: $table.upToChapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AiSummariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiSummariesTable> {
  $$AiSummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storyId =>
      $composableBuilder(column: $table.storyId, builder: (column) => column);

  GeneratedColumn<int> get upToChapter => $composableBuilder(
    column: $table.upToChapter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AiSummariesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiSummariesTable,
          AiSummaryRow,
          $$AiSummariesTableFilterComposer,
          $$AiSummariesTableOrderingComposer,
          $$AiSummariesTableAnnotationComposer,
          $$AiSummariesTableCreateCompanionBuilder,
          $$AiSummariesTableUpdateCompanionBuilder,
          (
            AiSummaryRow,
            BaseReferences<_$AppDatabase, $AiSummariesTable, AiSummaryRow>,
          ),
          AiSummaryRow,
          PrefetchHooks Function()
        > {
  $$AiSummariesTableTableManager(_$AppDatabase db, $AiSummariesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiSummariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiSummariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiSummariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storyId = const Value.absent(),
                Value<int> upToChapter = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiSummariesCompanion(
                id: id,
                storyId: storyId,
                upToChapter: upToChapter,
                body: body,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storyId,
                required int upToChapter,
                required String body,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AiSummariesCompanion.insert(
                id: id,
                storyId: storyId,
                upToChapter: upToChapter,
                body: body,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AiSummariesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiSummariesTable,
      AiSummaryRow,
      $$AiSummariesTableFilterComposer,
      $$AiSummariesTableOrderingComposer,
      $$AiSummariesTableAnnotationComposer,
      $$AiSummariesTableCreateCompanionBuilder,
      $$AiSummariesTableUpdateCompanionBuilder,
      (
        AiSummaryRow,
        BaseReferences<_$AppDatabase, $AiSummariesTable, AiSummaryRow>,
      ),
      AiSummaryRow,
      PrefetchHooks Function()
    >;
typedef $$ReadingQueueTableCreateCompanionBuilder =
    ReadingQueueCompanion Function({
      required String id,
      required String storyId,
      required int sortOrder,
      Value<int?> targetChapter,
      Value<String?> forDate,
      Value<int> rowid,
    });
typedef $$ReadingQueueTableUpdateCompanionBuilder =
    ReadingQueueCompanion Function({
      Value<String> id,
      Value<String> storyId,
      Value<int> sortOrder,
      Value<int?> targetChapter,
      Value<String?> forDate,
      Value<int> rowid,
    });

class $$ReadingQueueTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingQueueTable> {
  $$ReadingQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetChapter => $composableBuilder(
    column: $table.targetChapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get forDate => $composableBuilder(
    column: $table.forDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingQueueTable> {
  $$ReadingQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetChapter => $composableBuilder(
    column: $table.targetChapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get forDate => $composableBuilder(
    column: $table.forDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingQueueTable> {
  $$ReadingQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storyId =>
      $composableBuilder(column: $table.storyId, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get targetChapter => $composableBuilder(
    column: $table.targetChapter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get forDate =>
      $composableBuilder(column: $table.forDate, builder: (column) => column);
}

class $$ReadingQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingQueueTable,
          QueueRow,
          $$ReadingQueueTableFilterComposer,
          $$ReadingQueueTableOrderingComposer,
          $$ReadingQueueTableAnnotationComposer,
          $$ReadingQueueTableCreateCompanionBuilder,
          $$ReadingQueueTableUpdateCompanionBuilder,
          (
            QueueRow,
            BaseReferences<_$AppDatabase, $ReadingQueueTable, QueueRow>,
          ),
          QueueRow,
          PrefetchHooks Function()
        > {
  $$ReadingQueueTableTableManager(_$AppDatabase db, $ReadingQueueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storyId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int?> targetChapter = const Value.absent(),
                Value<String?> forDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingQueueCompanion(
                id: id,
                storyId: storyId,
                sortOrder: sortOrder,
                targetChapter: targetChapter,
                forDate: forDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storyId,
                required int sortOrder,
                Value<int?> targetChapter = const Value.absent(),
                Value<String?> forDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingQueueCompanion.insert(
                id: id,
                storyId: storyId,
                sortOrder: sortOrder,
                targetChapter: targetChapter,
                forDate: forDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingQueueTable,
      QueueRow,
      $$ReadingQueueTableFilterComposer,
      $$ReadingQueueTableOrderingComposer,
      $$ReadingQueueTableAnnotationComposer,
      $$ReadingQueueTableCreateCompanionBuilder,
      $$ReadingQueueTableUpdateCompanionBuilder,
      (QueueRow, BaseReferences<_$AppDatabase, $ReadingQueueTable, QueueRow>),
      QueueRow,
      PrefetchHooks Function()
    >;
typedef $$DevicesTableCreateCompanionBuilder =
    DevicesCompanion Function({
      required String id,
      required String name,
      required String kind,
      required DateTime lastSeenAt,
      Value<int> rowid,
    });
typedef $$DevicesTableUpdateCompanionBuilder =
    DevicesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> kind,
      Value<DateTime> lastSeenAt,
      Value<int> rowid,
    });

class $$DevicesTableFilterComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DevicesTableOrderingComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DevicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );
}

class $$DevicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DevicesTable,
          DeviceRow,
          $$DevicesTableFilterComposer,
          $$DevicesTableOrderingComposer,
          $$DevicesTableAnnotationComposer,
          $$DevicesTableCreateCompanionBuilder,
          $$DevicesTableUpdateCompanionBuilder,
          (DeviceRow, BaseReferences<_$AppDatabase, $DevicesTable, DeviceRow>),
          DeviceRow,
          PrefetchHooks Function()
        > {
  $$DevicesTableTableManager(_$AppDatabase db, $DevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> lastSeenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DevicesCompanion(
                id: id,
                name: name,
                kind: kind,
                lastSeenAt: lastSeenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String kind,
                required DateTime lastSeenAt,
                Value<int> rowid = const Value.absent(),
              }) => DevicesCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                lastSeenAt: lastSeenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DevicesTable,
      DeviceRow,
      $$DevicesTableFilterComposer,
      $$DevicesTableOrderingComposer,
      $$DevicesTableAnnotationComposer,
      $$DevicesTableCreateCompanionBuilder,
      $$DevicesTableUpdateCompanionBuilder,
      (DeviceRow, BaseReferences<_$AppDatabase, $DevicesTable, DeviceRow>),
      DeviceRow,
      PrefetchHooks Function()
    >;
typedef $$SyncStateTableCreateCompanionBuilder =
    SyncStateCompanion Function({
      required String id,
      required String entityType,
      required String entityId,
      required String op,
      required String payloadJson,
      required DateTime updatedAt,
      Value<bool> pending,
      Value<int> rowid,
    });
typedef $$SyncStateTableUpdateCompanionBuilder =
    SyncStateCompanion Function({
      Value<String> id,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> op,
      Value<String> payloadJson,
      Value<DateTime> updatedAt,
      Value<bool> pending,
      Value<int> rowid,
    });

class $$SyncStateTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pending => $composableBuilder(
    column: $table.pending,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStateTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pending => $composableBuilder(
    column: $table.pending,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get pending =>
      $composableBuilder(column: $table.pending, builder: (column) => column);
}

class $$SyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStateTable,
          SyncStateRow,
          $$SyncStateTableFilterComposer,
          $$SyncStateTableOrderingComposer,
          $$SyncStateTableAnnotationComposer,
          $$SyncStateTableCreateCompanionBuilder,
          $$SyncStateTableUpdateCompanionBuilder,
          (
            SyncStateRow,
            BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>,
          ),
          SyncStateRow,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableManager(_$AppDatabase db, $SyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> pending = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStateCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                op: op,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                pending: pending,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entityType,
                required String entityId,
                required String op,
                required String payloadJson,
                required DateTime updatedAt,
                Value<bool> pending = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStateCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                op: op,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                pending: pending,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStateTable,
      SyncStateRow,
      $$SyncStateTableFilterComposer,
      $$SyncStateTableOrderingComposer,
      $$SyncStateTableAnnotationComposer,
      $$SyncStateTableCreateCompanionBuilder,
      $$SyncStateTableUpdateCompanionBuilder,
      (
        SyncStateRow,
        BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>,
      ),
      SyncStateRow,
      PrefetchHooks Function()
    >;
typedef $$UserSettingsRowsTableCreateCompanionBuilder =
    UserSettingsRowsCompanion Function({
      required String id,
      required int dailyChapterLimit,
      required String readingDetection,
      required bool allowAiMetadata,
      required bool allowAiPageText,
      required bool allowCloudAi,
      required String aiProviderId,
      required String aiModel,
      required double chapterConfidenceThreshold,
      required int autoMarkMinDwellSeconds,
      Value<String> cloudAiEndpoint,
      Value<String> cloudAiKey,
      Value<int> dailyMinutesLimit,
      Value<bool> autoPushNotion,
      Value<int> rowid,
    });
typedef $$UserSettingsRowsTableUpdateCompanionBuilder =
    UserSettingsRowsCompanion Function({
      Value<String> id,
      Value<int> dailyChapterLimit,
      Value<String> readingDetection,
      Value<bool> allowAiMetadata,
      Value<bool> allowAiPageText,
      Value<bool> allowCloudAi,
      Value<String> aiProviderId,
      Value<String> aiModel,
      Value<double> chapterConfidenceThreshold,
      Value<int> autoMarkMinDwellSeconds,
      Value<String> cloudAiEndpoint,
      Value<String> cloudAiKey,
      Value<int> dailyMinutesLimit,
      Value<bool> autoPushNotion,
      Value<int> rowid,
    });

class $$UserSettingsRowsTableFilterComposer
    extends Composer<_$AppDatabase, $UserSettingsRowsTable> {
  $$UserSettingsRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyChapterLimit => $composableBuilder(
    column: $table.dailyChapterLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readingDetection => $composableBuilder(
    column: $table.readingDetection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowAiMetadata => $composableBuilder(
    column: $table.allowAiMetadata,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowAiPageText => $composableBuilder(
    column: $table.allowAiPageText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowCloudAi => $composableBuilder(
    column: $table.allowCloudAi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiProviderId => $composableBuilder(
    column: $table.aiProviderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiModel => $composableBuilder(
    column: $table.aiModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chapterConfidenceThreshold => $composableBuilder(
    column: $table.chapterConfidenceThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get autoMarkMinDwellSeconds => $composableBuilder(
    column: $table.autoMarkMinDwellSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cloudAiEndpoint => $composableBuilder(
    column: $table.cloudAiEndpoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cloudAiKey => $composableBuilder(
    column: $table.cloudAiKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyMinutesLimit => $composableBuilder(
    column: $table.dailyMinutesLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoPushNotion => $composableBuilder(
    column: $table.autoPushNotion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserSettingsRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserSettingsRowsTable> {
  $$UserSettingsRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyChapterLimit => $composableBuilder(
    column: $table.dailyChapterLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readingDetection => $composableBuilder(
    column: $table.readingDetection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowAiMetadata => $composableBuilder(
    column: $table.allowAiMetadata,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowAiPageText => $composableBuilder(
    column: $table.allowAiPageText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowCloudAi => $composableBuilder(
    column: $table.allowCloudAi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiProviderId => $composableBuilder(
    column: $table.aiProviderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiModel => $composableBuilder(
    column: $table.aiModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chapterConfidenceThreshold => $composableBuilder(
    column: $table.chapterConfidenceThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get autoMarkMinDwellSeconds => $composableBuilder(
    column: $table.autoMarkMinDwellSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cloudAiEndpoint => $composableBuilder(
    column: $table.cloudAiEndpoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cloudAiKey => $composableBuilder(
    column: $table.cloudAiKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyMinutesLimit => $composableBuilder(
    column: $table.dailyMinutesLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoPushNotion => $composableBuilder(
    column: $table.autoPushNotion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserSettingsRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserSettingsRowsTable> {
  $$UserSettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dailyChapterLimit => $composableBuilder(
    column: $table.dailyChapterLimit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get readingDetection => $composableBuilder(
    column: $table.readingDetection,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get allowAiMetadata => $composableBuilder(
    column: $table.allowAiMetadata,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get allowAiPageText => $composableBuilder(
    column: $table.allowAiPageText,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get allowCloudAi => $composableBuilder(
    column: $table.allowCloudAi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiProviderId => $composableBuilder(
    column: $table.aiProviderId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiModel =>
      $composableBuilder(column: $table.aiModel, builder: (column) => column);

  GeneratedColumn<double> get chapterConfidenceThreshold => $composableBuilder(
    column: $table.chapterConfidenceThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<int> get autoMarkMinDwellSeconds => $composableBuilder(
    column: $table.autoMarkMinDwellSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cloudAiEndpoint => $composableBuilder(
    column: $table.cloudAiEndpoint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cloudAiKey => $composableBuilder(
    column: $table.cloudAiKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyMinutesLimit => $composableBuilder(
    column: $table.dailyMinutesLimit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoPushNotion => $composableBuilder(
    column: $table.autoPushNotion,
    builder: (column) => column,
  );
}

class $$UserSettingsRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserSettingsRowsTable,
          UserSettingsRow,
          $$UserSettingsRowsTableFilterComposer,
          $$UserSettingsRowsTableOrderingComposer,
          $$UserSettingsRowsTableAnnotationComposer,
          $$UserSettingsRowsTableCreateCompanionBuilder,
          $$UserSettingsRowsTableUpdateCompanionBuilder,
          (
            UserSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $UserSettingsRowsTable,
              UserSettingsRow
            >,
          ),
          UserSettingsRow,
          PrefetchHooks Function()
        > {
  $$UserSettingsRowsTableTableManager(
    _$AppDatabase db,
    $UserSettingsRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserSettingsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> dailyChapterLimit = const Value.absent(),
                Value<String> readingDetection = const Value.absent(),
                Value<bool> allowAiMetadata = const Value.absent(),
                Value<bool> allowAiPageText = const Value.absent(),
                Value<bool> allowCloudAi = const Value.absent(),
                Value<String> aiProviderId = const Value.absent(),
                Value<String> aiModel = const Value.absent(),
                Value<double> chapterConfidenceThreshold = const Value.absent(),
                Value<int> autoMarkMinDwellSeconds = const Value.absent(),
                Value<String> cloudAiEndpoint = const Value.absent(),
                Value<String> cloudAiKey = const Value.absent(),
                Value<int> dailyMinutesLimit = const Value.absent(),
                Value<bool> autoPushNotion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserSettingsRowsCompanion(
                id: id,
                dailyChapterLimit: dailyChapterLimit,
                readingDetection: readingDetection,
                allowAiMetadata: allowAiMetadata,
                allowAiPageText: allowAiPageText,
                allowCloudAi: allowCloudAi,
                aiProviderId: aiProviderId,
                aiModel: aiModel,
                chapterConfidenceThreshold: chapterConfidenceThreshold,
                autoMarkMinDwellSeconds: autoMarkMinDwellSeconds,
                cloudAiEndpoint: cloudAiEndpoint,
                cloudAiKey: cloudAiKey,
                dailyMinutesLimit: dailyMinutesLimit,
                autoPushNotion: autoPushNotion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int dailyChapterLimit,
                required String readingDetection,
                required bool allowAiMetadata,
                required bool allowAiPageText,
                required bool allowCloudAi,
                required String aiProviderId,
                required String aiModel,
                required double chapterConfidenceThreshold,
                required int autoMarkMinDwellSeconds,
                Value<String> cloudAiEndpoint = const Value.absent(),
                Value<String> cloudAiKey = const Value.absent(),
                Value<int> dailyMinutesLimit = const Value.absent(),
                Value<bool> autoPushNotion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserSettingsRowsCompanion.insert(
                id: id,
                dailyChapterLimit: dailyChapterLimit,
                readingDetection: readingDetection,
                allowAiMetadata: allowAiMetadata,
                allowAiPageText: allowAiPageText,
                allowCloudAi: allowCloudAi,
                aiProviderId: aiProviderId,
                aiModel: aiModel,
                chapterConfidenceThreshold: chapterConfidenceThreshold,
                autoMarkMinDwellSeconds: autoMarkMinDwellSeconds,
                cloudAiEndpoint: cloudAiEndpoint,
                cloudAiKey: cloudAiKey,
                dailyMinutesLimit: dailyMinutesLimit,
                autoPushNotion: autoPushNotion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserSettingsRowsTable,
      UserSettingsRow,
      $$UserSettingsRowsTableFilterComposer,
      $$UserSettingsRowsTableOrderingComposer,
      $$UserSettingsRowsTableAnnotationComposer,
      $$UserSettingsRowsTableCreateCompanionBuilder,
      $$UserSettingsRowsTableUpdateCompanionBuilder,
      (
        UserSettingsRow,
        BaseReferences<_$AppDatabase, $UserSettingsRowsTable, UserSettingsRow>,
      ),
      UserSettingsRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StoriesTableTableManager get stories =>
      $$StoriesTableTableManager(_db, _db.stories);
  $$ChaptersTableTableManager get chapters =>
      $$ChaptersTableTableManager(_db, _db.chapters);
  $$ReadingSessionsTableTableManager get readingSessions =>
      $$ReadingSessionsTableTableManager(_db, _db.readingSessions);
  $$ReadingHistoryTableTableManager get readingHistory =>
      $$ReadingHistoryTableTableManager(_db, _db.readingHistory);
  $$DailyLimitsTableTableManager get dailyLimits =>
      $$DailyLimitsTableTableManager(_db, _db.dailyLimits);
  $$DailyReadingRecordsTableTableManager get dailyReadingRecords =>
      $$DailyReadingRecordsTableTableManager(_db, _db.dailyReadingRecords);
  $$CharactersTableTableManager get characters =>
      $$CharactersTableTableManager(_db, _db.characters);
  $$CharacterEventsTableTableManager get characterEvents =>
      $$CharacterEventsTableTableManager(_db, _db.characterEvents);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$AiSummariesTableTableManager get aiSummaries =>
      $$AiSummariesTableTableManager(_db, _db.aiSummaries);
  $$ReadingQueueTableTableManager get readingQueue =>
      $$ReadingQueueTableTableManager(_db, _db.readingQueue);
  $$DevicesTableTableManager get devices =>
      $$DevicesTableTableManager(_db, _db.devices);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
  $$UserSettingsRowsTableTableManager get userSettingsRows =>
      $$UserSettingsRowsTableTableManager(_db, _db.userSettingsRows);
}
