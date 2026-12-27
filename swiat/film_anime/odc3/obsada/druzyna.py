# -*- coding: utf-8 -*-
"""Znani aktorzy w odcinku 3: modele z odcinków 1 i 2 (kości i dawne miny bez zmian, bez swetrów) z nowymi minami i w koszulkach drużyny.
python -B swiat/film_anime/odc3/obsada/druzyna.py [id …] → pisklak.luau, mama.luau, tata.luau, goryl.luau, golab.luau, pajeczyca.luau
Koszulkę (kości Koszulka, KoszulkaL, KoszulkaP) widać dopiero po o.widac = A.widac(g, "Koszulka"). Miny w_lewo i w_prawo: strony postaci (lewo = −X).

pisklak: w_lewo, w_prawo, w_gore, w_dol, wesola (oczy otwarte, uśmiech), usmiech (najszerszy, oczy w łuczki), drzy (ten sam uśmiech, który pęka), lzy_usmiech (łuczki i strumyki łez), wzruszony (wielkie mokre oczy i uśmiech), duma, pusto (gaśnie światło w oczach).
mama: spojrzenia i niepokoj. tata, golab: spojrzenia i szok. goryl: zwykla (łagodny olbrzym) i spojrzenia, placz (oczy pełne łez), szloch (zamknięte, dwie rzeki), wstyd.
pajeczyca: spojrzenia, niewyspana, wstyd_lewo i wstyd_prawo (rumieniec, wzrok w bok); źrenice przesuwa aktorzy_obsada.luau.txt. Kości PowiekiSince (sińce) i DrutyWlosy (druty wbite w kokardę) widać po minie niewyspana."""
from koszulki import *  # noqa: F401,F403
import klocki, golab as G, goryl as R, mama as M, pajeczyca as S, pisklak as P, tata as T  # noqa: E402

OKO, BIALY, WODA, WODA_J, ROZ = P.OKO, P.BIALY, P.WODA, P.WODA_J, P.ROZ


def usun_kosci(m, *poczatki):
    """zdejmuje z modelu kości o tych początkach nazw (swetry z odcinka 2)"""
    zle = {n for n, _, _ in m.kosci if n.startswith(poczatki)}
    m.kosci = [q for q in m.kosci if q[0] not in zle]
    for k in [k for k, (n, _) in m.w.items() if n in zle]:
        for d in (m.w, m.wiel, m.pola, m.sciany):
            d.pop(k, None)
    return m


def spojrzenie(mina, bok=1.0, gora=1.0):
    """→ przesunięcie tęczówki na płótnie (x patrzącego, więc lewo postaci to plus)"""
    return dict(w_lewo=(bok, 0), w_prawo=(-bok, 0), w_gore=(0, gora), w_dol=(0, -gora)).get(mina, (0, 0))


def brew(m, mina, os_, dl, gr, kat, luk, gleb, k3=.3, barwa=OKO, ksz=None, prof=None):
    """bryły nad oczami jak w odcinku 1: środek (x od osi, y), długość, grubość, kąt (+ gniew, − smutek), wygięcie w górę; gleb(X, Y) → z"""
    for s in (-1, 1):
        c, pkt = math.radians(kat), []
        for f in (-1, -.55, 0, .55, 1):  # od nosa na zewnątrz
            u, v = f * dl / 2, luk * (1 - f * f)
            X, Y = os_[0] + u * math.cos(c) - v * math.sin(c), os_[1] + u * math.sin(c) + v * math.cos(c)
            pkt.append((s * X, Y, gleb(X, Y)))
        g = prof or ((1.0, 1.1, 1.0, .75, .3) if kat > 0 else (.55, .95, 1.05, .85, .4))
        m.rura("Mina_" + mina, barwa, pkt, [(gr * q, k3) for q in g], ksztalt=ksz or KS, gora=(0, 1, 0))


# ================================================================ PISKLAK
MINY_P = ("w_lewo", "w_prawo", "w_gore", "w_dol", "wesola", "usmiech", "drzy", "lzy_usmiech", "wzruszony", "duma", "pusto")
BRWI_P = dict(w_lewo=((4.0, 22.5), 2.5, .34, -8, .3), w_prawo=((4.0, 22.5), 2.5, .34, -8, .3), w_gore=((4.0, 23.1), 2.8, .36, -13, .5), w_dol=((4.0, 22.0), 2.7, .34, -15, .2), wesola=((4.1, 22.9), 2.9, .36, -6, .5),
              usmiech=((4.2, 23.1), 3.1, .4, -5, .6), drzy=((4.1, 22.8), 4.0, .46, -24, .45), lzy_usmiech=((4.1, 22.9), 3.9, .44, -20, .5), wzruszony=((4.1, 23.1), 3.5, .42, -15, .6), duma=((4.2, 23.0), 3.3, .44, 5, .5), pusto=((4.0, 22.3), 2.6, .34, -5, .1))


