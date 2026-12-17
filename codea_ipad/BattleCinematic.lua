-- BattleCinematic.lua | 2026-12-17
-- Hooligan Numer Jeden by Tomasz Ortyl
-- V4 | PRZYBLIZENIE WYLACZONE (ENABLED=false): bez zoomu i zwolnienia; zostaje tylko podpinanie kart krwi, odlamkow i ran
-- V3.3 | podpiecie kart BerthaBlast (rozrzut wybuchu Berty) i EnemyWounds (rany na przeciwnikach), gdy laduja sie przed GroundBlood / CombatSystem
-- V3.2 | podpiecie kart PixelSplat (krew na ekranie), BloodSteps (slady krwi) i KnifeBlood (krew od noza), gdy laduja sie przed ScreenBlood / GroundBlood / CombatSystem
-- V3.1 | jedna scena na 1,5 min walki (bez limitu 2 na walke)
-- V3 | scena startuje PRZED ciosem: zabojczy zamach (kij, piesc) albo lot cegly/butelki do ofiary; zwolnienie 25% od razu, duzo krwi w chwili kontaktu, upadek ofiary (przechylenie), oddalenie; tylko w tloku (min. 4 postacie obok)
-- V2 | zamrozenie klatki ciosu (zastapione w V3); bez linii pedu
-- NOWY | scena zwolnienia (tylko Codea): zoom samej areny bez HUD, winieta po bokach, pasy kinowe, wiecej krwi

------------------------------------------------
-- SCENA ZWOLNIENIA ("KILL CAM")
--
-- Gra co klatke szuka ciosu, ktory ZARAZ zabije:
--  * wrecz: postac w ataku celuje w kogos, kto ma mniej zycia niz jej cios
--    (u postaci z faza zamachu, np. Koziol: dokladnie w trakcie zamachu),
--  * rzut: cegla / butelka w locie, ktora zabije cel, na ok. 0.3 s (czasu gry) przed trafieniem.
-- Scena rusza tylko w tloku (min. 4 postacie w poblizu ofiary).
--
-- Przebieg (realny czas, maks. ok. 3 s):
--  1. najazd kamery 0.4 s, gra od razu w zwolnieniu 25% - widac zamach / lot,
--  2. trafienie: duzy wybuch krwi w punkcie kontaktu + drgniecie kamery,
--  3. ofiara pada (przechylenie i opadniecie), ok. 1 s zwolnienia po trafieniu,
--  4. oddalenie 0.5 s, tempo wraca.
-- Jesli cios nie padnie w 2 s (np. ofiara uciekla), scena sie zwija.
-- Karty dzialaja normalnie (HUD bez zoomu, zagranie = przeciagniecie w gore).
------------------------------------------------

BattleCinematic = {
    ENABLED = false,      -- przyblizenie wylaczone (nie trafialo w moment); karta zostaje do podpinania efektow krwi
    MAX_PER_BATTLE = 99,  -- bez limitu na walke; o czestotliwosci decyduje COOLDOWN
    COOLDOWN = 90.0,      -- jedna scena na 1.5 min walki (s realnego czasu miedzy scenami)
    MIN_BATTLE_TIME = 4.0,-- nie na samym starcie walki
    ZOOM = 1.75,
    SLOW = 0.25,          -- tempo gry w scenie
    T_IN = 0.40,          -- najazd kamery
    T_AFTER = 1.00,       -- ile trzymamy po trafieniu (realny czas)
    T_WAIT_MAX = 2.00,    -- maks. czekania na cios
    T_OUT = 0.50,
    T_SKIP = 0.25,
    CROWD_RADIUS = 480,
    CROWD_NEED = 4,       -- postacie w poblizu ofiary (z ofiara i napastnikiem)
    PROJ_LEAD = 0.28,     -- s lotu (czas gry) do trafienia, gdy ruszamy przy rzucie
    FALL_TIME = 0.22,     -- czas upadku w czasie gry (w zwolnieniu ok. 0.9 s)
    BAR_H = 0.085,
}

local BC = BattleCinematic

local function bcEase(t)
    t = math.max(0, math.min(1, t))
    return t * t * (3 - 2 * t)
end

