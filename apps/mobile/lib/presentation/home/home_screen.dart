import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../application/cover_providers.dart';
import '../../application/latest_chapters_provider.dart';
import '../../application/new_series_provider.dart';
import '../../core/di/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/story.dart';
import '../../domain/services/daily_limit_service.dart';
import '../../domain/services/google_backup.dart';
import '../library/story_detail_screen.dart';
import '../reading/open_reading_tab.dart';
import '../widgets/cover_tint.dart';
import '../theme.dart';
import '../widgets/cover_art.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting(DateTime now) {
    final h = now.hour;
    if (h < 12) return 'Chào buổi sáng';
    if (h < 18) return 'Chào buổi chiều';
    return 'Chào buổi tối';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(storiesProvider).valueOrNull ?? const <Story>[];
    final settings = ref.watch(settingsProvider).valueOrNull;
    final today = ref.watch(todayRecordProvider).valueOrNull;
    final continueStory = ref.watch(currentStoryProvider);
    final decision = const DailyLimitService().evaluate(
      chaptersRead: today?.chaptersRead ?? 0,
      chapterLimit: settings?.dailyChapterLimit ?? 6,
      minutesRead: today?.minutesRead ?? 0,
      minutesLimit: settings?.dailyMinutesLimit ?? 60,
      now: DateTime.now(),
    );

    final recent = [...stories]
      ..sort((a, b) => (b.lastReadAt ?? b.updatedAt).compareTo(a.lastReadAt ?? a.updatedAt));
    final stale = stories.where((s) {
      if (s.status != StoryStatus.reading) return false;
      final at = s.lastReadAt ?? s.updatedAt;
      return DateTime.now().difference(at).inDays >= 14;
    }).toList();

    final p = _Palette.of(context);
    final loading = ref.watch(storiesProvider).isLoading && stories.isEmpty;
    final now = DateTime.now();
    final series = ref.watch(newSeriesProvider).valueOrNull ?? const <NewSeries>[];
    final latest =
        ref.watch(latestChaptersProvider).valueOrNull ?? const <LatestChapter>[];
    const days = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ Nhật'];

    void openStory(Story s) => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => StoryDetailScreen(storyId: s.id)),
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.alphaBlend(p.accent.withValues(alpha: 0.12), p.page), p.page],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              child: const _Glow(),
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
            ),
          ),
          DefaultTextStyle.merge(
        style: TextStyle(color: p.text),
        child: BackdropGroup(
          child: SafeArea(
          bottom: false,
          child: ListView(
            // Chừa chỗ cho thanh điều hướng kính nằm đè lên đáy trang.
            padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + MediaQuery.paddingOf(context).bottom),
            children: _revealed([
              Row(
                children: [
                  const _Avatar(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_greeting(now),
                            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                        Text('${days[now.weekday - 1]}, ${DateFormat('dd/MM/yyyy').format(now)}',
                            style: TextStyle(fontSize: 13, color: p.muted)),
                      ],
                    ),
                  ),
                ],
              ),
              if (series.isNotEmpty) ...[
                const _Title('Truyện mới cho bạn'),
                _Featured(series.first),
                if (series.length > 1) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 144 + MediaQuery.textScalerOf(context).scale(36),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: series.length - 1,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => _SmallSeries(series[i + 1]),
                    ),
                  ),
                ],
              ],
              if (latest.isNotEmpty) ...[
                const _Title('Vừa ra chap mới'),
                for (final c in latest.take(6)) _LatestRow(c),
                Text('Nguồn: MangaDex (giờ đăng bản dịch)',
                    style: TextStyle(fontSize: 12, color: p.muted)),
              ],
              const _Title('Tiếp tục đọc'),
              if (loading)
                const _Skeleton(height: 158)
              else if (continueStory == null)
                const _Glass(child: Text('Chưa có truyện đang đọc. Thêm từ Thư viện.'))
              else
                _ContinueCard(
                  story: continueStory,
                  onRead: () {
                    ref.read(activeStoryIdProvider.notifier).state = continueStory.id;
                    openReadingTab(context, continueStory);
                  },
                  onOpen: () => openStory(continueStory),
                ),
              const _Title('Giới hạn đọc hôm nay'),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _Chip(Icons.menu_book_rounded, decision.chapterSummary)),
                    const SizedBox(width: 10),
                    Expanded(child: _Chip(Icons.timer_outlined, decision.timeSummary)),
                  ],
                ),
              ),
              if (decision.atLimit)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${decision.stopReason} Mở lại lúc ${DateFormat.Hm().format(decision.resetAt)}.',
                    style: TextStyle(fontSize: 13, color: p.muted),
                  ),
                ),
              if (loading || recent.isNotEmpty) ...[
                const _Title('Đọc gần đây'),
                if (loading)
                  const _Skeleton(height: 160)
                else
                  for (final s in recent.take(5)) _StoryRow(s, onTap: () => openStory(s)),
              ],
              if (stale.isNotEmpty) ...[
                const _Title('Lâu chưa đọc'),
                for (final s in stale.take(5))
                  _StoryRow(s, stale: true, onTap: () => openStory(s)),
              ],
            ]),
          ),
        ),
        ),
          ),
        ],
      ),
    );
  }
}

