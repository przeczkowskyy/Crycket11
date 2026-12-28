# -*- coding: utf-8 -*-
"""Wygląd filmu anime: zestawy świateł i programy karty graficznej (GLSL). Używa tego obraz_blender.py; samo nic nie rysuje.
Kolejność przebiegów: cień słońca → bufory tła → niebo i tło jak malowane (pędzel Kuwahary) → bufory postaci → gładkie oczy → stopnie światła → kreska → szkło i smugi → poświata, promienie, barwa kadru.
Wszystkie barwy są takie, jak na ekranie (sRGB), bo to malowanie, a nie liczenie światła. Kierunki w świecie Roblox (Y w górę)."""

import os

# ------------------------------------------------------------------ zestawy świateł
# slonce: (obrót w prawo od kierunku patrzenia, wysokość) w stopniach, liczone od pierwszej klatki ujęcia; scena może podać własny kierunek (slonce[f])
# klucz: mnożnik barwy w świetle. Cień najpierw zmienia odcień (rudy → malinowy, biel → jasny fiolet, granat → ciemny fiolet: cien_barwa niżej), potem mnoży go cien1, a w głębokim cieniu jeszcze cien2
# ton: (barwa, siła) paleta nocy: tyle własnej barwy oddaje postać na rzecz barwy światła; mgla_dol: pas mgły u podnóża dali
# dal: (barwa, siła) zimne zabarwienie dalekich gór, słabnie ku szczytom
# lampy_sila: mnożnik mocy lamp w tym zestawie; snop: barwa przezroczystych części tła (snopy światła); siatka: krycie siatki bramki, gdy stoi przed postacią
# oczy_zas: jaka część zasięgu lampy „oczy” zostaje (czerwień tylko wokół oczu); oczy_dol: im więcej, tym mniej czerwieni poniżej oczu
# od_dolu: światło odbite od ziemi (barwa, siła); rim: barwa obwódki, szerokość w px (przy 1080), siła, (x, y) skąd na ekranie
# reflektory: siła snopów światła zza trybun (dwie barwy); iskry: barwne iskry niesione wiatrem po niebie (dwie barwy); swiatelko: (barwa, siła) blady snop światła z góry na pingwinie, robi się sam
# „a>b:0.4” zamiast nazwy zestawu: światło w drodze z zestawu a do b (0–1); tak zmienia się w środku ujęcia
# szew: gdzie malowane niebo się styka (obrót w radianach, 0: dokładnie za kamerą patrzącą w −Z, jak w odc. 1 i 2); szarosc: 0–1 bez koloru, zostaje tylko granat na koszulkach; gladko: w tym promieniu od środka miejsca śnieg bez rysunku zasp
# tlo_*: światło na tle; mgla: barwa, po ilu studach gęstnieje, ile najwyżej, do jakiej wysokości; niebo: zenit, środek, horyzont
DOM = dict(
    slonce=(-140, 42), klucz=(1.04, 1.02, .98), prog=.10, cien1=(1, 1, 1), cien2=(.82, .75, .93), nasyc=1.05, ton=(1, 1, 1, 0), od_dolu=(.70, .82, 1, .30),
    rim=(1, .97, .88), rim_px=9, rim_sila=.9, rim_skad=(-.8, .6), kreska=(.09, .08, .24), kreska_px=6.4, kreska_w=2.3,
    tlo_klucz=(.98, .985, .97), tlo_cien=(.60, .69, .95), tlo_mnoz=(1, 1, 1), pedzel=1.0, zaspy=.6,
    mgla=(.75, .86, 1), mgla_d=420, mgla_max=.70, mgla_h=120, mgla_niebo=.6, mgla_dol=.35, dal=(.74, .80, 1, .35),
    zenit=(.08, .32, .80), srodek=(.26, .60, .97), horyzont=(.80, .94, 1), el_srodek=.26, el_zenit=.85,
    tarcza=.022, tarcza_b=(1, .96, .84), halo=.5, chmury=0, chm_skala=1, chm_ziarno=0, chm_wys=.30, chm_jasne=(1, 1, 1), chm_cien=(.62, .68, .93), cirrus=.25,
    gwiazdy=0, ksiezyc=0, ksiezyc_k=(30, 28), zorza=0, zorza_el=.22, zorza_1=(.25, 1, .62), zorza_2=(.52, .30, .98), zorza_az=0,
    gora=(1, 1, 1, 0), dol=(.2, .15, .45, 0), oczy_zas=.62, oczy_dol=.9, lampy_sila=1, siatka=.28, snop=(1, 1, 1), poswiata=.55, prog_posw=.80, winieta=.14, promienie=0, postac=(1, 1, 1), blask=.40, przezr=0,
    reflektory=0, refl_1=(1, .30, .66), refl_2=(1, .66, .46), szew=0, szarosc=0, gladko=0, iskry=0, iskry_1=(1, .42, .78), iskry_2=(1, .82, .40), swiatelko=(1, 1, 1, 0),
    woda=(.24, .15, .10, .55), lustro=(1, 1, 1), fala=.35, blyszczy=.5, deszcz=(.86, .92, 1),  # odcinek 6 (obraz_pogoda.py): barwa wody w głębi i siła odbicia, zabarwienie odbicia, jak mocno woda faluje, połysk mokrego błota, barwa smug deszczu
)
ZESTAWY = dict(
    zloty=dict(slonce=(-24, 13), klucz=(1.12, 1.0, .86), prog=.04, cien1=(1.04, .95, 1.0), od_dolu=(.66, .78, 1, .42), rim=(1, .90, .62), rim_px=14, rim_sila=1.0, rim_skad=(.85, .45),
               tlo_klucz=(1.05, .995, 1.0), tlo_cien=(.66, .72, 1.0), zaspy=1.0, dal=(.62, .68, 1, .75), mgla=(1, .82, .80), mgla_d=1100, mgla_max=.46, mgla_h=70, mgla_niebo=.55,
               zenit=(.30, .46, .86), srodek=(.92, .68, .80), horyzont=(1, .82, .64), el_srodek=.085, el_zenit=.25, tarcza=.030, tarcza_b=(1, .95, .80), halo=.8,
               mgla_dol=.75, chmury=1, chm_wys=.13, chm_skala=.72, chm_ziarno=.4, chm_jasne=(1, .94, .88), chm_cien=(.70, .60, .88), cirrus=.7, promienie=.35, gora=(.10, .20, .66, .14), dol=(.36, .34, .86, .10), poswiata=.7),
    groza=dict(slonce=(168, 24), klucz=(.74, .86, .92), ton=(.72, .92, 1.10, .22), prog=.28, cien1=(.42, .48, .76), cien2=(.55, .50, .80), nasyc=1.05, od_dolu=(.30, .46, .84, .22), rim=(.50, 1, .76), rim_px=13, rim_sila=1.0, rim_skad=(.75, .6),
               tlo_klucz=(.50, .74, .80), tlo_cien=(.20, .26, .52), mgla=(.10, .34, .38), mgla_d=260, mgla_max=.75, mgla_niebo=.5, zenit=(.02, .03, .13), srodek=(.04, .12, .25), horyzont=(.12, .42, .42), tarcza=0, halo=0,
               gwiazdy=.8, zorza=1.2, zorza_el=.20, zorza_1=(.24, 1, .58), zorza_2=(.10, .55, .80), gora=(.02, .02, .14, .25), dol=(.05, .02, .20, .25), poswiata=.95, winieta=.36, kreska=(.03, .03, .13), cirrus=0),
    noc=dict(slonce=(-128, 40), klucz=(.86, .92, 1.10), ton=(.80, .90, 1.20, .14), prog=.14, cien1=(.60, .66, .96), od_dolu=(.36, .50, .98, .28), rim=(.76, .92, 1), rim_px=11, rim_sila=1.0, rim_skad=(-.7, .7),
             tlo_klucz=(.56, .68, .96), tlo_cien=(.26, .33, .66), mgla=(.20, .32, .66), mgla_d=330, mgla_max=.72, zenit=(.03, .05, .22), srodek=(.08, .16, .42), horyzont=(.24, .42, .76), tarcza=0, halo=0,
             gwiazdy=1, ksiezyc=.052, ksiezyc_k=(-26, 25), zorza=.35, zorza_el=.30, chmury=1, chm_wys=.12, chm_jasne=(.44, .56, .88), chm_cien=(.15, .20, .46), gora=(.03, .04, .2, .15), dol=(.1, .08, .3, .15), poswiata=.75, winieta=.26, kreska=(.05, .05, .18), cirrus=.1),
    zorza=dict(slonce=(160, 30), klucz=(.94, .98, 1.08), ton=(.80, .95, 1.20, .10), prog=.18, cien1=(.58, .70, .96), od_dolu=(.36, .62, .96, .32), rim=(.60, 1, .86), rim_px=13, rim_sila=1.0, rim_skad=(.6, .75),
               tlo_klucz=(.60, .82, .94), tlo_cien=(.28, .36, .68), mgla=(.24, .56, .66), mgla_d=330, mgla_max=.7, zenit=(.04, .05, .26), srodek=(.08, .20, .46), horyzont=(.28, .62, .68), tarcza=0, halo=0,
               gwiazdy=1, zorza=1.35, zorza_el=.26, gora=(.05, .04, .3, .12), dol=(.10, .08, .35, .18), poswiata=.95, winieta=.24, kreska=(.05, .05, .19), cirrus=0),
    trening_laka=dict(slonce=(-120, 38), klucz=(.94, .88, 1.08), prog=.16, cien1=(.64, .60, .98), od_dolu=(.60, .40, .90, .30), rim=(1, .62, .92), rim_px=12, rim_sila=1.0, rim_skad=(-.8, .5),
                      tlo_klucz=(.62, .62, .98), tlo_cien=(.27, .26, .62), mgla=(.34, .24, .62), mgla_d=300, mgla_max=.6, zenit=(.05, .04, .24), srodek=(.16, .12, .46), horyzont=(.52, .32, .74), tarcza=0, halo=0,
                      gwiazdy=1, ksiezyc=.040, ksiezyc_k=(22, 26), poswiata=1.0, winieta=.26, kreska=(.06, .04, .18), cirrus=.1, gora=(.1, .02, .3, .15), dol=(.1, .02, .3, .2)),
    trening_pustynia=dict(slonce=(-150, 62), klucz=(1.10, 1.04, .90), prog=.08, cien1=(1.04, .90, .84), od_dolu=(1, .80, .56, .34), rim=(1, .96, .78), rim_px=9, rim_sila=.9,
                          tlo_klucz=(1.06, 1.0, .88), tlo_cien=(.70, .55, .80), mgla=(1, .90, .72), mgla_d=420, mgla_max=.7, zenit=(.05, .36, .82), srodek=(.22, .64, .95), horyzont=(.98, .93, .78), tarcza=.03, halo=.7,
                          chmury=1, chm_wys=.16, chm_cien=(.74, .74, .92), dol=(.6, .2, .1, .08), poswiata=.7),
    trening_wulkan=dict(slonce=(150, 26), klucz=(1.06, .95, .90), prog=.12, cien1=(.84, .66, .84), cien2=(.74, .62, .86), od_dolu=(1, .50, .20, .50), rim=(1, .60, .16), rim_px=16, rim_sila=1.0, rim_skad=(.7, .5),
                        tlo_klucz=(.58, .37, .63), tlo_cien=(.22, .14, .40), mgla=(.38, .11, .27), mgla_d=230, mgla_max=.7, mgla_dol=.45, dal=(.8, .6, 1, .3), zenit=(.05, .03, .17), srodek=(.24, .07, .28), horyzont=(1, .42, .12), el_srodek=.15, el_zenit=.5, tarcza=0, halo=0,
                        gwiazdy=.4, chmury=1, chm_wys=.26, chm_jasne=(.86, .32, .22), chm_cien=(.17, .07, .24), gora=(.04, .02, .16, .2), dol=(.5, .08, .1, .10), poswiata=1.1, winieta=.26, kreska=(.09, .03, .13), cirrus=0),
    trening_kosmos=dict(slonce=(-125, 34), klucz=(1.02, .98, 1.06), prog=.14, cien1=(.66, .60, 1.0), od_dolu=(.70, .36, .98, .34), rim=(.74, .86, 1), rim_px=12, rim_sila=1.0,
                        tlo_klucz=(.84, .80, 1.0), tlo_cien=(.30, .25, .62), mgla=(.12, .06, .30), mgla_d=900, mgla_max=.4, zenit=(.02, .01, .09), srodek=(.08, .04, .24), horyzont=(.30, .12, .50), tarcza=0, halo=0,
                        gwiazdy=1.6, zorza=.5, zorza_el=.1, zorza_1=(.9, .3, .85), zorza_2=(.25, .35, .98), poswiata=1.0, winieta=.22, cirrus=0),
    trening_snieg=dict(slonce=(-132, 46), klucz=(.84, .92, 1.10), prog=.14, cien1=(.58, .64, .96), od_dolu=(.40, .54, 1, .30), rim=(.80, .92, 1), rim_px=11, rim_sila=.9,
                       tlo_klucz=(.52, .64, .94), tlo_cien=(.24, .31, .64), mgla=(.18, .28, .60), mgla_d=280, mgla_max=.7, zenit=(.03, .05, .20), srodek=(.07, .14, .38), horyzont=(.20, .36, .68), tarcza=0, halo=0,
                       gwiazdy=1.2, ksiezyc=.060, ksiezyc_k=(20, 24), poswiata=.75, winieta=.30, cirrus=0),
    tunel=dict(ton=(1.0, .99, 1.04, .45), slonce=(178, 10), klucz=(1.06, 1.0, .92), prog=.40, cien1=(.90, .86, .98), cien2=(.76, .70, .88), od_dolu=(1, .86, .72, .40), rim=(1, .93, .74), rim_px=18, rim_sila=1.0, rim_skad=(.75, .5),
               tlo_klucz=(1.0, .74, .58), tlo_cien=(.30, .20, .44), snop=(1, .80, .55), mgla=(1, .88, .68), mgla_d=70, mgla_max=.85, mgla_h=0, mgla_niebo=0, zenit=(1, .96, .84), srodek=(1, .95, .82), horyzont=(1, .97, .88), tarcza=0, halo=0, cirrus=0,
               promienie=.9, poswiata=1.1, winieta=.40, kreska=(.06, .05, .14)),
    burza=dict(slonce=(-118, 30), klucz=(.88, .95, 1.08), ton=(.86, .95, 1.10, .16), prog=.18, cien1=(.58, .64, .88), od_dolu=(.50, .62, .90, .28), rim=(.84, .95, 1), rim_px=12, rim_sila=1.0,
               tlo_klucz=(.60, .68, .88), tlo_cien=(.28, .33, .56), mgla=(.40, .48, .68), mgla_d=130, mgla_max=.85, zenit=(.07, .09, .22), srodek=(.18, .24, .42), horyzont=(.46, .55, .74), tarcza=0, halo=0,
               chmury=1, chm_wys=.55, chm_jasne=(.50, .58, .78), chm_cien=(.15, .18, .36), poswiata=.7, winieta=.30, cirrus=.3),
    mrok=dict(slonce=(-150, 50), klucz=(.42, .40, .78), ton=(.86, .78, 1.10, .62), prog=.30, cien1=(.30, .32, .60), cien2=(.55, .50, .78), od_dolu=(.30, .26, .70, .16), rim=(.66, .64, 1), rim_px=8, rim_sila=.5,
              tlo_klucz=(.20, .19, .40), tlo_cien=(.08, .08, .22), mgla=(.04, .03, .14), mgla_d=90, mgla_max=.9, mgla_niebo=.3, zenit=(.01, .01, .05), srodek=(.03, .02, .11), horyzont=(.09, .06, .25), tarcza=0, halo=0,
              gwiazdy=.5, poswiata=1.0, winieta=.40, kreska=(.03, .02, .10), cirrus=0, zaspy=.3),
    fiolet=dict(slonce=(-150, 34), klucz=(1.0, .88, 1.14), ton=(1.0, .82, 1.20, .14), prog=.16, cien1=(.70, .60, 1.0), od_dolu=(.86, .40, 1, .36), rim=(1, .70, 1), rim_px=13, rim_sila=1.0,
                tlo_klucz=(.70, .56, 1.0), tlo_cien=(.32, .22, .66), mgla=(.46, .22, .76), mgla_d=230, mgla_max=.75, zenit=(.06, .02, .22), srodek=(.24, .08, .50), horyzont=(.76, .38, .92), tarcza=0, halo=0,
                gwiazdy=.9, zorza=.6, zorza_1=(.98, .42, .92), zorza_2=(.40, .30, 1), poswiata=1.0, winieta=.26, kreska=(.07, .03, .20), cirrus=.1, promienie=0),
    swit=dict(slonce=(-30, 16), klucz=(1.10, .98, .90), prog=.06, cien1=(1.06, .97, 1.02), od_dolu=(1, .80, .90, .36), rim=(1, .90, .70), rim_px=14, rim_sila=1.0, rim_skad=(-.8, .55),
              tlo_klucz=(1.06, .98, .97), tlo_cien=(.68, .66, .98), zaspy=1.0, mgla=(1, .82, .80), mgla_d=600, mgla_max=.60, zenit=(.34, .46, .88), srodek=(.86, .66, .88), horyzont=(1, .82, .68), el_srodek=.14, el_zenit=.45, tarcza=.032, tarcza_b=(1, .96, .84), halo=.9,
              chmury=1, chm_wys=.24, chm_skala=.55, chm_jasne=(1, .93, .88), chm_cien=(.78, .60, .88), cirrus=.6, promienie=.45, poswiata=.8, dol=(.6, .3, .6, .05)),
    scena=dict(slonce=(-122, 36), klucz=(1.02, .90, 1.04), ton=(1.02, .80, 1.14, .12), prog=.16, cien1=(.66, .50, .88), cien2=(.70, .58, .84), od_dolu=(1, .30, .66, .34), rim=(1, .40, .76), rim_px=15, rim_sila=1.0, rim_skad=(.8, .5),
               tlo_klucz=(.80, .38, .72), tlo_cien=(.31, .13, .42), mgla=(.54, .10, .42), mgla_d=230, mgla_max=.72, mgla_niebo=.45, dal=(.70, .50, 1, .4), zenit=(.05, .01, .15), srodek=(.20, .04, .31), horyzont=(.84, .20, .55), el_srodek=.17, el_zenit=.6, tarcza=0, halo=0,
               gwiazdy=.6, reflektory=1.5, poswiata=1.0, winieta=.32, kreska=(.07, .02, .16), cirrus=0, gora=(.06, .0, .16, .20), dol=(.34, .02, .26, .16)),
    smutek=dict(slonce=(-140, 52), klucz=(.70, .80, 1.05), ton=(.78, .88, 1.20, .30), prog=.16, cien1=(.46, .53, .86), cien2=(.70, .66, .88), nasyc=.96, od_dolu=(.32, .44, .84, .20), rim=(.80, .92, 1), rim_px=9, rim_sila=.85, rim_skad=(-.6, .8),
                tlo_klucz=(.40, .50, .78), tlo_cien=(.17, .22, .46), mgla=(.13, .19, .41), mgla_d=150, mgla_max=.86, mgla_niebo=.7, zenit=(.02, .03, .12), srodek=(.05, .08, .23), horyzont=(.17, .25, .47), tarcza=0, halo=0,
                gwiazdy=.35, poswiata=.6, winieta=.42, kreska=(.04, .04, .15), cirrus=0, swiatelko=(.80, .90, 1, 1), gora=(.01, .02, .10, .30), dol=(.03, .04, .20, .25)),
    szmaragd=dict(slonce=(-150, 30), klucz=(.92, 1.03, 1.0), ton=(.78, 1.04, 1.04, .12), prog=.17, cien1=(.46, .66, .84), cien2=(.60, .60, .84), od_dolu=(.26, .92, .72, .32), rim=(.62, 1, .82), rim_px=17, rim_sila=1.0, rim_skad=(.75, .6),
                  tlo_klucz=(.48, .88, .82), tlo_cien=(.13, .31, .48), mgla=(.08, .46, .44), mgla_d=210, mgla_max=.80, mgla_niebo=.5, dal=(.55, .85, .95, .45), zenit=(.01, .06, .15), srodek=(.02, .28, .33), horyzont=(.34, .92, .68), el_srodek=.20, el_zenit=.62, tarcza=0, halo=0,
                  gwiazdy=.5, iskry=1.0, zorza=.75, zorza_el=.24, zorza_1=(.26, 1, .66), zorza_2=(.10, .78, .88), chmury=1, chm_wys=.30, chm_skala=1.6, chm_jasne=(.20, .62, .58), chm_cien=(.07, .36, .44), poswiata=1.0, winieta=.30, kreska=(.02, .07, .15), cirrus=0, gora=(.0, .05, .12, .18), dol=(.0, .14, .20, .20)),
    dzien=dict(slonce=(-140, 48), nasyc=1.12, tlo_klucz=(1.08, 1.05, 1.02), tlo_cien=(.62, .72, 1.0), zaspy=.45, chmury=1, chm_wys=.30, poswiata=.6),
    pastel=dict(slonce=(-130, 50), klucz=(1.03, 1.01, 1.0), cien1=(1.10, 1.06, 1.06), cien2=(.90, .82, .94), nasyc=1.0, od_dolu=(1, .80, .92, .30), rim=(1, 1, 1), rim_px=10, rim_sila=.8, kreska=(.36, .16, .40), poswiata=.5, winieta=0, przezr=1),
    # odcinek 3: dzień gaśnie razem z nadzieją (zloty → zachod → zmierzch) i wraca z bramy (swieto); wspomnienie: szary błękit
    zachod=dict(szew=-1.4, gladko=40, slonce=(-16, 17), klucz=(1.14, .93, .80), prog=.05, cien1=(1.02, .85, .98), cien2=(.92, .86, .97), od_dolu=(.86, .62, 1, .42), rim=(1, .76, .42), rim_px=15, rim_sila=1.0, rim_skad=(.8, .5),
                tlo_klucz=(1.07, .84, .80), tlo_cien=(.54, .47, .88), zaspy=1.0, dal=(.60, .48, .92, .6), mgla=(1, .62, .56), mgla_d=900, mgla_max=.52, mgla_h=80, mgla_niebo=.55, mgla_dol=.7,
                zenit=(.24, .24, .64), srodek=(.84, .44, .62), horyzont=(1, .68, .40), el_srodek=.11, el_zenit=.38, tarcza=.040, tarcza_b=(1, .90, .62), halo=1.0,
                chmury=1, chm_wys=.16, chm_skala=.72, chm_ziarno=.4, chm_jasne=(1, .74, .62), chm_cien=(.56, .38, .70), cirrus=.8, promienie=.4, gora=(.12, .10, .50, .16), dol=(.50, .22, .60, .10), poswiata=.8, winieta=.18, kreska=(.12, .06, .24)),
    zmierzch=dict(szew=-1.4, gladko=40, slonce=(-20, 12), klucz=(.80, .78, 1.04), ton=(.94, .90, 1.12, .08), prog=.12, cien1=(.92, .78, 1.04), cien2=(.92, .88, .97), od_dolu=(.42, .42, .92, .30), rim=(1, .64, .46), rim_px=13, rim_sila=1.0, rim_skad=(.8, .5),
                  tlo_klucz=(.62, .60, .96), tlo_cien=(.32, .32, .68), zaspy=.8, dal=(.34, .32, .74, .6), mgla=(.44, .34, .68), mgla_d=700, mgla_max=.60, mgla_h=90, mgla_niebo=.55, mgla_dol=.6,
                  zenit=(.05, .07, .28), srodek=(.26, .21, .54), horyzont=(1, .54, .42), el_srodek=.075, el_zenit=.42, tarcza=0, halo=.5,
                  gwiazdy=.6, chmury=1, chm_wys=.12, chm_skala=.72, chm_ziarno=.4, chm_jasne=(.86, .48, .56), chm_cien=(.22, .18, .46), cirrus=.4, gora=(.03, .04, .20, .16), dol=(.10, .08, .32, .14), poswiata=1.0, winieta=.24, kreska=(.06, .05, .20)),
    swieto=dict(szew=-1.4, gladko=40, slonce=(8, 22), klucz=(1.12, 1.0, .82), prog=.06, cien1=(1.08, .92, .90), cien2=(.94, .88, .93), od_dolu=(1, .80, .56, .40), rim=(1, .88, .50), rim_px=18, rim_sila=1.0, rim_skad=(.6, .7),
                tlo_klucz=(1.0, .80, .66), tlo_cien=(.46, .36, .70), zaspy=.8, dal=(.62, .44, .80, .5), mgla=(1, .78, .48), mgla_d=420, mgla_max=.60, mgla_h=60, mgla_niebo=.5, mgla_dol=.6,
                zenit=(.10, .10, .40), srodek=(.62, .34, .58), horyzont=(1, .80, .44), el_srodek=.26, el_zenit=.62, tarcza=0, tarcza_b=(1, .90, .60), halo=1.0,
                gwiazdy=.5, reflektory=.9, refl_1=(1, .84, .46), refl_2=(1, .66, .40), chmury=1, chm_wys=.14, chm_skala=.72, chm_ziarno=.4, chm_jasne=(1, .72, .52), chm_cien=(.44, .28, .60), cirrus=.4, iskry=.5, iskry_1=(1, .80, .36), iskry_2=(1, .94, .70), snop=(1, .86, .54), promienie=.7, poswiata=1.0, winieta=.18, kreska=(.12, .06, .20)),
    wspomnienie=dict(szew=-1.4, gladko=40, slonce=(-35, 40), klucz=(.96, 1.0, 1.06), prog=.10, cien1=(.72, .76, .90), cien2=(.80, .80, .90), szarosc=.93, od_dolu=(.70, .78, .92, .22), rim=(.94, .97, 1), rim_px=10, rim_sila=.8,
                     tlo_klucz=(.80, .84, .92), tlo_cien=(.42, .47, .60), zaspy=.2, dal=(.62, .67, .78, .4), mgla=(.62, .67, .78), mgla_d=170, mgla_max=.70, mgla_niebo=.5, zenit=(.30, .34, .44), srodek=(.46, .51, .62), horyzont=(.70, .75, .84), tarcza=0, halo=0,
                     cirrus=0, poswiata=.5, winieta=.40, kreska=(.12, .14, .22)),
    # odcinek 4: pierwszy raz pełne słońce (poludnie), ciasna szatnia pod jedną lampą (szatnia), biały mecz przy reflektorach (sniezny), niskie słońce po meczu (po_meczu), noc w środku dnia (zacmienie; krążek na niebie stawia scena)
    poludnie=dict(slonce=(-24, 25), klucz=(1.10, 1.05, .95), prog=.06, cien1=(1.0, .96, 1.02), nasyc=1.12, od_dolu=(.72, .98, .74, .34), rim=(1, .98, .84), rim_px=12, rim_sila=1.0, rim_skad=(.8, .55),
                  tlo_klucz=(1.08, 1.05, .98), tlo_cien=(.70, .79, 1.0), zaspy=0, mgla=(.74, .88, 1), mgla_d=900, mgla_max=.45, mgla_h=90, mgla_niebo=.5, mgla_dol=.4, dal=(.62, .76, 1, .55),
                  zenit=(.03, .27, .80), srodek=(.14, .55, .98), horyzont=(.74, .93, 1), el_srodek=.30, el_zenit=.95, tarcza=.030, tarcza_b=(1, .98, .88), halo=.7,
                  chmury=1, chm_wys=.17, chm_skala=.62, chm_ziarno=.4, chm_jasne=(1, 1, 1), chm_cien=(.60, .74, 1), cirrus=.25, promienie=.25, poswiata=.55, winieta=.10),
    szatnia=dict(slonce=(-150, 55), klucz=(1.10, .98, .84), ton=(1.06, .98, .92, .10), prog=.12, cien1=(.78, .74, 1.0), od_dolu=(1, .74, .62, .30), rim=(1, .86, .58), rim_px=11, rim_sila=1.0, rim_skad=(.3, .9),
                 tlo_klucz=(1.04, .90, .82), tlo_cien=(.36, .34, .62), zaspy=0, mgla=(.20, .16, .40), mgla_d=130, mgla_max=.45, mgla_h=0, mgla_niebo=0, mgla_dol=0, dal=(1, 1, 1, 0), zenit=(.10, .08, .24), srodek=(.12, .10, .28), horyzont=(.16, .12, .32), tarcza=0, halo=0,
                 cirrus=0, snop=(.90, .95, 1), poswiata=.9, winieta=.22, kreska=(.09, .06, .20), dol=(.16, .06, .24, .12), gora=(.05, .04, .22, .22)),
    sniezny=dict(slonce=(-28, 31), klucz=(1.03, 1.03, 1.05), prog=.10, cien1=(.92, .92, 1.04), nasyc=1.08, od_dolu=(.80, .88, 1, .40), rim=(1, .97, .90), rim_px=12, rim_sila=.95, rim_skad=(.75, .6),
                 tlo_klucz=(.95, .97, 1.02), tlo_cien=(.66, .74, .98), zaspy=.35, mgla=(.84, .90, 1), mgla_d=190, mgla_max=.72, mgla_h=140, mgla_niebo=.75, mgla_dol=.5, dal=(.80, .86, 1, .5),
                 zenit=(.52, .64, .90), srodek=(.70, .80, .97), horyzont=(.92, .95, 1), el_srodek=.24, el_zenit=.8, tarcza=0, halo=.35,
                 chmury=1, chm_wys=.60, chm_skala=1.2, chm_ziarno=.4, chm_jasne=(.90, .94, 1), chm_cien=(.66, .74, .94), cirrus=0, reflektory=.55, refl_1=(1, .97, .86), refl_2=(.92, .96, 1), promienie=.15, poswiata=.75, winieta=.14),
    po_meczu=dict(slonce=(-35, 15), klucz=(1.11, .98, .86), prog=.05, cien1=(1.02, .90, 1.02), nasyc=1.08, od_dolu=(.84, .78, 1, .42), rim=(1, .84, .50), rim_px=15, rim_sila=1.0, rim_skad=(.85, .45),
                  tlo_klucz=(1.07, .93, .85), tlo_cien=(.60, .60, .98), zaspy=.6, dal=(.64, .62, 1, .6), mgla=(1, .78, .68), mgla_d=700, mgla_max=.46, mgla_h=80, mgla_niebo=.55, mgla_dol=.6,
                  zenit=(.20, .40, .86), srodek=(.88, .66, .82), horyzont=(1, .80, .60), el_srodek=.16, el_zenit=.62, tarcza=.034, tarcza_b=(1, .93, .76), halo=.7,
                  chmury=1, chm_wys=.24, chm_skala=.66, chm_ziarno=.4, chm_jasne=(1, .88, .74), chm_cien=(.66, .54, .84), cirrus=.6, promienie=.45, gora=(.10, .16, .60, .12), dol=(.44, .28, .70, .10), poswiata=.8, winieta=.16, kreska=(.11, .07, .24)),
    zacmienie=dict(slonce=(-6, 24), klucz=(.74, .68, 1.06), ton=(.86, .76, 1.18, .22), prog=.14, cien1=(.62, .54, .94), cien2=(.84, .78, .96), od_dolu=(.50, .34, .92, .28), rim=(1, .62, .30), rim_px=17, rim_sila=1.0, rim_skad=(.35, .9),
                   tlo_klucz=(.42, .36, .72), tlo_cien=(.20, .16, .46), zaspy=.4, dal=(.24, .18, .56, .6), mgla=(.26, .14, .48), mgla_d=300, mgla_max=.60, mgla_h=70, mgla_niebo=.4, mgla_dol=.6,
                   zenit=(.02, .02, .12), srodek=(.13, .06, .32), horyzont=(.62, .24, .52), el_srodek=.16, el_zenit=.60, tarcza=0, halo=.42, tarcza_b=(.64, .24, .66),
                   gwiazdy=1.0, chmury=1, chm_wys=.10, chm_skala=.72, chm_ziarno=.4, chm_jasne=(.66, .28, .50), chm_cien=(.12, .07, .28), cirrus=.2, gora=(.03, .02, .16, .16), dol=(.10, .04, .28, .16), poswiata=1.0, winieta=.30, kreska=(.05, .03, .16)),
    # ODCINEK 5: które światło w której scenie. Kręgi z dźwięku, gasnące lampy, mgła i gotowe kamery: nagłówek odc5/aktorzy_swiatlo5.luau.txt; jak to wygląda: robocze/film_anime5/swiatlo/plansza_swiatla.jpg
    #   ciemno, pojedynki  zacmienie (co do piksela takie jak na końcu odcinka 4); ujęcie, w którym zapalają się kontury kosmicznych: „zacmienie>noc5:0.80”
    #   zgaslo             zacmienie → noc5 → czern, razem z lampami (robi to A.lampy5)
    #   sonar, nogi        czern; ostatnie ujęcie nogi, już za kulisami: lampa
    #   lampa              lampa
    #   swiatlo            lampa, od SLONCE „lampa>biel5:x” w 4–5 klatek, następne ujęcie „biel5>swit5:x” w ok. 25 klatek
    #   final5             pierwsze ujęcie „swit5>dzien5:x”, dalej dzien5
    #   trzy               dzien5, pod koniec „dzien5>zmierzch5:x”
    #   cien5              zmierzch5 → noc5 → czern (A.lampy5), a po złotych oczach „czern>zacmienie:x”: ostatnia klatka to klatka 0 filmu
    # czern: widać tylko to, co świeci samo (oczy, cyfry tablicy, części „Dioda”, iskry), i kreskę z dźwięku. noc5: to samo miejsce prawie bez światła, ale lampy świecą. biel5: błysk na parę klatek.
    # Czerni nie mieszaj wprost z jasnym zestawem, bo w połowie drogi wychodzi szarość; do światła idzie się przez lampę i biel.
    czern=dict(slonce=(-6, 24), klucz=(0, 0, 0), ton=(0, 0, 0, 0), cien1=(0, 0, 0), cien2=(0, 0, 0), od_dolu=(0, 0, 0, 0), rim=(0, 0, 0), rim_sila=0, postac=(0, 0, 0), blask=0, kreska=(0, 0, 0),
               tlo_klucz=(0, 0, 0), tlo_cien=(0, 0, 0), tlo_mnoz=(0, 0, 0), zaspy=0, dal=(0, 0, 0, 0), mgla=(0, 0, 0), mgla_max=1, mgla_dol=0, zenit=(0, 0, 0), srodek=(0, 0, 0), horyzont=(0, 0, 0), tarcza=0, tarcza_b=(0, 0, 0), halo=0,
               cirrus=0, lampy_sila=0, gora=(0, 0, 0, 0), dol=(0, 0, 0, 0), poswiata=1.0, winieta=0),
    noc5=dict(slonce=(-6, 24), klucz=(.16, .15, .34), ton=(.80, .76, 1.24, .40), prog=.14, cien1=(.13, .12, .28), cien2=(.80, .78, .96), od_dolu=(.10, .08, .26, .20), rim=(.26, .26, .60), rim_px=12, rim_sila=.8, rim_skad=(.35, .9), kreska=(.02, .01, .06),
              tlo_klucz=(.09, .08, .20), tlo_cien=(.045, .04, .12), zaspy=.2, dal=(.10, .08, .24, .8), mgla=(.02, .015, .06), mgla_d=90, mgla_max=.80, mgla_h=0, mgla_niebo=0, mgla_dol=0, zenit=(.004, .004, .02), srodek=(.012, .010, .045), horyzont=(.03, .022, .085), el_srodek=.16, el_zenit=.6,
              tarcza=0, halo=0, cirrus=0, lampy_sila=1, gora=(.01, .01, .05, .12), dol=(.02, .01, .07, .12), poswiata=1.0, winieta=.30),
    lampa=dict(slonce=(-60, 28), klucz=(1.12, .95, .72), ton=(1.06, .92, .80, .10), prog=.0, cien1=(.82, .58, .72), cien2=(.86, .80, .94), nasyc=1.04, od_dolu=(1, .62, .30, .55), rim=(1, .80, .42), rim_px=13, rim_sila=1.0, rim_skad=(.6, .6),
               tlo_klucz=(.34, .22, .34), tlo_cien=(.17, .12, .28), zaspy=.2, dal=(.4, .3, .6, .5), mgla=(.10, .05, .16), mgla_d=60, mgla_max=.90, mgla_h=0, mgla_niebo=0, mgla_dol=0, zenit=(.03, .02, .08), srodek=(.06, .03, .12), horyzont=(.12, .06, .18), tarcza=0, halo=0,
               cirrus=0, poswiata=1.15, winieta=.50, kreska=(.12, .05, .10), gora=(.03, .01, .08, .35), dol=(.10, .03, .08, .18)),
    biel5=dict(slonce=(-24, 25), klucz=(1.12, 1.10, 1.04), cien1=(1.30, 1.26, 1.22), cien2=(1, .98, .98), nasyc=.55, od_dolu=(1, 1, 1, .3), rim=(1, 1, 1), rim_px=20, rim_sila=1.0, rim_skad=(.5, .8), postac=(1.35, 1.32, 1.26), kreska=(.62, .46, .40), kreska_px=4.5, kreska_w=1.4,
               tlo_klucz=(1.6, 1.58, 1.5), tlo_cien=(1.5, 1.48, 1.42), tlo_mnoz=(1.5, 1.5, 1.5), zaspy=0, mgla=(1, 1, .98), mgla_d=20, mgla_max=1, mgla_dol=.9, zenit=(1, 1, .98), srodek=(1, 1, .98), horyzont=(1, 1, 1), tarcza=0, tarcza_b=(1, 1, .96), halo=1, cirrus=0, poswiata=1.2, winieta=0),
    swit5=dict(slonce=(-28, 20), klucz=(1.14, 1.05, .93), prog=.04, cien1=(1.10, .97, 1.04), nasyc=1.08, od_dolu=(1, .86, .80, .44), rim=(1, .94, .72), rim_px=17, rim_sila=1.0, rim_skad=(.8, .55),
               tlo_klucz=(1.06, .985, .93), tlo_cien=(.72, .75, 1.0), zaspy=.6, dal=(.78, .74, 1, .5), mgla=(1, .90, .84), mgla_d=95, mgla_max=.80, mgla_h=70, mgla_niebo=.35, mgla_dol=.9,
               zenit=(.34, .64, 1), srodek=(.78, .86, 1), horyzont=(1, .84, .76), el_srodek=.24, el_zenit=.78, tarcza=.036, tarcza_b=(1, .96, .84), halo=1.0,
               chmury=1, chm_wys=.24, chm_skala=.66, chm_ziarno=.4, chm_jasne=(1, .95, .90), chm_cien=(.88, .74, .92), cirrus=.6, promienie=.9, poswiata=1.0, winieta=.05, kreska=(.14, .09, .24)),
    dzien5=dict(slonce=(-30, 24), klucz=(1.17, 1.01, .79), prog=.05, cien1=(1.06, .87, .95), nasyc=1.26, od_dolu=(1, .76, .50, .44), rim=(1, .86, .40), rim_px=17, rim_sila=1.0, rim_skad=(.85, .5),
                tlo_klucz=(1.13, 1.0, .85), tlo_cien=(.58, .60, 1.0), zaspy=.7, dal=(.58, .60, 1, .5), mgla=(1, .82, .54), mgla_d=500, mgla_max=.46, mgla_h=80, mgla_niebo=.5, mgla_dol=.5,
                zenit=(.02, .26, .82), srodek=(.30, .64, .96), horyzont=(1, .80, .42), el_srodek=.24, el_zenit=.80, tarcza=.034, tarcza_b=(1, .92, .64), halo=.9,
                chmury=1, chm_wys=.24, chm_skala=.66, chm_ziarno=.4, chm_jasne=(1, .92, .70), chm_cien=(.84, .64, .84), cirrus=.4, promienie=.6, poswiata=.85, winieta=.12, kreska=(.13, .05, .20)),
    zmierzch5=dict(slonce=(-30, 14), klucz=(.94, .80, 1.00), ton=(1.0, .86, 1.10, .08), prog=.12, cien1=(.82, .68, .98), nasyc=1.10, od_dolu=(.62, .42, .90, .32), rim=(1, .64, .34), rim_px=15, rim_sila=1.0, rim_skad=(.8, .5),
                   tlo_klucz=(.78, .60, .88), tlo_cien=(.36, .32, .72), zaspy=.7, dal=(.36, .30, .74, .6), mgla=(.62, .34, .60), mgla_d=420, mgla_max=.58, mgla_h=90, mgla_niebo=.55, mgla_dol=.6,
                   zenit=(.08, .07, .36), srodek=(.62, .27, .56), horyzont=(1, .55, .33), el_srodek=.33, el_zenit=.86, tarcza=0, halo=.7, tarcza_b=(1, .60, .36),
                   gwiazdy=.6, chmury=1, chm_wys=.22, chm_skala=.66, chm_ziarno=.4, chm_jasne=(1, .58, .44), chm_cien=(.40, .20, .50), cirrus=.6, gora=(.04, .03, .20, .10), dol=(.10, .05, .28, .12), poswiata=1.0, winieta=.22, kreska=(.07, .04, .18)),
    # ODCINEK 6. Teraz: lampa6 (pod słowem „zestaw” niżej), dach6, szatnia6, tunel6, szary6. Przeszłość, czyli błotniste boisko: lato6, deszcz6, polnoc6, burza6, rano6 i karton6. Opis: nagłówek odc6/aktorzy_miejsca6.luau.txt, wygląd: robocze/film_anime6/miejsca/
    # Przeszłość jest ciepła i nic oprócz szalika nie jest w niej czerwone; teraźniejszość jest chłodna. woda: barwa wody w głębi i siła odbicia (obraz_pogoda.py)
    lato6=dict(slonce=(-32, 24), klucz=(1.15, 1.03, .82), prog=.05, cien1=(1.05, .92, .92), nasyc=1.16, od_dolu=(1, .78, .44, .42), rim=(1, .92, .58), rim_px=15, rim_sila=1.0, rim_skad=(.85, .5),
               tlo_klucz=(1.12, 1.03, .80), tlo_cien=(.60, .66, .78), zaspy=0, dal=(.66, .80, .92, .45), mgla=(1, .90, .64), mgla_d=360, mgla_max=.55, mgla_h=60, mgla_niebo=.45, mgla_dol=.45,
               zenit=(.10, .44, .86), srodek=(.44, .76, .94), horyzont=(1, .90, .62), el_srodek=.24, el_zenit=.82, tarcza=.032, tarcza_b=(1, .94, .68), halo=.75,
               chmury=1, chm_wys=.20, chm_skala=.70, chm_ziarno=.4, chm_jasne=(1, .97, .84), chm_cien=(.86, .74, .80), cirrus=.4, promienie=.45, poswiata=.8, winieta=.12, kreska=(.16, .08, .13), woda=(.44, .24, .10, .60), lustro=(1.06, .88, .66), fala=.30, blyszczy=.8),
    polnoc6=dict(slonce=(-128, 42), klucz=(.80, .88, 1.10), ton=(.80, .90, 1.20, .16), prog=.12, cien1=(.52, .58, .92), od_dolu=(.30, .44, .92, .30), rim=(.74, .90, 1), rim_px=12, rim_sila=1.0, rim_skad=(-.7, .7),
                 tlo_klucz=(.44, .60, .92), tlo_cien=(.19, .26, .56), zaspy=0, mgla=(.13, .22, .50), mgla_d=240, mgla_max=.72, zenit=(.015, .03, .16), srodek=(.05, .11, .36), horyzont=(.18, .34, .66), tarcza=0, halo=0,
                 gwiazdy=1.4, ksiezyc=.046, ksiezyc_k=(-24, 27), chmury=.5, chm_wys=.09, chm_jasne=(.32, .44, .78), chm_cien=(.10, .15, .38), gora=(.02, .03, .16, .14), dol=(.05, .05, .24, .12), poswiata=.9, winieta=.26, kreska=(.04, .04, .16), cirrus=0, lampy_sila=1, woda=(.03, .06, .18, .92), fala=.12, blyszczy=.45),
    burza6=dict(slonce=(-112, 40), klucz=(.80, .95, .98), ton=(.80, 1.0, 1.04, .20), prog=.16, cien1=(.50, .62, .78), cien2=(.84, .84, .94), od_dolu=(.36, .62, .74, .26), rim=(.80, 1, .98), rim_px=12, rim_sila=1.0, rim_skad=(-.7, .7),
                tlo_klucz=(.52, .70, .72), tlo_cien=(.23, .34, .46), zaspy=0, dal=(.50, .70, .80, .4), mgla=(.34, .52, .56), mgla_d=62, mgla_max=.88, mgla_h=0, mgla_niebo=.35, mgla_dol=.5, zenit=(.05, .12, .18), srodek=(.13, .26, .32), horyzont=(.42, .60, .62), el_srodek=.22, el_zenit=.7, tarcza=0, halo=0,
                chmury=1, chm_wys=.60, chm_skala=1.1, chm_jasne=(.36, .52, .56), chm_cien=(.09, .18, .25), cirrus=.2, poswiata=.7, winieta=.30, kreska=(.04, .08, .13), gora=(.02, .07, .11, .20), dol=(.02, .06, .10, .16), woda=(.10, .15, .16, .60), fala=.9, blyszczy=.55, deszcz=(.78, .93, .95)),
    deszcz6=dict(slonce=(-60, 26), klucz=(.90, .84, .98), ton=(.94, .90, 1.10, .14), prog=.12, cien1=(.68, .62, .90), cien2=(.88, .84, .95), od_dolu=(.62, .50, .80, .30), rim=(1, .80, .58), rim_px=13, rim_sila=.95, rim_skad=(.7, .6),
                 tlo_klucz=(.60, .60, .74), tlo_cien=(.31, .31, .52), zaspy=0, dal=(.60, .60, .86, .5), mgla=(.44, .42, .62), mgla_d=130, mgla_max=.80, mgla_h=0, mgla_niebo=.5, mgla_dol=.5, zenit=(.12, .14, .32), srodek=(.32, .30, .50), horyzont=(.88, .60, .54), el_srodek=.17, el_zenit=.6, tarcza=0, halo=.25, tarcza_b=(1, .70, .50),
                 chmury=1, chm_wys=.42, chm_skala=.9, chm_ziarno=.4, chm_jasne=(.80, .58, .62), chm_cien=(.27, .24, .42), cirrus=.4, poswiata=1.0, winieta=.24, kreska=(.09, .06, .16), gora=(.05, .05, .18, .14), dol=(.08, .05, .16, .12), woda=(.16, .12, .18, .85), fala=.45, blyszczy=.7, deszcz=(.86, .86, 1)),
    rano6=dict(slonce=(-30, 15), klucz=(1.10, .97, .92), prog=.05, cien1=(1.02, .90, 1.02), nasyc=1.08, od_dolu=(1, .78, .84, .42), rim=(1, .86, .74), rim_px=15, rim_sila=1.0, rim_skad=(.8, .55),
               tlo_klucz=(1.06, .97, .92), tlo_cien=(.74, .70, .86), zaspy=0, dal=(.86, .78, 1, .4), mgla=(1, .82, .84), mgla_d=95, mgla_max=.72, mgla_h=26, mgla_niebo=.35, mgla_dol=.75,
               zenit=(.42, .58, .94), srodek=(.92, .74, .90), horyzont=(1, .80, .74), el_srodek=.24, el_zenit=.82, tarcza=.034, tarcza_b=(1, .92, .80), halo=.8,
               chmury=1, chm_wys=.20, chm_skala=.66, chm_ziarno=.4, chm_jasne=(1, .92, .90), chm_cien=(.86, .66, .82), cirrus=.7, promienie=.5, poswiata=.95, winieta=.10, kreska=(.16, .09, .20), woda=(.44, .33, .42, 1.05), fala=.06, blyszczy=.55),
    karton6=dict(slonce=(-60, 30), klucz=(1.12, .93, .70), ton=(1.06, .92, .80, .10), prog=.02, cien1=(.84, .62, .68), cien2=(.86, .80, .92), nasyc=1.05, od_dolu=(1, .66, .34, .50), rim=(1, .82, .46), rim_px=13, rim_sila=1.0, rim_skad=(.6, .6),
                 tlo_klucz=(.62, .44, .40), tlo_cien=(.36, .25, .32), zaspy=0, dal=(1, 1, 1, 0), mgla=(.10, .05, .12), mgla_d=60, mgla_max=.6, mgla_h=0, mgla_niebo=0, mgla_dol=0, zenit=(.015, .03, .16), srodek=(.05, .11, .36), horyzont=(.18, .34, .66), tarcza=0, halo=0,
                 gwiazdy=1.4, cirrus=0, poswiata=1.05, winieta=.42, kreska=(.13, .06, .09), gora=(.05, .02, .08, .22), dol=(.10, .04, .06, .14), woda=(.10, .06, .06, .3), blyszczy=.3),
    dach6=dict(slonce=(-118, 40), klucz=(.84, .90, 1.10), ton=(.82, .90, 1.18, .14), prog=.14, cien1=(.56, .62, .94), od_dolu=(.36, .48, .96, .30), rim=(.80, .92, 1), rim_px=12, rim_sila=1.0, rim_skad=(-.7, .7),
               tlo_klucz=(.70, .80, 1.04), tlo_cien=(.25, .32, .66), zaspy=.25, mgla=(.16, .24, .54), mgla_d=420, mgla_max=.75, mgla_h=0, mgla_dol=.6, zenit=(.015, .025, .15), srodek=(.06, .11, .34), horyzont=(.22, .34, .64), el_srodek=.22, el_zenit=.75, tarcza=0, halo=0,
               gwiazdy=1.1, ksiezyc=.050, ksiezyc_k=(-5, 13), chmury=.7, chm_wys=.12, chm_jasne=(.38, .48, .80), chm_cien=(.12, .16, .40), gora=(.02, .03, .16, .14), dol=(.06, .06, .26, .14), poswiata=.85, winieta=.26, kreska=(.05, .05, .18), cirrus=0),
    tunel6=dict(ton=(.98, 1.0, 1.06, .26), slonce=(178, 14), klucz=(1.02, 1.03, 1.08), prog=.38, cien1=(.62, .62, .86), cien2=(.76, .74, .90), od_dolu=(.90, .94, 1, .42), rim=(1, 1, 1), rim_px=17, rim_sila=1.0, rim_skad=(.75, .5),
                tlo_klucz=(.66, .71, .94), tlo_cien=(.17, .18, .38), zaspy=0, snop=(.94, .97, 1), mgla=(1, 1, 1), mgla_d=110, mgla_max=.70, mgla_h=0, mgla_niebo=0, zenit=(1, 1, 1), srodek=(1, 1, 1), horyzont=(1, 1, 1), tarcza=0, tarcza_b=(1, 1, 1), halo=0, cirrus=0,
                promienie=.9, poswiata=1.05, winieta=.36, kreska=(.06, .06, .15)),
)


