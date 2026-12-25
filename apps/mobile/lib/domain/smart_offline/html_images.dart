import 'dart:convert';

import 'ad_filter.dart';

final _imgTag = RegExp(r'<img\b[^>]*>', caseSensitive: false, dotAll: true);
final _attr = RegExp(r'''([a-zA-Z0-9_:-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')''');
const _srcAttrs = ['data-src', 'data-original', 'data-lazy-src', 'data-url', 'src'];
const _skipWords = ['logo', 'icon', 'avatar', 'banner', 'sprite', 'emoji', 'button', 'placeholder', 'loading', 'spinner'];
final _imageExt = RegExp(r'\.(jpe?g|png|webp|avif)(\?|#|$)', caseSensitive: false);

/// Lấy danh sách ảnh trang truyện từ HTML của một chapter (chỉ chạy được với trang dựng sẵn ở máy chủ).
/// Trả về rỗng nếu tìm thấy ít hơn [minPages] ảnh, vì khi đó nhiều khả năng đây không phải trang đọc.
List<String> extractImageUrls(String html, String baseUrl, {int minPages = 3}) {
  final base = Uri.tryParse(baseUrl);
  if (base == null) return const [];
  final seen = <String>{};
  final out = <String>[];
  for (final tag in _imgTag.allMatches(html)) {
    final attrs = <String, String>{};
    for (final a in _attr.allMatches(tag.group(0)!)) {
      attrs[a.group(1)!.toLowerCase()] = (a.group(2) ?? a.group(3) ?? '').trim();
    }
    String? raw;
    for (final key in _srcAttrs) {
      final v = attrs[key];
      if (v != null && v.isNotEmpty && !v.startsWith('data:')) {
        raw = v;
        break;
      }
    }
    if (raw == null) continue;
    final resolved = base.resolve(raw);
    if (resolved.scheme != 'http' && resolved.scheme != 'https') continue;
    final s = resolved.toString();
    if (!_imageExt.hasMatch(resolved.path + (resolved.hasQuery ? '?' : ''))) continue;
    final lower = s.toLowerCase();
    if (_skipWords.any(lower.contains)) continue;
    if (isAdHostName(resolved.host)) continue;
    if (seen.add(s)) out.add(s);
  }
  return out.length >= minPages ? out : const [];
}

/// Kết quả `runJavaScriptReturningResult` trên Android là chuỗi JSON bị bọc thêm một lớp, trên iOS thì không.
List<String> smartParseJsUrlList(Object? raw) {
  if (raw == null) return const [];
  try {
    var v = _decode(raw.toString());
    if (v is String) v = _decode(v);
    if (v is List) return v.whereType<String>().toList();
  } catch (_) {}
  return const [];
}

dynamic _decode(String s) => jsonDecode(s);