local function bcAlive(u)
    return u and not u.dead and not u.removed and (u.hp or 0) > 0
end

local function bcIsBody(u)
    if not u or u.isStructure then return false end
    if u.unitType == "izzy" or u == izzy then return false end
    return true
end

function BC:reset()
    self.used = 0
    self.cool = 0
    self.clock = 0
    self.battleTime = 0
    self.scene = nil
    self.a = 0
    self.shake = 0
end

function BC:isActive()
    return self.scene ~= nil
end

function BC:canStart()
    if not self.ENABLED then return false end
    if gameState ~= "battle" then return false end
    if (self.used or 0) >= self.MAX_PER_BATTLE then return false end
    if (self.cool or 0) > 0 then return false end
    if (self.battleTime or 0) < self.MIN_BATTLE_TIME then return false end
    if GameTutorial and GameTutorial.active then return false end
    if pendingStageClearData or stageClearScreen or defeatScreen
        or pendingIzzyDefeatHandExit then return false end
    if battleCardHUD and battleCardHUD.isDiscardModalActive
        and battleCardHUD:isDiscardModalActive() then return false end
    return true
end

------------------------------------------------
-- WYKRYWANIE ZABOJCZEGO CIOSU
------------------------------------------------
function BC:crowdAround(v)
    local r2 = self.CROWD_RADIUS * self.CROWD_RADIUS
    local n = 0
    for _, list in ipairs({heroes or {}, enemies or {}}) do
        for _, u in ipairs(list) do
            if bcAlive(u) and bcIsBody(u) then
                local dx, dy = (u.x or 0) - (v.x or 0), (u.y or 0) - (v.y or 0)
                if dx * dx + dy * dy <= r2 then n = n + 1 end
            end
        end
    end
    return n
end

local function bcMeleeTarget(u)
    return u.target or u.meleeTarget or u.attackTarget or u.kickTarget
end

-- Postac w ataku, ktorej cios zabije cel.
function BC:findMeleeKill()
    for _, list in ipairs({heroes or {}, enemies or {}}) do
        for _, u in ipairs(list) do
            if bcAlive(u) and u.state == "attack" then
                local v = bcMeleeTarget(u)
                if type(v) == "table" and bcAlive(v) and bcIsBody(v) and v.team ~= u.team then
                    local dmg = tonumber(u.damage) or 0
                    local lethal = (dmg > 0 and v.hp <= dmg)
                        or (v.maxHP and v.maxHP > 0 and v.hp <= v.maxHP * 0.12)
                    local inWindup = true
                    if u.attackFrame and u.attackPrepTime then
                        inWindup = (u.attackFrame == 1)
                    end
                    if lethal and inWindup then return u, v end
                end
            end
        end
    end
    return nil
end

-- Cegla / butelka w locie, ktora zabije cel.
function BC:findProjectileKill()
    for _, list in ipairs({bricks or {}, bottles or {}}) do
        for _, p in ipairs(list) do
            if p and not p.removed and (p.state == "fly" or p.state == "flight") then
                local v = p.target
                if type(v) == "table" and bcAlive(v) and bcIsBody(v) then
                    local dmg = tonumber(p.damage) or 0
                    local total = tonumber(p.flightTime or p.duration or p.flightDuration)
                    local t = tonumber(p.timer or p.elapsed or p.t)
                    local soon = true
                    if total and t then soon = (total - t) <= self.PROJ_LEAD end
                    if dmg > 0 and v.hp <= dmg and soon then return p, v end
                end
            end
        end
    end
    return nil
end

function BC:lookForKill()
    if self.scene or not self:canStart() then return end
    local src, v = self:findProjectileKill()
    if not src then src, v = self:findMeleeKill() end
    if not src then return end
    if self:crowdAround(v) < self.CROWD_NEED then return end
    self:start(src, v)
end

