# -*- coding: utf-8 -*-
"""Swetry w paski galaktyki, które Lady Eight zrobiła na drutach ze strzału kotka: pisklak, mama, goryl i golab to modele z odcinka 1 z dołożonymi kośćmi Sweter (tułów) i SweterL, SweterP (rękawy na Skrz#1 albo Reka#1);
sweter_kota to nakładka na naszego kotka i kibica (sam model kotka bez zmian): kości nazywają się jak u kotka (UpperTorso, LeftUpperArm, RightUpperArm), więc każda część dostaje CFrame tej samej kości kotka.
Tata i pajęczyca mają swetry w swoich plikach. Krój i paski: pomoc2.sweter.
python -B swiat/film_anime/odc2/obsada/swetry.py [id …] → pisklak.luau, mama.luau, goryl.luau, golab.luau, sweter_kota.luau
Sweter widać dopiero po o.widac = A.widac(g, "Sweter")."""
from pomoc2 import *  # noqa: F401,F403
import golab as G, goryl as R, mama as M, pisklak as P  # noqa: E402


def pisklak():
    m = P.pisklak()
    m.kosc("Sweter", "Tulow", (0, .4, 0)).pary(("Sweter#", "Skrz#1", (.46, .94, 0)))
    sweter(m, "Sweter", [(1.7, 3.6, 3.2, 1.5), (2.9, 5.7, 5.0, 2.2), (4.8, 6.9, 6.0, 2.7), (7.4, 6.9, 6.0, 2.7), (10.4, 6.0, 5.3, 2.4), (13.8, 4.9, 4.3, 1.9)], 2.7, 11.6, .55, .74, serce=(0, 7.6))
    sweter(m, "SweterL", [(6.3, .9, 1.7, .6, -6.7, 0), (7.1, 1.3, 2.3, .85, -6.7, 0), (9.6, 1.4, 2.45, .9, -6.7, 0), (11.7, 1.2, 2.0, .75, -6.5, 0), (12.7, .7, 1.1, .45, -6.2, 0)], 8.6, 12.2, .4, .62)
    m.obroc("SweterL", (0, 0, -22), (-5.8, 11.8, 0))
    return m.odbij("SweterL")


def mama():
    m = M.mama()
    T = [(1.8, 3.8, 3.5, 1.6), (3.2, 6.0, 5.4, 2.4), (6.8, 7.3, 6.4, 2.9), (11.0, 7.4, 6.5, 2.9), (16.0, 6.6, 5.8, 2.6), (20.5, 6.1, 5.3, 2.4), (24.0, 5.9, 4.9, 2.3), (27.6, 4.5, 4.1, 1.8)]
    m.kosc("Sweter", "Tulow", (0, .55, 0)).pary(("Sweter#", "Skrz#1", (.58, 2.18, 0)))
    sweter(m, "Sweter", T, 4.4, 23.2, .6, 1.0, serce=(0, 14.5))
    golf(m, "Sweter", T, 22.6, 26.0, 1.1)
    sweter(m, "SweterL", [(14.2, .9, 1.9, .6, -7.3, 0), (15.6, 1.25, 2.5, .85, -7.3, 0), (19.5, 1.4, 2.7, .95, -7.2, 0), (22.8, 1.5, 2.5, 1.0, -6.7, 0), (25.0, 1.2, 1.8, .75, -6.0, 0), (26.0, .7, 1.0, .4, -5.4, 0)], 18.4, 25.2, .45, .85)
    m.obroc("SweterL", (0, 0, -10.5), (-6.44, 24.2, 0))
    return m.odbij("SweterL")


