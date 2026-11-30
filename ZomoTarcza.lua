-- ZomoTarcza.lua | 2026-11-30
-- Hooligan Numer Jeden by Tomasz Ortyl
-- BOLO SHIELD | finale: 360 HP, ranged reduction 30% (ZOMO arena: 420 HP, 50%)
-- ZOMO TARCZA / jednostka defensywna
-- 420 HP (finale 360) / 30 DMG / wolny marsz / blokada przejscia / odpornosc na RANGED.
-- To jest wersja bazowa pod pozniejsza taktyke KORYTARZ ZOMO.

ZomoTarcza = class(Unit)

function ZomoTarcza:init()
    Unit.init(
        self,
        GAME_W + GAME_W * 0.08,
        GAME_H * 0.50
    )

    self.unitType = "zomo_tarcza"
    self.team = "enemy"
    self.isMelee = true
    self.isShieldUnit = true

    self.stageEntryComplete = false
    self.stageEntryY = StageLayout.randomEnemyExitY()
    self.entryFacing = 1
    self.facing = 1

    self.maxHP = 420
    self.rangedReduction = 0.50
    -- Finał Bolo: lzejsza tarcza (360 HP, RANGED -30%).
    if (activeMapBattleNodeType == "boss"
        or activeMapBattleNodeType == "developer_bolo_test"
        or developerBossTestActive == true) then
        self.maxHP = 360
        self.rangedReduction = 0.30
    end
    self.hp = self.maxHP
    self.damage = 30

    self.speedStat = 4
    self.scale = 1.50
    self.moveSpeed = GAME_W * 0.072

    self.minY = StageLayout.moveMinY
    self.maxY = StageLayout.moveMaxY

    -- Docelowo mur ma zdobyc mniej wiecej 1/3 planszy gracza.
    self.lineX = GAME_W * 0.37
    self.lineY = self.y
    self.lineReached = false

    self.contactRadiusX = GAME_W * 0.052
    self.contactRadiusY = GAME_H * 0.085
    self.pushSpeed = GAME_W * 0.060

    -- Po dojsciu na pozycje NIE truchtamy juz walkiem.
    -- Stojaca pozycja tarczy trzyma HIT_01, a HIT_02 pojawia sie tylko
    -- podczas rzeczywistego pchniecia / zadania 30 DMG.
    self.idleFrames = {
        asset.zomotarcza_hit_01 or asset.zomotarcza_idle_01
    }

    self.walkFrames = {
        asset.zomotarcza_walk_01 or asset.zomotarcza_idle_01,
        asset.zomotarcza_walk_02 or asset.zomotarcza_walk_01 or asset.zomotarcza_idle_01,
        asset.zomotarcza_walk_03 or asset.zomotarcza_walk_01 or asset.zomotarcza_idle_01,
        asset.zomotarcza_walk_04 or asset.zomotarcza_walk_01 or asset.zomotarcza_idle_01
    }

    self.hitFrames = {
        asset.zomotarcza_hit_01 or asset.zomotarcza_idle_01,
        asset.zomotarcza_hit_02 or asset.zomotarcza_hit_01 or asset.zomotarcza_idle_01
    }

    self.deadFrame = asset.zomotarcza_dead_01 or asset.zomotarcza_idle_01
    self.dragFrame = asset.zomotarcza_drag_01 or self.deadFrame

    self.idleFrame = 1
    self.idleTimer = 0
    self.idleFrameTime = 0.25

    self.walkFrame = 1
    self.walkTimer = 0
    self.walkFrameTime = 0.11

    self.state = "walk"
    self.attackPhase = nil
    self.attackTimer = 0
    self.attackWindup = 0.16
    self.attackHold = 0.18
    self.attackCooldown = 1.05
    self.attackCooldownTimer = 0

    -- Kontaktowa tarcza dziala jak EnemyFence: gdy HERO stoi przy tarczy,
    -- dostaje 30 DMG cyklicznie nawet wtedy, gdy ZOMO TARCZA juz stoi w miejscu.
    self.contactDamageCooldownMin = 0.90
    self.contactDamageCooldownMax = 1.20
    self.contactDamageTimer = 0.30

    -- Wizualne pchniecie tarcza przy faktycznym trafieniu.
    self.shieldHitVisualTimer = 0
    self.shieldHitVisualDuration = 0.18
    self.shieldHitFrame = 1
    self.visualPushOffsetX = 0

    -- Ciemnoszare piksele pod nogami podczas pchniecia.
    self.shieldHitParticles = {}

    self.attackTarget = nil
    self.didHit = false

    self.isDragged = false
    self.draggedBy = nil
    self.preDragState = nil

    self.corpseDuration = 3.0
    self.fadeDuration = 2.0