------------------------------------------------
-- START / KONIEC
------------------------------------------------
function BC:start(src, victim)
    self.used = (self.used or 0) + 1
    self.scene = {
        phase = "in", s = 0, wait = 0,
        src = src, victim = victim,
        fx = victim.x or GAME_W * 0.5, fy = (victim.y or GAME_H * 0.3) + 110,
        killed = false, afterT = 0,
        lastHp = victim.hp,
        outFrom = 1, outT = self.T_OUT
    }
    if groundBlood then
        self.savedMaxParticles = groundBlood.maxParticles
        groundBlood.maxParticles = math.max(groundBlood.maxParticles or 180, 420)
    end
    self:installFall(victim)
end

function BC:finish()
    local sc = self.scene
    if sc and sc.victim then self:removeFall(sc.victim) end
    self.scene = nil
    self.a = 0
    self.shake = 0
    self.cool = self.COOLDOWN
    if groundBlood and self.savedMaxParticles then
        groundBlood.maxParticles = self.savedMaxParticles
    end
    self.savedMaxParticles = nil
end

function BC:skip()
    local sc = self.scene
    if not sc or sc.phase == "out" then return end
    sc.phase = "out"
    sc.s = 0
    sc.outFrom = self.a
    sc.outT = self.T_SKIP
end

------------------------------------------------
-- KREW W CHWILI KONTAKTU
------------------------------------------------
function BC:contactBlood(v, killing)
    if not groundBlood or not v then return end
    local sc = self.scene
    local x, y = v.x or 0, v.y or 0
    local dir = 0
    local src = sc and sc.src
    if src and src.x then dir = (x >= src.x) and 1 or -1 end
    if dir == 0 then dir = (math.random() < 0.5) and -1 or 1 end
    local n = killing and 4 or 2
    if groundBlood.triggerDeathBurst then
        for i = 1, n do
            groundBlood:triggerDeathBurst(x, y, killing and 170 or 120, (i % 3 == 0) and -dir or dir)
        end
    end
    if groundBlood.spawnBleedSpray then
        for _ = 1, (killing and 3 or 1) do groundBlood:spawnBleedSpray(x, y, dir, 120) end
    end
    if killing and groundBlood.trigger then
        for _ = 1, 3 do groundBlood:trigger(x, y, heroes, enemies) end
    end
end

-- Kazde trafienie w czasie sceny: wiecej kropel.
function BC:installBloodHooks()
    if self.bloodHooked or type(GroundBlood) ~= "table" then return end
    self.bloodHooked = true
    local origHit = GroundBlood.triggerHitParticles
    if type(origHit) == "function" then
        GroundBlood.triggerHitParticles = function(gb, x, y, damage, direction, ...)
            origHit(gb, x, y, damage, direction, ...)
            if BC.scene then
                origHit(gb, x, y, (tonumber(damage) or 1) * 2.0, direction)
            end
        end
    end
end

------------------------------------------------
-- UPADEK OFIARY (bez nowych grafik)
-- Lezace zwloki rysujemy najpierw podniesione i przechylone,
-- a potem opadaja na ziemie - wyglada jak przewracanie sie.
------------------------------------------------
function BC:installFall(v)
    if not v or v._bcFallDraw then return end
    local origDraw = v.draw
    if type(origDraw) ~= "function" then return end
    v._bcOrigDraw = rawget(v, "draw")
    v._bcFallDraw = true
    v.draw = function(self, ...)
        if self.dead and (self.deathTimer or 0) < BC.FALL_TIME then
            local k = 1 - bcEase((self.deathTimer or 0) / BC.FALL_TIME)
            local side = 1
            local sc = BC.scene
            if sc and sc.src and sc.src.x and self.x then
                side = (self.x >= sc.src.x) and 1 or -1
            end
            pushMatrix()
            translate(self.x or 0, (self.y or 0) + 40 * k)
            rotate(70 * k * side)
            translate(-(self.x or 0), -(self.y or 0))
            origDraw(self, ...)
            popMatrix()
            return
        end
        return origDraw(self, ...)
    end
end

function BC:removeFall(v)
    if not v or not v._bcFallDraw then return end
    v.draw = v._bcOrigDraw
    v._bcOrigDraw = nil
    v._bcFallDraw = nil
end

