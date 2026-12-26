-- Wszystko, co można kupić, wylosować i pokonać. `id` są stałe (używają ich modele, grafiki i zapis gracza); liczby stroi balans.
-- Kolejność butów, bramek i zwierzaków to kolejność w sklepach i w plecaku. Ikony rysuje narzedzia/mix/ui.py, które ma własne listy tych samych `id`.
local RGB = Color3.fromRGB
local K = {}

-- karty w sklepach: co trzy przedmioty inny kolor
K.KOLORY = { "Green", "Blue", "Pink", "Gold" }

-- szybkosc: dodatek w procentach; sila: mnożnik siły kopnięcia (1 = bez zmian)
-- Od but13 szybkość rośnie już tylko o 5 punktów, a siła coraz mocniej: +110% to 35,7 studa na sekundę, a powyżej tego kotek przestaje być sterowny i obrońcy go nie dogonią
-- Od but19 szybkość rośnie po jednym punkcie (razem do +116%, 36,7 studa): te buty kupuje się dla siły, każde dają jej co najmniej o 15% więcej od poprzednich
K.BUTY = {
	{ id = "but01", nazwa = "Canvas Kicks", cena = 100, szybkosc = 5, sila = 1 },
	{ id = "but02", nazwa = "Leaf Cleats", cena = 500, szybkosc = 10, sila = 1 },
	{ id = "but03", nazwa = "Puddle Boots", cena = 4000, szybkosc = 15, sila = 1 },
	{ id = "but04", nazwa = "Sky Runners", cena = 16000, szybkosc = 21, sila = 1.05 },
	{ id = "but05", nazwa = "Frost Spikes", cena = 70000, szybkosc = 27, sila = 1.10 },
	{ id = "but06", nazwa = "Wave Riders", cena = 1.8e6, szybkosc = 33, sila = 1.15 },
	{ id = "but07", nazwa = "Icing Kicks", cena = 7e6, szybkosc = 40, sila = 1.22 },
	{ id = "but08", nazwa = "Bubble Boosters", cena = 2.5e7, szybkosc = 47, sila = 1.30 },
	{ id = "but09", nazwa = "Royal Paws", cena = 1.2e8, szybkosc = 54, sila = 1.40 },
	{ id = "but10", nazwa = "Bolt Strikers", cena = 8e8, szybkosc = 62, sila = 1.55 },
	{ id = "but11", nazwa = "Lava Stompers", cena = 5e10, szybkosc = 71, sila = 1.75 },
	{ id = "but12", nazwa = "Angel Wings", cena = 1.5e11, szybkosc = 80, sila = 2 },
	{ id = "but13", nazwa = "Coral Cleats", cena = 3e11, szybkosc = 85, sila = 2.3 },
	{ id = "but14", nazwa = "Shark Fins", cena = 5e11, szybkosc = 90, sila = 2.7 },
	{ id = "but15", nazwa = "Obsidian Claws", cena = 2.5e12, szybkosc = 95, sila = 3.2 },
	{ id = "but16", nazwa = "Dragon Burners", cena = 1.2e13, szybkosc = 100, sila = 3.8 },
	{ id = "but17", nazwa = "Moon Walkers", cena = 2e14, szybkosc = 105, sila = 4.5 },
	{ id = "but18", nazwa = "Galaxy Rockets", cena = 9e14, szybkosc = 110, sila = 5.5 },
	{ id = "but19", nazwa = "Glacier Grips", cena = 3e15, szybkosc = 111, sila = 6.5 },
	{ id = "but20", nazwa = "Aurora Skates", cena = 1e16, szybkosc = 112, sila = 7.8 },
	{ id = "but21", nazwa = "Neon Runners", cena = 3.5e16, szybkosc = 113, sila = 9.4 },
	{ id = "but22", nazwa = "Hover Kicks", cena = 9e16, szybkosc = 114, sila = 11 },
	{ id = "but23", nazwa = "Laurel Wings", cena = 3e17, szybkosc = 115, sila = 13 },
	{ id = "but24", nazwa = "Olympus Striders", cena = 8e17, szybkosc = 116, sila = 16 },
}
-- kop: ile siły daje jedno kopnięcie treningowe
K.BRAMKI = {
	{ id = "bramka01", nazwa = "Stick Goal", cena = 0, kop = 1 },
	{ id = "bramka02", nazwa = "Cardboard Goal", cena = 250, kop = 2 },
	{ id = "bramka03", nazwa = "Training Goal", cena = 750, kop = 4 },
	{ id = "bramka04", nazwa = "Neon Street Goal", cena = 7500, kop = 10 },
	{ id = "bramka05", nazwa = "Ice Goal", cena = 28000, kop = 25 },
	{ id = "bramka06", nazwa = "Pirate Goal", cena = 450000, kop = 60 },
	{ id = "bramka07", nazwa = "Candy Goal", cena = 1.2e7, kop = 160 },
	{ id = "bramka08", nazwa = "Royal Goal", cena = 5e7, kop = 450 },
	{ id = "bramka09", nazwa = "Dragon Goal", cena = 2e9, kop = 1200 },
	{ id = "bramka10", nazwa = "Shell Goal", cena = 9e10, kop = 3500 },
	{ id = "bramka11", nazwa = "Trident Goal", cena = 2.2e11, kop = 9000 },
	{ id = "bramka12", nazwa = "Magma Goal", cena = 1e12, kop = 25000 },
	{ id = "bramka13", nazwa = "Obsidian Goal", cena = 5e12, kop = 70000 },
	{ id = "bramka14", nazwa = "Satellite Goal", cena = 2e13, kop = 200000 },
	{ id = "bramka15", nazwa = "Galaxy Goal", cena = 4e13, kop = 600000 },
	{ id = "bramka16", nazwa = "Igloo Goal", cena = 2e14, kop = 1.8e6 },
	{ id = "bramka17", nazwa = "Aurora Goal", cena = 9e14, kop = 5e6 },
	{ id = "bramka18", nazwa = "Arcade Goal", cena = 3e15, kop = 1.4e7 },
	{ id = "bramka19", nazwa = "Hologram Goal", cena = 1.2e16, kop = 3.8e7 },
	{ id = "bramka20", nazwa = "Marble Goal", cena = 4e16, kop = 1e8 },
	{ id = "bramka21", nazwa = "Thunder Goal", cena = 1.5e17, kop = 2.5e8 },
}

