-- HIVE shared-library unit tests.
-- These tests use a small fake turtle inventory and do not require Minecraft.

fs = {
    exists = function() return false end
}

local inventory = {}
local selected = 1
local fuel = 0

local fuelValue = {
    ["minecraft:coal"] = 80,
    ["minecraft:charcoal"] = 80,
    ["minecraft:coal_block"] = 800,
    ["minecraft:blaze_rod"] = 1200
}

turtle = {
    getFuelLevel = function() return fuel end,
    select = function(slot)
        selected = slot
        return true
    end,
    getItemDetail = function(slot)
        local stack = inventory[slot]
        if not stack or stack.count <= 0 then return nil end
        return { name = stack.name, count = stack.count }
    end,
    getItemCount = function(slot)
        local stack = inventory[slot]
        return stack and stack.count or 0
    end,
    refuel = function(count)
        local stack = inventory[selected]
        if not stack or stack.count <= 0 then return false end
        local perItem = fuelValue[stack.name]
        if not perItem then return false end

        local amount = math.min(count or 1, stack.count)
        stack.count = stack.count - amount
        fuel = fuel + perItem * amount
        return true
    end
}

local H = require("hive_common")

local function expect(label, condition)
    if not condition then
        io.stderr:write("[FAIL] " .. label .. "\n")
        os.exit(1)
    end
    print("[PASS] " .. label)
end

inventory[1] = { name = "minecraft:coal", count = 64 }
expect("One coal stack can satisfy high refuel target", H.refuelFromInventory(1000))
expect("Refuel consumes only required items", inventory[1].count == 51)
expect("Refuel reaches target without emptying stack", fuel == 1040)

fuel = 0
inventory = {
    [4] = { name = "minecraft:charcoal", count = 8 }
}
expect("Insufficient fuel is reported", not H.refuelFromInventory(1000))
expect("Insufficient fuel consumes available items", inventory[4].count == 0)
expect("Fuel amount equals available charcoal", fuel == 640)

expect("Spore Organite is recognised as biomass", H.isInfectionTarget("spore:organite", "BIOMASS"))
expect("Decayed Spore foliage is recognised", H.isInfectionTarget("spore:rotten_grass", "BIOMASS"))
expect("Natural dirt is not converted in BIOMASS mode", not H.isInfectionTarget("minecraft:dirt", "BIOMASS"))
expect("Natural dirt is converted in WORLD mode", H.isInfectionTarget("minecraft:dirt", "WORLD"))
expect("Natural dirt is converted in OVERDRIVE mode", H.isInfectionTarget("minecraft:dirt", "OVERDRIVE"))
expect("Overdrive still converts Spore biomass", H.isInfectionTarget("spore:organite", "OVERDRIVE"))
expect("Overdrive does not convert stone", not H.isInfectionTarget("minecraft:stone", "OVERDRIVE"))
expect("OFF disables all infection conversions", not H.isInfectionTarget("spore:organite", "OFF"))
expect("Blackstone is an approved HIVE block", H.isHiveBlock("minecraft:blackstone"))

local oldGps = gps
gps = { locate = function() return 0, 64, 0 end }
H.ownerState.configured = false
expect("Owner protection fails closed before registration", not H.ownerClearance())
H.ownerState.configured = true
H.ownerState.scanOk = true
H.ownerState.online = true
H.ownerState.lastScan = os.clock()
H.ownerState.position = { x=10, y=64, z=0, dimension="minecraft:overworld" }
expect("Owner inside exclusion radius is protected", not H.ownerClearance())
gps.locate = function() return 100, 64, 0 end
expect("Owner outside exclusion radius permits operation", H.ownerClearance())
H.ownerState.position = nil
expect("Unknown owner position fails closed", not H.ownerClearance())
H.ownerState.online = false
expect("Fresh scan with owner offline permits operation", H.ownerClearance())
H.ownerState.online = true
H.ownerState.position = { x=10, y=64, z=0, dimension="minecraft:overworld" }
H.ownerState.lastScan = os.clock() - 100
expect("Stale player scan fails closed", not H.ownerClearance())
gps = oldGps

print("All HIVE shared-library tests passed.")
