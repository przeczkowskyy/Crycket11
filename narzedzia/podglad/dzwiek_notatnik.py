"""Dźwięk otwierania notatnika poza Studio: prawdziwy klient/Dzwiek.luau dostaje chwile sceny z podglad_notatnik.py, a skrypt miksuje pliki wbudowane w Roblox.
python -B narzedzia/podglad/dzwiek_notatnik.py <folder poza repo> [skill ...]
Zapisuje <skill>.wav i wypisuje: ile dźwięków słychać naraz (ma być najwyżej 6), szczyt i głośność; dla porównania to samo dla dźwięków kapsuły.
Potrzebny node, ffmpeg i program luau (narzedzia/bin)."""
import glob, io, os, subprocess, sys, wave
from contextlib import redirect_stdout
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import podglad as P
import podglad_notatnik as N
HZ = 44100
RAMA = '''
local T = 0
local function pusty() return setmetatable({}, { __index = function(s, k) return function() end end }) end
local czeka = {}
local task = { delay = function(n, f, ...) local a = table.pack(...) table.insert(czeka, { od = T + n, f = function() f(table.unpack(a, 1, a.n)) end }) end, spawn = function(f) f() end }
local os = { clock = function() return T end }
local Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, m) return m end }) end })
local TweenInfo = { new = function(czas) return czas end }
local Instance = { new = function(k)
	local o = { Volume = 0, PlaybackSpeed = 1, TimePosition = 0, IsReady = true, IsPlaying = false }
	if k ~= "AudioPlayer" then return o end
	o.Play = function(s, za) s.IsPlaying = true print(("G|%.3f|%s|%.4f|%.4f|%.4f|%s"):format(za or T, s.Asset, s.Volume, s.PlaybackSpeed, s.TimePosition, s.Name)) end
	o.Stop = function(s) s.IsPlaying = false print(("K|%.3f|%s"):format(T, s.Name)) end
	return o
end }
local uslugi = { SoundService = { GetMixerTime = function() return T end }, TweenService = { Create = function(_, o, czas, cel)
	return { Play = function() print(("S|%.3f|%s|%.3f"):format(T, o.Name, czas)) end, Cancel = function() end }
end } }
local game = { GetService = function(_, n) return uslugi[n] end }
local D = (function()
@MODUL@
end)()
local ZD = { @ZDARZENIA@ }
for _, z in ZD do
	while true do -- co miało się stać po drodze
		local naj
		for i, c in czeka do if c.od <= z[1] and (not naj or c.od < czeka[naj].od) then naj = i end end
		if not naj then break end
		local c = table.remove(czeka, naj)
		T = c.od
		c.f()
	end
	T = z[1]
	if z[2] then D[z[2]](z[3], z[4], z[5]) end
end
'''


def pliki():
    d = [x for x in glob.glob(os.path.join(os.environ["LOCALAPPDATA"], "Roblox", "Versions", "*", "content", "sounds"))][-1]
    w = {}
    for f in os.listdir(d):
        r = subprocess.run(["ffmpeg", "-v", "error", "-i", os.path.join(d, f), "-ac", "1", "-ar", str(HZ), "-f", "f32le", "-"], capture_output=True)
        w["rbxasset://sounds/" + f] = np.frombuffer(r.stdout, "<f4")
    return w


