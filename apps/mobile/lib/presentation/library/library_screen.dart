import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../application/notion_two_way_sync.dart';
import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';
import '../reading/open_reading_tab.dart';
import '../widgets/story_tile.dart';
import 'add_story_sheet.dart';
import 'cover_repair_dialog.dart';
import 'story_detail_screen.dart';

enum _LibrarySort {
  defaultOrder('Mặc định'),
  recent('Đọc gần nhất'),
  highestChapter('Chap cao nhất'),
  longestUnread('Lâu chưa đọc');

  const _LibrarySort(this.label);
  final String label;
}

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  String? _notionFilter;
  StoryStatus? _statusFilter;
  String _query = '';
  bool _syncing = false;
  _LibrarySort _sort = _LibrarySort.defaultOrder;
  bool _onlyFavorite = false;
  final _tagFilter = <String>{}; // a story must have ALL the selected tags

  void _sortStories(List<Story> list) {
    int chap(Story s) => s.lastReadChapter ?? s.currentChapter ?? 0;
    switch (_sort) {
      case _LibrarySort.defaultOrder:
        return;
      case _LibrarySort.recent:
        // Never-read stories go last.
        list.sort((a, b) {
          final x = a.lastReadAt, y = b.lastReadAt;
          if (x == null && y == null) return b.updatedAt.compareTo(a.updatedAt);
          if (x == null) return 1;
          if (y == null) return -1;
          return y.compareTo(x);
        });
      case _LibrarySort.highestChapter:
        list.sort((a, b) => chap(b).compareTo(chap(a)));
      case _LibrarySort.longestUnread:
        // Oldest last-read date first; stories never read go last.
        list.sort((a, b) {
          final x = a.lastReadAt, y = b.lastReadAt;
          if (x == null && y == null) return 0;
          if (x == null) return 1;
          if (y == null) return -1;
          return x.compareTo(y);
        });
    }
  }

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

  bool _showFilters = false;

  int get _activeFilterCount =>
      (_notionFilter != null ? 1 : 0) +
      (_onlyFavorite ? 1 : 0) +
      _tagFilter.length +
      (_sort != _LibrarySort.defaultOrder ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final stories = ref.watch(storiesProvider).valueOrNull ?? const <Story>[];

    // Built from whatever is actually in the library — nothing hard-coded —
    // so it reflects the user's own Notion categories, however many exist.
    final notionLabels = <String>{
      for (final s in stories)
        if ((s.customStatusLabel ?? '').trim().isNotEmpty) s.customStatusLabel!.trim(),
    }.toList()
      ..sort();

    final normalizedQuery = _query.trim().toLowerCase();
    final filtered = stories.where((story) {
      final matchesFilter = _notionFilter == null || story.customStatusLabel == _notionFilter;
      final matchesStatus = _statusFilter == null || story.status == _statusFilter;
      final matchesQuery = normalizedQuery.isEmpty ||
          story.title.toLowerCase().contains(normalizedQuery) ||
          (story.author ?? '').toLowerCase().contains(normalizedQuery) ||
          (story.customStatusLabel ?? '').toLowerCase().contains(normalizedQuery);
      final matchesFavorite = !_onlyFavorite || story.favorite;
      final matchesTags = _tagFilter.every(story.tags.contains);
      return matchesFilter && matchesStatus && matchesQuery && matchesFavorite && matchesTags;
    }).toList();
    _sortStories(filtered);

    // Tags in the library, most used first.
    final tagCounts = <String, int>{};
    for (final s in stories) {
      for (final t in s.tags) {
        final tag = t.trim();
        if (tag.isNotEmpty) tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }
    }
    final allTags = tagCounts.keys.toList()
      ..sort((a, b) {
        final byCount = tagCounts[b]!.compareTo(tagCounts[a]!);
        return byCount != 0 ? byCount : a.compareTo(b);
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thư viện'),
        actions: [
          IconButton(
            tooltip: 'Đồng bộ Notion',
            onPressed: _syncing ? null : _syncNotion,
            icon: _syncing
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.sync),
          ),
          IconButton(
            icon: const Icon(Icons.image_search),
            tooltip: 'Tìm lại ảnh bìa (AI)',
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const CoverRepairDialog(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.open_in_browser),
            tooltip: 'Mở tất cả đang đọc trong Chrome',
            onPressed: () => _openAllReadingInChrome(context, stories),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => const AddStorySheet(),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Thêm truyện'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
            child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Tìm bộ truyện...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(99),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Bộ lọc',
            onPressed: () => setState(() => _showFilters = !_showFilters),
            icon: Badge(
              isLabelVisible: _activeFilterCount > 0,
              label: Text('$_activeFilterCount'),
              child: Icon(_showFilters ? Icons.expand_less : Icons.tune),
            ),
          ),
        ],
      ),
    ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Row(
              children: [
                FilterChip(
                  visualDensity: VisualDensity.compact,
                  label: const Text('Tất cả'),
                  selected: _statusFilter == null,
                  onSelected: (_) => setState(() => _statusFilter = null),
                ),
                const SizedBox(width: 8),
                ...StoryStatus.values.map(
                  (status) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(status.label),
                      selected: _statusFilter == status,
                      onSelected: (_) => setState(() => _statusFilter = status),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_showFilters && notionLabels.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Mọi nhãn'),
                  selected: _notionFilter == null,
                  onSelected: (_) => setState(() => _notionFilter = null),
                ),
                const SizedBox(width: 8),
                ...notionLabels.map(
                  (label) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(label),
                      selected: _notionFilter == label,
                      onSelected: (_) => setState(() => _notionFilter = label),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_showFilters)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                PopupMenuButton<_LibrarySort>(
                  tooltip: 'Sắp xếp',
                  initialValue: _sort,
                  onSelected: (v) => setState(() => _sort = v),
                  itemBuilder: (_) => [
                    for (final s in _LibrarySort.values)
                      CheckedPopupMenuItem(value: s, checked: s == _sort, child: Text(s.label)),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.sort, size: 18),
                    label: Text(_sort.label),
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: Icon(
                    _onlyFavorite ? Icons.favorite : Icons.favorite_border,
                    size: 18,
                    color: const Color(0xFFFF4D8D),
                  ),
                  label: const Text('Yêu thích'),
                  selected: _onlyFavorite,
                  onSelected: (v) => setState(() => _onlyFavorite = v),
                ),
                for (final tag in allTags)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: FilterChip(
                      label: Text('#$tag'),
                      selected: _tagFilter.contains(tag),
                      onSelected: (on) => setState(() {
                        if (on) {
                          _tagFilter.add(tag);
                        } else {
                          _tagFilter.remove(tag);
                        }
                      }),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      stories.isEmpty
                          ? 'Thư viện trống. Thêm truyện hoặc dán URL.'
                          : 'Không có truyện nào khớp bộ lọc.',
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _syncNotion,
                    child: GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 150),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.6,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final story = filtered[i];
                      return StoryTile(
                        story: story,
                        onOpenTab: () => openReadingTab(context, story),
                        onTap: () {
                          ref.read(activeStoryIdProvider.notifier).state = story.id;
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => StoryDetailScreen(storyId: story.id),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  ),
          ),
        ],
      ),
    );
  }
}