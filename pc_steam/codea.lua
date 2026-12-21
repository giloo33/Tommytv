-- codea.lua | 2026-12-12
-- Hooligan Numer Jeden by Tomasz Ortyl
-- LOVE PORT | warstwa zgodnosci: polecenia Codea (legacy, jak na iPadzie) na LOVE 11.
-- LOVE V31 | dzwieki ciosow: asset .. "plik.wav" (brak __concat wyciszal ciosy, brame, butelki, cegly)
-- Uklad Codea: punkty, (0,0) w lewym dolnym rogu, y w gore. Wlasna macierz 2D
-- (jak modelMatrix Codea) skladana z rzutem na biezacy cel (ekran / image).

local lg = love.graphics
local floor, abs, sqrt, max, min = math.floor, math.abs, math.sqrt, math.max, math.min
local rad, cos, sin = math.rad, math.cos, math.sin

CODEA = {}
local C = CODEA

-- Lua 5.3/5.4 (Codea) na LuaJIT (5.1)
table.unpack = table.unpack or unpack
table.pack = table.pack or function(...) return {n = select("#", ...), ...} end
table.move = table.move or function(a1, f, e, t, a2)
    a2 = a2 or a1
    if e >= f then
        if t > f or t > e or a1 ~= a2 then for i = 0, e - f do a2[t + i] = a1[f + i] end
        else for i = e - f, 0, -1 do a2[t + i] = a1[f + i] end end
    end
    return a2
end
math.tointeger = math.tointeger or function(x)
    if type(x) == "number" and x == floor(x) then return x end
    if type(x) == "string" then local n = tonumber(x); if n and n == floor(n) then return n end end
    return nil
end
math.type = math.type or function(x)
    if type(x) ~= "number" then return nil end
    return (x == floor(x) and x > -2^53 and x < 2^53) and "integer" or "float"
end
math.maxinteger = math.maxinteger or 9007199254740991
math.mininteger = math.mininteger or -9007199254740991
math.ult = math.ult or function(m, n) return m < n end
math.pow = math.pow or function(a, b) return a ^ b end

------------------------------------------------------------------------
-- STALE
------------------------------------------------------------------------
CORNER, CORNERS, CENTER, RADIUS = 0, 1, 2, 3
LEFT, RIGHT = 10, 11
BEGAN, MOVING, STATIONARY, ENDED, CANCELLED = 0, 1, 2, 3, 4
ROUND, SQUARE, PROJECT = 0, 1, 2
NORMAL, ADDITIVE, MULTIPLY, SCREEN = 0, 1, 2, 3

------------------------------------------------------------------------
-- EKRAN
------------------------------------------------------------------------
-- C.S = piksele na punkt (ContentScaleFactor), ustawiane w C.resize
C.S = 1
function C.resize(pw, ph, s)
    C.S = s
    C.PW, C.PH = pw, ph
    WIDTH = pw / s
    HEIGHT = ph / s
    ContentScaleFactor = s
    C.dirty = true
end

------------------------------------------------------------------------
-- MACIERZ (a b c d e f): x' = a x + c y + e ; y' = b x + d y + f
------------------------------------------------------------------------
local M = {1, 0, 0, 1, 0, 0}
local mstack, msp = {}, 0
local tr = love.math.newTransform()
C.dirty = true
-- biezacy cel rysowania
local target = nil        -- nil = ekran, inaczej wrapper image
local targetPH = 0        -- wysokosc celu w pikselach
local targetS = 1         -- piksele na punkt celu

local function applyM()
    if not C.dirty then return end
    local s = targetS
    tr:setMatrix(s * M[1], s * M[3], 0, s * M[5],
        -s * M[2], -s * M[4], 0, targetPH - s * M[6],
        0, 0, 1, 0,
        0, 0, 0, 1)
    lg.replaceTransform(tr)
    C.dirty = false
end
C.applyM = applyM

local function effScale()
    local det = M[1] * M[4] - M[2] * M[3]
    return sqrt(abs(det))
end

function resetMatrix() M[1], M[2], M[3], M[4], M[5], M[6] = 1, 0, 0, 1, 0, 0; C.dirty = true end
function pushMatrix()
    msp = msp + 1
    local t = mstack[msp]
    if not t then t = {}; mstack[msp] = t end
    t[1], t[2], t[3], t[4], t[5], t[6] = M[1], M[2], M[3], M[4], M[5], M[6]
end
function popMatrix()
    if msp <= 0 then return end
    local t = mstack[msp]; msp = msp - 1
    M[1], M[2], M[3], M[4], M[5], M[6] = t[1], t[2], t[3], t[4], t[5], t[6]
    C.dirty = true
end
function translate(x, y)
    x, y = x or 0, y or 0
    M[5] = M[1] * x + M[3] * y + M[5]
    M[6] = M[2] * x + M[4] * y + M[6]
    C.dirty = true
end
function scale(sx, sy)
    sx = sx or 1; sy = sy or sx
    M[1], M[2] = M[1] * sx, M[2] * sx
    M[3], M[4] = M[3] * sy, M[4] * sy
    C.dirty = true
end
function rotate(deg)
    local r = rad(deg or 0)
    local cs, sn = cos(r), sin(r)
    local a, b, c, d = M[1], M[2], M[3], M[4]
    M[1], M[2] = a * cs + c * sn, b * cs + d * sn
    M[3], M[4] = -a * sn + c * cs, -b * sn + d * cs
    C.dirty = true
end
function C.resetFrame()
    msp = 0
    resetMatrix()
end

------------------------------------------------------------------------
-- KOLORY
------------------------------------------------------------------------
local colorMT = {}
colorMT.__index = colorMT
function color(r, g, b, a)
    if g == nil then g, b = r, r; a = a or 255 end
    if b == nil then a = g; g, b = r, r end
    return setmetatable({r = r or 0, g = g or 0, b = b or 0, a = a or 255}, colorMT)