end

function ZomoTarcza:updateIdleAnimation(dt)
    self.idleTimer = self.idleTimer + dt
    if self.idleTimer >= self.idleFrameTime then
        self.idleTimer = self.idleTimer - self.idleFrameTime
        self.idleFrame = self.idleFrame + 1
        if self.idleFrame > #self.idleFrames then self.idleFrame = 1 end
    end
end

function ZomoTarcza:updateWalkAnimation(dt)
    self.walkTimer = self.walkTimer + dt
    while self.walkTimer >= self.walkFrameTime do
        self.walkTimer = self.walkTimer - self.walkFrameTime
        self.walkFrame = self.walkFrame + 1
        if self.walkFrame > #self.walkFrames then self.walkFrame = 1 end
    end
end

-- Tarcza kasuje trafienia klasy RANGED. Inne klasy zadaja normalny damage.

function ZomoTarcza:tryShieldCounter(hero)
    if not hero or hero.removed or not hero.isAlive or not hero:isAlive() then
        return false
    end

    -- Jeden wspolny cooldown dla kontaktu i kontry po trafieniu.
    -- Dzięki temu jeden atak HERO nie daje dwóch obrażeń tarczą naraz.
    if (self.contactDamageTimer or 0) > 0 then
        return false
    end

    self:dealContactShieldDamage(hero)

    local span = math.max(
        0,
        (self.contactDamageCooldownMax or 1.20) -
        (self.contactDamageCooldownMin or 0.90)
    )

    self.contactDamageTimer =
        (self.contactDamageCooldownMin or 0.90) +
        math.random()*span

    return true
end

function ZomoTarcza:takeDamage(amount,hitData)
    if self.dead or self.removed then return end

    local source = hitData and hitData.source or nil
    local sourceClass = getHeroDevelopmentClass and getHeroDevelopmentClass(source) or nil

    if sourceClass == "ranged" then
        -- ZOMO TARCZA redukuje obrazenia RANGED o 50%.
        -- Unit.takeDamage dostaje juz wartosc po redukcji,
        -- wiec standardowy komunikat DMG pokazuje prawidlowa liczbe.
        amount = math.max(1, math.floor((tonumber(amount) or 0) * (1-(self.rangedReduction or 0.50)) + 0.5))

        if groundBlood and groundBlood.triggerFenceHitParticles then
            groundBlood:triggerFenceHitParticles(
                (self.x or 0) - GAME_W * 0.012,
                (self.y or 0) + GAME_H * 0.010
            )
        end
    end

    local result = Unit.takeDamage(self,amount,hitData)

    -- KONTRA TARCZY:
    -- tylko prawdziwy HERO walczacy na arenie moze dostac kontrę.
    -- Wczesniej wystarczalo source.team ~= "enemy", przez co inne zrodla
    -- obrazen (np. systemowe/posrednie przypisane do IZZY) mogly zostac
    -- omylkowo potraktowane jak atakujacy HERO i odebrac HP IZZY'EMU.
    local isRealCombatHero = false

    if source
    and source.unitType ~= "izzy"
    and source.isAlive
    and source:isAlive()
    then
        for _,hero in ipairs(heroes or {}) do
            if hero == source then
                isRealCombatHero = true
                break
            end
        end
    end

    if isRealCombatHero and sourceClass ~= "ranged" then
        -- Dodatkowy bezpiecznik dystansu:
        -- kontra tylko wtedy, gdy atakujacy HERO jest rzeczywiscie przy tarczy.
        local dx = math.abs((source.x or 0) - (self.x or 0))
        local dy = math.abs((source.y or 0) - (self.y or 0))

        if dx <= self.contactRadiusX * 1.60
        and dy <= self.contactRadiusY * 1.50
        then
            self:tryShieldCounter(source)
        end
    end

    return result
end

