class Clock {
  const Clock();
  DateTime now() => DateTime.now();
}

extension DateKeys on DateTime {
  String get dateKey {
    final l = toLocal();
    final y = l.year.toString().padLeft(4, '0');
    final m = l.month.toString().padLeft(2, '0');
    final d = l.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  DateTime get startOfLocalDay {
    final l = toLocal();
    return DateTime(l.year, l.month, l.day);
  }
}