def golab():
    m = G.golab()
    BL = [(12.6, 6.9, 6.7, 2.9, 0, .3), (13.2, 7.4, 7.2, 3.1, 0, .3), (15.0, 7.4, 7.2, 3.1, 0, .1), (17.4, 7.3, 8.1, 3.1, 0, -1.1), (19.4, 7.6, 8.7, 3.4, 0, -1.8), (21.8, 7.8, 8.8, 3.5, 0, -2.1), (24.4, 7.2, 8.1, 3.2, 0, -1.6), (27, 5.7, 6.1, 2.6, 0, -.6)]
    m.kosc("Sweter", "Klatka", (0, 1.45, 0)).pary(("Sweter#", "Skrz#1", (.62, 2.02, 0)))
    sweter(m, "Sweter", BL, 11.9, 25.6, 1.15, 1.0, serce=(2.7, 22.6), sk_serca=.72)  # serduszko z boku, bo na środku wisi gwizdek
    sweter(m, "SweterL", [(15.4, 1.6, 1.8, .7, -7.3, 0), (16.6, 2.05, 2.4, .85, -7.3, 0), (21, 2.35, 2.8, 1.0, -7.3, 0), (24, 2.35, 2.8, 1.0, -7.2, 0), (25.9, 1.6, 2.0, .8, -6.4, 0)], 16.4, 25.2, .5, .85)
    return m.odbij("SweterL")


def goryl():
    m = R.goryl()
    T = [(20.8, 12.0, 10.2, 4.0, 0, .2), (24, 12.8, 11.4, 4.2, 0, -.2), (29, 13.4, 12.0, 4.4, 0, -.4), (34, 15.4, 12.6, 4.8, 0, -.5), (38, 18.0, 13.0, 5.2, 0, -.3), (42.4, 19.0, 12.6, 5.2, 0, -.2), (46.6, 16.2, 11.0, 4.6, 0, .9), (50.4, 10.6, 8.4, 3.6, 0, 1.8)]
    m.kosc("Sweter", "Klatka", (0, 3.4, .1)).pary(("Sweter#", "Reka#1", (2.45, 5.35, 0)))
    sweter(m, "Sweter", T, 20.4, 49.2, .1, 1.9, serce=(0, 35.6), px=.5)
    golf(m, "Sweter", [(47.8, 9.6, 7.6, 3.3, 0, 1.3), (52, 9.0, 7.0, 3.1, 0, 1.3)], 47.8, 52, 1.2, 1.7)
    X = -19.6
    sweter(m, "SweterL", [(26.0, 4.2, 4.4, 1.6, X, 0), (28.6, 5.4, 5.6, 2.0, X, 0), (33.5, 6.2, 6.3, 2.3, X, 0), (37.5, 7.4, 7.4, 2.8, X, 0), (42.6, 8.4, 8.3, 3.2, X, 0), (47.0, 7.2, 7.2, 2.8, X + .5, 0), (49.8, 4.2, 4.6, 1.8, X + 1.4, 0)], 36.9, 48.4, 1.0, 1.7, px=.5)
    return m.odbij("SweterL")


def sweter_kota():
    m = Aktor(.05, wierzch=-.55, spod=.9, bok=.12)  # miara kotka przed skalą 1,6 (Postac.SKALA)
    m.kosc("UpperTorso", "", (0, 1.0, 0)).kosc("LeftUpperArm", "UpperTorso", (-.86, 1.71, 0)).kosc("RightUpperArm", "UpperTorso", (.86, 1.71, 0))
    sweter(m, "UpperTorso", [(16.4, 15.9, 13.7, 3.6), (22, 16.2, 13.9, 3.8), (33, 15.6, 13.4, 3.6)], 16.4, 32.4, .5, 1.7, serce=(0, 22.9))
    X = -18.2
    sweter(m, "LeftUpperArm", [(27.0, 7.6, 7.4, 2.6, X, 0), (31.0, 8.0, 7.8, 2.8, X, 0), (35.6, 7.6, 7.4, 2.8, X, 0), (37.8, 5.0, 5.0, 2.0, X + .6, 0)], 27.4, 37.0, .5, 1.4)
    k2 = "RightUpperArm"
    for z in [z for z in list(m.w) if z.split("@")[0] == "LeftUpperArm"]:
        m.wiel[z.replace("LeftUpperArm", k2)] = [([(-x, y, q) for x, y, q in p][::-1], (-n[0], n[1], n[2]), b) for p, n, b in m.wiel[z]]
    return m


if __name__ == "__main__":
    for k in sys.argv[1:] or ("pisklak", "mama", "goryl", "golab", "sweter_kota"):
        zapisz2(globals()[k](), k, kod="swetry")
