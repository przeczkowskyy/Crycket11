-- Pasek poziomu: pastylka z w pełni okrągłymi końcami, po lewej „LEVEL 7”, po prawej postęp „1/10”.
-- Wypełnienie to zawsze cała pastylka, a postęp ucina ją przezroczystością gradientu. Dlatego przy żadnym postępie, szerokości ani skali
-- nic nie wystaje poza zaokrąglenie.
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local UO, U2, V2, RGB = UDim2.fromOffset, UDim2.new, Vector2.new, Color3.fromRGB
local max, abs, exp, clamp = math.max, math.abs, math.exp, math.clamp
local NK, NS, CK, CS = NumberSequenceKeypoint.new, NumberSequence.new, ColorSequenceKeypoint.new, ColorSequence.new
local skrot = Liczby.skrot
local P = { WYS = 32 } -- wysokość paska
P.__index = P
local TRZYMA = 0.26 -- przy awansie: tyle sekund stoi pełny, a jasna poświata (na samym pasku, nie na ekranie) w tym czasie gaśnie
local ZIELEN, CZOLO = RGB(116, 208, 60), RGB(214, 255, 130) -- barwa wypełnienia i jego jaśniejszego przodu
local WIDAC = NS(0)

-- pastylka wsunięta w rodzica o { lewo, góra, prawo, dół }
local function pastylka(rodzic, w, wl)
	local n = B.nowy("Frame", { BorderSizePixel = 0, Position = UO(w[1], w[2]), Size = U2(1, -w[1] - w[3], 1, -w[2] - w[4]) }, rodzic)
	B.rogi(n, UDim.new(0.5, 0))
	for k, v in wl do n[k] = v end
	return n
end
local function pion(n, gora, dol) B.nowy("UIGradient", { Rotation = 90, Color = CS(gora, dol) }, n) end

function P.nowy(rodzic)
	local s = setmetatable({ x = 0, trzyma = 0, warstwy = {} }, P)
	local d = B.ramka(rodzic, { Name = "Pasek", AnchorPoint = V2(0.5, 1), Size = UO(240, P.WYS) })
	s.dom = d
	pastylka(d, { 0, 0, 0, 0 }, { Name = "Obwodka", BackgroundColor3 = B.ATRAMENT })
	pion(pastylka(d, { 2.5, 2.5, 2.5, 2.5 }, { Name = "Rama", BackgroundColor3 = B.BIEL }), RGB(216, 142, 255), RGB(130, 60, 206))
	pion(pastylka(d, { 6, 6, 6, 6 }, { Name = "Tor", BackgroundColor3 = B.BIEL }), RGB(38, 20, 76), RGB(62, 40, 112))
	-- trzy warstwy wypełnienia: ciemniejszy spód, zieleń, połysk; wszystkie ucięte w tym samym miejscu
	for _, w in {
		{ "Spod", { 7, 7, 7, 7 }, RGB(52, 142, 52), 0 },
		{ "Wypelnienie", { 8, 7, 8, 10 }, B.BIEL, 0 },
		{ "Polysk", { 13, 9, 13, 18 }, RGB(255, 255, 255), 0.55 },
	} do
		local n = pastylka(d, w[2], { Name = w[1], BackgroundColor3 = w[3], BackgroundTransparency = w[4], ZIndex = 2, Visible = false })
		table.insert(s.warstwy, { n = n, g = B.nowy("UIGradient", {}, n), lewy = w[2][1] })
	end
	s.blaskO = pastylka(d, { 6, 6, 6, 6 }, { Name = "Blask", BackgroundColor3 = RGB(255, 250, 200), ZIndex = 3, Visible = false })
	s.lewyT = B.napis(d, { Name = "Poziom", Text = "", AnchorPoint = V2(0, 0.5), Position = U2(0, 15, 0.49, 0), Size = U2(0.5, -18, 0, 20), Obrys = 2.2, ZIndex = 4, TextXAlignment = Enum.TextXAlignment.Left })
	s.prawyT = B.napis(d, { Name = "Postep", Text = "", AnchorPoint = V2(1, 0.5), Position = U2(1, -15, 0.49, 0), Size = U2(0.5, -18, 0, 20), Obrys = 2.2, ZIndex = 4, TextXAlignment = Enum.TextXAlignment.Right })
	return s
end

function P:szerokosc(szer)
	if szer == self.szer then return end
	self.szer = szer
	self.dom.Size = UO(szer, P.WYS)
	self:_rysuj()
end
function P:_rysuj() -- x: 0–1
	local tor, x = self.warstwy[1], self.x
	local ciecie = tor.lewy + x * (self.dom.Size.X.Offset - 2 * tor.lewy) -- od lewego brzegu paska
	for _, w in self.warstwy do
		local szer = self.dom.Size.X.Offset - 2 * w.lewy
		local u = (ciecie - w.lewy) / szer
		w.n.Visible = x > 0 and u > 0.001
		if not w.n.Visible then continue end
		if u >= 0.999 then
			w.g.Transparency = WIDAC
		else
			local b = max(0.002, u)
			w.g.Transparency = NS({ NK(0, 0), NK(max(0.001, b - 1 / szer), 0), NK(b, 1), NK(1, 1) })
		end
	end
	local u = clamp(x, 0.002, 0.998)
	self.warstwy[2].g.Color = CS({ CK(0, ZIELEN), CK(max(0.001, u - 0.05), ZIELEN), CK(u, if x >= 1 then ZIELEN else CZOLO), CK(1, ZIELEN) })
end
function P:_napisy(xp, xpMax)
	self.pelny = xpMax -- ile kopnięć ma poziom, który właśnie widać
	self.lewyT.Text = "LEVEL " .. skrot(self.poziom)
	self.prawyT.Text = skrot(xp) .. "/" .. skrot(xpMax)
end

-- stan z serwera; pasek dochodzi do niego w `klatka`. Przy awansie napisy czekają, aż wypełnienie dobije do końca.
function P:stan(poziom, xp, xpMax)
	if self.xp and poziom == self.cel and xp > self.xp then B.podskok(self.prawyT, 1.2) end -- kopnięcie się liczy: liczba podskakuje
	self.cel, self.xp, self.xpMax = poziom, xp, max(1, xpMax)
	if not self.poziom or poziom < self.poziom then -- pierwszy raz albo wyzerowany: bez ruchu
		self.poziom, self.x, self.trzyma, self.blaskO.Visible = poziom, clamp(xp / self.xpMax, 0, 1), 0, false
		self:_rysuj()
	end
	if poziom > self.poziom then self:_napisy(self.pelny, self.pelny) else self:_napisy(xp, self.xpMax) end
end

-- jedna klatka; zwraca numer nowego poziomu w chwili, gdy pasek dobił do końca
function P:klatka(dt)
	if not self.poziom then return nil end
	if self.trzyma > 0 then
		self.trzyma -= dt
		self.blaskO.Visible, self.blaskO.BackgroundTransparency = self.trzyma > 0, 1 - 0.8 * max(0, self.trzyma / TRZYMA)
		if self.trzyma <= 0 then
			self.x = 0
			self:_rysuj()
		end
		return nil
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
	if not awans or self.x < 1 then return nil end
	self.poziom, self.trzyma = self.cel, TRZYMA
	self:_napisy(self.xp, self.xpMax)
	B.podskok(self.dom, 1.12)
	return self.poziom
end
return P
