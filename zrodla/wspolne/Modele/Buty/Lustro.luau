-- Lewy but z prawego: odbicie w X (wierzchołki i kolejność rogów ścianki). Wynik jest pamiętany, więc Modele buduje kształt tylko raz.
-- local lewy = Lustro(require(Modele.Buty.but01)); Modele.nowy(lewy, 1)
local pamiec = setmetatable({}, { __mode = "k" })
return function(dane)
	local l = pamiec[dane]
	if l then return l end
	l = { barwy = dane.barwy, gladkie = dane.gladkie, przesun = dane.przesun, krok = dane.krok, siatki = {} }
	for i, s in dane.siatki do
		local v = table.clone(s.v)
		for k = 1, #v, 3 do v[k] = -v[k] end
		for k = 4, #v, 12 do for e = k, k + 2 do v[e], v[e + 6] = v[e + 6], v[e] end end -- drugi róg z czwartym
		l.siatki[i] = { kosc = s.kosc, neon = s.neon, v = v, q = s.q }
	end
	pamiec[dane] = l
	return l
end
