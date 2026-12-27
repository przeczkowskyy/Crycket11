# -*- coding: utf-8 -*-
"""Wypieka ruch z Blendera do gry: czyta robocze/motyl/drop/ruch.npz (położenia obiektów z gotowej animacji) i wkłada je razem z chwilami i kluczami do bloku <DANE> w NajSkrzydla.luau.
1. C11_GRA=1 PYTHONUTF8=1 python -B swiat/skrzydla_drop/rysuj.py plansza <plik.jpg> 2.7 --zapiecz
2. PYTHONUTF8=1 python -B swiat/skrzydla_drop/zapiecz.py [--sprawdz]      (--sprawdz mierzy, o ile odtwarzanie z próbek odbiega od prawdziwego ruchu)
Rój: 20 próbek na sekundę, 11 znaków na próbkę (miejsce 3 × 2, obrót 4, wielkość 1); gra wygładza między próbkami. Machanie skrzydełek liczy się ze wzoru, bo 20 próbek na sekundę to na nie za mało."""
import os, re, sys
os.environ["C11_GRA"] = "1"
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, TU)
import numpy as np  # noqa: E402
import czasy as C  # noqa: E402
import ruch as M  # noqa: E402
DOM = os.path.join(KOR, "robocze", "motyl", "drop")
MODUL = os.path.join(KOR, "zrodla", "klient", "NotatnikNajlepsze", "NajSkrzydla.luau")
ALF = [chr(c) for c in range(35, 127) if c != 92]  # 91 znaków, które w cudzysłowie nic nie znaczą
QB = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], float)
SK_OD, SK_KROK, SK_ILE = (1.60, 3.55), 1 / 30, (52, 52)  # kąty skrzydeł olbrzyma: do cięcia i po nim
KAT_LO, KAT_HI = -110.0, 110.0


def dwa(x):  # 0–1 → dwa znaki (8281 stopni)
    n = int(round(min(1, max(0, float(x))) * 8280))
    return ALF[n // 91] + ALF[n % 91]


def jeden(x):
    return ALF[int(round(min(1, max(0, float(x))) * 90))]


def liczba(x):
    return ("%.3f" % x).rstrip("0").rstrip(".").replace("-0.", "-0.") or "0"


def tab(w):
    return "{ %s }" % ", ".join("{ %s }" % ", ".join(liczba(x) for x in r) for r in w)


def kwat(R):  # kolumny → kwaternion (x, y, z, w)
    t = np.trace(R)
    if t > 0:
        s = 2 * np.sqrt(t + 1)
        return np.array([(R[2, 1] - R[1, 2]) / s, (R[0, 2] - R[2, 0]) / s, (R[1, 0] - R[0, 1]) / s, s / 4])
    i = int(np.argmax(np.diag(R))); j, k = (i + 1) % 3, (i + 2) % 3
    s = 2 * np.sqrt(max(1e-9, 1 + R[i, i] - R[j, j] - R[k, k]))
    q = np.empty(4); q[i], q[j], q[k], q[3] = s / 4, (R[j, i] + R[i, j]) / s, (R[k, i] + R[i, k]) / s, (R[k, j] - R[j, k]) / s
    return q


def roj():  # → dwa odcinki: miejsca (próbki × motyle × 3), kwaterniony, wielkości; do tego fazy machania
    d = np.load(os.path.join(DOM, "ruch.npz"))
    od, r = 0, []
    for t in C.PROBKI_GRY:
        n = len(t); P, K, W = np.zeros((n, M.N, 3)), np.zeros((n, M.N, 4)), np.zeros((n, M.N))
        for i in range(M.N):
            m = d["roj_%02d" % i][od:od + n].astype(float)
            A = QB.T @ m[:, :3, :3] @ QB
            w = np.linalg.norm(A, axis=1)  # długości kolumn: rozmiar
            W[:, i] = w[:, 2]
            jest = np.nonzero(w[:, 2] > 0.02)[0]
            for f in range(n):
                g = jest[np.argmin(np.abs(jest - f))] if len(jest) else 0  # znikły motylek czeka tam, gdzie go ostatnio (albo dopiero) widać
                P[f, i] = QB.T @ m[g, :3, 3]
                if len(jest):
                    K[f, i] = kwat(A[g] / w[g])
                else:
                    K[f, i] = (0, 0, 0, 1)
                if f and K[f, i] @ K[f - 1, i] < 0:
                    K[f, i] *= -1
        r.append((P, K, W)); od += n
    return r, d["los"]


def skrzydla():
    f = lambda g, od, n: "".join(dwa((g(od + i * SK_KROK) - KAT_LO) / (KAT_HI - KAT_LO)) for i in range(n))
    return [f(M.PRZOD, SK_OD[0], SK_ILE[0]), f(M.TYL, SK_OD[0], SK_ILE[0]), f(M.PRZOD2, SK_OD[1], SK_ILE[1]), f(M.TYL2, SK_OD[1], SK_ILE[1])]


def blok(z_rojem=True):
    w = ["-- Wypiekł to swiat/skrzydla_drop/zapiecz.py (chwile i klucze: czasy.py i ruch.py, ruch: animacja z Blendera). Nie poprawiaj ręcznie."]
    w.append("local Q = { %s }" % ", ".join("%s = %s" % (k, liczba(getattr(C, k))) for k in "WYCHODZI CIECIE SIADA UNOSI MACH PODMUCH WSTAJE ROZWIJA OCZY PATRZY ZAMACH KLASK AKT CIECIE2 GODLO".split()))
    w += ["local " + C.lua("POZA", C.POZA), "local " + C.lua("OCZY_K", C.OCZY_K), "local DRZY = { %s, %s }" % tuple(map(liczba, C.DRZY))]
    for n, x in (("KAM", M.KAM), ("WSTRZAS", M.WSTRZAS), ("LOT_A", M.LOT_A), ("LOT_B", M.LOT_B), ("SKRZ_Z", M.SKRZ_Z)):
        w.append("local %s = %s" % (n, tab(x)))
    g = np.random.default_rng(5)
    w.append("local KARTKI = %s" % tab([g.random(8) for _ in range(M.KARTEK)]))
    w.append("local KOPULA = %s" % tab([(22.0, 7.5, 20.0, 15.5, 0), (17.5, 23.5, 19.0, 15.0, 42), (6.0, 31.5, 19.0, 13.0, 78)]))
    w.append("local GP, GS = Vector3.new(%s), %s" % (", ".join(map(liczba, M.GP)), liczba(M.GS)))
    w.append("local SKRZ_OD, SKRZ_KROK = { %s, %s }, 1 / 30" % tuple(map(liczba, SK_OD)))
    w.append("local SKRZ = {\n%s}" % "".join('\t"%s",\n' % s for s in skrzydla()))
    if not z_rojem:
        return "\n".join(w + ["local ROJ_LO, ROJ_KR, ROJ_W, ROJ_F, ROJ = Vector3.zero, Vector3.zero, 1, \"\", { {}, {} }"]) + "\n"
    od, los = roj()
    lo = np.min([o[0].min((0, 1)) for o in od], 0); hi = np.max([o[0].max((0, 1)) for o in od], 0); wm = max(o[2].max() for o in od)
    w.append("local ROJ_LO, ROJ_KR, ROJ_W = Vector3.new(%s), Vector3.new(%s) / 8280, %s" % (", ".join("%.4f" % x for x in lo), ", ".join("%.4f" % x for x in hi - lo), liczba(wm)))
    w.append('local ROJ_F = "%s" -- faza i tempo machania każdego motylka' % "".join(jeden(los[i, 7]) + jeden(los[i, 6]) for i in range(M.N)))
    w.append("local ROJ = { -- [odcinek][motylek]")
    for P, K, W in od:
        w.append("\t{")
        for i in range(M.N):
            w.append('\t\t"%s",' % "".join("".join(dwa(x) for x in (P[f, i] - lo) / (hi - lo)) + "".join(jeden((x + 1) / 2) for x in K[f, i]) + jeden(W[f, i] / wm) for f in range(len(P))))
        w.append("\t},")
    w.append("}")
    return "\n".join(w) + "\n"


def wloz(tekst, b):
    n, ile = re.subn(r"-- <DANE>\n.*?-- </DANE>", lambda _: "-- <DANE>\n" + b + "-- </DANE>", tekst, flags=re.S)
    assert ile == 1, "nie ma bloku <DANE>"
    return n


def catmull(T, x):  # to samo, co robi gra
    k = min(int(x), len(T) - 2); u = x - k
    a, b, c, d = T[max(0, k - 1)], T[k], T[k + 1], T[min(len(T) - 1, k + 2)]
    return 0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3)


