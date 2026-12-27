# -*- coding: utf-8 -*-
"""Plan filmu anime (TikTok, pion 1080 × 1920, 30 kl./s): sceny, chwile uderzeń i kwestie. Jedyne miejsce z czasem: czytają to eksport, Blender, napisy i dźwięk.
Uderzenie muzyki = 12 klatek (150 na minutę), takt = 48. Klatki w ZDARZENIA i GLOSY są klatkami FILMU; klatka sceny = klatka filmu − SCENY[id]["od"]. Opis fabuły: SCENARIUSZ.md."""
KL, UD, TAKT, N = 30, 12, 48, 1200
ROZMIAR = (1080, 1920)

# id: od, do (klatki filmu), światło (zestaw w obraz_blender.py), ujęcia (cięcia: klatki sceny, od których zaczyna się nowe ujęcie)
SCENY = {
    "pustkowie": dict(od=0, do=48, swiatlo="zloty", ujecia=[0]),
    "oczy": dict(od=48, do=72, swiatlo="zloty", ujecia=[0]),
    "porwanie": dict(od=72, do=132, swiatlo="groza", ujecia=[0, 36]),
    "dwa": dict(od=132, do=228, swiatlo="noc", ujecia=[0, 36, 72]),
    "kotek": dict(od=228, do=312, swiatlo="zorza", ujecia=[0, 24, 60]),
    "tytul": dict(od=312, do=348, swiatlo=None, ujecia=[0]),  # sama grafika 2D (nakladki.py)
    "pudlo": dict(od=348, do=420, swiatlo="noc", ujecia=[0, 24, 48, 60]),
    "trening": dict(od=420, do=564, swiatlo="trening", ujecia=[0, 48, 72, 96, 120]),
    "golab": dict(od=564, do=600, swiatlo="tunel", ujecia=[0, 18]),
    "runda2": dict(od=600, do=636, swiatlo="burza", ujecia=[0]),
    "technika": dict(od=636, do=756, swiatlo="mrok", ujecia=[0, 30, 60, 96, 106]),
    "starcie": dict(od=756, do=876, swiatlo="fiolet", ujecia=[0, 24, 60, 84, 108]),
    "gol": dict(od=876, do=936, swiatlo="fiolet", ujecia=[0, 12, 36]),
    "mama": dict(od=936, do=1032, swiatlo="swit", ujecia=[0, 24, 42, 78]),
    "wszyscy": dict(od=1032, do=1080, swiatlo="dzien", ujecia=[0]),
    "kawaii": dict(od=1080, do=1128, swiatlo="pastel", ujecia=[0, 24]),
    "tata": dict(od=1128, do=1200, swiatlo="swit", ujecia=[0, 30]),
}
KOLEJ = list(SCENY)
for _k, _s in SCENY.items():
    _s["n"] = _s["do"] - _s["od"]


class _Sceny(dict):  # obrazy spoza filmu: SCENY["okladka"] działa, ale na liście scen ich nie ma, więc napisy, dźwięk i kontrola o nich nie wiedzą
    def __missing__(self, n):
        return {"okladka": dict(od=0, do=1, n=1, swiatlo="fiolet", ujecia=[0])}[n]


SCENY = _Sceny(SCENY)

