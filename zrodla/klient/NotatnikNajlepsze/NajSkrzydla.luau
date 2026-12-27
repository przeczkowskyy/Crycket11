--!strict
-- BUTTERFLY EFFECT (Paweł, 27.12.2026: animacja zrobiona w Blenderze, bez Higgsfielda). Z kartki wychodzi maleńki złoty motylek i siada kotkowi na nosie. Kotek robi zeza i zastyga. Motylek macha RAZ… i nic.
-- Dopiero po chwili przychodzi podmuch: kartki lecą, z trawy zrywa się rój, sto motyli układa się w obrys skrzydeł, a za kotkiem rozwija się olbrzym, którego skrzydła są pyskiem kota, i otwiera oczy. Kotek dalej stoi
-- z zezem i motylkiem na nosie, bo boi się ruszyć. Potem obaj, malutki i olbrzym, machają naraz: rój leci w obiektyw, a za nim jest już godło i olbrzym, który przy pełnej liczbie puszcza oko.
-- RUCH ROJU I SKRZYDEŁ policzył Blender (swiat/skrzydla_drop: czasy.py, ruch.py, scena.py), a zapiecz.py włożył jego próbki do bloku <DANE>; tu są tylko odtwarzane, więc wszystko jest funkcją czasu q.
-- KAMERA patrzy od cięcia do cięcia (CIECIE…CIECIE2) od przodu, więc na ten czas noc z klocków (ef.noc) staje za plecami kotka jako kopuła, a po powrocie układa się tam, gdzie u innych.
-- KOTEK bez zmian w modelu: zez, mrugnięcia i zdziwione brwi to płytki przyklejone do głowy (s.R.Head). Bez kości głowy (stary wywóz) płytek nie ma, a motylek siada w przybliżonym miejscu.
local Pojedynek = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek")
local L: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Cegielki: any = (require :: any)(Pojedynek:WaitForChild("Wspolne"):WaitForChild("Cegielki"))
local gladko, mix, klucze, wyjscie, los, E = L.gladko, L.mix, L.klucze, L.wyjscie, L.los, L.E
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, min, max, abs, exp, clamp, floor = math.sin, math.cos, math.rad, math.pi, math.min, math.max, math.abs, math.exp, math.clamp, math.floor
local Y, ZERO3 = Vector3.yAxis, Vector3.zero
local DALEKO = CF(0, 4000, 0)
local K = 1.6 -- skala kotka (Postac.SKALA)

