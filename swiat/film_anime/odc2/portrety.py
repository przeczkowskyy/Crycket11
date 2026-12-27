# -*- coding: utf-8 -*-
"""Portrety drużyny na zaproszenie ANIMAL CUP (nakladki_karty.py) i krzyczące buzie do ośmiu „HUSS!” (k_…, nakladki_dzwieki.py): głowy postaci z obsady, wycięte z tła. Liczy je obsada/obejrzyj.py dwa razy, na czarnym i na białym tle, stąd dokładne krycie.
ODC=2 PYTHONUTF8=1 python -B swiat/film_anime/odc2/portrety.py [id …]  → robocze/film_anime2/portrety/<id>.png (560 × 560, RGBA). Po zmianie modeli obsady uruchomić jeszcze raz."""
import os, sys
os.environ.setdefault("ODC", "2")
TU = os.path.dirname(os.path.abspath(__file__)); WSP = os.path.dirname(TU)
sys.path[:0] = [os.path.join(WSP, "obsada"), WSP]
import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402
import odcinek as OD  # noqa: E402
import obejrzyj as O  # noqa: E402
KTO = {  # id: (postać z miną, kąt, wysokość, co wyznacza kadr: nazwa części albo od jakiej wysokości)
    "pisklak": ("pisklak:zaciecie", -22, 4, "Glowa"), "kotek": ("kot", -14, 4, 0.50), "goryl": ("goryl", -20, 2, "Glowa"), "golab": ("golab", -28, 5, "Glowa"),
    "mama": ("mama", -22, 4, "Glowa"), "tata": ("tata", -20, 0, "Glowa"), "pajeczyca": ("pajeczyca:dama", -16, 2, "Glowa"),
    "k_goryl": ("goryl:ryk:Szczeka=-24,0,0", -24, -4, "Glowa"), "k_golab": ("golab:pewny", -34, 0, "Glowa"), "k_kotek": ("buzia_kota:krzyk", -18, 0, 0.50), "k_tata": ("tata:radosc:Szczeka=-30,0,0", -24, -4, "Glowa"),
    "k_mama": ("mama:radosc:Szczeka=-30,0,0", -26, 0, "Glowa"), "k_pisklak": ("pisklak:zaciecie:Szczeka=-34,0,0", -26, 0, "Glowa")}
if __name__ == "__main__":
    wy = os.path.join(OD.DOM, "portrety"); os.makedirs(wy, exist_ok=True)
    for id in sys.argv[1:] or KTO:
        kto, kat, wys, co = KTO[id]; sc = O.sceny([kto])[0]; g = sc["T"].reshape(-1, 3); y = g[:, 1]
        g = g[y > y.min() + co * np.ptp(y)] if isinstance(co, float) else sc["T"][np.isin(sc["cz"], [i for i, n in enumerate(sc["naz"]) if n.startswith(co)])].reshape(-1, 3)
        a, b = (np.asarray(O.rysuj(sc, kat, wys, "", (560, 560), tlo=t, granice=g, slonce=(0.7, 0.75, -0.3) if id.endswith("kotek") else (0.5, 0.8, -0.6)), np.float32) for t in ("000000", "FFFFFF")); al = np.clip(1 - (b - a).mean(-1) / 255, 0, 1)
        a = np.clip(a / np.maximum(al[..., None], 0.02), 0, 255)
        if id.endswith("kotek"): a[(np.ptp(a, axis=2) < 26) & (a.mean(2) > 45) & (a.mean(2) < 150)] = (28, 22, 42)  # odblask światła na czarnym oku: w filmie go nie ma
        Image.fromarray(np.dstack([a, al * 255]).astype(np.uint8), "RGBA").save(os.path.join(wy, id + ".png")); print(id, round(float(al.mean()), 2))
