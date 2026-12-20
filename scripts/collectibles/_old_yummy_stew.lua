local mod = GensoMod

ID_YUMMY_STEW = Isaac.GetItemIdByName("Yummy Stew")

ID_YUMMY_STEW_DAMAGE_DECAY = Isaac.GetNullItemIdByName("Yummy Stew Damage Decay")

local YUMMY_STEW_BUFF_DEFAULTS = {
	damage = 3.6,
	tears = 1,
	shotspeed = 0.4,
	range = 2.5,
	speed = 0.4
}

-- Эта константа сохраняется при ресетах рана
local currentYummyStewBuff = {}

function resetCurrentYummyStewBuff()
	currentYummyStewBuff = {
		damage = 0,
		tears = 0,
		shotspeed = 0,
		range = 0,
		speed = 0,
		
		buffedDamage = 0,
		
		statMultiplier = 1,
	}
end
resetCurrentYummyStewBuff()

frameCounter = 0

function mod:YummyStewDamageDecayCountdown(
		player
	)
	if currentYummyStewBuff.damage > 0 then
		if frameCounter == 0 then
			player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
			player:EvaluateItems()
		end
		frameCounter = (frameCounter + 1) % 10
	else
		frameCounter = 0
	end
end
mod:AddCallback(
	ModCallbacks.MC_POST_PEFFECT_UPDATE, 
	mod.YummyStewDamageDecayCountdown
)

-- So cached damage always returns base stat?
-- So it's impossible to actually update it, hence we need another variable to hold the current damage?
function mod:YummyStewDamageDecay(
		player,
		cacheFlag
	)
	if currentYummyStewBuff.damage > 0 then
		
		local resultingDamage = (currentYummyStewBuff.damage > YUMMY_STEW_BUFF_DEFAULTS.damage)
			and player.Damage + YUMMY_STEW_BUFF_DEFAULTS.damage / currentYummyStewBuff.statMultiplier
			or math.max(currentYummyStewBuff.buffedDamage - 0.06, 0.01)
      
		currentYummyStewBuff.damage = math.max(currentYummyStewBuff.damage - 0.06, 0)
		currentYummyStewBuff.buffedDamage = resultingDamage
		player.Damage = currentYummyStewBuff.buffedDamage
		
		--[=[
		Isaac.ConsoleOutput("damage is "..tostring(currentYummyStewBuff.damage).." ")
		
		local resultingDamage = (currentYummyStewBuff.damage > YUMMY_STEW_BUFF_DEFAULTS.damage)
			and player.Damage + YUMMY_STEW_BUFF_DEFAULTS.damage / currentYummyStewBuff.statMultiplier
			or math.max(player.Damage - 0.06, 0.01)
		Isaac.ConsoleOutput("resdamage is "..tostring(resultingDamage).."\n")
		currentYummyStewBuff.damage = math.max(currentYummyStewBuff.damage - 0.06, 0)
		player.Damage = resultingDamage
		
		--[=[if currentYummyStewBuff.damage == 0 then -- this removes trailing "+0.00" on the HUD
			player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
			player:EvaluateItems()
		end --]=]
		--[=[
		local statMultiplier = player:GetCustomCacheValue("statmultiplier")
		-- if statMultiplier changes reassign current buff (independent of decay)
		if currentYummyStewBuff.damage ~= YUMMY_STEW_BUFF_DEFAULTS.damage and 
			currentYummyStewBuff.statMultiplier ~= statMultiplier then
			currentYummyStewBuff.statMultiplier = statMultiplier
			local baseDamage = player.Damage - currentYummyStewBuff.damage * currentYummyStewBuff.statMultiplier
			player.Damage = baseDamage + currentYummyStewBuff.damage -- / currentYummyStewBuff.statMultiplier -- seems like there's no reevaluation after this point?
		end
		
		if currentYummyStewBuff.damage == YUMMY_STEW_BUFF_DEFAULTS.damage then
			player.Damage = player.Damage + currentYummyStewBuff.damage / currentYummyStewBuff.statMultiplier -- always flat stat up?
		else
			player.Damage = math.max(player.Damage - 0.06, 0.01)
		end
		currentYummyStewBuff.damage = math.max(currentYummyStewBuff.damage - 0.06, 0)
		if currentYummyStewBuff.damage == 0 then -- this removes trailing "+0.00" on the HUD
			player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
			player:EvaluateItems()
		end
		--]=]
	end
end
mod:AddCallback(
	ModCallbacks.MC_EVALUATE_CACHE,
	mod.YummyStewDamageDecay,
	CacheFlag.CACHE_DAMAGE
)

-- USE_ITEM call (adds a callback to a specific item type?!)
function mod:UseYummyStew(
		id, 
		rng, 
		player, 
		useFlags, 
		activeSlot, 
		varData
	)
	currentYummyStewBuff.damage = YUMMY_STEW_BUFF_DEFAULTS.damage + 0.06
	-- player stats cannot be changed here
	
	return { ShowAnim = true }
end
mod:AddCallback(ModCallbacks.MC_USE_ITEM, mod.UseYummyStew, ID_YUMMY_STEW)

--[=[
mod:AddCallback(ModCallbacks.MC_POST_PLAYER_INIT, function(_, player)
	resetCurrentYummyStewBuff()
end)
--]=]

mod:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, function(_, isContinued)
	if not isContinued then -- I need to add renewBuff method so it'd appear as +X.xx when continuing a run
		resetCurrentYummyStewBuff()
	end
end)

Isaac.DebugString("[GENSO] Yummy Stew script loaded successfully\n")