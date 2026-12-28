# -*- coding: utf-8 -*-
"""Strzały i obrony finału i wymiany ciosów (odcinek 5). python -B swiat/film_anime/odc5/obsada/strzaly5.py [id …] → pliki .luau obok. Używa ich ../aktorzy_wymiana5.luau.txt.
strz_jadeit, strz_karmazyn, strz_czlony: głowy i człony smoków z TWIN DRAGONS; strz_pociag: lokomotywa i wagon z BULLET EXPRESS. To wierne kopie danych z gry (zrodla/pojedynek/Ataki), bo rysownik filmu widzi tylko ten folder.
kos_lew: tułów SUPERNOVA LION do głowy z A.lew, wymiary przy wielkości 1 (skaluje się o.skala = wielkość głowy). Kości: Tulow, Klatka, Glowa (sam staw: tu staje A.lew), Zad, Ogon1–3, Kita, UdoL, StopaL, LapaL, DlonL i P.
kos_kapelusz: kowbojski kapelusz gołębia, staw na spodzie główki, przód −Z.
kos_kokarda: tęczowa kokarda Lady Eight, staw w węźle, przodem w −Z; kości Wezel, PetlaL, PetlaP, WstazkaL, WstazkaP."""
import math
import os
import sys
from pomoc5 import *  # noqa: F401,F403

KOR5 = os.path.abspath(os.path.join(TU5, "..", "..", "..", ".."))
Z_GRY = dict(strz_jadeit="smoki/DaneJadeitu", strz_karmazyn="smoki/DaneKarmazynu", strz_czlony="smoki/DaneCzlonow", strz_pociag="pociag/DanePociagu")
TECZA = ("FF4A5C", "FF9A2E", "FFE14A", "4EDC6A", "3CA8FF", "A45CFF")
ZL1, ZL2, ZL3, ZL4, ZL5, ZL6 = "FFEBB0", "FFD05C", "FFB430", "FF9820", "F27818", "CC561A"  # barwy lwa z gry (modele/skille/lew.py)


def z_gry(id_):
    skad = "zrodla/pojedynek/Ataki/%s.luau" % Z_GRY[id_]
    with open(os.path.join(KOR5, *skad.split("/")), encoding="utf-8") as p:
        t = p.read()
    t = "-- Kopia %s (robi ją strzaly5.py). Nie poprawiaj ręcznie.\n" % skad + t
    plik = os.path.join(os.environ.get("OBSADA_PROBA") or TU5, id_ + ".luau")
    with open(plik + ".nowy", "w", encoding="utf-8", newline="\n") as p:
        p.write(t)
    os.replace(plik + ".nowy", plik)


def futro(x, y, z):  # złoto z ciemniejszymi pręgami ognia od spodu
    h = y + 1.6 * math.sin(x * .55) * math.cos(z * .42)
    return ZL2 if h > 25.5 else ZL3 if h > 15 else ZL4 if h > 11 else ZL5