if os.environ.get("ODC") in ("3", "4", "5", "6"):  # odcinki 3–6: miejsca mają środek w (0, 0, 0), a kamery patrzą we wszystkie strony
    DOM.update(szew=-1.4, gladko=40, cien2=(.93, .89, .97))  # cien2: twarze pod słońce mają być czytelne

# poprawki pojedynczych ujęć: (scena, pierwsza klatka ujęcia) → zmiany w zestawie
POPRAWKI = {
    ("technika", 0): dict(klucz=(.58, .55, .92), cien1=(.46, .46, .76), od_dolu=(.40, .36, .80, .30), rim_sila=.9, tlo_klucz=(.26, .25, .50)),
    ("trening", 72): dict(lampy_sila=.55),
    ("runda2g", 0): dict(oczy_zas=.34, oczy_dol=3.2, klucz=(.84, .90, 1.10), ton=(.82, .80, 1.22, .40), cien1=(.54, .54, .88), rim=(.72, .94, 1), rim_px=15),
    ("technika", 30): dict(klucz=(.50, .48, .86), cien1=(.38, .39, .68)),
    ("sam", 0): dict(tlo_klucz=(.54, .68, 1.0), tlo_cien=(.11, .14, .36), pedzel=.35), # odc. 2: cień pajęczycy na lodzie ma być wyraźny
}
for _u in (0, 24, 36, 60):  # odc. 2: powrót taty i kawaii to najjaśniejsze miejsca filmu
    POPRAWKI["tata2", _u] = dict(zenit=(.50, .66, 1.0), srodek=(1, .82, .92), horyzont=(1, .92, .80), tlo_klucz=(1.08, 1.015, 1.01), tlo_cien=(.73, .72, 1.0), winieta=.03)
