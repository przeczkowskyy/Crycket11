# -*- coding: utf-8 -*-
"""Zwierzak klubowy z małych kostek (styl MIX): kapitan (Captain Corgi), darmowa nagroda za dołączenie do grupy (Katalog.KLUB, rzadkość CLUB).
Wzór własny: corgi na krótkich łapach, wielkie uszy, biała strzałka na czole, język na wierzchu, szalik w barwach klubu (fiolet i złoto) i złota opaska kapitana z literą C.

python -B modele/kostki_klub.py [--ile]     → zrodla/wspolne/Zwierzaki/Dane/kapitan.luau; --ile: trójkąty każdej kości
python -B modele/kostki_klub.py --render    → także narzedzia/mix/klub/kapitan.png: 640 × 640, przezroczyste tło, poza 3/4
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:kapitan zwierzak:lis zwierzak:panda [--bieg 1 --t 2.3]

RUCH daje nazwa kości (wspolne/Zwierzaki/init.luau): Noga, Ucho, Ogon po cztery pierwsze litery, Oczy mrugają; styl zwykły („skok”, cztery łapy), więc niczego nie trzeba tam dopisywać.
OgonSzalik: koniec szalika na piersi, OgonWiatr: drugi koniec, który powiewa z tyłu; oba falują tak jak ogon.
Pozy do obrazków w sklepie (siedzi i macha łapą) ustawia swiat/sklep_baner/ikony.py; w grze stoi zwykle.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import pary, zywa  # noqa: E402
from kostki_krol import odbij, render  # noqa: E402
from kostki_laka import para, plaskorzezba  # noqa: E402
from kostki_sekret import Sekret  # noqa: E402
from kostki_zwierzaki import LINIA, buzia  # noqa: E402
from woksele import C11, ton  # noqa: E402

CORGI = zywa("ffdc9c ffc06c f8a044 d87a30 a4562c 703a28")
CORGI_C = zywa("ffc47c fca450 e4822e bc6024 8c4426 603024")  # tył uszu i grzbiet
BIALY = zywa("ffffff fffefa fff8ee ecdcd2 c6b2b2 958490")
FIOLET_K = zywa("c494ff a064fc 7c3ce8 5e28bc 421c88 2c1458")
ZLOTO_K = zywa("fff4a8 ffe468 ffcc30 f0a020 c07424 8c5030")
JEZYK = zywa("ffb4c4 ff90a8 f8688c d44870 a03458 702848")
ROZ_UCHA = "FFB0B4"
PASZCZA = "6A2036"


def pas(i):  # szalik: szeroki fiolet, wąskie złoto
    return ZLOTO_K if i % 3 == 2 else FIOLET_K


def kapitan():
    """najniższy i najdłuższy z czworonogów: tułów nisko nad ziemią, głowa z uszami prawie tak wysoka jak reszta"""
    m = Sekret(.118)
    K = m.krok
    m.kosc("Tulow", "", (0, 6.5 * K, 2 * K)).kosc("Glowa", "Tulow", (0, 11 * K, -4 * K))
    pary(m, ("Ucho#", "Glowa", (5 * K, 20 * K, -4 * K)), ("Noga#1", "Tulow", (3.5 * K, 5 * K, -4.5 * K)), ("Noga#2", "Tulow", (3.5 * K, 5 * K, 7 * K)))
    m.kosc("Ogon", "Tulow", (0, 10 * K, 10 * K)).kosc("OgonSzalik", "Tulow", (3.5 * K, 10 * K, -8 * K)).kosc("OgonWiatr", "Tulow", (-6.4 * K, 10.5 * K, .5 * K))
    # długi, niski tułów: biały brzuch, pierś i kołnierz, puchaty zadek
    m.pudlo("Tulow", CORGI, -4, 4, 4, 11, -3, 10).pudlo("Tulow", CORGI_C, -3, 3, 11, 12, -1, 9)
    m.maluj("Tulow", BIALY, lambda x, y, z: y < 5 or z < -1 or z > 8 and y < 10)
    m.pudlo("Tulow", BIALY, -4, 4, 4, 9, -7, -3).pudlo("Tulow", BIALY, -5, 5, 5, 9, 7, 11).pudlo("Tulow", BIALY, -4, 4, 4, 8, 10, 12)
    m.maluj("Tulow", CORGI, lambda x, y, z: z > 6 and y > 8)
    # szalik: gruby zwój w pionowe pasy dookoła szyi
    def zwoj(x, y, z):
        if max(abs(x) / 7, abs(z + 3.5) / 5.5) > 1 or abs(x) > 6 and abs(z + 3.5) > 4.5:
            return None
        return pas(int((x + 12) // 2) if abs(z + 3.5) > 4.5 else int((z + 20) // 2) + 1)
    m.bryla("Tulow", zwoj, -7, 7, 9, 12, -9, 2)
    # głowa: rude czoło, biała strzałka, białe policzki
    m.pudlo("Glowa", CORGI, -6, 6, 12, 21, -9, -1).pudlo("Glowa", CORGI, -5, 5, 21, 22, -8, -2)
    m.pudlo("Glowa", BIALY, -7, 7, 12, 15, -7, -3).pudlo("Glowa", CORGI, -7, 7, 15, 17, -6, -3)
    m.maluj("Glowa", BIALY, lambda x, y, z: z < -8 and (abs(x) < 1 or y < 17 and abs(x) < 2 or y < 14) or z < -2 and y < 13 or y > 21 and abs(x) < 1 and z < -5)
    buzia(m, 17, -9, (CORGI, 4), usta=None)
    for s in (-1, 1):  # jasne plamki brwi
        m.naklejka("Glowa", "przod", s * 3 - .8, 19.6, -9, ["bb"], {"b": BIALY}, .8)
    # pysk, nos, roześmiana paszcza z językiem
    m.pudlo("Glowa", BIALY, -3, 3, 12, 15, -12, -9)
    m.klocek("Glowa", LINIA, -1.4, 1.4, 14, 15.5, -12.7, -11.4)
    m.naklejka("Glowa", "przod", -2, 13.9, -12, ["....kk....", "k...kk...k", "kk.kkkk.kk", ".kkk..kkk."], {"k": LINIA}, .4)
    m.klocek("Glowa", PASZCZA, -1.9, 1.9, 11.2, 12, -11.6, -9)
    m.klocek("Glowa", JEZYK, -1.2, 1.2, 9.3, 12.1, -12.5, -11.7)
    # wielkie uszy, lekko na boki
    plaskorzezba(m, "UchoL", ("...cc.", "..cccc", ".ccccc", ".ccccc", "cccccc", "cccccc", "cccccc", "cccccc"), {"c": CORGI}, -8, 28, -5, -3)
    m.obraz("UchoL", "przod", 2, 26, ["...rr.", "..rrr.", "..rrr.", ".rrrr.", ".rrrr.", ".rrr.."], {"r": ROZ_UCHA})
    m.maluj("UchoL", CORGI_C, lambda x, y, z: z > -4)
    # krótkie łapy: przednie białe, tylne z rudym udem
    m.pudlo("NogaL1", BIALY, -5, -2, 0, 7, -7, -4).pudlo("NogaL1", BIALY, -5, -2, 0, 1, -8, -4)
    m.pudlo("NogaL2", CORGI, -5, -2, 3, 7, 4, 9).pudlo("NogaL2", BIALY, -5, -2, 0, 3, 5, 9).pudlo("NogaL2", BIALY, -5, -2, 0, 1, 4, 9)
    for n in ("NogaL1", "NogaL2"):
        m.przesun(n, -.14, 0, -.12)
    para(m, "UchoL", "NogaL1", "NogaL2")
    m.przesun("NogaP1", .14, 0, -.12).przesun("NogaP2", .14, 0, -.12)
    m.obroc("UchoL", 0, 0, 13, (-5, 20, -4)).obroc("UchoP", 0, 0, -13, (5, 20, -4))
    # opaska kapitana na przedniej łapie bliżej patrzącego
    m.klocek("NogaL1", ZLOTO_K, -5.6, -1.6, 3, 6.4, -7.6, -3.5)
    for w in ("przod", "lewo"):
        m.naklejka("NogaL1", w, 2.3 if w == "przod" else -6.9, 6.05, -7.6 if w == "przod" else -5.6, [".kkk.", "kk..k", "kk...", "kk..k", ".kkk."], {"k": (FIOLET_K, 4)}, .53)
    # końce szalika: jeden na piersi, drugi na wietrze, oba z frędzlami
    for i, (y0, y1) in enumerate(((8.4, 10.4), (7.4, 8.4), (5.4, 7.4), (4.4, 5.4))):
        m.klocek("OgonSzalik", ZLOTO_K if i % 2 else FIOLET_K, 2.2, 5.4, y0, y1, -9.9, -8.9)
    for i in range(3):
        m.klocek("OgonSzalik", BIALY, 2.3 + 1.1 * i, 3.1 + 1.1 * i, 3.3, 4.4, -9.7, -9.1)
    a, b, dl = (-6.2, 10.4, .6), (-.62, .20, .76), 0
    for i, d in enumerate((2.6, 1.2, 2.6, 1.2, 1.6)):
        s = tuple(p + q * (dl + d / 2) for p, q in zip(a, b))
        m.skrzynka("OgonWiatr", ZLOTO_K if i % 2 else FIOLET_K, (s[0], s[1] + .35 * math.sin(dl * .7), s[2]), (b, (0, 1, 0)), (d / 2, 1.5, .5))
        dl += d
    for i in (-1, 0, 1):
        s = tuple(p + q * (dl + .6) for p, q in zip(a, b))
        m.skrzynka("OgonWiatr", BIALY, (s[0], s[1] + 1.05 * i + .2, s[2]), (b, (0, 1, 0)), (.6, .38, .32))
    # kikut ogona: puchata kulka
    m.pudlo("Ogon", CORGI, -1, 1, 9, 12, 11, 13).pudlo("Ogon", BIALY, -1, 1, 12, 13, 11, 13)
    return m.srodkuj(-1)


WSZYSTKIE = {"kapitan": kapitan}
if __name__ == "__main__":
    for n_ in WSZYSTKIE:
        m_ = WSZYSTKIE[n_]()
        print(n_, m_.zwierzak(n_, r=1.25), "trójkątów", "promień %.2f wys %.2f, najniżej %.3f" % (m_.rozmiar()[2] * .8, m_.rozmiar()[1], m_.rozmiar()[0]), "części", sum(1 for k, _, _ in m_.kosci if m_.czworokaty(k)))
        if "--render" in sys.argv:
            render(m_, os.path.join(C11, "narzedzia", "mix", "klub", n_ + ".png"), kat=-28)
        if "--ile" in sys.argv:
            print("   ", {k: 2 * len(m_.czworokaty(k)) for k, _, _ in m_.kosci})
