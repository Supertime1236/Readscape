enum NetKind { wifi, ethernet, mobile, vpn, other, none }

/// Quyết định có được tự tải hay không.
/// [kinds] là các kiểu kết nối đang hoạt động (connectivity_plus trả về một danh sách).
/// [internetReachable] phải được kiểm tra thật (gọi thử), vì có Wi-Fi không có nghĩa là có Internet.
bool autoDownloadAllowed({
  required Set<NetKind> kinds,
  required bool internetReachable,
  required bool wifiOnly,
}) {
  if (!internetReachable) return false;
  final hasLan = kinds.contains(NetKind.wifi) || kinds.contains(NetKind.ethernet);
  if (wifiOnly) return hasLan;
  return hasLan || kinds.contains(NetKind.mobile);
}
