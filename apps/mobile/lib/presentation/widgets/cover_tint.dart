import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bảng màu rút từ ảnh bìa. Ảnh lỗi thì giữ màu của app.
final coverSchemeProvider =
    FutureProvider.family<ColorScheme?, (String, Brightness)>((ref, key) async {
  try {
    return await ColorScheme.fromImageProvider(
      provider: CachedNetworkImageProvider(key.$1, maxWidth: 120),
      brightness: key.$2,
    );
  } catch (_) {
    return null;
  }
});