for _u in (0, 24):
    POPRAWKI["kawaii2", _u] = dict(zenit=(.30, .60, .98), srodek=(.54, .81, 1.0), horyzont=(.88, .97, 1))


def zestaw(n):
    if ">" in n:
        a, b = n.split(">"); b, x = b.split(":"); a, b, x = zestaw(a), zestaw(b), min(1., max(0., float(x))); w = {}
        for k, v in a.items():
            q = b[k]
            if k in ("chm_wys", "chm_skala", "chm_ziarno"):  # kształt chmur się nie zmienia, tylko ich krycie
                w[k] = q if b["chmury"] else v
            elif isinstance(v, tuple):
                w[k] = tuple(p + (r - p) * x for p, r in zip(v, q))
            else:
                w[k] = v + (q - v) * x
        return w
    if n not in ZESTAWY and n + "_laka" in ZESTAWY:
        n += "_laka"
    return {**DOM, **ZESTAWY.get(n, ZESTAWY["noc"])}


if os.environ.get("ODC") == "6":
    ZESTAWY["lampa6"] = zestaw("zmierzch5>noc5:0.88")  # dokładnie tak kończy się odcinek 5 (cien5: sześć z siedmiu lamp zgasło)
    ZESTAWY["szary6"] = dict(ZESTAWY["wspomnienie"], szarosc=0)  # szary stadion z odcinka 3; szarość daje scena przez A.szarosc6(1), dzięki temu szalik i nitka zostają czerwone
    ZESTAWY["szatnia6"] = {**ZESTAWY["szatnia"], "klucz": (1.08, 1.0, .90), "tlo_klucz": (1.02, .93, .88), "tlo_cien": (.38, .38, .66)}  # ta sama szatnia, rano


