# -*- coding: utf-8 -*-
"""buzia_kota odcinka 3: wszystko z odcinka 1 (krzyk, zeby, miau, sen, usmiech, babelek) i nakładki do rozmowy. Modelu kotka nie zmieniamy.
usta (jedne naraz, przez mina): mowi (małe, z ząbkiem), mowi_szeroko, usmieszek (zamknięte, kąciki w górę), kreska (zacięte).
oczy: oczy_w_lewo, oczy_w_prawo (strony postaci: lewo = −X), oczy_w_dol, oczy_w_gore: cała gałka leży na oku z modelu, z drugiej strony widać białko. cien (oczy bez blasku) razem z cien2 (półprzezroczysty cień na górnej połowie twarzy). rumieniec: policzki.
Twarz z DaneKota: futro na z = −0,75 (x ±0,71, y 0,14–1,36), oczy środek (±0,43, 0,87), promień 0,174 × 0,213, na z = −0,787, ich odblaski −0,818; powieki z aktorzy.luau.txt leżą przed −0,85, więc zakrywają nakładkę.
python -B swiat/film_anime/odc3/obsada/buzia_kota.py → buzia_kota.luau (zastępuje w odcinku 3 plik z odcinka 1)"""
import importlib.util
from pomoc3 import *  # noqa: F401,F403
_s = importlib.util.spec_from_file_location("buzia_kota1", os.path.join(os.path.dirname(os.path.dirname(TU3)), "obsada", "buzia_kota.py"))
B1 = importlib.util.module_from_spec(_s); _s.loader.exec_module(B1)
KR, W0, warga, wsp, usta = B1.KR, B1.W0, B1.warga, B1.wsp, B1.usta
LINIA, USTA, GARDLO, JEZYK, BIALY = B1.LINIA, B1.USTA, B1.GARDLO, B1.JEZYK, B1.BIALY
OCZ_X, OCZ_Y, RX, RY = .43, .87, .178, .217


def kotwice(m, n, pudlo=((-.78, .06, .66), (.78, 1.44, .66))):
    for x, y, z in pudlo:
        m.wielokat(n, [((x + a) / KR, (y + b) / KR, z / KR) for a, b in ((0, 0), (.01, 0), (0, .01))], LINIA, (0, 0, -1))


