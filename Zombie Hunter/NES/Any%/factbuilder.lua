addrs = {
    Start = 0x0,
    OldUnderpass = 0x1,       -- Stage 2
    TunnelofIce = 0x2,        -- Stage 2
    CorridorofDisorder = 0x3, -- Stage 3
    PathoftheCrystal = 0x4,   -- Stage 3
    Ruins = 0x5,              -- Stage 4
    UndergroundStream = 0x6,  -- Stage 4
    L_Graves = 0x7,           -- Stage 5
    R_Graves = 0x8,           -- Stage 6
    RoomofMagma = 0x9,        -- Stage 7
    ForkBoss = 0xA,           -- Forks/Boss rooms
    Normal = 0x0,             -- Game A
    Hard = 0x1,               -- Game B
    NormalEnd = 0x4,
}

-- Alternate paths lead to the same split. Fork and boss rooms don't
-- change progress, even if the player returns to a previous room.
local levels = {
    [addrs.Start] = 1,
    [addrs.OldUnderpass] = 2, [addrs.TunnelofIce] = 2,
    [addrs.CorridorofDisorder] = 3, [addrs.PathoftheCrystal] = 3,
    [addrs.Ruins] = 4, [addrs.UndergroundStream] = 4,
    [addrs.L_Graves] = 5,
    [addrs.R_Graves] = 6,
    [addrs.RoomofMagma] = 7,
}

state = { started = false, level = 0, mode = 0 }
local initialized = false
local atStart = false

function onTick()
    -- FactFinder calls onTick once with zero defaults before publishing RAM.
    if not initialized then
        initialized = true
        return
    end
    state.mode = mode
    local wasAtStart = atStart
    atStart = stage == addrs.Start and (mode == addrs.Normal or mode == addrs.Hard)
    if mode == addrs.NormalEnd then
        if state.started then
            state.started = false
            split()
        end
        return
    end
    if atStart and not wasAtStart then
        if state.started and state.level > 1 then
            reset()
            state.started = false
            state.level = 0
        elseif not state.started then
            state.started = true
            state.level = 1
            split()
        end
        return
    end

    local level = levels[stage]
    if state.started and level and level > state.level then
        state.level = level
        split()
    end
end