# ------------------------------------------------------------------ program karty: część wspólna
NAZWY = """
#define VP mat4(u.p[0], u.p[1], u.p[2], u.p[3])
#define KAM u.p[12].xyz
#define TANF u.p[12].w
#define KPR u.p[13].xyz
#define ASP u.p[13].w
#define KGO u.p[14].xyz
#define CZAS u.p[14].w
#define KTY u.p[15].xyz
#define PXS u.p[15].w
#define RSS u.p[16].xy
#define ROUT u.p[16].zw
#define SLO u.p[17].xyz
#define PROG u.p[17].w
#define KLUCZ u.p[18].xyz
#define NASYC u.p[18].w
#define CIEN1 u.p[19].xyz
#define CIEN2 u.p[20].xyz
#define RIM u.p[21].xyz
#define RIMPX u.p[21].w
#define RIMXY u.p[22].xy
#define RIMSILA u.p[22].z
#define BLASK u.p[22].w
#define KRESKA u.p[23].xyz
#define KRPX u.p[23].w
#define MGLA u.p[24].xyz
#define MGLAD u.p[24].w
#define MGLAMAX u.p[25].x
#define MGLAH u.p[25].y
#define MGLANIE u.p[25].z
#define KRPXW u.p[25].w
#define ZENIT u.p[26].xyz
#define ELS u.p[26].w
#define SRODEK u.p[27].xyz
#define ELZ u.p[27].w
#define HORYZ u.p[28].xyz
#define ZASPY u.p[28].w
#define TARCZA u.p[29].w
#define SLONIE u.p[29].xyz
#define TARCZAB u.p[30].xyz
#define HALO u.p[30].w
#define CHM u.p[31]
#define CHMJ u.p[32].xyz
#define CIRRUS u.p[32].w
#define CHMC u.p[33].xyz
#define GWI u.p[34].x
#define KSIEZYC u.p[34].y
#define KSIE u.p[35].xyz
#define ZORZA u.p[36]
#define ZOR1 u.p[37].xyz
#define ZOR2 u.p[38].xyz
#define TKLUCZ u.p[39].xyz
#define PEDZEL u.p[39].w
#define TCIEN u.p[40].xyz
#define TMNOZ u.p[41].xyz
#define ILELAMP int(u.p[41].w + .5)
#define GORA u.p[58]
#define DOL u.p[59]
#define POSW u.p[60].x
#define PROGP u.p[60].y
#define WINIETA u.p[60].z
#define PROMIENIE u.p[60].w
#define SEKR u.p[61].xy
#define SEKRW u.p[61].z
#define POSTAC u.p[62].xyz
#define PRZEZR u.p[62].w
#define ZIARNO u.p[63].x
#define ODDOLU u.p[74]
#define TON u.p[75]
#define MGLADOL u.p[76].x
#define OCZYDOL u.p[76].y
#define DAL u.p[77]
#define SNOP u.p[33].w, u.p[76].zw
#define REFLS u.p[4].x
#define ISKRY u.p[4].y
#define SZEW u.p[4].z
#define SZAROSC u.p[4].w
#define REFL1 u.p[5].xyz
#define GLADKO u.p[5].w
#define REFL2 u.p[6].xyz
#define ISK1 u.p[7].xyz
#define ISK2 u.p[8].xyz
#define SNOPEK u.p[9]
#define SNOPEKW u.p[10]
#define SNOPEKB u.p[11].xyz
#define SKA (u.p[16].x / 1080.)
"""

WSPOLNE = """
uint hu(uvec3 v) { v = v * 1664525u + 1013904223u; v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y; v ^= v >> 16u; v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y; return v.x ^ v.z; }
float h3(ivec3 p) { return float(hu(uvec3(p + 65536)) >> 8u) * (1. / 16777216.); }
float h2(ivec2 p) { return h3(ivec3(p, 7)); }
float szum2(vec2 p) { ivec2 i = ivec2(floor(p)); vec2 f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(h2(i), h2(i + ivec2(1, 0)), f.x), mix(h2(i + ivec2(0, 1)), h2(i + ivec2(1, 1)), f.x), f.y); }
float szum3(vec3 p) {
  ivec3 i = ivec3(floor(p)); vec3 f = fract(p); f = f * f * (3. - 2. * f);
  float a = mix(mix(h3(i), h3(i + ivec3(1, 0, 0)), f.x), mix(h3(i + ivec3(0, 1, 0)), h3(i + ivec3(1, 1, 0)), f.x), f.y);
  float b = mix(mix(h3(i + ivec3(0, 0, 1)), h3(i + ivec3(1, 0, 1)), f.x), mix(h3(i + ivec3(0, 1, 1)), h3(i + ivec3(1, 1, 1)), f.x), f.y);
  return mix(a, b, f.z);
}
float fbm2(vec2 p) { float s = 0., a = .5; for (int i = 0; i < 5; i++) { s += a * szum2(p); p = p * 2.03 + vec2(17.3, 9.1); a *= .5; } return s / .96875; }
vec4 kulki(vec2 p) { // suma kulek różnej wielkości: xy = normalna najwyższej kulki, z = jej wysokość w tym miejscu
  ivec2 i = ivec2(floor(p)); vec2 f = fract(p); vec4 w = vec4(0.); float m = 0.;
  for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
    ivec2 g = ivec2(x, y); vec2 d = f - vec2(g) - .15 - .7 * vec2(h3(ivec3(i + g, 3)), h3(ivec3(i + g, 5))); float R = .52 + .40 * h3(ivec3(i + g, 9)), q = R * R - dot(d, d);
    if (q > 0.) { float z = sqrt(q); if (z > m) { m = z; w = vec4(d / R, z, R); } }
  }
  return w;
}
float jasn(vec3 c) { return dot(c, vec3(.30, .59, .11)); }
float nas(vec3 c) { float a = max(c.r, max(c.g, c.b)), b = min(c.r, min(c.g, c.b)); return (a - b) / max(a, .02); }
vec3 nasyc(vec3 c, float k) { float j = jasn(c); return max(vec3(0.), mix(vec3(j), c, k)); }
float cieple(vec3 a) { return smoothstep(.15, .45, a.r - a.b) * smoothstep(-.06, .04, a.r - a.g); } // rudy, żółty, czerwony, brąz
vec3 cien_barwa(vec3 a) { // cień zmienia odcień, nie tylko ciemnieje: biel → jasny fiolet, granat → ciemny fiolet, rudy → ciepły koral (najwyżej o 12°), żółty → pomarańczowy, czerwony → malinowy
  vec3 z = a * vec3(.87, .84, 1.) + vec3(0., 0., .015); float zi = smoothstep(.02, .22, a.g - a.r), gr = a.g / max(a.r, .01);
  vec3 n = mix(a * vec3(.88, .52, .92) + vec3(0., 0., .05), a * vec3(.92, .79, .95) + vec3(0., 0., .07), smoothstep(.25, .50, gr)); n = mix(n, a * vec3(.95, .69, .62) + vec3(0., 0., .03), smoothstep(.62, .82, gr)); // czerwony, rudy, żółty
  n = mix(n, a * vec3(.60, .70, .98) + vec3(.02, 0., .06), zi); // zieleń i błękit → morski granat
  float fi = smoothstep(.02, .15, a.b - a.r) * (1. - zi); n = mix(n, a * vec3(.92, .62, .84) + vec3(.012, 0., .04), fi); // granat i fiolet
  return mix(z, n, smoothstep(.10, .50, nas(a)));
}
vec3 czyste(vec3 c) { // na postaciach nigdy khaki ani oliwki: przygaszony żółty rozjaśnia się w bursztyn, bardzo ciemny ucieka w wino
  float mx = max(c.r, max(c.g, c.b)), q = c.g / max(c.r, .01), w = smoothstep(.72, .84, q) * smoothstep(1.24, 1.08, q) * smoothstep(.88, .70, mx) * smoothstep(.12, .26, nas(c)) * smoothstep(-.01, .04, min(c.r, c.g) - c.b);
  float j = smoothstep(.32, .52, mx), v = mix(mx, .90, .55 * j); return mix(c, vec3(v * 1.04, v * mix(.50, .72, j), v * .26 + c.b * .16), w);
}
vec3 swiatlo(vec3 k, vec3 a, float r) { return mix(k, jasn(k) * vec3(1. + r, 1. - .3 * r, 1. - .3 * r), .75 * cieple(a)); } // zimne światło nie robi z żółtego oliwki, a z rudego brązu
float lampa(vec4 P, vec4 K, vec3 w) { // ile światła lampy dochodzi w to miejsce; zasięg ujemny: twardo ucięta plama (oczy goryla)
  vec3 q = P.xyz - w; if (P.w < 0.) { float dy = dot(q, KGO); q += KGO * dy * (dy > 0. ? OCZYDOL : .9); } float x = clamp(1. - length(q) / abs(P.w), 0., 1.); return P.w < 0. ? min(K.w, 1.2) * (.62 * smoothstep(.0, .035, x) + .38 * smoothstep(.36, .395, x)) : min(K.w, 1.5) * smoothstep(0., .75, x);
}
"""

SWIAT = """
vec3 promien(vec2 px, vec2 roz) { vec2 q = px / roz * 2. - 1.; return KPR * (q.x * TANF * ASP) + KGO * (q.y * TANF) - KTY; } // × głębokość = punkt względem kamery
"""

