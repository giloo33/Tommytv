-- PanAndrzej.lua | 2026-12-04
-- Hooligan Numer Jeden by Tomasz Ortyl
-- ZOMO GAS V2 | own throw timer per Andrzej (first 3.5-5.5 s, then every 10-15 s, gas/Bertha alternating), max 3 gas clouds, 2 s gap between throws; target = RANGED + SUPPORT group; Bolo finale unchanged
-- LAST GAS AIM | the dying Andrzej's last gas skips heroes inside the gas radius around himself (aims at heroes further away); falls back to normal aim
-- LAST GAS | group of 5+ Andrzejs (spawned within 3 s) is guaranteed 1 gas per 5: a dying Andrzej (<=30% HP or killed) throws it if the group has not
-- BOSS ZOMO | finale: stands behind the cordon next to Bolo, gases heroes attacking Bolo first
-- BOLO ANDRZEJ | finale: gas stun 1 s, heal pulse every 1.0 s (half)
-- ZOMO ANDRZEJ / SUPPORT-CONTROL
-- Gaz przeniesiony do osobnego GasGrenade.lua.

local function panClamp(value,minValue,maxValue)
    return math.max(minValue,math.min(maxValue,value))
end

local function panIsAlive(unit)
    return unit
        and not unit.removed
        and unit.isAlive
        and unit:isAlive()
end

local function panHeroClass(hero)
    if getHeroDevelopmentClass then
        return getHeroDevelopmentClass(hero)
    end
    return nil
end

PanAndrzej = class(Unit)

