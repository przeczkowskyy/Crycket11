# -*- coding: utf-8 -*-
"""kapsula: szklana kula, w której siedzi mama (5 studów bez uszu i łańcucha). Podstawa i zamek z łapką jak w kapsułach z gry, na pokrywie kocie uszy.
python -B swiat/film_anime/obsada/kapsula.py → kapsula.luau
Szyba to jedna gładka warstwa bez tylnej ściany (przezroczystość ustawia scena, odblaski i jasny brzeg maluje obrobka.py), żebra stoją po skosie, więc przód jest pusty. Podłoga w środku: y = 0,88.
Rama z Szybą, Pekniecie i Lancuch otwierają się razem na zawiasie z tyłu (Rama: góra–dół +60…100)."""
from klocki import *  # noqa: F401,F403

STAL, STAL_J, STAL_C, CIEMNA = "7F7BB0", "A9A5D4", "55508A", "2F2A55"
ZLOTO, ZLOTO_C, ZLOTO_J, LAPKA, SZKLO, RYSA, POSCIEL, POSCIEL_C, ROZ = "FFC83C", "E89C22", "FFE07A", "A8541C", "CFF0FF", "FFFFFF", "FFE9F1", "F4C6DA", "FF8FB4"
KULA = [(7.4, 16.6), (10, 18.0), (14, 19.0), (20, 19.4), (26, 18.7), (30.5, 16.6), (34, 13.4), (36.6, 9.4)]  # (y, promień) w kostkach


