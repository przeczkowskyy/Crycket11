"""Podgląd otwierania notatnika poza Studio: kotek, książka, kamera i napisy z tych samych modułów co w grze.
python -B narzedzia/podglad/podglad_notatnik.py <folder poza repo> <notes1…notes11> <strój> <skill> czasy... [--roz SZERxWYS] [--kol n] [--kat stopnie] [--szansa n] [--odp s] [--but id] [--kamera x,y,z,x,y,z] [--ruch 0-1] [--zamknij s] [--dotyk s] [--rzadkosc id] [--stary] [--bez-ui] [--migot]
czasy mogą być zakresem od:do:co, np. 0:5.1:0.3. --odp: po ilu sekundach odpowiada serwer. --dotyk: kiedy gracz dotyka ekranu, żeby przyspieszyć. --stary: skill już był, bez NEW!. --kamera: własny kadr w układzie kotka (skąd, na co).
--migot: zamiast planszy liczy, jaka część ekranu błyska częściej niż 3 razy na sekundę (czasy co 0.03 i --roz 240x140). Druga liczba (NARAZ) jest według normy: ile razy na sekundę błyska naraz co najmniej ćwierć ekranu; dozwolone 3.
python -B narzedzia/podglad/podglad_notatnik.py --klasy <folder> [1,2,…,32] [chwile...]: plansza zbiorcza, wiersze z listy KLASY (1–6 klasy, 7 Phoenix Flare, 8–10 trzy SECRET, 11–13 notes7–notes9, 14–17 notes10 z Infinite Dream na końcu, 18–21 notes11 z Final Chapter na końcu, 22–27 najrzadszy zwykły skill z notes2, 3, 6, 7, 8 i 9, 28 Red Thread, 29–32 rozdymka, mlot, ufo i planety), chwile w kolumnach (np. WYBUCH+0.1, S5+0.2, 1.5; z T: na przedzie ekran telefonu 667 × 375).
python -B narzedzia/podglad/podglad_notatnik.py --test [--czesc 1/3]: bez rysowania wszystkie wiersze KLASY, zwykle, z dotykiem i powtórka z późną odpowiedzią serwera: błędy, czas do przycisków, dźwięki, ile rusza się naraz (ok. 2 min).\nSECRET ma dwa komplety chwil: zwykły wynik przed rozpadem ma w nazwach Z_ (Z_PELNA), prawdziwy bez niczego (ROZPAD, PYTAJ, ZNAK_OD, WYBUCH…).
Wypisuje chwile sceny (os), chwile dźwięków (DZWIEK) i ile elementów ekranu ruszało się naraz.
Czas ujemny: chwila przed otwarciem, notatnik pod pachą (z --ruch kotek biegnie). Potrzebny node i program luau (narzedzia/bin)."""
import json, math, os, re, subprocess, sys, time
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import podglad as P
Z = os.path.dirname(P.P)
REPO = os.path.dirname(Z)
GRAF = os.path.join(REPO, "assets", "processed", "Crycket11")
BANERY = {"baner_dzwiek": "BanerMixDzwiek", "baner_klebek": "BanerMixKlebek", "baner_czas": "BanerMixCzas", "baner_zycia": "BanerMixZycia", "baner_smok": "BanerMixSmok",
          "baner_lod": "BanerMixLod", "baner_grom": "BanerMixGrom", "baner_pryzmat": "BanerMixPryzmat", "baner_feniks": "BanerMixFeniks", "baner_lew": "BanerMixLew", "baner_skrzydla": "BanerMixSkrzydla",
          "baner_kraken": "BanerMixKraken", "baner_wir": "BanerMixWir", "baner_cien": "BanerMixCien", "baner_pixel": "BanerMixPixel", "baner_pociag": "BanerMixPociag", "baner_mech": "BanerMixMech",
          "baner_ksiezyc": "BanerMixKsiezyc", "baner_rydwan": "BanerMixRydwan", "baner_otchlan": "BanerMixOtchlan", "baner_lotos": "BanerMixLotos", "baner_geneza": "BanerMixGeneza",
          "baner_karty": "BanerMixKarty", "baner_lustro": "BanerMixLustro", "baner_szachy": "BanerMixSzachy", "baner_poludnie": "BanerMixPoludnie", "baner_duchy": "BanerMixDuchy", "baner_smoki": "BanerMixSmoki", "baner_sen": "BanerMixSen", "baner_final": "BanerMixFinal", "baner_bracia": "BanerMixBracia",
          "baner_rozdymka": "BanerMixRozdymka", "baner_mlot": "BanerMixMlot", "baner_ufo": "BanerMixUfo", "baner_planety": "BanerMixPlanety"}
BANERY = {k: v for k, v in BANERY.items() if os.path.exists(os.path.join(GRAF, "C11%s.png" % v))}  # czego jeszcze nie narysowano, tego nie ma też w Grafiki


def japonska():  # znaków japońskich nie ma w czcionce gry, więc Roblox bierze zastępczą
    d = os.path.join(os.environ["LOCALAPPDATA"], "Roblox", "Versions")
    jp = [os.path.join(d, v, "PlatformContent", "pc", "fonts", "NotoSansCJKjp-Regular.otf") for v in sorted(os.listdir(d))] if os.path.isdir(d) else []
    return next((p for p in reversed(jp) if os.path.exists(p)), r"C:\Windows\Fonts\YuGothB.ttc")


LAT, JP = [os.path.join(TU, "czcionki", "Silkscreen-%s.ttf" % n) for n in ("Regular", "Bold")], japonska()
_f = {}


def font(p, n):
    if (p, n) not in _f:
        _f[(p, n)] = ImageFont.truetype(p, n)
    return _f[(p, n)]


def gradient(g, w, h):  # (barwy h×w×3, krycie h×w)
    y, x = np.mgrid[0:h, 0:w]
    x, y = (x + 0.5) / w - 0.5 - g["ox"], (y + 0.5) / h - 0.5 - g["oy"]
    if g["typ"].endswith("Radial"):
        t = np.hypot(x * w, y * h) / (max(w, h) / 2 * g["sk"])
    elif g["typ"].endswith("Elliptical"):
        t = np.hypot(x * 2, y * 2) / g["sk"]
    else:
        a = math.radians(g["rot"])
        c, s = math.cos(a), math.sin(a)
        L = min(w / max(1e-6, abs(c)), h / max(1e-6, abs(s)))  # od krawędzi do krawędzi przez środek, tak liczy Roblox (zmierzone)
        t = (x * w * c + y * h * s) / L / g["sk"] + 0.5
    kt = [k[0] for k in g["k"]]
    kol = np.stack([np.interp(t, kt, [k[1][o] for k in g["k"]]) for o in range(3)], -1)
    return kol, 1 - np.interp(t, [q[0] for q in g["q"]], [q[1] for q in g["q"]])


