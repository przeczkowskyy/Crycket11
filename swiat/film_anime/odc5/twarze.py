# -*- coding: utf-8 -*-
"""Portrety do paneli pojedynków (nakladki_panel.py): rysuje je obsada/obejrzyj.py z tych samych modeli co film, na przezroczystym tle.
Strzelec stoi u góry z lewej i patrzy w prawo, obrońca u dołu z prawej i patrzy w lewo. „cien” to olbrzym, czyli płaski czarny kontur smoka ze złotymi oczami: aż do zwrotu akcji panel pokazuje tylko jego.
ODC=5 PYTHONUTF8=1 python -B swiat/film_anime/odc5/twarze.py [id…]  → twarze/<id>.png obok tego pliku. Po zmianie modeli obsady uruchomić jeszcze raz (ok. 7 s na postać)."""
import os, sys
os.environ["ODC"] = "5"
TU = os.path.dirname(os.path.abspath(__file__)); WSP = os.path.dirname(TU)
sys.path[:0] = [os.path.join(WSP, "obsada"), WSP]
import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402
import odcinek as OD  # noqa: E402, F401
WY = os.path.join(TU, "twarze")
P, L = 1, -1  # w którą stronę patrzy
KTO = {  # id: (postać dla obejrzyj.py, kąt, wysokość, części wyznaczające kadr albo ułamek wysokości, bok obrazu)
    "leniwiec": ("kos_leniwiec:zwykla", 15 * P, 4, ("Glowa", "Czapka", "Zegar"), 460), "kotek": ("koszulka_kota", 15 * P, 4, 0.40, 640), "dziewiatka": ("dziewiatka:powazna", 18 * P, 4, ("Glowa",), 460), "robopies": ("kos_robopies:zwykla:+DiodaUsta_krzyczy:-DiodaUsta_w", 20 * P, 4, ("Glowa",), 460),
    "jednorozec": ("kos_jednorozec:zaciecie:+DiodaRog", 20 * P, 4, ("Glowa", "Rog"), 460), "golab": ("golab:pewny", 24 * P, 5, ("Glowa",), 460), "smok": ("kos_smok:zaciecie:+Usta_prosto", 16 * P, 3, ("Glowa", "Rog", "Koszulka"), 520),
    "goryl_ziewa": ("goryl:zamkniete:-Kokarda:Szczeka=-34,0,0;Glowa=8,0,6", 18 * L, 2, ("Glowa",), 520), "goryl_pyta": ("goryl:w_gore:-Kokarda", 18 * L, 2, ("Glowa",), 520), "ufoludek": ("kos_ufoludek:zwykla", 16 * L, 3, ("Glowa", "Spodek"), 640), "ufoludek_pelny": ("kos_ufoludek:pelny:+Usta_dziubek:-Usta_w", 16 * L, 3, ("Glowa", "Spodek"), 640),
    "tytan": ("kos_tytan", 16 * L, 2, ("Glowa",), 520), "mama": ("mama:zwykla", 18 * L, 4, ("Glowa",), 420), "tata": ("tata:powazna", 14 * L, 2, ("Glowa",), 460), "pajeczyca": ("pajeczyca:dama", 16 * L, 2, ("Glowa",), 520), "meduza": ("kos_meduza:zwykla", 16 * L, 2, ("Glowa", "Falbana", "Tulow"), 460),
    "kotek_l": ("koszulka_kota", 15 * L, 4, 0.40, 520), "pisklak": ("pisklak:zaciecie", 18 * L, 4, ("Glowa",), 420), "cien": ("kos_smok:grozna", 0, 2, ("Glowa", "Rog", "Lot"), 640)}


def portret(id):
    import obejrzyj as O
    kto, kat, wys, co, bok = KTO[id]; sc = O.sceny([kto])[0]; naz = sc["naz"]; g = sc["T"].reshape(-1, 3); y = g[:, 1]
    g = g[y > y.min() + co * np.ptp(y)] if isinstance(co, float) else sc["T"][np.isin(sc["cz"], [i for i, n in enumerate(naz) if n.startswith(co)])].reshape(-1, 3)
    slonce = (0.7, 0.75, -0.3) if id.startswith("kotek") else (0.5, 0.8, -0.6) if kat < 0 else (-0.5, 0.8, -0.6)
    a, b = (np.asarray(O.rysuj(sc, kat, wys, "", (bok, bok), tlo=t, granice=g, slonce=slonce), np.float32)[..., :3] for t in ("000000", "FFFFFF")); al = np.clip(1 - (b - a).mean(-1) / 255, 0, 1); a = np.clip(a / np.maximum(al[..., None], 0.02), 0, 255)
    if id.startswith("kotek"): a[(np.ptp(a, axis=2) < 26) & (a.mean(2) > 45) & (a.mean(2) < 150)] = (28, 22, 42)  # odblask światła na czarnym oku: w filmie go nie ma
    if id == "cien": a = np.zeros_like(a) + (6, 4, 14)  # sam kontur: oczy i pierścień ognia dokłada nakladki_panel.py
    return Image.fromarray(np.dstack([a, al * 255]).astype(np.uint8), "RGBA")


if __name__ == "__main__":
    os.makedirs(WY, exist_ok=True)
    for id in sys.argv[1:] or KTO:
        im = portret(id); n = os.path.join(WY, id + ".png"); im.quantize(200, Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE).save(n, optimize=True); print(id, im.size, os.path.getsize(n) // 1024, "KB", flush=True)
