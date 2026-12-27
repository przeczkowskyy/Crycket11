# -*- coding: utf-8 -*-
"""Plan odcinka 2 filmu anime „One tiny flap” (TikTok, pion 1080 × 1920, 30 kl./s): sceny, chwile uderzeń i kwestie. Jedyne miejsce z czasem: czytają to sceny, Blender, napisy i dźwięk.
Uderzenie muzyki = 12 klatek (150 na minutę), takt = 48. Klatki w ZDARZENIA i GLOSY są klatkami FILMU; klatka sceny = klatka filmu − SCENY[id]["od"]. Fabuła i zasady: SCENARIUSZ.md obok. Wszystkie polecenia z ODC=2."""
KL, UD, TAKT, N = 30, 12, 48, 1200
ROZMIAR = (1080, 1920)

# id: od, do (klatki filmu), światło (zestaw w obrobka.py), ujęcia (cięcia: klatki sceny, od których zaczyna się nowe ujęcie)
SCENY = {
    "samotny": dict(od=0, do=48, swiatlo="zloty", ujecia=[0]),
    "ekipa": dict(od=48, do=96, swiatlo="zloty", ujecia=[0]),
    "gniazdo": dict(od=96, do=180, swiatlo="groza", ujecia=[0, 24, 60]),
    "tytul2": dict(od=180, do=216, swiatlo=None, ujecia=[0]),  # sama grafika 2D
    "goryl2": dict(od=216, do=264, swiatlo="scena", ujecia=[0, 24]),
    "golab2": dict(od=264, do=300, swiatlo="scena", ujecia=[0]),
    "wloczka": dict(od=300, do=432, swiatlo="scena", ujecia=[0, 24, 36, 54, 84, 108]),
    "sam": dict(od=432, do=504, swiatlo="smutek", ujecia=[0, 24]),
    "pof": dict(od=504, do=588, swiatlo="smutek", ujecia=[0, 24, 48]),
    "lancuch": dict(od=588, do=744, swiatlo="smutek", ujecia=[0, 24, 48, 66, 84, 102, 114, 132]),
    "oczy8": dict(od=744, do=792, swiatlo="scena", ujecia=[0, 24]),
    "burza2": dict(od=792, do=888, swiatlo="szmaragd", ujecia=[0, 24, 72]),
    "gol2": dict(od=888, do=948, swiatlo="szmaragd", ujecia=[0, 24, 42]),
    "tata2": dict(od=948, do=1044, swiatlo="swit", ujecia=[0, 24, 36, 60]),
    "wszyscy2": dict(od=1044, do=1092, swiatlo="dzien", ujecia=[0]),
    "kawaii2": dict(od=1092, do=1140, swiatlo="pastel", ujecia=[0, 24]),
    "turniej": dict(od=1140, do=1200, swiatlo="zloty", ujecia=[0, 12, 42]),  # 12–42 to plansza rysowana w 2D
}
KOLEJ = list(SCENY)
for _k, _s in SCENY.items():
    _s["n"] = _s["do"] - _s["od"]


class _Sceny(dict):  # obrazy spoza filmu: SCENY["okladka"] działa, ale na liście scen ich nie ma, więc napisy, dźwięk i kontrola o nich nie wiedzą
    def __missing__(self, n):
        return {"okladka": dict(od=0, do=1, n=1, swiatlo="scena", ujecia=[0])}[n]


SCENY = _Sceny(SCENY)

