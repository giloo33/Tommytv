-- KnifeBlood.lua | 2026-12-17
-- Hooligan Numer Jeden by Tomasz Ortyl
-- V2 | butelka: krew leci dalej po paraboli butelki i laduje na ziemi jako sciezka; kij Kozla: pionowy odprysk w gore za ciosem (jak po postrzale), znika w powietrzu
-- NOWY | krew od noza (tylko Codea): przy ciosie nozem naszych (Maczeta, Cwaniak) piksele krwi leca dalej w kierunku ciosu, na ok. dlugosc postaci, laduja na ziemi jako sciezka i powoli bledna

------------------------------------------------
-- KREW OD CIOSU NOZEM
--
-- Kto: nasi nozownicy (unitType krakowiak = MACZETA, wariat = CWANIAK),
-- tylko zwykly cios wrecz (nie ticki krwawienia).
-- Co: oprocz zwyklego rozprysku w kazdym kierunku leci pas pikseli
-- w strone ciosu (zwykle z lewej w prawo). Piksele spadaja na ziemie
-- na odcinku ok. dlugosci postaci i zostaja tam jako sciezka krwi,
-- ktora po kilku sekundach blednie.
-- Latajace piksele rysowane nad walka, krew na ziemi pod postaciami.
-- Rysowanie: same prostokaty (rect).
------------------------------------------------

KnifeBlood = {
    KNIFE_UNITS = {krakowiak = true, wariat = true},
    COUNT_MIN = 14,
    COUNT_MAX = 20,
    REACH = 190,          -- jak daleko siega sciezka (px planszy, ok. dlugosc postaci)
    LIFE = 6.0,           -- krew na ziemi (s czasu gry)
    FADE = 2.0,
    MAX_FLY = 140,
    MAX_GROUND = 200,
    BAT_UNITS = {sasha = true},
    BOTTLE_COUNT = 16,
    BAT_COUNT = 22,
}

local KB = KnifeBlood
KB.fly = {}
KB.ground = {}

local KB_COLORS = {
    {150, 8, 10}, {170, 12, 12}, {186, 14, 18}, {128, 5, 8}
}

function KB:isKnifeHit(hd)
    if type(hd) ~= "table" then return false end
    local src = hd.source
    if type(src) ~= "table" or src.team ~= "hero" then return false end
    if not self.KNIFE_UNITS[src.unitType or ""] then return false end
    if hd.type and hd.type ~= "melee" then return false end
    return true
end

