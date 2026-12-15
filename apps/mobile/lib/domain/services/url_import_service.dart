// ignore_for_file: prefer_initializing_formals
// Reason: constructor uses public named parameters (registry, detector, threshold)
// that intentionally differ from the private backing fields. Switching to
// `required this._registry` would rename the parameter to `_registry`, which
// cannot be referenced from other libraries (e.g. providers.dart), breaking
// every call site. Keep the explicit assignment instead.
import '../adapters/website_adapter.dart';
import '../detection/chapter_detector.dart';
import '../models/story.dart';

class UrlImportResult {
  const UrlImportResult({
    required this.url,
    required this.metadata,
    required this.detection,
    required this.needsChapterConfirmation,
    this.matchedStory,
  });

  final Uri url;
  final WebsiteMetadata metadata;
  final ChapterDetectionResult detection;
  final bool needsChapterConfirmation;
  final Story? matchedStory;
}

class UrlImportService {
  UrlImportService({
    required WebsiteAdapterRegistry registry,
    required ChapterDetector detector,
    required double Function() threshold,
  })  : _registry = registry,
        _detector = detector,
        _threshold = threshold;

  final WebsiteAdapterRegistry _registry;
  final ChapterDetector _detector;
  final double Function() _threshold;

  UrlImportResult import({required String rawUrl, String? pageTitle, Story? matched}) {
    final uri = Uri.parse(rawUrl.trim());
    if (!uri.hasScheme) {
      throw FormatException('URL không hợp lệ');
    }
    final adapter = _registry.resolve(uri) ??
        GenericUrlAdapter((u, t) => _detector.detect(url: u.toString(), title: t).chapter);
    final meta = adapter.extract(uri, pageTitle: pageTitle);
    final detection = _detector.detect(
      url: uri.toString(),
      title: pageTitle ?? meta.title,
    );
    final merged = ChapterDetectionResult(
      chapter: detection.chapter ?? meta.chapter,
      confidence: detection.confidence,
      source: detection.source,
    );
    return UrlImportResult(
      url: uri,
      metadata: meta,
      detection: merged,
      needsChapterConfirmation: !merged.isReliable(_threshold()),
      matchedStory: matched,
    );
  }
}
