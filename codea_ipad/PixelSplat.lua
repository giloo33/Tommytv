-- PixelSplat.lua | 2026-12-17
-- Hooligan Numer Jeden by Tomasz Ortyl
-- NOWY | krew na ekranie w stylu pikseli (tylko Codea): losowa plama co ok. 3 min walki przy trafieniu, sciekajace krople, powolne blakniecie; stara krew na ekranie (PNG blood_01-04 i duzy piksel) wylaczona

------------------------------------------------
-- PIKSELOWA PLAMA KRWI NA EKRANIE
--
-- Kazda plama jest losowana z kratek: okragly srodek z poszarpanym
-- brzegiem i kilkoma dziurami, promienie (smugi), rozrzucone kropelki
-- oraz 2-3 krople, ktore powoli scieka w dol. Potem plama blaknie.
-- Pojawia sie przy trafieniu, gdy od poprzedniej minelo ok. 3 min walki
-- (losowo 150-210 s czasu walki).
-- Rysowanie: same prostokaty (rect), bez mesh i bez obrazkow w tle.
------------------------------------------------

PixelSplat = {
    INTERVAL_MIN = 150,   -- s czasu walki miedzy plamami
    INTERVAL_MAX = 210,
    CELL = 16,            -- rozmiar piksela plamy (plansza 2560x1440)
    HOLD = 1.6,           -- pelna widocznosc (s)
    FADE = 2.6,           -- blakniecie (s)
    ALPHA = 235,
    DRIP_TIME = 2.2,      -- czas sciekania kropli
}

local PS = PixelSplat
-- Codea (Lua 5.4) nie ma math.atan2, LuaJIT ma; math.atan(y, x) dziala w 5.4
local psAtan2 = math.atan2 or math.atan

function PS:resetTimer()
    self.timer = 0
    self.nextAt = self.INTERVAL_MIN + math.random() * (self.INTERVAL_MAX - self.INTERVAL_MIN)
end

