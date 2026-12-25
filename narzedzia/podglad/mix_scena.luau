-- Katalog kształtów z Mix.luau. Z lewej: wstęga, pierścień, dym; w środku: płomień, aura, wybuch; z prawej: piorun, krąg na ziemi, krzyżyki, napis.
local Mix, L, S, dom, modul = ...
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local roz = Mix.roj(dom, 80, { RGB(255, 170, 236), RGB(255, 92, 206), RGB(196, 34, 158), RGB(120, 160, 255), RGB(64, 92, 232) })
local dym = Mix.roj(dom, 60, { RGB(255, 252, 255), RGB(222, 218, 244), RGB(170, 160, 214) })
local ogien = Mix.roj(dom, 90, { RGB(255, 240, 150), RGB(255, 190, 60), RGB(255, 120, 34), RGB(226, 44, 40) })
local gwiazdki = Mix.roj(dom, 8, { RGB(255, 226, 120) }, { wzor = "krzyz" })
local siec = L.Siec.nowa(60)
local piorun = siec:piorun(10, L.E(RGB(240, 180, 30)), L.E(RGB(255, 236, 120)))
siec:gotowe("Piorun", dom)
local krag = S.kragWody(0.16)
krag.Parent = dom
local bok = krag.Size
local st = modul("StylAtaku")
local napis = Mix.napis(modul("NapisyAtaku").N1, st.pismo)
napis.Parent = dom
napis.Size, napis.CFrame = napis.Size * 1.6, CF(8, 7.4, 0)
return function(t)
	roz:zacznij()
	Mix.wstega(roz, 26, function(x) return V3(-13 + 9 * x, 6.4 + 1.2 * math.sin(5 * x - 3 * t), 0) end, function(x) return 0.62 - 0.3 * x end, function(x, i) return i % 3 + 1 end)
	Mix.pierscien(roz, 24, CF(-10, 2.4, 0) * CFrame.Angles(math.pi / 2, 0, 0), 1.2 + 0.8 * (t % 1), nil, function(_, i) return 4 + i % 2 end)
	Mix.aura(roz, 12, V3(0.5, 6.5, 0), 1.2, t, 0.3, function(_, i) return i % 3 + 1 end, 1)
	roz:skoncz()
	dym:zacznij()
	Mix.klab(dym, 26, V3(-5, 1.4, 0), 1.5, 0.25 + 0.4 * (t % 1), 3)
	dym:skoncz()
	ogien:zacznij()
	Mix.plomien(ogien, 60, V3(-1.5, 2, 0), V3(1, 0.25, 0), 5, 1.5, t, 7, { 1, 2, 3, 4 })
	Mix.wybuch(ogien, 24, V3(7, 2.4, 0), 0.1 + 0.3 * (t % 1), { zas = 2.6, bok = 0.5, ton = { 1, 2, 3 } })
	ogien:skoncz()
	gwiazdki:zacznij()
	for i = 1, 6 do gwiazdki:kostka(V3(-1 + i * 0.9, 5.2 + 0.4 * math.sin(i * 2 + t), 1), 0.45, 1) end
	gwiazdki:skoncz()
	piorun:pokaz(L.zygzak(V3(11, 6, 0), V3(11.6, 0.2, 0), 3, 0.5, t, 10), 0.16, function() return 1 end)
	krag.Size, krag.CFrame = bok * 2, CF(11.5, 0.05, 1)
end
