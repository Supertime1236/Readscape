/// JavaScript injected into the reading WebView.
///
/// [readerEarlyScript] runs as soon as a page starts loading: it hides common
/// ad containers/iframes, hides non-lazy GIF ads, and stops pages from opening popups.
/// [readerPageScript] runs once the page finished (it includes the early
/// part). It talks to Dart through the `Reader` channel:
///   {t:'links',  url, next, prev, heading}  next/previous chapter links & heading
///   {t:'scroll', url, y, max, vh}           throttled scroll position
///   {t:'ads',    url, n, story}             hidden ad count & static story image count
/// and exposes `window.__blr.restore(ratio)` to scroll back to a saved place.
const readerEarlyScript = r'''
(function () {
  if (window.__blrE) return;
  window.__blrE = true;
  try { window.open = function () { return null; }; } catch (e) {}
  try {
    var css = 'ins.adsbygoogle,[id^="google_ads"],[id^="div-gpt-ad"],[id^="ad-"],[id^="ads-"],'
      + '[class~="ads"],[class~="ad"],[class~="adsbox"],[class~="advert"],[class~="advertisement"],'
      + '[class~="ad-banner"],[class~="banner-ads"],'
      + 'iframe[src*="doubleclick"],iframe[src*="googlesyndication"],iframe[src*="adservice"],'
      + 'iframe[src*="adsterra"],iframe[src*="exoclick"],iframe[src*="popads"],iframe[src*="propeller"],'
      + 'iframe[src*="juicyads"],iframe[src*="trafficjunky"],iframe[src*="clickadu"],'
      + 'iframe[src*="taboola"],iframe[src*="outbrain"],'
      + '.ad-slot,.adslot,.ad-container,.ad-wrapper,.google-ad,.sticky-ad,.popup-ad,.ad_banner,#banner-ad,'
      + 'a[href*="doubleclick.net"],a[href*="exoclick"],a[href*="adsterra"],a[href*="popads"],a[href*="propellerads"],'
      + 'iframe[src*="/ads/"],iframe[src*="adserver"],'
      + 'amp-ad,ins[class*="adsbygoogle"],[id^="google_ads_iframe"],'
      + '#tads,#tadsb,#bottomads,#tvcap,[data-text-ad],.commercial-unit-desktop-top,.commercial-unit-mobile-top,.cu-container,.uEierd,'
      + 'div[aria-label="Ads"],div[aria-label="Quảng cáo"]';
    if (!window.__blrNoAds) {
      css += ',img[src$=".gif" i]:not([data-src]):not([data-original]):not([data-lazy-src]):not([data-lazy]):not([data-url]):not([data-echo])'
        + ',img[src*=".gif?" i]:not([data-src]):not([data-original]):not([data-lazy-src]):not([data-lazy]):not([data-url]):not([data-echo])'
        + ',img[src*=".gif#" i]:not([data-src]):not([data-original]):not([data-lazy-src]):not([data-lazy]):not([data-url]):not([data-echo])';
    }
    css += '{display:none!important}';
    var s = document.createElement('style');
    s.textContent = css;
    (document.head || document.documentElement).appendChild(s);
  } catch (e) {}
})();
(function () {
  if (window.__blrA) return;
  window.__blrA = true;
  // Giữ đồng bộ với danh sách trong ad_hosts.dart.
  var AD = ['doubleclick.net','googlesyndication.com','googleadservices.com','adservice.google.com','popads.net','popcash.net','exoclick.com','exosrv.com','adsterra.com','highperformanceformat.com','profitablecpmrate.com','propellerads.com','onclickads.net','juicyads.com','trafficjunky.com','clickadu.com','hilltopads.net','adcash.com','a-ads.com','mgid.com','taboola.com','outbrain.com','revcontent.com','bidvertiser.com','adnxs.com','adsco.re','tsyndicate.com','richpops.com','admaven.com','monetag.com','popunder.net','clickaine.com'];
  function isAd(u) {
    try {
      var h = new URL(u, location.href).hostname.toLowerCase();
      for (var i = 0; i < AD.length; i++) { if (h === AD[i] || h.endsWith('.' + AD[i])) return true; }
    } catch (e) {}
    return false;
  }
  if (window.__blrNoAds) return;
  var OVER = /(^|[-_ ])(ad|ads|popup|popunder|interstitial|overlay)([-_ ]|$)/i;
  function purge() {
    try {
      Array.prototype.forEach.call(document.querySelectorAll('iframe[src],img[src],script[src],embed[src]'), function (e) {
        var u = e.getAttribute('src');
        if (u && isAd(u)) e.remove();
      });
      Array.prototype.forEach.call(document.querySelectorAll('a[href]'), function (a) {
        if (isAd(a.getAttribute('href'))) a.style.setProperty('display', 'none', 'important');
      });
      // Iframe đúng cỡ banner quảng cáo chuẩn và khác tên miền với trang.
      var SIZES = [[300,250],[336,280],[728,90],[320,50],[320,100],[468,60],[160,600],[300,600],[970,90],[970,250],[300,50],[250,250]];
      Array.prototype.forEach.call(document.querySelectorAll('iframe'), function (f) {
        var b = f.getBoundingClientRect(), w = Math.round(b.width), h = Math.round(b.height);
        var hit = SIZES.some(function (z) { return Math.abs(z[0] - w) <= 2 && Math.abs(z[1] - h) <= 2; });
        if (!hit) return;
        var src = f.getAttribute('src') || '';
        var other = true;
        try { other = !!src && new URL(src, location.href).host !== location.host; } catch (e) {}
        if (!src || other) f.remove();
      });
      var vw = window.innerWidth, vh = window.innerHeight;
      var kids = document.body ? Array.prototype.slice.call(document.body.children) : [];
      kids.forEach(function (e) {
        var cs = getComputedStyle(e);
        if (cs.position !== 'fixed') return;
        var r = e.getBoundingClientRect();
        // Banner quảng cáo dính ở đầu/cuối màn hình.
        if (r.height <= 130 && r.width >= vw * 0.6 && e.querySelector('iframe[src],ins,[id^="google_ads"]')) { e.remove(); return; }
        if ((parseInt(cs.zIndex, 10) || 0) < 999) return;
        if (r.width * r.height < vw * vh * 0.4) return;
        var inner = e.querySelectorAll('iframe[src],a[href]');
        var hasAd = Array.prototype.some.call(inner, function (x) { return isAd(x.getAttribute('src') || x.getAttribute('href')); });
        if (hasAd || OVER.test((e.id || '') + ' ' + (typeof e.className === 'string' ? e.className : ''))) e.remove();
      });
    } catch (e) {}
  }
  document.addEventListener('click', function (ev) {
    var a = ev.target && ev.target.closest ? ev.target.closest('a[href]') : null;
    if (a && isAd(a.getAttribute('href'))) { ev.preventDefault(); ev.stopPropagation(); }
  }, true);
  var t = null;
  function later() { if (t) return; t = setTimeout(function () { t = null; purge(); }, 400); }
  purge();
  new MutationObserver(later).observe(document.documentElement, { childList: true, subtree: true });
  window.addEventListener('load', purge);
})();
''';

