# -*- coding: utf-8 -*-
"""Ciemność odcinka 5: KRESKA RYSOWANA DŹWIĘKIEM i EKRAN Z MGŁY. Dodatkowe przebiegi do obraz_blender.py; ładują się tylko wtedy, gdy scena sama o nie prosi
(wiersze „E|…” z A.sonar5, A.krag5, A.kontur5 i A.mgla5: odc5/aktorzy_swiatlo5.luau.txt), więc sceny bez nich rysują się dokładnie tak jak dawniej.

KRESKA Z DŹWIĘKU. Od miejsca dźwięku po murawie biegnie krąg. Każdy piksel brzegu, z którego film robi zwykłą kreskę (FS_BRZEG → brz2), zna swoje miejsce w świecie, więc wiadomo, kiedy krąg do niego
doszedł: wtedy brzeg błyska i gaśnie w tempie dźwięku. Tak samo brzegi linii boiska i nitki siatki. Klatki, siły i czas gaśnięcia są w odc5/sonar.json (czytany przy każdym rysowaniu; robi go dzwiek.py).
    sila    1 = „pof”, 0,05 = ledwie słychać (30 dB ciszej): jasność i zasięg kręgu
    gasnie  po ilu klatkach dźwięk słabnie o 18 dB; kontur świeci wtedy jeszcze w 40%, a po ok. trzech takich czasach znika
    mija    krąg z ostatniego „pof” ma dojść do tej postaci dokładnie w tej klatce: krąg sam zwalnia albo przyspiesza, a kontur tej postaci gaśnie w jej własnym czasie
EKRAN Z MGŁY. Płaszczyzna w poprzek boiska (stałe z). Zza kulis: ciepłe światło z szumem i miękkie cienie; od boiska: fioletowa mgła z kadru 0 i ostry cień. Cienie to części z A.cien5 (grupy fx/BC_Cien_…)."""
import json, math, os
import numpy as np
from gpu.types import Buffer, GPUFrameBuffer, GPUTexture
import gpu
import obrobka as O
TU = os.path.dirname(os.path.abspath(__file__))
KTO = dict(maly="pisklak", smok="kos_smok", tygrys="kos_tygrys", jednorozec="kos_jednorozec", leniwiec="kos_leniwiec", meduza="kos_meduza", robopies="kos_robopies", ufoludek="kos_ufoludek", kosmita="kos_ufoludek", tablica="wyswietlacz", lis="dziewiatka", dama="pajeczyca")  # imiona z sonar.json → grupy w scenie
BEZ_KREGU = ("lampa", "klapka", "mija")  # te dźwięki nie robią kręgu same z siebie: lampy gasi A.lampy5, klapka zapala samą tablicę
Z_PILKI = ("pof", "tok", "stawia", "puf", "siatka")  # krąg wychodzi od piłki, jeśli jakaś leży obok
V, R0, KOL = 1.8, .7, 8  # studa na klatkę, promień kręgu w chwili dźwięku, pierwsza kolumna tabeli dojścia
KOSMICZNI, OD_DZWIEKU, RZECZY = 1 << 20, 1 << 19, 1 << 21  # dodatkowe znaki części: chłodny odcień kreski; tło, które zapala się od dźwięku (linie boiska, siatki); bramka, tablica, piłka: szara kreska
MARTWE = ("bramka", "wyswietlacz", "budka", "brama", "waga", "lada", "kos_pudelko", "kos_megafon", "kos_pokrywa", "kos_latarka", "kos_pudla")
BARWY = dict(NASI=((1, .955, .85), (1, .60, .17)), OBCY=((.88, .95, 1), (.27, .52, 1)), TLO=((1, 1, 1), (.62, .70, .92)))  # kreska stygnie: w chwili dźwięku prawie biała, potem ciepła u naszych, chłodna u kosmicznych, szara na boisku

