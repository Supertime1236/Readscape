import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../application/character_generator.dart';
import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/records.dart';
import '../../domain/models/story.dart';
import '../../domain/services/anilist_service.dart';
import '../../domain/services/finish_predictor.dart';
import '../../domain/services/sync_conflict_resolver.dart';
import '../widgets/ai_assistant_panel.dart';
import '../widgets/character_avatar.dart';
import '../widgets/status_badge.dart';
import '../widgets/story_avatar.dart';
import '../widgets/story_link_menu.dart';
import '../reading/in_app_browser_screen.dart';
import '../reading/offline_library_screen.dart';
import 'character_profile_screen.dart';
import 'cover_picker_screen.dart';
import '../../application/cover_providers.dart';
import '../widgets/cover_tint.dart';
import '../widgets/soft_glass.dart';
import '../reading/emotions.dart';
import '../widgets/tag_section.dart';

List<String> extractCharacterNamesFromAi(String rawText) {
  final names = rawText
      .split(RegExp(r'\r?\n'))
      .map((line) => line
          .replaceFirst(RegExp(r'^[\-\*\d\.\)\s]+'), '')
          .replaceFirst(RegExp(r'^[•\-\s]+'), '')
          .trim())
      .where((line) => line.isNotEmpty)
      .where((line) => !_isAiErrorText(line))
      .where((line) => _looksLikeName(line))
      .toSet()
      .toList();

  return names;
}

bool _isAiErrorText(String text) {
  final normalized = text.toLowerCase();
  final markers = [
    'khong tim thay',
    'không tìm thấy',
    'khong goi duoc',
    'không gọi được',
    'cloud ai',
    'timeout',
    'future not completed',
    'lỗi',
    'error',
    'failed',
    'cau hinh',
    'chua cau hinh',
    'chưa cấu hình',
    'chưa có',
    'chua co',
    'ghi chú',
    'notes',
  ];
  return markers.any(normalized.contains);
}

bool _looksLikeName(String text) {
  if (text.length < 2 || text.length > 60) return false;
  if (text.split(RegExp(r'\s+')).length > 5) return false;
  if (RegExp(r'\d').hasMatch(text)) return false;
  if (!RegExp(r'[A-Za-zÀ-ỹ]').hasMatch(text)) return false;
  if (RegExp(r'[^A-Za-zÀ-ỹ\s\-.]').hasMatch(text)) {
    return false;
  }
  return true;
}

class StoryDetailScreen extends ConsumerStatefulWidget {
  const StoryDetailScreen({super.key, required this.storyId});
  final String storyId;

