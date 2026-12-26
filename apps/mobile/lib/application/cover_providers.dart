import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/di/providers.dart';
import '../domain/models/story.dart';

/// Stable key for a story's cover. The old provider was keyed by the whole
/// [Story] object, which has no value equality: every database update made a
/// brand-new key, so avatars re-loaded constantly and `invalidate(...)` after
/// picking a cover could miss the provider the avatar was actually watching.
typedef CoverKey = ({String id, String title});

extension StoryCoverKey on Story {
  CoverKey get coverKey => (id: id, title: title);
}

/// A story's cover URL: the saved/picked one if there is one, otherwise a
/// lookup by title (cached, including "not found" as an empty string).
final storyCoverProvider = FutureProvider.family<String?, CoverKey>((ref, key) async {
  final cache = ref.read(coverCacheStoreProvider);
  final cached = await cache.get(key.id);
  if (cached != null) return cached.isEmpty ? null : sharpenCoverUrl(cached);

  final covers = ref.read(coverImageServiceProvider);
  final before = covers.failures;
  final url = await covers.findCoverUrl(key.title);
  // Lỗi mạng thì không ghi nhớ "không có ảnh".
  if (url != null || covers.failures == before) await cache.set(key.id, url ?? '');
  return url == null ? null : sharpenCoverUrl(url);
});

/// AniList trả ảnh bìa khổ "large" (~230px) rất dễ vỡ trên màn hình nhiều điểm ảnh.
/// Cùng ảnh ở khổ lớn hơn nằm cạnh trong CDN nên đổi đường dẫn là có ảnh nét hơn,
/// kể cả với link đã lưu từ trước.
String sharpenCoverUrl(String url) =>
    url.contains('anilist.co') ? url.replaceFirst('/cover/medium/', '/cover/large/') : url;