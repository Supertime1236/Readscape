import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/cover_providers.dart';
import '../../domain/models/story.dart';
import '../theme.dart';
import 'cover_art.dart';
import 'status_badge.dart';

/// Ô truyện dạng lưới: ảnh bìa lớn, trạng thái, số chap, nút đọc nhanh.
class StoryTile extends ConsumerWidget {
  const StoryTile({
    super.key,
    required this.story,
    required this.onTap,
    this.onOpenTab,
    this.onToggleFavorite,
  });

  final Story story;
  final VoidCallback onTap;
  final VoidCallback? onOpenTab, onToggleFavorite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cover = ref.watch(storyCoverProvider(story.coverKey)).valueOrNull;
    final chapter = story.lastReadChapter ?? story.currentChapter;
    final total = story.totalChapters;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final small = theme.textTheme.bodySmall;
    final corner = BorderRadius.circular(20);

    // Kính mờ giả bằng nền trong: blur từng thẻ trong lưới sẽ giật.
    return Material(
      color: (dark ? const Color(0xFF24243A) : Colors.white).withValues(alpha: 0.82),
      shape: RoundedRectangleBorder(
        borderRadius: corner,
        side: BorderSide(color: Colors.white.withValues(alpha: dark ? 0.12 : 0.9)),
      ),
      elevation: 2,
      shadowColor: Colors.black26,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (cover != null)
                    CachedNetworkImage(
                      imageUrl: cover,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      placeholder: (_, _) => CoverArt(seed: story.title),
                      errorWidget: (_, _, _) => CoverArt(seed: story.title),
                    )
                  else
                    CoverArt(seed: story.title),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Brand.ink.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: StatusBadge(status: story.status),
                    ),
                  ),
                  Positioned(
                    right: 2,
                    top: 2,
                    child: IconButton(
                      tooltip: story.favorite ? 'Bỏ yêu thích' : 'Yêu thích',
                      onPressed: onToggleFavorite,
                      style: IconButton.styleFrom(backgroundColor: Brand.ink.withValues(alpha: 0.55)),
                      icon: Icon(
                        story.favorite ? Icons.favorite : Icons.favorite_border,
                        size: 20,
                        color: story.favorite ? const Color(0xFFFF4D8D) : Colors.white,
                      ),
                    ),
                  ),
                  if (onOpenTab != null)
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: IconButton.filled(
                        tooltip: 'Mở tab đọc',
                        onPressed: onOpenTab,
                        style: IconButton.styleFrom(
                            backgroundColor: Brand.sun, foregroundColor: Brand.ink),
                        icon: const Icon(Icons.play_arrow_rounded),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(story.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15, height: 1.2, fontWeight: FontWeight.w700)),
                  Text(story.author ?? 'Chưa rõ tác giả',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
                  Text(
                    chapter == null
                        ? 'Chưa đọc'
                        : 'Chap $chapter${total != null ? ' / $total' : ''}',
                    maxLines: 1,
                    style: small?.copyWith(
                        fontWeight: FontWeight.w700, color: theme.colorScheme.primary),
                  ),
                  if (chapter != null && total != null && total > 0) ...[
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: (chapter / total).clamp(0.0, 1.0),
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
