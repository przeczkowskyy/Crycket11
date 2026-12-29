-- Inni gracze na placu: ich kotki w strojach i butach (z piłką, gdy trenują), tabliczki z nazwami oraz sześć zagród ze zwierzakami (także nasza).
-- Na boiskach każdy jest sam (Paweł 29.12.2026): kto wszedł na pas, znika z oczu tym na placu i nie widzi nikogo ani cudzych zwierzaków.
local Players = game:GetService("Players")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local LobbyDane = require(Crycket:WaitForChild("LobbyDane"))
local Swiat = require(Crycket:WaitForChild("Swiat"))
local Postac = require(Crycket:WaitForChild("Postac"))
local Skille = require(Crycket:WaitForChild("Skille"))
local Skladanka = require(Crycket:WaitForChild("Skladanka"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Boisko = require(Crycket:WaitForChild("Boisko"))
local RP = require(Crycket:WaitForChild("BoiskoDane")).RP
local B = require(script.Parent:WaitForChild("Interfejs"):WaitForChild("Baza"))
local Rzeczy = require(script.Parent:WaitForChild("Rzeczy"))
local Stan = require(script.Parent:WaitForChild("Stan"))
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local exp, pi, min, sin = math.exp, math.pi, math.min, math.sin
local DALEKO = 170 -- dalszych kotków nie rysujemy
local N = {}
N.__index = N

function N.nowi(rodzic, lobby)
	local zw = Crycket:FindFirstChild("Zwierzaki")
	local Zagroda = zw and zw:FindFirstChild("Zagroda") and require(zw.Zagroda)
	local s = setmetatable({ rodzic = rodzic, lobby = lobby, koty = {}, zagrody = {}, wpisy = {}, Zagroda = Zagroda, ja = tostring(Players.LocalPlayer.UserId) }, N)
	Stan.publiczna(function(id, w) s:wpis(id, w) end)
	return s
end
local function podpis(p) -- { pet, … } → tekst do porównania, żeby nie przebudowywać zagrody bez powodu
	local w = {}
	for i, x in p do w[i] = tostring(x.uid) .. "=" .. tostring(x.dochod) end -- zarobek zwierzaka z kuli rośnie razem z rekordem gracza
	return table.concat(w, " ")
end
function N:wpis(id, w)
	local stary = self.wpisy[id]
	self.wpisy[id] = w
	local nr = if w then w.zagroda else (stary and stary.zagroda)
	if nr and nr > 0 and LobbyDane.ZAGRODY[nr] then
		self.lobby:tabliczka(nr, w and w.nazwa)
		if w and self.Zagroda then
			local z = self.zagrody[nr]
			if not z then
				z = { m = self.Zagroda.nowa(self.rodzic, LobbyDane.ZAGRODY[nr]) }
				self.zagrody[nr] = z
			end
			local p = podpis(w.pety)
			if z.p ~= p then
				z.p = p
				z.m:pety(w.pety)
			end
		elseif self.zagrody[nr] then
			self.zagrody[nr].m:usun()
			self.zagrody[nr] = nil
		end
	end
	if id == self.ja then return end
	local k = self.koty[id]
	if not w then
		if k then
			if k.post then k.post:usun() end
			k.buty:usun()
			if k.napis then k.napis:Destroy() end
			if k.pilka then k.pilka:Destroy() end
			self.koty[id] = nil
		end
		return
	end
	if not k then
		k = { buty = Rzeczy.buty(), faza = 0, kat = 0 }
		self.koty[id] = k
	end
	k.buty:zaloz(w.but or nil)
	local skill = if w.skill and Skladanka.jest("Ataki", w.skill) then w.skill else "zwykly"
	if k.skill ~= skill then
		k.skill = skill
		task.spawn(function()
			local ok, post = pcall(function() return Postac.nowa(Skladanka.dane("Ataki", skill), nil, Skille.A[skill].szalik) end)
			if not ok then -- bez tego gracz byłby niewidoczny, aż zmieni skill
				task.wait(3)
				if self.koty[id] == k and k.skill == skill then
					k.skill = nil
					self:wpis(id, self.wpisy[id])
				end
				return
			end
			if self.koty[id] ~= k or k.skill ~= skill then return post:usun() end
			if k.post then k.post:usun() end
			k.post = post
			if not k.napis then
				local kot = Instance.new("Part")
				kot.Name, kot.Anchored, kot.CanCollide, kot.CanQuery, kot.CanTouch, kot.Transparency, kot.Size = "Nazwa", true, false, false, false, 1, V3(1, 1, 1)
				local b = Instance.new("BillboardGui")
				b.Size, b.MaxDistance, b.Parent = UDim2.fromScale(9, 1.2), 90, kot
				B.napis(b, { Text = w.nazwa, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Obrys = 2 })
				k.napis, k.gui, k.szer = kot, b, min(4.5, 0.048 * B.szer(w.nazwa, 1)) -- szer: połowa szerokości napisu w studach
			end
		end)
	end
end
function N:ustaw(t, dt, ja) -- ja: nasz kotek w układzie lobby; nil w czasie skilla
	local C = Swiat.lobby()
	local plac = ja ~= nil and Swiat.gdzie(ja) == 0
	if ja then
		local w = self.wpisy[self.ja]
		for nr, z in self.zagrody do if plac or w and w.zagroda == nr then z.m:ustaw(t, dt) else z.m:schowaj() end end
	elseif self.Zagroda then self.Zagroda.bezNapisow() end
	for id, k in self.koty do
		local m = Stan.poz[id]
		local jest = plac and m ~= nil and k.post ~= nil and Swiat.gdzie(m[1]) == 0 and (m[1] - ja).Magnitude < DALEKO and Swiat.stoi(0, 1) -- na schowanym placu wisiałby w powietrzu
		local dom = if jest then self.rodzic else nil
		if k.post and k.post.dom.Parent ~= dom then
			k.post.dom.Parent = dom
			k.buty:pokaz(dom)
		end
		if k.napis and k.napis.Parent ~= dom then k.napis.Parent = dom end
		if not jest then
			if k.pilka then k.pilka.Parent = nil end
			k.p = nil
			continue
		end
		local x = 1 - exp(-dt * 10)
		local stara = k.p or m[1]
		k.p = stara:Lerp(m[1], x)
		k.kat += ((m[2] - k.kat + pi) % (2 * pi) - pi) * x
		k.bieg = (k.bieg or 0) + (m[3] - (k.bieg or 0)) * x
		k.faza += k.bieg * 19 * dt
		local kop = if m[4] == 1 then (t % Katalog.TRENING.odstep) / Katalog.TRENING.odstep else -1 -- trenuje: kopie w swoim rytmie
		k.post:ustaw(C * CF(k.p + V3(0, k.buty.wys, 0)) * KAT(0, k.kat, 0), {
			t = t + #id, dt = dt, bieg = k.bieg, faza = k.faza, ped = (k.p - stara) / math.max(dt, 1e-3),
			zamach = if kop >= 0 and kop < 0.4 then sin(kop / 0.4 * pi / 2) else 0, kop = if kop >= 0.4 then math.max(0, 1 - (kop - 0.4) / 0.4) else 0,
		})
		k.buty:ustaw(k.post.R)
		k.napis.CFrame = C * CF(k.p + V3(0, 6.6, 0))
		local dal, wys, obrot
		if m[4] == 3 or m[4] == 4 then -- prowadzi piłkę
			dal, wys, obrot = 2.4, RP, -k.faza
		elseif kop >= 0 then -- trenuje: jego bramki nie widać, więc podbija piłkę w rytm kopnięć, zamiast machać łapą w powietrzu
			local u = (kop - 0.4) % 1
			dal, wys, obrot = 2, RP + 13 * u * (1 - u), -2 * pi * u
		end
		if dal and not k.pilka and Boisko.wzorPilki then -- kopia gotowej piłki: budowanie siatki trwa kilka klatek i w każdej powstawałaby następna
			k.pilka = Boisko.wzorPilki:Clone()
			k.pilka.Size *= 2 * RP
			k.pilka.Name = "PilkaGracza"
		end
		if dal and k.pilka then
			k.pilka.Parent = dom
			k.pilka.CFrame = C * CF(k.p + V3(-sin(k.kat) * dal, wys, -math.cos(k.kat) * dal)) * KAT(0, k.kat, 0) * KAT(obrot, 0, 0)
		elseif k.pilka then
			k.pilka.Parent = nil
		end
	end
	-- nazwy, które zachodzą na siebie na ekranie, zlewały się w jeden nieczytelny napis: zostaje bliższa
	local kam, nazwy = workspace.CurrentCamera, {}
	local stud = kam.ViewportSize.Y / 2 / math.tan(math.rad(kam.FieldOfView / 2)) -- ile punktów ekranu ma stud w odległości 1
	for _, k in self.koty do
		local q = if k.p and k.napis then kam:WorldToViewportPoint(k.napis.CFrame.Position) else nil
		if q and q.Z > 0 then table.insert(nazwy, { k = k, x = q.X, y = q.Y, m = stud / q.Z, z = q.Z - (if k.gui.Enabled then 1 else 0) }) end -- widoczna ma pierwszeństwo: dwie równie bliskie nie migają na zmianę
	end
	table.sort(nazwy, function(a, b) return a.z < b.z end)
	for i, a in nazwy do
		local zapas = if a.k.gui.Enabled then 1 else 1.2 -- schowana wraca dopiero z odstępem i po chwili, żeby w tłumie nie migała
		for j = 1, i - 1 do -- litera ma 0.48 studa wysokości, 6 punktów to dwa obrysy i odstęp
			local b = nazwy[j]
			if b.k.gui.Enabled and math.abs(a.x - b.x) < zapas * (a.k.szer * a.m + b.k.szer * b.m + 6) and math.abs(a.y - b.y) < zapas * (0.24 * (a.m + b.m) + 6) then a.k.kryj = t + 0.3 end
		end
		a.k.gui.Enabled = t >= (a.k.kryj or 0)
	end
end
return N
