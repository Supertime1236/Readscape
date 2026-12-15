class WebsiteMetadata {
  const WebsiteMetadata({
    this.title,
    this.chapter,
    this.cover,
    this.author,
    this.nextChapterUrl,
    this.previousChapterUrl,
    this.siteName,
  });

  final String? title;
  final int? chapter;
  final String? cover;
  final String? author;
  final String? nextChapterUrl;
  final String? previousChapterUrl;
  final String? siteName;
}

abstract class WebsiteAdapter {
  bool canHandle(Uri url);
  WebsiteMetadata extract(Uri url, {String? pageTitle});
}

/// Fallback: keep the URL, guess chapter from path when possible, never invent HTML fields.
class GenericUrlAdapter implements WebsiteAdapter {
  GenericUrlAdapter(this._detect);

  final int? Function(Uri url, String? title) _detect;

  @override
  bool canHandle(Uri url) => url.hasScheme && (url.scheme == 'http' || url.scheme == 'https');

  @override
  WebsiteMetadata extract(Uri url, {String? pageTitle}) {
    final chapter = _detect(url, pageTitle);
    final host = url.host.replaceFirst(RegExp(r'^www\.'), '');
    final titleGuess = pageTitle?.split(RegExp(r'\s+[|\-–—]\s+')).first.trim();
    return WebsiteMetadata(
      title: (titleGuess != null && titleGuess.isNotEmpty) ? titleGuess : null,
      chapter: chapter,
      siteName: host,
    );
  }
}

class WebsiteAdapterRegistry {
  WebsiteAdapterRegistry(this.adapters);

  final List<WebsiteAdapter> adapters;

  WebsiteAdapter? resolve(Uri url) {
    for (final adapter in adapters) {
      if (adapter.canHandle(url)) return adapter;
    }
    return null;
  }
}
