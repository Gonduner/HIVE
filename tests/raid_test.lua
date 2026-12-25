-- Pure tests for Queen RAID escalation transitions.
local Raid = require("hive_raid")

local function expect(label, condition)
    if not condition then
        io.stderr:write("[FAIL] " .. label .. "\\n")
        os.exit(1)
    end
    print("[PASS] " .. label)
end

local state = { raidArmed=false, raidModeActive=false, infectionMode="BIOMASS" }
expect("Unarmed RAID does not escalate", not Raid.update(state, 1, false, "BIOMASS"))
expect("Unarmed RAID leaves base mode unchanged", state.infectionMode == "BIOMASS")
Raid.arm(state)
expect("Arming does not trigger without a detected hostile", not Raid.update(state, 0, false, "BIOMASS"))
expect("Armed RAID activates on hostile player", Raid.update(state, 1, false, "BIOMASS"))
expect("RAID preserves the pre-raid mode", state.preRaidMode == "BIOMASS")
expect("RAID switches to OVERDRIVE", state.infectionMode == "OVERDRIVE")
expect("RAID remains stable while hostile stays detected", not Raid.update(state, 2, false, "BIOMASS"))
expect("RAID reverts when hostile players clear", Raid.update(state, 0, false, "BIOMASS"))
expect("RAID restores original mode", state.infectionMode == "BIOMASS")
expect("RAID clears active latch", not state.raidModeActive)

state.infectionMode = "WORLD"
expect("RAID can activate from WORLD mode", Raid.update(state, 1, false, "BIOMASS"))
expect("RAID remembers WORLD as base mode", state.preRaidMode == "WORLD")
expect("Operator disarm restores the base mode", Raid.disarm(state, "BIOMASS"))
expect("Disarm restores WORLD mode", state.infectionMode == "WORLD")
expect("Disarm clears armed latch", not state.raidArmed)

Raid.arm(state)
expect("Emergency stop prevents RAID escalation", not Raid.update(state, 1, true, "BIOMASS"))
expect("Emergency stop leaves current mode alone", state.infectionMode == "WORLD")
print("All HIVE RAID state tests passed.")
