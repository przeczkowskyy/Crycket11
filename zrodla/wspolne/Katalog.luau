-- Wszystko, co można kupić, wylosować i pokonać. `id` są stałe (używają ich modele, grafiki i zapis gracza); liczby stroi balans.
-- Kolejność butów, bramek i zwierzaków to kolejność w sklepach i w plecaku. Ikony rysuje narzedzia/mix/ui.py, które ma własne listy tych samych `id`.
local RGB = Color3.fromRGB
local K = {}

-- karty w sklepach: co trzy przedmioty inny kolor
K.KOLORY = { "Green", "Blue", "Pink", "Gold" }

-- szybkosc: dodatek w procentach; sila: mnożnik siły kopnięcia (1 = bez zmian)
-- Od but13 szybkość rośnie już tylko o 5 punktów, a siła coraz mocniej: +110% to 35,7 studa na sekundę, a powyżej tego kotek przestaje być sterowny i obrońcy go nie dogonią
-- Od but19 szybkość rośnie po jednym punkcie (razem do +116%, 36,7 studa): te buty kupuje się dla siły, każde dają jej co najmniej o 15% więcej od poprzednich
-- Od but24 szybkość stoi: +116% to sufit, pod który strojeni są obrońcy (klient/Obroncy). Nowe buty dają samą siłę, a o tym, które są lepsze, rozstrzyga kolejność na tej liście
K.BUTY = {
	{ id = "but01", nazwa = "Canvas Kicks", cena = 100, szybkosc = 5, sila = 1 },
	{ id = "but02", nazwa = "Leaf Cleats", cena = 500, szybkosc = 10, sila = 1 },
	{ id = "but03", nazwa = "Puddle Boots", cena = 3000, szybkosc = 15, sila = 1 },
	{ id = "but04", nazwa = "Sky Runners", cena = 10000, szybkosc = 21, sila = 1.05 },
	{ id = "but05", nazwa = "Frost Spikes", cena = 40000, szybkosc = 27, sila = 1.10 },
	{ id = "but06", nazwa = "Wave Riders", cena = 900000, szybkosc = 33, sila = 1.15 },
	{ id = "but07", nazwa = "Icing Kicks", cena = 2.2e6, szybkosc = 40, sila = 1.22 },
	{ id = "but08", nazwa = "Bubble Boosters", cena = 4.5e6, szybkosc = 47, sila = 1.30 },
	{ id = "but09", nazwa = "Royal Paws", cena = 4.5e8, szybkosc = 54, sila = 1.40 },
	{ id = "but10", nazwa = "Bolt Strikers", cena = 1e9, szybkosc = 62, sila = 1.55 },
	{ id = "but11", nazwa = "Lava Stompers", cena = 2e10, szybkosc = 71, sila = 1.75 },
	{ id = "but12", nazwa = "Angel Wings", cena = 1.4e11, szybkosc = 80, sila = 2 },
	{ id = "but13", nazwa = "Coral Cleats", cena = 8e11, szybkosc = 85, sila = 2.3 },
	{ id = "but14", nazwa = "Shark Fins", cena = 3.5e12, szybkosc = 90, sila = 2.7 },
	{ id = "but15", nazwa = "Obsidian Claws", cena = 9e12, szybkosc = 95, sila = 3.2 },
	{ id = "but16", nazwa = "Dragon Burners", cena = 1.5e13, szybkosc = 100, sila = 3.8 },
	{ id = "but17", nazwa = "Moon Walkers", cena = 1e14, szybkosc = 105, sila = 4.5 },
	{ id = "but18", nazwa = "Galaxy Rockets", cena = 4.5e14, szybkosc = 110, sila = 5.5 },
	{ id = "but19", nazwa = "Glacier Grips", cena = 1.8e15, szybkosc = 111, sila = 6.5 },
	{ id = "but20", nazwa = "Aurora Skates", cena = 9e15, szybkosc = 112, sila = 7.8 },
	{ id = "but21", nazwa = "Neon Runners", cena = 1.2e16, szybkosc = 113, sila = 9.4 },
	{ id = "but22", nazwa = "Hover Kicks", cena = 7.5e16, szybkosc = 114, sila = 11 },
	{ id = "but23", nazwa = "Laurel Wings", cena = 1.8e17, szybkosc = 115, sila = 13 },
	{ id = "but24", nazwa = "Olympus Striders", cena = 4.5e17, szybkosc = 116, sila = 16 },
	{ id = "but25", nazwa = "Ghost Slippers", cena = 2.2e18, szybkosc = 116, sila = 19 },
	{ id = "but26", nazwa = "Pumpkin Stompers", cena = 4e18, szybkosc = 116, sila = 22 },
	{ id = "but27", nazwa = "Sakura Sandals", cena = 1.8e19, szybkosc = 116, sila = 26 },
	{ id = "but28", nazwa = "Dragon Claws", cena = 4.5e19, szybkosc = 116, sila = 30 },
}
-- kop: ile siły daje jedno kopnięcie treningowe
K.BRAMKI = {
	{ id = "bramka01", nazwa = "Stick Goal", cena = 0, kop = 1 },
	{ id = "bramka02", nazwa = "Cardboard Goal", cena = 250, kop = 2 },
	{ id = "bramka03", nazwa = "Training Goal", cena = 750, kop = 4 },
	{ id = "bramka04", nazwa = "Neon Street Goal", cena = 5000, kop = 10 },
	{ id = "bramka05", nazwa = "Ice Goal", cena = 20000, kop = 25 },
	{ id = "bramka06", nazwa = "Pirate Goal", cena = 250000, kop = 60 },
	{ id = "bramka07", nazwa = "Candy Goal", cena = 3e6, kop = 160 },
	{ id = "bramka08", nazwa = "Royal Goal", cena = 6e6, kop = 450 },
	{ id = "bramka09", nazwa = "Dragon Goal", cena = 6.5e8, kop = 1200 },
	{ id = "bramka10", nazwa = "Shell Goal", cena = 1.2e10, kop = 3500 },
	{ id = "bramka11", nazwa = "Trident Goal", cena = 7e10, kop = 9000 },
	{ id = "bramka12", nazwa = "Magma Goal", cena = 1.8e11, kop = 25000 },
	{ id = "bramka13", nazwa = "Obsidian Goal", cena = 2.5e12, kop = 70000 },
	{ id = "bramka14", nazwa = "Satellite Goal", cena = 6e12, kop = 200000 },
	{ id = "bramka15", nazwa = "Galaxy Goal", cena = 1.2e13, kop = 600000 },
	{ id = "bramka16", nazwa = "Igloo Goal", cena = 5e13, kop = 1.8e6 },
	{ id = "bramka17", nazwa = "Aurora Goal", cena = 3e14, kop = 5e6 },
	{ id = "bramka18", nazwa = "Arcade Goal", cena = 6.5e14, kop = 1.4e7 },
	{ id = "bramka19", nazwa = "Hologram Goal", cena = 4e15, kop = 3.8e7 },
	{ id = "bramka20", nazwa = "Marble Goal", cena = 2.5e16, kop = 1e8 },
	{ id = "bramka21", nazwa = "Thunder Goal", cena = 3.5e16, kop = 2.5e8 },
	{ id = "bramka22", nazwa = "Graveyard Goal", cena = 9e16, kop = 4.5e8 },
	{ id = "bramka23", nazwa = "Pumpkin Goal", cena = 1e18, kop = 8e8 },
	{ id = "bramka24", nazwa = "Lantern Goal", cena = 1e19, kop = 1.6e9 },
	{ id = "bramka25", nazwa = "Jade Dragon Goal", cena = 2.5e19, kop = 3e9 },
}