-- <DANE>
-- Wypiekł to swiat/skrzydla_drop/zapiecz.py (chwile i klucze: czasy.py i ruch.py, ruch: animacja z Blendera). Nie poprawiaj ręcznie.
local Q = { WYCHODZI = 0.06, CIECIE = 0.52, SIADA = 0.86, UNOSI = 0.96, MACH = 1.17, PODMUCH = 1.5, WSTAJE = 1.9, ROZWIJA = 2.16, OCZY = 2.44, PATRZY = 2.6, ZAMACH = 2.78, KLASK = 3.16, AKT = 3.2, CIECIE2 = 3.3, GODLO = 3.62 }
local POZA = {
	gora = { { 0, 0 }, { 0.1, 0 }, { 0.4, 15 }, { 0.52, 21 }, { 0.7, 27 }, { 0.82, 22 }, { 0.9, 17 }, { 0.98, 19 }, { 1.46, 19 }, { 1.53, 21 }, { 1.64, 33 }, { 1.86, 24 }, { 2.2, 20 }, { 3.1, 20 }, { 3.24, 6 }, { 3.5, 0 } },
	bok = { { 0, 0 }, { 0.3, 0 }, { 0.52, -9 }, { 0.64, 9 }, { 0.76, -5 }, { 0.86, 0 }, { 3.4, 0 } },
	sklon = { { 0, 0 }, { 0.45, 0 }, { 0.8, -2 }, { 0.88, -6 }, { 0.98, -3 }, { 1.48, -3 }, { 1.62, -19 }, { 1.92, -12 }, { 2.16, -9 }, { 2.3, -13 }, { 2.6, -7 }, { 3.05, -6 }, { 3.24, 0 } },
	kuca = { { 0, 0 }, { 0.8, 0 }, { 0.87, 0.12 }, { 0.97, 0.02 }, { 1.49, 0.02 }, { 1.58, 0.2 }, { 1.8, 0.1 }, { 2.18, 0.1 }, { 2.26, 0.22 }, { 2.5, 0.1 }, { 3.1, 0.1 }, { 3.2, 0 } },
	strach = { { 0, 0 }, { 0.84, 0 }, { 0.9, 0.35 }, { 1.3, 0.25 }, { 1.49, 0.25 }, { 1.57, 1 }, { 2.05, 0.75 }, { 2.18, 0.8 }, { 2.3, 1 }, { 2.7, 0.7 }, { 3.05, 0.9 }, { 3.2, 0.9 }, { 3.4, 0.2 } },
	wiatr = { { 0, 0 }, { 1.48, 0 }, { 1.56, 30 }, { 1.9, 24 }, { 2.12, 14 }, { 2.24, 32 }, { 2.55, 15 }, { 2.8, 8 }, { 3.14, 8 }, { 3.22, 34 }, { 3.6, 10 }, { 4.2, 0 } },
}
local OCZY_K = {
	srodek = { { 0, 0 }, { 0.78, 0.1 }, { 0.88, 1 }, { 2.52, 1 }, { 2.6, 0 }, { 2.76, 0 }, { 2.84, 1 }, { 4, 1 } },
	bok = { { 0, 0 }, { 0.5, -0.7 }, { 0.62, 0.8 }, { 0.74, -0.6 }, { 0.84, 0 }, { 4, 0 } },
	gora = { { 0, 0 }, { 0.5, -0.5 }, { 0.64, 0.6 }, { 0.76, 0.5 }, { 0.88, -0.55 }, { 2.52, -0.55 }, { 2.6, 0.05 }, { 2.76, 0.05 }, { 2.84, -0.55 }, { 4, -0.55 } },
	powieka = { { 0, 0 }, { 1.36, 0 }, { 1.4, 1 }, { 1.43, 1 }, { 1.47, 0 }, { 2.5, 0 }, { 2.54, 1 }, { 2.58, 0 }, { 4, 0 } },
	zrenica = { { 0, 1 }, { 0.84, 1 }, { 0.9, 0.72 }, { 1.5, 0.72 }, { 1.58, 0.56 }, { 2.5, 0.56 }, { 2.6, 0.48 }, { 2.78, 0.48 }, { 2.86, 0.6 }, { 4, 0.6 } },
	brwi = { { 0, 0 }, { 0.8, 0 }, { 0.88, 1 }, { 0.98, 0.7 }, { 1.5, 0.7 }, { 1.58, 1.3 }, { 2.5, 1 }, { 2.6, 1.5 }, { 2.8, 1 }, { 4, 1 } },
}
local DRZY = { 2.4, 3.12 }
local KAM = { { 0.52, 2.5, 5.7, -6.7, 0.1, 4.85, -1.5, 41, 0 }, { 0.86, 1.75, 4.95, -6.9, 0.1, 4.62, -1.3, 37, 0 }, { 1.17, 1.4, 4.75, -6.5, 0.12, 4.55, -1.3, 34, 0 }, { 1.49, 1.3, 4.7, -6.2, 0.14, 4.55, -1.3, 32, 0 }, { 1.61, 1.8, 4, -8.4, 0, 5.5, 0.5, 60, -5 }, { 1.88, 1.5, 3.2, -10.2, 0, 7.6, 3, 63, 2 }, { 2.14, 1.1, 3.1, -9.6, 0, 9, 5, 65, 0 }, { 2.28, 1, 3, -10.2, 0, 9.6, 6, 72, 0 }, { 2.62, 0.9, 3.2, -8, 0, 8.6, 4.5, 70, 0 }, { 3.1, 0.8, 3.1, -7.1, 0, 7.9, 4.5, 68, 0 }, { 3.17, 0.8, 3.1, -7, 0, 7.9, 4.5, 67, 0 }, { 3.24, 0.8, 3.1, -9.2, 0, 8.4, 5, 76, 0 }, { 3.4, 0.8, 3.1, -9.4, 0, 8.4, 5, 76, 0 } }
local WSTRZAS = { { 1.5, 0.42 }, { 2.26, 0.34 }, { 3.18, 0.5 } }
local LOT_A = { { 0.06, 0, 4.95, -3.62 }, { 0.18, 0.22, 5.6, -3.5 }, { 0.32, -0.42, 6.2, -3.3 }, { 0.44, 0.3, 6.7, -3.1 }, { 0.57, 1.2, 6.9, -3 } }
local LOT_B = { { 0.48, 1.75, 5.2, -3.5 }, { 0.6, 0.7, 5.95, -3.3 }, { 0.68, -0.95, 5.25, -3.1 }, { 0.76, -0.45, 5.9, -2.9 }, { 0.81, 0.25, 5.55, -2.5 }, { 0.9, 0.2, 4.6, -1.7 } }
local SKRZ_Z = { { 0.84, 40 }, { 0.91, 10 }, { 0.98, 42 }, { 1, 44 }, { 1.12, 82 }, { 1.16, 84 }, { 1.205, 2 }, { 1.25, 4 }, { 1.36, 40 }, { 1.49, 44 }, { 1.54, 78 }, { 1.62, 60 }, { 1.9, 34 }, { 2.2, 40 }, { 2.26, 70 }, { 2.4, 30 }, { 2.78, 26 }, { 3.1, 82 }, { 3.16, 85 }, { 3.2, 2 }, { 3.3, 4 } }
local KARTKI = { { 0.805, 0.808, 0.515, 0.286, 0.054, 0.383, 0.408, 0.045 }, { 0.049, 0.999, 0.652, 0.235, 0.435, 0.974, 0.898, 0.844 }, { 0.392, 0.493, 0.677, 0.061, 0.556, 0.271, 0.88, 0.064 }, { 0.679, 0.87, 0.227, 0.895, 0.872, 0.019, 0.707, 0.001 }, { 0.503, 0.437, 0.203, 0.325, 0.806, 0.316, 0.149, 0.699 }, { 0.449, 0.799, 0.236, 0.32, 0.8, 0.507, 0.506, 0.236 }, { 0.015, 0.933, 0.086, 0.845, 0.368, 0.951, 0.399, 0.936 }, { 0.556, 0.24, 0.741, 0.674, 0.684, 0.464, 0.222, 0.641 } }
local KOPULA = { { 22, 7.5, 20, 15.5, 0 }, { 17.5, 23.5, 19, 15, 42 }, { 6, 31.5, 19, 13, 78 } }
local GP, GS = Vector3.new(0.342, 9.61, 5.26), 4.526
local SKRZ_OD, SKRZ_KROK = { 1.6, 3.55 }, 1 / 30
local SKRZ = {
	"-i-i-i-i-i-i-i-i-i-i-i-i-i-i-i-i-i-m3tBPPgYL[lY]UaR,P&OWO~PnQxS6TLUIUyUyUOTrTNTgUzX2[;_yceg/iqjM]0J7?U>4",
	"-i-i-i-i-i-i-i-i-i-i-i-i-i-i-i-i-i-i-l0a;,HgTI[G^<[=WBS:P#MpLkLmMgOCQ?S<TxV'VYVcV`VqWSXsZt^Ia6cyfBcqVGHQ",
	"/H/H/H/P45?$K&TeZD[}ZVWXTDQpPIP-P_QbRpSsT]U+U:U4T}TdTIT1SwScSMS7R{R`RCR&QfQJQ2PxPgPXPNPIPHPHPHPHPHPHPHPH",
	"/H/H/H/H/H/_40=(GQQ/XD]Q^`]IYbVFS<PvOQO+OQPOQjS+T9U.U`UqUhUKU#TST*SbSBS)RoRZRER/QsQYQ@Q(PnPZPLPCP?P@PBPB",
}
local ROJ_LO, ROJ_KR, ROJ_W = Vector3.new(-39.8451, 0.1000, -20.7641), Vector3.new(80.0672, 41.5308, 31.9336) / 8280, 2.559
local ROJ_F = "^>UglcL[/P'|=T*{gFtD`+X{PbAORWGGDJkHAE@F_C/w)ho>6|7%dEjuBFwE1sR4tEYrKen;-DmgW@]rlakWbXmQdp?b=spB" -- faza i tempo machania każdego motylka
local ROJ = { -- [odcinek][motylek]
	{
		"H2'apQ=o;?#H2'apQ=o;?#H2'apQ=o;?#H2'apQ=o;?#H2'apQ=o;??I#,,rWAs>=XJ_1BuOCsA;ZL}6?x+EsC7ZOT:7xsNoD1XPt=KvVd`F,RN[B/r8oYJ0OI.DonQoYJ0ODL@FlNoYJ1OBJ8@kgoYJ1OB(1`k^oYJ1OB<.2khoZJ1OBN,nkjoYJ1OBJ,8kSoYJ0OB6+uk-oYJ0OAr+^jWoYJ0OAK+Hi~oYJ0OA$+2iJoYJ0O@[*yhxoYJ0O@:*ehPoYJ0O?{*Sh/oYJ0O?d*HgooYJ0O?P*EgUoYJ0O?A*Jg>mTN-Q?:*`g$@GR'V?O+^fP:`G-Z@E.6e]<fG/ZB&2;d[>hG/ZD+6Wck?jG0ZF+:/c?@lH0ZJ&6+cxlcH2ZS1'[U}UMJ$ZRg'SSWeTG)Z",
		"Zf$Aoul<`l#Zf$Aoul<`l#Zf$Aoul<`l#Zf$Aoul<`l#Zf$Aoul<`l+ZQ&qpzO)gHJYL)GsUK)_?bWM,5vjJ+Z:aTm/@xXN/Y3_Rp4#w(d<Y.XT1<-rwoFV0TXnB6n|oGV0T^#?jleoGV0T_p8OktoGV1T`21zkkoGV1T_z.FkxoFV1T_f-*l*pGV1T_a,fl/pGV1T_e,hl-oGV1T_q,{l$oGV1T`&-6kroGV0T`7-Ik`oGV0T`H-RkKoGV0T`U-Rk9oGV0T`_-Ik+oGV0T`d-<j}oGV0T`e--jxoGU1T`b,{jxqNQ1W`[,pjySnJ.]`O-$jg8MM*a`&.Di{8EP,b^}1Hh^9AQ-b]@5Pg8:>R.bZM9Bf5;:S.bXz8@c>Z@F(bT..:N'YBD(bSM-<L.ZJ;*b",
		"Ii&klxXt5T#Ii&klxXt5T#Ii&klxXt5T#Ii&klxXt5T#Ii&klxXt5TBJB**nbQw9HaKN-cq-Ow<BcM*1-sFNu><cNw4;t?Op?4`Oe8>rrdcF-YM1?3oso[I1UGtBPmEoZJ1UD'=3l,oZJ1UC*4/keoZI1UCd-%kho[I1UDP)Hkvo[I1UDz(0l,o[I1UE+'il:pZJ1UE''alGoZJ1UDr'hlPoZJ1UDZ'tlToZJ1UD?(&lPoZJ1UD&(5lFoZJ1UCk(Bl5oZI1UCW(Nk|oZI0UCI(VkdoZI0UC@(YkJnZJ0UC<(Uk3lUO,XC>(JjxZER&_CE(WjN>LU'cCX)yiK8PU+cD,--gs6TT,cD|1Hf<5XQ-cF'5Qe47`L.cK268d$fe87cWR0bS{^FB(cVs/TR?_Y6/c",
		"TR%IT<_1^k#TR%IT<_1^k#TR%IT<_1^k#TR%IT<_1^k#TR%IT<_1^k?UF&YUWV)WfWVY'VXRR&UaXWk(C^$P%T[XXN)%cmM$XWVX'*lj&J+hZQVW/jnCF1m_MUV7ho7F2m`MUl?Kn1F2m`MVbDSm#F2maMWOF}l?F2maMWyGcl#E2maMX.GhkmE2maMX>GqkRF2maMXPH)k1F2maMXfHFjhF2maMX|HjjDF2maMY7I4j'F2maMYKIZioF2maMY]J%ieF2maMYlJJieF2maMYwJoinF2m`MZ$K6i|F2m`MZ-KVj1K0kbPZ4Koj@[0ehUY|K`j?K3M.XX_JPiqQ2G/XUrH8i#R2G0XR8EMh+R2H0XNqB{gIR1I0XKi=#e:lNf3XIj+eQ1O_a(XJO+VNYZVf*X",
		"Vs#t[^h;am#Vs#t[^h;am#Vs#t[^h;am#Vs#t[^h;am*W2%m];Z*`aEWY')_gT%YYZW{(/cwQ$VTZW|(~i6M#TNZW;)insL$XKXUa+os1K-kYRT71BsnE2laOTX:'q<E3lbOVOBLnFD3lbOXYH.l[D3lbOZ'JvktD3lcOZfKhkdD3lcO[$Kmk^D3lcO[<KqkMD3lcO[VK|k6D3lcO[sL/jxD3lcO]3LBjbD3lcO]LLXjRD3lbO]`LpjKD2lbO]mM-jKD2lbO]sMGjPD2lbO]tMdjXD2lbO]qM~jaE2lbO]lN;jhJ0lbR]bNIjjQ0qPW]+MyjUW4P.ZZ4L/isX3M.ZVkI,hoW3L/ZRkEigmV2L/ZO9C%g0T1K0ZM|=:f(mTZ/ZN;,*TuVW[%ZNA+dRSY]S&Z",
		"Dw%EnHNz=K#Dw%EnHNz=K#Dw%EnHNz=K#Dw%EnHNz=K#Dw%EnHNz=K#Dw%EnHNz=KCEc&^q<L{IBeGE'muIJyM=iI{)NxkOuM5fLY-Rxgj_K._Lv6/twpQO0ZI`@Sp8pQP0ZEFD8m3qPP0ZBDA[krqPP0Z@{=VkVqQO0Z@Y:ok^qQO0Z@_9XkhqQO0Z@f9.klqPP0Z@k9%kmqQP0Z@l90kpqQP0Z@i9DkvqQP0Z@a9^k~qQP0Z@U9xl-qQP0Z@H:6l7qQP0Z@9:Nl@qPP0Z@):clGqPP0Z?v:slJqPP0Z?i:{lLpHS0^?^:zlNY1Y2d?a:rlFBSQ%h@D;'klLkG,iB<;xjRMmH.iE?=LhzMnH.iHY?/gaMoI/iMd>4dCg]47iW@3COJ^@@+iVW1eM|YO20i",
		"TT$L~OLu5S#TT$L~OLu5S#TT$L~OLu5S#TT$L~OLu5S#TT$L~OLu5S#TT$L~OLu5S0Sa%|~~XqKoKQ[&}~tUoOrYNq's}/ViIvWLL)SxtPj0<QK~-ar{[n4>NMi44n4]n5>NP3:7kz]n5>NQt=okH]n5>NRc?>kT]o6?NRy?Zkl]o6?NRz?Vkw]o5?NRw?Ukv]o5?NRt?Xkp[o5?NRo?[kf[n5?NRj?]kX[n5?NRc?YkL[n5?NR]?UkA[n5?NRV?Pk7[o5?NRR?Lk/[o5?NRP?Kk+]o5?NRO?Lk*[o5?NRP?Mk.Vq6>QRR?Ok8Fq9<VRG?bk36EQ-YQe@2jXC9P,YP2@RiPI5M-YN&@9hCL3K.YKu?;gWO2I/YKA:?dihVZ+YN'+<N_S[W%YNG*}L:U[Z&Y",
		"S|$GSWmC[p#S|$GSWmC[p#S|$GSWmC[p#S|$GSWmC[p)TI(@Ste4aiEUJ,tU]_.beZVh2'XlY+caZW|6i^:S(bZZXY:EcoM%ZVXX%<riX34PfRVt?;mA3BXoOW$C)n)4BYoOXkG]mD4BZoO[+J{lZ4BZoO]lL@l44BZoO^ZLYl'4BYoO^xLXl%4BZoO_/Lfk}4BZoO_AM%kt4BZoO_TMGkc4BZpO_gMkkK4BZpO_xN.k/4BZpO`)NCjk4BZpO`2NPjJ4BZpO`7NTj+4BZpO`:NUil4BZpO`9NSiU4BZpO`9NSiF;:[pQ`9NUi=X3`pV`$N@i.SkTuZ^cM.hMNnYrZZXJ[g3NnYrZV-G?e]OoYrZQbD;dFOoXqZN|?1aU7P:oZMN.>M.LA?xZMy-SJ}JF9vZ",
		"MF'+y&Ks8@#MF'+y&Ks8@#MF'+y&Ks8@#MF'+y&Ks8@#MF'+y&Ks8@JN`*9yJIp?6hP`-]xzImB1iRq0gvzIiD-iT:3fs=Ec=-fS585o.Rn0B_N*?=lCZo4@ZGX?mkE]o5?ZDW73kD^n6>ZEc-nk]^n6=ZH-(rks^n6=ZIt':l&^n6>ZJh'/l6^n6>ZK,'?lI]o6?ZK9'Ol_]p6@ZK9'Zlu]p6@ZK4'_m,]o5@ZK-'^m7[o5?ZK%'Ym;[o5?ZJz'Um6[n5?ZJr'Sm+[n5?ZJl'Rlx[n4?ZJg'Rlf[n4?ZJc'QlTTk1=^J]'Kl?P?X'eJ8'Qk]L9R*iI3(Kj/G9U+iGi*gh0B:X,iF[-wfH><[.iF-10eB7A[/iK:12e.;:dliXM+yV?HY_ziW`+7TJ@Cgri",
		"X@%#i3Ky<L#X@%#i3Ky<L#X@%#i3Ky<L#X@%#i3Ky<L#X@%#i3Ky<L@Wz%pk#L|GZ`Vw&OmlKzIbdU:',pSKwIgdS4((r/IsGmaQX+Fqk5SQuYR;3Roj1KSqVV%>rm`1JTqUZaEOlI1JTqU_0E_kz1JTqU`}C@ku1KSqUaZABkz1KSqUad@Aku1KSqUaj?}k[1JTqUat?|k51JTqUb'@.ja1KTqUb8@?j+1JTqUbJ@NiS1JTqUb]@Wi%1JTqUbn@Yh[1JTqUb~@Vh?1JTqUc2@Qh.1JTqUc@@Nh'1JTqVcO@Mh*4@UpYcT@Kh7N&_Y_bt@1hEP0N1c`Z?VhCP0N0d[q>vh0P1P0dWj>LgtQ1Q0dTG>=gbP1S0dRK8[egkIT,dP)(DP?SRR#dP#(LMe`SR&d",
		"M_&hLVo]Lp#M_&hLVo]Lp#M_&hLVo]Lp#M_&hLVo]Lp#M_&hLVo]Lp#M_&hLVo]Lp<Ld*zMobqAhYK+/wPuYv@c_IK4nUmQx?_]He8r]EHu:_VIe;ad@Dp6aRKp=FiHDo6aRM_>CkoDo5aRNT>plOEo5aRNl?%lJEn5bRNl?*l7Dn5bRNh?1l,Dn5bRNh??l%Do5bRNh?Sk}Do5bRNi?ikzDo5bRNh?{kvDo5bRNe@+koDn5bRN^@.keDn5bRNT@)kWDn5cRNI?ykFDn5cRN=?jk2Dn5cRN2?YjxDn5cRN(?MjbIn6fUM}?LjAYh:oZN0?miJ`CXy_O(@HgkV:Vw_Pk@`euR6Rv_Rp@3dKO4Nt_Tj?'caN2Kr_V68vcI2T`n_U{(*RnN`U{_U&'sPNH[Z{_",
		"NG%MZ9^3o[#NG%MZ9^3o[#NG%MZ9^3o[#NG%MZ9^3o[7N+(:Z^N.lEVM?+B[bM-f>bKz.D^JP+b>bJI0vaBS(_@bI42eekV'^E_I/4Kk+W+hEXJH7KneZ1mBTKK<3o0Z2mATK?A1mzZ2mATJSDllnZ2m@TImFgl7Z2m@TIFGMl'[2m@TI3Gdl+[2m@TI%Gxl0Z2m@THsH7l3Z2m@THdHUl2Z2m@THTHsl+Z2m@THDI/kyZ2m@TH5I@kgZ2m@TH(IKkQZ2m@TGyIQk<Z2m@TGqIVk)Z2m@TGmIZjuZ2m@TGlI]jjV1m?WGpI[jdD4j9^H)IGjRJiN*aH{HbisRlT,bK)G:h^SmT-bN8E7g6TnT.bQTC,f+ToS/bP[?'d6kHc1bML0jRRZUb(bM`0#PGbCl3b",
		"Ke$v^i]p6a#Ke$v^i]p6a#Ke$v^i]p6a#Ke$v^i]p6a7KV&T_^Uy>YWKA'uavS|EWdK-)+e?Q}HTdK+*)iQP~JOdKV+$muP~LKaL_-Iq&6mMiZM73HqD4_GpVKr<^oQ4_FpVI)EHmT4_FpVF9JplD4_FoVDGLpku4_FoVCZM,kk4_GoVCGLyke4_FpVC@LzkT4_FpVC;M-k<4_FpVC7MGk#4_FpVC1Mgji4_FpVC)N*jY4_FpVB{NFjP4_FoVBpN`jO4_FoVBdNsjR4_FoVBWO$jW4_FoVBKO*j^4`FoVBAO(jb9gFoYB<NsjbKnFr`B_N&jPD6JsdDAKpitE4LrdG`HDhqF4MrdKqDYgjF3OrdO]A_g#G2PrdS_=ze16FikdY&0.RnFbWxdX&.pQ3JQkud",
		"S:%AQIZ1eh#S:%AQIZ1eh#S:%AQIZ1eh#S:%AQIZ1eh#S:%AQIZ1eh=T0&hR;S+[gYUU'zTYR(We^W&)-XRS&V_^Wl+7_3U%^NZW_0ZeM].e=TXk:Rj%c6f8Q[p?5l,e7e7Q^^9_l]f8d6Q^'00lTf8d6Q[O).lAe8d6QZ<%jl3e8d6QYa$[l'e8d6QYL$-kxe8d6QYK#gkke8d6QYT#Dk^e8d6QYd#%kPe8d6QYt##kEe8d6QZ'##k<e8d7QZ5##k9e8d7QZB##k;e7d7QZN##kBe7d7QZY##kNf7d7QZe##k`h7Z4TZt##krkeW3Y[6#+khJlK-][m$hjz?fC/^]I(giX;d?1^]a-wh8:d;4^]L2dg><g5<^Y32Feq=fAp^P_+kS^HTF|^PH+KQDBXCy^",
		"KL%(W8_n7e#KL%(W8_n7e#KL%(W8_n7e#KL%(W8_n7e2J}'NX+Xu=bMJ3*2ZLVx@_ZI@-$_3SzBZZHp/WctP|CSZI=24hsMzCCXJ=6TlQYr<:RI=>4m_ck;8OE{@em9ej<7OCv9wl[fi=6ODD/wl7fi=6OEu(nl)ei=6OG+%Ul*ej=7OGf$Zl3ej=7OG~$KlCek=8OH($RlTdk<8OH$$clgdk<8OGv$qludk<8OGi$xl~dj<7OG[$vm%ej<7OGP$lm$ej<7OGH$]l}ej<7OGB$Klyej=7OG>$;lwej=7OG;$.lvekC4RG4$&luX5Z.WFx$ClQH9^-ZFA&*k=B;a.ZE_)biE?<d1ZE9.?gP=<g4ZE?2^f6a8meZF42&c}BBKyZL(+IOwNBJ{ZL`+=MLCK@xZ",
		"Z+&krlle?i#Z+&krlle?i#Z+&krlle?i#Z+&krlle?i#Z+&krlle?i#Z+&krlle?i;YM+KtIdp?e]Wk12w.bqCifU27(y:YrFmdRf<3xH8]Kt]R|ADtC1QOrXVsFJos1PPqX[]F8m*0PPqX_uAjkz0QPqXaF=2kf0QOqXal:Jko0QOqXau97kq0PPqXb08cka0PPqXbS8MkB1PPqXc%8Gjs1PPqXcT8Mj@1PPqXd%8Zii1PPqXdJ8pi:1PPqXdf9-hn1PPqXdy9IhO1QPqXe)9eh;0QPqXe/9}h10QPqXe1:4h10JRp[e+:Bh4L.mJbdQ:VgvM4X.fba;:ftM4W.g_Q<ZeAM3V.gZo>:crL3U.gWS?jbwK2U/gVn;IaYlKG.gTb+DONXEL%gSv*jMBbQA)g",
		"Jp%.zvAr<?#Jp%.zvAr<?#Jp%.zvAr<?#Jp%.zvAr<?#Jp%.zvAr<?:Kp&h{{GtI6[Mw(A|mIqL2dPa)||KJnN.dSG+ry|NgL)bTZ/Nu5fLT)ZRF6op%pJT0VLt@lllpJT0VG,F@kXpJT0VC0EukJpJT0VA5CBk[pKS0V@ZA=knqKS0V@U@:kyqKS0V@S?rk{pJT0V@L?mk|pJT0V@A?~k}pJT0V@3@@l$pJT0V@#@el'pJS0V?nA/l+pJT0V?^APl-pJT0V?MAll.pJT0V?>A~l-pJT0V?1B*l)pJT0V?%B)l%lAU0Y>|AxkzQ;T(`?IAWkWOkT+dA/A0jSMmT-dD=@xi#KmT.dH(@~gZKnS.dKLA9ffJoR/dMx<Fe.j]K-dR<+fR@ZLT$dQ}+6P-_IW&d",
		"Y~$7c<Ns4H#Y~$7c<Ns4H#Y~$7c<Ns4H#Y~$7c<Ns4H#Y~$7c<Ns4H0Yy%8d^T}HSOYM%dh*T}NXbXE&9l[S|M_bVU'{pHOwFg_T|-Hq`;hEoXV482pD3[IpTZ=?Dn>2ZJpT^M<Alo2ZJpT_643l-2ZIpT^U-6kt2[IpT]k)Okp2[IpT]@($ke2[IpT]1'AkH3ZIqT]2&wj}3ZJqT]>&XjO2ZJqT]Q&<j$2ZJqT]i%|i]2ZJqT^%%`iD2ZJpT^<%Di72ZJpT^Q%+i32ZJpT^e$ri62ZJpT^t$ei=1ZJpT_#$_iF/TOpW_)$liKV/di^^z%giEkaCpa^J(Ki'heCob]H,phSehBob[+1]h%cjAnbYk5Ygcak@nbXC49eY>^LxbSh+KP|HYM|bS1*{NkEUV|b",
		"Mk&N|@Bn::#Mk&N|@Bn::#Mk&N|@Bn::#Mk&N|@Bn::#Mk&N|@Bn::@Nu)e|5CmB2cPn-L{*EkD/gR{11xDFfE+gT_4Bt'B]B)dU(78o*Lk2f]S;:lkNDn5cXOS?ajLDn5cXKTDhjvDn6cXHYHXkTDo6cXG#JbkyDo6bXFJKMl,Do5bXF?Kdl4Do5bXF9Kwl:Do5bXF2L4l>Do5bXF(LSlADo5bXEyLvlBDo5bXEmM<lADo5bXEcM]l@Do5bXEZMwl?Do5bXEUN.l?Do5bXETN7l?Do5bXEVN8l>Eo5bXE[N/l;Kp5d[EiMll*RIL}cFFLSkAH8DtgH4IfidI6EsgK2EsgZJ5FsgNLB4ekK4HrgQ9?Qd`L2JrgPP9(cg3VGrgNL(-QlNNG}gNY(8O2?_Bug",
		"W)$?wop]Bl#W)$?wop]Bl#W)$?wop]Bl#W)$?wop]Bl#W)$?wop]Bl,Vg&fxLcpBiKUD)/y_]rHlbS(+wzVZpIobPX/LyOYkAq`P(5<ubNn2cXSr=xq&Fo4aUYb?OmjDn5bT]Q78l8Cn6cT[J-vkmCn6dTY+(rkoCn6dTWF'4k|Cn6cTVU'(l+Dn6cTV6'9l.Do5bTV-'Ll,Eo4aTV2'^l&Eo4aTV?'ikyEo5bTVN'jkoEn5bTV^'bkeEn5bTVk'Qk^Dn5bTVu':kZDn5bTV}&}k[Do5bTW)&ek`Do6cUW0&NkgHr8dWW>&<kgSnK.^Wp&Ak>IkQ,bY&'Hj,ChP,bZT*$hL=dO,b[c-Zf|7]P-b]21;f&3QU.bVx/KeNf;^1bJ.'RTdPRe(bJN'zQsf>a0b",
		"GB$UUb[o4a#GB$UUb[o4a#GB$UUb[o4a#GB$UUb[o4a#GB$UUb[o4a.F{'fVtTw;ZQFL+)Z^Q{?UjFL.eaDN{AMjGg2dgENx?AgID8<kXTr6B`H;?^m3Xp3CZEE>hm0Zo4AZE)56l_[o5@ZGw-@l8[o5@ZK/)wl$[o5@ZM+)3kz[o4@ZMs):k{[o4@ZN))8kqZn4@ZN#(~k`Zo4AZMj(XkJZo4AZMN(+k3Zo4AZM3'YjwZo4AZLy'4jaZo3AZLi&ujKZo3AZL_&ej8Yo3AZL[&]j&Yn3AZL^&[ioYn3@ZLd&^iXUj39_Li&ai:IMT$eLM&lh[M9T*iKH'QgTJ6V,jIk)6f<H5Y.jH<+be9E5_0jG?.Dd_D4e5jIf-3e<:8[njQ;'6WPMOU~jQ$'=U$@C[wj",
		"WJ(7zgMt4U#WJ(7zgMt4U#WJ(7zgMt4U#WJ(7zgMt4U#WJ(7zgMt4U#WJ(7zgMt4UAV'-6|%Vs:eZSa2s|bYo?l[Q$81{*UjBsYOf<XvX<XLxSQ{Acq61TNqPWGElmQ1TNqP]UCJku0TNqP`.=2kS0TMqP`^7bk`0UMqP`F4bkr1UMqP`*3Lks1UMqP`$2vkX1TNrP`.2Xk*1TNrP`C2EjI1TNqP`b28i`1TNqPa'20ht1TNqPaG2.h01TNqPaf23gP1TNqPb$2>fy1TNqPb82NfO1TMqPbF2bf11TNqPbP2vez2OQsRbT3,erW2^oXbE3FenicMs[aN47eR_kNs[_G5|dp]lMs[[J8Hc|[mMr[XM:oc<ZnKr[UE9Zax9`<n[O`0-QLDMF{[O^/?OJEO<x[",
		"Tw&1p.Uu7Z#Tw&1p.Uu7Z#Tw&1p.Uu7Z#Tw&1p.Uu7ZAT5(cq@]s@f`Rv+Yri^rEjbQ5.Ish^pInbOG0ps^^kKsbN53Iq{bcDt`O=8*o:Po1]XTD?4m'Hp3_UZ@>Ck{Fo4`T]04zk`Eo5aTYi-0kdEo5aTVS)kkoEo5aTTJ)*kyEo4aTST)5l'Eo4aTS:)7l*Eo5aTS:))l+Fo4`TSI(gl,Fo4`TS_(?l+Fo4`TSv'pl(Fo4`TT.'Fk~Fo4`TT>&}kuFo4`TTI&akiFo4`TTO&NkYFo3`TTQ&GkHGn3`UTM&Kk6Lk0cXTF&Yk#_`?u^TM&rj[V;YwbU0'OigU7WubVT(|hDX6XtbX.+Cf{]7ZsbY?.-e{b9[qbX+/|cG[?r9bS).fO9[HX&bR]-tM?YHc(b",
		"H?$2sy]q7_#H?$2sy]q7_#H?$2sy]q7_#H?$2sy]q7_#H?$2sy]q7_+HX&&u%Px>DJIk'VvsMwF9aKq)8x@KsJ3aND+6x%NlI-_P>.du5gLR)WOt5Xq#oGU0TLT?@mcoGV0SH(G&l*oGV1SD[I?k[pGV1SBpHRk`pHU1SB:G4kppHU1SB2F=kwpHU1SB+EtknoGV0SAyEkk[oGV0SAcEvkCoGV0SAFF6k)oGV0SA(F]jioGV0S@eG-jNoGV0S@HGXj6oGV0S@1H$i}oGV0S?{HEiloGV0S?nH_i]oGV0T?dHqiSk?X0W?hHqiMTVT$]@UH+i8ZmR.aB}F,h[YnQ/aFqCGghXnQ/aJwA#g#WoP/aN6?LfUUpN0aPy9>e~nXE1aTj'sTNUFN$aT+'cR+_KH&a",
		"TY%1paTu5U#TY%1paTu5U#TY%1paTu5U#TY%1paTu5U8T.&sq]XvAeVR|(MriUtFk_Q=*'sJTqHo_OE+Ks+TnIs_MT,_qJWgCv[LG.MnUQl/@UL~2FkaZo4@ROL8<jLZo4ARR@=ijeZo4@RTCA:k?Zo4@RUEBokgZo4ARUdC9kzZo4ARUfC8k~Zo4ARUdC7kxZo4ARUcC<kpZo4ARUdCIkhZo4ARUfC_kbZo4ARUiCzk_Zo4ARUnD:k]Zo4ARUsDTkZZo4ARUzDlkXZo4ARV&D{kTZo4ARV/E&kPZo4ARV9E%kJVp6>UVDDxkFHoA3ZVDDbk:CKN%_UlD'jdQ6I,_T3BmiWQ4I-_QaA)h6R3J._O%?:g.R2J/_LR;dcsgKh1_KH.rN7Sa^(_L+.6L#TSl,_",
		"W9%eW;Kv:E#W9%eW;Kv:E#W9%eW;Kv:E#W9%eW;Kv:E#W9%eW;Kv:EAWb'WYVM{BG`X3)`^bL|EJcXD+mc|L}FNcWt-yiTK}IU`VX10m{,[XiYUh7<oS1HUpUW*@0n]2GUqUZ+G:m72GVpU]pI:l?2GVpU_IHFky1HUpU`'G.kt1HUpU`;FDk{1GUpU`MF/l)1GVpU`eF6l61GVpUa%FNlF1GVpUaBFqlU1GVpUa^G7ld1GVpUawGTln1GVpUb0Ghlt1GVpUbBGqlu1GVpUbPGplr2GVpUbZGgll2GVpUb`GXle7?WqXbOG9lQAbMx_a@FCkfHkOuc^MDtj/JmOtcYHC@h>KnNscUJB,fwLoMscR5ABf3MpMrcSi:wdw3KbocVT(HQ4M^X{cUJ(2No?Icvc",
		"Jx%>{]Hu:A#Jx%>{]Hu:A#Jx%>{]Hu:A#Jx%>{]Hu:A#Jx%>{]Hu:A#Jx%>{]Hu:A9L%&}|ZLtE6VN5(m}&MpG1]Px*o{eKj@/YS4-UwqMk-[TSV23rHGn3`PQc8Dn*Fo4aPO)=ul$Fo4aPM)A@kLFo4aPL%BpkSFo4aPK`C4kgFo4`PK]C+koFo4`PK^B|kbFo4`PK^BxkHFo4`PK_B{k(Fo3`PK`C+jcFo4`PKaC?jCFo4`PKaCWj'Fo4`PK`CqikFo4`PK^D-iVFo4`PKZD@iEFo4`PKUDNi5Fo4`PKNDXi(Jp4bSKHDahwVn8iXKQDYh_Z<Yw]L=D(h,K5Qt]N$BvgCI3Ps]P;AGfcI3Qr]RN?tf?I2Qr]PY9DeI4ZCp]LH'sS>OLD|]Lg()PV>a?s]",
		"E4%-m|Zv9Y#E4%-m|Zv9Y#E4%-m|Zv9Y#E4%-m|Zv9Y#E4%-m|Zv9Y#E4%-m|Zv9Y<E_&KozK{GC_G+'_sIKyK=gIV)TvMPuJ5dL0.+vTibI/]L77GsFpUM0XHj@loYpTM0XD`A}m/pTN0XBJ=:l)pTM0XAw8/kopUM0XB)5)kspUM0XB<3pkupTM0XB>3KkipTN0XB33FkSpTN0XAz3Qk8pTN0XA`3cjwpTN0XAC3uj[pTN0XA*4(jFpTN0X@q44j:pTN0X@`4=j5qTN0X@T4Bj9qTN0X@L4AjDqTN1X@F4:jTsLR3[@B4*jgZ-L6b@G3yjl:OR)f@}4NjGAhL-gBS6<iMBjL.gDz9&h?CkL.gGU;ogEClL/gJU:>dee_>/gQG/RPH^OG&gQ>.[NJ[NI%g",
		"E?$yeckeAl#E?$yeckeAl#E?$yeckeAl#E?$yeckeAl#E?$yeckeAl/E9)Hg8br:[VEg.bjsUw9NrG.4DoCLw=BrIO9DrVLt?:nKc=WrhSn0DfJ~BmpLHk0abG2D0mw;e>oaD(=WlG3XJraC<4%kn1PPqaCt,pkf0LSqaDY):km1HUpaD}'wkl2NRraE$':kY8[FtaDo&ik<;a@raDO&>jr<c?qaD(%rjG<c>paC]%Miz=d=paC8%0iS>d<oaBu$yi1?e;oaB^$phnAf9maBK$phRBg6kaB?$wh;Dh5ibB7%&h)Hk7keB2%9gt[i=plB>&2gKlOKuqBu(jfKkGOtrD%-#e&kDPtrEI1^cjjARsrFi5Pb~i>TrrG$6Y_jOT0prKQ10KKO<;trLH0-IREO1or",
		"LO&okwLr3J#LO&okwLr3J#LO&okwLr3J#LO&okwLr3J@Lv*_lhGs7C_Md/6nBFt:@cNs3gpIEt>=cPI7Sr?EsB8cR*:CrrGn@3`RM<zq@Mj,XYOKATnoEl4dUISE#m%>j;jUDPATl15aDoUB@:=ks1WLqUAu4)kq0QOqUB+0dkv0MRpUBA/Ekt3RNtUBA.okX?_?tUB2.Xk-Bc8oUAr.QjRCe7mUAL.TisCf6lUA$.Zi8Cg6lU@W.bhaBg6kU@2.gh5Bh7kU?o.hgmBh7kU?V.ggPBh7kU?C.fg8Bh6jU?7.ef~Gj8mX?2.mfcZe;r_?N/Ff7]8bqc@Y13eQY4aocB]49ddW3`ocE*7cd(W2`ocGB:[cbW2_ncGY;AaMJW.mcJ95KOrI@CxcJw4KMuCW0mc",
		"H)%C`7Xx>Z#H)%C`7Xx>Z#H)%C`7Xx>Z#H)%C`7Xx>Z#H)%C`7Xx>ZGH&&MbUT}GRgH9'DfTU}JMjHz(:kGU|IGjJI*<o_Tx?BgKk/wq?Rq1O`J=:.p(Jn0]ZFD>Jm~=g<mZD18AlZ2TMrZDw.wl%1ITqZFo(Wkv3DXpZH:%okz4@[oZHw%'kw7A]qZI*$kki<WGxZI#$XkQ=b>rJHj$Bk4<b?q-Hj$Bk4<b?q#Hj$Bk4<b?q#Hj$Bk4<b?q#Hj$Bk4<b?q#G)##ig4fKm#G)##ig4fKm#G)##ig4fKm#G)##ig4fKm0G$##ixBr^hIFu#%j*VrRoYFN#~ixdhGq[Ei',i@geEq[E/+uhPicCp[Dv0ognk`Ao[9a4*doDm?n[,k7*aOFnBo[##9Y^xHnCp[",
		"Iq$-a$^n7d#Iq$-a$^n7d#Iq$-a$^n7d#Iq$-a$^n7d-I]%|a[Vx=[NIN':chU|EUfIU(Eg9U}HOfJ');k[V}JIfK5*)p/WzHBcM#,1s2Xt9A[N71]s#Qn.NWMF:8pLLm.XWK+BUmzJm0]WHjH1lRHn2_WG;Jvk}Fn3aWFWKgkuEo5bWF<KmkpEm4cWE~Kuk[Fl2cWE^L-k<Gk2cWE:LLjpGk1cWDrLtjEHk1bWDPMDiyHl0`WD6MuiWIm0^WD#NJi@Jn0ZWCsN{i3Ko0XWCnOLi0Lq1VWCmOvi6Mr2TWCoP<iCOs3TZC}PAiQRuA9bDpO6iIYnW0fG1L=hxYnW0fJhH;h2YnV0fNPDQgOXoT/fQ[Alg(WoR0fSy?`d7eX44fV=4FPIaCL(fU_2jNyNM,5f",
		"G`'.xl>p=<#G`'.xl>p=<#G`'.xl>p=<#G`'.xl>p=<#G`'.xl>p=<#G`'.xl>p=<EHx*KzEBrE7aKB.B|#CpH3bNF2E{wFmF/_PU6sx_Ng,@XOM=BsGJj._TJjD;o#Dj5gTE[E)l^;f>mTB?@nko4_FpT@x<.kh1YKpT@_9;kv/TNoT@f8$l+/YKmT@d7Ol39i?jT@W7:l5?k:hT@A73l.Ak8hT@&74k}Ak7hT?d7:klBk6hT?G7BkWCk6gT?/7KkDCk5gT>v7Qk3Ck5gT>f7Uk&Cl6fT>W7TjzBl7gT>K7OjtDm:jW>D7IjgUg@t^>e7[j0V:]vb@58XhoT6YtbBz:Hg+T4XsbF5<SeWU3WrbI1>Ed]V2VrbI|=eaxHK3rbLl4HO)HA<vbM:3;M5CT/lb",
		"VH$mj[Eq6B#VH$mj[Eq6B#VH$mj[Eq6B#VH$mj[Eq6B8V=&WkOLx;T`U^(5mOMzA]rTJ)up7MyDbrRf+RrtOwEgrPo-et8Rr=ioP32Ms2Pm-JgS0;PpJXm2@bXu@{m{bi:7b^)<slSm]G0b_74:k{pQO0b^a-3kqpKS0b]w)OkspHU1b]O(1kroLS/b]I'dkbe_A-`]U'VkHaf93E]m'Wk,`h86(]m'Wk,`h86#]m'Wk,`h86#]m'Wk,`h86#]m'Wk,`h86#_<'%jTihF3#_<'%jTihF3#_<'%jTihF3#_<'%jTihF32_@&gjVakN/N_=&hjH=^B,a_%(,im5OI-c^A+Qhj>9d3c]40AgYD5i7cZr5%feF4h8cf8<YbCE5gkcrGDX]LG4elc{ZJtXcI4dmc",
		"W8&q^ko_Ak#W8&q^ko_Ak#W8&q^ko_Ak#W8&q^ko_Ak#W8&q^ko_Ak<W@+]`<bq8[_W>1IcB^t9XiV{79gC]v;ZiV-<,kMWx=]fTh?JnUKv;^_SpAIoKNp/RZTZCNnLYk1?ZV_F4m1[l3>ZXhHmlB[m4>ZZ0JQl%[n4?ZZiK8k{Zo4AZZ|KIktXm1BR[.KYk]Wl/B5[:KjkBVk.B%[:KjkBVk.B#[:KjkBVk.B#[:KjkBVk.B#[:KjkBVk.B#]aOegfSp1H#]aOegfSp1H#]aOegfSp1H#]aOegfSp1H#]aOegfSp1H0]_OvgiXr3VI]7OHgaLnXrXZYM:g#Jn[qZWJI?ecKn]qZSNDid8Lo[qZOxA*c0MoZqZMfTpXMTk-ZZKfm8MKWj._ZJ(~~E#Yj0bZ",
		"IR$fXcVv>b#IR$fXcVv>b#IR$fXcVv>b#IR$fXcVv>b#IR$fXcVv>b<I*%RZ[Q|J[]Ha&%_DS~MUcH_&Rd7U~MOcIB';i9W|HGaJn*$m3Wv9GYKs10nfQq1OUJx;vn1Lo0WUH;EWm'Io2^UEOJHl=Dm5dUCfKFky?k:iUB{Jvkp:g?lUB`J?ke?h:lUBCJ*kNCj5hUA}J0k0Ek4fUAUJGjjEk3dUA.JijHFl3cU@fK1j,Fl2bU@HKSirGm2aU@1KqibGn2`U?|L-iTHn2_U?pLBiKIo1]U?iLUiDJo1[U?dLji?Mp2[X?mLqi<Mr>8_@jK}i2UpW0cCOIOhqUpW0cG^E}hDUpV0cKxBggxUpT0cOD@PgaUpR0cQ[?%dxcY16cTc5JQDbHN'cT=3wOpMO&@c",
		"T`%C^ZDn4@#T`%C^ZDn4@#T`%C^ZDn4@#T`%C^ZDn4@2T{)o^~Gr5C]UI/E`UHt7DyU~5McFHv9FyVL:vgPIx<IyVE?'lcK{?QuU?AUqQExA[lSmBEs7Bl7ggSKBQqHR[,7gTFC+ndYe18gU_D-luZi2;gVUD}l,Zl3>gV~EKktYo2BgW2EcknWo1EgW>EykeVn0EgWKF5kTVm0DgWYFQk>Vm/DgWiFok$Vm/DgWvG0jfVm/EgX%GKjOUm/FgX-Gcj>Un/GgX2Gtj4Uo0GgX6G~j2Up1GgX8H#j6Vr3GgX:Gwj@Vt7CkX;GbjHEk=2sWzG9izP;M(xV]FLhIQ7M+yT,E;f5R5N,yQ$Cod1S4N-yN1BCbqT3O.yMD?m`BbT^)yNu3BN5aWK'yO,2(LI[P%Fy",
		"We%byLao6_#We%byLao6_#We%byLao6_#We%byLao6_#We%byLao6_3W-*(z]ap=fXUA/Q|(`oBknR`5H|>`lFpnOq:Yz6[hDtkN4>Fu^Tb-hcO=A>pQWf0:_S7D{m,]k5;_X&H}ke_m7;_[nJ|kLbl:9_^rK&kZek<8__XJTkkfk>8__lJ6km^l6<Z_|J4k]Zl2>@`6JCkBYk1>&`6JCkBYk1>#`6JCkBYk1>#`6JCkBYk1>#`6JCkBYk1>#a^L5hgUm1@#a^L5hgUm1@#a^L5hgUm1@#a^L5hgUm1@#a^L5hgUm1@1a[L&h^Zk2bKa-K@hFDkOt]_4IEgSElPs_ZTF9f$FmQs_V&BpdDHmQs_R(@4c2JnQr_RGT.X-Sk+P_SGlXLaRk+O_T$~LCvPk+L_",
		"Z?$X_xFs8A#Z?$X_xFs8A#Z?$X_xFs8A#Z?$X_xFs8A#Z?$X_xFs8A;ZF%~afK|EMiZ-&}emJ}JT~Y1(&k-K|H[~W=*RoYNw>azUl0wq7Oq0QqWX;&p'Xn1Bk[><~n+hbA1k]=5%ldoMR/kYt-Hl'mAZ1kVp)akqj<_3kTv(]knf8c6kT+(bkha7i8kSq(ukYR<yJkSt)&kFC<kmkT')(k4><enkT<(yk&:<bokTP(ej{7=_nkTc(Ij}5>]mkTq(,k(3>ZlkT}'mk42>ZkkU*'VkA2=ZjkU1'DkM3;ZjkU6'7kW68XlpU>''kYA6RrxUf&tk<M5Su}Vt'>jFR5Wt~XS(wi/V5]r~Y|+Qh$Z5ap~Zn.Jg@^5fk~Xm1GcE_AwD~R:1)LH_JS&~Qz/lJa]Nw<~",
		"I^&9c?jh>i#I^&9c?jh>i#I^&9c?jh>i#I^&9c?jh>i:I]*Vdf_s8Z`Iv/ugZUw8QnJS5AkDOx:JnK]9oo.Jw>BnM0<uqTLt=<kMf?^qKNn.WdJrCQoLBj7i_FF@;mI5^Fq_E&5Ul:1NQr_GD-#ko4BZp_JJ)6ki8;`m_LG(Ako;7dj_M:(Rks@4if_MT(oksI2p[_MX))koY4o@TMQ)7kj`7i85MH)<kec8f6$MH)<kec8f6#MH)<kec8f6#MH)<kec8f6#M&).jzUAf+#M&).jzUAf+#M&).jzUAf+#M&).jzUAf+1M))/jkVCU&LLw)(jJR9M*^L+)-iFL8N*`JJ){gWH8Q+`HQ+ueTC9S,`G(.Nc~>;U-`;t.GZo^8b0`/<-{QaZ7^/`%b-oJaX6Z.`",
		"XX$Too;m<;#XX$Too;m<;#XX$Too;m<;#XX$Too;m<;#XX$Too;m<;2X>&6p}Qz@]UW3'YsMSyHdjU9)1vJVvJijRs+mw{ZpDngQg1]v=Ol,M`TS;OrAXl1@[Ym?;nfdf<3[]q8glanVL/[]J/*ktpJT0[ZY([kgoDX1[Y1%lklm@[2[XQ$skonDX1[XF$DkflYI.ZXU#wkViaC0JXs#LkEhcA2-Xs#LkEhcA2#Xs#LkEhcA2#Xs#LkEhcA2#Xs#LkEhcA2#Z@##kepbK4#Z@##kepbK4#Z@##kepbK4#Z@##kepbK40Z@##kjieO0IZK#+kTKiE,ZZw$IjeBh@/[[^'qiC>f?1[]5,agy;d>2[]?1Kfx6`?3[hM5+c5]l>3[u<8W_(YmA2[~~;LZtVnD0[",
		"U~%$fJGw=E#U~%$fJGw=E#U~%$fJGw=E#U~%$fJGw=EHUv%fgxK}HSkUO&Cj^K}JXnT`'$n/K|J]nSA'WqeKzKcnQL(#tNIuHikOF)5u.Hn8hcNB-3r|Oj+S_O13zo]Tk-H_Pw:Dm6Vm/E_RD>8l)Wn1C_S1?pkgXo2C_SJ@7keWp2F]SK@9k^Rm-LESG@AkAQj+N(SG@AkAQj+N#SG@AkAQj+N#SG@AkAQj+N#SG@AkAQj+N#SG@AkAQj+N#S*@XhwSq4B#S*@XhwSq4B#S*@XhwSq4B#S*@XhwSq4B#S*@XhwSq4B1S3@RhyGp=7KS4@Xht4PJ.]R^@qh_F4T._Q0@}h9M2Q/_N~@WgnQ1P/_Lk?ZgQT1O0_G-R^cUS2qD_@ui__%Q2oA_<&z=ZXO2o?_",
		"Hm(Fttg6ch#Hm(Fttg6ch#Hm(Fttg6ch#Hm(Fttg6ch#Hm(Fttg6ch#Hm(Fttg6chGIz-avEe3_jeL#3uwwc4]mgN[9uxA^4_odQ$>QvQP7ni]QmA)r^QA{IXP@B6nr[;m6XMoC4l__7k8XKjD:kp_5k;XJZE)kg]2k?XJ4ELkqX0mDXJ/E[kvT1pJJJ0EjkpS2rJ-J0EjkpS2rJ#J0EjkpS2rJ#J0EjkpS2rJ#J0EjkpS2rJ#J0EjkpS2rJ#I:G&j+X0j>#I:G&j+X0j>#I:G&j+X0j>#I:G&j+X0j>#I:G&j+X0j>0I/Fvj3P/e9HI:FTiyRcL'WJ7E^hgWhO*YLDD*fbVjP+YO4B1dUVlR,YQu@Dc)TnS.YUAStX2Ok-EYXvkZL~Lk/@Y[i|pDJHj2<Y",
		"QE'0v)]o8e#QE'0v)]o8e#QE'0v)]o8e#QE'0v)]o8e#QE'0v)]o8eHPI*cuq[m=lhNr.jttZl?ojM.2err[hBsjKr6.ok^b@ugL>9UlVRj0=`Ot>qjo[n5>ZV-Drjoam9;Z[tE2kEhh@6Z`?@gknn`G2Za[<$l$pXK1Zam92l)qRO0Zab7xl&mXJ.Zag7Jknbe;2Naz7;kO^h661az7;kO^h66$az7;kO^h66#az7;kO^h66#az7;kO^h66#d~99hRYl87#d~99hRYl87#d~99hRYl87#d~99hRYl87#d~99hRYl870e.9<h:FdF)Id_9>ggN6U,Ybb9WfqO3T.[_3:?eiO2U/[Z1;FdmO2V/[Vi<Qd5O1W0[^.Lg[-K5qb[f#`BQpM5oe[kun]JfP5mg[",
		"R3$HZDlB]p#R3$HZDlB]p#R3$HZDlB]p0RS'4Z9g8^mWS>*(Zwd2]krTO-1]La/ZirUw/y`0]*YerW42#dBW&W^rW`3QinQ$XPoVt5[nfT(cHgV;:OpXO0pRbWwB1oQI3p^b[*FlmkB6khb^rFFl[:<bnb`SD0l+6@]pba8BCk|4AZobaPALl#99bkaanA3l$@5hgKb7A8k}B4je+b7A8k}B4je#b7A8k}B4je#b7A8k}B4je#b7A8k}B4je#d_D3kWM0n]#d_D3kWM0n]#d_D3kWM0n]#d_D3kWM0n]#d_D3kWM0n]2d^DKkR[5kgNd?DRk4WiOvablD3j;QmStc_RCOhhQnSscZ(Big/RoSscUiB;exSoSrcYTU``URn0Dc_Xm5YQPn1Bcc;~LTsMn2?c",
		"Jz$Fl?Xs5Y#Jz$Fl?Xs5Y#Jz$Fl?Xs5Y#Jz$Fl?Xs5Y5K4%om<Ry?FZKv&mo.TzFAnM''`q_UyH>nNd(At=UwJ9nPx(nv*WsH4kS9*#uXWk76cT3-rr@Ph)P_Rw4EnZKk-[_Pe:VlNIn0^_O&>>kgHo2^_N3?skcGp4^_Mu@8kpHr4[]Mo@:kuKp1YEMj@AknKn/X(Mj@AknKn/X#Mj@AknKn/X#Mj@AknKn/X#Mj@AknKn/X#Mj@AknKn/X#M;AHjCPs2Q#M;AHjCPs2Q#M;AHjCPs2Q#M;AHjCPs2Q#M;AHjCPs2Q1MEAHjQRt4OKMWASjX@l@4^N9Ayj9GlI._OkBAiJMmL._R%B4hOQnN._TFAAgkToP/_Z?T8dEVn0G_ajk)`WUo0E_fp{U]`So1C_",
		"FT&QboXu7X#FT&QboXu7X#FT&QboXu7X#FT&QboXu7X#FT&QboXu7XCFd)Qe9Uy<PdG@,jiDTz?KgHV/ln$SzBDgJN2?qqSwA=dLX5:s<Up4A]M%:UqlMm-VXJOBAo,Hm1`XFYFym,Ak7hXCNFNl1:f?mXAeD5kv5bDoXA)BIk{2_GnX@xAUl-7iBjW@pA;l4Bn8dE@dA;l4En5b*@dA;l4En5b#@dA;l4En5b#@dA;l4En5b#@dA;l4En5b#?%B)jLKo4d#?%B)jLKo4d#?%B)jLKo4d#?%B)jLKo4d#?%B)jLKo4d0?$B-jEYm;lH?<B#j1T7RvW@YA^iJO4PtYCPA,h4N3QsYGP@XfnN2RsYKF@;eiN2TrYGTSY__Q4qCYBNk%WgP4qBY>j|4RIO4qAY",
		"RZ'9MUBn8;#RZ'9MUBn8;#RZ'9MUBn8;#RZ'9MUBn8;#RZ'9MUBn8;<S_,0N?Fr;<ZU?1}PnHu=?aVx7cU4Jx>DaWe<<[8N{AM^WJ?Xc&N|BQWWuC^hTXw:HSZ]F,kPgl?:S^ZAzlRo]H2S_v:GlYpTM0S`24-lIpQO0S`'0ll7pPP/S_t/[l&kTL+S_p/<kn^c82S_s/:kUZh29S_|/Fk9Zh2:S`./WjvZi2:S`=/hjW[i3:S`L/wj=[j3:S`Z0'j)]k4;S`e0/ix^l5;S`m03ir_m7;S`s00itan:;S`x0'i|`pA8V`{/tj%QnH.]`g0(iW?EO(`_o1Ih/@>S*a^+4/f(B:V,aZy7Ad1D7Y.aXu:/b{F4]0aV::;`9dCo7aPn2:M>aRX'aPg0{KVYSr3a",
	},
	{
		"OL.BV`JXS}UNZ-`R>Q]W|UM8-hMiV`XzUKV.VIxZcWxUIe/rFp^eVwUGm1LDL`fVvUEu38BaagUuUC|57A2agStUAz7W?B`gQuU?h:O<T_eNwU=R={8_^dKwU;XAk4A_bHwU:8Ea0?a`EwU9WIJ-$d]CuU9YLy*XiX@sU:7P/)#lS>pU;?R}(0oN>mU<hUM'spJ=kU>JWW($pG=jU@9YA(JpD=hUB1Zj)$pB=hUD,[x)`oA<gUF)]p*Ao@<gUH)^W*zn?;gUJ+_2+On?;fUL2_`+wm?:fUN=`*,7m?9fU",
		"OI2>ZPOYR}ZNQ2fUXWZS|ZM;4TOu[ZR{ZK}7CJN_ZQzZJj:cEWa[OzZIe>8AAc[NyZHrAe=qe[LxZH7E+;#fZJwZGqHU8KgYGvZGpL>5]gVCuZH;P<2HgT@tZI5T+/5hP>sZJYWF,OjL<pZLDY}*OkH:nZNJ[r)5lD:kZPc^)(QlA9iZS)^b(9k?8gZUP^j(5k=8fZWv^G(:j<7dZZ8][(=i;6cZ]N[M(8h;5bZ_VY~(+g:3`ZaQX8'qf:2_Zc<V:'Uf92]ZdtT-'9e91[Zf?Qr&}d81ZZgWOV&kd71YZ",
		"M>1>U.MXG|]Lr1gPtWUG|]Lo3RLG_RFz]M868HMdOFx]M~9QE)gLFw]O'=%B4hJFv]PC@V?iiGFu]R#D&=UiEEt]T2GD;0gCBs]W%JD8&fA?r]ZKLe44d@=q]_$N*06c?:o]b@NA,ic>6l]e.MQ*2c=3g]g@Km(Qc;0a]hwIJ'cc70Y]i{F]'Va41S]jTC['t_12N]jg@W(M[/4J]j^=^)/X.5G]j?:s)jV.6D]im8?*<T.6B]i25{*ZR/6@]hI3j*gP06>]gX1e*bO16<]f^/f*MN27:]eY-i*-M279]",
		"Sx0KV>NMV}SSm1'QPYRW}SS*3KL&`UVzSQ~7*F~dWUySPk;EB[fXTxSO^?x?'hXSwSNeDM<?jWQvSN5H{:8kUNuSN>MU8>lQItSO:R=5skMDtSQ.Vs2fiI@rSSaZg/AhF<qSVY^O,7hD:nSYZ_{)dhA7kS]S`7'ph?5gS`7_H&Ug=3cSbZ]g%gg;2_Sd_ZI%8f91ZSfCW_$ze80WSgfTZ$jc70TShnQM$`b50RSi^N@$[`40PSj9K;$[_30OSj_HE$a^21NSjvE_$n]11LSk%C-%&[02KSk%@f%AY03IS",
		"Qb/US|MRQ~UQ</tO7WVT}UPK1nJ7_XT{UOH4wEzdYSyUNB8aBNgYRwUME<g?oiYQvUL]@t=tkWPuUL4E,<BlUNtUL;IQ:YlQJuUM%N27zjNEuUNRRi4;hKBuUPZVe00gH>sUS'Y],<fE;qUU][B)(fC8nUX5[u&_f@5jUZ^[K%%f>4eU]uZ5$)f;3bU_wXF#_f92_UadV6#]f73[Uc<Sr#se63YUd]QK$>e53XUekO)$nd43WUfkLl%Fd34WUg^J[%|c34VUhEHT&Rb24VUi$FQ'$b23UUiUDM'Ia23SU",
		"Mg30WiNWG|iMo2ySESK>ziNy2rNYXC<viPf2pJ>[@<tiRo2lFX]><siT{2eCL]=<riVy2Z@n^<<riXc2G>I[<<riZ:1q;fX>9rh[W0a82S@5qX]S.j3gRC*fG]x,I/,XF*;5]n*K+fUC.6(]n*K+fUC.6#]n*K+fUC.6#]n*K+fUC.6#]n*K+fUC.6#]n*K+fUC.6#]n*K+fUC.6#]n*K+fUC.6#]n*K+fUC.6#]n*K+fUC.6#]n*K+fUC.6#]n*K+fUC.6#]n*K+fUC.6#]n*K+fUC.6#]n*K+fUC.6#",
		"R019YqMNT~TRE1MTzUMP~TRk3'OJ[LN|TSB5TJ<`KM{TT*8LEZbJKzTT};MAPcIJyTV(>D={eGHxTWDA+:qeEEvTY*C_7leCCuT[BEy4AcA@tT_)Gd0Hb@>sTasHa,Wa><qTdGHg)E`=8oTfJGy'*a<3hTgvFD%cb:/^ThnD3%-a6/RTi;AU%-_32JTi@>[%O]04FTi,;T&'Z/6CTh`8J&ZX/6ATh*5G'*W/7@TgF2T'FU07?Tf[/v'PS07=Teh-S'HQ17;Tdk+K'2O289Tcc)[&mL298TbN(%&EJ3:7T",
		"RM2>YROKM~US.2^TbWHH|UT@4/OH]FGzUUl6=JZ`DGyUWF8]FDaCHxUX}:mBfaBGxUZP<V?ba@FwU]$=h=,`?CvU^d>4:Z^=>sU`e=f7d]<8oUb|<C4@]=2jUe+:<0x_>-bUfk7k.)a?*WUgr50+~a=+LUh>2R*g_9.DUh.0$*4Y34>UgI-^*0S09;Uf<+G*JO/<9Udj);*pL/=8Ub~'5+9J0=8Ua#%6+TI0=7U^r#`+bH1=7U[Y#`+^G2<7UY:#`+KG2;7UVs#`+.G2:7UTO#`*eG3:8UR-#`*>F398U",
		"Ll/TUgL]N|bK]/KQYS`R{bJ#0FM.YaSzbH824I*]bRybFP4YEQ`bQxbDt7HBIbbOwbCP:Q?idaMwbBF={=Ce`JvbAYA{:jf]GvbA1FZ7UfZDvbA1Ka3`fWBubAaPW/dgT?tbBeTm,?iQ=rbD7X,)kkL;obF*ZF(5lG:lbH2[g'LlB9ibJE]='Dl>9gbLY]7'dk;9ebNj[c(=j:9dbPpZv(yj98cbRkY{)Ri98cbTXX|)|i97cbV;X#*7h97cbWoW)*<h:6dbY>V3*1g:5dbZdU=)sg;5db])TA)Of;4cb",
		"Q80-ZGJTV}]Pg/:ULOXX}]Of.wOdS[Y|]NG/-J5U^X{]Lt/_E/W_Xz]KA0G@aX`Wz]Il1;<rZaWy]H;299Z[cWx]FV3I6X]dWw]DQ4v3>^dWw]B-6k/b^dVw]?c9%,2`dUw]=X;U)<bdSv];z>;'8ecPu]:oA)&$hbNs]:5Cr%Nl_Jq]:$FU%Jo[Ho]:4I*%aqWEn]:bKF&#rRCm];JML&?rMBl]<HO;&PqJ@l]=YPr&RoF?l]>|R:&FnD=l]@RSQ&.mC<k]B7T_%ilB<k]D(Ug%DlB;k]E~Vk$}lA;j]",
		"NP/TY|J[Q|XMW.fUnO^V|XLD.JQ=S_W{XK'.cM5W`XzXI`/DI[YaWyXH<0=FT[bWyXFz1BCu]cVxXE]2NAK]cUxXD83d>d[cTyXBX5+;2ZbRyX@f6f6nYbPzX>v8_2@ZbNyX=E:n.F]aLyX<==4+EaaJxX;_?e)Ef_GuX;HBA(?k]ErX;QDz(#oZDnX;qGQ(8rXClX<DIx(nsVBjX=%L2)UtSBiX=kN4*@tPAiX>_O}+$tM@iX?[QV+VrJ?iX@eRz+yqH>jXA{T5,-pF=jXCCUD,-nD<jXDwVO+ymC;jX",
		"R.1;SEOSZ}[QH1<NYVZ^{[Og22IS[_]x[MO3hE&_b[w[Jy5kA3`dYv[HB8)=}aeXu[Ev:T;GbeVu[Cd=;9>ceSu[Aj@R7=ddOu[@0DU4rebKv[>zI<1te_Gu[>CN7.ng[Dt[>NRx,3jWAs[?:W)*9lR?p[@XZR)&nM=m[BB^8(MoH<k[DE`9(DoE;i[FYaZ(UnA;h[HubI(pm?:g[K8bi).l>9f[MWbg)>k=8e[OwbK)Aj=7e[R;ax)6i<6e[TZa<({i<6d[V{`S(Zi<5d[Y?_c(5h<5d[[^^j'nh<5d[",
		"Lo1WVsNZI|^L423RUWXI|^Kr4>Mk`UI{^Kx7JIOdRHy^L?;0EpgPHw^L|?,BtiNGv^MsC(@UkLFt^O*Fx>WkJDs^PiJb<BjHAs^S)N896hF>r^U|Q:5+fE;q^Y,SA0[dC8o^].T:,PcA6m^_nT&)0c?3j^b*Ro&`b=1e^csPs%&a:0`^e6NG$.`7/Y^f1K`#j_40U^fhHr#o^21Q^g)F0$1[03M^g/CZ$_Z/4J^g$A<%8Y.6G^fg?3%pW-7D^fC=<&KU-9B^es;O&~T-9@^eA9j'NS-9>^df8''rS.9=^",
		"Pk/}UiNSS~WPU0GPmWRQ}WPE2VK9_QP|WPB5zF,cPNzWPT:'AWfOLyWQ$>K=ihNJwWQlBt:djLHvWR}G;8=kJFtWTlKU6/kGBrWWGO]3biD?qWZcS*0hhB=pW_>UN-gg@:nWbkVW+/f>8kWetVC)4e<5hWhMT~'ve:3bWjQRd'3d81[Wl%Ok&rc60UWm*LK&jb50PWmhHx&j`40LWn.EG&h_41IWn9A}&a^31FWn3>h&P[32CWmz;h&9Z32AWmV8|%{Y33?Wm(6E%aW25=WlH3y%IU26<WkZ1Y%:S18;W",
		"R|0gX-JMY}US?/pS?KLW}USa.xMvLMV}USy..HsLNW}UT*-EDDLPZ}UT',_@NLS_|USo+v=8NWeyUSA+,:TQ_itURF*08%UdirUPo({55WfhqUN^'c1yXgfqUL&&d.bZgdrUI?&;+z]harUF`&Q)|_i_rUD6'G(ibiZqUB'(o(4djWqU@3*_(*fiUpU>[,c(9giRpU=B.p(PhhPpU<A0|(figOpU;V3&(qjeMpU:~5%(njcKqU:Z6y(_kaIqU:D8o(Dk_HrU:::h(#l]GrU:8<i'[m[FqU:?>v';nYFqU",
		"O814ZuJTD|`OA0_V?QK>z`PA0XQ,WE>x`Qz0uL5ZB>w`Sr1JGl[@?v`Uo2+D#^?@v`Wf2j@q^>Au`YP3A>9^=At`[53N;o[<>s`]l2o9+X=8q`_/185uX?,d`_}.z2b]B(G``2,B/|Y>,=`_b)c-}T829`^['5,gO477`](%#,-K2;6`Z/#`+xH1>6`Wz#`+~G1?6`UZ#`,1F1?6`S3#`,=E2?5`Pf#`,AD2@5`N=#`,8D3@4`Kw#`,%C4A3`I]#`+fC4B2`GK#k+EB5D1`EE$8+&A5F1`CI%#*g@5G1`",
		"P%0EWSLVN}^OB0PRuUYQ}^NA2,Mx]ZQ{^M64wISb[Qy^L-8VEjeZPx^K.<dBZgZOw^J@A+?{iYNv^IkEW=VjWLv^IYJ5:xiTJv^IxNx7PhQFv^JrSN3;fNBv^LDWE.rfK>t^N@Z:*}fH:q^PW]''}gD8m^S$]q%}hA7j^US]r$ti>6f^X&]>$Si;6d^ZM[E$fi:7c^]jZ9%<i97b^_xY#&#i87a^awWc&jh77a^cdV?'Nh77`^e@Tm((g66`^fhS.(Me64^^h$Q6(bd63[^i-O%(eb61X^j(LV(Ya50U^",
		"OP0hY7KWK}[Nj0.TDNYO}[Mm/|NpRZR}[Li0>IiU[S|[Kc0zEEW]U{[J]1iAkZ_Vz[IW2_>~]aXy[HH3V<g_cYw[Fw4S:L_d[v[Dq5`7M^d[v[B<7)3[^dZv[?W8n/M^dYw[=/:v+__cVw[;4=<(SacSw[9o?s&5daOv[9(BZ$[h_Ju[8oEF#_lZFr[9*H.#1oVCo[9eJf##qRAm[:aM.#*qN?k[;sO=#@qK>j[=:Q3#`qH>i[>kRo$)qF=i[@HT9$RpD=h[B,UN$~pC<h[CpVW%NoB<h[EYWX%xoB<h[",
		"Qx/XXfLQX}`Q`/[SvUTW}`Q(1>NR^UV{`PA4>I]cUUz`O_80EMfTSx`O1<NB.iSQw`Nz@}?]kRNv`O,ES=hlPKt`OkJ';{lNFt`Q-NK9ZjKBs`S(RC6LhI=r`UGU@2|gF:p`WqW)/hfD7m`Z5WW-+eA4j`]?W$+,d>2f`_/U_)dc;1b``^Sg(mb90^`arQU(:b70Z`bpO;'{a60W`cYM%'m`50U`d5Ju'i`40T`dbHt'k`41R`e(F|'t`31Q`eCE,('_22O`eUC7(<^12M`e_A<(Y]03J`e^?:({[/4H`",
		"Sq.AU6INX}[Si-9PVLU_{[S',=KAQZby[Qj+]FRU_cw[P)+9B@Xccv[N(+(>sZebt[Kq+$<5]gas[IJ+):1^i`r[Fe+48@^i_r[CX+I6*]i^s[@1+x36[i[t[<l,t00[iXu[9p.G-G]hUu[7M0N+8`hQu[5e3))ccgMt[4T6'(dfeIr[3q9>(-jcFq[3U<`'klaDo[3U@%'Wm_Bn[3kC;'In[An[46F?':oY@m[4oI,')oV?m[5[K^&tpS>l[6YMw&epP=k[7jO}&YpL=k[90Qt&VpI=j[:fS_&^pG=j[",
		"P=-gTwJRQ~cPN-+PKOKK}cQ8-3KkUEH|cRG-uGqZBGzcSo.}Dd^?GwcUD0<B@a>FvcVy1[@Xc<FtcXQ2s?4b<EtcZ,3d=R_<Btc[c3h:tX>=uc^,2j72S@7sc_&0|2}VC'Zc_A.c/'WC*=c^z,7+lS=/8c]z)j)CN837c[K'R'eJ577cYW%W&kG4:6cWM#~&HE3<6cU9#`&KC2>6cR~#`&gB2?6cPk#`'7A2@6cN`#`'m@3B6cL_#f(H?3C5cJj$/)$=4E4cI$$u)V<5G4cGE%y*';6H3cEq'5*I;7I2c",
		"Q31NU9MSU~VPa1%PXQXY|VOc0vKnU][{VNJ12GeX`[yVM#1iD=ZbZxVKP2bAM^cXwVI{3z?3`dWvVHA5Z=7beUuVFK7m;3beTuVD1:[8VaeSvVA[=z5;adRvV?6AP1pacQwV=>D{.rcbNvV<'H0,^faLvV;PJz+:j]HtV;ZMB*ZoVCpV<;OE*SqN@lV=DQ,*oqH?jV>mRZ+AqD>iV@NS}+rpC=iVB>U=,@oB=iVD7VV,]nB<iVF2Wo,inB<jVH/Y*,dmB;jVJ*Z;,OmB;jVL#[@,/lB:jVMv]4+elA:iV",
		"Os2'XmNTH}[Os2OT-WOE|[PP47O,_KDz[Q[6gJbcHDx[S)9QFwdFDv[Tc<2CheDDu[VD>NA.eBCu[X'@?>hdABt[YqA]</b@?t[[tBF8f_@<s[_*BP4O]@9r[a0A~0*Z@6p[bm@{,3[A/j[c{?U)1^C(Y[dY=v'.^@(L[dk<+&#[8-E[d]:3%]W23B[d784%mT.7A[c]60&AS-9@[bw4('(Q,:?[b+1z'nP-:?[a2/r(SN-:>[`1-o).M.:<[_$+v)UK/:;[]g*2)mI0;9[[@(`)sH1<7[Yj'J)iF3=6[",
		"Ny.|XAJUL}ZNv.bSySNH}ZOV/VO'ZHF{ZPk1CJT_EFyZRD3bFPbCGxZT/69BzcBGwZV#8l?sdAFvZWy;*=(c@DuZZ$<l:,a?AuZ];=W6R^?<sZ_R=72?[?6pZaI;r.*Y?0jZbd9l*NY@)[Zc;7B'mX=(KZc04k&.T7.AZbL2@%@N24=Za@0/%6J09;Z_u.=%VG0<:Z^>,o&4E0>9Z[^+g&vC0?8ZY}*{'VB1@7ZXD*K(,A2A6ZVn*+(LA3A5ZUA)o(YA4A4ZSv)Y(UA4@4ZRP)B(BB5@3ZQ+))'~B5@3Z",
		"S82'WfNO^|_Ru2=S*WU_{_Qi3gN-_Y^y_P062Ifc[[w_NC9>E}e]Xw_L^<tBqf]Vv_K1@b@:h]Rv_J$D^=wh[OvYI<Hi;>gYJvJI%M'7tfWDw;I@Q<3ZeT@v-I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#I@Q<3ZeT@v#",
		"NC09[SKYK}]Mz0YWAWTI}]N.2kRQaOGz]Nw69MweLGx]P3:FIcgJFw]Qn>cEvhHEu]SdBiBVhFDt]UqFA?KgEAs]X?I3</fC>r][3K/82cB:q]_>L$3UaA7o]b<Km.{`@4l]djJ^+&_?0h]f]Hi(._=-a]gpFK&;^:,X]hMCx%C]6.O]h]AF%3Z12I]hK>z%SW.5E]h&<_&3U-8B]gN:P&yT,:A]fo8K'bS-:?]f/6J(?S-:>]eF4J(jR.9=]dX2G)&R/9<]cd0A)+Q09:]bf.8(|P199]a[,2(cO298]",
		"Rn/%W$LNV}VS%/=RQWMT}VS:1IMdaLR{VST4xIOeLQyVSt99EthLPwVT==uBujLOvVTjBO@HkLNvVUEFk>2jKKvVV=J[;]hJGvVWeMm88eGAuVYbP*3|cE;sV[|Q7/OaC6pV_9Q5+OaA3kVaAP4(Ca>0fVc.NI&7a;/aVdVL5%#a8/[VebIi$Ta50WVfOG=$_a32SVg$Dw%0`14PVg<Bc%p_/5LVg?@[&Z]-7HVg.>_'BY-8DVfg<h'}V-9AVf3:q(MS.9>VeL8v(jQ/9=VdX6u(wP08;VcZ4n(tO18:V",
		"PJ1lW$OST~`P528QwVRQ~`P04'L1]PO|`PC6nFoaNN{`Pp:0B2dLLz`QW=d>>fJKx`RUA?;<hIIv`SkDs8zjGGt`UFHF6viEEs`WOKh4ShDAs`Z'NZ1]fB>r`]iPX.WeA;p``BQM+td?8m`bZQ7)kd=4i`dOP#(?c;1c`f#N%'Fb90[`g4KP&ra7/V`h-H`&Va5/S`hoEd&G`50P`iFBi&:_40N`in?x&+_40M`j,=:%v^40K`j::j%c]40H`j:8K%Q[31E`j(67%DX23B`i`4)%>V15?`i$1w%AS07=`",
		"S>3>Y(NJT}rSv3)TSQGL}rTh2xOnSEH|rU_2oKgTDF{rVT2gH?UCEzrWC2_ENUBFzrX$2WC/TBH{rXP2MA%QEO}rXg2->]KNbzhXb18;JLVltTX:/g7EM[mrAWI-t3.O`lq-WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#WI-t3.O`lq#",
		"S_3$RSOKX}cTA3,MzTFM}cUN3dI?XCI{cVn4[ES[AFycX35XB^_?EwcYN6I@Za>CucZ]6{?=b<Arc[^6}>E`:;oc]U67=9Z;1hc^C4L;1X>)[Y^y1i7yW@'MJ_-.[42V@)A:^i+U0ST>-:*^i+U0ST>-:#^i+U0ST>-:#^i+U0ST>-:#^i+U0ST>-:#^i+U0ST>-:#^i+U0ST>-:#^i+U0ST>-:#^i+U0ST>-:#^i+U0ST>-:#^i+U0ST>-:#^i+U0ST>-:#^i+U0ST>-:#^i+U0ST>-:#^i+U0ST>-:#",
		"No5bXBPV@{jNy5xSWUM;xjOx6/N+XF:vjQP6-HuYC:ujS@5mD1Y@:tjU154@#X?:sjVo4<<MW>8rjX:3(9MV=5ojYJ1G6]V>.h_Z?//3QZ@'QLZm,?/}ZB*?;Zk)A,SX?.9)Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#Zk)A,SX?.9#",
		"N/3/U{OWE|fM{3lQ1XQC|fNP5aKc^LCzfOc8;FXbICxfQF;3B)dFDwfSH>/>;eCDufU_@{;9fACtfX+CU8sf?CrfZnEs6he>Aqf^xGc4>d=?qab;Hk1@b=<pPeKHw.8b=8m?h,H*+Sa<3h/h,H*+Sa<3h#h,H*+Sa<3h#h,H*+Sa<3h#h,H*+Sa<3h#h,H*+Sa<3h#h,H*+Sa<3h#h,H*+Sa<3h#h,H*+Sa<3h#h,H*+Sa<3h#h,H*+Sa<3h#h,H*+Sa<3h#h,H*+Sa<3h#h,H*+Sa<3h#h,H*+Sa<3h#",
		"RO3%TJNPU~bRA2COQMT[|bQk1HJ3OXbzbPz0PELQ[dxbOv/nANT_dwbNe/K>@XbcvbMJ/K;}]datbKz/h:=`f`r`J+0:8nag`rQG_0o6w`g`rADe1K4D_g`r2B92%2,_g_s%B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#B92%2,_g_s#",
		"NQ5IZ/P]H|rM35lUMT`R{rK46WP,WbUzrH{7iK/YcUyrFe9AFm[dTxrD^;9C:^dSwrBq=H@N`dQwrAH?n>9bcNvr@<BP<#caKwn?GER9)b^GxY>kHl5<aZDxF>WL#15bWBw2>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#>WL#15bWBw#",
		"Q74LWhQPL~iQN4DRtRKD|iR24;MeTG@ziS041I/VE?yiT94(E4WC@xiUA4#AuXA@xiV?3~?6XABxiW*3v=#VACyiWX3O:tKFM}iWg2D8BHYsliWL0M5:L`rkiVb.,2,OdolfUO+a/GRhmlUSz)L-JUkjlCR2'Z,6Xmgl2P_&J+eZnel$P_&J+eZnel#P_&J+eZnel#P_&J+eZnel#P_&J+eZnel#P_&J+eZnel#P_&J+eZnel#P_&J+eZnel#P_&J+eZnel#P_&J+eZnel#P_&J+eZnel#P_&J+eZnel#",
		"Nf3)T/PVG}cNI3vOSYTG|cNK68JdaRGzcNq9LFTeOGxcOU=)C)gMGwcPO@`@9iKGvcQXC|=ziHFucRsFt;viFDtcTLIN9UfDBtcVSKm6AdC?t`Y)Mi25bB=sO[nO.-mbA:r@_NOg)qb@8o0_NOg)qb@8o#_NOg)qb@8o#_NOg)qb@8o#_NOg)qb@8o#_NOg)qb@8o#_NOg)qb@8o#_NOg)qb@8o#_NOg)qb@8o#_NOg)qb@8o#_NOg)qb@8o#_NOg)qb@8o#_NOg)qb@8o#_NOg)qb@8o#_NOg)qb@8o#",
		"Q]3-V?NNS~yR-2OQFOHF|yS11VL,QC@yyTH0RGJRA>wyU`/KCNR@<vyVh.J@=R?;uyWW-P=sR?:tyX*,U<)O@2oyX5+?:NU?)CyWs)N8RS</9yV~''5{P;26yUZ$I36N954vSl#`0jK774bQd#`.uH695LOJ#`-ZG4:56MU#`,{E4;6&MU#`,{E4;6#MU#`,{E4;6#MU#`,{E4;6#MU#`,{E4;6#MU#`,{E4;6#MU#`,{E4;6#MU#`,{E4;6#MU#`,{E4;6#MU#`,{E4;6#MU#`,{E4;6#MU#`,{E4;6#",
		"Qz4ZUuRPV}nQi5FQ<YRW}nQA78Lb`SW{nPp9iHvdSVynPG<bEtgRTxnP.?iCRiQRwnP*BrA`kOPvlPDEy@&kLLvYQ,I$>+iJGvFRJL+;;fHBu4SuNE8@eG?t%SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#SuNE8@eG?t#",
		"P>3EYuQVQ~~OT44TqXXS|~NI6JO;^ZQ{~M;9WJ9aZPz~L:=2E}dZNy~KT@rBSfYLx~K4DL?phWIv~K>G|=]jTEu~K{KY;>jPAtnM9OK84hM>sWO.S@41gK<s@QFVg/nfH;r*QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#QFVg/nfH;r#",
		"T+4eR#OJZ}nT_4KM`OGP}nUH3qIMODG{nV.2|F1PB<wnVa1mC_VA)`nVz0LAnY@(HnVw.}@OV<,>nVR-H?AQ918mUe+_=jO:44[TJ)[;5N;61HRb'I7UN<9/6Q&%l4<M<;.'Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#Q&%l4<M<;.#",
		"O64cSTOTK}jO$4-NgLP@{jO*2zI[LK6ujO=1PE6LH2qjOQ/~A^KF/njO`.]>xKE,jjOc-P=$KD'^jOT,U;ZO@,:jO*+[:-M>42jN,*L7nL=70jLV)*4SK=:/_JW'j0kJ<<.MHC&n-8H;>-;F)&C*:F:A-)F)&C*:F:A-#F)&C*:F:A-#F)&C*:F:A-#F)&C*:F:A-#F)&C*:F:A-#F)&C*:F:A-#F)&C*:F:A-#F)&C*:F:A-#F)&C*:F:A-#F)&C*:F:A-#F)&C*:F:A-#F)&C*:F:A-#F)&C*:F:A-#",
		"N'4]W;QYF|nMJ5eR_YXG{nM%86MU_VFznLz;QH}cUExnM5?,E+fSDwnMkB]AyhPBunNcEr?NjMAsnP$Hg=IjI>qeQwKF;3iF<pQTSMu8*gD:p?WjP/4$eC9o,WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#WjP/4$eC9o#",
		"NR4dULSXO}gM}5VPxYVN}gMX7]L/_UM{gMG:PGwcSKzgMJ=pD=fRJxgM^AFA=hQIwgN%Dv>sjPGvgN^H><ukNEtgO^KS:|jLAsgQ4NS8YiI=rgS@Q,5^gF:pgUkRu2VfC8n]XASf/wfA6kLZjS]-zf>5h;]~Rh,fe;4e*]~Rh,fe;4e#]~Rh,fe;4e#]~Rh,fe;4e#]~Rh,fe;4e#]~Rh,fe;4e#]~Rh,fe;4e#]~Rh,fe;4e#]~Rh,fe;4e#]~Rh,fe;4e#]~Rh,fe;4e#]~Rh,fe;4e#]~Rh,fe;4e#",
		"Mm4KY'NYD{jMO4ATZPQ@{jMj47O_SK>zjNV40K4VF=xjO`4,GGXC<vjPt4(DEZ@<ujR.3zB*]><sjS>3Y@:Z<9qjT?2`>@V=1ljU#0l;ZS@'ZiU2.)7yT@(EXTe*z3uR>-;FSa'~0.O<165RO%{-VL:54'RO%{-VL:54#RO%{-VL:54#RO%{-VL:54#RO%{-VL:54#RO%{-VL:54#RO%{-VL:54#RO%{-VL:54#RO%{-VL:54#RO%{-VL:54#RO%{-VL:54#RO%{-VL:54#RO%{-VL:54#RO%{-VL:54#",
		"R{4_SzQKN~rS[4lO&UHD{rTj5+IgWE@yrV.5AE*XC>wrWO5DA8YA=vrXe5.>;Y?:trYg4V</Y=7poZW3^:_X;2j[[:269<W;,`G[m0/7CX=(R3]+.(56Y?(F$]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#]+.(56Y?(F#",
		"P`4HYURQG}nQ%4zTMWKC{nR56,NgZFCynSz7LIG]CBxnV%8bDW]ABwnX;9]@D^?AvnZT:2<k^=?tn]p:79d^<=rn`89`6i];9onbg8>3O[;5lie06./n[<0gUg)3E,7^>*[Ch90G)8^>)L0h90G)8^>)L#h90G)8^>)L#h90G)8^>)L#h90G)8^>)L#h90G)8^>)L#h90G)8^>)L#h90G)8^>)L#h90G)8^>)L#h90G)8^>)L#h90G)8^>)L#h90G)8^>)L#h90G)8^>)L#h90G)8^>)L#h90G)8^>)L#",
		"O25xVQQXM}gN85qQeS]Y{gLi5LLHU_axgK#4rGSVbcvgI*46C8WccugG03_?YXectgE=3?<^ZebtaCR3B:9]f_tOAf3z8&^eZu??m5:5Q_dWv.?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#?m5:5Q_dWv#",
		"Pu35X/NPL~aQ/2hS/PKC|aQq25MbRG?zaRm1]HlSE>yaSl1*DXSD>xaTa0WA0TC>xaUB00>OSD>xZUi/b<LOE>yKUv.w:`GUex<Ud-Q8TMath-Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#Ud-Q8TMath#",
	},
}
-- </DANE>

