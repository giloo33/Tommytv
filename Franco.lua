-- Franco.lua | 2026-12-04
-- Hooligan Numer Jeden by Tomasz Ortyl
-- FRANCO SPREAD | every Franco gets his own vertical lane (battle height / living Francos), keeps a safe gap from other Francos, odd ones stand further back
-- HERO SOFT STATE LOCK V1 | soft states use Unit:setState()
Franco = class(Unit)

-- Kolejnosc wejscia na arene = numer pasa.
Franco.nextFormationId = 0

function Franco:init()
    Unit.init(self, -GAME_W * 0.06, GAME_H * 0.30)

    self.unitType = "franco"
    self.team = "hero"

    self.maxHP = 60
    self.hp = 60

    self.scale = 1.50
    self.facing = 1

    self.spawnX = -GAME_W * 0.06
    self.entryX = GAME_W * 0.15
    self.x = self.spawnX

    self.minX = GAME_W * 0.15
    self.maxX = GAME_W * 0.58
    self.minY = StageLayout.moveMinY
    self.maxY = StageLayout.moveMaxY

    self.moveSpeed = GAME_W * 0.075

    ------------------------------------------------
    -- ODWROT DO IZZY
    ------------------------------------------------
    self.retreatSpeed = self.moveSpeed * 0.95
    self.retreatStopDistance = GAME_W * 0.055
    self.retreatYFollow = 0.35

    -- Elastyczny front RANGED: Franco oddaje zdobyty teren, gdy
    -- nie musi juz stac tak gleboko. minX pozostaje twarda linia
    -- odwrotu - nie ucieka poza strefe walki.
    self.rearDriftSpeed = self.moveSpeed * 0.40
    self.rearRangeFactor = 0.88


    ------------------------------------------------
    -- RANGED / ARTYLERIA
    ------------------------------------------------
    self.minRange = GAME_W * 0.20
    self.maxRange = GAME_W * 0.54
    self.rangeY = GAME_H * 0.075

    self.aoeDamage = 16
    self.aoeRadiusX = GAME_W * 0.075
    self.aoeRadiusY = GAME_H * 0.055

    self.zomoTruckCooldown = 0
    self.zomoTruckTarget = nil
    self.attackInterval = 2.80
    self.attackTimer = self.attackInterval

    self.throwPrepTime = 0.24
    self.throwHoldTime = 0.22
    self.throwTimer = 0
    self.throwFrame = 1
    self.throwReleased = false
    self.throwTargetX = nil
    self.throwTargetY = nil

    ------------------------------------------------
    -- PREDYKCJA RZUTU
    ------------------------------------------------

    -- Franco zapamiętuje faktyczny ruch każdego enemy.
    -- Dzięki temu nie opieramy celowania na samym facing.
    self.enemyMotion = {}

    -- Ile sekund ruchu przeciwnika przewidujemy do przodu.
    self.throwPredictionTime = 0.45

    -- Minimalne / maksymalne wyprzedzenie rzutu.
    self.throwLeadMin = GAME_W * 0.018
    self.throwLeadMax = GAME_W * 0.055

    ------------------------------------------------
    -- MELEE FALLBACK
    ------------------------------------------------
    self.meleeDamage = 10
    self.meleeDistanceX = GAME_W * Unit.MELEE_RANGE_X_RATIO
    self.meleeDistanceY = GAME_H * Unit.MELEE_RANGE_Y_RATIO
    self.meleeCooldown = 1.30
    self.meleeTimer = self.meleeCooldown
    self.meleeWindup = 0.24
    self.meleeHitHold = 0.20
    self.meleeFrame = 1
    self.meleeStateTimer = 0
    self.meleeTarget = nil
    self.meleeDidHit = false

    ------------------------------------------------
    -- GRAFIKI
    ------------------------------------------------
    self.idleFrames = {
        asset.franco_idle_01,
        asset.franco_idle_02
    }

    self.walkFrames = {
        asset.franco_walk_01,
        asset.franco_walk_02,
        asset.franco_walk_03,
        asset.franco_walk_04
    }

    self.throwFrames = {
        asset.franco_throw_01,
        asset.franco_throw_02
    }

    self.punchFrames = {
        asset.franco_punch_01,
        asset.franco_punch_02
    }

    self.deadFrame = asset.franco_dead_01

    ------------------------------------------------
    -- ANIM
    ------------------------------------------------
    self.idleFrame = 1
    self.idleTimer = 0
    self.idleFrameTime = 0.25

    self.walkFrame = 1
    self.walkTimer = 0
    self.walkFrameTime = 0.10

    ------------------------------------------------
    -- MAŁY RUCH
    ------------------------------------------------
    self.shuffleTimer = 0
    self.shuffleInterval = 1.0 + math.random()
    self.shuffleOffsetX = 0
    self.shuffleOffsetY = 0
    self.shuffleMaxX = GAME_W * 0.012
    self.shuffleMaxY = GAME_H * 0.018
    self.shuffleSpeed = self.moveSpeed * 0.35

    ------------------------------------------------
    -- KREW
    ------------------------------------------------
    self.bloodFrames = {
        asset.blood_01,
        asset.blood_02,
        asset.blood_03,
        asset.blood_04
    }
    self.bloodBursts = {}
    self.bloodFrameTime = 0.05
    self.bloodScale = 2.0

    ------------------------------------------------
    -- FRANCO SPREAD
    -- Kazdy Franco ma swoj pas w pionie (wysokosc walki / liczba
    -- zywych Franco) i bezpieczny odstep od innych Franco.
    ------------------------------------------------
    Franco.nextFormationId = (Franco.nextFormationId or 0) + 1
    self.formationId = Franco.nextFormationId
    self.formationJitter = 0
    self.formationJitterTimer = 0
    self.formationIndex = 1
    self.formationCount = 1
    self.formationY = nil
    self.formationXOffset = 0
    self.spreadGapX = GAME_W * 0.055   -- ok. 140 px
    self.spreadGapY = GAME_H * 0.0625  -- ok. 90 px
    self.spreadSpeed = self.moveSpeed * 0.70
    self.rearStagger = GAME_W * 0.031  -- ok. 80 px dalej dla co drugiego

    self.target = nil
    self.state = "enter"
