# -*- coding: utf-8 -*-
"""Pogoda odcinka 6: odbicia w kałużach, połysk błota, deszcz, śnieg, krople i błoto na obiektywie oraz SZAROŚĆ ŚWIATA, w której czerwone zostają tylko szalik i nitka.
Dodatkowe przebiegi do obraz_blender.py, tylko przy ODC=6 (odcinki 1–5 nie ładują tego pliku). Sterują nimi wiersze „E|…”, które drukuje biblioteka odc6/aktorzy_miejsca6.luau.txt:
  E|szarosc|f|x                                  A.szarosc6(x): 0 kolor, 1 szary świat; czerwone zostają całe grupy szalik…, nitka…, kokarda… i czerwień na szyjach kotów (po barwie)
  E|deszcz|f|siła wx wy wz t długość             A.deszcz6(f, …): t = czas deszczu w klatkach (przy zwolnieniu płynie wolniej)
  E|snieg|f|siła wx wy wz t wielkość             A.snieg6(f, …)
  E|woda|f|t fala odbicie                        A.woda6(f, …): mnożniki do pól „fala” i „woda” z zestawu świateł
  E|kolko|f|x y z siła                           krąg na wodzie od klatki f (robi go sam A.chlup6)
  E|obiektyw|f|do co ile ziarno siła x y         A.obiektyw6(f, …): co = 0 woda, 1 błoto
  E|sucho|f|x y z obrót pół-szer. dach tył przód  pudełko, w którym nie pada (karton)
  E|ksiezyc|f|x y z promień                      A.ksiezyc6(…): tarcza księżyca w stałym miejscu świata
Części tła „Kaluza…” to woda (odbija postacie, niebo i gwiazdy), „Bloto…” to mokre błoto (połysk)."""
import math
import numpy as np
from gpu.types import Buffer, GPUFrameBuffer, GPUTexture
import gpu
import obrobka as O
NOWE = ("szarosc", "deszcz", "snieg", "woda", "kolko", "obiektyw", "ksiezyc", "sucho")
CZERWONE = ("szalik", "nitka", "kokarda", "czerwon")  # początki nazw grup (postacie/…, pilka/…, fx/…), które w szarym świecie zostają czerwone
KOTY = ("kociak", "kotek", "siodemka", "mlody", "czarny", "rudy")  # u tych czerwień bywa częścią siatki (szalik na szyi): poznaje się ją po barwie własnej
RZECZY = ("budka", "bramka6", "rzecz6", "chlup6")  # rzeczy z kreską jak postacie, ale w barwach tła (karton, patyki)
F2, V4 = "FLOAT_2D", "VEC4"

SUCHO = """
bool suchy(vec3 w) { // W4: środek podłogi i obrót, W5: pół szerokości, dach, ile w tył, ile do przodu: tu nie pada (karton)
  vec3 q = w - W4.xyz; float c = cos(W4.w), s = sin(W4.w); vec2 p = vec2(q.x * c - q.z * s, q.x * s + q.z * c); return W5.x > 0. && abs(p.x) < W5.x && q.y < W5.y && p.y > -W5.z && p.y < W5.w;
}
"""

