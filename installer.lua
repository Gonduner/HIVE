-- HIVE INSTALLER
-- Usage: installer queen
--        installer drone

local mode = string.lower((...) or "")
local base = "https://raw.githubusercontent.com/Gonduner/HIVE/main/"

local queenFiles = {
    "hive_config.lua",
    "queen.lua"
}

local droneFiles = {
    "hive_config.lua",
    "hive_common.lua",
    "drone.lua",
    "worker.lua",
    "builder.lua",
    "supplier.lua"
}

local files

if mode == "queen" then
    files = queenFiles
elseif mode == "drone" then
    files = droneFiles
else
    print("HIVE INSTALLER")
    print("Usage:")
    print("  installer queen")
    print("  installer drone")
    return
end

if not http or not http.get then
    printError("HTTP is unavailable. Enable CC:Tweaked HTTP in the server config.")
    return
end

print("Installing HIVE files for: " .. string.upper(mode))
print("--------------------------------")

local failed = {}

for _, name in ipairs(files) do
    term.setTextColor(colors.white)
    write("Downloading " .. name .. " ... ")

    local ok, response, message = pcall(http.get, base .. name)

    if not ok or not response then
        printError("FAILED")
        failed[#failed + 1] = name .. ": " .. tostring(message or response)
    else
        local code = response.getResponseCode and response.getResponseCode() or 200
        local content = response.readAll()
        response.close()

        if code ~= 200 or type(content) ~= "string" or #content == 0 then
            printError("FAILED (HTTP " .. tostring(code) .. ")")
            failed[#failed + 1] = name .. ": bad HTTP response"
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

print("--------------------------------")

if #failed > 0 then
    printError("HIVE installation incomplete:")
    for _, problem in ipairs(failed) do
        print(" - " .. problem)
    end
    print("Check HTTP access, then run installer again.")
else
    term.setTextColor(colors.lime)
    print("HIVE files installed successfully.")
    term.setTextColor(colors.white)

    if mode == "queen" then
        print("Next command: queen")
    else
        print("Next command: drone")
    end
end
