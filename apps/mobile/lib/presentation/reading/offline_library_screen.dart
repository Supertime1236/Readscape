import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/smart_offline/smart_offline_providers.dart';
import '../../core/di/providers.dart';
import '../../domain/models/story.dart';
import '../../domain/services/offline_service.dart';
import 'offline_reader_screen.dart';

/// Danh sách chap đã tải. Giữ lâu một dòng để chọn nhiều rồi xoá.
/// [storyId] != null thì chỉ hiện chap của bộ đó.
class OfflineLibraryScreen extends ConsumerStatefulWidget {
  const OfflineLibraryScreen({super.key, this.storyId});

  final String? storyId;

  @override
  ConsumerState<OfflineLibraryScreen> createState() => _OfflineLibraryScreenState();
}

class _OfflineLibraryScreenState extends ConsumerState<OfflineLibraryScreen> {
  late Future<List<OfflineChapter>> _future = _load();
  final _selected = <String>{};

  Future<List<OfflineChapter>> _load() =>
      ref.read(offlineServiceProvider).listAll(storyId: widget.storyId);

  void _reload() => setState(() => _future = _load());

  bool get _selecting => _selected.isNotEmpty;

  void _toggle(OfflineChapter c) => setState(() {
        if (!_selected.remove(c.key)) _selected.add(c.key);
      });

  Future<void> _deleteSelected(List<OfflineChapter> all) async {
    final picked = all.where((c) => _selected.contains(c.key)).toList();
    if (picked.isEmpty) return;
    final size = picked.fold<int>(0, (a, c) => a + c.bytes);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xoá ${picked.length} chap?'),
        content: Text('Giải phóng ${OfflineService.fmt(size)}. Có thể tải lại sau.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xoá')),
        ],
      ),
    );
    if (ok != true) return;
    // Bản Smart Offline phải xoá qua bộ quản lý để chỉ mục của nó cập nhật theo.
    final smart = await ref.read(smartManagerProvider.future);
    await smart.deleteEntries([for (final c in picked) c.key]);
    await ref.read(offlineServiceProvider).deleteMany(picked);
    _selected.clear();
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final stories = ref.watch(storiesProvider).valueOrNull ?? const <Story>[];
    final titles = {for (final s in stories) s.id: s.title};

    return FutureBuilder<List<OfflineChapter>>(
      future: _future,
      builder: (context, snap) {
        final all = snap.data ?? const <OfflineChapter>[];
        final total = all.fold<int>(0, (a, c) => a + c.bytes);

        final groups = <String, List<OfflineChapter>>{};
        for (final c in all) {
          groups.putIfAbsent(c.storyId, () => []).add(c);
        }

        return Scaffold(
          appBar: AppBar(
            leading: _selecting
                ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(_selected.clear),
                  )
                : null,
            title: Text(_selecting
                ? 'Đã chọn ${_selected.length}'
                : 'Chap đã tải (${all.length}) · ${OfflineService.fmt(total)}'),
            actions: [
              if (all.isNotEmpty)
                IconButton(
                  tooltip: 'Chọn tất cả',
                  icon: const Icon(Icons.select_all),
                  onPressed: () => setState(() {
                    if (_selected.length == all.length) {
                      _selected.clear();
                    } else {
                      _selected
                        ..clear()
                        ..addAll(all.map((c) => c.key));
                    }
                  }),
                ),
              if (_selecting)
                IconButton(
                  tooltip: 'Xoá đã chọn',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteSelected(all),
                ),
            ],
          ),
          body: !snap.hasData
              ? const Center(child: CircularProgressIndicator())
              : all.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Chưa tải chap nào. Mở một chap trong tab đọc, bấm nút tải ở thanh trên.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView(
                      children: [
                        for (final entry in groups.entries) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    titles[entry.key] ?? 'Bộ đã xoá',
                                    style: Theme.of(context).textTheme.titleSmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => setState(() {
                                    final keys = entry.value.map((c) => c.key);
                                    if (keys.every(_selected.contains)) {
                                      _selected.removeAll(keys);
                                    } else {
                                      _selected.addAll(keys);
                                    }
                                  }),
                                  child: const Text('Chọn cả bộ'),
                                ),
                              ],
                            ),
                          ),
                          for (final c in entry.value)
                            ListTile(
                              selected: _selected.contains(c.key),
                              leading: _selecting
                                  ? Checkbox(
                                      value: _selected.contains(c.key),
                                      onChanged: (_) => _toggle(c),
                                    )
                                  : const Icon(Icons.download_done),
                              title: Text('Chap ${c.chapter}'),
                              subtitle: Text(
                                '${c.auto ? 'Smart Offline' : c.quality.label} · ${c.pages} ảnh · ${OfflineService.fmt(c.bytes)}',
                              ),
                              onLongPress: () => _toggle(c),
                              onTap: () async {
                                if (_selecting) {
                                  _toggle(c);
                                  return;
                                }
                                if (c.auto) {
                                  // Ghi nhận đã mở để Smart Offline dọn dẹp đúng thứ tự.
                                  ref.read(smartManagerProvider).valueOrNull?.touch(c.key);
                                }
                                await Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => OfflineReaderScreen(
                                      storyId: c.storyId,
                                      title: titles[c.storyId] ?? 'Chap đã tải',
                                      chapter: c.chapter,
                                    ),
                                  ),
                                );
                                if (mounted) _reload();
                              },
                            ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
        );
      },
    );
  }
}