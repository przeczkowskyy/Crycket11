# -*- coding: utf-8 -*-
"""Szybkie odświeżenie atlasu: strony C11UIMix13 i dalsze (rzadkości od PRIMAL do SECRET, zakładka PETS, trzy ikony sekretnych) od nowa, reszta z gotowych stron. Ok. 5 s zamiast kilkunastu minut całego ui.py.
PYTHONUTF8=1 python -B narzedzia/mix/ui_szybko.py [--probuj]     (--probuj: tylko ile stron zajmie, bez zapisu)
Działa, dopóki zmienia się tylko siódma runda rysunków (`ui.runda(n) == 5`). Zmiana starszej części: pełne ui.py. Zmienioną stronę trzeba wgrać: narzedzia/wgraj_obrazki.py."""
import io, os, re, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.stdout.reconfigure(encoding="utf-8")
import numpy as np
from PIL import Image
import ui
t0 = time.time()
st = {}
for m in re.finditer(r'(?:\["([^"]+)"\]|(\w+)) = \{ "UIMix(\d+)", (\d+), (\d+), (\d+), (\d+), ([\d.]+) \}', io.open(os.path.join(ui.WSP, "Atlas.luau"), encoding="utf-8").read()):
    st[m[1] or m[2]] = (int(m[3]), *map(int, m.groups()[3:7]), float(m[8]))
strony = {}
def czesc_ze_strony(n):
    nr, x, y, w, h, sk = st[n]
    if nr not in strony:
        strony[nr] = np.asarray(Image.open(os.path.join(ui.OUT, "C11UIMix%d.png" % nr)).convert("RGBA"))
    p = ui.P // 2 if ui.drobny(n) else ui.P
    return strony[nr][y:y + h, x:x + w][::p, ::p].copy()
G, K = ui.palety()
cz, ik = {}, {}
for n in st:
    if st[n][0] >= 13:  # strony nowej rundy: wszystko z nich powstaje od nowa albo znika
        continue
    assert ui.runda(n) < 5, n
    mala = st[n][5] / (2 if ui.drobny(n) else 1) == 0.5 and n not in ("klawisz", "klawiszD")
    (ik if mala else cz)[n] = czesc_ze_strony(n)
# nowa runda: te same wywołania co w czesci() i ikony()
nowe = {"kafel" + n: ui.kafel7(n) for n in ui.SIODMA}
for s, h in ((100, 18), (124, 24)):
    nowe.update({"tabl%s_%dx%d" % (n, s, h): ui.rama7(n, s, h) for n in ui.SIODMA})
nowe.update({"Slot" + n: ui.slot7(cz["Slot3"], n) for n in ui.SIODMA})
for n in ui.ZAGRODA:
    q = re.match(r"(okno|plyta|guzO)_(\d+)x(\d+)$", n)
    if q:
        s, h = int(q[2]), int(q[3])
        nowe[n] = ui.okno(s, h) if q[1] == "okno" else ui.guzik(G["O"], s, h) if q[1] == "guzO" else ui.plyta(dict(W=(150, 144, 178), J=(116, 108, 146), M=(86, 78, 116), C=(62, 54, 90), D=(48, 40, 74)), s, h)
ring = cz["kafelO"]
nowe["kafelB"] = np.where((ring[..., 3:] > 0) & (ring[..., :3] != ui.N).any(-1, keepdims=True), np.uint8(255), ring)
nowe["miejsce"], nowe["miejsceP"] = ui.miejsce(), ui.miejsce_p()
assert all(ui.runda(n) == 5 for n in nowe), [n for n in nowe if ui.runda(n) != 5]
assert ui.ZAGRODA <= set(nowe), ui.ZAGRODA - set(nowe)
# kolejność wierszy: tam, gdzie stały; nowe za krewnymi
kol = [n for n in st if st[n][0] < 13 or n in nowe or n in ui.RYSOWANE]
for n in nowe:
    if n not in kol:
        r = n.split("_")[0]
        kr = [i for i, k in enumerate(kol) if k.split("_")[0] == r or r in ("kafelB", "miejsce", "miejsceP") and k == "kafelO"]
        kol.insert((kr[-1] + 1) if kr else len(kol), n)
nowe.update({n: ui.rysowany(n) for n in ui.RYSOWANE})
wsz = {**cz, **nowe}
cz2 = {n: wsz[n] for n in kol if n in wsz and n not in ik and n not in ui.RYSOWANE}
ik2 = {n: ik.get(n, wsz.get(n)) for n in kol if n in ik or n in ui.RYSOWANE}
print("części %d + ikony %d, z tego nowych %d; %.0f s" % (len(cz2), len(ik2), len(nowe), time.time() - t0))
ui.czesci, ui.ikony = (lambda: cz2), (lambda s: ik2)
if "--probuj" in sys.argv:  # tylko ile stron zajmie nowa runda
    q = {n: w for n, w in {**cz2, **ik2}.items() if ui.runda(n) == 5}
    m, i = ui.uloz_ciasno(q, 13)
    for s in range(i):
        w = [(n, m[n][1:], q[n].shape[:2]) for n in m if m[n][0] == 13 + s]
        print(13 + s, len(w), "dół", max(y + h for _, (x, y), (h, b) in w), sum(h * b for _, _, (h, b) in w) / 65536)
    sys.exit()
ui.zapisz()
print("%.0f s" % (time.time() - t0))
