// DüğünPlan P05 kapak çizimi (P-5.7). P04-kapak.js'in (P-4.7) kopyasına sabah
// ve gece ışıkları eklenmiştir; "aksam" P04'teki çizimin kendisidir.
// Onaylanan taslak bu dosyayla çizilir; uygulamadaki WeddingCover aynı sırayı,
// sayıları ve renkleri kullanır.
// Düzlem 600×400 birim, başlangıç sol üst. Rastgele görünen her değer
// aşağıdaki R üretecinden gelir; Dart'ta aynı üreteç aynı diziyi verir.
// toFixed(n) ile yazılan her değer Dart'ta da n basamağa yuvarlanır.

var SEASONS = ['ilkbahar', 'yaz', 'sonbahar', 'kis'];
var C = {
  ilkbahar: {sky: ['#F2BFCB', '#FAD9D6', '#FDF0E3'], sun: [430, 150, 28], sc: '#FFF8EC', glow: '#FFE3E6', far: '#CDB9CC', mid: '#AFC39A', near: '#94B27F', w: ['#EACFD6', '#A9BCC4'], f0: '#5E7C4A', f1: '#6E8E58', fl: ['#F29FB5', '#FFFFFF', '#F7C4D2'], arch: '#FFFFFF'},
  yaz: {sky: ['#E5A39D', '#F7C6A2', '#FFE5BA'], sun: [400, 192, 32], sc: '#FFF3D6', glow: '#FFD6A3', far: '#C88E90', mid: '#A66A75', near: '#8C5060', w: ['#F1B78F', '#8A5865'], f0: '#55243A', f1: '#6A3246', fl: ['#F7E6D6', '#E89FA7', '#FFFFFF'], arch: '#FBEFE6'},
  sonbahar: {sky: ['#D58A69', '#ECB688', '#F8DCB3'], sun: [380, 190, 30], sc: '#FFEBC0', glow: '#FFC88C', far: '#B98472', mid: '#9C5C44', near: '#804631', w: ['#E3AE80', '#784838'], f0: '#57281F', f1: '#6B3425', fl: ['#E8964A', '#C4552F', '#F2C36B'], arch: '#FBEBDD'},
  kis: {sky: ['#A7A1C3', '#CEC5DD', '#EEE8F2'], sun: [420, 168, 26], sc: '#FFFFFF', glow: '#FFFFFF', far: '#BCB5D1', mid: '#8D85A9', near: '#716990', w: ['#DCD6E8', '#9A93B5'], f0: '#EFEBF4', f1: '#E0DAE9', fl: ['#B23A48', '#FFFFFF', '#C9505C'], arch: '#5C4A66'}
};

// P05 taslağı: ışık çeşitleri. "aksam" P04'te onaylanan paletin kendisidir.
var V = {
  sabah: {
    ilkbahar: {sky: ['#BFD6E8', '#E3EAF0', '#FBF1E8'], sun: [170, 120, 22], sc: '#FFFDF5', glow: '#FFFFFF', far: '#B9C3D6', mid: '#A9C49A', near: '#8FB27C', w: ['#D7E4EC', '#9DB6C2']},
    yaz: {sky: ['#A9CFE6', '#DCEBF0', '#FFF4DE'], sun: [180, 110, 24], sc: '#FFFDF2', glow: '#FFF6DA', far: '#AFB7CF', mid: '#9C8494', near: '#86677A', w: ['#CFE2EA', '#7E8FA6']},
    sonbahar: {sky: ['#C9D6E0', '#ECE6DC', '#FBEBD3'], sun: [170, 120, 22], sc: '#FFF9EC', glow: '#FFF0D6', far: '#B7B2B8', mid: '#A87455', near: '#8B5A3E', w: ['#D9DFE2', '#8D8E95']},
    kis: {sky: ['#C3D7EA', '#E4EDF5', '#FAFBFD'], sun: [180, 118, 22], sc: '#FFFFFF', glow: '#FFFFFF', far: '#C6CEE0', mid: '#93A0BC', near: '#7A87A6', w: ['#E1E9F2', '#9AAAC2']}
  },
  gece: {
    ilkbahar: {sky: ['#1E2340', '#3A3A62', '#6B5A7E'], sun: [440, 104, 17], sc: '#F6F1E1', glow: '#B9B6E0', far: '#4A4766', mid: '#3E5240', near: '#344A37', w: ['#4A4870', '#1E2240'], f0: '#2C3A28', f1: '#33452F'},
    yaz: {sky: ['#1B1E3A', '#2F2F57', '#5B4B72'], sun: [430, 100, 17], sc: '#F5F0E0', glow: '#A9A4D6', far: '#46405E', mid: '#3B2E45', near: '#33263D', w: ['#3F3D66', '#191B36'], f0: '#2A1622', f1: '#331C2A'},
    sonbahar: {sky: ['#1F1C35', '#3A2F4F', '#6A4D5E'], sun: [420, 104, 17], sc: '#F6EEDD', glow: '#B4A6CC', far: '#4C3F55', mid: '#3F2C2A', near: '#352420', w: ['#463C5E', '#1D1A30'], f0: '#2A1612', f1: '#33201A'},
    kis: {sky: ['#141A33', '#26305A', '#4E5A86'], sun: [430, 100, 17], sc: '#F4F6FF', glow: '#A8B6E8', far: '#5A6488', mid: '#3E4870', near: '#343D62', w: ['#3B4774', '#161C38'], f0: '#C9CFE6', f1: '#B7BEDA'}
  }
};
function pal(s, v) {
  var p = {}, b = C[s], o = (V[v] || {})[s] || {}, q;
  for (q in b) p[q] = b[q];
  for (q in o) p[q] = o[q];
  return p;
}