-- Rzadkości od najzwyklejszej. Im dalsza kraina (STREFY.start) albo notatnik (NOTATNIKI.start), tym wyżej na tej drabinie zaczyna się to, co z nich wypada: COMMON jest tylko na początku gry, a SECRET zawsze na szczycie.
-- Pola dopisuje pętla: id, nr (miejsce 1–14) i moc 1–8, czyli jak wielkie widowisko należy się tej rzadkości tam, gdzie nie ma krainy ani notatnika (trybuny, obręcz przycisku, Royal Orb).
-- kolor: napisy i kafelki; kolor2: od PRIMAL w górę druga barwa, bo jednolitych, które dziecko odróżni, już nie ma
K.DRABINA = { "common", "uncommon", "rare", "epic", "legendary", "mythic", "divine", "primal", "astral", "ascended", "eternal", "godly", "omega", "secret" }
K.RZADKOSCI = {
	common = { nazwa = "COMMON", kolor = RGB(186, 190, 202) },
	uncommon = { nazwa = "UNCOMMON", kolor = RGB(110, 226, 120) },
	rare = { nazwa = "RARE", kolor = RGB(84, 176, 255) },
	epic = { nazwa = "EPIC", kolor = RGB(178, 96, 255) },
	legendary = { nazwa = "LEGENDARY", kolor = RGB(255, 200, 60) },
	mythic = { nazwa = "MYTHIC", kolor = RGB(255, 70, 110) },
	divine = { nazwa = "DIVINE", kolor = RGB(120, 255, 236) },
	primal = { nazwa = "PRIMAL", kolor = RGB(255, 138, 46), kolor2 = RGB(126, 214, 70) },
	astral = { nazwa = "ASTRAL", kolor = RGB(255, 126, 236), kolor2 = RGB(126, 92, 255) },
	ascended = { nazwa = "ASCENDED", kolor = RGB(206, 240, 255), kolor2 = RGB(92, 186, 255) },
	eternal = { nazwa = "ETERNAL", kolor = RGB(104, 118, 255), kolor2 = RGB(120, 255, 214) },
	godly = { nazwa = "GODLY", kolor = RGB(255, 214, 70), kolor2 = RGB(255, 255, 235) },
	omega = { nazwa = "OMEGA", kolor = RGB(255, 52, 52), kolor2 = RGB(255, 170, 40) },
	secret = { nazwa = "SECRET", kolor = RGB(255, 244, 214) }, -- w grze czerń ze złotem i bielą; `kolor` to jasna barwa do napisów
	-- nad drabiną: najrzadsze wydania zwykłych zwierzaków (klasa 8). SECRET zostaje dla prawdziwych sekretnych (Paweł 30.12.2026); od: ile razy rzadszy od progu klasy 8 swojej krainy
	immortal = { nazwa = "IMMORTAL", kolor = RGB(64, 232, 136), kolor2 = RGB(255, 214, 70), od = 1 },
	supreme = { nazwa = "SUPREME", kolor = RGB(255, 84, 168), kolor2 = RGB(96, 236, 255), od = 10 },
	limitless = { nazwa = "LIMITLESS", kolor = RGB(255, 250, 255), kolor2 = RGB(255, 136, 226), od = 100 },
	hero = { nazwa = "HERO", kolor = RGB(232, 40, 56), kolor2 = RGB(255, 208, 72) }, -- bohaterowie filmu (K.BOHATEROWIE): czerwień szalika i złoto. Nie stoi na drabinie, bo to nie traf szczęścia, tylko nagroda za gole
	club = { nazwa = "CLUB", kolor = RGB(150, 84, 255), kolor2 = RGB(255, 208, 64) }, -- zwierzak klubowy (K.KLUB): fiolet i złoto jak jego koszulka, baner i karta w sklepie. Poza drabiną, bo to prezent za dołączenie do grupy
	premium = { nazwa = "PREMIUM", kolor = RGB(255, 206, 64), kolor2 = RGB(255, 92, 122) }, -- strzał kupowany wprost w sklepie za Robux (K.SKILLE, pole `premium`): złoto i róż opuszek łapy. Też poza drabiną: nigdy nie wypada z losowania
}
for nr, id in K.DRABINA do
	local r = K.RZADKOSCI[id]
	r.id, r.nr, r.moc = id, nr, if id == "secret" then 8 else math.min(nr, 7)
end
K.RZADKOSCI.hero.id, K.RZADKOSCI.hero.nr, K.RZADKOSCI.hero.moc = "hero", #K.DRABINA + 1, 8 -- numer za drabiną, a widowisko jak przy SECRET
K.RZADKOSCI.club.id, K.RZADKOSCI.club.nr, K.RZADKOSCI.club.moc = "club", #K.DRABINA + 2, 5
K.RZADKOSCI.premium.id, K.RZADKOSCI.premium.nr, K.RZADKOSCI.premium.moc = "premium", #K.DRABINA + 3, 8
K.NAD = { "immortal", "supreme", "limitless" } -- od najczęstszej; żaden strzał ani notatnik ich nie ma
for i, id in K.NAD do
	local r = K.RZADKOSCI[id]
	r.id, r.nr, r.moc = id, #K.DRABINA + 3 + i, 8
