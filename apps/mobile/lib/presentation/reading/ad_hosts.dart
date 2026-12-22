/// Các mạng quảng cáo bị chặn hẳn: không bao giờ cho điều hướng tới, kể cả khi
/// người dùng đã cho phép trang khác. Giữ đồng bộ với danh sách `AD` trong reader_scripts.dart.
const adHosts = <String>[
  'doubleclick.net',
  'googlesyndication.com',
  'googleadservices.com',
  'adservice.google.com',
  'popads.net',
  'popcash.net',
  'exoclick.com',
  'exosrv.com',
  'adsterra.com',
  'highperformanceformat.com',
  'profitablecpmrate.com',
  'propellerads.com',
  'onclickads.net',
  'juicyads.com',
  'trafficjunky.com',
  'clickadu.com',
  'hilltopads.net',
  'adcash.com',
  'a-ads.com',
  'mgid.com',
  'taboola.com',
  'outbrain.com',
  'revcontent.com',
  'bidvertiser.com',
  'adnxs.com',
  'adsco.re',
  'tsyndicate.com',
  'richpops.com',
  'admaven.com',
  'monetag.com',
  'popunder.net',
  'clickaine.com',
];

bool isAdHost(String host) {
  final h = host.toLowerCase();
  return adHosts.any((d) => h == d || h.endsWith('.$d'));
}