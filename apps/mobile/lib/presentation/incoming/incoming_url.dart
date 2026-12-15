class IncomingUrl {
  const IncomingUrl({required this.url, this.title});
  final String url;
  final String? title;
}

IncomingUrl? parseIncomingPayload(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return null;
  final uri = Uri.tryParse(text);
  if (uri != null && uri.scheme == 'blreader') {
    final url = uri.queryParameters['url'];
    if (url == null || url.isEmpty) return null;
    return IncomingUrl(url: url, title: uri.queryParameters['title']);
  }
  if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
    return IncomingUrl(url: text);
  }
  final match = RegExp(r'https?://\S+').firstMatch(text);
  if (match != null) {
    return IncomingUrl(url: match.group(0)!);
  }
  return null;
}