K.RZADKOSCI = {
	common = { nazwa = "COMMON", kolor = RGB(186, 190, 202), nr = 1 },
	uncommon = { nazwa = "UNCOMMON", kolor = RGB(110, 226, 120), nr = 2 },
	rare = { nazwa = "RARE", kolor = RGB(84, 176, 255), nr = 3 },
	epic = { nazwa = "EPIC", kolor = RGB(178, 96, 255), nr = 4 },
	legendary = { nazwa = "LEGENDARY", kolor = RGB(255, 200, 60), nr = 5 },
	mythic = { nazwa = "MYTHIC", kolor = RGB(255, 70, 110), nr = 6 },
	divine = { nazwa = "DIVINE", kolor = RGB(120, 255, 236), nr = 7 },
	secret = { nazwa = "SECRET", kolor = RGB(255, 244, 214), nr = 8 }, -- w grze czerń ze złotem i bielą; `kolor` to jasna barwa do napisów
}
-- Żaden zwierzak nie jest „rare” z rodzaju: tę klasę (Wzory.klasa) ma ten, kto jest co najmniej tyle razy rzadszy od zwykłego „uncommon” swojej strefy
K.RARE = 3
K.MYTHIC = 30 -- w krainie bez zwierzaka „mythic” tę klasę ma ten, kto jest tyle razy rzadszy od jej zwykłej legendy
-- Dwie najwyższe klasy nie mają własnych gatunków: dostaje je zwierzak tyle razy rzadszy od progu MYTHIC swojej krainy. Od czwartej krainy DIVINE pada raz na 5–14 tysięcy goli, SECRET raz na 35–90 tysięcy.
K.DIVINE, K.SECRET = 800, 6000
-- W starszych krainach oba progi są jeszcze tyle razy wyższe: nowe strzały mają tak duże szczęście, że bez tego weteran zbierałby SECRET na łące dużo łatwiej niż w ostatniej krainie.
-- Z Solar Chariot ma je tam raz na 1,5–2,5 (DIVINE) i 10–17 (SECRET) tysięcy goli; nowy gracz strzela w tych krainach za mało, żeby to zauważyć
K.WYZEJ = { trawa = 2, pustynia = 2, candy = 2, ocean = 2.5, wulkan = 2 }
-- szczescie: mnożnik szczęścia; sila: dodaje się do siły kopnięcia. id = folder w Pojedynek/Ataki
-- Kolejność od najsłabszego: każdy następny jest lepszy i w szczęściu, i w sile. Rzadkość mówi, jak trudno o skill w jego notatniku. Każdy skill z notatników 4–6 jest lepszy od wszystkich z 1–3: nowy strzał zawsze cieszy, także po Inkborn Dragon.
-- Trzy sekretne są na końcu, chociaż pierwszy wypada już z siódmego notatnika: kto go trafi (raz na 10 000), ma od razu więcej siły niż bramkarz następnej krainy, ale do ostatniej wystarcza dopiero Genesis Paw
K.SKILLE = {
	{ id = "zwykly", nazwa = "Plain Kick", rzadkosc = "common", szczescie = 1, sila = 0, zawsze = true },
	{ id = "dzwiek", nazwa = "Sonic Fracture", rzadkosc = "common", szczescie = 1.5, sila = 30 },
	{ id = "klebek", nazwa = "Galaxy Yarn", rzadkosc = "uncommon", szczescie = 2, sila = 150 },
	{ id = "czas", nazwa = "Zero Hour", rzadkosc = "rare", szczescie = 3, sila = 800 },
	{ id = "zycia", nazwa = "Nine Lives", rzadkosc = "epic", szczescie = 5, sila = 3000 },
	{ id = "smok", nazwa = "Inkborn Dragon", rzadkosc = "legendary", szczescie = 10, sila = 20000 },
	{ id = "lod", nazwa = "Frost Comet", rzadkosc = "rare", szczescie = 12, sila = 200000 },
	{ id = "grom", nazwa = "Thunder Pounce", rzadkosc = "epic", szczescie = 15, sila = 1e6 },
	{ id = "pryzmat", nazwa = "Prism Overdrive", rzadkosc = "epic", szczescie = 20, sila = 5e6 },
	{ id = "feniks", nazwa = "Phoenix Flare", rzadkosc = "legendary", szczescie = 30, sila = 1e8 },
	{ id = "lew", nazwa = "Supernova Lion", rzadkosc = "mythic", szczescie = 60, sila = 2e9 },
	{ id = "kraken", nazwa = "Kraken Crush", rzadkosc = "rare", szczescie = 66, sila = 6e9 },
	{ id = "wir", nazwa = "Typhoon Drill", rzadkosc = "epic", szczescie = 73, sila = 1.5e10 },
	{ id = "cien", nazwa = "Shadow Swarm", rzadkosc = "epic", szczescie = 81, sila = 5e10 },
	{ id = "pixel", nazwa = "Glitch Break", rzadkosc = "legendary", szczescie = 90, sila = 1.5e11 },
	{ id = "pociag", nazwa = "Bullet Express", rzadkosc = "legendary", szczescie = 102, sila = 5e11 },
	{ id = "mech", nazwa = "Mecha Meow", rzadkosc = "mythic", szczescie = 115, sila = 1.5e12 },
	{ id = "ksiezyc", nazwa = "Moonfall Howl", rzadkosc = "mythic", szczescie = 135, sila = 5e12 },
	{ id = "rydwan", nazwa = "Solar Chariot", rzadkosc = "mythic", szczescie = 160, sila = 2e13 },
	{ id = "otchlan", nazwa = "Abyss Breaker", rzadkosc = "secret", szczescie = 200, sila = 5e13 },
	{ id = "lotos", nazwa = "Silent Lotus", rzadkosc = "secret", szczescie = 250, sila = 1e14 },
	{ id = "geneza", nazwa = "Genesis Paw", rzadkosc = "secret", szczescie = 400, sila = 2.5e14 },
}
-- szanse: waga każdego skilla w danym notatniku, razem 100, najwyżej dwa miejsca po przecinku i pięć skilli (tyle mieści karta w sklepie). Każdy notatnik ma jedną nagrodę dużo lepszą od reszty; notatniki 7–9 mają po jednym strzale SECRET, zawsze najmniejsza szansa (0.01 = 1 in 10K)
K.NOTATNIKI = {
	{ id = "notes1", nazwa = "School Notebook", tier = 1, cena = 1000, szanse = { dzwiek = 72, klebek = 25, czas = 2.7, zycia = 0.28, smok = 0.02 } },
	{ id = "notes2", nazwa = "Leather Notebook", tier = 2, cena = 500000, szanse = { dzwiek = 20, klebek = 45, czas = 31.4, zycia = 3.5, smok = 0.1 } },
	{ id = "notes3", nazwa = "Ancient Notebook", tier = 3, cena = 2.5e8, szanse = { klebek = 24, czas = 45, zycia = 26, smok = 4, lod = 1 } },
	{ id = "notes4", nazwa = "Pearl Notebook", tier = 4, cena = 2.5e10, szanse = { lod = 54, grom = 36, pryzmat = 9.8, feniks = 0.2 } },
	{ id = "notes5", nazwa = "Molten Notebook", tier = 5, cena = 8e11, szanse = { grom = 46, pryzmat = 42, feniks = 11.8, lew = 0.2 } },
	{ id = "notes6", nazwa = "Cosmic Notebook", tier = 6, cena = 2e13, szanse = { pryzmat = 35, feniks = 57, lew = 8 } },
	{ id = "notes7", nazwa = "Frozen Notebook", tier = 7, cena = 4.5e14, szanse = { lew = 34.99, kraken = 40, wir = 20, cien = 5, otchlan = 0.01 } },
	{ id = "notes8", nazwa = "Neon Notebook", tier = 8, cena = 7e15, szanse = { wir = 40, cien = 38, pixel = 17, pociag = 4.99, lotos = 0.01 } },
	{ id = "notes9", nazwa = "Divine Notebook", tier = 9, cena = 8e16, szanse = { pociag = 60, mech = 28, ksiezyc = 9, rydwan = 2.99, geneza = 0.01 } },
}

