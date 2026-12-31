import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../domain/models/story.dart';
import '../../domain/models/tag_catalog.dart';

/// Tag của một truyện, bấm "Sửa tag" để chọn.
class TagSection extends ConsumerWidget {
  const TagSection({super.key, required this.story});
  final Story story;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(storyRepositoryProvider);
    final picked = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _TagPicker(initial: story.tags),
    );
    if (picked == null) return;
    final latest = await repo.getById(story.id);
    if (latest != null) await repo.upsert(latest.copyWith(tags: picked));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text('Tag', style: Theme.of(context).textTheme.titleMedium)),
            TextButton.icon(
              onPressed: () => _edit(context, ref),
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('Sửa tag'),
            ),
          ]),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in story.tags) Chip(label: Text(t)),
          ]),
        ],
      );
}

class _TagPicker extends StatefulWidget {
  const _TagPicker({required this.initial});
  final List<String> initial;

  @override
  State<_TagPicker> createState() => _TagPickerState();
}

class _TagPickerState extends State<_TagPicker> {
  late final _picked = {...widget.initial};
  final _custom = TextEditingController();

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  void _add() {
    final t = _custom.text.trim();
    if (t.isEmpty) return;
    setState(() => _picked.add(t));
    _custom.clear();
  }

  @override
  Widget build(BuildContext context) {
    final known = tagCatalog.values.expand((e) => e).toSet();
    final groups = {
      ...tagCatalog,
      'Tag riêng': [..._picked.where((t) => !known.contains(t))],
    };
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(children: [
        TextField(
          controller: _custom,
          onSubmitted: (_) => _add(),
          decoration: InputDecoration(
            labelText: 'Thêm tag riêng',
            isDense: true,
            suffixIcon: IconButton(icon: const Icon(Icons.add), onPressed: _add),
          ),
        ),
        Expanded(
          child: ListView(children: [
            for (final g in groups.entries)
              if (g.value.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Text(g.key, style: Theme.of(context).textTheme.titleSmall),
                ),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final t in g.value)
                    FilterChip(
                      label: Text(t),
                      selected: _picked.contains(t),
                      onSelected: (on) => setState(() => on ? _picked.add(t) : _picked.remove(t)),
                    ),
                ]),
              ],
          ]),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: () => Navigator.pop(context, _picked.toList()),
          child: Text('Lưu (${_picked.length} tag)'),
        ),
      ]),
    );
  }
}
