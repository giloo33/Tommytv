-- RainLayer.lua | 2026-12-12
-- Hooligan Numer Jeden by Tomasz Ortyl
-- RAIN 25% | deszcz losowany raz na arene: 25% (areny 1-12, Wolna Arena), final nigdy
RainLayer = class()

function RainLayer:init()
    self.drops = {}
    self.dropCount = 105
    self.wind = -0.16
    self.minSpeed = 720
    self.maxSpeed = 1220

    for i = 1, self.dropCount do
        self.drops[i] = self:createDrop(true)
    end
end

function RainLayer:createDrop(randomY)
    local depth = math.random()
    local speed = self.minSpeed + (self.maxSpeed - self.minSpeed) * depth
    local length = 8 + math.floor(depth * 16)
    local alpha = math.min(255, (38 + math.floor(depth * 58)) * 2)
    local width = depth > 0.72 and 3 or 2

    return {
        x = math.random(0, GAME_W),
        y = randomY and math.random(0, GAME_H) or (GAME_H + math.random(20, 180)),
        speed = speed,
        length = length,
        alpha = alpha,
        width = width,
        drift = self.wind * speed
    }
end

-- Deszcz losowany raz na arene przy pierwszej klatce walki:
-- areny 1-12 i Wolna Arena 25%, final (Bolo) nigdy.
RAIN_CHANCE = 0.25
function RainLayer:isFinalArena()
    return activeMapBattleNodeType == "boss"
        or activeMapBattleNodeType == "developer_bolo_test"
        or developerBossTestActive == true
end

function RainLayer:update(dt)
    if self.rainOn == nil then
        self.rainOn = (not self:isFinalArena()) and math.random() < RAIN_CHANCE
    end
    if not self.rainOn then return end
    dt = math.max(0, dt or 0)

    for i = 1, #self.drops do
        local d = self.drops[i]
        d.x = d.x + d.drift * dt
        d.y = d.y - d.speed * dt

        if d.y < -40 or d.x < -80 then
            self.drops[i] = self:createDrop(false)
            self.drops[i].x = math.random(0, GAME_W + 120)
        elseif d.x > GAME_W + 80 then
            d.x = -20
        end
    end
end

function RainLayer:draw()
    if not self.rainOn then return end
    if not self.drops or #self.drops == 0 then return end

    pushStyle()
    noSmooth()
    lineCapMode(SQUARE)

    for i = 1, #self.drops do
        local d = self.drops[i]

        stroke(190, 205, 220, d.alpha)
        strokeWidth(d.width)

        local x1 = math.floor(d.x + 0.5)
        local y1 = math.floor(d.y + 0.5)
        local x2 = math.floor(d.x + self.wind * d.length + 0.5)
        local y2 = math.floor(d.y - d.length + 0.5)

        line(x1, y1, x2, y2)
    end

    popStyle()
end