def kos_lew():
    m = Aktor(.1, wierzch=-.6, spod=1.0, bok=.18)
    m.kosc("Tulow", "", (0, 1.8, 0))
    m.kosc("Klatka", "Tulow", (0, 1.9, -.7))
    m.kosc("Glowa", "Klatka", (0, 2.45, -1.75))
    m.kosc("Zad", "Tulow", (0, 1.8, 1.0))
    m.kosc("Ogon1", "Zad", (0, 2.55, 2.55))
    m.kosc("Ogon2", "Ogon1", (0, 3.05, 3.05))
    m.kosc("Ogon3", "Ogon2", (0, 3.75, 3.25))
    m.kosc("Kita", "Ogon3", (0, 4.4, 3.1))
    m.pary(("Lapa#", "Klatka", (.72, 1.35, -1.1)), ("Dlon#", "Lapa#", (.74, .42, -1.15)), ("Udo#", "Zad", (.86, 1.75, 1.7)), ("Stopa#", "Udo#", (.92, .5, 2.0)))
    m.sciete("Tulow", futro, [(9.4, 7.0, 9.5, 3, 0, 1), (11.5, 9.2, 11.5, 4, 0, 1), (18, 10.0, 12.5, 4, 0, 1), (24, 9.0, 12, 4, 0, 1), (27.4, 6.2, 11, 3, 0, 1)], px=1.0)
    m.sciete("Klatka", futro, [(8.8, 7.0, 5.0, 3, 0, -12), (12, 9.6, 7.0, 4, 0, -12), (20, 10.4, 7.6, 4, 0, -12), (27, 9.0, 7.0, 4, 0, -12), (31, 6.0, 5.4, 3, 0, -12)], px=1.0)
    zad = [(8.6, 6.6, 5.6, 3, 0, 15.6), (10.6, 9.4, 8.6, 4, 0, 16.2), (14.6, 11.4, 11.0, 5, 0, 16.4), (21.4, 11.4, 11.2, 5, 0, 16.4), (26, 9.8, 9.6, 5, 0, 16.0), (29, 6.6, 6.8, 3.5, 0, 15.4)]
    m.sciete("Zad", futro, zad, px=1.0)
    for z, q in ((-1, "L"), (1, "P")):
        # tylna noga: wielkie udo, podudzie i łapa z palcami
        m.sciete("Udo" + q, lambda x, y, z_: ZL3 if y > 13 else ZL4, [(5.2, 2.4, 3.0, 1.4, z * 10.2, 17.6), (8, 3.3, 5.2, 2, z * 10.4, 17.2), (14, 3.9, 7.4, 2.6, z * 10.2, 16.6), (20, 3.3, 6.6, 2.6, z * 9.8, 16.2), (23.4, 2.0, 4.0, 1.6, z * 9.0, 16.0)], px=1.0)
        lapa(m, "Stopa" + q, z * 10.0, 17.4, 5.6)
        # przednia noga
        m.sciete("Lapa" + q, lambda x, y, z_: ZL3 if y > 8 else ZL4, [(3.6, 2.9, 2.9, 1.4, z * 7.6, -11.6), (9, 3.4, 3.4, 1.6, z * 7.6, -11.4), (15.4, 4.0, 4.2, 1.8, z * 7.2, -11.0), (18, 3.0, 3.2, 1.4, z * 6.8, -11.0)], px=1.0)
        lapa(m, "Dlon" + q, z * 7.6, -12.0, 4.4)
    # ogon i ognista kita: rdzeń złoty, dalej pomarańcz i malina, jak promienie grzywy
    m.rura("Ogon1", ZL3, [(0, 24.4, 24.4), (0, 27.4, 27.6), (0, 30.6, 30.6)], [1.9, 1.7, 1.5], boki=6)
    m.rura("Ogon2", ZL3, [(0, 30.2, 30.2), (0, 34, 32.0), (0, 37.8, 32.6)], [1.5, 1.4, 1.3], boki=6)
    m.rura("Ogon3", ZL4, [(0, 37.4, 32.6), (0, 41, 32.0), (0, 44.4, 30.8)], [1.3, 1.3, 1.2], boki=6)
    m.obrotowa("Kita", lambda i, j: ("F03A5E", "F03A5E", "FF7A2E", "FFB430", "FFE27A")[j], [(43.6, 1.0), (46.4, 4.0), (50, 4.6), (54, 3.2), (57.4, 1.6), (61, .05)], boki=8, x=0, z=31.0)
    for i in range(5):  # języki ognia dookoła kity
        a = 2 * math.pi * i / 5 + .3
        x, z = 3.4 * math.cos(a), 31.0 + 3.4 * math.sin(a)
        m.rura("Kita", ("FF7A2E", "F03A5E", "FF9820", "D8265A", "FFB430")[i], [(x, 46.6, z), (x * 1.75, 51.4, 31 + (z - 31) * 1.75), (x * 1.35, 56.2, 31 + (z - 31) * 1.35)], [1.7, 1.3, .06], boki=4)
    return m


def lapa(m, k, x, z, r):
    m.sciete(k, lambda x_, y, z_: ZL1 if y < 3.4 else ZL3, [(0, r * .80, r * .92, r * .34, x, z - 1.2), (1.6, r * .96, r * 1.10, r * .40, x, z - 1.4), (3.6, r * .90, r * 1.02, r * .40, x, z - 1.2), (5.4, r * .62, r * .72, r * .30, x, z - .2)], px=1.0)
    for i in (-1, 0, 1):  # trzy palce i pazury
        m.klocek(k, "FFFFFF", x + i * r * .52 - .55, x + i * r * .52 + .55, .1, 1.5, z - 1.4 - r * 1.10 - .9, z - 1.4 - r * 1.0)


