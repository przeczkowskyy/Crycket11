# -*- coding: utf-8 -*-
"""Twin Dragons z kostek: jadeitowy i karmazynowy smok. Głowy z ruchomą żuchwą, świecącymi oczami, złotymi rogami i grzywą; człony cielska, łapy i pędzel ogona.
python -B modele/skille/smoki.py  → zrodla/pojedynek/Ataki/smoki/{DaneJadeitu,DaneKarmazynu,DaneCzlonow}.luau
Przód wszystkiego to −Z, grzbiet +Y. Głowa: zero w środku karku. Człon: zero w osi cielska."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "smoki")
# od światła do cienia: 0 grzywa, 1 połysk, 2 łuska, 3 bok, 4 cień, 5 najciemniejszy; brzuch: jasny i ciemny pasek
JAD = dict(t=("C6FFE2", "6CF0B4", "2ED394", "14A878", "0C7C62", "0A5450"), b=("FFF3B4", "F4CE62"), oko=("FFFBD0", "FFE14A", "FFB02E"))
KAR = dict(t=("FFC2A0", "FF7A5A", "F43C40", "CC1E3A", "980F36", "640A30"), b=("FFE9A6", "FFB446"), oko=("FFFBD0", "FFE14A", "FFB02E"))
ZL, ZL2, ZL3 = "FFE27A", "FFC034", "D88A1E"
PASZCZA, JEZYK, KIEL, CIEMNY = "7E1236", "FF6078", "FFF8E4", "22101E"


def glowa(S, nazwa):
    K = .30
    m = Woksele(K, brzeg=0)
    m.kosc("Glowa", "", (0, 0, 0)).kosc("Oczy", "Glowa", (0, 0, 0), neon=True).kosc("Zuchwa", "Glowa", (0, 0, 1 * K))
    T, B = S["t"], S["b"]
    G, Z = "Glowa", "Zuchwa"

    def p(barwa, x0, x1, *r, k=G):  # po obu stronach naraz
        m.pudlo(k, barwa, x0, x1, *r).pudlo(k, barwa, -x1, -x0, *r)
    # czaszka i długi pysk z grubym nosem
    for z, hw, y0, y1 in [(-13, 3, 1, 4), (-12, 4, 0, 5), (-11, 4, 0, 5), (-10, 3, 0, 4), (-9, 3, 0, 4), (-8, 3, 0, 4), (-7, 4, 0, 4), (-6, 4, 0, 5), (-5, 4, 0, 6),
                          (-4, 5, -1, 7), (-3, 5, -1, 7), (-2, 5, -1, 8), (-1, 5, -2, 8), (0, 5, -3, 8), (1, 5, -4, 7), (2, 5, -4, 7), (3, 4, -4, 6), (4, 4, -4, 5)]:
        m.pudlo(G, T[2], -hw, hw, y0, y1, z, z + 1)
        if hw > 3:
            for x in (-hw, hw - 1):
                m.usun(G, x, x + 1, y1 - 1, y1, z, z + 1)
    m.maluj(G, T[3], lambda x, y, z: y < 1.9 and z > -5)
    m.maluj(G, T[1], lambda x, y, z: abs(x) < 1.1 and y > 3 and z < -1)
    m.maluj(G, B[0], lambda x, y, z: y < 1 and z < -4)  # jasna górna warga
    m.maluj(G, PASZCZA, lambda x, y, z: y < 1 and abs(x) < 2 and -12 < z < 2)
    p(T[1], 1, 4, 5, 6, -13, -10)  # nozdrza
    p(CIEMNY, 2, 3, 3, 4, -13, -12)
    p(T[0], 3, 5, 4, 5, -13, -11)
    # łuki brwiowe: schodzą ku nosowi, więc mina jest groźna
    p(T[0], 2, 5, 6, 7, -6, -4)
    p(T[0], 3, 6, 7, 8, -4, -1)
    p(T[1], 4, 7, 8, 9, -2, 2)
    # oko: wielkie, świecące, z pionową źrenicą; widać je z boku i z przodu
    for z in (-4, -3, -2, -1):
        for y in (4, 5):
            for s in (4, -5):
                m.usun(G, s, s + 1, y, y + 1, z, z + 1)
                m.pudlo("Oczy", S["oko"][0 if z == -2 else 1 if y == 5 else 2], s, s + 1, y, y + 1, z, z + 1)
    for s in (4, -5):
        m.usun("Oczy", s, s + 1, 4, 6, -3, -2)
        m.pudlo(G, CIEMNY, s, s + 1, 4, 6, -3, -2)
    # grzywa: kępy za policzkami, coraz jaśniejsze ku końcom
    for y, z, dl, x in [(5, 1, 6, 5), (2, 0, 8, 5), (-1, 1, 8, 5), (-4, 0, 6, 4), (7, 2, 6, 3)]:
        for i in range(dl):
            g = 2 if i < dl - 3 else 1
            q = x + (i + 1) // 3
            p(T[2] if i < 2 else T[1] if i < dl - 2 else T[0], q - 1, q + 1, y + i // 4, y + i // 4 + g, z + i, z + i + 1)
    for z, h in [(-3, 1), (-1, 2), (1, 3), (3, 3)]:  # grzebień na środku
        m.pudlo(G, T[1], -1, 1, 5, 7 + h, z, z + 2)
        m.pudlo(G, T[0], -1, 1, 7 + h, 8 + h, z + 1, z + 3)
    # złote rogi: do tyłu i w górę, z odnogą
    for i, (x, y, z) in enumerate([(2, 8, 1), (2, 9, 2), (3, 10, 4), (3, 11, 6), (4, 12, 8), (4, 13, 10), (5, 14, 12)]):
        p(ZL3 if i < 1 else ZL2 if i < 4 else ZL, x, x + 2, y, y + 2, z, z + 3)
    p(ZL, 5, 6, 16, 18, 14, 16)
    for i, (x, y, z) in enumerate([(4, 12, 5), (5, 13, 5), (5, 14, 6)]):
        p(ZL2 if i < 2 else ZL, x, x + 1, y, y + 2, z, z + 1)
    # kły
    for z, dl in [(-12, 3), (-10, 1), (-8, 2), (-6, 1)]:
        p(KIEL, 2, 3, -dl, 0, z, z + 1)
    for z in range(-11, 2):  # żuchwa
        hw = 3 if z < -5 else 4
        m.pudlo(Z, B[0] if z % 2 else B[1], -hw, hw, -4 if z > -11 else -3, -2, z, z + 1)
        m.pudlo(Z, T[3], -hw, -hw + 1, -3, -1 if z > -5 else -2, z, z + 1).pudlo(Z, T[3], hw - 1, hw, -3, -1 if z > -5 else -2, z, z + 1)
    m.maluj(Z, PASZCZA, lambda x, y, z: abs(x) < 2 and y > -3 and z > -10)
    m.pudlo(Z, JEZYK, -1, 1, -2, -1, -9, -1).pudlo(Z, JEZYK, -1, 1, -1, 0, -9, -7)
    p(KIEL, 2, 3, -2, 0, -11, -10, k=Z)
    p(KIEL, 2, 3, -2, -1, -8, -7, k=Z)
    m.pudlo(Z, T[1], -2, 2, -6, -4, -9, -6).pudlo(Z, T[0], -1, 1, -8, -6, -8, -5).pudlo(Z, T[0], -1, 1, -9, -8, -6, -4)  # broda
    p(T[0], 3, 5, -5, -3, -4, -2, k=Z)
    p(T[0], 4, 5, -6, -4, -2, 1, k=Z)
    print(nazwa, "trojkatow", m.model("", plik=os.path.join(CEL, nazwa + ".luau")))


def czlony():
    c = Woksele(.30, brzeg=0)
    for L, S in (("J", JAD), ("K", KAR)):
        T, B = S["t"], S["b"]
        for r in "AB":
            n = L + r
            c.kosc(n)

            def barwa(x, y, z, a=r == "A"):
                if abs(x) > 3 and abs(y) > 3 or abs(x) + abs(y) > 6.2:
                    return None
                if y < -2 and abs(x) < 3:
                    return B[0] if a else B[1]
                if y < -1:
                    return T[4]
                if y > 2:
                    return T[2] if a else T[3]
                if a and 0 < y < 2 and -1 < z < 1:
                    return T[1]  # błysk łuski
                return T[2] if (a and y > -1) else T[3]
            c.bryla(n, barwa, -4, 4, -4, 4, -2, 2)
            if r == "A":  # grzebień jak płomień, zagięty do tyłu
                c.pudlo(n, T[1], -1, 1, 4, 5, -2, 2).pudlo(n, T[1], -1, 1, 5, 6, -1, 3).pudlo(n, T[0], -1, 1, 6, 7, 1, 4).pudlo(n, T[0], -1, 0, 7, 8, 3, 5)
        n = L + "O"  # pędzel na końcu ogona; zero tam, gdzie się zaczyna
        c.kosc(n)
        for z, w, h, t in [(0, 1, 1, 2), (1, 2, 2, 1), (2, 2, 3, 1), (3, 3, 3, 1), (4, 2, 4, 0), (5, 2, 3, 0), (6, 1, 3, 0), (7, 1, 2, 0)]:
            c.pudlo(n, T[t], -w, w, -h, h, z, z + 1)
        c.pudlo(n, T[0], -1, 1, 3, 5, 5, 8).pudlo(n, T[0], -1, 1, -5, -3, 5, 8).pudlo(n, T[0], -1, 1, -1, 1, 8, 10)
        n = L + "L"  # łapa ze złotymi pazurami: zero w barku, zwisa w dół i sięga do przodu
        c.kosc(n)
        c.pudlo(n, T[2], -1, 2, -3, 2, -1, 3).pudlo(n, T[3], 0, 2, -6, -3, 0, 2).pudlo(n, T[2], -1, 3, -8, -6, -3, 1)
        c.pudlo(n, T[0], 0, 1, -4, -2, 2, 5)
        for x in (-1, 0.5, 2):
            x = int(math.floor(x))
            c.pudlo(n, ZL2, x, x + 1, -8, -7, -5, -3).pudlo(n, ZL, x, x + 1, -9, -8, -5, -4)
    c.model("", plik=os.path.join(CEL, "DaneCzlonow.luau"))
    print({n: 2 * len(c.czworokaty(n)) for n, _, _ in c.kosci})


if __name__ == "__main__":
    glowa(JAD, "DaneJadeitu")
    glowa(KAR, "DaneKarmazynu")
    czlony()
