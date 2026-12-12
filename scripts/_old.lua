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
		Isaac.ConsoleOutput("calling additional statmultiplier calc\n")
		finishVanillaStatMultiplierEval = true
		player:AddCustomCacheTag("statmultiplier", true)
		return
	end
	
	if customCacheTag == "statmultiplier" then
		local effects = player:GetEffects()
		
		if not finishVanillaStatMultiplierEval then
			Isaac.ConsoleOutput("calling gremiostatupdate\n")
			player:AddCustomCacheTag("gremiostatupdate", true)
		else
			Isaac.ConsoleOutput("this SHOULD be a final calc\n======\n")
			local existingMultiplier = player:GetCustomCacheValue(customCacheTag)
			Isaac.ConsoleOutput(tostring(existingMultiplier).."\n")
			if effects:HasNullEffect(ID_GREMIO_STAT_GROWTH) then
				gremioStatGrowthOn = true
				finishVanillaStatMultiplierEval = false
				return math.max(existingMultiplier - 0.7, 0.3)
			elseif not effects:HasNullEffect(ID_GREMIO_STAT_GROWTH) and gremioStatGrowthOn then
				gremioStatGrowthOn = false
				finishVanillaStatMultiplierEval = false
				return existingMultiplier + 0.7
			end
		end
		--return existingMultiplier - 0.7
	end
end)