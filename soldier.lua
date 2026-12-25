-- HIVE SOLDIER / SENTINEL
-- Release 3.0.0: detects Queen-reported hostile players and raises an alert.
-- Physical PvP attacks are intentionally disabled: CC:Tweaked turtles cannot verify
-- the identity of the entity directly in front of them before turtle.attack().
-- A later combat release needs GPS navigation and a locally verified safe target.

local C = require("hive_config")
local H = require("hive_common")

local queenId = tonumber((...))
local role = "SOLDIER"

if not queenId then
    printError("Queen ID missing. Start this file through drone.lua.")
    return
end

if not H.openNetwork() then
    printError("No modem available.")
    return
end

local lastThreats = {}
local infectionMode = "BIOMASS"
local raidActive = false
local ownerConfigured = false
local ownerOnline = false
local lastQueenAck = os.clock()
local lastHeartbeat = 0

local function heartbeat(task)
    if os.clock() >= lastHeartbeat then
        H.sendHeartbeat(queenId, role, task)
        lastHeartbeat = os.clock() + C.heartbeat_interval
    end
end

local function threatKey(players)
    local names = {}
    for _, player in ipairs(players or {}) do
        names[#names + 1] = tostring(player.name or "UNKNOWN")
    end
    table.sort(names)
    return table.concat(names, ",")
end

local function alertSound()
    local ok, speaker = pcall(peripheral.find, "speaker")
    if not ok or not speaker then return end

    pcall(function()
        speaker.playSound("minecraft:block.note_block.pling", 1, 0.6)
    end)
end

local function show(status, players)
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()
    term.setCursorPos(1, 1)

    print("========== HIVE SENTINEL ==========")
    print("ID: " .. tostring(os.getComputerID()))
    print("Queen: " .. tostring(queenId))
    print("Owner whitelist: " .. (ownerConfigured and "CONFIGURED" or "NOT CONFIGURED"))
    print("Owner online: " .. (ownerOnline and "YES" or "NO / UNKNOWN"))
    print("Infection mode: " .. infectionMode)
    print("RAID escalation: " .. (raidActive and "ACTIVE" or "STANDBY"))
    print("Threat status: " .. status)
    print("-----------------------------------")

    if not ownerConfigured then
        print("No player can be classified as hostile yet.")
    elseif #players == 0 then
        print("No hostile players currently reported.")
    else
        for _, player in ipairs(players) do
            print("HOSTILE: " .. tostring(player.name or "UNKNOWN"))
            print("UUID: " .. tostring(player.uuid or "UNKNOWN"))
            print("DIM: " .. tostring(player.dimension or "UNKNOWN"))
        end
    end

    print("-----------------------------------")
    print("Combat: DISABLED (safe sentinel mode)")
    print("Awaiting Queen scan. Ctrl+T to stop.")
end

local function stopForQueen(reason)
    H.report(queenId, "GOODBYE", { role = role, reason = reason })
    print("Sentinel stopped: " .. tostring(reason))
end

show("INITIALISING", {})

while true do
    heartbeat("SENTINEL_MONITORING")

    local sender, message = rednet.receive(C.protocol, 2)

    if sender == queenId and type(message) == "table"
        and message.version == C.version
        and H.verifyMessage(message, sender) then

        if message.type == "ACK" then
            lastQueenAck = os.clock()
            if message.mode then
                H.setMode(message.mode)
                infectionMode = message.mode
            end
            if message.emergencyStop == true then
                show("EMERGENCY STOP LATCHED - SAFE HOLD", {})
                stopForQueen("EMERGENCY_SHUTDOWN_ACK")
                return
            end

        elseif message.type == "PLAYER_STATE" then
            lastQueenAck = os.clock()
            ownerConfigured = message.ownerConfigured == true
            ownerOnline = message.ownerOnline == true

            if message.scanOk ~= true then
                lastThreats = ""
                show("PLAYER DETECTOR UNAVAILABLE - THREAT SCAN UNKNOWN", {})
            else
                local players = message.hostilePlayers or {}
                local key = threatKey(players)

                if ownerConfigured and #players > 0 and key ~= lastThreats then
                H.report(queenId, "HOSTILE_PLAYER_ALERT", {
                    count = #players,
                    names = key
                })
                alertSound()
            end

                lastThreats = key
                show(ownerConfigured and (#players > 0 and "HOSTILE PLAYER DETECTED" or "AREA CLEAR")
                    or "OWNER NOT REGISTERED", players)
            end

        elseif message.type == "HIVE_MODE" then
            if type(message.mode) == "string" then
                infectionMode = message.mode
                raidActive = message.raidActive == true
                show("MODE UPDATE", lastThreats ~= "" and {{name=lastThreats}} or {})
            end

        elseif message.type == "HIVE_STOP" then
            stopForQueen("EMERGENCY_SHUTDOWN")
            return

        elseif message.type == "ROLE_UPDATE" then
            stopForQueen("ROLE_CHANGED")
            return

        elseif message.type == "HIVE_RESUME" then
            lastQueenAck = os.clock()
        end
    end

    if os.clock() - lastQueenAck > C.heartbeat_timeout then
        show("QUEEN LINK LOST - REMAINING STATIONARY", {})
    end
end
