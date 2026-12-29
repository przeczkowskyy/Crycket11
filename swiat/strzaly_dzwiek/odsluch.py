# -*- coding: utf-8 -*-
"""Kapsuła, notatnik, boisko, TAP, popisy w zagrodzie i otwieranie kul za Robux tak, jak usłyszy je gracz, bez Studio: prawdziwy Dzwiek.luau na udawanych odtwarzaczach, a skrypt miksuje prawdziwe pliki.

    python -B swiat/strzaly_dzwiek/odsluch.py             # wszystko → podglad/odsluch_*.wav i tabela: ile dźwięków naraz, szczyt, głośność
    python -B swiat/strzaly_dzwiek/odsluch.py mythic      # tylko sceny, których nazwa zawiera to słowo
    python -B swiat/strzaly_dzwiek/odsluch.py --nowe [słowo]   # najpierw odczytaj chwile kapsuły, notatnika i otwierań z ich kodu od nowa (kilka minut; ze słowem tylko te sceny; po zmianie Otwieranie.luau albo Notatnik.luau)

Każda scena trzy razy: ze wszystkimi nagraniami, bez piątego i z samym pierwszym (dźwięki zastępcze); kule tylko raz, bo bez piątego ekran gra dźwięki zwykłej kapsuły. Granice: najwyżej 6 dźwięków naraz i szczyt najwyżej 1,0, żeby ogranicznik gry nie musiał nic ściskać.
Kod 1, gdy coś je przekracza. Potrzebne: Roblox na tym komputerze (dźwięki wbudowane), ffmpeg, luau; do --nowe także node.
"""
import collections
import glob
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile
import wave

import numpy as np

TU = pathlib.Path(__file__).resolve().parent
sys.path[:0] = [str(TU), str(TU.parents[1] / "narzedzia"), str(TU.parents[1] / "narzedzia" / "podglad")]
import gra  # noqa: E402
import miks  # noqa: E402
import test_ogona as TO  # noqa: E402
from gdzie_luau import luau  # noqa: E402
from miks import SR  # noqa: E402

CHWILE = TU / "podglad" / "odsluch_chwile.json"
NARAZ, SZCZYT = 6, 1.0
POPISY = re.findall(r"(?m)^\t(?:POPIS\.)?(\w+) = \{ dl =", (TO.ZR / "klient" / "Otwieranie.luau").read_text(encoding="utf-8"))  # zwierzaki z własnym popisem
GLOWNA = """
ZAPIS = function(co, x, a, b, c, d, e)
	local nr = table.find(GRACZE, x)
	print(string.format("%s|%d|%.4f|%s|%s|%s|%s", co, nr, a, tostring(b), tostring(c), tostring(d), tostring(e)))
end
local nr, moc = 1, nil
while ZEGAR < KONIEC do
	while LISTA[nr] and LISTA[nr][1] <= ZEGAR do
		local z = LISTA[nr]
		nr += 1
		if z[2] == "doping" then moc = z[3] elseif z[2] == "sekretny" then D.sekretny(z[3], z[4], { Position = punkt(z[5]) }) elseif z[2] ~= "" then D[z[2]](z[3], z[4], z[5]) end
	end
	if moc then D.doping(moc, 1 / 60) end
	klatka(1 / 60)
end
"""


def wbudowane():
    d = sorted(glob.glob(os.path.join(os.environ["LOCALAPPDATA"], "Roblox", "Versions", "*", "content", "sounds")))[-1]
    return {"rbxasset://sounds/" + f: gra_nagranie(os.path.join(d, f)) for f in os.listdir(d)}


