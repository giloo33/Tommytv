-- bridge.lua | 2026-12-14
-- KierO by Tomasz Ortyl
-- LOVE PORT | most do Androida: aparat, skaner dokumentow, galeria, udostepnianie
-- (WhatsApp, PDF) i Kalendarz. Lua zapisuje zlecenie w bridge/<id>.req i wola
-- love.system.openURL("kiero://run?..."); Java (KierOBridgeActivity) wykonuje je
-- i zapisuje wynik w bridge/<id>.res. Lua sprawdza wyniki w love.update.

local lfs = love.filesystem
local C = CODEA

local B = {}
B.android = love.system.getOS() == "Android"
local DIR = "bridge"
local pending = {}
local counter = 0

local function urlencode(s)
    return (tostring(s):gsub("[^%w%-%._~]", function(c) return string.format("%%%02X", c:byte()) end))
end
local function urldecode(s)
    return (s:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

local function absPath(rel)
    return lfs.getSaveDirectory() .. "/" .. rel
end
B.absPath = absPath

-- porzadki po poprzednim uruchomieniu
function B.init()
    lfs.createDirectory(DIR)
    local function wipe(dir)
        for _, name in ipairs(lfs.getDirectoryItems(dir)) do
            local p = dir .. "/" .. name
            local info = lfs.getInfo(p)
            if info and info.type == "directory" then wipe(p) end
            lfs.remove(p)
        end
    end
    wipe(DIR)
    lfs.createDirectory(DIR)
end

local function newId()
    counter = counter + 1
    return string.format("%d_%d", os.time(), counter)
end

-- params: tabela klucz -> wartosc (wartosc moze byc lista: kilka wierszy o tym samym kluczu)
local function request(cmd, params, callback)
    local id = newId()
    local lines = { "cmd=" .. cmd, "out=" .. urlencode(absPath(DIR)) }
    for k, v in pairs(params or {}) do
        if type(v) == "table" then
            for _, item in ipairs(v) do lines[#lines + 1] = k .. "=" .. urlencode(item) end
        else
            lines[#lines + 1] = k .. "=" .. urlencode(v)
        end
    end
    local ok, err = lfs.write(DIR .. "/" .. id .. ".req", table.concat(lines, "\n") .. "\n")
    if not ok then
        if callback then callback({ status = "error", message = tostring(err) }) end
        return
    end
    pending[id] = callback or function() end
    local url = "kiero://run?id=" .. urlencode(id) .. "&dir=" .. urlencode(absPath(DIR))
    if not love.system.openURL(url) then
        pending[id] = nil
        lfs.remove(DIR .. "/" .. id .. ".req")
        if callback then callback({ status = "error", message = "Brak obslugi Androida." }) end
    end
end

local function parseResult(raw)
    local r = { files = {} }
    for l in raw:gmatch("[^\n]+") do
        local k, v = l:match("^([%w_]+)=(.*)$")
        if k then
            v = urldecode(v)
            if k == "file" then r.files[#r.files + 1] = v else r[k] = v end
        end
    end
    return r
end

function B.update()
    for id, cb in pairs(pending) do
        local res = DIR .. "/" .. id .. ".res"
        if lfs.getInfo(res) then
            local raw = lfs.read(res) or ""
            pending[id] = nil
            lfs.remove(res)
            lfs.remove(DIR .. "/" .. id .. ".req")
            local ok, err = pcall(cb, parseResult(raw))
            if not ok then print("bridge: " .. tostring(err)) end
        end
    end
end

function B.busy()
    return next(pending) ~= nil
end

------------------------------------------------------------------------
-- ZDJECIA: mode = "camera" | "scan" | "gallery"
-- callback(images, err, cancelled)
------------------------------------------------------------------------
function B.capture(mode, callback)
    if not B.android then
        -- komputer (testy): KIERO_TEST_IMAGE=sciezka.jpg podaje zdjecie "z aparatu"
        local test = os.getenv("KIERO_TEST_IMAGE")
        if test then
            local f = io.open(test, "rb")
            if f then
                local bytes = f:read("*a")
                f:close()
                callback({ C.imageFromBytes(bytes, test) })
                return
            end
        end
        callback(nil, "unavailable")
        return
    end
    request("capture", { mode = mode }, function(r)
        if r.status == "ok" then
            local images = {}
            for _, rel in ipairs(r.files) do
                local p = DIR .. "/" .. rel
                local ok, img = pcall(image.read, C.newKey(p))
                if ok and img then images[#images + 1] = img end
                lfs.remove(p)
            end
            if #images == 0 then callback(nil, "Brak zdjecia.") return end
            callback(images)
        elseif r.status == "cancel" then
            callback(nil, nil, true)
        else
            callback(nil, r.message or "error")
        end
    end)
end

------------------------------------------------------------------------
-- OTWORZ PLIK (kopia zapasowa): callback(bytes, err, cancelled)
------------------------------------------------------------------------
function B.openFile(callback)
    if not B.android then
        local test = os.getenv("KIERO_TEST_BACKUP")
        local f = test and io.open(test, "rb")
        if f then
            local bytes = f:read("*a")
            f:close()
            callback(bytes)
        else
            callback(nil, "unavailable")
        end
        return
    end
    request("openfile", {}, function(r)
        if r.status == "ok" and r.files[1] then
            local p = DIR .. "/" .. r.files[1]
            local bytes = lfs.read(p)
            lfs.remove(p)
            if bytes then callback(bytes) else callback(nil, "read") end
        elseif r.status == "cancel" then
            callback(nil, nil, true)
        else
            callback(nil, r.message or "error")
        end
    end)
end

------------------------------------------------------------------------
-- UDOSTEPNIANIE
------------------------------------------------------------------------
local shareSeq = 0
local function writeShareFile(name, bytes)
    lfs.createDirectory(DIR .. "/share")
    local rel = DIR .. "/share/" .. name
    local ok, err = lfs.write(rel, bytes)
    assert(ok, err)
    return absPath(rel)
end

-- items: obrazy (z image.read / aparatu) i teksty (podpis)
-- base: nazwa plikow (np. LOAD_T_ORT_111126_1430), kolejne zdjecia z koncowka _2, _3
function B.share(items, callback, base)
    local files, texts = {}, {}
    shareSeq = shareSeq + 1
    local images = 0
    for _, item in ipairs(items) do
        if type(item) == "table" and item._bytes then images = images + 1 end
    end
    for i, item in ipairs(items) do
        if type(item) == "table" and item._bytes then
            local name
            if base then
                name = base .. ((images > 1 and i > 1) and ("_" .. i) or "") .. "." .. item._ext
            else
                name = string.format("KIERO_%s_%02d.%s", os.date("%Y%m%d_%H%M%S"), i, item._ext)
            end
            files[#files + 1] = writeShareFile(name, item._bytes)
        elseif type(item) == "string" then
            texts[#texts + 1] = item
        end
    end
    if not B.android then
        print("share: " .. #files .. " plikow, tekst: " .. table.concat(texts, " | "))
        if callback then callback({ status = "ok" }) end
        return
    end
    request("share", { mime = "image/*", text = table.concat(texts, "\n"), file = files }, callback)
end

-- jeden plik (np. PDF rozliczenia) pod podana nazwa
function B.shareFile(filename, bytes, mime, callback)
    local path = writeShareFile(filename, bytes)
    if not B.android then
        print("shareFile: " .. path)
        if callback then callback({ status = "ok" }) end
        return
    end
    request("share", { mime = mime or "application/octet-stream", file = { path }, subject = filename }, callback)
end

------------------------------------------------------------------------
-- KALENDARZ: ekran nowego wydarzenia w aplikacji Kalendarz
-- ev = {title, notes, start (s), finish (s)}; callback(saved)
------------------------------------------------------------------------
function B.calendar(ev, callback)
    if not B.android then
        print("calendar: " .. tostring(ev.title))
        callback(false, "Brak Kalendarza na komputerze.")
        return
    end
    request("calendar", {
        title = ev.title or "",
        notes = ev.notes or "",
        start = string.format("%.0f", ev.start * 1000),
        finish = string.format("%.0f", (ev.finish or ev.start + 900) * 1000),
    }, function(r)
        if r.status == "ok" then callback(true)
        else callback(false, r.message) end
    end)
end

-- Codea: viewer.share(lista obrazow i tekstow)
function viewer.share(items)
    B.share(items)
end

-- Codea pick.photo() jest synchroniczne; w LOVE wybor zdjec idzie przez B.capture("gallery")
function pick.photo()
    return nil
end

return B