end
function colorMT.__eq(p, q) return p.r == q.r and p.g == q.g and p.b == q.b and p.a == q.a end
function colorMT.__tostring(c) return string.format("(%g, %g, %g, %g)", c.r, c.g, c.b, c.a) end
function colorMT:mix(o, amt)
    amt = amt or 0.5
    local k = 1 - amt
    return color(self.r * amt + o.r * k, self.g * amt + o.g * k, self.b * amt + o.b * k, self.a * amt + o.a * k)
end
function colorMT.unpack(c) return c.r, c.g, c.b, c.a end

-- argumenty fill/stroke/tint/background -> r,g,b,a (0..255)
local function rgba(r, g, b, a)
    if type(r) == "table" then return r.r or r[1] or 0, r.g or r[2] or 0, r.b or r[3] or 0, r.a or r[4] or 255 end
    if r == nil then return 0, 0, 0, 255 end
    if g == nil then return r, r, r, 255 end
    if b == nil then return r, r, r, g end
    return r, g, b, a or 255
end

------------------------------------------------------------------------
-- WEKTORY
------------------------------------------------------------------------
local v2 = {}
v2.__index = v2
function vec2(x, y) return setmetatable({x = x or 0, y = y or 0}, v2) end
v2.__add = function(p, q) return vec2(p.x + q.x, p.y + q.y) end
v2.__sub = function(p, q) return vec2(p.x - q.x, p.y - q.y) end
v2.__mul = function(p, q)
    if type(p) == "number" then return vec2(q.x * p, q.y * p) end
    if type(q) == "number" then return vec2(p.x * q, p.y * q) end
    return vec2(p.x * q.x, p.y * q.y)
end
v2.__div = function(p, q) return vec2(p.x / q, p.y / q) end
v2.__unm = function(p) return vec2(-p.x, -p.y) end
v2.__eq = function(p, q) return p.x == q.x and p.y == q.y end
v2.__tostring = function(p) return "(" .. p.x .. ", " .. p.y .. ")" end
function v2:len() return sqrt(self.x * self.x + self.y * self.y) end
function v2:lenSqr() return self.x * self.x + self.y * self.y end
function v2:dist(o) local dx, dy = self.x - o.x, self.y - o.y; return sqrt(dx * dx + dy * dy) end
function v2:distSqr(o) local dx, dy = self.x - o.x, self.y - o.y; return dx * dx + dy * dy end
function v2:dot(o) return self.x * o.x + self.y * o.y end
function v2:cross(o) return self.x * o.y - self.y * o.x end
function v2:normalize() local l = self:len(); if l == 0 then return vec2(0, 0) end; return vec2(self.x / l, self.y / l) end
function v2:rotate(a) local c, s = cos(a), sin(a); return vec2(self.x * c - self.y * s, self.x * s + self.y * c) end
function v2:rotate90() return vec2(-self.y, self.x) end
function v2:angleBetween(o) return math.atan2(o.y, o.x) - math.atan2(self.y, self.x) end
function v2:unpack() return self.x, self.y end
function vec3(x, y, z) return {x = x or 0, y = y or 0, z = z or 0} end
function vec4(x, y, z, w) return {x = x or 0, y = y or 0, z = z or 0, w = w or 0} end

------------------------------------------------------------------------
-- STYL
------------------------------------------------------------------------
local ST = {}
local function defaultStyle()
    ST.fr, ST.fg, ST.fb, ST.fa = 255, 255, 255, 255
    ST.sr, ST.sg, ST.sb, ST.sa = 255, 255, 255, 255
    ST.sw = 0
    ST.tr, ST.tg, ST.tb, ST.ta = 255, 255, 255, 255
    ST.tinted = false
    ST.rectMode, ST.ellipseMode, ST.spriteMode, ST.textMode = CORNER, CENTER, CENTER, CENTER
    ST.font, ST.fontSize = "Helvetica", 17
    ST.wrap, ST.align = 0, LEFT
    ST.smooth = true
    ST.cap = ROUND
    ST.blend = NORMAL
end
defaultStyle()
local sstack, ssp = {}, 0
local SKEYS = {"fr", "fg", "fb", "fa", "sr", "sg", "sb", "sa", "sw", "tr", "tg", "tb", "ta", "tinted",
    "rectMode", "ellipseMode", "spriteMode", "textMode", "font", "fontSize", "wrap", "align", "smooth", "cap", "blend"}
local NK = #SKEYS
function pushStyle()
    ssp = ssp + 1
    local t = sstack[ssp]
    if not t then t = {}; sstack[ssp] = t end
    for i = 1, NK do local k = SKEYS[i]; t[k] = ST[k] end
end
function popStyle()
    if ssp <= 0 then return end
    local t = sstack[ssp]; ssp = ssp - 1
    for i = 1, NK do local k = SKEYS[i]; ST[k] = t[k] end
end
function resetStyle() defaultStyle() end
C.ST = ST

function fill(...)
    if select("#", ...) == 0 then return ST.fr, ST.fg, ST.fb, ST.fa end
    ST.fr, ST.fg, ST.fb, ST.fa = rgba(...)
end
function noFill() ST.fa = 0 end
function stroke(...)
    if select("#", ...) == 0 then return ST.sr, ST.sg, ST.sb, ST.sa end
    ST.sr, ST.sg, ST.sb, ST.sa = rgba(...)
end
function noStroke() ST.sw = 0 end
function strokeWidth(w)
    if w == nil then return ST.sw end
    ST.sw = w
end
function tint(...)
    if select("#", ...) == 0 then return ST.tr, ST.tg, ST.tb, ST.ta end
    ST.tr, ST.tg, ST.tb, ST.ta = rgba(...)
    ST.tinted = true