end

------------------------------------------------
-- FRANCO SPREAD
------------------------------------------------

function Franco:isLivingFranco(unit)
    return unit and unit.unitType == "franco" and not unit.removed
        and not unit.dead and unit.isAlive and unit:isAlive()
end

function Franco:updateFormation(dt, heroes)
    local index, count = 1, 0
    for _, hero in ipairs(heroes or {}) do
        if self:isLivingFranco(hero) then
            count = count + 1
            if hero ~= self and (hero.formationId or 0) < (self.formationId or 0) then
                index = index + 1
            end
        end
    end
    count = math.max(1, count)

    -- Nowy losowy punkt w pasie co 2-3 s: Franco chodzi, nie stoi w szeregu.
    self.formationJitterTimer = (self.formationJitterTimer or 0) - dt
    if self.formationJitterTimer <= 0 then
        self.formationJitterTimer = 2.0 + math.random()
        self.formationJitter = math.random() * 2 - 1
    end

    local minY, maxY = self.minY, self.maxY
    local band = (maxY - minY) / count
    -- Pas 1 u gory, kolejne nizej.
    local center = maxY - band * (index - 0.5)
    self.formationIndex = index
    self.formationCount = count
    self.formationY = center + self.formationJitter * band * 0.25
    self.formationXOffset = (count > 1 and index % 2 == 0) and -self.rearStagger or 0
end

-- Najblizszy punkt przy wlasnym pasie, z ktorego cel jest jeszcze w zasiegu Y.
function Franco:getLaneY(targetY)
    local laneY = self.formationY or self.y
    if not targetY then return laneY end
    local reach = self.rangeY * 0.80
    if laneY > targetY + reach then return targetY + reach end
    if laneY < targetY - reach then return targetY - reach end
    return laneY
end

function Franco:moveYToward(desiredY, speed, dt)
    local step = speed * dt
    if math.abs(desiredY - self.y) <= step then
        self.y = desiredY
    elseif desiredY > self.y then
        self.y = self.y + step
    else
        self.y = self.y - step
    end
end

