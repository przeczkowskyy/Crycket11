# -*- coding: utf-8 -*-
"""kos_robopies: Robo Pup z gry (`robopies`: biały skafander, ekran zamiast twarzy ze świecącymi oczami i pyszczkiem, błękitne klapnięte uszy, pomarańczowe śruby, ogon z anteny). Do czubka głowy 4,5 studa.
python -B swiat/film_anime/odc5/obsada/robopies.py → kos_robopies.luau

KOŚCI: Tulow (staw w biodrach), Glowa, UchoL, UchoP (klapnięte; przechył − u L i + u P unosi), NogaL1, NogaL2, StopaL (przód) i P, TylL1, TylL2, StopaTL (tył) i P, Ogon1, Ogon2, DiodaPanel (na piersi), Mina_* (oczy z kratek ekranu), DiodaUsta_w, _usmiech, _mowi, _krzyczy (pyszczek z kratek; wybiera go kąt Szczeka).
Barwy oczu są jak w ciemności na końcu odcinka 4."""
from pomoc5 import *  # noqa: F401,F403

K = .09
BIEL, BIEL_C, BIEL_J, STAL, STAL_C = "F4ECF0", "C9BCE4", "FFFFFF", "8C90C4", "5E629C"
EKRAN, EKRAN_J, UCHO, UCHO_C, ZL, ZL_C = "221F42", "34305C", "68ACF4", "4484DC", "FCB82C", "D88A1C"
LED, LED_J, RUM = "4CDCFF", "D8FBFF", "FF8CB0"
MINY = ("zwykla", "w_gore", "w_dol", "w_lewo", "w_prawo", "zamkniete", "pol", "usmiech", "szok", "zacisniete", "serca")
GLOWA = [(23.6, 9.0, 6.6, 3.0, 0, -7), (25.4, 12.2, 9.0, 3.8, 0, -7), (33, 13.4, 10.0, 4.2, 0, -7), (41.2, 12.8, 9.4, 4.0, 0, -7), (44.0, 9.6, 7.0, 3.1, 0, -7), (44.8, 7.4, 5.4, 2.4, 0, -7)]
OX, OY = 5.2, 35.2
WZORY = {  # oczy z kratek 1 × 1 (prawe w kadrze jest odbiciem)
    "zwykla": ".###. *#### ##### ##### ##### .###.",
    "usmiech": "..... .###. ##### #...# #...# .....",
    "szok": ".###. ##### #...# #...# ##### .###.",
    "zacisniete": "##... .##.. ..##. ..##. .##.. ##...",
    "zamkniete": "..... ..... ..... ##### ##### .....",
    "pol": "..... ..... ##### ##### ##### .###.",
    "serca": "..... ##.## ##### ##### .###. ..#..",
}


def twarz(m, n):
    k = "Mina_" + n
    dx, dy = dict(w_gore=(0, 1), w_dol=(0, -1), w_lewo=(1, 0), w_prawo=(-1, 0)).get(n, (0, 0))
    w = WZORY.get(n, WZORY["zwykla"]).split()
    p = Plotno(.25, -10, 10, 26, 41)
    for s in (-1, 1):
        for j, rz in enumerate(w):
            for i, c in enumerate(rz):
                if c == ".":
                    continue
                q = i - 2 if n == "zwykla" or n[:2] == "w_" else -s * (i - 2)  # blik zawsze z tej samej strony, reszta w odbiciu
                x, y = s * OX + dx + q, OY + dy + 2.5 - j
                p.maluj(LED_J if c == "*" else LED if n != "serca" else "FF7CB4", p.pas(y - .44, y + .44, x - .44, x + .44))
        for i in range(2):
            p.maluj(RUM, p.pas(29.6, 30.5, s * 8.1 - .95 + i, s * 8.1 - .05 + i))
    m.naklej(k, p, 0, na="Glowa@ekran", odsun=.14)


