import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../application/reading_taste.dart';
import '../../application/notion_two_way_sync.dart';
import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';
import '../reading/open_reading_tab.dart';
import '../widgets/motion.dart';
import '../widgets/readscape_loading.dart';
import '../widgets/story_tile.dart';
import 'add_story_sheet.dart';
import 'catalog_screen.dart';
import 'cover_repair_dialog.dart';
import 'library_filter.dart';
import 'story_detail_screen.dart';

const _batch = 20;

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _filter = LibraryFilter();
  String _query = '';
  bool _syncing = false;
  int _shown = _batch;
  bool _growing = false;

    /// Two-way sync with Notion, then the list refreshes by itself (it watches
  /// the database). Used by the app bar button and pull-to-refresh.
  Future<void> _syncNotion() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    final result = await ref.read(notionTwoWaySyncProvider).sync();
    if (!mounted) return;
    setState(() => _syncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.ok ? 'Notion: ${result.summary}' : result.summary)),
    );
  }

  Future<void> _openAllReadingInChrome(BuildContext context, List<Story> stories) async {
    final targets = stories
        .where((s) => s.status == StoryStatus.reading && s.sourceUrl != null)
        .toList();
    final missingUrl =
        stories.where((s) => s.status == StoryStatus.reading && (s.sourceUrl ?? '').trim().isEmpty).length;

    if (targets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            missingUrl > 0
                ? 'Không có link để mở ($missingUrl bộ đang đọc chưa có Source URL).'
                : 'Không có bộ nào đang đọc.',
          ),
        ),
      );
      return;
    }

    var opened = 0;
    for (final story in targets) {
      final uri = Uri.tryParse(story.sourceUrl!);
      if (uri == null) continue;
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (ok) opened++;
      // Small delay so Android/Chrome reliably opens each link as its own
      // tab instead of dropping rapid back-to-back launch intents.
      await Future.delayed(const Duration(milliseconds: 400));
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Đã mở $opened/${targets.length} bộ trong Chrome'
            '${missingUrl > 0 ? ' ($missingUrl bộ khác chưa có link).' : '.'}',
          ),
        ),
      );
    }
  }

  void _changed([VoidCallback? f]) => setState(() {
        f?.call();
        _shown = _batch;
      });

  /// Gần cuối danh sách thì hiện thêm một đợt, mỗi khung hình chỉ một lần.
  bool _onScroll(ScrollNotification n, int total) {
    if (!_growing && _shown < total && n.metrics.extentAfter < 600) {
      _growing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _growing = false;
        if (mounted) setState(() => _shown += _batch);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(storiesProvider);
    final stories = async.valueOrNull ?? const <Story>[];
    final filtered = _filter.apply(stories, _query);
    final theme = Theme.of(context);

    Widget active(String label, VoidCallback remove) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: InputChip(label: Text(label), onDeleted: () => _changed(remove)),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thư viện'),
        actions: [
          IconButton(
            tooltip: 'Danh mục truyện có sẵn',
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const CatalogScreen())),
            icon: const Icon(Icons.travel_explore),
          ),
          IconButton(
            tooltip: 'Đồng bộ Notion',
            onPressed: _syncing ? null : _syncNotion,
            icon: _syncing
                ? const SizedBox(
                    width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.sync),
          ),
          PopupMenuButton<VoidCallback>(
            onSelected: (run) => run(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => showDialog<void>(
                    context: context, builder: (_) => const CoverRepairDialog()),
                child: const Text('Tìm lại ảnh bìa (AI)'),
              ),
              PopupMenuItem(
                value: () => _openAllReadingInChrome(context, stories),
                child: const Text('Mở tất cả đang đọc trong Chrome'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(addStoryRoute()),
        icon: const Icon(Icons.add),
        label: const Text('Thêm truyện'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
            child: Row(children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => _changed(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Tìm bộ truyện...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    isDense: true,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Bộ lọc',
                onPressed: () => showLibraryFilterSheet(context,
                    filter: _filter,
                    stories: stories,
                    liked: [...?ref.read(tasteProvider).valueOrNull?.tags],
                        onChanged: _changed),
                icon: Badge(
                  isLabelVisible: _filter.count > 0,
                  label: Text('${_filter.count}'),
                  child: const Icon(Icons.tune),
                ),
              ),
            ]),
          ),
          if (_filter.count > 0)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                if (_filter.status != null)
                  active(_filter.status!.label, () => _filter.status = null),
                if (_filter.notion != null) active(_filter.notion!, () => _filter.notion = null),
                for (final t in _filter.tags) active('#$t', () => _filter.tags.remove(t)),
                if (_filter.favorite) active('Yêu thích', () => _filter.favorite = false),
                if (_filter.sort != LibrarySort.defaultOrder)
                  active(_filter.sort.label, () => _filter.sort = LibrarySort.defaultOrder),
              ]),
            ),
          Expanded(
            child: async.isLoading && !async.hasValue
                ? const ReadscapeLoading()
                : async.hasError
                    ? Center(
                        child: TextButton(
                          onPressed: () => ref.invalidate(storiesProvider),
                          child: const Text('Không tải được thư viện. Thử lại'),
                        ),
                      )
                    : filtered.isEmpty
                        ? Center(
                            child: stories.isEmpty
                                ? FilledButton.icon(
                                    onPressed: () => Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                            builder: (_) => const CatalogScreen())),
                                    icon: const Icon(Icons.travel_explore),
                                    label: const Text('Chọn truyện từ danh mục'),
                                  )
                                : const Text('Không có truyện nào khớp bộ lọc.'),
                          )
                        : RefreshIndicator(
                            onRefresh: _syncNotion,
                            child: NotificationListener<ScrollNotification>(
                              onNotification: (n) => _onScroll(n, filtered.length),
                              child: _grid(filtered),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _grid(List<Story> list) => LayoutBuilder(
        builder: (context, box) {
          final width = (box.maxWidth - 16 * 2 - 12) / 2;
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 150),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 12,
              // Bìa theo bề ngang, phần chữ cao thêm khi người dùng phóng chữ.
              mainAxisExtent: width * 1.35 + MediaQuery.textScalerOf(context).scale(100),
            ),
            itemCount: list.length < _shown ? list.length : _shown,
            itemBuilder: (context, i) {
              final story = list[i];
              return GestureDetector(
                key: ValueKey(story.id),
                onLongPress: () => _storyActions(context, ref, story),
                child: FadeIn(child: PressScale(child: StoryTile(
                story: story,
                onOpenTab: () => openReadingTab(context, story),
                onToggleFavorite: () => ref
                    .read(libraryControllerProvider.notifier)
                    .save(story.copyWith(favorite: !story.favorite)),
                onTap: () {
                  ref.read(activeStoryIdProvider.notifier).state = story.id;
                  Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => StoryDetailScreen(storyId: story.id)));
                },
              ))));
            },
          );
        },
      );
}