-- Bezpieczny odstep: Franco rozchodzi sie z innymi Franco (glownie w pionie).
function Franco:applySpread(dt, heroes)
    local pushX, pushY = 0, 0
    for _, other in ipairs(heroes or {}) do
        if other ~= self and self:isLivingFranco(other) then
            local dx = self.x - other.x
            local dy = self.y - other.y
            if math.abs(dx) < self.spreadGapX and math.abs(dy) < self.spreadGapY then
                local overlapY = 1 - math.abs(dy) / self.spreadGapY
                local dirY = dy > 0 and 1 or (dy < 0 and -1
                    or ((self.formationId or 0) > (other.formationId or 0) and -1 or 1))
                pushY = pushY + dirY * overlapY
                local overlapX = 1 - math.abs(dx) / self.spreadGapX
                local dirX = dx > 0 and 1 or (dx < 0 and -1
                    or ((self.formationId or 0) > (other.formationId or 0) and -1 or 1))
                pushX = pushX + dirX * overlapX
            end
        end
    end
    if pushX == 0 and pushY == 0 then return false end
    local step = self.spreadSpeed * dt
    -- Gotowy do rzutu, ale cel poza zasiegiem Y: odstep pcha slabiej,
    -- zeby Franco mogl wejsc w zasieg i rzucic (potem znow sie rozchodzi).
    if self.target and self.attackTimer >= self.attackInterval
        and not self:isReadyForRanged(self.target) then
        step = step * 0.35
    end
    local oldX, oldY = self.x, self.y
    self.x = math.max(self.minX, math.min(self.maxX, self.x + math.max(-1, math.min(1, pushX)) * step))
    self.y = math.max(self.minY, math.min(self.maxY, self.y + math.max(-1, math.min(1, pushY)) * step))
    -- Przy krawedzi areny pchamy w druga strone.
    if self.y == oldY and pushY ~= 0 then
        self.y = math.max(self.minY, math.min(self.maxY, self.y - (pushY > 0 and 1 or -1) * step))
    end
    return math.abs(self.x - oldX) > 0.01 or math.abs(self.y - oldY) > 0.01
end

function Franco:isLivingEnemy(enemy)
    return enemy
        and enemy.isAlive
        and enemy:isAlive()
        and enemy.team == "enemy"
end

function Franco:updateFacing(target)
    if not target then return end
    if target.x > self.x then
        self.facing = 1
    elseif target.x < self.x then
        self.facing = -1
    end
end

------------------------------------------------
-- PRIORYTET: NAJWIĘKSZA GRUPA
------------------------------------------------
function Franco:countCluster(center, enemies)
    local count = 0

    for _, enemy in ipairs(enemies or {}) do
        if self:isLivingEnemy(enemy) then
            if math.abs(enemy.x - center.x) <= self.aoeRadiusX
            and math.abs(enemy.y - center.y) <= self.aoeRadiusY then
                count = count + 1
            end
        end
    end

    return count
end

-- Each Franco may reserve one truck shot, then returns to normal priorities.
function Franco:getZomoTruckTarget()
    if (self.zomoTruckCooldown or 0)>0 or activeArenaKind~="ZOMO"
        or not gate or not gate.isDeveloperZomoTruck or not gate.vehicleArrived
        or gate.destroyed or not gate.interruptWater then return nil end
    local rect=gate:getTruckAttackRectWorld()
    if not rect then return nil end
    local truck=gate
    return {x=rect.centerX,y=math.max(rect.bottom,math.min(rect.top,self.y)),
        team="enemy",unitType="gate",zomoTruck=truck,
        isAlive=function()return not truck.destroyed and truck.vehicleArrived end}
end

function Franco:findBestCluster(enemies)
    local truckTarget=self:getZomoTruckTarget()
    if truckTarget then return truckTarget end
    if self._rangedGroupManaged then
        local target=self._rangedGroupTarget
        if self:isLivingEnemy(target) then return target end
        return nil
    end

    local best = nil
    local bestCount = -1
    local bestDistance = nil

    for _, enemy in ipairs(enemies or {}) do
        if self:isLivingEnemy(enemy) then
            local count = self:countCluster(enemy, enemies)

            local dx = enemy.x - self.x
            local dy = enemy.y - self.y
            local distance = dx * dx + dy * dy

            if not best
            or count > bestCount
            or (count == bestCount and distance < bestDistance) then
                best = enemy
                bestCount = count
                bestDistance = distance
            end
        end
    end

    return best, bestCount
end

function Franco:isInMeleeRange(enemy)
    return self:isLivingEnemy(enemy)
        and math.abs(enemy.x - self.x) <= self.meleeDistanceX
        and math.abs(enemy.y - self.y) <= self.meleeDistanceY
end

function Franco:findMeleeThreat(enemies)
    local best = nil
    local bestDistance = nil

    for _, enemy in ipairs(enemies or {}) do
        if self:isInMeleeRange(enemy) then
            local dx = enemy.x - self.x
            local dy = enemy.y - self.y
            local d = dx * dx + dy * dy

            if not best or d < bestDistance then
                best = enemy
                bestDistance = d
            end
        end
    end

    return best
end

function Franco:updateEnter(dt)
    self.facing = 1

    if self.x < self.entryX then
        self.x = math.min(self.entryX, self.x + self.moveSpeed * dt)
        self.state = "enter"
        self:updateWalkAnimation(dt)
        return
    end

    self.x = self.entryX
    self:setState("idle")
end

