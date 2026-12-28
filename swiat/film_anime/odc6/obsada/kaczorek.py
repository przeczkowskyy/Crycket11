# -*- coding: utf-8 -*-
"""kal_kaczorek: nasz komentator (../../odc4/obsada/komentator.py) jako dziecko: ta sama głowa i dziób, malutkie ciało, pół skorupki jajka zamiast słuchawek, bez opaski (w przeszłości czerwony jest tylko szalik).
Czubek głowy na 1,5 studa. Kości jak u komentatora: Tulow, Klatka, Glowa, Dziob (−24 mówi, −45 krzyczy), SkrzL1, SkrzL2, SkrzP1, SkrzP2, NogaL1, NogaP1, Ogon, Czub, do tego Skorupka.
Miny jak u komentatora: zwykla, krzyk, panika, placz, w_gore, w_dol, zamkniete."""
from pomoc6 import *  # noqa: F401,F403
import komentator as KM  # noqa: E402

K, DOL = .049, 9.6
Z, ZC, ZJ, D, DC, DJ = KM.ZOLTY, KM.ZOLTY_C, KM.ZOLTY_J, KM.DZIOB, KM.DZIOB_C, KM.DZIOB_J


def kaczorek():
    m = Aktor(K, wierzch=-.55, spod=.9, bok=.12)
    st = lambda x, y, z: (x * K, y * K, z * K)
    m.kosc("Tulow", "", st(0, 12.4, .4)).kosc("Klatka", "Tulow", st(0, 14.4, .2)).kosc("Glowa", "Klatka", st(0, 20.4, -.2)).kosc("Dziob", "Glowa", st(0, 24.9, -6.4))
    m.kosc("Czub", "Glowa", st(0, 40.4, -1.0)).kosc("Skorupka", "Glowa", st(0, 34.4, 0))
    m.pary(("Skrz#1", "Klatka", st(4.4, 18.2, 0)), ("Skrz#2", "Skrz#1", st(5.4, 14.6, 0)), ("Noga#1", "Tulow", st(2.2, 12.2, .4)))
    m.kosc("Ogon", "Tulow", st(0, 13.0, 4.2))
    brzuch = lambda x, y, z: ZJ if z < -1.0 and (x / 3.4) ** 2 + ((y - 14.6) / 4.4) ** 2 < 1 else Z
    m.sciete("Tulow", brzuch, [(10.6, 2.6, 2.6, 1.2, 0, .6), (12.2, 4.6, 4.4, 2.0, 0, .5), (14.8, 5.4, 5.0, 2.3, 0, .2), (15.6, 5.2, 4.8, 2.2, 0, .2)], px=.25)
    m.sciete("Klatka", brzuch, [(14.4, 5.3, 4.9, 2.2, 0, .2), (17.4, 4.9, 4.5, 2.1, 0, 0), (19.6, 3.8, 3.7, 1.7, 0, -.1), (21.0, 3.2, 3.2, 1.4, 0, -.2)], px=.25)
    m.sciete("Glowa", Z, KM.LEB)
    # skorupka: miseczka do góry dnem z poszarpanym brzegiem, przez dziurę wystaje czub
    SK, SKC = "FFFDF4", "E6E2F2"
    N, R0, R1 = 12, 8.7, 8.0
    pk = lambda i, y, r, rz=.88: (r * math.sin(math.tau * i / N), y, -r * rz * math.cos(math.tau * i / N) - .4)
    for i in range(N):
        zab = 32.2 if i % 2 else 34.8
        zab2 = 32.2 if (i + 1) % 2 else 34.8
        n = (math.sin(math.tau * (i + .5) / N), 0, -math.cos(math.tau * (i + .5) / N))
        for (ya, ra), (yb, rb) in (((None, R0), (37.2, 8.2)), ((37.2, 8.2), (39.8, 5.8)), ((39.8, 5.8), (41.0, 2.6))):
            a, b = (zab, zab2) if ya is None else (ya, ya)
            q = [pk(i, a, ra), pk(i + 1, b, ra), pk(i + 1, yb, rb), pk(i, yb, rb)]
            nn = (n[0], .2 if ya is None else .9, n[2])
            m.sciana("Skorupka", q[:3], SK if (i + int(yb)) % 5 else SKC, n=nn).sciana("Skorupka", [q[0], q[2], q[3]], SK if (i + int(yb)) % 5 else SKC, n=nn)
        q = [pk(i, zab, R0 - .5), pk(i + 1, zab2, R0 - .5), pk(i + 1, 37.0, 7.7), pk(i, 37.0, 7.7)]
        m.sciana("Skorupka", q[:3], SKC, n=(-n[0], 0, -n[2])).sciana("Skorupka", [q[0], q[2], q[3]], SKC, n=(-n[0], 0, -n[2]))
        m.sciana("Skorupka", [pk(i, zab, R0), pk(i + 1, zab2, R0), pk(i + 1, zab2, R0 - .5), pk(i, zab, R0 - .5)], SK, n=(0, -1, 0))
    for x, y1, z1, r in ((0, 6.0, -2.6, 1.3), (-1.6, 4.0, -1.6, 1.1), (1.6, 4.2, -1.6, 1.1)):
        m.rura("Czub", lambda i, j: (Z, ZJ, "FFFFFF")[i], [(x * .5, 40.2, -.8), (x, 40.8 + y1 * .4, -1.0), (x * 1.6, 40.8 + y1 * .8, -1.2 + z1 * .5), (x * 2.2, 40.8 + y1, -1.2 + z1)], [(r * .8, r * .8), (r, r), (r * .7, r * .7), (.06, .06)], ksztalt=KS, gora=(0, 0, -1))
    # dziób jak u dorosłego, trochę mniejszy
    gora = lambda i, j: USTA if j == 3 else D if i < 3 else DJ
    m.rura("Glowa", gora, [(0, 26.4, -6.2), (0, 26.0, -8.0), (0, 25.6, -9.8), (0, 25.5, -11.4), (0, 25.7, -12.4)], [(1.7, 2.2), (1.35, 2.5), (.95, 3.1), (.8, 3.2), (.4, 2.1)], ksztalt=KS, gora=(0, 1, 0))
    for s in (-1, 1):
        m.klocek("Glowa", DC, s * .9 - .28, s * .9 + .28, 26.9, 27.5, -9.0, -8.0)
    m.klocek("Glowa", USTA, -2.0, 2.0, 23.5, 25.4, -7.6, -6.6, bez="t")
    m.rura("Dziob", lambda i, j: USTA if j == 1 else DC, [(0, 24.1, -6.6), (0, 24.15, -8.2), (0, 24.15, -9.8), (0, 24.25, -11.2), (0, 24.5, -12.0)], [(.9, 2.05), (.8, 2.3), (.65, 2.9), (.55, 3.0), (.3, 1.9)], ksztalt=KS, gora=(0, 1, 0))
    m.rura("Dziob", JEZYK, [(0, 24.8, -7.2), (0, 24.9, -9.0), (0, 24.85, -10.4), (0, 24.75, -11.0)], [(.3, 1.0), (.4, 1.5), (.35, 1.4), (.12, .8)], ksztalt=KS, gora=(0, 1, 0))
    # skrzydełka, nogi, kuper
    m.sciete("SkrzL1", Z, [(13.8, .95, 1.3, .5, -5.6, 0), (15.6, 1.35, 1.85, .7, -5.4, 0), (17.8, 1.35, 1.8, .7, -5.0, 0), (19.2, .8, 1.1, .45, -4.4, 0)])
    m.sciete("SkrzL2", Z, [(11.8, .7, 1.2, .35, -5.7, 0), (13.2, 1.0, 1.7, .5, -5.65, 0), (14.8, .95, 1.4, .45, -5.55, 0)])
    for z, y1 in ((-1.1, 10.4), (0, 9.8), (1.1, 10.2)):
        m.rura("SkrzL2", lambda i, j: (Z, ZJ)[i], [(-5.7, 12.4, z * .8), (-5.7, 11.4, z), (-5.75, y1, z * 1.2)], [(.6, .65), (.6, .65), (.15, .2)], ksztalt=KS, gora=(1, 0, 0))
    m.rura("SkrzL2", Z, [(-5.5, 13.4, -1.2), (-5.4, 12.6, -2.2), (-5.4, 11.8, -2.6)], [(.5, .55), (.5, .55), (.2, .2)], ksztalt=KS, gora=(1, 0, 0))
    m.sciete("NogaL1", D, [(10.2, .75, .75, .3, -2.3, .4), (12.8, 1.1, 1.1, .45, -2.3, .4)])
    m.sciete("NogaL1", D, [(9.6, 1.9, 2.8, 1.0, -2.4, -1.0), (10.2, 2.0, 2.9, 1.0, -2.4, -1.0), (10.9, 1.1, 1.6, .55, -2.3, -.2)])
    m.odbij("SkrzL1", "SkrzL2", "NogaL1")
    for x, h in ((-1.2, 2.2), (1.2, 2.2), (0, 3.4)):
        m.rura("Ogon", lambda i, j: (Z, Z, ZJ)[i], [(x * .5, 12.8, 3.8), (x * .8, 13.6, 5.4), (x * 1.1, 13.8 + h * .5, 6.6), (x * 1.3, 13.8 + h, 6.8)], [(.9, 1.0), (.9, 1.1), (.7, .9), (.1, .1)], ksztalt=KS, gora=(0, 1, 0))
    for n in KM.MINY:
        m.kosc("Mina_" + n, "Glowa", st(0, KM.OY, -7.5), stale=True)
        KM.twarz(m, n)
    return przeksztalc(m, lambda k, p: (p[0], p[1] - DOL * K, p[2]))


if __name__ == "__main__":
    zapisz6(kaczorek(), "kal_kaczorek", wys=1.5, kod="kaczorek")
