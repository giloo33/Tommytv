-- Ethan.lua | 2026-11-30
-- Hooligan Numer Jeden by Tomasz Ortyl
-- TARGET CAPS V1 | breakers reserve Maria 3 / Anna 3 / Franco 2 / rangers 2, then nearest (cap 3); BLEED intercept only within 400 px, max 3
-- FAN APPROACH V1 | far from the target Ethan keeps his entry lane, converges only near it (no snake)
-- WAVE ENTRY BIAS V1 | Ethan special AI keeps TOP/BOTTOM on first approach
-- Ethan.lua | 2026-09-03 21:19
-- ETHAN DEAD/DRAG FIX V2 | asset.ethan_dead_01 + asset.ethan_drag_01
-- ENEMY ETHAN
-- Zastepuje tylko ENEMY Joblessa. HERO Jobless pozostaje osobna klasa.
-- Assety ethan_* sa przygotowane bazowo w LEWO, dlatego Ethan nie korzysta
-- ze starego lustrzanego facing citizen_* z EnemyJobless.lua.

Ethan = class(Unit)

function Ethan:init()
    Unit.init(
        self,
        GAME_W + GAME_W * 0.08,
        GAME_H * 0.30
    )

    ------------------------------------------------
    -- IDENTYFIKACJA
    ------------------------------------------------

    self.unitType = "ethan"
    self.team = "enemy"
    self.isMelee = true

    ------------------------------------------------
    -- WEJSCIE PRZEZ FURTKE
    ------------------------------------------------

    self.stageEntryComplete = false
    self.stageEntryY = StageLayout.randomEnemyExitY()

    -- ethan_* bazowo patrzy w LEWO. Draw Ethana nie odbija sprite'a.
    self.entryFacing = 1
    self.facing = 1

    ------------------------------------------------
    -- STATYSTYKI
    ------------------------------------------------

    self.maxHP = 50
    self.hp = self.maxHP

    self.punchDamage = 10
    self.kickDamage = 20
    self.bottleDamage = 10

    -- Szybki i agresywny, zblizony tempem do starego Enemy Joblessa.
    self.speedStat = 8
    self.scale = 1.50
    self.moveSpeed = GAME_W * 0.13

    self.minY = StageLayout.moveMinY
    self.maxY = StageLayout.moveMaxY

    self.attackDistanceX =
        GAME_W * (Unit.MELEE_RANGE_X_RATIO or 0.045)

    self.attackDistanceY =
        GAME_H * (Unit.MELEE_RANGE_Y_RATIO or 0.030)

    ------------------------------------------------
    -- BREAKTHROUGH / PRZEBIJANIE LINII
    -- 2/3 Ethanow przy spawnie dostaje role BREAKER.
    -- Breaker nie zatrzymuje sie celowo na pierwszej linii HERO:
    -- probuje przejsc przez zamieszanie przy Fence i dostac sie do zaplecza.
    -- Priorytet: IZZY; pobliski BLEED przechwytuje BREAKERA.
    -- Losowanie jest stale dla konkretnego Ethana przez cale jego zycie.
    -- TACTICAL WALL / MUR z karty HERO nadal jest twarda granica w Main.lua.
    ------------------------------------------------

    self.pushMode = (math.random(1, 3) <= 2)
    self.breakthroughMode = self.pushMode
    self.preferredLine = nil
    self.bleedInterceptTarget = nil

    if self.pushMode then
        self.preferredLine = (math.random(1, 2) == 1) and 2 or 3
    end

    ------------------------------------------------
    -- FLANKOWANIE
    ------------------------------------------------

    self.flankMode = false
    self.flankSide = (math.random(1, 2) == 1) and -1 or 1
    self.flankReached = false
    self.flankOffsetX = GAME_W * 0.055
    self.flankOffsetY = GAME_H * 0.075

    ------------------------------------------------
    -- CEL
    ------------------------------------------------

    self.target = nil

    ------------------------------------------------
    -- GRAFIKI
    ------------------------------------------------

    self.idleFrames = {
        asset.ethan_idle_01,
        asset.ethan_idle_02 or asset.ethan_idle_01
    }

    self.walkFrames = {
        asset.ethan_walk_01 or asset.ethan_idle_01,
        asset.ethan_walk_02 or asset.ethan_walk_01 or asset.ethan_idle_01,
        asset.ethan_walk_03 or asset.ethan_walk_01 or asset.ethan_idle_01,
        asset.ethan_walk_04 or asset.ethan_walk_01 or asset.ethan_idle_01
    }

    self.punchFrame =
        asset.ethan_punch_01 or asset.ethan_idle_01

    self.kickFrame =
        asset.ethan_kick_01 or self.punchFrame or asset.ethan_idle_01

    self.throwFrames = {
        asset.ethan_throw_01 or asset.ethan_idle_01,
        asset.ethan_throw_02 or asset.ethan_throw_01 or asset.ethan_idle_01
    }

    -- Do czasu dodania dedykowanych klatek dead/drag Ethan korzysta
    -- z ostatniej bezpiecznej pozy. Nie dziedziczymy citizen_*.
    self.deadFrame = asset.ethan_dead_01
    self.dragFrame = asset.ethan_drag_01

    self.isDragged = false
    self.draggedBy = nil
    self.preDragState = nil

    ------------------------------------------------
    -- ANIMACJA IDLE / WALK
    ------------------------------------------------

    self.idleFrame = 1
    self.idleTimer = 0
    self.idleFrameTime = 0.24

    self.walkFrame = 1
    self.walkTimer = 0
    self.walkFrameTime = 0.10

    ------------------------------------------------
    -- COMBO PUNCH -> 0.25 s -> KICK -> ODSKOK
    ------------------------------------------------

    self.comboPhase = nil
    self.comboTimer = 0
    self.punchHitDelay = 0.12
    self.punchToKickDelay = 0.25
    self.kickHoldTime = 0.18
    self.didPunch = false
    self.didKick = false

    self.backstepDistance = GAME_W * 0.055
    self.backstepRemaining = 0
    self.backstepSpeed = self.moveSpeed * 0.90

    ------------------------------------------------
    -- RZUT BUTELKA
    -- Normalna butelka: 10 DMG, bez bleed/stun/statusow.
    ------------------------------------------------

    self.throwCooldown = 2.20
    self.throwTimer = math.random() * self.throwCooldown
    self.throwDecisionTimer = 0
    self.throwDecisionInterval = 0.55
    self.throwChance = 0.45
    self.throwMinDistance = GAME_W * 0.11
    self.throwMaxDistance = GAME_W * 0.36
    self.throwPrepTime = 0.16
    self.throwHoldTime = 0.25
    self.throwPhase = nil
    self.throwAnimTimer = 0
    self.throwTarget = nil
    self.throwReleased = false

    ------------------------------------------------
    -- STANDARD ZWLOK
    ------------------------------------------------

    self.corpseDuration = 3.0
    self.fadeDuration = 2.0