------------------------------------------------
-- UPDATE: raz na klatke, na REALNYM czasie.
------------------------------------------------
function BC:update(realDt)
    realDt = math.max(0, math.min(realDt or 0, 0.1))
    if self.battleKey ~= groundBlood then
        if self.scene then self:finish() end
        self:reset()
        self.battleKey = groundBlood
    end
    self:installBloodHooks()
    -- pikselowa krew na ekranie (osobna karta PixelSplat), gdyby ladowala sie przed ScreenBlood
    if PixelSplat and not PixelSplat.installed then PixelSplat:install() end
    if BloodSteps and not BloodSteps.installed then BloodSteps:install() end
    if KnifeBlood and not KnifeBlood.installed then KnifeBlood:install() end
    if BerthaBlast and not BerthaBlast.installed then BerthaBlast:install() end
    if EnemyWounds and not EnemyWounds.installed then EnemyWounds:install() end

    self.clock = self.clock + realDt
    if gameState == "battle" then self.battleTime = (self.battleTime or 0) + realDt end
    if (self.cool or 0) > 0 then self.cool = math.max(0, self.cool - realDt) end

    local sc = self.scene
    if not sc then
        self.a = 0
        self:lookForKill()
        return
    end

    if pendingStageClearData or stageClearScreen or defeatScreen
        or pendingIzzyDefeatHandExit or gameState ~= "battle" then
        self:skip()
    end

    local v = sc.victim
    -- kamera idzie za ofiara (lekko w strone napastnika)
    if v and v.x then
        local tx, ty = v.x, (v.y or 0) + 110
        if sc.src and sc.src.x and not sc.killed then
            tx = v.x * 0.7 + sc.src.x * 0.3
        end
        sc.fx = sc.fx + (tx - sc.fx) * math.min(1, realDt * 6)
        sc.fy = sc.fy + (ty - sc.fy) * math.min(1, realDt * 6)
    end

    -- trafienie: kazdy spadek zycia ofiary = krew w punkcie kontaktu
    if v and not sc.killed then
        if v.dead or (v.hp or 0) <= 0 then
            sc.killed = true
            self:contactBlood(v, true)
            self.shake = 0.22
        elseif (v.hp or 0) < (sc.lastHp or 0) then
            self:contactBlood(v, false)
            self.shake = 0.12
        end
        sc.lastHp = v.hp
    end

    sc.s = sc.s + realDt
    if sc.phase == "in" then
        self.a = bcEase(sc.s / self.T_IN)
        if sc.s >= self.T_IN then sc.phase = "hold"; sc.s = 0; self.a = 1 end
    elseif sc.phase == "hold" then
        self.a = 1
    end
    if sc.phase == "in" or sc.phase == "hold" then
        if sc.killed then
            sc.afterT = sc.afterT + realDt
            if sc.afterT >= self.T_AFTER and sc.phase == "hold" then
                sc.phase = "out"; sc.s = 0; sc.outFrom = 1; sc.outT = self.T_OUT
            end
        else
            sc.wait = sc.wait + realDt
            if sc.wait >= self.T_WAIT_MAX or not v or v.removed then
                self:skip()
            end
        end
    end
    if sc.phase == "out" then
        self.a = (sc.outFrom or 1) * (1 - bcEase(sc.s / (sc.outT or self.T_OUT)))
        if sc.s >= (sc.outT or self.T_OUT) then self:finish(); return end
    end

    if self.shake > 0 then self.shake = math.max(0, self.shake - realDt) end
end

-- Tempo swiata gry: zwolnienie od razu od startu sceny, na wyjsciu wraca.
function BC:battleDt(dt)
    local sc = self.scene
    if not sc then return dt end
    local k = self.SLOW
    if sc.phase == "out" then
        k = 1 + (self.SLOW - 1) * (self.a or 0)
    end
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
        local m = 10 * math.min(1, self.shake / 0.20)
        cx = cx + (math.random() * 2 - 1) * m
        cy = cy + (math.random() * 2 - 1) * m
    end
    local hw, hh = GAME_W / (2 * z), GAME_H / (2 * z)
    cx = math.max(hw, math.min(GAME_W - hw, cx))
    cy = math.max(hh, math.min(GAME_H - hh, cy))
    pushMatrix()
    translate(GAME_W * 0.5, GAME_H * 0.5)
    scale(z)
    translate(-cx, -cy)
    self.pushed = true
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
