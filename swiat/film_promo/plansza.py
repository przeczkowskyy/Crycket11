# -*- coding: utf-8 -*-
"""Plansza zbiorcza klatek: python -B swiat/film_promo/plansza.py <wynik.jpg> <szkic|klatki|gotowe> <pion|poziom> <scena|od-do (tylko gotowe)> [co] [szer kafla] [kolumn]"""
import os, sys
from PIL import Image, ImageDraw
TU = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, TU)
import plan  # noqa: E402
wy, sk, w, z = sys.argv[1:5]
co, sz, kol = (list(map(int, sys.argv[5:])) + [4, 200, 0][len(sys.argv) - 5:])[:3]
D = os.path.join(os.path.dirname(os.path.dirname(TU)), "robocze", "film_promo", sk + "2", w)
if sk == "gotowe":
    a, b = (plan.START[z], plan.START[z] + plan.SCENY[z]["n"]) if z in plan.SCENY else map(int, z.split("-"))
else:
    a, b, D = 0, plan.SCENY[z]["n"], os.path.join(D, z)
im = []
for f in range(a, b, co):
    p = next((os.path.join(D, "%04d.%s" % (f, r)) for r in ("png", "jpg") if os.path.exists(os.path.join(D, "%04d.%s" % (f, r)))), None)
    if p:
        x = Image.open(p).convert("RGB"); x = x.resize((sz, round(sz * x.height / x.width)), Image.LANCZOS)
        ImageDraw.Draw(x).text((4, 3), "%d (%d)" % (f - a, f), fill="white", stroke_width=1, stroke_fill="black"); im.append(x)
kol = kol or max(1, 1900 // sz)
A = Image.new("RGB", (sz * min(kol, len(im)), im[0].height * ((len(im) + kol - 1) // kol)))
for i, x in enumerate(im):
    A.paste(x, (i % kol * sz, i // kol * x.height))
A.save(wy, quality=90); print(wy, A.size, len(im))
