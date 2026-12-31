import 'package:flutter/material.dart';

import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';
import '../../domain/models/tag_catalog.dart';

enum LibrarySort {
  defaultOrder('Mặc định'),
  recent('Đọc gần nhất'),
  highestChapter('Chap cao nhất'),
  longestUnread('Lâu chưa đọc');

  const LibrarySort(this.label);
  final String label;
}

/// Bộ lọc của Thư viện, giữ nguyên quy tắc lọc và sắp xếp cũ.
class LibraryFilter {
  StoryStatus? status;
  String? notion;
  final tags = <String>{}; // truyện phải có TẤT CẢ tag đã chọn
  bool favorite = false;
  LibrarySort sort = LibrarySort.defaultOrder;

  int get count =>
      (status != null ? 1 : 0) +
      (notion != null ? 1 : 0) +
      tags.length +
      (favorite ? 1 : 0) +
      (sort != LibrarySort.defaultOrder ? 1 : 0);

  void clear() {
    status = null;
    notion = null;
    tags.clear();
    favorite = false;
    sort = LibrarySort.defaultOrder;
  }

  List<Story> apply(List<Story> stories, String query) {
    final q = query.trim().toLowerCase();
    bool has(String? text) => (text ?? '').toLowerCase().contains(q);
    final list = stories
        .where((s) =>
            (notion == null || s.customStatusLabel == notion) &&
            (status == null || s.status == status) &&
            (q.isEmpty || has(s.title) || has(s.author) || has(s.customStatusLabel)) &&
            (!favorite || s.favorite) &&
            tags.every(s.tags.contains))
        .toList();
    int chap(Story s) => s.lastReadChapter ?? s.currentChapter ?? 0;
    // Truyện chưa đọc bao giờ luôn xếp cuối.
    int byRead(Story a, Story b, int direction) {
      final x = a.lastReadAt, y = b.lastReadAt;
      if (x == null || y == null) return x == y ? 0 : (x == null ? 1 : -1);
      return direction * x.compareTo(y);
    }

    switch (sort) {
      case LibrarySort.defaultOrder:
        break;
      case LibrarySort.recent:
        list.sort((a, b) => a.lastReadAt == null && b.lastReadAt == null
            ? b.updatedAt.compareTo(a.updatedAt)
            : byRead(a, b, -1));
      case LibrarySort.highestChapter:
        list.sort((a, b) => chap(b).compareTo(chap(a)));
      case LibrarySort.longestUnread:
        list.sort((a, b) => byRead(a, b, 1));
    }
    return list;
  }
}

Future<void> showLibraryFilterSheet(
  BuildContext context, {
  required LibraryFilter filter,
  required List<Story> stories,
  required VoidCallback onChanged,
  List<String> liked = const [],
}) {
  final labels = {
    for (final s in stories)
      if ((s.customStatusLabel ?? '').trim().isNotEmpty) s.customStatusLabel!.trim(),
  }.toList()
    ..sort();
  final counts = <String, int>{};
  for (final t in stories.expand((s) => s.tags)) {
    if (t.trim().isNotEmpty) counts[t] = (counts[t] ?? 0) + 1;
  }
  final known = tagCatalog.values.expand((e) => e).toSet();
  final custom = counts.keys.where((t) => !known.contains(t)).toList()..sort();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setSheet) {
        void change(VoidCallback f) {
          setSheet(f);
          onChanged();
        }

        Widget group(String title, List<Widget> chips) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 4, children: chips),
                ],
              ),
            );
        Widget chip(String label, bool on, VoidCallback f) =>
            FilterChip(label: Text(label), selected: on, onSelected: (_) => change(f));

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                group('Trạng thái truyện', [
                  chip('Tất cả', filter.status == null, () => filter.status = null),
                  for (final s in StoryStatus.values)
                    chip(s.label, filter.status == s, () => filter.status = s),
                ]),
                if (labels.isNotEmpty)
                  group('Nhãn Notion', [
                    chip('Mọi nhãn', filter.notion == null, () => filter.notion = null),
                    for (final l in labels)
                      chip(l, filter.notion == l, () => filter.notion = l),
                  ]),
                for (final g in {
                  if (liked.isNotEmpty) 'Tag bạn thích': liked,
                  ...tagCatalog,
                  if (custom.isNotEmpty) 'Tag riêng': custom,
                }.entries)
                  ExpansionTile(
                    title: Text(g.key),
                    subtitle: g.value.any(filter.tags.contains)
                        ? Text(g.value.where(filter.tags.contains).join(', '))
                        : null,
                    tilePadding: EdgeInsets.zero,
                    shape: const Border(),
                    childrenPadding: const EdgeInsets.only(bottom: 8),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(spacing: 8, runSpacing: 4, children: [
                        for (final t in g.value)
                          chip(counts[t] == null ? t : '$t (${counts[t]})', filter.tags.contains(t),
                              () => filter.tags.remove(t) ? null : filter.tags.add(t)),
                      ]),
                    ],
                  ),
                group('Yêu thích', [
                  chip('Chỉ truyện yêu thích', filter.favorite,
                      () => filter.favorite = !filter.favorite),
                ]),
                group('Sắp xếp', [
                  for (final s in LibrarySort.values)
                    chip(s.label, filter.sort == s, () => filter.sort = s),
                ]),
                TextButton(onPressed: () => change(filter.clear), child: const Text('Xóa bộ lọc')),
              ],
            ),
          ),
        );
      },
    ),
  );
}
