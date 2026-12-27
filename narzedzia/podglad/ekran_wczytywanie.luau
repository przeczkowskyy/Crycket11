-- ekran ładowania w czterech formatach i kolejne chwile: klocki, duże piksele, składanie obrazu, środek, koniec i rozsuwanie muru
local ruch, wczytana = sygnal(), false
local pobieranie = 0.5 -- ile sekund trwa jeden obrazek; nil: nic się nie pobiera
uslugi.RunService, uslugi.ReplicatedFirst = { RenderStepped = ruch }, { RemoveDefaultLoadingScreen = function() end }
uslugi.ContentProvider = { PreloadAsync = function(_, l, f)
	task.wait(if l[1].Name == "Start0" or l[1].Name == "Litera1" then 0.1 else pobieranie or 0.1)
	f("", if pobieranie then "AssetFetchStatus.Success" else "AssetFetchStatus.Failure")
end }
game.IsLoaded = function() return wczytana end
GM.GetAttributeChangedSignal = function() return sygnal() end
local Random = { new = function() return { NextInteger = function() return 3 end } end }
local function skrypt()
--@plik zrodla/pierwsze/Wczytywanie.client.luau
end
local function rowne(a, b, co) if a ~= b then error(co .. ": jest " .. tostring(a) .. ", ma być " .. tostring(b), 2) end end
local function graj(sek) for _ = 1, math.floor(sek * 60 + 0.5) do czas(1 / 60) ruch:Fire(1 / 60) end end
local ikony = Instance.new("ScreenGui") -- ikony Robloxa u góry: tu tylko znak, gdzie stoją
ikony.Name, ikony.ScreenInsets = "Ikony", "ScreenInsets.None"
for i = 0, 1 do
	local f = Instance.new("Frame")
	f.Size, f.BackgroundColor3, f.BackgroundTransparency, f.BorderSizePixel = UDim2.fromOffset(44, 44), Color3.fromRGB(18, 18, 21), 0.08, 0
	f.Parent = ikony
end
local function foto(n)
	for i, f in ikony:GetChildren() do f.Position = UDim2.fromOffset(EKRAN.bok + 12 + 52 * (i - 1), 7) end
	zrzut(n, { PG:FindFirstChild("Wczytywanie"), PG:FindFirstChild("WczytywanieNapisy"), ikony })
end
-- nazwa gry: cała na ekranie, obok ikon Robloxa, nad uszami kotka (albo na lewo od niego nad krainami)
local function nazwa(co, szer, wys)
	local T, O = PG.WczytywanieNapisy.Tytul, PG.Wczytywanie.Obraz
	local op, os = O.AbsolutePosition, O.AbsoluteSize
	local x0, y0, x1, y1, ile = 1e9, 1e9, -1e9, -1e9, 0
	for _, l in T:GetChildren() do
		if l.Name:match("^Litera") then
			local p, s = l.AbsolutePosition, l.AbsoluteSize
			ile += 1
			rowne(l.Visible, true, co .. ": litera widoczna")
			x0, y0, x1, y1 = math.min(x0, p.X), math.min(y0, p.Y + 58), math.max(x1, p.X + s.X), math.max(y1, p.Y + 58 + s.Y)
		end
	end
	local uszy, krainy, kot = op.Y + 58 + 0.215 * os.Y, op.Y + 58 + 0.27 * os.Y, op.X + 0.46 * os.X
	print(string.format("%s: nazwa %d × %d od (%d, %d), %d%% szerokości; uszy kotka na %d", co, x1 - x0, y1 - y0, x0, y0, (x1 - x0) / szer * 100, uszy))
	rowne(ile, 25, co .. ": liter") rowne(x0 >= 0 and y0 >= 0 and x1 <= szer, true, co .. ": nazwa na ekranie")
	rowne(y1 <= uszy + 1 or x1 <= kot and y1 <= krainy + 1, true, co .. ": nazwa nie zasłania kotka ani krain")
	rowne(y0 >= 58 or x0 >= EKRAN.bok + 160, true, co .. ": nazwa nie wchodzi pod ikony Robloxa")
	rowne(x1 - x0 >= 0.4 * szer, true, co .. ": nazwa jest duża")
end
local function ile() return tonumber(PG.WczytywanieNapisy.Dol.Ile.Text:match("%d+")) end
Interfejs.ekran("lobby")
for _, e in { { "tel", 667, 375 }, { "ipad", 1024, 768 }, { "pc", 1920, 1080 }, { "szeroki", 2560, 1080 }, { "wciecie", 844, 390 } } do
	ekran(e[2], e[3], e[2] < 1100)
	wczytana = false
	skrypt()
	local G = PG.Wczytywanie
	local p = 0
	local function rosnie() rowne(ile() >= p, true, "postęp się nie cofa") p = ile() end
	if e[1] == "tel" then graj(0.05) foto("1_klocki") end
	graj(0.4) rosnie()
	if e[1] == "tel" then foto("2_piksele") end
	graj(0.35)
	if e[1] == "tel" then foto("3_skladanie") end
	wczytana = true
	graj(1) rosnie()
	G:SetAttribute("Krok", 0.6)
	G:SetAttribute("Obrazki", 0.5)
	graj(1.6) rosnie()
	rowne(p < 100, true, "przed końcem nie ma 100%")
	nazwa(e[1], e[2], e[3])
	foto("4_" .. e[1])
	G:SetAttribute("Koniec", true)
	graj(0.02) rowne(ile(), 100, "koniec: 100%")
	graj(0.22)
	if e[1] ~= "wciecie" then foto("5_" .. e[1]) end
	graj(0.5) rowne(PG:FindFirstChild("Wczytywanie"), nil, "ekran zniknął") rowne(PG:FindFirstChild("WczytywanieNapisy"), nil, "napisy zniknęły")
end
-- nic się nie pobrało, a gra się odzywa: ekran i tak się kończy
pobieranie = nil
ekran(1280, 720) wczytana = true skrypt() graj(3) foto("6_bez_obrazu") rowne(PG.WczytywanieNapisy.Tytul.Zapas.Visible, true, "bez obrazka nazwa zwykłymi literami") rowne(PG.Wczytywanie.Obraz.Start1.ImageTransparency, 1, "nieudany obrazek nie wychodzi na wierzch")
PG.Wczytywanie:SetAttribute("Koniec", true) graj(0.25) foto("7_bez_obrazu") graj(0.6) rowne(PG:FindFirstChild("Wczytywanie"), nil, "koniec bez obrazu")
-- gra się w ogóle nie odezwała
skrypt() graj(59) rowne(PG:FindFirstChild("Wczytywanie") ~= nil, true, "jeszcze czeka") graj(3) rowne(PG:FindFirstChild("Wczytywanie"), nil, "po limicie znika")
print("TEST OK")