def oczy_p(p, mina):
    if mina == "wesola":
        P.oczy(p, "zwykla")
    if mina == "wzruszony":
        P.oczy(p, "smutek")
    for s in (-1, 1):  # s = 1: prawa strona patrzącego
        x, y = s * P.OX, P.OY
        wn = lambda d: x - s * d  # d kostek w stronę dzioba
        if mina in ("usmiech", "duma", "drzy", "lzy_usmiech"):
            if mina == "lzy_usmiech":  # pod łuczkiem woda, z zewnętrznego kącika strumyk po policzku
                sr = np.interp(p.Y, [12.0, 14.2, 16.0, 17.6], [2.45, 2.75, 2.7, 2.2])
                st = (np.abs((p.X - x) * s - sr - .16 * np.sin(p.Y * 2.3 + s)) < np.interp(p.Y, [12.0, 13.4, 15.8, 17.4], [1.15, .95, .72, .5])) & (p.Y < 17.6)
                wo = p.el(x, y - 1.35, 2.5, 2.7) & ~p.el(x, y - 2.35, 2.55, 2.75) & p.pas(y0=y - 1.6)
                st |= wo
                p.maluj(WODA, st).maluj(WODA_J, st & (np.abs((p.X - x) * s - sr + .34) < .2) & (p.Y < 16.4) | wo & p.el(x - .4, y + .1, 1.3, .32)).maluj(BIALY, st & (p.el(x + s * 2.5, 15.6, .3, .42) | p.el(x + s * 2.7, 13.9, .34, .5)))
            skos = dict(usmiech=0, duma=-.25, drzy=.42, lzy_usmiech=.3)[mina]  # wewnętrzny koniec wyżej: smutek
            pkt = []
            for i, (a, b) in enumerate(p.luk(x, y - 1.35, 2.7, 2.95 if mina != "drzy" else 2.6, 10, 170)):
                b += skos * s * (x - a) / 2.2
                if mina == "drzy":
                    b += .26 * math.sin(i * .92 + s)
                pkt.append((a, b))
            p.maluj(OKO, p.lin(pkt, [.5 + .82 * math.sin(math.pi * i / 24) for i in range(25)]))
            if mina == "drzy":  # łzy zbierają się na obu końcach łuczków
                for d, dy, r in ((-2.75, -1.75, .82), (2.35, -.9, .56)):
                    kr = p.el(wn(d), y + dy, r, r * 1.1) | p.wiel([(wn(d) - r * .8, y + dy + .3), (wn(d) + r * .8, y + dy + .3), (wn(d), y + dy + r * 2.0)])
                    p.maluj(WODA, kr).maluj(WODA_J, kr & p.el(wn(d) + .1, y + dy - .25, r * .6, r * .5)).maluj(BIALY, p.el(wn(d) - r * .35, y + dy + .15, r * .3, r * .36))
        elif mina in ("w_lewo", "w_prawo", "w_gore", "w_dol", "pusto"):
            rx, ry = 2.7, 3.35
            oko, bia = p.el(x, y, rx, ry, 2.35), p.el(x, y - .1, rx - .42, ry - .48, 2.25)
            p.maluj(OKO, oko)
            if mina == "pusto":  # to samo oko, tylko bez światła
                p.maluj("2F3B74", bia).maluj("41528F", bia & p.pas(y1=y + 1.0)).maluj("566BA8", bia & p.pas(y1=y - .6)).maluj("7388BE", bia & p.pas(y1=y - 1.9))
                p.maluj("8EA2D0", bia & ~p.el(x, y + .55, rx - .3, ry - .5, 2.2) & p.pas(y1=y - 1.6)).maluj("191A3C", p.el(x, y - .1, 1.0, 1.4))
            else:
                dx, dy = spojrzenie(mina, 1.02, 1.12)
                p.maluj(BIALY, bia).maluj("D3DCF8", bia & p.pas(y0=y + 1.5))
                t = lambda r1, r2, a=0, b=0: p.el(x + dx + a, y - .15 + dy + b, r1, r2, 2.2) & bia
                p.maluj("2A3990", t(1.95, 2.5)).maluj("4569DE", t(1.75, 2.3) & p.pas(y1=y + dy + .45)).maluj("76AAFF", t(1.7, 2.25) & p.pas(y1=y + dy - .9)).maluj("BFE8FF", t(1.6, 2.15) & ~p.el(x + dx, y + dy + .55, 1.8, 2.3) & p.pas(y1=y + dy - .9))
                p.maluj("14122E", t(1.02, 1.42, 0, .15))
                P.blyski(p, x + dx, y + dy, (-.72, 1.05, .78, .88), (.85, -1.2, .42, .46))
                if mina == "w_dol":  # powieka opuszczona razem ze wzrokiem
                    p.usun(p.wiel([(wn(3.4), y + 6), (wn(3.4), y + 1.35), (wn(0), y + 1.75), (wn(-3.4), y + .9), (wn(-3.4), y + 6)]))
                    p.maluj(OKO, p.lin([(wn(2.6), y + 1.35), (wn(.8), y + 1.8), (wn(-1.2), y + 1.65), (wn(-2.95), y + .8)], [.6, .85, .85, .5]))
            if mina != "w_dol":
                p.maluj(OKO, p.lin(p.luk(x, y - .1, rx - .15, ry - .1, 28, 152), .62))
        elif mina == "wesola":  # policzek unosi dolną powiekę
            cie = p.el(x + s * .1, y - 4.75, 3.7, 2.75, 2.2)
            p.usun(cie & p.pas(y1=y)).maluj(OKO, p.lin(p.luk(x + s * .1, y - 4.75, 3.5, 2.75, 48, 132), .42))
        # uśmiech w kącikach dzioba i rumiane policzki
        if mina in ("usmiech", "duma", "lzy_usmiech"):
            w = .72 if mina == "duma" else 1.0
            p.maluj(OKO, p.lin([(s * 2.0, 15.45), (s * (2.0 + 1.05 * w), 15.55), (s * (2.0 + 1.9 * w), 16.1 + .1 * w), (s * (2.0 + 2.3 * w), 16.3 + .75 * w)], [.3, .5, .5, .24]))
        elif mina == "drzy":
            p.maluj(OKO, p.lin([(s * 2.0, 15.75), (s * 2.6, 15.35), (s * 3.2, 15.8), (s * 3.75, 15.4), (s * 4.3, 15.95)], [.3, .46, .46, .42, .24]))
        if mina in ("usmiech", "duma", "wzruszony", "wesola"):
            p.maluj(ROZ, p.el(s * 6.35, 14.85, 1.55, .95))
            if mina != "wesola":
                for i in (-1, 0, 1):
                    p.maluj("FF7F9C", p.lin([(s * 6.35 + i * .8 + .2, 15.35), (s * 6.35 + i * .8 - .2, 14.4)], .26))


