class ScoredComic {
  const ScoredComic({
    required this.id,
    required this.score,
    required this.followed,
    this.lastReadAt,
  });

  final String id;
  final double score;
  final bool followed;
  final DateTime? lastReadAt;
}

/// Số chapter mục tiêu giữ offline theo hạng, rồi giảm theo điểm ưu tiên.
class ChapterAllocation {
  const ChapterAllocation();

  static const baseByRank = [5, 4, 3, 2, 1];

  /// Hạng 0 là cao nhất. Hạng 5 trở xuống đều là 1.
  int baseForRank(int rank) => rank < baseByRank.length ? baseByRank[rank] : 1;

  /// 75-100: 100%, 50-74: 80%, 30-49: 50%, 15-29: 25%, dưới 15: 0%.
  double factorForScore(double score) {
    if (score >= 75) return 1.0;
    if (score >= 50) return 0.8;
    if (score >= 30) return 0.5;
    if (score >= 15) return 0.25;
    return 0.0;
  }

  /// Làm tròn nửa lên, tối thiểu 0.
  int target({required int rank, required double score}) {
    final v = baseForRank(rank) * factorForScore(score);
    final r = v.round();
    return r < 0 ? 0 : r;
  }

  /// Truyện đã bỏ theo dõi luôn có mục tiêu 0. Hạng chỉ tính trong các truyện đang theo dõi.
  Map<String, int> allocate(List<ScoredComic> comics) {
    final result = <String, int>{for (final c in comics) c.id: 0};
    final followed = comics.where((c) => c.followed).toList()
      ..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        if (byScore != 0) return byScore;
        final at = a.lastReadAt?.millisecondsSinceEpoch ?? 0;
        final bt = b.lastReadAt?.millisecondsSinceEpoch ?? 0;
        final byTime = bt.compareTo(at);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
    for (var i = 0; i < followed.length; i++) {
      result[followed[i].id] = target(rank: i, score: followed[i].score);
    }
    return result;
  }

  /// Khi bộ nhớ gần đầy: giảm mục tiêu (không đụng tới chapter đang đọc).
  Map<String, int> scaleForPressure(Map<String, int> targets, double usedRatio) {
    final factor = usedRatio >= 0.95 ? 0.5 : (usedRatio >= 0.85 ? 0.75 : 1.0);
    if (factor == 1.0) return targets;
    return {for (final e in targets.entries) e.key: (e.value * factor).floor()};
  }
}