end
function noTint() ST.tr, ST.tg, ST.tb, ST.ta = 255, 255, 255, 255; ST.tinted = false end
function rectMode(m) if m == nil then return ST.rectMode end; ST.rectMode = m end
function ellipseMode(m) if m == nil then return ST.ellipseMode end; ST.ellipseMode = m end
function spriteMode(m) if m == nil then return ST.spriteMode end; ST.spriteMode = m end
function textMode(m) if m == nil then return ST.textMode end; ST.textMode = m end
function textWrapWidth(w) if w == nil then return ST.wrap end; ST.wrap = w end
function textAlign(a) if a == nil then return ST.align end; ST.align = a end
function font(n) if n == nil then return ST.font end; ST.font = n end
function fontSize(s) if s == nil then return ST.fontSize end; ST.fontSize = s end
function smooth() ST.smooth = true end
function noSmooth() ST.smooth = false end
function lineCapMode(m) if m == nil then return ST.cap end; ST.cap = m end
function blendMode(m) if m == nil then return ST.blend end; ST.blend = m end

local function setBlend(premult)
    local b = ST.blend
    local am = premult and "premultiplied" or "alphamultiply"
    if b == ADDITIVE then lg.setBlendMode("add", am)
    elseif b == MULTIPLY then lg.setBlendMode("multiply", "premultiplied")
    elseif b == SCREEN then lg.setBlendMode("screen", am)
    else lg.setBlendMode("alpha", am) end
end

------------------------------------------------------------------------
-- KSZTALTY
------------------------------------------------------------------------
local function setFill() lg.setColor(ST.fr / 255, ST.fg / 255, ST.fb / 255, ST.fa / 255) end
local function setStroke() lg.setColor(ST.sr / 255, ST.sg / 255, ST.sb / 255, ST.sa / 255) end

local function boxOf(mode, x, y, w, h)
    if mode == CENTER then return x - w * 0.5, y - h * 0.5, w, h
    elseif mode == CORNERS then return min(x, w), min(y, h), abs(w - x), abs(h - y)
    elseif mode == RADIUS then return x - w, y - h, w * 2, h * 2 end
    return x, y, w, h
end

function background(...)
    local r, g, b, a = rgba(...)
    local sx, sy, sw, sh = lg.getScissor()
    lg.setScissor()
    lg.clear(r / 255, g / 255, b / 255, a / 255)
    if sx then lg.setScissor(sx, sy, sw, sh) end
end

function rect(x, y, w, h)
    if x == nil then return end
    h = h or w
    x, y, w, h = boxOf(ST.rectMode, x, y, w, h)
    if w < 0 then x, w = x + w, -w end
    if h < 0 then y, h = y + h, -h end
    applyM(); setBlend(false)
    if ST.fa > 0 then setFill(); lg.rectangle("fill", x, y, w, h) end
    local sw = ST.sw
    if sw and sw > 0 and ST.sa > 0 then
        setStroke(); lg.setLineWidth(sw); lg.setLineJoin("miter")
        local hw = sw * 0.5
        if w > sw and h > sw then lg.rectangle("line", x + hw, y + hw, w - sw, h - sw)
        else lg.rectangle("fill", x, y, w, h) end
    end
end

function ellipse(x, y, w, h)
    if x == nil then return end
    h = h or w
    local m = ST.ellipseMode
    local cx, cy, rx, ry
    if m == CORNER then cx, cy, rx, ry = x + w * 0.5, y + h * 0.5, w * 0.5, h * 0.5
    elseif m == RADIUS then cx, cy, rx, ry = x, y, w, h
    elseif m == CORNERS then cx, cy, rx, ry = (x + w) * 0.5, (y + h) * 0.5, abs(w - x) * 0.5, abs(h - y) * 0.5
    else cx, cy, rx, ry = x, y, w * 0.5, h * 0.5 end
    rx, ry = abs(rx), abs(ry)
    applyM(); setBlend(false)
    local seg = max(16, min(96, floor((rx + ry) * effScale() * C.S * 0.25)))
    if ST.fa > 0 then setFill(); lg.ellipse("fill", cx, cy, rx, ry, seg) end
    local sw = ST.sw
    if sw and sw > 0 and ST.sa > 0 then
        setStroke(); lg.setLineWidth(sw)
        lg.ellipse("line", cx, cy, max(0, rx - sw * 0.5), max(0, ry - sw * 0.5), seg)
    end
end

function line(x1, y1, x2, y2)
    local sw = ST.sw
    if not sw or sw <= 0 or ST.sa <= 0 then return end
    applyM(); setBlend(false); setStroke()
    lg.setLineWidth(sw)
    lg.setLineStyle("smooth")
    if ST.cap == ROUND or ST.cap == PROJECT then
        -- LOVE nie ma zakonczen linii: koncowki dorysowane recznie
        local dx, dy = x2 - x1, y2 - y1
        local l = sqrt(dx * dx + dy * dy)
        if ST.cap == PROJECT and l > 0 then
            local ux, uy = dx / l * sw * 0.5, dy / l * sw * 0.5
            x1, y1, x2, y2 = x1 - ux, y1 - uy, x2 + ux, y2 + uy
            lg.line(x1, y1, x2, y2)
        else
            lg.line(x1, y1, x2, y2)
            if sw > 2 then
                lg.circle("fill", x1, y1, sw * 0.5, 12)
                lg.circle("fill", x2, y2, sw * 0.5, 12)
            end
        end
    else
        lg.line(x1, y1, x2, y2)
    end
end

function point(x, y) local sw = max(1, ST.sw); applyM(); setStroke(); lg.circle("fill", x, y, sw * 0.5) end

------------------------------------------------------------------------
-- ZASOBY (asset.nazwa)
------------------------------------------------------------------------
C.dir = "project"
local files = {}      -- nazwa bez rozszerzenia -> sciezka
local keys = {}       -- nazwa -> klucz zasobu
local keyMT = {}
keyMT.__index = keyMT
keyMT.__tostring = function(k) return "Asset Key: " .. k.name end
keyMT.__eq = function(p, q) return p.path == q.path end
keyMT.__concat = function(p, q) return tostring(p) .. tostring(q) end

