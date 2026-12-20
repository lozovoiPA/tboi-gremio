local mod = GensoMod

PLAYER_GREMIO = Isaac.GetPlayerTypeByName("Gremio")
ID_GREMIO_STAT_GROWTH = Isaac.GetNullItemIdByName("Gremio's stat growth")


gremioStatGrowthOn = false
finishVanillaStatMultiplierEval = false
newStatMultiplier = 0

REMOVE_TYPE_PERMANENT = 0
REMOVE_TYPE_TEMPORARY = 1
removeType = 0

-- CUSTOM_CACHE eval
mod:AddCallback(
	ModCallbacks.MC_EVALUATE_CUSTOM_CACHE, 
	function(
		_,
		player,
		customCacheTag
	)
	if customCacheTag == nil then
		return
	end
	
	if customCacheTag == "gremiostatupdate" then
		local existingMultiplier = player:GetCustomCacheValue("statmultiplier")
		Isaac.ConsoleOutput("Pre Gremio statModifier: "..tostring(existingMultiplier).."\n")
		
		newStatMultiplier = math.max(existingMultiplier - 0.7, 0.3)
		
		player:AddCustomCacheTag("statmultiplier", false)
		return
	end
	
	if customCacheTag == "gremiostatremove" then
		local existingMultiplier = player:GetCustomCacheValue("statmultiplier")
		Isaac.ConsoleOutput("Pre Gremio statModifier: "..tostring(existingMultiplier).."\n")
		
		newStatMultiplier = existingMultiplier
		
		player:AddCustomCacheTag("statmultiplier", false)
		return
	end
	
	if customCacheTag == "statmultiplier" then
		local effects = player:GetEffects()

		if effects:HasNullEffect(ID_GREMIO_STAT_GROWTH) then
			if effects:HasCollectibleEffect(ID_YUMMY_STEW) then
				effects:RemoveNullEffect(ID_GREMIO_STAT_GROWTH)
				removeType = REMOVE_TYPE_TEMPORARY
			else
				if newStatMultiplier == 0 then
					player:AddCustomCacheTag("gremiostatupdate", false)
				else
					local statMultiplier = newStatMultiplier
					newStatMultiplier = 0
					gremioStatGrowthOn = true
					Isaac.ConsoleOutput("Post Gremio statModifier: "..tostring(statMultiplier).."\n")
					return statMultiplier
				end
			end
		elseif gremioStatGrowthOn then
			if newStatMultiplier == 0 then
				player:AddCustomCacheTag("gremiostatremove", false)
			else
				local statMultiplier = newStatMultiplier
				newStatMultiplier = 0
				gremioStatGrowthOn = false
				Isaac.ConsoleOutput("Clean statModifier: "..tostring(statMultiplier).."\n")
				return statMultiplier
			end
		elseif removeType == REMOVE_TYPE_TEMPORARY then
			effects:AddNullEffect(ID_GREMIO_STAT_GROWTH, false, 1)
		end
	end
end)

mod:AddCallback(
	ModCallbacks.MC_PLAYER_INIT_PRE_LEVEL_INIT_STATS, 
	function(
		_, 
		player
	)
	if player:GetPlayerType() == PLAYER_GREMIO then
		if not player:GetEffects():HasNullEffect(ID_GREMIO_STAT_GROWTH) then
			player:GetEffects():AddNullEffect(ID_GREMIO_STAT_GROWTH, false, 1)
		end
	end
end)

Isaac.DebugString("[GENSO] Gremio script loaded successfully\n")