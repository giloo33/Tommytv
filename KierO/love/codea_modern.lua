-- codea_modern.lua | 2026-12-14
-- KierO by Tomasz Ortyl
-- LOVE PORT | warstwa zgodnosci: API Codea Modern (style, matrix, storage, asset, file,
-- image, keyboard, viewer, pick) na LOVE 11.5.
-- Uklad Codea: (0,0) w lewym dolnym rogu, y w gore. WIDTH/HEIGHT w pikselach ekranu
-- (KierO i tak skaluje caly interfejs przez uiScale). Tekst rysowany w pikselach
-- (czcionka rasteryzowana w docelowym rozmiarze), wiec jest ostry na kazdym ekranie.

local lg = love.graphics
local lfs = love.filesystem
local floor, max, min, abs = math.floor, math.max, math.min, math.abs
local json = require("json")
_G.json = _G.json or json -- jak w Codea: globalne json.encode / json.decode

CODEA = {}
local C = CODEA

-- Lua 5.3/5.4 (Codea) na LuaJIT (5.1)
table.unpack = table.unpack or unpack
table.pack = table.pack or function(...) return { n = select("#", ...), ... } end
math.tointeger = math.tointeger or function(x)
    if type(x) == "number" and x == floor(x) then return x end
    return nil
end

------------------------------------------------------------------------
-- STALE (bity, zeby dzialalo LEFT | TOP po przepisaniu na bit.bor)
------------------------------------------------------------------------
CORNER = 0
LEFT, CENTER, RIGHT, TOP, BOTTOM = 1, 2, 4, 8, 16
CORNERS, RADIUS = 32, 64
BEGAN, MOVING, STATIONARY, ENDED, CANCELLED = 0, 1, 2, 3, 4
FULLSCREEN, STANDARD, OVERLAY, FULLSCREEN_NO_BUTTONS = 1, 0, 2, 3

------------------------------------------------------------------------
-- EKRAN
------------------------------------------------------------------------
function C.resize(pw, ph)
    C.PW, C.PH = pw, ph
    WIDTH, HEIGHT = pw, ph
end

------------------------------------------------------------------------
-- CZCIONKI
------------------------------------------------------------------------
local fontFiles = {
    regular = { "fonts/Heros-Regular.otf", "fonts/Cyr-Regular.ttf", "fonts/Symbols-Regular.ttf" },
    bold = { "fonts/Heros-Bold.otf", "fonts/Cyr-Bold.ttf", "fonts/Symbols-Bold.ttf" },
}
local fontCache = {}
local function fontKind(name)
    name = (name or ""):lower()
    if name:find("bold") or name:find("heavy") or name:find("black") or name:find("semibold") then
        return "bold"
    end
    return "regular"
end
local function getFont(name, px)
    px = max(4, floor(px + 0.5))
    local kind = fontKind(name)
    local key = kind .. px
    local f = fontCache[key]
    if not f then
        local files = fontFiles[kind]
        f = lg.newFont(files[1], px, "normal")
        local fallbacks = {}
        for i = 2, #files do fallbacks[#fallbacks + 1] = lg.newFont(files[i], px, "normal") end
        f:setFallbacks(unpack(fallbacks))
        f:setFilter("linear", "linear")
        fontCache[key] = { font = f, fallbacks = fallbacks }
        f = fontCache[key]
    end
    return f.font
end

------------------------------------------------------------------------
-- STYL
------------------------------------------------------------------------
local S
local function defaultStyle()
    return {
        fill = { 1, 1, 1, 1 },
        stroke = { 1, 1, 1, 1 },
        strokeWidth = 0,
        tint = { 1, 1, 1, 1 },
        font = "HelveticaNeue",
        fontSize = 17,
        textAlign = LEFT + BOTTOM,
        shapeMode = CORNER,
        spriteMode = CENTER,
        textWrapWidth = 0,
    }
end
S = defaultStyle()
local styleStack = {}

local function copyStyle(s)
    local c = {}
    for k, v in pairs(s) do
        if type(v) == "table" then c[k] = { v[1], v[2], v[3], v[4] } else c[k] = v end
    end
    return c
end

