-- HIVE WORKER
-- Release 3.0.0: patrol, convert enemy biomass into black HIVE matter, and recover to dock.
-- BIOMASS mode only converts whitelisted infection blocks.
-- WORLD mode additionally converts explicitly configured natural terrain.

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

local stats = H.loadTable("worker_stats.txt", {
    converted = 0,
    vegetationCleared = 0,
    width = C.worker.width,
    rows = C.worker.rows,
    cycles = 0
})

stats.converted = stats.converted or 0
stats.vegetationCleared = stats.vegetationCleared or 0
stats.width = math.max(C.worker.width, tonumber(stats.width) or C.worker.width)
stats.rows = math.max(C.worker.rows, tonumber(stats.rows) or C.worker.rows)
stats.cycles = stats.cycles or 0

local path = {}
local convertedThisRun = 0
local vegetationThisRun = 0
local nextHeartbeat = 0
local stopRequested = false
local currentTask = "STARTING"
local cycleReason = "STARTING"

local function showStatus(extra)
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()
    term.setCursorPos(1, 1)

    print("========== HIVE WORKER ==========")
    print("Release: " .. C.release)
    print("ID: " .. tostring(os.getComputerID()))
    print("Queen: " .. tostring(queenId))
    print("Task: " .. currentTask)
    print("Mode: " .. H.getMode())
    print("Sector: " .. tostring(stats.width) .. " x " .. tostring(stats.rows))
    print("Converted this run: " .. tostring(convertedThisRun))
    print("Total converted: " .. tostring(stats.converted))
    print("Vegetation cleared: " ..
        tostring(stats.vegetationCleared + vegetationThisRun))
    print("Fuel: " .. tostring(turtle.getFuelLevel()))
    print("Salvage slots: " .. tostring(H.countSalvageSlots()))
    if extra then print(extra) end
end

local function heartbeat(task)
    currentTask = task
    if os.clock() >= nextHeartbeat then
        H.sendHeartbeat(queenId, role, task)
        nextHeartbeat = os.clock() + C.heartbeat_interval
    end
end

local function processQueen()
    local command = H.processMessages(queenId)

    if command == "STOP" then
        stopRequested = true
        cycleReason = "QUEEN_EMERGENCY_STOP"
    elseif command == "ROLE_CHANGED" then
        stopRequested = true
        cycleReason = "ROLE_CHANGED"
    end

    return command
end

local function service(task)
    heartbeat(task)
    processQueen()

    if stopRequested then return false end

    if not H.checkQueenLease() then
        stopRequested = true
        cycleReason = "QUEEN_HEARTBEAT_LOST"
        H.report(queenId, "QUEEN_LINK_LOST", {})
        return false
    end

    return true
end

