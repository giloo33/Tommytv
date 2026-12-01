-- Zomo1.lua | 2026-12-01
-- Hooligan Numer Jeden by Tomasz Ortyl
-- BOSS ZOMO | finale skirmish line: intercept-box targeting, pull off Bolo, Izzy last
-- BOLO ZOMO1 | finale damage 50 (was 80), same as ZOMO arena
-- PODSTAWOWY ENEMY ZOMO
-- 140 HP / 50 DMG (also on BOLO finale) / speed = 90% Ethana
-- Bez specjalnych umiejetnosci: idzie do HERO i atakuje palka.

Zomo1 = class(Unit)

function Zomo1:init()
    Unit.init(
        self,
        GAME_W + GAME_W * 0.08,
        GAME_H * 0.30
    )

    self.unitType = "zomo1"
    self.team = "enemy"
    self.isMelee = true

    self.stageEntryComplete = false
    self.stageEntryY = StageLayout.randomEnemyExitY()
    self.entryFacing = 1
    self.facing = 1

    self.maxHP = 140
    self.hp = self.maxHP
    -- Boss arena has its own stronger ZOMO; ordinary ZOMO arenas use 50.
    local bossArena = activeMapBattleNodeType == "boss"
        or activeMapBattleNodeType == "developer_bolo_test"
        or developerBossTestActive == true
    -- Finał: 50 jak na zwyklej planszy ZOMO (bylo 80); skalowanie posilkow Bolo i tak je podnosi.
    self.damage = 50
    self._bossArenaZomo = bossArena

    self.speedStat = 7
    self.scale = 1.50
    self.moveSpeed = GAME_W * 0.117

    self.minY = StageLayout.moveMinY
    self.maxY = StageLayout.moveMaxY

    self.attackDistanceX =
        GAME_W * (Unit.MELEE_RANGE_X_RATIO or 0.045)

    self.attackDistanceY =
        GAME_H * (Unit.MELEE_RANGE_Y_RATIO or 0.030)

    -- ZOMO1 ma byc agresywnym melee. Przy ciasnym skupisku RANGED/IZZY
    -- nie moze krazyc miedzy kilkoma celami ani pudlowac przez kilka px Y.
    self.attackDistanceX = math.max(self.attackDistanceX, GAME_W * 0.050)
    self.attackDistanceY = math.max(self.attackDistanceY, GAME_H * 0.050)
    self.attackReleaseX = self.attackDistanceX * 1.45
    self.attackReleaseY = self.attackDistanceY * 1.45

    -- Gdy ZOMO1 wejdzie juz blisko konkretnego HERO, blokuje ten cel do
    -- smierci / wyjscia z realnej strefy walki. To zapobiega oscylacji targetu
    -- pomiedzy kilkoma RANGED stojacymi obok Izziego.
    self.targetLockRadiusX = GAME_W * 0.095
    self.targetLockRadiusY = GAME_H * 0.120

    self.target = nil

    -- Target nie moze byc przyklejony na stale. ZOMO1 co chwile
    -- sprawdza, kto jest najblizszym aktywnym HERO. Dzięki temu, jesli
    -- poczatkowo na arenie byl tylko Izzy, po wyjsciu zwyklego HERO
    -- natychmiast porzuci Izziego i przejdzie na nowy cel.
    self.targetRefreshInterval = 0.16
    self.targetRefreshTimer = 0

    self.idleFrames = {
        asset.zomo1_idle_01,
        asset.zomo1_idle_02 or asset.zomo1_idle_01
    }

    self.walkFrames = {
        asset.zomo1_walk_01 or asset.zomo1_idle_01,
        asset.zomo1_walk_02 or asset.zomo1_walk_01 or asset.zomo1_idle_01,
        asset.zomo1_walk_03 or asset.zomo1_walk_01 or asset.zomo1_idle_01,
        asset.zomo1_walk_04 or asset.zomo1_walk_01 or asset.zomo1_idle_01
    }

    self.hitFrames = {
        asset.zomo1_hit_01 or asset.zomo1_idle_01,
        asset.zomo1_hit_02 or asset.zomo1_hit_01 or asset.zomo1_idle_01
    }

    self.deadFrame = asset.zomo1_dead_01 or asset.zomo1_idle_01
    self.dragFrame = asset.zomo1_drag_01 or self.deadFrame

    self.idleFrame = 1
    self.idleTimer = 0
    self.idleFrameTime = 0.24

    self.walkFrame = 1
    self.walkTimer = 0
    self.walkFrameTime = 0.10

    -- Prosty atak 01 -> 02 -> powrot. Damage wpada na klatce 02.
    self.state = "idle"
    self.attackPhase = nil
    self.attackTimer = 0
    self.attackWindup = 0.16
    self.chargeAttackWindup = 0.06 -- only the first hit during CLEAN RUSH
    self.currentAttackWindup = nil
    self.attackHold = 0.18
    self.attackCooldown = 1.45
    self.attackCooldownTimer = 0
    self.didHit = false

    self.isDragged = false
    self.draggedBy = nil
    self.preDragState = nil

    self.corpseDuration = 3.0
    self.fadeDuration = 2.0
