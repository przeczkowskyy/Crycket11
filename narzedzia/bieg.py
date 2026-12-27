# -*- coding: utf-8 -*-
"""Próba w działającej grze, krok po kroku, w oknie Crycket11 (najpierw zamek: narzedzia/zamek.py wez studio <KTO>, zmienna C11_KTO=<KTO>).

python -B narzedzia/bieg.py <folder na zrzuty> krok krok …

Studio:   wgraj · graj · stop · konsola[:ile] · edit:<luau> · serwer:<luau> · luau:<luau klienta> · plik:<plik.luau klienta> · splik:<plik.luau serwera> · czekaj:<s>
Obraz:    zrzut:<nazwa> · k:<nazwa>=x,y,z:x,y,z[:fov] (wolna kamera w układzie lobby) · g:<nazwa>=x,z,kat (kotek staje w x,z, kamera gracza patrzy kat stopni)
Gracz:    klawisz:<One|E|Q|L…> · klik:<Ekran.Przycisk> · stukaj:<ile>[:przerwa ms] (mysz i spacja naraz, razem ok. 6 na sekundę) · idz:x,y,z (przeniesienie) · bieg:x,y,z (samo „bieg:” zatrzymuje) · zpilka:<0-1> (czeka na piłkę i ustawia ładunek)
Gra:      proba:<pola> (akcja „proba” na serwerze, np. monety = 1e6) · pokaz:<strzał>|<obrona>|<gol|obrona> (scena jak z panelu admina) · pokaz:kapsula|<zwierzak>|<wariant>|<wielkość> · pokaz:notatnik|<skill> · tryb · czekajna:<tryb> · scena:<sekunda> · gotowa:<skill>
Pomiar:   fps[:s] · klatki … klatki:koniec (czas klatek w scenie) · pam · licz[:skąd:dokąd]

Gdy w oknie gra człowiek, okno.py kończy się kodem 4, a „stop” niczego nie zatrzymuje, jeśli ktoś w tym czasie nacisnął klawisz albo przycisk myszy."""
import sys, os, threading, time
TU = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [TU, os.path.join(os.path.dirname(TU), "tools")]
import okno, studio_mcp as SM
LOB = """local w=workspace local LF=w:FindFirstChild('Lobby') or Instance.new('Folder') local LC
for _,p in LF:GetChildren() do if p.Name=='ziemia' or p.Name=='drogi' or p.Name:match('^ziemia[%d_ ]*$') then LC=p.CFrame break end end
if not LC then for _,p in LF:GetChildren() do if p.Name:find('ziemia') then LC=p.CFrame break end end end
if not LC then local M=game:GetService('ReplicatedStorage'):FindFirstChild('LobbyDane',true) LC=M and require(M).CF end -- plac z kafli: miejsce z danych, dobre do pierwszego skilla poza łąką
local c=w.CurrentCamera """
def zrzut(o, n):
    for i in range(3):
        try: return o.zrzut(os.path.join(out, n + ".jpg"))
        except SystemExit: time.sleep(1)
moje, pomin = 0, False
def czlowiek(o):
    n, moje_ = [int(float(v)) for v in o.luau("return tostring(workspace:GetAttribute('Ludzkie') or 0)..' '..tostring(workspace:GetAttribute('Moje') or 0)").split()]
    if n > moje_:
        print("CZŁOWIEK GRA (naciśnięć %d, moich %d): nie zatrzymuję Play, zdejmuję znacznik" % (n, moje_))
        o.luau("workspace:SetAttribute('PlayAgenta',nil) return 1")
        return True
def klaw(o, w):
    global moje
    moje += 1
    o.luau("workspace:SetAttribute('Moje',(workspace:GetAttribute('Moje') or 0)+1) return 1")
    o.s.call("user_keyboard_input", dict(actions=[dict(action="keyPress", key_code=w)], datamodel_type="Client", studio_id=o.id))
def czekajna(o, kod, ile):
    t = time.time()
    while time.time() - t < ile:
        if o.luau(kod).strip() == "true": return "jest po %.1f s" % (time.time() - t)
        time.sleep(0.04)
    return "NIE MA po %d s, tryb %s" % (ile, o.luau("return tostring(workspace:GetAttribute('Tryb'))"))
