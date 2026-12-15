enum StoryStatus {
  reading,
  completed,
  planToRead,
  dropped,
  onHold;

  String get label => switch (this) {
        StoryStatus.reading => 'Đang đọc',
        StoryStatus.completed => 'Hoàn thành',
        StoryStatus.planToRead => 'Muốn đọc',
        StoryStatus.dropped => 'Đã bỏ',
        StoryStatus.onHold => 'Tạm dừng',
      };
}

enum ReadingDetectionMode { manual, automatic, askEveryTime }

enum AIFactKind { known, inferred, spoiler }

enum DeviceKind { android, pc, other }
