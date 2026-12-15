import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/cover_providers.dart';
import '../../core/di/providers.dart';
import '../../domain/models/story.dart';
import '../../domain/services/anilist_service.dart';

class CoverPickerScreen extends ConsumerStatefulWidget {
  const CoverPickerScreen({super.key, required this.story});

  final Story story;

  @override
  ConsumerState<CoverPickerScreen> createState() => _CoverPickerScreenState();
}

class _CoverPickerScreenState extends ConsumerState<CoverPickerScreen> {
  late final _queryController = TextEditingController(text: widget.story.title);
  List<AniListCoverResult> _results = const [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _queryController.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await ref.read(aniListServiceProvider).searchCovers(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _loading = false;
        if (results.isEmpty) _error = 'Không tìm thấy ảnh nào cho từ khoá này.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Lỗi tìm kiếm: $e';
      });
    }
  }

  Future<void> _pick(String url) async {
    await ref.read(coverCacheStoreProvider).set(widget.story.id, url);
    ref.invalidate(storyCoverProvider(widget.story.coverKey));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _resetToAuto() async {
    await ref.read(coverCacheStoreProvider).clear(widget.story.id);
    ref.invalidate(storyCoverProvider(widget.story.coverKey));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chọn ảnh bìa'),
        actions: [
          TextButton(
            onPressed: _resetToAuto,
            child: const Text('Dùng lại tự động'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _queryController,
                    decoration: const InputDecoration(
                      labelText: 'Từ khoá tìm kiếm',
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
                  onTap: () => _pick(r.imageUrl),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: r.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const ColoredBox(color: Colors.black12),
                      errorWidget: (_, _, _) => const Icon(Icons.broken_image_outlined),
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