function PanAndrzej:init()
    Unit.init(
        self,
        GAME_W + GAME_W * 0.08,
        GAME_H * 0.50
    )

    self.unitType = "zomo_andrzej"
    self.team = "enemy"
    self.isMelee = true
    self.isSupport = true

    self.stageEntryComplete = false
    self.stageEntryY = StageLayout.randomEnemyExitY()
    self.entryFacing = 1
    self.facing = 1

    self.maxHP = 100
    self.hp = self.maxHP
    self.damage = 45

    self.speedStat = 5
    self.scale = 1.50
    self.moveSpeed = GAME_W * 0.086

    self.minY = StageLayout.moveMinY
    self.maxY = StageLayout.moveMaxY

    self.attackDistanceX = GAME_W * (Unit.MELEE_RANGE_X_RATIO or 0.045)
    self.attackDistanceY = GAME_H * (Unit.MELEE_RANGE_Y_RATIO or 0.030)

    -- Lokalny self-defense ma pierwszenstwo przed rola support.
    -- Andrzej nie moze ignorowac HERO, ktory wszedl mu pod nos tylko dlatego,
    -- ze gdzies indziej na arenie nadal zyje MELEE / BLEED / TANK.
    self.selfDefenseRadiusX = GAME_W * 0.085
    self.selfDefenseRadiusY = GAME_H * 0.110

    -- Leczenie impulsowe: +3 HP co 0.5 s na kazda uszkodzona jednostke w zasiegu.
    self.healPerPulse = 3
    self.healPulseInterval = 0.50
    self._bossArenaAndrzej = (activeMapBattleNodeType == "boss"
        or activeMapBattleNodeType == "developer_bolo_test"
        or developerBossTestActive == true)
    if self._bossArenaAndrzej then
        -- Finał Bolo: leczenie ZOMO o polowe wolniejsze.
        self.healPulseInterval = 1.00
    end
    self.healPulseTimer = 0
    self.healPopups = {}
    self.healRadiusX = GAME_W * 0.070
    self.healRadiusY = GAME_H * 0.090

    -- ZOMO GAS V2: kazdy Andrzej ma wlasny licznik rzutow (gaz/Bertha na zmiane),
    -- pierwszy 3.5-5.5 s po wejsciu, potem co 10-15 s. Wspolne bezpieczniki:
    -- najwyzej 3 chmury gazu naraz, min. 2 s miedzy rzutami roznych Andrzejow.
    -- Final Bolo: bez zmian (wspolny licznik co 20 s).
    self.ownThrowAt = nil
    self.ownNextType = "gas"
    self.throwVisualTimer = 0
    self.throwVisualDuration = 0.32

    self.target = nil
    self.supportAnchor = nil

    self.idleFrames = {
        asset.pand_idle_01,
        asset.pand_idle_02 or asset.pand_idle_01
    }

    self.walkFrames = {
        asset.pand_walk_01 or asset.pand_idle_01,
        asset.pand_walk_02 or asset.pand_walk_01 or asset.pand_idle_01,
        asset.pand_walk_03 or asset.pand_walk_01 or asset.pand_idle_01,
        asset.pand_walk_04 or asset.pand_walk_01 or asset.pand_idle_01
    }

    self.hitFrames = {
        asset.pand_hit_01 or asset.pand_idle_01,
        asset.pand_hit_02 or asset.pand_hit_01 or asset.pand_idle_01
    }

    self.deadFrame = asset.pand_dead_01 or asset.pand_idle_01
    self.dragFrame = asset.pand_drag_01 or self.deadFrame

    self.idleFrame = 1
    self.idleTimer = 0
    self.idleFrameTime = 0.24

    self.walkFrame = 1
    self.walkTimer = 0
    self.walkFrameTime = 0.10

    -- Combo: dwa osobne trafienia po 45 DMG.
    self.state = "idle"
    self.attackPhase = nil
    self.attackTimer = 0
    self.attackWindup1 = 0.14
    self.attackBetween = 0.11
    self.attackWindup2 = 0.12
    self.attackRecover = 0.22
    self.attackCooldown = 1.18
    self.attackCooldownTimer = 0
    self.attackHit1Done = false
    self.attackHit2Done = false

    self.isDragged = false
    self.draggedBy = nil
    self.preDragState = nil

    self.corpseDuration = 3.0
    self.fadeDuration = 2.0

    -- Grupa Andrzejow wychodzacych razem (odstep <= 3 s): licznik gwarantowanych gazow.
    if not self._bossArenaAndrzej then
        local now = ElapsedTime or 0
        local g = PAN_ANDRZEJ_GROUP
        if not g or g.arena ~= enemies or now-(g.lastSpawn or 0) > 3.0 then
            g = {count=0,gas=0,lastSpawn=now,arena=enemies}
            PAN_ANDRZEJ_GROUP = g
        end
        g.count = g.count+1
        g.lastSpawn = now
        self._andrzejGroup = g
    end
end

-- Ile gazow grupa ma zagwarantowane: 5-9 Andrzejow = 1, 10-14 = 2 ...
function PanAndrzej:groupGasQuotaLeft()
    local g = self._andrzejGroup
    if not g then return false end
    return (g.gas or 0) < math.floor((g.count or 0)/5)
end

-- Ostatni gaz: ginacy Andrzej rzuca, jesli grupa nie wyrzucila jeszcze swojej puli.
function PanAndrzej:tryLastGas()
    if self._lastGasTried or self.removed or self.isDragged then return end
    if self.stageEntryComplete == false then return end
    if not self:groupGasQuotaLeft() then return end
    self._lastGasTried = true
    -- Ostatni gaz leci w hero z dala od Andrzeja (nie w klebowisko wokol niego).
    self._gasAvoidSelf = true
    self:throwGas()
    self._gasAvoidSelf = nil
end

function PanAndrzej:takeDamage(amount,hitData)
    local result = Unit.takeDamage(self,amount,hitData)
    if self._andrzejGroup and not self._lastGasTried
        and (self.dead or (self.hp or 0) <= (self.maxHP or 100)*0.30) then
        self:tryLastGas()
    end
    return result
end

