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
  const StoryTile({super.key, required this.story, required this.onTap, this.onOpenTab});

  final Story story;
  final VoidCallback onTap;
  final VoidCallback? onOpenTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cover = ref.watch(storyCoverProvider(story.coverKey)).valueOrNull;
    final chapter = story.lastReadChapter ?? story.currentChapter;
    final label = (story.customStatusLabel ?? '').trim();

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (cover != null)
                    CachedNetworkImage(
                      imageUrl: cover,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                      alignment: Alignment.topCenter,
                      placeholder: (_, _) => CoverArt(seed: story.title),
                      errorWidget: (_, _, _) => CoverArt(seed: story.title),
                    )
                  else
                    CoverArt(seed: story.title),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xCC140A2B)],
                        stops: [0.55, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Brand.ink.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: StatusBadge(status: story.status),
                    ),
                  ),
                  if (story.favorite)
                    const Positioned(
                      right: 8,
                      top: 8,
                      child: Icon(Icons.favorite, size: 20, color: Color(0xFFFF4D8D)),
                    ),
                  if (chapter != null)
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: Text(
                        'Chap $chapter${story.totalChapters != null ? ' / ${story.totalChapters}' : ''}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ),
                  if (onOpenTab != null)
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Semantics(
                        button: true,
                        label: 'Mở tab đọc',
                        child: GestureDetector(
                          onTap: onOpenTab,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(shape: BoxShape.circle, color: Brand.sun),
                            child: const Icon(Icons.play_arrow_rounded, color: Brand.ink),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            story.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, height: 1.2),
          ),
          if (label.isNotEmpty)
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}