end
-- KLASA zwierzaka (pole `klasa`, Wzory.klasa) to szczebel 1–8 w jego własnej krainie: 1 najzwyklejszy, 2, 4, 5, 6 kolejne gatunki, 3, 7 i 8 tylko lepszy wariant albo wielkość. Od klasy zależy długość i rozmach otwierania kapsuły,
-- a nazwa i barwa rzadkości to klasa przesunięta o `start` krainy (Wzory.rzadkosc). Szanse i zarobki od nazwy nie zależą.
-- Klasy 3 żaden zwierzak nie ma z rodzaju: dostaje ją ten, kto jest co najmniej K.RARE razy rzadszy od zwykłego zwierzaka klasy 2 swojej krainy
K.RARE = 3
K.MYTHIC = 30 -- w krainie bez zwierzaka klasy 6 ma ją ten, kto jest tyle razy rzadszy od jej zwykłego zwierzaka klasy 5
-- Dwie najwyższe klasy (7: K.DIVINE, 8: K.SECRET) nie mają własnych gatunków: dostaje je zwierzak tyle razy rzadszy od progu klasy 6 swojej krainy. Od czwartej krainy klasa 7 pada raz na 5–14 tysięcy goli, SECRET raz na 35–90 tysięcy.
K.DIVINE, K.SECRET = 800, 6000
-- W starszych krainach oba progi są jeszcze tyle razy wyższe: nowe strzały mają tak duże szczęście, że bez tego weteran zbierałby SECRET na łące dużo łatwiej niż w ostatniej krainie.
-- Z Solar Chariot ma je tam raz na 1,5–2,5 (klasa 7) i 10–17 (SECRET) tysięcy goli; nowy gracz strzela w tych krainach za mało, żeby to zauważyć
K.WYZEJ = { trawa = 2, pustynia = 2, candy = 2, ocean = 2.5, wulkan = 2 }
-- szczescie: mnożnik szczęścia; sila: dodaje się do siły kopnięcia. id = folder w Pojedynek/Ataki
-- szansa: N z napisu „1 IN N” po otwarciu notatnika, tym większe, im rzadszy skill (Paweł 27.12.2026), zawsze to samo dla tego samego skilla. Tak jak u zwierzaków jest to szansa BAZOWA, przy szczęściu ×1;
-- notatnik dodaje swoje szczęście S (K.NOTATNIKI.szczescie, „SKILL LUCK” w sklepie), więc skill wypada z niego co najmniej z szansą S / N. Prawdziwe procenty są w `szanse` i pokazuje je sklep; zgodności pilnują testy
-- Kolejność od najsłabszego: każdy następny jest lepszy i w szczęściu, i w sile, a jego rzadkość nigdy nie jest niższa od poprzednich: lepsza nazwa to zawsze lepszy strzał. Jak długo wspina się losowanie, zależy od notatnika (Wzory.klasaSkilla).
-- Każdy skill z notatników 4–6 jest lepszy od wszystkich z 1–3: nowy strzał zawsze cieszy, także po Inkborn Dragon.
-- Pięć sekretnych stoi na końcu, chociaż pierwszy wypada już z siódmego notatnika: każdy ma większe szczęście niż najlepszy zwykły (Twin Dragons), więc kto trafi raz na 10 000, nie zamieni go na zwykły strzał z następnego notatnika.
-- Siłę mają za to ze swojego notatnika (nie słabszą niż zwykłe z niego i z następnego): Abyss Breaker i Silent Lotus wystarczają na NEON CITY, Genesis Paw na SKY OLYMPUS, Infinite Dream na HAUNTED HOLLOW, Final Chapter na DRAGON SHRINE. Większa siła pozwalałaby przeskakiwać krainy.
-- Każda siła tu i w STREFY jest poniżej 2^53 (9Qa): do tej granicy porównanie przy golu jest co do jedności
-- premium: strzał kupowany wprost za Robux (Oferta.PRZEPUSTKI, pole `skill`), bez losowania i bez `szansa`. Stoi za wszystkimi, ale nie należy do tej kolejności ani do żadnego kompletu. Jego szczescie i sila to najmniej, ile może mieć;
-- prawdziwe liczby idą za graczem (Wzory.strzal): szczęście jak najlepszy zdobyty strzał, nigdy większe, a siła K.PREMIUM razy większa
-- gole: strzał za tyle goli (K.NAGRODY), pewny i jeden na gracza, też bez notatnika i bez `szansa`. Liczby idą za graczem tak jak u premium, ale bez żadnej premii: jest dokładnie tak dobry, jak najlepsze strzały z notatników, więc nie zmienia tempa gry
K.PREMIUM = 1.5
-- POWTÓRKI (Paweł 29.12.2026): ten sam strzał z notatnika drugi raz łączy się z pierwszym i dostaje +1. Każdy plus to tyle szczęścia i siły więcej, licząc od liczb z katalogu; ponad `maks` już nic nie dochodzi
K.POWTORKI = { szczescie = 0.03, sila = 0.05, maks = 10 }
K.SKILLE = {
	{ id = "zwykly", nazwa = "Plain Kick", rzadkosc = "common", szczescie = 1, sila = 0, zawsze = true },
	{ id = "dzwiek", nazwa = "Sonic Fracture", rzadkosc = "common", szansa = 2, szczescie = 1.5, sila = 30 },
	{ id = "klebek", nazwa = "Galaxy Yarn", rzadkosc = "uncommon", szansa = 4, szczescie = 2, sila = 150 },
	{ id = "czas", nazwa = "Zero Hour", rzadkosc = "rare", szansa = 37, szczescie = 3, sila = 800 },
	{ id = "zycia", nazwa = "Nine Lives", rzadkosc = "epic", szansa = 357, szczescie = 5, sila = 3000 },
	{ id = "smok", nazwa = "Inkborn Dragon", rzadkosc = "legendary", szansa = 5000, szczescie = 10, sila = 20000 },
	{ id = "lod", nazwa = "Frost Comet", rzadkosc = "legendary", szansa = 8000, szczescie = 12, sila = 200000 },
	{ id = "grom", nazwa = "Thunder Pounce", rzadkosc = "mythic", szansa = 14000, szczescie = 15, sila = 1e6 },
	{ id = "rozdymka", nazwa = "Pufferfish Panic", rzadkosc = "mythic", szansa = 32000, szczescie = 17, sila = 2.5e6 },
	{ id = "pryzmat", nazwa = "Prism Overdrive", rzadkosc = "mythic", szansa = 50000, szczescie = 20, sila = 5e6 },
	{ id = "mlot", nazwa = "Magma Hammer", rzadkosc = "mythic", szansa = 500000, szczescie = 23, sila = 2e7 },
	{ id = "ufo", nazwa = "UFO Invasion", rzadkosc = "divine", szansa = 1e6, szczescie = 26, sila = 4.5e7 },
	{ id = "feniks", nazwa = "Phoenix Flare", rzadkosc = "divine", szansa = 2e6, szczescie = 30, sila = 1e8 },
	{ id = "planety", nazwa = "Saturn Slingshot", rzadkosc = "primal", szansa = 3e6, szczescie = 38, sila = 4e8 },
	{ id = "skrzydla", nazwa = "Butterfly Effect", rzadkosc = "primal", szansa = 8e6, szczescie = 45, sila = 5e8 },
	{ id = "lew", nazwa = "Supernova Lion", rzadkosc = "primal", szansa = 3e7, szczescie = 60, sila = 2e9 },
	{ id = "kraken", nazwa = "Kraken Crush", rzadkosc = "primal", szansa = 5e7, szczescie = 66, sila = 6e9 },
	{ id = "wir", nazwa = "Typhoon Drill", rzadkosc = "primal", szansa = 1e8, szczescie = 73, sila = 1.5e10 },
	{ id = "cien", nazwa = "Shadow Swarm", rzadkosc = "astral", szansa = 2e8, szczescie = 81, sila = 5e10 },
	{ id = "pixel", nazwa = "Glitch Break", rzadkosc = "astral", szansa = 3e8, szczescie = 90, sila = 1.5e11 },
	{ id = "pociag", nazwa = "Bullet Express", rzadkosc = "ascended", szansa = 5e8, szczescie = 102, sila = 5e11 },
	{ id = "mech", nazwa = "Mecha Meow", rzadkosc = "ascended", szansa = 8e8, szczescie = 115, sila = 1.5e12 },
	{ id = "ksiezyc", nazwa = "Moonfall Howl", rzadkosc = "ascended", szansa = 1e9, szczescie = 135, sila = 5e12 },
	{ id = "rydwan", nazwa = "Solar Chariot", rzadkosc = "eternal", szansa = 2e9, szczescie = 160, sila = 2e13 },
	{ id = "karty", nazwa = "Joker's Trick", rzadkosc = "eternal", szansa = 4e9, szczescie = 175, sila = 3.5e13 },
	{ id = "lustro", nazwa = "Mirror Maze", rzadkosc = "eternal", szansa = 6e9, szczescie = 190, sila = 6e13 },
	{ id = "szachy", nazwa = "Royal Checkmate", rzadkosc = "godly", szansa = 1e10, szczescie = 205, sila = 1e14 },
	{ id = "poludnie", nazwa = "High Noon", rzadkosc = "godly", szansa = 1.5e10, szczescie = 225, sila = 2e14 },
	{ id = "duchy", nazwa = "Phantom Parade", rzadkosc = "godly", szansa = 2.5e10, szczescie = 245, sila = 4e14 },
	{ id = "smoki", nazwa = "Twin Dragons", rzadkosc = "omega", szansa = 5e10, szczescie = 270, sila = 8e14 },
	{ id = "otchlan", nazwa = "Abyss Breaker", rzadkosc = "secret", szansa = 1e11, szczescie = 300, sila = 5e13 },
	{ id = "lotos", nazwa = "Silent Lotus", rzadkosc = "secret", szansa = 2.5e11, szczescie = 340, sila = 1e14 },
	{ id = "geneza", nazwa = "Genesis Paw", rzadkosc = "secret", szansa = 6e11, szczescie = 400, sila = 2.5e14 },
	{ id = "sen", nazwa = "Infinite Dream", rzadkosc = "secret", szansa = 7e12, szczescie = 470, sila = 2e15 },
	{ id = "final", nazwa = "Final Chapter", rzadkosc = "secret", szansa = 2e13, szczescie = 560, sila = 9e15 },
	{ id = "bracia", nazwa = "Red Thread", rzadkosc = "hero", szczescie = 1, sila = 30, gole = 77 },
	{ id = "midas", nazwa = "Midas Paw", rzadkosc = "premium", szczescie = 1, sila = 30, premium = true },
}
-- start: od którego miejsca na drabinie rzadkości zaczyna się wspinaczka przy losowaniu (Wzory.szczebleSkilla); im dalszy notatnik, tym wyżej
-- szczescie: ile razy ten notatnik zwiększa bazową szansę „1 IN N” (K.SKILLE.szansa); dla SECRET i najlepszego zwykłego skilla szansa z tabeli to dokładnie szczescie / N
-- szanse: waga każdego skilla w danym notatniku, razem 100, najwyżej dwa miejsca po przecinku i pięć skilli (tyle mieści karta w sklepie). Każdy notatnik ma jedną nagrodę dużo lepszą od reszty; notatniki od siódmego mają po jednym strzale SECRET, zawsze najmniejsza szansa (0.01 = 1 in 10K)
K.NOTATNIKI = {
	{ id = "notes1", nazwa = "School Notebook", tier = 1, start = 1, cena = 1000, szczescie = 1, szanse = { dzwiek = 72, klebek = 25, czas = 2.7, zycia = 0.28, smok = 0.02 } },
	{ id = "notes2", nazwa = "Leather Notebook", tier = 2, start = 1, cena = 250000, szczescie = 5, szanse = { dzwiek = 20, klebek = 45, czas = 31.4, zycia = 3.5, smok = 0.1 } },
	{ id = "notes3", nazwa = "Ancient Notebook", tier = 3, start = 1, cena = 2.5e7, szczescie = 80, szanse = { klebek = 24, czas = 45, zycia = 26, smok = 4, lod = 1 } },
	{ id = "notes4", nazwa = "Pearl Notebook", tier = 4, start = 2, cena = 1e10, szczescie = 4000, szanse = { lod = 50, grom = 29, rozdymka = 12.5, pryzmat = 8.3, feniks = 0.2 } },
	{ id = "notes5", nazwa = "Molten Notebook", tier = 5, start = 3, cena = 3e11, szczescie = 60000, szanse = { grom = 40, pryzmat = 36, mlot = 12, feniks = 11.25, skrzydla = 0.75 } },
	{ id = "notes6", nazwa = "Cosmic Notebook", tier = 6, start = 4, cena = 4.5e12, szczescie = 3e6, szanse = { pryzmat = 20, ufo = 24, feniks = 32, planety = 14, lew = 10 } },
	{ id = "notes7", nazwa = "Frozen Notebook", tier = 7, start = 4, cena = 2e14, szczescie = 1e7, szanse = { lew = 34.99, kraken = 40, wir = 20, cien = 5, otchlan = 0.01 } },
	{ id = "notes8", nazwa = "Neon Notebook", tier = 8, start = 5, cena = 2.2e15, szczescie = 2.5e7, szanse = { wir = 40, cien = 38, pixel = 17, pociag = 4.99, lotos = 0.01 } },
	{ id = "notes9", nazwa = "Divine Notebook", tier = 9, start = 6, cena = 3e16, szczescie = 6e7, szanse = { pociag = 60, mech = 28, ksiezyc = 9, rydwan = 2.99, geneza = 0.01 } },
	{ id = "notes10", nazwa = "Haunted Notebook", tier = 10, start = 7, cena = 1e18, szczescie = 7e8, szanse = { rydwan = 34.99, karty = 38, lustro = 20, szachy = 7, sen = 0.01 } },
	{ id = "notes11", nazwa = "Dragon Notebook", tier = 11, start = 7, cena = 1.4e19, szczescie = 2e9, szanse = { szachy = 50, poludnie = 32, duchy = 14, smoki = 3.99, final = 0.01 } },
}