local KREM0 = RGB(255, 246, 232)
local BIEL, CZERN, FUTRO, KRESKA, POT = RGB(248, 244, 234), RGB(27, 22, 37), RGB(242, 138, 46), RGB(122, 52, 16), RGB(159, 232, 255)
local PAPIER, LAKA1, LAKA2 = RGB(255, 243, 220), RGB(11, 61, 58), RGB(14, 78, 70)
local ZIEL, ROZ, ZLOTO, MIETA, KREM = E(RGB(97, 228, 120)), E(RGB(255, 61, 142)), E(RGB(255, 210, 74)), E(RGB(77, 240, 180)), E(RGB(255, 246, 200))

---------------------------------------------------------------- rzeźby: kości z plików Dane zlane w siatki. Wzór skrzydeł jest z obu stron taki sam, więc lewe to prawe obrócone o pół obrotu dookoła osi Y
local BAZA: { [string]: Vector3 } = {} -- rozmiar siatki w skali 1
local function rzezba(klucz: string, plik: string, K: { { any } }, neon: boolean) -- K: { kość, gdzie, skala }; ta sama kość może wejść kilka razy
	return function()
		local D: any = (require :: any)(Pojedynek:WaitForChild("Ataki"):WaitForChild("skrzydla"):WaitForChild(plik))
		local v, n, c, t, uv = {}, {}, {}, {}, {}
		for _, kk in K do
			local P: CFrame, sk: number = kk[2], kk[3] or 1
			for _, d in D.siatki do
				if d.kosc ~= kk[1] then continue end
				local T = Cegielki.trojkaty(d)
				for i = 1, #T, 4 do
					local p = {}
					for q = 0, 2 do
						local j = 3 * T[i + q]
						p[q + 1] = V3(d.v[j - 2], d.v[j - 1], d.v[j]) / 1000
					end
					local N, k, kol = (p[2] - p[1]):Cross(p[3] - p[1]).Unit, #v, Color3.fromHex(D.barwy[T[i + 3]])
					local Ns = P:VectorToWorldSpace(N)
					for q = 1, 3 do v[k + q], n[k + q], c[k + q], uv[k + q] = P * (p[q] * sk), Ns, if neon then E(kol) else kol, Cegielki.uv(p[q], N, D.krok) end
					table.insert(t, { k + 1, k + 2, k + 3 })
				end
			end
		end
		local m = Cegielki.siatka(v, n, c, t, uv, { neon = neon })
		BAZA[klucz] = m.Size
		return m
	end
