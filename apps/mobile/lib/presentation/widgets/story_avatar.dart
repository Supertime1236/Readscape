import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/cover_providers.dart';
import '../../domain/models/story.dart';

class StoryAvatar extends ConsumerWidget {
  const StoryAvatar({super.key, required this.story, this.size = 40});

  final Story story;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coverAsync = ref.watch(storyCoverProvider(story.coverKey));
    final url = coverAsync.valueOrNull;

    if (url == null) {
      return _LetterAvatar(title: story.title, size: size);
    }

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        // Manga/manhwa covers are portrait with the character's face
        // usually in the upper portion — a plain center-crop tends to cut
        // it off, so bias the crop toward the top instead. This is a
        // simple heuristic, not real face detection.
        alignment: Alignment.topCenter,
        placeholder: (_, _) => _LetterAvatar(title: story.title, size: size),
        errorWidget: (_, _, _) => _LetterAvatar(title: story.title, size: size),
      ),
    );
  }
}

class _LetterAvatar extends StatelessWidget {
  const _LetterAvatar({required this.title, required this.size});

  final String title;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: scheme.primaryContainer,
      child: Text(
        title.isEmpty ? '?' : title.characters.first.toUpperCase(),
        style: TextStyle(color: scheme.onPrimaryContainer),
      ),
    );
  }
}