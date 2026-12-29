# -*- coding: utf-8 -*-
"""Odcinek 6 (tak samo jak w 5): gdzie naprawdę są cięcia. Scenariusz zna tylko część ujęć, resztę autorzy scen dołożyli w środku; skok kamery w zapisanej scenie (sceny/<id>.pkl) pokazuje je wszystkie.
Po zdaniu napis zostaje jeszcze chwilę, a słowo dźwięku gaśnie przez kilka klatek. Żadne nie może zostać na następnym ujęciu, gdzie jest już co innego (zasada serii: „nigdy o włos za cięcie”).
Dopóki sceny nie ma, cięcia są tylko ze scenariusza i pilnuje ich nakladki_rozmowa.py."""
import numpy as np
import nakladki_miejsca as M
import scenariusz as SC
from nakladki_pismo import pam


@pam
def ciecia(id):  # klatki filmu, w których zaczyna się nowe ujęcie: krok kamery wielokrotnie większy niż dwie klatki przed nim i po nim (szybki najazd ma duże kroki także obok)
    d = M.scena(id)
    if d is None: return ()
    k = np.array(d["kamera"], float); R = k[:, 3:12].reshape(-1, 3, 3); obrot = np.degrees(np.arccos(np.clip((np.einsum("nij,nij->n", R[1:], R[:-1]) - 1) / 2, -1, 1)))
    q = np.linalg.norm(np.diff(k[:, :3], axis=0), axis=1) / 1.2 + obrot / 9; obok = lambda i: max((q[j] for j in (i - 2, i - 1, i + 1, i + 2) if 0 <= j < len(q)), default=0)
    return tuple(SC.SCENY[id]["od"] + i + 1 for i in range(len(q)) if q[i] > 1 and q[i] > 4 * obok(i))


@pam
def po_cieciu(id, od, f):  # czy między klatkami od…f było cięcie
    return any(od < c <= f for c in ciecia(id))