def kos_kapelusz():
    K = .1
    m = Aktor(K, wierzch=-.5, spod=1.0, bok=.15)
    m.kosc("Kapelusz", "", (0, 0, 0))
    k = "Kapelusz"
    BR, BR_C, BR_J, PAS = "B87440", "8A5028", "D8965A", "E0344A"
    for z in (-1, 1):  # rondo: środek płaski, boki zadarte do góry
        for pk in ([(6.0, -.3), (9.4, 1.5), (9.0, 2.5), (6.0, .8)], [(9.1, 1.3), (10.7, 3.6), (10.0, 4.0), (8.7, 2.3)]):
            m.plyta(k, BR, [(z * a, b) for a, b in pk][::z], -7.0, 7.0)
    m.sciete(k, BR, [(-.3, 6.6, 9.4, 3.2), (.8, 6.6, 9.4, 3.2)])
    glowka = [(.7, 6.0, 6.8, 2.6), (3.4, 5.7, 6.4, 2.6), (7.6, 4.8, 5.8, 2.4), (8.8, 4.0, 5.0, 2.0)]
    m.sciete(k, BR, glowka)
    m.klocek(k, BR_C, -.7, .7, 8.5, 9.0, -4.6, 4.6)  # wgniecenie na czubku
    m.opaska(k, PAS, glowka, .8, 2.9, gr=.5)
    m.klocek(k, "FFD05C", -1.3, 1.3, .9, 3.0, -7.9, -7.2)  # klamra
    m.klocek(k, BR_J, -6.0, 6.0, .75, 1.0, -9.0, -7.4)
    return m


def kos_kokarda():
    K = .1
    m = Aktor(K, wierzch=-.4, spod=.9, bok=.12)
    m.kosc("Wezel", "", (0, 0, 0))
    m.pary(("Petla#", "Wezel", (.35, 0, 0)), ("Wstazka#", "Wezel", (.25, -.35, .1)))
    for z, q in ((-1, "L"), (1, "P")):
        for i, b in enumerate(TECZA):  # pętla: sześć pasów od węzła na zewnątrz, dwa płaty (przód i tył)
            u0, u1 = i / 6, (i + 1) / 6
            y = lambda x, u: (1 - 2 * u) * (3.0 + (x - 3) * .62)
            for z0, z1, gl in ((-2.6, -.6, 1.0), (.6, 2.6, .86)):
                pk = [(3 * 1.0, y(3, u0)), (18, y(18, u0) * gl), (20.4, y(18, u0) * .82 * gl), (20.4, y(18, u1) * .82 * gl), (18, y(18, u1) * gl), (3, y(3, u1))]
                pk = [(z * a, b_) for a, b_ in pk]
                m.plyta("Petla" + q, b, pk if z > 0 else pk[::-1], z0, z1)
            m.klocek("Petla" + q, odcien(b, 1), *sorted((z * 19.6, z * 20.6)), *sorted((y(18, u1) * .80, y(18, u0) * .80)), -.7, .7)
            # wstążka w dół, na końcu wycięta w ząbek
            a0, a1 = -3.4 + 6.8 * u0, -3.4 + 6.8 * u1
            dol = lambda a: -21 - 2.6 * abs(a) / 3.4
            pk = [(z * (1.5 + (a0 + 3.4) * .5), -3), (z * (1.5 + (a1 + 3.4) * .5), -3), (z * (9.5 + a1), dol(a1)), (z * (9.5 + a0), dol(a0))]
            m.plyta("Wstazka" + q, b, pk if z < 0 else pk[::-1], -.4, .9)
    m.sciete("Wezel", "FFF3C4", [(-4.4, 3.0, 2.8, 1.2), (-3.0, 4.0, 3.8, 1.5), (3.0, 4.0, 3.8, 1.5), (4.4, 3.0, 2.8, 1.2)])
    m.klocek("Wezel", "FFD05C", -1.0, 1.0, -4.1, 4.1, -4.3, -3.7)
    return m


MODELE = dict(kos_lew=kos_lew, kos_kapelusz=kos_kapelusz, kos_kokarda=kos_kokarda)
if __name__ == "__main__":
    for id_ in sys.argv[1:] or [*Z_GRY, *MODELE]:
        if id_ in Z_GRY:
            z_gry(id_)
        else:
            zapisz5(MODELE[id_](), id_)
        print(id_)