def pisklak():
    m = P.pisklak()
    for n in MINY_P:
        m.kosc("Mina_" + n, "Glowa", (0, 1.456, -.57), stale=True)
        p = Plotno(.125, -8.75, 8.75, 11.75, 24.5)
        oczy_p(p, n)
        m.naklej("Mina_" + n, p, -7, na="Glowa", odsun=.14)
        os_, dl, gr, kat, luk = BRWI_P[n]
        brew(m, n, os_, dl, gr, kat, luk, lambda X, Y: -7.3 + max(0, Y - 21.8) * .5 + max(0, X - 5.3) * .8, ksz=[(1, .55), (.55, 1), (-.55, 1), (-1, .55), (-1, -.55), (-.55, -1), (.55, -1), (1, -.55)])
    TU = [(1.7, 3.6, 3.2, 1.5), (2.9, 5.7, 5.0, 2.2), (4.8, 6.9, 6.0, 2.7), (7.4, 6.9, 6.0, 2.7), (10.4, 6.0, 5.3, 2.4), (13.8, 4.9, 4.3, 1.9)]
    m.kosc("Koszulka", "Tulow", (0, .4, 0)).pary(("Koszulka#", "Skrz#1", (.46, .94, 0)))
    koszulka_na(m, "Koszulka", TU, 2.7, 11.6, .5, "2", 6.6, .64, kolnierz=.6, lamowka=.55, tyl=(7.3, .6))
    koszulka_na(m, "KoszulkaL", [(6.3, .9, 1.7, .6, -6.7, 0), (7.1, 1.3, 2.3, .85, -6.7, 0), (9.6, 1.4, 2.45, .9, -6.7, 0), (11.7, 1.2, 2.0, .75, -6.5, 0), (12.7, .7, 1.1, .45, -6.2, 0)], 8.4, 12.2, .4, lamowka=.5)
    m.obroc("KoszulkaL", (0, 0, -22), (-5.8, 11.8, 0))
    return m.odbij("KoszulkaL")


# ================================================================ MAMA I TATA (ta sama budowa oka)
def oko_rodzica(p, mina, X, rx, ry, powieka, rzesy):
    """X: moduł postaci (OX, OY); oko z białkiem i tęczówką, która patrzy tam, gdzie mówi mina"""
    for s in (-1, 1):
        x, y = s * X.OX, X.OY
        wn = lambda d: x - s * d
        obr, w = p.el(x, y, rx, ry, 2.3), p.el(x, y - .1, rx - .33, ry - .37, 2.2)
        p.maluj(OKO, obr).maluj(BIALY, w).maluj("D3DCF8", w & p.pas(y0=y + 1.15))
        if mina == "szok":
            p.maluj("3C5BD0", p.el(x, y - .05, .62, .7)).maluj("14122E", p.el(x, y - .05, .42, .48)).maluj(BIALY, p.el(x - .2, y + .18, .17, .18))
            continue
        nie = mina == "niepokoj"
        dx, dy = (0, -.2) if nie else spojrzenie(mina, .8, .8)
        r1, r2 = (1.22, 1.5) if nie else (1.48, 1.9)
        t = lambda a=1.0, b=1.0, u=0, v=0: p.el(x + dx + u, y - .1 + dy + v, r1 * a, r2 * b, 2.2) & w
        p.maluj("34409A", t()).maluj("4F72E2", t(.92, .92) & p.pas(y1=y + dy + .35)).maluj("82B2FF", t(.9, .9) & p.pas(y1=y + dy - .65)).maluj("C8ECFF", t(.88, .88) & ~p.el(x + dx, y + dy + .5, r1 * .95, r2 * .92) & p.pas(y1=y + dy - .6))
        p.maluj("14122E", t(.5, .55, 0, .1)).maluj(BIALY, p.el(x + dx - .55, y + dy + .72, .5, .56, 2.6) & w).maluj(BIALY, p.el(x + dx + .6, y + dy - .82, .28, .32, 2.6) & w)
        if nie:  # woda na dolnej powiece, światło drży
            p.maluj(BIALY, p.el(x + .35, y + .05, .26, .28) & w).maluj(WODA, w & (p.Y < y - 1.75 + .16 * np.sin(p.X * 3.4)))
        else:
            h = {"w_gore": 2.1, "w_dol": .75}.get(mina, 1.45)
            po = obr & p.wiel([(wn(3), y + 4), (wn(3), y + h + .1), (wn(-3), y + h - .15), (wn(-3), y + 4)])
            p.maluj(powieka, po).maluj(OKO, obr & ~p.el(x, y, rx - .22, ry - .22, 2.3) & p.pas(y0=y + h - .2)).maluj(OKO, p.lin([(wn(1.9), y + h), (wn(0), y + h + .25), (wn(-2.05), y + h - .25)], [.35, .6, .5]))
        if rzesy:
            for a, b, c, d in ((-1.65, 1.75, -2.6, 2.7), (-1.95, 1.05, -3.05, 1.65), (-1.1, 2.4, -1.7, 3.45)) if nie or mina == "w_gore" else ((-1.75, 1.1, -3.0, 1.75), (-1.95, .5, -3.2, .75), (-1.35, 1.75, -2.25, 2.7)):
                p.maluj(OKO, p.lin([(wn(a), y + b), (wn(c), y + d)], [.55, .2]))
    if mina in ("niepokoj", "szok"):  # kropla potu na skroni
        kr = p.el(-5.35, 34.0, .62, .7) | p.wiel([(-5.9, 34.25), (-4.8, 34.25), (-5.25, 35.55)])
        p.maluj("3FA2F0", kr).maluj(WODA, kr & p.el(-5.3, 34.1, .42, 1.1)).maluj(BIALY, p.el(-5.5, 34.2, .15, .24))


SPOJRZENIA = ("w_lewo", "w_prawo", "w_gore", "w_dol")


