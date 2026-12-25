/// Bản rút gọn của danh sách mạng quảng cáo, dùng cho phần thuần Dart (không phụ thuộc UI).
/// Giữ đồng bộ với presentation/reading/ad_hosts.dart.
const _hosts = <String>[
  'doubleclick.net', 'googlesyndication.com', 'googleadservices.com', 'adservice.google.com',
  'popads.net', 'popcash.net', 'exoclick.com', 'exosrv.com', 'adsterra.com',
  'highperformanceformat.com', 'profitablecpmrate.com', 'propellerads.com', 'onclickads.net',
  'juicyads.com', 'trafficjunky.com', 'clickadu.com', 'hilltopads.net', 'adcash.com', 'a-ads.com',
  'mgid.com', 'taboola.com', 'outbrain.com', 'revcontent.com', 'bidvertiser.com', 'adnxs.com',
  'adsco.re', 'tsyndicate.com', 'richpops.com', 'admaven.com', 'monetag.com', 'popunder.net',
  'clickaine.com',
];

bool isAdHostName(String host) {
  final h = host.toLowerCase();
  return _hosts.any((d) => h == d || h.endsWith('.$d'));
}
