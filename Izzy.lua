-- Izzy.lua | 2026-11-28 17:18
-- Hooligan Numer Jeden by Tomasz Ortyl
-- HERO SOFT STATE LOCK V1 | soft states use Unit:setState()
-- IZZY LAST STAND ANCHOR X
Izzy = class(Unit)


function Izzy:init()

    Unit.init(
        self,
        -GAME_W * 0.035,
        GAME_H * 0.30
    )


    ------------------------------------------------
    -- IDENTYFIKACJA
    ------------------------------------------------

    self.unitType = "izzy"
    self.team = "hero"
    self.isGeneral = true
    self.isMelee = true


    ------------------------------------------------
    -- STATYSTYKI TESTOWE
    ------------------------------------------------

    self.maxHP = 300
    self.hp = self.maxHP

    self.damage = 12

    self.punchDamage = 12
    self.kickDamage = 16

    self.brickDamage = 12
    self.bottleDamage = 10

    -- Apteczka Izzy ma te same bazowe statystyki co Maria:
    -- 2 HP / tick, pole przez 3 s (parametry pola sa w Apteczka.lua).
    self.healAmount = 2

    self.scale = 1.50


    ------------------------------------------------
    -- POZYCJA GENERAŁA
    ------------------------------------------------

    self.homeX =
        StageLayout.izzyX

    self.homeY =
        StageLayout.izzyY

    self.minX =
        GAME_W * 0.105

    self.maxX =
        GAME_W * 0.165

    self.minY =
        GAME_H * 0.22

    self.maxY =
        GAME_H * 0.38

    self.moveSpeed =
        GAME_W * 0.060


    ------------------------------------------------
    -- LAST STAND
    --
    -- Gdy na arenie zostaje tylko IZZY + ENEMY,
    -- IZZY przestaje patrolowac w osi X i trzyma
    -- prawa krawedz swojej strefy = self.maxX.
    ------------------------------------------------

    self.lastStandAnchorX =
        self.maxX

    self.lastStandAnchorTolerance =
        GAME_W * 0.0015


    ------------------------------------------------
    -- MAŁY PATROL DOWÓDCY
    ------------------------------------------------

    self.patrolTargetX =
        self.homeX

    self.patrolTargetY =
        self.homeY

    self.patrolTimer = 0

    self.patrolWait =
        1.5 +
        math.random() * 1.5

    self.patrolRangeX =
        GAME_W * 0.025

    self.patrolRangeY =
        GAME_H * 0.025


    ------------------------------------------------
    -- MELEE
    ------------------------------------------------

    self.attackDistanceX =
        GAME_W *
        Unit.MELEE_RANGE_X_RATIO

    self.attackDistanceY =
        GAME_H *
        Unit.MELEE_RANGE_Y_RATIO

    ------------------------------------------------
    -- LAST STAND MELEE
    -- Enemy stoja wtedy w specjalnych slotach wokol IZZY.
    -- IZZY dostaje nieco szerszy REALNY zasieg obrony,
    -- tylko podczas sytuacji "sam IZZY + enemy".
    ------------------------------------------------

    self.lastStandAttackDistanceX =
        GAME_W * 0.052

    self.lastStandAttackDistanceY =
        GAME_H * 0.072

    self.lastStandActive = false

    ------------------------------------------------
    -- LOSOWE TEKSTY IZZY'EGO
    ------------------------------------------------

    self.voiceTimer =
        8.0 +
        math.random() * 4.0

    self.voiceMinDelay = 8.0
    self.voiceMaxDelay = 12.0

    self.lastBattleVoiceIndex = nil
    self.lastCultVoiceIndex = nil
    self.lastStandVoiceIndex = nil
    self.lastVictoryVoiceIndex = nil

    self.voiceLockTimer = 0

    self.meleeCooldown = 1.20
    self.meleeTimer = 0

    self.meleeType = "punch"
    self.meleeAnimTimer = 0
    self.meleeHitDone = false

    self.punchHold = 0.26
    self.kickHold = 0.32


    ------------------------------------------------
    -- SUPPORT COOLDOWNS
    ------------------------------------------------

    self.supportGlobalCooldown = 3.5
    self.supportGlobalTimer = 0

    self.medkitCooldown = 8.0
    self.medkitTimer = 0

    self.brickCooldown = 6.0
    self.brickTimer = 0

    self.bottleCooldown = 7.0
    self.bottleTimer = 0

    self.healThreshold = 0.70


    ------------------------------------------------
    -- RZUT
    ------------------------------------------------

    self.throwType = nil
    self.throwTarget = nil

    self.throwFrame = 1
    self.throwTimer = 0

    self.throwPrepTime = 0.18
    self.throwReleaseHold = 0.22

    self.throwReleased = false


    ------------------------------------------------
    -- GRAFIKI
    ------------------------------------------------

    self.idleFrames = {
        asset.izzy_idle_01,
        asset.izzy_idle_02
    }

    self.walkFrames = {
        asset.izzy_walk_01,
        asset.izzy_walk_02,
        asset.izzy_walk_03,
        asset.izzy_walk_04
    }

    self.standFrame =
        asset.izzy_stand_01

    self.throwFrames = {
        asset.izzy_throw_01,
        asset.izzy_throw_02
    }

    self.punchFrame =
        asset.izzy_punch_01

    self.kickFrame =
        asset.izzy_kick_01

    self.deadFrame =
        asset.izzy_dead_01


    ------------------------------------------------
    -- ANIMACJA
    ------------------------------------------------

    self.idleFrame = 1
    self.idleTimer = 0
    self.idleFrameTime = 0.28

    self.walkFrame = 1
    self.walkTimer = 0
    self.walkFrameTime = 0.11


    ------------------------------------------------
    -- KREW
    ------------------------------------------------

    self.bloodFrames = {
        asset.blood_01,
        asset.blood_02,
        asset.blood_03,
        asset.blood_04
    }

    self.bloodVisible = false
    self.bloodFrame = 1
    self.bloodTimer = 0
    self.bloodFrameTime = 0.05

    self.bloodScale = 1.50
    self.bloodFacing = 1


    ------------------------------------------------
    -- STATE
    ------------------------------------------------

    self.state = "enter"

    self.facing = 1
    self.target = nil

    self.isMoving = false

    self.corpseDuration = 4.0
    self.fadeDuration = 2.0