------------------------------------------------
-- ŚLEDZENIE RUCHU ENEMY
------------------------------------------------

function Franco:updateEnemyMotion(enemies, dt)

    for _, enemy in ipairs(enemies or {}) do

        if self:isLivingEnemy(enemy) then

            local motion =
                self.enemyMotion[enemy]

            if not motion then

                motion = {
                    lastX = enemy.x,
                    velocityX = 0
                }

                self.enemyMotion[enemy] =
                    motion

            else

                if dt > 0 then

                    motion.velocityX =
                        (
                            enemy.x -
                            motion.lastX
                        ) /
                        dt
                end

                motion.lastX =
                    enemy.x
            end
        end
    end
end


function Franco:getThrowLead(target)

    local motion =
        self.enemyMotion[target]

    local velocityX = 0

    if motion then
        velocityX =
            motion.velocityX or 0
    end

    ------------------------------------------------
    -- Brak realnego ruchu = rzut w aktualną pozycję.
    ------------------------------------------------

    if
        math.abs(velocityX) <
        GAME_W * 0.002
    then

        return 0
    end


    ------------------------------------------------
    -- SCENARIUSZ 1
    -- Franco po lewej, enemy po prawej i biegnie w lewo.
    -- Enemy ZBLIŻA SIĘ do Franco.
    -- Rzut PRZED enemy = w lewo.
    ------------------------------------------------

    if
        target.x >= self.x
        and
        velocityX < 0
    then

        local lead =
            math.abs(
                velocityX *
                self.throwPredictionTime
            )

        return
            -math.max(
                self.throwLeadMin,
                math.min(
                    self.throwLeadMax,
                    lead
                )
            )
    end


    ------------------------------------------------
    -- SCENARIUSZ 2
    -- Enemy minął Franco, jest po jego lewej
    -- i dalej biegnie w lewo w stronę Izzy.
    -- Enemy ODDALA SIĘ od Franco.
    -- Franco obraca się i rzuca PRZED niego = jeszcze w lewo.
    ------------------------------------------------

    if
        target.x < self.x
        and
        velocityX < 0
    then

        local lead =
            math.abs(
                velocityX *
                self.throwPredictionTime
            )

        return
            -math.max(
                self.throwLeadMin,
                math.min(
                    self.throwLeadMax,
                    lead
                )
            )
    end


    ------------------------------------------------
    -- SCENARIUSZ 3
    -- Franco jest po prawej, enemy po lewej,
    -- ale enemy zawrócił i biegnie znowu w stronę Franco.
    -- Rzut PRZED enemy = w prawo.
    ------------------------------------------------

    if
        target.x < self.x
        and
        velocityX > 0
    then

        local lead =
            math.abs(
                velocityX *
                self.throwPredictionTime
            )

        return
            math.max(
                self.throwLeadMin,
                math.min(
                    self.throwLeadMax,
                    lead
                )
            )
    end


    ------------------------------------------------
    -- DODATKOWY PRZYPADEK
    -- Enemy po prawej biegnie jeszcze bardziej w prawo.
    -- Też rzucamy przed jego faktyczny ruch.
    ------------------------------------------------

    if
        target.x >= self.x
        and
        velocityX > 0
    then

        local lead =
            math.abs(
                velocityX *
                self.throwPredictionTime
            )

        return
            math.max(
                self.throwLeadMin,
                math.min(
                    self.throwLeadMax,
                    lead
                )
            )
    end

    return 0
end


------------------------------------------------
-- THROW
------------------------------------------------
function Franco:startThrow(target)
    if not self:isLivingEnemy(target) then return false end

    self.target = target
    self.zomoTruckTarget=target.zomoTruck

    ------------------------------------------------
    -- PUNKT LĄDOWANIA = PRZED FAKTYCZNYM RUCHEM CELU
    ------------------------------------------------

    local leadX = target.zomoTruck and 0 or self:getThrowLead(target)

    self.throwTargetX =
        target.x +
        leadX

    self.throwTargetY =
        target.y

    self.throwTimer = 0
    self.throwFrame = 1
    self.throwReleased = false
    self.state = "throw"

    self:updateFacing(target)
    return true
end


------------------------------------------------
-- RANGED CARD: PODWOJNY STRZAL
------------------------------------------------

function Franco:isDoubleShotActive()
    return
        rangedCardEffects
        and
        (rangedCardEffects.doubleShotTimer or 0) > 0
end


