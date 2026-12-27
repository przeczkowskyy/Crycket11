# -*- coding: utf-8 -*-
"""Który odcinek filmu anime liczymy: zmienna środowiska ODC (bez niej 1). Importuje się go przed scenariuszem, bo ustawia kolejność folderów.
Wspólne narzędzia leżą w swiat/film_anime/. To, co należy do jednego odcinka (scenariusz, sceny, grafika, muzyka, głosy, nowe postacie), od odcinka 2 leży w swiat/film_anime/odc<numer>/ i ma pierwszeństwo przed plikiem o tej samej nazwie.
Postacie (obsada) i dodatki biblioteki (aktorzy_dodatki.luau.txt) z wcześniejszych odcinków też są widoczne; plików Pythona z wcześniejszego odcinka nie widać, bo mają jego czas.
Wyniki: robocze/film_anime/ (odcinek 1), robocze/film_anime2/ (odcinek 2) i tak dalej. Rzeczy pobrane z sieci (czcionki, brzmienia, modele głosów, biblioteki) są jedne dla wszystkich: robocze/film_anime/."""
import os, sys
NR = int(os.environ.get("ODC", "1"))
WSP = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(WSP))
TU = WSP if NR == 1 else os.path.join(WSP, "odc%d" % NR)  # folder odcinka
POBRANE = os.path.join(KOR, "robocze", "film_anime")
NAZWA = "film_anime" if NR == 1 else "film_anime%d" % NR
DOM = os.path.join(KOR, "robocze", NAZWA)  # wyniki odcinka
for _p in (os.path.join(KOR, "swiat", "film_promo"), WSP, TU):
    if _p in sys.path:
        sys.path.remove(_p)
    sys.path.insert(0, _p)
FOLDERY = [TU, *(os.path.join(WSP, "odc%d" % n) for n in range(NR - 1, 1, -1)), WSP] if NR > 1 else [TU]  # gdzie szukać postaci i dodatków biblioteki: najpierw ten odcinek, potem wcześniejsze, na końcu wspólne