# (klatka filmu, nazwa, co dokładnie dzieje się w TEJ klatce): sceny muszą w nią trafić, dźwięk i napisy na nią liczą
ZDARZENIA = [
    (0, "wiatr", "cisza, wiatr; pingwin stawia kroki co 6 klatek: 0, 6, 12 …"),
    (48, "ciecie_oczy", "zbliżenie na oczy pingwina"),
    (72, "BUM_goryl", "goryl w kadrze, pierwszy wielki huk filmu; ziemia się trzęsie"),
    (84, "oczy_goryla", "oczy goryla zapalają się na czerwono"),
    (108, "kapsula", "zbliżenie na kapsułę: mama puka w szybę w klatkach 110, 114, 118"),
    (132, "ciecie_dwa", "pingwin z piłką u stóp goryla; tup tup tup w 138, 142, 146, 150"),
    (156, "kopniecie_pingwina", "maleńkie „pof”, piłka toczy się na stud i staje w 166"),
    (168, "nachyla", "wielka gęba goryla zjeżdża do pingwina"),
    (178, "sila_2", "wyskakuje KICK POWER 2; goryl śmieje się w 188–202"),
    (204, "pstryk", "goryl pstryka palcem, pingwin leci jako śnieżka"),
    (222, "buch", "ląduje buzią w śniegu"),
    (240, "tup", "wielka łapa kotka staje w śniegu obok pingwina"),
    (264, "pat", "łapa kotka na głowie pingwina"),
    (280, "szalik", "kotek owija pingwina kawałkiem swojego szalika"),
    (288, "podmuch", "kotek staje przed pingwinem, uderza wiatr, szalik strzela w bok"),
    (312, "TYTUL", "plansza odcinka"),
    (366, "kopniecie_1", "zwykły strzał kotka z całej siły"),
    (378, "zlapal", "goryl łapie piłkę JEDNYM palcem, wszystko staje"),
    (396, "dmuch", "goryl dmucha"),
    (406, "lup", "kotek wbija się plecami w zaspę"),
    (408, "bruh", "kot z trybun z miną „serio?”"),
    (420, "TRENING", "wchodzi pełna muzyka; uderzenia piłki kotka co 12 klatek: 426, 438, 450, 462"),
    (468, "pustynia", "ciągnie kamiennego sfinksa; kroki co 6 klatek"),
    (492, "wulkan", "przebija piłką lecące skały: 498, 510"),
    (516, "kosmos", "kopie meteor w planetę: 528"),
    (540, "zasnal", "muzyka cichnie, kotek śpi oparty o piłkę; pingwin przykrywa go szalikiem w 552; licznik staje na 999"),
    (564, "golab", "gołąb-trener idzie na kamerę: kroki 564, 573"),
    (588, "notatnik", "rzucony notatnik otwiera się, bije z niego fiolet"),
    (600, "RUNDA2", "dwie pary oczu, po przekątnej"),
    (640, "czerwona", "zapala się czerwony kłębek"),
    (670, "niebieska", "zapala się niebieski kłębek"),
    (714, "razem", "kłębki stykają się i robi się fioletowa galaktyka"),
    (732, "cisza", "zupełna cisza, zbliżenie na pyszczek"),
    (738, "miau", "szeptem"),
    (744, "FIOLET", "największy huk filmu: strzał"),
    (780, "zderzenie", "goryl łapie kulę w obie ręce; TAP TAP TAP!!! do 816"),
    (816, "brakuje_1", "kula staje, goryl się uśmiecha"),
    (840, "bieg_pingwina", "pingwin biegnie: tupot co 3 klatki"),
    (864, "plus_2", "pingwin kopie wielką kulę: maleńkie „pof”, potem cisza do 888"),
    (876, "dwa_oczy", "999 → 1001; źrenice goryla robią się jak kropki"),
    (888, "WYBUCH", "goryl wylatuje przez siatkę w niebo"),
    (912, "gwiazdka", "goryl zamienia się w gwiazdkę na niebie: ding"),
    (948, "puf", "kapsuła ląduje w śniegu; pęka w 954 i 957"),
    (960, "otwarta", "kapsuła się otwiera, światło"),
    (984, "przytulenie", "pingwin wpada mamie w objęcia"),
    (1032, "WSZYSCY", "pękają wszystkie kapsuły, zwierzaki wyskakują do kamery"),
    (1044, "LOGO", "tytuł gry uderza w kadr; COMING SOON ON ROBLOX w 1056"),
    (1080, "KAWAII", "pastelowe zakończenie: goryl w słodkiej pozie; pozy co 12 klatek"),
    (1128, "ciecie_tata", "pingwin z mamą; pytanie w 1134"),
    (1158, "cien", "na drugiej górze zapalają się czerwone oczy; TO BE CONTINUED"),
    (1199, "petla", "ostatnia klatka przechodzi w klatkę 0: ta sama muzyka, ten sam wiatr"),
]

