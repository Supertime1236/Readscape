import '../models/records.dart';

class SyncResolveResult {
  const SyncResolveResult({
    required this.suggestedChapter,
    required this.needsUserChoice,
    required this.reason,
    required this.byDevice,
  });

  final int? suggestedChapter;
  final bool needsUserChoice;
  final String reason;
  final List<DeviceProgressView> byDevice;
}

class SyncConflictResolver {
  const SyncConflictResolver();

  /// Newest *confirmed* progress may be suggested. Unconfirmed sightings never
  /// raise the library chapter on their own.
  SyncResolveResult resolve(List<DeviceProgressView> devices) {
    if (devices.isEmpty) {
      return const SyncResolveResult(
        suggestedChapter: null,
        needsUserChoice: false,
        reason: 'no-devices',
        byDevice: [],
      );
    }

    final confirmed = devices.where((d) => d.confirmed).toList();
    if (confirmed.isEmpty) {
      return SyncResolveResult(
        suggestedChapter: null,
        needsUserChoice: false,
        reason: 'unconfirmed-only',
        byDevice: devices,
      );
    }

    confirmed.sort((a, b) => b.lastSeenAt.compareTo(a.lastSeenAt));
    final latest = confirmed.first;
    final chapters = confirmed.map((e) => e.chapter).toSet();
    if (chapters.length == 1) {
      return SyncResolveResult(
        suggestedChapter: latest.chapter,
        needsUserChoice: false,
        reason: 'agreed',
        byDevice: devices,
      );
    }

    return SyncResolveResult(
      suggestedChapter: latest.chapter,
      needsUserChoice: true,
      reason: 'confirmed-mismatch',
      byDevice: devices,
    );
  }
}
