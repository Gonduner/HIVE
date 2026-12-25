-- HIVE CRYPTO
-- Small pure-Lua SHA-256 and HMAC-SHA256 implementation for CC:Tweaked Lua 5.2.
-- Provides message integrity/authentication. It does NOT encrypt message contents.

local bit = bit32
local MOD = 4294967296

local K = {
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5,
    0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
    0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc,
    0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7,
    0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
    0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3,
    0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5,
    0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
    0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
}

local INITIAL = {
    0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
    0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19
}

local function add(...)
    local total = 0
    for i = 1, select("#", ...) do
        total = total + select(i, ...)
    end
    return total % MOD
end

local function pack32(value)
    return string.char(
        bit.band(bit.rshift(value, 24), 0xff),
        bit.band(bit.rshift(value, 16), 0xff),
        bit.band(bit.rshift(value, 8), 0xff),
        bit.band(value, 0xff)
    )
end

local function unpack32(data, index)
    local a, b, c, d = string.byte(data, index, index + 3)
    return ((a * 256 + b) * 256 + c) * 256 + d
end

local function hex(data)
    return (data:gsub(".", function(char)
        return string.format("%02x", string.byte(char))
    end))
end

local function sha256Raw(message)
    local length = #message
    local bitLength = length * 8
    local high = math.floor(bitLength / MOD)
    local low = bitLength % MOD

    local padding = (56 - ((length + 1) % 64)) % 64
    message = message .. string.char(0x80) ..
        string.rep(string.char(0), padding) ..
        pack32(high) .. pack32(low)

    local h = {}
    for i = 1, 8 do h[i] = INITIAL[i] end

    for offset = 1, #message, 64 do
        local w = {}

        for i = 1, 16 do
            w[i] = unpack32(message, offset + (i - 1) * 4)
        end

        for i = 17, 64 do
            local x = w[i - 15]
            local s0 = bit.bxor(bit.rrotate(x, 7), bit.rrotate(x, 18), bit.rshift(x, 3))

            local y = w[i - 2]
            local s1 = bit.bxor(bit.rrotate(y, 17), bit.rrotate(y, 19), bit.rshift(y, 10))

            w[i] = add(w[i - 16], s0, w[i - 7], s1)
        end

        local a, b, c, d = h[1], h[2], h[3], h[4]
        local e, f, g, hh = h[5], h[6], h[7], h[8]

        for i = 1, 64 do
            local big1 = bit.bxor(bit.rrotate(e, 6), bit.rrotate(e, 11), bit.rrotate(e, 25))
            local choose = bit.bxor(bit.band(e, f), bit.band(bit.bnot(e), g))
            local temp1 = add(hh, big1, choose, K[i], w[i])

            local big0 = bit.bxor(bit.rrotate(a, 2), bit.rrotate(a, 13), bit.rrotate(a, 22))
            local majority = bit.bxor(bit.band(a, b), bit.band(a, c), bit.band(b, c))
            local temp2 = add(big0, majority)

            hh = g
            g = f
            f = e
            e = add(d, temp1)
            d = c
            c = b
            b = a
            a = add(temp1, temp2)
        end

        h[1] = add(h[1], a)
        h[2] = add(h[2], b)
        h[3] = add(h[3], c)
        h[4] = add(h[4], d)
        h[5] = add(h[5], e)
        h[6] = add(h[6], f)
        h[7] = add(h[7], g)
        h[8] = add(h[8], hh)
    end

    local output = {}
    for i = 1, 8 do output[i] = pack32(h[i]) end
    return table.concat(output)
end

local function hmacSha256(key, message)
    if #key > 64 then key = sha256Raw(key) end
    key = key .. string.rep(string.char(0), 64 - #key)

    local inner = {}
    local outer = {}

    for i = 1, 64 do
        local byte = string.byte(key, i)
        inner[i] = string.char(bit.bxor(byte, 0x36))
        outer[i] = string.char(bit.bxor(byte, 0x5c))
    end

    local innerHash = sha256Raw(table.concat(inner) .. message)
    local finalHash = sha256Raw(table.concat(outer) .. innerHash)
    return hex(finalHash)
end

local function canonical(value, seen)
    local kind = type(value)

    if kind == "nil" then return "nil" end
    if kind == "boolean" then return value and "true" or "false" end
    if kind == "number" then
        if value ~= value or value == math.huge or value == -math.huge then
            error("Non-finite number in signed message")
        end
        return string.format("%.17g", value)
    end
    if kind == "string" then return string.format("%q", value) end
    if kind ~= "table" then
        error("Unsupported type in signed message: " .. kind)
    end

    seen = seen or {}
    if seen[value] then error("Cycle in signed message") end
    seen[value] = true

    local keys = {}
    for key in pairs(value) do
        local keyType = type(key)
        if keyType ~= "string" and keyType ~= "number" and keyType ~= "boolean" then
            error("Unsupported table key type in signed message")
        end
        keys[#keys + 1] = key
    end

    table.sort(keys, function(a, b)
        local ta, tb = type(a), type(b)
        if ta ~= tb then return ta < tb end
        return tostring(a) < tostring(b)
    end)

    local parts = { "{" }
    for _, key in ipairs(keys) do
        parts[#parts + 1] = "[" .. canonical(key, seen) .. "]="
        parts[#parts + 1] = canonical(value[key], seen)
        parts[#parts + 1] = ";"
    end
    parts[#parts + 1] = "}"

    seen[value] = nil
    return table.concat(parts)
end

local function acceptSequence(senderId, sequence)
    if type(senderId) ~= "number" or type(sequence) ~= "number"
        or sequence < 1 or sequence ~= math.floor(sequence) then
        return false
    end

    local path = "hive_in_seq_" .. tostring(senderId) .. ".txt"
    local current = 0

    if fs.exists(path) then
        local handle = fs.open(path, "r")
        if handle then
            current = tonumber(handle.readAll()) or 0
            handle.close()
        end
    end

    if sequence <= current then return false end

    local handle = fs.open(path, "w")
    if not handle then error("Cannot persist HIVE inbound sequence") end
    handle.write(tostring(sequence))
    handle.close()

    return true
end

local function nextSequence(path)
    path = path or "hive_out_seq.txt"
    local current = 0

    if fs.exists(path) then
        local handle = fs.open(path, "r")
        if handle then
            current = tonumber(handle.readAll()) or 0
            handle.close()
        end
    end

    current = current + 1
    local handle = fs.open(path, "w")
    if not handle then error("Cannot persist HIVE message sequence") end
    handle.write(tostring(current))
    handle.close()

    return current
end

return {
    sha256 = function(message) return hex(sha256Raw(message)) end,
    hmac = hmacSha256,
    canonical = canonical,
    nextSequence = nextSequence,
    acceptSequence = acceptSequence
}
