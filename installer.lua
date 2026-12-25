-- HIVE INSTALLER
-- Usage: installer queen
--        installer drone
-- Downloads a complete, matching HIVE 3.0 release and installs startup.lua.

local mode = string.lower((...) or "")
local base = "https://raw.githubusercontent.com/Gonduner/HIVE/main/"

local queenFiles = {
    "hive_config.lua",
    "hive_crypto.lua",
    "hive_raid.lua",
    "queen.lua",
    "doctor.lua",
    "startup.lua"
}

local droneFiles = {
    "hive_config.lua",
    "hive_crypto.lua",
    "hive_common.lua",
    "drone.lua",
    "worker.lua",
    "builder.lua",
    "supplier.lua",
    "soldier.lua",
    "doctor.lua",
    "startup.lua"
}

local files

if mode == "queen" then
    files = queenFiles
elseif mode == "drone" then
    files = droneFiles
else
    print("HIVE INSTALLER 3.0")
    print("Usage:")
    print("  installer queen")
    print("  installer drone")
    return
end

if not http or not http.get then
    printError("HTTP is unavailable. Enable CC:Tweaked HTTP in the server config.")
    return
end

print("Installing HIVE " .. mode .. " package...")
print("-----------------------------------------")

local failed = {}

for _, name in ipairs(files) do
    term.setTextColor(colors.white)
    write("Downloading " .. name .. " ... ")

    local callOK, response, message = pcall(http.get, base .. name)

    if not callOK or not response then
        printError("FAILED")
        failed[#failed + 1] = name .. ": " .. tostring(message or response)
    else
        local code = 200
        if response.getResponseCode then
            local codeOK, result = pcall(response.getResponseCode)
            if codeOK and type(result) == "number" then code = result end
        end

        local readOK, content = pcall(response.readAll)
        pcall(response.close)

        if not readOK or code ~= 200 or type(content) ~= "string" or #content == 0 then
            printError("FAILED (HTTP " .. tostring(code) .. ")")
            failed[#failed + 1] = name .. ": invalid or empty response"
        else
            local handle = fs.open(name, "w")
            if not handle then
                printError("FAILED (cannot write file)")
                failed[#failed + 1] = name .. ": cannot write"
            else
                handle.write(content)
                handle.close()
                print("OK (" .. tostring(#content) .. " bytes)")
            end
        end
    end
end

print("-----------------------------------------")

local function readLocalKey()
    if not fs.exists("hive_secret.txt") then return nil end
    local handle = fs.open("hive_secret.txt", "r")
    if not handle then return nil end
    local key = string.gsub(handle.readAll() or "", "%s+", "")
    handle.close()
    if #key < 32 then return nil end
    return key
end

local function saveLocalKey(key)
    local handle = fs.open("hive_secret.txt", "w")
    if not handle then return false end
    handle.write(key)
    handle.close()
    return true
end



local key = readLocalKey()

if #failed == 0 then
    if mode == "queen" then
        if not key then
            print("Create a private HIVE pairing key with at least 32 characters.")
            print("Use a unique random-looking string; do not reuse a password.")
            write("New HIVE pairing key: ")
            key = read()
            key = string.gsub(key or "", "%s+", "")

            if #key < 32 then
                printError("Pairing key must contain at least 32 non-space characters.")
                return
            end

            if not saveLocalKey(key) then
                printError("Could not write hive_secret.txt.")
                return
            end
        end

        print("")
        print("HIVE PAIRING KEY (keep private):")
        print(key)
        print("Copy this to every drone installer. It is stored only in local hive_secret.txt.")
    elseif mode == "drone" then
        if not key then
            print("Enter the HIVE pairing key created on the Queen.")
            write("Pairing key: ")
            key = read()
            key = string.gsub(key or "", "%s+", "")

            if #key < 32 then
                printError("Pairing key must contain at least 32 non-space characters.")
                return
            end

            if not saveLocalKey(key) then
                printError("Could not write hive_secret.txt.")
                return
            end
        else
            print("Existing local HIVE pairing key preserved.")
        end
    end
end

if #failed > 0 then
    printError("HIVE installation INCOMPLETE:")
    for _, problem in ipairs(failed) do
        print(" - " .. problem)
    end
    print("Fix HTTP access and run installer again.")
    print("startup.lua was downloaded only if its request succeeded; do not reboot yet.")
else
    term.setTextColor(colors.lime)
    print("HIVE 3.0 installed successfully.")
    term.setTextColor(colors.white)
    print("Startup will automatically launch the correct HIVE program after reboot.")

    if mode == "queen" then
        print("Run 'queen' now, then register your owner with:")
        print("owner <your Minecraft username>")
    else
        print("Run 'drone' now. The Queen will assign its role.")
    end
end
