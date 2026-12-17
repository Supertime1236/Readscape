/// JavaScript injected into the reading WebView.
///
/// [readerEarlyScript] runs as soon as a page starts loading: it hides common
/// ad containers/iframes and stops pages from opening popups.
/// [readerPageScript] runs once the page finished (it includes the early
/// part). It talks to Dart through the `Reader` channel:
///   {t:'links',  url, next, prev}      next/previous chapter links
///   {t:'scroll', url, y, max, vh}      throttled scroll position
///   {t:'ads',    url, n}               how many ad blocks were hidden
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
      + 'iframe[src*="taboola"],iframe[src*="outbrain"]{display:none!important}';
    var s = document.createElement('style');
    s.textContent = css;
    (document.head || document.documentElement).appendChild(s);
  } catch (e) {}
})();
''';

const readerPageScript = readerEarlyScript +
    r'''
(function () {
  if (window.__blr) { window.__blr.links(); return; }
  var B = window.__blr = {};
  function post(o) { try { Reader.postMessage(JSON.stringify(o)); } catch (e) {} }

  // ---- next / previous chapter links -------------------------------------
  var NEXT = /(^|[^a-z])next([^a-z]|$)|chương sau|chap sau|chapter sau|chương tiếp|chap tiếp|tiếp theo|›|»|→/i;
  var PREV = /(^|[^a-z])prev(ious)?([^a-z]|$)|chương trước|chap trước|chapter trước|trang trước|‹|«|←/i;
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
  var lastLinks = '';
  B.links = function () {
    var o = { t: 'links', url: location.href, next: find('next', NEXT), prev: find('prev', PREV) };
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
  window.addEventListener('scroll', function () {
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
    window.addEventListener(e, function () { userMoved = true; }, { passive: true });
  });
  B.restore = function (ratio) {
    var tries = 0;
    var iv = setInterval(function () {
      tries++;
      if (userMoved || tries > 20) { clearInterval(iv); return; }
      var m = metrics();
      if (m.max > 0) window.scrollTo(0, Math.round(m.max * ratio));
    }, 400);
  };

  // ---- chapter images: hide ads, optional white->black ----------------------
  // Chapter pages = big, tall-ish images. Work out which host serves them and
  // which element holds them all, then hide everything inside that holder that
  // is not a chapter image: iframes, <ins>, third-party or banner-shaped
  // images. Nothing that contains a chapter image is ever hidden.
  var removed = 0, runs = 0, sweepT = null, lastSig = '';
  function site(h) {
    var p = h.toLowerCase().split('.');
    return p.length <= 2 ? h.toLowerCase() : p.slice(-2).join('.');
  }
  function hostOf(u) { try { return new URL(u, location.href).host; } catch (e) { return ''; } }
  var pageSite = site(location.host);

  // Dark mode: an SVG filter turns near-white pixels of chapter images
  // transparent over a black backdrop, so white paper/bubbles become black
  // while the art keeps its colors. Pure CSS, so no CORS limits.
  function ensureDarkAssets() {
    if (document.getElementById('blr-dark-svg')) return;
    var st = document.createElement('style');
    st.textContent = 'html.blr-dark-on,html.blr-dark-on body,html.blr-dark-on .blr-dark-bg{background:#000!important}'
      + 'html.blr-dark-on img.blr-story{filter:url(#blr-dark)}';
    (document.head || document.documentElement).appendChild(st);
    var wrap = document.createElement('div');
    wrap.id = 'blr-dark-svg';
    wrap.style.cssText = 'position:absolute;width:0;height:0;overflow:hidden';
    wrap.innerHTML = '<svg xmlns="http://www.w3.org/2000/svg" width="0" height="0">'
      + '<filter id="blr-dark" x="0" y="0" width="100%" height="100%" color-interpolation-filters="sRGB">'
      + '<feColorMatrix in="SourceGraphic" type="matrix" values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.2126 0.7152 0.0722 0 0" result="lum"/>'
      + '<feComponentTransfer in="lum" result="mask"><feFuncA type="linear" slope="14" intercept="-13"/></feComponentTransfer>'
      + '<feComposite in="SourceGraphic" in2="mask" operator="out" result="fg"/>'
      + '<feFlood flood-color="#000" result="bg"/>'
      + '<feMerge><feMergeNode in="bg"/><feMergeNode in="fg"/></feMerge>'
      + '</filter></svg>';
    (document.body || document.documentElement).appendChild(wrap);
  }
  B.setDark = function (on) {
    window.__blrDark = !!on;
    if (on) ensureDarkAssets();
    document.documentElement.classList.toggle('blr-dark-on', !!on);
    lastSig = '';
    sweepSoon();
  };

  function sweep() {
    sweepT = null;
    if (runs > 60) return;
    var imgs = document.images;
    var loaded = 0;
    for (var q = 0; q < imgs.length; q++) if (imgs[q].complete && imgs[q].naturalWidth) loaded++;
    var story = Array.prototype.filter.call(imgs, function (i) {
      return i.complete && i.naturalWidth >= 400 && i.naturalHeight >= 300 &&
        i.naturalHeight >= i.naturalWidth * 0.3 && !i.hasAttribute('data-blr-hidden');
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
    // Containers around the chapter images get a black background in dark mode.
    for (var pe = root; pe && pe !== document.documentElement; pe = pe.parentElement) pe.classList.add('blr-dark-bg');
    if (window.__blrNoAds) return;
    function holdsStory(n) { return story.some(function (i) { return n.contains(i); }); }
    function hide(el) {
      var t = el;
      while (t.parentElement && t.parentElement !== document.body && t.parentElement !== root &&
             t.parentElement.children.length === 1 && !holdsStory(t.parentElement)) t = t.parentElement;
      if (holdsStory(t)) return;
      t.style.setProperty('display', 'none', 'important');
      t.setAttribute('data-blr-hidden', '1');
      removed++;
    }
    var els = document.querySelectorAll('iframe, ins, img');
    for (var k = 0; k < els.length; k++) {
      var el = els[k];
      if (el.closest('[data-blr-hidden]') || holdsStory(el)) continue;
      var inRoot = root && root.contains(el);
      if (el.tagName === 'IFRAME' || el.tagName === 'INS') {
        if (inRoot) hide(el);
        continue;
      }
      if (!el.complete || !el.naturalWidth) continue; // judge loaded images only
      var src = hostOf(el.currentSrc || el.src);
      var a = el.closest('a[href]');
      var offLink = a && site(hostOf(a.href)) !== pageSite;
      var foreign = site(src) !== pageSite && !storyHost(src);
      var banner = el.naturalWidth >= 468 && el.naturalHeight <= el.naturalWidth * 0.25;
      if ((offLink && haveStory) || (inRoot && (foreign || banner))) hide(el);
    }
    if (removed) post({ t: 'ads', url: location.href, n: removed });
  }
  function sweepSoon() { if (!sweepT) sweepT = setTimeout(sweep, 500); }
  document.addEventListener('load', sweepSoon, true);
  try { new MutationObserver(sweepSoon).observe(document.documentElement, { childList: true, subtree: true }); } catch (e) {}
  [1500, 4000, 8000].forEach(function (d) { setTimeout(sweepSoon, d); });
  if (window.__blrDark) B.setDark(true);
  sweepSoon();
})();
''';