end

function Zomo1:hasTarget()
    return
        self.target ~= nil
        and self.target.isAlive
        and self.target:isAlive()
end

function Zomo1:isTargetInAttackRange()
    if not self:hasTarget() then return false end

    local dx = math.abs((self.target.x or 0) - (self.x or 0))
    local dy = math.abs((self.target.y or 0) - (self.y or 0))

    return
        dx <= self.attackDistanceX
        and dy <= self.attackDistanceY
end

function Zomo1:isTargetInAttackReleaseRange()
    if not self:hasTarget() then return false end

    local dx = math.abs((self.target.x or 0) - (self.x or 0))
    local dy = math.abs((self.target.y or 0) - (self.y or 0))

    return
        dx <= (self.attackReleaseX or self.attackDistanceX)
        and dy <= (self.attackReleaseY or self.attackDistanceY)
end

function Zomo1:isTargetLockedClose()
    if not self:hasTarget() then return false end

    local dx = math.abs((self.target.x or 0) - (self.x or 0))
    local dy = math.abs((self.target.y or 0) - (self.y or 0))

    return
        dx <= (self.targetLockRadiusX or GAME_W*0.095)
        and dy <= (self.targetLockRadiusY or GAME_H*0.120)
end

function Zomo1:updateIdleAnimation(dt)
    self.idleTimer = self.idleTimer + dt
    while self.idleTimer >= self.idleFrameTime do
        self.idleTimer = self.idleTimer - self.idleFrameTime
        self.idleFrame = self.idleFrame + 1
        if self.idleFrame > #self.idleFrames then
            self.idleFrame = 1
        end
    end
end

function Zomo1:updateWalkAnimation(dt)
    self.walkTimer = self.walkTimer + dt
    while self.walkTimer >= self.walkFrameTime do
        self.walkTimer = self.walkTimer - self.walkFrameTime
        self.walkFrame = self.walkFrame + 1
        if self.walkFrame > #self.walkFrames then
            self.walkFrame = 1
        end
    end
end

function Zomo1:findTarget(heroTargets)
    local candidates = {}

    for _,hero in ipairs(heroTargets or {}) do
        if hero and hero.isAlive and hero:isAlive() then
            table.insert(candidates,hero)
        end
    end

    if #candidates == 0 then
        self.target = nil
        return
    end

    -- FINAŁ BOLO: tyraliera lapie hero w polu przechwycenia, Izzy dopiero na koncu.
    if self._bossTyraliera and BossZomo then
        local pick,handled = BossZomo:pickTarget(self,candidates)
        if handled then
            self.target = pick
            return
        end
    end

    ------------------------------------------------
    -- SMART TARGETING
    --
    -- Uzywamy wspolnego TargetingSystem:
    -- * preferuje bliskie cele,
    -- * rozdziela napastnikow miedzy podobnie bliskich HERO,
    -- * preferredMaxAttackers = 3 nie jest twardym limitem.
    ------------------------------------------------
    if targetingSystem and targetingSystem.nearest then
        self.target =
            targetingSystem:nearest(
                self,
                candidates,
                "hero"
            )

        if self.target then
            return
        end
    end

    ------------------------------------------------
    -- FALLBACK tylko gdy TargetingSystem nie jest dostepny.
    ------------------------------------------------
    local best = nil
    local bestScore = math.huge

    for _,hero in ipairs(candidates) do
        local dx = math.abs((hero.x or 0) - (self.x or 0))
        local dy = math.abs((hero.y or 0) - (self.y or 0))
        local score = dx + dy * 0.45

        if score < bestScore then
            best = hero
            bestScore = score
        end
    end

    self.target = best
end

function Zomo1:updateMovement(dt)
    if not self:hasTarget() then
        self.isMoving = false
        self.state = "idle"
        self:updateIdleAnimation(dt)
        return
    end

    if self:isTargetInAttackRange() then
        self.isMoving = false
        self.state = "combat_hold"
        return
    end

    local dx = (self.target.x or self.x) - self.x
    local dy = (self.target.y or self.y) - self.y
    local distance = math.sqrt(dx*dx + dy*dy)

    if distance <= 0.001 then
        self.isMoving = false
        return
    end

    local move = math.min(self.moveSpeed * dt,distance)
    self.x = self.x + (dx/distance) * move
    self.y = self.y + (dy/distance) * move
    self.y = math.max(self.minY,math.min(self.maxY,self.y))

    self.isMoving = true
    self.state = "walk"
    self:updateWalkAnimation(dt)
