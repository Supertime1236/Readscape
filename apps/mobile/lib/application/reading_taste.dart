import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lựa chọn hiển thị -> tên dùng khi hỏi nguồn.
const tasteKinds = {'BL': "Boys' Love", 'GL': "Girls' Love", 'BG': 'Romance'};
const tasteOrigins = {'Manhwa': ('KR', 'ko'), 'Manga': ('JP', 'ja'), 'Manhua': ('CN', 'zh')};
const tasteElements = {
  'Horror': 'Horror',
  'Comedy': 'Comedy',
  'Buồn': 'Drama',
  'Hành động': 'Action',
  'Fantasy': 'Fantasy',
  'Tâm lý': 'Psychological',
  'Bí ẩn': 'Mystery',
  'Siêu nhiên': 'Supernatural',
  'Đời thường': 'Slice of Life',
  'Giật gân': 'Thriller',
};

class ReadingTaste {
  const ReadingTaste({
    this.kinds = const {'BL'},
    this.origins = const {'Manhwa'},
    this.elements = const {},
    this.tags = const {},
  });

  /// [elements] rỗng nghĩa là yếu tố nào cũng được.
  final Set<String> kinds, origins, elements, tags;
}

const _key = 'bl_reading_taste';

/// null = chưa làm wizard.
final tasteProvider = FutureProvider<ReadingTaste?>((ref) async {
  final raw = (await SharedPreferences.getInstance()).getString(_key);
  if (raw == null) return null;
  final m = jsonDecode(raw) as Map<String, dynamic>;
  Set<String> read(String k) => {...(m[k] as List).cast<String>()};
  return ReadingTaste(kinds: read('k'), origins: read('o'), elements: read('e'),
      tags: m['t'] == null ? const {} : read('t'));
});

Future<void> saveTaste(ReadingTaste t) async {
  await (await SharedPreferences.getInstance()).setString(
    _key,
    jsonEncode({'k': [...t.kinds], 'o': [...t.origins], 'e': [...t.elements], 't': [...t.tags]}),
  );
}