end
local ZERO = CF(0, 0, 0)
local CIALO = { { "Tulow", ZERO }, { "Odwlok", CF(0, -0.6, 0) }, { "Glowa", CF(0, 0.6, 0) }, { "CzulekP", CF(0.1, 0.9, 0) }, { "CzulekL", CF(-0.1, 0.9, 0) } }
local WZORY = {}
for _, w in {
	{ "przod", "PrzodP", false, 2 }, { "skraj", "SkrajP", true, 2 }, { "tyl", "TylP", false, 2 }, { "skraj2", "Skraj2P", true, 2 }, { "oko", "OkoP", true, 2 }, { "zrenica", "ZrenicaP", false, 2 },
	{ "zam", "ZamP", false, 2 }, { "pol", "PolP", false, 2 }, { "cialo", "", false, 1 }, { "slonce", "Slonce", true, 1 },
} do
	local klucz = "naj_skrzydla_" .. w[1]
	table.insert(WZORY, { "najS_" .. w[1], { { klucz, rzezba(klucz, "DaneSkrzydel", if w[2] == "" then CIALO else { { w[2], ZERO } }, w[3] :: boolean) } }, w[4] })
end
-- rój: dwa stadka (po cztery motylki lecące gęsiego w jednej siatce, dlatego jest ich ponad setka) i trochę pojedynczych
local STADA = {
	{ "stado1", 14, { { "Zielony1", ZERO }, { "Zielony3", CF(0.52, 0.22, 0.86) * KAT(0, 0.2, 0), 1.7 }, { "Zielony2", CF(-0.45, -0.12, 1.14) * KAT(0, -0.15, 0) }, { "Rozowy3", CF(0.12, 0.30, 1.90), 1.6 } } },
	{ "stado2", 14, { { "Zielony2", ZERO, 1.15 }, { "Rozowy2", CF(-0.50, 0.20, 0.78) * KAT(0, -0.2, 0), 0.9 }, { "Zielony1", CF(0.42, -0.10, 1.10) * KAT(0, 0.15, 0), 0.9 }, { "Zielony3", CF(-0.15, 0.28, 1.86), 1.7 } } },
	{ "zielony1", 8, { { "Zielony1", ZERO } } }, { "zielony2", 6, { { "Zielony2", ZERO } } }, { "rozowy1", 6, { { "Rozowy1", ZERO } } }, { "zloty", 1, { { "Zloty", ZERO } } },
}
for _, w in STADA do
	local klucz = "naj_skrzydla_" .. (w[1] :: string)
	table.insert(WZORY, { "najS_" .. (w[1] :: string), { { klucz, rzezba(klucz, "DaneRoju", w[3] :: any, true) } }, w[2] })