end


-- =========================================================
-- HELPERS
-- =========================================================

function Izzy:isAliveOrdinaryHero(hero)

    return
        hero
        and
        hero ~= self
        and
        hero.unitType ~= "izzy"
        and
        hero.isAlive
        and
        hero:isAlive()
end


function Izzy:countOrdinaryHeroes(heroes)

    local count = 0

    for _, hero in ipairs(heroes or {}) do

        if self:isAliveOrdinaryHero(hero) then
            count = count + 1
        end
    end

    return count
end


function Izzy:findNearestEnemy(enemies)

    local best = nil
    local bestDistance = nil

    for _, enemy in ipairs(enemies or {}) do

        if
            enemy
            and
            enemy.isAlive
            and
            enemy:isAlive()
        then

            local dx =
                enemy.x -
                self.x

            local dy =
                enemy.y -
                self.y

            local d =
                dx * dx +
                dy * dy

            if
                not bestDistance
                or
                d < bestDistance
            then

                best = enemy
                bestDistance = d
            end
        end
    end

    return best
end


function Izzy:findHealTarget(heroes)

    local best = nil
    local bestRatio = 1.0

    for _, hero in ipairs(heroes or {}) do

        if
            self:isAliveOrdinaryHero(hero)
            and
            hero.maxHP
            and
            hero.maxHP > 0
        then

            local ratio =
                hero.hp /
                hero.maxHP

            if
                ratio <
                self.healThreshold
                and
                ratio < bestRatio
            then

                best = hero
                bestRatio = ratio
            end
        end
    end

    return best
end


function Izzy:isEnemyInMeleeRange(enemy)

    if
        not enemy
        or
        not enemy.isAlive
        or
        not enemy:isAlive()
    then

        return false
    end

    local rangeX =
        self.lastStandActive
        and
        self.lastStandAttackDistanceX
        or
        self.attackDistanceX

    local rangeY =
        self.lastStandActive
        and
        self.lastStandAttackDistanceY
        or
        self.attackDistanceY

    return
        math.abs(
            enemy.x -
            self.x
        ) <= rangeX

        and

        math.abs(
            enemy.y -
            self.y
        ) <= rangeY