# kwestie: głos po japońsku, napis po angielsku. do: najpóźniejszy koniec głosu
GLOSY = [
    dict(id="g01", od=3, do=48, kto="narrator", jp="誰もが、迷子だと思っていた。", rom="Dare mo ga, maigo da to omotte ita.", en="EVERYONE THOUGHT HE WAS LOST."),
    dict(id="g02", od=52, do=72, kto="narrator", jp="違う。", rom="Chigau.", en="HE WASN'T."),
    dict(id="g03", od=78, do=132, kto="narrator", jp="ゴリラが、ママをさらったのだ。", rom="Gorira ga, mama o saratta no da.", en="A GORILLA STOLE HIS MOM."),
    dict(id="g04", od=170, do=204, kto="goryl", jp="パワー、ツー？！", rom="Pawā, tsū?!", en="POWER… 2?!", smiech="ガッハッハ！"),
    dict(id="g05", od=268, do=308, kto="kotek", jp="あとは、俺に任せろ。", rom="Ato wa, ore ni makasero.", en="I'LL TAKE IT FROM HERE."),
    dict(id="g06", od=314, do=346, kto="narrator", jp="第一話！", rom="Dai ichi wa!", en=None),
    dict(id="g07", od=382, do=396, kto="goryl", jp="弱い。", rom="Yowai.", en="WEAK."),
    dict(id="g08", od=424, do=468, kto="kotek", jp="本気なのは、俺だけか。", rom="Honki na no wa, ore dake ka.", en="IN THIS TOWN, NOBODY IS LOCKED IN EXCEPT ME."),
    dict(id="g09", od=590, do=600, kto="golab", jp="使え。", rom="Tsukae.", en="USE IT."),
    dict(id="g10", od=640, do=666, kto="kotek", jp="赤い毛糸。", rom="Akai keito.", en="RED YARN…"),
    dict(id="g11", od=670, do=696, kto="kotek", jp="青い毛糸。", rom="Aoi keito.", en="BLUE YARN…"),
    dict(id="g12", od=700, do=730, kto="kotek", jp="ふたつ、合わせて。", rom="Futatsu, awasete.", en="TOGETHER…"),
    dict(id="g13", od=736, do=744, kto="kotek", jp="ニャー。", rom="Nyā.", en="…MEOW."),
    dict(id="g14", od=818, do=840, kto="goryl", jp="1、足りない！", rom="Ichi, tarinai!", en="1 SHORT!"),
    dict(id="g15", od=858, do=868, kto="pingwin", jp="えいっ！", rom="Ei!", en=None),
    dict(id="g16", od=877, do=888, kto="goryl", jp="…ツー？", rom="…Tsū?", en="…2?"),
    dict(id="g17", od=896, do=936, kto="tlum", jp="ゴーール！", rom="Gōōru!", en=None),
    dict(id="g18", od=968, do=1000, kto="pingwin", jp="ママーっ！", rom="Mamā!", en="MOM!"),
    dict(id="g19", od=1134, do=1158, kto="pingwin", jp="…パパは？", rom="…Papa wa?", en="…WHERE'S DAD?"),
]
KTO = dict(narrator="niski, spokojny, poważny", kotek="młody, chłodny, pewny siebie", goryl="bardzo niski, chrapliwy, drwiący", pingwin="maleńki, piskliwy", golab="suchy, krótki", tlum="wielu naraz")

LICZNIK = [(420, 100), (468, 250), (492, 480), (516, 760), (540, 990), (552, 999)]  # KICK POWER w treningu, między kluczami rośnie
WYMAGA = 1000  # DEFENSE goryla; 999 + 2 pingwina = 1001
WARSTWY = {"runda2g": "runda2"}  # druga warstwa kadru: oczy goryla nad oczami kotka
CISZA = [(166, 168, "po maleńkim kopnięciu"), (380, 382, "goryl złapał piłkę"), (732, 737, "przed „miau”"), (868, 875, "po „pof”")]  # tu ma być cicho (kontrola.py); 877–888 mówi goryl („…2?”), więc tam ciszy nie ma
STOI = [(100, 108), (160, 168), (380, 396), (408, 420), (732, 744), (866, 888)]  # tu obraz ma prawie stać
OKLADKA = dict(numer="EPISODE 1", wiersze=["WHERE THE PENGUIN", "WAS GOING"], jp="ペンギンの行き先")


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
    assert k == N
    print("razem %.1f s, scen %d, ujęć %d" % (N / KL, len(SCENY), sum(len(s["ujecia"]) for s in SCENY.values())))