-- start: miejsce na drabinie rzadkości (K.DRABINA), które ma tu najzwyklejszy zwierzak: na łące COMMON, w ostatniej krainie DIVINE; najwyżej 7, żeby klasa 7 zmieściła się pod SECRET
-- obrona: folder w Pojedynek/Obrony; maks: największy mnożnik szczęścia; droga: ile studów biegu bez butów ładuje go do pełna (w butach mniej, patrz K.PED)
K.STREFY = {
	{ id = "trawa", nazwa = "MEADOW PITCH", start = 1, sila = 25, obrona = "zwykla", bramkarz = "Rookie Keeper", maks = 3, droga = 220, obroncy = 1 },
	{ id = "pustynia", nazwa = "DESERT ARENA", start = 1, sila = 3000, obrona = "twierdza", bramkarz = "Lucky Fortress", maks = 6, droga = 380, obroncy = 2 },
	{ id = "candy", nazwa = "CANDY STADIUM", start = 2, sila = 140000, obrona = "tytan", bramkarz = "Cardboard Titan", maks = 12, droga = 620, obroncy = 3 },
	{ id = "ocean", nazwa = "CORAL COVE", start = 2, sila = 2.5e6, obrona = "fala", bramkarz = "Tidal Claw", maks = 20, droga = 780, obroncy = 3 },
	{ id = "wulkan", nazwa = "VOLCANO FORGE", start = 3, sila = 7e7, obrona = "paszcza", bramkarz = "Magma Maw", maks = 32, droga = 940, obroncy = 3 },
	{ id = "kosmos", nazwa = "COSMIC ARENA", start = 3, sila = 4.5e9, obrona = "dziura", bramkarz = "Event Horizon", maks = 50, droga = 1100, obroncy = 3 },
	{ id = "lodowiec", nazwa = "AURORA GLACIER", start = 4, sila = 3e11, obrona = "lawina", bramkarz = "Avalanche Yeti", maks = 58, droga = 1250, obroncy = 3 },
	{ id = "miasto", nazwa = "NEON CITY", start = 4, sila = 9e12, obrona = "ronin", bramkarz = "Neon Ronin", maks = 66, droga = 1400, obroncy = 3 },
	{ id = "olimp", nazwa = "SKY OLYMPUS", start = 5, sila = 1.6e14, obrona = "wrota", bramkarz = "Golden Gates", maks = 75, droga = 1550, obroncy = 3 },
	{ id = "widmo", nazwa = "HAUNTED HOLLOW", start = 6, sila = 1.3e15, obrona = "dynia", bramkarz = "Pumpkin Reaper", maks = 82, droga = 1650, obroncy = 3 },
	{ id = "smocza", nazwa = "DRAGON SHRINE", start = 7, sila = 7e15, obrona = "dzwon", bramkarz = "Temple Bellkeeper", maks = 90, droga = 1750, obroncy = 3 },
}