function C.indexAssets()
    local EXT = {png = "image", jpg = "image", jpeg = "image", wav = "sound", ogg = "sound", mp3 = "sound", ttf = "font", otf = "font"}
    for _, f in ipairs(love.filesystem.getDirectoryItems(C.dir)) do
        local base, ext = f:match("^(.+)%.([%w]+)$")
        if base and EXT[ext:lower()] then
            local prio = (ext:lower() == "png") and 2 or 1
            local cur = files[base]
            if not cur or prio > cur.prio then
                files[base] = {path = C.dir .. "/" .. f, kind = EXT[ext:lower()], prio = prio}
            end
            -- pelna nazwa pliku z rozszerzeniem (asset .. "plik.wav")
            files[f] = {path = C.dir .. "/" .. f, kind = EXT[ext:lower()], prio = 3}
        end
    end
end

local function keyOf(name)
    local k = keys[name]
    if k ~= nil then return k or nil end
    local f = files[name]
    if not f then
        -- "Project:nazwa" / "Documents:nazwa"
        local short = type(name) == "string" and name:match(":(.+)$")
        f = short and files[short]
    end
    if not f then keys[name] = false; return nil end
    k = setmetatable({name = name, path = f.path, kind = f.kind}, keyMT)
    keys[name] = k
    return k
end
C.keyOf = keyOf

asset = setmetatable({}, {
    __index = function(_, name)
        if type(name) ~= "string" then return nil end
        return keyOf(name)
    end,
    -- Codea: asset .. "plik.wav" -> klucz pliku z projektu
    __concat = function(a, b)
        local name = (a == asset) and b or a
        if type(name) ~= "string" then return nil end
        name = name:gsub("^/+", "")
        return keyOf(name) or keyOf((name:gsub("%.[%w]+$", "")))
    end
})

------------------------------------------------------------------------
-- OBRAZKI
------------------------------------------------------------------------
local imgMT = {}
imgMT.__index = function(im, k)
    if k == "width" then return im._w end
    if k == "height" then return im._h end
    return imgMT[k]
end
local loaded = setmetatable({}, {__mode = "v"})
local loadedStrong = {}   -- trzymane do konca gry (jak w Codea)

local function wrapImage(drawable, w, h, canvas, scaleS)
    return setmetatable({_d = drawable, _w = w, _h = h, _canvas = canvas, _s = scaleS or 1,
        _pw = drawable:getWidth(), _ph = drawable:getHeight()}, imgMT)
end

local function loadImageKey(k)
    local im = loadedStrong[k.path]
    if im then return im end
    local ok, d = pcall(lg.newImage, k.path, {mipmaps = true})
    if not ok then
        ok, d = pcall(lg.newImage, k.path)
        if not ok then return nil end
    end
    d:setFilter("linear", "linear", 1)
    pcall(function() d:setMipmapFilter("linear", 0) end)
    d:setWrap("clamp", "clamp")
    im = wrapImage(d, d:getWidth(), d:getHeight(), false, 1)
    im._key = k
    loadedStrong[k.path] = im
    return im
end

local function toImage(src)
    if src == nil then return nil end
    if getmetatable(src) == imgMT then return src end
    if getmetatable(src) == keyMT then return loadImageKey(src) end
    if type(src) == "string" then
        local k = keyOf(src)
        return k and loadImageKey(k) or nil
    end
    return nil
end
C.toImage = toImage

-- image(w,h): obrazek do rysowania (setContext). Wymiary w punktach,
-- piksele = punkty * ContentScaleFactor (ostro na ekranie).
image = setmetatable({}, {
    __call = function(_, w, h)
        w, h = max(1, floor((w or 1) + 0.5)), max(1, floor((h or 1) + 0.5))
        local s = C.S
        local cv = lg.newCanvas(max(1, floor(w * s + 0.5)), max(1, floor(h * s + 0.5)))
        cv:setFilter("linear", "linear")
        return wrapImage(cv, w, h, true, s)
    end
})

function imgMT:get(x, y)
    local d = self._d
    local data = self._data
    if not data then
        if self._canvas then data = d:newImageData()
        elseif self._key then data = love.image.newImageData(self._key.path) end
        self._data = data
    end
    if not data then return 0, 0, 0, 0 end
    local px = floor(((x or 1) - 1) * self._s)
    local py = data:getHeight() - 1 - floor(((y or 1) - 1) * self._s)
    px = max(0, min(data:getWidth() - 1, px)); py = max(0, min(data:getHeight() - 1, py))
    local r, g, b, a = data:getPixel(px, py)
    return floor(r * 255 + .5), floor(g * 255 + .5), floor(b * 255 + .5), floor(a * 255 + .5)
end
function imgMT:set() end
function imgMT:copy(x, y, w, h)
    local src = self
    w, h = w or src._w, h or src._h
    x, y = x or 1, y or 1
    local out = image(w, h)
    local prev = lg.getCanvas()
    lg.push("all")
    lg.setCanvas(out._d)
    lg.origin()
    lg.clear(0, 0, 0, 0)
    lg.setBlendMode("alpha", src._canvas and "premultiplied" or "alphamultiply")
    lg.setColor(1, 1, 1, 1)
    local ks = out._s
    lg.draw(src._d, -(x - 1) * ks, -(src._h - (y - 1) - h) * ks, 0, ks / src._s * (src._s / src._s), ks / src._s)
    lg.pop()
    lg.setCanvas(prev)
    C.dirty = true
    return out
end

function readImage(src) return toImage(src) end
function spriteSize(src)
    local im = toImage(src)
    if not im then return 0, 0 end
    return im._w, im._h
end

