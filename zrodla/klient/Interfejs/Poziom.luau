-- Pasek poziomu z klocków: po lewej „LEVEL 7”, po prawej postęp „1/10” albo „1.2K/50K”. Rama i zielone klocki są z atlasu (B.pasek), a okienko odsłania ich tyle, ile postępu.
-- Pasek rośnie o tyle, ile daje kopnięcie (Wzory.xpZaKopniecie), a nad prawym końcem wyskakuje na chwilę „+160”. Jedno kopnięcie nową bramką może dać kilkanaście poziomów naraz:
-- pasek dobija do końca raz, numer przeskakuje od razu na właściwy i dopiero wtedy rusza reszta.
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local max, abs, exp, clamp = math.max, math.abs, math.exp, math.clamp
local skrot = Liczby.skrot
local P = { WYS = 40 } -- wysokość paska
P.__index = P
local TRZYMA = 0.26 -- przy awansie: tyle sekund stoi pełny, a jasny błysk (na samym pasku, nie na ekranie) w tym czasie gaśnie
local BRZEG, GRUBE = 8, 24 -- rama paska i wysokość wypełnienia
local PLUS = 0.8 -- tyle sekund widać „+160”
local CISZA = 4 -- „LEVEL 12!” na środku ekranu najwyżej raz na tyle sekund: poziomy tuż po kupnie bramki lecą co kilka kopnięć, więc napis pokazuje od razu najnowszy
local function krotko(n) -- trzy cyfry i litera: 12.34K → 12.3K, 123.4K → 123K; do 9999 cała liczba
	local c, litera = skrot(n):match("^([%d.]+)(%a+)$")
	if not c then return skrot(n) end
	c = c:sub(1, if c:find(".", 1, true) then 4 else 3)
	if c:find(".", 1, true) then c = c:gsub("0+$", ""):gsub("%.$", "") end
	return c .. litera
end

function P.nowy(rodzic)
	local s = setmetatable({ x = 0, trzyma = 0, plus = 0, cisza = 0 }, P)
	s.p = B.pasek(rodzic, { Name = "Pasek", AnchorPoint = V2(0.5, 1), Szer = 240, Barwa = "G" })
	s.dom, s.wyp = s.p.dom, s.p.wyp
	s.czolo = B.ramka(s.wyp, { Name = "Czolo", AnchorPoint = V2(1, 0), Position = US(1, 0), Size = U2(0, B.U, 1, 0), BackgroundTransparency = 0, BackgroundColor3 = RGB(176, 236, 104), ZIndex = 2 })
	s.blaskO = B.ramka(s.dom, { Name = "Blask", Position = UO(BRZEG, BRZEG), Size = U2(1, -2 * BRZEG, 0, GRUBE), BackgroundColor3 = RGB(255, 250, 200), ZIndex = 3, Visible = false })
	s.lewyT = B.napis(s.dom, { Name = "Poziom", Text = "", Px = 3, Szer = 170, Do = "Left", Position = U2(0, 16, 0.5, 0), ZIndex = 4 })
	s.prawyT = B.napis(s.dom, { Name = "Postep", Text = "", Px = 3, Szer = 230, Do = "Right", Position = U2(1, -13, 0.5, 0), ZIndex = 4 })
	s.plusT = B.napis(s.dom, { Name = "Przybylo", Text = "", Px = 3, Szer = 200, Do = "Left", Position = U2(1, 10, 0.5, 6), TextColor3 = B.ZLOTO, ZIndex = 5, Visible = false })
	return s
end

function P:szerokosc(szer)
	if szer == self.szer then return end
	self.szer = szer
	self.p.szerokosc(szer)
	self:_rysuj()
end
function P:potrzeba() -- szerokość, przy której oba napisy się nie stykają; skokami, żeby pasek nie drgał przy każdym kopnięciu
	local najw = krotko(max(self.pelny or 10, self.xpMax or 10)) -- w czasie awansu od razu miejsce na nowy, dłuższy napis
	najw = najw:gsub("%d", "8") -- „1K/50K” i „49.9K/50K” na tym samym poziomie dostają tę samą szerokość
	if najw:find("%a") then najw = najw:gsub("[%d.]", "") najw = "88.8" .. najw end
	return math.ceil((B.szer("LEVEL " .. skrot(max(self.poziom or 1, self.cel or 1)), 3) + B.szer(najw .. "/" .. najw, 3) + 60) / 40) * 40