def robopies():
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 16, 8.5)).kosc("Glowa", "Tulow", st(0, 23.4, -4.6)).kosc("DiodaPanel", "Tulow", st(0, 16, -7)).kosc("Ogon1", "Tulow", st(0, 20, 12)).kosc("Ogon2", "Ogon1", st(0, 25, 17.6))
    m.pary(("Ucho#", "Glowa", st(10.8, 42.0, -6.4)), ("Noga#1", "Tulow", st(5.6, 15.4, -3.4)), ("Noga#2", "Noga#1", st(5.8, 8.6, -2.4)), ("Stopa#", "Noga#2", st(5.8, 3.0, -3.6)),
           ("Tyl#1", "Tulow", st(5.6, 15.4, 9.4)), ("Tyl#2", "Tyl#1", st(5.8, 8.4, 8.0)), ("StopaT#", "Tyl#2", st(5.8, 3.0, 10.4)))
    m.warstwa("Glowa@ekran")

    # tułów: biały pancerz, stalowy pas, panel na piersi
    m.sciete("Tulow", lambda x, y, z: STAL if y < 11.6 else BIEL, [(9.4, 5.4, 8.0, 2.4, 0, 3.4), (11.0, 7.4, 10.2, 3.2, 0, 3.4), (18.4, 7.8, 10.6, 3.4, 0, 3.4), (21.0, 6.0, 8.6, 2.6, 0, 3.4)])
    m.sciete("Tulow", STAL_C, [(20.4, 5.4, 4.6, 2.0, 0, -4.4), (24.2, 5.8, 5.0, 2.2, 0, -4.8)])
    m.sciete("Tulow", BIEL_J, [(12.0, 3.6, .8, .7, 0, -7.0), (12.8, 4.4, 1.0, 1.0, 0, -7.2), (18.4, 4.4, 1.0, 1.0, 0, -7.2), (19.2, 3.6, .8, .7, 0, -7.0)])
    m.klocek("DiodaPanel", LED, -3.2, 3.2, 13.6, 17.6, -8.5, -8.0)
    for s in (-1, 1):
        m.kloc("Tulow", ZL, (s * 7.9, 15.6, 9.0), (.9, 2.6, 2.6)).kloc("Tulow", ZL_C, (s * 8.2, 15.6, 9.0), (.8, .7, 2.0))

    # głowa: kostka z zaokrąglonym ekranem, dwa białe guzki, pomarańczowe śruby po bokach
    m.sciete("Glowa", BIEL, GLOWA)
    m.sciete("Glowa", BIEL_J, [(25.0, 8.8, 1.2, 2.2, 0, -16.2), (26.4, 11.0, 1.5, 3.0, 0, -16.3), (40.2, 11.0, 1.5, 3.0, 0, -16.3), (41.6, 8.8, 1.2, 2.2, 0, -16.1)])
    m.sciete("Glowa@ekran", lambda x, y, z: EKRAN_J if (x + .6 * y) % 23 < 5 and y > 33 else EKRAN, [(26.4, 8.0, .8, 2.0, 0, -17.2), (27.6, 9.8, .9, 2.8, 0, -17.3), (39.2, 9.8, .9, 2.8, 0, -17.3), (40.4, 8.0, .8, 2.0, 0, -17.2)])
    for s in (-1, 1):
        m.sciete("Glowa", BIEL, [(43.4, 2.8, 3.4, 1.1, s * 5.0, -7), (45.6, 3.2, 3.8, 1.3, s * 5.0, -7), (48.4, 2.8, 3.2, 1.1, s * 5.2, -7), (49.2, 1.8, 2.2, .7, s * 5.2, -7)])
        m.kloc("Glowa", ZL, (s * 13.7, 32.2, -6.6), (1.8, 6.8, 6.8)).kloc("Glowa", ZL_C, (s * 14.5, 32.2, -6.6), (1.2, 4.4, 4.4)).kloc("Glowa", STAL_C, (s * 15.0, 32.2, -6.6), (.8, 1.0, 3.4))
    # klapnięte uszy: dwa człony z kostek
    m.sciete("UchoL", UCHO, [(40.0, 2.6, 4.0, 1.2, -13.2, -6.4), (41.4, 3.6, 4.8, 1.6, -13.0, -6.4), (43.6, 3.4, 4.4, 1.5, -12.0, -6.4), (44.6, 2.2, 3.2, 1.0, -11.4, -6.4)])
    m.sciete("UchoL", lambda x, y, z: UCHO_C if y < 30.4 else UCHO, [(28.2, 1.7, 3.0, .9, -17.2, -6.4), (29.6, 2.6, 4.2, 1.3, -17.0, -6.4), (37.4, 2.9, 4.8, 1.4, -15.9, -6.4), (41.4, 2.3, 4.2, 1.1, -14.4, -6.4)])
    # nogi: białe tuleje, stalowe stopy
    m.sciete("NogaL1", BIEL, [(7.6, 2.8, 2.9, 1.0, -5.8, -2.5), (11, 3.3, 3.5, 1.2, -5.8, -2.9), (16.4, 3.4, 4.0, 1.3, -5.6, -3.4), (18.0, 2.4, 3.0, .9, -5.4, -3.4)])
    m.sciete("TylL1", BIEL, [(7.4, 2.8, 3.1, 1.0, -5.8, 8.1), (11, 3.4, 4.3, 1.4, -5.8, 9.0), (16.4, 3.5, 4.8, 1.5, -5.6, 9.4), (18.0, 2.4, 3.6, 1.0, -5.4, 9.4)])
    for k2, st_, z, B in (("NogaL2", "StopaL", -3.8, [(2.2, 2.3, 2.4, .8, -5.8, -3.6), (5.6, 2.3, 2.4, .8, -5.8, -3.2), (9.0, 2.8, 2.9, 1.0, -5.8, -2.4)]), ("TylL2", "StopaTL", 10.2, [(2.2, 2.3, 2.4, .8, -5.8, 10.4), (5.6, 2.3, 2.4, .8, -5.8, 9.4), (8.8, 2.8, 3.1, 1.0, -5.8, 8.0)])):
        m.sciete(k2, STAL, B)
        m.opaska(k2, STAL_C, B, 4.6, 5.8, .35)
        m.sciete(st_, lambda x, y, c: STAL_C if y < .7 else BIEL, [(0, 3.0, 3.8, 1.1, -5.8, z - .8), (.7, 3.5, 4.3, 1.4, -5.8, z - .9), (2.6, 3.3, 3.9, 1.3, -5.8, z - .6), (3.7, 2.4, 2.9, .9, -5.8, z - .1)])
    m.odbij("UchoL", "NogaL1", "NogaL2", "StopaL", "TylL1", "TylL2", "StopaTL")
    # ogon: antena z błękitną kostką
    m.rura("Ogon1", STAL_C, [(0, 19.4, 11.6), (0, 21.6, 15.0), (0, 25.2, 17.8)], [(1.1, 1.1)] * 3, ksztalt=KS, gora=(1, 0, 0))
    m.rura("Ogon2", STAL, [(0, 24.6, 17.6), (0, 33.4, 19.0)], [(.95, .95), (.85, .85)], ksztalt=KS, gora=(1, 0, 0))
    m.sciete("Ogon2", UCHO, [(32.0, 2.0, 2.0, .7, 0, 19.0), (32.9, 2.9, 2.9, 1.0, 0, 19.0), (36.8, 2.9, 2.9, 1.0, 0, 19.2), (37.7, 2.0, 2.0, .7, 0, 19.2)])

    for q in MINY:
        m.kosc("Mina_" + q, "Glowa", st(0, OY, -18.2), stale=True)
        twarz(m, q)
    for n, w in {"w": "...##... ...##... #..##..# .##..##.", "usmiech": "#......# ##....## .######. ..####..", "mowi": "........ ..####.. ..####.. ...##...", "krzyczy": "..####.. .######. .######. ..####.."}.items():
        k = "DiodaUsta_" + n
        m.kosc(k, "Glowa", st(0, 30.4, -18.2), stale=True)
        p = Plotno(.25, -5, 5, 27, 34)
        for j, rz in enumerate(w.split()):
            for i, c in enumerate(rz):
                if c == "#":
                    x, y = (i - 3.5) * .85, 31.6 - j * .85
                    p.maluj(LED, p.pas(y - .4, y + .4, x - .4, x + .4))
        m.naklej(k, p, 0, na="Glowa@ekran", odsun=.14)
    return m


if __name__ == "__main__":
    zapisz5(robopies(), "kos_robopies", wys=4.5, kod="robopies")