-- obrona: folder w Pojedynek/Obrony; maks: największy mnożnik szczęścia; droga: ile studów biegu bez butów ładuje go do pełna (w butach mniej, patrz K.PED)
K.STREFY = {
	{ id = "trawa", nazwa = "MEADOW PITCH", sila = 25, obrona = "zwykla", bramkarz = "Rookie Keeper", maks = 3, droga = 220, obroncy = 1 },
	{ id = "pustynia", nazwa = "DESERT ARENA", sila = 6000, obrona = "twierdza", bramkarz = "Lucky Fortress", maks = 6, droga = 380, obroncy = 2 },
	{ id = "candy", nazwa = "CANDY STADIUM", sila = 900000, obrona = "tytan", bramkarz = "Cardboard Titan", maks = 12, droga = 620, obroncy = 3 },
	{ id = "ocean", nazwa = "CORAL COVE", sila = 3.5e6, obrona = "fala", bramkarz = "Tidal Claw", maks = 20, droga = 780, obroncy = 3 },
	{ id = "wulkan", nazwa = "VOLCANO FORGE", sila = 2e8, obrona = "paszcza", bramkarz = "Magma Maw", maks = 32, droga = 940, obroncy = 3 },
	{ id = "kosmos", nazwa = "COSMIC ARENA", sila = 2.5e10, obrona = "dziura", bramkarz = "Event Horizon", maks = 50, droga = 1100, obroncy = 3 },
	{ id = "lodowiec", nazwa = "AURORA GLACIER", sila = 8e11, obrona = "lawina", bramkarz = "Avalanche Yeti", maks = 58, droga = 1250, obroncy = 3 },
	{ id = "miasto", nazwa = "NEON CITY", sila = 1.2e13, obrona = "ronin", bramkarz = "Neon Ronin", maks = 66, droga = 1400, obroncy = 3 },
	{ id = "olimp", nazwa = "SKY OLYMPUS", sila = 2e14, obrona = "wrota", bramkarz = "Golden Gates", maks = 75, droga = 1550, obroncy = 3 },
}

