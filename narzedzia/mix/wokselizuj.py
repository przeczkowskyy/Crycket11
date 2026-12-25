# -*- coding: utf-8 -*-
"""Gładki model z gry → rzeźba z kostek o tej samej sylwetce, w barwach ramp MIX (rysuj.py). Bez Studio: model budują te same moduły co w grze.

1. PRZEROBIENIE: python -B narzedzia/mix/wokselizuj.py zrob <rzezba.txt> <atak> <obrona> <krok> <kosc>=<skad> … [opcje]
     kosc: nazwa, a z rodzicem i stawem w studach: Glowa<Tulow@0,3.2,0        (rodzic wcześniej niż dziecko)
     skad: wyrażenie Luau z modułów pary, które zwraca część albo tabelę części:   SiatkiObrony.glowa()     SiatkiObrony.posag().korpus
           albo części z gotowej sceny (układ sceny, bez boiska; zły wzorzec wypisuje nazwy): scena:<Gol|Obrona>:<sekunda>:<wzorzec nazw>[:x,y,z zera]    scena:Gol:5:^Pudlo
   opcje: --rampy DREWNO,KREM   tylko te rampy (im mniej, tym czyściej; bez tego dobiera z wszystkich)
          --skala 0.9           pomniejsza model przed zamianą            --lustro   prawa strona (+X) odbita na lewą, zostaje równa symetria
          --neon Oczy,Rdzen     kości, które świecą                       --prog 0.2 ile ścianki musi zająć model, żeby powstała kostka
2. POPRAWKI RĘCZNE: <rzezba.txt> to warstwy od dołu do góry, jeden znak = jedna kostka (kropka = pusto), pierwszy wiersz warstwy to przód (−Z), lewa kolumna to −X.
   Barwy są w legendzie na górze (znak, rampa, ton 0–5 albo RRGGBB). Można też w Pythonie:
     from wokselizuj import wczytaj;  m = wczytaj("modele/skille/x.txt");  m.elipsa("Glowa", CZERW, …);  m.usun(…);  m.model("", plik=…)      # klasa Woksele
3. DANE DLA GRY: python -B narzedzia/mix/wokselizuj.py dane <rzezba.txt> <Dane….luau>      → Mix.rzezba(dom, require(script.Parent.Dane…))
Obejrzyj: python -B narzedzia/podglad/podglad_modeli.py <plik.jpg> dane:<Dane….luau> --widok tyl      (rzeczy ze skilli patrzą na ogół w +Z, stąd tyl)
Cienka nakładka (mina, oczy) jako osobna kość leży w tych samych kostkach co głowa: w grze wysuń ją pozą o jedną trzecią kostki, inaczej migocze.
Siatka jednej kości: do 17 tys. trójkątów, a cały skill z obroną ma się zmieścić w 25 tys., więc duży model to krok 0,3–0,5."""
import math, os, re, string, sys, tempfile
import numpy as np

TU = os.path.dirname(os.path.abspath(__file__))
C11 = os.path.dirname(os.path.dirname(TU))
sys.path[:0] = [os.path.join(C11, "modele"), os.path.join(C11, "narzedzia", "podglad"), TU]
import rysuj  # noqa: E402
import woksele  # noqa: E402

RAMPY = {n: getattr(rysuj, n) for n in "TRAWA PIASEK KAMIEN DREWNO LISC CZERW POMAR ZLOTO ZIEL MORSKI BLEKIT FIOLET ROZ BIEL KREM GRAFIT ATRAMENT".split()}
ZNAKI = string.ascii_letters + string.digits + "+*/=%&@!?"
KOD = '''
local function modul(n) return require({ _mod = n }) end
local function czesci(w, o)
	if type(w) ~= "table" then return end
	if rawget(w, "_klasa") then
		if w:IsA("BasePart") then table.insert(o, w) else for _, d in w:GetDescendants() do czesci(d, o) end end
	else for _, x in w do czesci(x, o) end end
end
local sceny = nil
local function scena(t, wzor, zero)
	if not sceny then sceny = nowy("Folder") sceny = { dom = sceny, a = modul("init").nowy(sceny) } end
	sceny.a:ustaw(t)
	local w, nazwy = {}, {}
	for _, d in sceny.dom:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.5 then nazwy[d.Name] = (nazwy[d.Name] or 0) + 1 end
		if d:IsA("BasePart") and d.Transparency < 0.5 and string.find(d.Name, wzor) then
			local k = d:Clone()
			k.CFrame = CFrame.new(-zero) * d.CFrame
			table.insert(w, k)
		end
	end
	if #w == 0 then
		local l = {}
		for n, i in nazwy do table.insert(l, n .. " " .. i) end
		error(wzor .. " nic nie znalazł; widoczne części: " .. table.concat(l, ", "))
	end
	return w
end
for i, f in { %s } do
	local o, dom = {}, nowy("Folder")
	czesci(f(), o)
	for _, p in o do p.Transparency, p.Parent = 0, dom end
	zrzut({ dom }, i, CFrame.new(), 43)
end
'''


