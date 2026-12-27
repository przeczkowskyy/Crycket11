# -*- coding: utf-8 -*-
"""Nine w odcinku 4, z modelu odcinka 3 (../../odc3/obsada/dziewiatka.py), wygląd bez zmian.
dziewiatka: ten sam model, a do tego ukryta czerwona koszulka drużyny z białą 9 (kości Koszulka, KoszulkaL, KoszulkaP) na finał: A.widac(g, "Koszulka", "-Kurtka"),
  i trzy nowe miny: wzruszona (aksamit znika: wielkie, szkliste oczy, brwi w górę do środka), wstyd_lewo i wstyd_prawo (odwraca wzrok, rumieniec).
dziewiatka_kopia: jego kopia do tłoku (ośmiu naraz): 21 widocznych części zamiast 63. Kości nazywają się jak u niego, więc te same pozy i A.ogony działają bez zmian; to, czego kopia nie ma, jest pomijane.
  Kości: Tulow, Klatka (z kurtką), Glowa (z uszami, szczęką i koroną), RekaL1, RekaL2 (z dłonią), NogaL1, NogaL2 (ze stopą), tak samo P, Ogony, Ogon1a … Ogon9a (cały ogon w jednym kawałku). Miny: zwykla, usmiech, zdziwiona, zamkniete.
python -B swiat/film_anime/odc4/obsada/dziewiatka4.py"""
from pomoc4 import *  # noqa: F401,F403
import dziewiatka as D  # noqa: E402
import rekwizyty  # noqa: E402
rekwizyty.NUMER.setdefault("9", "XXXXXX XXXXXX XX..XX XX..XX XXXXXX XXXXXX ....XX XXXXXX XXXXXX")
from koszulki import CZERWONA, koszulka_na  # noqa: E402

MINY_KOPII = ("zwykla", "usmiech", "zdziwiona", "zamkniete")
MINY_4 = ("wzruszona", "wstyd_lewo", "wstyd_prawo")


def oczy4(p, mina):
    if mina != "wzruszona":
        D.oczy(p, "w_" + mina.split("_")[1])
        for s in (-1, 1):  # rumieniec w kreski, na zewnątrz od pyszczka
            x, y = s * 5.7, 47.1
            p.maluj("FF9A86", p.el(x, y, 1.75, .95))
            for i in (-1, 0, 1):
                p.maluj("E8506A", p.lin([(x + i * .85 + .28, y + .5), (x + i * .85 - .28, y - .5)], .3))
        return
    for s in (-1, 1):
        x, y = s * D.OX, D.OY
        wn = lambda d: x - s * d
        obr, w = p.el(x, y, 2.35, 2.85, 2.2), p.el(x, y - .05, 2.02, 2.5, 2.2)
        p.maluj(D.OKO, obr).maluj(D.BIALY, w)
        t = lambda a, b, u=0, v=0: p.el(x + u, y + v, a, b, 2.1) & w
        p.maluj("C4670E", t(1.62, 2.1)).maluj(D.ZLOTO, t(1.42, 1.9)).maluj(D.ZLOTO_J, t(1.36, 1.8) & p.pas(y1=y - .5)).maluj(D.ZLOTO_B, t(1.0, .75, 0, -1.25))
        p.maluj(D.OKO, t(.82, 1.0, 0, .15))
        p.maluj("FFFFFF", (p.el(x - .75, y + 1.0, .72, .78) | p.el(x + .8, y - .8, .4, .42) | p.el(x - .35, y - 1.35, .2, .2)) & w)
        p.maluj("BFEAFF", w & (p.Y < y - 1.75 + .16 * np.sin(p.X * 3.2))).maluj("FFFFFF", w & (p.Y < y - 1.75 + .16 * np.sin(p.X * 3.2)) & ~(p.Y < y - 1.95 + .16 * np.sin(p.X * 3.2)))  # woda na dolnej powiece
        p.maluj(D.OKO, p.lin([(wn(2.1), y + 2.0), (wn(0), y + 2.85), (wn(-2.1), y + 1.7), (wn(-3.2), y + 1.5)], [.35, .6, .55, .15]))
        p.maluj(D.ZLOTO, p.lin([(wn(1.9), y + 4.7), (wn(-.1), y + 4.3), (wn(-2.2), y + 3.0)], [.35, .55, .2]))


