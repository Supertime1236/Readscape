import 'package:bl_reading_manager/domain/adapters/website_adapter.dart';
import 'package:bl_reading_manager/domain/detection/chapter_detector.dart';
import 'package:bl_reading_manager/domain/models/enums.dart';
import 'package:bl_reading_manager/domain/models/story.dart';
import 'package:bl_reading_manager/domain/services/url_import_service.dart';
import 'package:bl_reading_manager/presentation/reading/in_app_browser_screen.dart';
import 'package:bl_reading_manager/presentation/reading/reader_scripts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  UrlImportService buildImporter() {
    final detector = ChapterDetector();
    return UrlImportService(
      registry: WebsiteAdapterRegistry([
        GenericUrlAdapter((u, t) => detector.detect(url: u.toString(), title: t).chapter),
      ]),
      detector: detector,
      threshold: () => 0.8,
    );
  }

  Story buildStory({int? currentChapter, int? lastReadChapter}) {
    final now = DateTime(2026, 1, 1);
    return Story(
      id: 'story-1',
      title: 'Test BL Story',
      status: StoryStatus.reading,
      currentChapter: currentChapter,
      lastReadChapter: lastReadChapter,
      sourceUrl: 'https://example.com/truyen/chapter-10',
      createdAt: now,
      updatedAt: now,
    );
  }

  group('ChapterDetector & resolveWebViewChapter', () {
    test('detects Vietnamese chuong-XX URLs with high confidence', () {
      final result = ChapterDetector().detect(url: 'https://example.com/bo-truyen/chuong-24');
      expect(result.chapter, 24);
      expect(result.confidence, greaterThanOrEqualTo(0.8));
    });

    test('resolves high-confidence chapter URL directly', () {
      final resolved = resolveWebViewChapter(
        importer: buildImporter(),
        story: buildStory(currentChapter: 10, lastReadChapter: 10),
        url: 'https://example.com/truyen/chapter-14',
      );
      expect(resolved.chapter, 14);
      expect(resolved.isReliable, isTrue);
    });

    test('uses DOM heading fallback when URL and title lack chapter number', () {
      final resolved = resolveWebViewChapter(
        importer: buildImporter(),
        story: buildStory(currentChapter: 10, lastReadChapter: 10),
        url: 'https://example.com/reader/abcxyz',
        pageTitle: 'Test BL Story - Đọc online',
        pageHeading: 'Chương 15: Gặp lại',
      );
      expect(resolved.chapter, 15);
      expect(resolved.isReliable, isTrue);
    });

    test('accepts numeric-only chapter URL when page nav or story images confirm it', () {
      final resolved = resolveWebViewChapter(
        importer: buildImporter(),
        story: buildStory(currentChapter: 10, lastReadChapter: 10),
        url: 'https://example.com/truyen-hay/12',
        hasChapterNav: true,
        storyImageCount: 18,
      );
      expect(resolved.chapter, 12);
      expect(resolved.isReliable, isTrue);
    });

    test('rejects numeric-only comic ID URL without chapter context or with huge jump', () {
      final noContext = resolveWebViewChapter(
        importer: buildImporter(),
        story: buildStory(currentChapter: 10, lastReadChapter: 10),
        url: 'https://example.com/truyen/84920',
      );
      expect(noContext.chapter, 84920);
      expect(noContext.isReliable, isFalse);

      final hugeJumpWithNav = resolveWebViewChapter(
        importer: buildImporter(),
        story: buildStory(currentChapter: 10, lastReadChapter: 10),
        url: 'https://example.com/truyen/84920',
        hasChapterNav: true,
      );
      expect(hugeJumpWithNav.isReliable, isFalse);
    });
  });

  group('reader scripts GIF filtering', () {
    test('early script hides non-lazy GIFs while preserving lazy-load placeholders', () {
      expect(readerEarlyScript, contains('.gif'));
      expect(readerEarlyScript, contains(':not([data-src])'));
      expect(readerEarlyScript, contains(':not([data-original])'));
      expect(readerEarlyScript, contains('window.__blrNoAds'));
    });

    test('page script excludes GIFs from story images and removes GIF ads', () {
      expect(readerPageScript, contains('isGifImg'));
      expect(readerPageScript, contains('hasNonGifLazySrc'));
      expect(readerPageScript, contains('!isGifImg(i)'));
      expect(readerPageScript, contains('findHeading'));
    });

    test('page script includes Clean Image Reader with source attribution and Auto-scroll', () {
      expect(readerPageScript, contains('setClean'));
      expect(readerPageScript, contains('Nguồn: '));
      expect(readerPageScript, contains('Nội dung thuộc về '));
      expect(readerPageScript, contains('tallest'));
      expect(readerPageScript, contains('setAutoScroll'));
      expect(readerPageScript, contains('requestAnimationFrame'));
      expect(readerPageScript, isNot(contains('setDark')));
      expect(readerPageScript, isNot(contains('blr-dark')));
    });
  });
}