-- Losowanie ksztaltu plamy. Zwraca liste wierszy: {y, x0, x1, tone}.
function PS:buildShape()
    local cells = {}
    local function put(cx, cy, tone)
        local k = cx .. ":" .. cy
        if not cells[k] then cells[k] = {cx, cy, tone or 1} end
    end
    local function cut(cx, cy) cells[cx .. ":" .. cy] = nil end

    local R = 7 + math.random() * 3
    -- nieregularny brzeg: kilka fal o losowej fazie
    local h = {}
    for i = 1, 3 do h[i] = {math.random() * math.pi * 2, 0.10 + math.random() * 0.12} end
    local function radius(a)
        local r = 1
        for i, w in ipairs(h) do r = r + math.sin(a * (i + 2) + w[1]) * w[2] end
        return R * r
    end
    local span = math.ceil(R * 1.5)
    for cy = -span, span do
        for cx = -span, span do
            local d = math.sqrt(cx * cx + cy * cy)
            if d <= radius(psAtan2(cy, cx)) then
                put(cx, cy, (math.random() < 0.10) and 2 or 1)
            end
        end
    end
    -- dziury przy brzegu (jak w pixel arcie)
    for _ = 1, math.random(3, 6) do
        local a = math.random() * math.pi * 2
        local d = radius(a) * (0.70 + math.random() * 0.25)
        cut(math.floor(math.cos(a) * d + 0.5), math.floor(math.sin(a) * d + 0.5))
    end
    -- promienie / smugi
    for _ = 1, math.random(5, 8) do
        local a = math.random() * math.pi * 2
        local len = radius(a) * (1.25 + math.random() * 0.75)
        local start = radius(a) * 0.8
        local step = 0.6
        local d = start
        while d <= len do
            local cx = math.floor(math.cos(a) * d + 0.5)
            local cy = math.floor(math.sin(a) * d + 0.5)
            -- przerwy w smudze
            if math.random() > 0.18 then put(cx, cy, 1) end
            d = d + step
        end
    end
    -- rozrzucone kropelki (pojedyncze i podwojne)
    for _ = 1, math.random(22, 34) do
        local a = math.random() * math.pi * 2
        local d = R * (1.15 + math.random() * 1.15)
        local cx = math.floor(math.cos(a) * d + 0.5)
        local cy = math.floor(math.sin(a) * d + 0.5)
        put(cx, cy, 1)
        if math.random() < 0.30 then
            if math.random() < 0.5 then put(cx + 1, cy, 1) else put(cx, cy - 1, 1) end
        end
    end

    -- krople: kolumny od dolnego brzegu srodka
    local drips = {}
    for _ = 1, math.random(2, 3) do
        local cx = math.floor((math.random() * 1.2 - 0.6) * R + 0.5)
        -- najnizsza kratka srodka w tej kolumnie
        local low = 0
        for cy = -span, span do
            if cells[cx .. ":" .. cy] and cy < low then low = cy end
        end
        drips[#drips + 1] = {x = cx, y0 = low, len = 4 + math.random(0, 7),
                             w = (math.random() < 0.3) and 2 or 1}
    end

    -- skladamy w poziome odcinki (mniej prostokatow przy rysowaniu)
    local rows = {}
    for _, c in pairs(cells) do
        rows[c[2]] = rows[c[2]] or {}
        rows[c[2]][c[1]] = c[3]
    end
    local runs = {}
    for cy, row in pairs(rows) do
        local xs = {}
        for cx in pairs(row) do xs[#xs + 1] = cx end
        table.sort(xs)
        local i = 1
        while i <= #xs do
            local x0, tone = xs[i], row[xs[i]]
            local x1 = x0
            while i < #xs and xs[i + 1] == x1 + 1 and row[xs[i + 1]] == tone do
                i = i + 1
                x1 = xs[i]
            end
            runs[#runs + 1] = {cy, x0, x1, tone}
            i = i + 1
        end
    end
    return runs, drips
end

function PS:spawn()
    local runs, drips = self:buildShape()
    local cell = self.CELL * (0.85 + math.random() * 0.4)
    self.splat = {
        x = GAME_W * (0.16 + math.random() * 0.68),
        y = GAME_H * (0.34 + math.random() * 0.42),
        cell = math.floor(cell),
        runs = runs, drips = drips,
        t = 0,
        r = math.random(178, 200), g = math.random(6, 16), b = math.random(12, 22)
    }
end

------------------------------------------------
-- PODPIECIE POD ScreenBlood (bez zmian w innych plikach)
------------------------------------------------
function PS:install()
    if self.installed or type(ScreenBlood) ~= "table" then return end
    self.installed = true
    self:resetTimer()

    local origTrigger = ScreenBlood.trigger
    ScreenBlood.trigger = function(sb, ...)
        -- stara krew na ekranie wylaczona (PNG i duzy piksel)
        sb.chance = 0
        sb.pixelChance = 0
        if (PS.timer or 0) >= (PS.nextAt or 1e9) and not PS.splat then
            PS:spawn()
            PS:resetTimer()
        end
        if origTrigger then return origTrigger(sb, ...) end
    end

    local origUpdate = ScreenBlood.update
    ScreenBlood.update = function(sb, dt, ...)
        local d = math.max(0, tonumber(dt) or 0)
        if not (GameTutorial and GameTutorial.active) then
            PS.timer = (PS.timer or 0) + d
        end
        -- plama bleknie w realnym czasie (rowniez w scenie zwolnienia)
        local real = math.max(0, math.min(DeltaTime or d, 0.1))
        local s = PS.splat
        if s then
            s.t = s.t + real
            if s.t >= PS.HOLD + PS.FADE then PS.splat = nil end
        end
        if origUpdate then return origUpdate(sb, dt, ...) end
    end

    local origDraw = ScreenBlood.draw
    ScreenBlood.draw = function(sb, ...)
        if origDraw then origDraw(sb, ...) end
        PS:draw()
    end

    local origInit = ScreenBlood.init
    ScreenBlood.init = function(sb, ...)
        if origInit then origInit(sb, ...) end
        -- nowa walka: nowe odliczanie, bez starej plamy
        PS.splat = nil
        PS:resetTimer()
    end
end

function PS:draw()
    local s = self.splat
    if not s then return end
    local a = self.ALPHA
    if s.t > self.HOLD then
        local k = (s.t - self.HOLD) / self.FADE
        a = a * math.max(0, 1 - k)
    end
    if a <= 1 then return end
    local c = s.cell
    pushStyle()
    noStroke()
    rectMode(CORNER)
    -- odrobina wiekszej przezroczystosci w ciemniejszych kratkach
    for _, run in ipairs(s.runs) do
        if run[4] == 2 then
            fill(s.r - 40, s.g, s.b, a)
        else
            fill(s.r, s.g, s.b, a)
        end
        rect(s.x + run[2] * c, s.y + run[1] * c, (run[3] - run[2] + 1) * c, c)
    end
    -- krople: rosna w dol przez DRIP_TIME
    local grow = math.min(1, s.t / self.DRIP_TIME)
    fill(s.r, s.g, s.b, a)
    for _, d in ipairs(s.drips) do
        local len = math.floor(d.len * grow + 0.5)
        if len > 0 then
            rect(s.x + d.x * c, s.y + (d.y0 - len) * c, c * d.w, len * c)
        end
    end
    popStyle()
end

PS:resetTimer()
PS:install()
