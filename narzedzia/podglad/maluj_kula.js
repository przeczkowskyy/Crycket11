// node maluj_kula.js <dane.txt> <folder> szer wys [razy] [od:co] : rasteryzuje klatki sali ROYAL ORB (podglad_kuli.py) do PPM k<nr>.ppm.
// Ten sam zapis sceny co maluj.js (M|, P|, F|, E|), a do tego wiersz przed klatką: S|Ambient r g b|Brightness|cc: jasność kontrast nasycenie r g b|lampy: x y z zasięg siła r g b; …
// Różnica: światło liczone dla każdego piksela (lampy punktowe na wielkich płytach podłogi), wygładzanie `razy` × `razy`, otoczenie wg Lighting z tej chwili.
// Światło dnia zmierzone 25.12 na zrzutach z gry (jak „laka" w maluj.js): spód 0,65, góra i +Z ok. 0,85 przy Ambient (158, 146, 168) i Brightness 1,35. Lampy są przybliżeniem.
const fs = require('fs'), rl = require('readline'), pth = require('path'), zlib = require('zlib');
const [, , plik, out, SW, SH, RAZY, CZESC] = process.argv;
const SS = +(RAZY || 1), W0 = +(SW || 640), H0 = +(SH || 360), W = W0 * SS, H = H0 * SS;
const [CZ_OD, CZ_CO] = (CZESC || '0:1').split(':').map(Number); // podział klatek na dwa procesy
const num = s => s.split(' ').map(Number);
const KOR = pth.join(__dirname, '..', '..'), M = {};
const SPIS = (() => { const s = {}; try { const m = JSON.parse(fs.readFileSync(pth.join(KOR, 'assets', 'manifest.json'), 'utf8')), a = m.assets || m; for (const n in a) if (a[n].roblox_image) s[a[n].roblox_image] = pth.join(KOR, a[n].processed) } catch (e) { } return s })();
function png(p) { // PNG bez przeplotu, 8 bitów → { w, h, d: RGB 0–1 }
  const b = fs.readFileSync(p); let i = 8, w, h, gl, typ, pal = null; const cz = [];
  while (i < b.length) { const n = b.readUInt32BE(i), t = b.toString('latin1', i + 4, i + 8), q = b.subarray(i + 8, i + 8 + n); if (t === 'IHDR') { w = q.readUInt32BE(0); h = q.readUInt32BE(4); gl = q[8]; typ = q[9] } else if (t === 'PLTE') pal = q; else if (t === 'IDAT') cz.push(q); i += 12 + n }
  const kan = { 0: 1, 2: 3, 3: 1, 4: 2, 6: 4 }[typ], bpp = Math.max(1, kan * gl >> 3), dl = Math.ceil(w * kan * gl / 8), s = zlib.inflateSync(Buffer.concat(cz)), o = Buffer.alloc(dl * h);
  for (let y = 0; y < h; y++) { const f = s[y * (dl + 1)]; for (let x = 0; x < dl; x++) { const v = s[y * (dl + 1) + 1 + x], l = x >= bpp ? o[y * dl + x - bpp] : 0, g = y ? o[(y - 1) * dl + x] : 0, c = x >= bpp && y ? o[(y - 1) * dl + x - bpp] : 0; let p = 0; if (f === 1) p = l; else if (f === 2) p = g; else if (f === 3) p = (l + g) >> 1; else if (f === 4) { const e = l + g - c, A = Math.abs(e - l), B = Math.abs(e - g), C = Math.abs(e - c); p = A <= B && A <= C ? l : B <= C ? g : c } o[y * dl + x] = v + p } }
  const d = new Float32Array(w * h * 3);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const k = (y * w + x) * 3; if (typ === 3) { const q = gl === 8 ? o[y * dl + x] : (o[y * dl + (x * gl >> 3)] >> (8 - gl - (x * gl & 7))) & ((1 << gl) - 1); for (let c = 0; c < 3; c++) d[k + c] = pal[q * 3 + c] / 255 } else { const q = y * dl + x * kan; for (let c = 0; c < 3; c++) d[k + c] = o[kan < 3 ? q : q + c] / 255 } }
  return { w, h, d }
}
const TEKS = {};
function tekstura(n) {
  if (!n) return null; if (TEKS[n] !== undefined) return TEKS[n];
  const p = SPIS[n] || (fs.existsSync(n) ? n : pth.join(KOR, 'assets', 'processed', 'Crycket11', n + '.png'));
  try { TEKS[n] = png(p) } catch (e) { TEKS[n] = null; console.log('BRAK OBRAZKA', n, p) }
  return TEKS[n]
}
(function () { // jednostkowy klocek
  const w = [], t = []; const q = (a, b, c, d) => { t.push(a, b, c, 0, 0, 0, a, c, d, 0, 0, 0) };
  for (const x of [-.5, .5]) for (const y of [-.5, .5]) for (const z of [-.5, .5]) w.push(x, y, z);
  q(0, 1, 3, 2); q(4, 6, 7, 5); q(0, 4, 5, 1); q(2, 3, 7, 6); q(0, 2, 6, 4); q(1, 5, 7, 3);
  M.blok = { roz: [1, 1, 1], w: Float64Array.from(w), t: Int32Array.from(t), k: Float64Array.from([1, 1, 1, 1]), dwie: true };
})();
// Neon: siatki mają wpisaną barwę przyciemnioną (L.E w Klocki.luau), a tu wracamy do tej, którą widać na ekranie gry
const EKRAN = [[0, 0], [17, 20], [38, 42], [68, 62], [165, 98], [205, 112], [226, 140], [242, 154], [255, 184]];
const SWIECI = (() => { const w = new Float64Array(1025); let x = 0; const wpis = x => { let i = 1; while (x > EKRAN[i][0]) i++; const a = EKRAN[i - 1], b = EKRAN[i]; return (a[1] + (b[1] - a[1]) * (x - a[0]) / (b[0] - a[0])) * .6 + x * .4 }; for (let i = 0; i <= 1024; i++) { while (x < 255 && wpis(x) < i / 1024 * 255) x += .05; w[i] = x / 255 } return w })();
const swieci = v => SWIECI[Math.max(0, Math.min(1024, Math.round(v * 1024)))];
const SL = (() => { const v = [0.25, 0.68, 0.68], m = Math.hypot(...v); return v.map(x => x / m) })();
const N = W * H, zb = new Float32Array(N), alb = new Float32Array(N * 3), nor = new Float32Array(N * 3), typ = new Uint8Array(N), img = new Float32Array(N * 3);
let vx = new Float64Array(30000), vy = new Float64Array(30000), vz = new Float64Array(30000), wx = new Float64Array(30000), wy = new Float64Array(30000), wz = new Float64Array(30000);
const POT = new Float32Array(4097); for (let i = 0; i <= 4096; i++) POT[i] = Math.pow(i / 1024, 1 / 2.2); // 0–4
const pot = v => POT[v > 4 ? 4096 : (v * 1024) | 0];

