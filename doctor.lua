-- HIVE DIAGNOSTICS
-- Run with: doctor
-- Checks local CC:Tweaked hardware, network, files, and optional Advanced Peripherals.

local C = require("hive_config")
local failures = 0
local warnings = 0

local function pass(label, detail)
    print("[ OK ] " .. label .. (detail and (": " .. tostring(detail)) or ""))
end

local function warn(label, detail)
    warnings = warnings + 1
    print("[WARN] " .. label .. (detail and (": " .. tostring(detail)) or ""))
end

local function fail(label, detail)
    failures = failures + 1
    print("[FAIL] " .. label .. (detail and (": " .. tostring(detail)) or ""))
end

term.clear()
term.setCursorPos(1, 1)
print("========== HIVE DIAGNOSTICS ==========")
print("Release: " .. C.release)
print("Computer ID: " .. tostring(os.getComputerID()))
print("Computer label: " .. tostring(os.getComputerLabel() or "UNLABELLED"))
print("CraftOS: " .. tostring(os.version()))
print("--------------------------------------")

if turtle then
    pass("Device type", "Turtle")
    local fuel = turtle.getFuelLevel()
    pass("Fuel", fuel)

    local left = turtle.getEquippedLeft()
    local right = turtle.getEquippedRight()
    pass("Left upgrade", left and left.name or "None")
    pass("Right upgrade", right and right.name or "None")

    if left and left.name and string.find(left.name, "modem") then
        pass("Wireless modem upgrade", "left")
    elseif right and right.name and string.find(right.name, "modem") then
        pass("Wireless modem upgrade", "right")
    else
        warn("Wireless modem upgrade", "No equipped modem detected")
    end
else
    pass("Device type", "Computer")
end

local modem = peripheral.find("modem")
if modem then pass("Modem peripheral", "Found") else fail("Modem peripheral", "No modem attached") end

if rednet.isOpen() then
    pass("Rednet", "Open")
else
    warn("Rednet", "Not open yet; the HIVE program opens it during startup")
end

local cryptoOK, crypto = pcall(require, "hive_crypto")
if cryptoOK and type(crypto) == "table" then
    local ok, digest = pcall(crypto.sha256, "abc")
    if ok and digest == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" then
        pass("HIVE crypto", "SHA-256 self-test passed")
    else
        fail("HIVE crypto", "SHA-256 self-test failed")
    end
else
    fail("HIVE crypto", "Could not load hive_crypto.lua")
end

if fs.exists("hive_secret.txt") then
    local handle = fs.open("hive_secret.txt", "r")
    local secret = handle and string.gsub(handle.readAll() or "", "%s+", "") or ""
    if handle then handle.close() end
    if #secret >= 32 then
        pass("Local pairing key", "Present; not stored in GitHub")
    else
        fail("Local pairing key", "Too short or empty")
    end
else
    fail("Local pairing key", "Run installer queen or installer drone first")
end

if http and http.get then
    pass("HTTP API", "Available")
else
    fail("HTTP API", "Disabled in CC:Tweaked configuration")
end

local required = {
    "hive_config.lua",
    "hive_crypto.lua",
    "startup.lua"
}

if turtle then
    required[#required + 1] = "hive_common.lua"
    required[#required + 1] = "drone.lua"
    required[#required + 1] = "worker.lua"
    required[#required + 1] = "builder.lua"
    required[#required + 1] = "supplier.lua"
    required[#required + 1] = "soldier.lua"
else
    required[#required + 1] = "queen.lua"
    required[#required + 1] = "hive_raid.lua"
end

for _, name in ipairs(required) do
    if fs.exists(name) then
        pass("File " .. name)
    else
        fail("Missing file", name)
    end
end

local detector = peripheral.find(C.player_detector_type)
if detector then
    pass("Advanced Peripherals player detector", C.player_detector_type)

    if detector.getOnlinePlayers and detector.getPlayer then
        pass("Player Detector API", "getOnlinePlayers / getPlayer")
    else
        warn("Player Detector API", "Expected methods were not exposed")
    end
else
    warn("Advanced Peripherals player detector", "Not connected to this computer")
end

if turtle and C.owner_safety and C.owner_safety.enabled then
    if gps and type(gps.locate) == "function" then
        local gpsOK, x, y, z = pcall(gps.locate, 2, false)
        if gpsOK and type(x) == "number" and type(y) == "number" and type(z) == "number" then
            pass("GPS fix", string.format("%.1f, %.1f, %.1f", x, y, z))
        else
            warn("GPS fix", "Unavailable; Worker will hold while owner is online")
        end
    else
        warn("GPS API", "Unavailable; Worker will hold while owner is online")
    end
end

if turtle then
    if fs.exists("hive_mode.txt") then
        pass("Infection mode file", "Present")
    else
        warn("Infection mode file", "Will use default mode " .. C.infection.default_mode)
    end
end

print("--------------------------------------")
print("Failures: " .. tostring(failures))
print("Warnings: " .. tostring(warnings))

if failures == 0 then
    print("Local checks passed. This does not replace an in-game behaviour test.")
else
    printError("Fix failed checks before deploying this device.")
end
