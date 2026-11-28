-- Jobless.lua | 2026-11-28 18:30
-- Hooligan Numer Jeden by Tomasz Ortyl
-- COMBAT APPROACH LANE V1 | preserve grid Y until close to target
-- JOBLESS GRID FIX | early no-target now delegates to HeroTacticalPositioning
-- NORMAL GRID V1 | waiting movement delegated to HeroTacticalPositioning
-- HERO SOFT STATE LOCK V1 | soft states use Unit:setState()
-- Jobless.lua
-- HERO JOBLESS
-- Assety pozostaja z prefiksem citizen_.
-- Bazowe grafiki patrza w PRAWO; facing odwraca je tylko wtedy,
-- gdy cel znajduje sie po lewej stronie.

Jobless = class(Unit)

function Jobless:init()
    Unit.init(
        self,
        -GAME_W * 0.06,
        GAME_H * 0.30
    )

    ------------------------------------------------
    -- IDENTYFIKACJA
    ------------------------------------------------

    self.unitType = "jobless"
    self.team = "hero"
    self.isMelee = true

    ------------------------------------------------
    -- STATYSTYKI
    ------------------------------------------------

    self.maxHP = 40
    self.hp = self.maxHP
    self.damage = 28
    self.attackInterval = 1.20
    self.attackTimer = math.random() * self.attackInterval * 0.60
    self.speedStat = 8

    ------------------------------------------------
    -- SKALA / OBSZAR
    ------------------------------------------------

    self.scale = 1.50

    self.spawnX = -GAME_W * 0.06
    self.entryX = GAME_W * 0.18

    self.minX = GAME_W * 0.12
    self.maxX = GAME_W * 0.84
    self.minY = StageLayout.moveMinY
    self.maxY = StageLayout.moveMaxY

    self.moveSpeed = GAME_W * 0.13

    self.attackDistanceX =
        GAME_W * (Unit.MELEE_RANGE_X_RATIO or 0.045)

    self.attackDistanceY =
        GAME_H * (Unit.MELEE_RANGE_Y_RATIO or 0.030)

    ------------------------------------------------
    -- FACING
    -- citizen_* bazowo patrzy w PRAWO.
    ------------------------------------------------

    self.facing = 1

    ------------------------------------------------
    -- STATE
    ------------------------------------------------

    self.state = "enter"
    self.isMoving = false
    self.target = nil

    ------------------------------------------------
    -- GRAFIKI
    ------------------------------------------------

    self.idleFrames = {
        asset.citizen_idle_01,
        asset.citizen_idle_02 or asset.citizen_idle_01
    }

    self.walkFrames = {
        asset.citizen_walk_01 or asset.citizen_idle_01,
        asset.citizen_walk_02 or asset.citizen_walk_01 or asset.citizen_idle_01,
        asset.citizen_walk_03 or asset.citizen_walk_01 or asset.citizen_idle_01,
        asset.citizen_walk_04 or asset.citizen_walk_01 or asset.citizen_idle_01
    }

    -- Lachu atakuje klatkami citizen_hit_01/02 (osobnych klatek ciosu nie ma).
    self.attackFrames = {
        asset.citizen_hit_01 or asset.citizen_idle_01,
        asset.citizen_hit_02 or asset.citizen_idle_01
    }

    self.deadFrame = asset.citizen_dead_01 or asset.citizen_idle_01

    ------------------------------------------------
    -- ANIMACJA
    ------------------------------------------------

    self.idleFrame = 1
    self.idleTimer = 0
    self.idleFrameTime = 0.24

    self.walkFrame = 1
    self.walkTimer = 0
    self.walkFrameTime = 0.10

    self.attackFrame = 1
    self.attackAnimTimer = 0
    self.attackPrepTime = 0.16
    self.attackHitHold = 0.22
    self.didHit = false

    ------------------------------------------------
    -- DEATH STANDARD
    ------------------------------------------------

    self.corpseDuration = 3.0
    self.fadeDuration = 2.0
end


function Jobless:hasTarget()
    return
        self.target ~= nil
        and self.target.isAlive
        and self.target:isAlive()
end


function Jobless:findTarget(enemies)
    if targetingSystem then
        self.target =
            targetingSystem:nearest(
                self,
                enemies,
                "enemy"
            )
    else
        self.target = nil
    end

    self:updateFacing()
end


function Jobless:updateFacing()
    if not self:hasTarget() then
        return
    end

    if self.target.x < self.x then
        self.facing = -1
    elseif self.target.x > self.x then
        self.facing = 1
    end
end


function Jobless:isTargetInAttackRange()
    if not self:hasTarget() then
        return false
    end

    local dx = math.abs(self.target.x - self.x)
    local dy = math.abs(self.target.y - self.y)

    return
        dx <= self.attackDistanceX
        and dy <= self.attackDistanceY
end


function Jobless:updateIdleAnimation(dt)
    self.idleTimer = self.idleTimer + dt

    if self.idleTimer >= self.idleFrameTime then
        self.idleTimer = self.idleTimer - self.idleFrameTime
        self.idleFrame = self.idleFrame + 1

        if self.idleFrame > #self.idleFrames then
            self.idleFrame = 1
        end
    end