-- x, y: pozycja celu (jak w GroundBlood:triggerHitParticles), dir: +1 w prawo / -1 w lewo
function KB:spawn(gb, x, y, dir, damage)
    if dir == 0 or not dir then dir = 1 end
    local footY = (gb and gb.getUnitFootY) and gb:getUnitFootY({x = x, y = y})
        or (y - GAME_H * 0.025 - 61)
    local startY = y + GAME_H * 0.035
    local n = math.random(self.COUNT_MIN, self.COUNT_MAX)
    local power = 1 + math.min(tonumber(damage) or 20, 120) / 300
    for i = 1, n do
        if #self.fly >= self.MAX_FLY then table.remove(self.fly, 1) end
        local c = KB_COLORS[math.random(1, #KB_COLORS)]
        -- gdzie ma wyladowac: rowno rozlozone na dlugosci sciezki
        local reach = self.REACH * power * (0.15 + 0.85 * (i / n)) * (0.85 + math.random() * 0.3)
        local size = (i <= 3) and math.random(10, 13) or math.random(6, 10)
        -- czas lotu dobrany tak, by piksel spadl w odleglosci "reach"
        local tFly = 0.28 + math.random() * 0.22
        local g = -900
        local drop = footY + math.random(-10, 12) - startY   -- ujemne: w dol
        local vy = (drop - 0.5 * g * tFly * tFly) / tFly
        self.fly[#self.fly + 1] = {
            x = x + dir * math.random(6, 20), y = startY + math.random(-10, 14),
            vx = dir * reach / tFly, vy = vy, g = g,
            landY = footY + math.random(-10, 12),
            size = size, dir = dir,
            r = c[1], g2 = c[2], b = c[3]
        }
    end
end

-- BUTELKA: krew leci dalej torem butelki (ta sama parabola) i laduje na ziemi.
function KB:spawnBottle(gb, b, tx, ty)
    local vx = tonumber(b._kbVx) or 0
    local vy = tonumber(b._kbVy) or 0
    if vx == 0 and vy == 0 then
        vx = ((b.targetX or tx) >= (b.startX or tx)) and 420 or -420
        vy = -250
    end
    local dir = (vx >= 0) and 1 or -1
    local footY = (gb and gb.getUnitFootY) and gb:getUnitFootY({x = tx, y = ty})
        or (ty - GAME_H * 0.025 - 61)
    local x0, y0 = b.x or tx, b.y or ty
    -- grawitacja zgodna z luku butelki (spada coraz szybciej)
    local g = -1500
    for i = 1, self.BOTTLE_COUNT do
        if #self.fly >= self.MAX_FLY then table.remove(self.fly, 1) end
        local c = KB_COLORS[math.random(1, #KB_COLORS)]
        local k = 0.45 + math.random() * 0.55
        self.fly[#self.fly + 1] = {
            x = x0 + math.random(-6, 6), y = y0 + math.random(-6, 6),
            vx = vx * k + math.random(-40, 40), vy = vy * k + math.random(-60, 90), g = g,
            landY = footY + math.random(-10, 12),
            size = (i <= 3) and math.random(10, 13) or math.random(6, 10), dir = dir,
            r = c[1], g2 = c[2], b = c[3]
        }
    end
end

-- KIJ KOZLA: pionowy odprysk w gore za ciosem, gasnie w powietrzu (nie spada).
function KB:spawnBat(x, y, dir)
    if dir == 0 or not dir then dir = 1 end
    local y0 = y + GAME_H * 0.045
    for i = 1, self.BAT_COUNT do
        if #self.fly >= self.MAX_FLY then table.remove(self.fly, 1) end
        local c = KB_COLORS[math.random(1, #KB_COLORS)]
        local life = 0.55 + math.random() * 0.40
        self.fly[#self.fly + 1] = {
            x = x + dir * math.random(4, 26), y = y0 + math.random(-8, 12),
            vx = dir * math.random(30, 140), vy = math.random(480, 900), g = -1250,
            air = true, life = 0, maxLife = life,
            size = (i <= 4) and math.random(12, 15) or math.random(7, 11), dir = dir,
            r = c[1], g2 = c[2], b = c[3]
        }
    end
end

function KB:land(p)
    if #self.ground >= self.MAX_GROUND then table.remove(self.ground, 1) end
    -- na ziemi kropla rozmazuje sie w strone lotu: krotka pozioma kreska
    self.ground[#self.ground + 1] = {
        x = p.x, y = p.landY,
        w = p.size * (1.4 + math.random() * 1.4), h = math.max(4, math.floor(p.size * 0.55)),
        dir = p.dir, t = 0, a = math.random(190, 235),
        r = p.r, g = p.g2, b = p.b
    }
end

function KB:update(dt)
    if not self.bottleHooked then self:installBottle() end
    dt = math.max(0, tonumber(dt) or 0)
    for i = #self.fly, 1, -1 do
        local p = self.fly[i]
        p.vy = p.vy + p.g * dt
        p.x = p.x + p.vx * dt
        p.y = p.y + p.vy * dt
        if p.air then
            p.life = p.life + dt
            if p.life >= p.maxLife then table.remove(self.fly, i) end
        elseif p.vy < 0 and p.y <= p.landY then
            p.y = p.landY
            self:land(p)
            table.remove(self.fly, i)
        end
    end
    for i = #self.ground, 1, -1 do
        local m = self.ground[i]
        m.t = m.t + dt
        if m.t >= self.LIFE then table.remove(self.ground, i) end
    end
end

function KB:drawGround()
    if #self.ground == 0 then return end
    pushStyle()
    noStroke()
    rectMode(CORNER)
    for _, m in ipairs(self.ground) do
        local a = m.a
        local left = self.LIFE - m.t
        if left < self.FADE then a = a * math.max(0, left / self.FADE) end
        if a > 1 then
            fill(m.r, m.g, m.b, a)
            local x0 = (m.dir > 0) and (m.x - m.w) or m.x
            rect(math.floor(x0), math.floor(m.y), math.floor(m.w), m.h)
        end
    end
    popStyle()
end

function KB:drawFly()
    if #self.fly == 0 then return end
    pushStyle()
    noStroke()
    rectMode(CENTER)
    for _, p in ipairs(self.fly) do
        local a = 245
        local sz = p.size
        if p.air then
            local k = p.life / p.maxLife
            a = 245 * math.max(0, 1 - k * k)
            sz = math.max(3, math.floor(p.size * (1 - 0.5 * k)))
        end
        fill(p.r, p.g2, p.b, a)
        rect(math.floor(p.x), math.floor(p.y), sz, sz)
    end
    popStyle()
end

-- Podpiecie pod butelke (osobno: Bottle moze ladowac sie pozniej niz ta karta).
function KB:installBottle()
    if self.bottleHooked or type(Bottle) ~= "table" then return end
    self.bottleHooked = true
    -- butelka: predkosc z ostatniej klatki lotu + ktora butelka wlasnie trafia
    do
        local origFlight = Bottle.updateFlight
        if type(origFlight) == "function" then
            Bottle.updateFlight = function(b, dt, ...)
                local px, py = b.x, b.y
                local r = origFlight(b, dt, ...)
                if dt and dt > 0 and px and b.x then
                    b._kbVx = (b.x - px) / dt
                    b._kbVy = (b.y - py) / dt
                end
                return r
            end
        end
        local origBottleHit = Bottle.hit
        if type(origBottleHit) == "function" then
            Bottle.hit = function(b, ...)
                local prev = KB.currentBottle
                KB.currentBottle = b
                local r = origBottleHit(b, ...)
                KB.currentBottle = prev
                return r
            end
        end
    end

end

------------------------------------------------
-- PODPIECIE (bez zmian w innych plikach)
------------------------------------------------
function KB:install()
    if self.installed or type(GroundBlood) ~= "table" or type(CombatSystem) ~= "table" then return end
    self.installed = true

    -- zapamietujemy biezacy cios, zeby wiedziec, kto uderzyl
    local origDamage = CombatSystem.damage
    CombatSystem.damage = function(cs, target, hitData, ...)
        local prev = KB.currentHit
        KB.currentHit = hitData
        local r1, r2, r3 = origDamage(cs, target, hitData, ...)
        KB.currentHit = prev
        return r1, r2, r3
    end

    local origHit = GroundBlood.triggerHitParticles
    GroundBlood.triggerHitParticles = function(gb, x, y, damage, direction, ...)
        if origHit then origHit(gb, x, y, damage, direction, ...) end
        local hd = KB.currentHit
        if KB:isKnifeHit(hd) then
            KB:spawn(gb, x, y, direction, damage)
        elseif type(hd) == "table" and hd.type == "bottle" and KB.currentBottle then
            KB:spawnBottle(gb, KB.currentBottle, x, y)
        elseif type(hd) == "table" and type(hd.source) == "table"
            and KB.BAT_UNITS[hd.source.unitType or ""] and (hd.type == nil or hd.type == "melee") then
            KB:spawnBat(x, y, direction)
        end
    end

    KB:installBottle()

    local origUpdate = GroundBlood.update
    GroundBlood.update = function(gb, dt, ...)
        if origUpdate then origUpdate(gb, dt, ...) end
        KB:update(dt)
    end

    local origDraw = GroundBlood.draw
    GroundBlood.draw = function(gb, ...)
        if origDraw then origDraw(gb, ...) end
        KB:drawGround()
    end

    local origFx = GroundBlood.drawEffects
    GroundBlood.drawEffects = function(gb, ...)
        if origFx then origFx(gb, ...) end
        KB:drawFly()
    end

    local origInit = GroundBlood.init
    GroundBlood.init = function(gb, ...)
        if origInit then origInit(gb, ...) end
        KB.fly = {}
        KB.ground = {}
    end
end

KB:install()
