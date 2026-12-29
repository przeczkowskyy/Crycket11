-- Co gracz ma teraz zrobić: jedno zdanie na dole ekranu i strzałka nad celem. Liczy się kilka razy na sekundę.
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Lobby = require(Crycket:WaitForChild("LobbyDane"))
local Swiat = require(Crycket:WaitForChild("Swiat"))
local Boisko = require(Crycket:WaitForChild("BoiskoDane"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local P = {}
local skrot = Liczby.skrot

local function maSkill(st)
	for _, k in Katalog.SKILLE do if not k.zawsze and (st.skille[k.id] or 0) > 0 then return true end end
	return false
end
local function pokonana(st, strefa) -- wpadł już zwierzak z tej strefy
	for _, p in Katalog.PETY do if p.strefa == strefa and st.odkryte and st.odkryte[p.id] then return true end end
	return false
end
local function nastepny(lista, mam) -- następna po najlepszej, którą gracz ma: pominięte tańsze są słabsze, więc nic by nie dały
	local od = 0
	for i, x in lista do if mam[x.id] or x.cena == 0 then od = i end end
	return lista[od + 1]
end
local function lepszyWPlecaku(st) -- zagroda pełna, a w plecaku leży zwierzak, który zarabiałby więcej
	if #st.zagroda < st.miejsca then return #st.plecak > 0 end
	local slaby = math.huge
	for _, p in st.zagroda do slaby = math.min(slaby, p.dochod) end
	for _, p in st.plecak do if p.dochod > slaby then return true end end
	return false
end
local function prawie(strefa) return "ALMOST! SHOOT AND TAP TO BEAT " .. strefa.bramkarz:upper() .. "!" end -- siły brakuje mało, gola da się wystukać: gracz ma o tym wiedzieć przed strzałem
local function zakup(st) -- na co gracza już stać: pierwszy notatnik, bramka, buty, miejsce w pełnej zagrodzie → zdanie, cel strzałki
	if not maSkill(st) and #st.notesy == 0 and st.monety >= Katalog.NOTATNIKI[1].cena then return "BUY A NOTEBOOK AND LEARN A SKILL!", Lobby.SKLEPY.notatniki.p end
	local bramka, but = nastepny(Katalog.BRAMKI, st.bramki), nastepny(Katalog.BUTY, st.buty)
	if bramka and st.monety >= bramka.cena then return "NEW GOAL: " .. bramka.nazwa:upper() .. " (+" .. skrot(bramka.kop) .. " PER KICK)", Lobby.SKLEPY.bramki.p end
	if but and st.monety >= but.cena then return "NEW BOOTS: " .. but.nazwa:upper(), Lobby.SKLEPY.buty.p end
	local z, cena = Lobby.ZAGRODY[st.nrZagrody], Wzory.cenaMiejsca(st.miejsca)
	if z and cena and #st.zagroda >= st.miejsca and st.monety >= cena then return "PEN IS FULL! ADD A SLOT: +" .. Katalog.ZA_MIEJSCE .. "% PAWS", z.ulepsz.p end
	return nil, nil
end
-- → zdanie, cel strzałki w układzie lobby (albo nil)
function P.lobby(st, tryb, notatnik, dotyk, pad)
	local sila = Wzory.silaRazem(st)
	local cel -- najmocniejsza strefa, którą już da się pokonać (także stukaniem), a gdy żadna nowa: następna do zdobycia
	for i = #Katalog.STREFY, 1, -1 do
		local s = Katalog.STREFY[i]
		if pokonana(st, s.id) then break end
		cel = s
		if Wzory.szanseZ(st, s) ~= "slaby" then break end
	end
	local tap = cel ~= nil and Wzory.szanseZ(st, cel) == "tap" and prawie(cel) or nil
	if notatnik then return nil, nil end -- mówi o tym zielony przycisk
	if #st.notesy > 0 and tryb ~= "trening" then return if dotyk then "TAP YOUR NOTEBOOK BELOW" elseif pad then "OPEN YOUR BAG AND HOLD YOUR NOTEBOOK" else "PRESS 2 TO HOLD YOUR NOTEBOOK", nil end
	local tam = cel and Boisko.PILKA + Vector3.new(0, 0, Swiat.Z[cel.nr]) -- piłka czekająca na tym pasie
	if tryb == "trening" then
		if not cel or cel.nr > 1 and sila < cel.sila then -- monety rosną także w czasie treningu
			local tekst, gdzie = zakup(st)
			if tekst then return tekst, gdzie end
		end
		if tap then return tap, tam end
		if cel and sila < cel.sila then return "TRAIN TO " .. skrot(cel.sila) .. " POWER TO BEAT " .. cel.bramkarz:upper(), nil end
		if cel then return "STRONG ENOUGH! RUN TO " .. cel.nazwa, tam end
		return "", nil
	end
	if cel and sila >= cel.sila then return "YOU CAN BEAT " .. cel.bramkarz:upper() .. "! GO TO " .. cel.nazwa, tam end
	if tap then return tap, tam end
	if cel and cel.nr == 1 then return if dotyk then "TAP THE GOAL BELOW TO TRAIN" elseif pad then "PRESS Y TO TRAIN YOUR KICK" else "PRESS 1 TO TRAIN YOUR KICK", nil end
	if lepszyWPlecaku(st) then return "BETTER PET IN YOUR BAG! OPEN IT > EQUIP BEST", nil end
	if Wzory.pary(st) > 0 then return "TWO THE SAME PETS! OPEN YOUR BAG > MERGE ALL", nil end
	local zagr = Lobby.ZAGRODY[st.nrZagrody]
	if zagr and not P.bylWZagrodzie and #st.zagroda > 0 and #st.zagroda < st.miejsca then return "YOUR PETS LIVE IN YOUR PEN. GO AND SEE!", zagr.wejscie end -- zagrody stoją za plecami gracza
	if maSkill(st) and (st.skill or "zwykly") == "zwykly" then return "YOUR SKILL IS IN YOUR BAG. EQUIP IT!", nil end
	-- później: najpierw pierwszy notatnik, potem najtańsze ulepszenie, na które już stać
	local tekst, gdzie = zakup(st)
	if tekst then return tekst, gdzie end
	local moge = if cel then cel.nr - 1 else #Katalog.STREFY -- najdalsza strefa, w której już wpadają gole
	if #st.zagroda < st.miejsca and Wzory.czyGol(st, Katalog.STREFY[moge]) then return "SCORE GOALS TO WIN MORE PETS!", Boisko.PILKA + Vector3.new(0, 0, Swiat.Z[moge]) end
	if cel then return "NEXT: " .. skrot(cel.sila) .. " POWER FOR " .. cel.nazwa, nil end
	return "", nil
end
function P.boisko(st, strefa, u, ma, dotyk, pad) -- u 0–1: ile szczęścia już nabite
	local jak = Wzory.szanseZ(st, strefa)
	local dalej = Katalog.STREFY[strefa.nr + 1]
	if dalej and Wzory.czyGol(st, dalej) and u < 0.05 then return "YOU CAN BEAT " .. dalej.bramkarz:upper() .. "! RUN PAST THIS GOAL" end
	if jak == "slaby" then return "TOO WEAK FOR " .. strefa.bramkarz:upper() .. (if dotyk then "! TAP THE HOUSE TO TRAIN" elseif pad then "! PRESS B TO TRAIN" else "! PRESS H TO TRAIN") end -- także bez piłki: po co biec po przegrany strzał
	if not ma and u < 0.05 and pokonana(st, strefa.id) and zakup(st) then return "NEW STUFF IN THE SHOP! " .. (if dotyk then "TAP THE HOUSE" elseif pad then "PRESS B" else "PRESS H") end
	if jak == "tap" and (not ma or u < 0.05) then return prawie(strefa) end
	if not ma then return "GET THE BALL!" end
	if u < Katalog.STRZAL.minimum then return "RUN WITH THE BALL TO CHARGE YOUR SHOT" end
	if u < 0.999 and st.gole % 4 == 3 then return "ANY CAPSULE CAN HIDE A SECRET PET!" end -- co czwarty bieg
	local brak = Wzory.brakuje(st, strefa)
	if u < 0.999 and brak > 0 and st.gole % 4 == 1 then return "FIND " .. brak .. " MORE PET" .. (if brak == 1 then "" else "S") .. " HERE FOR +" .. Katalog.KOMPLET .. "% PAWS!" end -- też co czwarty: komplet krainy daje premię na stałe
	if u < 0.999 then return "MORE LUCK = RARER PETS. KEEP RUNNING!" end
	if jak == "tap" then return if dotyk then "TAP SHOOT, THEN TAP TAP TAP!" elseif pad then "PRESS X, THEN TAP TAP TAP!" else "PRESS E, THEN TAP TAP TAP!" end
	return if dotyk then "MAX LUCK! TAP SHOOT!" elseif pad then "MAX LUCK! PRESS X TO SHOOT!" else "MAX LUCK! PRESS E TO SHOOT!"
end
return P