KOLA = """
vec3 krople(vec2 p, float t, float gest) { // kręgi od kropel deszczu: xy pochylenie wody, z jasna linia kręgu
  vec3 w = vec3(0.);
  for (int k = 0; k < 2; k++) {
    vec2 q = p * (k == 0 ? .95 : 1.55) + float(k) * 13.7; ivec2 i = ivec2(floor(q));
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
      ivec2 c = i + ivec2(x, y); float ok = 15. + 16. * h3(ivec3(c, 33 + k)), a = t / ok + h3(ivec3(c, 31 + k)) * 7.; int n = int(floor(a)) * 7; a = fract(a) * ok;
      if (h3(ivec3(c, n + 37)) > gest) continue;
      vec2 d = q - vec2(c) - vec2(h3(ivec3(c, n + 35)), h3(ivec3(c, n + 36))); float l = length(d), e = (l - .05 - a * .040) / (.05 + .0015 * a), s = exp(-e * e) * exp(-a / 7.); w += vec3(d / max(l, 1e-3) * s * -e, s);
    } }
  return w;
}
"""
FS_KALUZA = SUCHO + KOLA + """
vec2 fala(vec2 p, float t) { // pochylenie wody: wolne, nakładające się fale
  vec2 g = vec2(0.); float am = 1.; vec2 q = p * .85; const float e = .08;
  for (int k = 0; k < 3; k++) { vec2 o = q + (k == 1 ? vec2(-t * .013, t * .008) : vec2(t * .009, -t * .006)) + float(k) * 7.3; float a = szum2(o); g += am * vec2(szum2(o + vec2(e, 0.)) - a, szum2(o + vec2(0., e)) - a) / e; q *= 2.3; am *= .55; }
  return g;
}
float fald(vec2 p) { vec2 o = vec2(szum2(p * .9 + 3.1), szum2(p * .9 + 19.7)); return szum2(p * 1.15 + o * 2.6) + .26 * szum2(p * 2.9 + o * 3.4 + 7.); } // fałdy błota
bool traf(vec3 a, vec3 k, out vec2 uv) { // promień odbity idzie przez głębię kadru: najpierw postacie, potem tło
  float t = .10, dt = .13; uv = vec2(0.);
  for (int i = 0; i < 60; i++) {
    vec3 q = a + k * t; float z = -dot(q, KTY); if (z < .1) return false; vec2 s = vec2(dot(q, KPR) / (z * TANF * ASP), dot(q, KGO) / (z * TANF)); if (abs(s.x) > .999 || abs(s.y) > .999) return false;
    uv = s * .5 + .5; ivec2 px = ivec2(uv * RSS); float p = texelFetch(gC, px, 0).r, T = texelFetch(tloC, px, 0).r;
    bool tr = p > 0. && z > p && z < p + max(1.3, dt * 1.6);
    if (!tr && T > 0. && z > T + .02 && z < T + max(1.2, dt * 2.2) && KAM.y + promien(uv * RSS, RSS).y * T > .16) tr = true;
    if (tr) { float lo = t - dt, hi = t; for (int j = 0; j < 5; j++) { float m = .5 * (lo + hi); q = a + k * m; z = -dot(q, KTY); s = vec2(dot(q, KPR) / (z * TANF * ASP), dot(q, KGO) / (z * TANF)) * .5 + .5; px = ivec2(clamp(s, 0., .999) * RSS); p = texelFetch(gC, px, 0).r; T = texelFetch(tloC, px, 0).r; if (p > 0. && z > p || T > 0. && z > T + .02) { hi = m; uv = s; } else lo = m; } return true; }
    t += dt; dt *= 1.085;
  }
  return false;
}
void main() {
  ivec2 px = ivec2(gl_FragCoord.xy); vec2 C = texelFetch(tloC, px, 0).rg; oK = vec4(0.); oS = vec4(0.); oM = vec4(0.); if (C.x <= 0. || C.y < .5 || texelFetch(gC, px, 0).r > 0.) return;
  float ro = texelFetch(rodz, ivec2(0, int(C.y + .5) - 1), 0).r, wolne = 1. - texelFetch(kre, px, 0).a; vec3 r = promien(gl_FragCoord.xy, RSS), w = KAM + r * C.x, d = normalize(r), nt = normalize(texelFetch(tloB, px, 0).xyz); float bl = 1. / (1. + C.x * C.x / 900.);
  if (ro < 1.5) { // zwykła ziemia: w deszczu odbijają się od niej drobne krople
    if (W0.w > .02 && nt.y > .75 && C.x < 60. && !suchy(w)) { vec3 k = krople(w.xz * 1.6, W0.x, W0.w * .55); float a = k.z * .55 * W0.w * smoothstep(60., 15., C.x) * wolne; oK = vec4(W3.rgb * a, a); oM = vec4(0., 0., 0., 0.); } return; }
  float mg = MGLAMAX * (1. - exp(-max(C.x - 25., 0.) / MGLAD));
  if (ro < 2.5) { // woda
    vec2 g = fala(w.xz, W0.x) * W0.y * .075 * mix(.35, 1., bl); float linia = 0.;
    if (W0.w > .02) { vec3 k = krople(w.xz, W0.x, W0.w); g += k.xy * .30 * bl; linia += k.z * .55; }
    for (int i = 0; i < int(W2.x + .5); i++) { vec4 q = texelFetch(kolka, ivec2(i, 0), 0); vec2 v = w.xz - q.xy; float l = length(v), a = q.z, s = 0.; for (int j = 0; j < 3; j++) { float e = (l - (a - float(j) * 5.) * .17 - .1) / (.13 + .004 * a), x = exp(-e * e) * step(float(j) * 5., a) * exp(-(a - float(j) * 5.) / 13.) * (1. - .25 * float(j)); g += v / max(l, 1e-3) * x * -e * .35 * q.w; linia += x * .8 * q.w; } }
    vec3 n = normalize(vec3(-g.x, 1., -g.y)), k = reflect(d, n); k.y = max(k.y, .012); k = normalize(k); vec2 uv; float sw = 0.; vec3 c, s;
    if (traf(w - KAM + vec3(0., .012, 0.), k, uv)) { c = textureLod(odb, uv, 0.).rgb; s = textureLod(ods, uv, 0.).rgb * .5; } else { c = niebo(k, sw); s = c * sw * .6; }
    float ko = clamp(dot(-d, n), 0., 1.), F = clamp(mix(.34, 1., pow(1. - ko, 2.4)) * W0.z, 0., .97); // im płasko patrzysz, tym więcej lustra
    c *= W2.yzw;
    float br = 0.; for (int i = 0; i < 6; i++) { float a = float(i) * 1.0472; ivec2 q = clamp(px + ivec2(round(vec2(cos(a), sin(a)) * vec2(5., 3.2) * SKA)), ivec2(0), ivec2(RSS) - 1); float p = texelFetch(gC, q, 0).r; vec2 T = texelFetch(tloC, q, 0).rg; if (p > 0. && abs(p - C.x) < .9) br = 1.; else if (p <= 0. && T.y > .5 && texelFetch(rodz, ivec2(0, int(T.y + .5) - 1), 0).r > 2.5) br = max(br, .55); } // jasna linia tam, gdzie woda dotyka brzegu i nóg
    vec3 lin = mix(HORYZ, vec3(1.), .35); float il = 1. - (1. - min(linia, 1.) * .75) * (1. - br * .5 * bl);
    vec4 o = vec4(c * F + W1.rgb * (1. - F) * .5, F + (1. - F) * .5); o = vec4(mix(o.rgb, lin * mix(.55, 1., jasn(HORYZ)), il * W0.z), mix(o.a, 1., il * W0.z)); o = vec4(mix(o.rgb, MGLA * o.a, mg * .6), o.a);
    oK = o * wolne; oS = vec4(s * F, F) * wolne; return; }
  // błoto jak roztopiona czekolada: gładkie fałdy w trzech tonach i długie, miękkie błyski
  vec3 a = texelFetch(tloA, px, 0).rgb; vec2 p = w.xz * .80; const float e = .05; float h0 = fald(p); vec2 g = vec2(fald(p + vec2(e, 0.)) - h0, fald(p + vec2(0., e)) - h0) / e;
  vec3 n = normalize(nt + vec3(-g.x, 0., -g.y) * .20 * mix(.35, 1., bl)), k = reflect(d, n); float sh = smoothstep(.36, .64, cien(w, nt)), v = dot(n, SLO) - dot(nt, SLO), h = dot(n, normalize(SLO - d)), fr = pow(1. - clamp(dot(-d, n), 0., 1.), 3.);
  float t = .55 * smoothstep(-.085, -.070, v) + .45 * smoothstep(.030, .045, v); vec3 li = a * TKLUCZ * mix(.80, 1.16, t), ci = a * TCIEN * mix(.86, 1.14, t), c = mix(ci, li, sh * smoothstep(-.02, .10, dot(nt, SLO)));
  c = mix(c, niebo_gradient(max(asin(clamp(k.y, 0., 1.)) / 1.5708, .02)), .50 * fr * W1.a); c = mix(c, min(RIM * 1.04, vec3(1.)), (.40 * smoothstep(.945, .955, h) + .50 * smoothstep(.978, .985, h)) * sh * W1.a);
  float h2 = dot(n, normalize(normalize(vec3(d.x, .62, d.z)) - d)); c = mix(c, mix(HORYZ, RIM, .35), (.30 * smoothstep(.972, .980, h2) + .42 * smoothstep(.9915, .9945, h2)) * mix(.55, 1., sh) * W1.a * bl); // drugi błysk: jasne niebo naprzeciwko kamery
  if (W0.w > .02) c = mix(c, W3.rgb, krople(w.xz * 1.3, W0.x, W0.w * .8).z * .6 * W0.w);
  for (int i = 0; i < ILELAMP; i++) { vec4 P = u.p[42 + 2 * i], K = u.p[43 + 2 * i]; vec3 q = P.xyz - w; float dl = length(q), m = min(K.w, 1.6) * clamp(1. - dl / abs(P.w), 0., 1.); if (m <= 0.) continue; float j = m * (.45 + .55 * clamp(dot(n, q / dl), 0., 1.)); c = 1. - (1. - min(c, 1.)) * (1. - clamp((a * .8 + .10) * K.rgb * (.42 * smoothstep(.08, .34, j) + .36 * smoothstep(.34, .66, j) + .26 * j), 0., .95)); }
  c = mix(c, mix(MGLA, niebo_gradient(max(asin(clamp(d.y, -1., 1.)) / 1.5708, .015)), MGLANIE), mg); oK = vec4(c, 1.) * wolne; oS = vec4(0., 0., 0., oK.a);
}
"""
FS_PADA = SUCHO + """
void main() { // deszcz (smugi) i śnieg (płatki) w warstwach coraz dalszych od kamery; każda chowa się za tym, co stoi bliżej
  ivec2 px = ivec2(gl_FragCoord.xy); vec3 r = promien(gl_FragCoord.xy, RSS); float p = texelFetch(gC, px, 0).r, T = texelFetch(tloC, px, 0).r, z0 = min(p > 0. ? p : 1e9, T > 0. ? T : 1e9), al = 0., pel = TANF * 2. / RSS.y; vec3 c = vec3(0.);
  if (W0.x > .01) { vec3 f = normalize(W1.xyz), b = normalize(cross(f, KTY)); f = normalize(cross(KTY, b)); if (dot(f, W1.xyz) < 0.) f = -f; float V = length(W1.xyz);
    for (int k = 0; k < 8; k++) { float z = 1.9 * pow(1.62, float(k)); if (z > z0) break; vec3 w = KAM + r * z; if (suchy(w)) continue; float s = dot(w, b), v = dot(w, f), cw = .030 * z + .03, L = (1.5 + .34 * z), i = floor(s / cw), h = h3(ivec3(int(i), k, 61)); if (h > .34 + .5 * W0.x) continue;
      float q = (v - V * W0.y * (.85 + .3 * h)) / L + h * 171., j = floor(q), od = fract(q); if (h3(ivec3(int(i), int(j), 62 + k)) > .30 + .55 * W0.x) continue;
      float xs = (fract(s / cw) - .5 - .5 * (h3(ivec3(int(i), int(j), 82 + k)) - .5)) * cw, sz = max(z * pel * (k < 2 ? 2.0 : 1.5) * SKA * 1.0, .0055 + .0010 * z), dl = clamp((.62 + .30 * h) * W0.z * min(1., (1.0 + .16 * z) * 1.5 / L), .035, .85);
      float a = smoothstep(sz, sz * .35, abs(xs)) * smoothstep(0., dl * .7, od) * smoothstep(dl, dl * .93, od) * (k < 2 ? .30 : .52) * mix(.55, 1., W0.x); al = 1. - (1. - al) * (1. - a); }
    c = W3.rgb * al; }
  if (W2.x > .01) { vec3 f = W2.yzw; float t = W1.w;
    for (int k = 7; k >= 0; k--) { float z = 2.3 * pow(1.55, float(k)); if (z > z0 || suchy(KAM + r * z)) continue; vec3 w = KAM + r * z - f * t * (.8 + .06 * float(k)); vec2 q = vec2(dot(w, KPR), dot(w, KGO)) / (.17 * z + .16); q.x += .18 * sin(q.y * 1.7 + float(k)); ivec2 i = ivec2(floor(q));
      for (int y = 0; y <= 0; y++) { float h = h3(ivec3(i, 141 + k)); if (h > .28 + .5 * W2.x) continue; vec2 o = .28 + .44 * vec2(h3(ivec3(i, 151 + k)), h3(ivec3(i, 161 + k))), v = (fract(q) - o) * (.17 * z + .16); float R = (.020 + .012 * h3(ivec3(i, 171 + k))) * (1. + .10 * z) * W0.w, l = length(v) * (1. + .05 * sin(atan(v.y, v.x) * 6. + h * 40.)), a = smoothstep(R, R * (k == 0 ? .30 : .62), l) * (k == 0 ? .55 : .95);
        vec3 b = mix(vec3(.84, .90, 1.), vec3(1.), step(0., v.y - v.x * .5)) * mix(vec3(.62, .70, .98), vec3(1.), smoothstep(.45, .95, jasn(KLUCZ))); c = c * (1. - a) + b * a; al = 1. - (1. - al) * (1. - a); } } }
  oK = vec4(c, al); oS = vec4(0., 0., 0., al * .8); oM = vec4(0., 0., 0., 0.);
}
"""
FS_CZERWONE = """
bool czerwony(ivec2 p) { // cała grupa (szalik, nitka, kokarda) albo czerwień w siatce kota (na szyi): dużo czerwieni, prawie bez zieleni i błękitu; rude futro ma zielonego ponad połowę
  float C = texelFetch(gC, p, 0).g; if (C < .5) return false; float ro = texelFetch(rodz, ivec2(0, int(C + .5) - 1), 0).r; if (ro > .5) return ro < 1.5;
  if (ro > -.5) return false; vec3 a = texelFetch(gA, p, 0).rgb; return a.r > .50 && a.g < .27 * a.r && a.b < .40 * a.r;
}
void main() { // gdzie zostaje czerwień, razem ze swoją kreską
  ivec2 px = ivec2(gl_FragCoord.xy), mx = ivec2(RSS) - 1; float s = czerwony(px) ? 1. : 0.;
  if (s < .5 && texelFetch(kre, px, 0).a > .02) { int R = int(ceil(4. * SKA)); float naj = 1e9; for (int y = -R; y <= R; y++) for (int x = -R; x <= R; x++) { ivec2 q = clamp(px + ivec2(x, y), ivec2(0), mx); float d = float(x * x + y * y); if (d < naj && texelFetch(gC, q, 0).g > .5) { naj = d; s = czerwony(q) ? 1. : 0.; } } } // kreska należy do tego, kto jest najbliżej
  oK = vec4(s);
}
"""
FS_SZAROSC = """
void main() { // świat traci kolor, a szalik i nitka są takie jak zwykle
  ivec2 px = ivec2(gl_FragCoord.xy); vec4 K = texelFetch(zk, px, 0), S = texelFetch(zs, px, 0); float cz = texelFetch(czer, px, 0).r, x = W0.x, j = jasn(K.rgb); vec3 g = mix(vec3(j), vec3(smoothstep(.02, .96, j)), .45) * vec3(.95, .985, 1.065); // odrobina kontrastu, żeby szarość nie była mdła
  oK = vec4(mix(mix(K.rgb, g, x), K.rgb, cz), K.a); vec3 sg = vec3(jasn(S.rgb)) * .75; oS = vec4(mix(mix(S.rgb, sg, x), S.rgb, cz), S.a);
}
"""
FS_KOPIA = "void main() { ivec2 px = ivec2(gl_FragCoord.xy); oK = texelFetch(zk, px, 0); oS = texelFetch(zs, px, 0); }"
FS_OBIEKTYW = """
void main() { // krople i błoto na szkle obiektywu; a: x, y (0–1, y w górę), promień (część szerokości), krycie; b: co (0 woda, 1 błoto), ziarno, długość zacieku, spłaszczenie
  vec2 q = gl_FragCoord.xy / RSS; q.y /= ASP; oK = vec4(0.); oS = vec4(0.); oM = vec4(0.);
  for (int i = 0; i < int(W0.x + .5); i++) {
    vec4 a = texelFetch(kro, ivec2(i, 0), 0), b = texelFetch(kro, ivec2(i, 1), 0); if (a.w <= .01) continue; vec2 v = q - vec2(a.x, a.y / ASP); if (abs(v.x) > a.z * 1.8 || v.y < -a.z * 1.8 || v.y > a.z * 1.8 + b.z) continue;
    float kt = atan(v.y * b.w, v.x), zi = b.y, R = a.z * (b.x > .5 ? 1. + .09 * sin(2. * kt + zi) + .08 * sin(3. * kt + 2.3 * zi) + .05 * sin(7. * kt + 4.1 * zi) : 1. + .05 * sin(3. * kt + zi)), l = length(vec2(v.x, v.y * b.w)) / R, da = max(fwidth(l), .002), in_ = smoothstep(1. + da, 1. - da, l), sl = 0.; if (abs(da) > .5) da = .02;
    if (b.z > .002 && v.y > 0. && in_ < 1.) { float uu = clamp(v.y / (b.z + a.z), 0., 1.), ws = a.z * mix(.60, .10, smoothstep(0., .75, uu)); sl = smoothstep(ws, ws * .82, abs(v.x)) * smoothstep(1., .93, uu) * (b.x > .5 ? .62 : .35) * (1. - in_); } // zaciek: cienki, półprzezroczysty ślad nad kroplą
    if (sl * a.w > .003) { vec3 c = b.x > .5 ? W1.rgb * .62 : textureLod(odb, vec2(a.x, q.y * ASP), 0.).rgb * 1.10 + .03; sl *= a.w; oK = vec4(mix(oK.rgb, c, sl), max(oK.a, sl)); oM = vec4(max(oM.r, sl * .6), 0., 0., max(oM.a, sl * .6)); }
    in_ *= a.w; if (in_ <= .003) continue;
    vec3 c; vec2 n = v / R;
    if (b.x > .5) { float o = dot(normalize(vec3(n * 1.15, sqrt(max(0., 1.1 - dot(n, n))))), normalize(vec3(-.45, .60, .66))); c = mix(W1.rgb * .62, W1.rgb, smoothstep(.34, .38, o)); c = mix(c, min(W1.rgb * 1.55 + .05, vec3(1.)), smoothstep(.80, .83, o)); c = mix(c, vec3(1., .97, .90), smoothstep(.965, .975, o) * .85); c = mix(c, W1.rgb * .38, smoothstep(.88, .94, l) * .8); oK = vec4(mix(oK.rgb, c, in_), max(oK.a, in_)); oM = vec4(max(oM.r, in_), 0., 0., max(oM.a, in_)); }
    else { vec2 uu = vec2(a.x, a.y) - vec2(n.x * a.z, n.y * a.z * ASP) * 1.9; c = textureLod(odb, clamp(uu, .002, .998), 0.).rgb; float o = dot(n, normalize(vec2(-.5, .8))); c = mix(c * .80, c * 1.12 + .05, smoothstep(.5, -.7, o)); c = mix(c, c * .55, smoothstep(.80, .97, l) * smoothstep(-.3, .5, o) * .8); c = mix(c, vec3(1.), max(smoothstep(.20, .13, length((n - vec2(-.38, .46)) * vec2(1., 1.5))), .7 * smoothstep(.10, .05, length(n - vec2(.42, -.52))))); oK = vec4(mix(oK.rgb, c, in_), max(oK.a, in_)); oM = vec4(max(oM.r, in_ * .6), 0., 0., max(oM.a, in_ * .6)); }
  }
  oK.rgb *= oK.a > 0. ? 1. : 0.; oS = vec4(0., 0., 0., oK.a); oK.rgb *= oK.a;
}
"""


