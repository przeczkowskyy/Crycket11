# -*- coding: utf-8 -*-
"""Czas filmu z długości głosów (odcinki od 4; odcinek 3 ma własną kopię). PLAN mówi, co po czym następuje i jakie są oddechy, DL ile klatek trwa każda kwestia, reszta liczy się sama.
Zapis PLAN: „== scena światło” · „| ujęcie” cięcie · liczba: oddech w klatkach (ujemna: następna rzecz wchodzi w poprzednią) · „gNN”: kwestia (czas idzie dalej po niej) · „! nazwa opis”: zdarzenie w tej chwili („!+6 nazwa”: o 6 klatek później, „!-6 nazwa”: wcześniej; czas stoi)."""


class Sceny(dict):  # obrazy spoza filmu: SCENY["okladka"] działa, ale na liście scen ich nie ma, więc napisy, dźwięk i kontrola o nich nie wiedzą
    inne = {}

    def __missing__(self, n): return self.inne[n]


def policz(PLAN, DL, GLOSY, okladka="poludnie"):  # → sceny, zdarzenia [(klatka, nazwa, opis)], długość; dopisuje od i do_ każdej kwestii
    sc, zd, t, id = Sceny(), [], 0, None
    kw = {g["id"]: g for g in GLOSY}
    sc.inne = {"okladka": dict(od=0, do=1, n=1, swiatlo=okladka, ujecia=[0], opisy=["okładka"]), "proba": dict(od=0, do=60, n=60, swiatlo=okladka, ujecia=[0], opisy=["próba"])}
    for w in PLAN.strip().splitlines():
        z, _, r = w.strip().partition(" ")
        if z == "==":
            id, sw = r.split(); sc[id] = dict(od=t, do=t, swiatlo=None if sw == "-" else sw, ujecia=[], opisy=[])
        elif z == "|":
            sc[id]["ujecia"].append(t - sc[id]["od"]); sc[id]["opisy"].append(r)
        elif z[0] == "!":
            n, _, o = r.partition(" "); zd.append((t + int(z[1:] or 0), n, o.strip()))
        elif z in kw:
            kw[z].update(od=t, do=t + DL[z]); t += DL[z]
        else:
            t += int(z)
        sc[id]["do"] = t
    for s in sc.values(): s["n"] = s["do"] - s["od"]
    assert len({n for _, n, _ in zd}) == len(zd) and all("od" in g for g in GLOSY) and set(DL) == set(kw), "powtórzone zdarzenie albo kwestia bez miejsca w PLAN / bez długości w DL"
    return sc, sorted(zd, key=lambda q: q[0]), t


def szacuj(rom):  # klatki kwestii, której jeszcze nikt nie nagrał: dopasowane do 44 nagrań odcinka 3 (średnio ±6 klatek)
    import re
    m = len(re.findall(r"[aiueoāīūēō]|n(?![aiueoāīūēōy])", rom.lower())) + len(re.findall(r"[āīūēō]", rom.lower())); return round(11.3 + 3.4 * m + 8.2 * rom.count("…") + 1.3 * rom.count(",") + 5.3 * len(re.findall(r"[.!?](?=\s)", rom)))


def tabela(SC, ids=()):
    KL = SC.KL
    for id, s in SC.SCENY.items():
        if ids and id not in ids: continue
        print("\n%s  film %d–%d (%.1f s), światło %s" % (id, s["od"], s["do"], s["n"] / KL, s["swiatlo"]))
        r = [(u, 0, "| ujęcie %d: %s" % (i + 1, o)) for i, (u, o) in enumerate(zip(s["ujecia"], s["opisy"]))] + [(f - s["od"], 1, "! %s: %s" % (n, o)) for f, n, o in SC.ZDARZENIA if s["od"] <= f < s["do"]] + [(g["od"] - s["od"], 2, "%s–%d %s: %s  /  %s" % (g["id"], g["do"] - s["od"], g["kto"], g["jp"], g["en"])) for g in SC.GLOSY if s["od"] <= g["od"] < s["do"]]
        for f, _, o in sorted(r): print("  %4d  %s" % (f, o))
    u = sum(len(s["ujecia"]) for s in SC.SCENY.values()); print("\nrazem %.1f s (%d klatek), część 1: %.1f s, część 2: %.1f s; scen %d, ujęć %d (średnio %.1f s), kwestii %d (%.0f s mowy)" % (SC.N / KL, SC.N, SC.POLOWA / KL, (SC.N - SC.POLOWA) / KL, len(SC.SCENY), u, SC.N / KL / u, len(SC.GLOSY), sum(SC.DL.values()) / KL))