  @override
  ConsumerState<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends ConsumerState<StoryDetailScreen> {
  bool _charBusy = false;

  @override
  void initState() {
    super.initState();
    // Can't change a provider while the tree is building; do it right after.
    Future(() {
      if (mounted) ref.read(activeStoryIdProvider.notifier).state = widget.storyId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stories = ref.watch(storiesProvider).valueOrNull ?? const <Story>[];
    final story = stories.where((s) => s.id == widget.storyId).firstOrNull;
    if (story == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Không tìm thấy truyện')),
      );
    }

    final characters = ref.watch(_characters(widget.storyId));
    final sessions = ref.watch(_sessions(widget.storyId));

    final coverUrl = ref.watch(storyCoverProvider(story.coverKey)).valueOrNull;
    final tint = coverUrl == null
        ? null
        : ref
            .watch(coverSchemeProvider((coverUrl, Theme.of(context).brightness)))
            .valueOrNull;

    // Cả trang chi tiết đổi màu theo bìa đang xem.
    return Theme(
      data: Theme.of(context).copyWith(colorScheme: tint),
      child: GlassBackground(child: Scaffold(
      appBar: AppBar(
        title: Text(story.title),
        actions: [
          StoryLinkMenu(story: story),
          IconButton(
            icon: Icon(story.favorite ? Icons.favorite : Icons.favorite_border),
            onPressed: () => ref.read(libraryControllerProvider.notifier).save(
                  story.copyWith(favorite: !story.favorite),
                ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text('Xoá "${story.title}"?'),
                  content: const Text('Ghi chú, nhân vật, cảnh đã lưu và lịch sử của bộ này '
                      'cũng bị xoá. Không thể hoàn tác.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xoá')),
                  ],
                ),
              );
              if (ok != true || !context.mounted) return;
              await ref.read(libraryControllerProvider.notifier).delete(story.id);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => CoverPickerScreen(story: story)),
                ),
                child: Stack(
                  children: [
                    StoryAvatar(story: story, size: 72),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit, size: 14),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(status: story.status),
                        if ((story.customStatusLabel ?? '').isNotEmpty)
                          LabelBadge(label: story.customStatusLabel!),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Chapter ${story.lastReadChapter ?? story.currentChapter ?? '—'}'
                        '${story.totalChapters != null ? ' / ${story.totalChapters}' : ''}'),
                    if (story.author != null) Text(story.author!),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: story.computedProgress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
          Consumer(builder: (context, ref, _) {
            final p = predictFinish(
              ref.watch(_history(story.id)).valueOrNull ?? const [],
              story.totalChapters,
              story.lastReadChapter ?? story.currentChapter ?? 0,
              DateTime.now(),
            );
            if (p == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Dự đoán đọc xong: ${p.date.day}/${p.date.month}/${p.date.year} '
                '(còn ${p.daysLeft} ngày, ~${p.perDay.toStringAsFixed(1)} chap/ngày)',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            );
          }),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              ref.read(activeStoryIdProvider.notifier).state = story.id;
              ref.read(shellTabIndexProvider.notifier).state = 2;
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Tiếp tục đọc'),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: const Text('Thêm vào queue'),
                onPressed: () => ref.read(libraryControllerProvider.notifier).addToQueue(story),
              ),
              ...StoryStatus.values.map(
                (st) => ChoiceChip(
                  label: Text(st.label),
                  selected: story.status == st,
                  onSelected: (_) => ref
                      .read(libraryControllerProvider.notifier)
                      .save(story.copyWith(status: st)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          EmotionChart(storyId: story.id),
          TagSection(story: story),
          const SizedBox(height: 16),
          Text('Notes', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _NotesField(story: story),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.download_done),
            title: const Text('Chap đã tải'),
            subtitle: const Text('Đọc ngoại tuyến, xem dung lượng, xoá nhiều chap'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => OfflineLibraryScreen(storyId: story.id),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _BookmarksSection(story: story),
          sessions.when(
            data: (list) {
              final views = list
                  .where((s) => s.chapter != null)
                  .map(
                    (s) => DeviceProgressView(
                      device: s.device,
                      chapter: s.chapter!,
                      lastSeenAt: s.lastSeenAt,
                      confirmed: s.completed,
                    ),
                  )
                  .toList();
              final resolved = const SyncConflictResolver().resolve(views);
              if (views.isEmpty) return const SizedBox.shrink();
              return SoftCard(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...views.map(
                        (v) => Text(
                          'Tiến độ trên ${v.device}: Chapter ${v.chapter}'
                          '${v.confirmed ? '' : ' (chưa xác nhận)'}',
                        ),
                      ),
                      if (resolved.needsUserChoice)
                        TextButton(
                          onPressed: () {
                            final ch = resolved.suggestedChapter;
                            if (ch == null) return;
                            ref.read(libraryControllerProvider.notifier).save(
                                  story.copyWith(currentChapter: ch, lastReadChapter: ch),
                                );
                          },
                          child: Text('Bạn muốn tiếp tục từ Chapter ${resolved.suggestedChapter}?'),
                        ),
                    ],
                  ),
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (e, _) => Text('$e'),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Characters', style: Theme.of(context).textTheme.titleMedium),
              if (_charBusy)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          characters.when(
            data: (list) => Column(
              children: [
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Chưa có nhân vật. Bấm "Tạo bằng AI" để tự tìm theo tên truyện '
                      '(nhân vật chính, nhân vật phụ, ảnh, tính cách, quan hệ).',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ..._characterGroups(list),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: () => _addCharacter(story),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Thêm thủ công'),
                    ),
                    TextButton.icon(
                      onPressed: _charBusy ? null : () => _importCharactersFromAniList(story),
                      icon: const Icon(Icons.auto_awesome, size: 16),
                      label: const Text('Tìm từ AniList'),
                    ),
                    TextButton.icon(
                      onPressed: _charBusy ? null : () => _generateCharactersWithAi(story),
                      icon: const Icon(Icons.smart_toy_outlined, size: 16),
                      label: const Text('Tạo bằng AI'),
                    ),
                  ],
                ),
              ],
            ),
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('$e'),
          ),
          const SizedBox(height: 16),
          AiAssistantPanel(story: story),
        ],
      ),
    )),
    );
  }

  Future<void> _importCharactersFromAniList(Story story) async {
    setState(() => _charBusy = true);
    List<AniListCharacterResult> results;
    try {
      results = await ref.read(aniListServiceProvider).findCharacters(story.title);
    } catch (e) {
      if (mounted) {
        setState(() => _charBusy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi tìm kiếm: $e')));
      }
      return;
    }
    if (!mounted) return;
    setState(() => _charBusy = false);
    if (results.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không tìm thấy nhân vật nào trên AniList cho bộ này.')),
      );
      return;
    }

    final selected = <AniListCharacterResult>{...results.where((r) => r.role == 'MAIN')};
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.75,
            builder: (sheetContext, scrollController) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Chọn nhân vật', style: Theme.of(sheetContext).textTheme.titleMedium),
                      FilledButton(
                        onPressed: () => Navigator.pop(sheetContext, true),
                        child: Text('Thêm ${selected.length}'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: results.length,
                    itemBuilder: (itemContext, i) {
                      final c = results[i];
                      final isSelected = selected.contains(c);
                      return CheckboxListTile(
                        value: isSelected,
                        onChanged: (v) => setSheetState(() {
                          if (v ?? false) {
                            selected.add(c);
                          } else {
                            selected.remove(c);
                          }
                        }),
                        secondary: CircleAvatar(
                          backgroundImage:
                              c.imageUrl != null ? CachedNetworkImageProvider(c.imageUrl!) : null,
                          child: c.imageUrl == null ? const Icon(Icons.person) : null,
                        ),
                        title: Text(c.name),
                        subtitle: Text(
                          [c.roleLabel, if (c.description != null) c.description!].join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true || selected.isEmpty) return;
    for (final c in selected) {
      await ref.read(characterRepositoryProvider).upsert(
            StoryCharacter(
              id: const Uuid().v4(),
              storyId: story.id,
              name: c.name,
              role: switch (c.role) {
                'MAIN' => 'main',
                'SUPPORTING' => 'supporting',
                _ => 'minor',
              },
              description: c.description,
              imageUrl: c.imageUrl,
            ),
          );
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Đã thêm ${selected.length} nhân vật.')));
    }
  }

  /// Builds this story's characters from its TITLE (always treated as a BL
  /// series): AniList / MyAnimeList supply the cast and the portraits, the
  /// Cloud AI adds roles, personality and relationships — and everything is
  /// saved straight into the story. The notes are never read.
  Future<void> _generateCharactersWithAi(Story story) async {
    final chapter = story.lastReadChapter ?? story.currentChapter ?? 0;
    final allowSpoilers = await _askSpoilerLevel(chapter);
    if (allowSpoilers == null || !mounted) return;

    setState(() => _charBusy = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đang tìm nhân vật theo tên truyện... có thể mất 10-40 giây.'),
        duration: Duration(seconds: 8),
      ),
    );

    CharacterGenerationSummary summary;
    try {
      summary = await ref
          .read(characterGeneratorProvider)
          .generate(story, allowSpoilers: allowSpoilers);
    } catch (e) {
      summary = CharacterGenerationSummary(error: 'Lỗi không mong muốn: $e');
    }
    if (!mounted) return;
    setState(() => _charBusy = false);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    if (!summary.ok) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Chưa tạo được nhân vật'),
          content: SingleChildScrollView(child: Text(summary.error!)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đóng')),
          ],
        ),
      );
      return;
    }

    final done = <String>[
      if (summary.added > 0)
        'Đã thêm ${summary.added} nhân vật (${summary.main} chính, ${summary.supporting} phụ)',
      if (summary.updated > 0) 'bổ sung thông tin cho ${summary.updated} nhân vật có sẵn',
      if (summary.added == 0 && summary.updated == 0) 'Không có nhân vật mới',
    ].join(', ');
    final from = [
      ...summary.sources,
      if (summary.usedAi) 'AI',
    ].join(' + ');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 10),
        content: Text(
          '$done. ${summary.withImage} có ảnh. Nguồn: ${from.isEmpty ? 'AI' : from}.'
          '${summary.notice == null ? '' : '\n${summary.notice}'}'
          '\nAI có thể sai — hãy kiểm tra, sửa hoặc xoá nếu cần.',
        ),
      ),
    );
  }

  /// Returns true when the user accepts spoilers, false for spoiler-safe,
  /// null when they cancel.
  Future<bool?> _askSpoilerLevel(int chapter) {
    var allow = false;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Tạo nhân vật bằng AI'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tìm theo tên bộ truyện (luôn hiểu là truyện BL), không dùng Notes: nhân vật '
                'chính, nhân vật phụ, ảnh đại diện, tính cách và mối quan hệ.',
              ),
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('An toàn')),
                  ButtonSegment(value: true, label: Text('Đầy đủ (spoiler)')),
                ],
                selected: {allow},
                onSelectionChanged: (v) => setLocal(() => allow = v.first),
              ),
              const SizedBox(height: 8),
              Text(
                allow
                    ? 'Có thể lộ diễn biến và quan hệ về sau.'
                    : (chapter > 0
                        ? 'Chỉ nhân vật/quan hệ đã xuất hiện tới chap $chapter bạn đã đọc.'
                        : 'Chưa có chap đã đọc: chỉ nhân vật chính ở phần mở đầu.'),
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
            FilledButton(onPressed: () => Navigator.pop(ctx, allow), child: const Text('Tạo')),
          ],
        ),
      ),
    );
  }

  List<Widget> _characterGroups(List<StoryCharacter> list) {
    const order = ['main', 'supporting', 'other'];
    const titles = {
      'main': 'Nhân vật chính',
      'supporting': 'Nhân vật phụ',
      'other': 'Khác',
    };
    final groups = <String, List<StoryCharacter>>{for (final k in order) k: []};
    for (final c in list) {
      final key = c.role == 'main'
          ? 'main'
          : (c.role == 'supporting' ? 'supporting' : 'other');
      groups[key]!.add(c);
    }
    final widgets = <Widget>[];
    final ids = [for (final key in order) for (final c in groups[key]!) c.id];
    for (final key in order) {
      final items = groups[key]!;
      if (items.isEmpty) continue;
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${titles[key]} (${items.length})',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ),
      );
      for (final c in items) {
        widgets.add(
          _CharacterTile(
            character: c,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CharacterProfileScreen(
                  storyId: c.storyId,
                  ids: ids,
                  initialIndex: ids.indexOf(c.id),
                ),
              ),
            ),
          ),
        );
      }
    }
    return widgets;
  }

  Future<void> _addCharacter(Story story) async {
    final result = await _showCharacterEditor();
    if (result == null) return;
    await ref.read(characterRepositoryProvider).upsert(
          StoryCharacter(
            id: const Uuid().v4(),
            storyId: story.id,
            name: result.name,
            role: result.role,
            personality: result.personality,
            relationships: result.relationships,
            description: result.description,
            imageUrl: result.imageUrl,
            firstAppearance: story.lastReadChapter,
            lastSeenChapter: story.lastReadChapter,
          ),
        );
  }

  Future<_CharacterEditResult?> _showCharacterEditor({StoryCharacter? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final personalityCtrl = TextEditingController(text: existing?.personality ?? '');
    final relationshipsCtrl = TextEditingController(
      text: _cleanRelationships(existing?.relationships) ?? '',
    );
    final descriptionCtrl = TextEditingController(
      text: existing?.description ?? existing?.importantEvents ?? '',
    );
    final imageCtrl = TextEditingController(text: existing?.imageUrl ?? '');
    var role = existing?.role ?? 'minor';

    String? nullIfBlank(TextEditingController c) {
      final t = c.text.trim();
      return t.isEmpty ? null : t;
    }

    return showDialog<_CharacterEditResult>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Thêm nhân vật' : 'Sửa nhân vật'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  autofocus: existing == null,
                  decoration: const InputDecoration(labelText: 'Tên'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'Vai trò'),
                  items: const [
                    DropdownMenuItem(value: 'main', child: Text('Nhân vật chính')),
                    DropdownMenuItem(value: 'supporting', child: Text('Nhân vật phụ')),
                    DropdownMenuItem(value: 'minor', child: Text('Khác')),
                  ],
                  onChanged: (v) => setLocal(() => role = v ?? role),
                ),
                TextField(
                  controller: personalityCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Tính cách'),
                ),
                TextField(
                  controller: relationshipsCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Mối quan hệ'),
                ),
                TextField(
                  controller: descriptionCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Mô tả (ngoại hình, vai trò...)'),
                ),
                TextField(
                  controller: imageCtrl,
                  decoration: const InputDecoration(labelText: 'URL ảnh đại diện (tùy chọn)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
            FilledButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                Navigator.pop(
                  ctx,
                  _CharacterEditResult(
                    name: name,
                    role: role,
                    personality: nullIfBlank(personalityCtrl),
                    relationships: nullIfBlank(relationshipsCtrl),
                    description: nullIfBlank(descriptionCtrl),
                    imageUrl: nullIfBlank(imageCtrl),
                  ),
                );
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Characters imported before roles existed kept their role label in the
/// "relationships" field; that isn't a relationship, so hide it.
String? _cleanRelationships(String? raw) {
  final t = raw?.trim();
  if (t == null || t.isEmpty) return null;
  const legacyLabels = {'Nhân vật chính', 'Phụ', 'Nền', 'Do AI tạo'};
  return legacyLabels.contains(t) ? null : t;
}

class _CharacterEditResult {
  _CharacterEditResult({
    required this.name,
    required this.role,
    this.personality,
    this.relationships,
    this.description,
    this.imageUrl,
  });
  final String name;
  final String role;
  final String? personality;
  final String? relationships;
  final String? description;
  final String? imageUrl;
}

class _CharacterTile extends StatelessWidget {
  const _CharacterTile({required this.character, required this.onTap});

  final StoryCharacter character;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = character;
    final description = c.description ?? c.importantEvents;

    // At most 3 lines in total; everything else is in the profile.
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      isThreeLine: true,
      leading: CharacterAvatar(name: c.name, imageUrl: c.imageUrl),
      title: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (c.personality != null)
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: 'Tính cách: ',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: c.personality),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          if (description != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                description,
                maxLines: c.personality != null ? 2 : 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}

final _storyBookmarks = StreamProvider.family<List<StoryBookmark>, String>((ref, storyId) {
  return ref.watch(bookmarkRepositoryProvider).watchForStory(storyId);
});

/// Scenes saved from the reader. Tap one to reopen that page at that spot.
class _BookmarksSection extends ConsumerWidget {
  const _BookmarksSection({required this.story});

  final Story story;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(_storyBookmarks(story.id)).value ?? const <StoryBookmark>[];
    if (list.isEmpty) return const SizedBox.shrink();
    final repo = ref.read(bookmarkRepositoryProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cảnh đã lưu (${list.length})', style: Theme.of(context).textTheme.titleMedium),
          for (final b in list)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.bookmark_outline),
              title: Text(b.label),
              subtitle: b.note.isEmpty ? null : Text(b.note, maxLines: 2, overflow: TextOverflow.ellipsis),
              onTap: () {
                if (b.url == null) return;
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => InAppBrowserScreen(
                      initialStory: story,
                      startUrl: b.url,
                      startRatio: b.percent / 100,
                    ),
                  ),
                );
              },
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Xoá cảnh',
                onPressed: () {
                  repo.delete(b.id);
                  ScaffoldMessenger.of(context)
                    ..clearSnackBars()
                    ..showSnackBar(
                      SnackBar(
                        content: const Text('Đã xoá cảnh.'),
                        action: SnackBarAction(label: 'Hoàn tác', onPressed: () => repo.add(b)),
                      ),
                    );
                },
              ),
            ),
        ],
      ),
    );
  }
}