function PanAndrzej:updateIdleAnimation(dt)
    self.idleTimer = self.idleTimer + dt
    while self.idleTimer >= self.idleFrameTime do
        self.idleTimer = self.idleTimer - self.idleFrameTime
        self.idleFrame = self.idleFrame + 1
        if self.idleFrame > #self.idleFrames then self.idleFrame = 1 end
    end
end

function PanAndrzej:updateWalkAnimation(dt)
    self.walkTimer = self.walkTimer + dt
    while self.walkTimer >= self.walkFrameTime do
        self.walkTimer = self.walkTimer - self.walkFrameTime
        self.walkFrame = self.walkFrame + 1
        if self.walkFrame > #self.walkFrames then self.walkFrame = 1 end
    end
end

function PanAndrzej:isHiddenFromRanged()
    -- SCHOWANIE: Andrzej stojacy w zwartej grupie ZOMO nie jest
    -- prawidlowym celem dla naszych RANGED. Musi byc odsloniety.
    local hideRadiusX = GAME_W * 0.072
    local hideRadiusY = GAME_H * 0.100

    for _,enemy in ipairs(enemies or {}) do
        if enemy ~= self
        and panIsAlive(enemy)
        and (enemy.unitType == "zomo1" or enemy.unitType == "zomo_tarcza")
        then
            local dx = math.abs((enemy.x or 0) - (self.x or 0))
            local dy = math.abs((enemy.y or 0) - (self.y or 0))
            if dx <= hideRadiusX and dy <= hideRadiusY then
                return true
            end
        end
    end

    return false
end

function PanAndrzej:hasFrontlineHero(heroTargets)
    for _,hero in ipairs(heroTargets or {}) do
        if panIsAlive(hero) and hero.unitType ~= "izzy" then
            local className = panHeroClass(hero)
            if className == "melee" or className == "bleed" or className == "tank" then
                return true
            end
        end
    end
    return false
end

function PanAndrzej:findSupportAnchor()
    local bestShield = nil
    local bestShieldDist = math.huge
    local bestZomo = nil
    local bestZomoDist = math.huge

    for _,enemy in ipairs(enemies or {}) do
        if enemy ~= self and panIsAlive(enemy) then
            local dx = (enemy.x or 0) - (self.x or 0)
            local dy = (enemy.y or 0) - (self.y or 0)
            local dist = dx*dx + dy*dy

            if enemy.unitType == "zomo_tarcza" and dist < bestShieldDist then
                bestShield = enemy
                bestShieldDist = dist
            elseif enemy.unitType == "zomo1" and dist < bestZomoDist then
                bestZomo = enemy
                bestZomoDist = dist
            end
        end
    end

    self.supportAnchor = bestShield or bestZomo
    return self.supportAnchor
end

function PanAndrzej:getSupportPosition()
    -- CLEAN: protected rear row. Andrzej still throws gas and heals.
    if self._zomoCorridorRole == "support"
       and self._zomoCorridorSupportActive == true
       and self._zomoCorridorSupportX then
        return self._zomoCorridorSupportX,
               panClamp(self._zomoCorridorSupportY or self.y,self.minY,self.maxY)
    end
    -- FINAŁ BOLO: stoi za kordonem, tuz przy szefie.
    if self._bossKordonSupport and BossZomo and BossZomo:active() then
        local boss = boloBossRef
        return math.min(StageLayout.combatRightX or GAME_W*0.92,(boss.x or self.x)-GAME_W*0.02),
               panClamp((boss.y or self.y)+((self._kordonSide or 1)*GAME_H*0.09),self.minY,self.maxY)
    end
    local anchor = self:findSupportAnchor()
    if anchor then
        -- ENEMY ida z prawej do lewej, wiec dodatni X = po bezpiecznej stronie muru.
        local backOffset = anchor.unitType == "zomo_tarcza"
            and GAME_W * 0.055
            or GAME_W * 0.045

        return
            math.min(StageLayout.combatRightX or GAME_W*0.92,(anchor.x or self.x)+backOffset),
            panClamp(anchor.y or self.y,self.minY,self.maxY)
    end

    return GAME_W * 0.56, panClamp(self.y or GAME_H*0.5,self.minY,self.maxY)