/// Vài đốm sáng mờ phía sau, để lớp kính có thứ mà làm nhoè.
class _Glow extends StatelessWidget {
  const _Glow();

  @override
  Widget build(BuildContext context) {
    final strength = Theme.of(context).brightness == Brightness.dark ? 0.55 : 0.38;
    Widget blob(Alignment at, Color color, double size) => Align(
          alignment: at,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [color.withValues(alpha: strength), color.withValues(alpha: 0)],
              ),
            ),
          ),
        );
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          blob(const Alignment(1.6, -0.9), Brand.violet, 420),
          blob(const Alignment(-1.8, -0.1), Brand.sky, 360),
          blob(const Alignment(1.5, 0.6), Brand.magenta, 340),
          blob(const Alignment(-1.4, 1.1), Brand.violet, 380),
        ],
      ),
    );
  }
}

/// Ảnh tài khoản Google; khách hoặc mất mạng thì hiện icon người.
class _Avatar extends StatefulWidget {
  const _Avatar();

  @override
  State<_Avatar> createState() => _AvatarState();
}

class _AvatarState extends State<_Avatar> {
  @override
  void initState() {
    super.initState();
    GoogleBackup.loadAvatar();
  }

  @override
  Widget build(BuildContext context) {
    final p = _Palette.of(context);
    final fallback = Icon(Icons.person_rounded, color: p.accent);
    return ValueListenableBuilder<String?>(
      valueListenable: GoogleBackup.avatar,
      builder: (_, url, _) => CircleAvatar(
        radius: 23,
        backgroundColor: p.secondary,
        child: url == null
            ? fallback
            : ClipOval(
                child: CachedNetworkImage(
                  imageUrl: url,
                  width: 46,
                  height: 46,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => fallback,
                ),
              ),
      ),
    );
  }
}

/// Màu Soft Glass, chỉ dùng cho Home.
class _Palette {
  const _Palette(this.page, this.surface, this.secondary, this.text, this.muted, this.border,
      this.accent, this.accent2, this.track);

  final Color page, surface, secondary, text, muted, border, accent, accent2, track;

  static const light = _Palette(Color(0xFFF5F4FB), Color(0xFFFFFFFF), Color(0xFFF0EFF8),
      Color(0xFF25243A), Color(0xFF66647D), Color(0xFFE4E1F0), Color(0xFF6A55DA),
      Color(0xFF7C62DD), Color(0xFFE6E2F3));
  static const dark = _Palette(Color(0xFF171727), Color(0xFF24243A), Color(0xFF2B2A43),
      Color(0xFFF4F1FF), Color(0xFFB5B1CA), Color(0xFF3A3854), Color(0xFF9A88FF),
      Color(0xFF7564D8), Color(0xFF45415F));

  static _Palette of(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.brightness == Brightness.dark ? dark : light;
    if (theme.extension<CustomPalette>() == null) return base;
    final c = theme.colorScheme;
    return _Palette(c.surface, c.surfaceContainerHigh, c.surfaceContainerHighest, c.onSurface,
        c.onSurfaceVariant, c.outlineVariant, c.primary, c.primary, c.surfaceContainerHighest);
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      );
}

class _Glass extends StatefulWidget {
  const _Glass({
    required this.child,
    this.onTap,
    this.padding = 14,
    this.radius = 20,
    this.fill = 0.4,
    this.strong = false,
  });
  final Widget child;
  final VoidCallback? onTap;
  final double padding, radius, fill;
  final bool strong;

  @override
  State<_Glass> createState() => _GlassState();
}

class _GlassState extends State<_Glass> {
  bool _down = false;

