import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';

/// Online gallery of character portraits (AniList). Pops with the chosen URL.
class CharacterAvatarPickerScreen extends ConsumerStatefulWidget {
  const CharacterAvatarPickerScreen({super.key, required this.initialQuery});

  final String initialQuery;

  @override
  ConsumerState<CharacterAvatarPickerScreen> createState() => _State();
}

class _State extends ConsumerState<CharacterAvatarPickerScreen> {
  late final _query = TextEditingController(text: widget.initialQuery);
  List<({String name, String url})> _results = const [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _query.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await ref.read(aniListServiceProvider).searchCharacterImages(q);
      if (!mounted) return;
      setState(() {
        _results = r;
        _loading = false;
        if (r.isEmpty) _error = 'Không tìm thấy ảnh nào. Thử tên tiếng Anh/romaji của nhân vật.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Lỗi tìm kiếm: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chọn ảnh đại diện')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _query,
                    decoration: const InputDecoration(
                      labelText: 'Tên nhân vật',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: _search, icon: const Icon(Icons.search)),
              ],
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(_error!, style: Theme.of(context).textTheme.bodySmall),
            ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.68,
              ),
              itemCount: _results.length,
              itemBuilder: (context, i) {
                final r = _results[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => Navigator.of(context).pop(r.url),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: GridTile(
                      footer: GridTileBar(
                        backgroundColor: Colors.black54,
                        title: Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      child: CachedNetworkImage(
                        imageUrl: r.url,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => const ColoredBox(color: Colors.black12),
                        errorWidget: (_, _, _) => const Icon(Icons.broken_image_outlined),
                      ),
                    ),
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