function ZomoTarcza:findContactHero(heroTargets)
    local best = nil
    local bestDist = math.huge

    for _,hero in ipairs(heroTargets or {}) do
        if hero and not hero.removed and hero.isAlive and hero:isAlive() then
            local hx = hero.x or 0
            local hy = hero.y or 0
            local dx = math.abs(hx - (self.x or 0))
            local dy = math.abs(hy - (self.y or 0))

            if dx <= self.contactRadiusX and dy <= self.contactRadiusY then
                local d = dx + dy * 0.35
                if d < bestDist then
                    best = hero
                    bestDist = d
                end
            end
        end
    end

    return best
end

function ZomoTarcza:pushHeroes(dt,heroTargets)
    local minX = StageLayout and StageLayout.combatLeftX or GAME_W * 0.08

    for _,hero in ipairs(heroTargets or {}) do
        if hero and not hero.removed and hero.isAlive and hero:isAlive() then
            local hx = hero.x or 0
            local hy = hero.y or 0
            local ex = self.x or 0
            local ey = self.y or 0

            if math.abs(hy-ey) <= self.contactRadiusY
            and hx <= ex + GAME_W * 0.022
            and hx >= ex - self.contactRadiusX
            then
                hero.x = math.max(minX,hx-self.pushSpeed*dt)
            end
        end
    end
end



function ZomoTarcza:getHeroLineCenterY(heroTargets)
    local sum = 0
    local count = 0

    for _,hero in ipairs(heroTargets or {}) do
        if hero and not hero.removed and hero.isAlive and hero:isAlive() then
            sum = sum + (hero.y or GAME_H*0.50)
            count = count + 1
        end
    end

    if count > 0 then
        return sum / count
    end

    return GAME_H * 0.50
end

function ZomoTarcza:getNaturalFormationY(heroTargets)
    local centerY = self:getHeroLineCenterY(heroTargets)
    local count = math.max(1,tonumber(self._zomoFormationCount) or 1)
    local slot = math.max(1,math.min(count,tonumber(self._zomoFormationSlot) or 1))

    -- Jedna sztuka idzie mniej wiecej na srodek aktywnej linii HERO.
    if count <= 1 then
        return math.max(self.minY,math.min(self.maxY,centerY))
    end

    -- Kilku tarczownikow tworzy zwykla linie gora/dol.
    -- Nie jest to jeszcze specjalna taktyka KORYTARZ.
    local spacing = GAME_H * 0.095
    local offset = (slot - (count+1)*0.5) * spacing
    return math.max(self.minY,math.min(self.maxY,centerY + offset))
end

function ZomoTarcza:spawnShieldHitParticles()
    local count = math.random(5,8)

    for _=1,count do
        table.insert(self.shieldHitParticles,{
            x = (self.x or 0) + math.random(-10,8),
            y = (self.y or 0) - GAME_H*0.027 + math.random(-4,5),
            vx = math.random(-18,10),
            vy = math.random(8,24),
            life = 0.30,
            maxLife = 0.30,
            size = math.random(3,6),
            gray = math.random(48,82)
        })
    end
end

function ZomoTarcza:startShieldHitVisual()
    self.shieldHitVisualTimer = self.shieldHitVisualDuration or 0.18
    self.shieldHitFrame = 2
    self.visualPushOffsetX = -5
    self:spawnShieldHitParticles()
end

function ZomoTarcza:updateShieldHitVisual(dt)
    if (self.shieldHitVisualTimer or 0) > 0 then
        self.shieldHitVisualTimer = math.max(0,self.shieldHitVisualTimer-dt)

        local duration = math.max(0.001,self.shieldHitVisualDuration or 0.18)
        local p = 1 - self.shieldHitVisualTimer/duration

        -- Szybkie 5 px w lewo, potem powrot do pozycji.
        if p < 0.35 then
            self.visualPushOffsetX = -5 * (p/0.35)
        else
            self.visualPushOffsetX = -5 * (1 - (p-0.35)/0.65)
        end

        if self.shieldHitVisualTimer <= 0 then
            self.visualPushOffsetX = 0
            self.shieldHitFrame = 1
        end
    else
        self.visualPushOffsetX = 0
        self.shieldHitFrame = 1
    end

    for i=#self.shieldHitParticles,1,-1 do
        local p = self.shieldHitParticles[i]
        p.life = p.life - dt

        if p.life <= 0 then
            table.remove(self.shieldHitParticles,i)
        else
            p.x = p.x + p.vx*dt
            p.y = p.y + p.vy*dt
            p.vy = p.vy - 70*dt
        end
    end
