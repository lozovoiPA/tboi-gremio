local mod = GensoMod

PLAYER_GREMIO = Isaac.GetPlayerTypeByName("Gremio")
ID_GREMIO_STAT_GROWTH = Isaac.GetNullItemIdByName("Gremio's stat growth")
ID_SECRET_STEW = Isaac.GetItemIdByName("Secret Stew")

gremioStatGrowthOn = false
finishVanillaStatMultiplierEval = false
newStatMultiplier = 0

local function RemoveStatReduction(newStatMultiplier, player, effectOn)
	if newStatMultiplier == 0 then
		player:AddCustomCacheTag("gremiostatremove", false)
	else
		local statMultiplier = newStatMultiplier
		newStatMultiplier = 0
		gremioStatGrowthOn = false
		Isaac.ConsoleOutput("Clean statModifier: "..tostring(statMultiplier).."\n")
		return statMultiplier
	end
end

-- pre-processing of existing custom cache values before mod processing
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
	
	if customCacheTag == "statmultiplier" then
		local existingMultiplier = player:GetCustomCacheValue("statmultiplier")
		Isaac.ConsoleOutput("Pre Gremio statModifier: "..tostring(existingMultiplier).."\n")
		return existingMultiplier
	end
)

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
	
	-- Okay so we need custom tagged updates because
	-- We need to get finished statmuliplier cache.
	-- Vanilla intermideate values do not appear in :GetCustomCacheValue
	-- if we are parsing in the same tag
	-- so we have to push another tag so that statmultiplier finishes calculating
	-- then we get finished statmultiplier and can update it properly
	-- the reason for that is Cracked Crown seemingly sets multiplier as 1 + n * 0.2 where n is the number of trinket
	-- so instead of using existing statmultiplier it always starts counting from 1
	-- which makes it impossible to simply add to the previous cached value
	if customCacheTag == "statmultiplier" then
		local effects = player:GetEffects()
		
		
		-- TODO; merge this together but probably keep update tags separate
		-- for clarity? idk I barely managed to understand how this tagging update works
		-- ALSO: DO NOT USE AddCustomCacheTag with true, it for some reason leads to infinite tag generation
		-- idk why it doesn't make sense
		if effects:HasNullEffect(ID_GREMIO_STAT_GROWTH) then
			if newStatMultiplier == 0 then
				player:AddCustomCacheTag("gremiostatupdate", false)
			else
				local statMultiplier = newStatMultiplier
				newStatMultiplier = 0
				gremioStatGrowthOn = true
				Isaac.ConsoleOutput("Post Gremio statModifier: "..tostring(statMultiplier).."\n")
				return statMultiplier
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
		end
		
		if effects:HasCollectibleEffect(ID_SECRET_STEW) then
			Isaac.ConsoleOutput("Secret stew active")
			effects:RemoveNullEffect(ID_GREMIO_STAT_GROWTH)
		else
			Isaac.ConsoleOutput("Secret stew inactive")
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