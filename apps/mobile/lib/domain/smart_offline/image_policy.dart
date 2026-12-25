import 'dart:typed_data';

enum ImageMode { saveStorage, highQuality }

enum ImageFormat { jpeg, png, webp, gif, avif, unknown }

/// Nhận dạng định dạng ảnh qua byte đầu file, không tin vào đuôi file hay Content-Type.
ImageFormat sniffFormat(Uint8List b) {
  if (b.length >= 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) return ImageFormat.jpeg;
  if (b.length >= 8 &&
      b[0] == 0x89 &&
      b[1] == 0x50 &&
      b[2] == 0x4E &&
      b[3] == 0x47 &&
      b[4] == 0x0D &&
      b[5] == 0x0A &&
      b[6] == 0x1A &&
      b[7] == 0x0A) {
    return ImageFormat.png;
  }
  if (b.length >= 12 &&
      b[0] == 0x52 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x46 &&
      b[8] == 0x57 && b[9] == 0x45 && b[10] == 0x42 && b[11] == 0x50) {
    return ImageFormat.webp;
  }
  if (b.length >= 6 && b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x38) {
    return ImageFormat.gif;
  }
  if (b.length >= 12 && b[4] == 0x66 && b[5] == 0x74 && b[6] == 0x79 && b[7] == 0x70) {
    final brand = String.fromCharCodes(b.sublist(8, 12));
    if (brand == 'avif' || brand == 'avis') return ImageFormat.avif;
  }
  return ImageFormat.unknown;
}

String extensionFor(ImageFormat f) => switch (f) {
      ImageFormat.jpeg => '.jpg',
      ImageFormat.png => '.png',
      ImageFormat.webp => '.webp',
      ImageFormat.gif => '.gif',
      ImageFormat.avif => '.avif',
      ImageFormat.unknown => '.img',
    };

/// Quy tắc nén ảnh truyện. Không bao giờ giảm độ phân giải, không nén lại ảnh đã nén.
class ImagePolicy {
  const ImagePolicy();

  /// Ảnh nhỏ hơn mức này nén không đáng.
  static const minWorthBytes = 40 * 1024;

  bool shouldAttempt({
    required ImageFormat format,
    required ImageMode mode,
    required int bytes,
    required bool alreadyOptimized,
  }) {
    if (alreadyOptimized) return false;
    if (bytes < minWorthBytes) return false;
    // GIF có thể là ảnh động, WebP/AVIF vốn đã hiệu quả, không rõ định dạng thì giữ nguyên.
    return format == ImageFormat.jpeg || format == ImageFormat.png;
  }

  /// Chất lượng khi mã hoá lại (WebP).
  int qualityFor(ImageMode mode) => mode == ImageMode.saveStorage ? 80 : 95;

  /// Chỉ giữ bản nén khi thực sự đáng: Tiết kiệm giữ nếu nhỏ hơn ít nhất 8%,
  /// Chất lượng cao giữ nếu nhỏ hơn ít nhất 10%. Lớn hơn hoặc xấp xỉ thì giữ bản gốc.
  bool keepOptimized({
    required ImageMode mode,
    required int originalBytes,
    required int optimizedBytes,
  }) {
    if (optimizedBytes <= 0 || originalBytes <= 0) return false;
    final ratio = optimizedBytes / originalBytes;
    return mode == ImageMode.saveStorage ? ratio <= 0.92 : ratio <= 0.90;
  }
}
