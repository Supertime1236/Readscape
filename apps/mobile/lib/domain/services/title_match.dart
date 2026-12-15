String normalizeTitle(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();

/// Alternative spellings of one title worth searching for: the title itself,
/// without bracketed bits, and each side of "A / B", "A | B", "A - B".
List<String> titleVariants(String raw) {
  final out = <String>[];
  void add(String s) {
    final t = s.trim();
    if (t.length < 2) return;
    if (out.any((e) => e.toLowerCase() == t.toLowerCase())) return;
    out.add(t);
  }

  add(raw);
  add(raw.replaceAll(RegExp(r'[\(\[\{（【].*?[\)\]\}）】]'), ' '));
  for (final part in raw.split(RegExp(r'\s*[/|｜•·–—]\s*|\s+-\s+'))) {
    add(part);
  }
  return out;
}

/// True when [query] and any of [candidates] are plausibly the same title.
///
/// Search APIs answer with *something* for almost any query, usually the most
/// popular fuzzy hit, which is how wrong covers end up on the wrong story.
/// So a result only counts if its title (or one of its alternative titles)
/// is equal to the query, mostly contained in it, or shares most of its words.
bool titlesMatch(String query, Iterable<String?> candidates) {
  final q = normalizeTitle(query);
  if (q.isEmpty) return false;
  final qTokens = q.split(' ').where((t) => t.isNotEmpty).toSet();

  for (final c in candidates) {
    if (c == null) continue;
    final n = normalizeTitle(c);
    if (n.isEmpty) continue;
    if (n == q) return true;

    final shorter = n.length < q.length ? n : q;
    final longer = n.length < q.length ? q : n;
    if (shorter.length >= 4 && longer.contains(shorter) && shorter.length / longer.length >= 0.5) {
      return true;
    }

    final nTokens = n.split(' ').where((t) => t.isNotEmpty).toSet();
    final union = qTokens.union(nTokens).length;
    if (union > 0 && qTokens.intersection(nTokens).length / union >= 0.6) return true;
  }
  return false;
}

/// True only when [query] is exactly one of [candidates] (ignoring case and
/// punctuation). Used to accept a series that is NOT tagged Boys' Love: since
/// we only ever look up BL stories, a same-named non-BL series is most
/// likely a different work, so we only trust it on an exact title match.
bool titleEquals(String query, Iterable<String?> candidates) {
  final q = normalizeTitle(query);
  if (q.isEmpty) return false;
  for (final c in candidates) {
    if (c != null && normalizeTitle(c) == q) return true;
  }
  return false;
}