NIEBO = """
float chm_obrys(float x, float zi) { return smoothstep(.40, .78, fbm2(vec2(x + zi, zi * 1.7))); } // 0–1: jak wysoko sięga chmura w tym miejscu
// ławica chmur z wielu okrągłych kłębów: rzędy od najbliższego (na dole) do najdalszego (na górze), pierwszy trafiony kłąb wygrywa
vec4 chm_warstwa(vec2 q, float baza, float wys, float dx, float zi, vec2 sw, float mgla) {
  if (q.y < baza - dx * .4 || q.y > baza + wys * 1.35) return vec4(0.);
  vec3 kier = normalize(vec3(sw, .30)); float miekki = smoothstep(-dx * .30, dx * .25, q.y - baza);
  for (int j = 11; j >= 0; j--) {
    float t = (float(j) + .5) / 12., sk = mix(.62, 1.15, t), d = dx * sk; float i0 = floor(q.x / d);
    float naj = 9.; vec2 nc = vec2(0.); float nr = 1.;
    for (int i = -1; i <= 1; i++) {
      ivec3 k = ivec3(int(i0) + i, j, int(zi * 13.)); float cx = (float(int(i0) + i) + .2 + .6 * h3(k)) * d;
      float H = chm_obrys(cx / wys * .55, zi) * wys; if (H < wys * .05) continue;
      float cy = baza + H * (1. - t) + (h3(k + ivec3(0, 0, 91)) - .5) * d * .7; float r = d * (.62 + .42 * h3(k + ivec3(0, 0, 47))) * mix(.55, 1., smoothstep(0., .5, H / wys));
      float e = length((q - vec2(cx, cy)) / vec2(1.08, 1.)) / r; if (e < naj) { naj = e; nc = vec2(cx, cy); nr = r; }
    }
    if (naj > 1.22) continue;
    vec2 p = (q - nc) / nr, fa = p + .16 * vec2(szum2(p * 2.1 + float(j) * 5.3), szum2(p * 2.1 + 41. + float(j) * 5.3)); vec4 k1 = kulki(fa * 1.9 + zi + float(j) * 3.1), k2 = kulki(fa * 4.6 + zi * 2. + float(j) * 1.7); naj += (.62 - k1.z) * .30 + (.58 - k2.z) * .15;
    if (naj > 1.) continue;
    float l = dot(normalize(vec3(p * 1.05, .50)), kier) * .74 + dot(normalize(vec3(k1.xy, .8)), kier) * .30 + dot(normalize(vec3(k2.xy, .9)), kier) * .17 + .20 * (1. - t) - .50 + .22 * smoothstep(baza, baza + wys, q.y);
    vec3 c = mix(CHMC * .93, CHMC, smoothstep(-.40, -.20, l)); c = mix(c, mix(CHMC, CHMJ, .55), .62 * smoothstep(-.03, .02, l) + .38 * smoothstep(-.12, .24, l)); c = mix(c, CHMJ, .68 * smoothstep(.24, .29, l) + .32 * smoothstep(.16, .52, l));
    float br = smoothstep(.80, .93, naj) * smoothstep(-.1, .4, dot(normalize(p + 1e-4), sw)); c = mix(c, min(CHMJ * 1.08, vec3(1.)), br * .85); // twardy jasny brzeg od słońca
    c = mix(c, HORYZ, mgla * mix(1., .35, smoothstep(0., wys * .7, q.y - baza)));
    return vec4(c, smoothstep(1., .975, naj) * miekki);
  }
  return vec4(0.);
}
vec3 gwiazdy(vec3 d, float el, float az, out float sw) {
  vec3 w = vec3(0.); sw = 0.;
  for (int k = 0; k < 2; k++) {
    float gest = k == 0 ? 34. : 13.;
    float ry = floor(el * gest), n = max(4., floor(6.2832 * cos((ry + .5) / gest) * gest)); // rzędy: komórki równej wielkości
    float kx = az / 6.2832 * n; ivec2 i = ivec2(int(floor(kx)), int(ry) + 200 * k);
    float r = h3(ivec3(i, 11)); if (r > (k == 0 ? .55 : .34)) continue;
    vec2 m = vec2(fract(kx), fract(el * gest)) - .2 - .6 * vec2(h3(ivec3(i, 12)), h3(ivec3(i, 13)));
    vec2 p = m / gest / PXS * (1080. / RSS.x); // piksele przy 1080
    float roz = k == 0 ? .9 + 1.1 * h3(ivec3(i, 14)) : 1.8 + 1.8 * h3(ivec3(i, 14));
    float s = smoothstep(roz + .9, roz - .6, length(p));
    if (k == 1) { vec2 a = abs(p); s += .75 * exp(-a.x * .22) * smoothstep(1.3, .1, a.y) + .75 * exp(-a.y * .22) * smoothstep(1.3, .1, a.x); }
    vec3 b = mix(vec3(.72, .84, 1.), vec3(1., .93, .80), h3(ivec3(i, 15)));
    w += b * s * (k == 0 ? .75 : 1.); sw += s * (k == 0 ? .25 : .7);
  }
  return w;
}
vec3 zorza(vec3 d, float el, float az, out float sw) {
  vec3 w = vec3(0.); sw = 0.;
  for (int k = 0; k < 4; k++) {
    float fk = float(k), z = ZIARNO + fk * 7.7;
    float x = az * (1.1 + .25 * fk) + fk * 1.9;
    float y = ZORZA.y + .10 * fk + (.13 + .02 * fk) * sin(x * 1.7 + z + .10 * CZAS) + .07 * sin(x * 4.1 + z * 2. - .16 * CZAS) + .035 * (szum2(vec2(x * 7., z)) - .5); // dolny brzeg zasłony
    float h = (el - y) / (.34 + .10 * fk);
    float smugi = .45 + .55 * szum2(vec2(x * 46. + 2.2 * sin(x * 9.), z + CZAS * .10)) ; smugi *= .55 + .75 * szum2(vec2(x * 9.5 + z, CZAS * .13));
    float j = smoothstep(-.018, .035, h) * exp(-max(h, 0.) * (2.7 + 2.2 * (1. - smugi))) * smugi * (1. - .17 * fk);
    j *= smoothstep(.0, .35, szum2(vec2(x * .9 + z, 3.)) + .18);
    vec3 b = mix(ZOR1, ZOR2, smoothstep(.10, .85, h));
    b = mix(b, mix(ZOR1, vec3(1.), .55), smoothstep(.12, .0, abs(h - .02)) * .55); // jasny rąbek na dole
    w = 1. - (1. - w) * (1. - clamp(b * j * 1.25, 0., 1.)); sw += j;
  }
  return w;
}
vec3 reflektory(vec3 c, float el, float az, inout float sw) { // snopy zza trybun: wolno się kołyszą, przy ziemi najjaśniejsze, środek snopa jaśniejszy
  float y = el * 1.5708 + .05, k0 = floor(az / .418879 + .5);
  for (int i = -3; i <= 3; i++) {
    float n = k0 + float(i), m = mod(n + 30., 15.), h = h3(ivec3(int(m + .5), 5, 77)), x0 = (n + .5 * (h - .5)) * .418879, kt = (h - .5) * .8 + .32 * sin(CZAS * (.8 + .6 * h) + m * 2.4);
    vec2 p = vec2(az - x0, y), r = vec2(sin(kt), cos(kt)); float l = dot(p, r), b = abs(dot(p, vec2(r.y, -r.x))), w = .012 + .075 * max(l, 0.), e = PXS;
    float j = step(0., l) * smoothstep(w + e, w - e, b) * (.58 + .42 * smoothstep(w * .46 + e, w * .46 - e, b)) * exp(-l * 2.0);
    c = 1. - (1. - min(c, 1.)) * (1. - clamp((mod(m, 3.) < 1.5 ? REFL1 : REFL2) * j * .85 * REFLS, 0., .92)); sw += j * REFLS * .30;
  }
  return c;
}
vec3 iskry(vec3 c, float el, float az, inout float sw) { // kostki i kreski światła lecące z wiatrem
  for (int k = 0; k < 3; k++) {
    float n = k == 0 ? 40. : k == 1 ? 66. : 104., v = k == 0 ? .20 : k == 1 ? .14 : .09, g = n / 6.283185; vec2 q = vec2((az + CZAS * v) * g, (el * 1.5708 - CZAS * v * .20 + .04 * sin(az * 3. + CZAS * .9)) * g);
    ivec2 i = ivec2(floor(q)); i.x = int(mod(float(i.x) + 10. * n, n)); float r = h3(ivec3(i, 41 + k)); if (r > .42) continue;
    vec2 m = fract(q) - .25 - .5 * vec2(h3(ivec3(i, 44 + k)), h3(ivec3(i, 47 + k))), p = m / g / PXS * (1080. / RSS.x); float a = r * 9. + CZAS * (1. + 3. * r), ro = (k == 0 ? 8.5 : k == 1 ? 6.0 : 4.0) * (.7 + .8 * h3(ivec3(i, 50 + k)));
    p = r < .14 ? vec2(p.x * .28, p.y * 1.7) : mat2(cos(a), -sin(a), sin(a), cos(a)) * p; float s = smoothstep(ro + .8, ro - .8, max(abs(p.x), abs(p.y))) * (.80 + .20 * sin(CZAS * 5. + r * 60.));
    vec3 b = h3(ivec3(i, 53 + k)) < .55 ? ISK1 : ISK2; c = mix(c, mix(b, vec3(1.), .10), s * min(ISKRY, 1.)); sw += s * ISKRY * 1.1;
  }
  return c;
}
vec3 niebo_gradient(float el) {
  float t = max(el, 0.);
  vec3 c = mix(HORYZ, SRODEK, smoothstep(0., ELS, t)); c = mix(c, ZENIT, smoothstep(ELS * .7, ELZ, t));
  return mix(c, HORYZ * .92, smoothstep(0., -.25, el) * .5);
}
vec3 niebo_az(vec3 d, float az, out float sw) {
  float el = asin(clamp(d.y, -1., 1.)) / 1.5708;
  sw = 0.;
  float pas = fbm2(vec2(az * 2.2 + 3., el * 13.)) - .5;
  vec3 c = niebo_gradient(el + .045 * pas);
  float s = max(dot(d, SLONIE), 0.);
  if (HALO > 0.) { c = mix(c, TARCZAB, clamp(HALO * (.55 * pow(s, 9.) + .75 * pow(s, 60.)), 0., .95)); }
  float g = 0.;
  if (GWI > 0.) { float maska = smoothstep(.02, .30, el); vec3 q = gwiazdy(d, el * 1.5708, az, g); float mlecz = smoothstep(.50, .85, fbm2(vec2(az * 2.6 + el * 5., el * 6. - az))); c += SRODEK * mlecz * .55 * GWI * maska; c += q * maska * min(GWI, 1.3); sw += g * maska * .8; }
  if (KSIEZYC > 0.) {
    float k = acos(clamp(dot(d, KSIE), -1., 1.));
    vec3 kc = vec3(1., .97, .86);
    c = mix(c, vec3(.62, .74, 1.), .55 * exp(-k / (KSIEZYC * 2.4)) + .22 * exp(-k / (KSIEZYC * 9.)));
    vec2 q = vec2(dot(d - KSIE, KPR), dot(d - KSIE, KGO)) / KSIEZYC;
    float plamy = smoothstep(.52, .56, fbm2(q * 1.7 + 5.)) * .10;
    float t = smoothstep(KSIEZYC + PXS, KSIEZYC - PXS, k); c = mix(c, kc * (1. - plamy), t); sw = mix(sw, .85, t);
  }
  if (REFLS > 0.) c = reflektory(c, el, az, sw);
  if (CIRRUS > 0.) { // pierzaste smugi jak pociągnięcia pędzla
    vec2 q = vec2(az * 1.5 + el * 2.4, el * 15. - az * 2.2); q += .8 * vec2(szum2(q * .9), .7 * szum2(q * vec2(.7, .5) + 9.)); float f = fbm2(q * vec2(1.5, 1.)), g = fbm2(q * vec2(5., 2.6) + 3.);
    float m = (.55 * smoothstep(.56, .66, f) + .45 * smoothstep(.60, .74, f + .30 * (g - .5))) * smoothstep(.10, .20, el) * CIRRUS; c = mix(c, mix(CHMJ, SRODEK, .18), min(m * 1.15, .95)); }
  if (ZORZA.x > 0.) { float j; vec3 q = zorza(d, el, az + ZORZA.z, j); float m = ZORZA.x; c = 1. - (1. - min(c, 1.)) * (1. - clamp(q * m, 0., .97)); sw += j * m * .38; }
  if (TARCZA > 0.) { float k = acos(clamp(dot(d, SLONIE), -1., 1.)); float t = smoothstep(TARCZA + PXS, TARCZA - PXS, k); c = mix(c, mix(TARCZAB, vec3(1.), .6), t); sw = max(sw, max(t, .55 * exp(-k / (TARCZA * 1.6)))); }
  if (CHM.x > 0.) {
    float a = atan(SLONIE.x, -SLONIE.z) - SZEW - az; a = atan(sin(a), cos(a)); vec2 lp = normalize(vec2(clamp(a, -1.2, 1.2), .45)), q = vec2(az + CHM.z, el); // światło na kłębach: od słońca i trochę z góry
    float W = CHM.w, D = CHM.w * .42 * CHM.y;
    vec4 k = chm_warstwa(q + vec2(3.7, 0.), .012, W * .62, D * .55, 3.0, lp, .50); k.a *= min(CHM.x, 1.); c = mix(c, k.rgb, k.a); sw *= 1. - k.a;
    k = chm_warstwa(q, .004, W, D, 11.0, lp, .20); k.a *= min(CHM.x, 1.); c = mix(c, k.rgb, k.a); sw *= 1. - k.a;
    if (TARCZA > 0.) c = mix(c, TARCZAB, .55 * pow(s, 40.));
  }
  if (ISKRY > 0.) c = iskry(c, el, az, sw);
  return c;
}
vec3 niebo(vec3 d, out float sw) { // wzory nieba nie są okresowe: tam, gdzie się stykają, przechodzą jeden w drugi
  float az = atan(d.x, -d.z); if (SZEW == 0.) return niebo_az(d, az, sw);
  az = atan(sin(az - SZEW), cos(az - SZEW)); vec3 c = niebo_az(d, az, sw); float w = .5 * smoothstep(2.79, 3.1416, abs(az));
  if (w > 0.) { float s2; vec3 c2 = niebo_az(d, az - sign(az) * 6.283185, s2); c = mix(c, c2, w); sw = mix(sw, s2, w); }
  return c;
}
"""

CIENIE = """
float probka_cienia(sampler2D m, vec2 q, float h, float od) {
  ivec2 r = textureSize(m, 0); vec2 t = q * vec2(r) - .5; ivec2 i = ivec2(floor(t)); vec2 f = fract(t); float s = 0., w = 0.;
  for (int y = -1; y <= 2; y++) for (int x = -1; x <= 2; x++) {
    vec2 g = vec2(x, y) - f; float k = max(0., 1.6 - length(g)); w += k;
    s += k * (texelFetch(m, clamp(i + ivec2(x, y), ivec2(0), r - 1), 0).r > h + od ? 0. : 1.);
  }
  return s / w;
}
float cien(vec3 w, vec3 n) { // 1 w słońcu, 0 w cieniu, w połowie brzeg
  for (int k = 0; k < 3; k++) {
    vec4 c = u.p[64 + 3 * k]; vec3 U = u.p[65 + 3 * k].xyz, V = u.p[66 + 3 * k].xyz;
    float te = 2. * c.w / u.p[65 + 3 * k].w;
    vec3 p = w + n * te * 1.6 - c.xyz; vec2 q = vec2(dot(p, U), dot(p, V)) / c.w;
    if (max(abs(q.x), abs(q.y)) > .985) continue;
    float h = dot(p, SLO), s;
    if (k == 0) s = probka_cienia(cien0, q * .5 + .5, h, te * 1.2); else if (k == 1) s = probka_cienia(cien1, q * .5 + .5, h, te * 1.2); else s = probka_cienia(cien2, q * .5 + .5, h, te * 1.5);
    return s;
  }
  return 1.;
}
"""

# ------------------------------------------------------------------ bryły: wspólny wierzchołek (dane części z tekstury `dane`, 9 pól na część)
VS_BRYLA = """
void main() {
  int i = int(nr + .5);
  vec4 d0 = texelFetch(dane, ivec2(0, i), 0), d1 = texelFetch(dane, ivec2(1, i), 0), d2 = texelFetch(dane, ivec2(2, i), 0), d3 = texelFetch(dane, ivec2(3, i), 0), d4 = texelFetch(dane, ivec2(4, i), 0), d6 = texelFetch(dane, ivec2(6, i), 0), d7 = texelFetch(dane, ivec2(7, i), 0);
  v_nr = nr; v_o = oko; v_uv = uv;
  if (d0.w < .5 || (d4.w < .995) != (tryb == 1)) { gl_Position = vec4(3., 3., 3., 1.); v_w = vec3(0.); v_n = vec3(0., 1., 0.); v_g = v_n; v_l = vec3(0.); v_k = vec4(0.); v_s = vec3(0.); return; }
  vec3 sk = vec3(d1.w, d2.w, d3.w), p = pos * sk;
  v_l = p;
  v_w = vec3(dot(d1.xyz, p), dot(d2.xyz, p), dot(d3.xyz, p)) + d0.xyz;
  vec3 n = normalize(nor / max(sk, vec3(1e-5)));
  v_n = vec3(dot(d1.xyz, n), dot(d2.xyz, n), dot(d3.xyz, n));
  vec3 e = (p - d6.xyz) / max(d7.xyz * d7.xyz, vec3(1e-6)); float le = length(e);
  n = le > 1e-6 ? normalize(mix(n, e / le, d6.w)) : n;
  v_g = vec3(dot(d1.xyz, n), dot(d2.xyz, n), dot(d3.xyz, n));
  if (d0.w > 1.) v_w += v_n * ((d0.w - 1.) * TANF / 960. * max(dot(KAM - v_w, KTY), .1));
  v_k = vec4(kol.rgb * d4.rgb, d4.w); v_s = sre;
  gl_Position = VP * vec4(v_w, 1.);
}
"""
FS_BUFOR = """
void main() {
  int i = int(v_nr + .5); vec4 d5 = texelFetch(dane, ivec2(5, i), 0);
  int fl = int(d5.z + .5); vec3 w = v_w - KAM; float z = -dot(w, KTY);
  vec3 n = normalize(v_n);
  if ((fl & 2) == 0 && !gl_FrontFacing) discard; // siatki są jednostronne
  if (tryb == 2) { float zt = texelFetch(tloC, ivec2(gl_FragCoord.xy), 0).r; if (zt > 0. && z > zt + .015 + z * .0004) discard; }
  vec4 k = v_k;
  if (d5.w >= 0.) { // spoiny i piksele obrazka: na ziemi znikają (zostają malowane plamy), na postaciach są ledwo widoczne i tylko z bliska
    vec4 t = textureLod(obrazy, vec3(v_uv, d5.w), 0.); if (t.a < .4 && (fl & 32) != 0) discard;
    float ile = tryb == 2 ? mix(.30, 0., smoothstep(8., 30., z * PXS * 540.)) : 1. - max(smoothstep(.55, .8, n.y), .55 * smoothstep(40., 160., z));
    k.rgb *= mix(v_s, t.rgb, ile);
  }
  oA = vec4(k.rgb, (fl & 257) != 0 ? 1. : 0.);
  if (dot(n, w) > 0.) n = -n;
  vec3 q = v_l * d5.y; // nierówność kreski przyczepiona do części: studa przeliczone na ok. 90 px
  oB = vec4(n, .5 * szum3(q + d5.x * 3.) + .5 * szum3(q * 2.3 + 7.));
  oC = vec2(z, float(i) + 1.);
  oD = vec4(normalize(v_g), 0.);
  oE = vec4(clamp(v_o.xy * .4 + .5, 0., 1.), v_o.z / 4., 1.);
}
"""
VS_CIEN = """
void main() {
  int i = int(nr + .5);
  vec4 d0 = texelFetch(dane, ivec2(0, i), 0), d1 = texelFetch(dane, ivec2(1, i), 0), d2 = texelFetch(dane, ivec2(2, i), 0), d3 = texelFetch(dane, ivec2(3, i), 0), d4 = texelFetch(dane, ivec2(4, i), 0), d5 = texelFetch(dane, ivec2(5, i), 0);
  if (d0.w < .5 || d4.w < .9 || (int(d5.z + .5) & 17) != 0) { gl_Position = vec4(3., 3., 3., 1.); v_h = 0.; return; }
  vec3 p = pos * vec3(d1.w, d2.w, d3.w);
  p = vec3(dot(d1.xyz, p), dot(d2.xyz, p), dot(d3.xyz, p)) + d0.xyz;
  vec4 c = u.p[64 + 3 * kask]; p -= c.xyz;
  v_h = dot(p, SLO);
  gl_Position = vec4(dot(p, u.p[65 + 3 * kask].xyz) / c.w, dot(p, u.p[66 + 3 * kask].xyz) / c.w, -v_h / u.p[66 + 3 * kask].w, 1.);
}
"""
FS_CIEN = "void main() { oH = v_h; }"

VS_EKRAN = "void main() { gl_Position = vec4(pos, 0., 1.); }"

