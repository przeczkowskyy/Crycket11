# -*- coding: utf-8 -*-
"""Strzelec Mecha Meow: bryły rudego kota gracza (model bez zmian) i strój pilota z banera: pomarańczowy kombinezon, ciemne szelki ze stalowymi klamrami,
złote skrzydełka na piersi, czarno-złote mankiety i gogle z błękitnymi szkłami na czole.
python -B modele/skille/mech_kot.py  → zrodla/pojedynek/Ataki/mech/DaneKota.luau. Zapis: pociag_kot.zapisz (przód postaci: +Z, w grze −Z).
Gogle („Korona”) to osobna kość: podskakują, a po porażce zsuwają się na bok."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pociag_kot import b, zapisz  # noqa: E402

POM, POM2, CIEM, CIEM2, STAL, ZLOTY = "F2701C", "C24A14", "3A3558", "221D3C", "D9DAEA", "FFC22E"
SZKLO, SZKLO2, BIEL = "3EC6F4", "BDF3FF", "FFFFFF"
PRZEMALUJ = {"Koszulka": POM, "Koszulka rabek": POM2, "Rekaw": POM, "Spodenki": POM, "Nogawka": POM2}
BEZ = {"Dekolt"}


def gogle():
    K, w = "Korona", []
    w.append(b(K, (0, 3.42, .02), (1.62, .20, 1.56), CIEM, r=(-6, 0, 0), f=.03))  # pasek dookoła głowy
    w.append(b(K, (0, 3.50, .84), (.22, .12, .16), CIEM2))
    for s in (1, -1):
        w.append(b(K, (.39 * s, 3.50, .88), (.64, .46, .20), STAL, r=(-14, 0, -4 * s), f=.09))
        w.append(b(K, (.39 * s, 3.50, .96), (.48, .32, .12), SZKLO, r=(-14, 0, -4 * s), f=.05))
        w.append(b(K, (.30 * s + .02, 3.55, 1.02), (.10, .20, .04), SZKLO2, r=(-14, 0, -28)))
        w.append(b(K, (.80 * s, 3.43, .30), (.07, .24, .22), STAL, f=.02))
    return w


def stroj():
    w = gogle()
    U = "UpperTorso"
    w.append(b(U, (0, 1.93, .10), (1.00, .16, .92), POM2, f=.05))  # kołnierz
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b(U, (.46 * s, 1.56, .545), (.17, .74, .07), CIEM, f=.02))  # szelki z klamrami, z tyłu też
        w.append(b(U, (.46 * s, 1.56, -.545), (.17, .74, .07), CIEM, r=(0, 0, 10 * s), f=.02))
        w.append(b(U, (.46 * s, 1.40, .59), (.25, .20, .06), STAL, f=.02))
        w.append(b(U, (.46 * s, 1.40, .625), (.12, .09, .04), CIEM2))
        w.append(b(U, (.17 * s, 1.63, .575), (.24, .08, .05), ZLOTY, r=(0, 0, 14 * s)))  # skrzydełka
        w.append(b(U, (.14 * s, 1.56, .575), (.16, .06, .05), ZLOTY, r=(0, 0, 14 * s)))
        for y, h, c in ((1.24, .16, CIEM2), (1.11, .07, ZLOTY)):
            w.append(b(k + "LowerArm", (.86 * s, y, 0), (.58, h, .58), c))
        w.append(b(U, (.70 * s, 1.84, .02), (.34, .10, .58), POM2, f=.03))
        w.append(b(k + "UpperLeg", (.30 * s, .49, 0), (.62, .07, .64), CIEM))
        w.append(b("Head", (.42 * s, 3.02, .79), (.42, .09, .05), "7A3410", r=(0, 0, 15 * s)))
    w.append(b(U, (0, 1.62, .585), (.13, .17, .06), BIEL, f=.02))
    w.append(b("LowerTorso", (0, 1.02, 0), (1.53, .15, 1.18), CIEM, f=.02))
    w.append(b("LowerTorso", (0, 1.02, .60), (.30, .20, .06), ZLOTY, f=.02))
    return w


if __name__ == "__main__":
    zapisz("mech", stroj(), [("Korona", "Head")], PRZEMALUJ, BEZ, "Korona to gogle pilota.")
