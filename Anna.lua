-- Anna.lua | 2026-11-29
-- Hooligan Numer Jeden by Tomasz Ortyl
-- ANNA ROLES V1 | 2+ Annas split: odd = front (melee/bleed/tank), even = back (ranged/support near Izzy); same-role Annas pick different spots
-- HERO SOFT STATE LOCK V1 | soft states use Unit:setState()
-- Anna.lua
-- AWAY DAYS: HOOLIGAN REVENGE
-- HERO SUPPORT / BUFF / CONTROL
-- 2026-08-30 20:00 - SUPPORT POWER / procentowy buff DAMAGE

Anna = class(Unit)

local function annaAsset(name, fallback)
    if not asset then return fallback end
    local ok, value = pcall(function() return asset[name] end)
    if ok and value then return value end
    return fallback
end

function Anna:init()
    Unit.init(self, -GAME_W * 0.06, GAME_H * 0.30)

    self.unitType = "anna"
    self.team = "hero"
    self.maxHP = 50
    self.hp = 50
    self.scale = 1.50
    self.facing = 1

    -- Pozycjonowanie praktycznie jak Maria.
    self.spawnX = -GAME_W * 0.06
    self.entryX = GAME_W * 0.15
    self.x = self.spawnX
    self.minX = GAME_W * 0.13
    self.maxX = GAME_W * 0.40
    self.minY = StageLayout.moveMinY
    self.maxY = StageLayout.moveMaxY
    self.moveSpeed = GAME_W * 0.085

    -- Teczki.
    self.caseCooldown = 7.0
    self.caseTimer = self.caseCooldown
    self.caseRadius = GAME_W * 0.145
    self.caseDuration = 6.0
    -- Anna skaluje sie razem z rozwijanym teamem:
    -- DAMAGE nie jest juz plaskim +4, tylko +20% bazowo.
    self.damageCaseFactor = 1.20
    self.speedCaseFactor = 1.20
    self.stunCaseDuration = 1.5

    self.throwPrepTime = 0.18
    self.throwReleaseHold = 0.18
    self.throwTimer = 0
    self.throwFrame = 1
    self.throwReleased = false
    self.throwTarget = nil
    self.throwCaseType = nil
    self.cases = {}

    -- Samoobrona: punch -> czytelna przerwa -> kick.
    self.meleeRangeX = GAME_W * Unit.MELEE_RANGE_X_RATIO
    self.meleeRangeY = GAME_H * Unit.MELEE_RANGE_Y_RATIO
    self.meleeCooldown = 1.40
    self.meleeTimer = self.meleeCooldown
    self.punchDamage = 6
    self.kickDamage = 10
    self.punchHold = 0.20
    self.comboGap = 0.24
    self.kickHold = 0.24
    self.meleeStateTimer = 0
    self.meleePhase = 1
    self.meleeTarget = nil
    self.punchDidHit = false
    self.kickDidHit = false

    -- Grafiki.
    local idle1 = annaAsset("anna_idle_01")
    local idle2 = annaAsset("anna_idle_02", idle1)
    self.idleFrames = { idle1, idle2 }
    self.walkFrames = {
        annaAsset("anna_walk_01", idle1),
        annaAsset("anna_walk_02", idle1),
        annaAsset("anna_walk_03", idle1),
        annaAsset("anna_walk_04", idle1)
    }
    self.throwFrames = {
        annaAsset("anna_throw_01", idle1),
        annaAsset("anna_throw_02", idle1)
    }
    self.punchFrame = annaAsset("anna_punch_01", idle1)
    self.kickFrame = annaAsset("anna_punch_02", idle1)
    self.deadFrame = annaAsset("anna_dead_01", idle1)


    self.idleFrame = 1
    self.idleTimer = 0
    self.idleFrameTime = 0.25
    self.walkFrame = 1
    self.walkTimer = 0
    self.walkFrameTime = 0.10

    -- Ten sam lekki shuffle co u Marii.
    self.shuffleTimer = 0
    self.shuffleInterval = 0.9 + math.random() * 0.9
    self.shuffleCenterX = GAME_W * 0.27
    self.shuffleCenterY = GAME_H * 0.30
    self.shuffleTargetX = self.shuffleCenterX
    self.shuffleTargetY = self.y
    self.shuffleMaxX = GAME_W * 0.11
    self.shuffleMaxY = GAME_H * 0.055
    self.shuffleSpeed = self.moveSpeed * 0.55

    self.retreatDetectX = GAME_W * 0.16
    self.retreatDetectY = GAME_H * 0.08
    self.retreatSpeed = GAME_W * 0.040

    self.bloodFrames = {
        annaAsset("blood_01"), annaAsset("blood_02"),
        annaAsset("blood_03"), annaAsset("blood_04")
    }
    self.bloodBursts = {}
    self.bloodFrameTime = 0.05
    self.bloodScale = 2.0

    self.state = "enter"
    self.isMoving = true