// Park–Miller üreteci: x = x × 16807 mod 2147483647, değer (x − 1) / 2147483646.
function R(seed) {
  var x = seed;
  return function () { x = (x * 16807) % 2147483647; return (x - 1) / 2147483646; };
}
function f1(v) { return (+v).toFixed(1); }

// Servi: (x, b) taban, h yükseklik. İki kübik eğri.
function cyp(x, b, h, c) {
  return '<path d="M' + x + ' ' + b + 'C' + (x - 13) + ' ' + f1(b - h * .35) + ' ' + (x - 8) + ' ' + f1(b - h * .8) + ' ' + x + ' ' + (b - h) +
    'C' + (x + 8) + ' ' + f1(b - h * .8) + ' ' + (x + 13) + ' ' + f1(b - h * .35) + ' ' + x + ' ' + b + 'Z" fill="' + c + '"/>';
}
// Çam: üç üçgen, gövde, beyaz tepe ve tek kar çizgisi.
function pine(x, b, h, c) {
  var w = h * .36, s = '';
  [[1, .62, .6], [.8, .36, .8], [.56, .08, 1]].forEach(function (t) {
    s += '<path d="M' + x + ' ' + f1(b - h * t[0]) + 'L' + f1(x + w * t[2]) + ' ' + f1(b - h * t[1]) + 'L' + f1(x - w * t[2]) + ' ' + f1(b - h * t[1]) + 'Z" fill="' + c + '"/>';
  });
  s += '<rect x="' + (x - 2) + '" y="' + f1(b - h * .1) + '" width="4" height="' + f1(h * .1) + '" fill="' + c + '"/>';
  s += '<path d="M' + x + ' ' + (b - h) + 'L' + f1(x + w * .24) + ' ' + f1(b - h * .85) + 'L' + f1(x - w * .24) + ' ' + f1(b - h * .85) + 'Z" fill="#fff"/>';
  s += '<path d="M' + f1(x - w * .5) + ' ' + f1(b - h * .38) + 'q' + f1(w * .5) + ' -4 ' + f1(w) + ' 0" stroke="#fff" stroke-width="2" fill="none" stroke-linecap="round" opacity=".85"/>';
  return s;
}
// Yuvarlak ağaç: gövde ve üç daire.
function roundTree(x, b, h, cs, tr) {
  var r = h * .32;
  return '<path d="M' + x + ' ' + b + 'V' + f1(b - h * .55) + '" stroke="' + tr + '" stroke-width="4"/>' +
    '<circle cx="' + f1(x - r * .5) + '" cy="' + f1(b - h * .62) + '" r="' + f1(r) + '" fill="' + cs[0] + '"/>' +
    '<circle cx="' + f1(x + r * .55) + '" cy="' + f1(b - h * .66) + '" r="' + f1(r * .9) + '" fill="' + cs[1] + '"/>' +
    '<circle cx="' + x + '" cy="' + f1(b - h * .85) + '" r="' + f1(r * .85) + '" fill="' + cs[2] + '"/>';
}
// Çiçek açmış ağaç: iki dallı gövde ve dokuz daire.
function blossom(x, b, h) {
  var o = '<path d="M' + x + ' ' + b + 'C' + (x - 2) + ' ' + f1(b - h * .25) + ' ' + (x + 4) + ' ' + f1(b - h * .4) + ' ' + (x - 4) + ' ' + f1(b - h * .6) +
    'M' + (x + 1) + ' ' + f1(b - h * .35) + 'C' + (x + 10) + ' ' + f1(b - h * .42) + ' ' + (x + 16) + ' ' + f1(b - h * .5) + ' ' + (x + 20) + ' ' + f1(b - h * .6) +
    '" stroke="#6B4A3A" stroke-width="4" fill="none" stroke-linecap="round"/>';
  var cy = b - h * .68, cs = ['#F3B4C4', '#F8CDD8', '#EC9DB2'];
  [[-30, -6, 18, 0], [-12, -24, 20, 1], [12, -20, 22, 2], [30, -4, 18, 0], [-20, 10, 16, 1], [6, 6, 20, 0], [26, 14, 14, 1], [-36, 14, 12, 2], [0, -36, 14, 2]].forEach(function (q) {
    o += '<circle cx="' + (x + q[0]) + '" cy="' + f1(cy + q[1]) + '" r="' + q[2] + '" fill="' + cs[q[3]] + '"/>';
  });
  return o;
}
// Düğün kemeri: direkler, yarım çember, tül ve çiçekler.
function archFlowers(p, s) {
  var o = '<path d="M490 346V284A30 30 0 0 1 550 284V338" fill="none" stroke="' + p.arch + '" stroke-width="3.6" stroke-linecap="round"/>' +
    '<path d="M492 281Q520 302 548 281" fill="none" stroke="#fff" stroke-width="2.2" opacity=".7"/>';
  var leaf = s === 'kis' ? '#4C6B5A' : (s === 'sonbahar' ? '#7A5A2E' : '#6E8E58');
  [[490, 284], [494, 269], [505, 258], [520, 254], [535, 258], [546, 269], [550, 284], [490, 298], [550, 298], [490, 312], [550, 314]].forEach(function (q, j) {
    o += '<circle cx="' + (q[0] + 2) + '" cy="' + (q[1] + 2) + '" r="5" fill="' + leaf + '"/>' +
      '<circle cx="' + q[0] + '" cy="' + q[1] + '" r="' + (j % 2 ? 3.6 : 4.6) + '" fill="' + p.fl[j % 3] + '"/>';
  });
  o += '<circle cx="483" cy="344" r="7" fill="' + leaf + '"/><circle cx="482" cy="341" r="4" fill="' + p.fl[0] + '"/>' +
    '<circle cx="557" cy="336" r="7" fill="' + leaf + '"/><circle cx="558" cy="333" r="4" fill="' + p.fl[1] + '"/>';
  return o;
}
// Mevsime özgü uçuşanlar: kar, yaprak veya kuşlar.
function parts(s, si) {
  var r = R((si + 1) * 977 + 13), o = '', j;
  if (s === 'kis') {
    for (j = 0; j < 70; j++) o += '<circle cx="' + f1(r() * 600) + '" cy="' + f1(r() * 400) + '" r="' + f1(0.8 + r() * 1.8) + '" fill="#fff" opacity="' + (0.55 + r() * 0.4).toFixed(2) + '"/>';
  } else if (s === 'ilkbahar' || s === 'sonbahar') {
    var cs = s === 'ilkbahar' ? ['#F4A9BC', '#FBD3DD', '#EE8FA8'] : ['#E07B3A', '#C4552F', '#EBA94E'];
    var n = s === 'ilkbahar' ? 26 : 20, sz = s === 'ilkbahar' ? 1 : 1.6;
    for (j = 0; j < n; j++) {
      var x = f1(r() * 600), y = f1(40 + r() * 300), a = (r() * 180).toFixed(0);
      o += '<ellipse cx="' + x + '" cy="' + y + '" rx="' + f1(3.2 * sz) + '" ry="' + f1(1.6 * sz) + '" transform="rotate(' + a + ' ' + x + ' ' + y + ')" fill="' + cs[j % 3] + '" opacity=".9"/>';
    }
  } else {
    o += '<g fill="none" stroke="#6A3246" stroke-width="1.6" stroke-linecap="round" opacity=".7"><path d="M232 118q6-5 10 0q4-5 10 0"/><path d="M262 104q5-4 8 0q3-4 8 0"/><path d="M214 134q4-3 7 0q3-3 7 0"/></g>';
  }
  return o;
}