function Franco:findDoubleShotCluster(
    enemies,
    primaryX,
    primaryY
)

    local best = nil
    local bestCount = -1
    local bestDistance = math.huge

    ------------------------------------------------
    -- Druga Bertha szuka osobnego klastra.
    -- Nie wybieramy centrum, ktore jest praktycznie
    -- tym samym wybuchem co pierwszy pocisk.
    ------------------------------------------------
    for _, enemy in ipairs(enemies or {}) do
        if self:isLivingEnemy(enemy) then

            local separationX =
                math.abs(
                    (enemy.x or 0)
                    - (primaryX or 0)
                )

            local separationY =
                math.abs(
                    (enemy.y or 0)
                    - (primaryY or 0)
                )

            local separated =
                separationX > self.aoeRadiusX * 0.75
                or
                separationY > self.aoeRadiusY * 0.75

            if separated then
                local count =
                    self:countCluster(
                        enemy,
                        enemies
                    )

                local dx =
                    (enemy.x or 0)
                    - self.x

                local dy =
                    (enemy.y or 0)
                    - self.y

                local distance =
                    dx * dx + dy * dy

                if
                    not best
                    or count > bestCount
                    or
                    (
                        count == bestCount
                        and distance < bestDistance
                    )
                then
                    best = enemy
                    bestCount = count
                    bestDistance = distance
                end
            end
        end
    end

    return best
end


function Franco:releaseBigBertha(bigBerthas, enemies)
    if self.throwReleased then
        return
    end

    self.throwReleased = true

    ------------------------------------------------
    -- PIERWSZA BERTHA = normalny strzal Franco.
    ------------------------------------------------
    local truck=self.zomoTruckTarget
    local shot=BigBertha(self,self.throwTargetX,self.throwTargetY,
        truck and {} or enemies,self.aoeDamage)
    if truck then
        -- Keep normal blast targets, but prevent fence aiming from moving the shot.
        shot.enemies=enemies
        self.zomoTruckCooldown=20
        self.zomoTruckTarget=nil
        local explode=shot.explode
        shot.explode=function(projectile)
            local first=not projectile.didDamage
            local eligible=first and not projectile.damageHeroes and not projectile.safeReflection
                and gate==truck and activeArenaKind=="ZOMO" and not truck.destroyed
            explode(projectile)
            if eligible then
                local rect=truck:getTruckAttackRectWorld()
                if rect and projectile.x>=rect.left-45 and projectile.x<=rect.right+45
                    and projectile.y>=rect.bottom-45 and projectile.y<=rect.top+45 then
                    truck:interruptWater(3)
                    self.zomoTruckCooldown=20
                    -- Damage still obeys the truck's existing protection by living ZOMO.
                    truck:takeDamage(projectile.damage,{source=self,type="aoe"})
                end
            end
        end
    end
    table.insert(bigBerthas,shot)

    ------------------------------------------------
    -- PODWOJNY STRZAL:
    -- druga FIZYCZNA Bertha z normalnym AOE i DMG.
    -- Najpierw szuka innego klastra.
    ------------------------------------------------
    if self:isDoubleShotActive() then

        local secondTarget =
            self:findDoubleShotCluster(
                enemies,
                self.throwTargetX,
                self.throwTargetY
            )

        local secondX =
            self.throwTargetX

        local secondY =
            self.throwTargetY

        if secondTarget then
            local leadX =
                self:getThrowLead(
                    secondTarget
                )

            secondX =
                secondTarget.x
                + leadX

            secondY =
                secondTarget.y
        end

        table.insert(
            bigBerthas,
            BigBertha(
                self,
                secondX,
                secondY,
                enemies,
                self.aoeDamage
            )
        )
    end

    self.attackTimer = 0
end


function Franco:updateThrow(dt, bigBerthas, enemies)
    self.throwTimer = self.throwTimer + dt

    if self.throwFrame == 1
    and self.throwTimer >= self.throwPrepTime then
        self.throwFrame = 2
        self.throwTimer = 0

        self:releaseBigBertha(bigBerthas, enemies)
        return
    end

    if self.throwFrame == 2
    and self.throwTimer >= self.throwHoldTime then
        self.throwFrame = 1
        self.throwTimer = 0
        self.throwReleased = false
        self:setState("idle")
    end
end

------------------------------------------------
-- MELEE
------------------------------------------------
function Franco:startMelee(target)
    if not self:isLivingEnemy(target) then return false end

    self.meleeTarget = target
    self.meleeFrame = 1
    self.meleeStateTimer = 0
    self.meleeDidHit = false
    self.state = "melee"

    self:updateFacing(target)
    return true
end

