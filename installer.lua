-- HIVE INSTALLER
-- Usage: installer queen
--        installer drone
-- Downloads a complete, matching HIVE 3.0 release and installs startup.lua.

local mode = string.lower((...) or "")
local base = "https://raw.githubusercontent.com/Gonduner/HIVE/main/"

local queenFiles = {
    "hive_config.lua",
    "queen.lua",
    "doctor.lua",
    "startup.lua"
}

local droneFiles = {
    "hive_config.lua",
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
