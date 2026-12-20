if not REPENTOGON or not REPENTANCE_PLUS then return end
local mod = RegisterMod("Genso Suikoden", 1)
GensoMod = mod

local scriptsToLoad = {
	"gremio",
	"collectibles.yummy_stew",
}
for _, path in pairs(scriptsToLoad) do
	include("scripts." .. path)
end