final _characters = StreamProvider.family<List<StoryCharacter>, String>((ref, id) {
  return ref.watch(characterRepositoryProvider).watchForStory(id);
});

final _sessions = FutureProvider.family<List<ReadingSession>, String>((ref, id) {
  return ref.watch(sessionRepositoryProvider).forStory(id);
});

class _NotesField extends ConsumerStatefulWidget {
  const _NotesField({required this.story});
  final Story story;

  @override
  ConsumerState<_NotesField> createState() => _NotesFieldState();
}

class _NotesFieldState extends ConsumerState<_NotesField> {
  late final TextEditingController _controller;
  Timer? _debounce;
  late final _library = ref.read(libraryControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.story.notes ?? '');
    _library; // lấy sẵn, vì trong dispose không dùng được ref
  }

  @override
  void didUpdateWidget(covariant _NotesField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.story.notes != widget.story.notes &&
        _controller.text != (widget.story.notes ?? '')) {
      _controller.text = widget.story.notes ?? '';
    }
  }

  @override
  void dispose() {
    // Thoát ngay sau khi gõ: lưu nốt chữ cuối thay vì bỏ.
    if (_debounce?.isActive ?? false) {
      _library.save(widget.story.copyWith(notes: _controller.text));
    }
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      maxLines: 4,
      decoration: const InputDecoration(
        hintText: 'Ghi chú không spoiler cho chính bạn',
        border: OutlineInputBorder(),
      ),
      onChanged: (v) {
        _debounce?.cancel();
        _debounce = Timer(const Duration(milliseconds: 450), () {
          ref.read(libraryControllerProvider.notifier).save(widget.story.copyWith(notes: v));
        });
      },
    );
  }
}
final _history = FutureProvider.autoDispose.family<List<ReadingHistoryEntry>, String>((ref, id) {
  // Đọc lại lịch sử khi truyện thay đổi.
  ref.watch(storiesProvider);
  return ref.watch(historyRepositoryProvider).forStory(id);
});