function Franco:updateMelee(dt)
    if not self:isLivingEnemy(self.meleeTarget)
    and not self.meleeDidHit then
        self:setState("idle")
        self.meleeTarget = nil
        return
    end

    if self:isLivingEnemy(self.meleeTarget) then
        self:updateFacing(self.meleeTarget)
    end

    self.meleeStateTimer = self.meleeStateTimer + dt

    if self.meleeFrame == 1
    and self.meleeStateTimer >= self.meleeWindup then
        self.meleeFrame = 2
        self.meleeStateTimer = 0

        if not self.meleeDidHit
        and self:isInMeleeRange(self.meleeTarget) then
            self.meleeDidHit = true

            if combatSystem then
                combatSystem:damage(
                    self.meleeTarget,
                    {
                        amount = self.meleeDamage,
                        source = self,
                        type = "melee"
                    }
                )
            end
        end

        return
    end

    if self.meleeFrame == 2
    and self.meleeStateTimer >= self.meleeHitHold then
        self.meleeTimer = 0
        self.meleeTarget = nil
        self.meleeFrame = 1
        self.meleeStateTimer = 0
        self.meleeDidHit = false
        self:setState("idle")
    end
end

------------------------------------------------
-- MOVEMENT
------------------------------------------------
function Franco:updateShuffle(dt)
    self.shuffleTimer = self.shuffleTimer + dt

    if self.shuffleTimer >= self.shuffleInterval then
        self.shuffleTimer = 0
        self.shuffleInterval = 1.0 + math.random()

        self.shuffleOffsetX =
            (math.random() * 2 - 1) * self.shuffleMaxX

        self.shuffleOffsetY =
            (math.random() * 2 - 1) * self.shuffleMaxY
    end
end

function Franco:findIzzy(heroes)

    for _, hero in ipairs(heroes or {}) do

        if
            hero
            and
            hero.unitType == "izzy"
            and
            hero.isAlive
            and
            hero:isAlive()
        then

            return hero
        end
    end

    return nil
end


function Franco:getFrontPressureX(enemies)
    local bestX = nil

    for _, enemy in ipairs(enemies or {}) do
        if
            self:isLivingEnemy(enemy)
            and enemy.stageEntryComplete ~= false
        then
            local ex = enemy.x or GAME_W
            if not bestX or ex < bestX then
                bestX = ex
            end
        end
    end

    return bestX
end

function Franco:getRearDesiredX(enemies)
    local frontX = self:getFrontPressureX(enemies)

    if not frontX then
        return self.minX
    end

    return math.max(
        self.minX,
        math.min(
            self.maxX,
            frontX - self.maxRange * self.rearRangeFactor + (self.formationXOffset or 0)
        )
    )
end

function Franco:updateRearDrift(dt, enemies)
    local desiredX = self:getRearDesiredX(enemies)
    local oldX, oldY = self.x, self.y

    -- Bez celu Franco spokojnie wraca do swojego pasa.
    if self.formationY then
        self:moveYToward(self.formationY, self.shuffleSpeed, dt)
        self.y = math.max(self.minY, math.min(self.y, self.maxY))
    end

    if self.x > desiredX + 4 then
        self.x = math.max(desiredX, self.x - self.rearDriftSpeed * dt)
        self.x = math.max(self.minX, math.min(self.x, self.maxX))
    end

    if math.abs(self.x - oldX) > 0.01 or math.abs(self.y - oldY) > 0.01 then
        self:setState("walk")
        self:updateWalkAnimation(dt)
        return true
    end

    return false
end