# ------------------------------------------------------------------ kreska z dźwięku
FALE = """
vec4 pole(int k, int n) { return texelFetch(fale, ivec2(n, k), 0); }
float dojscie(int k, float x) { x = clamp(x, 0., 1.) * 63.; float i = min(floor(x), 62.); return mix(pole(k, 8 + int(i)).x, pole(k, 9 + int(i)).x, x - i); } // po ilu klatkach krąg jest tak daleko (x: część zasięgu)
"""
FS_FALA = """
void main() { // jasność i barwa dźwięku w każdym pikselu brzegu; alfa: grubość kreski w px przy 1080
  ivec2 px = ivec2(gl_FragCoord.xy), mx = ivec2(RSS) - 1; oF = vec4(0.);
  vec4 E = texelFetch(brzeg, px, 0); vec2 C = texelFetch(gC, px, 0).rg, T = texelFetch(tloC, px, 0).rg; float gr = 0., z = 0., ak = -1.; int kto = 0;
  if (C.x > 0.) { if (E.x <= .15 || E.w < .75 || (T.x > 0. && T.x < C.x - .02)) return; vec4 d5 = texelFetch(dane, ivec2(5, int(C.y + .5) - 1), 0); gr = E.x * (.70 + .52 * E.y); z = C.x; ak = d5.x; int fl = int(d5.z + .5); kto = (fl & 2097152) != 0 ? 0 : (fl & 1048576) != 0 ? 2 : 1; }
  else if (T.x > 0. && T.y > .5 && (int(texelFetch(dane, ivec2(5, int(T.y + .5) - 1), 0).z + .5) & 524288) != 0) { // tło: brzeg linii boiska albo nitki siatki
    bool br = false; for (int k = 0; k < 4; k++) { ivec2 q = px + ivec2(k == 0 ? 1 : k == 1 ? -1 : 0, k == 2 ? 1 : k == 3 ? -1 : 0); if (any(lessThan(q, ivec2(0))) || any(greaterThan(q, mx))) continue; if (abs(texelFetch(tloC, q, 0).g - T.y) > .5 && texelFetch(gC, q, 0).r <= 0.) br = true; }
    if (!br) return; z = T.x; gr = mix(1.5, 3.4, smoothstep(70., 12., z)); }
  if (gr <= 0.) return;
  vec3 w = KAM + promien(gl_FragCoord.xy, RSS) * z, c = vec3(0.); float j = 0., sw = 0., st = 0.; int pom = 0;
  for (int k = 0; k < ile; k++) { vec4 b = pole(k, 1); if (b.x > .5 && b.x < 1.5 && abs(b.y - ak) < .5) pom |= 1 << int(pole(k, 3).z + .5); } // ta postać ma swoją chwilę („mija”), więc zwykły krąg jej nie zapala
  for (int k = 0; k < ile; k++) {
    vec4 a = pole(k, 0), b = pole(k, 1), ba = pole(k, 2), e = pole(k, 3); vec3 q = w - a.xyz; q.y *= .5; float D = length(q), t = 0., m = b.z;
    if (b.x > .5) { if (abs(b.y - ak) > .5) continue; if (b.x < 1.5) t = a.w - (D - e.x) * e.y; }
    else { if ((pom >> k & 1) != 0 || D > ba.w) continue; t = a.w - dojscie(k, D / ba.w); m *= (1. - .62 * smoothstep(.15, 1., D / ba.w)) * smoothstep(1., .86, D / ba.w); }
    if (t < 0.) continue; float m0 = m;
    if (b.x < 1.5) { float g = t / b.w; m *= exp(-.9325 * g) * smoothstep(3.3, 2.0, g); }
    if (m > j) { j = m; sw = b.x < 1.5 ? exp(-t / 1.3) : 0.; st = smoothstep(.06, .86, b.x < 1.5 ? m / m0 : m); c = ba.r < 0. ? (kto == 2 ? mix(OBCY2, OBCY, st) : kto == 1 ? mix(NASI2, NASI, st) : mix(TLO2, TLO1, st)) : ba.rgb; }
  }
  if (j <= .004) return;
  oF = vec4(mix(c, vec3(1.), .85 * sw) * min(j, 1.), gr * (1. + .38 * sw * min(j, 1.)));
}
"""
FS_KRAG = """
void main() { // ten sam okrągły pędzel co FS_KRESKA, tylko kreska jest światłem; do tego krąg na murawie
  ivec2 px = ivec2(gl_FragCoord.xy), mx = ivec2(RSS) - 1; int R = int(ceil(KRPX2 * SKA * .5 * 1.62 + 1.)); vec3 c = vec3(0.); float s = 0.;
  for (int y = -R; y <= R; y++) for (int x = -R; x <= R; x++) {
    ivec2 q = px + ivec2(x, y); if (any(lessThan(q, ivec2(0))) || any(greaterThan(q, mx))) continue;
    vec4 F = texelFetch(fala, q, 0); if (F.a <= 0.) continue; float k = clamp(F.a * SKA * .5 + .5 - length(vec2(x, y)), 0., 1.); if (k <= 0.) continue; c = max(c, F.rgb * k); }
  s = max(c.r, max(c.g, c.b)); vec3 kr = vec3(0.);
  vec3 r0 = promien(gl_FragCoord.xy, RSS), r1 = promien(gl_FragCoord.xy + vec2(1., 0.), RSS), r2 = promien(gl_FragCoord.xy + vec2(0., 1.), RSS); float C = texelFetch(gC, px, 0).r, T = texelFetch(tloC, px, 0).r, h = .04 - KAM.y, t0 = h / min(r0.y, -1e-5);
  if (r0.y < -1e-4 && (C <= 0. || t0 < C + .03) && (T <= 0. || t0 < T * 1.012 + .55)) {
    vec2 g0 = KAM.xz + r0.xz * t0, g1 = KAM.xz + r1.xz * h / min(r1.y, -1e-5), g2 = KAM.xz + r2.xz * h / min(r2.y, -1e-5);
    for (int k = 0; k < ile; k++) {
      vec4 a = pole(k, 0), b = pole(k, 1), ba = pole(k, 2), e = pole(k, 3), g = pole(k, 4); if (b.x > .5 || g.y <= .003) continue;
      vec2 v = g0 - a.xz; float d = length(v), px1 = max(length(vec2(length(g1 - a.xz), length(g2 - a.xz)) - d), 1e-6), kat = atan(v.y, v.x), st = e.w / ba.w; // px1: ile studów ma piksel w poprzek kręgu
      float n = szum2(vec2(kat * max(e.w, 2.) * .55 + 40., a.x * 3.)), n2 = szum2(vec2(kat * max(e.w, 2.) * 1.7 + 90., a.x * 5. + 3.)), dal = mix(.42, 1., smoothstep(60., 10., t0));
      float hw = SKA * .5 * g.x * dal * (.62 + .76 * n), prz = smoothstep(st * 1.25 - .42, st * 1.25 - .12, n2); // im dalej biegnie, tym bardziej się rwie
      float l = clamp(hw + .5 - abs(d - e.w) / px1, 0., 1.) * mix(1., prz, smoothstep(.25, .8, st));
      float r3 = e.w - 1.9, l2 = r3 > .6 ? clamp(hw * .55 + .5 - abs(d - r3) / px1, 0., 1.) * .34 * prz : 0.; // drugi, cichszy krąg tuż za pierwszym
      float sm = d < e.w ? g.z * exp(-(e.w - d) / 2.6) : 0.; // ledwie widoczna poświata na śniegu za czołem kręgu
      kr = max(kr, (ba.r < 0. ? vec3(1.) : ba.rgb) * g.y * max(max(l, l2), sm)); } }
  c = max(c, kr); float al = max(c.r, max(c.g, c.b)); oK = vec4(c, al); oS = vec4(c * .42, 0.); oM = vec4(0., 0., s, s);
}
"""