end

function PanAndrzej:moveToward(x,y,dt)
    local dx = (x or self.x) - self.x
    local dy = (y or self.y) - self.y
    local dist = math.sqrt(dx*dx + dy*dy)

    if dist <= GAME_W * 0.006 then
        self.isMoving = false
        self.state = "idle"
        self:updateIdleAnimation(dt)
        return
    end

    local move = math.min(self.moveSpeed * dt,dist)
    self.x = self.x + dx/dist * move
    self.y = self.y + dy/dist * move
    self.y = panClamp(self.y,self.minY,self.maxY)
    self.isMoving = true
    self.state = "walk"
    self:updateWalkAnimation(dt)
end

-- Efekty leczenia zyja niezaleznie od stun/drag Andrzeja.
function PanAndrzej:updateHealPopups(dt)
    for i = #(self.healPopups or {}), 1, -1 do
        local fx = self.healPopups[i]
        fx.time = fx.time + dt
        if fx.time >= fx.duration then table.remove(self.healPopups,i) end
    end
end

function PanAndrzej:healNearbyZomo(dt)
    self.healPulseTimer = (self.healPulseTimer or 0) + dt
    local interval = self.healPulseInterval or 0.50
    while self.healPulseTimer >= interval do
        self.healPulseTimer = self.healPulseTimer - interval
        for _,enemy in ipairs(enemies or {}) do
            if enemy ~= self
            and panIsAlive(enemy)
            and (enemy.unitType == "zomo1" or enemy.unitType == "zomo_tarcza")
            and (enemy.hp or 0) < (enemy.maxHP or enemy.hp or 0)
            then
                local dx = math.abs((enemy.x or 0) - (self.x or 0))
                local dy = math.abs((enemy.y or 0) - (self.y or 0))
                if dx <= self.healRadiusX and dy <= self.healRadiusY then
                    local previousHP = enemy.hp or 0
                    enemy.hp = math.min(enemy.maxHP or previousHP,previousHP + (self.healPerPulse or 3))
                    local actualHeal = enemy.hp - previousHP
                    if actualHeal > 0 then
                        table.insert(self.healPopups,{
                            target = enemy,
                            x = enemy.x or 0,
                            y = enemy.y or 0,
                            amount = actualHeal,
                            time = 0,
                            duration = 0.47
                        })
                    end
                end
            end
        end
    end
end

function PanAndrzej:drawHealPopups()
    for _,fx in ipairs(self.healPopups or {}) do
        local t = math.min(1,fx.time / fx.duration)
        local pulse = 1 + 0.22 * math.sin(math.pi * math.min(1,t * 1.4))
        local opacity = math.floor(255 * (1 - t*t))
        local target = fx.target
        local px = (target and panIsAlive(target) and target.x) or fx.x
        local py = (target and panIsAlive(target) and target.y) or fx.y
        local y = py + GAME_H * 0.105 + GAME_H * 0.027 * t
        pushStyle()
        textMode(CENTER)
        textAlign(CENTER)
        fontSize(33 * pulse)
        fill(32, 9, 40, opacity)
        text("+" .. tostring(math.floor(fx.amount + 0.5)),px+2,y-2)
        fill(143, 45, 181, opacity) -- ciemny purpurowy, odrebny od zieleni HERO
        text("+" .. tostring(math.floor(fx.amount + 0.5)),px,y)
        popStyle()
    end
end