def mama():
    m = M.mama()
    B = dict(w_lewo=((3.5, 35.2), 2.5, .22, -6, .35), w_prawo=((3.5, 35.2), 2.5, .22, -6, .35), w_gore=((3.5, 35.6), 2.6, .23, -10, .45), w_dol=((3.5, 34.9), 2.5, .22, -11, .3), niepokoj=((3.35, 35.3), 3.0, .29, -23, .4))
    for n in SPOJRZENIA + ("niepokoj",):
        m.kosc("Mina_" + n, "Glowa", (0, 2.826, -.5), stale=True)
        p = Plotno(.125, -7, 7, 26.5, 37)
        oko_rodzica(p, n, M, *((2.12, 2.75) if n == "niepokoj" else (2.05, 2.65)), M.CIEN_POW, True)
        m.naklej("Mina_" + n, p, -5.7, na="Glowa", odsun=.14)
        os_, dl, gr, kat, luk = B[n]
        brew(m, n, os_, dl, gr, kat, luk, lambda X, Y: -5.95 + max(0, Y - 34.8) * .5 + max(0, X - 4.3) * .8, k3=.25, prof=(.6, 1, 1.05, .85, .4))
    TU = [(1.8, 3.8, 3.5, 1.6), (3.2, 6.0, 5.4, 2.4), (6.8, 7.3, 6.4, 2.9), (11.0, 7.4, 6.5, 2.9), (16.0, 6.6, 5.8, 2.6), (20.5, 6.1, 5.3, 2.4), (24.0, 5.9, 4.9, 2.3), (27.6, 4.5, 4.1, 1.8)]
    m.kosc("Koszulka", "Tulow", (0, .55, 0)).pary(("Koszulka#", "Skrz#1", (.58, 2.18, 0)))
    koszulka_na(m, "Koszulka", TU, 5.2, 24.6, .55, "6", 14.6, 1.05, kolnierz=.9, lamowka=.7)
    koszulka_na(m, "KoszulkaL", [(14.2, .9, 1.9, .6, -7.3, 0), (15.6, 1.25, 2.5, .85, -7.3, 0), (19.5, 1.4, 2.7, .95, -7.2, 0), (22.8, 1.5, 2.5, 1.0, -6.7, 0), (25.0, 1.2, 1.8, .75, -6.0, 0), (26.0, .7, 1.0, .4, -5.4, 0)], 18.4, 25.2, .42, lamowka=.6)
    m.obroc("KoszulkaL", (0, 0, -10.5), (-6.44, 24.2, 0))
    return m.odbij("KoszulkaL")


def tata():
    m = usun_kosci(T.tata(), "Sweter")
    B = dict(w_lewo=((3.6, 35.2), 3.9, .72, -3, .45), w_prawo=((3.6, 35.2), 3.9, .72, -3, .45), w_gore=((3.6, 35.6), 3.9, .72, -9, .6), w_dol=((3.6, 34.9), 3.9, .74, -13, .35), szok=((3.7, 36.0), 3.9, .72, -12, .8))
    for n in SPOJRZENIA + ("szok",):
        k = "Mina_" + n
        m.kosc(k, "Glowa", tuple(v for v in dict((a, c) for a, _, c in m.kosci)["Mina_zwykla"]), stale=True)
        p = Plotno(.125, -7, 7, 26.5, 37)
        oko_rodzica(p, n, T, *((2.2, 2.7) if n == "szok" else (2.05, 2.55)), "A9B4E6", False)
        m.naklej(k, p, -5.7, na="Glowa", odsun=.14)
        os_, dl, gr, kat, luk = B[n]
        brew(m, n, os_, dl, gr, kat, luk, lambda X, Y: -6.05 + max(0, Y - 34.8) * .5 + max(0, X - 4.3) * .8, k3=.42, prof=(.75, 1.05, 1.1, .85, .35))
    K_ = T.K
    st = dict((a, c) for a, _, c in m.kosci)
    m.kosc("Koszulka", "Tulow", st["Tulow"]).kosc("KoszulkaL", "SkrzL1", st["SkrzL1"]).kosc("KoszulkaP", "SkrzP1", st["SkrzP1"])
    koszulka_na(m, "Koszulka", T.TULOW, 4.6, 22.6, .6, "10", 12.4, 1.08, lamowka=.75)
    koszulka_na(m, "KoszulkaL", T.SKRZ1, 17.2, 24.4, .45, lamowka=.65)
    return m.odbij("KoszulkaL")


# ================================================================ GOŁĄB
def oczy_golebia(m, n):
    k = "Mina_" + n
    p = Plotno(.2, -7, 7, 29, 41)
    for s in (-1, 1):
        x, y = s * G.OX, G.OY
        wn = lambda d: x - s * d
        cale, bia = p.el(x, y, 2.75, 2.85, 2.2), p.el(x, y, 2.3, 2.4, 2.2)
        p.maluj(G.OKO, cale).maluj("FFF4E2", bia)
        if n == "szok":
            p.maluj("E9D9D2", bia & p.pas(y0=y + 1.4)).maluj(G.TECZ, p.el(wn(.3), y - .1, .8, .85)).maluj(G.OKO, p.el(wn(.3), y - .1, .5, .55)).maluj(G.TECZ_J, p.el(wn(.3) + .4, y - .6, .2, .2)).maluj(BIALY, p.el(wn(.3) - .25, y + .2, .22, .22)).maluj(G.TECZ_C, p.lin(p.luk(wn(.3), y - .1, .8, .85, 30, 150), .2))
            continue
        dx, dy = spojrzenie(n, .72, .55)
        dx += wn(.25) - x
        t = p.el(x + dx, y - .35 + dy, 1.6, 1.7) & bia
        p.maluj(G.TECZ_C, t).maluj(G.TECZ, t & p.pas(y1=y + dy - .1)).maluj(G.TECZ_J, t & p.el(x + dx, y - 1.3 + dy, 1.2, .7))
        p.maluj(G.OKO, p.el(x + dx, y - .45 + dy, .82, .95) & bia).maluj(BIALY, (p.el(x + dx - .55, y - .05 + dy, .45, .45) | p.el(x + dx + .7, y - 1.15 + dy, .24, .24)) & bia)
        g = y + {"w_gore": 1.15, "w_dol": .05}.get(n, .6)
        p.maluj(G.POWIEKA, cale & p.wiel([(wn(4), y + 5), (wn(4), g + .1), (wn(-4), g - .35), (wn(-4), y + 5)]))
        p.maluj(G.OKO, p.lin([(wn(2.75), g + .05), (wn(-2.4), g - .15), (wn(-3.35), g - .75)], [.6, .8, .35]))
        p.maluj(G.GLOWA, cale & ~p.el(x, y + .55, 2.75, 2.85, 2.2) & p.pas(y1=y - 1.2)).maluj(G.OKO, p.lin(p.luk(x, y + .55, 2.6, 2.75, 212, 328), .38))
    m.naklej(k, p, 0, na="Glowa", odsun=.14)
    yb, kat, luk = {"w_gore": (38.4, -5, .4), "w_dol": (37.2, -4, .1), "szok": (39.2, -12, .8)}.get(n, (37.55, -3, .15))
    brew(m, n, (G.OX + .1, yb), 5.1, .62, kat, luk, lambda X, Y: m.przod(G.LEB, X, Y) - .3, k3=.42, barwa=G.BREW, prof=(.85, 1.1, 1.05, .85, .3))
    for s in (-1, 1):  # woskówka jak w odcinku 1
        m.sciete(k, G.WOSK, [(31.9, .6, .8, .35, s * .66, -7.4), (32.5, .95, 1.1, .5, s * .7, -7.4), (33.2, .9, 1.0, .46, s * .66, -7.0), (33.7, .45, .55, .25, s * .58, -6.7)])