# (klatka filmu, nazwa, co dokładnie dzieje się w TEJ klatce): sceny muszą w nią trafić, dźwięk i napisy na nią liczą
ZDARZENIA = [
    (0, "wiatr", "ten sam kadr, którym kończy się odcinek 1; pingwin stawia kroki co 6 klatek: 0, 6, 12 …"),
    (30, "cienie", "zza kamery na śnieg wpełzają ogromne cienie, coraz bliżej pingwina"),
    (48, "ciecie_ekipa", "od przodu: za pingwinem idzie cała ekipa; ciężkie kroki w 48, 60, 72, 84"),
    (96, "mrok", "drugi stadion w ciemności: rogi, dwoje czerwonych oczu, kapsuła z koroną; dudnienie"),
    (106, "oczy_plus", "otwierają się kolejne oczy, po jednym: 106, 108, 110, 112, 114, 116"),
    (120, "BUM_dama", "zapalają się różowe reflektory: rogi to wielka kokarda, a pajęczyca rozkłada osiem rękawic jak paw ogon"),
    (132, "obrona_8M", "uderza napis DEFENSE 8M"),
    (156, "korona", "zbliżenie: przytula kapsułę z tatą do policzka; tata stoi z założonymi skrzydłami i godnie patrzy w bok"),
    (180, "TYTUL", "plansza odcinka"),
    (234, "kop_goryla", "goryl kopie z całej siły: ogień, fala, kamera drży"),
    (240, "zlapala", "pajęczyca łapie piłkę jedną rękawicą, nie patrząc; wszystko staje"),
    (247, "zip_goryl", "zip: goryl w kokonie, wisi głową w dół; huśta się do 264"),
    (274, "notatnik", "gołąb otwiera notatnik, bije z niego złoto"),
    (284, "zip_golab", "zip w połowie słowa: gołąb w kokonie, mina bez zmian"),
    (292, "plask", "notatnik wpada w śnieg okładką do góry"),
    (318, "razem", "czerwony i niebieski kłębek łączą się w galaktykę"),
    (328, "miau", "szeptem"),
    (336, "FIOLET2", "strzał Galaxy Yarn: huk jak w odcinku 1"),
    (354, "blysk_w_oku", "pajęczycy świecą się wszystkie oczy: włóczka!"),
    (360, "druty", "osiem rękawic robi na drutach: stuk co 2 klatki do 384"),
    (384, "TADA", "sweter gotowy, poza jak z okładki"),
    (408, "szczeka_kotka", "kotek zastyga z otwartym pyszczkiem"),
    (420, "zip_kotek", "zip: kotek w kokonie"),
    (432, "kokony", "trzy kokony huśtają się na sieci, pod nimi maleńki pingwin; cisza i wiatr"),
    (462, "krok", "pingwin staje przed kokonem kotka"),
    (468, "podmuch", "uderza wiatr, szalik strzela w bok"),
    (506, "sila_2", "wyskakuje KICK POWER 2; pajęczyca śmieje się w 520–528"),
    (540, "pof", "maleńkie „pof”: piłka toczy się na stud i staje w 550"),
    (552, "wychodzi", "z notatnika w śniegu wychodzi malutki złoty motylek"),
    (570, "siada", "motylek siada na piłce: cichutkie „ting”; w 580 unosi skrzydła"),
    (592, "MACHNIECIE", "jedno machnięcie; cały film na chwilę cichnie, rusza JEDEN płatek śniegu"),
    (624, "apsik", "płatek siada na nosie szarego kota (614), kot kicha"),
    (636, "laka", "kichnięcie przebiega przez łąkę: dmuchawce i pierwsze motyle"),
    (654, "domino", "pustynia: kamienne słupy przewracają się jak domino"),
    (672, "fala", "ocean: ostatni słup wpada w wodę i rośnie fala"),
    (690, "wybuch_wulkanu", "wulkan"),
    (702, "planeta", "z kosmosu: na planecie kręci się burza w kształcie motyla"),
    (720, "wraca", "stadion: zza horyzontu wstaje ściana skrzydeł"),
    (744, "smieje_sie", "pajęczyca jeszcze się śmieje, różowe światło na niej zielenieje"),
    (752, "jedno_oko", "otwiera jedno oko; w 754–761 kurczą się wszystkie źrenice, po jednej na klatkę"),
    (768, "OLBRZYM", "za maleńkim pingwinem całe niebo to skrzydła z pyskiem kota"),
    (774, "oczy_skrzydel", "oczy na skrzydłach otwierają się"),
    (780, "ZNAKI", "uderzają znaki 胡蝶乱舞"),
    (792, "BURZA", "największy huk filmu: olbrzym składa skrzydła i piłka rusza"),
    (816, "rekawica_1", "pierwsza z ośmiu rękawic leci w kamerę; następne co 6 klatek: 822, 828, 834, 840, 846, 852, 858"),
    (864, "siec", "piłka wpycha się w sieć i naciąga ją jak gumę"),
    (876, "bezruch", "wszystko staje, cisza do 888"),
    (888, "WYBUCH", "sieć pęka: GOL; kokony się rozplatają"),
    (912, "zawija", "pajęczycę w niebie zawija jej własna nitka"),
    (930, "bach", "wielki kłębek z kokardą i ośmioma rękawicami ląduje w śniegu"),
    (936, "zrenice_kotka", "kotek widzi kłębek: źrenice na pół pyszczka"),
    (942, "hyc", "kotek rzuca się na kłębek jak zwykły kot"),
    (948, "motyle_niosa", "motyle niosą kapsułę w dół"),
    (964, "otwarta", "kapsuła się otwiera, światło"),
    (972, "tata", "tata stoi groźnie i dostojnie; w 976 błysk korony"),
    (984, "synku", "tata się rozkleja: łzy jak fontanny, biegnie"),
    (996, "przytulenie", "wpadają na siebie"),
    (1014, "koronacja", "tata zakłada małemu koronę; w 1020 zjeżdża mu na oczy"),
    (1044, "WSZYSCY", "karta strzału z gry i wszystkie zwierzaki w chmurze motyli"),
    (1056, "LOGO", "tytuł gry uderza w kadr; COMING SOON ON ROBLOX w 1068"),
    (1092, "KAWAII", "pastele: wszyscy w takich samych swetrach; pozy co 12 klatek"),
    (1128, "hmph", "pajęczyca zakłada osiem rąk i odwraca głowę: „hmph!”"),
    (1140, "koperta", "złota koperta spada pingwinowi na głowę w 1144"),
    (1152, "plakat", "zaproszenie na turniej: jedenaście miejsc, siedem zajętych"),
    (1164, "kto_osmy", "cztery znaki zapytania zaczynają się świecić po kolei: 1164, 1168, 1172, 1176"),
    (1182, "petla_od", "kadr z klatki 0: pingwin rusza w śnieg"),
    (1199, "petla", "ostatnia klatka przechodzi w klatkę 0: ta sama muzyka, ten sam wiatr"),
]

