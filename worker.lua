-- HIVE WORKER
-- Release 3.0.0: persistent spiral-sector patrol and black-block infection conversion.
-- Uses a saved sector index so it does not repeatedly sweep only the same rectangle.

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
    cycles = 0,
    nextSector = 0,
    visited = {},
    failed = {}
})

stats.converted = stats.converted or 0
stats.vegetationCleared = stats.vegetationCleared or 0
stats.cycles = stats.cycles or 0
stats.nextSector = math.max(0, tonumber(stats.nextSector) or 0)
stats.visited = stats.visited or {}
stats.failed = stats.failed or {}

local NAV_FILE = "worker_navigation.txt"
local navigationFileExists = fs.exists(NAV_FILE)
local savedNavigation = H.loadTable(NAV_FILE, nil)
local navigationFault = nil

if navigationFileExists and (type(savedNavigation) ~= "table"
    or savedNavigation.version ~= 1
    or type(savedNavigation.path) ~= "table") then
    navigationFault = "NAVIGATION_FILE_INVALID"
end

local path = type(savedNavigation) == "table"
    and type(savedNavigation.path) == "table"
    and savedNavigation.path or {}
local convertedThisRun = 0
local vegetationThisRun = 0
local nextHeartbeat = 0
local stopRequested = false
local currentTask = "STARTING"
local cycleReason = "STARTING"
local recoveryRequested = false

for _, action in ipairs(path) do
    if action ~= "F" and action ~= "L" and action ~= "R" then
        navigationFault = "NAVIGATION_FILE_INVALID"
        break
    end
end

local function saveNavigation()
    local ok = H.saveTable(NAV_FILE, {
        version = 1,
        path = path,
        sector = stats.nextSector,
        savedAt = os.clock()
    })

    if not ok then
        navigationFault = "NAVIGATION_SAVE_FAILED"
        stopRequested = true
        cycleReason = navigationFault
        H.report(queenId, "NAVIGATION_SAVE_FAILED", {
            remainingActions = #path,
            sector = stats.nextSector
        })
    end

    return ok
end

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
    print("Sector: " .. tostring(stats.nextSector))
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
    elseif command == "RECOVER" then
        recoveryRequested = true
    end

    return command
end

local function service(task)
    heartbeat(task)
    processQueen()

    if stopRequested then return false end
    if recoveryRequested then return false, "QUEEN_RECOVERY_REQUESTED" end

    if not H.checkQueenLease() then
        stopRequested = true
        cycleReason = "QUEEN_HEARTBEAT_LOST"
        H.report(queenId, "QUEEN_LINK_LOST", {})
        return false
    end

    return true
end

local lastOwnerHoldReason = nil

local function waitForOwnerClearance(extraRadius)
    if not C.owner_safety or not C.owner_safety.enabled then
        return true
    end

    while not stopRequested do
        processQueen()

        if stopRequested then return false end

        if not H.checkQueenLease() then
            stopRequested = true
            cycleReason = "QUEEN_HEARTBEAT_LOST"
            H.report(queenId, "QUEEN_LINK_LOST", {})
            return false
        end

        local safe, reason = H.ownerClearance(extraRadius)
        if safe then
            if lastOwnerHoldReason then
                H.report(queenId, "OWNER_CLEARANCE_RESTORED", {
                    previousReason = lastOwnerHoldReason
                })
                lastOwnerHoldReason = nil
            end
            return true
        end

        heartbeat("OWNER_SAFE_HOLD")
        showStatus("OWNER SAFETY HOLD: " .. tostring(reason))

        if reason ~= lastOwnerHoldReason then
            H.report(queenId, "OWNER_SAFE_HOLD", { reason = reason })
            lastOwnerHoldReason = reason
        end

        sleep(1)
    end

    return false
end