-- klasa: szczebel gatunku w jego krainie (1, 2, 4, 5, 6; opis przy K.RZADKOSCI); szansa: „1 in N” bez szczęścia; dochod: monety na sekundę zwykłego zwierzaka
-- Dalsze krainy liczą się ze szczęściem, z jakim się tam gra (setki i tysiące): klasa 1 wypada przy pełnym wskaźniku tylko ze skillem, z którym się tu wchodzi, klasa 5 mniej więcej raz na 100–150 goli, klasa 6 raz na dwa, trzy tysiące
-- Krainy od lodowca mają te same proporcje co kosmos (klasa 4: 5,6, klasa 5: 100, klasa 6: 2900 razy rzadsza od klasy 2). Dochód z krainy na krainę 8–9 razy większy: najdroższy zwierzak (STELLAR INFINITE Blossom Dragon) daje 9Sx na sekundę, a sprzedaje się za 540Sx, czyli pod sufitem monet (Stan.NAJWIECEJ).
-- Klasa 2 zarabia trochę więcej niż klasa 4 z poprzedniej krainy: inaczej przy szczęściu ze strzału SECRET nowa kraina dawałaby często tyle samo co stara. `dochod` ma jedną, dwie cyfry, bo tylko wtedy największe iloczyny są dokładne
-- Klasa 1 wypada tylko wtedy, gdy klasa 2 ma N większe od szczęścia, z jakim się tu gra: fenek ponad 18 (Zero Hour), chomik ponad 60 (Nine Lives). Klasa 4 musi być przy tym co najmniej 5,6 razy rzadsza
-- od drugiej, bo inaczej BIG klasy 2 od razu ma klasę 4 i trzeci szczebel wspinaczki znika
K.PETY = {
	{ id = "krolik", nazwa = "Clover Bunny", strefa = "trawa", klasa = 1, szansa = 1, dochod = 2 },
	{ id = "kaczka", nazwa = "Striker Duck", strefa = "trawa", klasa = 2, szansa = 6, dochod = 8 },
	{ id = "lis", nazwa = "Winger Fox", strefa = "trawa", klasa = 4, szansa = 60, dochod = 45 },
	{ id = "jelen", nazwa = "Golden Stag", strefa = "trawa", klasa = 5, szansa = 800, dochod = 350 },
	{ id = "jez", nazwa = "Cactus Hedgehog", strefa = "pustynia", klasa = 1, szansa = 1, dochod = 25 },
	{ id = "fenek", nazwa = "Dune Fennec", strefa = "pustynia", klasa = 2, szansa = 21, dochod = 130 },
	{ id = "skarabeusz", nazwa = "Golden Scarab", strefa = "pustynia", klasa = 4, szansa = 120, dochod = 700 },
	{ id = "sfinks", nazwa = "Little Sphinx", strefa = "pustynia", klasa = 5, szansa = 2500, dochod = 6000 },
	{ id = "mis", nazwa = "Gummy Bear", strefa = "candy", klasa = 1, szansa = 1, dochod = 350 },
	{ id = "chomik", nazwa = "Cupcake Hamster", strefa = "candy", klasa = 2, szansa = 66, dochod = 2000 },
	{ id = "owca", nazwa = "Cotton Sheep", strefa = "candy", klasa = 4, szansa = 380, dochod = 20000 },
	{ id = "smoczek", nazwa = "Rainbow Dragon", strefa = "candy", klasa = 5, szansa = 8000, dochod = 180000 },
	{ id = "krab", nazwa = "Coral Crab", strefa = "ocean", klasa = 1, szansa = 1, dochod = 12000 },
	{ id = "foka", nazwa = "Beachball Seal", strefa = "ocean", klasa = 2, szansa = 210, dochod = 45000 },
	{ id = "osmiornica", nazwa = "Pirate Octopus", strefa = "ocean", klasa = 4, szansa = 1200, dochod = 350000 },
	{ id = "rekin", nazwa = "Treasure Shark", strefa = "ocean", klasa = 5, szansa = 35000, dochod = 4e6 },
	{ id = "wieloryb", nazwa = "Sapphire Whale", strefa = "ocean", klasa = 6, szansa = 650000, dochod = 6e7 },
	{ id = "salamandra", nazwa = "Ember Newt", strefa = "wulkan", klasa = 1, szansa = 1, dochod = 200000 },
	{ id = "nietoperz", nazwa = "Cinder Bat", strefa = "wulkan", klasa = 2, szansa = 700, dochod = 800000 },
	{ id = "byk", nazwa = "Magma Bull", strefa = "wulkan", klasa = 4, szansa = 4000, dochod = 6e6 },
	{ id = "feniksik", nazwa = "Phoenix Chick", strefa = "wulkan", klasa = 5, szansa = 110000, dochod = 7e7 },
	{ id = "cerber", nazwa = "Inferno Cerberus", strefa = "wulkan", klasa = 6, szansa = 2.1e6, dochod = 1e9 },
	{ id = "ufoludek", nazwa = "Blobby Alien", strefa = "kosmos", klasa = 1, szansa = 1, dochod = 2.5e6 },
	{ id = "robopies", nazwa = "Robo Pup", strefa = "kosmos", klasa = 2, szansa = 1700, dochod = 1e7 },
	{ id = "meduza", nazwa = "Comet Jelly", strefa = "kosmos", klasa = 4, szansa = 9700, dochod = 8e7 },
	{ id = "jednorozec", nazwa = "Star Unicorn", strefa = "kosmos", klasa = 5, szansa = 170000, dochod = 9e8 },
	{ id = "tygrys", nazwa = "Nebula Tiger", strefa = "kosmos", klasa = 6, szansa = 5e6, dochod = 1.5e10 },
	{ id = "mors", nazwa = "Tusky Walrus", strefa = "lodowiec", klasa = 1, szansa = 1, dochod = 2.5e7 },
	{ id = "sowa", nazwa = "Snowy Owl", strefa = "lodowiec", klasa = 2, szansa = 4800, dochod = 1e8 },
	{ id = "mamut", nazwa = "Woolly Mammoth", strefa = "lodowiec", klasa = 4, szansa = 27000, dochod = 8e8 },
	{ id = "yeti", nazwa = "Baby Yeti", strefa = "lodowiec", klasa = 5, szansa = 480000, dochod = 1e10 },
	{ id = "narwal", nazwa = "Aurora Narwhal", strefa = "lodowiec", klasa = 6, szansa = 14000000, dochod = 1.6e11 },
	{ id = "mysz", nazwa = "Byte Mouse", strefa = "miasto", klasa = 1, szansa = 1, dochod = 2.5e8 },
	{ id = "szop", nazwa = "Hacker Raccoon", strefa = "miasto", klasa = 2, szansa = 6600, dochod = 9e8 },
	{ id = "kameleon", nazwa = "Glitch Chameleon", strefa = "miasto", klasa = 4, szansa = 37500, dochod = 7e9 },
	{ id = "pantera", nazwa = "Neon Panther", strefa = "miasto", klasa = 5, szansa = 660000, dochod = 8e10 },
	{ id = "trex", nazwa = "Mecha Rex", strefa = "miasto", klasa = 6, szansa = 20000000, dochod = 1.3e12 },
	{ id = "golab", nazwa = "Laurel Dove", strefa = "olimp", klasa = 1, szansa = 1, dochod = 2.2e9 },
	{ id = "baran", nazwa = "Golden Ram", strefa = "olimp", klasa = 2, szansa = 9600, dochod = 8e9 },
	{ id = "lewek", nazwa = "Temple Lion", strefa = "olimp", klasa = 4, szansa = 54000, dochod = 6.5e10 },
	{ id = "hydra", nazwa = "Baby Hydra", strefa = "olimp", klasa = 5, szansa = 960000, dochod = 7e11 },
	{ id = "kirin", nazwa = "Celestial Kirin", strefa = "olimp", klasa = 6, szansa = 28000000, dochod = 1.2e13 },
	{ id = "kruk", nazwa = "Crypt Crow", strefa = "widmo", klasa = 1, szansa = 1, dochod = 1.9e10 },
	{ id = "pajak", nazwa = "Webby Spider", strefa = "widmo", klasa = 2, szansa = 16500, dochod = 7.2e10 },
	{ id = "mumia", nazwa = "Mummy Croc", strefa = "widmo", klasa = 4, szansa = 92000, dochod = 5.8e11 },
	{ id = "goryl", nazwa = "Pumpkin Gorilla", strefa = "widmo", klasa = 5, szansa = 1.65e6, dochod = 6e12 },
	{ id = "manta", nazwa = "Phantom Manta", strefa = "widmo", klasa = 6, szansa = 4.8e7, dochod = 1e14 },
	{ id = "karp", nazwa = "Lucky Koi", strefa = "smocza", klasa = 1, szansa = 1, dochod = 1.7e11 },
	{ id = "zuraw", nazwa = "Paper Crane", strefa = "smocza", klasa = 2, szansa = 22500, dochod = 6.5e11 },
	{ id = "malpa", nazwa = "Drum Monkey", strefa = "smocza", klasa = 4, szansa = 126000, dochod = 5e12 },
	{ id = "zolw", nazwa = "Jade Turtle", strefa = "smocza", klasa = 5, szansa = 2.25e6, dochod = 5e13 },
	{ id = "ryu", nazwa = "Blossom Dragon", strefa = "smocza", klasa = 6, szansa = 6.5e7, dochod = 8e14 },
}
-- SEKRETNE: wypadają z kapsuły KAŻDEJ krainy zamiast zwykłego zwierzaka. procent: stała szansa na gol; szczęście, skill i 2X LUCK jej nie zmieniają, więc nowy gracz na łące ma taką samą jak weteran.
-- razy: zarobek = razy × zarobek najlepszego zwykłego zwierzaka gracza (st.najlepszy, najmniej Oferta.PODLOGA), jak u zwierzaków z kuli: nie starzeje się i nie psuje początku gry.
-- Nie mają krainy, `szansa` ani `dochod`; zawsze klasa SECRET, bez wariantu, w jednej wielkości (rozmiar). Kolejność od najczęstszego (Wzory.losujZwierzaka odejmuje od końca); razem 0,0235%, czyli raz na ok. 4300 goli.
K.SEKRETNE = {
	{ id = "aksolotl", nazwa = "Void Axolotl", rzadkosc = "secret", procent = 0.01, razy = 8, rozmiar = "huge", tajny = true },
	{ id = "flaming", nazwa = "Disco Flamingo", rzadkosc = "secret", procent = 0.006, razy = 12, rozmiar = "huge", tajny = true },
	{ id = "kapibara", nazwa = "Cosmic Capybara", rzadkosc = "secret", procent = 0.004, razy = 15, rozmiar = "huge", tajny = true },
	{ id = "leniwiec", nazwa = "Chrono Sloth", rzadkosc = "secret", procent = 0.002, razy = 25, rozmiar = "huge", tajny = true },
	{ id = "zacmienie", nazwa = "Eclipse Dragon", rzadkosc = "secret", procent = 0.001, razy = 40, rozmiar = "huge", tajny = true },
	{ id = "motyl", nazwa = "Prism Butterfly", rzadkosc = "secret", procent = 0.0005, razy = 60, rozmiar = "huge", tajny = true },
}
-- BOHATEROWIE filmów z TikToka (w spisie THE TEAM): pewna nagroda za łączną liczbę goli (`gole`), nie losowanie. Bohater wychodzi z kapsuły tego gola zamiast zwykłego zwierzaka, w każdej krainie.
-- Po jednym na gracza: bez wariantu, w jednej wielkości (rozmiar), nigdy nie jest na sprzedaż (Wzory.naSprzedaz). Kto ma już więcej goli, dostaje zaległych po jednym przy następnych golach (Wzory.bohater).
-- razy: zarobek = razy × zarobek najlepszego zwykłego zwierzaka gracza, jak u sekretnych; podloga: od ilu najmniej się liczy. 0, a nie Oferta.PODLOGA: Two przychodzi przy 2. golu, kiedy zwykły zwierzak daje 1–8 na sekundę,
-- i ma go naprawdę tylko podwajać, a nie dawać od razu 20. Nie mają krainy, `szansa`, `procent` ani `dochod`; poznaje się ich po polu `bohater`. Kolejność według goli; następne odcinki dopisują tu następnych
K.BOHATEROWIE = {
	{ id = "dwojka", nazwa = "Two the Penguin", rzadkosc = "hero", gole = 2, razy = 1, podloga = 0, rozmiar = "small", bohater = true },
	{ id = "dama", nazwa = "Lady Eight", rzadkosc = "hero", gole = 88, razy = 3, podloga = 0, rozmiar = "huge", bohater = true },
	{ id = "jedynka", nazwa = "Big One", rzadkosc = "hero", gole = 250, razy = 4, podloga = 0, rozmiar = "huge", bohater = true },
	{ id = "dziewiatka", nazwa = "Nine the Fox", rzadkosc = "hero", gole = 999, razy = 6, podloga = 0, rozmiar = "huge", bohater = true },
}
-- KLUB: zwierzak za dołączenie do grupy na Roblox (Oferta.GRUPA, wydaje go serwer/Zakupy). Jak bohater: jeden na gracza, bez wariantu, nigdy nie jest na sprzedaż i zarabia `razy` rekord, licząc najmniej od `podloga`; poznaje się go po polu `klub`
K.KLUB = { id = "kapitan", nazwa = "Captain Corgi", rzadkosc = "club", razy = 0.6, podloga = 5, rozmiar = "normal", klub = true }
-- kolejność od najzwyklejszego; szansa „1 in N”, mnoznik dochodu
K.WARIANTY = {
	{ id = "zwykly", nazwa = "", szansa = 1, mnoznik = 1 },
	{ id = "gold", nazwa = "GOLD", szansa = 15, mnoznik = 3 },
	{ id = "rainbow", nazwa = "RAINBOW", szansa = 100, mnoznik = 8 },
	{ id = "diamond", nazwa = "DIAMOND", szansa = 600, mnoznik = 25 },
	{ id = "emerald", nazwa = "EMERALD", szansa = 4000, mnoznik = 80 },
	{ id = "ruby", nazwa = "RUBY", szansa = 30000, mnoznik = 250 },
	-- pięć następnych (Paweł 29.12.2026). Mnożniki rosną ok. 2,5 raza, czyli tak jak wielkości, które do tej pory dawało łączenie dwóch RUBY: dłuższa drabina nie przyspiesza gry, a łączenie zawsze się opłaca
	{ id = "amethyst", nazwa = "AMETHYST", szansa = 500000, mnoznik = 600 },
	{ id = "opal", nazwa = "OPAL", szansa = 4e6, mnoznik = 1500 },
	{ id = "obsidian", nazwa = "OBSIDIAN", szansa = 3e7, mnoznik = 4000 },
	{ id = "plasma", nazwa = "PLASMA", szansa = 2.5e8, mnoznik = 10000 },
	{ id = "stellar", nazwa = "STELLAR", szansa = 2e9, mnoznik = 25000 },
}
K.ROZMIARY = { -- skala: w kapsule; wZagrodzie: chodzi po placu trochę większy
	{ id = "small", nazwa = "SMALL", szansa = 1, mnoznik = 0.5, skala = 0.85, wZagrodzie = 1.05 },
	{ id = "normal", nazwa = "", szansa = 2, mnoznik = 1, skala = 1.25, wZagrodzie = 1.6 },
	{ id = "big", nazwa = "BIG", szansa = 12, mnoznik = 2, skala = 2.1, wZagrodzie = 2.7 },
	{ id = "huge", nazwa = "HUGE", szansa = 80, mnoznik = 5, skala = 3.3, wZagrodzie = 4.2 },
	{ id = "colossal", nazwa = "COLOSSAL", szansa = 700, mnoznik = 15, skala = 4.8, wZagrodzie = 6 },
	{ id = "titanic", nazwa = "TITANIC", szansa = 6000, mnoznik = 45, skala = 6.2, wZagrodzie = 7.6 },
	{ id = "galactic", nazwa = "GALACTIC", szansa = 50000, mnoznik = 140, skala = 7.5, wZagrodzie = 9.2 },
	{ id = "infinite", nazwa = "INFINITE", szansa = 400000, mnoznik = 450, skala = 9.2, wZagrodzie = 11 },
	-- trzy następne (Paweł 30.12.2026). Prawie nie wypadają z kapsuły: dochodzi się do nich łączeniem, a każda jest warta ok. 3 razy tyle co poprzednia
	{ id = "beyond", nazwa = "BEYOND", szansa = 1e8, mnoznik = 1400, skala = 10.4, wZagrodzie = 12.4 },
	{ id = "absolute", nazwa = "ABSOLUTE", szansa = 1e9, mnoznik = 4000, skala = 11.7, wZagrodzie = 14 },
	{ id = "ultimate", nazwa = "ULTIMATE", szansa = 1e10, mnoznik = 12000, skala = 12.8, wZagrodzie = 15.8 },
}

