if not REPENTOGON or not REPENTANCE_PLUS then return end
local mod = RegisterMod("Gremio", 1)
GremioMod = mod

local STAT_MULTIPLIERS = {
    Damage = 0.5,
    FireDelay = 0.5,
    Speed = 0.5,
    ShotSpeed = 0.5,
    Range = 0.5,
    Luck = 0.5,
}

local playerState = {}
local lastSourceLabel = "Item / Passive / Effect"

local function ensurePlayerState(player)
    playerState.Damage = player.Damage
	return playerState
end

local function logStatChange(player, statName, oldVal, newVal, delta, mult, finalVal)
    local direction = delta > 0 and "STAT UP" or "STAT DOWN"
    local msg = string.format(
        "[StatInterceptor] [%s] (%s) %s: %.3f -> %.3f (delta %+.3f, mult x%.2f => %.3f)\n",
        direction,
        lastSourceLabel,
        statName,
        oldVal,
        newVal,
        delta,
        mult,
        finalVal
    )
    Isaac.ConsoleOutput(msg)
end

mod:AddCallback(ModCallbacks.MC_USE_PILL, function(_, pillEffect, player, flags, pillColor)
    lastSourceLabel = "PillEffect:" .. tostring(pillEffect)
	Isaac.ConsoleOutput(lastSourceLabel)
end)

mod:AddCallback(ModCallbacks.MC_PRE_USE_ITEM, function(_, collectibleType, rng, player, flags, slot, customVarData)
    lastSourceLabel = "ActiveItem:" .. tostring(collectibleType)
	Isaac.ConsoleOutput(lastSourceLabel)
end)

mod:AddCallback(ModCallbacks.MC_PRE_ADD_COLLECTIBLE, function(_, collectibleType, charge, firstTime, slot, varData, player)
    lastSourceLabel = "Collectible:" .. tostring(collectibleType)
	Isaac.ConsoleOutput(lastSourceLabel)
end)

local function applyDeltaMultiplier(state, statKey, currentRawValue, multiplier)
    local prevRaw = state.prev[statKey]
    if prevRaw == nil then
		Isaac.ConsoleOutput("\t-- no prev value?\n")
        state.prev[statKey] = currentRawValue
        state.adjusted[statKey] = currentRawValue
        return currentRawValue
    end

    local delta = currentRawValue - prevRaw
    if math.abs(delta) > 1e-6 then
		-- Isaac.ConsoleOutput("\t-- prev value exists\n")
        local scaledDelta = delta * multiplier
        local nextAdjusted = (state.adjusted[statKey] or currentRawValue) + scaledDelta
        logStatChange(nil, statKey, prevRaw, currentRawValue, delta, multiplier, nextAdjusted)
        state.prev[statKey] = currentRawValue
        state.adjusted[statKey] = nextAdjusted
        return nextAdjusted
    end

    -- Keep state aligned if external effects changed the value without a delta event
    return state.adjusted[statKey] or currentRawValue
end

mod:AddCallback(ModCallbacks.MC_EVALUATE_CACHE, function(_, player, cacheFlag)
    Isaac.ConsoleOutput("MC_EVALUATE_CACHE\n")
	if playerState.State == nil then -- prevent stat recalculation in unknown state
		Isaac.ConsoleOutput("playerState has no state -- likely an error occured\n")
		return
	elseif playerState.State == "Init" then -- prevent stat recalculation on character init (otherwise would cause lowering of stats when starting/continuing the run)
		Isaac.ConsoleOutput("playerState is "..playerState.State..", so stats will not be recalculated\n")
		return
	else
		Isaac.ConsoleOutput("playerState is "..playerState.State..", so stats will be recalculated\n")
	end
	
    if cacheFlag == CacheFlag.CACHE_DAMAGE then
		Isaac.ConsoleOutput("Eval cache damage\n")
		Isaac.ConsoleOutput("Previous damage"..tostring(playerState.Damage).."\n")
		Isaac.ConsoleOutput("Current damage"..tostring(player.Damage).."\n")
		Isaac.ConsoleOutput("Damage modifier"..tostring(player.Damage - playerState.Damage).."\n")
		Isaac.ConsoleOutput("Damage modifier x Gremio's damage growth multiplier ("..tostring(STAT_MULTIPLIERS.Damage)..")"..tostring((player.Damage - playerState.Damage) * STAT_MULTIPLIERS.Damage).."\n")
		Isaac.ConsoleOutput("New Damage "..tostring(playerState.Damage + (player.Damage - playerState.Damage) * STAT_MULTIPLIERS.Damage).."\n")
		player.Damage = playerState.Damage + (player.Damage - playerState.Damage) * STAT_MULTIPLIERS.Damage
	end
	local state = ensurePlayerState(player)
end)

mod:AddCallback(ModCallbacks.MC_PLAYER_INIT_PRE_LEVEL_INIT_STATS, function(_, player)
	Isaac.ConsoleOutput("MC_PLAYER_INIT_PRE_LEVEL_INIT_STATS\n")
	playerState.State = "Init"
end)

mod:AddCallback(ModCallbacks.MC_POST_PLAYER_INIT, function(_, player)
	Isaac.ConsoleOutput("MC_POST_PLAYER_INIT\n")
	playerState.State = "FinishedInit"
end)

-- Reset per-run tracking when starting or continuing a run
mod:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, function(_, isContinued)
	Isaac.ConsoleOutput("MC_POST_GAME_STARTED\n")
    local player = Isaac.GetPlayer()
	playerState.Damage = player.Damage
end)