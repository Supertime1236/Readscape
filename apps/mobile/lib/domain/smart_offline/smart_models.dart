import 'dart:typed_data';

import 'image_policy.dart';

/// Trạng thái hiển thị cho người dùng.
enum SmartState {
  waiting,
  checking,
  downloading,
  optimizing,
  completed,
  paused,
  failed;

  String get label => switch (this) {
        SmartState.waiting => 'Đang chờ',
        SmartState.checking => 'Đang kiểm tra',
        SmartState.downloading => 'Đang tải',
        SmartState.optimizing => 'Đang tối ưu',
        SmartState.completed => 'Hoàn tất',
        SmartState.paused => 'Tạm dừng',
        SmartState.failed => 'Lỗi',
      };
}

class SmartEntry {
  SmartEntry({
    required this.storyId,
    required this.chapter,
    this.state = SmartState.waiting,
    this.pages = 0,
    this.bytes = 0,
    this.mode,
    this.optimizedPages = 0,
    this.attempts = 0,
    DateTime? createdAt,
    this.updatedAt,
    this.verifiedAt,
    this.lastOpenedAt,
    this.lastError,
    this.kind = 'auto',
  }) : createdAt = createdAt ?? DateTime.now();

  final String storyId;
  final int chapter;
  SmartState state;
  int pages;
  int bytes;
  ImageMode? mode;
  int optimizedPages;
  int attempts;
  final DateTime createdAt;
  DateTime? updatedAt;
  DateTime? verifiedAt;
  DateTime? lastOpenedAt;
  String? lastError;

  /// Luôn là 'auto'. Nội dung tự tải bằng tay nằm ở Thư viện offline, không do lớp này quản lý.
  final String kind;

  /// Số ảnh đã tải xong, để hiện phần trăm.
  int donePages = 0;

  double get progress => state == SmartState.completed
      ? 1
      : pages <= 0
          ? 0
          : (donePages / pages).clamp(0, 1).toDouble();

  String get key => '$storyId/$chapter';

  Map<String, dynamic> toJson() => {
        'storyId': storyId,
        'chapter': chapter,
        'state': state.name,
        'pages': pages,
        'bytes': bytes,
        'mode': mode?.name,
        'optimizedPages': optimizedPages,
        'attempts': attempts,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'verifiedAt': verifiedAt?.toIso8601String(),
        'lastOpenedAt': lastOpenedAt?.toIso8601String(),
        'lastError': lastError,
        'kind': kind,
        'donePages': donePages,
      };

  static SmartEntry fromJson(Map<String, dynamic> j) {
    DateTime? d(Object? v) => v is String ? DateTime.tryParse(v) : null;
    return SmartEntry(
      storyId: j['storyId'] as String,
      chapter: j['chapter'] as int,
      state: SmartState.values.firstWhere((s) => s.name == j['state'], orElse: () => SmartState.failed),
      pages: (j['pages'] as int?) ?? 0,
      bytes: (j['bytes'] as int?) ?? 0,
      mode: ImageMode.values.where((m) => m.name == j['mode']).firstOrNull,
      optimizedPages: (j['optimizedPages'] as int?) ?? 0,
      attempts: (j['attempts'] as int?) ?? 0,
      createdAt: d(j['createdAt']),
    )
      ..updatedAt = d(j['updatedAt'])
      ..verifiedAt = d(j['verifiedAt'])
      ..lastOpenedAt = d(j['lastOpenedAt'])
      ..lastError = j['lastError'] as String?
      ..donePages = (j['donePages'] as int?) ?? 0;
  }
}

class ChapterJob {
  const ChapterJob({
    required this.storyId,
    required this.chapter,
    required this.urls,
    required this.referer,
    this.priority = 0,
    this.isCurrent = false,
  });

  final String storyId;
  final int chapter;
  final List<String> urls;
  final String referer;

  /// Điểm ưu tiên của bộ truyện (0 đến 100). Chapter đang đọc luôn được làm trước.
  final double priority;
  final bool isCurrent;

  String get key => '$storyId/$chapter';
}

class FetchResult {
  const FetchResult(this.statusCode, this.bytes, {this.contentType});

  final int statusCode;
  final Uint8List bytes;
  final String? contentType;
}

abstract class ImageFetcher {
  Future<FetchResult> get(String url, {required String referer});
}

abstract class NetworkGate {
  /// true nếu được phép tải tự động ngay lúc này (đúng Wi-Fi và có Internet thật).
  Future<bool> allowed();
}

abstract class ImageOptimizerPort {
  /// Trả về ảnh đã nén hoặc null nếu lỗi/không đạt (khi đó giữ ảnh gốc).
  /// Bản cài đặt thật phải đảm bảo không đổi kích thước điểm ảnh.
  Future<Uint8List?> optimize(Uint8List original, {required ImageFormat format, required int quality});
}

abstract class DeviceStorage {
  Future<int> freeBytes();
}