  /// Thẻ lún nhẹ khi chạm.
  void _press(bool down) {
    if (widget.onTap != null && down != _down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final p = _Palette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final corner = BorderRadius.circular(widget.radius);
    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corner,
        boxShadow: [
          BoxShadow(
            color: (widget.strong ? p.accent : Colors.black).withValues(alpha: widget.strong ? 0.25 : 0.1),
            blurRadius: widget.strong ? 22 : 12,
            offset: const Offset(0, 6),
            // Chỉ đổ bóng bên ngoài, không làm đục mặt kính.
            blurStyle: BlurStyle.outer,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: corner,
        child: Material(
            color: p.surface.withValues(alpha: widget.fill),
            shape: RoundedRectangleBorder(
              borderRadius: corner,
              side: BorderSide(
                color: Colors.white.withValues(alpha: dark ? (widget.strong ? 0.38 : 0.24) : 0.95),
              ),
            ),
            child: InkWell(
              onTap: widget.onTap,
              customBorder: RoundedRectangleBorder(borderRadius: corner),
              // Vệt sáng chéo từ góc trên trái, cho cảm giác mặt kính.
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: dark ? 0.12 : 0.45),
                      Colors.white.withValues(alpha: 0),
                      Colors.white.withValues(alpha: dark ? 0.04 : 0.12),
                    ],
                    stops: const [0, 0.55, 1],
                  ),
                ),
                child: Padding(padding: EdgeInsets.all(widget.padding), child: widget.child),
              ),
            ),
          ),
      ),
    );
    return Listener(
      onPointerDown: (_) => _press(true),
      onPointerUp: (_) => _press(false),
      onPointerCancel: (_) => _press(false),
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: card,
      ),
    );
  }
}

/// Bọc từng mục để chúng lần lượt trượt lên khi mở Home.
List<Widget> _revealed(List<Widget> items) =>
    [for (final (i, w) in items.indexed) _Reveal(order: i, child: w)];

class _Reveal extends StatefulWidget {
  const _Reveal({required this.order, required this.child});
  final int order;
  final Widget child;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with AutomaticKeepAliveClientMixin {
  // Giữ lại để cuộn đi cuộn lại không chạy hiệu ứng lần nữa.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final wait = widget.order.clamp(0, 5) * 40;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: wait + 280),
      curve: Interval(wait / (wait + 280), 1, curve: Curves.easeOutCubic),
      child: widget.child,
      builder: (_, t, child) =>
          Transform.translate(offset: Offset(0, 16 * (1 - t)), child: child),
    );
  }
}

class _LatestRow extends StatelessWidget {
  const _LatestRow(this.item);
  final LatestChapter item;

  @override
  Widget build(BuildContext context) {
    final p = _Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _Glass(
        padding: 8,
        fill: 0.36,
        onTap: () => launchUrl(Uri.parse(item.url), mode: LaunchMode.externalApplication),
        child: Row(
          children: [
            _Cover(url: item.imageUrl, seed: item.title, width: 44, height: 62, radius: 10),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  Text(
                    '${item.chapter == null ? 'Oneshot' : 'Chap ${item.chapter}'} · ${item.language}',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.accent),
                  ),
                  Text(DateFormat('dd/MM/yyyy HH:mm').format(item.time),
                      style: TextStyle(fontSize: 12, color: p.muted)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 20, color: p.muted),
          ],
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.height});
  final double height;

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        decoration: BoxDecoration(
          color: _Palette.of(context).secondary,
          borderRadius: BorderRadius.circular(18),
        ),
      );
}

class _Cover extends StatelessWidget {
  const _Cover({required this.url, required this.seed, this.width, this.height, this.radius = 11});
  final String? url;
  final String seed;
  final double? width, height;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: width,
          height: height,
          child: url == null
              ? CoverArt(seed: seed)
              : CachedNetworkImage(
                  imageUrl: url!,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  placeholder: (_, _) => CoverArt(seed: seed),
                  errorWidget: (_, _, _) => CoverArt(seed: seed),
                ),
        ),
      );
}

VoidCallback? _openSeries(NewSeries item) => item.url == null
    ? null
    : () => launchUrl(Uri.parse(item.url!), mode: LaunchMode.externalApplication);

class _Featured extends StatelessWidget {
  const _Featured(this.item);
  final NewSeries item;