# ------------------------------------------------------------------ ekran z mgły
VS_MASKA = """
void main() {
  int i = int(nr + .5); vec4 d0 = texelFetch(dane, ivec2(0, i), 0), d1 = texelFetch(dane, ivec2(1, i), 0), d2 = texelFetch(dane, ivec2(2, i), 0), d3 = texelFetch(dane, ivec2(3, i), 0); v_a = texelFetch(dane, ivec2(4, i), 0).w;
  if (d0.w < .5) { gl_Position = vec4(3., 3., 3., 1.); return; }
  vec3 p = pos * vec3(d1.w, d2.w, d3.w); gl_Position = VP * vec4(vec3(dot(d1.xyz, p), dot(d2.xyz, p), dot(d3.xyz, p)) + d0.xyz, 1.);
}
"""
FS_MASKA = "void main() { oA = v_a; }"
FS_MASKA_ROZ = "void main() { vec2 q = gl_FragCoord.xy / roz; float s = 0., w = 0.; for (int i = -6; i <= 6; i++) { float k = exp(-float(i * i) / 11.); s += k * textureLod(we, q + kier * float(i) / roz, 0.).r; w += k; } oA = s / w; }"
MGLA = """
// E0: z płaszczyzny, wysokość, krycie, klatka; E1: źródło światła xyz, moc; E2: barwa światła, ile przebija od przodu; E3: otwór x, y, promień, zasięg światła; E4: jasność mgły od przodu, grubość mgły przy ziemi, ile zasłania postacie, 0 noc … 1 dzień (biała, poranna)
float lawica(float x, float n, float H, float A, float v) { float k = floor((x - v * E0.w) / 1.5); return floor((H + A * (.32 * sin(k * .33 + 2. * n) + .18 * sin(k * .81 + n))) * 2.) * .5; } // schodkowy brzeg, jak ławice w kadrze 0
float krycie(vec2 p) {
  float T = E0.w, n = fbm2(p * vec2(.075, .13) + vec2(-T * .007, 5.)), a = max(step(p.y, lawica(p.x, 0., E0.y * .72, 6., .05)), max(.66 * step(p.y, lawica(p.x, 3., E0.y * .87, 6., -.04)), .34 * step(p.y, lawica(p.x, 5., E0.y, 5., .03))));
  a *= smoothstep(-.20, .15, clamp((n - .22) / .56, 0., 1.) - (1. - E0.z) * 1.35 + .15); // rozwiewa się strzępami, nie blednie
  if (E3.z > 0.) a *= smoothstep(E3.z * .72, E3.z * 1.12, length(p - E3.xy) + (fbm2(p * .9 + T * .02) - .5) * .8 * min(E3.z, 1.6));
  return a;
}
float swiatlo_mgly(vec2 p) { // ile światła ze źródła dochodzi do mgły w tym miejscu
  float T = E0.w, n = fbm2(p * vec2(.085, .15) + vec2(-T * .006, T * .0015)), m = fbm2(p * vec2(.27, .46) + vec2(T * .011, 3.)), q = length((p - E1.xy) * vec2(1., 1.05)) / E3.w;
  float I = E1.w / pow(1. + q * q, 1.15) * (.72 + .56 * n); return max(I + .16 * (m - .5) * smoothstep(0., .35, I), 0.);
}
float stp(float a, float b, float x) { float s = .5 * (a + b); return .5 * smoothstep(a, b, x) + .5 * smoothstep(s - .012, s + .012, x); } // pół płynnie, pół skokiem: potem pędzel robi z tego malowane plamy
vec3 zar(float z) { // od ciemnego fioletu przez wino i pomarańcz do prawie białego żółtego
  vec3 c = vec3(.050, .024, .095); c = mix(c, vec3(.165, .060, .185), stp(.03, .13, z)); c = mix(c, vec3(.44, .135, .225), stp(.12, .28, z)); c = mix(c, vec3(.86, .36, .19), stp(.27, .47, z)); c = mix(c, vec3(1., .66, .29), stp(.45, .70, z)); return mix(c, vec3(1., .88, .56), stp(.72, .98, z));
}
vec4 mgla(vec2 p, bool tyl, float s, out float sw) { // barwa i krycie; s: cień
  float I = swiatlo_mgly(p), a = krycie(p), n = fbm2(p * vec2(.10, .20) + vec2(E0.w * .008, 11.)), g = stp(1., 26., p.y + 9. * (n - .5)); vec3 c, cd = mix(mix(MGLA, vec3(1.), .55), mix(MGLA, HORYZ, .6), g) * (.94 + .12 * n); // cd: w dzień
  if (tyl) { c = zar(min(I, 1.1)) * mix(vec3(1.), E2.rgb, smoothstep(.1, .5, I)); vec3 ci = mix(vec3(.040, .018, .080), vec3(.20, .070, .150), smoothstep(.15, .95, I)); float k = smoothstep(.22, .70, s);
    c = mix(c, ci, k); c += vec3(.55, .24, .08) * smoothstep(.02, .22, s) * smoothstep(.50, .26, s) * smoothstep(.12, .5, I) * .30; sw = .22 * smoothstep(.7, 1.05, I) * (1. - k); }
  else { c = mix(vec3(.285, .175, .575), vec3(.105, .062, .310), g) * E4.x; // od boiska: barwy ławic z kadru 0
    vec3 b = zar(min(I * 1.05, 1.1)) * E2.rgb; c = 1. - (1. - min(c, 1.)) * (1. - clamp(b * E2.w * smoothstep(.02, .4, I), 0., .97)); c = mix(c, vec3(.020, .012, .055) * (.25 + .75 * E4.x), smoothstep(.36, .60, s)); sw = .15 * E2.w * smoothstep(.6, 1., I) * (1. - s); }
  c = mix(c, tyl ? vec3(1., .975, .91) : cd * mix(vec3(1.), vec3(.74, .68, .88), smoothstep(.2, .7, s) * smoothstep(1.7, 1., E4.w)), min(E4.w, 1.)); return vec4(c, a);
}
float plaszczyzna(vec3 r) { return abs(r.z) > 1e-5 ? (E0.x - KAM.z) / r.z : -1.; }
"""
FS_EKRAN = """
void main() { // mgła na pomalowanym tle; tło za nią znika, a jej głębokość zasłania to, co przezroczyste i leży dalej
  ivec2 px = ivec2(gl_FragCoord.xy); vec4 T = texelFetch(tlo, px, 0); vec2 C = texelFetch(tloC, px, 0).rg; oK = T; oC = C; vec3 r = promien(gl_FragCoord.xy, RSS); float t = plaszczyzna(r), sw; bool tyl = r.z > 0.;
  if (C.x > 0. && E4.y > 0.) { vec3 g = KAM + r * C.x; float od = g.z - E0.x, m = exp(-abs(od) / E4.y) * exp(-max(g.y, 0.) / 1.1) * E0.z * (.55 + .6 * fbm2(g.xz * .22 + E0.w * .01)); if (m > .004) { vec4 q = mgla(vec2(g.x, .6 + abs(od) * .25), od < 0., 0., sw); oK.rgb = mix(oK.rgb, q.rgb, min(m, .92)); } } // mgła ściele się po śniegu po obu stronach
  if (t <= .05 || (C.x > 0. && t > C.x + .02)) return;
  vec3 w = KAM + r * t; float s = textureLod(cien_mgly, gl_FragCoord.xy / RSS, 0.).r; vec4 q = mgla(w.xy, tyl, s, sw);
  oK = vec4(mix(oK.rgb, q.rgb, q.a), mix(oK.a, sw, q.a)); if (q.a > .5) oC = vec2(t, 0.);
}
"""
FS_EKRAN2 = """
void main() { // mgła przed postaciami, które stoją za nią (razem z ich kreską, ale bez kreski tych, którzy stoją przed mgłą): ta sama, już pomalowana pędzlem
  ivec2 px = ivec2(gl_FragCoord.xy), mx = ivec2(RSS) - 1; float C = texelFetch(gC, px, 0).r, t = plaszczyzna(promien(gl_FragCoord.xy, RSS)); oK = vec4(0.); oS = vec4(0.); oM = vec4(0.); float ka = texelFetch(kre, px, 0).a; if (t <= .05 || (C > 0. && C < t) || (C <= 0. && ka <= 0.)) return;
  bool przod = false, zaMgla = C > 0.; if (ka > 0.) { int r = int(ceil(5. * SKA)); // kreska: czy należy do kogoś przed mgłą, czy za nią
    for (int y = -r; y <= r; y++) for (int x = -r; x <= r; x++) { float c = texelFetch(gC, clamp(px + ivec2(x, y), ivec2(0), mx), 0).r; if (c > 0.) { if (c < t) przod = true; else zaMgla = true; } } }
  if (!zaMgla) return; vec3 w = KAM + promien(gl_FragCoord.xy, RSS) * t; float a = krycie(w.xy) * E4.z * (przod ? 1. - ka : 1.);
  oK = vec4(textureLod(tlo, gl_FragCoord.xy / RSS, 0.).rgb * a, a); oS = vec4(0., 0., 0., a); oM = vec4(0., 0., 0., a);
}
"""
EK = [("VEC4", "E0"), ("VEC4", "E1"), ("VEC4", "E2"), ("VEC4", "E3"), ("VEC4", "E4")]


