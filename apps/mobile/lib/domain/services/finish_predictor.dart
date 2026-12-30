import '../models/records.dart';

class FinishPrediction {
  const FinishPrediction(this.daysLeft, this.perDay, this.date);
  final int daysLeft;
  final double perDay;
  final DateTime date;
}

/// Tốc độ = số chapter khác nhau đã đọc trong 30 ngày gần nhất / số ngày.
/// Trả null khi chưa đủ dữ liệu (dưới 3 chapter hoặc chỉ đọc trong 1 ngày).
FinishPrediction? predictFinish(
    List<ReadingHistoryEntry> history, int? total, int current, DateTime now) {
  if (total == null || total <= current) return null;
  final since = now.subtract(const Duration(days: 30));
  final recent = history.where((h) => h.readAt.isAfter(since)).toList();
  final chapters = recent.map((h) => h.chapter).toSet().length;
  final days = recent.map((h) => DateTime(h.readAt.year, h.readAt.month, h.readAt.day)).toSet();
  if (chapters < 3 || days.length < 2) return null;
  final first = days.reduce((a, b) => a.isBefore(b) ? a : b);
  final perDay = chapters / (now.difference(first).inDays + 1);
  final left = ((total - current) / perDay).ceil();
  return FinishPrediction(left, perDay, now.add(Duration(days: left)));
}