-- Wspolne celowanie dla gazu i wrogiej Big Berthy.
-- Franco ma priorytet; jesli nie zyje, szukamy skupiska RANGED.
-- Dopiero przy braku RANGED celujemy w pozostalych HERO.
function PanAndrzej:findGasTarget(heroTargets)
    local living,seen = {},{}
    local function add(hero)
        if panIsAlive(hero) and hero.team == "hero" and not seen[hero] then
            seen[hero] = true
            living[#living+1] = hero
        end
    end
    for _,hero in ipairs(heroTargets or {}) do add(hero) end
    for _,hero in ipairs(heroes or {}) do add(hero) end
    add(izzy)
    if #living == 0 then return nil,nil,nil end

    -- LAST GAS: pomijamy hero w zasiegu chmury wokol samego Andrzeja,
    -- zeby gaz nie spadl mu pod nogi. Gdy innych nie ma - rzut jak zwykle.
    if self._gasAvoidSelf then
        local far = {}
        local rx,ry = GAME_W*0.115,GAME_H*0.145
        for _,hero in ipairs(living) do
            if math.abs((hero.x or 0)-(self.x or 0)) > rx or math.abs((hero.y or 0)-(self.y or 0)) > ry then
                far[#far+1] = hero
            end
        end
        if #far > 0 then living = far end
    end

    -- FINAŁ BOLO: najpierw tlum hero bijacych szefa.
    if self._bossKordonSupport and BossZomo and BossZomo:active() then
        local boss = boloBossRef
        local r = (BOSS_ZOMO.pullBossRadius or 230)*1.3
        local best,bestN
        for _,h in ipairs(living) do
            local dx,dy = (h.x or 0)-(boss.x or 0),(h.y or 0)-(boss.y or 0)
            if dx*dx+dy*dy <= r*r then
                local n = 0
                for _,o in ipairs(living) do
                    local ox,oy = (o.x or 0)-(h.x or 0),(o.y or 0)-(h.y or 0)
                    if ox*ox+oy*oy <= 130*130 then n = n+1 end
                end
                if not best or n > bestN then best,bestN = h,n end
            end
        end
        if best then return best.x,best.y,best end
    end

    -- ZOMO GAS V2: glowny cel = grupa RANGED + SUPPORT (stoja razem przy Izzym).
    local ranged = {}
    for _,hero in ipairs(living) do
        local cls = panHeroClass(hero)
        if cls == "ranged" or cls == "support" then ranged[#ranged+1] = hero end
    end
    local candidates = (#ranged > 0) and ranged or living
    local clusterX,clusterY = GAME_W*0.105,GAME_H*0.135
    local center,bestCount,bestSpread = nil,-1,math.huge
    for _,candidate in ipairs(candidates) do
        local count,spread = 0,0
        for _,other in ipairs(candidates) do
            local dx = math.abs((other.x or 0)-(candidate.x or 0))
            local dy = math.abs((other.y or 0)-(candidate.y or 0))
            if dx <= clusterX and dy <= clusterY then
                count = count+1
                spread = spread+dx+dy*0.6
            end
        end
        if count > bestCount or (count == bestCount and spread < bestSpread) then
            center,bestCount,bestSpread = candidate,count,spread
        end
    end
    local sx,sy,count=0,0,0
    for _,other in ipairs(candidates) do
        if math.abs((other.x or 0)-center.x) <= clusterX
        and math.abs((other.y or 0)-center.y) <= clusterY then
            sx=sx+other.x; sy=sy+other.y; count=count+1
        end
    end
    if count == 0 then return center.x,center.y,center end
    return sx/count,sy/count,center
end

-- Jeden timer dla WSZYSTKICH Andrzejow na arenie, niezaleznie od ich liczby.
-- Pierwsza akcja = gaz po 2.5 s, pozniej gaz i Big Bertha naprzemiennie co 20 s.
-- Czas opiera sie na ElapsedTime, wiec nie jest odejmowany 35 razy przy 35 jednostkach.
-- Aktywne chmury gazu Andrzejow (bez gazu Bolo).
local function panActiveGasCount()
    local n = 0
    for _,g in ipairs(gasGrenades or {}) do
        if g and not g.removed and not g.boloBossGas and not g.wasDeflectedBySasha then n = n+1 end
    end
    return n
end

PAN_ANDRZEJ_MAX_GAS = 3
PAN_ANDRZEJ_THROW_GAP = 2.0

function PanAndrzej:trySharedArtillery(heroTargets)
    if not self._bossArenaAndrzej then return self:tryOwnArtillery(heroTargets) end
    ZOMO_ANDRZEJ_THROW_STATE = ZOMO_ANDRZEJ_THROW_STATE or {
        nextAt = (ElapsedTime or 0)+2.50,
        nextType = "gas"
    }
    local shared = ZOMO_ANDRZEJ_THROW_STATE
    local now = ElapsedTime or 0
    if now < (shared.nextAt or 0) then return false end
    if self.state == "attack" or self.isDragged or self.dead or self.removed then return false end

    local success = false
    if shared.nextType == "bertha" then
        success = self:throwEnemyBertha(heroTargets)
    else
        success = self:throwGas(heroTargets)
    end
    if success then
        shared.nextAt = now + 20.0
        shared.nextType = (shared.nextType == "gas") and "bertha" or "gas"
    end
    return success
end

-- ZOMO GAS V2: wlasny licznik kazdego Andrzeja + wspolne bezpieczniki.
function PanAndrzej:tryOwnArtillery(heroTargets)
    if self.state == "attack" or self.isDragged or self.dead or self.removed then return false end
    if self.stageEntryComplete == false then return false end
    local now = ElapsedTime or 0
    if not self.ownThrowAt then
        self.ownThrowAt = now + 3.5 + math.random()*2.0
        return false
    end
    if now < self.ownThrowAt then return false end

    ZOMO_ANDRZEJ_THROW_STATE = ZOMO_ANDRZEJ_THROW_STATE or {}
    local shared = ZOMO_ANDRZEJ_THROW_STATE
    -- Rzuty roznych Andrzejow nigdy w jednej chwili.
    if now < (shared.lastThrowAt or -99) + PAN_ANDRZEJ_THROW_GAP then return false end

    local kind = self.ownNextType or "gas"
    -- Limit chmur: gaz czeka, az zwolni sie miejsce (bez dodatkowych Berth).
    if kind == "gas" and panActiveGasCount() >= PAN_ANDRZEJ_MAX_GAS then
        self.ownThrowAt = now + 1.0
        return false
    end

    local success
    if kind == "bertha" then
        success = self:throwEnemyBertha(heroTargets)
    else
        success = self:throwGas(heroTargets)
    end
    if success then
        shared.lastThrowAt = now
        self.ownThrowAt = now + 10.0 + math.random()*5.0
        self.ownNextType = (kind == "gas") and "bertha" or "gas"
    else
        self.ownThrowAt = now + 1.0
    end
    return success
end

function PanAndrzej:throwEnemyBertha(heroTargets)
    if not BigBertha then return false end
    local x,y,primary = self:findGasTarget(heroTargets)
    if not x then return false end
    bigBerthas = bigBerthas or {}
    local shot = BigBertha(self,x,panClamp(y,self.minY,self.maxY),{},75)
    -- Istniejacy wariant BigBerthy dla przeciwnikow: obrazenia tylko HERO, bez friendly fire.
    shot.damageHeroes = true
    shot.reflectedHeroes = heroes or heroTargets or {}
    shot.zomoAndrzejBertha = true
    -- Sledzenie tylko Franco; przy grupach zachowujemy wyliczony punkt skupiska.
    if primary and primary.unitType == "franco" then
        shot.reflected = true
        shot.reflectedTarget = primary
    end
    table.insert(bigBerthas,shot)
    self.throwVisualTimer = self.throwVisualDuration
    return true
end

function PanAndrzej:throwGas(heroTargets)
    local targetX,targetY = self:findGasTarget(heroTargets)
    if not targetX then return false end

    if not GasGrenade then
        return false
    end

    gasGrenades = gasGrenades or {}

    local grenade = GasGrenade(
        self,
        targetX,
        panClamp(targetY,self.minY,self.maxY)
    )
    -- Finał Bolo: gaz Andrzeja ogluszyl na 1 s zamiast 2 s (gaz Bolo bez zmian).
    if self._bossArenaAndrzej and grenade then grenade.boloStunDuration = 1.0 end

    table.insert(gasGrenades,grenade)
    if self._andrzejGroup then self._andrzejGroup.gas = (self._andrzejGroup.gas or 0)+1 end

    self.throwVisualTimer = self.throwVisualDuration
    return true
end

function PanAndrzej:findSelfDefenseTarget(heroTargets)
    local best = nil
    local bestScore = math.huge
    local seen = {}

    local function consider(hero)
        if not panIsAlive(hero) or seen[hero] then return end
        seen[hero] = true

        local dx = math.abs((hero.x or 0) - (self.x or 0))
        local dy = math.abs((hero.y or 0) - (self.y or 0))

        if dx <= (self.selfDefenseRadiusX or 0)
        and dy <= (self.selfDefenseRadiusY or 0)
        then
            local score = dx + dy * 0.55
            if score < bestScore then
                best = hero
                bestScore = score
            end
        end
    end

    for _,hero in ipairs(heroTargets or {}) do
        consider(hero)
    end

    if izzy then consider(izzy) end

    return best
end

function PanAndrzej:findMeleeTarget(heroTargets)
    local ranged = {}
    local izzyCandidate = nil

    for _,hero in ipairs(heroTargets or {}) do
        if panIsAlive(hero) then
            if hero.unitType == "izzy" then
                izzyCandidate = hero
            elseif panHeroClass(hero) == "ranged" then
                table.insert(ranged,hero)
            end
        end
    end

    if #ranged > 0 then
        local best = nil
        local bestDist = math.huge
        for _,hero in ipairs(ranged) do
            local dx = (hero.x or 0) - (self.x or 0)
            local dy = (hero.y or 0) - (self.y or 0)
            local dist = dx*dx + dy*dy
            if dist < bestDist then
                best = hero
                bestDist = dist
            end
        end
        return best
    end

    if izzyCandidate then return izzyCandidate end
    if panIsAlive(izzy) then return izzy end
    return nil
end

function PanAndrzej:hasTarget()
    return panIsAlive(self.target)
end

function PanAndrzej:isTargetInAttackRange()
    if not self:hasTarget() then return false end
    local dx = math.abs((self.target.x or 0) - (self.x or 0))
    local dy = math.abs((self.target.y or 0) - (self.y or 0))
    return dx <= self.attackDistanceX and dy <= self.attackDistanceY
end

function PanAndrzej:dealMeleeHit()
    if not self:hasTarget() or not self:isTargetInAttackRange() then return end

    if combatSystem then
        combatSystem:damage(
            self.target,
            {
                amount = self.damage,
                source = self,
                type = "melee",
                panAndrzejBaton = true
            }
        )
    elseif self.target.takeDamage then
        self.target:takeDamage(
            self.damage,
            { source=self,type="melee",panAndrzejBaton=true }
        )
    end
end

function PanAndrzej:startAttack()
    self.state = "attack"
    self.isMoving = false
    self.attackPhase = 1
    self.attackTimer = 0
    self.attackHit1Done = false
    self.attackHit2Done = false
end

function PanAndrzej:updateAttack(dt)
    self.isMoving = false
    self.attackTimer = self.attackTimer + dt

    if self.attackPhase == 1 then
        if self.attackTimer >= self.attackWindup1 then
            self.attackPhase = 2
            self.attackTimer = 0
            if not self.attackHit1Done then
                self.attackHit1Done = true
                self:dealMeleeHit()
            end
        end
        return
    end

    if self.attackPhase == 2 then
        if self.attackTimer >= self.attackBetween then
            self.attackPhase = 3
            self.attackTimer = 0
        end
        return
    end

    if self.attackPhase == 3 then
        if self.attackTimer >= self.attackWindup2 then
            self.attackPhase = 4
            self.attackTimer = 0
            if not self.attackHit2Done then
                self.attackHit2Done = true
                self:dealMeleeHit()
            end
        end
        return
    end

    if self.attackPhase == 4 and self.attackTimer >= self.attackRecover then
        self.attackPhase = nil
        self.attackTimer = 0
        self.attackCooldownTimer = self.attackCooldown
        self.state = "idle"
    end
end

function PanAndrzej:setDraggedBySzajba(szajba)
    if self.dead or self.removed or self.isDragged then return false end
    self.preDragState = self.state
    self.isDragged = true
    self.draggedBy = szajba
    self.target = nil
    self.state = "dragged"
    self.isMoving = false
    return true
end

function PanAndrzej:releaseFromSzajba()
    self.isDragged = false
    self.draggedBy = nil
    if not self.dead and not self.removed then
        self.state = "idle"
        self.isMoving = false
    end
    self.preDragState = nil
end

function PanAndrzej:update(dt,heroTargets,bricks,bottles,bigBerthas)
    if self.removed then return end
    self:updateHealPopups(dt)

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
    self.throwVisualTimer = math.max(0,(self.throwVisualTimer or 0)-dt)

    self:healNearbyZomo(dt)

    ------------------------------------------------
    -- SELF-DEFENSE MA NAJWYZSZY PRIORYTET
    ------------------------------------------------
    -- Jezeli dowolny HERO podejdzie bezposrednio pod Andrzeja, support zostaje
    -- chwilowo przerwany. Andrzej broni sie niezaleznie od tego, czy na arenie
    -- nadal zyja MELEE / BLEED / TANK.
    local selfDefenseTarget = self:findSelfDefenseTarget(heroTargets)

    if selfDefenseTarget then
        self.target = selfDefenseTarget

        if self.state == "attack" then
            self:updateAttack(dt)
            return
        end

        if self:isTargetInAttackRange() then
            self.isMoving = false
            if self.attackCooldownTimer <= 0 then
                self:startAttack()
            else
                self.state = "idle"
                self:updateIdleAnimation(dt)
            end
        else
            -- Krotki doskok obronny. Nie jest to normalny chase przez cala arene;
            -- po wyjsciu HERO poza strefe self-defense Andrzej wraca do supportu.
            self:moveToward(self.target.x,self.target.y,dt)
        end
        return
    end

    -- GLOBALNY cooldown artylerii: wspolny dla wszystkich Andrzejow.
    -- Gaz -> Big Bertha 75 DMG -> gaz ... Jedna akcja calej grupy co 20 s.
    self:trySharedArtillery(heroTargets)

    local frontlineAlive = self:hasFrontlineHero(heroTargets)

    if frontlineAlive then
        self.target = nil
        local tx,ty = self:getSupportPosition()
        self:moveToward(tx,ty,dt)
        return
    end

    if not self:hasTarget() then
        self.target = self:findMeleeTarget(heroTargets)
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
            self.state = "idle"
            self:updateIdleAnimation(dt)
        end
        return
    end

    self:moveToward(self.target.x,self.target.y,dt)
end

function PanAndrzej:getCurrentImage()
    if self.dead then return self.deadFrame end
    if self.isDragged then return self.dragFrame end

    if self.state == "attack" then
        local phase = self.attackPhase or 1
        if phase == 2 or phase == 4 then
            return self.hitFrames[2] or self.hitFrames[1]
        end
        return self.hitFrames[1]
    end

    if (self.throwVisualTimer or 0) > 0 then
        local progress = 1 - self.throwVisualTimer / math.max(0.001,self.throwVisualDuration)
        if progress < 0.52 then
            return self.hitFrames[1]
        end
        return self.hitFrames[2] or self.hitFrames[1]
    end

    if self.isMoving then return self.walkFrames[self.walkFrame] end
    return self.idleFrames[self.idleFrame]
end

function PanAndrzej:draw()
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
    self:drawHealPopups()
end