# ---------------------------------------------------------------- geometria z podglądu
def geometria(atak, obrona, skad):
    """→ lista kości: (trójkąty N×3×3, barwy N×3 od 0 do 255)"""
    import podglad as P
    kon, wyr = "Gol", []
    for s in skad:
        if s.startswith("scena:"):
            _, kon, t, wzor, *z = s.split(":")
            wyr.append('function() return scena(%s, "%s", Vector3.new(%s)) end' % (t, wzor, z[0] if z else "0,0,0"))
        else:
            wyr.append("function() return %s end" % re.sub(r"(?<![\w.:])([A-Z]\w*)(?=[.])", r'modul("\1")', s))
    d = tempfile.mkdtemp(prefix="c11_woks_")
    p, w = os.path.join(d, "g.luau"), os.path.join(d, "g.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(P.sklej(atak, obrona, kon, KOD % ", ".join(wyr)))
    blad = P.luau(p, w)
    if blad:
        sys.exit("Luau: " + blad[:1500])
    siatki, kosci = {}, []
    ekran = np.linspace(0, 1, 512)
    wpis = np.array([_wpis(x) for x in ekran])
    for l in open(w, encoding="utf-8"):
        x = l.rstrip("\n").split("|")
        if x[0] == "M":
            v = np.array(x[3].split(), float).reshape(-1, 3)
            t = np.array(x[4].split(), int).reshape(-1, 6)
            k = np.array(x[5].split(), float).reshape(-1, 4)[:, :3]
            siatki[x[1]] = (v[t[:, :3]] / np.array(x[2].split(), float), k[t[:, 3:]].mean(1))
        elif x[0] == "F":
            kosci.append(([], []))
        elif x[0] == "P":
            if x[1] in siatki:
                tr, k = siatki[x[1]]
            elif x[1] == "blok":
                tr, k = _blok()
            else:
                continue  # kule i walce Roblox: w skillach nieużywane jako kształt modelu
            c = np.array(x[3].split(), float)
            q = tr * np.array(x[2].split(), float)
            q = q @ c[3:].reshape(3, 3).T + c[:3]
            k = k * np.array(x[4].split()[:3], float)
            if x[5] == "1":  # neon: z barwy wpisanej wracamy do tej z ekranu
                k = np.interp(k, wpis, ekran)
            kosci[-1][0].append(q)
            kosci[-1][1].append(k * 255)
    return [(np.concatenate(a), np.concatenate(b)) for a, b in kosci]


def _wpis(x):  # to samo co L.E w Klocki.luau
    E = [(0, 0), (17, 20), (38, 42), (68, 62), (165, 98), (205, 112), (226, 140), (242, 154), (255, 184)]
    x *= 255
    return (.6 * np.interp(x, [a for a, _ in E], [b for _, b in E]) + .4 * x) / 255


def _blok():
    t = []
    for o in range(3):
        for z in (-.5, .5):
            a, b = [(1, 2), (2, 0), (0, 1)][o]
            r = np.zeros((4, 3))
            r[:, o] = z
            r[[1, 2], a] = r[[2, 3], b] = .5
            r[[0, 3], a] = r[[0, 1], b] = -.5
            r = r if z > 0 else r[::-1]
            t += [r[[0, 1, 2]], r[[0, 2, 3]]]
    return np.array(t), np.ones((12, 3))


# ---------------------------------------------------------------- kostki
def kostki(tr, barwy, krok, prog=0.2):
    """→ {(x, y, z): barwa RGB}: powłoka z próbek na trójkątach, środek wypełniony"""
    n = np.cross(tr[:, 1] - tr[:, 0], tr[:, 2] - tr[:, 0])
    pole = np.linalg.norm(n, axis=1) / 2
    ok = pole > 1e-9
    tr, barwy, n, pole = tr[ok], barwy[ok], n[ok] / (2 * pole[ok])[:, None], pole[ok]
    ile = np.maximum(1, np.ceil(pole / (krok / 5) ** 2)).astype(int)
    nr = np.repeat(np.arange(len(tr)), ile)
    j = np.arange(len(nr)) + .5
    a, b = (j * .7548776662) % 1, (j * .5698402910) % 1  # równy rozkład próbek
    od = a + b > 1
    a[od], b[od] = 1 - a[od], 1 - b[od]
    p = tr[nr, 0] + a[:, None] * (tr[nr, 1] - tr[nr, 0]) + b[:, None] * (tr[nr, 2] - tr[nr, 0])
    c = np.floor((p - n[nr] * krok * .08) / krok).astype(int)  # trochę do środka: ścianka leżąca równo na granicy trafia do swojej kostki
    w = (pole / ile)[nr]
    kom, gdzie = np.unique(c, axis=0, return_inverse=True)
    gdzie = gdzie.ravel()
    masa = np.bincount(gdzie, w)
    # barwa kostki: ta, której jest najwięcej (nie średnia, żeby paski i oczy zostały czyste)
    kub = (barwy[nr] // 24).astype(int) @ np.array([1, 16, 256])
    para, gp = np.unique(np.stack([gdzie, kub], 1), axis=0, return_inverse=True)
    gp = gp.ravel()
    mp = np.bincount(gp, w)
    sr = np.stack([np.bincount(gp, w * barwy[nr, q]) for q in range(3)], 1) / mp[:, None]
    wynik, naj = {}, {}
    for i, (k, _) in enumerate(para):
        if masa[k] >= prog * krok * krok and mp[i] > naj.get(k, 0):
            naj[k] = mp[i]
            wynik[tuple(int(q) for q in kom[k])] = sr[i]
    # środek: wszystko, czego nie da się dosięgnąć z zewnątrz
    lo, hi = np.array(list(wynik)).min(0) - 1, np.array(list(wynik)).max(0) + 1
    puste, stos = {tuple(int(q) for q in lo)}, [tuple(int(q) for q in lo)]
    while stos:
        q = stos.pop()
        for d in woksele.KIER:
            s = (q[0] + d[0], q[1] + d[1], q[2] + d[2])
            if s not in puste and s not in wynik and all(lo[o] <= s[o] <= hi[o] for o in range(3)):
                puste.add(s)
                stos.append(s)
    for x in range(lo[0], hi[0] + 1):
        for y in range(lo[1], hi[1] + 1):
            for z in range(lo[2], hi[2] + 1):
                if (x, y, z) not in puste and (x, y, z) not in wynik:
                    wynik[x, y, z] = None
    return wynik


def _lab(k):
    k = np.asarray(k, float) / 255
    k = np.where(k > .04045, ((k + .055) / 1.055) ** 2.4, k / 12.92) @ np.array([[.4124, .2126, .0193], [.3576, .7152, .1192], [.1805, .0722, .9505]]) / np.array([.9505, 1, 1.089])
    f = np.where(k > .008856, np.cbrt(k), 7.787 * k + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def barwienie(pola, rampy):
    """Barwy kostek → (rampa, ton 1–4). Rampy, które wypadły śladowo, odpadają, a pojedyncze odstające kostki biorą barwę sąsiadów."""
    kl = [(k, p) for k, q in enumerate(pola) for p, b in q.items() if b is not None]
    lab = _lab([pola[k][p] for k, p in kl])
    lista = list(rampy)
    for proba in range(2):
        tony = [(r, t) for r in lista for t in (1, 2, 3, 4)]
        od = lab[:, None] - _lab([RAMPY[r][t] for r, t in tony])[None]
        w = np.argmin((od * np.array([.8, 1, 1])) ** 2 @ np.ones(3), 1)
        if proba == 0:
            ile = {r: sum(tony[i][0] == r for i in w) for r in lista}
            lista = [r for r in lista if ile[r] > .006 * len(w)]
    wyn = [dict() for _ in pola]
    for (k, p), i in zip(kl, w):
        wyn[k][p] = tony[i]
    for q in wyn:  # wygładzanie tonów: samotna kostka (najwyżej jeden sąsiad tej samej barwy) bierze barwę większości
        zm = {}
        for p, b in q.items():
            s = [q[r] for d in np.ndindex(3, 3, 3) if d != (1, 1, 1) for r in [(p[0] + d[0] - 1, p[1] + d[1] - 1, p[2] + d[2] - 1)] if r in q]
            if len(s) >= 5 and s.count(b) <= 1:
                zm[p] = max(set(s), key=lambda x: (s.count(x), x))
        q.update(zm)
    for q, pole in zip(wyn, pola):
        zwykla = max(set(q.values()), key=list(q.values()).count)
        for p, b in pole.items():
            if b is None:
                q[p] = zwykla
    return wyn


# ---------------------------------------------------------------- plik z warstwami
def zapisz(plik, krok, kosci, pola, neon=()):
    """kosci: [(nazwa, rodzic, staw)], pola: [{(x, y, z): (nazwa rampy, ton) albo "RRGGBB"}]"""
    uz = sorted({b for q in pola for b in q.values()}, key=str)
    assert len(uz) <= len(ZNAKI), "za dużo barw: %d" % len(uz)
    zn = {b: ZNAKI[i] for i, b in enumerate(uz)}
    w = ["# Rzeźba z kostek: warstwy od dołu, pierwszy wiersz to przód (-Z), lewa kolumna to -X. Zasady: narzedzia/mix/wokselizuj.py", "krok %.4g" % krok]
    w += ["barwa %s %s" % (zn[b], b if isinstance(b, str) else "%s %g" % b) for b in uz]
    for (n, r, s), q in zip(kosci, pola):
        lo, hi = [min(p[o] for p in q) for o in range(3)], [max(p[o] for p in q) for o in range(3)]
        w.append("kosc %s rodzic=%s staw=%s%s" % (n, r, ",".join("%.4g" % x for x in s), " neon" if n in neon else ""))
        for y in range(lo[1], hi[1] + 1):
            w.append("warstwa %d od %d %d" % (y, lo[0], lo[2]))
            w += ["".join(zn[q[x, y, z]] if (x, y, z) in q else "." for x in range(lo[0], hi[0] + 1)) for z in range(lo[2], hi[2] + 1)]
    os.makedirs(os.path.dirname(os.path.abspath(plik)), exist_ok=True)
    open(plik, "w", encoding="utf-8", newline="\n").write("\n".join(w) + "\n")


def wczytaj(plik):
    m, barwy = None, {}
    for nr, l in enumerate(open(plik, encoding="utf-8"), 1):
        x = l.split()
        if not x or l.startswith("# "):
            continue
        if x[0] == "krok":
            m = woksele.Woksele(float(x[1]))
        elif x[0] == "barwa":
            barwy[x[1]] = (RAMPY[x[2]], float(x[3])) if len(x) > 3 else x[2]
        elif x[0] == "kosc":
            k = x[1]
            m.kosc(k, x[2][7:], [float(q) for q in x[3][5:].split(",")], neon="neon" in x[4:])
        elif x[0] == "warstwa":
            y, x0, z = int(x[1]), int(x[3]), int(x[4])
        else:
            for i, c in enumerate(x[0]):
                if c != ".":
                    assert c in barwy, "%s, wiersz %d: nie ma barwy %s w legendzie" % (plik, nr, c)
                    m.pola[k][x0 + i, y, z] = barwy[c]
            z += 1
    return m


def main():
    a = sys.argv[1:]
    if len(a) >= 3 and a[0] == "dane":
        print("%s: %d trójkątów" % (a[2], wczytaj(a[1]).model("", plik=a[2])))
        return
    op = {"--rampy": ",".join(RAMPY), "--skala": "1", "--prog": "0.2", "--neon": ""}
    for k in op:
        if k in a:
            i = a.index(k)
            op[k] = a[i + 1]
            del a[i:i + 2]
    lustro = "--lustro" in a
    a = [x for x in a if x != "--lustro"]
    if len(a) < 6 or a[0] != "zrob":
        sys.exit(__doc__)
    plik, krok, kosci, skad = a[1], float(a[4]), [], []
    for x in a[5:]:
        n, s = x.split("=", 1)
        g = re.fullmatch(r"(\w+)(?:<(\w+))?(?:@([-\d.,]+))?", n)
        kosci.append((g[1], g[2] or "", tuple(map(float, g[3].split(","))) if g[3] else (0, 0, 0)))
        skad.append(s)
    pola = []
    for (n, _, staw), (tr, k) in zip(kosci, geometria(a[2], a[3], skad)):
        q = kostki(tr * float(op["--skala"]) + np.array(staw), k, krok, float(op["--prog"]))
        if lustro:
            q = {p: b for p, b in q.items() if p[0] >= 0}
            q.update({(-p[0] - 1, p[1], p[2]): b for p, b in list(q.items())})
        pola.append(q)
    wyn = barwienie(pola, op["--rampy"].split(","))
    zapisz(plik, krok, kosci, wyn, op["--neon"].split(","))
    m = wczytaj(plik)
    for (n, _, _), q in zip(kosci, wyn):
        r = [(max(p[o] for p in q) - min(p[o] for p in q) + 1) * krok for o in range(3)]
        print("%-10s %5d kostek, %5d trójkątów, %.1f × %.1f × %.1f studa" % (n, len(q), 2 * len(m.czworokaty(n)), *r))
    print("rampy:", ", ".join(sorted({b[0] for q in wyn for b in q.values()})), "→", plik)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
