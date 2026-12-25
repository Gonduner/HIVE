-- HIVE RAID STATE MACHINE
-- Pure state transitions for Queen-controlled escalation. No peripherals or turtle APIs.

local M = {}

function M.update(state, hostileCount, emergencyStop, defaultMode)
    hostileCount = math.max(0, tonumber(hostileCount) or 0)
    defaultMode = defaultMode or "BIOMASS"
    local changed = false

    if state.raidArmed and hostileCount > 0 and not emergencyStop then
        if not state.raidModeActive then
            state.preRaidMode = state.infectionMode or defaultMode
            state.raidModeActive = true
            changed = true
        end

        if state.infectionMode ~= "OVERDRIVE" then
            state.infectionMode = "OVERDRIVE"
            changed = true
        end
    elseif state.raidModeActive and hostileCount == 0 then
        state.raidModeActive = false
        state.infectionMode = state.preRaidMode or defaultMode
        state.preRaidMode = nil
        changed = true
    end

    return changed
end

function M.arm(state)
    state.raidArmed = true
end

function M.disarm(state, defaultMode)
    state.raidArmed = false

    if state.raidModeActive then
        state.raidModeActive = false
        state.infectionMode = state.preRaidMode or defaultMode or "BIOMASS"
        state.preRaidMode = nil
        return true
    end

    return false
end

return M