-- szansa: „1 in N” bez szczęścia; dochod: monety na sekundę zwykłego zwierzaka
-- Dalsze krainy liczą się ze szczęściem, z jakim się tam gra (setki i tysiące): common wypada przy pełnym wskaźniku tylko ze skillem, z którym się tu wchodzi, legenda mniej więcej raz na 100–150 goli, mythic raz na dwa, trzy tysiące
-- Trzy ostatnie mają te same proporcje co kosmos (epic 5,6, legenda 100, mythic 2900 razy rzadsze od uncommona). Dochód z krainy na krainę ok. 9 razy większy: najdroższy zwierzak (RUBY INFINITE Celestial Kirin) daje 1.35Qi na sekundę i jego cena mieści się pod sufitem monet
-- Common wypada tylko wtedy, gdy uncommon ma N większe od szczęścia, z jakim się tu gra: fenek ponad 18 (Zero Hour), chomik ponad 60 (Nine Lives). Epic musi być przy tym co najmniej 5,6 razy rzadszy
-- od uncommona, bo inaczej BIG uncommon od razu jest fioletowy i niebieskie orby znikają
K.PETY = {
	{ id = "krolik", nazwa = "Clover Bunny", strefa = "trawa", rzadkosc = "common", szansa = 1, dochod = 2 },
	{ id = "kaczka", nazwa = "Striker Duck", strefa = "trawa", rzadkosc = "uncommon", szansa = 6, dochod = 8 },
	{ id = "lis", nazwa = "Winger Fox", strefa = "trawa", rzadkosc = "epic", szansa = 60, dochod = 45 },
	{ id = "jelen", nazwa = "Golden Stag", strefa = "trawa", rzadkosc = "legendary", szansa = 800, dochod = 350 },
	{ id = "jez", nazwa = "Cactus Hedgehog", strefa = "pustynia", rzadkosc = "common", szansa = 1, dochod = 25 },
	{ id = "fenek", nazwa = "Dune Fennec", strefa = "pustynia", rzadkosc = "uncommon", szansa = 21, dochod = 130 },
	{ id = "skarabeusz", nazwa = "Golden Scarab", strefa = "pustynia", rzadkosc = "epic", szansa = 120, dochod = 700 },
	{ id = "sfinks", nazwa = "Little Sphinx", strefa = "pustynia", rzadkosc = "legendary", szansa = 2500, dochod = 6000 },
	{ id = "mis", nazwa = "Gummy Bear", strefa = "candy", rzadkosc = "common", szansa = 1, dochod = 350 },
	{ id = "chomik", nazwa = "Cupcake Hamster", strefa = "candy", rzadkosc = "uncommon", szansa = 66, dochod = 2000 },
	{ id = "owca", nazwa = "Cotton Sheep", strefa = "candy", rzadkosc = "epic", szansa = 380, dochod = 20000 },
	{ id = "smoczek", nazwa = "Rainbow Dragon", strefa = "candy", rzadkosc = "legendary", szansa = 8000, dochod = 180000 },
	{ id = "krab", nazwa = "Coral Crab", strefa = "ocean", rzadkosc = "common", szansa = 1, dochod = 12000 },
	{ id = "foka", nazwa = "Beachball Seal", strefa = "ocean", rzadkosc = "uncommon", szansa = 210, dochod = 45000 },
	{ id = "osmiornica", nazwa = "Pirate Octopus", strefa = "ocean", rzadkosc = "epic", szansa = 1200, dochod = 350000 },
	{ id = "rekin", nazwa = "Treasure Shark", strefa = "ocean", rzadkosc = "legendary", szansa = 35000, dochod = 4e6 },
	{ id = "wieloryb", nazwa = "Sapphire Whale", strefa = "ocean", rzadkosc = "mythic", szansa = 650000, dochod = 6e7 },
	{ id = "salamandra", nazwa = "Ember Newt", strefa = "wulkan", rzadkosc = "common", szansa = 1, dochod = 200000 },
	{ id = "nietoperz", nazwa = "Cinder Bat", strefa = "wulkan", rzadkosc = "uncommon", szansa = 700, dochod = 800000 },
	{ id = "byk", nazwa = "Magma Bull", strefa = "wulkan", rzadkosc = "epic", szansa = 4000, dochod = 6e6 },
	{ id = "feniksik", nazwa = "Phoenix Chick", strefa = "wulkan", rzadkosc = "legendary", szansa = 110000, dochod = 7e7 },
	{ id = "cerber", nazwa = "Inferno Cerberus", strefa = "wulkan", rzadkosc = "mythic", szansa = 2.1e6, dochod = 1e9 },
	{ id = "ufoludek", nazwa = "Blobby Alien", strefa = "kosmos", rzadkosc = "common", szansa = 1, dochod = 2.5e6 },
	{ id = "robopies", nazwa = "Robo Pup", strefa = "kosmos", rzadkosc = "uncommon", szansa = 1700, dochod = 1e7 },
	{ id = "meduza", nazwa = "Comet Jelly", strefa = "kosmos", rzadkosc = "epic", szansa = 9700, dochod = 8e7 },
	{ id = "jednorozec", nazwa = "Star Unicorn", strefa = "kosmos", rzadkosc = "legendary", szansa = 170000, dochod = 9e8 },
	{ id = "tygrys", nazwa = "Nebula Tiger", strefa = "kosmos", rzadkosc = "mythic", szansa = 5e6, dochod = 1.5e10 },
	{ id = "mors", nazwa = "Tusky Walrus", strefa = "lodowiec", rzadkosc = "common", szansa = 1, dochod = 2.5e7 },
	{ id = "sowa", nazwa = "Snowy Owl", strefa = "lodowiec", rzadkosc = "uncommon", szansa = 4800, dochod = 1e8 },
	{ id = "mamut", nazwa = "Woolly Mammoth", strefa = "lodowiec", rzadkosc = "epic", szansa = 27000, dochod = 8e8 },
	{ id = "yeti", nazwa = "Baby Yeti", strefa = "lodowiec", rzadkosc = "legendary", szansa = 480000, dochod = 1e10 },
	{ id = "narwal", nazwa = "Aurora Narwhal", strefa = "lodowiec", rzadkosc = "mythic", szansa = 14000000, dochod = 1.6e11 },
	{ id = "mysz", nazwa = "Byte Mouse", strefa = "miasto", rzadkosc = "common", szansa = 1, dochod = 2.5e8 },
	{ id = "szop", nazwa = "Hacker Raccoon", strefa = "miasto", rzadkosc = "uncommon", szansa = 6600, dochod = 9e8 },
	{ id = "kameleon", nazwa = "Glitch Chameleon", strefa = "miasto", rzadkosc = "epic", szansa = 37500, dochod = 7e9 },
	{ id = "pantera", nazwa = "Neon Panther", strefa = "miasto", rzadkosc = "legendary", szansa = 660000, dochod = 8e10 },
	{ id = "trex", nazwa = "Mecha Rex", strefa = "miasto", rzadkosc = "mythic", szansa = 20000000, dochod = 1.3e12 },
	{ id = "golab", nazwa = "Laurel Dove", strefa = "olimp", rzadkosc = "common", szansa = 1, dochod = 2.2e9 },
	{ id = "baran", nazwa = "Golden Ram", strefa = "olimp", rzadkosc = "uncommon", szansa = 9600, dochod = 8e9 },
	{ id = "lewek", nazwa = "Temple Lion", strefa = "olimp", rzadkosc = "epic", szansa = 54000, dochod = 6.5e10 },
	{ id = "hydra", nazwa = "Baby Hydra", strefa = "olimp", rzadkosc = "legendary", szansa = 960000, dochod = 7e11 },
	{ id = "kirin", nazwa = "Celestial Kirin", strefa = "olimp", rzadkosc = "mythic", szansa = 28000000, dochod = 1.2e13 },
}
-- SEKRETNE: wypadają z kapsuły KAŻDEJ krainy zamiast zwykłego zwierzaka. procent: stała szansa na gol; szczęście, skill i 2X LUCK jej nie zmieniają, więc nowy gracz na łące ma taką samą jak weteran.
-- razy: zarobek = razy × zarobek najlepszego zwykłego zwierzaka gracza (st.najlepszy, najmniej Oferta.PODLOGA), jak u zwierzaków z kuli: nie starzeje się i nie psuje początku gry.
-- Nie mają krainy, `szansa` ani `dochod`; zawsze klasa SECRET, bez wariantu, w jednej wielkości (rozmiar). Razem raz na ok. 6700 goli.
K.SEKRETNE = {
	{ id = "aksolotl", nazwa = "Void Axolotl", rzadkosc = "secret", procent = 0.01, razy = 8, rozmiar = "huge", tajny = true },
	{ id = "kapibara", nazwa = "Cosmic Capybara", rzadkosc = "secret", procent = 0.004, razy = 15, rozmiar = "huge", tajny = true },
	{ id = "zacmienie", nazwa = "Eclipse Dragon", rzadkosc = "secret", procent = 0.001, razy = 40, rozmiar = "huge", tajny = true },
}
-- kolejność od najzwyklejszego; szansa „1 in N”, mnoznik dochodu
K.WARIANTY = {
	{ id = "zwykly", nazwa = "", szansa = 1, mnoznik = 1 },
	{ id = "gold", nazwa = "GOLD", szansa = 15, mnoznik = 3 },
	{ id = "rainbow", nazwa = "RAINBOW", szansa = 100, mnoznik = 8 },
	{ id = "diamond", nazwa = "DIAMOND", szansa = 600, mnoznik = 25 },
	{ id = "emerald", nazwa = "EMERALD", szansa = 4000, mnoznik = 80 },
	{ id = "ruby", nazwa = "RUBY", szansa = 30000, mnoznik = 250 },
}
K.ROZMIARY = { -- skala: w kapsule; wZagrodzie: chodzi po placu trochę większy
	{ id = "small", nazwa = "SMALL", szansa = 1, mnoznik = 0.5, skala = 0.9, wZagrodzie = 1.2 },
	{ id = "normal", nazwa = "", szansa = 2, mnoznik = 1, skala = 1.25, wZagrodzie = 1.6 },
	{ id = "big", nazwa = "BIG", szansa = 12, mnoznik = 2, skala = 1.8, wZagrodzie = 2.25 },
	{ id = "huge", nazwa = "HUGE", szansa = 80, mnoznik = 5, skala = 2.5, wZagrodzie = 3 },
	{ id = "colossal", nazwa = "COLOSSAL", szansa = 700, mnoznik = 15, skala = 3.5, wZagrodzie = 4 },
	{ id = "titanic", nazwa = "TITANIC", szansa = 6000, mnoznik = 45, skala = 4.4, wZagrodzie = 4.8 },
	{ id = "galactic", nazwa = "GALACTIC", szansa = 50000, mnoznik = 140, skala = 5.4, wZagrodzie = 5.7 },
	{ id = "infinite", nazwa = "INFINITE", szansa = 400000, mnoznik = 450, skala = 6.6, wZagrodzie = 6.8 },
}