const readerPageScript = readerEarlyScript +
    r'''
(function () {
  if (window.__blr) { window.__blr.links(); return; }
  var B = window.__blr = {};
  function post(o) { try { Reader.postMessage(JSON.stringify(o)); } catch (e) {} }

  // ---- next / previous chapter links & heading ---------------------------
  var NEXT = /(^|[^a-z])next([^a-z]|$)|chương sau|chap sau|chapter sau|chương tiếp|chap tiếp|tiếp theo|›|»|→/i;
  var PREV = /(^|[^a-z])prev(ious)?([^a-z]|$)|chương trước|chap trước|chapter trước|trang trước|‹|«|←/i;
  var HEADING = /(?:chapter|chap|chương|tập)\s*\.?\s*\d{1,5}/i;
  function abs(a) {
    try { return new URL(a.getAttribute('href'), location.href).href; } catch (e) { return null; }
  }
  function here() { return location.href.split('#')[0]; }
  function find(dir, re) {
    var l = document.querySelector('link[rel~="' + dir + '"], a[rel~="' + dir + '"]');
    if (l && l.href && l.href.split('#')[0] !== here()) return l.href;
    var as = document.querySelectorAll('a[href]');
    for (var i = 0; i < as.length; i++) {
      var a = as[i];
      var t = ((a.textContent || '') + ' ' + (a.title || '') + ' ' + (a.getAttribute('aria-label') || '') + ' ' + (a.className || '')).trim();
      if (t.length > 80 || !re.test(t)) continue;
      var h = abs(a);
      if (h && /^https?:/.test(h) && h.split('#')[0] !== here()) return h;
    }
    return null;
  }
  function findHeading() {
    var nodes = document.querySelectorAll('h1,h2,[class*="chapter-title"],[class*="chap-title"],[id*="chapter-title"],select option:checked');
    for (var i = 0; i < nodes.length; i++) {
      var txt = (nodes[i].textContent || '').replace(/\s+/g, ' ').trim();
      if (txt.length > 0 && txt.length <= 100 && HEADING.test(txt)) return txt;
    }
    return null;
  }
  var lastLinks = '';
  B.links = function () {
    var o = { t: 'links', url: location.href, next: find('next', NEXT), prev: find('prev', PREV), heading: findHeading() };
    var j = JSON.stringify(o);
    if (j === lastLinks) return;
    lastLinks = j;
    post(o);
  };
  B.links();
  // Chapter pages often build their nav bar late; re-check a few times.
  var n = 0, lt = null;
  try {
    new MutationObserver(function () {
      if (lt || n >= 20) return;
      lt = setTimeout(function () { lt = null; n++; B.links(); }, 1500);
    }).observe(document.documentElement, { childList: true, subtree: true });
  } catch (e) {}

  // ---- scroll position ---------------------------------------------------
  function metrics() {
    var d = document.documentElement, b = document.body;
    var h = Math.max(d.scrollHeight, b ? b.scrollHeight : 0);
    return { y: window.scrollY || d.scrollTop || 0, max: h - window.innerHeight, vh: window.innerHeight };
  }
  var st = null;
  var loadingAll = false, restoring = false;
  window.addEventListener('scroll', function () {
    if (loadingAll || restoring) return;
    if (st) return;
    st = setTimeout(function () {
      st = null;
      var m = metrics();
      post({ t: 'scroll', url: location.href, y: m.y, max: m.max, vh: m.vh });
    }, 400);
  }, { passive: true });

  // Pages grow while images load, so keep re-aiming for a few seconds,
  // and stop the moment the reader touches the page.
  var userMoved = false;
  ['touchstart', 'wheel', 'keydown'].forEach(function (e) {
    window.addEventListener(e, function () { if (!restoring) userMoved = true; }, { passive: true });
  });
  // Quảng cáo bị gỡ và ảnh tải dần làm trang đổi chiều cao, nên bám vị trí cũ
  // tới khi trang đứng yên. Dừng ngay khi người đọc chạm vào.
  var restoreIv = null, lockT = null, lockDone = false;
  function unlock() {
    clearInterval(restoreIv);
    clearTimeout(lockT);
    restoring = false;
    lockDone = true;
    var el = document.getElementById('blr-lock');
    if (el) el.remove();
  }
  // Khóa kéo truyện cho tới khi về đúng chỗ đọc cũ.
  B.lock = function () {
    if (lockDone || document.getElementById('blr-lock')) return;
    restoring = true;
    var el = document.createElement('div');
    el.id = 'blr-lock';
    el.style.cssText = 'position:fixed;top:0;left:0;right:0;bottom:0;z-index:2147483647;touch-action:none;' +
      'background:rgba(0,0,0,.35);display:flex;flex-direction:column;align-items:center;' +
      'justify-content:center;color:#fff;font:15px sans-serif';
    el.innerHTML = '<div>Đang về chỗ đọc cũ…</div><button style="margin-top:14px;padding:8px 22px;' +
      'border:0;border-radius:18px;background:#8b5cf6;color:#fff">Bỏ qua</button>';
    ['touchstart', 'touchmove', 'touchend', 'wheel', 'click'].forEach(function (n) {
      el.addEventListener(n, function (e) {
        e.stopPropagation();
        if (n === 'touchmove' || n === 'wheel') e.preventDefault();
      }, { passive: false });
    });
    el.querySelector('button').addEventListener('click', function () { userMoved = true; unlock(); });
    document.documentElement.appendChild(el);
    lockT = setTimeout(unlock, 35000); // không bao giờ khóa mãi
  };
  B.restore = function (ratio) {
    var tries = 0, stable = 0, lastMax = -1;
    clearInterval(restoreIv);
    if (userMoved) return unlock();
    lockDone = false;
    B.lock();
    try { sweep(); } catch (e) {}
    restoreIv = setInterval(function () {
      tries++;
      var m = metrics();
      stable = m.max === lastMax ? stable + 1 : 0;
      lastMax = m.max;
      if (userMoved || tries > 100 || (tries > 20 && stable >= 10)) {
        unlock();
        return;
      }
      if (m.max > 0) window.scrollTo(0, Math.round(m.max * ratio));
    }, 300);
  };

  // ---- position bar + long-press pull-to-scroll ----------------------------
  function overlay(id, css) {
    var el = document.getElementById(id);
    if (!el) {
      el = document.createElement('div');
      el.id = id;
      el.style.cssText = 'position:fixed;pointer-events:none;z-index:2147483646;' + css;
      document.documentElement.appendChild(el);
    }
    return el;
  }
  function showPosition() {
    var m = metrics();
    if (m.max <= 0) return;
    var r = Math.min(1, Math.max(0, m.y / m.max));
    var thumb = Math.max(56, m.vh * m.vh / (m.max + m.vh));
    var bar = overlay('blr-pos', 'right:0;width:28px;touch-action:none;' +
      'background:linear-gradient(90deg,transparent 19px,rgba(150,110,255,.9) 19px,' +
      'rgba(150,110,255,.9) 26px,transparent 26px)');
    if (!bar.getAttribute('data-drag')) dragBar(bar);
    bar.style.height = thumb + 'px';
    bar.style.top = r * (m.vh - thumb) + 'px';
    var label = overlay('blr-pct', 'right:28px;padding:1px 6px;border-radius:8px;' +
      'background:rgba(0,0,0,.55);color:#fff;font:11px sans-serif');
    label.textContent = Math.round(r * 100) + '%';
    label.style.top = r * (m.vh - 18) + 'px';
  }
  // Giữ thanh bên phải rồi kéo để lướt nhanh.
  function dragBar(bar) {
    bar.setAttribute('data-drag', '1');
    bar.style.pointerEvents = 'auto';
    var grab = 0;
    bar.addEventListener('touchstart', function (e) {
      e.preventDefault();
      e.stopPropagation();
      userMoved = true;
      grab = e.touches[0].clientY - bar.getBoundingClientRect().top;
    }, { passive: false });
    bar.addEventListener('touchmove', function (e) {
      e.preventDefault();
      e.stopPropagation();
      var m = metrics(), room = m.vh - bar.offsetHeight;
      if (room <= 0) return;
      var r = Math.min(1, Math.max(0, (e.touches[0].clientY - grab) / room));
      window.scrollTo(0, Math.round(r * m.max));
      showPosition();
    }, { passive: false });
    bar.addEventListener('touchend', function (e) { e.preventDefault(); e.stopPropagation(); }, { passive: false });
  }
  window.addEventListener('scroll', showPosition, { passive: true });

  // Nhấn giữ một chỗ: thanh đầy dần, thả tay thì lướt đúng đoạn đó.
  var holdT = null, fillIv = null, pulling = false, fromX = 0, fromY = 0, fill = 0;
  function endPull(go) {
    clearTimeout(holdT);
    clearInterval(fillIv);
    var el = document.getElementById('blr-drag');
    if (el) el.remove();
    if (pulling && go && fill > 0) {
      // Nhấn ở nửa dưới thì lướt ít hơn 10%.
      var k = fromY > window.innerHeight / 2 ? 0.9 : 1;
      window.scrollBy({ top: Math.round(fill * 5 * window.innerHeight * k), behavior: 'smooth' });
    }
    pulling = false;
    fill = 0;
  }
  window.addEventListener('touchstart', function (e) {
    endPull(false);
    if (restoring || e.touches.length !== 1) return;
    if (e.target.closest && e.target.closest('a,button,input,select,textarea,label,video')) return;
    fromX = e.touches[0].clientX;
    fromY = e.touches[0].clientY;
    holdT = setTimeout(function () {
      pulling = true;
      var box = overlay('blr-drag', 'right:34px;top:20%;height:60%;width:12px;border-radius:6px;' +
        'background:rgba(0,0,0,.45);overflow:hidden');
      var level = document.createElement('div');
      level.style.cssText = 'position:absolute;top:0;width:100%;height:0;background:linear-gradient(#8b5cf6,#ec4899)';
      box.appendChild(level);
      var start = Date.now();
      // Đầy sau 1,2 giây = 5 màn hình.
      fillIv = setInterval(function () {
        fill = Math.min(1, (Date.now() - start) / 1200);
        level.style.height = fill * 100 + '%';
      }, 40);
    }, 220);
  }, { passive: true });
  window.addEventListener('touchmove', function (e) {
    var t = e.touches[0];
    if (pulling) { e.preventDefault(); return; }
    if (Math.abs(t.clientY - fromY) > 12 || Math.abs(t.clientX - fromX) > 12) clearTimeout(holdT);
  }, { passive: false });
  window.addEventListener('touchend', function (e) {
    if (pulling) e.preventDefault(); // không tính là chạm
    endPull(true);
  }, { passive: false });
  window.addEventListener('touchcancel', function () { endPull(false); });
  var noCallout = document.createElement('style');
  noCallout.textContent = 'img{-webkit-touch-callout:none;-webkit-user-select:none;user-select:none}';
  document.documentElement.appendChild(noCallout);

  // ---- ẩn khung quảng cáo theo mẫu, như bộ lọc của trình duyệt chặn quảng cáo --
  var adCss = null;
  function cosmetic() {
    if (window.__blrNoAds || adCss) return;
    adCss = document.createElement('style');
    adCss.textContent = [
      '#tads', '#tadsb', '#tvcap', '[data-text-ad]', '.commercial-unit-mobile-top', // Google
      '.b_ad', '.b_adTop', '.ad_sc', // Bing
      '[data-testid="ad"]', '.result--ad', // DuckDuckGo
      'ins.adsbygoogle', '[id^="div-gpt-ad"]', '[id^="google_ads"]', '[class*="ads-banner"]',
      '[class*="banner-ads"]', '[class*="banner_ads"]', '[id^="ads-"]', '[class^="ads-"]',
      '.ads', '.adsbox', '.quangcao', '.quang-cao', '#quangcao', '.banner-qc', '#banner-ads',
      '[class*="popup-ads"]', '[class*="catfish"]', '[id*="catfish"]',
      'a[rel~="sponsored"] img', 'iframe[src*="/ads/"]', 'iframe[src*="banner"]'
    ].join(',') + '{display:none!important}';
    document.documentElement.appendChild(adCss);
  }
  // Banner cá cược: ảnh dẫn sang trang khác, tên miền/tên ảnh cá cược, khối "Quảng cáo".
  var BET = /rikvip|\brik|win79|vin88|bomwin|bom-win|sunwin|hitclub|b52|789bet|new88|kubet|fun88|w88|m88|shbet|33win|go88|8xbet|nhacai|casino|nohu|gamebai|game-bai|banca/i;
  function siteName(h) { return h.replace(/^www\./, '').split('.').slice(-2).join('.'); }
  function hideAd(el) {
    if (el.hasAttribute('data-blr-hidden')) return;
    el.style.setProperty('display', 'none', 'important');
    el.setAttribute('data-blr-hidden', '1');
    removed++;
  }
  // Trang truyện: ảnh đã nhận là truyện, hoặc ảnh cao và đủ nét.
  function isPage(img) {
    return img.classList.contains('blr-story') ||
      (img.naturalWidth >= 600 && img.naturalHeight > img.naturalWidth * 1.3);
  }
  function hideBanners() {
    if (window.__blrNoAds) return;
    Array.prototype.forEach.call(document.images, function (img) {
      if (img.closest('#blr-clean-wrap') || img.classList.contains('blr-story')) return;
      var a = img.closest('a[href]');
      var text = [img.getAttribute('src'), img.getAttribute('data-src'), img.alt, a && a.href].join(' ');
      var away = a && a.hostname &&
        (siteName(a.hostname) !== siteName(location.hostname) || /\/(go|redirect|out|click|ads?)\//i.test(a.pathname));
      if (BET.test(text) || (away && !isPage(img))) hideAd(a || img);
    });
    Array.prototype.forEach.call(document.querySelectorAll('div,p,span,h2,h3,h4,h5,strong,center'), function (el) {
      if (el.children.length || !/^\s*quảng cáo\s*:?\s*$/i.test(el.textContent)) return;
      var next = el.nextElementSibling;
      for (var n = 0; next && n < 6; n++, next = next.nextElementSibling) {
        if (next.querySelector('img.blr-story,input,textarea') ||
            Array.prototype.filter.call(next.querySelectorAll('img'), isPage).length >= 2) break;
        hideAd(next);
      }
      hideAd(el);
    });
  }
  cosmetic();
  setInterval(hideBanners, 1000);
  // Gỡ ngay khi banner vừa tải xong.
  document.addEventListener('load', function (e) {
    if (e.target.tagName === 'IMG') hideBanners();
  }, true);
  hideBanners();

  // ---- lớp quảng cáo che màn hình (div, iframe, video, ảnh động) ------------
  function killOverlays() {
    if (window.__blrNoAds) return;
    var vw = window.innerWidth, vh = window.innerHeight, killed = false;
    [[.5, .5], [.5, .15], [.5, .9], [.1, .5], [.9, .5], [.1, .9], [.9, .9]].forEach(function (pt) {
      var hits = document.elementsFromPoint(vw * pt[0], vh * pt[1]);
      for (var n = 0; n < hits.length; n++) {
        var el = hits[n];
        while (el && el !== document.body && el !== document.documentElement) {
          var cs = getComputedStyle(el), z = parseInt(cs.zIndex, 10) || 0;
          if (cs.position === 'fixed' || (cs.position === 'absolute' && z >= 10)) break;
          el = el.parentElement;
        }
        if (!el || el === document.body || el === document.documentElement) continue;
        if (/^blr-/.test(el.id) || el.closest('#blr-clean-wrap') || el.hasAttribute('data-blr-hidden')) continue;
        // Giữ khung chứa truyện, ô đăng nhập và bước xác minh của trang.
        if (el.scrollHeight > vh * 2 || el.querySelector('img.blr-story,input,textarea') ||
            el.matches('input,textarea') ||
            el.querySelector('iframe[src*="challenges.cloudflare"],iframe[src*="recaptcha"],iframe[src*="hcaptcha"]')) continue;
        var r = el.getBoundingClientRect();
        var big = r.width * r.height >= vw * vh * 0.25;
        var junk = (parseInt(getComputedStyle(el).zIndex, 10) || 0) >= 999 &&
          (el.matches('iframe,video,ins') || el.querySelector('iframe,video,ins,a[target=_blank] img,img[src*=".gif"]'));
        if (!big && !junk) continue;
        el.style.setProperty('display', 'none', 'important');
        el.setAttribute('data-blr-hidden', '1');
        removed++;
        killed = true;
      }
    });
    if (killed) {
      // Trang hay khóa cuộn khi bật quảng cáo: mở lại.
      [document.documentElement, document.body].forEach(function (n) {
        n.style.setProperty('overflow', 'auto', 'important');
        if (getComputedStyle(n).position === 'fixed') n.style.setProperty('position', 'static', 'important');
      });
    }
  }
  setInterval(killOverlays, 1200);

  window.addEventListener('contextmenu', function (e) {
    if (pulling) e.preventDefault();
  });

  // ---- chapter images: remove GIF ads, keep only static story images ------
  // Chapter pages = big, tall-ish static images. Work out which host serves them
  // and which element holds them all, remove every GIF ad anywhere on the page
  // (without breaking lazy-load placeholders for static images), and hide
  // non-story ad images/iframes/containers.
  var removed = 0, runs = 0, sweepT = null, lastSig = '', lastStoryCount = -1;
  var LAZY_ATTRS = ['data-src', 'data-original', 'data-lazy-src', 'data-lazy', 'data-url', 'data-echo', 'data-srcset'];
  function site(h) {
    var p = h.toLowerCase().split('.');
    return p.length <= 2 ? h.toLowerCase() : p.slice(-2).join('.');
  }
  function hostOf(u) { try { return new URL(u, location.href).host; } catch (e) { return ''; } }
  function isGifUrl(u) {
    if (!u) return false;
    var s = String(u).trim();
    if (!s) return false;
    if (/^data:image\/gif/i.test(s)) return true;
    if (/\.gif(?:$|[?#])/i.test(s)) return true;
    if (/[?&](?:format|fmt|mime|type)=gif(?:&|$)/i.test(s)) return true;
    return false;
  }
  function hasNonGifLazySrc(el) {
    var cur = (el.currentSrc || el.getAttribute('src') || '').trim();
    for (var i = 0; i < LAZY_ATTRS.length; i++) {
      var v = (el.getAttribute(LAZY_ATTRS[i]) || '').trim();
      if (!v) continue;
      if (!isGifUrl(v) && /^(https?:|\/|\.\.?\/|data:image\/)/i.test(v) && cur !== v) {
        return true;
      }
    }
    return false;
  }
  function isGifImg(el) {
    if (el.hasAttribute('data-blr-anim')) return true;
    if (hasNonGifLazySrc(el)) return false;
    var cur = (el.currentSrc || el.src || el.getAttribute('src') || '').trim();
    if (isGifUrl(cur)) return true;
    if (el.srcset && /\.gif(?:[?#\s,]|$)/i.test(el.srcset) && (!el.currentSrc || isGifUrl(el.currentSrc))) return true;
    for (var i = 0; i < LAZY_ATTRS.length; i++) {
      var lv = (el.getAttribute(LAZY_ATTRS[i]) || '').trim();
      if (lv && isGifUrl(lv) && !/^data:image\/gif/i.test(lv)) return true;
    }
    if (el.parentElement && el.parentElement.tagName === 'PICTURE') {
      var sources = el.parentElement.querySelectorAll('source[srcset]');
      for (var j = 0; j < sources.length; j++) {
        if (/\.gif(?:[?#\s,]|$)/i.test(sources[j].srcset) && (!el.currentSrc || isGifUrl(el.currentSrc))) return true;
      }
    }
    return false;
  }
  var pageSite = site(location.host);

  // WebP/APNG/GIF động không lộ qua tên file: đọc vài KB đầu của ảnh để biết.
  // Máy chủ ảnh chặn đọc (CORS) thì bỏ qua, các luật khác vẫn áp dụng.
  function animatedBytes(b) {
    function at(i, t) {
      for (var k = 0; k < t.length; k++) if (b[i + k] !== t.charCodeAt(k)) return false;
      return true;
    }
    if (at(0, 'GIF8')) return true;
    if (at(0, 'RIFF') && at(12, 'VP8X')) return (b[20] & 2) !== 0;
    if (b[0] === 137 && at(1, 'PNG')) {
      for (var i = 8; i < b.length - 4; i++) {
        if (at(i, 'acTL')) return true;
        if (at(i, 'IDAT')) return false;
      }
    }
    return false;
  }
  var sniffed = {};
  function sniff(img) {
    var u = img.currentSrc || img.src;
    if (!u || !/^https?:/i.test(u)) return;
    if (sniffed[u] !== undefined) {
      if (sniffed[u]) img.setAttribute('data-blr-anim', '1');
      return;
    }
    sniffed[u] = false;
    try {
      fetch(u, { cache: 'force-cache' }).then(function (r) {
        var reader = r.body.getReader();
        return reader.read().then(function (part) {
          reader.cancel();
          if (!part.value || !animatedBytes(part.value)) return;
          sniffed[u] = true;
          img.setAttribute('data-blr-anim', '1');
          lastSig = '';
          sweepSoon();
        });
      }).catch(function () {});
    } catch (e) {}
  }

  function sweep() {
    sweepT = null;
    nextDim();
    if (runs > 150) return;
    forceLazy();
    var imgs = document.images;
    if (!window.__blrNoAds) {
      for (var z = 0; z < imgs.length; z++) if (imgs[z].complete && imgs[z].naturalWidth) sniff(imgs[z]);
    }
    var loaded = 0;
    for (var q = 0; q < imgs.length; q++) if (imgs[q].complete && imgs[q].naturalWidth) loaded++;
    var story = Array.prototype.filter.call(imgs, function (i) {
      return i.complete && i.naturalWidth >= 400 && i.naturalHeight >= 300 &&
        i.naturalHeight >= i.naturalWidth * 0.3 &&
        !isGifImg(i) &&
        !i.hasAttribute('data-blr-hidden');
    });
    // Nothing new since the last sweep: skip the expensive part (keeps scrolling smooth).
    var sig = imgs.length + ':' + loaded + ':' + story.length + ':' + (window.__blrNoAds ? 1 : 0);
    if (sig === lastSig) return;
    lastSig = sig;
    runs++;
    var counts = {}, top = 0;
    story.forEach(function (i) {
      var h = hostOf(i.currentSrc || i.src);
      counts[h] = (counts[h] || 0) + 1;
      if (counts[h] > top) top = counts[h];
      i.classList.add('blr-story');
    });
    function storyHost(h) { return (counts[h] || 0) >= Math.max(2, top * 0.3); }
    var haveStory = story.length >= 3;
    var root = null;
    if (haveStory) {
      root = story[0].parentElement;
      story.forEach(function (i) { while (root && !root.contains(i)) root = root.parentElement; });
      if (root === document.body || root === document.documentElement) root = null;
    }
    if (window.__blrNoAds) {
      if (story.length !== lastStoryCount) {
        lastStoryCount = story.length;
        post({ t: 'ads', url: location.href, n: removed, story: story.length });
      }
      return;
    }
    function holdsStory(n) { return story.some(function (i) { return n.contains(i); }); }
    function hide(el) {
      var t = el;
      while (t.parentElement && t.parentElement !== document.body && t.parentElement !== root &&
             t.parentElement.children.length === 1 && !holdsStory(t.parentElement)) t = t.parentElement;
      if (holdsStory(t)) return;
      t.style.setProperty('display', 'none', 'important');
      t.setAttribute('data-blr-hidden', '1');
      if (el.tagName === 'IMG' && isGifImg(el)) {
        el.setAttribute('data-blr-hidden', '1');
        el.style.setProperty('display', 'none', 'important');
        try {
          el.removeAttribute('srcset');
          el.removeAttribute('src');
        } catch (e) {}
      }
      removed++;
    }
    var els = document.querySelectorAll('iframe, ins, img, video, marquee, embed, object');
    for (var k = 0; k < els.length; k++) {
      var el = els[k];
      if (el.closest('[data-blr-hidden]') || holdsStory(el)) continue;
      var inRoot = root && root.contains(el);
      if (el.tagName !== 'IMG') {
        // Chap truyện là ảnh tĩnh: khi đã thấy trang truyện thì mọi video, khung nhúng đều là rác.
        if (inRoot || haveStory) hide(el);
        continue;
      }
      if (isGifImg(el)) {
        hide(el);
        continue;
      }
      if (!el.complete || !el.naturalWidth) continue; // judge loaded static images only
      var src = hostOf(el.currentSrc || el.src);
      var a = el.closest('a[href]');
      var offLink = a && site(hostOf(a.href)) !== pageSite;
      var foreign = site(src) !== pageSite && !storyHost(src);
      var banner = el.naturalWidth >= 468 && el.naturalHeight <= el.naturalWidth * 0.25;
      var adLink = a && (a.target === '_blank' || /\/(go|out|click|ads?|banner|promo)\b/i.test(a.getAttribute('href') || ''));
      var smallBanner = el.naturalWidth >= 250 && el.naturalHeight <= 120 && !storyHost(src);
      if ((offLink && haveStory) || (inRoot && (foreign || banner || adLink || smallBanner))) hide(el);
    }
    // Hộp nổi/dính có quảng cáo ở bất kỳ góc nào, kể cả cỡ nhỏ.
    if (haveStory && document.body) {
      var boxes = document.body.querySelectorAll('div,aside,section,a');
      for (var f = 0; f < boxes.length; f++) {
        var box = boxes[f];
        var pos = getComputedStyle(box).position;
        if ((pos !== 'fixed' && pos !== 'sticky') || holdsStory(box) || box.closest('#blr-clean-wrap')) continue;
        var offsite = Array.prototype.some.call(
          box.matches('a[href]') ? [box] : box.querySelectorAll('a[href]'),
          function (x) { return x.querySelector('img') && site(hostOf(x.href)) !== pageSite; });
        if (offsite || box.querySelector('iframe,video,[data-blr-anim],[data-blr-hidden]')) hide(box);
      }
    }
    // Strip CSS background-image GIF banners as well.
    var bgEls = document.querySelectorAll('a[style*="gif" i],div[style*="gif" i],ins[style*="gif" i],span[style*="gif" i]');
    for (var b = 0; b < bgEls.length; b++) {
      var bel = bgEls[b];
      if (bel.closest('[data-blr-hidden]') || holdsStory(bel)) continue;
      var bg = bel.style.backgroundImage || '';
      if (/url\([^)]*(?:\.gif(?:[?#][^)]*)?|data:image\/gif[^)]*)["']?\)/i.test(bg)) {
        bel.style.setProperty('background-image', 'none', 'important');
        if ((bel.textContent || '').trim().length < 5) hide(bel);
        else { bel.setAttribute('data-blr-hidden', '1'); removed++; }
      }
    }
    if (removed || story.length !== lastStoryCount) {
      lastStoryCount = story.length;
      post({ t: 'ads', url: location.href, n: removed, story: story.length });
    }
    if (window.__blrClean) syncCleanView(story, root);
  }

  // ---- Clean Image Reader (static story images + site attribution) -------
  var cleanUrls = [];
  function ensureCleanStyles() {
    if (document.getElementById('blr-clean-style')) return;
    var st = document.createElement('style');
    st.id = 'blr-clean-style';
    st.textContent =
      'html.blr-clean-on,html.blr-clean-on body{background:#111214!important;margin:0!important;padding:0!important;overflow-x:hidden!important}'
      + 'html.blr-clean-on body>*:not(#blr-clean-wrap){display:none!important}'
      + '#blr-clean-wrap{display:none;width:100%;min-height:100vh;background:#111214;color:#e5e7eb;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif;padding-bottom:84px;box-sizing:border-box}'
      + 'html.blr-clean-on #blr-clean-wrap{display:block!important}'
      + '.blr-clean-bar{padding:12px 14px;background:#1b1d21;border-bottom:1px solid rgba(255,255,255,.08);display:flex;flex-direction:column;gap:4px}'
      + '.blr-clean-src{font-size:12px;font-weight:700;color:#93c5fd;letter-spacing:.2px}'
      + '.blr-clean-title{font-size:13px;color:#d1d5db;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}'
      + '.blr-clean-list{display:flex;flex-direction:column;align-items:center;width:100%}'
      + '.blr-clean-list img{display:block;width:100%;max-width:900px;height:auto!important;margin:0 auto;border:0}'
      + '.blr-clean-empty{padding:48px 20px;text-align:center;color:#9ca3af;font-size:14px}'
      + '.blr-clean-foot{padding:18px 14px 28px;text-align:center;font-size:12px;color:#9ca3af;border-top:1px solid rgba(255,255,255,.08);margin-top:12px}';
    (document.head || document.documentElement).appendChild(st);
  }
  function lazyUrl(img) {
    for (var i = 0; i < LAZY_ATTRS.length; i++) {
      var v = (img.getAttribute(LAZY_ATTRS[i]) || '').trim();
      // data-srcset: "a.jpg 400w, b.jpg 800w" thì lấy bản lớn nhất (cuối).
      if (LAZY_ATTRS[i] === 'data-srcset' && v) v = v.split(',').pop().trim().split(/\s+/)[0];
      if (v && !isGifUrl(v) && (/^(https?:|\/|\.\.?\/)/i.test(v) || /\.(jpe?g|png|webp|avif)(\?|$)/i.test(v))) {
        try { return new URL(v, location.href).href; } catch (e) { return v; }
      }
    }
    return null;
  }
  function resolveLazyStaticUrl(img) {
    var lazy = lazyUrl(img);
    if (lazy) return lazy;
    var cur = (img.currentSrc || img.src || img.getAttribute('src') || '').trim();
    return cur && !isGifUrl(cur) ? cur : null;
  }
  // Ảnh lười chỉ có ảnh giữ chỗ: gán link thật để trang tải luôn, không chờ cuộn tới.
  function forceLazy() {
    Array.prototype.forEach.call(document.images, function (i) {
      if (i.closest('#blr-clean-wrap') || i.hasAttribute('data-blr-hidden') || i.hasAttribute('data-blr-forced')) return;
      var u = lazyUrl(i);
      if (!u || (i.complete && i.naturalWidth >= 300)) return;
      i.setAttribute('data-blr-forced', '1');
      i.loading = 'eager';
      i.addEventListener('load', sweepSoon);
      i.src = u;
    });
  }
  function collectCleanUrls(story, root) {
    var seen = {}, items = [];
    function pushEl(el, url) {
      if (!url || seen[url] || isGifUrl(url)) return;
      seen[url] = true;
      items.push({
        url: url,
        w: el ? (el.naturalWidth || 0) : 0,
        h: el ? (el.naturalHeight || 0) : 0,
        host: hostOf(url)
      });
    }
    if (root) {
      var rImgs = root.querySelectorAll('img');
      for (var i = 0; i < rImgs.length; i++) {
        var el = rImgs[i];
        if (el.closest('#blr-clean-wrap') || el.hasAttribute('data-blr-hidden') || isGifImg(el)) continue;
        var a = el.closest('a[href]');
        if (a && (site(hostOf(a.href)) !== pageSite || a.target === '_blank')) continue;
        var pending = !el.complete || el.naturalWidth < 2 || el.hasAttribute('data-blr-forced');
        if (!pending && (el.naturalWidth < 300 || el.naturalHeight < 180)) continue;
        pushEl(el, resolveLazyStaticUrl(el));
      }
    }
    if (items.length === 0 && story && story.length) {
      for (var j = 0; j < story.length; j++) {
        pushEl(story[j], story[j].currentSrc || story[j].src);
      }
    }
    if (items.length === 0) {
      var all = document.images;
      for (var k = 0; k < all.length; k++) {
        var im = all[k];
        if (im.closest('#blr-clean-wrap') || im.hasAttribute('data-blr-hidden') || isGifImg(im)) continue;
        if (im.complete && im.naturalWidth >= 300 && im.naturalHeight >= 200) {
          pushEl(im, im.currentSrc || im.src);
        }
      }
    }
    // Prefer the main long vertical story strip when present (often 1 long image
    // is the entire chapter, so drop unrelated thumbnails/banners/covers).
    var tallest = null;
    for (var m = 0; m < items.length; m++) {
      var it = items[m];
      if (it.w > 0 && it.h > 0 && (!tallest || it.h > tallest.h)) tallest = it;
    }
    if (tallest && tallest.h >= 1000 && tallest.h >= tallest.w * 1.8) {
      var minKeepH = Math.max(800, tallest.h * 0.4);
      var mainOnly = [];
      for (var p = 0; p < items.length; p++) {
        var cand = items[p];
        if (dirOf(cand.url) === dirOf(tallest.url) ||
            (cand.host === tallest.host && (cand.h < 2 || (cand.h >= minKeepH && cand.h >= cand.w * 1.2)))) {
          mainOnly.push(cand.url);
        }
      }
      if (mainOnly.length > 0) return mainOnly;
      return [tallest.url];
    }
    var out = [];
    for (var n = 0; n < items.length; n++) out.push(items[n].url);
    return out;
  }
  function syncCleanView(story, root) {
    ensureCleanStyles();
    var wrap = document.getElementById('blr-clean-wrap');
    if (!wrap) {
      wrap = document.createElement('div');
      wrap.id = 'blr-clean-wrap';
      wrap.innerHTML =
        '<div class="blr-clean-bar">'
        + '<div class="blr-clean-src"></div>'
        + '<div class="blr-clean-title"></div>'
        + '</div>'
        + '<div class="blr-clean-list"></div>'
        + '<div class="blr-clean-foot"></div>';
      (document.body || document.documentElement).appendChild(wrap);
    }
    // Cùng cách lấy ảnh với tải offline, để đọc online và offline đủ như nhau.
    var urls = storyUrls();
    if (!urls.length) urls = collectCleanUrls(story, root);
    // Không có ảnh truyện (trang tìm kiếm, trang giới thiệu, truyện chữ...) thì tắt chế độ chỉ xem ảnh để thấy trang thật.
    if (urls.length === 0) {
      document.documentElement.classList.remove('blr-clean-on');
      cleanUrls = [];
      return;
    }
    document.documentElement.classList.add('blr-clean-on');
    var host = location.hostname.replace(/^www\./i, '');
    var barSrc = wrap.querySelector('.blr-clean-src');
    var barTitle = wrap.querySelector('.blr-clean-title');
    var foot = wrap.querySelector('.blr-clean-foot');
    if (barSrc) barSrc.textContent = 'Nguồn: ' + host + ' · ' + urls.length + ' ảnh truyện';
    if (barTitle) barTitle.textContent = (findHeading() || document.title || location.href);
    if (foot) foot.textContent = 'Nội dung thuộc về ' + host + ' (' + location.href + ')';
    var same = urls.length === cleanUrls.length && urls.every(function (u, idx) { return u === cleanUrls[idx]; });
    if (same) return;
    var list = wrap.querySelector('.blr-clean-list');
    if (!list) return;
    // Chỉ thêm ảnh mới ở cuối thì giữ ảnh cũ, không làm nhảy vị trí đang đọc.
    var keep = cleanUrls.length && urls.length > cleanUrls.length &&
      cleanUrls.every(function (u, idx) { return u === urls[idx]; }) ? cleanUrls.length : 0;
    cleanUrls = urls;
    if (!keep) list.innerHTML = '';
    if (urls.length === 0) {
      var empty = document.createElement('div');
      empty.className = 'blr-clean-empty';
      empty.textContent = 'Chưa tìm thấy ảnh truyện tĩnh trên trang này. Đang tải hoặc trang là truyện chữ.';
      list.appendChild(empty);
      return;
    }
    for (var i = keep; i < urls.length; i++) {
      var img = document.createElement('img');
      img.className = 'blr-story';
      img.onerror = function () {
        // Lỗi mạng tạm thời: thử lại tối đa 2 lần.
        var el = this, n = +(el.getAttribute('data-blr-try') || 0);
        if (n >= 2) return;
        el.setAttribute('data-blr-try', n + 1);
        var src = el.src;
        setTimeout(function () { el.src = ''; el.src = src; }, 1000 * (n + 1));
      };
      img.src = urls[i];
      img.alt = 'Trang ' + (i + 1);
      list.appendChild(img);
    }
  }
  B.setClean = function (on) {
    window.__blrClean = !!on;
    if (on) {
      ensureCleanStyles();
      document.documentElement.classList.add('blr-clean-on');
      lastSig = '';
      cleanUrls = [];
      sweep();
    } else {
      document.documentElement.classList.remove('blr-clean-on');
      var w = document.getElementById('blr-clean-wrap');
      if (w) w.remove();
      cleanUrls = [];
    }
  };

  // ---- Auto-scroll (1 = slow, 2 = medium, 3 = fast, 0 = off) --------------
  var asSpeed = 0, asRaf = null, asLastTs = 0, asAcc = 0, asTouch = false, asResumeT = null;
  var AS_PX_PER_SEC = { 1: 45, 2: 105, 3: 200 };
  window.addEventListener('touchstart', function () {
    asTouch = true;
    if (asResumeT) { clearTimeout(asResumeT); asResumeT = null; }
  }, { passive: true });
  window.addEventListener('touchend', function () {
    if (asResumeT) clearTimeout(asResumeT);
    asResumeT = setTimeout(function () { asTouch = false; asLastTs = 0; }, 350);
  }, { passive: true });
  function asTick(ts) {
    if (!asSpeed) { asRaf = null; return; }
    if (asTouch) { asLastTs = ts; asRaf = requestAnimationFrame(asTick); return; }
    if (!asLastTs) asLastTs = ts;
    var dt = Math.min(0.05, Math.max(0, (ts - asLastTs) / 1000));
    asLastTs = ts;
    var m = metrics();
    if (m.max > 0 && m.y >= m.max - 2) {
      B.setAutoScroll(0);
      post({ t: 'autoscroll', url: location.href, active: false, reason: 'end' });
      return;
    }
    asAcc += (AS_PX_PER_SEC[asSpeed] || 105) * dt;
    var step = Math.floor(asAcc);
    if (step >= 1) {
      asAcc -= step;
      window.scrollBy(0, step);
    }
    asRaf = requestAnimationFrame(asTick);
  }
  B.setAutoScroll = function (speed) {
    asSpeed = speed | 0;
    window.__blrAutoScroll = asSpeed;
    asLastTs = 0;
    asAcc = 0;
    if (asSpeed > 0 && !asRaf) asRaf = requestAnimationFrame(asTick);
    if (asSpeed <= 0 && asRaf) { cancelAnimationFrame(asRaf); asRaf = null; }
  };

  // ---- chapter list for quick switching -----------------------------------
  B.chapters = function () {
    var seen = {}, out = [];
    var els = document.querySelectorAll('select option[value], a[href]');
    for (var i = 0; i < els.length; i++) {
      var el = els[i];
      var raw = el.tagName === 'OPTION' ? el.value : el.getAttribute('href');
      var m = (el.textContent || '').match(/(?:chapter|chap|chương|ch\.|tập|episode|ep\.)\s*(\d{1,5})/i);
      if (!m || !raw || raw.indexOf('/') < 0) continue;
      var u = null;
      try { u = new URL(raw, location.href).href; } catch (e) { continue; }
      if (!/^https?:/.test(u) || seen[m[1]]) continue;
      seen[m[1]] = true;
      out.push({ n: +m[1], url: u });
    }
    post({ t: 'chapters', url: location.href, list: out });
  };

  // ---- white page background in images -> black ----------------------------
  // Only white connected to the left/right edges is background, so speech
  // bubbles, eyes and clothes stay white.
  function blacken(d, w, h) {
    var n = w * h, mark = new Uint8Array(n), st = new Int32Array(n), top = 0, count = 0;
    // Chỉ trắng tinh của giấy; da sáng màu thường ngả màu hoặc dưới 248.
    function white(p) { var k = p * 4; return d[k] >= 248 && d[k + 1] >= 248 && d[k + 2] >= 248; }
    // Viền xám nhạt còn sót do khử răng cưa.
    function fringe(p) {
      var k = p * 4, lo = Math.min(d[k], d[k + 1], d[k + 2]);
      return lo >= 232 && Math.max(d[k], d[k + 1], d[k + 2]) - lo <= 10;
    }
    function push(p, v) {
      if (mark[p] || !(v === 2 || (v === 3 ? fringe(p) : white(p)))) return;
      mark[p] = v === 3 ? 1 : v;
      st[top++] = p;
    }
    function around(p, v) {
      var x = p % w;
      if (x > 0) push(p - 1, v);
      if (x < w - 1) push(p + 1, v);
      if (p >= w) push(p - w, v);
      if (p < n - w) push(p + w, v);
    }
    // Lan theo từng ô vuông trắng hoàn toàn: khe hẹp và mảng trắng nhỏ không lọt qua.
    var b = Math.max(8, Math.round(w / 40)), bw = Math.ceil(w / b), bh = Math.ceil(h / b);
    var full = new Uint8Array(bw * bh).fill(1), seen = new Uint8Array(bw * bh), q = [];
    for (var p0 = 0; p0 < n; p0++) if (!white(p0)) full[((p0 / w / b) | 0) * bw + (((p0 % w) / b) | 0)] = 0;
    function block(c) { if (full[c] && !seen[c]) { seen[c] = 1; q.push(c); } }
    function spread(from) {
      for (var at = from; at < q.length; at++) {
        var c = q[at], cx = c % bw, cy = (c / bw) | 0;
        if (cx > 0) block(c - 1);
        if (cx < bw - 1) block(c + 1);
        if (cy > 0) block(c - bw);
        if (cy < bh - 1) block(c + bw);
      }
    }
    function paint(c) {
      var cx = c % bw, cy = (c / bw) | 0;
      for (var yy = cy * b; yy < Math.min(h, (cy + 1) * b); yy++) {
        for (var xx = cx * b; xx < Math.min(w, (cx + 1) * b); xx++) {
          mark[yy * w + xx] = 1;
          st[top++] = yy * w + xx;
          count++;
        }
      }
    }
    for (var y = 0; y < bh; y++) { block(y * bw); block(y * bw + bw - 1); }
    spread(0);
    q.forEach(paint);
    // Mảng không chạm mép bên: chỉ tô khi là khoảng trống lớn, đặc (bong bóng có chữ thì rỗ),
    // hoặc là dải nền chạy gần hết chiều ngang ở đầu/cuối ảnh.
    for (var c0 = 0; c0 < bw * bh; c0++) {
      if (!full[c0] || seen[c0]) continue;
      var from = q.length;
      block(c0);
      spread(from);
      var part = q.slice(from), l = bw, r = 0, t = bh, bt = 0;
      part.forEach(function (c) {
        var cx = c % bw, cy = (c / bw) | 0;
        l = Math.min(l, cx); r = Math.max(r, cx); t = Math.min(t, cy); bt = Math.max(bt, cy);
      });
      var solid = part.length >= bw * bw * 0.15 && part.length >= (r - l + 1) * (bt - t + 1) * 0.92;
      var band = (t === 0 || bt === bh - 1) && r - l + 1 >= bw * 0.9;
      if (solid || band) part.forEach(paint);
    }
    if (count < n * 0.04) return false;
    // Nới thêm tối đa một ô để sát viền, quanh chữ.
    for (var step = 0; step < b && top; step++) {
      var edge = st.slice(0, top);
      top = 0;
      for (var e = 0; e < edge.length; e++) around(edge[e], 3);
    }
    top = 0;
    // Small blobs floating on the background are loose text: lighten so it stays readable.
    var lim = Math.round(w * 0.08);
    for (var s0 = 0; s0 < n; s0++) {
      if (mark[s0]) continue;
      var list = [], x0 = w, x1 = 0, y0 = h, y1 = 0;
      push(s0, 2);
      while (top) {
        var p = st[--top], px = p % w, py = (p / w) | 0;
        if (px < x0) x0 = px;
        if (px > x1) x1 = px;
        if (py < y0) y0 = py;
        if (py > y1) y1 = py;
        if (list.length <= lim * lim) list.push(p);
        around(p, 2);
      }
      if (x1 - x0 > lim || y1 - y0 > lim) continue;
      for (var i = 0; i < list.length; i++) {
        var k = list[i] * 4, r = d[k], g = d[k + 1], b = d[k + 2];
        if (Math.max(r, g, b) - Math.min(r, g, b) < 40) { d[k] = 255 - r; d[k + 1] = 255 - g; d[k + 2] = 255 - b; }
      }
    }
    for (var q = 0; q < n; q++) if (mark[q] === 1) d[q * 4] = d[q * 4 + 1] = d[q * 4 + 2] = 0;
    return true;
  }
  var dimOn = false, dimImg = null, dimSrc = '', dimT = null;
  function undim(img) {
    img.style.removeProperty('content');
    img.removeAttribute('data-blr-black');
  }
  // One image at a time, closest to the screen first.
  function nextDim() {
    if (!dimOn || dimImg) return;
    var best = null, dist = Infinity, src = '';
    Array.prototype.forEach.call(document.images, function (i) {
      if (!i.complete || i.naturalWidth < 300 || i.naturalHeight < 200 || isGifImg(i)) return;
      var u = realUrl(i);
      if (!u || i.getAttribute('data-blr-black') === u) return;
      var r = i.getBoundingClientRect(), far = Math.abs(r.top);
      if (r.width && far < dist) { best = i; dist = far; src = u; }
    });
    if (!best) return;
    if (best.hasAttribute('data-blr-black')) undim(best);
    dimImg = best;
    dimSrc = src;
    dimT = setTimeout(function () { B.gotImage(src, ''); }, 20000);
    post({ t: 'img', url: location.href, src: src });
  }
  B.gotImage = function (src, data) {
    var img = dimImg;
    if (!img || src !== dimSrc) return;
    clearTimeout(dimT);
    img.setAttribute('data-blr-black', src);
    function done() { dimImg = null; setTimeout(nextDim, 0); }
    if (!data || !dimOn) return done();
    var im = new Image();
    im.onerror = done;
    im.onload = function () {
      try {
        var w = im.naturalWidth, h = im.naturalHeight;
        if (w * h > 24e6) return done();
        var c = document.createElement('canvas');
        c.width = w;
        c.height = h;
        var g = c.getContext('2d');
        g.drawImage(im, 0, 0);
        var pix = g.getImageData(0, 0, w, h);
        if (!blacken(pix.data, w, h)) return done();
        g.putImageData(pix, 0, 0);
        c.toBlob(function (blob) {
          // CSS content keeps src untouched, so downloads still see the real link.
          if (blob && dimOn) img.style.setProperty('content', 'url("' + URL.createObjectURL(blob) + '")', 'important');
          done();
        }, 'image/jpeg', 0.92);
      } catch (e) { done(); }
    };
    im.src = 'data:image/png;base64,' + data;
  };
  B.setTone = function (color) {
    var el = document.getElementById('blr-tone');
    if (!color) { if (el) el.remove(); return; }
    if (!el) {
      el = document.createElement('div');
      el.id = 'blr-tone';
      el.style.cssText = 'position:fixed;top:0;left:0;right:0;bottom:0;pointer-events:none;' +
        'z-index:2147483647;mix-blend-mode:multiply';
      document.documentElement.appendChild(el);
    }
    el.style.background = color;
  };

  B.setDim = function (level) {
    dimOn = !!level;
    if (!dimOn) Array.prototype.forEach.call(document.querySelectorAll('img[data-blr-black]'), undim);
    nextDim();
  };

  function sweepSoon() { if (!sweepT) sweepT = setTimeout(sweep, 350); }
  document.addEventListener('load', sweepSoon, true);
  try { new MutationObserver(sweepSoon).observe(document.documentElement, { childList: true, subtree: true }); } catch (e) {}
  [500, 1500, 4000, 8000].forEach(function (d) { setTimeout(sweepSoon, d); });
  if (window.__blrClean) B.setClean(true);
  if (window.__blrAutoScroll) B.setAutoScroll(window.__blrAutoScroll);
  // Danh sách link ảnh truyện của trang hiện tại, để Smart Offline lưu đúng ảnh đang xem.
  // Ảnh truyện nằm chung một khung và đa số chung một thư mục trên máy chủ.
  // Lấy theo khung đó, kể cả trang chưa kịp tải (lazy), bỏ quảng cáo và ảnh gợi ý.
  function dirOf(u) { return u.split('?')[0].replace(/[^\/]*$/, ''); }
  function realUrl(img) {
    var u = resolveLazyStaticUrl(img);
    if (!u) return null;
    try { u = new URL(u, location.href).href; } catch (e) { return null; }
    return /^https?:/i.test(u) ? u : null;
  }
  function storyUrls() {
    forceLazy();
    var seeds = Array.prototype.filter.call(document.querySelectorAll('img.blr-story'), function (i) {
      return !i.closest('#blr-clean-wrap') && !i.hasAttribute('data-blr-hidden') && !isGifImg(i) && realUrl(i);
    });
    if (!seeds.length) return [];
    var dirs = {}, top = '';
    seeds.forEach(function (i) {
      var d = dirOf(realUrl(i));
      dirs[d] = (dirs[d] || 0) + 1;
      if (!top || dirs[d] > dirs[top]) top = d;
    });
    var main = seeds.filter(function (i) { return dirOf(realUrl(i)) === top; });
    var root = main[0].parentElement;
    main.forEach(function (i) { while (root && !root.contains(i)) root = root.parentElement; });
    // Mới thấy 1 ảnh thì leo lên khung chứa thêm ảnh khác.
    while (root && root !== document.body && root.querySelectorAll('img').length < 3) root = root.parentElement;
    // Truyện chia nhiều khung: leo lên tới khi khung chứa hết ảnh cùng thư mục.
    function inTop(i) {
      var u = !i.closest('#blr-clean-wrap') && realUrl(i);
      return u && dirOf(u) === top;
    }
    var all = Array.prototype.filter.call(document.images, inTop).length;
    while (root && root !== document.body &&
           Array.prototype.filter.call(root.querySelectorAll('img'), inTop).length < all) root = root.parentElement;
    var hosts = {};
    Object.keys(dirs).forEach(function (d) { if (d === top || dirs[d] >= 3) hosts[hostOf(d)] = 1; });
    var out = [], seen = {};
    Array.prototype.forEach.call((root || document.body).querySelectorAll('img'), function (i) {
      if (i.closest('#blr-clean-wrap') || i.hasAttribute('data-blr-hidden') || isGifImg(i)) return;
      var u = realUrl(i);
      if (!u || seen[u] || !hosts[hostOf(u)]) return;
      var a = i.closest('a[href]');
      if (a && (site(hostOf(a.href)) !== pageSite || a.target === '_blank')) return;
      // Ảnh khác thư mục chỉ nhận khi đã tải và đủ to như một trang truyện.
      if (dirOf(u) !== top && !i.hasAttribute('data-blr-forced') &&
          !(i.naturalWidth >= 400 && i.naturalHeight >= 300)) return;
      seen[u] = 1;
      out.push(u);
    });
    return out;
  }
  window.__blrStoryUrls = function () { return JSON.stringify(storyUrls()); };
  // Cuộn hết trang một lượt để trang tự nạp đủ ảnh, rồi về chỗ cũ.
  function loadAll(done) {
    var back = window.scrollY, html = document.documentElement;
    var clean = html.classList.contains('blr-clean-on'), steps = 0, still = 0;
    html.classList.remove('blr-clean-on');
    loadingAll = true;
    window.scrollTo(0, 0);
    var iv = setInterval(function () {
      window.scrollBy(0, window.innerHeight);
      forceLazy();
      var end = window.scrollY + window.innerHeight >= html.scrollHeight - 4;
      still = end ? still + 1 : 0;
      if (still < 6 && ++steps < 300) return;
      clearInterval(iv);
      if (clean) html.classList.add('blr-clean-on');
      window.scrollTo(0, back);
      setTimeout(function () { loadingAll = false; lastSig = ''; sweep(); done(); }, 600);
    }, 200);
  }
  B.getImages = function () {
    if (loadingAll) return;
    loadAll(function () { post({ t: 'images', url: location.href, urls: storyUrls() }); });
  };
  // Bấm "Về chỗ đọc dở": cho phép cuộn lại dù đã chạm màn hình.
  B.resume = function (ratio) { userMoved = false; B.restore(ratio); };
  sweep();
})();
''';