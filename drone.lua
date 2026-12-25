-- HIVE DRONE SUPERVISOR
-- Registers this turtle, receives a role, and launches that role program.

local C = require("hive_config")

if not turtle then
    printError("HIVE drone program must run on a turtle.")
    return
end

local id = os.getComputerID()
local label = os.getComputerLabel()

if not label or label == "" then
    label = "HIVE_DRONE_" .. tostring(id)
    os.setComputerLabel(label)
end

peripheral.find("modem", rednet.open)

if not rednet.isOpen() then
    printError("HIVE: No wireless modem is open.")
    print("Install a wireless modem upgrade.")
    return
end

term.clear()
term.setCursorPos(1, 1)
print("HIVE DRONE STARTING")
print("ID: " .. tostring(id))
print("Label: " .. label)

while true do
    rednet.broadcast({
        type = "JOIN",
        version = C.version,
        label = label,
        device = "TURTLE",
        fuel = turtle.getFuelLevel()
    }, C.protocol)

    print("Searching for Queen...")

    local sender, message = rednet.receive(C.protocol, 5)

    if sender and type(message) == "table"
        and message.type == "WELCOME"
        and message.version == C.version
        and message.queenId == sender then

        local role = message.role or "WORKER"
        local roleFile = string.lower(role) .. ".lua"

        print("Queen connected: " .. tostring(sender))
        print("Assigned role: " .. role)

        if not fs.exists(roleFile) then
            printError("Missing role file: " .. roleFile)
            print("Download the role program from the HIVE repository.")
            return
        end

        sleep(1)
        local ok, err = shell.run(roleFile, tostring(sender))

        if not ok then
            printError("Role program stopped: " .. tostring(err))
            print("Fix the error, then run drone again.")
            return
        end

        print("Role program ended.")
        return
    end
end
