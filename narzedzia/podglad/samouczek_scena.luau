-- plansza samouczka: każda sytuacja (te same co w samouczek_ekran.luau) na telefonie, komputerze i padzie, z prawdziwym HUD-em i tym, co mówi prawdziwy Samouczek
-- python -B narzedzia/podglad/podglad_ekranu.py narzedzia/podglad/samouczek_scena.luau <folder poza repo> --plansza 4
--@kawalek narzedzia/podglad/samouczek_test.luau|local Samouczek, S|---------------------------------------------------------------- cała droga
--@kawalek narzedzia/podglad/samouczek_ekran.luau|local B, hud, proba|local function pole(o)
local TE = _G.SAMOUCZEK_EKRANY or { { "tel", 667, 375, true }, { "pc", 1280, 720, false }, { "pad", 1280, 720, false, true } }
for i, q in SYTUACJE do
	for _, e in TE do
		ekran(e[2], e[3], e[4], e[5])
		od(math.max(1, q[2]))
		if q[2] == 0 then
			st.samouczek, st.sila, st.gole = 0, 100, 4
			zwierzak(st, "krolik", 2)
		end
		x.dotyk, x.pad = e[4], e[5] == true
		q[3]()
		if q[2] == 0 then for _ = 1, 130 do krok() if w.t1 then break end end else czekaj(0.2) end
		hud:prosto(w.prosto == true) hud:zaznacz(if x.tryb == "trening" then 1 else nil)
		Interfejs.stan(st, st)
		local gdzie = if x.nr > 0 then "boisko" else "lobby"
		Interfejs.ekran("") Interfejs.ekran(gdzie)
		if gdzie == "boisko" then hud:szczescie(1 + (Katalog.STREFY[x.nr].maks - 1) * x.u, Katalog.STREFY[x.nr].maks, 1, 1) hud:ruletka(0, 0, false) end
		for _ = 1, 90 do hud:przewodnik(w) klatki(1) end
		zdjecie(("%02d_%s %s"):format(i, e[1], q[1]:gsub("ę", "e"):gsub("ł", "l"):gsub("ó", "o"):gsub("ą", "a"):gsub("ś", "s"):gsub("ż", "z"):gsub("ń", "n")))
		hud:przewodnik({}) hud:zaznacz(nil)
	end
end
