import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:disk_space_plus/disk_space_plus.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;

import '../../domain/smart_offline/html_images.dart';
import '../../domain/smart_offline/image_policy.dart';
import '../../domain/smart_offline/network_policy.dart';
import '../../domain/smart_offline/smart_models.dart';
import '../../domain/smart_offline/smart_offline_engine.dart';

const _ua = 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124 Mobile Safari/537.36';

/// Tải ảnh qua HTTP, có Referer để vượt chống hotlink.
class HttpImageFetcher implements ImageFetcher {
  HttpImageFetcher([http.Client? client]) : _client = client ?? http.Client();
  final http.Client _client;

  @override
  Future<FetchResult> get(String url, {required String referer}) async {
    final r = await _client
        .get(Uri.parse(url), headers: {'Referer': referer, 'User-Agent': _ua, 'Accept': 'image/*,*/*;q=0.8'})
        .timeout(const Duration(seconds: 30));
    return FetchResult(r.statusCode, r.bodyBytes, contentType: r.headers['content-type']);
  }
}

/// Lấy danh sách ảnh của một chapter bằng cách tải HTML trang đó.
/// Chỉ dùng được với trang dựng sẵn ở máy chủ; trang dựng bằng JavaScript sẽ trả về rỗng.
class HtmlChapterSource implements ChapterSource {
  HtmlChapterSource([http.Client? client]) : _client = client ?? http.Client();
  final http.Client _client;

  @override
  Future<List<String>> imagesFor(String chapterPageUrl) async {
    try {
      final r = await _client
          .get(Uri.parse(chapterPageUrl), headers: {'User-Agent': _ua, 'Accept': 'text/html'})
          .timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return const [];
      return extractImageUrls(r.body, chapterPageUrl);
    } catch (_) {
      return const [];
    }
  }
}

/// Chỉ cho phép tải tự động khi đang dùng Wi-Fi (hoặc mạng dây) VÀ thật sự ra được Internet.
/// Có Wi-Fi không đồng nghĩa có Internet nên có bước gọi thử, kết quả nhớ 45 giây để không hỏi liên tục.
class ConnectivityGate implements NetworkGate {
  ConnectivityGate({required this.wifiOnly, Connectivity? connectivity, http.Client? client})
      : _connectivity = connectivity ?? Connectivity(),
        _client = client ?? http.Client();

  final bool Function() wifiOnly;
  final Connectivity _connectivity;
  final http.Client _client;
  bool? _cached;
  DateTime? _cachedAt;

  static Set<NetKind> kindsOf(List<ConnectivityResult> list) => {
        for (final r in list)
          switch (r) {
            ConnectivityResult.wifi => NetKind.wifi,
            ConnectivityResult.ethernet => NetKind.ethernet,
            ConnectivityResult.mobile => NetKind.mobile,
            ConnectivityResult.vpn => NetKind.vpn,
            ConnectivityResult.none => NetKind.none,
            _ => NetKind.other,
          },
      };

  /// Quên kết quả đã nhớ, gọi khi mạng đổi.
  void invalidate() => _cachedAt = null;

  Future<bool> _reachable() async {
    try {
      final r = await _client.head(Uri.parse('https://www.gstatic.com/generate_204')).timeout(const Duration(seconds: 4));
      return r.statusCode == 204 || r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> allowed() async {
    final now = DateTime.now();
    if (_cached != null && _cachedAt != null && now.difference(_cachedAt!) < const Duration(seconds: 45)) {
      return _cached!;
    }
    final kinds = kindsOf(await _connectivity.checkConnectivity());
    final lan = kinds.contains(NetKind.wifi) || kinds.contains(NetKind.ethernet);
    final mobileOk = !wifiOnly() && kinds.contains(NetKind.mobile);
    final reachable = (lan || mobileOk) ? await _reachable() : false;
    final result = autoDownloadAllowed(kinds: kinds, internetReachable: reachable, wifiOnly: wifiOnly());
    _cached = result;
    _cachedAt = now;
    return result;
  }
}

class DiskStorageInfo implements DeviceStorage {
  DiskStorageInfo({this.fallback = 8 * 1024 * 1024 * 1024});

  /// Dùng khi không đọc được dung lượng trống (hiếm). Đủ lớn để không chặn oan, nhưng giới hạn của người dùng vẫn áp dụng.
  final int fallback;

  @override
  Future<int> freeBytes() async {
    try {
      final mb = await DiskSpacePlus().getFreeDiskSpace;
      if (mb == null) return fallback;
      return (mb * 1024 * 1024).round();
    } catch (_) {
      return fallback;
    }
  }
}

/// Nén lại ảnh bằng WebP, giữ nguyên kích thước điểm ảnh.
/// Kết quả chỉ được dùng khi giải mã được và có cùng chiều rộng, chiều cao với ảnh gốc.
class FlutterImageOptimizer implements ImageOptimizerPort {
  @override
  Future<Uint8List?> optimize(Uint8List original, {required ImageFormat format, required int quality}) async {
    try {
      final srcDim = await _dims(original);
      if (srcDim == null) return null;
      final out = await FlutterImageCompress.compressWithList(
        original,
        // Đặt rất lớn để plugin không bao giờ thu nhỏ ảnh.
        minWidth: 100000,
        minHeight: 100000,
        quality: quality,
        format: CompressFormat.webp,
        keepExif: false,
      );
      if (out.isEmpty) return null;
      final outDim = await _dims(out);
      if (outDim == null || outDim.$1 != srcDim.$1 || outDim.$2 != srcDim.$2) return null;
      return out;
    } catch (_) {
      return null;
    }
  }

  Future<(int, int)?> _dims(Uint8List bytes) async {
    ui.Codec? codec;
    try {
      codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final d = (frame.image.width, frame.image.height);
      frame.image.dispose();
      return d;
    } catch (_) {
      return null;
    } finally {
      codec?.dispose();
    }
  }
}

/// Chặn truy cập bừa bãi vào dart:io từ chỗ khác.
Directory smartRootIn(Directory documents) => Directory('${documents.path}/smart_offline');
