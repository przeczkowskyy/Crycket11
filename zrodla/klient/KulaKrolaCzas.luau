--!strict
-- Oś czasu otwierania ROYAL ORB, bez silnika: czytają ją scena (KulaKrola.luau), ekran i testy. Wszystko w sekundach od początku pokazu.
-- Uczciwość: plan powstaje z gotowych wyników serwera. Blask po każdym uderzeniu serca to `szczeble[i]`, nigdy wyżej niż prawdziwa rzadkość, a czwarte, piąte
-- i szóste uderzenie istnieje tylko wtedy, gdy naprawdę jest MYTHIC, DIVINE albo SECRET.
--   p = Czas.plan(klasy, wjazd)   klasy: numery rzadkości 3–8 rosnąco (najlepsza kula ostatnia); wjazd: sala dopiero zjeżdża z chmur (pierwsza kula z rzędu)
local C = {}
local RYTM = { 0, 0.55, 1.05, 1.47, 1.85, 2.21 } -- uderzenia serca od pierwszego; odstępy najmniej 0,34 s, więc barwa zmienia się najwyżej trzy razy na sekundę
local RYTM_K = { 0, 0.45, 0.85, 1.20, 1.55, 1.90 } -- to samo przy kilku kulach naraz
local ILE = { [3] = 3, [4] = 3, [5] = 3, [6] = 4, [7] = 5, [8] = 6 }
local LOT = { [3] = 0.58, [4] = 0.58, [5] = 0.62, [6] = 0.86, [7] = 1.20, [8] = 0.70 } -- od otwarcia kwiatu do lądowania na tronie
local PO = { [3] = 1.55, [4] = 1.75, [5] = 2.35, [6] = 2.35, [7] = 2.10, [8] = 1.95 } -- od lądowania do przycisków
C.AKT = 1.92 -- własny akt SECRET: od szóstego uderzenia do otwarcia kwiatu
C.DUZE = 5 -- od LEGENDARY: korona na głowę, a przy kilku kulach chwila na środku

export type Szybka = { od: number, peka: number, skacze: number, laduje: number, duza: boolean }
export type Plan = {
	n: number, klasa: number, klasy: { number }, wjazd: boolean, stoi: number, slup: number, kula: number, wzlot: number, serce: { number }, szczeble: { number },
	cisza: number, kwiat: number, siada: number, korona: number?, gest: number, grupa: number?, koniec: number, szybkie: { Szybka }, pochodnie: { number }, akt: number?,
	dzwieki: { { any } },
}