def liczby(s):
    return [float(x) for x in s.split()]


PLYNIE_DALEJ = {"lampa": 214}  # scena zaczyna się w tym samym ujęciu, w którym skończyła się poprzednia (nogi, 214 klatek): mgła płynie dalej, a nie od nowa


class Ciemnosc:
    def __init__(s, S, program):
        s.S, s.program = S, program; s.wl, s.miejsca, s.po_klatce, s.kregi, s.kontury, s.mgly = None, {}, {}, [], {}, {}; s.mgla_od = PLYNIE_DALEJ.get(S.z["id"], 0)
        for q in S.d["ciemnosc"]:
            typ, f = q[0], int(q[1])
            if typ == "sonar":
                s.wl = dict(scena=q[2] or S.z["id"], od=int(q[3] or 0), tylko=set(q[4].split()) if q[4] else None, bez=set(q[5].split()))
            elif typ == "miejsce":
                s.miejsca.setdefault(q[2], {})[f] = np.array(liczby(q[3]))
            elif typ == "tu":
                s.po_klatce[f] = np.array(liczby(q[2]))
            elif typ == "krag":
                p, k = liczby(q[2]), liczby(q[3]); s.kregi.append(dict(f=f, co="krag", kto="", p=np.array(p), sila=k[0], gasnie=k[1], v=k[2], linia=k[3], barwa=tuple(liczby(q[4])) if q[4] else None))
            elif typ == "kontur":
                s.kontury.setdefault(q[2], {})[f] = (float(q[3]), tuple(liczby(q[4])) if q[4] else None)
            elif typ == "mgla":
                s.mgly[f] = liczby(q[2])
        s.gr = {}  # imię w grupie → numery aktorów
        for (kl, ak), nr in S.akt.items():
            if kl in (1, 2):
                s.gr.setdefault(ak.split("/")[-1], []).append((kl, nr))
        for i, naz in S.naz.items():
            if S.klasa[i] == 0 and naz.startswith(("Linie", "Siatka")):
                S.stale[i][2] += OD_DZWIEKU
        obce = [nr for (kl, ak), nr in S.akt.items() if kl and ak.split("/")[-1].startswith("kos_")]; S.stale[np.isin(S.aktor, obce), 2] += KOSMICZNI
        S.stale[np.isin(S.aktor, [nr for (kl, ak), nr in S.akt.items() if kl == 2 or kl == 1 and ak.split("/")[-1] in MARTWE]), 2] += RZECZY
        s.cienie = np.isin(S.aktor, [nr for (kl, ak), nr in S.akt.items() if ak.split("/")[-1].startswith("BC_Cien_")])  # części cieni na mgle
        s.ruch, s.dane_c = {}, None; s.fale = s.zdarzenia()

    # ---------------------------------------------------------------- dźwięki
    def aktor(s, kto):  # → numery aktorów (klasa, numer) dla imienia
        n = KTO.get(kto, kto); return s.gr.get(n) or [x for g, l in s.gr.items() if g.startswith(n) for x in l]

    def gdzie(s, f, nry, stopy=True):  # środek aktora w klatce f; stopy: na ziemi pod nim
        D, i, Sr, r = s.ruch.setdefault(f, None) or s.zapisz(f); q = np.isin(s.S.aktor[i], [n for _, n in nry]) & (Sr[:, 1] > -100)
        if not q.any():
            return None
        c = Sr[q]; w = r[q][:, None] ** 2; c = (c * w).sum(0) / w.sum(); return np.array([c[0], 0 if stopy else c[1], c[2]])

    def zapisz(s, f):
        s.ruch[f] = s.S.dane(f); return s.ruch[f]

    def miejsce(s, e):  # skąd słychać: podane przez scenę → piłka przy postaci → stopy postaci → strona i głębia z sonar.json
        f = min(max(e["f"], 0), s.S.n - 1); d = s.miejsca.get(e["kto"])
        if e["f"] in s.po_klatce:
            return s.po_klatce[e["f"]]
        if d:
            return s.S.ostatni(d, f, d[min(d)])
        a = s.gdzie(f, s.aktor(e["kto"])) if s.aktor(e["kto"]) else None
        if e["co"] in Z_PILKI:
            p = [q for q in (s.gdzie(f, [x], False) for l in s.gr.values() for x in l if x[0] == 2) if q is not None]
            p = [q * [1, 0, 1] for q in p if a is None or np.linalg.norm((q - a)[[0, 2]]) < 6]
            if p:
                return min(p, key=lambda q: 0 if a is None else np.linalg.norm(q - a))
        if a is not None:
            return a
        P, R, kat = s.S.kamera(f); t = math.tan(math.radians(kat) / 2); d = 5 + 75 * e["g"] ** 1.6; v = -R[:, 2] * [1, 0, 1]; v /= max(np.linalg.norm(v), 1e-6); b = R[:, 0]
        q = P + v * d + b * (e["x"] * d * t * 9 / 16 * .9); return np.array([q[0], 0, q[2]])

    def zdarzenia(s):  # lista fal: każda wie, gdzie się zaczyna, jak daleko i jak szybko biegnie
        L = [dict(e) for e in s.kregi]; mija = []
        if s.wl:
            p = os.path.join(TU, "odc" + os.environ.get("ODC", "5"), "sonar.json"); J = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else dict(zdarzenia=[])
            for z in J["zdarzenia"]:
                if z["scena"] != s.wl["scena"] or z["co"] in s.wl["bez"] or z["kto"] in s.wl["bez"] or s.wl["tylko"] and z["co"] not in s.wl["tylko"] and z["co"] != "mija":
                    continue
                e = dict(f=z["w_scenie"] - s.wl["od"], co=z["co"], kto=z["kto"], x=z["x"], g=z["g"], sila=z["sila"], gasnie=z["gasnie"], v=V, linia=1, barwa=None)
                if e["f"] < -60 or e["f"] >= s.S.n:
                    continue
                if z["co"] == "mija":
                    mija.append(e)
                elif z["co"] == "klapka":
                    mija.append({**e, "sam": True})
                elif z["co"] not in BEZ_KREGU:
                    L.append(e)
        L.sort(key=lambda e: e["f"])
        for e in L:
            if "p" not in e:
                e["p"] = s.miejsce(e)
            e["Z"] = min(95, 4 + 58 * max(e["sila"], 0) ** 2) if e["sila"] < 1 else min(95, 62 * e["sila"]); e["J"] = min(1., max(e["sila"], 0) ** .75); e["gasnie"] = max(e["gasnie"], 4); e["mija"] = []; e["t"], e["r"] = [0.], [R0]
        for m in mija:  # do kogo i kiedy ma dojść krąg z ostatniego „pof”
            m["kody"] = [1000 * kl + n for kl, n in s.aktor(m["kto"]) if kl == 1]
            if not m["kody"]:
                continue
            w = [e for e in L if e["f"] <= m["f"]] if not m.get("sam") else []; c = s.gdzie(min(max(m["f"], 0), s.S.n - 1), s.aktor(m["kto"]))
            if c is None:
                continue
            m["J"] = min(1., m["sila"] ** .6); e = w[-1] if w else None; p = e["p"] if e else c; m["D"] = float(np.linalg.norm((c - p)[[0, 2]])); m["p"] = p
            if e is None:
                L.append(dict(f=m["f"], p=c, Z=1., J=0., gasnie=4, v=V, linia=0, barwa=None, sila=0, t=[0.], r=[R0], mija=[m]))
            else:
                e["mija"].append(m); e["Z"] = max(e["Z"], m["D"] * 1.5 + 4)
        for e in L:
            for m in sorted(e["mija"], key=lambda m: m["f"]):  # promień kręgu w czasie: przechodzi przez te odległości, ale nigdy się nie cofa
                t = m["f"] - e["f"]
                if t > e["t"][-1] and m["D"] > e["r"][-1] + .05 * (t - e["t"][-1]):
                    e["t"].append(float(t)); e["r"].append(m["D"])
            e["v2"] = max(e["v"] * .6, min(e["v"] * 1.5, (e["r"][-1] - R0) / e["t"][-1])) if len(e["t"]) > 1 else e["v"]; z = max(0., (e["Z"] - e["r"][-1]) / e["v2"]); e["t"].append(e["t"][-1] + max(z, .01)); e["r"].append(max(e["Z"], e["r"][-1] + .01))
            e["koniec"] = e["t"][-1] + 3.3 * e["gasnie"]; e["lut"] = np.interp(np.arange(64) / 63 * e["Z"], e["r"], e["t"])
        return L

    def tabela(s, f):  # fale, które coś zapalają w tej klatce → tekstura
        W = []; akt = [e for e in s.fale if -4 <= f - e["f"] <= max([e["koniec"]] + [m["f"] - e["f"] + 3.3 * m["gasnie"] for m in e["mija"]])][-14:]
        for e in akt:
            a = f - e["f"]; w = np.zeros((KOL + 64, 4), np.float32); nr = len([1 for x in W if x[1, 0] == 0]); R = float(np.interp(a, e["t"], e["r"])) if a >= 0 else 0.
            zyje = 0 <= a <= e["t"][-1]; w[0] = *e["p"], a; w[1] = 0, -1, e["J"], e["gasnie"]; w[2] = *(e["barwa"] or (-1, 0, 0)), e["Z"]; w[3, 3] = R; x = R / e["Z"]; w[4, :3] = 3.0 + 3.2 * e["J"], (e["J"] ** .7 * (1 - x) ** .8 * min(1, 1.6 - x)) * e["linia"] if zyje else 0, .055
            w[KOL:, 0] = e["lut"]; W.insert(nr, w)  # kręgi na początku: ich numer jest bitem w FS_FALA
        for nr, e in enumerate(akt):
            for m in e["mija"]:
                for kod in m["kody"]:
                    w = np.zeros((KOL + 64, 4), np.float32); w[0] = *m["p"], f - m["f"]; w[1] = 1, kod, m["J"], m["gasnie"]; w[2, 0] = -1; w[3] = m["D"], 1 / V, nr, 0; W.append(w)
        for kto, d in s.kontury.items():
            q = s.S.ostatni(d, f)
            if q and q[0] > .004:
                for kl, n in s.aktor(kto):
                    w = np.zeros((KOL + 64, 4), np.float32); w[1] = 2, 1000 * kl + n, min(q[0], 1), 1; w[2] = *(q[1] or (-1, 0, 0)), 0; W.append(w)
        return np.array(W, np.float32) if W else None

    # ---------------------------------------------------------------- przebiegi na karcie
    def tex(s, K, n, roz, fmt, filtr=True):
        if n not in K.t:
            K.t[n] = GPUTexture((max(1, int(roz[0])), max(1, int(roz[1]))), format=fmt); K.t[n].filter_mode(filtr); K.t[n].extend_mode("EXTEND")
        return K.t[n]

    def kreska(s, K, f, dane, tloC):
        T = s.tabela(f)
        if T is None:
            return
        F2 = "FLOAT_2D"; V4 = "VEC4"
        if "fala" not in K.p:
            st = "#define KRPX2 6.4\n" + "".join("#define %s vec3(%.3f, %.3f, %.3f)\n" % (n, *b) for k, (a, c) in BARWY.items() for n, b in ((k if k != "TLO" else "TLO1", a), (k + "2", c)))
            K.p["fala"] = s.program("fala", O.VS_EKRAN, FS_FALA, [(F2, "brzeg"), (F2, "gC"), (F2, "tloC"), (F2, "dane"), (F2, "fale")], [(V4, "oF")], [("INT", "ile")], pre=O.SWIAT + st + FALE)
            K.p["krag"] = s.program("krag", O.VS_EKRAN, FS_KRAG, [(F2, "fala"), (F2, "gC"), (F2, "tloC"), (F2, "fale")], [(V4, "oK"), (V4, "oS"), (V4, "oM")], [("INT", "ile")], pre=O.SWIAT + st + FALE)
            s.tex(K, "son", (K.W, K.H), "RGBA16F", False); K.f["son"] = GPUFrameBuffer(color_slots=[K.t["son"]])
        fale = GPUTexture((T.shape[1], T.shape[0]), format="RGBA32F", data=Buffer("FLOAT", T.size, T.ravel())); fale.filter_mode(False)
        K.rys("fala", "son", dict(brzeg="brz2", gC="pC", tloC=tloC, dane=dane, fale=fale), ile=len(T))
        gpu.state.blend_set("ALPHA_PREMULT"); K.rys("krag", "zl", dict(fala="son", gC="pC", tloC=tloC, fale=fale), ile=len(T)); gpu.state.blend_set("NONE")

    def przed(s, D, f):  # zanim dane części trafią na kartę: cienie na mgle idą osobno, do maski
        s.m = s.S.ostatni(s.mgly, f); s.dane_c = None
        if s.m and s.m[2] > .003 and s.cienie.any() and (D[s.cienie, 0, 3] > .5).any():
            q = D.copy(); q[~s.cienie, 0, 3] = 0; s.dane_c = q; D[s.cienie, 0, 3] = 0

    def ekran(s, K, f, P, R, t, ust):  # → nazwy płócien z tłem i głębokością po nałożeniu mgły
        if not s.m or s.m[2] <= .003:
            return "tlo2", "tC"
        z, wys, kr, zx, zy, zz, moc, br, bg, bb, prz, ox, oy, op, mk, zas, dol, zak = s.m; F2, V4 = "FLOAT_2D", "VEC4"; S = s.S
        if "ekran" not in K.p:
            K.p["maska5"] = s.program("maska5", VS_MASKA, FS_MASKA, [(F2, "dane")], [("FLOAT", "oA")], (), True, [("smooth", "FLOAT", "v_a")])
            K.p["maska5r"] = s.program("maska5r", O.VS_EKRAN, FS_MASKA_ROZ, [(F2, "we")], [("FLOAT", "oA")], [("VEC2", "kier"), ("VEC2", "roz")])
            K.p["ekran"] = s.program("ekran", O.VS_EKRAN, FS_EKRAN, [(F2, "tlo"), (F2, "tloC"), (F2, "cien_mgly")], [(V4, "oK"), ("VEC2", "oC")], EK, pre=O.SWIAT + MGLA)
            K.p["ekran2"] = s.program("ekran2", O.VS_EKRAN, FS_EKRAN2, [(F2, "tlo"), (F2, "gC"), (F2, "kre")], [(V4, "oK"), (V4, "oS"), (V4, "oM")], EK, pre=O.SWIAT + MGLA)
            s.tex(K, "tloE", (K.W, K.H), "RGBA16F"); s.tex(K, "tCe", (K.W, K.H), "RG32F", False); K.f["ekr"] = GPUFrameBuffer(color_slots=[K.t["tloE"], K.t["tCe"]])
        tyl = P[2] < z; mk = mk or (.34 if tyl else .10); od = max(abs(z - P[2]) / max(abs(R[2, 2]), .2), .5); sig = mk / (od * 2 * t / K.H); L = max(0, min(6, math.floor(math.log2(max(sig, .1) / 2.35))))  # miękkość w pikselach → poziom, na którym wystarcza 13 próbek
        for a in "ab":
            n = "cm%d%s" % (L, a)
            if n not in K.f:
                s.tex(K, n, (K.W >> L, K.H >> L), "R16F"); K.f[n] = GPUFrameBuffer(color_slots=[K.t[n]])
        a, b = "cm%da" % L, "cm%db" % L; r_ = (float(K.W >> L), float(K.H >> L)); kr_ = max(.6, sig / 2 ** L / 2.35)
        with K.f[a].bind():
            K.f[a].clear(color=(0, 0, 0, 0))
        if s.dane_c is not None:
            dc = GPUTexture((9, S.ile), format="RGBA32F", data=Buffer("FLOAT", s.dane_c.size, s.dane_c.ravel())); dc.filter_mode(False); K.rys("maska5", a, dict(dane=dc), S.partie[1])
            K.rys("maska5r", b, dict(we=a), kier=(kr_, 0.), roz=r_); K.rys("maska5r", a, dict(we=b), kier=(0., kr_), roz=r_)
        j = ust["tlo_mnoz"]; j = max(0., O_jasn([a_ * b_ for a_, b_ in zip(j, ust["tlo_klucz"])])); dz = min(1, max(0, (j - .55) / .40)); dz = dz * dz * (3 - 2 * dz) + max(0, j - 1.1); j /= .40  # od boiska mgła jest tak jasna, jak światło sceny (1: zacmienie); w dzień robi się biała, a przy zupełnej bieli gubi cień
        s.e = dict(E0=(z, wys, kr, float(f + s.mgla_od)), E1=(zx, zy, zz, moc), E2=(br, bg, bb, prz), E3=(ox, oy, op, zas), E4=(min(j, 1.15), dol, zak, dz))
        K.rys("ekran", "ekr", dict(tlo="tlo2", tloC="tC", cien_mgly=a), **s.e); return "tloE", "tCe"

    def ekran2(s, K):
        if s.m and s.m[2] > .003:
            gpu.state.blend_set("ALPHA_PREMULT"); K.rys("ekran2", "zl", dict(tlo="tlo0", gC="pC", kre="kre"), **s.e); gpu.state.blend_set("NONE")


def O_jasn(c):
    return .30 * c[0] + .59 * c[1] + .11 * c[2]
