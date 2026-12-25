# -*- coding: utf-8 -*-
"""python -B narzedzia/telefon.py stan | lista | ustaw <fragment nazwy> | zwolnij — udawany telefon w oknie Crycket11 (tylko w Edit)"""
import sys, os
TU = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [TU, os.path.join(os.path.dirname(TU), "tools")]
import okno, studio_mcp as SM
STAN = """
local svc = game:GetService("StudioDeviceSimulatorService")
local r = settings().Rendering
local d = svc:GetDeviceAsync()
local o = "Device "..d.." Edit "..tostring(r.EditQualityLevel).." Q "..tostring(r.QualityLevel)
local ok, s = pcall(function() return svc:GetSimulatorStateAsync("Performance") end)
if ok then o ..= " graf "..tostring(s.Values["graphics-mode"]).." pam "..tostring(s.Values["memory-mode"]).." zablok "..tostring(table.find(s.DisabledControls or {}, "memory-mode") ~= nil) end
return o
"""
LISTA = """
local svc = game:GetService("StudioDeviceSimulatorService")
local t = {}
for _, id in svc:GetDeviceListAsync() do
	local i = svc:GetDeviceInfoAsync(id)
	if i.DeviceForm == Enum.DeviceForm.Phone or i.DeviceForm == Enum.DeviceForm.Tablet then table.insert(t, tostring(id).." | "..tostring(i.DeviceName or i.Name or "").." "..i.Width.."x"..i.Height) end
end
return table.concat(t, "\\n")
"""
with SM.StudioMCP(timeout=60) as s:
    o = okno.Okno(s)
    co = sys.argv[1]
    if co == "stan": print(o.luau(STAN, "Edit"))
    elif co == "lista": print(o.luau(LISTA, "Edit"))
    elif co == "ustaw": print(o.luau('game:GetService("StudioDeviceSimulatorService"):SetDeviceAsync("%s") task.wait(0.4) return tostring(workspace.CurrentCamera.ViewportSize)' % sys.argv[2], "Edit"))
    elif co == "zwolnij": print(o.luau('game:GetService("StudioDeviceSimulatorService"):StopSimulationAsync() task.wait(1) return tostring(workspace.CurrentCamera.ViewportSize)', "Edit"), o.luau(STAN, "Edit"))