def sprawdz():
    import pickle
    d = pickle.load(open(os.path.join(DOM, "gra.pkl"), "rb")); GL = d["kotwice"]
    wz = {n[5:]: d["ruch"][nr][-1] for nr, (n, g) in d["czesci"].items() if g == "wzory"}
    pkt = []
    for n, y in (("przod", 1), ("skraj", 1), ("tyl", -1), ("skraj2", -1)):
        w = d["siatki"][wz[n][1]]; u = np.unique(w["t"][:, :3]); pkt.append(w["w"][u][:, :2] + (M.STAW[0], y * M.STAW[1]))
    pkt = np.concatenate(pkt)
    kg = lambda q: (lambda f: (np.array(GL["gk"][f], float), np.array(GL["gc"][f], float), float(GL["gf"][f][0])))(min(d["n"] - 1, max(0, round((q - C.POCZATEK_FILMU) * C.FPS))))
    R = M.Roj(M.obrys(pkt[pkt[:, 0] > 0.15]), kg)
    od, _ = roj()
    for nr, (P, K, W) in enumerate(od):
        t0 = (C.PODMUCH, C.CIECIE2)[nr]; e, qs = [], []
        for q in np.arange(t0, t0 + (len(P) - 1) * C.KROK_GRY, 1 / 120):
            s = R.stan(q)
            if s is None:
                continue
            w = catmull(P, (q - t0) / C.KROK_GRY); m = s[3] > 0.3
            if m.any():
                e.append(np.linalg.norm(w - s[0], axis=1)[m]); qs.append((q, e[-1].max()))
        e = np.concatenate(e)
        print("odcinek %d: odchyłka średnia %.3f, 95%% %.3f, największa %.3f studa (po %.2f s)" % (nr + 1, e.mean(), np.percentile(e, 95), e.max(), max(qs, key=lambda x: x[1])[0]))


if __name__ == "__main__":
    b = blok()
    s = open(MODUL, encoding="utf-8", newline="").read()
    n = wloz(s, b)
    open(MODUL, "w", encoding="utf-8", newline="").write(n)
    print("NajSkrzydla.luau: %.1f KB, z tego dane %.1f KB" % (len(n.encode()) / 1024, len(b.encode()) / 1024))
    if "--sprawdz" in sys.argv:
        sprawdz()