end


function Izzy:updateFacingTo(unit)

    if not unit then
        return
    end

    if unit.x < self.x then
        self.facing = -1

    elseif unit.x > self.x then
        self.facing = 1
    end
end


-- =========================================================
-- EFFECTS
-- =========================================================

function Izzy:updateEffects(dt)

    if self.bloodVisible then

        self.bloodTimer =
            self.bloodTimer + dt

        if
            self.bloodTimer >=
            self.bloodFrameTime
        then

            self.bloodTimer =
                self.bloodTimer -
                self.bloodFrameTime

            self.bloodFrame =
                self.bloodFrame + 1

            if
                self.bloodFrame >
                #self.bloodFrames
            then

                self.bloodVisible = false
                self.bloodFrame = 1
                self.bloodTimer = 0
            end
        end
    end
end


function Izzy:takeDamage(
    amount,
    hitData
)

    if self.dead or self.removed then
        return
    end

    ------------------------------------------------
    -- IZZY: ODPORNOSC NA ENEMY BOMBARDMENT + ENEMY BIN
    ------------------------------------------------
    local source =
        hitData
        and hitData.source
        or nil

    local sourceType =
        source
        and source.unitType
        or nil

    local enemyBombardment =
        sourceType == "prewave_barrage"
        or
        sourceType == "enemy_barrage_bin"

    local enemyBurningBin =
        source
        and source.team == "enemy_effect"
        and source.targetTeam == "hero"

    if
        enemyBombardment
        or enemyBurningBin
    then
        return
    end


    if
        hitData
        and
        hitData.source
        and
        hitData.source.x
    then

        if hitData.source.x < self.x then
            self.bloodFacing = 1
        else
            self.bloodFacing = -1
        end
    end


    Unit.takeDamage(
        self,
        amount,
        hitData
    )


    ------------------------------------------------
    -- BEZ izzy_hit_01.
    -- Nie przerywamy aktualnej animacji.
    ------------------------------------------------

    if
        not hitData
        or
        hitData.type ~= "bleed"
    then

        self.bloodVisible = true
        self.bloodFrame = 1
        self.bloodTimer = 0
    end
end


function Izzy:onDeath(hitData)
    if stopIzzyVoice then stopIzzyVoice() end

    self.state = "dead"

    self.target = nil
    self.throwTarget = nil
    self.throwType = nil

    self.isMoving = false

    self.status = {}
end


-- =========================================================
-- ANIMACJE
-- =========================================================

function Izzy:updateWalkAnimation(dt)

    self.walkTimer =
        self.walkTimer + dt

    if
        self.walkTimer >=
        self.walkFrameTime
    then

        self.walkTimer =
            self.walkTimer -
            self.walkFrameTime

        self.walkFrame =
            self.walkFrame + 1

        if
            self.walkFrame >
            #self.walkFrames
        then

            self.walkFrame = 1
        end
    end
end


function Izzy:updateIdleAnimation(dt)

    self.idleTimer =
        self.idleTimer + dt

    if
        self.idleTimer >=
        self.idleFrameTime
    then

        self.idleTimer =
            self.idleTimer -
            self.idleFrameTime

        self.idleFrame =
            self.idleFrame + 1

        if
            self.idleFrame >
            #self.idleFrames
        then

            self.idleFrame = 1
        end
    end
end


-- =========================================================
-- ENTER / PATROL
-- =========================================================

function Izzy:updateEnter(dt)

    self.state = "enter"
    self.isMoving = true
    self.facing = 1

    self.x =
        self.x +
        self.moveSpeed *
        dt

    self:updateWalkAnimation(dt)

    if self.x >= self.homeX then

        self.x = self.homeX

        self.state = "stand"
        self.isMoving = false
    end
end