end
function P:_rysuj() -- x: 0–1; płynnie, a nie co klocek: rośnie przy każdym kopnięciu
	local w = self.x * (self.dom.Size.X.Offset - 2 * BRZEG)
	self.wyp.Size, self.wyp.Visible = UO(w, GRUBE), w >= 1
	self.czolo.Visible = self.x < 1
end
function P:_napisy(xp, xpMax)
	self.pelny = xpMax -- długość paska na poziomie, który właśnie widać
	self.lewyT.Text = "LEVEL " .. skrot(self.poziom)
	self.prawyT.Text = krotko(xp) .. "/" .. krotko(xpMax)
end

local function przybylo(poziom, xp, nowy, nowyXp) -- ile doszło między dwoma stanami; nil, gdy to nie trening (panel admina, reset)
	if nowy < poziom or nowy - poziom > 1000 then return nil end
	local ile = nowyXp - xp
	for p = poziom, nowy - 1 do ile += Wzory.xpMax(p) end
	return if ile > 0 then ile else nil
end
-- stan z serwera; pasek dochodzi do niego w `klatka`. Przy awansie napisy czekają, aż wypełnienie dobije do końca.
function P:stan(poziom, xp, xpMax)
	local ile = if self.xp then przybylo(self.cel, self.xp, poziom, xp) else nil
	if ile then self.plusT.Text, self.plus = "+" .. krotko(ile), PLUS end
	if self.xp and poziom == self.cel and xp > self.xp then B.podskok(self.prawyT, 1.2) end -- kopnięcie się liczy: liczba podskakuje
	self.cel, self.xp, self.xpMax = poziom, xp, max(1, xpMax)
	if not self.poziom or poziom < self.poziom then -- pierwszy raz albo wyzerowany: bez ruchu
		self.poziom, self.x, self.trzyma, self.blaskO.Visible = poziom, clamp(xp / self.xpMax, 0, 1), 0, false
		self:_rysuj()
	end
	if poziom > self.poziom then self:_napisy(self.pelny, self.pelny) else self:_napisy(xp, self.xpMax) end
end

-- jedna klatka; zwraca numer nowego poziomu, gdy pasek dobił do końca i od poprzedniego napisu minęło dość czasu
function P:klatka(dt)
	if not self.poziom then return nil end
	self.cisza = max(0, self.cisza - dt)
	if self.plus > 0 or self.plusT.Visible then -- wyskakuje, chwilę stoi i gaśnie w górze
		self.plus = max(0, self.plus - dt)
		local u = 1 - self.plus / PLUS
		self.plusT.Visible = self.plus > 0
		self.plusT.Position = U2(1, 10, 0.5, 6 - 10 * (1 - (1 - u) ^ 3)) -- z prawej strony paska: nad nim stoi podpowiedź
		self.plusT.TextTransparency = clamp((u - 0.6) / 0.4, 0, 1)
		self.plusT.UIStroke.Transparency = self.plusT.TextTransparency
	end
	self:_ruch(dt)
	if self.ogloszenie and self.cisza <= 0 then
		local nr = self.ogloszenie
		self.ogloszenie, self.cisza = nil, CISZA
		return nr
	end
	return nil
end
function P:_ruch(dt)
	if self.trzyma > 0 then
		self.trzyma -= dt
		self.blaskO.Visible, self.blaskO.BackgroundTransparency = self.trzyma > 0, 1 - 0.8 * max(0, self.trzyma / TRZYMA)
		if self.trzyma <= 0 then
			self.x = 0
			self:_rysuj()
		end
		return
	end
	local awans = self.cel > self.poziom
	local cel = if awans then 1 else clamp(self.xp / self.xpMax, 0, 1)
	local d = cel - self.x
	if d ~= 0 then
		local krok = max(abs(d) * (1 - exp(-dt * (if awans then 15 else 9))), 0.12 * dt) -- najmniejszy krok: ruch zawsze się kończy
		self.x = if abs(d) <= krok then cel elseif d > 0 then self.x + krok else self.x - krok
		if awans and self.x > 0.985 then self.x = 1 end
		self:_rysuj()
	end
	if not awans or self.x < 1 then return end
	self.poziom, self.trzyma, self.ogloszenie = self.cel, TRZYMA, self.cel
	self:_napisy(self.xp, self.xpMax)
	B.podskok(self.dom, 1.12)
end
return P
