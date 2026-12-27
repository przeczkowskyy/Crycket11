-- Dokładane za rbx.luau: zrzut sceny klatka po klatce dla Blendera. Każda część ma stały numer, a wypisuje się tylko to, co się zmieniło.
-- M|siatka|rozmiar|wierzchołki|trójkąty i barwy|barwy|UV    P|część|nazwa|grupa|siatka|rozmiar|CFrame|barwa krycie|neon|obrazek|obie strony    H|część (znika)    F|klatka    A|kotwica|x y z    C|jasność kontrast nasycenie odcień
F_NR, F_STAN, F_ILE, F_WID, F_ZYWE, F_SIATKI = {}, {}, 0, {}, {}, 0
function f_siatka(e)
	local em = e.em
	if F_ZYWE[em] and not em.zywa then return F_ZYWE[em][1] end
	local w, k = table.create(#em.w), table.create(#em.k)
	for i, p in em.w do
		local q = p - e.sr
		w[i] = ("%.4f %.4f %.4f"):format(q.X, q.Y, q.Z)
	end
	for i, c in em.k do k[i] = ("%.3f %.3f %.3f %.2f"):format(c[1].R, c[1].G, c[1].B, c[2]) end
	local ws, ks = table.concat(w, " "), table.concat(k, " ")
	local b = F_ZYWE[em]
	if b and b[2] == ws and b[3] == ks then return b[1] end
	F_SIATKI += 1
	F_ZYWE[em] = { F_SIATKI, ws, ks }
	local t, uu, zUV = {}, {}, next(em.fu) ~= nil
	for i, f in em.t do
		local c = em.f[i]
		if c and (em.k[c[1]][2] > 0.003 or em.k[c[2]][2] > 0.003 or em.k[c[3]][2] > 0.003) then
			table.insert(t, ("%d %d %d %d %d %d"):format(f[1] - 1, f[2] - 1, f[3] - 1, c[1] - 1, c[2] - 1, c[3] - 1))
			if zUV then
				local u = em.fu[i]
				local a, d, g = nil, nil, nil
				if u then a, d, g = em.u[u[1]], em.u[u[2]], em.u[u[3]] end
				table.insert(uu, if a then ("%.5f %.5f %.5f %.5f %.5f %.5f"):format(a.X, a.Y, d.X, d.Y, g.X, g.Y) else "0 0 0 0 0 0")
			end
		end
	end
	print(("M|%d|%.4f %.4f %.4f|%s|%s|%s|%s"):format(F_SIATKI, e.roz.X, e.roz.Y, e.roz.Z, ws, table.concat(t, " "), ks, table.concat(uu, " ")))
	return F_SIATKI
end
function f_klatka(f, korzenie, pomin)
	print("F|" .. f)
	local teraz = {}
	local function idz(r, grupa)
		for _, d in r._dz do
			local n = d._p.Name
			if pomin and pomin[n] then continue end
			local kl = d._klasa
			if (kl == "MeshPart" or kl == "Part") and d.Transparency < 0.985 and not (string.sub(n, 1, 4) == "Cien" or (d.Transparency > 0.3 and d.Shape == "PartType.Cylinder")) then
				local nr = F_NR[d]
				if not nr then
					F_ILE += 1
					nr = F_ILE
					F_NR[d] = nr
				end
				teraz[d] = true
				local id
				local roz = d.Size
				if kl == "MeshPart" then id = f_siatka(rawget(d, "_em")) else
					local sm = d._dz[1]
					id = if (sm and sm._klasa == "SpecialMesh") or d.Shape == "PartType.Ball" then "kula" elseif d.Shape == "PartType.Cylinder" then "walec" else "blok"
					if id == "kula" and sm and sm._klasa == "SpecialMesh" then roz = roz * (sm.Scale or Vector3.one) end
				end
				local s = ("%s|%s|%s|%.4f %.4f %.4f|%s|%.4f %.4f %.4f %.3f|%s|%s|%s"):format(n, grupa, tostring(id), roz.X, roz.Y, roz.Z, cfs(d.CFrame), d.Color.R, d.Color.G, d.Color.B, d.Transparency, if d.Material == "Material.Neon" then "1" else "0", obrazek(d), if d.DoubleSided then "1" else "0")
				if F_STAN[d] ~= s then
					F_STAN[d] = s
					print("P|" .. nr .. "|" .. s)
				end
			end
			if #d._dz > 0 then idz(d, if kl == "Folder" then grupa .. "/" .. n else grupa) end
		end
	end
	for _, r in korzenie do idz(r, r._p.Name) end
	for d in F_WID do
		if not teraz[d] then
			F_STAN[d] = nil
			print("H|" .. F_NR[d])
		end
	end
	F_WID = teraz
end
function f_kotwica(n, p) print(("A|%s|%.4f %.4f %.4f"):format(n, p.X, p.Y, p.Z)) end
function f_uklad(c) print("U|" .. cfs(c)) end
function f_kam(C, q) return CFrame.lookAt(C * q[1], C * q[2]), q[3] end
function f_barwa(c) print(("C|%.4f %.4f %.4f %.4f %.4f %.4f"):format(c.Brightness, c.Contrast, c.Saturation, c.TintColor.R, c.TintColor.G, c.TintColor.B)) end -- przygaszenie świata (ColorCorrection) z tej klatki