end

function Anna:isLivingEnemy(u)
    return u and u.isAlive and u:isAlive() and u.team == "enemy"
end

function Anna:isLivingHero(u)
    return u and u.isAlive and u:isAlive() and u.team == "hero"
end

function Anna:updateFacing(target)
    if not target then return end
    if target.x > self.x then self.facing = 1
    elseif target.x < self.x then self.facing = -1 end
end

function Anna:isEnemyInMeleeRange(enemy)
    if not self:isLivingEnemy(enemy) then return false end
    return math.abs(enemy.x - self.x) <= self.meleeRangeX
       and math.abs(enemy.y - self.y) <= self.meleeRangeY
end

function Anna:findMeleeThreat(enemies)
    local best, bestD = nil, nil
    for _, e in ipairs(enemies or {}) do
        if self:isEnemyInMeleeRange(e) then
            local dx, dy = e.x - self.x, e.y - self.y
            local d = dx * dx + dy * dy
            if not best or d < bestD then best, bestD = e, d end
        end
    end
    return best
end

function Anna:findPressureEnemy(enemies)
    local best, bestD = nil, nil
    for _, e in ipairs(enemies or {}) do
        if self:isLivingEnemy(e) then
            local dx, dy = e.x - self.x, e.y - self.y
            local isThreat = e.target == self
                or (math.abs(dx) <= self.retreatDetectX and math.abs(dy) <= self.retreatDetectY)
            if isThreat then
                local d = dx * dx + dy * dy
                if not best or d < bestD then best, bestD = e, d end
            end
        end
    end
    return best
end

function Anna:updateRetreat(dt, enemy)
    if not self:isLivingEnemy(enemy) or self:isEnemyInMeleeRange(enemy) then return false end
    self:updateFacing(enemy)
    local ox, oy = self.x, self.y
    self.x = math.max(self.minX, self.x - self.retreatSpeed * dt)
    local dy = self.y - enemy.y
    if math.abs(dy) < GAME_H * 0.035 then
        self.y = self.y + (dy >= 0 and 1 or -1) * self.retreatSpeed * 0.35 * dt
    end
    self.y = math.max(self.minY, math.min(self.y, self.maxY))
    local moved = math.abs(self.x - ox) > 0.001 or math.abs(self.y - oy) > 0.001
    if moved then
        self:setState("walk"); self.isMoving = true; self:updateWalkAnimation(dt)
    else
        self:setState("idle"); self.isMoving = false; self:updateIdleAnimation(dt)
    end
    return moved
end

function Anna:updateEnter(dt)
    self.facing = 1
    if self.x < self.entryX then
        self.x = math.min(self.entryX, self.x + self.moveSpeed * dt)
        self.state = "enter"; self.isMoving = true; self:updateWalkAnimation(dt)
        return
    end
    self.x = self.entryX
    self.shuffleTargetX = self.shuffleCenterX
    self.shuffleTargetY = self.y
    self:setState("idle"); self.isMoving = false
end

