state = {
    started    = false,
    espers     = 0,
    characters = 0,
    go_mode    = false,
    kefka_dead = false,
}

function onTick()
    state.characters = characters
    state.espers = espers

    if not state.started then
        -- The first real sample may already be on the starting map.
        if mapid == 36 and (not state.kefka_dead or mapid_last ~= 36) then
            state.started = true
            state.go_mode = false
            state.kefka_dead = false
            split()
        end
        return
    end

    if battleidx == 514 and sfx == 227 and (battleidx_last ~= 514 or sfx_last ~= 227) then
        state.kefka_dead = true
        state.started = false
        split()
    elseif not state.go_mode and characters >= 6 and espers >= 9 then
        state.go_mode = true
        split()
    end
end
