import 'dart:math' as math;

/// Giới hạn dung lượng cho Smart Offline.
class StorageBudget {
  const StorageBudget({required this.limitBytes, this.safeFreeBytes = 1024 * 1024 * 1024});

  /// Trần do người dùng đặt cho nội dung tự tải.
  final int limitBytes;

  /// Dung lượng trống tối thiểu của máy phải giữ lại.
  final int safeFreeBytes;

  /// Số byte còn được phép tải thêm: thỏa CẢ HAI điều kiện.
  int available({required int usedSmartBytes, required int deviceFreeBytes}) {
    final byLimit = limitBytes - usedSmartBytes;
    final byDevice = deviceFreeBytes - safeFreeBytes;
    return math.max(0, math.min(byLimit, byDevice));
  }

  bool canDownload(int estimatedBytes, {required int usedSmartBytes, required int deviceFreeBytes}) =>
      estimatedBytes <= available(usedSmartBytes: usedSmartBytes, deviceFreeBytes: deviceFreeBytes);

  double usedRatio(int usedSmartBytes) => limitBytes <= 0 ? 1.0 : usedSmartBytes / limitBytes;
}

class EvictionCandidate {
  const EvictionCandidate({
    required this.key,
    required this.bytes,
    required this.priority,
    required this.lastOpenedAt,
    this.protected = false,
    this.manual = false,
  });

  final String key;
  final int bytes;

  /// Điểm ưu tiên của bộ truyện (0 đến 100).
  final double priority;
  final DateTime lastOpenedAt;

  /// Đang đọc hoặc đang tải: không bao giờ bị xoá.
  final bool protected;

  /// Thư viện offline do người dùng tự tải: không bao giờ bị xoá tự động.
  final bool manual;
}

class EvictionPlan {
  const EvictionPlan({required this.keys, required this.freedBytes, required this.satisfied});

  final List<String> keys;
  final int freedBytes;

  /// false nếu đã xoá hết phần được phép mà vẫn chưa đủ.
  final bool satisfied;
}

/// Chọn chapter tự tải để xoá: ưu tiên thấp nhất, lâu không mở nhất, nặng nhất.
/// Không bao giờ chọn mục protected hoặc manual.
EvictionPlan planEviction(List<EvictionCandidate> candidates, int bytesNeeded) {
  if (bytesNeeded <= 0) return const EvictionPlan(keys: [], freedBytes: 0, satisfied: true);
  final eligible = candidates.where((c) => !c.protected && !c.manual).toList()
    ..sort((a, b) {
      final p = a.priority.compareTo(b.priority);
      if (p != 0) return p;
      final t = a.lastOpenedAt.compareTo(b.lastOpenedAt);
      if (t != 0) return t;
      return b.bytes.compareTo(a.bytes);
    });
  final keys = <String>[];
  var freed = 0;
  for (final c in eligible) {
    if (freed >= bytesNeeded) break;
    keys.add(c.key);
    freed += c.bytes;
  }
  return EvictionPlan(keys: keys, freedBytes: freed, satisfied: freed >= bytesNeeded);
}
