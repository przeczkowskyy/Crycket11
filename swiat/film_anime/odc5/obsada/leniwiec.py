# -*- coding: utf-8 -*-
"""kos_leniwiec: Chrono Sloth z gry (`leniwiec`: granatowe futro, biała twarz z ciemnymi pasami, senne bursztynowe oczy, szlafmyca z pomponem, wielki złoty zegar na brzuchu, trzy zębatki). Od stóp do czapki 6,8 studa, oczy na 5,2.
python -B swiat/film_anime/odc5/obsada/leniwiec.py → kos_leniwiec.luau

KOŚCI: Tulow, Zegar (obręcz), Tarcza, DiodaTarcza (ta sama tarcza świecąca), WskG, WskM (stoją na dwunastej, przechył + kręci zgodnie z zegarem), Glowa, Szczeka, Czapka, Pompon, RekaL1, RekaL2, DlonL, PazuryL (łapy leżą na obręczy) i P, NogaL1, StopaL i P, Orbita (lewo–prawo), Zebatka1…3 (przechył).
Oczy: OkoTlo (bursztyn), Mina_zwykla (źrenice, można je przesuwać), OkoPow0…OkoPow8 (powieki: 0 zamknięte, 8 otwarte). Dobiera je A.lalka z ../aktorzy_obsada5.luau.txt (o.powieki = 0–1)."""
from pomoc5 import *  # noqa: F401,F403

K = .12
FUTRO, FUTRO_C, FUTRO_J, MASKA_B, MASKA_C = "5C74DC", "3C4C9C", "7C94F0", "F2F6FF", "CDD6F6"
MECH, CZAPKA, CZAPKA_C, PAZUR = "68ECC8", "9458EC", "7440CC", "F8E4B8"
ZL, ZL_C, ZL_J, GRANAT = "FFC93A", "E89A1E", "FFE57E", "2C3470"
CIEMNY, OKO, BURSZTYN, BURSZTYN_J, POWIEKA = "2A2050", "24123C", "FFB62E", "FFDC6E", "5468C4"
USTA, JEZYK, ROZ = "5E1236", "FF7F9C", "FF9CC4"
SRODEK = (0, 20.6)  # środek zegara
MINY = ("zwykla", "zamkniete", "usmiech", "szok", "zdziwiona")
OX, OY = 4.5, 43.6
GLOWA = [(35.0, 7.4, 5.6, 2.6, 0, -.6), (36.8, 10.2, 8.0, 3.6, 0, -.7), (41.2, 11.4, 8.9, 4.0, 0, -.7), (46.5, 11.0, 8.6, 3.9, 0, -.7), (49.6, 9.4, 7.4, 3.3, 0, -.7)]
MASKA = [(36.0, 5.4, 1.5, 1.4, 0, -8.9), (37.4, 7.9, 1.9, 1.8, 0, -8.9), (41.6, 9.1, 2.1, 2.0, 0, -8.9), (46.2, 8.7, 2.0, 1.9, 0, -8.9), (48.2, 6.8, 1.6, 1.5, 0, -8.7)]


def oko(p, s):
    return p.el(s * OX, OY, 2.95, 2.6, 2.7)


def zebatka(m, k, s, r, barwa, ciemna):
    walec_z(m, k, ciemna, s[:2], r, s[2] - .8, s[2] + .8, 16, barwa, barwa, r0=r * .42)
    for i in range(8):
        a = math.pi * i / 4
        m.kloc(k, barwa, (s[0] + (r + .55) * math.sin(a), s[1] + (r + .55) * math.cos(a), s[2]), (1.5, 1.7, 1.6), (0, 0, -math.degrees(a)))