  @override
  Widget build(BuildContext context) {
    final p = _Palette.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: _Glass(
          padding: 0,
          onTap: _openSeries(item),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: _Cover(url: item.imageUrl, seed: item.title, radius: 0),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mới',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w800, color: p.accent)),
                    Text(item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    if (item.genres.isNotEmpty)
                      Text(item.genres.join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: p.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallSeries extends StatelessWidget {
  const _SmallSeries(this.item);
  final NewSeries item;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 100,
        child: _Glass(
          padding: 6,
          radius: 16,
          fill: 0.3,
          onTap: _openSeries(item),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Cover(url: item.imageUrl, seed: item.title, width: 88, height: 124),
              const SizedBox(height: 4),
              Text(item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, height: 1.2)),
            ],
          ),
        ),
      );
}

double? _progress(Story s) {
  final chapter = s.lastReadChapter ?? s.currentChapter;
  final total = s.totalChapters;
  return (chapter != null && total != null && total > 0)
      ? (chapter / total).clamp(0.0, 1.0)
      : null;
}

class _Bar extends StatelessWidget {
  const _Bar(this.value);
  final double value;

  @override
  Widget build(BuildContext context) {
    final p = _Palette.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => LinearProgressIndicator(
        value: v,
        minHeight: 6,
        color: p.accent,
        backgroundColor: p.track,
        borderRadius: BorderRadius.circular(99),
        semanticsLabel: 'Tiến độ đọc',
      ),
    );
  }
}

class _ContinueCard extends ConsumerWidget {
  const _ContinueCard({required this.story, required this.onRead, required this.onOpen});
  final Story story;
  final VoidCallback onRead, onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = _Palette.of(context);
    final chapter = story.lastReadChapter ?? story.currentChapter;
    final progress = _progress(story);
    final cover = ref.watch(storyCoverProvider(story.coverKey)).valueOrNull;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 20;
    final tint = cover == null
        ? null
        : ref.watch(coverSchemeProvider((cover, Theme.of(context).brightness))).valueOrNull;
    final button = tint?.primary ?? p.accent;
    return _Glass(
      strong: true,
      radius: 22,
      fill: 0.46,
      onTap: onOpen,
      child: LayoutBuilder(
        builder: (context, box) {
          // Màn hẹp hoặc chữ lớn: thu nhỏ bìa để chữ và nút đủ chỗ.
          final compact = largeText || box.maxWidth < 280;
          return Row(
            children: [
              _Cover(
                url: cover,
                seed: story.title,
                width: compact ? 72 : 90,
                height: compact ? 104 : 130,
                radius: 12,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(story.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 16, height: 1.2, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      chapter == null ? 'Chapter —' : 'Chapter $chapter → ${chapter + 1}',
                      style: TextStyle(fontSize: 13, color: p.muted),
                    ),
                    if (progress != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(child: _Bar(progress)),
                          const SizedBox(width: 8),
                          Text('${(progress * 100).round()}%',
                              style: TextStyle(fontSize: 12, color: p.muted)),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [tint?.primary ?? p.accent2, button]),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: tint?.onPrimary ??
                              (Theme.of(context).brightness == Brightness.dark
                                  ? p.page
                                  : Colors.white),
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape:
                              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: onRead,
                        child: const Text('Đọc tiếp'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => _Glass(
        padding: 10,
        child: Row(
          children: [
            Icon(icon, size: 20, color: _Palette.of(context).accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}

class _StoryRow extends ConsumerWidget {
  const _StoryRow(this.story, {required this.onTap, this.stale = false});
  final Story story;
  final VoidCallback onTap;
  final bool stale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = _Palette.of(context);
    final at = story.lastReadAt ?? story.updatedAt;
    final today = DateUtils.isSameDay(at, DateTime.now());
    final when = today ? 'Hôm nay ${DateFormat.Hm().format(at)}' : DateFormat('dd/MM/yyyy').format(at);
    final chapter = story.lastReadChapter ?? story.currentChapter;
    final progress = stale ? null : _progress(story);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _Glass(
        padding: 8,
        fill: stale ? 0.24 : 0.36,
        onTap: onTap,
        child: Row(
          children: [
            _Cover(
              url: ref.watch(storyCoverProvider(story.coverKey)).valueOrNull,
              seed: story.title,
              width: stale ? 36 : 44,
              height: stale ? 50 : 62,
              radius: 10,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(story.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  Text(
                    stale
                        ? 'Lần cuối: $when'
                        : '${chapter == null ? story.status.label : 'Chap $chapter'} · $when',
                    style: TextStyle(fontSize: 12, color: p.muted),
                  ),
                  if (progress != null) ...[const SizedBox(height: 6), _Bar(progress)],
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 20, color: p.muted),
          ],
        ),
      ),
    );
  }
}