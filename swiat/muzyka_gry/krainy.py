# -*- coding: utf-8 -*-
"""Opisy utworów: tempo, skala, kto gra jaką rolę i na czym wystukiwany jest rytm. Nowa kraina to nowy wpis tutaj (forma `boisko` zostaje), a nie nowy program.
role: nazwa → (instrument z brzmienia.py, dB, panorama −1…1, pogłos); bas: [(instrument, dB)]; tlo: dB długich smyczków
perkusja: zestaw → [(instrument, wzór po 16 znaków na takt, dB, panorama, pogłos)]; skala: siedem wysokości liczonych od D (domyślnie d-moll, czyli te same dźwięki co F-dur)"""
from zespol import MOLL

PLAC = dict(forma="plac", poziomy=dict(melodia=-2.5, akompaniament=1, ozdoby=1), bpm=108, skala=MOLL, hust=0.56, sala=1.25, barwa=((75, 2.5, 0.8),), tlo=-17,
    role=dict(prowadzi=("koto", 0, -0.08, 0.16), cien=("marimba", -9, 0.2, 0.12), odpowiada=("okaryny", -1, 0.1, 0.22), spiewa=("flet", -1, 0.08, 0.28), zadziera=("shamisen", -1, 0.0, 0.10), skubie=("pizz", -6, 0.35, 0.18), osiem=("kwadrat", -7, -0.1, 0.10),
              akordy=("pizz", -6.5, 0.32, 0.12), miekko=("wibrafon", -8, -0.12, 0.25), krople=("marimba", -9, -0.34, 0.12), harfa=("harfa", -9, -0.3, 0.3), iskry=("cwiartka", -17, 0.25, 0.12), dzwoni=("dzwonki", -15, 0.22, 0.4)),
    bas=[("bas", -6), ("pizz_w", -12)],
    perkusja=dict(
        lekko=[("kahon", "8.....5.7.......", -5, 0, 0.05), ("pstryk", "....7.......7...", -9, 0.2, 0.12), ("szejker", "6.3.5.3.6.3.5.35", -18, 0.4, 0.03), ("ryba", "..5..5....5..5..", -13, -0.42, 0.12)],
        skoczniej=[("tamburyn", "....6.......6...", -14, 0.3, 0.08), ("bongo", "......5..5....4.", -11, -0.3, 0.10), ("bongo_n", "............5...", -11, -0.25, 0.10)],
        wypelnij=[("bongo", "........6.5.6.67", -9, -0.3, 0.12), ("bongo_n", "...........5.6..", -9, -0.2, 0.12)],
        rece=[("kahon", "8.....5.7..5....", -5, 0, 0.05), ("klask", "....8.......8...", -9, 0.1, 0.15), ("bongo", "6..4..6...4.6.4.", -10, -0.3, 0.10), ("bongo_n", "..4.....5.......", -10, -0.2, 0.10), ("ryba", "..6...6.....6...", -11, 0.4, 0.12), ("szejker", "6.3.5.3.6.3.5.3.", -18, 0.4, 0.03)],
        cicho=[("kahon", "7.........5.....", -6, 0, 0.05), ("pstryk", "........6.......", -10, 0.2, 0.15), ("szejker", "5.3.4.3.5.3.4.3.", -19, 0.4, 0.03)],
        zadziornie=[("taiko_s", "8.....5.........8..5..7.8.......", -6, -0.1, 0.15), ("klask", "....7.......7...", -9, 0.1, 0.12), ("kahon", "8.......7.......", -6, 0, 0.05), ("shime", "................" "........5.5.55..", -11, 0.3, 0.10), ("szejker", "6.3.5.3.6.3.5.35", -18, 0.4, 0.03)],
        ogrod=[("kahon", "6...............", -7, 0, 0.08), ("szejker", "4...3...4...3...", -20, 0.4, 0.03), ("bebenek", "................" "............6...", -10, -0.3, 0.35), ("ryba", "....4.......4..3", -14, -0.4, 0.2)]))

LAKA = dict(forma="boisko", poziomy=dict(melodia=-1, akompaniament=1, ozdoby=0.5), bpm=132, skala=MOLL, hust=0.5, sala=1.1, tlo=-15, bieg="R.R.R.8.R.R.5.R.",
    role=dict(prowadzi=("shamisen", 0, 0.0, 0.10), cien=("marimba", -9, 0.22, 0.10), drugi=("koto", -3, -0.18, 0.16), spiewa=("flet", 0, 0.06, 0.25), rogi=("rogi", -11, 0.2, 0.3), dzwoni=("dzwonki", -16, 0.25, 0.35), osiem=("kwadrat", -7, 0.1, 0.10),
              akordy=("pizz", -6.5, 0.32, 0.12), uderza=("koto", -6, -0.2, 0.15), krople=("marimba", -9, -0.34, 0.10), iskry=("cwiartka", -16, 0.25, 0.10)),
    bas=[("bas", -5), ("bas8", -13)],
    perkusja=dict(
        bieg=[("stopa", "9.....6.9..6....", -4, 0, 0.03), ("obrecz", "....8.......8...", -8, 0.05, 0.08), ("hat", "6.4.6.4.6.4.6.4.", -17, 0.35, 0.03), ("szejker", "..4...4...4...4.", -15, -0.4, 0.03)],
        mocniej=[("klask", "....7.......7...", -10, 0.0, 0.12), ("tamburyn", "5..5..5.5..5..5.", -16, 0.3, 0.06)],
        werbel=[("shime", "........4.5.5667", -9, 0.2, 0.10), ("tom", "............6...", -9, -0.2, 0.12), ("tom_n", "..............7.", -8, 0.1, 0.12)],
        trybuny=[("trybuny", "9...9...9.9.9...", -5, 0, 0.18), ("taiko", "8...............", -5, 0, 0.2), ("taiko_s", "..............6." "8.....6.....6...", -7, -0.15, 0.18), ("hat", "5...5...5...5...", -18, 0.35, 0.03)],
        matsuri=[("shime", "5.55..5.5.55..5.", -13, 0.3, 0.08), ("stopa", "9.......9.......", -6, 0, 0.03)],
        refren=[("werbel", "....6.......6..3", -11, 0.05, 0.10), ("trybuny", "....6.......6...", -9, 0, 0.18), ("taiko", "7.........5.....", -9, 0, 0.18)],
        oddech=[("stopa", "8...............", -6, 0, 0.05), ("szejker", "5.3.4.3.5.3.4.3.", -15, -0.4, 0.03), ("pstryk", "........6.......", -9, 0.1, 0.2)],
        rosnie=[("shime", "3...3...4...4.4." "4.4.5.5.5555666.", -11, 0.25, 0.12), ("taiko_s", "4.......5......." "5...6...6.6.7...", -8, -0.1, 0.18)]))

KRAINY = dict(plac=PLAC, boisko=LAKA)  # nazwa pliku → opis; „boisko” gra też w krainach bez własnego utworu