def miks(folder, nazwa, zdarzenia, zr):
    lua = ["{ %.3f, %s, %s, %s, %s }" % (t, '"%s"' % f, '"%s"' % co, k, i) for t, f, co, k, i in zdarzenia]
    lua.append("{ %.3f }" % (zdarzenia[-1][0] + 4))
    kod = RAMA.replace("@ZDARZENIA@", ", ".join(lua)).replace("@MODUL@", open(os.path.join(os.path.dirname(P.P), "klient", "Dzwiek.luau"), encoding="utf-8").read())
    p, d = os.path.join(folder, "_d.luau"), os.path.join(folder, "_d.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(kod)
    b = P.luau(p, d)
    if b:
        print("BLAD", b[:2000])
    gra, lista = {}, []
    for l in open(d, encoding="utf-8"):
        x = l.strip().split("|")
        if x[0] == "G":
            if x[6] in gra:
                gra[x[6]]["do"] = min(gra[x[6]]["do"], float(x[1]))
            gra[x[6]] = g = {"od": float(x[1]), "plik": x[2], "sila": float(x[3]), "szyb": float(x[4]), "poz": float(x[5]), "do": 1e9, "cisza": None}
            lista.append(g)
        elif x[0] == "S" and x[2] in gra:
            gra[x[2]]["cisza"] = (float(x[1]), float(x[3]))
        elif x[0] == "K" and x[1 + 1] in gra:
            gra[x[2]]["do"] = min(gra[x[2]]["do"], float(x[1]))
    n = int((zdarzenia[-1][0] + 4) * HZ)
    out, slychac = np.zeros(n), np.zeros(n // 441 + 1)
    for g in lista:
        s = zr[g["plik"]]
        i0 = int(g["od"] * HZ)
        k = np.arange(n - i0)
        src = g["poz"] * HZ + k * g["szyb"]
        ok = src < len(s) - 1
        y = np.interp(src[ok], np.arange(len(s)), s) * g["sila"]
        t = g["od"] + k[ok] / HZ
        if g["cisza"]:
            y = y * np.clip(1 - (t - g["cisza"][0]) / g["cisza"][1], 0, 1)
        y = np.where(t < g["do"], y, 0)
        out[i0:i0 + len(y)] += y
        blok = np.sqrt(np.convolve(y ** 2, np.ones(882) / 882, "same"))[::441]
        a = i0 // 441
        slychac[a:a + len(blok)] += blok > 0.012  # ciszej: ginie pod resztą
    with wave.open(os.path.join(folder, nazwa + ".wav"), "wb") as w:
        w.setparams((1, 2, HZ, 0, "NONE", ""))
        w.writeframes((np.clip(out, -1, 1) * 32767).astype("<i2").tobytes())
    r = np.sqrt(np.convolve(out ** 2, np.ones(HZ // 5) / (HZ // 5), "same"))
    print("%-10s dzwiekow %3d, naraz najwiecej %d (%.2f s), szczyt %.2f, najglosniejsze 0.2 s %.3f, srednio %.3f" % (nazwa, len(lista), slychac.max(), slychac.argmax() * 0.01, np.abs(out).max(), r.max(), np.sqrt(np.mean(out[np.abs(r) > 0.01] ** 2))))


def main():
    folder, skille = sys.argv[1], sys.argv[2:] or ["dzwiek", "klebek", "czas", "zycia", "smok"]
    os.makedirs(folder, exist_ok=True)
    zr = pliki()
    miks(folder, "kapsula1", [(0.5, "kapsula", "drga", 1, 0), (1.0, "kapsula", "drga", 1, 0), (1.5, "kapsula", "drga", 1, 0), (2.2, "kapsula", "otwarcie", 1, 0), (3.5, "kapsula", "wynik", 1, 0)], zr)
    miks(folder, "kapsula5", [(0.5, "kapsula", "drga", 5, 0), (1.0, "kapsula", "drga", 5, 0), (1.5, "kapsula", "drga", 5, 0), (2.2, "kapsula", "otwarcie", 5, 0), (3.5, "kapsula", "wynik", 5, 0)], zr)
    for s in skille:
        b = io.StringIO()
        with redirect_stdout(b):
            N.rob(folder, "notes1", "dzwiek", s, [9.0], zamknij="8.0", szer=64, wys=36, bez_ui=True, wszystko=True)
        z = []
        for l in b.getvalue().splitlines():
            if l.startswith("DZWIEK|"):
                _, t, co, k, i = l.split("|")
                z.append((float(t), "notatnik", co, k, i))
        miks(folder, s, z, zr)


if __name__ == "__main__":
    main()
