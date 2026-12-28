state = {
    started = false,
    currentLevel = "",
    playerCount = 0,
    playerHP = 0,
    playerMana = 0,
    playerDeaths = 0,
    gameHUDBossHP = 0,
    endMenuHeader = "",
}

-- Each route transition can trigger only once per change of floor.
local route = {
    ["1"] = { ["3"] = true },
    ["3"] = { boss_1 = true },
    boss_1 = { ["4"] = true },
    ["4"] = { ["6"] = true, boss_2 = true },
    ["5"] = { ["4"] = true },
    boss_2 = { ["7"] = true },
    ["7"] = { ["8"] = true },
    ["8"] = { ["9"] = true },
    ["9"] = { boss_3 = true },
    boss_3 = { ["10"] = true },
    ["10"] = { ["11"] = true },
    ["11"] = { ["12"] = true, boss_4 = true },
    ["12"] = { ["11"] = true },
}

local function countPlayers(a, b, c, d)
    return (a and 1 or 0) + (b and 1 or 0) + (c and 1 or 0) + (d and 1 or 0)
end

local potions = { [0] = "None", "Immortality", "Rejuvenation", "Damage" }

local function switchCount(objects)
    local active, total = 0, 0
    for value in objects:gmatch("=(%w+)") do
        total = total + 1
        if value == "activate" or value == "pressed" then active = active + 1 end
    end
    return active, total
end

local function updateInventory()
    state.money = money
    state.lives = usesSharedLives and sharedLives or personalLives
    if infiniteLives then
        state.lives = "Infinite"
    elseif noLives then
        state.lives = 0
    end
    state.bronzeKeys = bronzeKeys
    state.silverKeys = silverKeys
    state.goldKeys = goldKeys
    state.currentPotion = potions[currentPotion] or "Unknown"
    state.vendorCoins = vendorCoins
    state.classUpgradeCount = classUpgradeCount
    state.classUpgrades = classUpgrades
end

local function updateSwitches()
    state.wallSwitches, state.wallSwitchTotal = switchCount(wallSwitches)
    state.floorSwitches, state.floorSwitchTotal = switchCount(floorSwitches)
    state.bossLockButtons, state.bossLockButtonTotal = switchCount(bossLockButtons)

    -- A floor may contain only one seal. The small indicators by the door
    -- reflect seals from other floors, including when resuming a saved game.
    local known, unlocked = 0, 0
    for i, objects in ipairs({bossLock1, bossLock2, bossLock3}) do
        local status = "Unknown"
        if objects ~= "" then
            known = known + 1
            if objects:find("=activate", 1, true) then
                unlocked = unlocked + 1
                status = "Unlocked"
            else
                status = "Locked"
            end
        end
        state["bossLock" .. i] = status
    end
    if bossDoorButton ~= "" then
        state.bossDoorLocked = bossDoorButton:find("=disabled", 1, true) ~= nil
    elseif known == 3 then
        state.bossDoorLocked = unlocked < 3
    elseif known > unlocked then
        state.bossDoorLocked = true
    else
        state.bossDoorLocked = "Unknown"
    end
end

-- The same seal can appear on its own floor and as a small door indicator.
-- Remember openings for the act, but only arm a split on the current floor.
local openedByAct = {}
local lockedOnFloor = {}

local function checkBossLocks()
    if currentLevel ~= currentLevel_last then lockedOnFloor = {} end
    local floor = tonumber(currentLevel)
    if not floor or floor < 1 or floor > 12 then return end

    local act = math.ceil(floor / 3)
    openedByAct[act] = openedByAct[act] or {}
    local opened = openedByAct[act]
    for i = 1, 3 do
        local status = state["bossLock" .. i]
        if status == "Locked" then
            lockedOnFloor[i] = true
        elseif status == "Unlocked" and not opened[i] then
            opened[i] = true
            if lockedOnFloor[i] then split() end
        end
    end
end

function onTick()
    local previous = countPlayers(player1_last, player2_last, player3_last, player4_last)
    state.playerCount = countPlayers(player1, player2, player3, player4)
    state.currentLevel = currentLevel
    state.playerHP = playerHP
    state.playerMana = playerMana
    state.playerDeaths = playerDeaths
    state.endMenuHeader = endMenuHeader
    updateInventory()
    updateSwitches()

    -- The HUD clears bossHP after drawing. Ignore those between-frame zeros.
    local dragonKilled = currentLevel == "boss_4" and currentLevel_last == currentLevel
        and showBossHP and state.gameHUDBossHP > 0 and bossHP == 0
    if currentLevel ~= currentLevel_last or state.playerCount == 0 then
        state.gameHUDBossHP = 0
    end
    if showBossHP then state.gameHUDBossHP = bossHP end

    if state.playerCount == 0 then
        if state.started and previous > 0 then
            state.started = false
            reset()
        end
        return
    end
    if previous == 0 then
        openedByAct, lockedOnFloor = {}, {}
        state.started = true
        split()
    end
    if not state.started then return end

    checkBossLocks()
    if previous == 0 then return end

    local destinations = route[currentLevel_last]
    local victory = currentLevel == "boss_4"
        and endMenuHeader == "e.win-congrats" and endMenuHeader_last ~= endMenuHeader
    local died = player1 and playerHP_last > 0 and playerHP <= 0

    if (destinations and destinations[currentLevel]) or dragonKilled or died or victory then
        split()
    end
end