end

function ZomoTarcza:dealContactShieldDamage(hero)
    if not hero or not hero.isAlive or not hero:isAlive() then return end

    if combatSystem then
        combatSystem:damage(
            hero,
            {
                amount = self.damage,
                source = self,
                type = "melee",
                zomoShieldContact = true
            }
        )
    elseif hero.takeDamage then
        hero:takeDamage(
            self.damage,
            {
                type = "melee",
                source = self,
                zomoShieldContact = true
            }
        )
    end

    -- HIT_02 + lekkie 5 px pchniecie + ciemnoszare piksele
    -- uruchamiaja sie tylko wtedy, gdy faktycznie weszlo 30 DMG.
    self:startShieldHitVisual()
end

function ZomoTarcza:updateContactShieldDamage(dt,heroTargets)
    self.contactDamageTimer = math.max(0,(self.contactDamageTimer or 0)-dt)

    local contact = self:findContactHero(heroTargets)
    if contact then
        self:tryShieldCounter(contact)
    end
end

function ZomoTarcza:startAttack(hero)
    self.state = "attack"
    self.isMoving = false
    self.attackTarget = hero
    self.attackPhase = 1
    self.attackTimer = 0
    self.didHit = false
end

function ZomoTarcza:dealAttackDamage()
    local hero = self.attackTarget
    if not hero or not hero.isAlive or not hero:isAlive() then return end

    local dx = math.abs((hero.x or 0) - (self.x or 0))
    local dy = math.abs((hero.y or 0) - (self.y or 0))
    if dx > self.contactRadiusX * 1.25 or dy > self.contactRadiusY * 1.15 then return end

    if combatSystem then
        combatSystem:damage(
            hero,
            {
                amount = self.damage,
                source = self,
                type = "melee"
            }
        )
    elseif hero.takeDamage then
        hero:takeDamage(self.damage,{type="melee",source=self})
    end
end

function ZomoTarcza:updateAttack(dt)
    self.attackTimer = self.attackTimer + dt

    if self.attackPhase == 1 then
        if self.attackTimer >= self.attackWindup then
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
        self.attackTarget = nil
        self.state = "idle"
    end
end

function ZomoTarcza:setDraggedBySzajba(szajba)
    if self.dead or self.removed or self.isDragged then return false end
    self.preDragState = self.state
    self.isDragged = true
    self.draggedBy = szajba
    self.attackTarget = nil
    self.state = "dragged"
    self.isMoving = false
    return true
end

function ZomoTarcza:releaseFromSzajba()
    self.isDragged = false
    self.draggedBy = nil
    if not self.dead and not self.removed then
        self.state = "idle"
        self.isMoving = false
    end
    self.preDragState = nil
end

function ZomoTarcza:getEffectiveHeroTargets(heroTargets)
    if self._zomoCorridorForceIzzy == true
    and izzy
    and not izzy.removed
    and izzy.isAlive
    and izzy:isAlive()
    then
        local list = { izzy }

        for _,hero in ipairs(heroTargets or {}) do
            if hero ~= izzy then
                table.insert(list,hero)
            end
        end

        return list
    end

    return heroTargets or {}
end

function ZomoTarcza:hasLivingFrontlineHero(heroTargets)
    for _,hero in ipairs(heroTargets or heroes or {}) do
        if hero
        and not hero.removed
        and hero.isAlive
        and hero:isAlive()
        and hero.team == "hero"
        and hero.unitType ~= "izzy"
        then
            local className = getHeroDevelopmentClass and getHeroDevelopmentClass(hero) or nil
            if className == "melee" or className == "tank" or className == "bleed" then
                return true
            end
        end
    end
    return false
end