def kopia():
    m = D.dziewiatka()
    k = [("Tulow", "", ["Tulow"]), ("Klatka", "Tulow", ["Klatka", "Kurtka", "KurtkaD", "KurtkaL", "KurtkaP"]), ("Glowa", "Klatka", ["Glowa", "Szczeka", "UszL", "UszP", "Korona"])]
    for s in "LP":
        k += [("Reka%s1" % s, "Klatka", ["Reka%s1" % s]), ("Reka%s2" % s, "Reka%s1" % s, ["Reka%s2" % s, "Dlon" + s, "Palce" + s]), ("Noga%s1" % s, "Tulow", ["Noga%s1" % s]), ("Noga%s2" % s, "Noga%s1" % s, ["Noga%s2" % s, "Stopa" + s])]
    k += [("Ogony", "Tulow", ["Ogony"])] + [("Ogon%da" % i, "Ogony", ["Ogon%d%s" % (i, l) for l in "abc"]) for i in range(1, 10)]
    k += [("Mina_" + n, "Glowa", ["Mina_" + n]) for n in MINY_KOPII]
    return zlep(m, k, stale=["Mina_" + n for n in MINY_KOPII])


def dziewiatka():
    m = D.dziewiatka()
    st = lambda x, y, z: (x * D.K, y * D.K, z * D.K)
    for n in MINY_4:
        m.kosc("Mina_" + n, "Glowa", st(0, D.OY, -5.9), stale=True)
        p = Plotno(.125, -8, 8, 45.5, 56)
        oczy4(p, n)
        m.naklej("Mina_" + n, p, -5.9, na="Glowa", odsun=.12)
    m.kosc("Koszulka", "Klatka", st(0, 29.0, 0)).kosc("KoszulkaL", "RekaL1", st(-6.6, 39.4, .2)).kosc("KoszulkaP", "RekaP1", st(6.6, 39.4, .2))
    T = [(22.6, 5.3, 4.3, 1.9, 0, .2), (27.0, 5.0, 4.0, 1.8, 0, .1), (30.0, 5.0, 4.0, 1.8), (34.5, 6.0, 4.4, 2.0), (38.4, 6.6, 4.5, 2.1), (40.6, 5.7, 4.0, 1.9), (42.2, 3.3, 3.1, 1.4)]
    koszulka_na(m, "Koszulka", T, 22.6, 41.0, .35, "9", 33.6, 1.05, CZERWONA, lamowka=.8, kolnierz=.8, tyl=(33.4, 1.25))
    koszulka_na(m, "KoszulkaL", [(30.6, 2.0, 2.1, .9, -7.7, .2), (34.0, 2.15, 2.25, .95, -7.4, .2), (38.6, 2.2, 2.3, 1.0, -6.9, .2), (40.8, 1.4, 1.6, .7, -6.2, .2)], 31.4, 40.4, .4, barwy=CZERWONA, lamowka=.8)
    for z in [z for z in list(m.w) if z.split("@")[0] == "KoszulkaL"]:
        q = z.replace("KoszulkaL", "KoszulkaP")
        if q not in m.w:
            m.warstwa(q)
        m.wiel[q] = [([(-x, y, c) for x, y, c in p][::-1], (-n[0], n[1], n[2]), b) for p, n, b in m.wiel[z]]
    return m


if __name__ == "__main__":
    zapisz4(dziewiatka(), "dziewiatka", kod="dziewiatka4")
    zapisz4(kopia(), "dziewiatka_kopia", kod="dziewiatka4")
