# -*- coding: utf-8 -*-
"""Zdjęcia postaci dla grafiki 2D: dumny mały do formularza (nakladki_formularz.py) i osiem głów do licznika drużyny (nakladki_koniec.py). Rysuje je obsada/obejrzyj.py.
ODC=3 PYTHONUTF8=1 python -B swiat/film_anime/odc3/zdjecie.py  → robocze/film_anime3/portrety/zdjecie.png (760 × 920) i glowa_<id>.png (240 × 240, RGBA). Po zmianie modeli obsady uruchomić jeszcze raz."""
import os, sys
os.environ.setdefault("ODC", "3")
TU = os.path.dirname(os.path.abspath(__file__)); WSP = os.path.dirname(TU)
sys.path[:0] = [os.path.join(WSP, "obsada"), WSP]
import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402
import odcinek as OD  # noqa: E402
import obejrzyj as O  # noqa: E402
KTO = "pisklak:radosc:Glowa=3,0,0;Szczeka=-20,0,0;SkrzL1=0,0,-120;SkrzP1=0,0,120"  # zamknięte oczy: na każdym zdjęciu do dokumentu ktoś mrugnie
GLOWY = {"pisklak": ("pisklak", -18, 4, "Glowa"), "kotek": ("kot", -14, 4, 0.50), "goryl": ("goryl:-Kokarda", -20, 2, "Glowa"), "pajeczyca": ("pajeczyca:dama", -16, 2, "Glowa"), "golab": ("golab", -28, 5, "Glowa"), "mama": ("mama", -22, 4, "Glowa"), "tata": ("tata", -20, 0, "Glowa"),
         "kapibara": ("urzednik_kosmos:-Daszek,-Kamizelka,-KamizelkaL,-KamizelkaP", -20, 4, "Glowa")}  # id: (postać, kąt, wysokość, co wyznacza kadr: część albo od jakiej wysokości)
if __name__ == "__main__":
    wy = os.path.join(OD.DOM, "portrety"); os.makedirs(wy, exist_ok=True); sc = O.sceny([KTO])[0]; g = sc["T"].reshape(-1, 3); y = g[:, 1]
    g = g[y > y.min() + 0.22 * np.ptp(y)]; b = O.rysuj(sc, 0, 3, "", (760, 920), tlo="8FC1F2", granice=g, slonce=(0.4, 0.8, -0.7)); Image.fromarray(np.asarray(b)[..., :3].astype(np.uint8)).save(os.path.join(wy, "zdjecie.png")); print(os.path.join(wy, "zdjecie.png"))
    for id, (kto, kat, wys, co) in GLOWY.items():
        sc = O.sceny([kto])[0]; g = sc["T"].reshape(-1, 3); y = g[:, 1]; g = g[y > y.min() + co * np.ptp(y)] if isinstance(co, float) else sc["T"][np.isin(sc["cz"], [i for i, n in enumerate(sc["naz"]) if n.startswith(co)])].reshape(-1, 3)
        a, b = (np.asarray(O.rysuj(sc, kat, wys, "", (480, 480), tlo=t, granice=g, slonce=(0.7, 0.75, -0.3) if id == "kotek" else (0.5, 0.8, -0.6)), np.float32)[..., :3] for t in ("000000", "FFFFFF")); al = np.clip(1 - (b - a).mean(-1) / 255, 0, 1); a = np.clip(a / np.maximum(al[..., None], 0.02), 0, 255)
        if id == "kotek": a[(np.ptp(a, axis=2) < 26) & (a.mean(2) > 45) & (a.mean(2) < 150)] = (28, 22, 42)  # odblask światła na czarnym oku: w filmie go nie ma
        Image.fromarray(np.dstack([a, al * 255]).astype(np.uint8), "RGBA").resize((240, 240), Image.LANCZOS).save(os.path.join(wy, "glowa_%s.png" % id)); print(id, round(float(al.mean()), 2))
