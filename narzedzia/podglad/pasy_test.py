# -*- coding: utf-8 -*-
"""Test okna świata poza Studio: kotek przechodzi przez wszystkie pasy tam i z powrotem, a test pilnuje, które pasy stoją w świecie, że pod łapami zawsze jest ziemia,
że wolna budowa kończy się zaporą, a nie pustką, i że po powrocie na plac liczba instancji jest taka sama. Wypisuje też, ile części i trójkątów stoi naraz.
python -B narzedzia/podglad/pasy_test.py <folder poza repo>"""
import os, sys, time
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import podglad as P
import podglad_kapsuly as K
sys.stdout.reconfigure(encoding="utf-8")
# kawałki klient/init.client.luau: nazwa w teście → od tego wiersza do tego (bez niego)
KAWALKI = {
    "brakuje": ("local pilny -- pas potrzebny", "local proba -- pokaz z panelu"),
    "pasy": ("---------------------------------------------------------------- pasy: kotek przechodzi", "-- Skill gra zawsze w tym samym miejscu świata"),
    "lobby": ("local function doLobby()", "Interfejs.hud.domA:Connect("),
    "sasiedzi": ("local function krokBramkarza(", "local function krokObroncow("),
}


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    out = os.path.abspath(sys.argv[1])
    os.makedirs(out, exist_ok=True)
    gra = open(os.path.join(K.ZR, "klient", "init.client.luau"), encoding="utf-8").read()
    kod = open(os.path.join(TU, "test_pasow.luau"), encoding="utf-8").read()
    for n, (a, b) in KAWALKI.items():
        i = gra.find("\n" + a)
        j = gra.find("\n" + b, i + 1)
        if i < 0 or j < 0:
            sys.exit("BLAD: w init.client.luau nie ma już kawałka „%s” (%s … %s), popraw KAWALKI" % (n, a, b))
        kod = kod.replace("--#GRA %s#--" % n, gra[i + 1:j])
    przed = open(os.path.join(TU, "test_kapsuly.luau"), encoding="utf-8").read().split("--#MODULY#--")[0]
    p, d = os.path.join(out, "_pasy.luau"), os.path.join(out, "_pasy.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(K.sklej(kod, przed, {"RS/Obroncy": os.path.join(K.ZR, "klient", "Obroncy.luau"), "RS/Pojedynek/Ataki/klebek/DaneKota": K.moduly()["RS/DaneKota"]}))
    t = time.time()
    b = P.luau(p, d, 170)
    o = open(d, encoding="utf-8").read()
    print(o[-5000:].rstrip())
    if b:
        print("BLAD", b[:2500])
    print("%.0f s" % (time.time() - t))
    sys.exit(0 if not b and "WSZYSTKO DOBRZE" in o else 1)


if __name__ == "__main__":
    main()
