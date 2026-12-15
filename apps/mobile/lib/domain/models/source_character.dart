/// A character as listed by an external database (AniList, MyAnimeList).
class SourceCharacter {
  const SourceCharacter({
    required this.name,
    this.aliases = const [],
    this.role = 'minor',
    this.imageUrl,
    this.description,
  });

  final String name;
  final List<String> aliases;

  /// 'main', 'supporting' or 'minor'.
  final String role;
  final String? imageUrl;
  final String? description;
}

/// The series a database matched for a story title, with its characters.
class SeriesCharacters {
  const SeriesCharacters({
    required this.source,
    required this.title,
    required this.isBl,
    this.synopsis,
    this.otherTitles = const [],
    this.characters = const [],
  });

  /// "AniList" or "MyAnimeList".
  final String source;
  final String title;

  /// Whether the database tags this series as Boys' Love.
  final bool isBl;
  final String? synopsis;
  final List<String> otherTitles;
  final List<SourceCharacter> characters;
}