function sprite(src, x, y, w, h)
    local im = toImage(src)
    if not im then return end
    x, y = x or 0, y or 0
    local iw, ih = im._w, im._h
    if w == nil then w, h = iw, ih
    elseif h == nil then h = w * ih / iw end
    local d = im._d
    local pw, ph = im._pw, im._ph
    applyM()
    local premult = im._canvas
    setBlend(premult)
    local r, g, b, a = ST.tr / 255, ST.tg / 255, ST.tb / 255, ST.ta / 255
    if premult then lg.setColor(r * a, g * a, b * a, a) else lg.setColor(r, g, b, a) end
    if not im._canvas then
        local f = ST.smooth and "linear" or "nearest"
        if im._filt ~= f then
            d:setFilter(f, f, 1)
            im._filt = f
        end
    end
    local sx, sy = w / pw, -h / ph
    if ST.spriteMode == CORNER then
        lg.draw(d, x, y, 0, sx, sy, 0, ph)
    elseif ST.spriteMode == CORNERS then
        local x0, y0 = min(x, w), min(y, h)
        lg.draw(d, x0, y0, 0, abs(w - x) / pw, -abs(h - y) / ph, 0, ph)
    else
        lg.draw(d, x, y, 0, sx, sy, pw * 0.5, ph * 0.5)
    end
end

------------------------------------------------------------------------
-- CEL RYSOWANIA (setContext) I PRZYCINANIE (clip)
------------------------------------------------------------------------
local clipRect = nil
local function applyClip()
    if not clipRect then lg.setScissor(); return end
    local s = targetS
    local x, y, w, h = clipRect[1], clipRect[2], clipRect[3], clipRect[4]
    local px, py = floor(x * s + 0.5), floor(targetPH - (y + h) * s + 0.5)
    local pw2, ph2 = floor(w * s + 0.5), floor(h * s + 0.5)
    if pw2 < 0 then pw2 = 0 end
    if ph2 < 0 then ph2 = 0 end
    lg.setScissor(px, py, pw2, ph2)
end
function clip(x, y, w, h)
    if x == nil then clipRect = nil else clipRect = {x, y, w, h} end
    applyClip()
end
function noClip() clipRect = nil; lg.setScissor() end

function setContext(im)
    if im and getmetatable(im) == imgMT and im._canvas then
        target = im
        lg.setCanvas({im._d, stencil = false})
        targetPH = im._ph
        targetS = im._s
    else
        target = nil
        lg.setCanvas()
        targetPH = C.PH
        targetS = C.S
    end
    C.dirty = true
    applyClip()
end
function C.beginFrame()
    target = nil
    lg.setCanvas()
    targetPH = C.PH
    targetS = C.S
    clipRect = nil
    lg.setScissor()
    C.resetFrame()
    C.dirty = true
end

------------------------------------------------------------------------
-- NAPISY
------------------------------------------------------------------------
local fontFiles = {VCROSDMono = "vcrfont", ["VCR OSD Mono"] = "vcrfont", FSEX302 = "vcrfont"}
local fontCache, fontCount = {}, 0
local function getFont(name, px)
    local key = name .. "|" .. px
    local f = fontCache[key]
    if f then return f end
    if fontCount > 160 then fontCache = {}; fontCount = 0; collectgarbage() end
    local fileBase = fontFiles[name]
    local k = fileBase and keyOf(fileBase)
    local ok
    if k then ok, f = pcall(lg.newFont, k.path, px, "normal") end
    if not ok or not f then f = lg.newFont(px) end
    f:setFilter("linear", "linear")
    fontCache[key] = f
    fontCount = fontCount + 1
    return f
end
C.getFont = getFont

-- rozmiar czcionki w pikselach (ostro przy skali macierzy), skwantowany
local function fontPx(es)
    local px = ST.fontSize * C.S * (es or 1)
    if px < 4 then px = 4 end
    if px > 24 then px = floor(px / 2 + 0.5) * 2 else px = floor(px + 0.5) end
    if px > 400 then px = 400 end
    return px
end

local function layout(f, str, wrapPx)
    if wrapPx and wrapPx > 0 then
        local w, lines = f:getWrap(str, wrapPx)
        return w, #lines, lines
    end
    local n = 1
    local w = 0
    for ln in (str .. "\n"):gmatch("(.-)\n") do
        local lw = f:getWidth(ln)
        if lw > w then w = lw end
    end
    for _ in str:gmatch("\n") do n = n + 1 end
    return w, n, nil
end

function textSize(str)
    str = tostring(str or "")
    local px = fontPx(1)
    local f = getFont(ST.font, px)
    local k = C.S * (px / (ST.fontSize * C.S))
    local wrap = (ST.wrap or 0) > 0 and ST.wrap * k or nil
    local w, n = layout(f, str, wrap)
    return w / k, n * f:getHeight() / k
end

function text(str, x, y)
    if str == nil then return end
    str = tostring(str)
    if str == "" then return end
    x, y = x or 0, y or 0
    local es = effScale()
    if es <= 0 then return end
    local px = fontPx(es)
    local f = getFont(ST.font, px)
    -- k = piksele czcionki na punkt lokalny
    local k = px / ST.fontSize
    local wrap = (ST.wrap or 0) > 0 and ST.wrap * k or nil
    local w, n = layout(f, str, wrap)
    local hgt = n * f:getHeight()
    if C.onText and targetS == C.S and targetPH == C.PH then
        C.onText(str, M[1] * x + M[3] * y + M[5], M[2] * x + M[4] * y + M[6])
    end
    applyM(); setBlend(false); setFill()
    lg.setFont(f)
    local inv = 1 / k
    local ox, oy
    if ST.textMode == CORNER then ox, oy = 0, hgt else ox, oy = w * 0.5, hgt * 0.5 end
    if wrap or n > 1 then
        local al = ST.align == CENTER and "center" or (ST.align == RIGHT and "right" or "left")
        local lim = wrap and max(w, 1) or max(w, 1)
        lg.printf(str, x, y, lim, al, 0, inv, -inv, ox, oy)
    else
        lg.print(str, x, y, 0, inv, -inv, ox, oy)
    end
end

function fontMetrics()
    local f = getFont(ST.font, fontPx(1))
    local k = C.S
    return {ascent = f:getAscent() / k, descent = -f:getDescent() / k, size = ST.fontSize, height = f:getHeight() / k}
