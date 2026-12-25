-- Pasek poziomu z klocków: po lewej „LEVEL 7”, po prawej postęp „1/10”. Rama i zielone klocki są z atlasu (B.pasek), a okienko odsłania ich tyle, ile postępu.
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local max, abs, exp, clamp = math.max, math.abs, math.exp, math.clamp
local skrot = Liczby.skrot
local P = { WYS = 40 } -- wysokość paska
P.__index = P
local TRZYMA = 0.26 -- przy awansie: tyle sekund stoi pełny, a jasny błysk (na samym pasku, nie na ekranie) w tym czasie gaśnie
local BRZEG, GRUBE = 8, 24 -- rama paska i wysokość wypełnienia

function P.nowy(rodzic)
	local s = setmetatable({ x = 0, trzyma = 0 }, P)
	s.p = B.pasek(rodzic, { Name = "Pasek", AnchorPoint = V2(0.5, 1), Szer = 240, Barwa = "G" })
	s.dom, s.wyp = s.p.dom, s.p.wyp
	s.czolo = B.ramka(s.wyp, { Name = "Czolo", AnchorPoint = V2(1, 0), Position = US(1, 0), Size = U2(0, B.U, 1, 0), BackgroundTransparency = 0, BackgroundColor3 = RGB(176, 236, 104), ZIndex = 2 })
	s.blaskO = B.ramka(s.dom, { Name = "Blask", Position = UO(BRZEG, BRZEG), Size = U2(1, -2 * BRZEG, 0, GRUBE), BackgroundColor3 = RGB(255, 250, 200), ZIndex = 3, Visible = false })
	s.lewyT = B.napis(s.dom, { Name = "Poziom", Text = "", Px = 3, Szer = 170, Do = "Left", Position = U2(0, 16, 0.5, 0), ZIndex = 4 })
	s.prawyT = B.napis(s.dom, { Name = "Postep", Text = "", Px = 3, Szer = 230, Do = "Right", Position = U2(1, -13, 0.5, 0), ZIndex = 4 })
	return s
end

function P:szerokosc(szer)
	if szer == self.szer then return end
	self.szer = szer
	self.p.szerokosc(szer)
	self:_rysuj()
end
function P:potrzeba() -- szerokość, przy której oba napisy się nie stykają; skokami, żeby pasek nie drgał przy każdym kopnięciu
	return math.ceil((B.szer(self.lewyT.Text, 3) + B.szer(self.prawyT.Text, 3) + 60) / 40) * 40
end
function P:_rysuj() -- x: 0–1; płynnie, a nie co klocek: rośnie przy każdym kopnięciu
	local w = self.x * (self.dom.Size.X.Offset - 2 * BRZEG)
	self.wyp.Size, self.wyp.Visible = UO(w, GRUBE), w >= 1
	self.czolo.Visible = self.x < 1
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