local function turnLeft()
    turtle.turnLeft()
    path[#path + 1] = "L"
end

local function turnRight()
    turtle.turnRight()
    path[#path + 1] = "R"
end

local function convertCurrentCell()
    local ok, converted = H.convertCurrentCell(queenId)
    if not ok then return false, converted end

    convertedThisRun = convertedThisRun + (tonumber(converted) or 0)
    return true
end

local function moveForward(row, column, width, rows)
    local task = "PATROL " .. tostring(row) .. "/" .. tostring(rows) ..
        " CELL " .. tostring(column) .. "/" .. tostring(width)

    if not service(task) then return false, cycleReason end

    if H.countSalvageSlots() >= C.worker.max_salvage_slots then
        return false, "INVENTORY_NEAR_FULL"
    end

    local fuel = turtle.getFuelLevel()
    if fuel ~= "unlimited" and fuel <= C.worker.reserve_fuel then
        return false, "LOW_FUEL"
    end

    local cellOK, cellReason = convertCurrentCell()
    if not cellOK then
        H.report(queenId, "WORKER_BLOCKED", { block = cellReason, surface = "CURRENT_CELL" })
        return false, "BLOCKED: " .. tostring(cellReason)
    end

    local clear, convertedBlock, clearedPlant = H.clearOrConvertFront(queenId)

    if not clear then
        H.report(queenId, "WORKER_BLOCKED", {
            block = convertedBlock,
            surface = "FRONT"
        })
        return false, "BLOCKED: " .. tostring(convertedBlock)
    end

    if convertedBlock then convertedThisRun = convertedThisRun + 1 end
    if clearedPlant then vegetationThisRun = vegetationThisRun + 1 end

    local moved, reason = turtle.forward()
    if not moved then
        return false, "MOVE_FAILED: " .. tostring(reason)
    end

    path[#path + 1] = "F"
    showStatus("Patrol row " .. tostring(row) .. ", cell " .. tostring(column))
    return true
end

local function returnHome()
    heartbeat("RETURNING_TO_BASE")
    showStatus("Retracing recorded route.")

    for i = #path, 1, -1 do
        local action = path[i]

        if action == "F" then
            local ok, reason = turtle.back()
            if not ok then
                H.report(queenId, "RETURN_FAILED", { reason = tostring(reason) })
                showStatus("RETURN FAILED: " .. tostring(reason))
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

local function requiredFuel(width, rows)
    local outwardMoves = rows * (width - 1) + (rows - 1)
    return math.max(C.worker.minimum_start_fuel,
        outwardMoves * 2 + C.worker.reserve_fuel)
end

local function waitForFuel(target)
    while not stopRequested do
        H.sendHeartbeat(queenId, role, "WAITING_FOR_FUEL")
        processQueen()

        if stopRequested then return false end

        H.refuelFromInventory(target)
        H.refuelFromRearChest(target)

        local fuel = turtle.getFuelLevel()
        if fuel == "unlimited" or fuel >= target then return true end

        H.report(queenId, "NEED_FUEL", {
            fuel = fuel,
            required = target
        })

        showStatus("Waiting for fuel in the rear chest. Need " .. tostring(target))
        sleep(5)
    end

    return false
end

local function dockAndUnload()
    heartbeat("DOCKING / UNLOADING")
    local deposited, outputStatus = H.depositToLeftChest()

    if outputStatus == "NO_OUTPUT_CHEST" then
        H.report(queenId, "OUTPUT_CHEST_MISSING", { itemsDeposited = deposited })
    elseif outputStatus == "CHEST_FULL_OR_ITEMS_REMAIN" then
        H.report(queenId, "OUTPUT_CHEST_FULL", { itemsDeposited = deposited })
    else
        H.report(queenId, "OUTPUT_UNLOADED", { itemsDeposited = deposited })
    end

    H.refuelFromRearChest(C.worker.minimum_start_fuel)
    showStatus("Docked. Deposited " .. tostring(deposited) ..
        " items. Output: " .. tostring(outputStatus))
end

local function sweepSector(width, rows)
    path = {}
    convertedThisRun = 0
    vegetationThisRun = 0
    cycleReason = "SECTOR_COMPLETE"

    local completed = true

    heartbeat("EXPANDING_" .. tostring(width) .. "x" .. tostring(rows))
    showStatus("Starting new patrol sector.")

    for row = 1, rows do
        for column = 1, width - 1 do
            local ok, reason = moveForward(row, column, width, rows)
            if not ok then
                completed = false
                cycleReason = reason
                break
            end
        end

        if not completed then break end

        if row < rows then
            if row % 2 == 1 then turnRight() else turnLeft() end

            local ok, reason = moveForward(row + 1, 0, width, rows)
            if not ok then
                completed = false
                cycleReason = reason
                break
            end

            if row % 2 == 1 then turnRight() else turnLeft() end
        end
    end

    -- Convert the last tile in the rectangle before returning.
    if completed then
        local cellOK, cellReason = convertCurrentCell()
        if not cellOK then
            completed = false
            cycleReason = "BLOCKED: " .. tostring(cellReason)
        end
    end

    local returned = returnHome()

    if returned then
        dockAndUnload()
    else
        H.report(queenId, "WORKER_STRANDED", {})
        showStatus("EMERGENCY: cannot return. Turtle halted.")
        stopRequested = true
    end

    stats.converted = stats.converted + convertedThisRun
    stats.vegetationCleared = stats.vegetationCleared + vegetationThisRun
    stats.cycles = stats.cycles + 1

    -- Grow only after a completed or inventory-limited route.
    if returned and (completed or cycleReason == "INVENTORY_NEAR_FULL") then
        stats.width = math.min(C.worker.max_width, width + C.worker.growth_step)
        stats.rows = math.min(C.worker.max_rows, rows + C.worker.growth_step)
    end

    H.saveTable("worker_stats.txt", stats)

    H.report(queenId, "WORKER_CYCLE", {
        convertedThisRun = convertedThisRun,
        vegetationCleared = vegetationThisRun,
        totalConverted = stats.converted,
        width = width,
        rows = rows,
        nextWidth = stats.width,
        nextRows = stats.rows,
        completed = completed,
        reason = cycleReason,
        returned = returned,
        mode = H.getMode()
    })

    showStatus("Cycle ended: " .. tostring(cycleReason))
    return returned
end

term.clear()
term.setCursorPos(1, 1)
print("HIVE WORKER 3.0 ONLINE")
print("Converts biomass into black HIVE blocks.")
print("WORLD mode also converts configured natural terrain.")
print("Low approved vegetation is cleared as an obstacle.")
print("Output chest: directly LEFT at the starting dock.")
print("Fuel chest: directly BEHIND the starting dock.")
print("Carry a stack of black concrete / blackstone for conversion.")
sleep(2)

-- Initial heartbeat establishes the Queen lease before any block is changed.
H.sendHeartbeat(queenId, role, "BOOT")
sleep(0.2)
H.processMessages(queenId)

while not stopRequested do
    local width = stats.width
    local rows = stats.rows
    local fuelTarget = requiredFuel(width, rows)

    if waitForFuel(fuelTarget) then
        sweepSector(width, rows)
    end

    if not stopRequested then
        heartbeat("DOCKED / WAITING")
        showStatus("Waiting " .. tostring(C.worker.cycle_delay) ..
            " seconds before next sector.")
        local remaining = C.worker.cycle_delay
        while remaining > 0 and not stopRequested do
            processQueen()
            sleep(1)
            remaining = remaining - 1
        end
    end
end

H.report(queenId, "GOODBYE", { reason = cycleReason })
print("HIVE WORKER STOPPED: " .. tostring(cycleReason))
