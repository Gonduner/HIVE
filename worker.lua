-- HIVE WORKER
-- Bounded 6x4 patrol. Removes only configured Spore/sculk/mycelium blocks.
-- Returns to its starting point before docking and repeating.

local C = require("hive_config")
local H = require("hive_common")

local queenId = tonumber((...))
local role = "WORKER"

if not queenId then
    printError("Queen ID missing. Start this file through drone.lua.")
    return
end

if not H.openNetwork() then
    printError("No modem available.")
    return
end

local path = {}
local purgedThisRun = 0
local totalPurged = H.loadTable("worker_stats.txt", { purged = 0 }).purged or 0
local nextHeartbeat = 0
local paused = false
local stopRequested = false

local function heartbeat(task)
    if os.clock() >= nextHeartbeat then
        H.sendHeartbeat(queenId, role, task)
        nextHeartbeat = os.clock() + C.heartbeat_interval
    end
end

local function checkCommands()
    local command = H.pollQueen(queenId)
    if command == "STOP" then stopRequested = true end
    if command == "PAUSE" then paused = true end
    if command == "RESUME" then paused = false end
end

local function service(task)
    heartbeat(task)
    checkCommands()
    while paused and not stopRequested do
        heartbeat("PAUSED")
        checkCommands()
        sleep(1)
    end
    return not stopRequested
end

local function turnLeft()
    turtle.turnLeft()
    path[#path + 1] = "L"
end

local function turnRight()
    turtle.turnRight()
    path[#path + 1] = "R"
end

local function moveForward()
    if not service("PURGING") then return false, "STOPPED" end

    local fuel = turtle.getFuelLevel()
    if fuel ~= "unlimited" and fuel <= C.worker.reserve_fuel then
        return false, "LOW_FUEL"
    end

    local clear, blockedBy = H.clearFront(queenId)
    if not clear then
        H.report(queenId, "WORKER_BLOCKED", { block = blockedBy })
        return false, "BLOCKED: " .. tostring(blockedBy)
    end

    local ok, reason = turtle.forward()
    if not ok then
        return false, "MOVE_FAILED: " .. tostring(reason)
    end

    path[#path + 1] = "F"
    return true
end

local function returnHome()
    H.sendHeartbeat(queenId, role, "RETURNING_TO_BASE")

    for i = #path, 1, -1 do
        local action = path[i]

        if action == "F" then
            local ok, reason = turtle.back()
            if not ok then
                H.report(queenId, "RETURN_FAILED", { reason = tostring(reason) })
                return false
            end
        elseif action == "L" then
            turtle.turnRight()
        elseif action == "R" then
            turtle.turnLeft()
        end
    end

    path = {}
    return true
end

local function waitForFuel()
    while not stopRequested do
        H.refuelFromInventory(C.worker.minimum_start_fuel)
        H.refuelFromRearChest(C.worker.minimum_start_fuel)

        local fuel = turtle.getFuelLevel()
        if fuel == "unlimited" or fuel >= C.worker.minimum_start_fuel then
            return true
        end

        H.sendHeartbeat(queenId, role, "WAITING_FOR_FUEL")
        H.report(queenId, "NEED_FUEL", { fuel = fuel })
        checkCommands()
        sleep(5)
    end

    return false
end

local function sweepSector()
    path = {}
    purgedThisRun = 0
    local completed = true
    local reason = "SECTOR_COMPLETE"

    H.sendHeartbeat(queenId, role, "EXPANDING_SECTOR")

    for row = 1, C.worker.rows do
        for column = 1, C.worker.width - 1 do
            local ok, why = moveForward()
            if not ok then
                completed = false
                reason = why
                break
            end
        end

        if not completed then break end

        if row < C.worker.rows then
            if row % 2 == 1 then
                turnRight()
            else
                turnLeft()
            end

            local ok, why = moveForward()
            if not ok then
                completed = false
                reason = why
                break
            end

            if row % 2 == 1 then
                turnRight()
            else
                turnLeft()
            end
        end
    end

    local returned = returnHome()

    if returned then
        H.depositToLeftChest()
        H.refuelFromRearChest(C.worker.minimum_start_fuel)
    else
        H.report(queenId, "WORKER_STRANDED", {})
    end

    totalPurged = totalPurged + purgedThisRun
    H.saveTable("worker_stats.txt", { purged = totalPurged })

    H.report(queenId, "WORKER_CYCLE", {
        purgedThisRun = purgedThisRun,
        totalPurged = totalPurged,
        completed = completed,
        reason = reason,
        returned = returned
    })

    return returned
end

term.clear()
term.setCursorPos(1, 1)
print("HIVE WORKER ONLINE")
print("Sector: " .. C.worker.width .. " x " .. C.worker.rows)
print("Purging: configured Spore / sculk targets only")
print("Protected: ordinary blocks, ores, containers, unknown blocks")

while not stopRequested do
    if waitForFuel() then
        sweepSector()
    end

    if not stopRequested then
        H.sendHeartbeat(queenId, role, "DOCKED / WAITING")
        sleep(C.worker.cycle_delay)
    end
end

H.report(queenId, "GOODBYE", {})
print("HIVE WORKER STOPPED.")