def golab():
    m = G.golab()
    for n in SPOJRZENIA + ("szok",):
        m.kosc("Mina_" + n, "Glowa", (0, 2.98, -.46), stale=True)
        oczy_golebia(m, n)
    BL = [(12.6, 6.9, 6.7, 2.9, 0, .3), (13.2, 7.4, 7.2, 3.1, 0, .3), (15.0, 7.4, 7.2, 3.1, 0, .1), (17.4, 7.3, 8.1, 3.1, 0, -1.1), (19.4, 7.6, 8.7, 3.4, 0, -1.8), (21.8, 7.8, 8.8, 3.5, 0, -2.1), (24.4, 7.2, 8.1, 3.2, 0, -1.6), (27, 5.7, 6.1, 2.6, 0, -.6)]
    m.kosc("Koszulka", "Klatka", (0, 1.45, 0)).pary(("Koszulka#", "Skrz#1", (.62, 2.02, 0)))
    koszulka_na(m, "Koszulka", BL, 11.9, 25.4, 1.15, "4", 17.6, .86, lamowka=.6, tyl=(19.2, 1.1), dx=2.5)  # z boku, bo na środku wisi gwizdek
    koszulka_na(m, "KoszulkaL", [(15.4, 1.6, 1.8, .7, -7.3, 0), (16.6, 2.05, 2.4, .85, -7.3, 0), (21, 2.35, 2.8, 1.0, -7.3, 0), (24, 2.35, 2.8, 1.0, -7.2, 0), (25.9, 1.6, 2.0, .8, -6.4, 0)], 17.6, 25.2, .5, lamowka=.7)
    return m.odbij("KoszulkaL")


# ================================================================ GORYL
FIOLETY = ("4B2596", "6A35B8", "9A48DC", "C870F0", "F4B4FC")


