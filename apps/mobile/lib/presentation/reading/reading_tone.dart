import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Màu đọc truyện: phủ một lớp nhân (multiply) lên trang.
enum ReadingTone {
  light('Sáng', null),
  sepia('Sepia', Color(0xFFFFEBC4)),
  dark('Tối', Color(0xFF8C8C8C));

  const ReadingTone(this.label, this.color);
  final String label;
  final Color? color;

  ReadingTone get next => values[(index + 1) % values.length];

  /// Màu CSS dạng #rrggbb, rỗng nếu không phủ.
  String get css => color == null
      ? ''
      : '#${(color!.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  static const _key = 'bl_read_tone';

  static Future<ReadingTone> load() async {
    final i = (await SharedPreferences.getInstance()).getInt(_key) ?? 0;
    return values[i.clamp(0, values.length - 1)];
  }

  Future<void> save() async => (await SharedPreferences.getInstance()).setInt(_key, index);
}
