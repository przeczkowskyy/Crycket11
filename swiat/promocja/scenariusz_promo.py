# -*- coding: utf-8 -*-
"""Obrazy promocyjne gry (ikona i miniatury na Roblox): każdy to jedna „scena” z jedną klatką dla rysownika filmu anime. Używa tego zrob.py."""
KL, UD, TAKT = 30, 12, 48
ROZMIARY = dict(ikona=(1024, 1024), miniatura=(1920, 1080), miniatura3=(1920, 1080))  # w czym rysujemy; ikona idzie do Roblox jako 512 × 512
SWIATLA = dict(ikona="ikona", miniatura="miniatura", miniatura3="gra")  # zestawy świateł: obraz_blender.py obok
SCENY = {n: dict(od=0, do=1, n=1, swiatlo=SWIATLA[n], ujecia=[0], opisy=[n]) for n in ROZMIARY}
KRAINY = ("trawa", "pustynia", "candy", "ocean", "wulkan", "kosmos", "lodowiec", "miasto", "olimp", "widmo", "smocza")  # do wachlarza światów: sceny swiat_<id> z sceny/swiat.wzor.txt
KADRY = {"_": (0, 15, 44, 0, 15, -60)}  # skąd i na co patrzy kamera w krainie (układ boiska)
for _k in KRAINY:
    ROZMIARY["swiat_" + _k] = (1280, 960); SCENY["swiat_" + _k] = dict(od=0, do=1, n=1, swiatlo="swiat_" + _k, ujecia=[0], opisy=[_k])
NOWE = dict(nit="abc", sekret="abcde", smoki="abcd", zagroda="abcd")  # miniatury z warstw: każda warstwa to osobna scena <id>__<litera>
for _n, _w in NOWE.items():
    for _k in _w:
        _i = "%s__%s" % (_n, _k); ROZMIARY[_i] = (1920, 1080); SCENY[_i] = dict(od=0, do=1, n=1, swiatlo="plakat_" + _n, ujecia=[0], opisy=[_n])
KOLEJ, GLOSY, ZDARZENIA, WARSTWY = list(SCENY), [], [], {}
ZASTEPCY = dict(tata="pingwin")