function Izzy:choosePatrolPoint()

    self.patrolTargetX =
        self.homeX +
        (
            math.random() * 2 - 1
        ) *
        self.patrolRangeX

    self.patrolTargetY =
        self.homeY +
        (
            math.random() * 2 - 1
        ) *
        self.patrolRangeY


    self.patrolTargetX =
        math.max(
            self.minX,
            math.min(
                self.patrolTargetX,
                self.maxX
            )
        )

    self.patrolTargetY =
        math.max(
            self.minY,
            math.min(
                self.patrolTargetY,
                self.maxY
            )
        )
end


function Izzy:updatePatrol(dt)

    self.patrolTimer =
        self.patrolTimer + dt


    if self.state ~= "walk" then

        if
            self.patrolTimer >=
            self.patrolWait
        then

            self.patrolTimer = 0

            self.patrolWait =
                1.5 +
                math.random() *
                1.5

            self:choosePatrolPoint()

            self:setState("walk")
        end

        return
    end


    local dx =
        self.patrolTargetX -
        self.x

    local dy =
        self.patrolTargetY -
        self.y

    local distance =
        math.sqrt(
            dx * dx +
            dy * dy
        )


    if distance <= GAME_W * 0.003 then

        self.x = self.patrolTargetX
        self.y = self.patrolTargetY

        self.state = "stand"
        self.isMoving = false

        return
    end


    local move =
        math.min(
            self.moveSpeed *
            dt,
            distance
        )


    if distance > 0 then

        self.x =
            self.x +
            dx /
            distance *
            move

        self.y =
            self.y +
            dy /
            distance *
            move
    end


    if math.abs(dx) > GAME_W * 0.002 then

        self.facing =
            dx < 0
            and -1
            or 1
    end


    self.isMoving = true

    self:updateWalkAnimation(dt)
end


-- =========================================================
-- SUPPORT
-- =========================================================

function Izzy:canUseSupport()

    return
        self.supportGlobalTimer >=
        self.supportGlobalCooldown
end


function Izzy:startThrow(
    throwType,
    target
)

    if not target then
        return false
    end


    self.throwType =
        throwType

    self.throwTarget =
        target

    self.throwFrame = 1
    self.throwTimer = 0
    self.throwReleased = false

    self.state = "throw"
    self.isMoving = false

    self:updateFacingTo(
        target
    )

    return true
end


function Izzy:getMedkitHealPerSecond()
    local heal = self.healAmount or 2

    -- Ta sama sciezka rozwoju apteczki co u Marii.
    if getSupportEffectFlatBonus then
        heal = heal + getSupportEffectFlatBonus()
    end

    if getSupportPowerMultiplier then
        heal = heal * getSupportPowerMultiplier()
    end

    return heal
end


function Izzy:isMariaAlive(heroes)

    for _, hero in ipairs(heroes or {}) do

        if
            hero
            and
            hero.unitType == "maria"
            and
            hero.isAlive
            and
            hero:isAlive()
        then

            return true
        end
    end

    return false
end


function Izzy:tryStartSupport(
    heroes,
    enemies
)

    if not self:canUseSupport() then
        return false
    end


    ------------------------------------------------
    -- 1. APTECZKA MA PRIORYTET
    --
    -- Jeśli na arenie żyje Maria, Izzy NIE rzuca
    -- apteczek. Leczenie przejmuje wtedy Maria.
    ------------------------------------------------

    local mariaAlive =
        self:isMariaAlive(
            heroes
        )


    if
        not mariaAlive
        and
        self.medkitTimer >=
        self.medkitCooldown
    then

        local healTarget =
            self:findHealTarget(
                heroes
            )

        if healTarget then

            return
                self:startThrow(
                    "medkit",
                    healTarget
                )
        end
    end


    local enemy =
        self:findNearestEnemy(
            enemies
        )


    if not enemy then
        return false
    end


    ------------------------------------------------
    -- 2. CEGŁA / BUTELKA
    --
    -- Jeśli obie są gotowe, losujemy jedną.
    ------------------------------------------------

    local brickReady =
        self.brickTimer >=
        self.brickCooldown

    local bottleReady =
        self.bottleTimer >=
        self.bottleCooldown


    if
        brickReady
        and
        bottleReady
    then

        if math.random() < 0.5 then

            return
                self:startThrow(
                    "brick",
                    enemy
                )

        else

            return
                self:startThrow(
                    "bottle",
                    enemy
                )
        end
    end


    if brickReady then

        return
            self:startThrow(
                "brick",
                enemy
            )
    end


    if bottleReady then

        return
            self:startThrow(
                "bottle",
                enemy
            )
    end


    return false