function Anna:countNear(list, cx, cy, radius, predicate)
    local n = 0
    local r2 = radius * radius
    for _, u in ipairs(list or {}) do
        if predicate(self, u) then
            local dx, dy = u.x - cx, u.y - cy
            if dx * dx + dy * dy <= r2 then n = n + 1 end
        end
    end
    return n
end

function Anna:bestCluster(list, predicate)
    local best, bestCount = nil, 0
    for _, candidate in ipairs(list or {}) do
        if predicate(self, candidate) then
            local n = self:countNear(list, candidate.x, candidate.y, self.caseRadius, predicate)
            if n > bestCount then best, bestCount = candidate, n end
        end
    end
    return best, bestCount
end

------------------------------------------------
-- ROLE ANNY (gdy na arenie sa 2+ Anny, liczone wg kolejnosci wejscia)
-- 1 Anna: gra normalnie.
-- Nieparzyste (1., 3., ...): PRZOD - wspiera MELEE / BLEED / TANK.
-- Parzyste (2., 4., ...): TYL - wspiera RANGED / SUPPORT przy Izzy.
-- Anny o tej samej roli wybieraja inne miejsce niz pozostale.
------------------------------------------------
local ANNA_FRONT_CLASSES = {melee=true, bleed=true, tank=true}
local ANNA_BACK_CLASSES = {ranged=true, support=true}