function Franco:updateMovement(dt, target, heroes, enemies)
    if not self:isLivingEnemy(target) then
        if not self:updateRearDrift(dt, enemies) then
            self:setState("idle")
            self:updateIdleAnimation(dt)
        end
        return
    end

    self:updateFacing(target)
    self:updateShuffle(dt)

    local dx = target.x - self.x
    local dy = target.y - self.y
    local absX = math.abs(dx)
    local absY = math.abs(dy)

    local oldX = self.x
    local oldY = self.y

    if absX > self.maxRange then

        -- Wróg jest za daleko:
        -- Franco podchodzi tylko tyle, by wejść w zasięg.
        if dx > 0 then
            self.x = self.x + self.moveSpeed * dt
        else
            self.x = self.x - self.moveSpeed * dt
        end

    elseif absX < self.minRange then

        ------------------------------------------------
        -- WRÓG ZA BLISKO = ODWROT DO IZZY
        ------------------------------------------------

        local izzy =
            self:findIzzy(
                heroes
            )

        local retreatX =
            self.minX

        local retreatY =
            self.y

        if izzy then

            retreatX =
                izzy.x +
                self.retreatStopDistance

            -- Odwrot w swoim pasie, nie wszyscy do jednego punktu przy Izzym.
            local laneY = self.formationY or izzy.y
            retreatY =
                self.y +
                (
                    laneY -
                    self.y
                ) *
                self.retreatYFollow
        end

        if self.x > retreatX then

            self.x =
                math.max(
                    retreatX,
                    self.x -
                    self.retreatSpeed * dt
                )
        end

        local yStep =
            self.retreatSpeed *
            0.45 *
            dt

        if retreatY > self.y then

            self.y =
                math.min(
                    retreatY,
                    self.y + yStep
                )

        elseif retreatY < self.y then

            self.y =
                math.max(
                    retreatY,
                    self.y - yStep
                )
        end

    else

        ------------------------------------------------
        -- DOBRY DYSTANS = ODDANIE ZBEDNEGO TERENU + SHUFFLE
        ------------------------------------------------

        local desiredRearX = self:getRearDesiredX(enemies)
        if self.x > desiredRearX + 4 then
            self.x = math.max(
                desiredRearX,
                self.x - self.rearDriftSpeed * dt
            )
        end

        local step =
            self.shuffleSpeed *
            dt

        self.x =
            self.x +
            math.max(
                -step,
                math.min(
                    step,
                    self.shuffleOffsetX
                )
            )

        self.y =
            self.y +
            math.max(
                -step * 0.75,
                math.min(
                    step * 0.75,
                    self.shuffleOffsetY
                )
            )

        self.shuffleOffsetX =
            self.shuffleOffsetX *
            0.90

        self.shuffleOffsetY =
            self.shuffleOffsetY *
            0.90
    end

    -- Pion: jak najblizej wlasnego pasa, ale z celem w zasiegu Y.
    local laneY = self:getLaneY(target.y)
    if math.abs(laneY - self.y) > 4 then
        self:moveYToward(laneY, self.moveSpeed * 0.50, dt)
    end

    self.x = math.max(self.minX, math.min(self.x, self.maxX))
    self.y = math.max(self.minY, math.min(self.y, self.maxY))

    local moved =
        math.abs(self.x - oldX) > 0.01
        or math.abs(self.y - oldY) > 0.01

    if moved then
        self:setState("walk")
        self:updateWalkAnimation(dt)
    else
        self:setState("idle")
        self:updateIdleAnimation(dt)
    end
end

function Franco:isReadyForRanged(target)
    if not self:isLivingEnemy(target) then return false end

    local dx = math.abs(target.x - self.x)
    local dy = math.abs(target.y - self.y)

    return dx >= self.minRange
        and dx <= self.maxRange
        and dy <= self.rangeY
end

------------------------------------------------
-- BLOOD / DAMAGE
------------------------------------------------
function Franco:addBloodBurst(hitData)
    local bloodFacing = self.facing or 1

    if hitData and hitData.source and hitData.source.x then
        if hitData.source.x < self.x then
            bloodFacing = 1
        else
            bloodFacing = -1
        end
    end

    table.insert(
        self.bloodBursts,
        {
            timer = 0,
            frame = 1,
            facing = bloodFacing,
            offsetX = GAME_W * (math.random(-8, 8) / 1000),
            offsetY = GAME_H * (math.random(-5, 7) / 1000),
            scale = self.bloodScale * (0.90 + math.random() * 0.20)
        }
    )
end

function Franco:updateBloodBursts(dt)
    for i = #self.bloodBursts, 1, -1 do
        local burst = self.bloodBursts[i]
        burst.timer = burst.timer + dt

        if burst.timer >= self.bloodFrameTime then
            burst.timer = burst.timer - self.bloodFrameTime
            burst.frame = burst.frame + 1

            if burst.frame > #self.bloodFrames then
                table.remove(self.bloodBursts, i)
            end
        end
    end
end

function Franco:takeDamage(amount, hitData)
    if self.dead or self.removed then return end

    Unit.takeDamage(self, amount, hitData)

    -- franco_hit_01 NIE jest używany.
    if not hitData or hitData.type ~= "bleed" then
        self:addBloodBurst(hitData)
    end
end

function Franco:onDeath(hitData)
    self.target = nil
    self.meleeTarget = nil
    self.state = "dead"
    self.status = {}
end

------------------------------------------------
-- ANIM
------------------------------------------------
function Franco:updateIdleAnimation(dt)
    self.idleTimer = self.idleTimer + dt

    if self.idleTimer >= self.idleFrameTime then
        self.idleTimer = self.idleTimer - self.idleFrameTime
        self.idleFrame = self.idleFrame + 1

        if self.idleFrame > #self.idleFrames then
            self.idleFrame = 1
        end
    end
end

