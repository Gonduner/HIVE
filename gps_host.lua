-- HIVE GPS HOST
-- Install this file as startup.lua on each dedicated GPS host computer.
-- First boot asks for this host computer's Minecraft block coordinates.
-- Later boots automatically restart the built-in GPS host service.

if turtle then
    printError("GPS host startup must run on a normal computer, not a turtle.")
    return
end

local path = "hive_gps_coords.txt"
local coords = nil

if fs.exists(path) then
    local handle = fs.open(path, "r")
    if handle then
        local raw = handle.readAll()
        handle.close()
        local ok, value = pcall(textutils.unserialize, raw)
        if ok and type(value) == "table"
            and type(value.x) == "number"
            and type(value.y) == "number"
            and type(value.z) == "number" then
            coords = value
        end
    end
end

local function askCoordinate(label)
    while true do
        write(label .. " coordinate: ")
        local value = tonumber(read())
        if value then return value end
        printError("Please enter a valid number.")
    end
end

if not coords then
    term.clear()
    term.setCursorPos(1, 1)

    print("HIVE GPS HOST SETUP")
    print("Enter this computer block's Minecraft coordinates.")
    print("Use F3 or your coordinate display.")
    print("")

    coords = {
        x = askCoordinate("X"),
        y = askCoordinate("Y"),
        z = askCoordinate("Z")
    }

    local handle = fs.open(path, "w")
    if not handle then
        printError("Could not save hive_gps_coords.txt.")
        return
    end

    handle.write(textutils.serialize(coords))
    handle.close()
end

if not peripheral.find("modem") then
    printError("No modem found. Attach a wired or wireless modem.")
    return
end

peripheral.find("modem", rednet.open)

if not rednet.isOpen() then
    printError("Rednet could not be opened.")
    return
end

term.clear()
term.setCursorPos(1, 1)
print("HIVE GPS HOST ONLINE")
print("Computer ID: " .. tostring(os.getComputerID()))
print("Coordinates: " .. coords.x .. ", " .. coords.y .. ", " .. coords.z)
print("Keep this computer loaded and the modem connected.")
print("Starting built-in GPS host service...")

local ok = shell.run("gps", "host",
    tostring(coords.x), tostring(coords.y), tostring(coords.z))

if not ok then
    printError("GPS host service exited. Check modem range and GPS constellation.")
end