def maska(w, h, r, ss=3):
    m = Image.new("L", (max(1, w * ss), max(1, h * ss)), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, w * ss - 1, h * ss - 1), radius=max(0, min(r, w / 2, h / 2)) * ss, fill=255)
    return np.asarray(m.resize((max(1, w), max(1, h)), Image.LANCZOS)).astype(float) / 255


class Malarz:
    def __init__(self, im, graf):
        self.im, self.graf, self.cache = im.convert("RGB"), graf, {}

    def naloz(self, kol, al, M, x0, y0, q):  # kafel w układzie elementu (q pikseli na jednostkę, początek x0,y0) → ekran
        al = np.clip(al, 0, 1)
        if al.max() < 0.004:
            return
        ka = Image.fromarray((np.clip(kol, 0, 1) * 255).astype("uint8"))
        ma = Image.fromarray((al * 255).astype("uint8"))
        a, b, c, d, e, f = M
        det = a * d - b * c
        if abs(det) < 1e-9:
            return
        W, H = self.im.size
        r = [(a * x + b * y + e, c * x + d * y + f) for x in (x0, x0 + ka.width / q) for y in (y0, y0 + ka.height / q)]
        lx, ly = max(0, int(min(p[0] for p in r)) - 1), max(0, int(min(p[1] for p in r)) - 1)
        px, py = min(W, int(max(p[0] for p in r)) + 2), min(H, int(max(p[1] for p in r)) + 2)
        if px <= lx or py <= ly:
            return
        ia, ib, ic, id_ = d / det, -b / det, -c / det, a / det
        ox, oy = lx - e, ly - f
        T = (ia * q, ib * q, (ia * ox + ib * oy - x0) * q, ic * q, id_ * q, (ic * ox + id_ * oy - y0) * q)
        roz = (px - lx, py - ly)
        ka, ma = ka.transform(roz, Image.AFFINE, T, Image.BICUBIC), ma.transform(roz, Image.AFFINE, T, Image.BICUBIC)
        self.im.paste(ka, (lx, ly), ma)

    def obraz(self, e, w, h):
        n = e["obraz"].lstrip("@")
        if n not in self.cache:
            self.cache[n] = Image.open(os.path.join(self.graf, "C11%s.png" % BANERY.get(n, n))).convert("RGBA")
        im = self.cache[n]
        if e.get("wyc"):
            x, y, a, b = e["wyc"]
            im = im.crop((int(x), int(y), int(x + a), int(y + b)))
        out = Image.new("RGBA", (w, h))
        if e["st"].endswith("Slice") and e.get("sc"):
            l, g, p, d = [int(v) for v in e["sc"]]
            s = e["ss"] * w / e["w"]
            X, Y = [0, l, p, im.width], [0, g, d, im.height]
            U = [0, round(l * s), w - round((im.width - p) * s), w]
            V = [0, round(g * s), h - round((im.height - d) * s), h]
            for i in range(3):
                for j in range(3):
                    if U[i + 1] > U[i] and V[j + 1] > V[j]:
                        out.paste(im.crop((X[i], Y[j], X[i + 1], Y[j + 1])).resize((U[i + 1] - U[i], V[j + 1] - V[j]), Image.LANCZOS), (U[i], V[j]))
        elif e["st"].endswith("Fit") or e["st"].endswith("Crop"):
            f = (min if e["st"].endswith("Fit") else max)(w / im.width, h / im.height)
            k = im.resize((max(1, round(im.width * f)), max(1, round(im.height * f))), Image.NEAREST if e.get("pix") else Image.LANCZOS)
            out.paste(k, ((w - k.width) // 2, (h - k.height) // 2))
        else:
            out = im.resize((w, h), Image.NEAREST if e.get("pix") else Image.LANCZOS)
        return np.asarray(out).astype(float) / 255

    def element(self, e):
        M, w, h = e["M"], e["w"], e["h"]
        sk = math.sqrt(abs(M[0] * M[3] - M[1] * M[2]))
        if w * sk < 0.5 or h * sk < 0.5:
            return
        q = min(sk * 1.5, 2600 / max(w, h))
        pw, ph = max(1, round(w * q)), max(1, round(h * q))
        gr = gradient(e["gr"], pw, ph) if e.get("gr") else None
        if e["tt"] < 0.995:
            for o in e["ob"]:
                if o["ramka"] and o["t"] < 0.99:
                    g = o["g"]
                    m = maska(round((w + 2 * g) * q), round((h + 2 * g) * q), (e["rog"] + (g if e["rog"] else 0)) * q)
                    self.naloz(np.ones(m.shape + (3,)) * o["k"], m * (1 - o["t"]), M, -g, -g, q)
            k, a = np.ones((ph, pw, 3)) * e["tlo"], maska(pw, ph, e["rog"] * q) * (1 - e["tt"])
            if gr:
                k, a = k * gr[0], a * gr[1]
            self.naloz(k, a, M, 0, 0, q)
        elif not e.get("tekst"):  # sama obwódka (fala)
            for o in e["ob"]:
                if o["ramka"] and o["t"] < 0.99:
                    g = o["g"]
                    m = maska(round((w + 2 * g) * q), round((h + 2 * g) * q), (e["rog"] + g) * q)
                    s = maska(pw, ph, e["rog"] * q)
                    b = round(g * q)
                    m[b:b + ph, b:b + pw] *= 1 - s[:m.shape[0] - b, :m.shape[1] - b]
                    self.naloz(np.ones(m.shape + (3,)) * o["k"], m * (1 - o["t"]), M, -g, -g, q)
        if e.get("obraz") and e["it"] < 0.99:
            x = self.obraz(e, pw, ph)
            k, a = x[..., :3] * e["ik"], x[..., 3] * (1 - e["it"])
            if gr:
                k, a = k * gr[0], a * gr[1]
            self.naloz(k, a, M, 0, 0, q)
        if e.get("tekst"):
            self.napis(e, q)

    def napis(self, e, q):
        t, w, h = e["tekst"], e["w"], e["h"] * (1 - e.get("pd", 0))
        jp = any(ord(c) > 0x2E80 for c in t)
        p = JP if jp else LAT[1 if e.get("gruba") else 0]
        f = font(p, 100)
        dl = f.getlength(t) / 100
        sk = math.sqrt(abs(e["M"][0] * e["M"][3] - e["M"][1] * e["M"][2]))
        wys = 1.448 if jp else sum(font(p, 200).getmetrics()) / 200
        n = min(h, 100 / max(0.01, sk)) / wys  # TextScaled: linia ma wysokość pisma, najwyżej 100 pikseli ekranu (zmierzone w Studio)
        n = e["stala"] / wys if e.get("stala") else min(n, w / max(0.01, dl))
        F = font(p, max(1, round(n * q)))
        ob = [o for o in e["ob"] if not o["ramka"]]
        g = max([o["g"] for o in ob] + [0])
        mg = g + 4
        kw, kh = round((w + 2 * mg) * q), round((h + 2 * mg) * q)
        sz = F.getlength(t)
        x = kw / 2 - sz / 2
        if e["wyr"].endswith("Left"):
            x = mg * q
        elif e["wyr"].endswith("Right"):
            x = kw - mg * q - sz
        for o in ob:
            m = Image.new("L", (kw, kh))
            ImageDraw.Draw(m).text((x, kh / 2), t, font=F, fill=255, anchor="lm", stroke_width=0 if o.get("miter") else round(o["g"] * q), stroke_fill=255)
            if o.get("miter") and round(o["g"] * q) > 0:  # kwadratowe rogi obrysu; filtr o boku 1 wywraca Pillow
                m = m.filter(ImageFilter.MaxFilter(2 * round(o["g"] * q) + 1))
            m = np.asarray(m) / 255
            self.naloz(np.ones((kh, kw, 3)) * o["k"], m * (1 - o["t"]), e["M"], -mg, -mg, q)
        m = Image.new("L", (kw, kh))
        ImageDraw.Draw(m).text((x, kh / 2), t, font=F, fill=255, anchor="lm")
        k, a = np.ones((kh, kw, 3)) * e["tk"], np.asarray(m) / 255 * (1 - e["ttr"])
        if e.get("gr"):
            K, A = gradient(e["gr"], kw, kh)
            k, a = k * K, a * A
        self.naloz(k, a, e["M"], -mg, -mg, q)


KOD = '''
local Klocki = require({ _mod = "Klocki" })
local Postac, Rzeczy, Notatnik, Ksiega = require({ _mod = "Postac" }), require({ _mod = "Rzeczy" }), require({ _mod = "Notatnik" }), require({ _mod = "Ksiega" })
local Skille, Katalog = require({ _mod = "Skille" }), require({ _mod = "Katalog" })
local SZER, WYS, PASEK = %(szer)d, %(wys)d, %(pasek)d
shared.pasek = PASEK
CurrentCamera.ViewportSize = { X = SZER, Y = WYS }
local skala = math.clamp(math.min(WYS / 580, SZER / 960), %(skmin)s, 1.6)
local swiat = nowy("Folder")
local function plyta(x, z, sx, sz, k, y)
	local p = nowy("Part")
	p.Size, p.CFrame, p.Color, p.Parent = v3(sx, 1, sz), CFrame.new(x, (y or 0) - 0.5, z), Color3.fromHex(k), swiat
end
plyta(0, 0, 160, 160, "86C95A", -0.06) -- trawa i jasny bruk
for i = -9, 9 do for j = -9, 9 do if (i + j) %% 2 == 0 then plyta(i * 5, j * 5, 4.9, 4.9, if (i * 3 + j) %% 4 == 0 then "E9D9C2" else "DFCBB2") end end end
local KAT_KOTKA = math.rad(%(kat)s)
local CK = CFrame.new(3, 0, -2) * CFrame.Angles(0, KAT_KOTKA, 0)
local kot = Postac.nowa(require({ _mod = "DaneKota" }), swiat, Skille.A["%(stroj)s"].szalik)
local buty = Rzeczy.buty()
if "%(but)s" ~= "" then
	buty:zaloz("%(but)s")
	buty:pokaz(swiat)
end
CK += v3(0, buty.wys, 0)
local KARTKA = "%(notes)s" == "kartka" -- RED THREAD: zamiast notatnika stara, wyrwana kartka (klient/Kartka.luau)
local Scena = if KARTKA then require({ _mod = "Kartka" }) else Notatnik
Scena.przygotuj("%(notes)s")
local m = if KARTKA then Scena.nowa(swiat) else Rzeczy.notatnik("%(notes)s", swiat)
local gui = nowy("ScreenGui")
local ks = Ksiega.nowy(gui)
ks.skala = function() return skala end
ks.przes = 0
rawset(ks.dom, "_p", ks.dom._p)
ks.dom._p.AbsoluteSize, ks.dom._p.AbsolutePosition = Vector2.new(SZER, WYS - PASEK), Vector2.new(0, 0)
ks.dom._p.Size = UDim2.fromScale(1, 1)
print(("ZBUDOWANE, siatek %%d, trojkatow %%d"):format(LICZ.siatki, LICZ.trojkaty))
local czasy = { %(czasy)s }
local W = { skill = "%(skill)s", rzadkosc = if "%(rzadkosc)s" ~= "" then "%(rzadkosc)s" else Katalog.wg.SKILLE["%(skill)s"].rzadkosc, szansa = %(szansa)s, nowy = %(nowy)s, rekord = %(rekord)s, gole = if KARTKA then Katalog.wg.SKILLE["%(skill)s"].gole else nil }
local RUCH, ODP, ZAM, DOTYK = %(ruch)s, %(odp)s, %(zamknij)s, %(dotyk)s
local TERAZ, NAJ, NAJT, BYLO = 0, 0, 0, {}
ks.dzwiek = function(co, klasa, i) print(("DZWIEK|%%.3f|%%s|%%s|%%s"):format(TERAZ, co, tostring(klasa), tostring(i))) end
local function ruchome() -- ile elementów ekranu zmieniło miejsce, obrót albo rozmiar od poprzedniej klatki (dzieci jadą z rodzicem)
	local n = 0
	local function idz(o)
		for _, d in o._dz do
			if d.Position and d._p.Visible ~= nil then
				if d.Visible then
					local s = d:FindFirstChildOfClass("UIScale")
					local k = ("%%.2f %%.3f %%.2f %%.3f %%.2f %%.2f %%.3f"):format(d.Position.X.Offset, d.Position.X.Scale, d.Position.Y.Offset, d.Rotation or 0, d.Size.X.Offset, d.Size.Y.Offset, if s then s.Scale else 1)
					if BYLO[d] and BYLO[d] ~= k then n += 1 end
					BYLO[d] = k
					idz(d)
				else
					BYLO[d] = nil
				end
			end
		end
	end
	idz(ks.dom)
	if n > NAJ then NAJ, NAJT = n, TERAZ end
end
local wlasna = { %(kamera)s }
local n, wyslane, GOT
local nr = 1
local DT = 1 / 60
local start = -1.2
local PRZES = 0 -- własne otwieranie rusza przed zerem zegara sceny: chwile sceny + PRZES = sekundy podglądu
local DLUGOSC = { nr = true, PYT_CO = true, ZNAK_CO = true, LOT = true }
local function czas(nazwa, v) return nazwa .. "=" .. ("%%.3f"):format(if DLUGOSC[nazwa] then v else v + PRZES) end
local function kadr(t)
	local kam, fov = CurrentCamera.CFrame, CurrentCamera.FieldOfView
	if #wlasna == 6 then kam, fov = CK * CFrame.lookAt(v3(wlasna[1], wlasna[2], wlasna[3]), v3(wlasna[4], wlasna[5], wlasna[6])), 50 end
	zrzut({ swiat, workspace }, t + 10, kam, fov)
	local cc = n and n.ef.cc
	if cc and cc.Enabled then print(("S|%%.3f|%%.4f %%.4f %%.4f %%.4f %%.4f %%.4f"):format(t + 10, cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor.R, cc.TintColor.G, cc.TintColor.B)) end
	if ks.dom.Visible then zrzutUI(t + 10, ks.dom, SZER, WYS, skala, PASEK) end
end
local LOB = CK * CFrame.new(0, 4.2, 0) * CFrame.Angles(0, math.rad(%(orbita)s), 0) * CFrame.Angles(math.rad(-22), 0, 0) * CFrame.new(0, 0, 25)
for k = 0, 9000 do
	local t = start + k * DT
	if nr > #czasy then break end
	if t < 0 then
		CurrentCamera.CFrame, CurrentCamera.FieldOfView = LOB, 55
		kot:ustaw(CK, { t = t + 20, dt = DT, bieg = RUCH, faza = t * 17, niesie = if KARTKA then 0 else 1, ped = CK.LookVector * 17 * RUCH })
		m:niesiony(kot.R)
	else
		TERAZ = t
		if not n then
			n = Scena.graj({ m = m })
			PRZES = -n.e
			ks:otworz(n)
		end
		local s = n:ustaw(t + 20, DT, CK)
		s.t, s.dt = t + 20, DT
		kot:ustaw(CK, s)
		n:rysuj(kot.R)
		CurrentCamera.CFrame, CurrentCamera.FieldOfView = n:kamera()
		if t >= ODP and not wyslane then
			wyslane = true
			n:wynik(W)
			ks:wynik(W, function() end)
			local o = n.os.T or n.os
			print(("odpowiedz %%.2f, beben staje %%.2f, wybuch %%.2f, znaki siadaja %%.2f, liczba pelna %%.2f, przyciski %%.2f"):format(t, o.STAJE + PRZES, o.WYBUCH + PRZES, o.SIADA + PRZES, o.PELNA + PRZES, o.GUZIKI + PRZES))
			local w = {}
			for nazwa, v in o do if type(v) == "number" then table.insert(w, czas(nazwa, v)) end end
			if n.os.T then
				for nazwa, v in n.os do if type(v) == "number" and v < 1e9 then table.insert(w, "Z_" .. czas(nazwa, v)) end end
			end
			for nr, v in o.SZCZEBLE do table.insert(w, czas("S" .. nr, v)) end
			table.insert(w, ("DLUZEJ=%%.3f"):format(PRZES + (if n.naj then n.naj.od + n.naj.akt + math.max(0, (n.naj.baner or 0) - 0.9) else 0))) -- o tyle dłużej wolno czekać na przyciski
			print("OS|" .. table.concat(w, " "))
		end
		if DOTYK and t >= DOTYK then
			DOTYK = nil
			n:przyspiesz()
		end
		if ks.gotowe and not GOT then
			GOT = true
			print(("PRZYCISKI po %%.2f s"):format(t))
		end
		if ZAM and t >= ZAM and not n.zo then n:zamknij() ks:koniecNotatnika(false) end
		ks:klatka(t)
		ruchome()
	end
	buty:ustaw(kot.R)
	while nr <= #czasy and t + DT / 2 >= czasy[nr] do
		kadr(czasy[nr])
		nr += 1
	end
	if SPRAWDZ and t >= 0 then SPRAWDZ(t, kot, m, n) end
end
print(("RUCHOME najwiecej %%d elementow ekranu naraz (po %%.2f s)"):format(NAJ, NAJT))
'''


def modul(n, f):
    s = open(f, encoding="utf-8").read()
    return 'MOD["%s"] = function(script)\n%s\nend' % (n, s)


NAJ = dict(re.findall(r'(\w+) = "(Naj\w+)"', open(os.path.join(Z, "klient", "NotatnikNajlepsze", "init.luau"), encoding="utf-8").read()))  # skill → moduł jego własnej sceny


def sklej(o):
    out = [open(os.path.join(TU, "rbx.luau"), encoding="utf-8").read(), open(os.path.join(TU, "rbx_ui.luau"), encoding="utf-8").read(), "local SPRAWDZ"]
    w = lambda *a: os.path.join(Z, *a)
    pl = {"Klocki": w("pojedynek", "Wspolne", "Klocki.luau"), "Cegielki": w("pojedynek", "Wspolne", "Cegielki.luau"), "Modele": w("wspolne", "Modele", "init.luau"), "DaneKota": w("pojedynek", "Ataki", o["stroj"], "DaneKota.luau"),
          "Baza": w("klient", "Interfejs", "Baza.luau"), "Kafle": w("klient", "Interfejs", "Kafle.luau"), "Ksiega": w("klient", "Interfejs", "Ksiega.luau"), "Notatnik": w("klient", "Notatnik.luau"), "NotatnikEfekty": w("klient", "NotatnikEfekty.luau"), "Godla": w("pojedynek", "Wspolne", "Godla.luau"), "Rzeczy": w("klient", "Rzeczy.luau"),
          **({"Kartka": w("klient", "Kartka.luau"), "KartkaDane": w("klient", "KartkaDane.luau")} if o["notes"] == "kartka" else {o["notes"]: w("wspolne", "Modele", "Notatniki", o["notes"] + ".luau")})}
    for n in ("Postac", "Katalog", "Oferta", "Wzory", "Skille", "Liczby", "Atlas"):
        pl[n] = w("wspolne", n + ".luau")
    if o["but"]:
        pl[o["but"]], pl["Lustro"] = w("wspolne", "Modele", "Buty", o["but"] + ".luau"), w("wspolne", "Modele", "Buty", "Lustro.luau")
    # własne otwieranie i własna scena najlepszego skilla: tylko te, które grają; reszta jest pusta, więc cudzy niedokończony moduł niczego tu nie psuje
    pl["NotatnikOtwarcia"], pl["NotatnikNajlepsze"] = w("klient", "NotatnikOtwarcia", "init.luau"), w("klient", "NotatnikNajlepsze", "init.luau")
    pl.update({"Otwarcie%d" % i: w("klient", "NotatnikOtwarcia", "Otwarcie%d.luau" % i) if o["notes"] == "notes%d" % i else None for i in range(1, 12)})
    pl.update({n: w("klient", "NotatnikNajlepsze", n + ".luau") if k == o["skill"] else None for k, n in NAJ.items()})
    if o["skill"] in NAJ:  # rzeźby z plansz starcia, żeby scena skilla mogła pokazać prawdziwego smoka, pociąg albo rydwan
        at = w("pojedynek", "Ataki", o["skill"])
        pl.update({f[:-5]: os.path.join(at, f) for f in os.listdir(at) if f.startswith("Dane") and f != "DaneKota.luau"})
    out += [modul(n, f) if f else 'MOD["%s"] = function() return false end' % n for n, f in pl.items()]
    nazwy = set(re.findall(r"^\s*(\w+) = \"rbx", open(w("wspolne", "Grafiki.luau"), encoding="utf-8").read(), re.M)) - set(BANERY) | (set() if o["bez-banera"] else set(BANERY))
    out.append('MOD["Grafiki"] = function() return { %s } end' % ", ".join('%s = "@%s"' % (n, n) for n in sorted(nazwy)))
    out.append(o.get("dodatek") or "")
    out.append(KOD % o)
    return "\n".join(out)


USTAW = {"szer": 960, "wys": 540, "pasek": 0, "kat": "35", "but": "", "szansa": "0", "odp": "0.35", "kamera": "", "ruch": "0", "zamknij": "nil", "dotyk": "nil", "nowy": "true", "rekord": "nil", "orbita": "150", "skmin": "0.62", "rzadkosc": "", "dodatek": "", "bez-banera": False}


def rob(folder, notes, stroj, skill, czasy, **op):
    o = dict(USTAW)
    o.update(op)
    o.update(notes=notes, stroj=stroj, skill=skill, czasy=", ".join("%.3f" % c for c in czasy))
    if o["szansa"] == "0":  # taka sama liczba jak z serwera
        o["szansa"] = 'require({ _mod = "Wzory" }).szansaSkilla("%s")' % skill
    os.makedirs(folder, exist_ok=True)
    p, d = os.path.join(folder, "_n.luau"), os.path.join(folder, "_n.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(sklej(o))
    b = P.luau(p, d)
    if b:
        print("BLAD", b[:3000])
    ui, reszta, info, swiatlo = {}, [], [], {}
    for l in open(d, encoding="utf-8"):
        if l.startswith("U|"):
            _, t, e = l.split("|", 2)
            ui.setdefault(round(float(t) * 100), []).append(json.loads(e))
        elif l.startswith("S|"):
            _, t, e = l.split("|")
            swiatlo[round(float(t) * 100)] = [float(v) for v in e.split()]
        elif not (o.get("gladka") and l.startswith("P|blok|4.9000 1.0000 4.9000|")):  # jasne płyty podłogi są tylko w podglądzie; przy szybkiej kamerze same migają
            reszta.append(l)
            if l[:2] not in ("P|", "B|", "M|", "F|", "E|"):
                info.append(l.rstrip())
    open(d, "w", encoding="utf-8").writelines(reszta)
    if not o.get("cicho"):
        print("\n".join(info[0 if o.get("wszystko") else -60:]))
    subprocess.run(["node", os.path.join(TU, "maluj.js"), d, folder, str(o["szer"]), str(o["wys"])], capture_output=True)
    im = []
    for c in czasy:
        nr = round((c + 10) * 100)
        f = os.path.join(folder, "k%04d.ppm" % nr)
        if not os.path.exists(f):
            continue
        x = Image.open(f).convert("RGB")
        os.remove(f)
        if nr in swiatlo:
            x = przygas(x, swiatlo[nr])
        if nr in ui and not o.get("bez_ui"):
            ma = Malarz(x, GRAF)
            for e in ui[nr]:
                ma.element(e)
            x = ma.im
        im.append((c, x))
    return im


# wiersze plansz i testu: (notatnik, skill, klasa). Pierwsze sześć: po jednym na klasę. Klasę liczy Wzory.klasaSkilla; test sprawdza, czy scena ma taką samą. Klasę 7 ma tylko smoki (OMEGA)
KLASY = [("notes1", "dzwiek", 1), ("notes1", "klebek", 2), ("notes2", "czas", 3), ("notes4", "grom", 4), ("notes1", "smok", 5), ("notes5", "skrzydla", 6), ("notes4", "feniks", 6),
         ("notes7", "otchlan", 8), ("notes8", "lotos", 8), ("notes9", "geneza", 8), ("notes7", "kraken", 4), ("notes8", "pixel", 5), ("notes9", "ksiezyc", 5),
         ("notes10", "karty", 4), ("notes10", "lustro", 5), ("notes10", "szachy", 6), ("notes10", "sen", 8), ("notes11", "poludnie", 4), ("notes11", "duchy", 5), ("notes11", "smoki", 7), ("notes11", "final", 8),
         ("notes2", "smok", 5), ("notes3", "lod", 5), ("notes6", "lew", 5), ("notes7", "cien", 6), ("notes8", "pociag", 6), ("notes9", "rydwan", 6),
         ("kartka", "bracia", 6),  # RED THREAD za 77 goli: scena z wyrwaną kartką; nowe wiersze tylko na końcu: numery są w poleceniach
         ("notes4", "rozdymka", 5), ("notes5", "mlot", 4), ("notes6", "ufo", 4), ("notes6", "planety", 5)]
CHWILE = ["STAJE-0.12", "WYBUCH-0.12", "WYBUCH+0.08", "GODLO+0.06", "BANER-0.10", "SIADA-0.15", "PELNA+0.15", "T:GUZIKI+0.6"]  # T: ekran telefonu 667 × 375


def chwile(notes, skill, folder, **op):  # wszystkie chwile sceny (n.os): { nazwa: sekundy }
    p, d = os.path.join(folder, "_os.luau"), os.path.join(folder, "_os.txt")
    o = dict(USTAW, notes=notes, stroj="zwykly", skill=skill, czasy="0.6")
    o.update(op)
    if o["szansa"] == "0":
        o["szansa"] = 'require({ _mod = "Wzory" }).szansaSkilla("%s")' % skill
    os.makedirs(folder, exist_ok=True)
    open(p, "w", encoding="utf-8", newline="\n").write(sklej(o))
    b = P.luau(p, d)
    w = re.search(r"^OS\|(.*)$", open(d, encoding="utf-8").read(), re.M)
    if not w:
        raise SystemExit("BLAD " + b[:3000])
    return {k: float(v) for k, v in (x.split("=") for x in w[1].split())}


def kiedy(k, o):  # "WYBUCH+0.1" albo "2.5" → sekunda sceny
    m = re.fullmatch(r"([A-Za-z]\w*)?([+-]?[\d.]+)?", k)
    return round(max(0, (o[m[1]] if m[1] else 0) + float(m[2] or 0)), 3)


def klasy(folder, kolumny=CHWILE, ktore=range(1, 7), kol=360):  # plansza zbiorcza: klasy w wierszach, najważniejsze chwile w kolumnach
    kh = round(kol * 540 / 960)
    A = Image.new("RGB", (kol * len(kolumny), kh * len(ktore)))
    for r, nr in enumerate(ktore):
        notes, skill, kl = KLASY[nr - 1]
        o = chwile(notes, skill, folder)
        for tel, roz in ((False, (960, 540)), (True, (667, 375))):
            t = {i: kiedy(k.removeprefix("T:"), o) for i, k in enumerate(kolumny) if k.startswith("T:") == tel}
            if not t:
                continue
            for c, x in rob(os.path.join(folder, "k%d" % nr), notes, "zwykly", skill, sorted(set(t.values())), cicho=True, szer=roz[0], wys=roz[1]):
                for i, v in t.items():
                    if v == c:
                        y = x.resize((kol, kh), Image.LANCZOS)
                        ImageDraw.Draw(y).text((5, kh - 13), "%s  %.2f s" % (kolumny[i], c), fill="white", stroke_width=2, stroke_fill="black")
                        A.paste(y, (i * kol, r * kh))
    return A


# PRÓBA bez rysowania: co klatkę liczy części, które się ruszyły; na końcu mówi, czy wszystko się zamknęło
TEST = """
local BYLY, NAJS, NAJST, KONIEC = {}, 0, 0, false
local KL, DZIEN = 0, false
local function widacPlac(n) -- promienie z brzegów szerokiego ekranu (2.16): czy któryś mija nocną ścianę i nie trafia w pobliską ziemię
	local C, th = CurrentCamera.CFrame, math.tan(math.rad(CurrentCamera.FieldOfView / 2))
	for q = 0, 23 do
		local sx, sy = if q < 8 then -1 elseif q < 16 then 1 else (q - 19.5) / 4, if q < 16 then 1 - (q % 8) / 8 else 1
		local d = (C.RightVector * (sx * th * 2.16) + C.UpVector * (sy * th) + C.LookVector).Unit
		local traf = d.Y < -1e-4 and (C.Position.Y - n.cf.Position.Y) / -d.Y < 55
		for i, k in n.ef.noc do
			if traf then break end
			local a, b, r = n.ef.nocCf[i]:PointToObjectSpace(C.Position), n.ef.nocCf[i]:VectorToObjectSpace(d), k.Size / 2
			local z = if math.abs(b.Z) > 1e-6 then -a.Z / b.Z else -1 -- klocek jest cienki, wystarczy jego środkowa płaszczyzna
			traf = z > 0 and math.abs(a.X + b.X * z) <= r.X + 0.4 and math.abs(a.Y + b.Y * z) <= r.Y + 0.4
		end
		if not traf then return true end
	end
	return false
end
SPRAWDZ = function(t, kot, m, n)
	KL += 1
	if KL % 6 == 0 and not DZIEN and (n.ef.nocU or 0) > 1.2 and not n.zo and widacPlac(n) then
		DZIEN = true
		print(("DZIEN|%.2f"):format(t))
	end
	local ile = 0
	for _, d in n.ef.dom:GetChildren() do
		if not d.Position then continue end
		local p = d.CFrame.Position
		local w = BYLY[d]
		if w and (w - p).Magnitude > 1e-4 and p.Y < 2000 then ile += 1 end
		BYLY[d] = p
	end
	if ile > NAJS then NAJS, NAJST = ile, t end
	if n.koniec and not KONIEC then
		KONIEC = true
		n:usun()
		print(("SWIAT|%d|%.2f"):format(NAJS, NAJST))
		print("KONIEC")
	end
end
"""
# granice: ile sekund do przycisków (bez dotykania, odpowiedź po 0,35 s), ile elementów ekranu i części świata naraz
DO_PRZYCISKOW, UI_NAJ, SWIAT_NAJ = (3.6, 4.4, 5.4, 6.4, 7.5, 11.8, 13.0, 22.5), 66, 90
SEKRET = {"rysa": 3, "rozpad": 1, "wstecz": 15, "pytajnik": 3, "zbiera": 1, "znak": 4}  # ile razy każdy ma zagrać
# dźwięki, które ma tylko jeden sekret, bo tylko u niego to widać
WLASNE = {"otchlan": {"cien": 1, "wieloryb": 1, "plusk": 1}, "lotos": {"platek": 1, "pedzel": 4}, "geneza": {"serce": 3, "lapa": 1}, "sen": {"ksiezyc": 1}, "final": {"olowek": 4, "wstazka": 1, "zakladka": 1}}
NOWE = {"waha", "cisza", "peka", "godlo", "korona", "ziemia"} | set(SEKRET)


def proba(folder, nr, **op):  # → (wiersz, lista błędów)
    notes, skill, kl = KLASY[nr - 1]
    o = dict(USTAW, notes=notes, stroj="zwykly", skill=skill, czasy="33" if kl == 8 else "26" if kl > 4 else "22", dodatek=TEST, zamknij="25" if kl == 8 else "18" if kl > 4 else "14.5")  # od klasy 5 wzwyż bywa własna scena najlepszego skilla
    o.update(op)
    o["szansa"] = 'require({ _mod = "Wzory" }).szansaSkilla("%s")' % skill
    os.makedirs(folder, exist_ok=True)
    p, d = os.path.join(folder, "_t%d.luau" % nr), os.path.join(folder, "_t%d.txt" % nr)
    open(p, "w", encoding="utf-8", newline="\n").write(sklej(o))
    b = P.luau(p, d)
    x = open(d, encoding="utf-8").read()
    for f in (p, d):
        os.remove(f)
    if b:
        return "", [b[:600]]
    os_ = {k: float(v) for k, v in (q.split("=") for q in re.search(r"^OS\|(.*)$", x, re.M)[1].split())}
    dzw = [l.split("|")[1:] for l in x.splitlines() if l.startswith("DZWIEK|")]
    ui = re.search(r"RUCHOME najwiecej (\d+) .*po ([\d.]+)", x)
    sw = re.search(r"^SWIAT\|(\d+)\|([\d.]+)", x, re.M)
    pr = re.search(r"PRZYCISKI po ([\d.]+)", x)
    zle = []
    if not sw or "KONIEC" not in x:
        zle.append("scena się nie zamknęła")
    if not pr:
        zle.append("nie ma przycisków")
    if "\nDZIEN|" in x:
        zle.append("na szerokim ekranie widać plac zza nocnej ściany (po %s s)" % re.search(r"^DZIEN\|(.*)$", x, re.M)[1])
    if [float(q[0]) for q in dzw] != sorted(float(q[0]) for q in dzw):
        zle.append("dźwięki nie po kolei")
    if os_["nr"] != kl:
        zle.append("klasa %d, ma być %d" % (os_["nr"], kl))
    ma = {q[1] for q in dzw}
    ch = {"cisza", "godlo"} | ({"ziemia"} if kl > 1 else set()) | ({"waha"} if kl > 2 and notes != "kartka" else set()) | ({"korona"} | ({"peka"} if notes != "kartka" else set()) if kl in (6, 7) else set()) | ({"korona"} | set(SEKRET) if kl == 8 else set())
    if ma & NOWE != ch:
        zle.append("dźwięki: jest %s, ma być %s" % (sorted(ma & NOWE), sorted(ch)))
    if kl == 8:
        obce = ma & {co for s, w in WLASNE.items() if s != skill for co in w}
        if obce:
            zle.append("dźwięki innego sekretu: %s" % sorted(obce))
        for co, ile in (SEKRET | WLASNE[skill]).items():
            if sum(q[1] == co for q in dzw) != ile:
                zle.append("dźwięk %s: %d razy, ma być %d" % (co, sum(q[1] == co for q in dzw), ile))
        if [q[1] for q in dzw].count("baner") != 2 or [q[1] for q in dzw].count("litera") != 8:
            zle.append("dwa banery i osiem znaków: jest %d i %d" % ([q[1] for q in dzw].count("baner"), [q[1] for q in dzw].count("litera")))
    if int(ui[1]) > UI_NAJ:
        zle.append("ekran: %s elementów naraz (po %s s)" % (ui[1], ui[2]))
    if sw and int(sw[1]) > SWIAT_NAJ:
        zle.append("świat: %s części naraz (po %s s)" % (sw[1], sw[2]))
    if op.get("odp", "0.35") == "0.35" and "dotyk" not in op and pr and float(pr[1]) > DO_PRZYCISKOW[kl - 1] + os_["DLUZEJ"]:
        zle.append("za długo: przyciski po %s s" % pr[1])
    return "przyciski %5s s · ekran %s · świat %s" % (pr and pr[1], ui[1], sw and sw[1]), zle


def test(folder, czesc=(1, 1)):  # czesc (2, 3): co trzecia scena od drugiej, żeby części mogły iść równolegle
    ile, lp = 0, 0
    for opis, op in (("nowy", {}), ("dotyk od początku", {"dotyk": "0.4"}), ("powtórka, serwer po 2,5 s, dotyk", {"nowy": "false", "odp": "2.5", "dotyk": "2.8"})):
        for nr in range(1, len(KLASY) + 1) if not op else (1, 2, 3, 4, 5, 6, 8, 9, 10, 17, 21) if op["dotyk"] == "0.4" else (3, 6, 8, 9, 10, 17, 21):  # późna odpowiedź serwera: rzadka, MYTHIC i SECRET
            lp += 1
            if lp % czesc[1] != czesc[0] % czesc[1]:
                continue
            w, zle = proba(folder, nr, **op)
            ile += len(zle)
            print("%-34s klasa %d %-8s %s%s" % (opis, KLASY[nr - 1][2], KLASY[nr - 1][1], w, "".join("\n    BŁĄD " + q for q in zle)), flush=True)
    print("NOTATNIK: " + ("dobrze" if not ile else "%d błędów" % ile))
    return ile


def przygas(x, s):  # ColorCorrectionEffect: jasność, kontrast, nasycenie, odcień
    a = np.asarray(x).astype(float) / 255 * np.array(s[3:6])
    a = (a - 0.5) * (1 + s[1]) + 0.5 + s[0]
    g = (a @ [0.299, 0.587, 0.114])[..., None]
    return Image.fromarray((np.clip(g + (a - g) * (1 + s[2]), 0, 1) * 255).astype("uint8"))


def plansza(im, kol, plik, skala=1.0):
    if not im:
        return
    w, h = im[0][1].size
    w, h = int(w * skala), int(h * skala)
    A = Image.new("RGB", (w * kol, h * ((len(im) + kol - 1) // kol)))
    for i, (c, x) in enumerate(im):
        x = x.resize((w, h), Image.LANCZOS) if skala != 1 else x.copy()
        ImageDraw.Draw(x).text((6, h - 14), "%.2f s" % c, fill="white", stroke_width=2, stroke_fill="black")
        A.paste(x, (i % kol * w, i // kol * h))
    A.save(plik, quality=90)
    print(plik, A.size)


def migot(im):  # błysk = para przeciwnych zmian jasności o co najmniej 10%, gdy ciemniejszy stan jest poniżej 0.8 (WCAG 2.3.1); liczone w polach 10 × 10 pikseli
    def jasnosc(x):
        a = np.asarray(x.resize((x.width // 10, x.height // 10), Image.BOX)).astype(float) / 255
        a = np.where(a <= 0.04045, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
        return a @ [0.2126, 0.7152, 0.0722]
    cz, L = [c for c, _ in im], np.stack([jasnosc(x) for _, x in im])
    _, h, w = L.shape
    zm = [[[] for _ in range(w)] for _ in range(h)]  # chwile zmian w każdym polu
    zn = [[[] for _ in range(w)] for _ in range(h)]  # te same chwile z kierunkiem: 1 jaśniej, -1 ciemniej
    for y in range(h):
        for x in range(w):
            v = L[:, y, x]
            skraj, kier = v[0], 0
            for i in range(1, len(v)):
                if kier >= 0 and v[i] > skraj or kier <= 0 and v[i] < skraj:
                    if kier != 0:
                        skraj = v[i]
                    elif abs(v[i] - v[0]) >= 0.1:
                        kier, skraj = (1 if v[i] > v[0] else -1), v[i]
                        zm[y][x].append(cz[i])
                        zn[y][x].append((cz[i], kier))
                elif abs(v[i] - skraj) >= 0.1 and min(v[i], skraj) < 0.8:
                    kier, skraj = -kier, v[i]
                    zm[y][x].append(cz[i])
                    zn[y][x].append((cz[i], kier))
    naj, kiedy = 0, 0
    for t in cz:
        ile = sum(1 for r in zm for p in r if sum(t <= q < t + 1 for q in p) > 6)
        if ile / (h * w) > naj:
            naj, kiedy = ile / (h * w), t
    print("MIGOT najwiecej %.1f%% ekranu blyska czesciej niz 3 razy na sekunde (od %.2f s); srednia jasnosc %.2f-%.2f" % (100 * naj, kiedy, L.mean((1, 2)).min(), L.mean((1, 2)).max()))
    # to samo według normy: błysk to zmiana w tę i z powrotem w tych samych polach, które naraz (w 0,1 s) zajmują co najmniej ćwierć ekranu. Kostka lecąca przez ekran zapala kolejne pola po kolei
    przejscia, ost, pola = [], 0, None
    for t in cz:
        for z in ((1, -1) if ost == 0 else (-ost,)):
            teraz = {}
            for y in range(h):
                for x in range(w):
                    if pola is None or (y, x) in pola:
                        q = [q for q, k in zn[y][x] if k == z and t <= q < t + 0.1 and (pola is None or q > pola[y, x])]
                        if q:
                            teraz[y, x] = q[0]
            if len(teraz) >= 0.25 * h * w:
                ost, pola = z, teraz
                przejscia.append((t, z))
                break
    ile = max([sum(t <= q < t + 1 for q, _ in przejscia) for t in cz] or [0])
    print("NARAZ cwierc ekranu: najwiecej %.1f blysku na sekunde (dozwolone 3); zmiany przy %s" % (ile / 2, " ".join("%.2f%s" % (q, "+" if z > 0 else "-") for q, z in przejscia)))


def main():
    a = sys.argv[1:]
    if "--test" in a:
        import tempfile
        with tempfile.TemporaryDirectory() as f:
            sys.exit(1 if test(f, tuple(map(int, a[a.index("--czesc") + 1].split("/"))) if "--czesc" in a else (1, 1)) else 0)
    if "--klasy" in a:
        a.remove("--klasy")
        ktore = [int(x) for x in a[1].split(",")] if len(a) > 1 else range(1, 7)
        t0 = time.time()
        A = klasy(a[0], a[2:] or CHWILE, ktore)
        A.save(os.path.join(a[0], "klasy.jpg"), quality=90)
        print(os.path.join(a[0], "klasy.jpg"), A.size, "%.1f s" % (time.time() - t0))
        return
    op = {"--roz": "960x540", "--kol": "4", "--kat": "35", "--szansa": "0", "--odp": "0.35", "--but": "", "--kamera": "", "--ruch": "0", "--zamknij": "nil", "--dotyk": "nil", "--orbita": "150", "--skala": "1", "--pasek": "0", "--plik": "plansza.jpg", "--rzadkosc": "", "--rekord": "nil"}
    flagi = {f: f in a for f in ("--bez-ui", "--bez-banera", "--stary", "--migot")}
    a = [x for x in a if x not in flagi]
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    czasy = []
    for c in a[4:]:
        if ":" in c:
            x, y, z = map(float, c.split(":"))
            czasy += [x + i * z for i in range(int(round((y - x) / z)) + 1)]
        else:
            czasy.append(float(c))
    sz, wy = map(int, op["--roz"].split("x"))
    t0 = time.time()
    im = rob(a[0], a[1], a[2], a[3], czasy, gladka=flagi["--migot"], szer=sz, wys=wy, bez_ui=flagi["--bez-ui"], nowy="false" if flagi["--stary"] else "true", skmin="0" if flagi["--migot"] else "0.62", **{"bez-banera": flagi["--bez-banera"]},
             **{k[2:]: op[k] for k in ("--kat", "--szansa", "--odp", "--but", "--kamera", "--ruch", "--zamknij", "--dotyk", "--orbita", "--rzadkosc", "--rekord")}, pasek=int(op["--pasek"]))
    if flagi["--migot"]:
        migot(im)
        print("%.1f s" % (time.time() - t0))
        return
    plansza(im, int(op["--kol"]), os.path.join(a[0], op["--plik"]), float(op["--skala"]))
    print("%.1f s" % (time.time() - t0))


if __name__ == "__main__":
    main()