# ------------------------------------------------------------------ tło: niebo, światło na ziemi, mgła
FS_TLO = """
float pedz(vec3 w, float z, float ile) { // plamy pędzla: w świecie, ale zawsze podobnej wielkości na ekranie
  float l = log2(max(z, .5) * PXS * ile); float f0 = exp2(-floor(l)); return mix(szum3(w * f0), szum3(w * f0 * .5), fract(l));
}
float zaspa(vec2 g) { return szum2(g * vec2(.050, .14)) + .55 * szum2(g * vec2(.13, .36) + 7.) + .22 * szum2(g * vec2(.40, .95) + 3.); } // łagodne fale nawianego śniegu
void main() {
  ivec2 px = ivec2(gl_FragCoord.xy);
  vec3 r = promien(gl_FragCoord.xy, RSS), d = normalize(r);
  vec2 C = texelFetch(gC, px, 0).rg; float sw = 0.;
  if (C.x <= 0.) { vec3 c = niebo(d, sw); oK = vec4(c, sw); return; }
  vec4 A = texelFetch(gA, px, 0), B = texelFetch(gB, px, 0), G = texelFetch(gD, px, 0);
  vec3 w = KAM + r * C.x, nt = normalize(B.xyz), n = normalize(G.xyz), a = A.rgb;
  if (A.a > .5) { float f = MGLAMAX * (1. - exp(-C.x / MGLAD)); oK = vec4(mix(a, mix(vec3(1.), a, .4), .35 * jasn(a)), 1.); oK.rgb = mix(oK.rgb, MGLA, f * .35); return; }
  float p1 = pedz(w * vec3(.55, 1.4, 1.), C.x, 150.), p2 = pedz(w * vec3(1.5, .8, .6) + 31., C.x, 42.); // smugi pędzla
  float pl = (p1 - .5) * .9 + (p2 - .5) * .6;
  float sn = ZASPY * (GLADKO > 0. ? smoothstep(GLADKO * .6, GLADKO * 1.4, length(w.xz)) : 1.) * smoothstep(.60, .78, jasn(a)) * smoothstep(.55, .8, nt.y) * (1. - smoothstep(.22, .42, nas(a))); // śnieg i lód
  float nl = dot(n, SLO) + .10 * pl * PEDZEL * mix(.20, 1., max(smoothstep(.75, .95, nt.y), smoothstep(60., 200., C.x))), fala = 1., grzbiet = 0.;
  if (sn > .01) {
    vec2 k = normalize(SLO.xz + 1e-4), g = vec2(dot(w.xz, vec2(-k.y, k.x)), dot(w.xz, k)); float e = .35; // grzbiety w poprzek światła
    float gr = (zaspa(g + vec2(0., e)) - zaspa(g)) / e, zan = exp(-C.x / 260.);
    float q = -gr * .62 + .05 * pl; fala = mix(1., .5 * smoothstep(-.085, -.060, q) + .5 * smoothstep(-.020, .0, q), sn * zan);
    float fq = max(fwidth(q), 1e-6); grzbiet = smoothstep(0., 2., (q + .008) / fq) * smoothstep(10., 6., (q + .008) / fq) * sn * zan * smoothstep(.0008, .003, fq / (C.x * PXS)) * smoothstep(.7, 1., ZASPY); // cienka linia stałej grubości
  }
  vec3 jt = (vec3(p2, p1, p2) - .5) * C.x * PXS * 7. * PEDZEL; jt -= nt * dot(jt, nt); float s = smoothstep(.36, .64, cien(w + jt, nt));
  float l = smoothstep(.02, .10, nl) * s;
  float pol = smoothstep(.30, .42, nl);
  vec3 lit = a * TKLUCZ, ci = a * TCIEN;
  if (sn > .01 && HALO > 0.) { // złoto tylko na grzbietach zasp i w wąskiej smudze odbicia pod słońcem
    vec2 h = normalize(d.xz), k = normalize(SLO.xz + 1e-4); float t = pow(max(dot(h, k), 0.), 60.); lit = mix(lit, lit * .45 + HORYZ * .58, sn * .75 * smoothstep(.16, .012, -d.y)); lit = mix(lit, vec3(1., .985, .97), sn * grzbiet * .8); lit = mix(lit, mix(TARCZAB, vec3(1.), .3) * vec3(1.03, .96, .86), clamp(sn * t * .8, 0., .9)); }
  vec3 c = mix(ci, mix(mix(ci, lit, sn > .5 ? .94 : .72), lit, pol), l * mix(.42, 1., fala));
  c = mix(c, ci * vec3(.80, .80, .90), (1. - l) * smoothstep(.1, -.55, nl) * .7);
  float bi = ZASPY * smoothstep(.60, .78, jasn(a)) * (1. - smoothstep(.22, .42, nas(a))) * (1. - smoothstep(.35, .6, nt.y)) * smoothstep(12., 5., w.y); c = mix(c, mix(ci, lit, .30 + .5 * l), bi * .75); // niskie ścianki zasp
  c *= 1. + .16 * pl * PEDZEL * (1. - .6 * sn); c += (vec3(.03, .0, -.03) * (p1 - .5) + vec3(-.02, .01, .03) * (p2 - .5)) * PEDZEL * (1. - .5 * sn);
  c = mix(c, 1. - exp(-c * 2.6), smoothstep(.78, 1.1, jasn(c)) * .4); c *= TMNOZ;
  for (int i = 0; i < ILELAMP; i++) { // lampy na tle: miękkie plamy w dwóch stopniach
    vec4 P = u.p[42 + 2 * i], K = u.p[43 + 2 * i]; vec3 q = P.xyz - w; float dl = length(q); float m = min(K.w, 1.6) * clamp(1. - dl / abs(P.w), 0., 1.); if (m <= 0.) continue;
    float v = m * (.45 + .55 * clamp(dot(nt, q / dl), 0., 1.)) + .05 * pl;
    float k = (GLADKO > 0. ? .42 * smoothstep(.08, .34, v) + .36 * smoothstep(.34, .66, v) : .42 * smoothstep(.17, .185, v) + .36 * smoothstep(.44, .46, v)) + .26 * v; c = 1. - (1. - min(c, 1.)) * (1. - clamp((a * .8 + .10) * K.rgb * k, 0., .95));
  }
  float hf = MGLAH > 0. ? mix(.30, 1., exp(-max(w.y, 0.) / MGLAH)) : 1.;
  { float dd = smoothstep(.12, .5, C.x / MGLAD) * exp(-max(w.y, 0.) / (.11 * MGLAD)) * DAL.a; c = mix(c, c * DAL.rgb, dd * (1. - .6 * smoothstep(.6, .9, nt.y)) * (1. - .55 * l)); }
  if (ZORZA.x > 0. && nt.y > .5) { float az = atan(d.x, -d.z), od = smoothstep(.50, .60, szum2(vec2(az * 5. + 3., 2.)) * .6 + szum2(vec2(az * 17., w.z * .02)) * .4 + .12 * pl); c = 1. - (1. - min(c, 1.)) * (1. - ZOR1 * .20 * min(ZORZA.x, 1.2) * od * smoothstep(4., 40., C.x)); } // zorza odbita w śniegu
  float f = MGLAMAX * (1. - exp(-max(C.x - 25., 0.) / MGLAD)) * hf; float dol = GLADKO > 0. ? 1. / (1. + exp((w.y - 6.) / 15.)) : exp(-max(w.y, 0.) / (MGLAD * .025)); f = 1. - (1. - f) * (1. - MGLADOL * dol * (1. - exp(-max(C.x - .2 * MGLAD, 0.) / (.3 * MGLAD))));
  vec3 mg = mix(MGLA, niebo_gradient(max(asin(d.y) / 1.5708, .015)), MGLANIE);
  float ss = max(dot(d, SLONIE), 0.); if (HALO > 0.) mg = mix(mg, TARCZAB, .55 * HALO * pow(ss, 7.));
  c = mix(c, mg, f);
  oK = vec4(c, 0.);
}
"""

FS_ZMNIEJSZ = """
void main() { ivec2 p = ivec2(gl_FragCoord.xy) * 2; oK = .25 * (texelFetch(we, p, 0) + texelFetch(we, p + ivec2(1, 0), 0) + texelFetch(we, p + ivec2(0, 1), 0) + texelFetch(we, p + ivec2(1, 1), 0)); }
"""

FS_KUWAHARA = """
void main() { // pędzel: w każdym z 8 wycinków koła średnia i rozrzut, wygrywa najspokojniejszy wycinek; im dalej, tym grubszy
  ivec2 p = ivec2(gl_FragCoord.xy), r = textureSize(we, 0) - 1; int R = promien_px; float gz = texelFetch(gleb, p * 2, 0).r; if (gz > 0.) R = int(float(R) * mix(1., 1.3, smoothstep(.25, .85, gz / MGLAD)) + .5);
  vec4 m[8]; vec3 s[8]; for (int k = 0; k < 8; k++) { m[k] = vec4(0.); s[k] = vec3(0.); }
  float sw = texelFetch(we, p, 0).a;
  for (int y = -R; y <= R; y++) for (int x = -R; x <= R; x++) {
    vec2 v = vec2(x, y) / float(R); float dd = dot(v, v); if (dd > 1.) continue;
    vec3 c = texelFetch(we, clamp(p + ivec2(x, y), ivec2(0), r), 0).rgb; float g = exp(-1.6 * dd);
    float kat = atan(v.y, v.x) / 6.2832 * 8.;
    for (int k = 0; k < 8; k++) { float o = abs(mod(kat - float(k) + 4., 8.) - 4.); float w = g * max(0., 1.05 - o); if (x == 0 && y == 0) w = g * .4; if (w <= 0.) continue; m[k] += vec4(c * w, w); s[k] += c * c * w; }
  }
  vec4 o = vec4(0.);
  for (int k = 0; k < 8; k++) { vec3 a = m[k].rgb / m[k].a; vec3 v = abs(s[k] / m[k].a - a * a); float q = 1. / (1. + pow(1000. * (v.r + v.g + v.b), 3.)); o += vec4(a * q, q); }
  oK = vec4(o.rgb / o.a, sw);
}
"""

# ------------------------------------------------------------------ oczy: z kratki pikseli robi się gładki kształt (w kole wygrywa najczęstsza barwa), tęczówka dostaje ciemną górę i jasny dół
FS_OCZY = """
void main() {
  ivec2 px = ivec2(gl_FragCoord.xy), mx = ivec2(RSS) - 1; oA = texelFetch(gA, px, 0); oE = texelFetch(gE, px, 0); vec2 C = texelFetch(gC, px, 0).rg; if (C.x <= 0.) return;
  int i = int(C.y + .5) - 1; float ak = texelFetch(dane, ivec2(5, i), 0).x; if (floor(ak / 1000. + .0005) != 1.) return;
  float R = 0.; vec4 o = oE; // promień: tuż przy naklejce też trzeba wygładzić brzeg
  if (o.z > .6) R = texelFetch(dane, ivec2(8, i), 0).x;
  for (int k = 0; k < 24 && R <= 0.; k++) { float a = float(k) * 2.39996, q = 60. * sqrt((float(k) + .5) / 24.); ivec2 p = clamp(px + ivec2(cos(a) * q, sin(a) * q), ivec2(0), mx); vec4 e = texelFetch(gE, p, 0);
    if (e.z > .6) { int j = int(texelFetch(gC, p, 0).y + .5) - 1; float r = texelFetch(dane, ivec2(8, j), 0).x; if (r * 1.1 > q && texelFetch(dane, ivec2(5, j), 0).x == ak) R = r; } }
  if (R < 1.) return;
  R = min(R, 90.); vec4 b[7]; float w[7]; float tp = o.z; int n = 0; vec4 so = vec4(0.);
  for (int k = 0; k < 160; k++) {
    float a = float(k) * 2.39996, q = sqrt((float(k) + .5) / 160.); vec2 v = vec2(cos(a), sin(a)) * q * R; ivec2 p = clamp(px + ivec2(round(v)), ivec2(0), mx);
    vec2 Cq = texelFetch(gC, p, 0).rg; if (Cq.x <= 0.) continue; int j = int(Cq.y + .5) - 1; if (texelFetch(dane, ivec2(5, j), 0).x != ak) continue;
    vec4 c = texelFetch(gA, p, 0); vec4 e = texelFetch(gE, p, 0); float g = exp(-2.2 * q * q); if (e.z > .6) { so += vec4(e.xy, 1., 1.) * g; tp = max(tp, e.z); }
    int t = -1; for (int m = 0; m < n; m++) if (all(lessThan(abs(b[m] - c), vec4(.05)))) { t = m; break; }
    if (t < 0) { if (n >= 7) continue; b[n] = c; w[n] = g; n++; } else w[t] += g;
  }
  if (n == 0) return;
  int t = 0; for (int m = 1; m < n; m++) if (w[m] > w[t]) t = m;
  oA = b[t]; if (so.w > 0. && o.z <= .6) oE = vec4(so.xy / so.w, tp, 1.);
}
"""

