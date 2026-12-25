local files = {}

fs = {
    exists = function(path)
        return files[path] ~= nil
    end,
    open = function(path, mode)
        if mode == "r" then
            if files[path] == nil then return nil end
            return {
                readAll = function() return files[path] end,
                close = function() end
            }
        elseif mode == "w" then
            files[path] = ""
            return {
                write = function(value) files[path] = files[path] .. tostring(value) end,
                close = function() end
            }
        end
        return nil
    end
}

local crypto = require("hive_crypto")

local function expect(label, actual, wanted)
    if actual ~= wanted then
        io.stderr:write(label .. " failed\n")
        io.stderr:write("expected: " .. wanted .. "\n")
        io.stderr:write("actual:   " .. actual .. "\n")
        os.exit(1)
    end
    print("[PASS] " .. label)
end

expect(
    "SHA-256 empty string",
    crypto.sha256(""),
    "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
)

expect(
    "SHA-256 abc",
    crypto.sha256("abc"),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
)

expect(
    "HMAC-SHA256 known vector",
    crypto.hmac("key", "The quick brown fox jumps over the lazy dog"),
    "f7bc83f430538424b13298e6aa6fb143ef4d59a14946175997479dbc2d1a3cd8"
)

local first = crypto.canonical({
    type = "TEST",
    value = 42,
    nested = { z = true, a = "hello" }
})

local second = crypto.canonical({
    nested = { a = "hello", z = true },
    value = 42,
    type = "TEST"
})

expect("Canonical serialization order independence", first, second)


if not crypto.acceptSequence(42, 1) then error("Initial inbound sequence rejected") end
if crypto.acceptSequence(42, 1) then error("Duplicate inbound sequence accepted") end
if crypto.acceptSequence(42, 0) then error("Old inbound sequence accepted") end
if not crypto.acceptSequence(42, 2) then error("New inbound sequence rejected") end
if files["hive_in_seq_42.txt"] ~= "2" then error("Inbound sequence was not persisted") end

-- Simulate a process restart by loading another module instance from disk.
package.loaded["hive_crypto"] = nil
local restarted = require("hive_crypto")
if restarted.acceptSequence(42, 2) then error("Persisted replay accepted after restart") end
if not restarted.acceptSequence(42, 3) then error("Next sequence rejected after restart") end
print("[PASS] Persistent inbound sequence replay protection")

print("All HIVE cryptography tests passed.")
