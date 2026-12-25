-- HIVE BUILDER
-- Builds one compact three-sided, two-block-high shelter with a roof.
-- Requires 8 approved building blocks and a clear build site.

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

local nextHeartbeat = 0
local function heartbeat(task)
    if os.clock() >= nextHeartbeat then
        H.sendHeartbeat(queenId, role, task)
        nextHeartbeat = os.clock() + C.heartbeat_interval
    end
end

local function containerSupply()
    -- Supply chest may be beside the Builder on its left.
    turtle.turnLeft()
    local exists, block = turtle.inspect()
    if exists and block and H.isContainer(block.name) then
        for _ = 1, 4 do
            if H.countBuildBlocks() >= 8 then break end
            local empty = H.findEmptySlot()
            if not empty then break end
            turtle.select(empty)
            if not turtle.suck(16) then break end
        end
    end
    turtle.turnRight()
end

local function clearDirectionsAtCurrentHeight()
    for direction = 1, 3 do
        turtle.turnRight()
        local blocked = turtle.detect()
        turtle.turnLeft()
        if blocked then return false end
    end
    return true
end

local function placeDirection(turns)
    for _ = 1, turns do turtle.turnRight() end
    local ok, reason = H.placeBuildBlock()
    for _ = 1, turns do turtle.turnLeft() end
    return ok, reason
end

local function buildShelter()
    containerSupply()

    if H.countBuildBlocks() < 8 then
        H.report(queenId, "BUILDER_NEEDS_BLOCKS", {
            available = H.countBuildBlocks(),
            required = 8
        })
        return false, "Need 8 approved building blocks."
    end

    -- Check lower-level wall positions before placing anything.
    if not clearDirectionsAtCurrentHeight() then
        return false, "Build site obstructed at ground level."
    end

    if turtle.detectUp() then
        return false, "Ceiling obstructed; move to an open build site."
    end

    if not turtle.up() then
        return false, "Cannot move up to inspect/build the upper level."
    end

    -- Check all four upper wall positions and roof position.
    local upperClear = clearDirectionsAtCurrentHeight()
    if upperClear then
        turtle.turnRight()
        local backBlocked = turtle.detect()
        turtle.turnLeft()
        upperClear = not backBlocked and not turtle.detectUp()
    end

    turtle.down()

    if not upperClear then
        return false, "Upper build space obstructed; nothing was placed."
    end

    -- Lower walls: left, back, right. The front remains an entrance.
    local lowerResults = {
        placeDirection(3),
        placeDirection(2),
        placeDirection(1)
    }

    if not turtle.up() then
        return false, "Could not reach upper building level."
    end

    -- Upper ring: all four sides, followed by a roof block.
    local upperResults = {
        placeDirection(0),
        placeDirection(1),
        placeDirection(2),
        placeDirection(3)
    }

    local roofPlaced = H.placeBuildBlock("up")
    turtle.down()

    local placed = 0
    for _, result in ipairs(lowerResults) do
        if result then placed = placed + 1 end
    end
    for _, result in ipairs(upperResults) do
        if result then placed = placed + 1 end
    end
    if roofPlaced then placed = placed + 1 end

    -- Leave through the one-block-high entrance.
    local exited = turtle.forward()

    H.report(queenId, "BUILD_COMPLETE", {
        structure = "HIVE_STARTER_SHELTER",
        blocksPlaced = placed,
        exited = exited
    })

    return true, "Shelter placed: " .. tostring(placed) .. " blocks."
end

term.clear()
term.setCursorPos(1, 1)
print("HIVE BUILDER ONLINE")

local ok, result = buildShelter()
print(result)

while true do
    heartbeat(ok and "SHELTER_COMPLETE / STANDBY" or "WAITING_FOR_BUILD_SITE_OR_BLOCKS")

    local sender, message = rednet.receive(C.protocol, 1)
    if sender == queenId and type(message) == "table"
        and message.version == C.version and message.type == "HIVE_STOP" then
        H.report(queenId, "GOODBYE", {})
        print("Builder stopped by Queen.")
        return
    end
end