def oczy_goryla(m, n):
    k = "Mina_" + n
    p = Plotno(.125, -8, 8, 44, 60)
    for s in (-1, 1):
        x, y = s * R.OX, R.OY
        wn = lambda d: x - s * d
        if n == "szloch":  # oczy zaciśnięte z płaczu, spod powiek leją się dwie rzeki
            st = (np.abs(p.X - x) < 2.35 + .12 * np.sin(p.Y * 3.0 + s)) & (p.Y < y - .6 - .35 * ((p.X - x) / 2.3) ** 2) & (p.Y > 44.5)
            p.maluj("6CC4FF", st).maluj(WODA, st & (np.abs(p.X - x) < 1.95)).maluj(WODA_J, st & ((np.abs(p.X - x + .9 + .12 * np.sin(p.Y * 2.2)) < .24) | (np.abs(p.X - x - .75 + .12 * np.sin(p.Y * 2.6)) < .16)))
            p.maluj(R.SKORA_J, p.el(x, y + .35, 2.7, 1.5, 2.2) & p.pas(y0=y - .3))
            p.maluj(OKO, p.lin(p.luk(x, y + 1.0, 2.7, 1.75, 192, 348), [.7 + .7 * math.sin(math.pi * i / 24) for i in range(25)]))
            for a, b, c, d in ((-2.4, .5, -3.4, 1.1), (-2.3, -.2, -3.3, -.35), (2.2, .75, 2.75, 1.35)):  # zmarszczki od zaciskania
                p.maluj(OKO, p.lin([(wn(a), y + b), (wn(c), y + d)], [.5, .22]))
            continue
        if n == "placz":  # wielkie, pełne po brzegi
            y += .3
            p.maluj(OKO, p.el(x, y, 3.15, 3.8, 2.25))
            t = p.el(x, y - .1, 2.7, 3.3, 2.2)
            for b, h in zip(FIOLETY, (9, 1.2, .2, -.9, -2.0)):
                p.maluj(b, t & p.pas(y1=y + h))
            p.maluj("231040", p.el(x, y + .35, 1.3, 1.75))
            fala = y - .75 + .3 * np.sin((p.X - x) * 2.3 + .5)
            p.maluj(WODA, t & (p.Y < fala)).maluj("A9E2FF", t & (p.Y < fala - 1.1)).maluj(WODA_J, t & (p.Y < fala) & (p.Y > fala - .42))
            for dx, dy, a, b in ((-.95, 1.55, 1.15, 1.3), (1.1, .55, .66, .76), (-1.25, -.35, .42, .46), (1.25, 1.95, .4, .44), (.2, -1.9, .5, .4), (-1.0, -2.1, .3, .3)):
                p.maluj(BIALY, p.el(x + dx, y + dy, a, b, 2.5))
            p.maluj(OKO, p.lin(p.luk(x, y, 2.95, 3.6, 25, 155), .75))
            continue
        rx, ry = 2.8, 2.75
        obr, w = p.el(x, y, rx + .3, ry + .3, 2.25), p.el(x, y, rx - .1, ry - .1, 2.2)
        p.maluj(OKO, obr).maluj("F8F3FF", w).maluj("D9CEF2", w & p.pas(y0=y + .9))
        dx, dy = (0, -.95) if n == "wstyd" else spojrzenie(n, .95, .85)
        t = lambda a=1.0, b=1.0, u=0, v=0: p.el(x + dx + u, y + dy - .15 + v, 1.7 * a, 2.0 * b, 2.2) & w
        for b, h, q in zip(FIOLETY, (9, .7, .0, -.75, -1.25), (1, .94, .9, .88, .8)):
            p.maluj(b, t(q, q) & p.pas(y1=y + dy + h))
        p.maluj("231040", t(.52, .56, 0, .15)).maluj(BIALY, (p.el(x + dx - .62, y + dy + .75, .6, .66, 2.5) | p.el(x + dx + .72, y + dy - .85, .32, .36)) & w)
        a, b = {"w_gore": (2.15, 2.0), "w_dol": (.35, .1), "wstyd": (.75, -.25)}.get(n, (1.35, .95))  # powieka przy nosie i na zewnątrz
        p.maluj(R.SKORA_C, obr & p.wiel([(wn(4), y + 5), (wn(4), y + a + .1), (wn(-4), y + b - .15), (wn(-4), y + 5)])).maluj(OKO, p.lin([(wn(3.0), y + a), (wn(0), y + (a + b) / 2 + .25), (wn(-3.1), y + b - .1)], [.55, .8, .6]))
        p.maluj(R.SKORA_C, p.lin(p.luk(x, y + .2, 2.6, 3.4, 230, 310, 12), .32))
    m.naklej(k, p, -14.1, odsun=.16)
    s1 = lambda *a: (a, a)
    R.wal(m, n, s1(*dict(zwykla=(3.6, 56.7, 6.6, 1.15, -5, .5), w_lewo=(3.6, 56.7, 6.6, 1.15, -5, .5), w_prawo=(3.6, 56.7, 6.6, 1.15, -5, .5), w_gore=(3.6, 57.7, 6.6, 1.1, -9, .8), w_dol=(3.6, 56.3, 6.6, 1.15, -9, .4),
                         placz=(3.7, 58.0, 6.2, 1.1, -22, .8), szloch=(3.7, 56.5, 6.6, 1.2, -25, .7), wstyd=(3.6, 56.6, 6.4, 1.1, -19, .6))[n]))
    if n in ("placz", "szloch"):  # rzeki po policzkach obok pyska
        g = 1.0 if n == "placz" else 1.55
        for s in (-1, 1):
            pk = [(s * 5.2, 50.4, -14.35), (s * 5.95, 48.6, -14.6), (s * (6.2 + .3 * g), 46.2, -14.4), (s * (6.2 + .3 * g), 43.4, -13.7), (s * 6.1, 41.2, -13.2)]
            m.rura(k, WODA, pk, [(.3, .5 * g), (.4, .9 * g), (.5, 1.05 * g), (.45, .95 * g), (.15, .2)], ksztalt=KS, gora=(0, 0, -1))
            m.rura(k, WODA_J, [(a - .25 * g, b, c - .42) for a, b, c in pk[:4]], [(.1, .1), (.14, .22 * g), (.14, .26 * g), (.1, .1)], ksztalt=KS, gora=(0, 0, -1))
            m.kloc(k, BIALY, (s * (6.2 + .3 * g) + .35 * g, 45.4, -15.0), (.3, .8, .2))
    if n == "wstyd":  # rumieniec jak przy słodkiej minie i kropla potu
        for s in (-1, 1):
            m.sciete(k, R.ROZ, [(47.6, 1.0, .7, .45, s * 5.9, -13.6), (48.2, 1.75, 1.1, .75, s * 6.1, -13.7), (49.2, 1.75, 1.1, .75, s * 6.1, -13.7), (49.8, 1.0, .7, .45, s * 5.9, -13.6)])
            for a in (-1, 0, 1):
                m.kloc(k, "FF5F94", (s * 6.3 + a * .72, 48.7, -14.75), (.26, 1.1, .2), (0, 0, -24), bez="t")
        m.sciete(k, "7CCBFF", [(53.6, .45, .45, .2, -7.7, -12.0), (54.1, 1.0, .9, .45, -7.7, -12.0), (55.1, 1.05, .95, .45, -7.7, -12.0), (56.3, .6, .55, .25, -7.5, -11.8), (57.8, .08, .08, .03, -7.2, -11.5)])
        m.klocek(k, BIALY, -8.2, -7.8, 54.5, 55.2, -13.1, -12.8)


def goryl():
    m = R.goryl()
    for n in ("zwykla",) + SPOJRZENIA + ("placz", "szloch", "wstyd"):
        m.kosc("Mina_" + n, "Glowa", (0, 6.6, -1.75), stale=True)
        oczy_goryla(m, n)
    TU = [(20.8, 12.0, 10.2, 4.0, 0, .2), (24, 12.8, 11.4, 4.2, 0, -.2), (29, 13.4, 12.0, 4.4, 0, -.4), (34, 15.4, 12.6, 4.8, 0, -.5), (38, 18.0, 13.0, 5.2, 0, -.3), (42.4, 19.0, 12.6, 5.2, 0, -.2), (46.6, 16.2, 11.0, 4.6, 0, .9), (50.4, 10.6, 8.4, 3.6, 0, 1.8)]
    m.kosc("Koszulka", "Klatka", (0, 3.4, .1)).pary(("Koszulka#", "Reka#1", (2.45, 5.35, 0)))
    koszulka_na(m, "Koszulka", TU, 20.4, 48.8, .2, "1", 33.4, 2.0, lamowka=1.2, kolnierz=1.4)
    X = -19.6
    koszulka_na(m, "KoszulkaL", [(26.0, 4.2, 4.4, 1.6, X, 0), (28.6, 5.4, 5.6, 2.0, X, 0), (33.5, 6.2, 6.3, 2.3, X, 0), (37.5, 7.4, 7.4, 2.8, X, 0), (42.6, 8.4, 8.3, 3.2, X, 0), (47.0, 7.2, 7.2, 2.8, X + .5, 0), (49.8, 4.2, 4.6, 1.8, X + 1.4, 0)], 36.9, 48.4, 1.0, lamowka=1.2)
    return m.odbij("KoszulkaL")