# kwestie: głos po japońsku, napis po angielsku. do: najpóźniejszy koniec głosu
GLOSY = [
    dict(id="g01", od=3, do=48, kto="narrator", jp="誰もが、ひとりだと思っていた。", rom="Dare mo ga, hitori da to omotte ita.", en="EVERYONE THOUGHT HE WAS ALONE."),
    dict(id="g02", od=52, do=70, kto="narrator", jp="違う。", rom="Chigau.", en="HE WASN'T."),
    dict(id="g03", od=73, do=108, kto="narrator", jp="パパを、迎えに来た。", rom="Papa o, mukae ni kita.", en="HE CAME TO GET HIS DAD."),
    dict(id="g04", od=122, do=149, kto="pajeczyca", jp="オーッホッホッホ！", rom="Ōhhohhohho!", en="OHOHOHO!"),
    dict(id="g05", od=150, do=180, kto="pajeczyca", jp="王冠は、いただくわ！", rom="Ōkan wa, itadaku wa!", en="THE CROWN IS MINE!"),
    dict(id="g06", od=182, do=212, kto="narrator", jp="第二話！", rom="Dai ni wa!", en=None),
    dict(id="g07", od=218, do=236, kto="goryl", jp="ウオオオ！", rom="Uooo!", en=None),
    dict(id="g08", od=250, do=264, kto="pajeczyca", jp="あらあら。", rom="Ara ara.", en="MY, MY."),
    dict(id="g09", od=276, do=285, kto="golab", jp="使え。", rom="Tsuka—", en="USE I—"),  # ucięte w 284 przez „zip”
    dict(id="g10", od=302, do=324, kto="kotek", jp="赤と、青。", rom="Aka to, ao.", en="RED. BLUE."),
    dict(id="g11", od=326, do=335, kto="kotek", jp="ニャー。", rom="Nyā.", en="…MEOW."),
    dict(id="g12", od=386, do=406, kto="pajeczyca", jp="まあ、素敵！", rom="Mā, suteki!", en="HOW LOVELY!"),
    dict(id="g13", od=468, do=503, kto="pingwin", jp="あとは、ぼくに任せて。", rom="Ato wa, boku ni makasete.", en="I'LL TAKE IT FROM HERE."),
    dict(id="g14", od=506, do=528, kto="pajeczyca", jp="パワー、ツー？", rom="Pawā, tsū?", en="POWER… 2?", smiech="オホホホ！"),
    dict(id="g15", od=538, do=544, kto="pingwin", jp="えいっ！", rom="Ei!", en=None),
    dict(id="g16", od=594, do=622, kto="narrator", jp="小さな羽ばたきが…", rom="Chiisana habataki ga…", en="ONE TINY FLAP…"),
    dict(id="g17", od=720, do=744, kto="narrator", jp="…嵐になる。", rom="…arashi ni naru.", en="…BECOMES A STORM."),
    dict(id="g18", od=758, do=768, kto="pajeczyca", jp="…え？", rom="…E?", en="…EH?"),
    dict(id="g19", od=773, do=792, kto="pingwin", jp="胡蝶乱舞！", rom="Kochō ranbu!", en="BUTTERFLY EFFECT!"),
    dict(id="g20", od=816, do=864, kto="tlum", jp="フッ！", rom="Huss!", en="HUSS!"),  # osiem okrzyków, po jednym na rękawicę: 816, 822 … 858; „huss!” jak w odcinku 1
    dict(id="g21", od=864, do=877, kto="pajeczyca", jp="ちょ、待っ—", rom="Cho, ma—", en="W-WAIT—"),
    dict(id="g22", od=896, do=936, kto="tlum", jp="ゴーール！", rom="Gōōru!", en=None),
    dict(id="g23", od=984, do=1007, kto="tata", jp="息子よーっ！", rom="Musuko yō!", en="MY SOOON!"),
    dict(id="g24", od=1019, do=1043, kto="tata", jp="お前が、王だ。", rom="Omae ga, ō da.", en="YOU'RE THE KING."),
    dict(id="g25", od=1094, do=1127, kto="pajeczyca", jp="べ、別に、あんたのためじゃないわ！", rom="Be, betsu ni, anta no tame ja nai wa!", en="IT'S NOT LIKE I MADE THESE FOR YOU!"),
    dict(id="g26", od=1128, do=1139, kto="pajeczyca", jp="ふんっ！", rom="Fun!", en="HMPH!"),
    dict(id="g27", od=1156, do=1181, kto="narrator", jp="あと、四匹。", rom="Ato, yon-hiki.", en="WE NEED 4 MORE. WHO?"),
]
KTO = dict(narrator="niski, spokojny, poważny (ten sam co w odcinku 1)", kotek="młody, chłodny, pewny siebie", goryl="bardzo niski, chrapliwy", pingwin="maleńki, piskliwy; w g13 spokojny i odważny", golab="suchy, krótki",
           tlum="wielu naraz", pajeczyca="wyniosła dama z anime: wysoki, teatralny śmiech „ohohoho”", tata="ciepły królewski bas, który nagle pęka ze wzruszenia")

