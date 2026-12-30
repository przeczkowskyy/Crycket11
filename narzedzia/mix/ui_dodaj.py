# -*- coding: utf-8 -*-
"""Dopisuje do atlasu samą ostatnią rundę rysunków: jedna nowa strona C11UIMixN.png, wiersze w Atlas.luau i nazwa w Grafiki.luau. Kilka sekund zamiast kilkunastu minut całego ui.py, a wynik ma być taki sam.
PYTHONUTF8=1 python -B narzedzia/mix/ui_dodaj.py
Działa dla rundy 13 (kafelki i ramy rzadkości nad drabiną). Puszczone drugi raz poprawia tę samą stronę. Potem: narzedzia/wgraj_obrazki.py."""
import io, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.stdout.reconfigure(encoding="utf-8")
import numpy as np
from PIL import Image
import ui
STRONA = 23
rzeczy = {"kafel" + n: ui.kafel_nad(n) for n in ui.NAD} | {"tabl%s_%dx%d" % (n, s, h): ui.rama_nad(n, s, h) for n in ui.NAD for s, h in ((100, 18), (124, 24))}
assert all(ui.runda(n) == 13 for n in rzeczy)
miejsca, ile = ui.uloz(rzeczy, STRONA)
assert ile == 1, ile
p = np.zeros((1024, 1024, 4), np.uint8)
p[..., :3] = ui.N
wiersze = []
for n, w in rzeczy.items():
    nr, x, y = miejsca[n]
    d = ui.duze(w, ui.P)
    p[y * ui.P:y * ui.P + d.shape[0], x * ui.P:x * ui.P + d.shape[1]] = d
    wiersze.append('\t%s = { "UIMix%d", %d, %d, %d, %d, 1 },\n' % (n, nr, x * ui.P, y * ui.P, d.shape[1], d.shape[0]))
wys = next(v for v in (256, 512, 1024) if v >= np.where((p[..., 3] > 0).any(1))[0][-1] + 1)
Image.fromarray(p[:wys]).save(os.path.join(ui.OUT, "C11UIMix%d.png" % STRONA), "PNG", optimize=True)
a = os.path.join(ui.WSP, "Atlas.luau")
t = io.open(a, encoding="utf-8").read()
t = re.sub(r'^\t\S+ = \{ "UIMix%d".*\n' % STRONA, "", t, flags=re.M)
t = re.sub(r"^\tkafelOmega = .*\n", lambda m: m[0] + "".join(wiersze), t, flags=re.M)
io.open(a, "w", encoding="utf-8", newline="\n").write(t)
g = os.path.join(ui.WSP, "Grafiki.luau")
t = io.open(g, encoding="utf-8").read()
t = re.sub(r"^\tUIMix%d = .*\n" % STRONA, "", t, flags=re.M)
t = re.sub(r"^\tUIMix%d = .*\n" % (STRONA - 1), lambda m: m[0] + '\tUIMix%d = "rbxassetid://C11UIMix%d",\n' % (STRONA, STRONA), t, flags=re.M)
io.open(g, "w", encoding="utf-8", newline="\n").write(t)
print("strona %d: %s, części %d" % (STRONA, (1024, wys), len(rzeczy)))