/// Giữ lâu một bộ truyện: danh sách thao tác.
Future<void> _storyActions(BuildContext context, WidgetRef ref, Story story) async {
  final library = ref.read(libraryControllerProvider.notifier);
  final action = await showModalBottomSheet<String>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(title: Text(story.title, maxLines: 2, overflow: TextOverflow.ellipsis)),
        const Divider(height: 1),
        for (final (id, icon, label) in [
          ('read', Icons.menu_book, 'Đọc ngay'),
          ('detail', Icons.info_outline, 'Xem chi tiết'),
          ('fav', Icons.favorite_border, story.favorite ? 'Bỏ yêu thích' : 'Yêu thích'),
          ('delete', Icons.delete_outline, 'Xoá khỏi thư viện'),
        ])
          ListTile(leading: Icon(icon), title: Text(label), onTap: () => Navigator.pop(ctx, id)),
      ]),
    ),
  );
  if (action == null || !context.mounted) return;
  if (action == 'read') {
    await openReadingTab(context, story);
  } else if (action == 'detail') {
    await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => StoryDetailScreen(storyId: story.id)));
  } else if (action == 'fav') {
    await library.save(story.copyWith(favorite: !story.favorite));
  } else {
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
    if (ok == true) await library.delete(story.id);
  }
}
