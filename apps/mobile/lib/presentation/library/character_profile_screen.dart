import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../domain/models/records.dart';
import '../../domain/repositories/repositories.dart';
import '../widgets/character_avatar.dart';
import 'character_avatar_picker_screen.dart';

final _storyCharacters = StreamProvider.family<List<StoryCharacter>, String>((ref, storyId) {
  return ref.watch(characterRepositoryProvider).watchForStory(storyId);
});

/// Full-screen profile of one character. Swipe left/right to move between the
/// characters of the story ([ids], in the order the list shows them).
/// Every edit is saved to the local database only (not sent to Notion).
class CharacterProfileScreen extends ConsumerStatefulWidget {
  const CharacterProfileScreen({
    super.key,
    required this.storyId,
    required this.ids,
    required this.initialIndex,
  });

  final String storyId;
  final List<String> ids;
  final int initialIndex;

  @override
  ConsumerState<CharacterProfileScreen> createState() => _CharacterProfileScreenState();
}

class _CharacterProfileScreenState extends ConsumerState<CharacterProfileScreen> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  // A page being closed saves its pending edits; this stops it from
  // bringing back a character that was just deleted.
  final _deleted = <String>{};

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _delete(StoryCharacter c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá nhân vật?'),
        content: Text('Xoá "${c.name}" khỏi danh sách.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xoá')),
        ],
      ),
    );
    if (ok != true) return;
    _deleted.add(c.id);
    await ref.read(characterRepositoryProvider).delete(c.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(_storyCharacters(widget.storyId)).value ?? const <StoryCharacter>[];
    final byId = {for (final c in list) c.id: c};
    final current = byId[widget.ids[_index]];
    return Scaffold(
      appBar: AppBar(
        title: Text(current == null ? '' : '${current.name}  (${_index + 1}/${widget.ids.length})'),
        actions: [
          if (current != null)
            IconButton(
              tooltip: 'Xoá nhân vật',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(current),
            ),
        ],
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: widget.ids.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (_, i) {
          final c = byId[widget.ids[i]];
          if (c == null) return const SizedBox.shrink();
          return _ProfilePage(key: ValueKey(c.id), character: c, deleted: _deleted);
        },
      ),
    );
  }
}

class _ProfilePage extends ConsumerStatefulWidget {
  const _ProfilePage({super.key, required this.character, required this.deleted});

  final StoryCharacter character;
  final Set<String> deleted;

  @override
  ConsumerState<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<_ProfilePage> {
  late final CharacterRepository _repo;
  late final _name = TextEditingController(text: widget.character.name);
  late final _age = TextEditingController(text: widget.character.age ?? '');
  late final _personality = TextEditingController(text: widget.character.personality ?? '');
  late final _appearance = TextEditingController(text: widget.character.appearance ?? '');
  late final _description = TextEditingController(text: widget.character.description ?? '');
  late final _relationships = TextEditingController(text: widget.character.relationships ?? '');
  late final _notes = TextEditingController(text: widget.character.notes ?? '');
  late String _role = widget.character.role ?? 'minor';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(characterRepositoryProvider);
  }

  @override
  void dispose() {
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
      _save();
    }
    for (final c in [_name, _age, _personality, _appearance, _description, _relationships, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _save);
  }

  String? _t(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  void _save({String? imageUrl}) {
    final c = widget.character;
    if (widget.deleted.contains(c.id)) return;
    // Rebuilt from scratch (not copyWith) so a field you cleared is really cleared.
    _repo.upsert(
      StoryCharacter(
        id: c.id,
        storyId: c.storyId,
        name: _t(_name) ?? c.name,
        role: _role,
        age: _t(_age),
        personality: _t(_personality),
        appearance: _t(_appearance),
        description: _t(_description),
        relationships: _t(_relationships),
        notes: _t(_notes),
        imageUrl: imageUrl ?? c.imageUrl,
        importantEvents: c.importantEvents,
        firstAppearance: c.firstAppearance,
        lastSeenChapter: c.lastSeenChapter,
      ),
    );
  }

  Future<void> _pickAvatar() async {
    final url = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => CharacterAvatarPickerScreen(initialQuery: _name.text.trim()),
      ),
    );
    if (url != null) _save(imageUrl: url);
  }

  Widget _field(TextEditingController c, String label, {int minLines = 1}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          minLines: minLines,
          maxLines: null,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          onChanged: (_) => _scheduleSave(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final c = widget.character;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: GestureDetector(
            onTap: _pickAvatar,
            child: CharacterAvatar(name: c.name, imageUrl: c.imageUrl, radius: 64),
          ),
        ),
        Center(
          child: TextButton.icon(
            onPressed: _pickAvatar,
            icon: const Icon(Icons.image_search, size: 18),
            label: const Text('Đổi ảnh đại diện'),
          ),
        ),
        const SizedBox(height: 8),
        _field(_name, 'Tên'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  initialValue: _role,
                  decoration: const InputDecoration(labelText: 'Vai trò', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'main', child: Text('Nhân vật chính')),
                    DropdownMenuItem(value: 'supporting', child: Text('Nhân vật phụ')),
                    DropdownMenuItem(value: 'minor', child: Text('Khác')),
                  ],
                  onChanged: (v) {
                    _role = v ?? _role;
                    _scheduleSave();
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: _field(_age, 'Tuổi')),
          ],
        ),
        if (c.firstAppearance != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Xuất hiện lần đầu: chap ${c.firstAppearance}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        _field(_personality, 'Tính cách', minLines: 2),
        _field(_appearance, 'Ngoại hình', minLines: 2),
        _field(_description, 'Mô tả', minLines: 3),
        _field(_relationships, 'Quan hệ với nhân vật khác', minLines: 2),
        _field(_notes, 'Ghi chú của bạn', minLines: 2),
      ],
    );
  }
}