function ZomoTarcza:update(dt,heroTargets,bricks,bottles,bigBerthas)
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
    self:updateShieldHitVisual(dt)

    local effectiveHeroTargets = self:getEffectiveHeroTargets(heroTargets)

    -- ZOMO TARCZA zachowuje sie jak Fence: kontaktowa tarcza zadaje obrazenia
    -- niezaleznie od tego, czy jednostka aktualnie maszeruje czy juz stoi.
    self:updateContactShieldDamage(dt,effectiveHeroTargets)

    -- Najpierw zdobywa linie. W taktyce KORYTARZ controller moze zmieniac
    -- docelowy X/Y, zeby otworzyc i ponownie zamknac przejscie.
    local targetX = self._zomoCorridorTargetX or self.lineX
    local targetY

    if self._zomoCorridorTargetY then
        targetY = self._zomoCorridorTargetY
    else
        targetY = self:getNaturalFormationY(effectiveHeroTargets)
    end

    ------------------------------------------------
    -- FENCE-LIKE ADVANCE DLA ZWYKLEGO ZOMO TARCZA
    ------------------------------------------------
    -- Jezeli ten tarczownik NIE jest aktualnie sterowany specjalna taktyka
    -- korytarza i zdobyl juz swoja bazowa linie, zachowuje sie jak Fence:
    -- brak MELEE/TANK/BLEED = caly front zdobywa teren w strone IZZY.
    -- Nie wybiera pojedynczego RANGED jako celu; kontaktowa tarcza sama
    -- zadaje 30 DMG i pushuje kazdego HERO stojacego na drodze.
    if self._zomoCorridorTargetX == nil
    and self.lineReached == true
    and not self:hasLivingFrontlineHero(effectiveHeroTargets)
    then
        local izzyX =
            (izzy and izzy.x)
            or (StageLayout and StageLayout.combatLeftX)
            or GAME_W*0.10
        targetX = izzyX + GAME_W*0.055
        self._zomoFenceLikeAdvance = true
    else
        self._zomoFenceLikeAdvance = false
    end

    local dx = targetX - (self.x or targetX)
    local dy = targetY - (self.y or targetY)

    local moved = false

    local xThreshold = GAME_W * 0.004
    local yThreshold = GAME_H * 0.010

    if math.abs(dx) > xThreshold then
        local step = math.min(math.abs(dx),self.moveSpeed*dt)
        self.x = self.x + ((dx < 0) and -step or step)
        moved = true
    else
        self.x = targetX
    end

    if math.abs(dy) > yThreshold then
        local ySpeed = self.moveSpeed * 0.72
        local stepY = math.min(math.abs(dy),ySpeed*dt)
        self.y = self.y + ((dy < 0) and -stepY or stepY)
        self.y = math.max(self.minY,math.min(self.maxY,self.y))
        moved = true
    else
        self.y = targetY
    end

    if moved then
        self.state = "walk"
        self.isMoving = true
        self:updateWalkAnimation(dt)
    else
        self.lineReached = true
        self.state = "idle"
        self.isMoving = false
        -- Stojac nie odpalamy animacji WALK ani stalego zapetlenia HIT.
        -- HIT_02 wlacza sie tylko przy faktycznym zadaniu obrazen.
        self.idleFrame = 1
    end

    self:pushHeroes(dt,effectiveHeroTargets)
end

function ZomoTarcza:getCurrentImage()
    if self.dead then return self.deadFrame end
    if self.isDragged then return self.dragFrame end
    if self.state == "attack" then
        return self.hitFrames[self.attackPhase or 1] or self.hitFrames[1]
    end
    if self.isMoving then return self.walkFrames[self.walkFrame] end

    if (self.shieldHitVisualTimer or 0) > 0 then
        return self.hitFrames[self.shieldHitFrame or 2] or self.hitFrames[2] or self.hitFrames[1]
    end

    return self.hitFrames[1] or self.idleFrames[1]
end

function ZomoTarcza:draw()
    if self.removed then return end
    local img = self:getCurrentImage()
    if not img then return end

    -- Ciemnoszare piksele sa rysowane POD jednostka.
    if self.shieldHitParticles and #self.shieldHitParticles > 0 then
        pushStyle()
        rectMode(CENTER)
        noStroke()

        for _,p in ipairs(self.shieldHitParticles) do
            local alpha = 255 * math.max(0,math.min(1,p.life/(p.maxLife or 0.3)))
            fill(p.gray or 64,p.gray or 64,p.gray or 64,alpha)
            rect(p.x,p.y,p.size or 4,p.size or 4)
        end

        popStyle()
    end

    pushMatrix()
    pushStyle()

    translate((self.x or 0) + (self.visualPushOffsetX or 0),self.y)
    scale(
        self.scale * (UNIT_VISUAL_SCALE or 2.20),
        self.scale * (UNIT_VISUAL_SCALE or 2.20)
    )

    tint(255,self.alpha)
    sprite(img,0,0)

    popStyle()
    popMatrix()
end
