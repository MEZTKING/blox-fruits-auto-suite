-- Blox Fruits Auto Suite loader
local primary = "https://cdn.jsdelivr.net/gh/MEZTKING/blox-fruits-auto-suite@main/BloxFruitsAuto.lua"
local fallback = "https://raw.githubusercontent.com/MEZTKING/blox-fruits-auto-suite/main/BloxFruitsAuto.lua"
local ok, code = pcall(function()
	return game:HttpGet(primary)
end)
if not ok or type(code) ~= "string" or #code < 2000 then
	code = game:HttpGet(fallback)
end
loadstring(code)()