end


function Jobless:updateWalkAnimation(dt)
    self.walkTimer = self.walkTimer + dt

    if self.walkTimer >= self.walkFrameTime then
        self.walkTimer = self.walkTimer - self.walkFrameTime
        self.walkFrame = self.walkFrame + 1

        if self.walkFrame > #self.walkFrames then
            self.walkFrame = 1
        end
    end
end


function Jobless:updateEnter(dt)
    self.facing = 1

    if self.x < self.entryX then
        self.x = math.min(
            self.entryX,
            self.x + self.moveSpeed * dt
        )

        self.isMoving = true
        self:updateWalkAnimation(dt)
        return
    end

    self.state = "combat"
    self.isMoving = false
end


function Jobless:updateMovement(dt)
    if not self:hasTarget() then

        if
            HeroTacticalPositioning
            and
            HeroTacticalPositioning:handleWaitingHero(
                self,
                dt
            )
        then
            return
        end

        self:setState("idle")
        self.isMoving = false
        self:updateIdleAnimation(dt)
        return
    end

    self:updateFacing()

    if self:isTargetInAttackRange() then
        self:setState("combat_hold")
        self.isMoving = false
        return
    end

    local dx = self.target.x - self.x
    local movementTargetY =
        (
            HeroTacticalPositioning
            and
            HeroTacticalPositioning:getCombatApproachY(
                self,
                self.target
            )
        )
        or self.target.y

    local dy =
        movementTargetY -
        self.y

    local distance = math.sqrt(dx * dx + dy * dy)

    if distance <= 0.001 then
        return
    end

    local step = self.moveSpeed * dt

    self.x = self.x + (dx / distance) * step
    self.y = self.y + (dy / distance) * step

    self.x = math.max(self.minX, math.min(self.maxX, self.x))
    self.y = math.max(self.minY, math.min(self.maxY, self.y))

    self.isMoving = true
    self:setState("walk")
    self:updateWalkAnimation(dt)
end


function Jobless:startAttack()
    self.state = "attack"
    self.isMoving = false
    self.attackFrame = 1
    self.attackAnimTimer = 0
    self.didHit = false
end


function Jobless:doHit()
    if self.didHit then
        return
    end

    self.didHit = true

    if
        self:hasTarget()
        and self:isTargetInAttackRange()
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


function Jobless:updateAttack(dt)
    self.isMoving = false
    self:updateFacing()
    self.attackAnimTimer = self.attackAnimTimer + dt

    if
        self.attackFrame == 1
        and self.attackAnimTimer >= self.attackPrepTime
    then
        self.attackAnimTimer = self.attackAnimTimer - self.attackPrepTime
        self.attackFrame = 2
        self:doHit()
        return
    end

    if
        self.attackFrame == 2
        and self.attackAnimTimer >= self.attackHitHold
    then
        self.attackTimer = 0
        self.attackAnimTimer = 0
        self.attackFrame = 1
        self:setState("combat_hold")
    end
end


function Jobless:update(dt, enemies)
    if self.removed then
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

    if not self:hasTarget() then
        self.target = nil
        self:findTarget(enemies)
    end

    self.attackTimer = math.min(
        self.attackInterval,
        self.attackTimer + dt
    )

    if self.state == "enter" then
        self:updateEnter(dt)
        return
    end

    if self.state == "attack" then
        self:updateAttack(dt)
        return
    end

    if not self:hasTarget() then

        if
            HeroTacticalPositioning
            and
            HeroTacticalPositioning:handleWaitingHero(
                self,
                dt
            )
        then
            return
        end

        self:setState("idle")
        self.isMoving = false
        self:updateIdleAnimation(dt)
        return
    end

    if
        self.attackTimer >= self.attackInterval
        and self:isTargetInAttackRange()
    then
        self:startAttack()
        return
    end

    if self:isTargetInAttackRange() then
        self:setState("combat_hold")
        self.isMoving = false
        return
    end

    self:updateMovement(dt)
end


function Jobless:getCurrentImage()
    if self.dead then
        return self.deadFrame
    end

    if self.state == "attack" then
        return self.attackFrames[self.attackFrame]
    end

    if self.state == "combat_hold" then
        return self.idleFrames[2] or self.idleFrames[1]
    end

    if self.state == "enter" or self.isMoving then
        return self.walkFrames[self.walkFrame]
    end

    return self.idleFrames[self.idleFrame]
end


function Jobless:draw()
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

    -- citizen_* patrzy bazowo w PRAWO.
    -- Gdy przeciwnik jest po LEWEJ, ujemna os X obraca caly sprite w lewo.
    scale(
        self.scale * (UNIT_VISUAL_SCALE or 2.20) * self.facing,
        self.scale * (UNIT_VISUAL_SCALE or 2.20)
    )

    tint(255, self.alpha)
    sprite(img, 0, 0)

    popStyle()
    popMatrix()
end
