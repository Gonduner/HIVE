-- HIVE DRONE SUPERVISOR
-- Release 3.0.0: persistent join/rejoin, role launching, and emergency safe hold.

local C = require("hive_config")
local Crypto = require("hive_crypto")

if not turtle then
    printError("HIVE drone supervisor must run on a turtle.")
    return
end

local id = os.getComputerID()

local function loadNetworkKey()
    if not fs.exists("hive_secret.txt") then return nil end

    local handle = fs.open("hive_secret.txt", "r")
    if not handle then return nil end

    local key = handle.readAll()
    handle.close()

    key = string.gsub(key or "", "%s+", "")
    if #key < 32 then return nil end
    return key
end

local NETWORK_KEY = loadNetworkKey()
if not NETWORK_KEY then
    printError("HIVE: Missing or invalid hive_secret.txt.")
    print("Run installer drone and enter the Queen's pairing key.")
    return
end

local inboundSequences = {}

local function signMessage(message)
    message.senderId = id
    message.sequence = Crypto.nextSequence("hive_out_seq.txt")
    message.issuedAt = os.epoch and os.epoch("utc") or (os.time() * 1000)
    message.auth = nil
    message.auth = Crypto.hmac(NETWORK_KEY, Crypto.canonical(message))
    return message
end

local function verifyMessage(message, sender)
    if type(message) ~= "table" or message.senderId ~= sender then return false end
    if type(message.sequence) ~= "number" or type(message.issuedAt) ~= "number"
        or type(message.auth) ~= "string" then return false end

    local now = os.epoch and os.epoch("utc") or (os.time() * 1000)
    if math.abs(now - message.issuedAt) > 60000 then return false end

    local previous = inboundSequences[sender] or 0
    if message.sequence <= previous then return false end

    local supplied = message.auth
    message.auth = nil
    local expected = Crypto.hmac(NETWORK_KEY, Crypto.canonical(message))
    message.auth = supplied

    if supplied ~= expected then return false end
    inboundSequences[sender] = message.sequence
    return true
end

local label = os.getComputerLabel()

if not label or label == "" then
    label = "HIVE_DRONE_" .. tostring(id)
    os.setComputerLabel(label)
end

peripheral.find("modem", rednet.open)

if not rednet.isOpen() then
    printError("HIVE: No wireless modem is open.")
    print("Install a wireless modem upgrade, then run drone again.")
    return
end

local function saveMode(mode)
    if type(mode) ~= "string" or not C.infection.modes[mode] then return end
    local handle = fs.open("hive_mode.txt", "w")
    if handle then
        handle.write(textutils.serialize({ mode = mode }))
        handle.close()
    end
end

local function sendJoin()
    rednet.broadcast(signMessage({
        type = "JOIN",
        version = C.version,
        release = C.release,
        label = label,
        device = "TURTLE",
        fuel = turtle.getFuelLevel()
    }), C.protocol)
end

local function show(message, role)
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()
    term.setCursorPos(1, 1)
    print("========== HIVE DRONE ==========")
    print("Release: " .. C.release)
    print("ID: " .. tostring(id))
    print("Label: " .. label)
    print("Role: " .. tostring(role or "UNASSIGNED"))
    print("Fuel: " .. tostring(turtle.getFuelLevel()))
    print("--------------------------------")
    print(message or "Waiting for Queen.")
    print("Ctrl+T stops this program.")
end

local function safeHold(queenId, role)
    show("EMERGENCY SAFE HOLD - waiting for Queen resume.", role)
    local nextHeartbeat = 0

    while true do
        if os.clock() >= nextHeartbeat then
            rednet.send(queenId, signMessage({
                type = "HEARTBEAT",
                version = C.version,
                release = C.release,
                label = label,
                device = "TURTLE",
                role = role,
                task = "EMERGENCY_SAFE_HOLD",
                fuel = turtle.getFuelLevel()
            }), C.protocol)
            nextHeartbeat = os.clock() + 5
        end

        local sender, message = rednet.receive(C.protocol, 2)

        if sender == queenId and type(message) == "table"
            and message.version == C.version
            and verifyMessage(message, sender) then

            if message.type == "HIVE_RESUME"
                or (message.type == "ACK" and message.emergencyStop == false) then
                show("Emergency latch cleared. Re-registering.", role)
                return

            elseif message.type == "WELCOME" and message.emergencyStop == false then
                if message.mode then saveMode(message.mode) end
                show("Emergency latch cleared. Re-registering.", message.role)
                return

            elseif message.type == "HIVE_STOP" then
                -- Remain in the latched safe state.
            end
        end
    end
end

show("Searching for HIVE QUEEN...", "UNASSIGNED")

while true do
    sendJoin()

    local sender, message = rednet.receive(C.protocol, 5)

    if sender and type(message) == "table"
        and message.type == "WELCOME"
        and message.version == C.version
        and message.queenId == sender
        and verifyMessage(message, sender) then

        local role = string.upper(tostring(message.role or "WORKER"))
        local roleFile = string.lower(role) .. ".lua"

        if message.mode then saveMode(message.mode) end

        if message.emergencyStop then
            safeHold(sender, role)
        else
            if not C.valid_roles[role] then
                show("Queen sent an unknown role: " .. role, role)
                sleep(5)
            elseif not fs.exists(roleFile) then
                show("Missing role file: " .. roleFile, role)
                sleep(5)
            else
                show("Connected to Queen ID " .. tostring(sender) ..
                    ". Starting " .. role .. ".", role)
                sleep(1)

                local ok, err = pcall(shell.run, roleFile, tostring(sender))

                if not ok then
                    printError("HIVE role crashed: " .. tostring(err))
                end

                show("Role ended. Re-registering with Queen.", role)
                sleep(2)
            end
        end
    else
        show("Queen not responding. Retrying in 5 seconds.", "UNASSIGNED")
        sleep(1)
    end
end