end

---------------------------------------------------------------- kładzenie części: wszystkie naraz na końcu klatki, rozmiar tylko przy zmianie; czego w tej klatce nikt nie położył, to znika
local CZ: { any }, CFY: { CFrame } = {}, {}
local ROZMIAR: { [any]: Vector3 } = setmetatable({}, { __mode = "k" }) :: any
local function poloz(ef: any, m: any, klucz: string, cf: CFrame, sk: Vector3)
	local r, o = BAZA[klucz] * sk, ROZMIAR[m]
	if not o or (r - o).Magnitude > 0.008 then
		ROZMIAR[m] = r
		m.Size = r
	end
	table.insert(CZ, m)
	table.insert(CFY, cf)
	ef.najJest[m] = true
end
local function zacznij(ef: any)
	table.clear(CZ)
	table.clear(CFY)
	ef.najBylo, ef.najJest = ef.najJest or {}, ef.najBylo or {}
	table.clear(ef.najJest)
end
local function skoncz(ef: any)
	for m in ef.najBylo do
		if not ef.najJest[m] then
			table.insert(CZ, m)
			table.insert(CFY, DALEKO)
		end
	end
	if #CZ > 0 then workspace:BulkMoveTo(CZ, CFY, Enum.BulkMoveMode.FireCFrameChanged) end