# ================================================================ PAJĘCZYCA
MINY_S = SPOJRZENIA + ("wstyd_lewo", "wstyd_prawo", "niewyspana")


def oczy_pajeczycy(p, q, n):
    """jak w odcinku 2: p pod źrenicami, q nad nimi; źrenice to osobne kości"""
    rx, ry = S.RX, S.RY
    a, b = dict(w_gore=(3.4, 5.0), w_dol=(-.6, .9), niewyspana=(.6, -1.5), wstyd_lewo=(1.6, 1.2), wstyd_prawo=(1.6, 1.2)).get(n, (1.7, 3.7))  # powieka przy nosie i na zewnątrz
    for s in (-1, 1):
        x, y = s * S.OX, S.OY
        wn = lambda d: x - s * d
        oko, obr = p.el(x, y, rx, ry, 2.3), p.el(x, y, rx + .6, ry + .6, 2.3)
        p.maluj(S.OKO, obr).maluj(S.BIEL if n != "niewyspana" else "FFF0F2", oko).maluj(S.CIEN if n != "niewyspana" else "E8C4DC", oko & ~p.el(x, y - 1.6, rx, ry, 2.3))
        if n == "niewyspana":  # czerwone żyłki
            for ln in ([(-5.0, -2.2), (-4.0, -1.7), (-3.5, -2.3)], [(-4.6, -3.7), (-3.9, -3.2), (-3.0, -3.6)], [(4.7, -2.4), (3.9, -1.9), (3.4, -2.6)]):
                p.maluj("F0648C", oko & p.lin([(wn(u), y + v) for u, v in ln], [.36, .3, .16]))
        po = q.el(x, y, rx + .6, ry + .6, 2.3) & q.wiel([(wn(9), y + 12), (wn(9), y + a - .8), (wn(5), y + a), (wn(-5), y + b), (wn(-9), y + b + (.8 if b > a else -.6)), (wn(-9), y + 12)])
        for j, c in enumerate(("B55AD6", "A94FCF", "9C44C8", "8D3BC4") if n != "niewyspana" else ("8A5CB4", "7F50AA", "7446A0", "6A3C96")):
            q.maluj(c, po & q.pas(y1=y + 7.2 - j * .27 * (7.2 - min(a, b))))
        q.maluj("C85BDD" if n != "niewyspana" else "9A6CC0", po & ~q.el(x, y + 3.2, rx + .2, ry - .6)).maluj(S.ZLOTO if n != "niewyspana" else "B58A78", po & q.lin([(wn(5.2), y + a + 1.5), (wn(0), y + (a + b) / 2 + 1.9), (wn(-5.4), y + b + 1.5)], .35))
        q.maluj(S.OKO, q.lin([(wn(5.2), y + a), (wn(2.4), y + a + .35 * (b - a) + .3), (wn(-2.4), y + a + .75 * (b - a) + .3), (wn(-5.3), y + b), (wn(-8.4), y + b + (.9 if b > a else -.9))], [.7, 1.2, 1.5, 1.4, .3]))
        for u, v, c, d in ((-6.6, 1.0, -9.9, 2.4), (-6.0, .2, -9.7, -.2)) if n != "niewyspana" else ((-5.6, .3, -8.6, -2.6), (-4.6, -.2, -6.8, -3.6)):  # rzęsy; niewyspane opadają
            q.maluj(S.OKO, q.lin([(wn(u), y + b + v - .8), (wn(c), y + b + d)], [.95, .3]))
        p.maluj(S.OKO, p.lin([(wn(-4.4), y - 4.9), (wn(-6.2), y - 6.1)], [.7, .25]))
        # brwi
        yb, luk, kat = dict(niewyspana=(57.4, .3, 16) if s < 0 else (58.6, .4, 12), wstyd_lewo=(58.9, .6, 17), wstyd_prawo=(58.9, .6, 17), w_gore=(59.8, .8, 6), w_dol=(58.0, .5, 8)).get(n, (59.0, .6, -3))
        c0, pk = math.radians(kat), []
        for i in range(9):
            f = i / 4 - 1
            u, v = f * 3.0, luk * (1 - f * f)
            pk.append((s * (5.7 + u * math.cos(c0) + v * math.sin(c0)), yb - u * math.sin(c0) + v * math.cos(c0)))
        p.maluj(S.OKO, p.lin(pk, [.35, .8, 1.05, 1.1, 1.05, .95, .8, .6, .35]))


def usta_pajeczycy(m, p, n):
    if n[:5] == "wstyd":
        S.usta(m, p, "hmph")
    elif n == "niewyspana":  # rozmazana szminka, usta falą
        W = S.warga
        p.maluj(S.OKO, p.lin([(-6.6, W(6.6)), (-4.4, W(4.4) + .5), (-2.2, W(2.2) - .3), (0, W(0) + .35), (2.2, W(2.2) - .3), (4.4, W(4.4) + .5), (6.6, W(6.6) - .2)], [.3, .6, .75, .8, .75, .6, .3]))
        p.maluj(S.SZMINKA, p.wiel([(-3.0, W(3) + .5), (-1.1, 46.9), (0, 46.3), (1.2, 46.8), (3.9, W(3.9) + .9), (0, 45.9)])).maluj(S.SZMINKA_J, p.el(-1.2, 46.4, .5, .22)).maluj("F48AC0", p.lin([(3.4, 46.2), (5.2, 47.1)], [.5, .2]))
        for s in (-1, 1):
            p.maluj("E88AC0", p.el(s * 13.4, 45.4, 2.4, 1.1))
        p.maluj(S.OKO, p.el(8.9, 42.3, .5, .5))
    else:
        S.usta(m, p, "zwykla")