end


function Izzy:releaseThrow(
    bricks,
    bottles,
    medkits
)

    if
        self.throwReleased
        or
        not self.throwTarget
    then

        return
    end


    self.throwReleased = true


    ------------------------------------------------
    -- CEGŁA = TEN SAM Brick.lua CO SEBIX
    ------------------------------------------------

    if self.throwType == "brick" then

        local oldDamage =
            self.damage

        self.damage =
            self.brickDamage


        table.insert(
            bricks,
            Brick(
                self.x +
                GAME_W *
                0.018 *
                self.facing,

                self.y +
                GAME_H *
                0.035,

                self.throwTarget,
                self
            )
        )


        self.damage =
            oldDamage

        self.brickTimer = 0


    ------------------------------------------------
    -- BUTELKA
    ------------------------------------------------

    elseif self.throwType == "bottle" then

        table.insert(
            bottles,
            Bottle(
                self,
                self.throwTarget,
                self.bottleDamage
            )
        )

        self.bottleTimer = 0


    ------------------------------------------------
    -- APTECZKA
    ------------------------------------------------

    elseif self.throwType == "medkit" then

        table.insert(
            medkits,
            Apteczka(
                self,
                self.throwTarget,
                self:getMedkitHealPerSecond(),
                "area"
            )
        )

        self.medkitTimer = 0
    end


    self.supportGlobalTimer = 0
end


function Izzy:updateThrow(
    dt,
    bricks,
    bottles,
    medkits
)

    self.throwTimer =
        self.throwTimer +
        dt


    if self.throwFrame == 1 then

        if
            self.throwTimer >=
            self.throwPrepTime
        then

            self.throwTimer = 0
            self.throwFrame = 2

            self:releaseThrow(
                bricks,
                bottles,
                medkits
            )
        end

        return
    end


    if self.throwFrame == 2 then

        if
            self.throwTimer >=
            self.throwReleaseHold
        then

            self.throwFrame = 1
            self.throwTimer = 0

            self.throwType = nil
            self.throwTarget = nil
            self.throwReleased = false

            self.state = "stand"
        end
    end
end


-- =========================================================
-- MELEE
-- =========================================================

function Izzy:startMelee(enemy)

    self.target = enemy

    self:updateFacingTo(
        enemy
    )


    if math.random() < 0.5 then

        self.meleeType = "punch"

    else

        self.meleeType = "kick"
    end


    self.meleeAnimTimer = 0
    self.meleeHitDone = false

    self.state = "melee"
    self.isMoving = false
end


function Izzy:updateMelee(dt)

    if
        not self.target
        or
        not self.target.isAlive
        or
        not self.target:isAlive()
    then

        self.target = nil
        self.state = "stand"

        return
    end


    self:updateFacingTo(
        self.target
    )


    self.meleeAnimTimer =
        self.meleeAnimTimer +
        dt


    local hitMoment =
        self.meleeType == "punch"
        and 0.10
        or 0.14


    if
        not self.meleeHitDone
        and
        self.meleeAnimTimer >=
        hitMoment
    then

        self.meleeHitDone = true


        if
            self:isEnemyInMeleeRange(
                self.target
            )
            and
            combatSystem
        then

            local damage =
                self.meleeType == "punch"
                and self.punchDamage
                or self.kickDamage


            combatSystem:damage(
                self.target,
                {
                    amount = damage,
                    source = self,
                    type = "melee"
                }
            )
        end
    end


    local hold =
        self.meleeType == "punch"
        and self.punchHold
        or self.kickHold


    if self.meleeAnimTimer >= hold then

        self.meleeAnimTimer = 0
        self.meleeHitDone = false

        self.meleeTimer = 0

        self.target = nil

        self.state = "stand"
    end
end