end
local function ramka(przod: Vector3, gora: Vector3): CFrame -- −Z w stronę przod, Y możliwie w stronę gora
	local z = -przod.Unit
	local x = gora:Cross(z).Unit
	return CFrame.fromMatrix(ZERO3, x, z:Cross(x), z)
end
local function motylek(ef: any, m: any, klucz: string, cf: CFrame, w: number, kat: number) -- siatka ma skrzydła pod kątem 45°, więc rozciąganie na boki i w górę daje każdy inny kąt; kat w stopniach
	poloz(ef, m, klucz, cf, V3(1.42 * w * cos(rad(kat)), 1.42 * w * sin(rad(kat)), w))
end

---------------------------------------------------------------- zeszyt: gdy motylek siada na nosie, kotek opuszcza książkę na brzuch (inaczej zasłaniałaby pyszczek w ujęciu z przodu), a w podmuchu kartki trzepoczą
local DLON_X, DLON_V, DLON_GR, DLON_SR = 1.72, -0.42, 0.345, 0.304 -- gdzie pod okładką leży dłoń, jak w Notatnik.luau
local function dlon(zaw: CFrame, k: number, znak: number, gr: number): CFrame
	local o = zaw * KAT(0, -k, 0)
	local n, y = o.ZVector * -znak, -o.YVector
	return CFrame.fromMatrix(o * V3(-DLON_X, DLON_V, znak * (gr + DLON_GR)) + y * DLON_SR, y:Cross(-n), y, -n) * KAT(0, 0, rad(9 * znak))
