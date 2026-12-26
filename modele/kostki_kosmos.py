# -*- coding: utf-8 -*-
"""Zwierzaki i kapsuła krainy COSMIC ARENA z małych kostek (styl MIX): ufoludek, robopies, meduza, jednorozec, tygrys, kapsula_kosmos.
Wzory: dolny rząd arkusza mix11_zwierzaki i szósta kapsuła z mix12_rzeczy. Układ i zasady jak w kostki_candy.py i kostki_kapsuly.py.

python -B modele/kostki_kosmos.py [id …]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:meduza zwierzak:tygrys:diamond kapsula:kosmos:0.6

RUCH daje nazwa kości (wspolne/Zwierzaki/init.luau): liczą się cztery pierwsze litery. Noga, Reka, Ucho i Ogon mają swój ruch,
Oczy… stoi sztywno na rodzicu (tak przyczepione jest wszystko, co świeci), a każda inna macha w bok jak skrzydło (tu żadna).
OgonOrbita: planetki na pierścieniu tygrysa, środek obrotu w środku pierścienia (nachylenie: POCHYL, PRZECHYL).
ŚWIECENIE rośnie z rzadkością: ufoludek wcale, robopies ekran i lampkę, meduza gwiazdki i plamki, jednorożec róg i gwiazdy w grzywie, tygrys pasy, kitę, gwiazdy i pierścień.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import Zwierz, pary, zywa  # noqa: E402
from kostki_kapsuly import plaskie, wspolne, zapisz  # noqa: E402
from kostki_laka import para, plaskorzezba  # noqa: E402
from kostki_zwierzaki import LINIA, PYSZCZEK, buzia  # noqa: E402
from woksele import C11, ton  # noqa: E402

GALARETA = zywa("ccffc0 acfca4 88f088 60cc70 449c64 306c5c")
SKAFANDER = zywa("ffffff fdf8fa f4ecf0 dccfdd b8a6c0 8c7c9c")
SZYBA = zywa("a8e4ff 7cccf8 50b0f0 3c8cd4 3468a8 2c4880")
PRZYCISK = zywa("ffec84 ffd850 fcb82c e8941c b87020 805028")
STAL = zywa("b0b4d4 9498c0 787ca8 60648e 4a4c74 36365a")
EKRAN = zywa("4a4878 38365c 2a2848 201e3a 1a1830 141228")
UCHO_PSA = zywa("b4d8ff 90c4fc 68acf4 4c8cdc 3c6cb4 304c84")
GALA_R = zywa("ffcce8 ffb0e0 fd92d2 e874c0 bc58a4 844488")
GALA_J = zywa("ffeef8 ffdcf0 fdc8e4 eca8d4 c884b8 9060a0")
BLEKIT = zywa("c0ecff 98deff 6cccfc 4cacec 3c84c4 345c9c")
FIOLET = zywa("c49cf0 a87ce0 8c5cc8 7048ac 583890 402a70")
MLECZNY = zywa("fffafa fff2f4 ffe6ec ecccd8 c8a8c0 9880a4")
GRZYWA = zywa("a47cf0 8c5ce4 7042d1 5a34b4 46288e 301c68")
LOK = zywa("d0a4f8 bc88f0 a468e0 844cc0 643c98 442c70")
LOK_J = zywa("f0c8ff e4acfc d48cf4 b06cd4 8850a8 5c3c7c")
KOPYTKO = zywa("b48cf0 9c70e0 8456cc 6a44ac 52348c 3a2468")
INDYGO = zywa("8468cc 6c50b8 543ca0 432e88 34246e 241a50")
MGLA_1 = zywa("a878e4 9460d8 8048c4 683aa4 502c84 382060")
MGLA_2 = zywa("e08cec d070e0 bc54cc 9c40ac 78308c 542468")
MGLA_3 = zywa("ffc4e8 ffa4dc fc80cc dc5cac ac4490 743068")
KREM = zywa("fffaf0 fff2e4 fce4d4 e8c8bc c4a0a4 947888")
PLANETA = zywa("a8ffe0 7cf8cc 50e4b4 38b89c 2c8c84 246068")
OBRECZ = zywa("fff088 ffe05c fccc38 f0a824 c88024 8c5830")
RAMA = zywa("e8acff d48cfc b860f0 9848cc 7838a8 542880")
PANEL = zywa("9c78ec 7e58d8 6240c0 4e2ea0 3c2280 2a175c")
CYJ = zywa("d0ffff 98f6ff 50e8ff 30bce4 2894c0 246c98")
ROZ = zywa("ffc0ec ffa0e0 fc78d0 dc58b4 ac4094 742c70")
LILIOWY = zywa("ffe8f8 ffd0f0 fcb0e4 e48ccc b468a4 7c4c80")
# co świeci, ma gotowe barwy zamiast ramp
CYJAN, GWIAZDA, BIEL = "3CE6FF", "FFD83C", "FFFFFF"
KRZYZYK = (".y.", "yyy", ".y.")


class Gwiezdny(Zwierz):
    """Kości z neon=True świecą: w pliku danych dostają pole neon = true (czyta je Siatka.luau). Świecąca część nie ma cienia,
    więc kanty widać tylko dzięki odcieniom: wierzch jaśniejszy, boki i spód ciemniejsze."""

    def klocek(self, k, *a):
        if k not in self.neon:
            return super().klocek(k, *a)
        q, self.c_wierzch, self.c_spod = (self.c_wierzch, self.c_spod), 0, 0
        super().klocek(k, *a)
        self.c_wierzch, self.c_spod = q
        return self

    def czworokaty(self, k):
        w = super().czworokaty(k)
        if k in self.neon:
            w = [(r, d, ton(b, 1.1) if abs(d[0]) > .5 else ton(b, -1.2) if d[1] > .5 else ton(b, 1.8) if d[1] < -.5 else b) for r, d, b in w]
        return w

    def wzorek(self, k, sciana, a, v, g, wiersze, klucz, px=1.0):
        """płaski obrazek tuż nad ścianką, jak naklejka, ale także na wierzchu (gora: a = najmniejszy x, v = najmniejsze z, wiersze idą do tyłu) i z tyłu (tyl: a = najmniejszy x)"""
        if sciana not in ("gora", "tyl"):
            return self.naklejka(k, sciana, a, v, g, wiersze, klucz, px)
        for r, w in enumerate(wiersze):
            c = 0
            while c < len(w):
                n = 1
                while c + n < len(w) and w[c + n] == w[c]:
                    n += 1
                if w[c] != ".":
                    x0, x1 = a + c * px, a + (c + n) * px
                    if sciana == "gora":
                        z0, z1 = v + r * px, v + (r + 1) * px
                        q, d = [(x0, g + .08, z1), (x1, g + .08, z1), (x1, g + .08, z0), (x0, g + .08, z0)], (0, 1, 0)
                    else:
                        y1, y0 = v - r * px, v - (r + 1) * px
                        q, d = [(x0, y0, g + .08), (x1, y0, g + .08), (x1, y1, g + .08), (x0, y1, g + .08)], (0, 0, 1)
                    self.nakl.setdefault(k, []).append((q, d, ton(klucz[w[c]])))
                c += n
        return self

    def gwiazdka(self, k, sciana, a, v, g, px=1.0, barwa=GWIAZDA):
        """krzyżyk z pięciu pikseli"""
        return self.wzorek(k, sciana, a, v, g, KRZYZYK, {"y": barwa}, px)

    def pierscien(self, k, s, r0, r1, gr, ile, barwy, pochyl, przechyl):
        """Pierścień z kostek ustawionych w koło: s środek, r0 i r1 promienie (kostki), gr grubość, ile kostek, barwy na zmianę.
        pochyl: o ile stopni przód jest niżej od tyłu, przechyl: o ile lewa strona patrzącego jest niżej od prawej."""
        def p(kat, r, y):
            return obrot((r * math.sin(kat), y, -r * math.cos(kat)), pochyl, przechyl, s)
        for i in range(ile):
            a, b = 2 * math.pi * i / ile, 2 * math.pi * (i + 1) / ile
            c, h, bar = (a + b) / 2, gr / 2, barwy[i % len(barwy)]
            n = lambda q: obrot(q, pochyl, przechyl)  # noqa: E731
            q = self.nakl.setdefault(k, [])
            q.append(([p(a, r1, h), p(b, r1, h), p(b, r0, h), p(a, r0, h)], n((0, 1, 0)), ton(bar, -1)))
            q.append(([p(a, r0, -h), p(b, r0, -h), p(b, r1, -h), p(a, r1, -h)], n((0, -1, 0)), ton(bar, 1.5)))
            q.append(([p(a, r1, -h), p(b, r1, -h), p(b, r1, h), p(a, r1, h)], n((math.sin(c), 0, -math.cos(c))), ton(bar)))
            q.append(([p(b, r0, -h), p(a, r0, -h), p(a, r0, h), p(b, r0, h)], n((-math.sin(c), 0, math.cos(c))), ton(bar, 1)))
        return self

    def srodkuj(self, dz):
        """przesuwa całego zwierzaka o dz kostek, żeby pysk i ogon były równo daleko od osi: mniejsze koło w zagrodzie, a obrót na miejscu nie zarzuca ogonem"""
        for k in self.pola:
            self.pola[k] = {(x, y, z + dz): b for (x, y, z), b in self.pola[k].items()}
            self.sciany[k] = {((x, y, z + dz), d): b for ((x, y, z), d), b in self.sciany[k].items()}
            self.nakl[k] = [([(x, y, z + dz) for x, y, z in r], d, b) for r, d, b in self.nakl.get(k, [])]
        self.kosci = [(n, r, (x, y, z + dz * self.krok)) for n, r, (x, y, z) in self.kosci]
        return self

    def zwierzak(self, id_, **k):
        for i, (n, r, _) in enumerate(self.kosci):  # część sztywna może mieć staw gdziekolwiek: w jej środku pudełko części jest najmniejsze
            if n[:4] == "Oczy" and n != "Oczy":
                p = [q for w in self.czworokaty(n) for q in w[0]]
                self.kosci[i] = n, r, tuple((min(q[j] for q in p) + max(q[j] for q in p)) / 2 * self.krok for j in range(3))
        tr = super().zwierzak(id_, **k)
        plik = os.path.join(C11, "zrodla", "wspolne", "Zwierzaki", "Dane", id_ + ".luau")
        t = open(plik, encoding="utf-8").read()
        for n in self.neon:
            t = t.replace('{ kosc = "%s", ' % n, '{ kosc = "%s", neon = true, ' % n)
        open(plik, "w", encoding="utf-8", newline="\n").write(t)
        return tr


def obrot(p, pochyl, przechyl, s=(0, 0, 0)):
    """punkt obrócony wokół zera (pochyl: przód −Z w dół, przechyl: +X w dół; stopnie) i przesunięty o s"""
    x, y, z = p
    a, b = math.radians(pochyl), math.radians(-przechyl)
    y, z = y * math.cos(a) + z * math.sin(a), z * math.cos(a) - y * math.sin(a)
    x, y = x * math.cos(b) - y * math.sin(b), x * math.sin(b) + y * math.cos(b)
    return x + s[0], y + s[1], z + s[2]


def ufoludek():
    """galaretkowy stworek w za dużym skafandrze z kołnierzem jak spodek; czułek z kulką podryguje, uszka strzygą"""
    m = Gwiezdny(.125)
    m.kosc("Tulow", "", (0, .7, 0)).kosc("Glowa", "Tulow", (0, 1.2, 0))
    pary(m, ("Reka#", "Tulow", (.75, .95, -.1)), ("Noga#1", "Tulow", (.38, .5, 0)), ("Ucho#", "Glowa", (.65, 1.7, -.05)))
    m.kosc("UchoCzub", "Glowa", (-.05, 2.35, 0))
    m.pudlo("Tulow", SKAFANDER, -5, 5, 3, 7, -4, 4)
    for y0, y1, r in ((6, 8, 7), (8, 10, 8)):
        m.bryla("Tulow", lambda x, y, z: SKAFANDER if abs(x) + abs(z) < r + 5 and not (y > 9 and max(abs(x), abs(z)) < 6) else None, -r, r, y0, y1, -r, r)
    # panel na brzuchu: dwa ekraniki i złoty guzik
    m.pudlo("Tulow", SKAFANDER, -3, 3, 4, 9, -9, -4)
    m.klocek("Tulow", SZYBA, -1.8, -.05, 5.3, 7.7, -9.4, -9).klocek("Tulow", SZYBA, .05, 1.8, 5.3, 7.7, -9.4, -9)
    m.klocek("Tulow", PRZYCISK, -5.4, -3.4, 7, 9, -8.8, -7)
    m.pudlo("Glowa", GALARETA, -5, 5, 9, 17, -6, 4).pudlo("Glowa", GALARETA, -6, 6, 9, 13, -4, 3).pudlo("Glowa", GALARETA, -4, 4, 17, 18, -5, 3)
    buzia(m, 14, -6, (GALARETA, 4))
    m.pudlo("UchoL", GALARETA, -8, -5, 13, 16, -2, 1)
    m.pudlo("UchoCzub", GALARETA, -2, 2, 18, 19, -3, 1).pudlo("UchoCzub", GALARETA, -2, 0, 19, 22, -2, 0).pudlo("UchoCzub", GALARETA, -2, 2, 22, 25, -3, 1)
    m.pudlo("RekaL", GALARETA, -8, -5, 3, 7, -2, 1)
    m.pudlo("NogaL1", GALARETA, -5, -1, 0, 4, -5, 2)
    para(m, "UchoL", "RekaL", "NogaL1")
    return m.zwierzak("ufoludek")


def robopies():
    """ekran zamiast pyszczka (oczy mrugają), klapnięte uszy, złote słuchawki, ogon z anteny z kulką"""
    m = Gwiezdny(.13)
    m.kosc("Tulow", "", (0, .7, .2)).kosc("Glowa", "Tulow", (0, 1.2, -.25))
    m.kosc("Oczy", "Glowa", (0, 1.75, -.92), neon=True, stale=True).kosc("OczyUsta", "Glowa", (0, 1.5, -.92), neon=True).kosc("OczyLampka", "Tulow", (0, .75, -.6), neon=True)
    pary(m, ("Ucho#", "Glowa", (.55, 2.4, -.35)), ("Noga#1", "Tulow", (.42, .5, -.5)), ("Noga#2", "Tulow", (.42, .5, .65)))
    m.kosc("Ogon", "Tulow", (0, .8, .9))
    m.pudlo("Tulow", SKAFANDER, -4, 4, 3, 8, -4, 1).pudlo("Tulow", SKAFANDER, -3, 3, 4, 8, 1, 7).pudlo("Tulow", STAL, -3, 3, 2, 4, -3, 6).pudlo("Tulow", STAL, -3, 3, 8, 9, -4, 0)
    m.klocek("OczyLampka", CYJAN, -1.6, 1.6, 4.4, 6.8, -4.5, -4)
    # głowa: biała obudowa, ciemny ekran, różowe światełka w dolnych rogach
    m.pudlo("Glowa", SKAFANDER, -6, 6, 10, 18, -7, 2).pudlo("Glowa", SKAFANDER, -5, 5, 9, 10, -7, 1).pudlo("Glowa", SKAFANDER, -5, 5, 18, 19, -6, 1).pudlo("Glowa", SKAFANDER, -1, 1, 19, 20, -5, 0)
    m.obraz("Glowa", "przod", -5, 16, [".ssssssss.", "ssssssssss", "ssssssssss", "ssssssssss", "ssssssssss", "ppsssssspp"], {"s": EKRAN, "p": "FFA2BA"})
    for u in (-4, 2):
        m.naklejka("Oczy", "przod", u, 15.7, -7, ["jjcc", "jjcc", "cccc", "cccc", "cccc", "cccc"], {"c": CYJAN, "j": "E8FFFF"}, .5)
    m.naklejka("OczyUsta", "przod", -1.6, 12.8, -7, PYSZCZEK, {"n": CYJAN, "k": CYJAN}, .4)
    # słuchawki
    for a, b, s in ((-7, -6, "lewo"), (6, 7, "prawo")):
        m.pudlo("Glowa", PRZYCISK, a, b, 11, 15, -4, 0).usun("Glowa", a, b, 12, 14, -3, -1)
        m.obraz("Glowa", s, -3 if a < 0 else 1, 13, ["ss", "ss"], {"s": STAL})
    m.pudlo("UchoL", SKAFANDER, -6, -3, 18, 21, -5, -2).pudlo("UchoL", UCHO_PSA, -8, -6, 17, 20, -5, -2).pudlo("UchoL", UCHO_PSA, -10, -7, 14, 18, -5, -2)
    m.pudlo("NogaL1", SKAFANDER, -5, -2, 2, 5, -6, -3).pudlo("NogaL1", STAL, -5, -2, 0, 2, -6, -3)
    m.pudlo("NogaL2", SKAFANDER, -5, -2, 2, 6, 3, 7).pudlo("NogaL2", STAL, -5, -2, 0, 2, 3, 7)
    para(m, "UchoL", "NogaL1", "NogaL2")
    m.klocek("NogaL2", PRZYCISK, -5.4, -5, 3.4, 4.6, 4.4, 5.6).klocek("NogaP2", PRZYCISK, 5, 5.4, 3.4, 4.6, 4.4, 5.6)  # śruby na udach
    m.pudlo("Ogon", STAL, -1, 1, 6, 8, 7, 9).pudlo("Ogon", STAL, -1, 1, 7, 9, 9, 11).pudlo("Ogon", STAL, -1, 1, 9, 13, 10, 12).pudlo("Ogon", UCHO_PSA, -2, 2, 13, 16, 9, 13)
    return m.srodkuj(-3).zwierzak("robopies")


def meduza():
    """różowy klosz w świecące plamki i gwiazdki, błękitna falbanka, siedem macek; wisi ćwierć studa nad ziemią. Macki ciągną się za nią w ruchu (kości Ucho…), przednie dwie podnosi z radości"""
    m = Gwiezdny(.12)
    m.kosc("Tulow", "", (0, 1.25, 0)).kosc("Glowa", "Tulow", (0, 1.5, 0))
    pary(m, ("Reka#", "Tulow", (.34, 1.2, -.42)), ("UchoMacka#", "Tulow", (.66, 1.2, 0)), ("UchoTyl#", "Tulow", (.34, 1.2, .42)))
    m.kosc("UchoSrodek", "Tulow", (0, 1.2, 0)).kosc("OczyBlask", "Glowa", (0, 2.1, 0), neon=True)
    # falbanka
    m.pudlo("Tulow", BLEKIT, -5, 5, 10, 12, -4, 4)
    for a in (-5, -2, 2, 5):
        for s in (-1, 1):
            m.pudlo("Tulow", BLEKIT, a - 1, a + 1, 9, 12, *sorted((s * 4, s * 6)))
            if abs(a) < 5:
                m.pudlo("Tulow", BLEKIT, *sorted((s * 5, s * 7)), 9, 12, a - 1, a + 1)
    # klosz: w rzucie bez rogów, w połowie wysokości najszerszy
    m.pudlo("Glowa", GALA_J, -6, 6, 12, 13, -5, 5).pudlo("Glowa", GALA_R, -6, 6, 13, 19, -6, 6).pudlo("Glowa", GALA_R, -7, 7, 13, 18, -4, 4).pudlo("Glowa", GALA_R, -8, 8, 14, 17, -2, 3)
    m.pudlo("Glowa", GALA_R, -5, 5, 19, 21, -5, 5).pudlo("Glowa", GALA_R, -6, 6, 19, 20, -4, 4).pudlo("Glowa", GALA_R, -4, 4, 21, 22, -4, 4).pudlo("Glowa", BLEKIT, -2, 2, 22, 23, -2, 2)
    m.maluj("Glowa", GALA_J, lambda x, y, z: z < -5 and y < 15 and abs(x) < 5)
    buzia(m, 17, -6, (GALA_R, 4))
    # plamki i gwiazdki
    m.gwiazdka("OczyBlask", "przod", -6.2, 18.8, -6, .72).gwiazdka("OczyBlask", "przod", 1.4, 21.8, -5.3, 1)
    for x, y, z in ((3.2, 20.2, -4.8), (-7, 17.6, -1.4), (-8, 15, 1.4), (7, 17.6, .6), (-2, 19.6, 5)):
        m.klocek("OczyBlask", CYJAN, x - .8, x + .8, y - .8, y + .8, z - .8, z + .8)
    # macki: u góry proste, niżej kolanko na zewnątrz
    m.pudlo("RekaL", GALA_R, -4, -2, 5, 10, -5, -3).pudlo("RekaL", GALA_R, -5, -3, 2, 6, -7, -5)
    m.lustro("RekaL", "RekaP")
    m.maluj("RekaP", BLEKIT, lambda *p: True)
    m.pudlo("UchoMackaL", GALA_R, -7, -5, 6, 10, -1, 1).pudlo("UchoMackaL", GALA_R, -9, -7, 3, 7, -1, 1)
    m.lustro("UchoMackaL", "UchoMackaP")
    m.pudlo("UchoTylL", FIOLET, -4, -2, 5, 10, 3, 5).pudlo("UchoTylL", FIOLET, -5, -3, 2, 6, 5, 7)
    m.lustro("UchoTylL", "UchoTylP")
    m.pudlo("UchoSrodek", FIOLET, -1, 1, 3, 10, -1, 1)
    return m.zwierzak("meduza")


def jednorozec():
    """róg z kryształu, wielka gwiezdna grzywa i kręcony ogon; końce grzywy i ogona przechodzą w jasną lilę"""
    m = Gwiezdny(.13)
    m.kosc("Tulow", "", (0, .95, .15)).kosc("Glowa", "Tulow", (0, 1.5, -.3))
    pary(m, ("Ucho#", "Glowa", (.55, 2.6, -.45)), ("Noga#1", "Tulow", (.36, .7, -.45)), ("Noga#2", "Tulow", (.36, .7, .72)))
    m.kosc("Ogon", "Tulow", (0, 1.2, .95)).kosc("OczyRog", "Glowa", (0, 2.8, -.7), neon=True).kosc("OczyKita", "Ogon", (0, 1.3, 1.4), neon=True).kosc("OczyBok", "Tulow", (0, 1.3, 0), neon=True)
    m.pudlo("Tulow", MLECZNY, -4, 4, 5, 11, -5, 7).pudlo("Tulow", MLECZNY, -3, 3, 11, 12, -4, 0)
    m.pudlo("Glowa", MLECZNY, -5, 5, 11, 20, -8, 0).pudlo("Glowa", MLECZNY, -4, 4, 20, 21, -7, 0)
    buzia(m, 16, -8, (MLECZNY, 4))
    plaskorzezba(m, "UchoL", ("..ww.", ".wwww", "wwwww", "wwwww", "wwww."), {"w": MLECZNY}, -8, 25, -5, -3)
    m.obraz("UchoL", "przod", 4, 22, [".rr", "rrr", "rr."], {"r": "FF82AA"})
    # róg: coraz cieńsze piętra na zmianę jaśniejsze
    y = 20
    for r, h, b in ((1.7, 2.2, "FFC828"), (1.35, 2, "FFE04C"), (1.0, 2, "FFD030"), (.6, 1.6, "FFF4B8")):
        m.klocek("OczyRog", b, -r, r, y, y + h, -5 - r, -5 + r)
        y += h
    # grzywa: czub na czole, grzebień, kędziory po bokach coraz dalej od głowy, loki na karku
    m.pudlo("Glowa", GRZYWA, -4, -1, 19, 22, -9, -4).pudlo("Glowa", GRZYWA, -4, -2, 18, 19, -9, -8)
    m.pudlo("Glowa", GRZYWA, -3, 3, 21, 25, -3, 3).pudlo("Glowa", GRZYWA, -5, 5, 12, 23, 0, 4).pudlo("Glowa", GRZYWA, -4, 4, 13, 23, 4, 7)
    for a, b in ((-7, -5), (5, 7)):
        m.pudlo("Glowa", GRZYWA, a, b, 15, 22, -2, 5).pudlo("Glowa", LOK, a, b, 10, 15, 0, 5)
    m.pudlo("Glowa", GRZYWA, -8, -7, 16, 21, 0, 5).pudlo("Glowa", GRZYWA, 7, 8, 16, 21, 0, 5)
    m.pudlo("Tulow", GRZYWA, -6, 6, 9, 13, -4, 1).pudlo("Tulow", LOK, -6, 6, 7, 9, -3, 1)
    m.gwiazdka("OczyRog", "lewo", 1.5, 19.5, -8).gwiazdka("OczyRog", "prawo", -4.5, 19.5, 8).gwiazdka("OczyRog", "tyl", -1.5, 20, 7)
    for s, g in (("lewo", -7), ("prawo", 7)):
        m.wzorek("OczyRog", s, -.4 if g < 0 else -.6, 21, g, ["b"], {"b": "F4ECFF"})
        m.gwiazdka("OczyBok", s, -3 if g < 0 else 0, 12.2, g + (1 if g < 0 else -1))
    # nogi, ogon
    for n, z in (("NogaL1", -5), ("NogaL2", 4)):
        m.pudlo(n, MLECZNY, -4, -1, 2, 6, z, z + 3).pudlo(n, KOPYTKO, -4, -1, 0, 2, z, z + 3)
    para(m, "UchoL", "NogaL1", "NogaL2")
    m.przesun("NogaL1", .1, 0, .1).przesun("NogaP1", -.1, 0, .1).przesun("NogaL2", .1, 0, -.1).przesun("NogaP2", -.1, 0, -.1)
    # ogon odchylony na bok, żeby było go widać zza grzywy
    m.pudlo("Ogon", GRZYWA, -4, 1, 9, 12, 7, 10).pudlo("Ogon", GRZYWA, -7, -1, 8, 15, 10, 14).pudlo("Ogon", GRZYWA, -6, -2, 15, 17, 10, 13)
    m.pudlo("Ogon", LOK, -8, -3, 4, 8, 11, 15).pudlo("Ogon", LOK_J, -9, -4, 1, 4, 12, 15)
    m.gwiazdka("OczyKita", "lewo", 10.5, 13, -7).gwiazdka("OczyKita", "prawo", -13.5, 13, -1).gwiazdka("OczyKita", "tyl", -5.5, 13, 14)
    m.wzorek("OczyKita", "lewo", 13.5, 7, -8, ["b"], {"b": BIEL})
    return m.srodkuj(-3).skaluj(.92).zwierzak("jednorozec")


SRODEK, POCHYL, PRZECHYL = (0, 9.4, 1), 12, 8  # pierścień tygrysa


def tygrys():
    """najrzadszy: mgławica w futrze, świecące pasy i kita, wokół ciała złoty pierścień z planetkami"""
    m = Gwiezdny(.135, brzeg=0)
    m.kosc("Tulow", "", (0, 1, .3)).kosc("Glowa", "Tulow", (0, 1.6, -.4))
    pary(m, ("Ucho#", "Glowa", (.65, 2.9, -.8)), ("Noga#1", "Tulow", (.47, .65, -.45)), ("Noga#2", "Tulow", (.47, .65, .95)))
    m.kosc("Ogon", "Tulow", (0, .75, 1.15)).kosc("OczyKita", "Ogon", (0, 2.6, 1.85), neon=True)
    m.kosc("OczyPasy", "Glowa", (0, 2.2, -.9), neon=True).kosc("OczyMgla", "Tulow", (0, 1, .3), neon=True)
    m.kosc("OczyPierscien", "Tulow", neon=True).kosc("OgonOrbita", "Tulow", tuple(q * m.krok for q in SRODEK))

    def futro(x, y, z):  # mgławica: kostki po dwie, od indygo przez fiolet do różu
        a, b, c = (2 * math.floor(q / 2) + 1 for q in (x, y, z))
        q = math.sin(.42 * abs(a) + .30 * c + .9) + math.sin(.35 * b - .33 * c + .2 * a) + .5 * math.sin(.8 * a + .5 * b)
        return MGLA_3 if q > 1.75 else MGLA_2 if q > 1.2 else MGLA_1 if q > .4 else INDYGO
    m.bryla("Tulow", futro, -5, 5, 4, 11, -4, 9).bryla("Tulow", futro, -4, 4, 11, 12, -3, 8)
    m.pudlo("Tulow", KREM, -2, 2, 4, 11, -5, -4)
    m.bryla("Glowa", futro, -6, 6, 11, 21, -11, -2).bryla("Glowa", futro, -5, 5, 21, 22, -10, -2).pudlo("Glowa", INDYGO, -1, 1, 22, 23, -10, -3)
    m.maluj("Glowa", INDYGO, lambda x, y, z: z < -10)
    buzia(m, 17, -11, (INDYGO, 4), usta=None)
    m.pudlo("Glowa", KREM, -3, 3, 11, 14, -13, -11).pudlo("Glowa", KREM, -2, 2, 14, 15, -13, -11)
    m.naklejka("Glowa", "przod", -1.8, 14.6, -13, PYSZCZEK, {"n": LINIA, "k": LINIA}, .45)
    plaskorzezba(m, "UchoL", (".iii.", "iiiii", "iiiii", "iiiii", "iiii."), {"i": INDYGO}, -8, 26, -7, -4)
    m.obraz("UchoL", "przod", 4, 24, [".oo", "ooo", "oo."], {"o": "FFA878"})
    # pasy: na policzkach wystają jak bokobrody
    m.gwiazdka("OczyPasy", "przod", -1.5, 21, -11)
    for s in (-1, 1):
        for y in (13, 17):
            m.klocek("OczyPasy", CYJAN, *sorted((s * 5.9, s * 7)), y, y + 2, -9.5, -4)
        for x in (2, 4):
            m.wzorek("OczyPasy", "gora", s * x - (1 if s < 0 else 0), -8, 22, ["c"] * (5 if x < 3 else 3), {"c": CYJAN})
        m.wzorek("OczyMgla", "lewo" if s < 0 else "prawo", -3 if s < 0 else -8, 11, 5 * s, [w[::-s] for w in ("cc...cc...c", ".cc...cc..c", "..c....cc..", "...........", ".........y.")], {"c": CYJAN, "y": GWIAZDA}, 1)
    for n, z in (("NogaL1", -6), ("NogaL2", 5)):
        m.bryla(n, futro, -6, -2, 0, 6, z, z + 4)
        for q in (n, n.replace("L", "P")):  # pas dookoła łapy
            m.kosc("Oczy" + q, q, ((-.54 if q == n else .54), .45, (z + 2) * m.krok), neon=True)
            a = -6 if q == n else 2
            m.nakl["Oczy" + q] = []
            m.klocek("Oczy" + q, CYJAN, a - .1, a + 4.1, 2.6, 4, z - .1, z + 4.1)
            m.nakl["Oczy" + q] = [w for w in m.nakl["Oczy" + q] if not w[1][1]]
    para(m, "UchoL", "NogaL1", "NogaL2")
    # iskry gwiazd w mgławicy
    for sc, a, v, g in (("przod", -5.2, 19.6, -11), ("przod", 3.6, 20.4, -11), ("przod", 4.6, 18.2, -11), ("lewo", -9, 16.6, -6), ("lewo", -4, 20.6, -6), ("prawo", 5, 20.6, 6), ("gora", 3, -4, 22)):
        m.wzorek("OczyPasy", sc, a, v, g, ["b"], {"b": BIEL}, .7)
    for sc, a, v, g in (("lewo", 1.4, 6.4, -5), ("lewo", -1.8, 7.7, -5), ("prawo", -3, 6.6, 5), ("prawo", 1, 7.7, 5), ("gora", -2.6, 1, 12), ("gora", 1.6, 4.4, 12)):
        m.wzorek("OczyMgla", sc, a, v, g, ["b"], {"b": BIEL}, .8)
    m.pudlo("Ogon", INDYGO, -1, 1, 4, 6, 8, 14).pudlo("Ogon", INDYGO, -1, 1, 5, 19, 13, 15)
    m.klocek("OczyKita", CYJAN, -2, 2, 18, 22, 11, 15.2)
    for y in (8, 12, 16):
        m.klocek("OczyKita", CYJAN, -1.1, 1.1, y, y + 1.6, 12.9, 15.1)
    m.pierscien("OczyPierscien", SRODEK, 10, 12, 1.6, 24, ("FFD23A", "FFC02A"), POCHYL, PRZECHYL)
    for kat, r, b in ((-62, 1.6, MGLA_3), (75, 1.9, PLANETA), (200, 1.6, BLEKIT)):
        x, y, z = obrot((11 * math.sin(math.radians(-kat)), 0, -11 * math.cos(math.radians(kat))), POCHYL, PRZECHYL, SRODEK)
        for a, c in ((1, .6), (.6, 1)):
            m.klocek("OgonOrbita", b, x - r * a, x + r * a, y - r * c, y + r * c, z - r * a, z + r * a)
    return m.srodkuj(-1).skaluj(.94).zwierzak("tygrys")


def kapsula_kosmos():
    """Kadłub statku: indygowe panele w fioletowych ramach, u góry i u dołu błękitna listwa, złoty pas jak pierścień; między uszami planeta z przechyloną obręczą, po bokach dysze z błękitnym ogniem."""
    def skora(x, y, z):
        kat = math.degrees(math.atan2(2 * math.floor(x / 2) + 1, 2 * math.floor(z / 2) + 1)) % 90
        od, h = min(kat, 90 - kat), abs(y - 10)  # od: ile stopni od środka przodu, boku albo tyłu; h: ile kostek od pasa
        return PANEL if od < 30 and h < 7 else CYJ if 8 < h < 9 else RAMA

    def ozdoby(m):
        m.pudlo("Uszy", ROZ, -3, 3, 20, 26, 0, 6).pudlo("Uszy", ROZ, -2, 2, 19, 27, 1, 5).pudlo("Uszy", ROZ, -4, 4, 21, 25, 1, 5)
        m.maluj("Uszy", LILIOWY, lambda x, y, z: 23 < y < 25)
        Gwiezdny.pierscien(m, "Uszy", (0, 23, 3), 5.4, 7.4, 1, 12, ((OBRECZ, .8), (OBRECZ, 1.6)), 16, -20)
        plaskie(m, "Uszy", ["rrrr", "yyyy", "rrrr", ".cc.", ".cc.", ".cc."], {"r": RAMA, "y": OBRECZ, "c": CYJ}, 8, 19, -2, 2, lustro=True)
    m = wspolne(skora, (OBRECZ, 2.6), OBRECZ, RAMA, (PANEL, 3), ozdoby)
    for k, sc, u, v, w in (("Gora", "przod", -2, 16, (".yy.", "yyyy", ".yy.")), ("Gora", "lewo", -1, 15, KRZYZYK), ("Gora", "prawo", -2, 15, KRZYZYK), ("Gora", "tyl", -1, 15, KRZYZYK), ("Gora", "przod", 5, 15, ("y",))):
        m.obraz(k, sc, u, v, w, {"y": CYJ})
    return zapisz(m, "kapsula_kosmos")


WSZYSTKIE = {"kapsula_kosmos": kapsula_kosmos, "ufoludek": ufoludek, "robopies": robopies, "meduza": meduza, "jednorozec": jednorozec, "tygrys": tygrys}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        print(n, WSZYSTKIE[n](), "trójkątów")
