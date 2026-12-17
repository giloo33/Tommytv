-- EnemyWounds.lua | 2026-12-17
-- Hooligan Numer Jeden by Tomasz Ortyl
-- NOWY | stale rany na zywych przeciwnikach (tylko Codea): po krwawym trafieniu czerwona kreska z kropkami krwi pod nia, po wybuchu Berty zoltawe osmalenie; rany zostaja do smierci

------------------------------------------------
-- RANY NA PRZECIWNIKACH
--
-- Kto: tylko ENEMY, ktory po trafieniu nadal zyje.
-- Krwawe trafienie (cios, noz, butelka, cegla...): czasem zostaje rana
--   = krotka czerwona kreska w jednym miejscu + 2-3 kropki krwi pod nia.
-- Wybuch Berty (lub inny wybuch AOE): zoltawe osmalenie
--   = kilka zoltych / brazowych pikseli i troche sadzy.
-- Rany sa przypiete do postaci (ida razem z nia) i znikaja po smierci.
-- Rysowanie: same prostokaty (rect), zaraz po narysowaniu postaci.
------------------------------------------------

EnemyWounds = {
    BLOOD_CHANCE = 0.35,  -- szansa na rane przy krwawym trafieniu
    MAX_BLOOD = 3,
    MAX_BURN = 3,
    PX = 5,               -- rozmiar piksela rany
    NO_BLOOD_TYPES = {aoe = true, gas = true, fire = true, bleed = true, dot = true, poison = true, burn = true},
}

local EW = EnemyWounds

local function rnd(a, b) return a + math.random() * (b - a) end

local function isAlive(u)
    if not u or u.dead or u.removed then return false end
    if u.isAlive then
        local ok, r = pcall(u.isAlive, u)
        if ok then return r and true or false end
    end
    return (tonumber(u.hp) or 1) > 0
end

function EW:addBlood(u)
    u._ewBlood = u._ewBlood or {}
    if #u._ewBlood >= self.MAX_BLOOD then return end
    local P = self.PX
    local w = {ox = rnd(-12, 12), oy = rnd(-14, 26), px = {}}
    -- kreska: 3-4 piksele, pionowo albo ukosnie
    local slant = ({-1, 0, 1})[math.random(1, 3)]
    local n = math.random(3, 4)
    for i = 0, n - 1 do
        w.px[#w.px + 1] = {i * slant * P * 0.6, i * P, P, P, 150 + math.random(0, 30), 8, 12}
    end
    -- kropki krwi pod kreska
    for i = 1, math.random(2, 3) do
        w.px[#w.px + 1] = {rnd(-P, P), -P * (1.4 + i * 1.3 + rnd(0, 0.8)), P - 1, P - 1, 128 + math.random(0, 40), 6, 10}
    end
    u._ewBlood[#u._ewBlood + 1] = w
end

function EW:addBurn(u)
    u._ewBurn = u._ewBurn or {}
    if #u._ewBurn >= self.MAX_BURN then return end
    local P = self.PX
    local w = {ox = rnd(-14, 14), oy = rnd(-20, 28), px = {}}
    for i = 1, math.random(4, 7) do
        local c = ({{214, 186, 74}, {196, 160, 56}, {230, 206, 110}, {160, 118, 44}})[math.random(1, 4)]
        w.px[#w.px + 1] = {math.floor(rnd(-2, 2)) * P, math.floor(rnd(-2, 2)) * P, P, P, c[1], c[2], c[3]}
    end
    for i = 1, math.random(1, 2) do
        w.px[#w.px + 1] = {math.floor(rnd(-2, 2)) * P, math.floor(rnd(-2, 2)) * P, P, P, 70, 52, 34}
    end
    u._ewBurn[#u._ewBurn + 1] = w
end

function EW:drawOn(u)
    if not (u._ewBlood or u._ewBurn) or u.team ~= "enemy" or not isAlive(u) then return end
    local s = (tonumber(u.scale) or 1)
    local a = math.min(255, tonumber(u.alpha) or 255)
    if a < 5 then return end
    local x0, y0 = u.x or 0, u.y or 0
    pushStyle()
    noStroke()
    rectMode(CENTER)
    for _, list in ipairs({u._ewBurn or {}, u._ewBlood or {}}) do
        for _, w in ipairs(list) do
            for _, p in ipairs(w.px) do
                fill(p[5], p[6], p[7], a * 0.86)
                rect(math.floor(x0 + (w.ox + p[1]) * s), math.floor(y0 + (w.oy + p[2]) * s), p[3] * s, p[4] * s)
            end
        end
    end
    popStyle()
end

-- Podpiecie rysowania pod klase przeciwnika (raz na klase).
function EW:hookClass(u)
    local c = getmetatable(u)
    if type(c) ~= "table" then return end
    if c.__index and type(c.__index) == "table" then c = c.__index end
    if c._ewHooked or type(c.draw) ~= "function" then return end
    c._ewHooked = true
    local orig = c.draw
    c.draw = function(self, ...)
        local was = EW.drawing
        EW.drawing = self
        local r1, r2 = orig(self, ...)
        EW.drawing = was
        if was ~= self then EW:drawOn(self) end
        return r1, r2
    end
end

function EW:onHit(target, hd, hpBefore)
    if type(target) ~= "table" or target.team ~= "enemy" then return end
    local hpAfter = tonumber(target.hp)
    if hpBefore and hpAfter and hpAfter >= hpBefore then return end
    if not isAlive(target) then return end
    self:hookClass(target)
    local t = (type(hd) == "table" and hd.type) or nil
    local blast = (BerthaBlast and BerthaBlast.inBlast) or t == "aoe"
    if blast then
        self:addBurn(target)
    elseif not self.NO_BLOOD_TYPES[t or ""] and math.random() < self.BLOOD_CHANCE then
        self:addBlood(target)
    end
end

function EW:install()
    if self.installed or type(CombatSystem) ~= "table" or type(CombatSystem.damage) ~= "function" then return end
    self.installed = true
    local orig = CombatSystem.damage
    CombatSystem.damage = function(cs, target, hitData, ...)
        local hpBefore = type(target) == "table" and tonumber(target.hp) or nil
        local r1, r2, r3 = orig(cs, target, hitData, ...)
        EW:onHit(target, hitData, hpBefore)
        return r1, r2, r3
    end
end

EW:install()
