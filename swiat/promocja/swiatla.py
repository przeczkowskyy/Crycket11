# -*- coding: utf-8 -*-
# Zestawy świateł obrazów promocyjnych (opis pól: swiat/film_anime/obrobka.py). Tło za postaciami i tak maluje zrob.py, więc liczy się głównie światło na postaciach.
ZESTAWY = dict(
    ikona=dict(slonce=(-150, 38), klucz=(1.10, 1.02, .98), prog=.10, cien1=(.92, .72, .98), cien2=(.80, .66, .92), nasyc=1.16, od_dolu=(.40, .78, 1, .34), rim=(1, .96, .80), rim_px=15, rim_sila=1.0, rim_skad=(-.7, .7),
               zenit=(.10, .03, .32), srodek=(.36, .08, .62), horyzont=(.90, .30, .80), tarcza=0, halo=0, cirrus=0, poswiata=.55, winieta=0, kreska=(.07, .03, .20), kreska_px=9.5, kreska_w=3.0),
    miniatura=dict(slonce=(-150, 36), klucz=(1.10, 1.0, .96), prog=.10, cien1=(.90, .74, 1.0), cien2=(.80, .70, .94), nasyc=1.14, od_dolu=(1, .66, .30, .30), rim=(1, .90, .58), rim_px=9, rim_sila=1.0, rim_skad=(.8, .5),
                   tlo_klucz=(.98, .92, 1.04), tlo_cien=(.46, .40, .82), mgla=(.70, .38, .84), mgla_d=420, mgla_max=.55, dal=(.72, .50, 1, .4), zenit=(.10, .06, .40), srodek=(.36, .16, .70), horyzont=(1, .56, .62), el_srodek=.20, el_zenit=.75, tarcza=0, halo=0,
                   gwiazdy=.5, cirrus=.3, poswiata=.8, winieta=.10, kreska=(.07, .03, .20), kreska_px=4.6, kreska_w=2.0),
    gra=dict(slonce=(-150, 40), klucz=(1.08, 1.03, .96), prog=.08, cien1=(.88, .80, 1.0), cien2=(.76, .72, .98), nasyc=1.14, od_dolu=(.55, .85, 1, .24), rim=(1, .98, .80), rim_px=9, rim_sila=.9, rim_skad=(-.7, .6),
                    tlo_klucz=(1.02, 1.0, .98), tlo_cien=(.58, .62, .98), mgla=(.62, .86, 1), mgla_d=460, mgla_max=.60, dal=(.70, .90, 1, .4), zenit=(.05, .30, .95), srodek=(.20, .62, 1), horyzont=(.78, .96, 1), el_srodek=.22, el_zenit=.8, tarcza=0, halo=0,
                    gwiazdy=0, cirrus=.35, poswiata=.55, winieta=0, kreska=(.07, .03, .20), kreska_px=4.6, kreska_w=2.0),
    **{"swiat_" + k: dict(slonce=(-150, 40), klucz=kl, prog=.08, cien1=(.86, .80, 1.0), cien2=(.76, .72, .96), nasyc=1.18, tarcza=0, halo=0, cirrus=ci, gwiazdy=gw, winieta=0, poswiata=.7, kreska=(.07, .03, .20), kreska_px=3.6, kreska_w=1.8,
                          tlo_klucz=tk, tlo_cien=tc, mgla=ho, mgla_d=520, mgla_max=.45, dal=(*sr, .25), zenit=ze, srodek=sr, horyzont=ho, el_srodek=.20, el_zenit=.75)
       for k, (ze, sr, ho, kl, tk, tc, ci, gw) in dict(  # zenit, środek, horyzont, klucz, tło w świetle, tło w cieniu, chmurki, gwiazdy: każda kraina ma swoją barwę, żeby promienie się nie zlały
           trawa=((.06, .34, .95), (.22, .66, 1), (.80, .97, 1), (1.05, 1.02, .96), (1.05, 1.05, 1), (.58, .66, .95), .4, 0), pustynia=((.98, .48, .10), (1, .70, .22), (1, .92, .60), (1.12, 1, .84), (1.12, 1.02, .86), (.80, .56, .62), 0, 0),
           candy=((.98, .36, .74), (1, .60, .86), (1, .88, .95), (1.08, 1, 1.02), (1.08, 1.0, 1.04), (.86, .62, .94), .3, 0), ocean=((.00, .22, .62), (.02, .52, .82), (.30, .92, .92), (.96, 1.06, 1.08), (.92, 1.08, 1.08), (.34, .56, .92), 0, 0),
           wulkan=((.16, .01, .05), (.56, .06, .04), (1, .42, .08), (1.14, .92, .82), (1.12, .90, .80), (.62, .28, .40), 0, 0), kosmos=((.05, .01, .22), (.26, .06, .56), (.72, .26, .96), (1.02, .96, 1.10), (1.0, .94, 1.12), (.46, .36, .92), 0, 1),
           lodowiec=((.02, .26, .56), (.10, .66, .80), (.66, 1, .94), (.98, 1.04, 1.10), (1.0, 1.05, 1.10), (.52, .68, 1), 0, .4), miasto=((.06, .01, .24), (.42, .02, .50), (1, .20, .62), (1.04, .92, 1.08), (1.02, .92, 1.10), (.36, .28, .86), 0, .3),
           olimp=((.30, .62, 1), (.70, .88, 1), (1, .96, .78), (1.10, 1.06, .96), (1.10, 1.08, 1.0), (.74, .72, .96), .6, 0), widmo=((.05, .02, .16), (.22, .06, .38), (.98, .46, .12), (.98, .94, 1.06), (.94, .92, 1.06), (.40, .32, .74), 0, .5),
           smocza=((.62, .02, .12), (.92, .16, .24), (1, .68, .52), (1.10, .98, .92), (1.08, .98, .94), (.70, .40, .62), 0, 0)).items()},
    **{"plakat_" + k: dict(slonce=(-150, 38), klucz=kl, prog=.08, cien1=c1, cien2=c2, nasyc=ns, od_dolu=dol, rim=rim, rim_px=9, rim_sila=.9, rim_skad=(-.7, .7), zenit=(.5, .5, .5), srodek=(.5, .5, .5), horyzont=(.5, .5, .5), tarcza=0, halo=0, cirrus=0,
                               poswiata=.35, winieta=0, kreska=(.07, .03, .20), kreska_px=5.0, kreska_w=2.2)
       for k, (kl, c1, c2, ns, dol, rim) in dict(
           nit=((1.10, 1.06, 1.06), (.78, .66, .88), (.62, .52, .80), 1.16, (1, .10, .16, .30), (1, 1, 1)), sekret=((1.10, 1.03, 1.0), (.90, .74, 1.0), (.78, .66, .94), 1.16, (1, .50, 1, .25), (1, .96, 1)),
           smoki=((1.10, 1.03, .96), (.88, .72, .92), (.74, .60, .88), 1.16, (1, .60, .20, .30), (1, .94, .70)), zagroda=((1.08, 1.03, .98), (.90, .82, 1.0), (.80, .74, .98), 1.16, (.60, 1, .50, .15), (1, 1, .90))).items()},
)
