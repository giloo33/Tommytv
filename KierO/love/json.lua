-- json.lua | 2026-12-14
-- KierO by Tomasz Ortyl
-- LOVE PORT | maly koder/dekoder JSON dla storage.project (zapis danych aplikacji).

local json = {}

local escapes = { ['"'] = '\\"', ['\\'] = '\\\\', ['\b'] = '\\b', ['\f'] = '\\f',
    ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t' }

local function isArray(t)
    local n = #t
    if n == 0 then return false end
    local count = 0
    for k in pairs(t) do
        if type(k) ~= "number" or k < 1 or k > n or k ~= math.floor(k) then return false end
        count = count + 1
    end
    return count == n
end

local encodeValue
local function encodeString(s)
    return '"' .. s:gsub('[%c"\\]', function(c)
        return escapes[c] or string.format("\\u%04x", c:byte())
    end) .. '"'
end

encodeValue = function(v, out)
    local t = type(v)
    if t == "nil" then out[#out + 1] = "null"
    elseif t == "boolean" then out[#out + 1] = v and "true" or "false"
    elseif t == "number" then
        if v ~= v or v == math.huge or v == -math.huge then out[#out + 1] = "null"
        elseif v == math.floor(v) and math.abs(v) < 2^53 then out[#out + 1] = string.format("%.0f", v)
        else out[#out + 1] = string.format("%.17g", v) end
    elseif t == "string" then out[#out + 1] = encodeString(v)
    elseif t == "table" then
        if isArray(v) then
            out[#out + 1] = "["
            for i = 1, #v do
                if i > 1 then out[#out + 1] = "," end
                encodeValue(v[i], out)
            end
            out[#out + 1] = "]"
        else
            out[#out + 1] = "{"
            local first = true
            local keys = {}
            for k in pairs(v) do keys[#keys + 1] = k end
            table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
            for _, k in ipairs(keys) do
                local kt = type(k)
                local val = v[k]
                if (kt == "string" or kt == "number") and type(val) ~= "function" and type(val) ~= "userdata" then
                    if not first then out[#out + 1] = "," end
                    first = false
                    out[#out + 1] = encodeString(tostring(k))
                    out[#out + 1] = ":"
                    encodeValue(val, out)
                end
            end
            out[#out + 1] = "}"
        end
    else
        out[#out + 1] = "null"
    end
end

function json.encode(v)
    local out = {}
    encodeValue(v, out)
    return table.concat(out)
end

-- dekoder
local function utf8char(cp)
    if cp < 0x80 then return string.char(cp)
    elseif cp < 0x800 then return string.char(0xC0 + math.floor(cp / 0x40), 0x80 + cp % 0x40)
    elseif cp < 0x10000 then
        return string.char(0xE0 + math.floor(cp / 0x1000), 0x80 + math.floor(cp / 0x40) % 0x40, 0x80 + cp % 0x40)
    else
        return string.char(0xF0 + math.floor(cp / 0x40000), 0x80 + math.floor(cp / 0x1000) % 0x40,
            0x80 + math.floor(cp / 0x40) % 0x40, 0x80 + cp % 0x40)
    end
end

function json.decode(s)
    local pos = 1
    local function skip()
        pos = s:find("[^ \t\r\n]", pos) or #s + 1
    end
    local function fail(msg) error("JSON: " .. msg .. " przy znaku " .. pos, 0) end
    local value
    local function str()
        pos = pos + 1
        local buf = {}
        while true do
            local c = s:sub(pos, pos)
            if c == "" then fail("niezamkniety tekst") end
            if c == '"' then pos = pos + 1 break end
            if c == "\\" then
                local e = s:sub(pos + 1, pos + 1)
                local map = { b = "\b", f = "\f", n = "\n", r = "\r", t = "\t", ['"'] = '"', ["\\"] = "\\", ["/"] = "/" }
                if map[e] then buf[#buf + 1] = map[e]; pos = pos + 2
                elseif e == "u" then
                    local cp = tonumber(s:sub(pos + 2, pos + 5), 16) or fail("zly \\u")
                    pos = pos + 6
                    if cp >= 0xD800 and cp <= 0xDBFF and s:sub(pos, pos + 1) == "\\u" then
                        local lo = tonumber(s:sub(pos + 2, pos + 5), 16)
                        if lo and lo >= 0xDC00 and lo <= 0xDFFF then
                            cp = 0x10000 + (cp - 0xD800) * 0x400 + (lo - 0xDC00)
                            pos = pos + 6
                        end
                    end
                    buf[#buf + 1] = utf8char(cp)
                else fail("zla sekwencja") end
            else
                local stop = s:find('["\\]', pos) or #s + 1
                buf[#buf + 1] = s:sub(pos, stop - 1)
                pos = stop
            end
        end
        return table.concat(buf)
    end
    value = function()
        skip()
        local c = s:sub(pos, pos)
        if c == "{" then
            pos = pos + 1
            local t = {}
            skip()
            if s:sub(pos, pos) == "}" then pos = pos + 1 return t end
            while true do
                skip()
                if s:sub(pos, pos) ~= '"' then fail("oczekiwano klucza") end
                local k = str()
                skip()
                if s:sub(pos, pos) ~= ":" then fail("oczekiwano :") end
                pos = pos + 1
                t[k] = value()
                skip()
                local d = s:sub(pos, pos)
                pos = pos + 1
                if d == "}" then return t end
                if d ~= "," then fail("oczekiwano , lub }") end
            end
        elseif c == "[" then
            pos = pos + 1
            local t = {}
            skip()
            if s:sub(pos, pos) == "]" then pos = pos + 1 return t end
            while true do
                t[#t + 1] = value()
                skip()
                local d = s:sub(pos, pos)
                pos = pos + 1
                if d == "]" then return t end
                if d ~= "," then fail("oczekiwano , lub ]") end
            end
        elseif c == '"' then return str()
        elseif s:sub(pos, pos + 3) == "true" then pos = pos + 4 return true
        elseif s:sub(pos, pos + 4) == "false" then pos = pos + 5 return false
        elseif s:sub(pos, pos + 3) == "null" then pos = pos + 4 return nil
        else
            local num = s:match("^-?%d+%.?%d*[eE]?[-+]?%d*", pos)
            if not num or num == "" then fail("nieznana wartosc") end
            pos = pos + #num
            return tonumber(num)
        end
    end
    local result = value()
    return result
end

return json