var k = 0; // yalnız SVG kimliklerini ayırmak için
// Bir mevsimin 600×400 birimlik kapağı, çizim sırasıyla.
function inner(s, v) {
  var night = v === 'gece', p = pal(s, v), si = SEASONS.indexOf(s), i = k++, sx = p.sun[0], sy = p.sun[1], sr = p.sun[2], j;
  function id(n) { return n + '_' + i; }
  var o = '<defs>' +
    '<linearGradient id="' + id('s') + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="' + p.sky[0] + '"/><stop offset=".55" stop-color="' + p.sky[1] + '"/><stop offset="1" stop-color="' + p.sky[2] + '"/></linearGradient>' +
    '<radialGradient id="' + id('g') + '" cx="' + sx + '" cy="' + sy + '" r="230" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="' + p.glow + '" stop-opacity=".95"/><stop offset=".35" stop-color="' + p.glow + '" stop-opacity=".45"/><stop offset="1" stop-color="' + p.glow + '" stop-opacity="0"/></radialGradient>' +
    '<linearGradient id="' + id('w') + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="' + p.w[0] + '"/><stop offset="1" stop-color="' + p.w[1] + '"/></linearGradient>' +
    '<linearGradient id="' + id('m') + '" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="' + p.sky[2] + '" stop-opacity="0"/><stop offset="1" stop-color="' + p.sky[2] + '" stop-opacity=".45"/></linearGradient>' +
    '<radialGradient id="' + id('v') + '" cx="300" cy="200" r="380" gradientUnits="userSpaceOnUse"><stop offset=".55" stop-color="#2a1420" stop-opacity="0"/><stop offset="1" stop-color="#2a1420" stop-opacity=".38"/></radialGradient>' +
    '<filter id="' + id('b2') + '" x="-10%" y="-10%" width="120%" height="120%"><feGaussianBlur stdDeviation="1.9"/></filter>' +
    '<filter id="' + id('b6') + '" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="7"/></filter>' +
    '</defs>';
  // 1. Gökyüzü ve güneş ışıltısı
  o += '<rect width="600" height="400" fill="url(#' + id('s') + ')"/><rect width="600" height="400" fill="url(#' + id('g') + ')"/>';
  if (night) {
    var st = R((si + 1) * 211 + 5);
    for (j = 0; j < 55; j++) o += '<circle cx="' + f1(st() * 600) + '" cy="' + f1(st() * 190) + '" r="' + f1(0.6 + st() * 1.3) + '" fill="#fff" opacity="' + (0.45 + st() * 0.5).toFixed(2) + '"/>';
  }
  // 2. Bulutlar (bulanıklık 7)
  o += '<g filter="url(#' + id('b6') + ')" fill="#fff" opacity="' + (night ? .14 : (s === 'kis' ? .55 : .45)) + '"><ellipse cx="120" cy="90" rx="90" ry="14"/><ellipse cx="170" cy="104" rx="60" ry="10"/><ellipse cx="500" cy="70" rx="70" ry="11"/><ellipse cx="300" cy="130" rx="50" ry="8"/></g>';
  // 3. Güneş: bulanık hale ve disk
  o += '<circle cx="' + sx + '" cy="' + sy + '" r="' + f1(sr * 1.7) + '" fill="' + p.sc + '" opacity=".4" filter="url(#' + id('b6') + ')"/><circle cx="' + sx + '" cy="' + sy + '" r="' + sr + '" fill="' + p.sc + '"/>';
  if (night) o += '<circle cx="' + (sx - 5) + '" cy="' + (sy - 4) + '" r="4" fill="#000" opacity=".06"/><circle cx="' + (sx + 6) + '" cy="' + (sy + 5) + '" r="2.6" fill="#000" opacity=".06"/>';
  // 4. Uzak dağlar (bulanıklık 1,9); kışta karlı tepeler
  o += '<g filter="url(#' + id('b2') + ')">' + (s === 'kis'
    ? '<path d="M0 236L70 196L120 222L190 160L250 214L310 186L370 222L440 170L500 210L560 182L600 206V262H0Z" fill="' + p.far + '"/><g fill="#fff" opacity=".92"><path d="M190 160L172 178L182 176L190 184L198 175L210 179Z"/><path d="M440 170L424 186L433 184L441 191L449 183L458 186Z"/><path d="M310 186L298 197L306 196L311 201L316 196L322 198Z"/><path d="M70 196L58 206L66 205L71 210L76 205L82 207Z"/><path d="M560 182L548 192L556 191L561 196L566 191L572 193Z"/></g>'
    : '<path d="M0 226C40 208 80 198 120 212C160 226 200 184 250 202C300 220 330 220 380 198C430 176 470 178 520 196C570 214 580 212 600 204V262H0Z" fill="' + p.far + '"/>') + '</g>';
  // 5. Ufuk sisi
  o += '<rect y="186" width="600" height="76" fill="url(#' + id('m') + ')"/>';
  // 6. Orta tepeler
  o += '<path d="M0 234C50 220 110 224 160 240C210 256 240 254 300 258L0 258Z" fill="' + p.mid + '"/><path d="M330 258C400 248 470 230 530 234C590 238 590 244 600 242V258Z" fill="' + p.near + '"/>';
  // 7. Su ve güneşin su üstündeki parıltısı
  o += '<rect y="256" width="600" height="144" fill="url(#' + id('w') + ')"/><ellipse cx="' + sx + '" cy="262" rx="110" ry="9" fill="' + p.sc + '" opacity=".45" filter="url(#' + id('b6') + ')"/>';
  // 8. Yansıma: 11 yumuşak çizgi
  o += '<g fill="' + p.sc + '" filter="url(#' + id('b2') + ')">';
  var rr = R((si + 1) * 31 + 7);
  for (j = 0; j < 11; j++) {
    var w = sr * 2.2 * (1 - j * .07) * (0.7 + rr() * 0.6), dx = (rr() - .5) * 10;
    o += '<rect x="' + f1(sx - w / 2 + dx) + '" y="' + (261 + j * 10) + '" width="' + f1(w) + '" height="3" rx="1.5" opacity="' + (0.95 - j * 0.07).toFixed(2) + '"/>';
  }
  o += '</g><g fill="#fff" opacity=".35"><rect x="80" y="276" width="40" height="1.4"/><rect x="150" y="290" width="26" height="1.4"/><rect x="250" y="270" width="34" height="1.4"/><rect x="460" y="300" width="30" height="1.4"/><rect x="300" y="318" width="22" height="1.4"/></g>';
  // 9. Sandal (kış hariç)
  if (s !== 'kis') o += '<path d="M268 314L312 314L305 321L275 321Z" fill="' + p.f0 + '"/><path d="M275 323H305" stroke="' + p.sc + '" stroke-width="1.2" opacity=".5"/>';
  // 10. Sol kıyı ve kenar ışığı
  o += '<path d="M0 296C70 290 140 312 180 344C220 376 240 396 250 400H0Z" fill="' + p.f0 + '"/><path d="M0 296C70 290 140 312 180 344C220 376 240 396 250 400" fill="none" stroke="' + p.sky[2] + '" stroke-width="2" opacity=".35"/>';
  // 11. Ağaçlar
  if (s === 'ilkbahar') o += blossom(70, 300, 120) + cyp(130, 312, 70, '#55713F');
  else if (s === 'yaz') o += cyp(26, 300, 84, p.f0) + cyp(50, 302, 124, p.f0) + cyp(76, 306, 94, '#6E3446');
  else if (s === 'sonbahar') o += cyp(22, 298, 86, p.f0) + roundTree(60, 302, 100, ['#D9773B', '#B9502F', '#E9A24C'], '#4A241B') + roundTree(110, 312, 76, ['#C4552F', '#E3A14A', '#D9773B'], '#4A241B');
  else o += pine(36, 302, 112, '#3F3858') + pine(72, 306, 88, '#4A4266') + pine(108, 312, 66, '#3F3858');
  // 12. Sağ tepe, kenar ışığı ve tepelerdeki çiçekler (kış hariç)
  o += '<path d="M360 400C410 356 490 338 600 332V400Z" fill="' + p.f1 + '"/><path d="M360 400C410 356 490 338 600 332" fill="none" stroke="' + p.sky[2] + '" stroke-width="2" opacity=".35"/>';
  if (s !== 'kis') {
    var fr = R((si + 1) * 53 + 11);
    for (j = 0; j < 46; j++) {
      var L = j % 2, x = L ? fr() * 150 : 430 + fr() * 170;
      var yt = L ? 296 + Math.max(0, x - 40) * .2 : 332 + (600 - x) * .27;
      var y = yt + 14 + fr() * (392 - yt - 14);
      o += '<circle cx="' + f1(x) + '" cy="' + f1(y) + '" r="' + f1(1.4 + fr() * 1.2) + '" fill="' + p.fl[j % 3] + '" opacity="' + (night ? '.45' : '.85') + '"/>';
    }
  }
  // 13. Kemer ve uçuşanlar
  o += archFlowers(p, s) + (night && s === 'yaz' ? '' : parts(s, si));
  if (night) {
    o += '<g filter="url(#' + id('b2') + ')" fill="#FFE2A0">';
    for (j = 0; j <= 12; j++) { var an = Math.PI * j / 12; o += '<circle cx="' + f1(520 - 36 * Math.cos(an)) + '" cy="' + f1(286 - 36 * Math.sin(an)) + '" r="2.6"/>'; }
    o += '</g>';
    for (j = 0; j <= 12; j++) { var an2 = Math.PI * j / 12; o += '<circle cx="' + f1(520 - 36 * Math.cos(an2)) + '" cy="' + f1(286 - 36 * Math.sin(an2)) + '" r="1.3" fill="#FFF6DA"/>'; }
  }
  // 14. Doku: 600 nokta, sırayla beyaz ve siyah, opaklık 0,06
  var gr = R((si + 1) * 131 + 7);
  for (j = 0; j < 600; j++) o += '<circle cx="' + f1(gr() * 600) + '" cy="' + f1(gr() * 400) + '" r=".8" fill="' + (j % 2 ? '#000000' : '#ffffff') + '" opacity=".06"/>';
  // 15. Kenar kararması
  o += '<rect width="600" height="400" fill="url(#' + id('v') + ')"/>';
  return o;
}

