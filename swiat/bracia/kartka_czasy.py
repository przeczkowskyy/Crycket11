# -*- coding: utf-8 -*-
"""Zdobywanie RED THREAD (stara, wyrwana kartka): wspólne chwile, wymiary i tory. Czyta je Blender (kartka_ruch.py) i wypiekanie do gry (kartka_zapiecz.py).
q = sekundy od pierwszej klatki sceny; a = sekundy aktu, od chwili, gdy kartka jest już w łapkach (q = CZAS).
  q 0,20 wlatuje zza kamery · 1,32 plask na pyszczek · 2,02 kotek ją odkleja · 2,12 cięcie nad ramię · 2,40 kartka prostuje się w łapkach · 3,00 czyta
  a 0,80 kreska ożywa · 1,00 schodzi z papieru i rozgląda się · 1,62 odlatuje po brakujący dół · 2,54 pierwszy z pięciu ściegów · 3,34 wyszywa RED THREAD · 4,06 kokarda i chwila na całą zszytą kartkę · 4,80 wybuch"""
import math
PX = 0.077  # piksel kartki w studach
SZER, GORA, DOL = 46 * PX, 36 * PX, 16 * PX  # szerokość, górna część (wiersze 0–35), oderwany dół (wiersze 30–45)
V_GORA, V_DOL = 5 * PX, -15 * PX  # środki obu części w układzie całej kartki (v w górę)
WIERSZY_G, WIERSZY_D = 3, 4  # z tylu wierszy pikseli jest jeden pas (pasy się zginają)

# ------------------------------------------------------------------ otwieranie
CZAS, WLATUJE, PLASK, ODKLEJA, CIECIE, PROSTUJE = 3.0, 0.20, 1.32, 2.02, 2.12, 2.40
LOT_OD, LOT_DO = 0.10, 2.16
GLOWA = (1.36, 2.92, 5.26, 1.34)  # pół szerokości, dół, góra, przód (|z|) głowy stojącego kotka
TWARZ = (0, 4.12, -1.44)  # środek kartki na pyszczku
KAM_P = ((2.6, 4.6, -10.5), (0, 4.2, -0.8), 44)  # kamera otwierania: miejsce, na co patrzy, kąt w pionie


def z_kamery(d, sx, sy):  # punkt na ekranie otwierania: głębokość, w prawo i w górę (1 = brzeg ekranu 16 : 9) → układ kotka
    k, c = KAM_P[0], KAM_P[1]
    f = [c[i] - k[i] for i in range(3)]
    n = math.sqrt(sum(x * x for x in f))
    f = [x / n for x in f]
    r = (-f[2], 0, f[0])
    n = math.hypot(r[0], r[2])
    r = (r[0] / n, 0, r[2] / n)
    u = (r[1] * f[2] - r[2] * f[1], r[2] * f[0] - r[0] * f[2], r[0] * f[1] - r[1] * f[0])
    h = math.tan(math.radians(KAM_P[2] / 2)) * d
    return tuple(k[i] + f[i] * d + r[i] * sx * h * 16 / 9 + u[i] * sy * h for i in range(3))


TOR = [(0.10, *z_kamery(1.6, 2.6, 1.6)), (0.40, *z_kamery(4.6, 0.50, 0.22)), (0.70, *z_kamery(6.6, -0.58, -0.16)), (0.96, *z_kamery(7.8, -0.42, 0.55)), (1.15, *z_kamery(8.0, 0.02, 0.52)), (PLASK, *TWARZ), (PLASK + 0.04, *TWARZ), (LOT_DO, *TWARZ)]
# obroty w stopniach: przód–tył, wokół pionu, w płaszczyźnie kartki; zero = leży płasko na pyszczku, rysunkiem do kotka; 180 wokół pionu = rysunek widać z kamery
OBROTY = [(0.10, -50, 226, -40), (0.40, -12, 190, -13), (0.70, 24, 158, 17), (0.96, 58, 92, 24), (1.15, 34, 30, 6), (PLASK, 0, 0, -7), (PLASK + 0.04, 0, 0, -7), (LOT_DO, 0, 0, -7)]

# ------------------------------------------------------------------ akt
ZYJE, WSTAJE, LECI, SZARPIE = 0.80, 1.00, 1.62, 1.98
SCIEGI = (2.54, 2.78, 2.98, 3.15, 3.30)
PISZE, NAPISANE, KOKARDA, WYBUCH = 3.34, 3.88, 4.06, 4.80
DOL_OD, DOL_DO = 1.98, 2.58
TOR_DOLU = [(DOL_OD, 7.6, -1.5, 2.3), (2.18, 4.3, -2.1, 2.2), (2.34, 1.35, -2.05, 1.25), (2.48, 0.08, V_DOL - 0.42, 0.26), (DOL_DO, 0.0, V_DOL - 0.38, 0.05)]
OBROT_DOLU = [(DOL_OD, -40), (2.18, -26), (2.34, -14), (2.48, -9), (DOL_DO, -8)]