def liczby(s):
    return [float(x) for x in s.split()]


class Pogoda:
    def __init__(s, S, program):
        s.S, s.program = S, program; s.x, s.des, s.sni, s.wod, s.kol, s.obi, s.ksi, s.suc = {}, {}, {}, {}, [], [], {}, {}
        for q in S.d.get("ciemnosc", ()):
            f = int(q[1])
            if q[0] == "szarosc":
                s.x[f] = float(q[2])
            elif q[0] == "deszcz":
                s.des[f] = liczby(q[2])
            elif q[0] == "snieg":
                s.sni[f] = liczby(q[2])
            elif q[0] == "woda":
                s.wod[f] = liczby(q[2])
            elif q[0] == "sucho":
                s.suc[f] = liczby(q[2])
            elif q[0] == "ksiezyc":
                s.ksi[f] = liczby(q[2])
            elif q[0] == "kolko":
                s.kol.append((f, *liczby(q[2])))
            elif q[0] == "obiektyw":
                s.obi.append((f, *liczby(q[2])))
        r = np.zeros((S.ile, 4), np.float32); ak = {nr: (kl, a) for (kl, a), nr in S.akt.items()}
        for i, naz in S.naz.items():
            kl, a = ak[S.aktor[i]]; g = a.split("/")[-1]
            if kl == 0:
                r[i, 0] = 2 if naz.startswith("Kaluza") else 3 if naz.startswith("Bloto") else 0
            elif naz.startswith("Szalik") or g.startswith(CZERWONE):
                r[i, 0] = 1
            elif kl == 1 and g.startswith(KOTY):
                r[i, 0] = -1
            if kl in (1, 2) and g.startswith(RZECZY):
                S.stale[i, 2] += 1 << 22
                if g.startswith("rzecz6"):  # płaskie ściany, jak karton
                    S.miesz[i] = 0
                if g == "budka" and naz != "Srodek" and not int(S.stale[i, 2]) & 1 << 18:  # światło z okienka pada na ziemię, a nie na ścianę dookoła niego
                    S.stale[i, 2] += 1 << 18
        s.r = r; s.woda = bool((r[:, 0] >= 2).any()); s.rodz = GPUTexture((1, S.ile), format="RGBA32F", data=Buffer("FLOAT", r.size, r.ravel())); s.rodz.filter_mode(False); s.gotowe = False

    def karta(s, K):  # programy i płótna: raz na uruchomienie, dopiero gdy są potrzebne
        if "p6_kaluza" in K.p:
            return
        T = lambda f, k=1: GPUTexture((K.W // k, K.H // k), format=f)
        for n, f, k in (("p6_odb", "RGBA16F", 2), ("p6_ods", "RGBA16F", 2), ("p6_gk", "RGBA16F", 1), ("p6_gs", "RGBA16F", 1), ("p6_cz", "RGBA8", 1)):
            K.t[n] = T(f, k); K.t[n].filter_mode(True); K.t[n].extend_mode("EXTEND")
        F = lambda *k: GPUFrameBuffer(color_slots=[K.t[x] for x in k])
        K.f.update(p6_odb=F("p6_odb"), p6_ods=F("p6_ods"), p6_g=F("p6_gk", "p6_gs"), p6_cz=F("p6_cz"), p6_zl2=F("zk", "zs")); wy = [(V4, "oK"), (V4, "oS"), (V4, "oM")]; P = s.program; W = [(V4, "W0"), (V4, "W1"), (V4, "W2"), (V4, "W3"), (V4, "W4"), (V4, "W5")]
        K.p["p6_kaluza"] = P("p6_kaluza", O.VS_EKRAN, FS_KALUZA, [(F2, "tloA"), (F2, "tloB"), (F2, "tloC"), (F2, "gC"), (F2, "kre"), (F2, "rodz"), (F2, "odb"), (F2, "ods"), (F2, "kolka"), (F2, "cien0"), (F2, "cien1"), (F2, "cien2")], wy, W, pre=O.SWIAT + O.NIEBO + O.CIENIE)
        K.p["p6_pada"] = P("p6_pada", O.VS_EKRAN, FS_PADA, [(F2, "tloC"), (F2, "gC")], wy, W, pre=O.SWIAT)
        K.p["p6_czerwone"] = P("p6_czerwone", O.VS_EKRAN, FS_CZERWONE, [(F2, "gA"), (F2, "gC"), (F2, "kre"), (F2, "rodz")], [(V4, "oK")])
        K.p["p6_szarosc"] = P("p6_szarosc", O.VS_EKRAN, FS_SZAROSC, [(F2, "zk"), (F2, "zs"), (F2, "czer")], wy[:2], W[:1])
        K.p["p6_kopia"] = P("p6_kopia", O.VS_EKRAN, FS_KOPIA, [(F2, "zk"), (F2, "zs")], wy[:2])
        K.p["p6_obiektyw"] = P("p6_obiektyw", O.VS_EKRAN, FS_OBIEKTYW, [(F2, "kro"), (F2, "odb")], wy, W[:2])

    def stan(s, d, f, dom=None):
        return s.S.ostatni(d, f, dom)

    def szarosc(s, f):
        return min(1., max(0., s.stan(s.x, f, 0.)))

    def czas(s, f):  # czas wody i deszczu: podany przez scenę albo zwykły
        for d, k in ((s.wod, 0), (s.des, 4)):
            q = s.stan(d, f)
            if q and q[k] >= 0:
                od = max(x for x in d if x <= f); return q[k] + (f - od if len(d) == 1 else 0)
        return float(f)

    def zestaw(s, z, f):  # w szarym świecie szarzeją też barwy dokładane na końcu (blask słońca, góra i dół kadru)
        s.z = z; x = s.szarosc(f)
        if x > 0:
            for k in ("tarcza_b", "gora", "dol", "rim"):
                v = z[k]; j = .30 * v[0] + .59 * v[1] + .11 * v[2]; z[k] = tuple(a + (j - a) * x for a in v[:3]) + tuple(v[3:])

    def sucho(s, f):  # pudełko, w którym nie pada
        q = s.stan(s.suc, f, (0.,) * 8); return dict(W4=tuple(q[:4]), W5=tuple(q[4:]))

    def niebo(s, U, f):  # tarcza księżyca w stałym miejscu świata (A.ksiezyc6)
        q = s.stan(s.ksi, f)
        if q:
            v = np.array(q[:3]); U[34, 1] = q[3]; U[35, :3] = v / max(np.linalg.norm(v), 1e-6)

    def deszcz(s, f):
        q = s.stan(s.des, f); return q if q and q[0] > .01 else None

    def podziel(s, prz, f):  # czerwone, przezroczyste części rysują się dopiero po odebraniu światu koloru
        if s.szarosc(f) <= 0:
            return prz, []
        return [q for q in prz if s.r[q[1], 0] != 1], [q for q in prz if s.r[q[1], 0] == 1]

    def kaluze(s, K, f):
        z, q = s.z, s.deszcz(f)
        if not (s.woda and z["woda"][3] > 0 or q):
            return
        s.karta(K); st = gpu.state; K.rys("mniej", "p6_odb", dict(we="zk")); K.rys("mniej", "p6_ods", dict(we="zs")); w = s.stan(s.wod, f, (0, 1, 1)); t = s.czas(f) + s.S.z["od"]
        kol = [(x, z_, f - a, si) for a, x, y, z_, si in s.kol if 0 <= f - a < 60][-14:]; k = np.zeros((1, 16, 4), np.float32)
        for i, a in enumerate(kol):
            k[0, i] = a
        T = GPUTexture((16, 1), format="RGBA32F", data=Buffer("FLOAT", 64, k.ravel())); T.filter_mode(False); de = q[0] if q else 0.
        st.blend_set("ALPHA_PREMULT")
        K.rys("p6_kaluza", "zl", dict(tloA="tA", tloB="tB", tloC="tC", gC="pC", kre="kre", rodz=s.rodz, odb="p6_odb", ods="p6_ods", kolka=T, cien0="c0", cien1="c1", cien2="c2"),
              W0=(float(t % 100000), z["fala"] * w[1] + .5 * de, min(1.4, z["woda"][3] * w[2]), min(1., de)), W1=(*z["woda"][:3], z["blyszczy"]), W2=(float(len(kol)), *map(float, z["lustro"])), W3=(*z["deszcz"], 0.), **s.sucho(f))
        st.blend_set("NONE")

    def pada(s, K, f):
        q, n = s.deszcz(f), s.stan(s.sni, f); n = n if n and n[0] > .01 else None
        if not (q or n):
            return
        s.karta(K); q = q or [0, 0, -1, 0, 0, 1]; n = n or [0, 0, -1, 0, 0, 1]; o = float(s.S.z["od"] % 1000); tq = q[4] if q[4] >= 0 else f + o; tn = n[4] if n[4] >= 0 else f + o; dl = q[5]
        if q[4] >= 0 and len(s.des) > 1:  # smuga jest tak długa, jak daleko kropla spada w jednej klatce: przy zwolnieniu zostają krople
            p = s.stan(s.des, f - 1, q); dl *= min(1., max(.10, abs(q[4] - p[4]) if p[4] >= 0 and f - 1 in s.des else 1.))
        gpu.state.blend_set("ALPHA_PREMULT"); K.rys("p6_pada", "zl", dict(tloC="tC", gC="pC"), W0=(min(1., q[0]), float(tq), float(dl), float(n[5])), W1=(*q[1:4], float(tn)), W2=(min(1., n[0]), *n[1:4]), W3=(*s.z["deszcz"], 0.), **s.sucho(f)); gpu.state.blend_set("NONE")

    def szary(s, K, f):
        x = s.szarosc(f)
        if x <= 0:
            return
        s.karta(K); K.rys("p6_czerwone", "p6_cz", dict(gA="pA2", gC="pC", kre="kre", rodz=s.rodz)); K.rys("p6_szarosc", "p6_g", dict(zk="zk", zs="zs", czer="p6_cz"), W0=(x, 0., 0., 0.)); K.rys("p6_kopia", "p6_zl2", dict(zk="p6_gk", zs="p6_gs"))

    def na_szkle(s, f):  # krople na obiektywie w tej klatce
        w = []
        for f0, do, co, ile, zi, si, sx, sy in s.obi:
            if not f0 <= f < do:
                continue
            wiek, G = f - f0, np.random.default_rng(int(zi) * 7919 + int(f0)); n = int(ile); kat, od, r, los, opz = G.uniform(0, 2 * math.pi, n), G.uniform(0, 1, n) ** .62, G.uniform(0, 1, n), G.uniform(0, 1, n), G.uniform(0, 1, n)
            for i in range(n):
                R = (.012 + .085 * r[i] ** 2.6 if co else .010 + .034 * r[i] ** 2.2) * si; op = (0 if od[i] < .55 else opz[i] * 2.2) if co else opz[i] * 26; a = wiek - op
                if a < 0:
                    continue
                x, y = sx + math.cos(kat[i]) * od[i] * .62, sy + math.sin(kat[i]) * od[i] * .62; wyr = min(1., .45 + .55 * a / 2)
                v = max(0., a - (5 + 16 * los[i])) if co else max(0., a - (10 + 30 * los[i])); sp = (.00022 if co else .00012) * v ** 1.7 * (.5 + R * 14); zan = min(1., max(0., (do - f) / (8 if co else 5))); male = 1 if R > .02 else max(0, 1 - max(0, a - 14 - 10 * los[i]) / 8)
                w.append(((x, y - sp, R * wyr * (1 + .0 * a), min(1., zan * 1.4) * min(1, male)), (co, zi + i * 1.7, min(sp * .8, .16) if co else min(sp * .5, .12), 1 / (1 + min(.35, sp * 3)))))
        return w[-63:]

    def obiektyw(s, K, f):
        w = s.na_szkle(f)
        if not w:
            return
        s.karta(K); k = np.zeros((2, 64, 4), np.float32)
        for i, (a, b) in enumerate(w):
            k[0, i], k[1, i] = a, b
        T = GPUTexture((64, 2), format="RGBA32F", data=Buffer("FLOAT", k.size, k.ravel())); T.filter_mode(False); K.rys("mniej", "p6_odb", dict(we="zk")); gpu.state.blend_set("ALPHA_PREMULT")
        b = np.array(s.z["bloto"] if "bloto" in s.z else (.42, .25, .14)); x = s.szarosc(f); b = b + (b @ [.3, .59, .11] - b) * x; K.rys("p6_obiektyw", "zl", dict(kro=T, odb="p6_odb"), W0=(float(len(w)), 0., 0., 0.), W1=(*map(float, b), 0.)); gpu.state.blend_set("NONE")