def leniwiec():
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 9, 3)).kosc("Zegar", "Tulow", st(*SRODEK, -5)).kosc("Tarcza", "Zegar", st(*SRODEK, -7)).kosc("DiodaTarcza", "Zegar", st(*SRODEK, -7))
    m.kosc("WskG", "Zegar", st(*SRODEK, -8)).kosc("WskM", "Zegar", st(*SRODEK, -8.6))
    m.kosc("Glowa", "Tulow", st(0, 35, 1.5)).kosc("Szczeka", "Glowa", st(0, 38.0, -8.0)).kosc("Czapka", "Glowa", st(-4.5, 55.4, 0)).kosc("Pompon", "Czapka", st(-15.4, 47.4, 0))
    m.kosc("Orbita", "Tulow", st(0, 22, 3))
    m.pary(("Reka#1", "Tulow", st(12.2, 31.0, 2)), ("Reka#2", "Reka#1", st(20.0, 24.2, -.8)), ("Dlon#", "Reka#2", st(15.0, 25.6, -10.2)), ("Pazury#", "Dlon#", st(12.6, 26.0, -11.6)), ("Noga#1", "Tulow", st(6.4, 9.0, 3)), ("Stopa#", "Noga#1", st(6.4, 3.0, 2.6)))

    m.warstwa("Glowa@maska").warstwa("Glowa@pysk")

    # tułów: gruszka futra, na plecach i barkach kępy miętowego mchu
    TUL = [(6.6, 8.6, 5.0, 2.8, 0, 4.4), (10, 12.2, 7.4, 3.8, 0, 4.8), (20, 13.8, 8.6, 4.4, 0, 5.2), (29, 13.0, 8.0, 4.2, 0, 4.6), (34, 9.8, 6.4, 3.1, 0, 3.2), (36.4, 7.4, 5.0, 2.4, 0, 1.8)]
    m.sciete("Tulow", lambda x, y, z: FUTRO_J if z > 9 and 12 < y < 27 and abs(x) < 7 else FUTRO, TUL)
    for x, y, z, a, b, h in ((-8.6, 32.2, 7.6, 3.8, 3.2, 2.6), (6.4, 33.0, 8.4, 3.2, 2.8, 2.2), (-1.5, 30.4, 11.0, 4.4, 2.6, 2.8), (9.6, 27.0, 9.4, 2.8, 2.4, 2.6), (-7.4, 23.4, 12.2, 3.4, 2.0, 3.0)):
        m.sciete("Tulow", MECH, [(y, a * .7, b * .7, 1.0, x, z), (y + h * .35, a, b, 1.3, x, z), (y + h * .75, a * .86, b * .86, 1.1, x, z), (y + h, a * .5, b * .5, .7, x, z)])

    # zegar na brzuchu: gruba złota obręcz, tarcza z trzech krążków, dwanaście kresek
    walec_z(m, "Zegar", lambda i: ZL_C if i % 4 == 0 else ZL, SRODEK, 14.6, -8.6, -2.4, 32, ZL, ZL_C, r0=11.9)
    walec_z(m, "Zegar", ZL_J, SRODEK, 13.7, -9.3, -8.5, 32, ZL_J, None, r0=12.7)
    for w in ("Tarcza", "DiodaTarcza"):
        for r, b, z in ((12.1, "F08A14", -7.2), (9.3, "FFA82A", -7.3), (5.0, "FFC858", -7.4)) if w == "Tarcza" else ((12.1, "FFB23C", -7.45), (9.3, "FFC85A", -7.5), (5.0, "FFE08C", -7.55)):
            kolo(m, w, b, SRODEK, r, z, -1, 32)
        for i in range(12):
            a = math.radians(30 * i)
            sz, dl = (1.5, 2.5) if i % 3 == 0 else (1.05, 1.3)
            m.kloc(w, "7A2C10", (SRODEK[0] - 10.4 * math.sin(a), SRODEK[1] + 10.4 * math.cos(a), -7.6), (sz, dl, .4), (0, 0, 30 * i))
    for n, dl, sz, z in (("WskG", 5.8, 2.0, -8.0), ("WskM", 8.9, 1.5, -8.6)):
        x, y = SRODEK
        m.plyta(n, GRANAT, [(x - sz * .32, y - 2.0), (x + sz * .32, y - 2.0), (x + sz * .5, y + dl * .62), (x + sz * .95, y + dl * .66), (x, y + dl), (x - sz * .95, y + dl * .66), (x - sz * .5, y + dl * .62)], z, z + .45)
    walec_z(m, "WskM", ZL_C, SRODEK, 1.5, -9.2, -8.0, 12, ZL_J, ZL)

    # głowa: futro, biała maska, ciemne pasy od nosa przez oczy w dół
    m.sciete("Glowa", FUTRO, GLOWA)
    for z in (-1, 1):
        m.sciete("Glowa", FUTRO, [(38.6, 1.0, 1.8, .6, z * 11.6, -.4), (40.0, 1.6, 2.6, .9, z * 11.8, -.4), (43.4, 1.6, 2.6, .9, z * 11.8, -.4), (44.8, 1.0, 1.8, .6, z * 11.5, -.4)])
    m.sciete("Glowa@maska", MASKA_B, MASKA)
    p = Plotno(.2, -9.2, 9.2, 36, 48.4)
    for s in (-1, 1):
        p.maluj(FUTRO_C, p.el(s * OX, OY, 4.0, 3.5, 2.4) | p.wiel([(s * 3.6, 45.0), (s * 8.0, 44.4), (s * 9.0, 41.0), (s * 8.6, 38.4), (s * 6.6, 38.8), (s * 5.0, 41.0)]) | p.wiel([(s * .9, 41.0), (s * 3.2, 45.2), (s * 4.0, 41.4), (s * 1.6, 40.2)]))
        p.maluj(ROZ, p.el(s * 6.9, 38.1, 1.25, .75))
        p.maluj(CIEMNY, p.lin(p.luk(s * 4.4, 39.6, 1.9, 2.2, -90, 0) if s > 0 else p.luk(s * 4.4, 39.6, 1.9, 2.2, 180, 270), .5))
    m.naklej("Glowa", p, 0, na="Glowa@maska", odsun=.1)
    # pyszczek: biały klin z szerokim nosem; dolna szczęka na zawiasie
    m.sciete("Glowa@pysk", MASKA_B, [(37.5, 4.4, 2.0, 1.3, 0, -11.3), (38.8, 4.8, 2.4, 1.6, 0, -11.4), (40.4, 3.8, 2.0, 1.3, 0, -11.2), (41.3, 2.2, 1.2, .8, 0, -11.0)])
    m.sciete("Glowa@pysk", CIEMNY, [(39.2, 1.3, .9, .5, 0, -13.2), (39.9, 2.1, 1.2, .7, 0, -13.2), (41.0, 1.9, 1.2, .7, 0, -13.0), (41.5, 1.1, .8, .4, 0, -12.8)])
    m.klocek("Glowa@pysk", USTA, -2.9, 2.9, 36.9, 37.6, -12.4, -10.6)
    m.sciete("Szczeka", lambda x, y, z: USTA if y > 37.3 else MASKA_C, [(35.3, 2.7, 1.5, .9, 0, -10.9), (36.0, 3.8, 2.1, 1.3, 0, -11.1), (37.4, 4.2, 2.3, 1.45, 0, -11.2)])
    m.sciete("Szczeka", JEZYK, [(37.35, 2.4, 1.5, .8, 0, -11.2), (37.7, 2.1, 1.3, .7, 0, -11.2)], wieka="g")

    # szlafmyca: biały otok, fioletowy stożek opada na bok, złoty pompon
    m.sciete("Glowa", MASKA_B, [(47.4, 10.8, 8.8, 3.8, 0, -.7), (48.2, 12.2, 10.1, 4.3, 0, -.7), (50.4, 12.2, 10.1, 4.3, 0, -.7), (51.2, 10.8, 8.8, 3.8, 0, -.7)])
    m.sciete("Glowa", CZAPKA, [(50.6, 10.3, 8.3, 3.7, 0, -.7), (53.2, 9.2, 7.4, 3.3, -1.0, -.4), (55.8, 7.2, 5.8, 2.6, -2.8, 0), (57.0, 5.2, 4.2, 1.9, -3.8, 0)])
    m.rura("Czapka", lambda i, j: CZAPKA if i < 3 else CZAPKA_C, krzywa([(-4.0, 53.8, 0), (-9.6, 55.6, 0), (-14.2, 52.6, 0), (-15.4, 47.6, 0)], 6), [(4.4, 4.6), (4.2, 4.3), (3.9, 4.0), (3.5, 3.6), (3.0, 3.1), (2.5, 2.6), (1.9, 2.0)], ksztalt=KS, gora=(0, 0, 1))
    kulka(m, "Pompon", ZL, (-15.5, 45.4, 0), 2.9, boki=10, pas=6)

    # łapy obejmują zegar: na dziesiątej i drugiej, po trzy długie pazury na obręczy
    m.rura("RekaL1", FUTRO, [(-11.4, 31.6, 2.4), (-15.4, 29.8, 1.6), (-18.6, 26.8, .4), (-20.2, 23.8, -.8)], [(3.3, 3.3), (3.5, 3.4), (3.3, 3.2), (2.9, 2.9)], ksztalt=KS, gora=(0, 1, 0))
    m.rura("RekaL2", FUTRO, [(-20.3, 23.6, -.2), (-19.6, 23.9, -4.0), (-17.4, 24.9, -7.6), (-14.8, 25.7, -10.4)], [(2.9, 2.9), (2.8, 2.8), (2.6, 2.6), (2.4, 2.4)], ksztalt=KS, gora=(0, 1, 0))
    m.sciete("DlonL", FUTRO_J, [(23.4, 1.7, 1.5, .7, -14.2, -11.0), (24.2, 2.5, 2.1, .9, -14.2, -11.0), (27.2, 2.5, 2.1, .9, -14.0, -11.0), (28.0, 1.7, 1.5, .7, -14.0, -11.0)])
    for i in range(3):
        y = 24.2 + 1.55 * i
        m.rura("PazuryL", PAZUR, [(-12.6, y, -11.6), (-10.2, y + .1, -12.0), (-8.0, y, -11.2), (-6.9, y - .1, -10.2)], [(.62, .62), (.58, .58), (.42, .42), (.16, .16)], ksztalt=KS, gora=(0, 1, 0))
    # nogi: krótkie futro i złote nóżki zegara
    m.sciete("NogaL1", FUTRO, [(2.6, 3.3, 3.4, 1.3, -6.4, 2.6), (5.0, 4.0, 4.4, 1.7, -6.4, 3.0), (10.0, 4.2, 4.8, 1.8, -6.0, 3.6)])
    m.sciete("StopaL", lambda x, y, z: ZL_C if y < .9 else ZL, [(0, 3.6, 4.8, 1.4, -6.6, .6), (.9, 4.2, 5.4, 1.7, -6.6, .6), (2.6, 3.9, 4.9, 1.6, -6.6, .8), (3.6, 2.9, 3.6, 1.2, -6.6, 1.4)])
    m.odbij("RekaL1", "RekaL2", "DlonL", "PazuryL", "NogaL1", "StopaL")

    # trzy zębatki krążą lekko pochyłym kołem
    for i, (r, b, c) in enumerate(((4.4, ZL, ZL_C), (3.8, "E0784C", "A84A30"), (3.4, "E2DEF8", "A49CCC"))):
        a = math.radians(120 * i + 38)
        s = (25.5 * math.sin(a), 22 + 5.2 * math.sin(a + .7), 3 - 25.5 * math.cos(a))
        m.kosc("Zebatka%d" % (i + 1), "Orbita", st(*s))
        zebatka(m, "Zebatka%d" % (i + 1), s, r, b, c)

    # oczy: bursztynowe tło, osobno źrenice i dziewięć ustawień powiek; powolne powieki przechodzą przez nie po kolei
    m.kosc("OkoTlo", "Glowa", st(0, OY, -11), stale=True)
    p = Plotno(.2, -8, 8, 39.6, 47.6)
    for s in (-1, 1):
        o = oko(p, s)
        p.maluj(OKO, p.el(s * OX, OY, 3.35, 3.0, 2.7)).maluj(BURSZTYN, o).maluj(BURSZTYN_J, o & p.pas(y1=OY - 1.0))
    m.naklej("OkoTlo", p, 0, na="Glowa@maska", odsun=.16)
    for n in MINY:
        k = "Mina_" + n
        m.kosc(k, "Glowa", st(0, OY, -11), stale=True)
        p = Plotno(.2, -8, 8, 39.6, 48.2)
        for s in (-1, 1):
            x = s * OX
            if n == "zwykla":
                p.maluj(OKO, p.el(x, OY - .1, 1.45, 1.85, 2.4)).maluj(BIALY, p.el(x - .65, OY - .15, .55, .6, 3))
            elif n == "zamkniete":
                rzesa(p, p.luk(x, OY + .9, 2.7, 1.9, 200, 340), .95, MASKA_B)
            elif n == "usmiech":
                rzesa(p, p.luk(x, OY - 1.4, 2.7, 2.5, 12, 168), 1.0, MASKA_B)
            elif n == "szok":
                p.maluj(OKO, p.el(x, OY, 3.6, 3.4, 2.4)).maluj(BIALY, p.el(x, OY, 3.1, 2.9, 2.4)).maluj(OKO, p.el(x, OY, .8, .95))
            else:  # zdziwiona: całe oczy otwarte, małe źrenice
                p.maluj(OKO, p.el(x, OY, 3.6, 3.3, 2.6)).maluj(BURSZTYN, p.el(x, OY, 3.1, 2.8, 2.6)).maluj(OKO, p.el(x, OY, 1.0, 1.25)).maluj(BIALY, p.el(x - .5, OY + .6, .5, .55, 3))
        m.naklej(k, p, 0, na="Glowa@maska", odsun=.22)
    for i in range(9):
        k = "OkoPow%d" % i
        m.kosc(k, "Glowa", st(0, OY, -11), stale=True)
        p = Plotno(.2, -8, 8, 39.6, 47.6)
        y = OY - 2.6 + 5.2 * i / 8  # wysokość brzegu powieki
        for s in (-1, 1):
            w = p.el(s * OX, OY, 3.35, 3.0, 2.7)
            p.maluj(POWIEKA, w & p.pas(y0=y)).maluj(OKO, w & p.pas(y0=y - .35, y1=y + .35))
        m.naklej(k, p, 0, na="Glowa@maska", odsun=.28)
    return m


if __name__ == "__main__":
    zapisz5(leniwiec(), "kos_leniwiec", wys=6.8, kod="leniwiec")