# Siła podwaja się 22 razy: 2 × 2^22 = 8 388 608 > 8 000 000. Klatka, od której widać kolejną potęgę dwójki
LICZNIK = [(k, 2 ** (i + 1)) for i, k in enumerate((592, 600, 612, 624, 636, 642, 648, 654, 660, 666, 672, 678, 684, 690, 693, 696, 699, 702, 706, 711, 717, 726, 738))]
WYMAGA = 8000000  # DEFENSE pajęczycy; strzał BUTTERFLY EFFECT w grze ma szansę 1 IN 8M
REKAWICE = [816 + 6 * i for i in range(8)]
ZAJETE, WOLNE = ("pisklak", "kotek", "goryl", "golab", "mama", "tata", "pajeczyca"), 4  # 7 + 4 = drużyna jedenastu
WARSTWY = {}
ZASTEPCY = dict(pajeczyca="pajak", tata="pingwin")  # zanim obsada zrobi modele
CISZA = [(241, 246, "pajęczyca złapała piłkę"), (324, 327, "przed „miau”"), (551, 556, "po „pof”"), (586, 591, "przed machnięciem"), (878, 887, "bezruch przed golem")]
STOI = [(180, 216), (240, 247), (286, 300), (324, 336), (408, 420), (550, 556), (580, 592), (876, 888), (1152, 1182)]
OKLADKA = dict(numer="EPISODE 2", wiersze=["ONE TINY", "FLAP"], jp="小さな羽ばたき")


def gdzie(f):  # klatka filmu → (scena, klatka sceny)
    for k, s in SCENY.items():
        if s["od"] <= f < s["do"]:
            return k, f - s["od"]
    return KOLEJ[-1], SCENY[KOLEJ[-1]]["n"] - 1


ZD = {n: f for f, n, _ in ZDARZENIA}
if __name__ == "__main__":
    k = 0
    for i, s in SCENY.items():
        assert s["od"] == k, i
        k = s["do"]
    assert k == N and len(ZD) == len(ZDARZENIA) and [z[0] for z in ZDARZENIA] == sorted(z[0] for z in ZDARZENIA)
    assert len(LICZNIK) == 23 and LICZNIK[-1][1] == 8388608 > WYMAGA
    for g in GLOSY:
        assert 0 <= g["od"] < g["do"] <= N, g["id"]
    print("razem %.1f s, scen %d, ujęć %d, kwestii %d" % (N / KL, len(SCENY), sum(len(s["ujecia"]) for s in SCENY.values()), len(GLOSY)))
