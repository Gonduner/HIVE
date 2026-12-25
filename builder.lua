-- HIVE BUILDER
-- Release 3.0.0: builds a small black industrial HIVE relay shelter and then stands by.

local C = require("hive_config")
local H = require("hive_common")

local queenId = tonumber((...))
local role = "BUILDER"

if not queenId then
    printError("Queen ID missing. Start this file through drone.lua.")
    return
end

if not H.openNetwork() then
    printError("No modem available.")
    return
end

local function heartbeat(task)
    H.sendHeartbeat(queenId, role, task)
    H.processMessages(queenId)
end

local function safeToBuild()
    local command = H.processMessages(queenId)
    if command == "STOP" or command == "ROLE_CHANGED" then
        return false, "QUEEN_STOPPED_OR_ROLE_CHANGED"
    end
    if not H.checkQueenLease() then return false, "QUEEN_LINK_LOST" end
    local clear, reason = H.ownerClearance()
    if not clear then return false, "OWNER_SAFETY_HOLD: " .. tostring(reason) end
    return true
end

local function directionClear(turns)
    for _ = 1, turns do turtle.turnRight() end
    local blocked = turtle.detect()
    for _ = 1, turns do turtle.turnLeft() end
    return not blocked
end

local function placeDirection(turns)
    local permitted, permitReason = safeToBuild()
    if not permitted then return false, permitReason end

    for _ = 1, turns do turtle.turnRight() end
    local ok, reason = H.placeBuildBlock()
    for _ = 1, turns do turtle.turnLeft() end

    return ok, reason
end

local function buildNode()
    if not safeToBuild() then return false, "QUEEN_STOPPED" end

    local fuel = turtle.getFuelLevel()
    if fuel ~= "unlimited" and fuel < 5 then
        H.report(queenId, "BUILDER_NEEDS_FUEL", { fuel = fuel, required = 5 })
        return false, "Need at least 5 fuel for building movements."
    end

    if H.countBuildBlocks() < 7 then
        H.report(queenId, "BUILDER_NEEDS_BLOCKS", {
            available = H.countBuildBlocks(),
            required = 7
        })
        return false, "Load at least 7 approved dark building blocks."
    end

    if not turtle.detect() and
        directionClear(1) and directionClear(2) and directionClear(3) and
        not turtle.detectUp() then
        -- Build site is open.
    else
        return false, "Build site obstructed. Front, left, back, right and roof must be clear."
    end

    if not safeToBuild() then return false, "QUEEN_STOPPED" end
    if not turtle.up() then return false, "Cannot move up to inspect upper level." end

    local upperClear = directionClear(0) and directionClear(1)
        and directionClear(2) and directionClear(3) and not turtle.detectUp()

    turtle.down()

    if not upperClear then
        return false, "Upper build space obstructed; nothing was placed."
    end

    local results = {}

    -- Lower walls: left, back, right. The entrance stays open.
    for _, turns in ipairs({ 3, 2, 1 }) do
        if not safeToBuild() then return false, "QUEEN_STOPPED" end
        local placed, reason = placeDirection(turns)
        if not placed then
            return false, "Lower wall placement failed: " .. tostring(reason)
        end
        results[#results + 1] = true
    end

    if not safeToBuild() then return false, "QUEEN_STOPPED" end
    if not turtle.up() then return false, "Could not reach upper building level." end

    -- Upper walls: left, back, right. The front stays open and two blocks high.
    for _, turns in ipairs({ 3, 2, 1 }) do
        local permitted, permitReason = safeToBuild()
        if not permitted then return false, permitReason end
        local placed, reason = placeDirection(turns)
        if not placed then
            turtle.down()
            return false, "Upper wall placement failed: " .. tostring(reason)
        end
        results[#results + 1] = true
    end

    if not safeToBuild() then
        turtle.down()
        return false, "QUEEN_STOPPED"
    end

    local roofPlaced, roofReason = H.placeBuildBlock("up")
    turtle.down()

    if not roofPlaced then
        return false, "Roof placement failed: " .. tostring(roofReason)
    end

    if not safeToBuild() then
        H.report(queenId, "BUILD_PAUSED", {
            structure = "HIVE_BLACK_RELAY_NODE",
            reason = "QUEEN_STOPPED_AFTER_ROOF"
        })
        return false, "Roof placed; builder paused by Queen before exiting."
    end

    local exited, exitReason = turtle.forward()
    if not exited then
        H.report(queenId, "BUILDER_EXIT_BLOCKED", { reason = tostring(exitReason) })
    end

    H.report(queenId, "BUILD_COMPLETE", {
        structure = "HIVE_BLACK_RELAY_NODE",
        blocksPlaced = 7,
        exited = exited
    })

    return true, "HIVE relay node built: 7 blocks."
end

term.clear()
term.setCursorPos(1, 1)
print("HIVE BUILDER 3.0 ONLINE")
print("Style: black industrial / techno-organic")
print("Requires 7 approved dark blocks and an open build site.")

local built, result = buildNode()
print(result)

local retryCountdown = C.builder.retry_interval

while true do
    heartbeat(built and "RELAY_NODE_COMPLETE / STANDBY" or "WAITING_FOR_BUILD_SITE_OR_BLOCKS")

    local command = H.processMessages(queenId)
    if command == "STOP" then
        H.report(queenId, "GOODBYE", { role = role })
        print("Builder entered safe hold.")
        return
    elseif command == "ROLE_CHANGED" then
        H.report(queenId, "GOODBYE", { role = role })
        print("Builder role changed.")
        return
    end

    if not H.checkQueenLease() then
        printError("Queen link lost. Builder stopping in place.")
        return
    end

    sleep(1)

    if not built then
        retryCountdown = retryCountdown - 1
        if retryCountdown <= 0 then
            built, result = buildNode()
            print(result)
            retryCountdown = C.builder.retry_interval
        end
    end
end