# ------------------------------------------------------------------ postacie: 2–3 twarde stopnie, barwny cień, odblask, obwódka, lampy
FS_POSTAC = """
void main() {
  ivec2 px = ivec2(gl_FragCoord.xy); vec2 C = texelFetch(gC, px, 0).rg;
  oK = vec4(0.); oM = vec4(0.); oS = vec4(0.);
  if (C.x <= 0.) return;
  int i = int(C.y + .5) - 1; vec4 A = texelFetch(gA, px, 0), B = texelFetch(gB, px, 0), D = texelFetch(gD, px, 0), E = texelFetch(gE, px, 0);
  vec4 d5 = texelFetch(dane, ivec2(5, i), 0), d7 = texelFetch(dane, ivec2(7, i), 0), d8 = texelFetch(dane, ivec2(8, i), 0); int fl = int(d5.z + .5); int klasa = int(floor(d5.x / 1000. + .0005));
  vec3 r = promien(gl_FragCoord.xy, RSS), w = KAM + r * C.x, V = -normalize(r), n = normalize(D.xyz), nt = normalize(B.xyz), a = A.rgb;
  oM = klasa == 1 ? vec4(1., 0., 0., 1.) : vec4(0., 1., 0., 1.);
  if ((fl & 131072) != 0) { oK = vec4(a, 1.); oS = vec4(a * smoothstep(.45, .9, max(a.r, max(a.g, a.b))) * smoothstep(.1, .4, nas(a) + .3 * jasn(a)), 1.); return; } // dioda: podana barwa, poświata tylko gdy jasna
  if ((fl & 4096) != 0) { // skrzydła motyli: spokojnie świecą własną barwą, dwa tony od pochylenia, ciemny rysunek zostaje ciemny; złoty motylek świeci mocniej
    float zl = (fl & 16384) != 0 ? 1. : 0., ja = smoothstep(.20, .52, max(a.r, max(a.g, a.b))), st = smoothstep(.40, .44, abs(dot(nt, normalize(SLO + V * .6)))); vec3 b = mix(a, min(nasyc(a, 1.14) * 1.06, vec3(1.)), ja);
    oK = vec4(mix(mix(b * vec3(.70, .80, .98), b, .35 * zl), mix(b, vec3(1.), ja * (.10 + .12 * zl)), st), 1.); oS = vec4(b * ja * mix(.55, 1.15, zl), 1.); return; }
  if ((fl & 8192) != 0) { // nici i sieć: zawsze jasne, w mroku tylko odrobinę chłodniejsze
    vec3 b = mix(a / max(max(a.r, max(a.g, a.b)), .02), vec3(1.), .35); float st = smoothstep(-.12, -.06, dot(nt, normalize(SLO + V * .5))), gr = 1.;
    for (int k = 0; k < 4; k++) { ivec2 o = ivec2(k == 0 ? 1 : k == 1 ? -1 : 0, k == 2 ? 1 : k == 3 ? -1 : 0) * int(round(11. * SKA)), q = px + o; if (any(lessThan(q, ivec2(0))) || any(greaterThanEqual(q, ivec2(RSS)))) continue; vec2 Cq = texelFetch(gC, q, 0).rg; gr = min(gr, Cq.x > 0. && (int(texelFetch(dane, ivec2(5, int(Cq.y + .5) - 1), 0).z + .5) & 8192) != 0 ? 1. : 0.); }
    vec3 cn = mix(b * vec3(.76, .76, .98), b, st), sz = mix(b * vec3(.70, .67, .93), b * vec3(.95, .93, 1.), st); sz = mix(sz, b, .9 * smoothstep(.62, .68, dot(nt, normalize(SLO + V * .5)))); // gruba nić z bliska: trzy tony i bez poświaty, inaczej robi się biała plama
    oK = vec4(mix(cn, sz, gr) * mix(vec3(1.), vec3(.88, .92, 1.), smoothstep(.95, .6, jasn(KLUCZ))), 1.); oS = vec4(b * .26 * (1. - gr), 1.); return; }
  if (A.a > .5) { // neon: czysta barwa, bez cienia i mgły
    vec3 c = mix(a, vec3(1.), .22 * smoothstep(.35, .9, jasn(a)));
    if ((fl & 8) != 0) { // nitka: prawie biały środek, barwny brzeg
      float w = 1.; for (int k = 0; k < 8; k++) { float t = float(k) * .7854; ivec2 q = clamp(px + ivec2(round(vec2(cos(t), sin(t)) * 1.9 * SKA)), ivec2(0), ivec2(RSS) - 1); vec2 Cq = texelFetch(gC, q, 0).rg; bool ta = Cq.x > 0. && texelFetch(gA, q, 0).a > .5 && Cq.x < C.x + .6; w = min(w, ta ? 1. : 0.); }
      c = mix(mix(a, vec3(1.), .12), vec3(1., .97, 1.), .92 * w);
    } else if (klasa == 2) { // kula: światło ze środka przebija przez szczeliny między nitkami, im bliżej środka, tym jaśniej (trzy stopnie, brzegi poszarpane i wolno płyną); nitki mają pełną barwę, brzeg kuli jest jasny
      bool dno = (fl & 256) != 0; float v = dot(n, V), sc = dot(nt, normalize(KPR * -.35 + KGO * .55 + KTY * .75)), bok = dno ? 1. : smoothstep(.93, .80, dot(nt, n));
      vec2 k = vec2(dot(n - V, KPR), dot(n - V, KGO)); float zc = max(dot(KAM - w + n * d7.x, KTY), .1), sr = 2. * d7.x / (zc * PXS * RSS.x), duza = smoothstep(.235, .285, sr); // k: miejsce na tarczy (0 środek, 1 brzeg); sr: średnica jako część szerokości kadru; duża od ok. 300 px
      float g = mix(v, 1. - (1. - v) * .62, smoothstep(.45, .6, sr)) + .20 * (szum3(vec3(k * 4.2, CZAS * .8)) - .5), z = .40 * smoothstep(.46, .49, g) + .32 * smoothstep(.70, .73, g) + .28 * smoothstep(.87, .895, g);
      vec3 zy = min(nasyc(a / max(max(a.r, max(a.g, a.b)), .02), 1.1), vec3(1.)); c = a * mix(.74, 1.06, smoothstep(.15, .85, sc)); c = mix(c, zy, .50 * smoothstep(.69, .72, g) * (1. - duza));
      if (dno) { vec3 sz = mix(zy, mix(zy, vec3(1., .95, 1.), .55), smoothstep(.40, .72, z)); sz = mix(sz, vec3(1., .97, 1.), .78 * smoothstep(.72, 1., z)); c = mix(a * .62, sz, smoothstep(0., .40, z)); }
      else c = mix(c, mix(mix(c * .84, zy, .85 * smoothstep(0., .40, z)), mix(zy, vec3(1., .95, 1.), .28), smoothstep(.60, 1., z)), bok);
      c = mix(c, mix(a, vec3(.86, .74, 1.), .55), .75 * smoothstep(mix(.27, .13, duza), mix(.24, .11, duza), v));
      if (duza > 0.) { float rr = length(k), kat = atan(k.y, k.x) * 57.2958; // dwa białe paski u góry z lewej, jeden cienki u dołu z prawej, przerywane przez nitki
        float p1 = smoothstep(.780, .790, rr) * smoothstep(.875, .865, rr) * smoothstep(103., 104., kat) * smoothstep(143., 142., kat), p2 = smoothstep(.795, .805, rr) * smoothstep(.86, .85, rr) * smoothstep(149., 150., kat) * smoothstep(160., 159., kat), p3 = smoothstep(.885, .892, rr) * smoothstep(.925, .918, rr) * smoothstep(-66., -65., kat) * smoothstep(-28., -29., kat);
        c = mix(c, vec3(1.), duza * max(max(p1, p2) * mix(.94, .30, bok), p3 * mix(.70, .15, bok))); }
      float S = (.44 + .08 * sin(CZAS * 8.2) + .04 * sin(CZAS * 13.1 + 1.)) * (1. - duza); // biała plama: gwiazda o czterech nierównych ramionach, pulsuje; tylko na małej kuli
      if (S > .03) { vec2 q = mat2(.951, -.309, .309, .951) * k; q += .05 * (vec2(szum2(k * 10. + CZAS * 1.7), szum2(k * 10. + 37. - CZAS * 1.3)) - .5); q.x *= 1.3;
        float as = pow(abs(q.x) + 1e-4, .56) + pow(abs(q.y) + 1e-4, .56), pr = pow(S, .56) * mix(.94, 1.06, bok), da = clamp(fwidth(as), .004, .08); c = mix(c, vec3(1., .985, 1.), smoothstep(pr + da, pr - da, as)); }
      oK = vec4(c, 1.); oS = vec4(a * mix(1.35, .95, duza) + zy * z * mix(.0, .5, bok), 1. - z); oM = vec4(0., 1., 0., mix(1., .5, duza)); return;
    } else if (klasa == 3) c = min(a / max(max(a.r, max(a.g, a.b)), .02), vec3(1.)); // iskry i płatki, które świecą: nigdy szare
    oK = vec4(c, 1.); oS = vec4(c * 1.25, 1.); return; }
  if ((fl & 128) != 0) { oK = vec4(min(nasyc(a, 1.0 + .45 * smoothstep(.12, .35, nas(a))) * mix(vec3(.88, .86, .97), vec3(1.03, 1.02, 1.0), smoothstep(-.05, .05, dot(nt, V) - .35)), vec3(1.)), 1.); return; } // strona notatnika: papier prawie biały, barwy jak na rysunku
  if (klasa == 3) a = mix(a, jasn(a) * vec3(.98, .80, 1.26), smoothstep(.22, .10, nas(a)) * smoothstep(.72, .55, jasn(a))); // szary dym → fioletowy
  if (klasa == 3 || (fl & 512) != 0) { // drobiny: śnieg i lód zostają białe z błękitem, złoto i krem świecą, konfetti ma własne barwy; światło sceny nie zmienia im odcienia, drugi ton jest tylko czystszy
    float mx = max(a.r, max(a.g, a.b)), jas = smoothstep(.50, .70, jasn(a)), cie = smoothstep(.03, .14, a.r - a.b), sl = smoothstep(.10, .14, dot(nt, SLO)), mr = smoothstep(.90, .45, jasn(KLUCZ)); vec3 noc = mix(vec3(1.), vec3(.60, .68, 1.), mr);
    vec3 zi = mix(a / mx, vec3(1.), .40), zl = min(nasyc(a / mx, 1.0 + .35 * smoothstep(.1, .3, nas(a))), vec3(1.)), wl = a, wc = nasyc(a, 1.12) * vec3(.80, .74, .90);
    wl = mix(wl, mix(zi, zl, cie), jas); wc = mix(wc, mix(zi * vec3(.74, .85, 1.), zl * vec3(1., .80, .52), cie), jas); vec3 c = mix(wc, wl, sl);
    for (int k = 0; k < ILELAMP; k++) { vec4 K = u.p[43 + 2 * k]; c = mix(c, (a * .75 + .2) * K.rgb, clamp(lampa(u.p[42 + 2 * k], K, w), 0., .8) * smoothstep(.55, .80, nas(K.rgb)) * (1. - .6 * smoothstep(.45, .75, jasn(KLUCZ)))); } // tylko mocna, barwna lampa w mroku barwi śnieg
    oK = vec4(c * noc * POSTAC, 1.); oS = vec4(zl * jas * cie * .55, 1.); return; }
  float gl = (fl & 4) != 0 ? 1. : 0.; // oczy, miny: bez cienia
  int oko = int(E.z * 4. + .5); vec2 oc = (E.xy - .5) / .4;
  float odb = 0.; // źrenica kotka: dwa okrągłe odblaski liczone tutaj, bo w modelu są kostkami
  if (oko == 1) { float q = min(length((oc - vec2(.26, .44)) / vec2(.40, .33)), length((oc - vec2(-.38, -.42)) / vec2(.21, .17))), d = clamp(fwidth(q), .01, .3); odb = smoothstep(1. + d, 1. - d, q); a = vec3(.106, .086, .145); }
  bool lid = (fl & 32768) != 0 && a.b > .7 && a.g < .48 && a.r > .5; if (lid) a = mix(a, vec3(.90, .62, .97), .5); // zamknięte oczy pajęczycy: jasne powieki, inaczej w różowym świetle wyglądają jak puste oczodoły
  vec3 a0 = a; if (oko != 1) a = mix(a, jasn(a) * TON.rgb, TON.a * (1. - .7 * smoothstep(.5, .9, nas(a)))); // paleta nocy
  bool biel = oko > 1 && jasn(a) > .88, zren = (oko == 1 || oko == 3) && !biel && jasn(a) < .75 && (nas(a) > .25 || jasn(a) < .2);
  float e = .012, nl = dot(n, SLO), s = cien(w, nt), sd = clamp(fwidth(s), .02, .35); s = smoothstep(.5 - sd, .5 + sd, s);
  float l1 = smoothstep(PROG - e, PROG + e, nl) * s;
  float l2 = smoothstep(-.42 - e, -.42 + e, nl - .25 * smoothstep(-.3, -.9, nt.y));
  if (gl > .5) { l1 = max(l1, oko == 4 ? .85 : .55); l2 = 1.; }
  if (zren) { // źrenica: ciemna góra, jaśniejszy dół z łukiem odbitego światła
    float j = jasn(a), t = oc.y; vec3 g = a;
    if (j < .2) { vec3 dol = mix(vec3(.24, .19, .50), KLUCZ * vec3(.34, .30, .62), .4); float e2 = length((oc - vec2(0., -.62)) / vec2(.66, .40)); g = mix(a * vec3(.75, .7, .9), dol, smoothstep(1.04, .96, e2) * (oko == 1 ? 1. : 0.)); g = mix(g, dol * 1.55, smoothstep(1.06, .98, length((oc - vec2(0., -.72)) / vec2(.40, .20))) * (oko == 1 ? .9 : 0.)); }
    else { g = mix(a * vec3(.62, .58, .80), min(a * 1.22 + .10, vec3(1.)), smoothstep(-.02, -.10, t + .18)); g = mix(g, min(a * 1.1 + .34, vec3(1.)), smoothstep(-.46, -.52, t)); }
    a = g; l1 = max(l1, .8); l2 = 1.;
  }
  float ciem = cieple(a) * smoothstep(.80, .55, jasn(KLUCZ)) * (gl > .5 || zren ? 0. : 1.); vec3 an = mix(a, vec3(a.r * .97, a.g * mix(.48, .70, smoothstep(.62, .82, a.g / max(a.r, .01))), a.b * .6 + a.r * .22), ciem);
  vec3 jas = an * swiatlo(KLUCZ, a, .03), c1 = nasyc(cien_barwa(an) * swiatlo(CIEN1, a, .12), NASYC), c2 = c1 * CIEN2;
  if (gl > .5 || zren) c1 = a * mix(vec3(1.), CIEN1, .8);
  // światło odbite od ziemi: jeden stopień od dołu, tylko w cieniu
  float od = smoothstep(.16 - e, .16 + e, -n.y - .25 * dot(n, KPR) * sign(RIMXY.x)) * (1. - gl); c1 = mix(c1, min(c1 * .80 + mix(ODDOLU.rgb, vec3(jasn(ODDOLU.rgb)), .6 * cieple(a)) * (.16 + .62 * a), vec3(1.)), od * ODDOLU.w); l2 = max(l2, od);
  vec3 c = mix(mix(c2, c1, l2), jas, l1);
  // odblask na futrze: ostra plama tam, gdzie światło odbija się do kamery
  float blysk = 0.;
  if (gl < .5 && !zren) { vec3 H = normalize(SLO + V); float h = dot(n, H) + .03 * (B.w - .5); blysk = smoothstep(.968, .974, h) * l1; c = mix(c, min(vec3(1.), a * .62 + .42) * KLUCZ, blysk * BLASK); }
  // lampy: barw się nie dodaje (wyszłaby biel); każde miejsce bierze najmocniejszą lampę, więc granica między nimi jest twarda
  float v1 = -9., v2 = -9.; int k1 = -1;
  for (int k = 0; k < ILELAMP; k++) {
    vec4 P = u.p[42 + 2 * k], K = u.p[43 + 2 * k]; float m = lampa(P, K, w) * ((fl & 262144) != 0 ? .14 : 1.); if (m <= .02) continue;
    float v = (dot(n, normalize(P.xyz - w)) + .12) * min(m, 1.); if (v > v1) { v2 = v1; v1 = v; k1 = k; } else v2 = max(v2, v);
  }
  if (k1 >= 0 && v1 > 0.) {
    vec4 P = u.p[42 + 2 * k1], K = u.p[43 + 2 * k1]; float sila = clamp(lampa(P, K, w) * ((fl & 262144) != 0 ? .14 : 1.), 0., 1.), dn = dot(n, normalize(P.xyz - w)), ks = smoothstep(.20, .65, nas(K.rgb));
    float t1 = smoothstep(.16 - e, .16 + e, dn), t2 = smoothstep(.62 - e, .62 + e, dn);
    vec3 am = mix(vec3(jasn(a)), a, .30), b = mix(a * mix(vec3(1.), K.rgb, .35) * 1.04, K.rgb * (.20 + .92 * am) + am * .05, ks), bj = min(vec3(1.), b * 1.10 + mix(vec3(.10), (K.rgb * .5 + .5) * am * .26, ks));
    vec3 ca = a0 - jasn(a0), ck = K.rgb - jasn(K.rgb); float obce = P.w > 0. && u.p[78 + k1 / 4][k1 % 4] < .5 ? smoothstep(.55, .0, dot(normalize(ca + 1e-4), normalize(ck + 1e-4))) * smoothstep(.06, .16, nas(a0)) : 0.;
    if (obce > 0.) { vec3 kn = K.rgb / max(max(K.r, max(K.g, K.b)), .01), wl = min(a0 * mix(vec3(1.), kn, .22) * 1.06 + kn * .05, vec3(1.)); b = mix(b, wl, obce); bj = mix(bj, mix(wl, vec3(1.), .14), obce); }
    if (biel) { b = mix(vec3(1.), K.rgb, .10); bj = vec3(1.); }
    c = mix(c, mix(b * mix(.80, .96, obce), b, .5 + .5 * t2), t1 * min(1., sila * 1.25)); c = mix(c, bj, t2 * sila * .85);
    if (obce > 0. && !biel && gl < .5) c = mix(c, mix(K.rgb, vec3(1.), .25), obce * smoothstep(.40, .36, dot(n, V)) * smoothstep(.06, .10, dn) * min(1., sila * 1.6));
  }
  if (lid) c = max(c, a * mix(vec3(.86, .74, .88), KLUCZ, .3));
  if (gl < .5 && oko == 0) c = czyste(c); if (biel) c = mix(c, vec3(1.), .85); c = mix(c, vec3(1.), odb);
  c *= mix(vec3(.93, .93, .98), vec3(1.03), clamp((w.y - d8.y) * d8.z, 0., 1.)); // postać u dołu trochę ciemniejsza
  c *= POSTAC;
  // obwódka: z tej strony, z której jest światło, tuż za brzegiem jest coś innego niż ta postać
  float szer = min(RIMPX, d7.w) * SKA, ob = 0.; vec2 kier = normalize(RIMXY); float osobno = d7.w * 9. * SKA * C.x * PXS * .22;
  for (int k = 0; k < 4; k++) {
    vec2 kr = kier + vec2(-kier.y, kier.x) * (float(k) - 1.5) * .42; ivec2 q = px + ivec2(round(normalize(kr) * szer * (.82 + .36 * B.w))); vec2 Cq = texelFetch(gC, clamp(q, ivec2(0), ivec2(RSS) - 1), 0).rg;
    int j = int(Cq.y + .5) - 1; float inny = Cq.x <= 0. ? 1. : 0.;
    if (inny < .5) { float ak = texelFetch(dane, ivec2(5, j), 0).x; inny = (ak != d5.x && Cq.x > C.x) || Cq.x > C.x + osobno ? 1. : 0.; }
    ob += inny / 4.;
  }
  ob = smoothstep(.20, .55, ob) * smoothstep(-.35, .05, dot(n, KPR * kier.x + KGO * kier.y)) * (1. - gl) * (zren || biel ? 0. : 1.);
  c = mix(c, min(vec3(1.), mix(RIM * (.90 + .16 * a) + .06, a * 1.35 + .30, .40 * nas(a) * smoothstep(.2, .5, jasn(a)))), clamp(ob * RIMSILA, 0., 1.));
  oK = vec4(c, 1.); oS = vec4(0., 0., 0., 1.);
  if (SZAROSC > 0. && (fl & 65536) != 0 && a0.b > 1.2 * max(a0.r, a0.g)) { oK.rgb = mix(oK.rgb, nasyc(a0, 1.5) * mix(vec3(.85), vec3(1.25), l1), .8); oS.a = .5; } // granatowy numer zostaje w kolorze
}
"""