end
local function nisko(q: number): number return if q < Q.CIECIE2 then gladko(0.24, 0.55, q) else 0 end
local function opuszczony(s: any, q: number): CFrame? -- zawias zeszytu po opuszczeniu
	local w = nisko(q)
	if w <= 0 or not s.zawias then return nil end
	local c: Vector3 = s.gdzie
	return s.cf * CF(c + V3(0, -1.85, 0.45) * w) * KAT(rad(-22) * w, 0, 0) * CF(-c) * s.cf:Inverse() * s.zawias
end
local function zeszyt(s: any, q: number)
	local Z = s.najZ
	if nisko(q) <= 0 or not Z then return end
	local w = gladko(Q.PODMUCH, Q.PODMUCH + 0.10, q)
	local sila = 1 - 0.75 * gladko(2.0, 2.5, q)
	local u = {} -- wiatr przerzuca jedną kartkę, a wszystkie trzepoczą nisko przy okładkach: postawiona zasłoniłaby pyszczek
	for i = 1, 3 do u[i] = clamp(s.strony[i] * (1 - w) + w * (({ 0.15, 0.85, 0.20 })[i] + sila * (0.10 * sin(23 * q + 1.9 * i) + 0.05 * sin(41 * q + i))), 0, 1) end
	s.m:poloz(Z, if q > 1 then 1 else s.otw, u, s.wyzej) -- w ciszy przed wybuchem zwykła książka się przymyka, ta nie
end

