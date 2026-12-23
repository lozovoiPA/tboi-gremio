local mod = GensoMod

ID_YUMMY_STEW = Isaac.GetItemIdByName("Yummy Stew")

-- Defaults
local YUMMY_STEW_BUFF_DEFAULTS = {
	damage = 3.6,
  decay = 0.06,
  decay_outOfRoom = 0.06,
  
  frameCounterSpeed = 20,
  frameCounterSpeed_outOfRoom = 10,
}

-- This constant is saved on run resets
local currentYummyStewBuff = {}

function resetCurrentYummyStewBuff()
	currentYummyStewBuff = {
		damage = 0,
    decay = YUMMY_STEW_BUFF_DEFAULTS.decay,

		buffedDamage = 0,
		
		statMultiplier = 1,
    frameCounter = 0,
    frameCounterSpeed = YUMMY_STEW_BUFF_DEFAULTS.frameCounterSpeed,
    
    needsRefresh = false,
    needsDrop = false
	}
end
resetCurrentYummyStewBuff()

-- Change buff decay speed based on whether the player has active effect or not (left the room)
function mod:YummyStewDecaySpeedEval(
		player,
		customCacheTag
	)
  if player:GetEffects():HasCollectibleEffect(ID_YUMMY_STEW) then
    currentYummyStewBuff.frameCounterSpeed = YUMMY_STEW_BUFF_DEFAULTS.frameCounterSpeed
  else
    currentYummyStewBuff.frameCounterSpeed = YUMMY_STEW_BUFF_DEFAULTS.frameCounterSpeed_outOfRoom
  end
end
mod:AddCallback(
	ModCallbacks.MC_EVALUATE_CUSTOM_CACHE,
  mod.YummyStewDecaySpeedEval,
  "decayspeed"
)

-- Decay countdown for next damage decrease
function mod:YummyStewDamageDecayCountdown(
		player
	)
	if currentYummyStewBuff.damage > 0 then
		if currentYummyStewBuff.frameCounter == 0 then
			player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
			player:EvaluateItems()
		end
		currentYummyStewBuff.frameCounter = (currentYummyStewBuff.frameCounter + 1) % currentYummyStewBuff.frameCounterSpeed
	else
		currentYummyStewBuff.frameCounter = 0
	end
end
mod:AddCallback(
	ModCallbacks.MC_POST_PEFFECT_UPDATE, 
	mod.YummyStewDamageDecayCountdown
)

-- Actual cache eval for damage bonus
function mod:YummyStewDamageDecay(
		player,
		cacheFlag
	)
	if currentYummyStewBuff.damage > 0 and not currentYummyStewBuff.needsDrop then
    
    -- decrease decay speed if the multiplier removal effect is not active
    -- moved to Counter function for now
    local damageDecay = currentYummyStewBuff.decay
    --[=[
    if not player:GetEffects():HasCollectibleEffect(ID_YUMMY_STEW) then
      damageDecay = 0.01
    end
    --]=]
    
    -- this refresh doesn't work (buff refresh on run continue so it'd appear green)
    --[=[
    if currentYummyStewBuff.needsRefresh then
      player.Damage = currentYummyStewBuff.buffedDamage - currentYummyStewBuff.damage
      currentYummyStewBuff.needsRefresh = false
      return
    end
    --]=]
    
    local statMultiplier = player:GetCustomCacheValue("statmultiplier")
		-- if statMultiplier changes reassign current buff (independent of decay)
		if currentYummyStewBuff.statMultiplier ~= statMultiplier then
			currentYummyStewBuff.statMultiplier = statMultiplier
			currentYummyStewBuff.buffedDamage = player.Damage + currentYummyStewBuff.damage 
		end

    -- we add damage on top of player.Damage instead of buffedDamage,
    -- because player.Damage shows base damage which can change midway through bonus
    -- the cache eval doesn't account for current statMultiplier? hence it will always be 1?
    local resultingDamage = 0
    if (currentYummyStewBuff.damage > YUMMY_STEW_BUFF_DEFAULTS.damage) then 
      resultingDamage = player.Damage + YUMMY_STEW_BUFF_DEFAULTS.damage -- / currentYummyStewBuff.statMultiplier
		else 
      resultingDamage = math.max(player.Damage + currentYummyStewBuff.damage - damageDecay, 0.01)
    end
      
		currentYummyStewBuff.damage = math.max(currentYummyStewBuff.damage - damageDecay, 0)
		currentYummyStewBuff.buffedDamage = resultingDamage
		player.Damage = currentYummyStewBuff.buffedDamage
    
    -- this single line produces a funny effect where damage decays RAPIDLY after leaving a room
    -- idk why, I was just trying to account for statmultiplier
    -- player:AddCustomCacheTag("statmultiplier", false) 
  elseif currentYummyStewBuff.damage > 0 then -- this is needed to reset buff on death and run reset (see last callback at the bottom)
    player.Damage = currentYummyStewBuff.buffedDamage - currentYummyStewBuff.damage
    currentYummyStewBuff.needsDrop = false
  end
end
mod:AddCallback(
	ModCallbacks.MC_EVALUATE_CACHE,
	mod.YummyStewDamageDecay,
	CacheFlag.CACHE_DAMAGE
)

-- USE_ITEM call (adds a callback to a specific item type?!)
function mod:UseYummyStew(
		itemType, 
		rng, 
		player, 
		useFlags, 
		activeSlot, 
		varData
	)
  player:AddHearts(2)
	currentYummyStewBuff.damage = YUMMY_STEW_BUFF_DEFAULTS.damage + YUMMY_STEW_BUFF_DEFAULTS.decay
	-- player stats cannot be changed here
  
  -- do I need to animate it manually?
  SFXManager():Play(SoundEffect.SOUND_VAMP_GULP)
  -- player:AnimateCollectible(itemType, "UseItem", "PlayerPickupSparkle")
	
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
	else
    currentYummyStewBuff.needsRefresh = true
  end
end)

mod:AddCallback(ModCallbacks.MC_PLAYER_INIT_POST_LEVEL_INIT_STATS, function(_, player)
  currentYummyStewBuff.needsDrop = true 
  
  player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
  player:EvaluateItems()
  resetCurrentYummyStewBuff()
end)

Isaac.DebugString("[GENSO] Yummy Stew script loaded successfully\n")