function rysuj(F, S) {
  zb.fill(Infinity); typ.fill(0); alb.fill(0);
  const [kx, ky, kz, ...R] = F.kam, foc = H / 2 / Math.tan(F.fov * Math.PI / 360), NEAR = 0.3;
  const AMB = S.amb.map((a, i) => .65 * a / [158 / 255, 146 / 255, 168 / 255][i]), DIF = .29 * S.jas / 1.35;
  // jeden trójkąt: p = [x, y, z, r, g, b, u, v] w układzie kamery; tryb 0 zapis do buforów, 1 mieszanie z gotowym obrazem
  let NX = 0, NY = 0, NZ = 0, EM = 0, TEX = null, ALFA = 1, MIESZA = false;
  function tr2(a, b, c) {
    const ia = 1 / a[2], ib = 1 / b[2], ic = 1 / c[2];
    const ax = W / 2 + a[0] * ia * foc, ay = H / 2 - a[1] * ia * foc, bx = W / 2 + b[0] * ib * foc, by = H / 2 - b[1] * ib * foc, cx = W / 2 + c[0] * ic * foc, cy = H / 2 - c[1] * ic * foc;
    const ar = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax); if (Math.abs(ar) < 1e-9) return;
    const x0 = Math.max(0, Math.ceil(Math.min(ax, bx, cx) - .5)), x1 = Math.min(W - 1, Math.floor(Math.max(ax, bx, cx) - .5)), y0 = Math.max(0, Math.ceil(Math.min(ay, by, cy) - .5)), y1 = Math.min(H - 1, Math.floor(Math.max(ay, by, cy) - .5));
    const ia2 = 1 / ar, du = -(cy - by) * ia2, dv = -(ay - cy) * ia2; // zmiana wag przy kroku w prawo
    const stala = a[3] === b[3] && a[3] === c[3] && a[4] === b[4] && a[4] === c[4] && a[5] === b[5] && a[5] === c[5];
    for (let y = y0; y <= y1; y++) {
      const Y = y + .5, X0 = x0 + .5; let u = ((bx - X0) * (cy - Y) - (by - Y) * (cx - X0)) * ia2, v = ((cx - X0) * (ay - Y) - (cy - Y) * (ax - X0)) * ia2, i = y * W + x0;
      for (let x = x0; x <= x1; x++, i++, u += du, v += dv) {
        const w = 1 - u - v; if (u < -1e-7 || v < -1e-7 || w < -1e-7) continue;
        const z = 1 / (u * ia + v * ib + w * ic); if (z >= zb[i]) continue;
        let r = a[3], g = a[4], q = a[5];
        if (!stala || TEX) {
          const m0 = u * ia * z, m1 = v * ib * z, m2 = w * ic * z;
          r = a[3] * m0 + b[3] * m1 + c[3] * m2; g = a[4] * m0 + b[4] * m1 + c[4] * m2; q = a[5] * m0 + b[5] * m1 + c[5] * m2;
          if (TEX) { let s = Math.floor((a[6] * m0 + b[6] * m1 + c[6] * m2) * TEX.w), t = Math.floor((a[7] * m0 + b[7] * m1 + c[7] * m2) * TEX.h); s = ((s % TEX.w) + TEX.w) % TEX.w; t = ((t % TEX.h) + TEX.h) % TEX.h; const k = (t * TEX.w + s) * 3; r *= TEX.d[k]; g *= TEX.d[k + 1]; q *= TEX.d[k + 2] }
        }
        const j = i * 3;
        if (MIESZA) { img[j] += (r - img[j]) * ALFA; img[j + 1] += (g - img[j + 1]) * ALFA; img[j + 2] += (q - img[j + 2]) * ALFA; if (ALFA > .97) zb[i] = z; continue }
        zb[i] = z; alb[j] = r; alb[j + 1] = g; alb[j + 2] = q; nor[j] = NX; nor[j + 1] = NY; nor[j + 2] = NZ; typ[i] = EM;
      }
    }
  }
  function troj(a, b, c) {
    if (a[2] >= NEAR && b[2] >= NEAR && c[2] >= NEAR) return tr2(a, b, c);
    const P = [a, b, c], w = [];
    for (let i = 0; i < 3; i++) { const p = P[i], q = P[(i + 1) % 3], A = p[2] >= NEAR, B = q[2] >= NEAR; if (A) w.push(p); if (A !== B) { const s = (NEAR - p[2]) / (q[2] - p[2]); w.push(p.map((v, j) => v + (q[j] - v) * s)) } }
    for (let i = 1; i < w.length - 1; i++) tr2(w[0], w[i], w[i + 1]);
  }
  function czesc(p) {
    const m = M[p.id]; if (!m) return; TEX = m.u ? tekstura(p.tex) : null;
    const n = m.w.length / 3, sx = p.s[0] / m.roz[0], sy = p.s[1] / m.roz[1], sz = p.s[2] / m.roz[2], c = p.c;
    if (n > vx.length) { const k = n * 2; vx = new Float64Array(k); vy = new Float64Array(k); vz = new Float64Array(k); wx = new Float64Array(k); wy = new Float64Array(k); wz = new Float64Array(k) }
    let za = 0, L = 0, Pr = 0, G = 0, D = 0; const tx = W / 2 / foc, ty = H / 2 / foc;
    for (let i = 0; i < n; i++) {
      const x = m.w[i * 3] * sx, y = m.w[i * 3 + 1] * sy, z = m.w[i * 3 + 2] * sz;
      const X = wx[i] = c[0] + c[3] * x + c[4] * y + c[5] * z, Y = wy[i] = c[1] + c[6] * x + c[7] * y + c[8] * z, Z = wz[i] = c[2] + c[9] * x + c[10] * y + c[11] * z;
      const a = X - kx, b = Y - ky, d = Z - kz, q = vz[i] = -(R[2] * a + R[5] * b + R[8] * d), e = vx[i] = R[0] * a + R[3] * b + R[6] * d, f = vy[i] = R[1] * a + R[4] * b + R[7] * d;
      if (q < NEAR) za++; if (e < -q * tx) L++; if (e > q * tx) Pr++; if (f > q * ty) G++; if (f < -q * ty) D++;
    }
    if (za === n || L === n || Pr === n || G === n || D === n) return; // cała poza kadrem
    const bar = TEX ? [1, 1, 1] : p.k, neon = p.neon, dalekie = m.roz[0] >= 400;
    ALFA = 1 - p.k[3]; EM = neon || dalekie ? 2 : 1;
    const A = new Array(8), B = new Array(8), C = new Array(8), PP = [A, B, C];
    for (let i = 0; i < m.t.length; i += 6) {
      const a = m.t[i], b = m.t[i + 1], d = m.t[i + 2];
      if (vz[a] < NEAR && vz[b] < NEAR && vz[d] < NEAR) continue;
      let nx = (wy[b] - wy[a]) * (wz[d] - wz[a]) - (wz[b] - wz[a]) * (wy[d] - wy[a]), ny = (wz[b] - wz[a]) * (wx[d] - wx[a]) - (wx[b] - wx[a]) * (wz[d] - wz[a]), nz = (wx[b] - wx[a]) * (wy[d] - wy[a]) - (wy[b] - wy[a]) * (wx[d] - wx[a]);
      if ((kx - wx[a]) * nx + (ky - wy[a]) * ny + (kz - wz[a]) * nz <= 0) { if (!p.dw && !m.dwie) continue; nx = -nx; ny = -ny; nz = -nz }
      const l = Math.hypot(nx, ny, nz); if (l < 1e-12) continue; NX = nx / l; NY = ny / l; NZ = nz / l;
      for (let q = 0; q < 3; q++) {
        const v = PP[q], i0 = q === 0 ? a : q === 1 ? b : d, o = m.t[i + 3 + q] * 4;
        v[0] = vx[i0]; v[1] = vy[i0]; v[2] = vz[i0]; v[3] = m.k[o] * bar[0]; v[4] = m.k[o + 1] * bar[1]; v[5] = m.k[o + 2] * bar[2];
        if (neon && !dalekie) { v[3] = swieci(v[3]); v[4] = swieci(v[4]); v[5] = swieci(v[5]) }
        else if (MIESZA) { const e = Math.max(0, NX * SL[0] + NY * SL[1] + NZ * SL[2]) * DIF; for (let c = 0; c < 3; c++) v[3 + c] *= AMB[c] + e }
        if (TEX) { v[6] = m.u[i + q * 2]; v[7] = m.u[i + q * 2 + 1] }
      }
      troj(A, B, C);
    }
  }
  for (const p of F.p) if (p.k[3] < .015) czesc(p);
  // światło: dla każdego piksela jego miejsce w świecie, otoczenie, słońce i lampy
  const LA = S.lampy.map(l => ({ x: l[0], y: l[1], z: l[2], r: l[3], s: l[4] * .42, c: [l[5], l[6], l[7]].map(v => Math.pow(v, 2.2)) })).filter(l => l.s > .01);
  const am = AMB.map(v => v);
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    const i = y * W + x, j = i * 3; if (!typ[i]) { img[j] = .05; img[j + 1] = .04; img[j + 2] = .10; continue }
    if (typ[i] === 2) { img[j] = alb[j]; img[j + 1] = alb[j + 1]; img[j + 2] = alb[j + 2]; continue }
    const nx = nor[j], ny = nor[j + 1], nz = nor[j + 2], e = Math.max(0, nx * SL[0] + ny * SL[1] + nz * SL[2]) * DIF;
    let r = am[0] + e, g = am[1] + e, b = am[2] + e; r = Math.pow(r, 2.2); g = Math.pow(g, 2.2); b = Math.pow(b, 2.2);
    if (LA.length) {
      const z = zb[i], a = (x + .5 - W / 2) / foc * z, c = (H / 2 - y - .5) / foc * z, X = kx + R[0] * a + R[1] * c - R[2] * z, Y = ky + R[3] * a + R[4] * c - R[5] * z, Z = kz + R[6] * a + R[7] * c - R[8] * z;
      for (const l of LA) {
        const dx = l.x - X, dy = l.y - Y, dz = l.z - Z, d2 = dx * dx + dy * dy + dz * dz; if (d2 >= l.r * l.r) continue;
        const d = Math.sqrt(d2), nl = (nx * dx + ny * dy + nz * dz) / (d + 1e-6); if (nl <= 0) continue;
        const o = 1 - d / l.r, s = l.s * nl * o * o; r += l.c[0] * s; g += l.c[1] * s; b += l.c[2] * s;
      }
    }
    img[j] = alb[j] * pot(r); img[j + 1] = alb[j + 1] * pot(g); img[j + 2] = alb[j + 2] * pot(b);
  }
  MIESZA = true;
  const od = q => Math.hypot(q[0] - kx, q[1] - ky, q[2] - kz);
  F.p.filter(p => p.k[3] >= .015).map(p => [od(p.c), p]).sort((a, b) => b[0] - a[0]).forEach(x => czesc(x[1]));
  // pomniejszenie, nasycenie i poprawka barw (ColorCorrectionEffect)
  const [cj, ck, cn, cr, cg, cb] = S.cc, buf = Buffer.alloc(W0 * H0 * 3), dz = 1 / (SS * SS);
  for (let y = 0; y < H0; y++) for (let x = 0; x < W0; x++) {
    let r = 0, g = 0, b = 0;
    for (let q = 0; q < SS; q++) for (let s = 0; s < SS; s++) { const j = ((y * SS + q) * W + x * SS + s) * 3; r += Math.min(1, img[j]); g += Math.min(1, img[j + 1]); b += Math.min(1, img[j + 2]) }
    r *= dz; g *= dz; b *= dz;
    let l = .3 * r + .59 * g + .11 * b; r = l + (r - l) * 1.25; g = l + (g - l) * 1.25; b = l + (b - l) * 1.25;
    r = Math.max(0, Math.min(1, r)) * cr; g = Math.max(0, Math.min(1, g)) * cg; b = Math.max(0, Math.min(1, b)) * cb; l = .3 * r + .59 * g + .11 * b;
    const k = (y * W0 + x) * 3; buf[k] = Math.max(0, Math.min(255, ((l + (r - l) * (1 + cn) - .5) * (1 + ck) + .5 + cj) * 255)); buf[k + 1] = Math.max(0, Math.min(255, ((l + (g - l) * (1 + cn) - .5) * (1 + ck) + .5 + cj) * 255)); buf[k + 2] = Math.max(0, Math.min(255, ((l + (b - l) * (1 + cn) - .5) * (1 + ck) + .5 + cj) * 255));
  }
  fs.writeFileSync(`${out}/k${String(Math.round(F.t)).padStart(4, '0')}.ppm`, Buffer.concat([Buffer.from(`P6\n${W0} ${H0}\n255\n`), buf]));
}
let F = null, S = { amb: [158 / 255, 146 / 255, 168 / 255], jas: 1.35, cc: [0, 0, 0, 1, 1, 1], lampy: [] }, ile = 0;
rl.createInterface({ input: fs.createReadStream(plik) }).on('line', l => {
  if (l.startsWith('KL|')) return;
  const s = l.split('|');
  if (s[0] === 'M' && s.length > 5) M[s[1]] = { roz: num(s[2]), w: Float64Array.from(num(s[3])), t: Int32Array.from(s[4] ? num(s[4]) : []), k: Float64Array.from(num(s[5])), u: s[6] ? Float64Array.from(num(s[6])) : null };
  else if (s[0] === 'S' && s.length > 4) S = { amb: num(s[1]), jas: +s[2], cc: num(s[3]), lampy: s[4].split(';').filter(x => x.trim()).map(x => num(x.trim())) };
  else if (s[0] === 'F' && s.length > 3) F = { t: +s[1], kam: num(s[2]), fov: +s[3], p: [] };
  else if (s[0] === 'P' && F) { if (ile % CZ_CO === CZ_OD) F.p.push({ id: s[1], s: num(s[2]), c: num(s[3]), k: num(s[4]), neon: s[5] === '1', dw: s[6] === '1', tex: s[7] }) }
  else if (s[0] === 'E' && F) { if (ile % CZ_CO === CZ_OD) rysuj(F, S); ile++; F = null }
});