---------------------------------------------------------------- noc: na czas ujęć z przodu te same klocki stoją za plecami kotka jako kopuła. Ciemno robią wtedy one, a nie przygaszony obraz, bo inaczej pyszczek byłby prawie czarny
local NOC_TYL = { RGB(7, 42, 43), RGB(10, 58, 54) } -- ściana za godłem, jak u innych
local NOC_PRZOD = { RGB(14, 74, 82), RGB(18, 90, 92) }
local function noc(ef: any, s: any, q: number, zam: number)
	if q >= Q.CIECIE and q < Q.CIECIE2 and zam <= 0 then
		local cc = ef.cc
		cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = 0.01, 0.06, 0.08, KREM0
		if not ef.najLampa then ef.najLampa = ef.lampa.Color end
		ef.latarnia.CFrame = s.cf * CF(0.6, 5.8, -6.6) -- lampa zeszytu świeci kotkowi w pyszczek
		ef.lampa.Color, ef.lampa.Brightness, ef.lampa.Range = KREM0, 0.9, 16
		if not ef.najTyl then
			ef.najTyl = true
			for i, k in ef.noc do
				local r = KOPULA[(i - 1) // 5 + 1]
				k.Size, k.Color = V3(r[4], r[3], 1.5), NOC_PRZOD[(i + (i - 1) // 5) % 2 + 1]
				ef.nocCf[i] = s.cf * CF(0, 0, -7) * KAT(0, rad(33 * ((i - 1) % 5 - 2)), 0) * CF(0, r[2], r[1]) * KAT(rad(-r[5]), 0, 0)
			end
			workspace:BulkMoveTo(ef.noc, ef.nocCf, Enum.BulkMoveMode.FireCFrameChanged)
		end
		ef.nocU = 2 -- E:_noc ma ich teraz nie ruszać
	elseif ef.najTyl then
		ef.najTyl, ef.nocU = nil, 0 -- ułoży je od razu tam, gdzie zwykle
		for i, k in ef.noc do k.Color = NOC_TYL[i % 2 + 1] end
		ef.lampa.Color, ef.lampa.Range, ef.najLampa = ef.najLampa or ef.lampa.Color, 14, nil
	end
end

---------------------------------------------------------------- oczy: płytki przyklejone do głowy przykrywają złe brwi i powieki z modelu (układ głowy przed skalą, jak w czasy.py)
local OCZU, KARTEK, KREG = 14, 8, 12 -- kostki gładkie: 1–14 oczy, 15 pot, 16–23 kartki, 24–36 łąka
local LAKI = 13
local PLASTIKU = OCZU + 1 + KARTEK + LAKI
local function oczy(ef: any, H: CFrame, q: number)
	local function k(n: string): number return klucze((OCZY_K :: any)[n], q, 2) end
	local sr, bok, gora, pow, zr, br = k("srodek"), k("bok"), k("gora"), clamp(k("powieka"), 0, 1), k("zrenica"), k("brwi")
	local a, b = 0.205 * zr, 0.27 * zr
	local mx, my = 0.218 - a / 2, 0.278 - b / 2 -- jak daleko od środka oka dojdzie źrenica
	local nr = ef.najP.p
	for z = 1, -1, -2 do
		local x, y = z * 0.43, 0.90
		local dx, dy = -z * mx * sr + 0.6 * mx * bok * (1 - sr), my * gora
		local function p(kol: Color3, px: number, py: number, pz: number, w: number, h: number, gr: number, kat: number)
			nr += 1
			if h > 0.004 then ef:_plytka(nr, H * CF(px * K, py * K, pz * K) * KAT(0, 0, rad(kat)), V3(w * K, h * K, gr * K), kol) end
		end
		p(FUTRO, x, 1.18, -0.864, 0.50, 0.27, 0.02, 0)
		p(BIEL, x, y, -0.880, 0.46, 0.58, 0.02, 0)
		p(CZERN, x + dx, y + dy, -0.898, a, b, 0.02, 0)
		p(BIEL, x + dx - 0.24 * a, y + dy + 0.24 * b, -0.912, 0.40 * a, 0.32 * b, 0.02, 0)
		p(KRESKA, z * 0.44, 1.29 + 0.05 * br, -0.900, 0.36, 0.08, 0.03, -z * 11 * br)
		p(FUTRO, x, y + 0.30 - 0.30 * pow, -0.930, 0.48, 0.60 * pow, 0.02, 0)
		p(KRESKA, x, y + 0.30 - 0.60 * pow, -0.944, 0.44, if pow > 0.05 then 0.06 else 0, 0.02, 0)
	end
	-- kropla potu spływa po skroni
	local u, w = clamp((q - 2.62) / 0.55, 0, 1), gladko(2.58, 2.70, q) * (1 - gladko(3.12, 3.22, q))
	if w > 0.05 then ef:_plytka(ef.najP.p + OCZU + 1, H * CF(-0.80 * K, (1.30 - 0.42 * u * u) * K, -0.80 * K), V3(0.13, 0.20, 0.10) * (K * w), POT) end
end

---------------------------------------------------------------- złoty motylek
local function lot(T: any, q: number, f: number, g: number): Vector3 return V3(klucze(T, q, 2) + 0.10 * sin(f * q), klucze(T, q, 3) + 0.09 * sin(g * q), klucze(T, q, 4)) end
local function nos(H: CFrame): Vector3 return H * V3(0, 0.60 * K, -0.90 * K) end
local function zloty(ef: any, s: any, q: number, H: CFrame) -- H: głowa w układzie kotka
	local m = ef.najS_zloty and ef.najS_zloty[1]
	if not m or q < Q.WYCHODZI then return end
	local macha = 42 + 38 * sin(2 * pi * 8.5 * q)
	local p, R, kat, w
	if q < Q.CIECIE then
		local v = lot(LOT_A, q + 0.01, 31, 43) - lot(LOT_A, q - 0.01, 31, 43)
		p, R, kat, w = lot(LOT_A, q, 31, 43), ramka(v.Unit + V3(0, 0.3, 0), V3(0, 0.75, 0.65)), macha, 0.70 * gladko(Q.WYCHODZI, 0.20, q)
	else
		local x = gladko(Q.SIADA - 0.10, Q.SIADA, q)
		local siedzi = ramka(H:VectorToWorldSpace(V3(0, 0.95, 0.30)), H:VectorToWorldSpace(V3(0, 0.30, -0.95)))
		p, R, kat, w = nos(H), siedzi, klucze(SKRZ_Z, q, 2), 0.58
		if x < 1 then
			local v = lot(LOT_B, q + 0.01, 33, 41) - lot(LOT_B, q - 0.01, 33, 41)
			p, R = lot(LOT_B, q, 33, 41):Lerp(p, x), ramka(v.Unit + V3(0, 0.8, 0), V3(0, 0.45, -0.9)):Lerp(siedzi, x)
			kat, w = mix(macha, kat, x), mix(0.72, 0.58, x)
		end
	end
	motylek(ef, m, "naj_skrzydla_zloty", s.cf * (CF(p) * R), w, kat)
end

---------------------------------------------------------------- olbrzym: kąty skrzydeł są z Blendera (sprężyny z tłumieniem, tylne skrzydła spóźnione)
local function cyfra(s: string, j: number): number
	local c = string.byte(s, j)
	return c - (if c > 92 then 36 else 35)
end
local KATY: { { number } } = {}
for i, s in SKRZ do
	KATY[i] = {}
	for k = 1, #s // 2 do KATY[i][k] = -110 + 220 / 8280 * (91 * cyfra(s, 2 * k - 1) + cyfra(s, 2 * k)) end
end
local function zProbek(T: { any }, x: number): (any, any, any, any, number) -- cztery sąsiednie próbki i miejsce między środkowymi
	local n = #T
	x = clamp(x, 0, n - 1)
	local k = min(floor(x), n - 2)
	return T[max(1, k)], T[k + 1], T[k + 2], T[min(n, k + 3)], x - k
end
local function gladka(a: any, b: any, c: any, d: any, u: number): any return (b * 2 + (c - a) * u + (a * 2 - b * 5 + c * 4 - d) * (u * u) + (b * 3 - a - c * 3 + d) * (u * u * u)) * 0.5 end -- Catmull-Rom
local function kat(nr: number, q: number): number return gladka(zProbek(KATY[nr], (q - SKRZ_OD[(nr + 1) // 2]) / SKRZ_KROK)) end
local STAW_X, STAW_Y = 0.0853, 0.1422 -- staw skrzydła od osi i od środka, w skali 1
local OKO_X, OKO_Y = 1.4222 - STAW_X, 0.6187 - STAW_Y
local CZESCI = { "cialo", "slonce", "przod", "skraj", "tyl", "skraj2", "zam", "pol", "oko", "zrenica" }
type Stan = { cf: CFrame, S: number, a: number, b: number, oko: { number }, zr: Vector3, slonce: number, obrot: number } -- oko: { prawe, lewe }: 0 zamknięte, 1 przymknięte, 2 otwarte; zr: źrenica w bok, w górę i jej szerokość
local function olbrzym(ef: any, o: Stan)
	for _, n in CZESCI do if not ef["najS_" .. n] then return end end
	local S = o.S
	if S < 0.05 then return end
	local J = V3(S, S, S)
	poloz(ef, ef.najS_cialo[1], "naj_skrzydla_cialo", o.cf, J)
	if o.slonce > 0.02 then poloz(ef, ef.najS_slonce[1], "naj_skrzydla_slonce", o.cf * KAT(0, 0, o.obrot), J * o.slonce) end
	for i = 1, 2 do
		local z = if i == 1 then 1 else -1
		local odwr = if i == 1 then 0 else pi -- lewe to prawe obrócone o pół obrotu
		local P = o.cf * CF(z * STAW_X * S, STAW_Y * S, 0) * KAT(0, rad(z * o.a) + odwr, 0)
		local T = o.cf * CF(z * STAW_X * S, -STAW_Y * S, 0) * KAT(0, rad(z * o.b) + odwr, 0)
		poloz(ef, ef.najS_przod[i], "naj_skrzydla_przod", P, J)
		poloz(ef, ef.najS_skraj[i], "naj_skrzydla_skraj", P, J)
		poloz(ef, ef.najS_tyl[i], "naj_skrzydla_tyl", T, J)
		poloz(ef, ef.najS_skraj2[i], "naj_skrzydla_skraj2", T, J)
		local e = P * CF(OKO_X * S, OKO_Y * S, 0)
		if o.oko[i] < 0.5 then poloz(ef, ef.najS_zam[i], "naj_skrzydla_zam", e, J)
		elseif o.oko[i] < 1.5 then poloz(ef, ef.najS_pol[i], "naj_skrzydla_pol", e, J)
		else
			poloz(ef, ef.najS_oko[i], "naj_skrzydla_oko", e, J)
			poloz(ef, ef.najS_zrenica[i], "naj_skrzydla_zrenica", e * CF(o.zr.X * S, o.zr.Y * S, 0), V3(o.zr.Z, 1, 1.02) * S)
		end
	end
end
local function zaKotkiem(s: any, q: number): Stan? -- olbrzym w ujęciach z przodu
	if q < Q.WSTAJE then return nil end
	local w = wyjscie(min(1, (q - Q.WSTAJE) / 0.30), 3)
	local rozw = gladko(Q.ROZWIJA - 0.05, Q.ROZWIJA + 0.12, q)
	local a = kat(1, q)
	local wd = gladko(Q.PATRZY, Q.PATRZY + 0.09, q) * (1 - 0.4 * gladko(Q.KLASK, Q.KLASK + 0.06, q))
	local oko = if q < Q.OCZY then 0 elseif q < Q.OCZY + 0.07 then 1 else 2
	return {
		cf = s.cf * CF(GP + V3(0, -17 * (1 - w) + 0.35 * sin(3.1 * q), 0.035 * a * rozw) * 0.62), S = GS * (0.46 + 0.10 * w + 0.44 * rozw), a = a, b = kat(2, q), oko = { oko, oko },
		zr = V3(-0.10 * wd, -0.17 * wd, 1.5 - 0.45 * gladko(Q.OCZY + 0.10, Q.OCZY + 0.2, q) + 0.45 * gladko(Q.ZAMACH, 3.1, q)),
		slonce = min(1.05, 1.3 * gladko(Q.ROZWIJA, Q.ROZWIJA + 0.12, q)) - 0.17 * gladko(Q.ROZWIJA + 0.12, Q.ROZWIJA + 0.24, q), obrot = 0.25 * (q - Q.ROZWIJA),
	}
end

---------------------------------------------------------------- rój: 28 stadek po cztery motylki i 20 pojedynczych
local KROK = 0.05
local KTO: { { any } } = {} -- [motylek] = { pole, klucz, który z kolei }
for _, w in STADA do
	if w[1] ~= "zloty" then for i = 1, w[2] :: number do table.insert(KTO, { "najS_" .. (w[1] :: string), "naj_skrzydla_" .. (w[1] :: string), i }) end end
end
local STAD = 28
local PROBKI: { any }? -- [odcinek][motylek] = { miejsca, obroty, wielkości }; rozpakowane przy pierwszym użyciu
local function probki(): { any }
	if PROBKI then return PROBKI end
	local W: { any } = {}
	for nr, lista in ROJ do
		W[nr] = {}
		for i, s in lista :: { string } do
			local P, R, Wi = {}, {}, {}
			for k = 1, #s // 11 do
				local j = 11 * (k - 1)
				P[k] = ROJ_LO + ROJ_KR * V3(91 * cyfra(s, j + 1) + cyfra(s, j + 2), 91 * cyfra(s, j + 3) + cyfra(s, j + 4), 91 * cyfra(s, j + 5) + cyfra(s, j + 6))
				local x, y, z, w = cyfra(s, j + 7) / 45 - 1, cyfra(s, j + 8) / 45 - 1, cyfra(s, j + 9) / 45 - 1, cyfra(s, j + 10) / 45 - 1
				local d = 1 / math.sqrt(max(1e-6, x * x + y * y + z * z + w * w))
				x, y, z, w = x * d, y * d, z * d, w * d
				R[k] = CFrame.fromMatrix(ZERO3, V3(1 - 2 * (y * y + z * z), 2 * (x * y + z * w), 2 * (x * z - y * w)), V3(2 * (x * y - z * w), 1 - 2 * (x * x + z * z), 2 * (y * z + x * w)))
				Wi[k] = cyfra(s, j + 11) / 90 * ROJ_W
			end
			W[nr][i] = { P, R, Wi }
		end
	end
	PROBKI = W
	return W
end
local function jeden(ef: any, i: number, cf: CFrame, w: number, a: number)
	if w < 0.06 then return end
	local k = KTO[i]
	local m = ef[k[1]] and ef[k[1]][k[3]]
	if m then motylek(ef, m, k[2], cf, w, a) else ef:_plytka(i, cf, V3(1.7 * w * cos(rad(a)), 0.14 * w, 1.3 * w), if i % 5 == 0 then ROZ else ZIEL) end -- dopóki rzeźby się budują, motylek jest z jednej płytki
end
local function machanie(i: number, q: number): number -- → kąt skrzydełek w stopniach
	local z7, z6 = cyfra(ROJ_F, 2 * i - 1) / 90, cyfra(ROJ_F, 2 * i) / 90
	local f = 6.2 + 1.8 * z6
	local fa = sin(2 * pi * (z7 + f * (min(q, 2.05) - Q.PODMUCH) + 0.52 * f * max(0, q - 2.05)))
	local w2 = if q < Q.CIECIE2 then gladko(1.84, 2.02, q) * (1 - gladko(Q.ZAMACH, Q.ZAMACH + 0.2, q)) else 0
	return (41 + 37 * fa - 14 * w2 * (1 + fa)) * (if q > Q.KLASK then mix(0.45, 1, gladko(3.6, 4.2, q)) else 1)
end
local function roj(ef: any, s: any, q: number, dalej: ((number, CFrame, number) -> (CFrame, number))?) -- dalej: gdzie motylek jest naprawdę, gdy próbki się kończą
	if q < Q.PODMUCH then return end
	local nr = if q < Q.CIECIE2 then 1 else 2
	local x = (q - (if nr == 1 then Q.PODMUCH else Q.CIECIE2)) / KROK
	for i, T in probki()[nr] do
		local a, b, c, d, u = zProbek(T[1], x)
		local _, r1, r2 = zProbek(T[2], x)
		local _, w1, w2 = zProbek(T[3], x)
		local cf, w = CF(gladka(a, b, c, d, u)) * r1:Lerp(r2, u), mix(w1, w2, u)
		if dalej then cf, w = dalej(i, cf, w) end
		jeden(ef, i, s.cf * cf, w, machanie(i, q))
	end
end

---------------------------------------------------------------- drobiazgi podmuchu: kartki, kwadratowa fala i ciemna łąka
local function kartki(ef: any, s: any, q: number)
	for i, a in KARTKI do
		local t = q - Q.PODMUCH - 0.02 - 0.10 * a[1]
		if t <= 0 or t > 0.66 then continue end
		local bok = if i % 2 == 0 then 1 else -1
		local p = V3(1.4 * bok, 2.7, -3.2) + V3(bok * (6 + 9 * a[2]) * (1 - exp(-2.6 * t)) / 1.1, (9 + 10 * a[3]) * t - 9 * t * t, (-11 * a[4] + 5) * t)
		local w = min(1, 10 * t) * (1 - gladko(0.44, 0.66, t))
		local R = KAT(0, 0, 5 * t * bok + 6 * a[5]) * KAT(0, 7 * t + 6 * a[6], 0) * ramka(V3(a[7] - 0.5, 0.4, -1), V3(0, 1, a[8]))
		ef:_plytka(ef.najP.p + OCZU + 1 + i, s.cf * (CF(p) * R), V3(w, 1.3 * w, 0.07), PAPIER)
	end
end
local Z_KREGU = 48 -- z puli: 49–60 fala po ziemi, 1–48 rój, dopóki nie ma rzeźb
local function krag(ef: any, s: any, q: number)
	for _, F in { { Q.PODMUCH, 0.40, 24 }, { Q.ROZWIJA + 0.10, 0.50, 30 }, { Q.KLASK + 0.02, 0.40, 26 } } do
		local x = (q - F[1]) / F[2]
		if x <= 0 or x >= 1 then continue end
		local d, w = 1.6 + F[3] * wyjscie(x, 2.4), (1 - x) ^ 0.7 * min(1, 10 * x)
		local dl = 0.86 * 2 * d / (KREG / 4)
		for i = 1, KREG do
			local b, m = (i - 1) * 4 // KREG, ((i - 0.5) / KREG * 4) % 1 * 2 - 1
			local wys = 1.5 * w * (if i % 2 == 0 then 1 else 0.72)
			ef:_plytka(Z_KREGU + i, s.cf * CF((if b == 0 then m elseif b == 1 then 1 elseif b == 2 then -m else -1) * d, wys / 2, (if b == 0 then 1 elseif b == 1 then -m elseif b == 2 then -1 else m) * d + 0.8),
				if b % 2 == 0 then V3(dl, wys, 1.1 * w) else V3(1.1 * w, wys, dl), if i % 3 == 1 then ZLOTO else MIETA)
		end
	end
end
local function laka(ef: any, s: any, q: number, ga: number) -- od cięcia zamiast placu jest ciemna łąka i zostaje do końca
	if q < Q.CIECIE then return end
	local bok = 64
	local nr = ef.najP.p + OCZU + 1 + KARTEK
	ef:_plytka(nr + 1, s.cf * CF(0, -0.12, 0), V3(bok * ga, 0.34, bok * ga), LAKA1)
	local n = 0
	for i = -2, 2 do
		for j = -2, 2 do
			if (i + j) % 2 == 0 then continue end
			n += 1
			local w = clamp((bok / 2 - 12 * max(abs(i), abs(j)) + 5) / 8, 0, 1) * ga
			ef:_plytka(nr + 1 + n, s.cf * CF(12 * i, -0.10, 12 * j), V3(12 * w, 0.34, 12 * w), LAKA2)
		end
	end
end

---------------------------------------------------------------- akt: wszystko, co widać do powrotu kamery za kotka
local function przod(ef: any, s: any, q: number)
	zeszyt(s, q)
	local G: CFrame? = if s.R then s.R.Head else nil
	if q >= Q.CIECIE and G then oczy(ef, G, q) end
	zloty(ef, s, q, if G then s.cf:ToObjectSpace(G) else CF(0.15, 3.3, -0.1))
	local O = zaKotkiem(s, q)
	if O then olbrzym(ef, O) end
	roj(ef, s, q)
	kartki(ef, s, q)
	krag(ef, s, q)
	if q >= Q.CIECIE and q < Q.CIECIE2 then -- gwiazdy na nocy za plecami
		for i = 1, 14 do
			local a, bok = rad(-62 + 124 * los(i, 21)), 0.22 + 0.26 * los(i, 22)
			ef:_plytka(64 + i, s.cf * CF(0, 0, -7) * KAT(0, a, 0) * CF(0, 9 + 8 * los(i, 23), 20.8), V3(bok, bok, 0.2), ({ MIETA, ZIEL, ZLOTO, KREM })[i % 4 + 1])
		end
	end
end

---------------------------------------------------------------- po wybuchu: olbrzym stoi za godłem, które jest jego nosem, a gdy spada baner, kładzie się ukosem na łące przed kotkiem, twarzą do kamery: oczy ze skrzydeł patrzą spod banera po obu stronach książki; rój krąży zza jego skrzydeł
local GP2, S2 = V3(0, 13.1, -15.2), 6.9 -- za wielkim godłem
local GP3, S3, NACHYL = V3(0, 3.3, -6.2), 3.5, rad(-34) -- pod banerem
local MRUGA = 4.16 -- pierwszy raz puszcza oko zza wielkiego godła, drugi raz przy pełnej liczbie
local function mruga(x: number): number return if x < 0 or x > 0.30 then 2 elseif x < 0.05 or x > 0.24 then 1 else 0 end
local function katPotem(nr: number, q: number): number -- po próbkach zostaje spokojny oddech w tym samym rytmie
	local w = gladko(4.85, 5.20, q)
	local o = 5 + 5.35 * sin(4.4 * (q - 3.9 - (if nr == 4 then 0.14 else 0)) - 0.22)
	return if w >= 1 then o elseif w <= 0 then kat(nr, q) else mix(kat(nr, q), o, w)
end
local MACHA = { { 0, 0 }, { 0.10, -20 }, { 0.26, 34 }, { 0.48, -9 }, { 0.72, 4 }, { 0.95, 0 } } -- jedno wielkie machnięcie
local function zaGodlem(s: any, q: number, fin: number, ga: number): (Stan?, CFrame, number) -- → olbrzym, jego środek z pochyleniem, skala
	if q < Q.GODLO - 0.05 or ga < 0.03 then return nil, CF(GP2), S2 end
	local zb = s.e - s.os.BANER
	local w, rozw = gladko(-0.08, 0.50, zb), gladko(Q.GODLO - 0.03, Q.GODLO + 0.15, q)
	local a, b = katPotem(3, q), katPotem(4, q)
	if zb > 0 and zb < 1.2 then a, b = a + 16 * exp(-5 * zb) * sin(13 * zb), b + 18 * exp(-5 * zb) * sin(13 * zb - 0.7) end
	if fin > 0 then a, b = a + klucze(MACHA, fin - 0.08, 2), b + klucze(MACHA, fin - 0.14, 2) end
	local G = CF(GP2:Lerp(GP3, w)) * KAT(NACHYL * w, 0, 0) * CF(0, 0.3 * (1 - 0.6 * w) * sin(2.6 * q), -0.03 * a * (1 - 0.5 * w))
	local S = mix(S2, S3, w) * (0.40 + 0.60 * rozw) * ga
	local oko = if q < Q.GODLO + 0.20 then 0 elseif q < Q.GODLO + 0.26 then 1 else 2
	local prawe = min(oko, mruga(q - MRUGA), mruga(fin - 0.42))
	return { cf = s.cf * G * KAT(0, pi, 0), S = S, a = a, b = b, oko = { prawe, oko }, zr = V3(-0.05, -0.04 - 0.08 * w, 1.05), slonce = 1.15 * gladko(Q.GODLO, Q.GODLO + 0.14, q), obrot = 0.4 * (q - Q.GODLO) }, G, S
end
local ZOSTAJE = 14 -- tyle stadek krąży do końca: co drugie
local function final(ef: any, s: any, q: number, wyb: number, o: any)
	local ga = if o.zam > 0 then 1 - gladko(0, 0.30, o.zam) else 1
	local fin = o.fin or -1
	local O, G, S = zaGodlem(s, q, fin, ga)
	if q >= Q.CIECIE2 then
		if O then olbrzym(ef, O) end
		local w, znika = gladko(4.05, 4.55, q), 1 - gladko(3.80, 4.30, q)
		if ga > 0.03 then
			roj(ef, s, q, if q < 3.8 and ga >= 1 then nil else function(i: number, cf: CFrame, wi: number): (CFrame, number)
				if i > STAD or i % 2 == 0 then return cf, wi * znika * ga end
				if w > 0 then
					local n = i // 2
					local fi = 2 * pi * (n + 0.5 * los(i, 1)) / ZOSTAJE - 0.55 * q - (if fin > 0 then 2.0 * wyjscie(min(1, fin / 1.3), 3) else 0)
					local rx, ry = S * (2.95 + 0.45 * los(i, 2)), S * (2.25 + 0.35 * los(i, 3))
					local c = G * CF(rx * cos(fi), ry * sin(fi) + 0.3 * sin(3 * q + i), -1.4 - 1.6 * los(i, 4)) * ramka(V3(rx * sin(fi), -ry * cos(fi), 0), V3(0, 0.5, 1))
					cf, wi = cf:Lerp(c, w), mix(wi, 1.45, w)
				end
				return cf, wi * ga
			end)
		end
	else -- ostatnie klatki ujęcia z przodu: machnięcie i rój leci w obiektyw
		przod(ef, s, q)
	end
	laka(ef, s, q, ga)
	-- złoty motylek zlatuje kotkowi z nosa i siada na nosie godła, a gdy spada baner, wraca na kartkę, z której wyszedł; przy pełnej liczbie macha raz, a za nim macha olbrzym
	local m = ef.najS_zloty and ef.najS_zloty[1]
	if m and q >= Q.CIECIE2 and ga > 0.03 then
		local H: CFrame = if s.R and s.R.Head then s.cf:ToObjectSpace(s.R.Head) else CF(0.15, 3.3, -0.1)
		local srG = s.cf:PointToObjectSpace(o.srG)
		local ku = (if s.kamP then s.cf:PointToObjectSpace(s.kamP) else V3(1, 12, 7)) - srG
		local God = ramka(-ku * V3(1, 0.62, 1), Y) -- godło stoi twarzą do kamery (E:rysuj)
		local x, y = gladko(Q.CIECIE2 + 0.05, Q.GODLO + 0.62, q), gladko(-0.10, 0.70, s.e - s.os.BANER)
		local lec, siad = sin(pi * x) + 0.8 * sin(pi * y), if y > 0 then y else x
		local p, R = nos(H):Lerp(srG + God * V3(0, -0.25 * o.gb, 0.10 * o.gb + 0.2), x), ramka(God.YVector, God.ZVector)
		if y > 0 and s.zawias then
			local kart = s.cf:ToObjectSpace(s.zawias) * KAT(0, -s.m.kp, 0) -- prawa strona: X od niej, Y w górę kartki, −Z do czytającego
			p, R = p:Lerp(kart * V3(-1.22, -0.58, -0.34), y), R:Lerp(ramka(kart.YVector, -kart.ZVector), y)
		end
		local kt = mix(42 + 38 * sin(2 * pi * 7 * q), 24 + 5 * sin(2.1 * q), gladko(0.86, 1, siad)) + klucze({ { -0.34, 0 }, { -0.08, 52 }, { 0, -20 }, { 0.14, -18 }, { 0.5, 0 } }, fin, 2)
		motylek(ef, m, "naj_skrzydla_zloty", s.cf * (CF(p + V3(2.2 * lec * sin(7 * q), 1.2 * lec, 1.6 * lec)) * R), mix(mix(0.58, 2.5, x), 1.3, y) * ga, clamp(kt, 3, 86))
	end
end

return {
	od = 0.35, akt = Q.AKT, godlo = Q.GODLO - Q.AKT,
	finalWlasny = true, wiersz = { V3(0.10, 13.2, -11.0), 7.4, V3(0, 7.30, -4.40), 2.30, 1, 2 }, -- godło mniejsze niż zwykle: jest nosem olbrzyma, który staje za nim
	noc = NOC_TYL, odcien = RGB(236, 255, 244),
	kostek = { plastik = PLASTIKU },
	wzory = WZORY,
	chwile = {
		{ "AKT", Q.WYCHODZI, "naj_skrzydla_wylot" }, { "AKT", Q.SIADA, "naj_skrzydla_siada" }, { "AKT", Q.MACH - 0.14, "naj_skrzydla_mach" }, { "AKT", Q.PODMUCH, "naj_skrzydla_podmuch" }, { "AKT", Q.ROZWIJA, "naj_skrzydla_olbrzym" },
		{ "AKT", Q.OCZY, "naj_skrzydla_mruk" }, { "AKT", Q.PATRZY, "naj_skrzydla_lyk" }, { "AKT", Q.ZAMACH, "naj_skrzydla_zamach" }, { "WYBUCH", 0, "naj_skrzydla_klask" }, { "GODLO", 0.02, "naj_skrzydla_godlo" },
		{ "AKT", MRUGA, "naj_skrzydla_oko" }, { "PELNA", 0.10, "naj_skrzydla_podmuch2" }, { "PELNA", 0.42, "naj_skrzydla_oko" },
	},
	kotek = function(s, q: number, _: number)
		local function k(n: string): number return klucze((POZA :: any)[n], q, 2) end
		local d = gladko(DRZY[1], DRZY[1] + 0.15, q) * (1 - gladko(DRZY[2], DRZY[2] + 0.08, q))
		local fin = s.e - s.os.PELNA -- drugi podmuch, gdy olbrzym macha przy pełnej liczbie
		local pozy: any = { ped = s.cf:VectorToWorldSpace(V3(0, 0, -k("wiatr") - (if fin > 0.1 then 26 * exp(-2.2 * (fin - 0.1)) * min(1, 8 * (fin - 0.1)) else 0))) }
		local Z = opuszczony(s, q)
		s.najZ = Z
		if Z then pozy.lapy = { Right = dlon(Z, s.m.kp, 1, s.m.grubP), Left = dlon(Z, s.m.kl, -1, s.m.grub), lokiec = 0 } end
		return { sklon = k("sklon"), kuca = k("kuca"), strach = k("strach"), glowa = { k("gora"), k("bok") + 1.3 * d * sin(58 * q) }, pozy = pozy }
	end,
	kamera = function(_, q: number, _: number)
		if q < Q.CIECIE or q >= Q.CIECIE2 then return nil end
		local k, t = {}, 0
		for i = 2, 9 do k[i] = klucze(KAM, q, i) end
		for _, w in WSTRZAS do
			local x = q - w[1]
			if x > 0 then t += w[2] * exp(-6.5 * x) * min(1, 22 * x) end
		end
		local a, b = V3(k[2], k[3], k[4]), V3(k[5], k[6], k[7])
		return { a + V3(0.4 * t * sin(43 * q), 0.4 * t * sin(37 * q), 0), b + V3(t * sin(57 * q), t * cos(49 * q), 0) * (0.35 + 0.65 * min(1, (b - a).Magnitude / 14)), k[8], 1, rad(k[9] + 7 * t * sin(31 * q)) }
	end,
	rysuj = function(ef, s, q: number, wyb: number, o)
		zacznij(ef)
		noc(ef, s, q, o.zam)
		if wyb >= 0 then final(ef, s, q, wyb, o)
		else
			przod(ef, s, q)
			laka(ef, s, q, 1)
		end
		skoncz(ef)
	end,
}
