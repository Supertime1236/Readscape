/// Suy ra link chapter khác từ link chapter đang đọc bằng cách thay số chapter trong đường dẫn.
/// Trả về null nếu không tìm thấy số chapter [from] đứng riêng trong đường dẫn.
String? deriveChapterUrl(String url, int from, int to) {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme) return null;
  final path = uri.path;
  final matches = RegExp('(?<!\\d)$from(?!\\d)').allMatches(path).toList();
  if (matches.isEmpty) return null;
  // Số chapter thường nằm cuối đường dẫn, nên lấy lần xuất hiện cuối cùng.
  final m = matches.last;
  final newPath = path.replaceRange(m.start, m.end, '$to');
  return uri.replace(path: newPath).toString();
}
