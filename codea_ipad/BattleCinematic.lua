-- BattleCinematic.lua | 2026-12-17
-- Hooligan Numer Jeden by Tomasz Ortyl
-- NOWY | scena zwolnienia przy masowych zgonach (tylko Codea): zoom samej areny bez HUD, zwolnienie do 30%, winieta po bokach, pasy kinowe, pikselowe linie pedu, wiecej krwi; maks. 2 razy na walke

------------------------------------------------
-- SCENA ZWOLNIENIA ("KILL CAM")
--
-- Kiedy: w krotkim oknie czasu padaja co najmniej 3 jednostki
-- (dowolna druzyna), albo padly 2 i obok stoi kolejna na resztce zycia.
-- Co: kamera najezdza na grupe (tylko arena, HUD zostaje), gra zwalnia,
-- z bokow wjezdza winieta i linie pedu, z gory i z dolu pasy kinowe,
-- przy kazdym trupie dodatkowy wybuch krwi i drgniecie kamery.
-- Czas sceny liczony na realnym czasie: maks. 3 s.
-- Karty dzialaja normalnie (HUD bez zoomu, zagranie = przeciagniecie w gore).
------------------------------------------------

BattleCinematic = {
    MAX_PER_BATTLE = 2,
    COOLDOWN = 10.0,      -- s realnego czasu miedzy scenami
    ZOOM = 1.6,
    SLOW = 0.30,          -- tempo gry w pelni sceny
    T_IN = 0.40,
    T_HOLD = 2.10,
    T_OUT = 0.50,
    T_SKIP = 0.25,        -- szybki powrot po dotknieciu
    WINDOW = 0.50,        -- okno liczenia zgonow
    NEED = 3,
    LOWHP_RADIUS = 360,
    LOWHP_FRAC = 0.20,
    BAR_H = 0.085,        -- pasy kinowe (czesc wysokosci planszy)
}

local BC = BattleCinematic

local function bcEase(t)
    t = math.max(0, math.min(1, t))
    return t * t * (3 - 2 * t)
end

function BC:reset()
    self.used = 0
    self.cool = 0
    self.clock = 0
    self.deaths = {}
    self.seen = setmetatable({}, {__mode = "k"})
    self.scene = nil
    self.a = 0
    self.shake = 0
    self.lines = nil
    self.lineTimer = 0
end

function BC:isActive()
    return self.scene ~= nil
end

-- Czy w tej chwili scena w ogole moze ruszyc.
function BC:canStart()
    if gameState ~= "battle" then return false end
    if (self.used or 0) >= self.MAX_PER_BATTLE then return false end
    if (self.cool or 0) > 0 then return false end
    if GameTutorial and GameTutorial.active then return false end
    if pendingStageClearData or stageClearScreen or defeatScreen
        or pendingIzzyDefeatHandExit then return false end
    if battleCardHUD and battleCardHUD.isDiscardModalActive
        and battleCardHUD:isDiscardModalActive() then return false end
    return true
end

local function bcCountsAsBody(u)
    if not u or u.isStructure then return false end
    if u.unitType == "izzy" or u == izzy then return false end
    return true
end

function BC:scanDeaths(list)
    for _, u in ipairs(list or {}) do
        if u and u.dead and not self.seen[u] then
            self.seen[u] = true
            if bcCountsAsBody(u) then
                local d = {t = self.clock, x = u.x or GAME_W * 0.5, y = u.y or GAME_H * 0.3, u = u}
                table.insert(self.deaths, d)
                if self.scene then self:onSceneDeath(d) end
            end
        end
    end
end

-- Jednostka na resztce zycia w poblizu punktu (zapowiedz kolejnego trupa).
function BC:findLowHpNear(x, y)
    local r2 = self.LOWHP_RADIUS * self.LOWHP_RADIUS
    for _, list in ipairs({heroes or {}, enemies or {}}) do
        for _, u in ipairs(list) do
            if u and not u.dead and not u.removed and bcCountsAsBody(u)
                and (u.maxHP or 0) > 0 and (u.hp or 0) > 0
                and u.hp <= u.maxHP * self.LOWHP_FRAC then
                local dx, dy = (u.x or 0) - x, (u.y or 0) - y
                if dx * dx + dy * dy <= r2 then return u end
            end
        end
    end
    return nil
end