function C.plan(klasy: { number }, wjazd: boolean): Plan
	local n = #klasy
	local k = klasy[n]
	local stoi = if wjazd then 1.05 else 0
	local dz: { { any } } = {}
	local function dzwiek(t: number, co: string, nr: any?) table.insert(dz, { t, co, nr }) end
	local pochodnie = {}
	if wjazd then
		dzwiek(0, "kk_sala")
		dzwiek(1.05, "kk_staje")
		for i = 1, 3 do
			pochodnie[i] = 0.95 + 0.11 * i
			dzwiek(pochodnie[i], "kk_pochodnia", i)
		end
	else
		pochodnie = { -9, -9, -9 }
	end
	-- słabsze kule pękają jedna po drugiej, najlepsza czeka na koniec
	local szybkie: { Szybka } = {}
	local slup = stoi + 0.10
	local t = stoi + 0.75
	if n > 1 then
		dzwiek(slup, "kk_orszak", n)
		-- zwykła kula zajmuje ok. 0,4 s, LEGENDARY i wyższa 0,95 s; gdy wysokich jest dużo, wszystkie idą szybciej, żeby dziesięć kul nie trwało dłużej niż 15 s
		local co, coDuza, razem = if n >= 6 then 0.42 else 0.50, 0.95, 0
		for i = 1, n - 1 do razem += if klasy[i] >= C.DUZE then coDuza else co end
		local szybciej = math.min(1, 5.4 / razem)
		co, coDuza = math.max(0.36, co * szybciej), math.max(0.62, coDuza * szybciej)
		for i = 1, n - 1 do
			local duza = klasy[i] >= C.DUZE
			local peka = t + (if duza then 0.12 else 0)
			local skacze = peka + (if duza then 0.52 else 0.06)
			szybkie[i] = { od = peka - 0.36, peka = peka, skacze = skacze, laduje = skacze + 0.38, duza = duza }
			dzwiek(peka, if duza then "kk_peka_duza" else "kk_peka", klasy[i])
			t += if duza then coDuza else co
		end
	else
		dzwiek(slup, "kk_slup")
	end
	local kula = if n > 1 then t + 0.18 else slup + 0.65
	dzwiek(kula, "kk_kula")
	local wzlot = kula + 0.05
	local rytm = if n > 1 then RYTM_K else RYTM
	local pierwsze = kula + (if n > 1 then 0.30 else 0.40)
	local serce, szczeble = {}, {}
	for i = 1, ILE[k] do
		serce[i], szczeble[i] = pierwsze + rytm[i], math.min(k, i + 2)
		dzwiek(serce[i], "kk_serce", i)
		if i <= 3 then dzwiek(serce[i], "kk_obrecz", i) end
	end
	local ost = serce[#serce]
	local akt = if k == 8 then ost else nil
	local kwiat = ost + (if akt then C.AKT else 0.64)
	local cisza = kwiat - 0.32
	if akt then
		dzwiek(akt, "kk_gasnie")
		dzwiek(akt + 0.15, "kk_zacmienie")
		dzwiek(akt + 0.92, "kk_oczy")
		for i = 1, 7 do dzwiek(C.ognik(akt, i), "kk_ognik", i) end
	elseif k == 7 then
		dzwiek(ost, "kk_brama")
	end
	dzwiek(cisza, "kk_cisza")
	dzwiek(kwiat, "kk_kwiat", k)
	local siada = kwiat + LOT[k]
	dzwiek(siada, "kk_tron", k)
	local korona = if k >= C.DUZE then siada + 0.50 else nil
	if korona then dzwiek(korona, "kk_korona") end
	local gest = siada + (if korona then 0.92 else 0.42)
	dzwiek(gest, "kk_gest", k)
	local koniec, grupa = siada + PO[k], nil
	if n > 1 then
		grupa = siada + PO[k] - 0.35
		koniec = grupa :: number + 0.95
		dzwiek(grupa :: number + 0.25, "kk_grupa", n)
	end
	table.sort(dz, function(a, b) return a[1] < b[1] end)
	return {
		n = n, klasa = k, klasy = klasy, wjazd = wjazd, stoi = stoi, slup = slup, kula = kula, wzlot = wzlot, serce = serce, szczeble = szczeble,
		cisza = cisza, kwiat = kwiat, siada = siada, korona = korona, gest = gest, grupa = grupa, koniec = koniec, szybkie = szybkie, pochodnie = pochodnie, akt = akt, dzwieki = dz,
	}
end
function C.ognik(akt: number, i: number): number return akt + 1.02 + 0.095 * (i - 1) end -- lisie ognie SECRET, od lewej

-- barwa w chwili t: numer rzadkości (0 = spokojna), poprzednia i sekundy od zmiany. Przy szybkich kulach księżyc zapala tylko LEGENDARY i wyżej, na swoją chwilę.
function C.barwa(p: Plan, t: number): (number, number, number)
	local teraz, przed, start = 0, 0, -99
	local function zmien(k: number, od: number)
		if t >= od and k ~= teraz then teraz, przed, start = k, teraz, od end
	end
	for i, q in p.szybkie do
		if q.duza then
			zmien(p.klasy[i], q.peka)
			zmien(0, q.laduje)
		end
	end
	for i, s in p.serce do zmien(p.szczeble[i], s) end
	return teraz, przed, t - start
end
function C.uderzenie(p: Plan, t: number): (number, number) -- numer ostatniego uderzenia i sekundy od niego
	local nr, od = 0, 99
	for i, s in p.serce do if t >= s then nr, od = i, t - s end end
	return nr, od
end
return C