local function toColor(r, g, b, a)
    if type(r) == "table" then
        return toColor(r.r or r[1], r.g or r[2], r.b or r[3], r.a or r[4])
    end
    if r == nil then return nil end
    if g == nil then g, b, a = r, r, 255 end
    if b == nil then a = g; g, b = r, r end
    return { r / 255, g / 255, b / 255, (a or 255) / 255 }
end

style = {}
function style.push() styleStack[#styleStack + 1] = copyStyle(S) end
function style.pop()
    local s = table.remove(styleStack)
    if s then S = s end
end
function style.reset() S = defaultStyle() end
function style.fill(...)
    if select("#", ...) == 0 then return S.fill[1] * 255, S.fill[2] * 255, S.fill[3] * 255, S.fill[4] * 255 end
    S.fill = toColor(...)
end
function style.noFill() S.fill = { 0, 0, 0, 0 } end
function style.stroke(...) S.stroke = toColor(...) end
function style.noStroke() S.strokeWidth = 0 end
function style.strokeWidth(w) if w then S.strokeWidth = w end return S.strokeWidth end
function style.tint(...) S.tint = toColor(...) end
function style.noTint() S.tint = { 1, 1, 1, 1 } end
function style.font(name) if name then S.font = name end return S.font end
function style.fontSize(size) if size then S.fontSize = size end return S.fontSize end
function style.textAlign(a) if a then S.textAlign = a end return S.textAlign end
function style.shapeMode(m) if m then S.shapeMode = m end return S.shapeMode end
function style.spriteMode(m) if m then S.spriteMode = m end return S.spriteMode end
function style.textWrapWidth(w) if w then S.textWrapWidth = w end return S.textWrapWidth end
function style.blendMode() end
function style.lineCapMode() end
function style.textStyle() end
function style.antialias() end
function style.clip() end
function style.noClip() end

------------------------------------------------------------------------
-- MACIERZ (2D: przesuniecie i skala; KierO nie obraca)
------------------------------------------------------------------------
local scaleNow = 1
local scaleStack = {}
matrix = {}
function matrix.push()
    lg.push()
    scaleStack[#scaleStack + 1] = scaleNow
end
function matrix.pop()
    lg.pop()
    scaleNow = table.remove(scaleStack) or 1
end
function matrix.translate(x, y) lg.translate(x or 0, y or 0) end
function matrix.scale(sx, sy)
    sx = sx or 1
    sy = sy or sx
    lg.scale(sx, sy)
    scaleNow = scaleNow * abs(sx)
end
function matrix.rotate(deg) lg.rotate(math.rad(deg or 0)) end
function matrix.reset()
    lg.origin()
    lg.translate(0, C.PH)
    lg.scale(1, -1)
    scaleNow = 1
end
-- legacy aliasy
pushMatrix, popMatrix = matrix.push, matrix.pop
function translate(x, y) matrix.translate(x, y) end
function scale(x, y) matrix.scale(x, y) end

function C.beginFrame()
    lg.origin()
    lg.translate(0, C.PH)
    lg.scale(1, -1)
    scaleNow = 1
    scaleStack = {}
    styleStack = {}
end

------------------------------------------------------------------------
-- RYSOWANIE
------------------------------------------------------------------------
local function setColor(c) lg.setColor(c[1], c[2], c[3], c[4]) end

function background(r, g, b, a)
    local c = toColor(r, g, b, a) or { 0, 0, 0, 1 }
    lg.clear(c[1], c[2], c[3], 1)
end

local function segmentsFor(radius)
    return max(8, min(64, floor(radius * scaleNow)))
end

function rect(x, y, w, h, r)
    w = w or 0
    h = h or w
    if S.shapeMode == CENTER then x, y = x - w / 2, y - h / 2
    elseif S.shapeMode == CORNERS then w, h = w - x, h - y end
    if w < 0 then x, w = x + w, -w end
    if h < 0 then y, h = y + h, -h end
    if w == 0 or h == 0 then return end
    setColor(S.fill)
    if r and r > 0 then
        r = min(r, w / 2, h / 2)
        lg.rectangle("fill", x, y, w, h, r, r, segmentsFor(r))
    else
        lg.rectangle("fill", x, y, w, h)
    end
    if S.strokeWidth > 0 then
        setColor(S.stroke)
        lg.setLineWidth(S.strokeWidth)
        lg.rectangle("line", x, y, w, h, r or 0, r or 0)
    end
end

function ellipse(x, y, w, h)
    h = h or w
    if S.shapeMode == CORNER then x, y = x + w / 2, y + h / 2 end
    setColor(S.fill)
    lg.ellipse("fill", x, y, w / 2, h / 2, segmentsFor(max(w, h) / 2))
    if S.strokeWidth > 0 then
        setColor(S.stroke)
        lg.setLineWidth(S.strokeWidth)
        lg.ellipse("line", x, y, w / 2, h / 2)
    end
end

function line(x1, y1, x2, y2)
    setColor(S.stroke)
    lg.setLineWidth(max(1, S.strokeWidth))
    lg.line(x1, y1, x2, y2)
end

------------------------------------------------------------------------
-- TEKST
------------------------------------------------------------------------
local function currentFont()
    return getFont(S.font, S.fontSize * scaleNow)
end

local function splitLines(str)
    local lines = {}
    for l in (str .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = l end
    return lines
end

local function layout(font, str, wrapPx)
    if wrapPx and wrapPx > 0 then
        local _, lines = font:getWrap(str, wrapPx)
        if #lines == 0 then lines = { "" } end
        return lines
    end
    return splitLines(str)
end

function textSize(str, wrap)
    str = tostring(str)
    local font = currentFont()
    local s = scaleNow
    wrap = wrap or (S.textWrapWidth > 0 and S.textWrapWidth or nil)
    local lines = layout(font, str, wrap and wrap * s)
    local w = 0
    for _, l in ipairs(lines) do w = max(w, font:getWidth(l)) end
    local h = #lines * font:getHeight() * font:getLineHeight()
    return w / s, h / s
end

function text(str, x, y, w, h)
    str = tostring(str)
    local font = currentFont()
    local s = scaleNow
    local align = S.textAlign
    local wrap = w or (S.textWrapWidth > 0 and S.textWrapWidth or nil)
    local lines = layout(font, str, wrap and wrap * s)
    local lineH = font:getHeight() * font:getLineHeight() / s
    -- w ramce o zadanej wysokosci mieszcza sie tylko cale wiersze
    if h then
        local fit = max(1, floor(h / lineH + 0.25))
        while #lines > fit do table.remove(lines) end
    end
    local blockH = #lines * lineH
    local top
    if h then
        if bit.band(align, TOP) ~= 0 then top = y + h
        elseif bit.band(align, BOTTOM) ~= 0 then top = y + blockH
        else top = y + (h + blockH) / 2 end
    else
        if bit.band(align, TOP) ~= 0 then top = y
        elseif bit.band(align, BOTTOM) ~= 0 then top = y + blockH
        else top = y + blockH / 2 end
    end
    setColor(S.fill)
    lg.setFont(font)
    for i, l in ipairs(lines) do
        local lw = font:getWidth(l) / s
        local lx
        if bit.band(align, RIGHT) ~= 0 then lx = (w and x + w or x) - lw
        elseif bit.band(align, CENTER) ~= 0 then lx = (w and x + w / 2 or x) - lw / 2
        else lx = x end
        local ly = top - (i - 1) * lineH
        local px, py = lg.transformPoint(lx, ly)
        lg.push()
        lg.origin()
        lg.print(l, floor(px + 0.5), floor(py + 0.5))
        lg.pop()
    end
end

------------------------------------------------------------------------
-- ZASOBY: asset, file
------------------------------------------------------------------------
-- Klucz zasobu: sciezka w systemie plikow LOVE. "project/..." to pliki projektu
-- (w paczce gry), "documents/..." to trwaly katalog danych aplikacji (katalog zapisu).
local Key = {}
Key.__index = Key
local function newKey(path) return setmetatable({ path = path }, Key) end
Key.__tostring = function(k) return k.path end
Key.__concat = function(a, b)
    if getmetatable(a) == Key then
        local sep = a.path:sub(-1) == "/" and "" or "/"
        return newKey(a.path .. sep .. tostring(b))
    end
    return tostring(a) .. tostring(b)
end
Key.__eq = function(a, b) return a.path == b.path end
C.Key = Key
C.newKey = newKey

local function pathOf(k)
    if type(k) == "table" and k.path then return k.path end
    return tostring(k)
end
C.pathOf = pathOf

local projectExts = { ".png", ".jpg", ".jpeg", "" }
asset = setmetatable({}, {
    __index = function(_, name)
        if name == "documents" then return newKey("documents") end
        if name == "builtin" then return newKey("project") end
        for _, ext in ipairs(projectExts) do
            local p = "project/" .. name .. ext
            if lfs.getInfo(p, "file") then return newKey(p) end
        end
        return newKey("project/" .. name)
    end,
})

file = {}
function file.exists(k) return lfs.getInfo(pathOf(k)) ~= nil end
function file.mkdir(k) return lfs.createDirectory(pathOf(k)) end
function file.remove(k) return lfs.remove(pathOf(k)) end
function file.read(k) return lfs.read(pathOf(k)) end
function file.write(k, data) return lfs.write(pathOf(k), data) end

------------------------------------------------------------------------
-- OBRAZY
------------------------------------------------------------------------
local Img = {}
Img.__index = Img
C.Img = Img

local function isJpeg(bytes) return bytes:sub(1, 2) == "\255\216" end

function C.imageFromBytes(bytes, name)
    local fd = lfs.newFileData(bytes, name or "image")
    local data = love.image.newImageData(fd)
    local okImg, gi = pcall(lg.newImage, data)
    if not okImg then
        -- np. PNG 16-bit (rgba16) na telefonie bez obslugi: kopia do zwyklego rgba8
        local w, h = data:getDimensions()
        local d8 = love.image.newImageData(w, h, "rgba8")
        d8:mapPixel(function(x, y) return data:getPixel(x, y) end)
        data:release()
        data = d8
        gi = lg.newImage(data)
    end
    data:release() -- piksele sa juz w teksturze; zwalniamy pamiec od razu
    gi:setFilter("linear", "linear")
    local w, h = gi:getDimensions()
    return setmetatable({ width = w, height = h, _img = gi, _bytes = bytes,
        _ext = isJpeg(bytes) and "jpg" or "png" }, Img)
end

image = {}
function image.read(k)
    local p = pathOf(k)
    local bytes = lfs.read(p)
    if not bytes then return nil end
    return C.imageFromBytes(bytes, p)
end

function image.save(k, img)
    local p = pathOf(k)
    local ext = (p:match("%.(%a+)$") or "png"):lower()
    local bytes
    if ext == "jpg" or ext == "jpeg" then
        assert(img._ext == "jpg" and img._bytes, "Brak danych JPEG")
        bytes = img._bytes
    else
        if img._ext == "png" and img._bytes then
            bytes = img._bytes
        else
            local data = love.image.newImageData(lfs.newFileData(img._bytes, "image"))
            bytes = data:encode("png"):getString()
        end
    end
    local ok, err = lfs.write(p, bytes)
    assert(ok, err)
end

function sprite(img, x, y, w, h)
    if type(img) ~= "table" or not img._img then return end
    local iw, ih = img.width, img.height
    if not w then w, h = iw, ih
    elseif not h then h = w * ih / iw end
    if S.spriteMode == CENTER then x, y = x - w / 2, y - h / 2
    elseif S.spriteMode == CORNERS then w, h = w - x, h - y end
    setColor(S.tint)
    lg.draw(img._img, x, y + h, 0, w / iw, -h / ih)
end

------------------------------------------------------------------------
-- STORAGE (storage.project: JSON w katalogu zapisu)
------------------------------------------------------------------------
local STORE = "storage_project.json"
local storeData = {}
local storeDirty = false

local function loadStore()
    local raw = lfs.read(STORE)
    if raw and raw ~= "" then
        local ok, t = pcall(json.decode, raw)
        if ok and type(t) == "table" then storeData = t return end
        print("storage: uszkodzony plik, proba kopii")
    end
    local bak = lfs.read(STORE .. ".bak")
    if bak then
        local ok, t = pcall(json.decode, bak)
        if ok and type(t) == "table" then storeData = t end
    end
end

local function flushStore()
    local data = json.encode(storeData)
    -- najpierw kopia, potem plik glowny: przerwany zapis nie traci danych
    local old = lfs.read(STORE)
    if old and old ~= "" then lfs.write(STORE .. ".bak", old) end
    local ok, err = lfs.write(STORE, data)
    if not ok then print("storage: blad zapisu " .. tostring(err)) end
    storeDirty = false
end

local projectStore = {}
local storeMethods = {
    flush = function() flushStore() end,
    keys = function()
        local ks = {}
        for k in pairs(storeData) do ks[#ks + 1] = k end
        table.sort(ks)
        return ks
    end,
}
setmetatable(projectStore, {
    __index = function(_, k)
        if storeMethods[k] then return storeMethods[k] end
        return storeData[k]
    end,
    __newindex = function(_, k, v)
        storeData[k] = v
        storeDirty = true
    end,
})
storage = { project = projectStore }
C.loadStore = loadStore
function C.flushIfDirty() if storeDirty then flushStore() end end

------------------------------------------------------------------------
-- KLAWIATURA
------------------------------------------------------------------------
keyboard = { text = nil, visible = false }
local lastTapY = nil
function keyboard.show()
    keyboard.visible = true
    if keyboard.text == nil then keyboard.text = "" end
    -- Android (adjustPan): okno przesuwa sie tak, zeby miejsce ostatniego dotkniecia
    -- (pole tekstowe) bylo nad klawiatura
    -- Pole wpisywania u gory ekranu (okno K.ask): bez przesuwania okna.
    if keyboard.atTop and C.PW then
        keyboard.atTop = nil
        love.keyboard.setTextInput(true, 0, 0, C.PW, math.floor(C.PH * 0.2))
    elseif lastTapY and C.PW then
        local h = math.floor(C.PH * 0.08)
        love.keyboard.setTextInput(true, 0, math.max(0, math.floor(lastTapY - h / 2)), C.PW, h)
    else
        love.keyboard.setTextInput(true)
    end
end
function keyboard.hide()
    keyboard.visible = false
    love.keyboard.setTextInput(false)
end

local function dropLastChar(s)
    if not s or s == "" then return s end
    local i = #s
    while i > 1 do
        local b = s:byte(i)
        if b < 0x80 or b >= 0xC0 then break end
        i = i - 1
    end
    return s:sub(1, i - 1)
end

function C.textinput(t)
    if not keyboard.visible then return end
    keyboard.text = (keyboard.text or "") .. t
end

function C.keypressed(key)
    if key == "escape" then
        -- przycisk Wstecz na Androidzie: chowa klawiature
        if keyboard.visible then keyboard.hide() end
        return
    end
    if not keyboard.visible then return end
    if key == "backspace" then
        keyboard.text = dropLastChar(keyboard.text or "")
    elseif key == "return" or key == "kpenter" then
        keyboard.text = (keyboard.text or "") .. "\n"
    end
end

------------------------------------------------------------------------
-- VIEWER
------------------------------------------------------------------------
viewer = { mode = FULLSCREEN, safeArea = { top = 0, bottom = 0, left = 0, right = 0 } }
function C.updateSafeArea()
    local sx, sy, sw, sh = love.window.getSafeArea()
    local w, h = C.PW, C.PH
    viewer.safeArea = {
        top = sy or 0,
        bottom = h - ((sy or 0) + (sh or h)),
        left = sx or 0,
        right = w - ((sx or 0) + (sw or w)),
    }
end

function viewer.alert(message, title)
    love.window.showMessageBox(tostring(title or "KierO"), tostring(message or ""), "info", true)
end

-- viewer.share / pick.photo sa w bridge.lua (Android)
pick = {}

------------------------------------------------------------------------
-- DOTYK
------------------------------------------------------------------------
function C.touch(id, x, y, state)
    if state == ENDED then lastTapY = y end
    if touched then
        touched({ id = id, x = x, y = C.PH - y, state = state, tapCount = 1 })
    end
end

return C