def male_pajeczycy(m, k, n):
    if n != "niewyspana":
        return S.male(m, k, "dama" if n[:5] == "wstyd" or n == "w_dol" else "zwykla")
    for i, (x, y) in enumerate(S.MALE):  # połowa już śpi
        for s in (-1, 1):
            r = (2.15, 2.0, 1.8)[i]
            q = lambda b, rx, ry, o=0: krazek_na(m, k, "Glowa", b, s * x, y, rx, ry, .14 + o)
            f, w = sciana_w(m, "Glowa", s * x, y)
            if (i, s) in ((0, 1), (2, -1), (1, -1)):
                q("B07CC8", r, r, .30)
                pk = [(s * x + r * 1.05 * math.cos(a), y - .55 * (-.6 + 1.7 * math.sin(a)) * r * .55) for a in [math.pi * j / 8 for j in range(9)]]
                m.rura(k, S.OKO, [np.array([u, v, f(u, v)]) + w * (.14 + .42) for u, v in pk], [.2, .34, .42, .46, .48, .46, .42, .34, .2], boki=4)
                continue
            q(S.OKO, r + .3, r + .3); q("FFF0F2", r, r, .06)
            pk = [(s * x + (r + .3) * math.cos(a), y - .15 + (r + .4) * math.sin(a)) for a in [math.pi * j / 10 for j in range(11)]]
            m.wielokat(k, [np.array([u, v, f(u, v)]) + w * (.14 + .36) for u, v in pk], "9A6CC0", w)


def druty_we_wlosach(m):
    """dwa druty do robótek wbite na krzyż w supeł kokardy, z jednego zwisa nitka"""
    k = "DrutyWlosy"
    m.kosc(k, "Glowa", (0, 6.75, -.2))
    for a, b in (((-7.0, 62.8, -13.4), (10.5, 97.5, -7.0)), ((8.2, 63.0, -13.2), (-8.0, 101.0, -5.6))):
        a, b = np.array(a), np.array(b)
        m.rura(k, S.ZLOTO, [a, a + (b - a) * .06, b], [.12, .72, .72], boki=6)
        kulka(m, k, ROZOWE, tuple(b), 1.9, boki=8, pas=3)
        kulka(m, k, S.ZLOTO_J, tuple(b + (b - a) / np.linalg.norm(b - a) * 1.7), .8, boki=6, pas=2)
    nitka(m, k, GAL_ROZ, krzywa([(4.6, 86.0, -9.4), (6.4, 84.6, -10.4), (6.9, 86.2, -8.6), (5.2, 87.0, -8.2), (4.8, 85.0, -10.0), (9.5, 78.0, -14.0), (15.5, 69.0, -16.0), (19.6, 60.0, -15.4), (20.6, 51.0, -14.6), (19.4, 42.5, -14.2), (20.6, 36.0, -13.6)], 26), .5, boki=5)


ROZOWE = "FF5CA8"


def pajeczyca():
    m = usun_kosci(S.pajeczyca(), "Sweter")
    k = "PowiekiSince"
    m.kosc(k, "Glowa", (0, 5.06, -1.72), stale=True)
    p = Plotno(.25, -18, 18, 40, 64)
    for s in (-1, 1):
        x, y = s * S.OX, S.OY
        dol = p.pas(y1=y - 1.0)
        p.maluj("B084D4", p.el(x, y - 1.5, S.RX + 1.5, S.RY + 1.0, 2.3) & dol).maluj("9A6CC0", p.el(x, y - 1.0, S.RX + 1.15, S.RY + .75, 2.3) & dol).maluj("7E50A8", p.lin(p.luk(x, y - 1.6, S.RX + .9, S.RY + .8, 215, 325), [.2 + .4 * math.sin(math.pi * i / 24) for i in range(25)]))
        p.usun(p.el(x, y, S.RX + .35, S.RY + .35, 2.3))
    m.naklej(k, p, -17.2, na="Glowa", odsun=.09)
    druty_we_wlosach(m)
    for n in MINY_S:
        k = "Mina_" + n
        m.kosc(k, "Glowa", (0, 5.06, -1.72), stale=True)
        m.warstwa(k + "@gora")
        p, q = Plotno(.25, -18, 18, 40, 64), Plotno(.25, -18, 18, 40, 64)
        oczy_pajeczycy(p, q, n)
        usta_pajeczycy(m, p, n)
        m.naklej(k, p, -17.2, na="Glowa", odsun=.14)
        m.naklej(k + "@gora", q, -17.2, na="Glowa", odsun=.55)
        male_pajeczycy(m, k, n)
    KOR = [(20, 8.8, 8.0, 3.2, 0, .3), (30.0, 9.4, 8.5, 3.3), (35.0, 9.8, 9.2, 3.6), (39.5, 7.6, 7.4, 2.9)]
    m.kosc("Koszulka", "Tulow", (0, 3.0, 0))
    koszulka_na(m, "Koszulka", KOR, 23.4, 38.8, .5, "8", 31.2, 1.12, lamowka=.7, kolnierz=1.1)
    st = dict((a, c) for a, _, c in m.kosci)
    for i, (x, y, z_) in enumerate(S.BARKI, 1):
        x = -x
        for q in "LP":
            m.kosc("Koszulka%s%d" % (q, i), "Reka%s%da" % (q, i), st["Reka%s%da" % (q, i)])
        koszulka_na(m, "KoszulkaL%d" % i, [(y - S.RAMIE - .5, 2.0, 2.0, .8, x, z_), (y - 12, 2.5, 2.5, 1.0, x, z_), (y - 4, 3.0, 3.0, 1.2, x, z_), (y + 1.5, 3.0, 3.0, 1.2, x, z_), (y + 3.4, 1.6, 1.6, .7, x, z_)], y - 10.5, y + 2.4, .55, lamowka=.7)
        m.odbij("KoszulkaL%d" % i)
    return m


WSZYSCY = {"pisklak": pisklak, "mama": mama, "tata": tata, "goryl": goryl, "golab": golab, "pajeczyca": pajeczyca}

if __name__ == "__main__":
    zszyj0 = klocki.zszyj
    for i_ in sys.argv[1:] or WSZYSCY:
        klocki.zszyj = P.bez_szpar if i_ == "pisklak" else zszyj0
        zapisz3(WSZYSCY[i_](), i_, kod="druzyna")
    klocki.zszyj = zszyj0