# ------------------------------------------------------------------ kreska: najpierw brzegi, potem okrągły pędzel stałej grubości
FS_BRZEG = """
bool sciana(ivec2 p, ivec2 o, int i, vec3 n, float z) { // czy tu nadal jest ta sama ściana
  ivec2 q = p + o; if (any(lessThan(q, ivec2(0))) || any(greaterThanEqual(q, ivec2(RSS)))) return true;
  vec2 C = texelFetch(gC, q, 0).rg; return C.x > 0. && int(C.y + .5) - 1 == i && dot(texelFetch(gB, q, 0).xyz, n) > .92;
}
float bieg(ivec2 p, ivec2 o, int i, vec3 n, float z) { float s = 0.; for (int k = 1; k <= 6; k++) { if (!sciana(p, o * int(round(float(k) * 2.2 * SKA)), i, n, z)) break; s += 1.; } return s; }
float szeroka(ivec2 p, int i, vec3 n, float z) { return min(bieg(p, ivec2(1, 0), i, n, z) + bieg(p, ivec2(-1, 0), i, n, z), bieg(p, ivec2(0, 1), i, n, z) + bieg(p, ivec2(0, -1), i, n, z)) / 6.; } // 1: ściana ma co najmniej 13 px w obie strony
void main() {
  ivec2 px = ivec2(gl_FragCoord.xy), mx = ivec2(RSS) - 1; oE = vec4(0.);
  vec2 C = texelFetch(gC, px, 0).rg; if (C.x <= 0.) return;
  int i = int(C.y + .5) - 1; vec4 d5 = texelFetch(dane, ivec2(5, i), 0); int klasa = int(floor(d5.x / 1000. + .0005)), fl = int(d5.z + .5); if (klasa == 3 && (fl & 8192) == 0) return;
  float neon = texelFetch(gA, px, 0).a; vec4 B = texelFetch(gB, px, 0); float wlk = texelFetch(dane, ivec2(8, i), 0).w; // wielkość aktora w px
  float zew = min(KRPX, 1.2 + wlk * .016), wew = min(KRPXW, .8 + wlk * .006); // maleńka postać ma cieńszą kreskę, inaczej by w niej utonęła
  float nic = 0.; if ((fl & 8192) != 0) { nic = min(KRPX * .7, .7 + wlk * .16) * smoothstep(3., 6., wlk); zew *= smoothstep(9., 22., wlk); wew *= smoothstep(16., 30., wlk); } // cienka nitka bez obwódki: na ciemnym tle ma być jasna, ale przed postacią dostaje cienką kreskę, inaczej ginie na białkach oczu
  bool oko = abs(texelFetch(gE, px, 0).z - .25) < .05; float g = 0., typ = 0., en = neon > .5 && klasa == 2 && (fl & 8) == 0 ? 1. : 0.; float jeden = C.x * PXS * SKA; // 1 px (przy 1080) w studach w tym miejscu
  for (int k = 0; k < 8; k++) {
    ivec2 o = k < 4 ? ivec2(k == 0 ? 1 : k == 1 ? -1 : 0, k == 2 ? 1 : k == 3 ? -1 : 0) : ivec2((k & 1) * 2 - 1, (k & 2) - 1);
    ivec2 q = px + o; if (any(lessThan(q, ivec2(0))) || any(greaterThan(q, mx))) continue; vec2 Cq = texelFetch(gC, q, 0).rg;
    if (Cq.x <= 0.) { if (klasa != 3) { g = max(g, zew); typ = 1.; } continue; }
    int j = int(Cq.y + .5) - 1; vec4 dq = j == i ? d5 : texelFetch(dane, ivec2(5, j), 0);
    if (nic > 0. && int(floor(dq.x / 1000. + .0005)) == 1 && (int(dq.z + .5) & 8192) == 0 && Cq.x > C.x) { g = max(g, max(nic, zew)); typ = max(typ, .45); continue; }
    if (klasa == 3) continue;
    if (dq.x != d5.x) { if (abs(Cq.x - C.x) < 4. * jeden ? d5.x > dq.x : Cq.x > C.x) { g = max(g, zew); typ = 1.; } continue; } // tam, gdzie dwa ciała się przenikają, kreskę rysuje zawsze to samo (inaczej wychodzą kropki)
    if ((fl & 4) != 0 && (int(dq.z + .5) & 4) != 0 || k > 3 || (oko && abs(texelFetch(gE, q, 0).z - .25) < .05)) continue; // w oczach i na skos wystarczy sam obrys
    float skok = (Cq.x - C.x) / jeden; vec3 nq = texelFetch(gB, q, 0).xyz;
    if (skok > 14. && Cq.x > C.x + .02) g = max(g, wew * mix(1.0, 1.55, smoothstep(40., 160., skok)) * smoothstep(12., 22., skok));
    else if (abs(skok) < 60. && dot(B.xyz, nq) < .62 && (fl & 4) == 0 && (int(dq.z + .5) & 4) == 0) { // załamanie: tylko między ścianami, które widać
      float m = min(szeroka(px, i, B.xyz, C.x), szeroka(q, j, nq, Cq.x)); g = max(g, wew * .92 * smoothstep(en > .5 ? .10 : .62, en > .5 ? .32 : 1., m));
    }
  }
  if (en > .5 && typ < .5) { if (g > 0.) g = min(wlk * .0303 * mix(.055, .17, 1. - texelFetch(swiat, px, 0).a), KRPX) * min(1., g / (wew * .92)); } // szczelina: jej grubość zależy od grubości nitki (0,03 wielkości kuli) i od tego, ile światła z niej bije
  else if (neon > .5) g *= (fl & 8) != 0 ? 0. : typ > .5 ? .55 : .42;
  oE = vec4(g, B.w, typ, neon > .5 ? .5 * texelFetch(swiat, px, 0).a : 1.); // w: 1 zwykła, 0–0,5 na neonie (0: szczelina, z której bije światło)
}
"""
FS_CZYSC = """
void main() { // pojedyncze piksele brzegu (kropki) znikają, zostają linie
  ivec2 px = ivec2(gl_FragCoord.xy); vec4 E = texelFetch(brzeg, px, 0); oE = E; if (E.x <= .15) return;
  int n = 0; for (int y = -4; y <= 4; y++) for (int x = -4; x <= 4; x++) if (texelFetch(brzeg, clamp(px + ivec2(x, y), ivec2(0), ivec2(RSS) - 1), 0).x > .15) n++;
  if (n < (E.z > .5 ? 6 : 8)) oE.x = 0.;
}
"""
FS_KRESKA = """
void main() {
  ivec2 px = ivec2(gl_FragCoord.xy), mx = ivec2(RSS) - 1; float mxw = KRPX * SKA * .5 * 1.2 + 1.; int R = int(ceil(mxw)); float s = 0., ty = 0., bw = 0., ne = 0., li = 0.; vec3 b = vec3(0.);
  for (int y = -R; y <= R; y++) for (int x = -R; x <= R; x++) {
    ivec2 q = px + ivec2(x, y); if (any(lessThan(q, ivec2(0))) || any(greaterThan(q, mx))) continue;
    vec4 E = texelFetch(brzeg, q, 0); if (E.x <= .15) continue;
    float gr = E.x * SKA * .5 * (.70 + .52 * E.y); float d = length(vec2(x, y)); float k = clamp(gr + .5 - d, 0., 1.); if (k <= 0.) continue;
    k *= smoothstep(.15, .8, E.x); s = max(s, k); ty = max(ty, E.z * k); vec3 c = texelFetch(kolor, q, 0).rgb; b += c * k; bw += k; if (E.w < .75) { ne += k; li += k * (1. - 2. * E.w); }
  }
  if (s <= 0.) { oK = vec4(0.); return; }
  vec3 c = b / bw, w = nasyc(c, 1.25) * vec3(.40, .30, .40) + KRESKA * .25; // w środku: ciemniejszy odcień wypełnienia
  vec3 r = mix(w, mix(KRESKA, c * c * .5, .22), clamp(ty / s, 0., 1.)); if (ne > .5 * bw) r = mix(nasyc(c, 1.5) * vec3(.50, .32, .62) + vec3(.05, .0, .12), mix(nasyc(c / max(max(c.r, max(c.g, c.b)), .02), 1.05), vec3(1., .97, 1.), .92 * smoothstep(.45, .95, li / ne)), smoothstep(.18, .42, li / ne));
  oK = vec4(r, s);
}
"""

# ------------------------------------------------------------------ szkło, smugi, duchy: rysowane na wierzchu, od najdalszych
FS_SZKLO = """
void main() {
  int i = int(v_nr + .5); vec4 d5 = texelFetch(dane, ivec2(5, i), 0); int fl = int(d5.z + .5), klasa = int(floor(d5.x / 1000. + .0005));
  vec3 w = v_w - KAM; float z = -dot(w, KTY); ivec2 px = ivec2(gl_FragCoord.xy); vec3 V = -normalize(w), n = normalize(v_n);
  float t = texelFetch(tloC, px, 0).r, p = texelFetch(gC, px, 0).r;
  if ((t > 0. && z > t + .01) || (p > 0. && z > p + .01)) discard;
  bool tyl = !gl_FrontFacing; if (tyl && ((fl & 2) == 0 || (fl & 64) != 0)) discard;
  if (tyl) n = -n;
  vec4 k = v_k; if (d5.w >= 0.) { vec4 o = textureLod(obrazy, vec3(v_uv, d5.w), 0.); k *= o; }
  if (k.a < .01) discard; vec4 d6 = texelFetch(dane, ivec2(6, i), 0), d7 = texelFetch(dane, ivec2(7, i), 0);
  vec4 M = klasa == 1 ? vec4(1., 0., 0., 0.) : klasa == 0 ? vec4(0.) : vec4(0., 1., 0., 0.);
  if (klasa == 0 && (fl & 1) != 0 && u.p[76].w < .99) k.rgb = min(k.rgb / max(max(k.r, max(k.g, k.b)), .02), vec3(1.)) * vec3(SNOP); // snopy światła w pełnej, złotej barwie
  if ((fl & 1025) == 1025) { // samo światło: dodaje jasność, zamiast zasłaniać; snop jest najjaśniejszy przy źródle (reflektor u góry, kapsuła i notatnik u dołu) i gaśnie wzdłuż
    vec3 b = k.rgb / max(max(k.r, max(k.g, k.b)), .02), e = clamp((v_l - d6.xyz) / d7.xyz, -1., 1.); int os = d7.x > d7.y ? (d7.x > d7.z ? 0 : 2) : (d7.y > d7.z ? 1 : 2);
    float s = 1.; if ((fl & 2048) != 0) { float t = .5 + .5 * e[os] * sign(texelFetch(dane, ivec2(1 + 1, i), 0)[os]) * (klasa == 0 ? 1. : -1.); s = pow(t, 1.25) * 1.45; }
    float al = min(k.a * s, .95); if ((fl & 131072) == 0) b = mix(mix(b, vec3(jasn(b)) * vec3(1.02, .72, 1.45), .75), b, smoothstep(.10, .55, al)); vec3 dod = b * al * 1.25; oK = vec4(dod, al * .30); oS = vec4(dod * .55, al * .30); oM = vec4(0., 0., 0., 0.); return;
  }
  if ((fl & 1) != 0) { oK = vec4(k.rgb * k.a, k.a); oS = oK; oM = vec4(M.rgb * k.a, k.a); return; }
  if ((fl & 64) != 0) { // szyba kapsuły: gładka kula z rysunkowym odblaskiem, jaśniejszy brzeg, środek prawie przezroczysty
    if (dot(n, V) < .02) discard;
    vec3 g = normalize(v_g); vec2 q = vec2(dot(g, KPR), dot(g, KGO)); float rr = length(q), kat = atan(q.y, q.x) * 57.2958; float so = sign(RIMXY.x); if (so < 0.) kat = kat > 0. ? 180. - kat : -180. - kat;
    float o1 = smoothstep(.72, .73, rr) * smoothstep(.86, .85, rr) * smoothstep(30., 31., kat) * smoothstep(70., 69., kat), o2 = smoothstep(.735, .745, rr) * smoothstep(.845, .835, rr) * smoothstep(17., 18., kat) * smoothstep(26., 25., kat);
    float o3 = smoothstep(.80, .82, rr) * smoothstep(.90, .885, rr) * smoothstep(-160., -157., kat) * smoothstep(-100., -103., kat), br = smoothstep(.90, .925, rr); float od = max(o1, o2);
    vec3 c = mix(k.rgb * mix(CIEN1, KLUCZ, .7), vec3(1.), clamp(od + o3 * .6 + br * .6, 0., 1.)); float al = clamp(.05 + od * .78 + o3 * .35 + br * .45, 0., .92);
    oK = vec4(c * al, al); oS = vec4(vec3(0.), al); oM = vec4(M.rgb * al * .5, al * .5); return;
  }
  float nl = smoothstep(PROG - .02, PROG + .02, dot(normalize(v_g), SLO));
  oK = vec4(mix(cien_barwa(k.rgb) * CIEN1, k.rgb * KLUCZ, nl) * POSTAC * (klasa == 0 ? vec3(SNOP) : vec3(1.)) * k.a, k.a); oS = vec4(0., 0., 0., k.a); oM = vec4(M.rgb * k.a, k.a);
}
"""

# ------------------------------------------------------------------ składanie, poświata, promienie, barwa kadru
FS_SKLAD = """
void main() { // tło (już pomalowane, w rozdzielczości wyjścia) + postacie + kreska, w dużej rozdzielczości
  ivec2 px = ivec2(gl_FragCoord.xy); vec2 q = gl_FragCoord.xy / RSS; vec4 T = textureLod(tlo, q, 0.); vec4 P = texelFetch(kolor, px, 0), K = texelFetch(kreska, px, 0), M = texelFetch(maska, px, 0), S = texelFetch(swiat, px, 0);
  // kreska w tle: ledwo widoczna, w barwie tła
  float g = 0.; { vec2 a = texelFetch(tloC, px, 0).rg; if (a.x > 0. && a.x < 400.) { vec2 b = texelFetch(tloC, min(px + ivec2(1, 0), ivec2(RSS) - 1), 0).rg, c = texelFetch(tloC, min(px + ivec2(0, 1), ivec2(RSS) - 1), 0).rg; float pr = .06 + a.x * .03; g = max(b.x <= 0. || b.x > a.x + pr ? 1. : 0., c.x <= 0. || c.x > a.x + pr ? 1. : 0.) * exp(-a.x / 90.); } }
  vec3 t = T.rgb * (1. - .22 * g);
  vec3 c = mix(t, P.rgb, P.a); c = mix(c, K.rgb, K.a);
  if (SZAROSC > 0.) c = mix(c, jasn(c) * vec3(.94, .985, 1.09), SZAROSC * (P.a > .5 && M.r > .5 && S.a < .75 ? K.a : 1.));
  vec3 s = mix(nasyc(T.rgb, 1.2) * T.a, S.rgb, P.a) * (1. - K.a);
  oK = vec4(c, 1.); oS = vec4(s, 1.); oM = vec4(M.rg, K.a, P.a > .5 ? M.a : 1.);
}
"""
FS_ROZMYJ = """
void main() { vec2 r = 1. / vec2(textureSize(we, 0)), q = gl_FragCoord.xy / skala_wy; vec4 s = vec4(0.); float w = 0.;
  for (int i = -6; i <= 6; i++) { float k = exp(-float(i * i) / 11.); s += k * textureLod(we, q + kier * r * float(i), 0.); w += k; } oK = s / w; }
"""
FS_PROMIENIE = """
void main() { vec2 q = gl_FragCoord.xy / skala_wy, d = (SEKR - q); float s = 0., w = 0.; float j = h2(ivec2(gl_FragCoord.xy)) ;
  for (int i = 0; i < 64; i++) { float t = (float(i) + j) / 64.; vec2 p = q + d * t * .96; float k = exp(-1.6 * t); vec4 c = textureLod(we, p, 0.); s += k * smoothstep(.55, 1., jasn(c.rgb)) * c.a; w += k; }
  oK = vec4(s / w); }
"""
FS_KONIEC = """
void main() {
  ivec2 px = ivec2(gl_FragCoord.xy); vec2 q = gl_FragCoord.xy / ROUT; vec3 c = texelFetch(obraz, px, 0).rgb; vec4 M = texelFetch(maska, px, 0); float po = max(max(max(M.r, M.b), M.g * .75), min((1. - M.a) * 1.9, .95)); // na postaciach żadnej mgiełki, a wielka kula nie rozjaśnia sama siebie
  vec3 b = .34 * textureLod(p1, q, 0.).rgb + .32 * textureLod(p2, q, 0.).rgb + .26 * textureLod(p3, q, 0.).rgb + .22 * textureLod(p4, q, 0.).rgb;
  vec3 f = max(vec3(0.), textureLod(o3, q, 0.).rgb - PROGP); // miękki blask jasnych miejsc tła
  if (PROMIENIE > 0. && SEKRW > 0.) { float r = textureLod(prom, q, 0.).r; c = 1. - (1. - min(c, 1.)) * (1. - TARCZAB * clamp(r * PROMIENIE * SEKRW * 1.5, 0., .8) * (1. - .85 * po)); }
  vec3 dod = 1. - exp(-(b * 2.1 * POSW * (1. - .78 * po) + f * .7 * POSW * (1. - po))); c = 1. - (1. - min(c, 1.)) * (1. - min(dod, .96));
  c = mix(c, GORA.rgb, GORA.a * smoothstep(.55, 1.05, q.y) * (1. - .8 * po)); c = mix(c, DOL.rgb, DOL.a * smoothstep(.42, -.05, q.y) * (1. - .8 * po));
  if (SNOPEKW.z > 0.) { float t = (q.y - SNOPEK.w) / max(SNOPEK.y - SNOPEK.w, .001), x = abs(q.x - mix(SNOPEK.z, SNOPEK.x, t)), sz = mix(SNOPEKW.y, SNOPEKW.x, t); // stożek światła z góry, dwa stopnie, miękko gaśnie ku górze i przy ziemi
    float j = smoothstep(-.02, .05, t) * (.55 + .45 * smoothstep(1., .1, t)) * (.6 * smoothstep(sz + .002, sz - .002, x) + .4 * smoothstep(sz * .55 + .002, sz * .55 - .002, x)); c = 1. - (1. - min(c, 1.)) * (1. - SNOPEKB * j * SNOPEKW.z * (1. - .85 * po)); }
  vec2 v = (q - .5) * vec2(.95, 1.05); c *= 1. - WINIETA * smoothstep(.16, .62, dot(v, v) * 1.25);
  c = c * (1. + .06 * (c - .5));
  oK = vec4(clamp(c, 0., 1.), 1.); oM = vec4(M.rgb, 1.);
}
"""

if os.environ.get("ODC") == "6":  # patyki bramki i karton (znak 1 << 22 z obraz_pogoda.py): kreska i twarde stopnie jak u postaci, ale barwy tła, bo zwykły cień postaci robi z tektury czerwień, a ta należy do braci
    _a = "  if (gl > .5 || zren) c1 = a * mix(vec3(1.), CIEN1, .8);\n"; _b = "if (gl < .5 && oko == 0) c = czyste(c);"
    assert FS_POSTAC.count(_a) == 1 and FS_POSTAC.count(_b) == 1
    FS_POSTAC = FS_POSTAC.replace(_a, _a + "  bool rzecz = (fl & 4194304) != 0; if (rzecz) { jas = a * TKLUCZ; c1 = a * mix(TCIEN, vec3(jasn(TCIEN)), .15) * 1.16; c2 = c1 * .92; }\n").replace(_b, "if (gl < .5 && oko == 0 && !rzecz) c = czyste(c);")