K.GRACZ = { szybkosc = 17 } -- studów na sekundę bez butów
-- ruletka: pełny obrót z piłką na boisku. trwa: sekundy; szybkosc: razy zwykły bieg; skret: ile radianów na sekundę można w niej skręcić; chroni: od której do której sekundy wślizg i dotknięcie nie zabierają piłki
-- (obrońca zapowiada wślizg przez 0,45 s i jeszcze chwilę jedzie, więc wciśnięta razem ze znakiem kończy się za wcześnie); odnowienie: od startu do następnej; poUniku: tyle, gdy ktoś się na nią nabrał; premia: część drogi strefy za unik
K.RULETKA = { trwa = 0.55, szybkosc = 1.15, skret = 3, chroni = { 0.03, 0.46 }, odnowienie = 3, poUniku = 2.2, premia = 0.05 }
K.TRENING = { odstep = 0.9 } -- sekundy między kopnięciami
-- próba przy bramce („skill check”): trafienie w kocią łapkę na środku złotego pola (lapka: jaka część koła) daje razyLapka zamiast razy (Paweł 30.12.2026). co = ile kopnięć pada między jednym klikiem a następnym; po trafieniu `podwojne` kolejnych kopnięć daje `razy` tyle siły i postępu poziomu
-- (tyle, ile trwa najdłuższa przerwa, więc kto trafia zawsze, ma ×2 bez dziur); czas = sekundy na obieg koła; pole = jaką część koła zajmuje złote pole, luz = o ile dalej klik się jeszcze liczy;
-- latwa = pierwsza próba, po `ile` trafieniach robi się zwykła
K.TRENING.proba = { co = { 4, 6 }, podwojne = 6, razy = 2, razyLapka = 4, czas = 1.1, pole = 0.24, lapka = 0.08, luz = 0.025, latwa = { ile = 2, czas = 1.9, pole = 0.36, lapka = 0.12 } }
-- Pasek poziomu rośnie o tyle, ile siły daje kopnięcie (Wzory.xpZaKopniecie), więc lepsza bramka = szybszy pasek. Długość paska: xp × (1 + (poziom − 1) / rozped) ^ stromo:
-- tuż po kupnie bramki poziom trwa kilka–kilkanaście kopnięć (dalej w grze ok. 20), a zanim gracz uzbiera na następną, już kilkadziesiąt.
-- sila: dodatek do siły rośnie z pierwiastkiem z tego samego nawiasu, bo poziomów są setki: 50. daje +17%, 200. +45%, 1000. +120%. maks: tego poziomu nie da się wytrenować
K.POZIOM = { xp = 10, rozped = 21, stromo = 3.5, sila = 0.2, maks = 100000 }
-- odstep: najmniej sekund między strzałami (od tylu sekund po strzale liczy się też nowy bieg); zapas: o ile serwer wybacza różnice w pomiarze drogi
-- tap: „TAP TAP TAP!!!” w siłowaniu, gdy graczowi brakuje najwyżej `ile` siły bramkarza (0.25 = wystarczy trzy czwarte). Kto w `okno` sekund stuknie dość razy, strzela gola.
-- potrzeba stuknięć: od `od` (brakuje prawie nic) do `do_` (brakuje całe `ile`); naSekunde: więcej stuknięć na sekundę serwer nie uzna; czeka: tyle sekund od strzału dogrywka jest ważna
-- minimum: jaką część wskaźnika szczęścia trzeba nabić, żeby strzelić. Bez tego dało się stać z piłką i naciskać samo E: gol i zwierzak co kilka sekund bez biegania (Paweł 29.12.2026)
K.STRZAL = { minimum = 0.2, odstep = 3, zapas = 1.1, sekundy = 0.75, tap = { ile = 0.25, okno = 2.8, od = 6, do_ = 14, naSekunde = 20, czeka = 45 } }
-- wykładnik: jak mocno szczęście działa na wariant i wielkość (1 = tak jak na zwierzaka); powyżej ×od działa już tylko z wykładnikiem `dalej`, żeby w dalekich krainach nie każdy był złoty i ogromny
K.LOSOWANIE = { wariant = 0.5, rozmiar = 0.5, od = 60, dalej = 0.1 }
K.SPRZEDAZ = 60 -- zwierzaka sprzedaje się za tyle sekund jego dochodu
K.KOMPLET = 5 -- o tyle procent więcej monet z zagrody, na stałe, za każdą krainę, z której gracz odkrył wszystkie zwierzaki (Paweł 27.12.2026: mały bonus). Dodają się: 11 krain to +55%. Sekretne i te z kuli się nie liczą
K.MIEJSCA, K.MIEJSCA_MAKS = 5, 20 -- zwierzaki w zagrodzie: na początku i po wszystkich ulepszeniach
K.CENY_MIEJSC = { 250, 750, 2000, 5000, 12000, 40000, 500000, 1.2e6, 3e6, 3.5e7, 2.2e8, 5e9, 1e11, 5e11, 2.5e14 } -- za 6., 7., … 20. miejsce
K.ZA_MIEJSCE = 5 -- o tyle procent więcej monet z całej zagrody za każde kupione miejsce (15 miejsc to +75%, dodaje się do K.KOMPLET). Bez tego miejsca się nie opłacały, nawet za darmo: czworo bohaterów i rekord gracza zarabiają tyle, że piętnaście następnych zwierzaków dokładało do nich tylko ok. 15% (narzedzia/balans, 29.12.2026)
K.PED = 2.5 -- jak mocno szybkość ładuje szczęście: 1 = tylko od drogi; 2.5 = buty +10% ładują ×1.27, +33% ×2.04, +80% ×4.35, +110% ×6.39 szybciej niż bez butów
K.PLECAK = 100 -- zwierzaki w plecaku; gdy brakuje miejsca, najsłabszy sprzedaje się sam
K.NOTESY = 40 -- nieotwarte notatniki
K.GRACZE = 6 -- tyle jest zagród
K.PASEK = 9 -- miejsca na dole ekranu: 1 bramka, dalej notatniki
-- SAMOUCZEK (Sejf/Gra/Samouczek.md): Two the Penguin prowadzi nowego gracza przez pierwszą rundę. Numer kroku liczy serwer ze stanu gry (serwer/Stan: Stan.samouczek), a to, co wtedy widać, klient (klient/Samouczek).
-- przewodnik: bohater, który prowadzi i na końcu sam dołącza; musi przychodzić przy drugim golu, bo po pierwszym mówi „ONE MORE GOAL AND I'M IN!”
-- kroki: numer stoi w zapisie gracza, więc nowe dopisuje się tylko na końcu. poznane: co gracz już widział, każde raz w życiu: swoją zagrodę (krok 5) i zdania Two „na później”
-- lejek: kroki pomiaru (serwer/Pomiar). Roblox skleja po nich wykresy, więc numerów i nazw się nie zmienia, a nowe idą na koniec
-- stoi: po tylu sekundach bezczynności podpowiedź rośnie, a po tylu Two podbiega do gracza; blisko: z tylu studów gracz widzi swoją zagrodę; szczescie: przy jakiej części wskaźnika Two woła już o strzał;
-- zdanie: tyle sekund stoi zdanie „na później”; okazy, gole: przy tylu odkrytych zwierzakach i golach pada zdanie o spisie i o następnym bohaterze
K.SAMOUCZEK = {
	przewodnik = "dwojka",
	kroki = { "trening", "sila", "pilka", "strzal", "zagroda", "druzyna", "bramka", "buty", "notatnik", "ekwipunek", "zwierzaki", "popis" }, -- od siódmego Two jest już w drużynie i oprowadza po sklepach (Wzory.poTwo)
	poznane = { "zagroda", "obrona", "tap", "notatnik", "index", "bohater", "skill", "popis", "zaloz", "polacz", "ekwipunek", "zwierzaki" },
	lejek = { "Player Joined", "First Kick", "25 Power", "Got Ball", "First Goal", "Saw Pen", "Two Joined", "Bought Goal", "Bought Boots", "Learned Skill", "Saw Bag", "Saw Pets", "Skill Goal" },
	stoi = { 8, 20 }, blisko = 14, szczescie = 1 / 3, zdanie = 5, okazy = 3, gole = 10,
}

