class ChapterDetectionResult {
  const ChapterDetectionResult({
    this.chapter,
    required this.confidence,
    required this.source,
  });

  final int? chapter;
  final double confidence;
  final String source;

  bool isReliable(double threshold) =>
      chapter != null && confidence >= threshold;
}

class ChapterDetector {
  ChapterDetector({List<ChapterStrategy>? strategies})
      : _strategies = strategies ??
            const [
              UrlChapterStrategy(),
              TitleChapterStrategy(),
            ];

  final List<ChapterStrategy> _strategies;

  ChapterDetectionResult detect({String? url, String? title}) {
    ChapterDetectionResult best = const ChapterDetectionResult(
      confidence: 0,
      source: 'none',
    );
    for (final strategy in _strategies) {
      final result = strategy.detect(url: url, title: title);
      if (result.confidence > best.confidence) {
        best = result;
      }
    }
    return best;
  }
}

abstract class ChapterStrategy {
  const ChapterStrategy();
  ChapterDetectionResult detect({String? url, String? title});
}

class UrlChapterStrategy implements ChapterStrategy {
  const UrlChapterStrategy();

  static final _patterns = <RegExp>[
    RegExp(r'chapter[-_]?(\d{1,5})', caseSensitive: false),
    RegExp(r'chap[-_]?(\d{1,5})', caseSensitive: false),
    RegExp(r'chuong[-_]?(\d{1,5})', caseSensitive: false),
    RegExp(r'episode[-_]?(\d{1,5})', caseSensitive: false),
    RegExp(r'ep[-_]?(\d{1,5})(?:[^\d]|$)', caseSensitive: false),
    RegExp(r'/c(\d{1,5})(?:/|$|\?)', caseSensitive: false),
    RegExp(r'/(\d{1,5})(?:/)?(?:$|\?)'),
  ];

  @override
  ChapterDetectionResult detect({String? url, String? title}) {
    if (url == null || url.isEmpty) {
      return const ChapterDetectionResult(confidence: 0, source: 'url');
    }
    Uri? uri;
    try {
      uri = Uri.parse(url);
    } catch (_) {
      return const ChapterDetectionResult(confidence: 0, source: 'url');
    }

    for (final pattern in _patterns) {
      final match = pattern.firstMatch(uri.toString());
      if (match != null) {
        final n = int.tryParse(match.group(1)!);
        if (n == null) continue;
        final conf = pattern.pattern.contains(r'/(\d{1,5})') ? 0.55 : 0.92;
        return ChapterDetectionResult(
          chapter: n,
          confidence: conf,
          source: 'url',
        );
      }
    }
    return const ChapterDetectionResult(confidence: 0, source: 'url');
  }
}

class TitleChapterStrategy implements ChapterStrategy {
  const TitleChapterStrategy();

  static final _patterns = <RegExp>[
    RegExp(r'chapter\s+(\d{1,5})', caseSensitive: false),
    RegExp(r'chap(?:ter)?\.?\s*(\d{1,5})', caseSensitive: false),
    RegExp(r'tập\s+(\d{1,5})', caseSensitive: false),
    RegExp(r'chương\s+(\d{1,5})', caseSensitive: false),
  ];

  @override
  ChapterDetectionResult detect({String? url, String? title}) {
    if (title == null || title.isEmpty) {
      return const ChapterDetectionResult(confidence: 0, source: 'title');
    }
    for (final pattern in _patterns) {
      final match = pattern.firstMatch(title);
      if (match != null) {
        final n = int.tryParse(match.group(1)!);
        if (n == null) continue;
        return ChapterDetectionResult(
          chapter: n,
          confidence: 0.88,
          source: 'title',
        );
      }
    }
    return const ChapterDetectionResult(confidence: 0, source: 'title');
  }
}
