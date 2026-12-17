-- BerthaBlast.lua | 2026-12-17
-- Hooligan Numer Jeden by Tomasz Ortyl
-- NOWY | wybuch Berty (tylko Codea): ogien rozrzuca sie w kierunku lotu Berty, a male odlamki w kolorach plomieni (czerwien, pomarancz, braz) leca dalej druga parabola, spadaja na ziemie i stygna

------------------------------------------------
-- ROZRZUT WYBUCHU BERTY
--
-- 1. Ogien: kepa pikseli ognia wyrzucona w strone lotu Berty
--    (zwykle w prawo), krotko swieci i gasnie w powietrzu.
-- 2. Odlamki: male kawalki leca dalej w ta sama strone druga, dluzsza
--    parabola, spadaja na ziemie i zostaja jako zarzace sie kropki,
--    ktore stygna (ciemnieja) i znikaja.
-- Rysowanie: same prostokaty (rect). Bez zmian w innych plikach.
------------------------------------------------

BerthaBlast = {
    FIRE_COUNT = 34,
    SHARD_COUNT = 18,
    MAX_FLY = 160,
    MAX_GROUND = 120,
    GROUND_LIFE = 3.2,
    GROUND_FADE = 1.4,
}

local BB = BerthaBlast
BB.fly = {}
BB.ground = {}

local FIRE_COLORS = {
    {255, 214, 90}, {255, 160, 40}, {240, 96, 24}, {214, 44, 20}
}
local SHARD_COLORS = {
    {200, 40, 20}, {228, 92, 26}, {150, 78, 34}, {112, 58, 28}, {176, 30, 18}
}

local function rnd(a, b) return a + math.random() * (b - a) end

function BB:spawn(b)
    local x, y = b.x or 0, b.y or 0
    local dx = (b.targetX or x) - (b.startX or x)
    local dir = (dx < 0) and -1 or 1
    local footY = y - GAME_H * 0.025 - 61

    -- 1. ogien w strone lotu
    for i = 1, self.FIRE_COUNT do
        if #self.fly >= self.MAX_FLY then table.remove(self.fly, 1) end
        local c = FIRE_COLORS[math.random(1, #FIRE_COLORS)]
        self.fly[#self.fly + 1] = {
            x = x + rnd(-20, 20), y = y + rnd(-10, 30),
            vx = dir * rnd(180, 620), vy = rnd(80, 520), g = -900,
            air = true, life = 0, maxLife = rnd(0.30, 0.65),
            size = (i <= 8) and math.random(16, 24) or math.random(9, 15),
            r = c[1], g2 = c[2], b = c[3], fire = true
        }
    end

    -- 2. odlamki: druga, dalsza parabola, laduja na ziemi
    for i = 1, self.SHARD_COUNT do
        if #self.fly >= self.MAX_FLY then table.remove(self.fly, 1) end
        local c = SHARD_COLORS[math.random(1, #SHARD_COLORS)]
        local tFly = rnd(0.55, 0.95)
        local reach = rnd(160, 520)
        local g = -1300
        local landY = footY + rnd(-45, 35)
        local y0 = y + rnd(0, 30)
        local vy = ((landY - y0) - 0.5 * g * tFly * tFly) / tFly
        self.fly[#self.fly + 1] = {
            x = x + dir * rnd(0, 20), y = y0,
            vx = dir * reach / tFly, vy = vy, g = g,
            landY = landY, life = 0,
            size = math.random(6, 11),
            r = c[1], g2 = c[2], b = c[3]
        }
    end
end

function BB:update(dt)
    if not self.berthaHooked then self:installBertha() end
    dt = math.max(0, tonumber(dt) or 0)
    for i = #self.fly, 1, -1 do
        local p = self.fly[i]
        p.vy = p.vy + p.g * dt
        p.x = p.x + p.vx * dt
        p.y = p.y + p.vy * dt
        p.life = p.life + dt
        if p.air then
            if p.life >= p.maxLife then table.remove(self.fly, i) end
        elseif p.vy < 0 and p.y <= p.landY then
            if #self.ground >= self.MAX_GROUND then table.remove(self.ground, 1) end
            self.ground[#self.ground + 1] = {
                x = p.x, y = p.landY, w = p.size + math.random(1, 5), h = math.max(3, p.size - 2),
                t = 0, r = p.r, g = p.g2, b = p.b
            }
            table.remove(self.fly, i)
        end
    end
    for i = #self.ground, 1, -1 do
        local m = self.ground[i]
        m.t = m.t + dt
        if m.t >= self.GROUND_LIFE then table.remove(self.ground, i) end
    end
end

function BB:drawGround()
    if #self.ground == 0 then return end
    pushStyle()
    noStroke()
    rectMode(CENTER)
    for _, m in ipairs(self.ground) do
        -- zarzy sie, potem stygnie do ciemnego brazu i znika
        local k = math.min(1, m.t / 1.2)
        local r = m.r + (70 - m.r) * k
        local g = m.g + (40 - m.g) * k
        local b = m.b + (24 - m.b) * k
        local a = 230
        local left = self.GROUND_LIFE - m.t
        if left < self.GROUND_FADE then a = a * math.max(0, left / self.GROUND_FADE) end
        if a > 1 then
            fill(r, g, b, a)
            rect(math.floor(m.x), math.floor(m.y), m.w, m.h)
        end
    end
    popStyle()
end

function BB:drawFly()
    if #self.fly == 0 then return end
    pushStyle()
    noStroke()
    rectMode(CENTER)
    for _, p in ipairs(self.fly) do
        local a, sz = 245, p.size
        local r, g, b = p.r, p.g2, p.b
        if p.air then
            local k = p.life / p.maxLife
            a = 245 * math.max(0, 1 - k * k)
            sz = math.max(3, math.floor(p.size * (1 - 0.6 * k)))
            -- ogien: z zoltego do czerwieni
            g = g * (1 - 0.6 * k)
        end
        fill(r, g, b, a)
        rect(math.floor(p.x), math.floor(p.y), sz, sz)
    end
    popStyle()
end

-- Podpiecie pod Berte (moze ladowac sie pozniej niz ta karta).
function BB:installBertha()
    if self.berthaHooked or type(BigBertha) ~= "table" or type(BigBertha.explode) ~= "function" then return end
    self.berthaHooked = true
    local orig = BigBertha.explode
    BigBertha.explode = function(b, ...)
        local real = (not b.didDamage) and (not b.safeReflection or b.damageHeroes)
            and not b.cameraReflection
        local prev = BB.inBlast
        BB.inBlast = b
        local r1, r2, r3 = orig(b, ...)
        BB.inBlast = prev
        if real then BB:spawn(b) end
        return r1, r2, r3
    end
end

function BB:install()
    if self.installed or type(GroundBlood) ~= "table" then return end
    self.installed = true

    local origUpdate = GroundBlood.update
    GroundBlood.update = function(gb, dt, ...)
        if origUpdate then origUpdate(gb, dt, ...) end
        BB:update(dt)
    end

    local origDraw = GroundBlood.draw
    GroundBlood.draw = function(gb, ...)
        if origDraw then origDraw(gb, ...) end
        BB:drawGround()
    end

    local origFx = GroundBlood.drawEffects
    GroundBlood.drawEffects = function(gb, ...)
        if origFx then origFx(gb, ...) end
        BB:drawFly()
    end

    local origInit = GroundBlood.init
    GroundBlood.init = function(gb, ...)
        if origInit then origInit(gb, ...) end
        BB.fly = {}
        BB.ground = {}
    end

    BB:installBertha()
end

BB:install()
