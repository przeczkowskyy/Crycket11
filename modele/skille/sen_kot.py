# -*- coding: utf-8 -*-
"""Strzelec Infinite Dream: bryły rudego kota gracza (model bez zmian) i piżama z banera: niebieska w złote gwiazdy, z białym puszystym kołnierzem i mankietami,
a na głowie szlafmyca z puchatym brzegiem (zostaje na niej głowa razem z uszami) i długim czubem z pomponem.
python -B modele/skille/sen_kot.py  → zrodla/pojedynek/Ataki/sen/DaneKota.luau. Zapis wspólny z ksiezyc_kot.py (przód postaci: +Z, w grze −Z).
Czub szlafmycy to trzy człony na zawiasach (kości „Peleryna1”–„3”): układa je Kot.luau, zwisają na bok, a we śnie unoszą się."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ksiezyc_kot import b, stozek, zapisz  # noqa: E402

NIEB, NIEB2, NIEB3, JASNY = "4A66DC", "3448B4", "202C7C", "7E98FF"
PUCH, PUCH2, ZLOTY, ZLOTY2 = "FBF8FF", "D6D0F2", "FFD04A", "F0A028"
PRZEMALUJ = {"Koszulka": NIEB, "Koszulka rabek": PUCH, "Rekaw": NIEB, "Spodenki": NIEB2, "Nogawka": NIEB2}
CZLONY = [(.62, .86), (.62, .64), (.50, .40)]  # człon czuba: długość, szerokość
HAK = (0, 3.98, -.16)  # zawias czuba na szczycie szlafmycy


def gwiazda(k, x, y, z, r, os_="z"):  # gwiazda z pikseli: krzyżyk i środek
    w = []
    for dx, dy, a, h in ((0, 0, 2.6, .9), (0, 0, .9, 2.6), (0, 0, 1.6, 1.6)):
        s = (r * a, r * h, .035) if os_ == "z" else (.035, r * h, r * a) if os_ == "x" else (r * a, .035, r * h)
        w.append(b(k, (x, y, z), s, ZLOTY if a > 1 else ZLOTY))
    return w


def czapka():
    K, w = "Head", []
    n = 14
    for i in range(n):  # puchaty brzeg dookoła głowy, przed uszami opada na czoło
        a = math.tau * (i + .5) / n
        x, z = .97 * math.sin(a), .90 * math.cos(a) - .04
        w.append(b(K, (x, 3.40 + .03 * (i % 2), z), (.50, (.34, .28)[i % 2], .30), PUCH if i % 2 else PUCH2, r=(0, math.degrees(a), 0)))
    w.append(b(K, (0, 3.58, -.06), (1.52, .22, 1.54), NIEB2))
    w.append(b(K, (0, 3.76, -.10), (1.16, .26, 1.30), NIEB))
    w.append(b(K, (0, 3.94, -.14), (.92, .20, .98), JASNY))
    for x, y, z, r in ((-.32, 3.78, .57, .09), (.30, 3.70, .575, .07)):
        w += gwiazda(K, x, y, z, r)
    for x, z, r in ((-.20, .12, .08), (.22, -.36, .09)):
        w += gwiazda(K, x, 4.05, z, r, "y")
    for i, (dl, sz) in enumerate(CZLONY):  # czub: coraz węższy, na przemian dwa błękity, na końcu pompon
        k, y = "Peleryna%d" % (i + 1), HAK[1] - dl / 2
        dol = CZLONY[i + 1][1] if i < 2 else .26
        w.append(dict(k="ostroslup", n="Strój", kosc=k, p=(HAK[0], y, HAK[2]), r=(180, 0, 0), s=(sz, dl + .06, sz), c=(NIEB, NIEB2, NIEB)[i], m="zwykly", gora=(dol, dol)))
        if i < 2:
            for q in (1, -1):
                w += gwiazda(k, HAK[0] + .06 * q, y + .04, HAK[2] + q * (sz + dol) / 4 + .02 * q, .075 - .015 * i)
                w += gwiazda(k, HAK[0] + q * (sz + dol) / 4 + .02 * q, y - .08, HAK[2], .07 - .015 * i, "x")
    y = HAK[1] - CZLONY[2][0] - .16
    w.append(b("Peleryna3", (0, y, HAK[2]), (.56, .44, .44), PUCH))
    w.append(b("Peleryna3", (0, y, HAK[2]), (.44, .56, .42), PUCH2))
    w.append(b("Peleryna3", (0, y, HAK[2]), (.42, .42, .56), PUCH))
    return w


def stroj():
    w, T, P = czapka(), "UpperTorso", "LowerTorso"
    n = 10
    for i in range(n):  # puszysty kołnierz
        a = math.tau * (i + .5) / n
        x, z = .92 * math.cos(a), .72 * math.sin(a)
        w.append(b(T, (x, 1.80, z), (.60, .24, .30), PUCH if i % 2 else PUCH2, r=(0, -math.degrees(math.atan2(.72 * math.cos(a), -.92 * math.sin(a))), 0)))
    w.append(b(T, (0, 1.34, .56), (.20, .84, .05), PUCH))  # plisa z guzikami
    for y in (1.60, 1.36, 1.12):
        w.append(b(T, (0, y, .60), (.12, .12, .05), ZLOTY2))
    w.append(b(T, (0, 1.66, .70), (.20, .20, .14), PUCH))  # kokardka z dwóch pomponów
    for s in (1, -1):
        w.append(b(T, (.20 * s, 1.70, .68), (.24, .16, .10), JASNY, r=(0, 0, 20 * s)))
    for x, y, r in ((.44, 1.44, .10), (-.42, 1.30, .11), (-.56, 1.62, .06), (.62, 1.14, .06)):
        w += gwiazda(T, x, y, .565, r)
    w.append(b(T, (0, 1.38, -.555), (1.44, .84, .04), NIEB))
    for x, y, r in ((0, 1.40, .17), (-.48, 1.62, .08), (.46, 1.20, .09), (-.44, 1.10, .06), (.50, 1.62, .06)):  # plecy: jedna wielka gwiazda i drobne
        w += gwiazda(T, x, y, -.585, r)
    w.append(b(P, (0, .97, 0), (1.62, .14, 1.26), PUCH))  # puszysty dół bluzy
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b(k + "UpperArm", (.87 * s, 1.52, 0), (.60, .34, .62), NIEB))
        w.append(b(k + "LowerArm", (.88 * s, 1.27, 0), (.70, .28, .72), NIEB))
        w.append(b(k + "LowerArm", (.88 * s, 1.09, 0), (.80, .15, .82), PUCH))  # szeroki mankiet
        w += gwiazda(k + "UpperArm", 1.18 * s, 1.52, .02, .085, "x")
        w += gwiazda(k + "LowerArm", .90 * s, 1.28, .375, .065)
        w.append(b(k + "LowerLeg", (.30 * s, .30, 0), (.62, .11, .64), PUCH))
        w += gwiazda(k + "UpperLeg", .32 * s, .56, .325, .07)
        w.append(b("Head", (.42 * s, 3.00, .79), (.40, .07, .05), "7A3410", r=(0, 0, -7 * s)))  # łagodne brwi
    return w


if __name__ == "__main__":
    zapisz("sen", "sen_kot.py", stroj(), PRZEMALUJ, {"Dekolt"}, CZLONY, HAK)