if len(sys.argv) < 3: sys.exit(__doc__)
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
with SM.StudioMCP(timeout=90) as s:
    o = okno.Okno(s)
    for k in sys.argv[2:]:
        r, _, w = k.partition(":")
        t0 = time.time()
        if r not in ("scena", "zrzut"): pomin = False
        if pomin: continue  # scena już się skończyła, więc jej dalsze zdjęcia nie mają sensu
        if o.tryb == "Play" and r in ("k", "g", "klawisz", "klik", "stukaj", "zpilka", "idz", "bieg", "pokaz", "proba") and moje >= 0 and czlowiek(o): break
        if r == "luau": print(o.luau(w)[:1800])
        elif r == "plik": print(o.luau(open(w, encoding="utf-8").read())[:1800])
        elif r == "splik": print(o.luau(open(w, encoding="utf-8").read(), "Server")[:1800])
        elif r == "edit": print(o.luau(w, "Edit")[:1800])
        elif r == "serwer": print(o.luau(w, "Server")[:1800])
        elif r == "czekaj": time.sleep(float(w))
        elif r == "zrzut": zrzut(o, w)
        elif r == "klawisz": klaw(o, w)
        elif r == "proba": print(o.luau("local ok,w=game.ReplicatedStorage:FindFirstChild('Akcja',true):InvokeServer('proba',{%s}) return tostring(ok)..' '..(type(w)=='string' and w or '')" % w))
        elif r == "idz": o.luau("workspace:SetAttribute('Przenies',Vector3.new(%s)) return 1" % w)
        elif r == "bieg": o.luau("workspace:SetAttribute('Idz',%s) return 1" % (("Vector3.new(%s)" % w) if w else "nil"))
        elif r == "klik":
            moje += 1
            o.luau("workspace:SetAttribute('Moje',(workspace:GetAttribute('Moje') or 0)+1) return 1")  # kliknięcie też liczy się jako naciśnięcie
            xy = o.luau("local pg=game.Players.LocalPlayer.PlayerGui local x=pg.Crycket11 for n in ('%s'):gmatch('[^.]+') do x=x:FindFirstChild(n) end local c=x.AbsolutePosition+x.AbsoluteSize/2-pg.Przejscie.AbsolutePosition-Vector2.new(0,58) return math.floor(c.X)..' '..math.floor(c.Y)" % w).split()
            print(w, xy, o.s.call("user_mouse_input", dict(actions=[dict(action="moveTo", x=int(xy[0]), y=int(xy[1])), dict(action="wait", wait_time_ms=60), dict(action="mouseButtonClick", mouse_button="left")], datamodel_type="Client", studio_id=o.id))["text"][:160])
        elif r == "stukaj":  # seria kliknięć w środek ekranu jednym wywołaniem (TAP TAP TAP!!!)
            ile, _, co = w.partition(":")
            moje += int(ile)
            o.luau("workspace:SetAttribute('Moje',(workspace:GetAttribute('Moje') or 0)+%d) return 1" % int(ile))
            xy = o.luau("local v=workspace.CurrentCamera.ViewportSize return math.floor(v.X*0.5)..' '..math.floor(v.Y*0.62)").split()
            def seria(akcje, czym):  # mysz i spacja naraz, w osobnych połączeniach: jedno narzędzie klika najwyżej 3 razy na sekundę, a człowiek 6–8
                with SM.StudioMCP(timeout=30) as s2: s2.call(czym, dict(actions=akcje, datamodel_type="Client", studio_id=o.id))
            pr = [dict(action="wait", wait_time_ms=int(co))] if co else []
            mysz = [dict(action="moveTo", x=int(xy[0]), y=int(xy[1]))] + ([dict(action="mouseButtonDown", mouse_button="left"), dict(action="mouseButtonUp", mouse_button="left")] + pr) * ((int(ile) + 1) // 2)
            spacja = ([dict(action="keyDown", key_code="Space"), dict(action="keyUp", key_code="Space")] + pr) * (int(ile) // 2)
            w2 = [threading.Thread(target=seria, args=q) for q in ((mysz, "user_mouse_input"), (spacja, "user_keyboard_input"))]
            for q in w2: q.start()
            for q in w2: q.join()
            print("stuknięć", ile)
        elif r == "scena":
            w = czekajna(o, "local w=workspace return w:GetAttribute('Tryb')=='scena' and (w:GetAttribute('CzasSceny') or 0)>=%s" % w, 12)
            pomin = w.startswith("NIE")
            print(w)
        elif r == "fps": print(o.luau("local R=game:GetService('RunService') local n,m,t0=0,0,os.clock() while os.clock()-t0<%s do local d=R.RenderStepped:Wait() n+=1 m=math.max(m,d) end return string.format('%%.0f kl/s, najdluzsza %%.0f ms, lua %%.0f MB, czesci %%d',n/(os.clock()-t0),m*1000,gcinfo()/1024,#workspace:GetDescendants())" % (w or 1)))
        elif r == "zpilka": print(o.luau("local w=workspace local t=os.clock() local x=1 while not w:GetAttribute('Ma') and os.clock()-t<9 do task.wait() end w:SetAttribute('Ladunek',%s) task.wait(0.1) return 'pilka '..tostring(w:GetAttribute('Ma'))..string.format(' %%.1f',os.clock()-t)" % (w or 1)))
        elif r == "pam": print(o.luau("local St=game:GetService('Stats') local t={} for _,e in Enum.DeveloperMemoryTag:GetEnumItems() do local ok,m=pcall(St.GetMemoryUsageMbForTag,St,e) if ok and m>8 then t[#t+1]={e.Name,m} end end table.sort(t,function(a,b) return a[2]>b[2] end) local q={} for _,x in t do q[#q+1]=string.format('%s %.0f',x[1],x[2]) end return string.format('skrypty gry u gracza %s MB, części %d | całe Studio %.0f MB: ',tostring(workspace:GetAttribute('LuaMB')),#workspace:GetDescendants(),St:GetTotalMemoryUsageMb())..table.concat(q,', ')"))
        elif r == "gotowa": print(o.luau("local w=workspace local t=os.clock() while not (w:GetAttribute('Gotowa') or ''):find('%s') and os.clock()-t<15 do task.wait() end return (w:GetAttribute('Gotowa') or '?')..string.format(' %%.1f s',os.clock()-t)" % w))
        elif r == "pokaz":  # scena jak z panelu admina, bez nagród: klebek|fala|gol albo klebek|fala|obrona
            print(w, o.luau("local w=workspace local t=os.clock() while w:GetAttribute('Tryb')=='scena' and os.clock()-t<20 do task.wait() end w:SetAttribute('Pokaz','%s') t=os.clock() while w:GetAttribute('Tryb')~='scena' and (w:GetAttribute('Pokaz') or not ('%s'):find('^[kn][ao][pt]')) and os.clock()-t<40 do task.wait() end return tostring(w:GetAttribute('Tryb'))..string.format(' po %%.1f s',os.clock()-t)" % (w, w)))
        elif r == "klatki" and w != "koniec":  # nagrywa czas każdej klatki razem z czasem sceny
            print(o.luau("local R=game:GetService('RunService') if shared.C11Kl then shared.C11Kl:Disconnect() end local K={} shared.C11KlT=K shared.C11Kl=R.RenderStepped:Connect(function(d) K[#K+1]={workspace:GetAttribute('CzasSceny') or 0,d} end) return 'nagrywa'"))
        elif r == "klatki":
            print(o.luau("local K=shared.C11KlT if shared.C11Kl then shared.C11Kl:Disconnect() shared.C11Kl=nil end local b,naj={}, {} for _,k in K do if k[1]>0 then local i=math.floor(k[1]) b[i]=b[i] or {0,0,0} b[i][1]+=1 b[i][2]+=k[2] b[i][3]=math.max(b[i][3],k[2]) naj[#naj+1]=k end end table.sort(naj,function(x,y) return x[2]>y[2] end) local t={} for i=0,40 do if b[i] then t[#t+1]=string.format('%ds:%.0f/%.0f',i,b[i][1]/b[i][2],b[i][3]*1000) end end local n={} for i=1,math.min(5,#naj) do n[i]=string.format('%.0f ms przy %.2f',naj[i][2]*1000,naj[i][1]) end return 'kl/s i najdluzsza ms w kolejnych sekundach: '..table.concat(t,' ')..' | '..table.concat(n,', ')"))
        elif r in ("k", "g"):
            n, _, q = w.partition("=")
            if r == "k":
                q = q.split(":")
                print(n, o.luau(LOB + "local cel=LC*CFrame.lookAt(Vector3.new(%s),Vector3.new(%s)) w:SetAttribute('WolnaKam',true) local RS=game:GetService('RunService') pcall(function() RS:UnbindFromRenderStep('WolnaKam') end) RS:BindToRenderStep('WolnaKam',5000,function() if w:GetAttribute('WolnaKam') then c.CFrame=cel c.FieldOfView=%s end end) task.wait(0.4) return LF.Name..' '..tostring(LC.Position)" % (q[0], q[1], q[2] if len(q) > 2 else "50")).strip())
                zrzut(o, n)
                o.luau("workspace:SetAttribute('WolnaKam',nil) pcall(function() game:GetService('RunService'):UnbindFromRenderStep('WolnaKam') end) workspace.CurrentCamera.FieldOfView=50 return 1")
            else:
                x, z, kat = [float(v) for v in q.split(",")]
                print(n, o.luau(LOB + "w:SetAttribute('Przenies',Vector3.new(%g,0,%g)) task.wait(0.5) for _,p in LF:GetChildren() do if p.Name:find('ziemia') or p.Name=='drogi' then LC=p.CFrame break end end local h=LC*Vector3.new(%g,4.2,%g) local a=math.rad(%g) c.CameraType=Enum.CameraType.Scriptable c.CFrame=CFrame.lookAt(h+LC:VectorToWorldSpace(Vector3.new(math.sin(a)*24,7.8,math.cos(a)*24)),h) c.CameraType=Enum.CameraType.Custom task.wait(0.8) return LF.Name..' '..tostring(LC.Position)" % (x, z, x, z, kat)).strip())
                zrzut(o, n)
        elif r == "licz":
            q = (w or "0,12,30:0,4.2,6").split(":")
            print(o.luau(LOB + "local cel=LC*CFrame.lookAt(Vector3.new(%s),Vector3.new(%s))" % (q[0], q[1]) + """ w:SetAttribute('WolnaKam',true) local RS=game:GetService('RunService') pcall(function() RS:UnbindFromRenderStep('WolnaKam') end) RS:BindToRenderStep('WolnaKam',5000,function() if w:GetAttribute('WolnaKam') then c.CFrame=cel c.FieldOfView=50 end end) task.wait(0.8)
local cz,s=0,0 for _,p in LF:GetDescendants() do if p:IsA('BasePart') then cz+=1 end end
local R=game:GetService('RunService') local n,m,t0=0,0,os.clock() while os.clock()-t0<3 do local d=R.RenderStepped:Wait() n+=1 m=math.max(m,d) end
local St=game:GetService('Stats') local gp,cp,ile=0,0,0 for i=1,60 do R.RenderStepped:Wait() pcall(function() gp+=St.RenderGPUFrameTime cp+=St.RenderCPUFrameTime end) ile+=1 end
local TR,DC='?','?' pcall(function() TR=St.SceneTriangleCount DC=St.SceneDrawcallCount end)
w:SetAttribute('WolnaKam',nil) pcall(function() RS:UnbindFromRenderStep('WolnaKam') end)
return string.format('w kadrze: trojkaty %s, wywolania %s, CPU %.2f ms, GPU %.2f ms | ',tostring(TR),tostring(DC),cp/ile*1000,gp/ile*1000)..string.format('%s: instancje %d, czesci %d, caly workspace %d | %.0f kl/s, najdluzsza %.1f ms | pamiec %.0f MB, grafika %.0f',LF.Name,#LF:GetDescendants(),cz,#w:GetDescendants(),n/(os.clock()-t0),m*1000,St:GetTotalMemoryUsageMb(),St:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsMeshParts))"""))
        elif r == "tryb": print(o.luau("return tostring(workspace:GetAttribute('Tryb'))..' '..tostring(workspace:GetAttribute('Gotowa'))"))
        elif r == "czekajna": print(o.luau("local t=os.clock() while workspace:GetAttribute('Tryb')~='%s' and os.clock()-t<20 do task.wait() end return tostring(workspace:GetAttribute('Tryb'))..string.format(' po %%.1f',os.clock()-t)" % w))
        elif r == "wgraj": okno.wgraj(o)
        elif r == "graj":
            if o.tryb == "Play": print("już Play"); continue
            print(o.gra(True)[:200]); o.tryb = "Play"; moje = 0
            o.luau("local U=game:GetService('UserInputService') workspace:SetAttribute('Ludzkie',0) workspace:SetAttribute('Moje',0) U.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Keyboard or i.UserInputType.Name:find('MouseButton') then workspace:SetAttribute('Ludzkie',workspace:GetAttribute('Ludzkie')+1) workspace:SetAttribute('LudzkieT',os.clock()) end end) return 1")
        elif r == "stop":
            if czlowiek(o): break
            o.gra(False); o.tryb = "Edit"
        elif r == "konsola": print("KONSOLA:", "\n".join(o.konsola().splitlines()[-int(w or 20):]))
        print("  [%s %.1f s]" % (k[:40], time.time() - t0))