end

function Zomo1:startAttack(isChargeFirstHit)
    self.state = "attack"
    self.isMoving = false
    self.attackPhase = 1
    self.attackTimer = 0
    self.didHit = false
    self.currentAttackWindup = isChargeFirstHit and self.chargeAttackWindup or self.attackWindup
end

function Zomo1:dealAttackDamage()
    if
        self:hasTarget()
        and self:isTargetInAttackReleaseRange()
        and combatSystem
    then
        combatSystem:damage(
            self.target,
            {
                amount = self.damage,
                source = self,
                type = "melee"
            }
        )
    end
end

function Zomo1:updateAttack(dt)
    self.isMoving = false
    self.attackTimer = self.attackTimer + dt

    if self.attackPhase == 1 then
        if self.attackTimer >= (self.currentAttackWindup or self.attackWindup) then
            self.attackPhase = 2
            self.attackTimer = 0
            if not self.didHit then
                self.didHit = true
                self:dealAttackDamage()
            end
        end
        return
    end

    if self.attackPhase == 2 and self.attackTimer >= self.attackHold then
        self.attackPhase = nil
        self.attackTimer = 0
        self.attackCooldownTimer = self.attackCooldown
        self.currentAttackWindup = nil
        self.state = "idle"
    end
end

function Zomo1:setDraggedBySzajba(szajba)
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

function Zomo1:releaseFromSzajba()
    self.isDragged = false
    self.draggedBy = nil

    if not self.dead and not self.removed then
        self.state = "idle"
        self.isMoving = false
    end

    self.preDragState = nil
end


function Zomo1:updateCorridorHold(dt)
    if self._zomoCorridorHold ~= true then
        self._zomoCorridorParked = false
        return false
    end

    self.target = nil
    self.attackTarget = nil

    local targetX = self._zomoCorridorWaitX or (GAME_W*0.48)
    local targetY = self._zomoCorridorWaitY or self.y

    local dx = targetX - (self.x or targetX)
    local dy = targetY - (self.y or targetY)
    local dist = math.sqrt(dx*dx + dy*dy)

    -- Po dojsciu za mur jednostka jest "zaparkowana".
    -- Nie koryguje pozycji co klatke i nie odpala WALK w miejscu.
    if self._zomoCorridorParked == true then
        self.x = targetX
        self.y = targetY
        self.isMoving = false
        self.state = "idle"
        self:updateIdleAnimation(dt)
        return true
    end

    if dist > 10 then
        local move = math.min(self.moveSpeed*dt,dist)
        self.x = self.x + dx/dist*move
        self.y = self.y + dy/dist*move
        self.y = math.max(self.minY,math.min(self.maxY,self.y))
        self.isMoving = true
        self.state = "walk"
        self:updateWalkAnimation(dt)
    else
        self.x = targetX
        self.y = targetY
        self._zomoCorridorParked = true
        self.isMoving = false
        self.state = "idle"
        self:updateIdleAnimation(dt)
    end

    return true
end

-- First CLEAN hit interrupts the sprint as soon as an actual HERO is within
-- ordinary melee reach. This is the ONLY attack with the shorter 0.06s windup.
function Zomo1:tryCorridorChargeFirstHit(dt,heroTargets)
    if self._zomoCorridorRush ~= true or (self.attackCooldownTimer or 0) > 0 then
        return false
    end
    local best,bestD2 = nil,math.huge
    for _,hero in ipairs(heroTargets or {}) do
        if hero and hero.isAlive and hero:isAlive() then
            local dx=(hero.x or 0)-(self.x or 0)
            local dy=(hero.y or 0)-(self.y or 0)
            if math.abs(dx)<=self.attackDistanceX and math.abs(dy)<=self.attackDistanceY then
                local d2=dx*dx+dy*dy
                if d2<bestD2 then best,bestD2=hero,d2 end
            end
        end
    end
    if not best then return false end

    self.target=best
    self._zomoCorridorChargeEngaged=true -- Main must not reissue RUSH each frame
    self._zomoCorridorRush=false
    self._zomoCorridorRushX=nil
    self._zomoCorridorRushY=nil
    self._zomoCorridorParked=false
    self.targetRefreshTimer=self.targetRefreshInterval or 0.16
    self:startAttack(true)
    self:updateAttack(dt)
    return true
end

