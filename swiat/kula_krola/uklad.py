# -*- coding: utf-8 -*-
"""Gdzie co stoi w sali tronowej i jakiej jest barwy. Czyta to Blender (scena.py), a do gry wpisuje zapiecz.py (blok <UKLAD> w KulaKrolaDane.luau), więc obie sceny są takie same.
Układ: środek posadzki w zerze, Y w górę, widz po stronie +Z; studa i stopnie."""

TRON = (0, 2.0, -9.0)          # dolny środek tronu, stoi na podium
SIEDZI = (0, 4.25, -7.9)       # łapy zwierzaka na tronie
SKALA = 1.6                    # zwierzak na tronie, razy zwykła wielkość
POSTUMENT = (0, 0, 2.5)
KULA = (0, 3.55, 2.5)          # środek kuli, gdy siedzi w łapach postumentu
WISI = (0, 4.8, 2.5)           # i gdy unosi się nad nim w obręczach
KSIEZYC = (0, 12, -42)
# (x, z, obrót): sześć kolumn z ogniem, od wejścia do tronu (kolejność zapalania)
KOLUMNY = [(-11.2, 7.5), (11.2, 7.5), (-12.9, -2.5), (12.9, -2.5), (-10.2, -8.6), (10.2, -8.6)]
SZTANDAR = (0, 10.6, 1.35)     # względem kolumny: wisi na jej przedniej stronie
CHMURY = [  # (model, x, y, z, skala, obrót): ławica, z której wynurza się sala
    (1, -23, -6.5, -14, 1.25, 20), (2, 24, -7, -16, 1.2, -25), (3, -16.5, -4.6, 9, 1.1, 60), (1, 20, -6.0, 7, 1.0, -70), (2, -33, -4.5, -34, 1.5, 15), (1, 34, -5, -36, 1.6, -15),
    (2, -12, -9, -30, 1.9, 0), (1, 13, -9, -31, 1.9, 0), (3, -29, 9.5, -47, 1.3, 0), (3, 29, 14, -48, 1.2, 0), (2, 0, -10.5, -26, 1.7, 0)]
STADION = (0, -52, -4)
MASZTY = [(-26, 19), (26, 19), (-26, -27), (26, -27)]
PODESTY = [(-6.2, -5.0, 3.0), (6.2, -5.0, 3.0), (-10.2, -4.4, 2.2), (10.2, -4.4, 2.2)]  # x, z, wysokość
PRZOD = [-8.0, -4.0, 0.0, 4.0, 8.0]  # x przedniego rzędu
PRZOD_Z = 0.6

# barwy: rzadkość → (księżyc, światło, sztandar); na ekranie, nie dla Neon
BARWY = {
    "spokoj": ("F8D49A", "FFBE68", "6C5CD0"),
    "rare": ("3F9CF2", "54B0FF", "2F86E8"),
    "epic": ("A254F0", "B260FF", "9444E4"),
    "legendary": ("FFB62E", "FFC83C", "F0A018"),
    "mythic": ("F03A62", "FF466E", "DC2C56"),
    "divine": ("5CE8D8", "78FFEC", "34C8C4"),
    "secret": ("FFC246", "FFCE46", "3A2470"),
}
NIEBO = [  # pierścienie kopuły od dołu: wysokość, promień, barwa pasa powyżej
    (-100, 150, "1C1048"), (-70, 150, "281660"), (-46, 150, "3C2080"), (-28, 150, "56309C"), (-16, 150, "7440B0"), (-7, 150, "9850BC"), (0, 150, "BC68C0"), (5, 150, "D886C4"), (10, 150, "AC5CBC"),
    (17, 150, "8446B0"), (26, 150, "6236A0"), (38, 150, "482A8C"), (52, 148, "342074"), (70, 142, "261860"), (92, 126, "1A124C"), (114, 98, "120C3A"), (132, 56, "0C082C"), (140, 0, None)]

# kadry do oglądania: miejsce kamery, na co patrzy, kąt
KADRY = {
    "start": ((0, -26, 66), (0, -21, 0), 62),
    "z_dolu": ((0, -14, 44), (0, 1, -4), 52),
    "wejscie": ((0, 4.6, 22), (0, 5.2, -6), 46),
    "kula": ((0, 5.0, 14.6), (0, 4.9, 0), 36),
    "tron": ((0, 6.4, 10.5), (0, 7.1, -8), 36),
    "z_bliska": ((-2.2, 5.2, 9.4), (0, 3.9, 2.5), 36),
    "grupa": ((0, 8.6, 22), (0, 4.0, -4), 46),
}