local function turnLeft()
    local ok, reason = turtle.turnLeft()
    if not ok then
        stopRequested = true
        cycleReason = "TURN_FAILED: " .. tostring(reason)
        return false
    end
    path[#path + 1] = "L"
    return saveNavigation()
end

local function turnRight()
    local ok, reason = turtle.turnRight()
    if not ok then
        stopRequested = true
        cycleReason = "TURN_FAILED: " .. tostring(reason)
        return false
    end
    path[#path + 1] = "R"
    return saveNavigation()
end

local function convertFace(side)
    if not waitForOwnerClearance() then
        return false, cycleReason or "OWNER_SAFETY_STOPPED"
    end

    local ok, block = H.convertSide(side, queenId)
    if not ok then return false, block end
    if block then convertedThisRun = convertedThisRun + 1 end
    return true
end

local function convertFlank(turnCount, firstTurn)
    if not waitForOwnerClearance() then return false, cycleReason end

    local turnIn = firstTurn == "L" and turnLeft or turnRight
    local turnOut = firstTurn == "L" and turnRight or turnLeft

    for _ = 1, turnCount do
        if not turnIn() then return false, cycleReason end
    end

    local ok, reason = convertFace("front")

    -- If the Queen ordered a stop, keep the current heading and journal intact.
    -- The later recovery routine will reverse the saved turns.
    if not ok and stopRequested then
        return false, reason or cycleReason
    end

    -- Restore the original heading even when the flank was not infected.
    for _ = 1, turnCount do
        if not turnOut() then return false, cycleReason end
    end

    return ok, reason
end

local function convertCurrentCell()
    local ok, reason = convertFace("down")
    if not ok then return false, reason end

    ok, reason = convertFace("up")
    if not ok then return false, reason end

    if H.getMode() == "OVERDRIVE" then
        -- Six-sided infection: floor/ceiling plus the four horizontal faces.
        -- The turn journal makes the flanking sweep reversible during return.
        ok, reason = convertFlank(1, "L")
        if not ok then return false, reason end

        ok, reason = convertFlank(1, "R")
        if not ok then return false, reason end

        ok, reason = convertFlank(2, "R")
        if not ok then return false, reason end
    end

    return true
end

local function moveForward(task)
    if not service(task) then return false, cycleReason end
    if not waitForOwnerClearance(C.owner_safety.move_buffer or 1) then
        return false, cycleReason
    end

    if H.countSalvageSlots() >= C.worker.max_salvage_slots then
        return false, "INVENTORY_NEAR_FULL"
    end

    local fuel = turtle.getFuelLevel()
    if fuel ~= "unlimited" and fuel <= C.worker.reserve_fuel then
        return false, "LOW_FUEL"
    end

    local cellOK, cellReason = convertCurrentCell()
    if not cellOK then
        H.report(queenId, "WORKER_BLOCKED", {
            block = cellReason,
            surface = "CURRENT_CELL"
        })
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
    if not saveNavigation() then
        showStatus("NAVIGATION SAVE FAILED - SAFE HALT")
        return false, "NAVIGATION_SAVE_FAILED"
    end
    showStatus(task)
    return true
end

local function moveSteps(count, taskPrefix)
    for step = 1, count do
        local ok, reason = moveForward(taskPrefix .. " " .. tostring(step) .. "/" .. tostring(count))
        if not ok then return false, reason end
    end
    return true
end

-- Maps 0,1,2... to a square spiral:
-- (0,0), (1,0), (1,1), (0,1), (-1,1), (-1,0)...
local function spiralPosition(index)
    if index <= 0 then return 0, 0 end

    local x, z = 0, 0
    local directions = {
        { 1, 0 },
        { 0, 1 },
        { -1, 0 },
        { 0, -1 }
    }

    local direction = 1
    local segmentLength = 1
    local progress = 0
    local completedSegments = 0

    for _ = 1, index do
        x = x + directions[direction][1]
        z = z + directions[direction][2]
        progress = progress + 1

        if progress >= segmentLength then
            progress = 0
            direction = direction % 4 + 1
            completedSegments = completedSegments + 1
            if completedSegments % 2 == 0 then
                segmentLength = segmentLength + 1
            end
        end
    end

    return x, z
end

local function goToSector(sectorX, sectorZ)
    local offsetX = sectorX * C.worker.width
    local offsetZ = sectorZ * C.worker.rows

    -- Move along the turtle's local right/left axis first.
    if offsetX > 0 then
        turnRight()
        local ok, reason = moveSteps(offsetX, "TRAVEL EAST")
        turnLeft()
        if not ok then return false, reason end
    elseif offsetX < 0 then
        turnLeft()
        local ok, reason = moveSteps(-offsetX, "TRAVEL WEST")
        turnRight()
        if not ok then return false, reason end
    end

    -- The turtle is now facing its original forward direction.
    if offsetZ > 0 then
        local ok, reason = moveSteps(offsetZ, "TRAVEL NORTH")
        if not ok then return false, reason end
    elseif offsetZ < 0 then
        turnRight()
        turnRight()
        local ok, reason = moveSteps(-offsetZ, "TRAVEL SOUTH")
        turnRight()
        turnRight()
        if not ok then return false, reason end
    end

    return true
end

local function returnHome()
    heartbeat("RETURNING_TO_BASE")
    showStatus("Retracing the saved route.")

    while #path > 0 do
        if not waitForOwnerClearance(C.owner_safety.move_buffer or 1) then
            return false, cycleReason
        end

        processQueen()
        if stopRequested then
            return false, cycleReason
        end

        if not H.checkQueenLease() then
            stopRequested = true
            cycleReason = "QUEEN_HEARTBEAT_LOST"
            return false, cycleReason
        end

        local action = path[#path]
        local moved, reason = true, nil

        if action == "F" then
            moved, reason = turtle.back()
        elseif action == "L" then
            moved, reason = turtle.turnRight()
        elseif action == "R" then
            moved, reason = turtle.turnLeft()
        else
            return false, "INVALID_NAVIGATION_ACTION"
        end

        if not moved then
            H.report(queenId, "RETURN_FAILED", {
                action = action,
                reason = tostring(reason),
                remainingActions = #path
            })
            showStatus("RETURN FAILED: " .. tostring(reason))
            return false, reason
        end

        table.remove(path, #path)
        if not saveNavigation() then
            showStatus("NAVIGATION SAVE FAILED - SAFE HALT")
            return false, "NAVIGATION_SAVE_FAILED"
        end
    end

    return true
end

local function requiredFuel(sectorX, sectorZ)
    local travelMoves = math.abs(sectorX * C.worker.width) +
        math.abs(sectorZ * C.worker.rows)
    local sweepMoves = C.worker.rows * (C.worker.width - 1) +
        (C.worker.rows - 1)

    return math.max(C.worker.minimum_start_fuel,
        (travelMoves + sweepMoves) * 2 + C.worker.reserve_fuel)
end

local function waitForFuel(target)
    while not stopRequested do
        H.sendHeartbeat(queenId, role, "WAITING_FOR_FUEL")
        processQueen()

        if stopRequested then return false end

        if not H.checkQueenLease() then
            stopRequested = true
            cycleReason = "QUEEN_HEARTBEAT_LOST"
            H.report(queenId, "QUEEN_LINK_LOST", {})
            return false
        end

        H.refuelFromInventory(target)
        H.refuelFromRearChest(target)

        local fuel = turtle.getFuelLevel()
        if fuel == "unlimited" or fuel >= target then return true end

        H.report(queenId, "NEED_FUEL", {
            fuel = fuel,
            required = target
        })

        showStatus("Waiting for fuel. Required: " .. tostring(target))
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

local function recoverSavedPath()
    if #path == 0 then return true end

    H.report(queenId, "NAVIGATION_RECOVERY_REQUIRED", {
        remainingActions = #path,
        sector = stats.nextSector
    })

    while not stopRequested and not recoveryRequested do
        heartbeat("RECOVERY_WAITING_FOR_OPERATOR")
        processQueen()

        if not H.checkQueenLease() then
            stopRequested = true
            cycleReason = "QUEEN_HEARTBEAT_LOST"
            H.report(queenId, "QUEEN_LINK_LOST", {})
            return false
        end

        showStatus("SAVED ROUTE FOUND. Queen command recover " ..
            tostring(os.getComputerID()) .. " is required before moving.")
        sleep(1)
    end

    if stopRequested then return false end
    recoveryRequested = false

    if not waitForOwnerClearance(C.owner_safety.move_buffer or 1) then
        return false
    end

    local returned, reason = returnHome()
    if not returned then
        H.report(queenId, "WORKER_RECOVERY_FAILED", { reason = tostring(reason) })
        showStatus("RECOVERY FAILED: " .. tostring(reason))
        stopRequested = true
        return false
    end

    dockAndUnload()
    H.report(queenId, "WORKER_RECOVERED", {
        sector = stats.nextSector
    })
    return true
end

local function sweepSector(sectorIndex, sectorX, sectorZ)
    path = {}
    if not saveNavigation() then return false end
    convertedThisRun = 0
    vegetationThisRun = 0
    cycleReason = "SECTOR_COMPLETE"

    local completed = true

    heartbeat("TRAVELLING_TO_SECTOR_" .. tostring(sectorIndex))
    showStatus("Travelling to sector " .. tostring(sectorX) .. "," .. tostring(sectorZ))

    local reached, travelReason = goToSector(sectorX, sectorZ)
    if not reached then
        completed = false
        cycleReason = travelReason
    end

    if completed then
        heartbeat("INFECTING_SECTOR_" .. tostring(sectorIndex))

        for row = 1, C.worker.rows do
            for column = 1, C.worker.width - 1 do
                local ok, reason = moveForward(
                    "SECTOR " .. tostring(sectorIndex) ..
                    " ROW " .. tostring(row) .. "/" .. tostring(C.worker.rows) ..
                    " CELL " .. tostring(column) .. "/" .. tostring(C.worker.width)
                )

                if not ok then
                    completed = false
                    cycleReason = reason
                    break
                end
            end

            if not completed then break end

            if row < C.worker.rows then
                if row % 2 == 1 then turnRight() else turnLeft() end

                local ok, reason = moveForward(
                    "SECTOR " .. tostring(sectorIndex) ..
                    " ROW TRANSITION " .. tostring(row)
                )

                if not ok then
                    completed = false
                    cycleReason = reason
                    break
                end

                if row % 2 == 1 then turnRight() else turnLeft() end
            end
        end
    end

    if completed then
        if not waitForOwnerClearance() then
            completed = false
            cycleReason = cycleReason or "OWNER_SAFETY_STOPPED"
        else
            local cellOK, cellReason = convertCurrentCell()
            if not cellOK then
                completed = false
                cycleReason = "BLOCKED: " .. tostring(cellReason)
            end
        end
    end

    local returned = false
    local halted = stopRequested

    if halted then
        -- Emergency stop, role change, or Queen-link loss means freeze in place.
        -- Keep the saved route so an operator can authorize recovery later.
        H.report(queenId, "WORKER_HALTED", {
            reason = cycleReason,
            remainingActions = #path
        })
        showStatus("SAFE HALT IN PLACE: " .. tostring(cycleReason))
    else
        local returnOK, returnReason = returnHome()
        returned = returnOK

        if returned then
            dockAndUnload()
        elseif stopRequested then
            halted = true
            H.report(queenId, "WORKER_HALTED", {
                reason = cycleReason,
                remainingActions = #path
            })
            showStatus("SAFE HALT IN PLACE: " .. tostring(cycleReason))
        else
            H.report(queenId, "WORKER_STRANDED", { reason = tostring(returnReason) })
            showStatus("EMERGENCY: cannot return. Turtle halted.")
            stopRequested = true
        end
    end

    stats.converted = stats.converted + convertedThisRun
    stats.vegetationCleared = stats.vegetationCleared + vegetationThisRun
    stats.cycles = stats.cycles + 1

    if returned and completed then
        stats.visited[tostring(sectorIndex)] = {
            x = sectorX,
            z = sectorZ,
            converted = convertedThisRun,
            time = os.clock()
        }
        stats.nextSector = sectorIndex + 1
    elseif returned and cycleReason ~= "INVENTORY_NEAR_FULL"
        and cycleReason ~= "QUEEN_RECOVERY_REQUESTED" then
        stats.failed[tostring(sectorIndex)] = cycleReason
        stats.nextSector = sectorIndex + 1
    end

    H.saveTable("worker_stats.txt", stats)

    H.report(queenId, "WORKER_SECTOR", {
        sector = sectorIndex,
        sectorX = sectorX,
        sectorZ = sectorZ,
        convertedThisRun = convertedThisRun,
        vegetationCleared = vegetationThisRun,
        totalConverted = stats.converted,
        completed = completed,
        reason = cycleReason,
        returned = returned
    })

    showStatus("Sector " .. tostring(sectorIndex) .. " ended: " .. tostring(cycleReason))
    return returned
end

term.clear()
term.setCursorPos(1, 1)
print("HIVE WORKER 3.0 ONLINE")
print("Persistent spiral-sector exploration enabled.")
print("Sector size: " .. C.worker.width .. " x " .. C.worker.rows)
print("Maximum sector radius: " .. C.worker.max_sector_radius ..
    " (Overdrive: " .. tostring(C.worker.overdrive_sector_radius) .. ")")
print("BIOMASS mode converts only Spore/mycelium/sculk targets.")
print("WORLD mode also converts configured natural terrain.")
print("OVERDRIVE adds six-sided infection and an expanded patrol radius.")
print("Carry black concrete / blackstone for visible infection.")
print("Output chest LEFT. Fuel chest BEHIND.")
print("Owner safety radius: " .. tostring(C.owner_safety.radius) .. " blocks.")
print("Requires fresh Player Detector scan and GPS fix when owner is nearby/online.")
print("Saved navigation actions: " .. tostring(#path))
sleep(2)

H.sendHeartbeat(queenId, role, "BOOT")
sleep(0.2)
H.processMessages(queenId)

if navigationFault then
    while true do
        heartbeat("NAVIGATION_FAULT_SAFE_HOLD")
        showStatus("NAVIGATION FILE ERROR: " .. tostring(navigationFault) ..
            ". Do not move this turtle until manually recovered.")
        sleep(5)
    end
end

if #path > 0 then
    local recovered = recoverSavedPath()
    if not recovered then return end
end

while not stopRequested do
    local sectorIndex = stats.nextSector
    local sectorX, sectorZ = spiralPosition(sectorIndex)

    local activeRadius = H.getMode() == "OVERDRIVE"
        and (C.worker.overdrive_sector_radius or C.worker.max_sector_radius)
        or C.worker.max_sector_radius

    if math.abs(sectorX) > activeRadius
        or math.abs(sectorZ) > activeRadius then

        heartbeat("TERRITORY_LIMIT_REACHED")
        H.report(queenId, "TERRITORY_LIMIT_REACHED", {
            sectorIndex = sectorIndex,
            maxRadius = C.worker.max_sector_radius
        })
        showStatus("Territory limit reached. Active radius: " .. tostring(activeRadius) .. ".")
        sleep(10)
    else
        local targetFuel = requiredFuel(sectorX, sectorZ)

        if waitForFuel(targetFuel) then
            sweepSector(sectorIndex, sectorX, sectorZ)
        end

        if not stopRequested then
            local cycleDelay = H.getMode() == "OVERDRIVE"
                and (C.worker.overdrive_cycle_delay or 1)
                or C.worker.cycle_delay
            local remaining = cycleDelay
            heartbeat("DOCKED / WAITING")
            showStatus("Waiting before sector " .. tostring(stats.nextSector) .. ".")
            while remaining > 0 and not stopRequested do
                processQueen()
                sleep(1)
                remaining = remaining - 1
            end
        end
    end
end

H.report(queenId, "GOODBYE", { reason = cycleReason })
print("HIVE WORKER STOPPED: " .. tostring(cycleReason))