// Görünüm pencereleri (x y genişlik yükseklik). Kutuyu taşmadan doldurur,
// ortalar ve taşanı keser (SVG "xMidYMid slice").
var VB = {ban: '0 115 600 240', th: '330 120 240 280', big: '0 0 600 400', kemer: '330 110 240 290'};
function cover(s, vb, v) {
  return '<svg viewBox="' + vb + '" width="100%" height="100%" preserveAspectRatio="xMidYMid slice" aria-hidden="true">' + inner(s, v) + '</svg>';
}
// Boş liste çizimi: 260×200 düzlem, kemer penceresinde kapak, altın çizgi,
// madalyon ve yüzükler, üç yıldız.
function arch(s) {
  var c = 'c' + (k++);
  return '<svg viewBox="0 0 260 200" width="100%" height="150" aria-hidden="true"><defs><clipPath id="' + c + '"><path d="M80 176V88a50 50 0 0 1 100 0v88z"/></clipPath></defs>' +
    '<g clip-path="url(#' + c + ')"><svg x="80" y="38" width="100" height="138" viewBox="' + VB.kemer + '" preserveAspectRatio="xMidYMid slice">' + inner(s) + '</svg></g>' +
    '<path d="M80 176V88a50 50 0 0 1 100 0v88z" fill="none" stroke="#B88B4C" stroke-width="1.2"/>' +
    '<circle cx="130" cy="176" r="19" fill="#fff" stroke="#B88B4C" stroke-width="1.2"/><circle cx="125" cy="176" r="7" fill="none" stroke="#652E42" stroke-width="1.8"/><circle cx="135" cy="176" r="7" fill="none" stroke="#B88B4C" stroke-width="1.8"/>' +
    '<path d="M130 18q1.5 6 6 7q-4.5 1-6 7q-1.5-6-6-7q4.5-1 6-7z" fill="#B88B4C"/><path d="M204 70q1 4 4 5q-3 1-4 5q-1-4-4-5q3-1 4-5z" fill="#B88B4C"/><path d="M56 130q1 4 4 5q-3 1-4 5q-1-4-4-5q3-1 4-5z" fill="#B88B4C"/></svg>';
}
document.querySelectorAll('[data-k]').forEach(function (e) {
  var s = e.dataset.s, kk = e.dataset.k;
  e.insertAdjacentHTML('afterbegin', kk === 'arch' ? arch(s) : cover(s, VB[kk], e.dataset.v));
});
