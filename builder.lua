-- HIVE BUILDER
-- Builds one compact starter shelter: three lower walls, three upper walls, and a roof.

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

local function directionClear(turns)
    for _ = 1, turns do turtle.turnRight() end
    local blocked = turtle.detect()
    for _ = 1, turns do turtle.turnLeft() end
    return not blocked
end

local function placeDirection(turns)
    for _ = 1, turns do turtle.turnRight() end
    local ok, reason = H.placeBuildBlock()
    for _ = 1, turns do turtle.turnLeft() end
    return ok, reason
end

local function buildShelter()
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
        return false, "Load at least 7 approved building blocks into this turtle."
    end

    -- The front is the entrance. Check all four lower directions before building.
    if turtle.detect() then
        return false, "Entrance obstructed at ground level."
    end
    if not directionClear(1) or not directionClear(2) or not directionClear(3) then
        return false, "Build site obstructed at ground level."
    end

    if turtle.detectUp() then
        return false, "Ceiling obstructed; move to an open build site."
    end

    if not turtle.up() then
        return false, "Cannot move up to inspect the upper level."
    end

    -- Check all four upper directions and the roof position; leave the front open.
    local upperClear = directionClear(0) and directionClear(1)
        and directionClear(2) and directionClear(3) and not turtle.detectUp()

    turtle.down()

    if not upperClear then
        return false, "Upper build space obstructed; nothing was placed."
    end

    -- Lower walls: left, back, right.
    local lowerA = placeDirection(3)
    local lowerB = placeDirection(2)
    local lowerC = placeDirection(1)

    if not turtle.up() then
        return false, "Could not reach upper building level."
    end

    -- Upper walls: left, back, right. The front remains a two-block-high entrance.
    local upperA = placeDirection(3)
    local upperB = placeDirection(2)
    local upperC = placeDirection(1)
    local roofPlaced = H.placeBuildBlock("up")

    turtle.down()

    local placed = 0
    for _, result in ipairs({lowerA, lowerB, lowerC, upperA, upperB, upperC, roofPlaced}) do
        if result then placed = placed + 1 end
    end

    local exited = turtle.forward()

    H.report(queenId, "BUILD_COMPLETE", {
        structure = "HIVE_STARTER_SHELTER",
        blocksPlaced = placed,
        exited = exited
    })

    return true, "Starter shelter placed: " .. tostring(placed) .. " blocks."
end

term.clear()
term.setCursorPos(1, 1)
print("HIVE BUILDER ONLINE")

local ok, result = buildShelter()
print(result)

while true do
    H.sendHeartbeat(queenId, role, ok and "SHELTER_COMPLETE / STANDBY"
        or "WAITING_FOR_BUILD_SITE_OR_BLOCKS")

    local sender, message = rednet.receive(C.protocol, 1)
    if sender == queenId and type(message) == "table"
        and message.version == C.version and message.type == "HIVE_STOP" then
        H.report(queenId, "GOODBYE", {})
        print("Builder stopped by Queen.")
        return
    end
end