function BC:checkTrigger()
    -- wyrzucamy stare zgony z okna
    local keep = {}
    for _, d in ipairs(self.deaths) do
        if self.clock - d.t <= self.WINDOW then table.insert(keep, d) end
    end
    self.deaths = keep
    if self.scene or not self:canStart() then return end
    local n = #self.deaths
    if n < 2 then return end
    local sx, sy = 0, 0
    for _, d in ipairs(self.deaths) do sx = sx + d.x; sy = sy + d.y end
    local cx, cy = sx / n, sy / n
    local extra = nil
    if n < self.NEED then
        extra = self:findLowHpNear(cx, cy)
        if not extra then return end
        cx = (cx * n + (extra.x or cx)) / (n + 1)
        cy = (cy * n + (extra.y or cy)) / (n + 1)
    end
    self:start(cx, cy)
end

function BC:start(fx, fy)
    self.used = (self.used or 0) + 1
    self.scene = {
        phase = "in", s = 0,
        fx = fx, fy = fy + 120,   -- punkt na wysokosci tulowia, nie stop
        outFrom = 1, outT = self.T_OUT
    }
    self.lineTimer = 0
    self.lines = nil
    -- wieksza pula kropli na czas sceny
    if groundBlood then
        self.savedMaxParticles = groundBlood.maxParticles
        groundBlood.maxParticles = math.max(groundBlood.maxParticles or 180, 380)
    end
    -- trupy, ktore uruchomily scene, tez dostaja mocniejsza krew
    for _, d in ipairs(self.deaths) do self:bloodBurst(d.x, d.y, true) end
end

function BC:finish()
    self.scene = nil
    self.a = 0
    self.shake = 0
    self.cool = self.COOLDOWN
    self.deaths = {}
    if groundBlood and self.savedMaxParticles then
        groundBlood.maxParticles = self.savedMaxParticles
    end
    self.savedMaxParticles = nil
end

-- Szybki powrot (koniec walki, porazka).
function BC:skip()
    local sc = self.scene
    if not sc or sc.phase == "out" then return end
    sc.phase = "out"
    sc.s = 0
    sc.outFrom = self.a
    sc.outT = self.T_SKIP
end

function BC:bloodBurst(x, y, big)
    if not groundBlood then return end
    local dir = (math.random() < 0.5) and -1 or 1
    if groundBlood.triggerDeathBurst then
        groundBlood:triggerDeathBurst(x, y, big and 150 or 110, dir)
        groundBlood:triggerDeathBurst(x, y, 90, -dir)
    end
    -- dodatkowe plamy na ziemi (plama sama losuje szanse)
    if groundBlood.trigger then
        for _ = 1, 2 do groundBlood:trigger(x, y, heroes, enemies) end
    end
end

function BC:onSceneDeath(d)
    self:bloodBurst(d.x, d.y, false)
    self.shake = 0.20
end

-- Wiecej krwi przy kazdym trafieniu w czasie sceny.
function BC:installBloodHooks()
    if self.bloodHooked or type(GroundBlood) ~= "table" then return end
    self.bloodHooked = true
    local origHit = GroundBlood.triggerHitParticles
    if type(origHit) == "function" then
        GroundBlood.triggerHitParticles = function(gb, x, y, damage, direction, ...)
            origHit(gb, x, y, damage, direction, ...)
            if BC.scene then
                origHit(gb, x, y, (tonumber(damage) or 1) * 1.6, direction)
            end
        end
    end
end

------------------------------------------------
-- UPDATE: raz na klatke, na REALNYM czasie.
-- Wolane z beginWorld (arena rysowana co klatke), wiec scena
-- konczy sie poprawnie nawet przy koncu walki.
------------------------------------------------
function BC:update(realDt)
    realDt = math.max(0, math.min(realDt or 0, 0.1))
    -- nowa walka = nowy groundBlood
    if self.battleKey ~= groundBlood then
        if self.scene then self:finish() end
        self:reset()
        self.battleKey = groundBlood
    end
    self:installBloodHooks()

    self.clock = self.clock + realDt
    if (self.cool or 0) > 0 then self.cool = math.max(0, self.cool - realDt) end

    self:scanDeaths(heroes)
    self:scanDeaths(enemies)
    self:checkTrigger()

    local sc = self.scene
    if not sc then self.a = 0; return end

    -- koniec walki / porazka / modal w trakcie sceny: wychodzimy szybko
    if pendingStageClearData or stageClearScreen or defeatScreen
        or pendingIzzyDefeatHandExit or gameState ~= "battle" then
        self:skip()
    end

    sc.s = sc.s + realDt
    if sc.phase == "in" then
        self.a = bcEase(sc.s / self.T_IN)
        if sc.s >= self.T_IN then sc.phase = "hold"; sc.s = 0; self.a = 1 end
    elseif sc.phase == "hold" then
        self.a = 1
        if sc.s >= self.T_HOLD then sc.phase = "out"; sc.s = 0; sc.outFrom = 1; sc.outT = self.T_OUT end
    else
        self.a = (sc.outFrom or 1) * (1 - bcEase(sc.s / (sc.outT or self.T_OUT)))
        if sc.s >= (sc.outT or self.T_OUT) then self:finish(); return end
    end

    if self.shake > 0 then self.shake = math.max(0, self.shake - realDt) end

    -- linie pedu: nowy uklad co ~0.07 s (komiksowe migotanie)
    self.lineTimer = (self.lineTimer or 0) - realDt
    if self.lineTimer <= 0 then
        self.lineTimer = 0.07
        self:buildLines()
    end