def gra_nagranie(p):
    b = subprocess.run(["ffmpeg", "-v", "error", "-i", str(p), "-f", "f32le", "-ar", str(SR), "-ac", "2", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(b, "<f4").reshape(-1, 2)


def odczytaj_chwile(tylko):
    """Chwile dźwięków prosto z kodu kapsuły i notatnika: { scena: [[sekunda, funkcja, nazwa, a, b]] }; `tylko`: kawałki nazw scen, reszta zostaje taka, jak była."""
    import io
    from contextlib import redirect_stdout

    import podglad as P
    import podglad_kapsuly as KA
    import podglad_notatnik as N
    out = json.loads(CHWILE.read_text(encoding="utf-8")) if tylko and CHWILE.exists() else {}
    notatniki = {f"notatnik_{i + 1}": (notes, skill, 24.0 if kl == 8 else 14.5) for i, (notes, skill, kl) in enumerate(N.KLASY)}
    notatniki.update({f"otwarcie_{i}": (f"notes{i}", "dzwiek", 3.0) for i in range(1, 12)})  # własne otwieranie każdego notatnika aż do pierwszych kartek
    with tempfile.TemporaryDirectory() as d:
        p, w = os.path.join(d, "n.luau"), os.path.join(d, "n.txt")
        kod = KA.SCENA % collections.defaultdict(lambda: "0", strefa="trawa", do="1", co="1", kto="", wzrost="1.6") + '\nfor i = 1, 11 do print(("NAJ|notes%d|%s"):format(i, Wzory.najlepszySkill("notes" .. i))) end\n'
        open(p, "w", encoding="utf-8", newline="\n").write(KA.sklej(kod))
        b = P.luau(p, w)
        for notes, skill in reversed(re.findall(r"NAJ\|(\w+)\|(\w+)", open(w, encoding="utf-8").read())):  # własne sceny najlepszych skilli; gdy skill ma dwa notatniki, gra pierwszy
            notatniki[f"naj_{skill}"] = (notes, skill, 14.5)
        if b or not any(n.startswith("naj_") for n in notatniki):
            sys.exit("najlepsze skille: " + str(b)[-1500:])
        for n, (notes, skill, kon) in notatniki.items():
            if tylko and not any(x in n for x in tylko):
                continue
            b = io.StringIO()
            with redirect_stdout(b):
                N.rob(d, notes, "zwykly", skill, [kon + 0.5], zamknij=str(kon), szer=64, wys=36, bez_ui=True, wszystko=True)
            out[n] = [[float(t), "notatnik", co, k, w] for t, co, k, w in (x.split("|")[1:] for x in b.getvalue().splitlines() if x.startswith("DZWIEK|"))]
            if not out[n]:
                sys.exit(f"{n}: podgląd notatnika nie podał żadnej chwili\n" + b.getvalue()[-1500:])
        if tylko and not any(x in "kapsula_" or x.startswith("kapsula") for x in tylko):
            CHWILE.write_text(json.dumps(out, ensure_ascii=False), encoding="utf-8")
            return
        out = {n: v for n, v in out.items() if not n.startswith("kapsula_")}
        p, w = os.path.join(d, "k.luau"), os.path.join(d, "k.txt")
        kod = """
local function scena(nazwa, klasa, naj)
	local o = Otw.graj({ wynik = { id = naj.id, wariant = naj.wariant, rozmiar = naj.rozmiar, szansa = Wzory.szansa(naj.id, naj.wariant, naj.rozmiar) }, kamera = CFrame.new(), powrot = function() return CFrame.new(), 50 end, napis = function() end })
	for _, x in o.CH.dzwieki do print(("CH|%s|%d|%.3f|%s|%s"):format(nazwa, klasa, x[1], x[2], tostring(x[3] or klasa))) end
	for i, k in o.CH.kroki do print(("CH|%s|%d|%.3f|tasma|%.3f"):format(nazwa, klasa, k.t, i / #o.CH.kroki)) end
	print(("CH|%s|%d|%.3f|wynik|%d"):format(nazwa, klasa, if o.boh then o.OTW + o.pop.napisy[2] else o.CH.odsloniecie, klasa)) -- przy bohaterze napis wchodzi dopiero po szczycie aktu
	print(("KTO|%s: %s %s %s"):format(nazwa, naj.id, naj.wariant, naj.rozmiar))
end
for klasa = 1, 8 do
	local naj
	for _, pet in Katalog.PETY do for _, wa in Katalog.WARIANTY do for _, ro in Katalog.ROZMIARY do
		if Wzory.klasa(pet.id, wa.id, ro.id) == klasa then
			local waga = (if wa.id ~= "zwykly" then 1 else 0) + (if klasa >= 5 then ro.skala else -math.abs(ro.skala - 1))
			if not naj or waga > naj.waga then naj = { waga = waga, id = pet.id, wariant = wa.id, rozmiar = ro.id } end
		end
	end end end
	if naj then scena(tostring(klasa), klasa, naj) end
end
for _, id in { %s } do scena(id, Wzory.klasa(id, "zwykly", "normal"), { id = id, wariant = "zwykly", rozmiar = "normal" }) end -- popisy
"""
        s = KA.SCENA % collections.defaultdict(lambda: "0", strefa="trawa", do="1", co="1", kto="", wzrost="1.6")  # nowe pola sceny same dostają 0
        open(p, "w", encoding="utf-8", newline="\n").write(KA.sklej(s + kod.replace("{ %s }", "{ " + ", ".join(f'"{x}"' for x in POPISY) + " }")))
        b = P.luau(p, w)
        t = open(w, encoding="utf-8").read()
        if b or "CH|" not in t:
            sys.exit("chwile kapsuły: " + (b or t)[-1500:])
        print("kapsuła:", ", ".join(re.findall(r"KTO\|(.*)", t)))
        for sc, kl, sek, co, ile in re.findall(r"CH\|(\w+)\|(\d)\|([\d.]+)\|(\w+)\|(\S+)", t):
            out.setdefault(f"kapsula_{sc}", []).append([float(sek), "kapsula", co, kl if co == "tasma" else ile, ile if co == "tasma" else "nil"])
    for v in out.values():
        v.sort(key=lambda z: z[0])
    CHWILE.parent.mkdir(exist_ok=True)
    CHWILE.write_text(json.dumps(out, ensure_ascii=False), encoding="utf-8")


def boisko():
    """Bieg z rosnącym dopingiem, trzy progi szczęścia, strata piłki, potem zamach i gol najrzadszym skillem."""
    z = [[0.1, "doping", 0.0]] + [[0.5 + 0.25 * i, "doping", min(0.95, 0.12 + 0.045 * i)] for i in range(22)]
    z += [[1.5 + 0.28 * i, "dotyk", 1] for i in range(16)] + [[2.0, "trybuny", "impuls", 0.33], [3.6, "trybuny", "impuls", 0.67], [5.2, "trybuny", "impuls", 1]] + [[t, "poziom", i + 1] for i, t in enumerate((2.0, 3.6, 5.2))]
    z += [[6.5, "trybuny", "jek", 1], [6.5, "kop", 1], [6.52, "doping", 0.0], [7.5, "trybuny", "impuls", 0.9], [7.5, "doping", 0.5], [9.0, "doping", 0.3], [10.0, "trybuny", "cisza", 1], [10.0, "doping", 0.0], [10.5, "kop", 1], [10.7, "doping", 0.8],
          [12.0, "trybuny", "gol", 1], [12.0, "doping", 1.0], [16.0, "doping", 0.3]]
    return sorted(z, key=lambda q: q[0])


def male():
    """TAP dobity i niedobity oraz popisy sekretnych zwierzaków: swoja zagroda 20 studów od kamery, cudza 46."""
    stuki = [[0.6 + 0.13 * i, "tap", "stuk", (i + 1) / 14] for i in range(14)]
    out = {"tap_moc": [[0.1, "tap", "start"]] + stuki + [[stuki[-1][0] + 0.02, "tap", "moc"]], "tap_slabo": [[0.1, "tap", "start"]] + stuki[:8] + [[2.6, "tap", "slabo"]]}
    out.update({f"zagroda_{i}{k}": [[0.3 + t, "sekretny", i, n, d] for t, n in c] for i, c in TO.sekretne().items() for k, d in (("", 20), ("_obok", 46)) if d == 20 or i == "flaming"})
    return out


def kule():
    """Royal Orb: sceny kula_… z test_ogona.kule(), do tego SKIP w połowie dziesięciu kul i zejście sceny zaraz po gescie."""
    plany = TO.kule()
    out = {f"kula_{n}": [[t, "kula", co, "nil" if nr is None else nr] for t, co, nr in q["dzwieki"]] for n, q in plany.items()}
    z = out["kula_dziesiec"]
    out["kula_skip"] = [x for x in z if x[0] < 5.0] + [[5.0, "kula", "kk_tron", 7]]
    z = out["kula_kitsune"]
    out["kula_stop"] = z + [[z[-1][0] + 0.6, "kula", "kk_stop", "nil"]]
    return out


def zagraj(zdarzenia, nagran, pliki):
    """→ (stereo, ile dźwięków słychać co 10 ms)"""
    def q(x):
        return x if isinstance(x, str) and re.fullmatch(r"-?[\d.]+|nil|true|false", x) else json.dumps(x, ensure_ascii=False)
    kon = zdarzenia[-1][0] + 4
    kod = TO.SWIAT + "\nlocal D = (function()\n" + TO.modul(TO.ZR / "klient" / "Dzwiek.luau", nagran) + "\nend)()\nlocal KONIEC = %.2f\nlocal LISTA = {\n%s\n}\n" % (
        kon, ",\n".join("\t{ " + ", ".join(q(x) for x in z) + " }" for z in zdarzenia)) + GLOWNA
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "o.luau")
        open(p, "w", encoding="utf-8", newline="\n").write(kod)
        r = subprocess.run([luau(), p], capture_output=True, text=True, encoding="utf-8", timeout=300)
    if r.returncode or r.stderr.strip():
        sys.exit("luau: " + (r.stderr or r.stdout)[-1500:])
    granie, wszystkie = {}, []
    for l in r.stdout.splitlines():
        co, nr, t, *reszta = l.split("|")
        t = float(t)
        if co == "G":
            if nr in granie:
                granie[nr]["do"] = min(granie[nr]["do"], t)
            granie[nr] = {"od": t, "do": kon, "poz": float(reszta[0]), "szyb": float(reszta[1]), "plik": reszta[3], "v": [(t, float(reszta[2]))]}
            wszystkie.append(granie[nr])
        elif nr in granie and co == "K":
            granie[nr]["do"] = min(granie[nr]["do"], t)
        elif nr in granie and co == "V" and t < granie[nr]["do"]:
            v = granie[nr]["v"]
            if t - v[-1][0] > 0.02:  # do poprzedniej klatki grało bez zmian; bez tego dźwięk ściszałby się tu powoli przez cały czas trwania
                v.append((t - 1 / 60, v[-1][1]))
            v.append((t, float(reszta[0])))
    n = int((kon + 1) * SR)
    out, slychac, nazwy = np.zeros((n, 2)), np.zeros(n // 480 + 2), {}
    for x in wszystkie:
        s = pliki[x["plik"]]
        k = np.arange(max(0, int((min(x["do"], kon) - x["od"]) * SR)))
        src = x["poz"] * SR + k * x["szyb"]
        k, src = k[src < len(s) - 1], src[src < len(s) - 1]
        if not len(k):
            continue
        t, i = x["od"] + k / SR, src.astype(int)
        y = (s[i] + (s[i + 1] - s[i]) * (src - i)[:, None]) * np.interp(t, *zip(*x["v"]))[:, None]
        a = int(x["od"] * SR)
        out[a: a + len(y)] += y[: n - a]
        e = np.sqrt((y.mean(1)[: len(y) // 480 * 480].reshape(-1, 480) ** 2).mean(1)) > 0.012  # ciszej: ginie pod resztą
        slychac[a // 480: a // 480 + len(e)] += e
    return out, slychac


def main():
    a = [x for x in sys.argv[1:] if x != "--nowe"]
    if "--nowe" in sys.argv or not CHWILE.exists():
        odczytaj_chwile(a if CHWILE.exists() else [])
    sceny = {**json.loads(CHWILE.read_text(encoding="utf-8")), "boisko": boisko(), **male(), **kule()}
    if a and not any(x in n for n in sceny for x in a):  # literówka w nazwie nie może wyglądać jak zdany test
        sys.exit(f"żadna scena nie ma w nazwie: {', '.join(a)}; są: {', '.join(sceny)}")
    pliki, zle = {**wbudowane(), TO.DRUGIE: gra_nagranie(gra.PLIKI[2][0]), TO.TRZECIE: gra_nagranie(gra.PLIKI[3][0]), TO.CZWARTE: gra_nagranie(gra.PLIKI[4][0]), TO.PIATE: gra_nagranie(gra.PLIKI[5][0])}, 0
    numer = re.search(r'(?m)^local NAGRANIE = "([^"]*)"', (TO.ZR / "klient" / "Dzwiek.luau").read_text(encoding="utf-8")).group(1)
    pliki[numer] = gra_nagranie(gra.PLIKI[1][0])
    for n, z in sceny.items():
        if a and not any(x in n for x in a):
            continue
        for nagran in (5,) if n.startswith("kula_") else (5, 4, 1):
            x, ile = zagraj(z, nagran, pliki)
            szczyt = np.abs(x).max()
            y = miks.filtr(x.mean(1), "highpass", 90) + 0.6 * miks.filtr(x.mean(1), "highpass", 1500)
            e = miks.obwiednia(y, 0.4)
            zla = ile.max() > NARAZ or szczyt > SZCZYT
            zle += zla
            print(f"{n:12} { {5: 'wszystkie', 4: 'bez piątego', 1: 'samo pierwsze'}[nagran]:13}  naraz {int(ile.max())} ({ile.argmax() / 100:5.2f} s)  szczyt {szczyt:.2f} ({np.abs(x).max(1).argmax() / SR:5.2f} s)"
                  f"  najgłośniejsze 0,4 s {20 * np.log10(e.max() + 1e-9):6.1f} dB ({e.argmax() / SR:5.2f} s){'  ZA DUŻO' if zla else ''}")
            with wave.open(str(TU / "podglad" / f"odsluch_{n}{ {5: '', 4: '_bez5', 1: '_bez'}[nagran]}.wav"), "wb") as f:
                f.setnchannels(2), f.setsampwidth(2), f.setframerate(SR)
                f.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())
    sys.exit(bool(zle))


if __name__ == "__main__":
    main()