function Franco:updateWalkAnimation(dt)
    self.walkTimer = self.walkTimer + dt

    if self.walkTimer >= self.walkFrameTime then
        self.walkTimer = self.walkTimer - self.walkFrameTime
        self.walkFrame = self.walkFrame + 1

        if self.walkFrame > #self.walkFrames then
            self.walkFrame = 1
        end
    end
end

------------------------------------------------
-- UPDATE
------------------------------------------------
function Franco:update(
    dt,
    enemies,
    bricks,
    bottles,
    medkits,
    heroes,
    bigBerthas
)
    if self.removed then return end

    ------------------------------------------------
    -- ZAPAMIĘTAJ REALNY KIERUNEK RUCHU ENEMY
    -- także podczas animacji rzutu / odwrotu
    ------------------------------------------------

    self:updateEnemyMotion(
        enemies,
        dt
    )

    if self.dead then
        self:updateBloodBursts(dt)
        self:updateDeath(dt)
        return
    end

    if statusSystem then
        statusSystem:updateUnit(self, dt)

        if self.dead then return end

        if statusSystem:isStunned(self) then
            self:updateBloodBursts(dt)
            return
        end
    end

    self.zomoTruckCooldown=math.max(0,(self.zomoTruckCooldown or 0)-math.max(0,dt or 0))

    self.attackTimer = math.min(
        self.attackInterval,
        self.attackTimer + dt
    )

    self.meleeTimer = math.min(
        self.meleeCooldown,
        self.meleeTimer + dt
    )

    if self.state == "enter" then
        self:updateEnter(dt)
        self:updateBloodBursts(dt)
        return
    end

    if self.state == "throw" then
        self:updateThrow(dt, bigBerthas, enemies)
        self:updateBloodBursts(dt)
        return
    end

    if self.state == "melee" then
        self:updateMelee(dt)
        self:updateBloodBursts(dt)
        return
    end

    self:updateFormation(dt, heroes)

    local meleeThreat =
        self:findMeleeThreat(enemies)

    if meleeThreat then
        self.target = meleeThreat

        if self.meleeTimer >= self.meleeCooldown then
            self:startMelee(meleeThreat)
            self:updateBloodBursts(dt)
            return
        end

        -- Bezposrednie zagrozenie ma priorytet nawet gdy punch jest
        -- jeszcze na cooldownie. Franco nie rozpoczyna wtedy rzutu
        -- w daleki klaster ponad glowa enemy, ktory stoi przy nim.
        self:updateMovement(dt, meleeThreat, heroes, enemies)
        self:updateBloodBursts(dt)
        return
    end

    local target =
        self:findBestCluster(enemies)

    self.target = target

    if target
    and self.attackTimer >= self.attackInterval
    and self:isReadyForRanged(target) then
        self:startThrow(target)
        self:updateBloodBursts(dt)
        return
    end

    self:updateMovement(dt, target, heroes, enemies)
    if self:applySpread(dt, heroes) and self.state ~= "walk" then
        self:setState("walk")
        self:updateWalkAnimation(dt)
    end
    self:updateBloodBursts(dt)
end

------------------------------------------------
-- IMAGE / DRAW
------------------------------------------------
function Franco:getCurrentImage()
    if self.dead then
        return self.deadFrame
    end

    if self.state == "throw" then
        return self.throwFrames[self.throwFrame]
    end

    if self.state == "melee" then
        return self.punchFrames[self.meleeFrame]
    end

    if self.state == "walk"
    or self.state == "enter" then
        return self.walkFrames[self.walkFrame]
    end

    return self.idleFrames[self.idleFrame]
end

function Franco:draw()
    if self.removed then return end

    local img = self:getCurrentImage()
    if not img then return end

    pushMatrix()
    pushStyle()

    translate(self.x, self.y)
    scale(self.scale * (UNIT_VISUAL_SCALE or 2.20) * self.facing, self.scale * (UNIT_VISUAL_SCALE or 2.20))
    tint(255, self.alpha)
    sprite(img, 0, 0)

    popStyle()
    popMatrix()

    for _, burst in ipairs(self.bloodBursts) do
        local bloodImg = self.bloodFrames[burst.frame]

        if bloodImg then
            pushMatrix()
            pushStyle()

            translate(
                self.x + burst.offsetX,
                self.y + GAME_H * 0.025 + burst.offsetY
            )

            scale(
                burst.scale * (EFFECT_VISUAL_SCALE or 2.00) * burst.facing,
                burst.scale * (EFFECT_VISUAL_SCALE or 2.00)
            )

            sprite(bloodImg, 0, 0)

            popStyle()
            popMatrix()
        end
    end
end

