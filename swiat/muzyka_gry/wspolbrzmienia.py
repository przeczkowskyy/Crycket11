# -*- coding: utf-8 -*-
"""Kontrola harmonii z listy nut (nikt tu nie słucha, więc liczy się każde zderzenie): które dwie nuty brzmią razem w odległości, która zgrzyta, jak długo i jak głośno."""
NAZWY = "C C# D Eb E F F# G Ab A Bb B".split()
OSTRE = {1: 1.0, 13: 0.9, 11: 0.35, 6: 0.25, 2: 0.15}  # mała sekunda i mała nona ranią, wielka septyma i tryton tylko kolorują


def raport(spis, prog=1.6, ile=40):
    """spis: (początek, koniec w szesnastkach, nuta, grupa, dB, instrument)"""
    Z = {}
    S = sorted(q for q in spis if q[2] > 0)  # bez perkusji
    for i, a in enumerate(S):
        for b in S[i + 1:]:
            if b[0] >= a[1]: break
            d = min(a[1], b[1]) - b[0]; r = abs(a[2] - b[2]); r = r if r <= 13 else 13 if r % 12 == 1 else r % 12
            w = OSTRE.get(r, 0)
            if w and d > 0.5 and min(a[2], b[2]) >= 40:
                g = 10 ** (min(a[4], b[4]) / 20); v = w * min(d, 8) * g
                if v >= prog * 0.25 and r in (1, 13): Z.setdefault((int(b[0] // 16), round(b[0] % 16, 1)), []).append((v, d, a, b))
    L = sorted(((sum(q[0] for q in v), k, v) for k, v in Z.items()), reverse=True)
    print("zderzenia (mała sekunda albo nona, dłużej niż pół szesnastki): %d miejsc, suma %.1f" % (len(L), sum(x[0] for x in L)))
    for v, (t, k), q in L[:ile]:
        if v > prog * 0.5: print("  takt %2d, szesnastka %4s, waga %.1f: %s" % (t, k, v, "; ".join("%s%d %s (%s) × %s%d %s (%s), %.1f" % (NAZWY[a[2] % 12], a[2] // 12 - 1, a[5], a[3][:5], NAZWY[b[2] % 12], b[2] // 12 - 1, b[5], b[3][:5], d) for _, d, a, b in sorted(q, reverse=True)[:3])))
    return L


def melodia_na_akordach(nuty, akordy):  # ile czasu melodia stoi na dźwiękach akordu, a ile na obcych
    wyn = [0.0, 0.0]
    for k, n, d, _ in nuty:
        for a, da, kl, _ in akordy:
            w = min(k + d, a + da) - max(k, a)
            if w > 0: wyn[0 if n % 12 in kl else 1] += w
    return wyn