end

-- Tempo swiata gry w czasie sceny.
function BC:battleDt(dt)
    if not self.scene then return dt end
    local k = 1 + (self.SLOW - 1) * (self.a or 0)
    return (dt or 0) * k
end

------------------------------------------------
-- RYSOWANIE
------------------------------------------------
function BC:beginWorld()
    -- arena bywa rysowana 2x w jednej klatce: czas liczymy tylko raz
    local stamp = ElapsedTime or 0
    if self.lastStamp ~= stamp then
        self.lastStamp = stamp
        self:update(DeltaTime or 0)
    end
    self.pushed = false
    local a = self.a or 0
    if not self.scene or a <= 0.001 then return end
    local z = 1 + (self.ZOOM - 1) * a
    local sc = self.scene
    local cx = GAME_W * 0.5 + (sc.fx - GAME_W * 0.5) * a
    local cy = GAME_H * 0.5 + (sc.fy - GAME_H * 0.5) * a
    if self.shake > 0 then
        local m = 9 * (self.shake / 0.20)
        cx = cx + (math.random() * 2 - 1) * m
        cy = cy + (math.random() * 2 - 1) * m
    end
    -- kamera nie wyjezdza poza plansze (bez czarnych dziur na brzegach)
    local hw, hh = GAME_W / (2 * z), GAME_H / (2 * z)
    cx = math.max(hw, math.min(GAME_W - hw, cx))
    cy = math.max(hh, math.min(GAME_H - hh, cy))
    pushMatrix()
    translate(GAME_W * 0.5, GAME_H * 0.5)
    scale(z)
    translate(-cx, -cy)
    self.pushed = true
end

function BC:buildLines()
    local sc = self.scene
    if not sc then return end
    local lines = {}
    for side = -1, 1, 2 do
        for i = 1, 9 do
            local y = GAME_H * (0.12 + 0.76 * math.random())
            local x0 = (side < 0) and 0 or GAME_W
            table.insert(lines, {
                x0 = x0, y0 = y,
                len = 220 + math.random() * 380,
                w = (math.random() < 0.35) and 12 or 6,
                tx = GAME_W * 0.5, ty = GAME_H * 0.45,
                alpha = 120 + math.random() * 90
            })
        end
    end
    self.lines = lines
end

function BC:drawOverlay(a)
    pushStyle()
    noStroke()
    rectMode(CORNER)

    -- WINIETA PO BOKACH: schodki pikseli, bez nakladania sie prostokatow
    local steps = 8
    local sw = GAME_W * 0.024
    for i = 1, steps do
        local al = 175 * a * (1 - (i - 1) / steps)
        fill(0, 0, 0, al)
        rect((i - 1) * sw, 0, sw, GAME_H)
        rect(GAME_W - i * sw, 0, sw, GAME_H)
    end

    -- LINIE PEDU z bokow, w strone srodka
    if self.lines then
        lineCapMode(SQUARE)
        for _, l in ipairs(self.lines) do
            local dx, dy = l.tx - l.x0, l.ty - l.y0
            local d = math.sqrt(dx * dx + dy * dy)
            if d > 1 then
                local len = l.len * a
                local ex, ey = l.x0 + dx / d * len, l.y0 + dy / d * len
                stroke(255, 255, 255, l.alpha * a)
                strokeWidth(l.w)
                line(l.x0, l.y0, ex, ey)
            end
        end
        noStroke()
    end

    -- PASY KINOWE: wjezdzaja z gory i z dolu
    local bh = GAME_H * self.BAR_H * a
    fill(0, 0, 0, 255)
    rect(-10, -10, GAME_W + 20, bh + 10)
    rect(-10, GAME_H - bh, GAME_W + 20, bh + 10)
    popStyle()
end

function BC:endWorld()
    if self.pushed then
        popMatrix()
        self.pushed = false
    end
    local a = self.a or 0
    if self.scene and a > 0.001 then
        self:drawOverlay(a)
    end
end

BC:reset()