def kapsula():
    m = Aktor(.125, wierzch=-.55, spod=.9, bok=.12)
    Z = (0, .75, 2.1)  # zawias z tyłu podstawy
    m.kosc("Dol", "", (0, .4, 0)).kosc("Rama", "Dol", Z).kosc("Szyba", "Rama", Z).kosc("Pekniecie", "Szyba", Z).kosc("Lancuch", "Rama", (0, 4.95, 0))

    # podstawa: ciemna stopa, stalowa misa, złoty pas z cegiełek; w środku poduszka
    m.obrotowa("Dol", CIEMNA, [(0, 12.6), (.6, 13.6), (2.0, 13.6), (2.4, 13.0)], wieka="d")
    m.obrotowa("Dol", STAL, [(1.6, 14.2), (3.2, 17.2), (4.6, 18.2)], wieka="d")
    m.warstwa("Dol@pas").obrotowa("Dol@pas", lambda i, j: ZLOTO if i % 2 else ZLOTO_C, [(3.6, 17.4), (5.2, 19.1), (6.4, 19.1), (7.1, 18.4), (7.1, 15.4)], wieka="d")
    m.warstwa("Dol@srodek").obrotowa("Dol@srodek", lambda i, j: POSCIEL if i % 2 else POSCIEL_C, [(6.4, 15.6), (7.04, 14.8), (7.04, 6.0)], wieka="")
    m.obrotowa("Dol@srodek", POSCIEL, [(6.9, 6.2), (7.04, 6.1)], wieka="g")
    # zamek z łapką
    m.warstwa("Dol@zamek")
    m.sciete("Dol@zamek", ZLOTO_C, [(.6, 2.6, 1.4, 1.0, 0, -19.4), (2.0, 4.0, 1.9, 1.3, 0, -19.4), (6.6, 4.0, 1.9, 1.3, 0, -19.4), (8.0, 2.8, 1.4, 1.0, 0, -19.4)])
    m.sciete("Dol@zamek", ZLOTO_J, [(1.4, 1.9, .6, .4, 0, -21.2), (2.4, 3.0, .7, .5, 0, -21.2), (6.2, 3.0, .7, .5, 0, -21.2), (7.2, 2.0, .6, .4, 0, -21.2)])
    p = Plotno(.125, -4, 4, .5, 8.5)
    p.maluj(LAPKA, p.el(0, 3.3, 1.45, 1.05, 2.3) | p.el(-1.75, 4.7, .52, .66) | p.el(1.75, 4.7, .52, .66) | p.el(-.65, 5.5, .54, .7) | p.el(.65, 5.5, .54, .7))
    m.naklej("Dol@zamek", p, -21.9)
    # zawias
    m.rura("Dol", STAL_C, [(-3.4, 5.8, 18.4), (3.4, 5.8, 18.4)], 1.5, boki=8, obrot=22.5)

    # szyba: jedna warstwa
    m.obrotowa("Szyba", SZKLO, KULA, boki=20, wieka="")

    # rama: obręcz, cztery cienkie żebra po skosie, pokrywa z kocimi uszami i uchem na łańcuch
    m.obrotowa("Rama", ZLOTO, [(9.4, 17.0), (6.8, 17.0), (6.8, 18.1), (7.5, 18.8), (8.2, 18.8), (9.4, 17.6), (9.4, 17.0)], wieka="", boki=20)
    for a in (52, 128, 232, 308):
        c, d = math.sin(math.radians(a)), -math.cos(math.radians(a))
        m.rura("Rama", STAL, [((r + .3) * c, y, (r + .3) * d) for y, r in [(7.2, 17.6)] + KULA[1:]], [(.85, .75)] * len(KULA), obrot=45, gora=(c, 0, d))
    m.warstwa("Rama@pokrywa")
    m.obrotowa("Rama@pokrywa", ZLOTO, [(36.8, 9.6), (35.0, 10.6), (34.6, 12.0), (35.1, 12.6), (35.8, 12.6), (37.2, 11.0), (37.2, 9.6), (36.8, 9.6)], wieka="", boki=20)
    m.obrotowa("Rama@pokrywa", STAL, [(36.4, 10.6), (37.0, 10.6), (38.2, 8.6), (39.2, 5.6), (39.6, 2.4)], wieka="gd", boki=20)
    for s in (-1, 1):
        for barwa, r, dz, h in ((STAL, 1, 0, 0), (ROZ, .55, -1.0, .25)):
            m.rura("Rama@pokrywa", barwa, [(s * 6.0, 36.4 + h, -.5 + dz), (s * 6.9, 39.4, -.5 + dz), (s * 8.2, 43.2 - h * 5, -.4 + dz)], [(3.2 * r, 1.3), (2.7 * r, 1.2), (.12, .12)], ksztalt=KS, gora=(1, 0, 0))
    t = [(1.9 * math.cos(math.radians(45 * i)), 40.6 + 1.9 * math.sin(math.radians(45 * i)), 0) for i in range(8)]
    m.rura("Rama@pokrywa", ZLOTO, t, .55, obrot=45, zamknij=True, gora=(0, 0, 1))

    # łańcuch: ogniwa na przemian przodem i bokiem
    for i in range(5):
        y0, og = 43.0 + 3.7 * i, []
        for j in range(8):
            c, d = math.cos(math.radians(22.5 + 45 * j)), math.sin(math.radians(22.5 + 45 * j))
            u, v = 1.55 * c, 1.3 * d + (1.15 if d > 0 else -1.15)
            og.append((u, y0 + v, 0) if i % 2 else (0, y0 + v, u))
        m.rura("Lancuch", STAL_J if i % 2 else STAL, og, .58, obrot=45, zamknij=True, gora=(0, 0, 1) if i % 2 else (1, 0, 0))

    # pęknięcie: gwiazda rys z odpryskami, z przodu i z tyłu
    p = Plotno(.25, -18, 18, 8, 36)
    los = np.random.RandomState(4)
    sx, sy = -1.5, 19.5
    for i in range(9):
        a, r, pkt = 40 * i + los.uniform(-9, 9), 0, [(sx, sy)]
        dl = los.uniform(11, 17) if i % 2 else los.uniform(6, 10)
        while r < dl:
            r += los.uniform(2.0, 3.6)
            b = math.radians(a + los.uniform(-15, 15))
            pkt.append((sx + r * math.cos(b), sy + r * math.sin(b)))
        p.maluj(RYSA, p.lin(pkt, [.95 - .7 * j / len(pkt) for j in range(len(pkt))]))
        if len(pkt) > 3:
            b = math.radians(a + (38 if i % 4 < 2 else -38))
            p.maluj(RYSA, p.lin([pkt[2], (pkt[2][0] + 2.4 * math.cos(b), pkt[2][1] + 2.4 * math.sin(b)), (pkt[2][0] + 4.6 * math.cos(b - .3), pkt[2][1] + 4.6 * math.sin(b - .3))], [.55, .45, .2]))
    for r0, od, do in ((3.2, 20, 130), (3.6, 170, 300), (6.4, -30, 40), (6.8, 95, 160)):
        p.maluj(RYSA, p.lin(p.luk(sx, sy, r0, r0, od, do, 5), .45))
    p.maluj("9FE2FF", p.wiel([(sx - 1.4, sy + .9), (sx + .6, sy + 1.7), (sx + 1.6, sy - .3), (sx - .2, sy - 1.6)]))
    m.naklej("Pekniecie", p, -19.4, na="Szyba", odsun=.3)
    m.warstwa("Pekniecie@tyl").naklej("Pekniecie@tyl", p, -19.4, na="Szyba", odsun=.3).obroc("Pekniecie@tyl", (0, 180, 0), (0, 0, 0))
    return m


if __name__ == "__main__":
    kapsula().zapisz("kapsula", wys=5.0)
