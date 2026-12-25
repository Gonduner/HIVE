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

print("All HIVE cryptography tests passed.")