function Anna:getRoleInfo(heroes)
    local annas = {}
    for _, u in ipairs(heroes or {}) do
        if self:isLivingHero(u) and (u.unitType == "anna" or u.summonType == "anna") then
            annas[#annas+1] = u
        end
    end
    if #annas < 2 then return nil, {} end
    local index = 1
    for i, u in ipairs(annas) do
        if u == self then index = i;break end
    end
    local role = (index % 2 == 1) and "front" or "back"
    -- Punkty innych Ann tej samej roli, ktorych trzeba unikac.
    local avoid = {}
    for i, u in ipairs(annas) do
        if u ~= self and ((i % 2 == 1) and "front" or "back") == role and u.lastCaseX then
            avoid[#avoid+1] = {x=u.lastCaseX, y=u.lastCaseY}
        end
    end
    return role, avoid
end

-- Najwieksze skupisko z opcjonalnym filtrem klas i omijaniem punktow.
function Anna:bestRoleCluster(list, predicate, classes, avoid)
    local function ok(_, u)
        if not predicate(self, u) then return false end
        if not classes then return true end
        -- Anny nie rzucaja teczek na inne Anny.
        if u.unitType == "anna" or u.summonType == "anna" then return false end
        local c = getHeroDevelopmentClass and getHeroDevelopmentClass(u)
        return c ~= nil and classes[c] == true
    end
    local minD2 = (self.caseRadius or GAME_W * 0.145) ^ 2
    local function far(u)
        for _, p in ipairs(avoid or {}) do
            local dx, dy = u.x - p.x, u.y - p.y
            if dx * dx + dy * dy < minD2 then return false end
        end
        return true
    end
    local best, bestCount = nil, 0
    for pass = 1, 2 do
        for _, candidate in ipairs(list or {}) do
            if ok(self, candidate) and (pass == 2 or far(candidate)) then
                local n = self:countNear(list, candidate.x, candidate.y, self.caseRadius, ok)
                if n > bestCount then best, bestCount = candidate, n end
            end
        end
        -- Gdy wszystko jest blisko innej Anny, bierzemy najlepsze bez omijania.
        if best then break end
    end
    return best, bestCount
end

function Anna:chooseCase(heroes, enemies)
    local role, avoid = self:getRoleInfo(heroes)

    if role then
        local classes = role == "front" and ANNA_FRONT_CLASSES or ANNA_BACK_CLASSES
        local enemyTarget, enemyCount = self:bestRoleCluster(enemies, self.isLivingEnemy, nil, avoid)
        -- TYL ogluszy tylko wrogow, ktorzy weszli na nasza polowe (zagrozenie dla Izzy/rangerow).
        local enemyAllowed = enemyTarget
            and (role == "front" or (enemyTarget.x or GAME_W) < GAME_W * 0.5)
        if enemyAllowed and enemyCount >= 3 then
            return "stun", enemyTarget
        end
        local heroTarget = self:bestRoleCluster(heroes, self.isLivingHero, classes, avoid)
        if heroTarget then
            return (math.random() < 0.5 and "damage" or "speed"), heroTarget
        end
        if enemyAllowed then return "stun", enemyTarget end
        -- Brak swojej grupy: zwykly wybor ponizej.
    end

    local enemyTarget, enemyCount = self:bestCluster(enemies, self.isLivingEnemy)
    local heroTarget, heroCount = self:bestCluster(heroes, self.isLivingHero)

    -- Duza grupa enemy ma priorytet dla CONTROL.
    if enemyTarget and enemyCount >= 3 then
        return "stun", enemyTarget
    end

    -- Grupa naszych: losowo sila albo tempo.
    if heroTarget and heroCount >= 2 then
        return (math.random() < 0.5 and "damage" or "speed"), heroTarget
    end

    -- Gdy nie ma klastra enemy, Anna nadal wspiera pojedynczego HERO.
    if heroTarget then
        return (math.random() < 0.5 and "damage" or "speed"), heroTarget
    end

    if enemyTarget then return "stun", enemyTarget end
    return nil, nil
end

function Anna:getSupportActionSpeedMultiplier()
    if getSupportActionSpeedMultiplier then
        return getSupportActionSpeedMultiplier()
    end

    local m = 1
    if supportCardEffects then
        if (supportCardEffects.speed25Timer or 0) > 0 then
            m = m + 0.25 * (supportCardEffects.speed25Power or 1)
        end
        if (supportCardEffects.speed50Timer or 0) > 0 then
            m = m + 0.50 * (supportCardEffects.speed50Power or 1)
        end
    end
    return m
end


function Anna:getSupportCaseValues()
    local supportPower =
        getSupportPowerMultiplier
        and getSupportPowerMultiplier()
        or 1

    local flatPercent =
        getSupportEffectPercentFlatBonus
        and getSupportEffectPercentFlatBonus()
        or 0

    local flatControlSeconds =
        getSupportEffectControlSecondsBonus
        and getSupportEffectControlSecondsBonus()
        or 0

    ------------------------------------------------
    -- WSPOLNY SUPPORT EFFECT:
    -- +5 SUPPORT = +5 p.p. DAMAGE / SPEED dla teczki Anny.
    ------------------------------------------------
    local damageFactor =
        1
        +
        (
            (
                (self.damageCaseFactor or 1.20)
                -
                1
            )
            *
            supportPower
        )
        +
        flatPercent

    local speedFactor =
        1
        +
        (
            (
                (self.speedCaseFactor or 1.20)
                -
                1
            )
            *
            supportPower
        )
        +
        flatPercent

    ------------------------------------------------
    -- CONTROL:
    -- +5 SUPPORT = +0.5 s STUN.
    -- Nadal obowiazuje twardy cap 3 s.
    ------------------------------------------------
    local stun =
        math.min(
            3.0,
            (
                (self.stunCaseDuration or 1.5)
                *
                supportPower
            )
            +
            flatControlSeconds
        )

    return damageFactor, speedFactor, stun
end


function Anna:cancelPendingActionForStun()
    -- Lecaca juz Teczka pozostaje niezalezna. Anulujemy tylko akcje,
    -- ktora nie doszla jeszcze do momentu wypuszczenia obiektu.
    if self.state == "throw" and not self.throwReleased then
        self:setState("idle")
        self.throwTarget = nil
        self.throwCaseType = nil
        self.throwTimer = 0
        self.throwFrame = 1
        self.throwReleased = false
        self.isMoving = false
        return
    end

    -- Stun przerywa rowniez niedokonczone combo samoobrony, zeby po
    -- kilku sekundach nie wracal stary cios z zamrozonego timera.
    if self.state == "melee" then
        self:setState("idle")
        self.meleeTarget = nil
        self.meleeStateTimer = 0
        self.meleePhase = 1
        self.punchDidHit = false
        self.kickDidHit = false
        self.isMoving = false
    end
end

function Anna:startThrow(caseType, target)
    if not target then return false end
    -- Zapamietane miejsce teczki: inne Anny tej samej roli je omijaja.
    self.lastCaseX, self.lastCaseY = target.x, target.y
    self.state = "throw"
    self.throwCaseType = caseType
    self.throwTarget = target
    self.throwTimer = 0
    self.throwFrame = 1
    self.throwReleased = false
    self.isMoving = false
    self:updateFacing(target)
    return true
end

function Anna:findSecondCaseTarget(
    caseType,
    firstTarget,
    heroes,
    enemies
)
    if caseType == "stun" then
        local best = nil
        local bestD = nil

        for _,enemy in ipairs(enemies or {}) do
            if
                self:isLivingEnemy(enemy)
                and enemy ~= firstTarget
            then
                local dx = enemy.x - self.x
                local dy = enemy.y - self.y
                local d = dx*dx + dy*dy

                if not best or d < bestD then
                    best = enemy
                    bestD = d
                end
            end
        end

        return best
    end

    local best = nil
    local bestD = nil

    for _,hero in ipairs(heroes or {}) do
        if
            self:isLivingHero(hero)
            and hero ~= firstTarget
        then
            local dx = hero.x - self.x
            local dy = hero.y - self.y
            local d = dx*dx + dy*dy

            if not best or d < bestD then
                best = hero
                bestD = d
            end
        end
    end

    return best
end


function Anna:createTeczka(
    caseType,
    target
)
    if not target then
        return
    end

    local damageFactor, speed, stun =
        self:getSupportCaseValues()

    table.insert(
        self.cases,
        Teczka(
            self,
            target,
            caseType,
            {
                radius = self.caseRadius,
                duration = self.caseDuration,
                damageFactor = damageFactor,
                speedFactor = speed,
                stunDuration = stun
            }
        )
    )
end


function Anna:releaseCase(
    heroes,
    enemies
)
    if
        self.throwReleased
        or not self.throwTarget
    then
        return
    end

    self.throwReleased = true

    local copies =
        rollSupportActionCopies
        and rollSupportActionCopies()
        or 1

    local targets = { self.throwTarget }
    local sourceList = self.throwCaseType == "stun" and (enemies or {}) or (heroes or {})

    -- Rozdzielamy dodatkowe rzuty po roznych zywych celach, a gdy
    -- zabraknie celow - cyklicznie wracamy do juz wybranych.
    for _,u in ipairs(sourceList) do
        local valid = self.throwCaseType == "stun"
            and self:isLivingEnemy(u)
            or self:isLivingHero(u)

        if valid and u ~= self.throwTarget then
            table.insert(targets,u)
        end
    end

    for i=1,copies do
        local target = targets[((i-1) % #targets)+1]
        self:createTeczka(self.throwCaseType,target)
    end

    self.caseTimer = 0
end


function Anna:updateCases(
    dt,
    heroes,
    enemies
)
    for i = #self.cases,1,-1 do
        local c = self.cases[i]

        if c then
            c:update(
                dt,
                heroes,
                enemies
            )

            if c.removed then
                table.remove(
                    self.cases,
                    i
                )
            end
        end
    end
end


function Anna:updateThrow(dt, heroes, enemies)
    self.throwTimer = self.throwTimer + dt
    if self.throwTarget then self:updateFacing(self.throwTarget) end
    if self.throwFrame == 1 and self.throwTimer >= self.throwPrepTime then
        self.throwFrame = 2; self.throwTimer = 0; self:releaseCase(heroes, enemies); return
    end
    if self.throwFrame == 2 and self.throwTimer >= self.throwReleaseHold then
        self:setState("idle"); self.throwTarget = nil; self.throwCaseType = nil
        self.throwTimer = 0; self.throwFrame = 1; self.throwReleased = false
    end
end

function Anna:startMelee(target)
    if not self:isLivingEnemy(target) then return false end
    self.state = "melee"
    self.meleeTarget = target
    self.meleeStateTimer = 0
    self.meleePhase = 1
    self.punchDidHit = false
    self.kickDidHit = false
    self.isMoving = false
    self:updateFacing(target)
    return true
end

function Anna:updateMelee(dt)
    self.meleeStateTimer = self.meleeStateTimer + dt
    local t = self.meleeTarget
    if t and self:isLivingEnemy(t) then self:updateFacing(t) end

    if self.meleePhase == 1 then
        if not self.punchDidHit and self.meleeStateTimer >= self.punchHold * 0.55 then
            self.punchDidHit = true
            if self:isEnemyInMeleeRange(t) and combatSystem then
                combatSystem:damage(t, { amount = self.punchDamage, source = self, type = "melee" })
            end
        end
        if self.meleeStateTimer >= self.punchHold then
            self.meleePhase = 2; self.meleeStateTimer = 0
        end
    elseif self.meleePhase == 2 then
        if self.meleeStateTimer >= self.comboGap then
            self.meleePhase = 3; self.meleeStateTimer = 0
        end
    else
        if not self.kickDidHit and self.meleeStateTimer >= self.kickHold * 0.55 then
            self.kickDidHit = true
            if self:isEnemyInMeleeRange(t) and combatSystem then
                combatSystem:damage(t, { amount = self.kickDamage, source = self, type = "melee" })
            end
        end
        if self.meleeStateTimer >= self.kickHold then
            self.meleeTimer = 0
            self.meleeTarget = nil
            self:setState("idle")
            self.meleePhase = 1
            self.meleeStateTimer = 0
        end
    end
end

function Anna:updateShuffle(dt)
    self.shuffleTimer = self.shuffleTimer + dt
    if self.shuffleTimer >= self.shuffleInterval then
        self.shuffleTimer = 0
        self.shuffleInterval = 0.9 + math.random() * 0.9
        self.shuffleTargetX = self.shuffleCenterX + (math.random() * 2 - 1) * self.shuffleMaxX
        self.shuffleTargetY = self.shuffleCenterY + (math.random() * 2 - 1) * self.shuffleMaxY
        self.shuffleTargetX = math.max(self.minX, math.min(self.shuffleTargetX, self.maxX))
        self.shuffleTargetY = math.max(self.minY, math.min(self.shuffleTargetY, self.maxY))
    end
    local dx, dy = self.shuffleTargetX - self.x, self.shuffleTargetY - self.y
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist <= 0.002 then
        self:setState("idle"); self.isMoving = false; self:updateIdleAnimation(dt); return
    end
    local step = math.min(self.shuffleSpeed * dt, dist)
    if dist > 0 then self.x = self.x + dx / dist * step; self.y = self.y + dy / dist * step end
    self:setState("walk"); self.isMoving = true; self:updateWalkAnimation(dt)
end

function Anna:addBloodBurst(hitData)
    local facing = self.facing or 1
    if hitData and hitData.source and hitData.source.x then facing = hitData.source.x < self.x and 1 or -1 end
    table.insert(self.bloodBursts, {
        timer = 0, frame = 1, facing = facing,
        offsetX = GAME_W * (math.random(-8, 8) / 1000),
        offsetY = GAME_H * (math.random(-5, 7) / 1000),
        scale = self.bloodScale * (0.90 + math.random() * 0.20)
    })
end

function Anna:updateBloodBursts(dt)
    for i = #self.bloodBursts, 1, -1 do
        local b = self.bloodBursts[i]; b.timer = b.timer + dt
        if b.timer >= self.bloodFrameTime then
            b.timer = b.timer - self.bloodFrameTime; b.frame = b.frame + 1
            if b.frame > #self.bloodFrames then table.remove(self.bloodBursts, i) end
        end
    end
end

function Anna:takeDamage(amount, hitData)
    if self.dead or self.removed then return end
    Unit.takeDamage(self, amount, hitData)
    if not hitData or hitData.type ~= "bleed" then self:addBloodBurst(hitData) end
end

function Anna:onDeath(hitData)
    self.state = "dead"; self.throwTarget = nil; self.meleeTarget = nil; self.isMoving = false; self.status = {}
end

function Anna:updateIdleAnimation(dt)
    self.idleTimer = self.idleTimer + dt
    if self.idleTimer >= self.idleFrameTime then
        self.idleTimer = self.idleTimer - self.idleFrameTime
        self.idleFrame = self.idleFrame % #self.idleFrames + 1
    end
end

function Anna:updateWalkAnimation(dt)
    self.walkTimer = self.walkTimer + dt
    if self.walkTimer >= self.walkFrameTime then
        self.walkTimer = self.walkTimer - self.walkFrameTime
        self.walkFrame = self.walkFrame % #self.walkFrames + 1
    end
end

function Anna:update(dt, enemies, bricks, bottles, medkits, heroes)
    if self.removed then return end

    -- Lecace teczki koncza lot nawet po smierci Anny.
    self:updateCases(dt, heroes, enemies)

    if self.dead then
        self:updateBloodBursts(dt); self:updateDeath(dt); return
    end

    if statusSystem then
        statusSystem:updateUnit(self, dt)
        if self.dead then return end
        if statusSystem:isStunned(self) then
            self:cancelPendingActionForStun()
            self:updateBloodBursts(dt)
            return
        end
    end

    local supportSpeed =
        self:getSupportActionSpeedMultiplier()

    self.caseTimer =
        math.min(
            self.caseCooldown,
            self.caseTimer + dt * supportSpeed
        )
    self.meleeTimer = math.min(self.meleeCooldown, self.meleeTimer + dt)

    if self.state == "enter" then self:updateEnter(dt); self:updateBloodBursts(dt); return end
    if self.state == "throw" then self:updateThrow(dt, heroes, enemies); self:updateBloodBursts(dt); return end
    if self.state == "melee" then self:updateMelee(dt); self:updateBloodBursts(dt); return end

    local threat = self:findMeleeThreat(enemies)
    if threat and self.meleeTimer >= self.meleeCooldown then
        self:startMelee(threat); self:updateBloodBursts(dt); return
    end

    local pressure = self:findPressureEnemy(enemies)
    if pressure and self:updateRetreat(dt, pressure) then self:updateBloodBursts(dt); return end

    if self.caseTimer >= self.caseCooldown then
        local caseType, target = self:chooseCase(heroes, enemies)
        if caseType and target then
            self:startThrow(caseType, target); self:updateBloodBursts(dt); return
        end
    end

    self:updateShuffle(dt)
    self:updateBloodBursts(dt)
end

function Anna:getCurrentImage()
    if self.dead then return self.deadFrame end
    if self.state == "throw" then return self.throwFrames[self.throwFrame] end
    if self.state == "melee" then
        if self.meleePhase == 1 then return self.punchFrame end
        if self.meleePhase == 2 then return self.idleFrames[self.idleFrame] end
        return self.kickFrame
    end
    if self.state == "walk" or self.state == "enter" then return self.walkFrames[self.walkFrame] end
    return self.idleFrames[self.idleFrame]
end

function Anna:drawCases()
    for _,c in ipairs(self.cases or {}) do
        if c and not c.removed then
            c:draw()
        end
    end
end


function Anna:draw()
    if self.removed then return end
    self:drawCases()

    local img = self:getCurrentImage()
    if img then
        pushMatrix(); pushStyle()
        translate(self.x, self.y)
        scale(self.scale * (UNIT_VISUAL_SCALE or 2.20) * self.facing,
              self.scale * (UNIT_VISUAL_SCALE or 2.20))
        tint(255, self.alpha)
        sprite(img, 0, 0)
        popStyle(); popMatrix()
    end

    for _, b in ipairs(self.bloodBursts) do
        local bi = self.bloodFrames[b.frame]
        if bi then
            pushMatrix(); pushStyle()
            translate(self.x + b.offsetX, self.y + GAME_H * 0.025 + b.offsetY)
            scale(b.scale * b.facing, b.scale)
            sprite(bi, 0, 0)
            popStyle(); popMatrix()
        end
    end
end