-- prezent od Two, gdy dołącza do drużyny: dokładnie na to, co zaraz pokazuje w sklepach
K.SAMOUCZEK.prezent = K.BRAMKI[2].cena + K.BUTY[1].cena + K.NOTATNIKI[1].cena

-- wyszukiwanie po id
K.wg = {}
for _, n in { "BUTY", "BRAMKI", "SKILLE", "NOTATNIKI", "STREFY", "PETY", "WARIANTY", "ROZMIARY" } do
	local w = {}
	for i, x in K[n] do
		x.nr = i
		w[x.id] = x
	end
	K.wg[n] = w
end
for _, p in K.PETY do p.rzadkosc = K.DRABINA[p.klasa + K.wg.STREFY[p.strefa].start - 1] end -- rzadkość zwykłego zwierzaka tego gatunku; z wariantem i wielkością: Wzory.rzadkoscPeta
-- NAGRODY ZA GOLE: wszystko, co przychodzi na pewno po tylu golach (okno GOAL REWARDS, licznik na placu i na boisku, serwer/Akcje: gol), w kolejności goli: bohaterowie filmu i strzały z polem `gole`.
-- Lista układa się sama: następna nagroda to jeden wiersz w K.BOHATEROWIE albo w K.SKILLE. Dwie nagrody nie mogą mieć tyle samo goli
K.NAGRODY = {}
for _, l in { K.BOHATEROWIE, K.SKILLE } do for _, x in l do if x.gole then table.insert(K.NAGRODY, x) end end end
table.sort(K.NAGRODY, function(a, b) return a.gole < b.gole end)
for _, l in { K.SEKRETNE, K.BOHATEROWIE, { K.KLUB } } do for _, p in l do K.wg.PETY[p.id] = p end end -- po id znajduje się ich jak każdego innego; na liście K.PETY ich nie ma, bo tam każdy ma krainę
return K