-- =========================================================
-- LEGACY TEAM SHOUT - WYLACZONY
-- =========================================================
--
-- Stare TEAM / TEAM BONUS nie sa juz czescia obecnego systemu kart.
-- Funkcja zostaje jako bezpieczny NO-OP, zeby stare wywolanie
-- z innej klasy nie powodowalo bledu podczas porzadkowania projektu.
------------------------------------------------------------

function Izzy:teamShout(textValue)
    return false
end


-- =========================================================
-- NOWY SYSTEM TEKSTOW IZZY'EGO
-- =========================================================

local IZZY_AMBIENT = {
    PL = {
        "NIECH KRWAWIA!",
        "DO ATAKU!",
        "NA NICH!",
        "SLABIAKI, MAMY ICH!",
        "LEJEMY ICH!",
        "DAWAC ICH!",
        "ROZNIESIEMY ICH!",
        "BEDA PLAKAC!",
        "SLABI SA!",
        "DUPA BEDZIE SINA!"
    },

    EN = {
        "MAKE 'EM BLEED!",
        "GET IN THERE!",
        "GET 'EM!",
        "THESE PUNKS ARE DONE!",
        "BEAT 'EM DOWN!",
        "GET 'EM, BOYS!",
        "WE'RE GONNA WRECK 'EM!",
        "THEY'LL BE CRYIN'!",
        "THEY'RE SOFT!",
        "THEIR ASSES WILL BE BLACK AND BLUE!"
    }
}


local IZZY_CULT_AMBIENT = {
    PL = {
        "LEJ GO, JAK GOLOTA!",
        "DALEJ DZIEWUCHY!",
        "SLABI SA, JAK NAJMAN!",
        "WSTAWAJ, MASZERUJ, WALCZ!",
        "NIE BADZ CIENKI BOLEK!"
    },

    EN = {
        "HIT 'EM LIKE TYSON!",
        "COME ON, GIRLS!",
        "THEY'RE WEAK, LIKE NAJMAN!",
        "UP! MOVE! FIGHT!",
        "DON'T GO SOFT ON ME!"
    }
}


local IZZY_VICTORY = {
    PL = {
        "NO TO PO ROBOCIE!",
        "KOLEJNY STADION JEST NASZ!",
        "ROZPIERDUCHA ZAKONCZONA!"
    },

    EN = {
        "JOB DONE!",
        "ANOTHER STADIUM'S OURS!",
        "THAT'S A WRAP, BOYS!"
    }
}


function Izzy:getVoiceLanguage()
    if
        Localization
        and
        Localization.currentLanguage == "EN"
    then
        return "EN"
    end

    return "PL"
end