function Zomo1:updateCorridorRush(dt,heroTargets)
    if self._zomoCorridorRush ~= true then return false end

    -- Acquire and strike before the fixed sprint waypoint if a HERO is reached.
    if self:tryCorridorChargeFirstHit(dt,heroTargets) then return true end

    local targetX = self._zomoCorridorRushX or (GAME_W*0.31)
    local targetY = self._zomoCorridorRushY or (GAME_H*0.50)
    local dx = targetX - (self.x or targetX)
    local dy = targetY - (self.y or targetY)
    local dist = math.sqrt(dx*dx + dy*dy)

    if dist <= GAME_W*0.008 or (self.x or 0) <= targetX then
        self._zomoCorridorRush = false
        self._zomoCorridorRushX = nil
        self._zomoCorridorRushY = nil
        self._zomoCorridorParked = false
        self._zomoCorridorChargeEngaged=true
        self.targetRefreshTimer = 0
        return false
    end

    local rushSpeed = self.moveSpeed * 1.12
    local move = math.min(rushSpeed*dt,dist)
    self.x = self.x + dx/dist*move
    self.y = self.y + dy/dist*move
    self.y = math.max(self.minY,math.min(self.maxY,self.y))
    -- Check again after movement, so a close HERO can be struck this frame.
    if self:tryCorridorChargeFirstHit(dt,heroTargets) then return true end
    self.isMoving = true
    self.state = "walk"
    self:updateWalkAnimation(dt)
    return true
end

function Zomo1:update(dt,heroTargets,bricks,bottles,bigBerthas)
    if self.removed then return end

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
        statusSystem:updateUnit(self,dt)
        if self.dead then return end
        if statusSystem:isStunned(self) then
            self.isMoving = false
            return
        end
    end

    self.attackCooldownTimer = math.max(0,(self.attackCooldownTimer or 0)-dt)

    -- W taktyce KORYTARZ ZOMO1 nie moze wyprzedzic tarczownikow.
    -- Czeka za murem do chwili, gdy szostka tarcz otworzy srodek.
    if self:updateCorridorHold(dt) then
        return
    end

    -- CLEAN RUSH may launch the first hit as soon as a HERO is within reach.
    if self:updateCorridorRush(dt,heroTargets) then
        return
    end

    -- Dynamiczny targeting:
    -- 1) jesli dotychczasowy cel zniknal / umarl -> natychmiast szukamy nowego,
    -- 2) podczas ruchu co chwile przeliczamy najblizszego HERO,
    -- 3) jesli ZOMO szedl do Izziego, a pojawi sie zwykly HERO, lista
    --    heroTargets nie zawiera juz Izziego, wiec przejscie jest natychmiastowe.
    self.targetRefreshTimer = math.max(0,(self.targetRefreshTimer or 0)-dt)

    local currentTargetStillAllowed = false
    if self:hasTarget() then
        for _,candidate in ipairs(heroTargets or {}) do
            if candidate == self.target then
                currentTargetStillAllowed = true
                break
            end
        end
    end

    if not currentTargetStillAllowed then
        self.target = nil
        self.targetRefreshTimer = 0
    end

    if self.state ~= "attack" then
        local shouldRefresh = not self:hasTarget()

        -- Gdy jestesmy juz blisko celu, nie przeskakujemy co 0.16 s na innego
        -- HERO w tym samym skupisku. To jest kluczowe przy linii RANGED + IZZY.
        if not shouldRefresh and self.targetRefreshTimer <= 0 then
            shouldRefresh = not self:isTargetLockedClose()
        end

        if shouldRefresh then
            self:findTarget(heroTargets)
        end

        self.targetRefreshTimer = self.targetRefreshInterval or 0.16
    end

    if not self:hasTarget() then
        self.state = "idle"
        self.isMoving = false
        self:updateIdleAnimation(dt)
        return
    end

    if self.state == "attack" then
        self:updateAttack(dt)
        return
    end

    if self:isTargetInAttackRange() then
        self.isMoving = false
        if self.attackCooldownTimer <= 0 then
            self:startAttack()
        else
            self.state = "combat_hold"
            self:updateIdleAnimation(dt)
        end
        return
    end

    self:updateMovement(dt)
end

function Zomo1:getCurrentImage()
    if self.dead then
        return self.deadFrame
    end

    if self.isDragged then
        return self.dragFrame
    end

    if self.state == "attack" then
        return self.hitFrames[self.attackPhase or 1] or self.hitFrames[1]
    end

    if self.isMoving then
        return self.walkFrames[self.walkFrame]
    end

    return self.idleFrames[self.idleFrame]
end

function Zomo1:draw()
    if self.removed then return end

    local img = self:getCurrentImage()
    if not img then return end

    pushMatrix()
    pushStyle()

    translate(self.x,self.y)
    scale(
        self.scale * (UNIT_VISUAL_SCALE or 2.20),
        self.scale * (UNIT_VISUAL_SCALE or 2.20)
    )

    tint(255,self.alpha)
    sprite(img,0,0)

    popStyle()
    popMatrix()
end