end

------------------------------------------------------------------------
-- SIATKA (mesh) - podstawowa
------------------------------------------------------------------------
local meshMT = {}
meshMT.__index = function(m, k) return meshMT[k] or rawget(m, "_" .. k) end
meshMT.__newindex = function(m, k, v)
    if k == "vertices" or k == "colors" or k == "texCoords" or k == "texture" then
        rawset(m, "_" .. k, v); rawset(m, "_dirty", true)
    else rawset(m, k, v) end
end
function mesh() return setmetatable({_vertices = {}, _colors = {}, _texCoords = {}, _rects = {}}, meshMT) end
function meshMT:addRect(x, y, w, h, r)
    local R = self._rects; R[#R + 1] = {x, y, w, h, r or 0, 0, 0, 1, 1, 255, 255, 255, 255}
    self._dirty = true
    return #R
end
function meshMT:setRect(i, x, y, w, h, r)
    local q = self._rects[i]; if not q then return end
    q[1], q[2], q[3], q[4], q[5] = x, y, w, h, r or 0; self._dirty = true
end
function meshMT:setRectTex(i, s, t, w, h)
    local q = self._rects[i]; if not q then return end
    q[6], q[7], q[8], q[9] = s, t, w, h; self._dirty = true
end
function meshMT:setRectColor(i, r, g, b, a)
    local q = self._rects[i]; if not q then return end
    r, g, b, a = rgba(r, g, b, a)
    q[10], q[11], q[12], q[13] = r, g, b, a; self._dirty = true
end
function meshMT:clear() self._rects = {}; self._vertices = {}; self._dirty = true end
function meshMT:setColors(...)
    local r, g, b, a = rgba(...)
    local c = color(r, g, b, a)
    local cs = {}
    for i = 1, #self._vertices do cs[i] = c end
    self._colors = cs; self._dirty = true
end
function meshMT:draw()
    local verts = {}
    local V, CC, T = self._vertices, self._colors, self._texCoords
    for i = 1, #V do
        local p, c, t = V[i], CC[i], T[i]
        local cr, cg, cb, ca = 1, 1, 1, 1
        if c then cr, cg, cb, ca = (c.r or 255) / 255, (c.g or 255) / 255, (c.b or 255) / 255, (c.a or 255) / 255 end
        verts[#verts + 1] = {p.x, p.y, t and t.x or 0, t and (1 - t.y) or 0, cr, cg, cb, ca}
    end
    for _, q in ipairs(self._rects) do
        local x, y, w, h = q[1], q[2], q[3], q[4]
        if w ~= 0 and h ~= 0 then
            local x0, y0, x1, y1 = x - w / 2, y - h / 2, x + w / 2, y + h / 2
            local s0, t0, s1, t1 = q[6], 1 - q[7], q[6] + q[8], 1 - (q[7] + q[9])
            local cr, cg, cb, ca = q[10] / 255, q[11] / 255, q[12] / 255, q[13] / 255
            local A = {x0, y0, s0, t0, cr, cg, cb, ca}
            local B = {x1, y0, s1, t0, cr, cg, cb, ca}
            local Cc = {x1, y1, s1, t1, cr, cg, cb, ca}
            local D = {x0, y1, s0, t1, cr, cg, cb, ca}
            verts[#verts + 1] = A; verts[#verts + 1] = B; verts[#verts + 1] = Cc
            verts[#verts + 1] = A; verts[#verts + 1] = Cc; verts[#verts + 1] = D
        end
    end
    if #verts < 3 then return end
    local lm = lg.newMesh(verts, "triangles", "stream")
    local tex = self._texture and toImage(self._texture)
    if tex then lm:setTexture(tex._d) end
    applyM(); setBlend(tex and tex._canvas)
    lg.setColor(1, 1, 1, 1)
    lg.draw(lm)
end

------------------------------------------------------------------------
-- DZWIEK
------------------------------------------------------------------------
local srcCache = {}
local soundMT = {}
soundMT.__index = function(s, k)
    if k == "playing" then return s._src:isPlaying() end
    if k == "volume" then return s._vol end
    if k == "loop" or k == "looping" then return s._src:isLooping() end
    if k == "paused" then return not s._src:isPlaying() end
    return soundMT[k]
end
soundMT.__newindex = function(s, k, v)
    if k == "volume" then rawset(s, "_vol", v); pcall(function() s._src:setVolume(max(0, v or 0) * C.masterVol) end)
    elseif k == "loop" or k == "looping" then pcall(function() s._src:setLooping(v and true or false) end)
    elseif k == "pitch" then pcall(function() s._src:setPitch(max(0.05, v or 1)) end)
    elseif k == "paused" then if v then s._src:pause() else s._src:play() end
    else rawset(s, k, v) end
end
function soundMT:stop() pcall(function() self._src:stop() end) end
function soundMT:pause() pcall(function() self._src:pause() end) end
function soundMT:play() pcall(function() self._src:play() end) end
C.masterVol = 1
C.audioOK = true

local function baseSource(k, kind)
    local key = k.path .. "|" .. kind
    local s = srcCache[key]
    if s ~= nil then return s or nil end
    local ok, src = pcall(love.audio.newSource, k.path, kind)
    if not ok then srcCache[key] = false; return nil end
    srcCache[key] = src
    return src
end

local live = {}
function sound(k, vol, pitch, pan, loop)
    if not C.audioOK then return nil end
    if type(k) == "string" then k = keyOf(k) end
    if type(k) ~= "table" or not k.path then return nil end
    local base = baseSource(k, "static")
    if not base then return nil end
    local src = base:clone()
    vol = vol or 1
    pcall(function()
        src:setVolume(max(0, vol) * C.masterVol)
        src:setPitch(max(0.05, pitch or 1))
        src:setLooping(loop and true or false)
        src:play()
    end)
    -- sprzatanie zakonczonych
    for i = #live, 1, -1 do
        local s = live[i]
        if not s._src:isPlaying() then table.remove(live, i) end
    end
    local h = setmetatable({_src = src, _vol = vol}, soundMT)
    live[#live + 1] = h
    return h
end

music = setmetatable({_vol = 1, _muted = false}, {
    __call = function(m, k, loop, vol)
        if not C.audioOK then return end
        if m._src then pcall(function() m._src:stop() end); m._src = nil end
        if type(k) == "string" then k = keyOf(k) end
        if type(k) ~= "table" or not k.path then return end
        local ok, src = pcall(love.audio.newSource, k.path, "stream")
        if not ok then return end
        m._src = src
        if vol then rawset(m, "_vol", vol) end
        src:setLooping(loop ~= false)
        src:setVolume(m._muted and 0 or m._vol * C.masterVol)
        src:play()
    end,
    __index = function(m, k)
        if k == "volume" then return rawget(m, "_vol") end
        if k == "muted" then return rawget(m, "_muted") end
        if k == "stop" then return function() local s = rawget(m, "_src"); if s then s:stop() end; rawset(m, "_src", nil) end end
        if k == "paused" then local s = rawget(m, "_src"); return s and not s:isPlaying() end
        return nil
    end,
    __newindex = function(m, k, v)
        if k == "volume" then rawset(m, "_vol", v)
        elseif k == "muted" then rawset(m, "_muted", v and true or false)
        elseif k == "paused" then local s = rawget(m, "_src"); if s then if v then s:pause() else s:play() end end; return
        else rawset(m, k, v); return end
        local s = rawget(m, "_src")
        if s then s:setVolume(rawget(m, "_muted") and 0 or (rawget(m, "_vol") or 1) * C.masterVol) end
    end,
})
function soundBufferSize() return 0, 0 end

-- pauza aplikacji: cisza wszystkiego
local pausedSources = nil
function C.pauseAudio(p)
    if p then
        if not pausedSources then pausedSources = love.audio.pause() end
    elseif pausedSources then
        pcall(love.audio.play, pausedSources)
        pausedSources = nil
    end
end

------------------------------------------------------------------------
-- DANE LOKALNE (readLocalData / saveLocalData)
------------------------------------------------------------------------
local DATA_FILE = "localdata.lua"
local data, dataDirty = {}, false
local function serialize(v)
    local t = type(v)
    if t == "string" then return string.format("%q", v)
    elseif t == "number" then
        if v ~= v or v == math.huge or v == -math.huge then return "0" end
        return string.format("%.17g", v)
    elseif t == "boolean" then return tostring(v) end
    return "nil"
end
function C.loadData()
    if love.filesystem.getInfo(DATA_FILE) then
        local chunk = love.filesystem.load(DATA_FILE)
        local ok, res = pcall(chunk)
        if ok and type(res) == "table" then data = res end
    end
end
function C.flushData(force)
    if not dataDirty and not force then return end
    dataDirty = false
    local parts = {"return {\n"}
    for k, v in pairs(data) do
        parts[#parts + 1] = "[" .. string.format("%q", k) .. "]=" .. serialize(v) .. ",\n"
    end
    parts[#parts + 1] = "}\n"
    local tmp = DATA_FILE .. ".tmp"
    if love.filesystem.write(tmp, table.concat(parts)) then
        -- zapis bezpieczny: najpierw plik tymczasowy
        local ok = love.filesystem.write(DATA_FILE, love.filesystem.read(tmp))
        if ok then love.filesystem.remove(tmp) end
    end
end
function readLocalData(k, default)
    local v = data[k]
    if v == nil then return default end
    return v
end
function saveLocalData(k, v)
    if data[k] == v then return end
    data[k] = v
    dataDirty = true
end
function clearLocalData() data = {}; dataDirty = true end
function listLocalData() local t = {}; for k in pairs(data) do t[#t + 1] = k end; table.sort(t); return t end
readProjectData, saveProjectData = readLocalData, saveLocalData
readGlobalData, saveGlobalData = readLocalData, saveLocalData

------------------------------------------------------------------------
-- SCHOWEK, UTF8, KLASY
------------------------------------------------------------------------
pasteboard = setmetatable({copy = function(s) pcall(love.system.setClipboardText, tostring(s or "")) end}, {
    __index = function(_, k) if k == "text" then return love.system.getClipboardText() end end
})
utf8 = utf8 or require("utf8")

-- class() jak w Codea (legacy): metody bazy kopiowane przy definicji
function class(base)
    local c = {}
    if type(base) == "table" then
        for i, v in pairs(base) do c[i] = v end
        c._base = base
    end
    c.__index = c
    local mt = {}
    mt.__call = function(class_tbl, ...)
        local obj = {}
        setmetatable(obj, c)
        if class_tbl.init then
            class_tbl.init(obj, ...)
        elseif base and base.init then
            base.init(obj, ...)
        end
        return obj
    end
    c.is_a = function(self, klass)
        local m = getmetatable(self)
        while m do
            if m == klass then return true end
            m = m._base
        end
        return false
    end
    setmetatable(c, mt)
    return c
end

------------------------------------------------------------------------
-- JSON
------------------------------------------------------------------------
json = {}
do
    local escape = {['"'] = '\\"', ["\\"] = "\\\\", ["\b"] = "\\b", ["\f"] = "\\f", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t"}
    local function isArray(t)
        local n = 0
        for k in pairs(t) do
            if type(k) ~= "number" or k <= 0 or k % 1 ~= 0 then return false end
            n = n + 1
        end
        for i = 1, n do if t[i] == nil then return false end end
        return true, n
    end
    local function enc(v, out, seen)
        local t = type(v)
        if t == "nil" then out[#out + 1] = "null"
        elseif t == "boolean" then out[#out + 1] = tostring(v)
        elseif t == "number" then
            if v ~= v or v == math.huge or v == -math.huge then out[#out + 1] = "null"
            elseif v % 1 == 0 and abs(v) < 1e15 then out[#out + 1] = string.format("%d", v)
            else out[#out + 1] = string.format("%.14g", v) end
        elseif t == "string" then
            out[#out + 1] = '"' .. v:gsub('[%c"\\]', function(c) return escape[c] or string.format("\\u%04x", c:byte()) end) .. '"'
        elseif t == "table" then
            if seen[v] then error("json: cykl w tabeli") end
            seen[v] = true
            local arr, n = isArray(v)
            if arr and n > 0 then
                out[#out + 1] = "["
                for i = 1, n do if i > 1 then out[#out + 1] = "," end; enc(v[i], out, seen) end
                out[#out + 1] = "]"
            else
                out[#out + 1] = "{"
                local first = true
                local ks = {}
                for k in pairs(v) do ks[#ks + 1] = k end
                table.sort(ks, function(a, b) return tostring(a) < tostring(b) end)
                for _, k in ipairs(ks) do
                    local val = v[k]
                    local tv = type(val)
                    if tv ~= "function" and tv ~= "userdata" and tv ~= "thread" then
                        if not first then out[#out + 1] = "," end
                        first = false
                        enc(tostring(k), out, seen)
                        out[#out + 1] = ":"
                        enc(val, out, seen)
                    end
                end
                out[#out + 1] = "}"
            end
            seen[v] = nil
        else out[#out + 1] = "null" end
    end
    function json.encode(v)
        local out = {}
        enc(v, out, {})
        return table.concat(out)
    end
    local function skip(s, i) return s:find("[^ \t\r\n]", i) or #s + 1 end
    local dec
    local function decStr(s, i)
        local out, j = {}, i + 1
        while true do
            local c = s:sub(j, j)
            if c == "" then error("json: niedokonczony napis") end
            if c == '"' then return table.concat(out), j + 1 end
            if c == "\\" then
                local e = s:sub(j + 1, j + 1)
                local map = {b = "\b", f = "\f", n = "\n", r = "\r", t = "\t", ['"'] = '"', ["\\"] = "\\", ["/"] = "/"}
                if e == "u" then
                    local cp = tonumber(s:sub(j + 2, j + 5), 16) or 63
                    out[#out + 1] = utf8.char(cp); j = j + 6
                else out[#out + 1] = map[e] or e; j = j + 2 end
            else
                local k = s:find('[\\"]', j) or #s + 1
                out[#out + 1] = s:sub(j, k - 1); j = k
            end
        end
    end
    function dec(s, i)
        i = skip(s, i)
        local c = s:sub(i, i)
        if c == "{" then
            local t = {}
            i = skip(s, i + 1)
            if s:sub(i, i) == "}" then return t, i + 1 end
            while true do
                local k; k, i = decStr(s, skip(s, i))
                i = skip(s, i)
                if s:sub(i, i) ~= ":" then error("json: brak :") end
                local v; v, i = dec(s, i + 1)
                t[k] = v
                i = skip(s, i)
                local d = s:sub(i, i)
                if d == "}" then return t, i + 1 end
                if d ~= "," then error("json: brak ,") end
                i = i + 1
            end
        elseif c == "[" then
            local t = {}
            i = skip(s, i + 1)
            if s:sub(i, i) == "]" then return t, i + 1 end
            local n = 0
            while true do
                local v; v, i = dec(s, i)
                n = n + 1; t[n] = v
                i = skip(s, i)
                local d = s:sub(i, i)
                if d == "]" then return t, i + 1 end
                if d ~= "," then error("json: brak , w tablicy") end
                i = i + 1
            end
        elseif c == '"' then return decStr(s, i)
        elseif s:sub(i, i + 3) == "true" then return true, i + 4
        elseif s:sub(i, i + 4) == "false" then return false, i + 5
        elseif s:sub(i, i + 3) == "null" then return nil, i + 4
        else
            local num = s:match("^-?%d+%.?%d*[eE]?[-+]?%d*", i)
            if not num or num == "" then error("json: zly znak '" .. c .. "' w " .. i) end
            return tonumber(num), i + #num
        end
    end
    function json.decode(s)
        if type(s) ~= "string" then return nil end
        local ok, v = pcall(dec, s, 1)
        if ok then return v end
        return nil, v
    end
end

------------------------------------------------------------------------
-- DOTYK
------------------------------------------------------------------------
CurrentTouch = {id = 0, x = 0, y = 0, prevX = 0, prevY = 0, deltaX = 0, deltaY = 0, state = ENDED, tapCount = 0, timestamp = 0}
local touches = {}
function C.touch(id, px, py, state)
    local x, y = px / C.S, (C.PH - py) / C.S
    local t = touches[id]
    local now = love.timer.getTime()
    if state == BEGAN or not t then
        t = {id = tostring(id), x = x, y = y, prevX = x, prevY = y, deltaX = 0, deltaY = 0, state = BEGAN, tapCount = 1, timestamp = now}
        touches[id] = t
    else
        t.prevX, t.prevY = t.x, t.y
        t.x, t.y = x, y
        t.deltaX, t.deltaY = x - t.prevX, y - t.prevY
        t.state = state
        t.timestamp = now
    end
    local ev = {id = t.id, x = t.x, y = t.y, prevX = t.prevX, prevY = t.prevY, deltaX = t.deltaX,
        deltaY = t.deltaY, state = t.state, tapCount = t.tapCount, timestamp = t.timestamp}
    CurrentTouch = ev
    if state == ENDED or state == CANCELLED then touches[id] = nil end
    if touched then
        local ok, err = xpcall(function() touched(ev) end, debug.traceback)
        if not ok then C.reportError(err) end
    end
end

------------------------------------------------------------------------
-- BLEDY
------------------------------------------------------------------------
C.errors = {}
local seenErr = {}
function C.reportError(err)
    err = tostring(err)
    local head = err:match("^[^\n]*")
    if seenErr[head] then return end
    seenErr[head] = true
    print("BLAD: " .. err)
    if #C.errors < 5 then C.errors[#C.errors + 1] = err end
end

return C
