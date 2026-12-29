import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/notion_sync_controller.dart';
import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';
import '../../domain/notion/notion_models.dart';
import '../../domain/services/catalog_service.dart';
import '../../domain/services/notion_push_service.dart';
import '../reading/online_search_screen.dart';
import '../reading/open_reading_tab.dart';
import '../widgets/cover_art.dart';

final _catalogProvider = FutureProvider.autoDispose((ref) => fetchCatalog());

String _key(String s) => s.toLowerCase().replaceAll(RegExp(r'[\s\p{P}\p{S}]', unicode: true), '');

/// Tìm trong danh mục chung, thêm vào thư viện (và Notion riêng), rồi gắn link.
class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  String _query = '';
  bool _adding = false;

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _add(CatalogItem item) async {
    if (_adding) return;
    setState(() => _adding = true);
    try {
      final all = await ref.read(storyRepositoryProvider).getAll();
      var story = all.where((s) => _key(s.title) == _key(item.title)).firstOrNull;
      story ??= await ref.read(libraryControllerProvider.notifier).createManual(
            title: item.title,
            author: item.author,
            totalChapters: item.chapters,
            status: StoryStatus.reading,
            sourceUrl: item.url,
          );
      story = await _copyToMyNotion(story);
      if (!mounted) return;
      // Có link thì đọc luôn, chưa có thì hỏi link rồi mới đọc.
      if ((story.sourceUrl ?? '').isEmpty) {
        await _askLink(story);
      } else {
        await openReadingTab(context, story);
      }
    } catch (e) {
      if (mounted) _say('Chưa thêm được: $e');
    }
    if (mounted) setState(() => _adding = false);
  }

  /// Đã đăng nhập Notion mà chưa có database thì tạo một cái trống.
  Future<NotionConfig> _ensureDatabase() async {
    final store = ref.read(notionConfigStoreProvider);
    var config = await store.load();
    if ((config.token ?? '').isEmpty || config.isConfigured) return config;
    final database = await ref.read(notionServiceProvider).createLibraryDatabase(
        token: config.token!);
    await ref.read(notionSyncControllerProvider.notifier).selectDatabase(database);
    config = await store.load();
    return config;
  }

  Future<void> _createNow() async {
    setState(() => _adding = true);
    try {
      await _ensureDatabase();
      if (mounted) _say('Đã tạo database "Truyện của tôi" trong Notion.');
    } catch (e) {
      if (mounted) _say('Chưa tạo được database: $e');
    }
    if (mounted) setState(() => _adding = false);
  }

  /// Chép bộ này sang database Notion của người dùng, nếu đã kết nối.
  Future<Story> _copyToMyNotion(Story story) async {
    if ((story.notionPageId ?? '').isNotEmpty) return story;
    try {
      final config = await _ensureDatabase();
      if (!config.isConfigured) return story;
      final api = ref.read(notionServiceProvider);
      final titleProp = config.fieldMapping.titleProp;
      // Đã có dòng trùng tên thì dùng lại, không tạo đôi.
      final rows = await api.queryDatabase(token: config.token!, databaseId: config.databaseId!);
      final old = rows.where((r) => _key(r.text(titleProp) ?? '') == _key(story.title));
      final pageId = old.isNotEmpty
          ? old.first.pageId
          : await api.createPage(
              token: config.token!,
              databaseId: config.databaseId!,
              properties: {
                titleProp: {
                  'title': [
                    {
                      'text': {'content': story.title},
                    },
                  ],
                },
              },
            );
      final linked = story.copyWith(notionPageId: pageId);
      await ref.read(libraryControllerProvider.notifier).save(linked);
      await _push(config, linked);
      return linked;
    } catch (e) {
      if (mounted) _say('Đã thêm vào máy, chưa chép sang Notion: $e');
      return story;
    }
  }

  /// Đẩy chapter, trạng thái, link lên dòng Notion của người dùng.
  Future<void> _push(NotionConfig config, Story story) async {
    if (!config.isConfigured) return;
    final api = ref.read(notionServiceProvider);
    var full = config;
    if (full.propertyTypes.isEmpty) {
      full = full.copyWith(
          propertyTypes: await api.retrievePropertyTypes(
              token: full.token!, databaseId: full.databaseId!));
    }
    await NotionPushService(api).pushStory(config: full, story: story);
  }

  Future<void> _askLink(Story story) async {
    var link = story.sourceUrl ?? '';
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text('Đã thêm "${story.title}"'),
        content: TextFormField(
          initialValue: link,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(labelText: 'Dán link đọc (nếu có)'),
          onChanged: (v) => link = v,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Để sau')),
          TextButton(onPressed: () => Navigator.pop(ctx, 'search'), child: const Text('Tự tìm')),
          FilledButton(onPressed: () => Navigator.pop(ctx, 'save'), child: const Text('Lưu link')),
        ],
      ),
    );
    if (!mounted) return;
    if (choice == 'search') {
      // Màn tìm online tự lưu link khi người dùng chọn kết quả.
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => OnlineSearchScreen(story: story)));
    } else if (choice == 'save') {
      final uri = Uri.tryParse(link.trim());
      if (uri == null || !uri.scheme.startsWith('http')) {
        _say('Link phải bắt đầu bằng http hoặc https.');
        return;
      }
      final updated = story.copyWith(sourceUrl: uri.toString(), sourceWebsite: uri.host);
      await ref.read(libraryControllerProvider.notifier).save(updated);
      await _push(await ref.read(notionConfigStoreProvider).load(), updated);
      if (mounted) await openReadingTab(context, updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(_catalogProvider);
    final notion = ref.watch(notionSyncControllerProvider).config;
    final signedIn = (notion.token ?? '').isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh mục truyện'),
        bottom: _adding
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4), child: LinearProgressIndicator())
            : null,
      ),
      body: catalog.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(_catalogProvider),
            child: Text('$e\nThử lại', textAlign: TextAlign.center),
          ),
        ),
        data: (items) {
          final q = _key(_query);
          final found = [
            for (final i in items)
              if (_key('${i.title}${i.author ?? ''}').contains(q)) i,
          ];
          return Column(
            children: [
              if (!signedIn || !notion.isConfigured)
                ListTile(
                  leading: const Icon(Icons.cloud_outlined),
                  title: Text(signedIn
                      ? 'Tạo database trống trong Notion của bạn'
                      : 'Kết nối Notion để có danh sách riêng (không bắt buộc)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _adding
                      ? null
                      : signedIn
                          ? _createNow
                          : ref.read(notionSyncControllerProvider.notifier).startConnect,
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search), hintText: 'Tìm tên truyện, tác giả'),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: found.isEmpty
                    ? const Center(child: Text('Không có bộ nào khớp.'))
                    : ListView.builder(
                        itemCount: found.length,
                        itemBuilder: (_, i) {
                          final item = found[i];
                          return ListTile(
                            leading: SizedBox(
                              width: 40,
                              child: item.cover == null
                                  ? CoverArt(seed: item.title)
                                  : CachedNetworkImage(imageUrl: item.cover!, fit: BoxFit.cover),
                            ),
                            title: Text(item.title),
                            subtitle: Text(item.genres.take(3).join(', ')),
                            trailing: const Icon(Icons.add),
                            onTap: () => _add(item),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