end


function Ethan:hasTarget()
    return
        self.target ~= nil
        and self.target.isAlive
        and self.target:isAlive()
end


function Ethan:isTargetInAttackRange()
    if not self:hasTarget() then
        return false
    end

    local dx = math.abs(self.target.x - self.x)
    local dy = math.abs(self.target.y - self.y)

    return
        dx <= self.attackDistanceX
        and dy <= self.attackDistanceY
end


function Ethan:updateIdleAnimation(dt)
    self.idleTimer = self.idleTimer + dt

    while self.idleTimer >= self.idleFrameTime do
        self.idleTimer = self.idleTimer - self.idleFrameTime
        self.idleFrame = self.idleFrame + 1

        if self.idleFrame > #self.idleFrames then
            self.idleFrame = 1
        end
    end
end


function Ethan:updateWalkAnimation(dt)
    self.walkTimer = self.walkTimer + dt

    while self.walkTimer >= self.walkFrameTime do
        self.walkTimer = self.walkTimer - self.walkFrameTime
        self.walkFrame = self.walkFrame + 1

        if self.walkFrame > #self.walkFrames then
            self.walkFrame = 1
        end
    end
end


------------------------------------------------
-- WYBOR CELU
------------------------------------------------

function Ethan:isSupportHero(hero)
    if not hero then return false end

    if type(getHeroDevelopmentClass) == "function" then
        return getHeroDevelopmentClass(hero) == "support"
    end

    local id = hero.summonType or hero.unitType
    return id == "maria" or id == "anna"