def buzia():
    m = B1.buzia_kota()

    def plat(k, barwa, X, dol, gora, z):  # płaski kształt między dwiema krzywymi
        for a, b in zip(X, X[1:]):
            p = bez_powtorek([(x / KR, max(y, dol(x)) / KR, z / KR) for x, y in ((a, dol(a)), (b, dol(b)), (b, gora(b)), (a, gora(a)))])
            if len(p) > 2 and (gora(a) - dol(a) > 1e-5 or gora(b) - dol(b) > 1e-5):
                m.wielokat(k, p, barwa, (0, 0, -1))

    def el(k, barwa, x, y, rx, ry, z, n=20, wyk=2.0):
        krazek(m, k, barwa, x / KR, y / KR, z / KR, rx / KR, ry / KR, n=n, wyk=wyk)

    def otwor(k, w, dol, gr, **o):
        zew, wew = usta(w + gr, dol - gr, **o), usta(w, dol, **o)
        plat(k, LINIA, wsp(-w - gr, w + gr), lambda x: min(zew(x), warga(x) + gr), lambda x: warga(x) + gr, -.813)
        plat(k, USTA, wsp(-w, w), lambda x: min(wew(x), warga(x)), warga, -.817)
        return wew

    def kiel(k, x0, r, h, z=-.823):
        plat(k, BIALY, wsp(x0 - r, x0 + r, 12), lambda x: warga(x) - max(0, 1 - abs(x - x0) / r) ** .8 * h, warga, z)

    def jez(k, d, w, y, ry):
        h = lambda x: ry * math.sqrt(max(0, 1 - (x / w) ** 2))
        plat(k, JEZYK, wsp(-w, w), lambda x: max(d(x) + .01, y - h(x)), lambda x: max(d(x) + .01, y + h(x)), -.821)

    for k in ("mowi", "mowi_szeroko", "usmieszek", "kreska"):
        m.kosc(k, "", (0, W0, -.8)); kotwice(m, k)
    d = otwor("mowi", .168, .262, .024, wyk=2.2, zwez=.08)
    jez("mowi", d, .115, .285, .055); kiel("mowi", .098, .036, .078)
    d = otwor("mowi_szeroko", .262, .165, .027, wyk=2.3, zwez=.08)
    jez("mowi_szeroko", d, .17, .205, .085); kiel("mowi_szeroko", .165, .046, .105); kiel("mowi_szeroko", -.165, .046, .105)
    kreski = {"usmieszek": [(.235, .448), (.285, .470), (.330, .507), (.352, .548)], "kreska": [(.235, .452), (.285, .440), (.335, .418), (.36, .398)]}
    for k, pk in kreski.items():
        for s in (-1, 1):
            for (a, b), (c, e), g0, g1 in zip(pk, pk[1:], (.017, .0165, .014), (.0165, .014, .008)):
                t = np.array([c - a, e - b]); t = t / np.linalg.norm(t); n = np.array([-t[1], t[0]])
                r = [np.array([a, b]) - n * g0, np.array([c, e]) - n * g1, np.array([c, e]) + n * g1, np.array([a, b]) + n * g0]
                m.wielokat(k, [(s * x / KR, y / KR, -.8065 / KR) for x, y in r], LINIA, (0, 0, -1))
    # spojrzenia: ciemna gałka, po przeciwnej stronie sierp białka, dwa kwadratowe odblaski jadą ze źrenicą
    for n, dx, dy in (("w_lewo", -1, 0), ("w_prawo", 1, 0), ("w_dol", 0, -1), ("w_gore", 0, 1)):
        k = "oczy_" + n
        m.kosc(k, "", (0, OCZ_Y, -.8)); kotwice(m, k)
        for s in (-1, 1):
            x, y = s * OCZ_X, OCZ_Y
            el(k, LINIA, x, y, RX, RY, -.8205, n=24)
            el(k, "F4F1EA", x, y, RX - .022, RY - .022, -.8222, n=24)
            # źrenica: ta sama gałka przesunięta, przycięta do oka
            px, py, rx, ry = x + dx * .072, y + dy * .075, .134, .182
            pk = []
            for i in range(28):
                t = math.tau * i / 28
                a, b = px + rx * math.cos(t), py + ry * math.sin(t)
                q = math.hypot((a - x) / (RX - .004), (b - y) / (RY - .004))
                if q > 1:
                    a, b = x + (a - x) / q, y + (b - y) / q
                pk.append((a / KR, b / KR, -.8238 / KR))
            m.wielokat(k, pk, LINIA, (0, 0, -1))
            for ax, ay, bok in ((.052, .075, .088), (-.045, -.082, .05)):
                a, b = px - ax * .8, py + ay
                m.wielokat(k, [((a + u * bok / 2) / KR, (b + v * bok / 2) / KR, -.8252 / KR) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))], "F4F1EA", (0, 0, -1))
    # cień grzywki: `cien` gasi oczy (bez odblasków), `cien2` to ciemna, na wpół przezroczysta płytka na górnej połowie twarzy (przezroczystość nadaje aktorzy_obsada.luau.txt)
    k = "cien"
    m.kosc(k, "", (0, OCZ_Y, -.8)).kosc("cien2", "", (0, OCZ_Y, -.8)); kotwice(m, k)
    for s in (-1, 1):
        el(k, "1E0F2A", s * OCZ_X, OCZ_Y, RX, RY, -.8205, n=24)
        el(k, "3E2048", s * OCZ_X, OCZ_Y - .1, RX - .06, RY - .13, -.822, n=20)
    zab = lambda x: .705 - .055 * (1 - abs(((x + 2.0) * 3.5) % 1 - .5) * 2)
    plat("cien2", "2A1038", [-.70 + 1.40 * i / 40 for i in range(41)], zab, lambda x: 1.352, -.8262)
    # same nazwy: te usta (mały ciemny owal i prosta kreska) rysuje aktorzy_obsada.luau.txt na kopii głowy bez ust z modelu, a sceny sprawdzają po nazwie, czy już są
    m.kosc("mowi_cicho", "", (0, W0, -.8)).kosc("neutralna", "", (0, W0, -.8))
    # rumieniec
    k = "rumieniec"
    m.kosc(k, "", (0, .55, -.8)); kotwice(m, k)
    for s in (-1, 1):
        el(k, "FF8E86", s * .585, .55, .118, .078, -.7862, n=20)
        for i in (-1, 0, 1):
            x = s * .585 + i * .062
            m.wielokat(k, [((x + a) / KR, (.55 + b) / KR, -.788 / KR) for a, b in ((-.026, -.042), (-.008, -.042), (.026, .042), (.008, .042))], "F0525E", (0, 0, -1))
    return m


if __name__ == "__main__":
    zapisz3(buzia(), "buzia_kota", wys=1.5)