function Izzy:getRandomLocalVoice(pool, avoidIndex)
    if
        not pool
        or
        #pool == 0
    then
        return nil, nil
    end

    if #pool == 1 then
        return pool[1], 1
    end

    local index =
        math.random(
            1,
            #pool
        )

    if
        avoidIndex
        and
        index == avoidIndex
    then
        index =
            (index % #pool)
            +
            1
    end

    return
        pool[index],
        index
end


function Izzy:showVoiceText(textValue)
    if
        not textValue
        or
        not combatText
        or
        self.dead
        or
        self.removed
    then
        return false
    end

    combatText:add(
        self.x,
        self.y +
        GAME_H * 0.105,
        textValue,
        "izzyCall"
    )

    return true
end


function Izzy:heroEntryShout(unitType)
    if not self:isAlive() or math.random() >= 0.33 then return false end
    return playIzzyVoice and playIzzyVoice("hero") or false
end

function Izzy:victoryShout()
    return playIzzyVoice and playIzzyVoice("clear",true) or false
end

-- =========================================================
-- LOSOWE TEKSTY IZZY'EGO
-- =========================================================

function Izzy:hasLivingEnemy(enemies)

    for _, enemy in ipairs(
        enemies or {}
    ) do

        if
            enemy
            and
            not enemy.removed
            and
            (
                not enemy.isAlive
                or
                enemy:isAlive()
            )
        then
            return true
        end
    end

    return false
end


function Izzy:resetVoiceTimer()

    self.voiceTimer =
        self.voiceMinDelay +
        math.random() *
        (
            self.voiceMaxDelay -
            self.voiceMinDelay
        )
end


function Izzy:updateVoiceLines(dt,heroes,enemies)
    if not dt or dt<=0 or not isIzzyBattleVoiceAllowed
        or not isIzzyBattleVoiceAllowed() or not self:hasLivingEnemy(enemies) then return end
    self.voiceTimer=(self.voiceTimer or 10)-dt
    if self.voiceTimer>0 then return end
    if playIzzyVoice and playIzzyVoice("battle") then
        self:resetVoiceTimer()
    end
end

-- =========================================================
-- LAST STAND POSITION
-- =========================================================

function Izzy:isLastStandSituation(
    heroes,
    enemies
)

    ------------------------------------------------
    -- Musi istniec przynajmniej jeden zywy ENEMY.
    ------------------------------------------------

    local hasEnemy = false

    for _, enemy in ipairs(
        enemies or {}
    ) do

        if
            enemy
            and
            not enemy.removed
            and
            (
                not enemy.isAlive
                or
                enemy:isAlive()
            )
        then
            hasEnemy = true
            break
        end
    end

    if not hasEnemy then
        return false
    end


    ------------------------------------------------
    -- Poza IZZY nie moze byc zadnego zywego HERO.
    ------------------------------------------------

    for _, hero in ipairs(
        heroes or {}
    ) do

        if
            hero
            and
            hero ~= self
            and
            not hero.removed
            and
            (
                not hero.isAlive
                or
                hero:isAlive()
            )
        then
            return false
        end
    end

    return true
end


function Izzy:updateLastStandAnchorX(dt)

    local targetX =
        self.lastStandAnchorX
        or
        self.maxX

    local dx =
        targetX -
        self.x

    if
        math.abs(dx)
        <=
        self.lastStandAnchorTolerance
    then

        self.x = targetX
        return false
    end

    local move =
        math.min(
            self.moveSpeed *
            dt,
            math.abs(dx)
        )

    self.x =
        self.x +
        (
            dx < 0
            and -move
            or move
        )

    ------------------------------------------------
    -- ENEMY przychodza od prawej, wiec podczas
    -- LAST STAND IZZY naturalnie patrzy w prawo.
    ------------------------------------------------

    self.facing = 1
    self.isMoving = true

    self:updateWalkAnimation(dt)

    return true
end


-- =========================================================
-- UPDATE
-- =========================================================

function Izzy:update(
    dt,
    enemies,
    bricks,
    bottles,
    medkits,
    heroes
)

    if self.removed then
        return
    end


    if self.dead then

        self:updateEffects(dt)
        self:updateDeath(dt)

        return
    end


    if statusSystem then

        statusSystem:updateUnit(
            self,
            dt
        )

        if self.dead then
            return
        end
    end


    ------------------------------------------------
    -- TIMERY
    ------------------------------------------------

    self.supportGlobalTimer =
        self.supportGlobalTimer +
        dt

    self.medkitTimer =
        self.medkitTimer +
        dt

    self.brickTimer =
        self.brickTimer +
        dt

    self.bottleTimer =
        self.bottleTimer +
        dt

    self.meleeTimer =
        self.meleeTimer +
        dt


    ------------------------------------------------
    -- ENTER
    ------------------------------------------------

    if self.state == "enter" then

        self:updateEnter(dt)
        self:updateEffects(dt)

        return
    end


    ------------------------------------------------
    -- LOSOWE TEKSTY IZZY'EGO
    ------------------------------------------------

    self:updateVoiceLines(
        dt,
        heroes,
        enemies
    )


    ------------------------------------------------
    -- TRWA RZUT
    ------------------------------------------------

    if self.state == "throw" then

        self:updateThrow(
            dt,
            bricks,
            bottles,
            medkits
        )

        self:updateEffects(dt)

        return
    end


    ------------------------------------------------
    -- TRWA MELEE
    ------------------------------------------------

    if self.state == "melee" then

        self:updateMelee(dt)
        self:updateEffects(dt)

        return
    end


    ------------------------------------------------
    -- LAST STAND
    --
    -- Tylko IZZY + ENEMY:
    -- IZZY przesuwa sie do prawej granicy swojej strefy
    -- i od tej chwili nie cofa sie juz w patrolu X.
    ------------------------------------------------

    local lastStand =
        self:isLastStandSituation(
            heroes,
            enemies
        )

    self.lastStandActive =
        lastStand

    local lastStandMoving = false

    if lastStand then

        lastStandMoving =
            self:updateLastStandAnchorX(
                dt
            )
    end


    ------------------------------------------------
    -- NAJPIERW OBRONA WŁASNA
    ------------------------------------------------

    local nearestEnemy =
        self:findNearestEnemy(
            enemies
        )


    if
        nearestEnemy
        and
        self:isEnemyInMeleeRange(
            nearestEnemy
        )
        and
        self.meleeTimer >=
        self.meleeCooldown
    then

        self:startMelee(
            nearestEnemy
        )

        self:updateEffects(dt)

        return
    end


    ------------------------------------------------
    -- SUPPORT GENERAŁA
    --
    -- Apteczka wymaga rannego HERO.
    -- Cegła i butelka działają również wtedy,
    -- gdy Izzy został sam i enemy idą już na niego.
    ------------------------------------------------

    if
        self:tryStartSupport(
            heroes,
            enemies
        )
    then

        self:updateEffects(dt)
        return
    end


    ------------------------------------------------
    -- RUCH GENERAŁA
    ------------------------------------------------

    if lastStand then

        ------------------------------------------------
        -- W LAST STAND nie uruchamiamy zwyklego patrolu X.
        -- Po dojściu do maxX IZZY stoi tam i walczy.
        ------------------------------------------------

        if not lastStandMoving then

            self.x =
                self.lastStandAnchorX
                or
                self.maxX

            self.state = "stand"
            self.isMoving = false

            if nearestEnemy then
                self:updateFacingTo(
                    nearestEnemy
                )
            else
                self.facing = 1
            end
        end

    else

        self:updatePatrol(dt)


        if
            self.state ~= "walk"
        then

            self.state = "stand"
            self.isMoving = false

            if nearestEnemy then
                self:updateFacingTo(
                    nearestEnemy
                )
            end
        end
    end


    self:updateEffects(dt)
end


-- =========================================================
-- IMAGE
-- =========================================================

function Izzy:getCurrentImage()

    if self.dead then
        return self.deadFrame
    end


    if self.state == "throw" then

        return
            self.throwFrames[
                self.throwFrame
            ]
    end


    if self.state == "melee" then

        if self.meleeType == "kick" then
            return self.kickFrame
        end

        return self.punchFrame
    end


    if
        self.state == "enter"
        or
        self.state == "walk"
        or
        self.isMoving
    then

        return
            self.walkFrames[
                self.walkFrame
            ]
    end


    if self.standFrame then
        return self.standFrame
    end


    return
        self.idleFrames[
            self.idleFrame
        ]
end


-- =========================================================
-- DRAW
-- =========================================================

function Izzy:draw()

    if self.removed then
        return
    end


    local img =
        self:getCurrentImage()


    if not img then
        return
    end


    pushMatrix()
    pushStyle()

    translate(
        self.x,
        self.y
    )

    scale(
        self.scale * (UNIT_VISUAL_SCALE or 2.20) *
        self.facing,
        self.scale * (UNIT_VISUAL_SCALE or 2.20)
    )

    tint(
        255,
        self.alpha
    )

    sprite(
        img,
        0,
        0
    )

    popStyle()
    popMatrix()


    ------------------------------------------------
    -- KREW
    ------------------------------------------------

    if
        self.bloodVisible
        and
        self.bloodFrames[
            self.bloodFrame
        ]
    then

        pushMatrix()
        pushStyle()

        translate(
            self.x,
            self.y +
            GAME_H * 0.025
        )

        scale(
            self.bloodScale * (EFFECT_VISUAL_SCALE or 2.00) *
            self.bloodFacing,
            self.bloodScale * (EFFECT_VISUAL_SCALE or 2.00)
        )

        sprite(
            self.bloodFrames[
                self.bloodFrame
            ],
            0,
            0
        )

        popStyle()
        popMatrix()
    end
end