end

function Ethan:findPriorityMaria(heroTargets)
    for _,hero in ipairs(heroTargets or {}) do
        if hero
        and not hero.removed
        and hero.isAlive
        and hero:isAlive()
        and (hero.summonType == "maria" or hero.unitType == "maria")
        then
            return hero
        end
    end
    return nil
end


function Ethan:chooseClosestY(candidates)
    local best = nil
    local bestDY = math.huge

    for _,hero in ipairs(candidates or {}) do
        local dy = math.abs((hero.y or 0) - (self.y or 0))
        if not best or dy < bestDY then
            best = hero
            bestDY = dy
        end
    end

    return best
end


------------------------------------------------
-- PRZYDZIAL CELOW (limity na jeden cel)
------------------------------------------------
ETHAN_TARGETING = {
    caps = {maria = 3, anna = 3, franco = 2, ranged = 2},
    nearestCap = 3,          -- zwykly wybor / przepelnienie: max Ethanow na hero
    bleedRadius = 400,       -- BLEED przechwytuje tylko Ethana w tym promieniu
    bleedCap = 3,            -- max Ethanow na jednym hero BLEED
    breakthroughToggle = 0   -- bez rangerow/supportu: co drugi na Izzy
}

local function ethanHeroAlive(hero)
    return hero and not hero.removed and not hero._carriedByHeroBin and not hero.isDragged
        and hero.isAlive and hero:isAlive()
end

local function ethanHeroId(hero)
    return hero and (hero.summonType or hero.unitType) or nil
end

-- Ilu INNYCH zywych Ethanow ma ten cel (pole: target / bleedInterceptTarget).
function Ethan:countEthansOn(hero, field)
    local n = 0
    for _, e in ipairs(enemies or {}) do
        if e ~= self and e.unitType == "ethan" and not e.removed
            and e.isAlive and e:isAlive() and e[field or "target"] == hero then
            n = n + 1
        end
    end
    return n
end

function Ethan:nearestWithCap(list, cap)
    local best, bestD
    for _, hero in ipairs(list) do
        if not cap or self:countEthansOn(hero) < cap then
            local dx, dy = (hero.x or 0) - self.x, (hero.y or 0) - self.y
            local d = dx * dx + dy * dy
            if not best or d < bestD then best, bestD = hero, d end
        end
    end
    return best
end

-- Przepelnienie: hero z najmniejsza liczba Ethanow (remis = najblizszy).
function Ethan:leastTargeted(list)
    local best, bestN, bestD
    for _, hero in ipairs(list) do
        local n = self:countEthansOn(hero)
        local dx, dy = (hero.x or 0) - self.x, (hero.y or 0) - self.y
        local d = dx * dx + dy * dy
        if not best or n < bestN or (n == bestN and d < bestD) then
            best, bestN, bestD = hero, n, d
        end
    end
    return best
end