K.GRACZ = { szybkosc = 17 } -- studów na sekundę bez butów
-- ruletka: pełny obrót z piłką na boisku. trwa: sekundy; szybkosc: razy zwykły bieg; skret: ile radianów na sekundę można w niej skręcić; chroni: od której do której sekundy wślizg i dotknięcie nie zabierają piłki
-- (obrońca zapowiada wślizg przez 0,45 s i jeszcze chwilę jedzie, więc wciśnięta razem ze znakiem kończy się za wcześnie); odnowienie: od startu do następnej; poUniku: tyle, gdy ktoś się na nią nabrał; premia: część drogi strefy za unik
K.RULETKA = { trwa = 0.55, szybkosc = 1.15, skret = 3, chroni = { 0.03, 0.46 }, odnowienie = 3, poUniku = 2.2, premia = 0.05 }
K.TRENING = { odstep = 0.9 } -- sekundy między kopnięciami
-- próba przy bramce („skill check”): co = ile kopnięć pada między jednym klikiem a następnym; po trafieniu `podwojne` kolejnych kopnięć daje `razy` tyle siły i postępu poziomu
-- (tyle, ile trwa najdłuższa przerwa, więc kto trafia zawsze, ma ×2 bez dziur); czas = sekundy na obieg koła; pole = jaką część koła zajmuje złote pole, luz = o ile dalej klik się jeszcze liczy;
-- latwa = pierwsza próba, po `ile` trafieniach robi się zwykła
K.TRENING.proba = { co = { 4, 6 }, podwojne = 6, razy = 2, czas = 1.1, pole = 0.24, luz = 0.025, latwa = { ile = 2, czas = 1.9, pole = 0.36 } }
-- Pasek poziomu rośnie o tyle, ile siły daje kopnięcie (Wzory.xpZaKopniecie), więc lepsza bramka = szybszy pasek. Długość paska: xp × (1 + (poziom − 1) / rozped) ^ stromo:
-- tuż po kupnie bramki poziom trwa kilka–kilkanaście kopnięć (dalej w grze ok. 20), a zanim gracz uzbiera na następną, już kilkadziesiąt.
-- sila: dodatek do siły rośnie z pierwiastkiem z tego samego nawiasu, bo poziomów są setki: 50. daje +17%, 200. +45%, 1000. +120%. maks: tego poziomu nie da się wytrenować
K.POZIOM = { xp = 10, rozped = 21, stromo = 3.5, sila = 0.2, maks = 100000 }
-- odstep: najmniej sekund między strzałami (od tylu sekund po strzale liczy się też nowy bieg); zapas: o ile serwer wybacza różnice w pomiarze drogi
K.STRZAL = { odstep = 3, zapas = 1.1, sekundy = 0.75 }
-- wykładnik: jak mocno szczęście działa na wariant i wielkość (1 = tak jak na zwierzaka); powyżej ×od działa już tylko z wykładnikiem `dalej`, żeby w dalekich krainach nie każdy był złoty i ogromny
K.LOSOWANIE = { wariant = 0.5, rozmiar = 0.5, od = 60, dalej = 0.1 }
K.SPRZEDAZ = 60 -- zwierzaka sprzedaje się za tyle sekund jego dochodu
K.MIEJSCA, K.MIEJSCA_MAKS = 5, 20 -- zwierzaki w zagrodzie: na początku i po wszystkich ulepszeniach
K.CENY_MIEJSC = { 250, 750, 2500, 8000, 25000, 100000, 500000, 2.5e6, 1e7, 4e7, 2.5e8, 2.5e10, 1.8e11, 8e12, 3e13 } -- za 6., 7., … 20. miejsce
K.PED = 2.5 -- jak mocno szybkość ładuje szczęście: 1 = tylko od drogi; 2.5 = buty +10% ładują ×1.27, +33% ×2.04, +80% ×4.35, +110% ×6.39 szybciej niż bez butów
K.PLECAK = 100 -- zwierzaki w plecaku; gdy brakuje miejsca, najsłabszy sprzedaje się sam
K.NOTESY = 40 -- nieotwarte notatniki
K.GRACZE = 6 -- tyle jest zagród
K.PASEK = 9 -- miejsca na dole ekranu: 1 bramka, dalej notatniki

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
for _, p in K.SEKRETNE do K.wg.PETY[p.id] = p end -- po id znajduje się je jak każdego innego; na liście K.PETY ich nie ma, bo tam każdy ma krainę
return K