function Ethan:livingHeroList(heroTargets)
    local list, seen = {}, {}
    local function add(hero)
        if hero and not seen[hero] and ethanHeroAlive(hero) then
            seen[hero] = true
            list[#list+1] = hero
        end
    end
    for _, hero in ipairs(heroes or {}) do add(hero) end
    for _, hero in ipairs(heroTargets or {}) do add(hero) end
    return list
end

-- BREAKER: hero BLEED na drodze (promien) przechwytuje Ethana, max N na jednego.
-- Keep the selected interceptor until death or temporary unavailability.
function Ethan:isBleedInterceptor(hero)
    if not hero or hero.removed or hero._carriedByHeroBin or hero.isDragged or not hero.isAlive or not hero:isAlive() then
        return false
    end
    if type(getHeroDevelopmentClass) == "function" then
        return getHeroDevelopmentClass(hero) == "bleed"
    end
    local id = hero.summonType or hero.unitType
    return id == "wariat" or id == "krakowiak" or id == "varsaw_boy"
end

function Ethan:findNearbyBleedInterceptor(heroTargets)
    if not self.pushMode then return nil end
    if self:isBleedInterceptor(self.bleedInterceptTarget) then
        return self.bleedInterceptTarget
    end
    self.bleedInterceptTarget = nil

    local best, bestDistance = nil, math.huge
    local seen = {}
    local function consider(hero)
        if not hero or seen[hero] then return end
        seen[hero] = true
        if self:isBleedInterceptor(hero) then
            local dx = (hero.x or 0) - (self.x or 0)
            local dy = (hero.y or 0) - (self.y or 0)
            local distance = dx * dx + dy * dy
            local r = ETHAN_TARGETING.bleedRadius
            if distance < bestDistance and distance <= r * r
                and self:countEthansOn(hero) < ETHAN_TARGETING.bleedCap then
                best, bestDistance = hero, distance
            end
        end
    end
    -- Global membership prevents a filtered target pool hiding a living BLEED.
    for _,hero in ipairs(heroes or {}) do consider(hero) end
    for _,hero in ipairs(heroTargets or {}) do consider(hero) end
    if best then self.bleedInterceptTarget = best end
    return best
end

function Ethan:chooseBreakerTarget(heroTargets)
    local interceptor=self:findNearbyBleedInterceptor(heroTargets)
    if interceptor then return interceptor,true end

    -- Raz zarezerwowany cel trzymamy do jego smierci / niedostepnosci.
    if self._reservedTarget and ethanHeroAlive(self._reservedTarget) then
        return self._reservedTarget,false
    end
    self._reservedTarget = nil

    local cfg = ETHAN_TARGETING
    local all = self:livingHeroList(heroTargets)
    local others, maria, anna, franco, ranged = {}, {}, {}, {}, {}
    local izzyUnit = nil
    for _, hero in ipairs(all) do
        local id = ethanHeroId(hero)
        if hero == izzy or id == "izzy" then
            izzyUnit = hero
        else
            others[#others+1] = hero
            if id == "maria" then maria[#maria+1] = hero
            elseif id == "anna" then anna[#anna+1] = hero
            elseif id == "franco" then franco[#franco+1] = hero
            elseif self:isRangedHero(hero) then ranged[#ranged+1] = hero end
        end
    end

    local chosen =
        self:nearestWithCap(maria, cfg.caps.maria)
        or self:nearestWithCap(anna, cfg.caps.anna)
        or self:nearestWithCap(franco, cfg.caps.franco)
        or self:nearestWithCap(ranged, cfg.caps.ranged)

    if not chosen then
        local backline = #maria + #anna + #franco + #ranged
        if backline == 0 and izzyUnit then
            -- Brak zaplecza: co drugi lamacz przebija sie do Izzy.
            cfg.breakthroughToggle = (cfg.breakthroughToggle + 1) % 2
            if cfg.breakthroughToggle == 1 or #others == 0 then chosen = izzyUnit end
        elseif #others == 0 then
            chosen = izzyUnit
        end
    end
    chosen = chosen
        or self:nearestWithCap(others, cfg.nearestCap)
        or self:leastTargeted(others)
        or izzyUnit

    self._reservedTarget = chosen
    return chosen,false
end

function Ethan:findTarget(heroTargets)
    if self.pushMode then
        local chosen,intercepted=self:chooseBreakerTarget(heroTargets)
        self.target=chosen
        if intercepted then self.flankMode=false;self.flankReached=true
        elseif chosen then self:assignFlankRole() end
        return
    end
    local candidates = {}

    for _, hero in ipairs(heroTargets or {}) do
        if hero and hero.isAlive and hero:isAlive() then
            table.insert(candidates, hero)
        end
    end

    if #candidates == 0 then self.target=nil;return end

    ------------------------------------------------
    -- WAVE ENTRY BIAS:
    -- specjalne AI zostaje, ale pierwsza pula HERO respektuje
    -- TOP / BOTTOM nadane przez fale.
    ------------------------------------------------
    if
        targetingSystem
        and targetingSystem.getEnemyEntryBiasCandidates
    then
        candidates =
            targetingSystem:getEnemyEntryBiasCandidates(
                self,
                candidates,
                "hero"
            )
    end

    ------------------------------------------------
    -- FALLBACK tylko gdy IZZY nie zyje: stara selekcja zaplecza.
    -- Przy zyjacym IZZY powyzszy BREAKER wraca przed tym blokiem.
    ------------------------------------------------
    if self.pushMode then
        local ranged = {}
        local support = {}

        for _,hero in ipairs(candidates) do
            if self:isRangedHero(hero) then
                table.insert(ranged,hero)
            elseif self:isSupportHero(hero) then
                table.insert(support,hero)
            end
        end

        local best = self:chooseClosestY(ranged)
        if not best then
            best = self:chooseClosestY(support)
        end

        if best then
            self.target = best
            self:assignFlankRole()
            return
        end
    end

    ------------------------------------------------
    -- FALLBACK:
    -- normalny Ethan bierze front. Breaker bez RANGED/SUPPORT wybiera
    -- druga/trzecia linie, jesli takie istnieja.
    ------------------------------------------------
    table.sort(
        candidates,
        function(a, b)
            return (a.x or 0) > (b.x or 0)
        end
    )

    local lineTolerance = GAME_W * 0.055
    local lines = {}

    for _, hero in ipairs(candidates) do
        local placed = false

        for _, line in ipairs(lines) do
            if math.abs((hero.x or 0) - line.anchorX) <= lineTolerance then
                table.insert(line.heroes, hero)
                placed = true
                break
            end
        end

        if not placed then
            table.insert(
                lines,
                {
                    anchorX = hero.x or 0,
                    heroes = {hero}
                }
            )
        end
    end

    local lineIndex = 1

    if self.pushMode and #lines >= 2 then
        lineIndex = math.min(self.preferredLine or 2, #lines)
        lineIndex = math.max(2, lineIndex)
    end

    local chosenLine = lines[lineIndex] or lines[1]
    local best = self:chooseClosestY(chosenLine.heroes)

    -- Limit: na jednego hero najwyzej ETHAN_TARGETING.nearestCap Ethanow.
    if best and self:countEthansOn(best) >= ETHAN_TARGETING.nearestCap then
        best = self:nearestWithCap(candidates, ETHAN_TARGETING.nearestCap)
            or self:leastTargeted(candidates) or best
    end

    self.target = best
    self:assignFlankRole()
end


------------------------------------------------
-- FLANKOWANIE / OTACZANIE
-- Pierwszy Ethan idzie normalnie. Kolejny, ktory wybierze ten sam cel,
-- probuje wejsc gora/dolem za HERO i dopiero wtedy domknac atak.
------------------------------------------------

function Ethan:assignFlankRole()
    self.flankMode = false
    self.flankReached = false

    if not self.target then
        return
    end

    local sameTarget = 0
    local existingSide = nil

    for _, enemy in ipairs(enemies or {}) do
        if
            enemy
            and enemy ~= self
            and not enemy.removed
            and enemy.unitType == "ethan"
            and enemy.target == self.target
            and enemy.isAlive
            and enemy:isAlive()
        then
            sameTarget = sameTarget + 1

            if enemy.flankMode then
                existingSide = enemy.flankSide
            end
        end
    end

    if sameTarget >= 1 then
        self.flankMode = true

        if existingSide then
            self.flankSide = -existingSide
        end
    end
end


function Ethan:getMovementTargetPoint()
    if not self:hasTarget() then
        return self.x, self.y
    end

    -- Daleko od celu (rowniez we flankowaniu) Ethan trzyma pas wachlarza.
    local laneY = self._fanLaneY
    if laneY and self.target.x and math.abs(self.x - self.target.x) > GAME_W * 0.40 then
        return self.target.x, laneY
    end

    if self.flankMode and not self.flankReached then
        local flankX = (self.target.x or self.x) - self.flankOffsetX
        local flankY =
            math.max(
                self.minY,
                math.min(
                    self.maxY,
                    (self.target.y or self.y) + self.flankSide * self.flankOffsetY
                )
            )
        -- Plynne zbieganie z pasa wachlarza do punktu flankowania.
        if laneY then
            local dx = math.abs(self.x - flankX)
            local near, far = GAME_W * 0.12, GAME_W * 0.40
            local t = math.max(0, math.min(1, (far - dx) / (far - near)))
            flankY = laneY + (flankY - laneY) * t
        end

        local dx = flankX - self.x
        local dy = flankY - self.y

        if
            math.abs(dx) <= GAME_W * 0.018
            and math.abs(dy) <= GAME_H * 0.025
        then
            self.flankReached = true
        else
            return flankX, flankY
        end
    end

    -- WACHLARZ: daleko od celu Ethan trzyma swoj pas z wejscia (gora/srodek/dol)
    -- i zbiega do celu dopiero blisko. Bez tego 20 Ethanow biegnie gesiego
    -- do tej samej Marii / rangera przy Izzy.
    local tx, ty = self.target.x, self.target.y
    local laneY = self._fanLaneY
    if laneY and tx and ty then
        local dx = math.abs(self.x - tx)
        local near, far = GAME_W * 0.12, GAME_W * 0.40
        local t = math.max(0, math.min(1, (far - dx) / (far - near)))
        ty = laneY + (ty - laneY) * t
        if t >= 1 then self._fanLaneY = nil end
    end
    return tx, ty
end


function Ethan:updateMovement(dt)
    if not self:hasTarget() then
        self.isMoving = false
        self.state = "idle"
        self:updateIdleAnimation(dt)
        return
    end

    if self:isTargetInAttackRange() and (not self.flankMode or self.flankReached) then
        self.isMoving = false
        self.state = "combat_hold"
        return
    end

    local targetX, targetY = self:getMovementTargetPoint()
    local dx = targetX - self.x
    local dy = targetY - self.y
    local distance = math.sqrt(dx * dx + dy * dy)

    if distance <= 0.001 then
        self.isMoving = false
        return
    end

    local move = math.min(self.moveSpeed * dt, distance)

    self.x = self.x + (dx / distance) * move
    self.y = self.y + (dy / distance) * move
    self.y = math.max(self.minY, math.min(self.maxY, self.y))

    self.isMoving = true
    self.state = "walk"
    self:updateWalkAnimation(dt)
end


------------------------------------------------
-- MELEE COMBO
------------------------------------------------

function Ethan:startCombo()
    self.state = "combo"
    self.isMoving = false
    self.comboPhase = "punch"
    self.comboTimer = 0
    self.didPunch = false
    self.didKick = false
end


function Ethan:dealMeleeDamage(amount, kind)
    if
        self:hasTarget()
        and self:isTargetInAttackRange()
        and combatSystem
    then
        combatSystem:damage(
            self.target,
            {
                amount = amount,
                source = self,
                type = kind or "melee"
            }
        )
    end
end


function Ethan:startBackstep()
    self.state = "backstep"
    self.isMoving = true
    self.backstepRemaining = self.backstepDistance
end


function Ethan:updateCombo(dt)
    self.isMoving = false
    self.comboTimer = self.comboTimer + dt

    if self.comboPhase == "punch" then
        if not self.didPunch and self.comboTimer >= self.punchHitDelay then
            self.didPunch = true
            self:dealMeleeDamage(self.punchDamage, "melee")
        end

        if self.comboTimer >= self.punchHitDelay + self.punchToKickDelay then
            self.comboPhase = "kick"
            self.comboTimer = 0
            self.didKick = true
            self:dealMeleeDamage(self.kickDamage, "melee")
        end

        return
    end

    if self.comboPhase == "kick" and self.comboTimer >= self.kickHoldTime then
        self.comboPhase = nil
        self.comboTimer = 0
        self:startBackstep()
    end
end


function Ethan:updateBackstep(dt)
    local move = math.min(self.backstepSpeed * dt, self.backstepRemaining)

    -- ENEMY naciera w LEWO, wiec odskok jest w PRAWO.
    self.x = self.x + move
    self.backstepRemaining = self.backstepRemaining - move
    self.isMoving = true
    self.state = "backstep"
    self:updateWalkAnimation(dt)

    if self.backstepRemaining <= 0.001 then
        self.backstepRemaining = 0
        self.state = "idle"
        self.isMoving = false
        self.flankReached = false
        self.throwDecisionTimer = self.throwDecisionInterval * 0.5
    end
end


------------------------------------------------
-- BUTELKA
------------------------------------------------

function Ethan:isRangedHero(hero)
    if type(isRangedHeroUnit) == "function" then
        return isRangedHeroUnit(hero)
    end

    local id = hero and (hero.summonType or hero.unitType)
    return id == "sebix" or id == "ojciec" or id == "franco"
end


function Ethan:findThrowTarget(heroTargets)
    if self.pushMode then
        local chosen=self:chooseBreakerTarget(heroTargets)
        if chosen then
            local dx=math.abs(chosen.x-self.x)
            if dx>=self.throwMinDistance and dx<=self.throwMaxDistance then return chosen end
        end
        return nil
    end
    local best = nil
    local bestScore = -math.huge

    for _, hero in ipairs(heroTargets or {}) do
        if hero and hero.isAlive and hero:isAlive() then
            local dx = math.abs((hero.x or 0) - self.x)
            local dy = math.abs((hero.y or 0) - self.y)

            if dx >= self.throwMinDistance and dx <= self.throwMaxDistance then
                local score = -dx - dy * 0.35

                if self:isRangedHero(hero) then
                    score = score + GAME_W * 0.20
                end

                if score > bestScore then
                    best = hero
                    bestScore = score
                end
            end
        end
    end

    return best
end


function Ethan:shouldStartThrow(heroTargets)
    if self.throwTimer < self.throwCooldown then
        return false
    end

    self.throwDecisionTimer = 0

    local target = self:findThrowTarget(heroTargets)

    if not target then
        return false
    end

    local chance = self.throwChance

    if self:isRangedHero(target) then
        chance = math.min(0.75, chance + 0.20)
    end

    if math.random() > chance then
        return false
    end

    self:startThrow(target)
    return true
end


function Ethan:startThrow(target)
    self.state = "throw"
    self.isMoving = false
    self.throwTarget = target
    self.throwPhase = "prep"
    self.throwAnimTimer = 0
    self.throwReleased = false
end


function Ethan:releaseBottle(bottles)
    if self.throwReleased then
        return
    end

    self.throwReleased = true

    local target = self.throwTarget

    if
        bottles
        and target
        and target.isAlive
        and target:isAlive()
    then
        table.insert(
            bottles,
            Bottle(
                self,
                target,
                self.bottleDamage,
                {} -- bez BLEED / STUN / innych stanow
            )
        )
    end
end


function Ethan:updateThrow(dt, bottles)
    self.isMoving = false
    self.throwAnimTimer = self.throwAnimTimer + dt

    if self.throwPhase == "prep" then
        if self.throwAnimTimer >= self.throwPrepTime then
            self.throwAnimTimer = 0
            self.throwPhase = "release"
            self:releaseBottle(bottles)
        end
        return
    end

    if self.throwPhase == "release" and self.throwAnimTimer >= self.throwHoldTime then
        self.throwTimer = 0
        self.throwAnimTimer = 0
        self.throwPhase = nil
        self.throwTarget = nil
        self.throwReleased = false
        self.state = "idle"
    end
end


------------------------------------------------
-- SZajba DRAG COMPATIBILITY
------------------------------------------------

function Ethan:setDraggedBySzajba(szajba)
    if self.dead or self.removed or self.isDragged then
        return false
    end

    self.preDragState = self.state
    self.isDragged = true
    self.draggedBy = szajba
    self.target = nil
    self.state = "dragged"
    self.isMoving = false

    return true
end


function Ethan:releaseFromSzajba()
    self.isDragged = false
    self.draggedBy = nil

    if not self.dead and not self.removed then
        self.state = "idle"
        self.isMoving = false
    end

    self.preDragState = nil
end


------------------------------------------------
-- UPDATE
------------------------------------------------

function Ethan:update(dt, heroTargets, bricks, bottles, bigBerthas)
    if self.removed then
        return
    end

    if self.isDragged then
        self.isMoving = false
        return
    end

    if self.dead then
        self.isMoving = false
        self:updateDeath(dt)
        return
    end

    if statusSystem then
        statusSystem:updateUnit(self, dt)

        if self.dead then
            return
        end

        if statusSystem:isStunned(self) then
            self.isMoving = false
            return
        end
    end

    if EnemyFence and EnemyFence.followAssaultEthan
        and EnemyFence.followAssaultEthan(self,dt,heroTargets) then
        self.throwTimer=math.min(self.throwCooldown,self.throwTimer+dt)
        return
    end

    self.throwTimer = math.min(self.throwCooldown, self.throwTimer + dt)
    self.throwDecisionTimer = self.throwDecisionTimer + dt

    if self.pushMode and self.state~='combo' and self.state~='throw' and self.state~='backstep' then
        local chosen,intercepted=self:chooseBreakerTarget(heroTargets)
        if self.target~=chosen then
            self.target=chosen
            if intercepted then self.flankMode=false;self.flankReached=true
            elseif chosen then self:assignFlankRole() end
        end
    end

    if not self:hasTarget() then
        self.target = nil
        self:findTarget(heroTargets)
    end

    if not self:hasTarget() then
        self.state = "idle"
        self.isMoving = false
        self:updateIdleAnimation(dt)
        return
    end

    if self.state == "combo" then
        self:updateCombo(dt)
        return
    end

    if self.state == "backstep" then
        self:updateBackstep(dt)
        return
    end

    if self.state == "throw" then
        self:updateThrow(dt, bottles)
        return
    end

    if
        self.throwDecisionTimer >= self.throwDecisionInterval
        and not self:isTargetInAttackRange()
        and self:shouldStartThrow(heroTargets)
    then
        return
    end

    if self:isTargetInAttackRange() and (not self.flankMode or self.flankReached) then
        self:startCombo()
        return
    end

    self:updateMovement(dt)
end


------------------------------------------------
-- DRAW
------------------------------------------------

function Ethan:getCurrentImage()
    if self.dead then
        return self.deadFrame
    end

    if self.isDragged then
        return self.dragFrame
    end

    if self.state == "combo" then
        if self.comboPhase == "kick" then
            return self.kickFrame
        end
        return self.punchFrame
    end

    if self.state == "throw" then
        if self.throwPhase == "release" then
            return self.throwFrames[2]
        end
        return self.throwFrames[1]
    end

    if self.state == "combat_hold" then
        return self.idleFrames[2] or self.idleFrames[1]
    end

    if self.isMoving or self.state == "backstep" then
        return self.walkFrames[self.walkFrame]
    end

    return self.idleFrames[self.idleFrame]
end


function Ethan:draw()
    if self.removed then
        return
    end

    local img = self:getCurrentImage()

    if not img then
        return
    end

    pushMatrix()
    pushStyle()

    translate(self.x, self.y)

    -- WAZNE: ethan_* sa juz narysowane w LEWO.
    -- Nie mnozymy skali przez self.facing, bo stary trik citizen_* Joblessa
    -- byl zrodlem problemow z odwracaniem ENEMY i MUREM.
    scale(
        self.scale * (UNIT_VISUAL_SCALE or 2.20),
        self.scale * (UNIT_VISUAL_SCALE or 2.20)
    )

    tint(255, self.alpha)
    sprite(img, 0, 0)

    popStyle()
    popMatrix()
end
