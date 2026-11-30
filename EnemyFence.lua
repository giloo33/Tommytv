-- EnemyFence.lua | 2026-11-30
-- Hooligan Numer Jeden by Tomasz Ortyl
-- ETHAN ASSAULT SPREAD | runners split evenly over all shields (slot % shields), wider rows, keep lane after release
-- ENEMY FENCE COVER V1 | shield HP / formation push / SPARTAN counter

EnemyFence = EnemyFence or {}
enemyFenceDrops = enemyFenceDrops or {}

EnemyFence.MAX_HP = 200
EnemyFence.LINE_X = GAME_W * 0.535
EnemyFence.PUSH_RADIUS_X = GAME_W * 0.038
EnemyFence.PUSH_RADIUS_Y = GAME_H * 0.060
EnemyFence.CONTACT_RADIUS_X = EnemyFence.PUSH_RADIUS_X * 1.30
EnemyFence.CONTACT_RADIUS_Y = EnemyFence.PUSH_RADIUS_Y * 1.30
EnemyFence.PUSH_SPEED = GAME_W * 0.070
EnemyFence.MOVE_SPEED = GAME_W * 0.075
EnemyFence.DROP_LIFE = 1.0

-- Tarczownik nie jest juz tylko pasywna oslona. Podczas kontaktu z HERO
-- zadaje pojedynczy kontaktowy cios w tempie zblizonym do zwyklych ENEMY.
EnemyFence.CONTACT_DAMAGE = { 20, 34, 50 }
EnemyFence.ATTACK_COOLDOWN_MIN = 0.90
EnemyFence.ATTACK_COOLDOWN_MAX = 1.25

-- Balance belongs to a connected physical clash, not the whole arena.
-- FENCE > TANK: existing push. TANK >= FENCE: hold at contact.
-- Numerical advantage does not deal damage or auto-break a shield.
EnemyFence.FORCE_TANK_X_RADIUS = GAME_W * 0.105
EnemyFence.FORCE_TANK_Y_RADIUS = GAME_H * 0.135
EnemyFence.FORCE_PUSH_SPEED = GAME_W * 0.030
EnemyFence.FORCE_PUSH_MAX_OFFSET = GAME_W * 0.20

local function contactTank(hero)
    if not hero or hero.removed or hero.dead or hero._carriedByHeroBin
        or not hero.isAlive or not hero:isAlive() or hero.team ~= "hero" then return false end
    local cls = getHeroDevelopmentClass and getHeroDevelopmentClass(hero) or nil
    return cls == "tank"
end

local function contactFence(fence)
    return EnemyFence.isActive(fence) and not fence.dead and not fence.removed
        and not fence.isDragged and (not fence.isAlive or fence:isAlive())
end

local function touchingTank(fence,hero,fx)
    if not contactFence(fence) or not contactTank(hero) then return false end
    fx=fx or fence.x or 0
    local hx=hero.x or 0
    return math.abs((hero.y or 0)-(fence.y or 0))<=EnemyFence.CONTACT_RADIUS_Y
        and hx<=fx+GAME_W*0.024
        and hx>=fx-EnemyFence.CONTACT_RADIUS_X-0.001
end

function EnemyFence.getForceBalance(anchor,heroList,anchorX)
    local tankSet,fenceSet={},{}
    local queue={}
    local function addFence(fence)
        if contactFence(fence) and not fenceSet[fence] then
            fenceSet[fence]=true
            queue[#queue+1]=fence
        end
    end
    heroList=heroList or heroes or {}
    if anchor then
        addFence(anchor)
    else
        -- Compatibility for callers asking for the total engaged front.
        -- Unengaged carriers are excluded even without an anchor.
        for _,fence in ipairs(enemies or {}) do
            for _,hero in ipairs(heroList) do
                if touchingTank(fence,hero) then addFence(fence);break end
            end
        end
    end
    local index=1
    while queue[index] do
        local fence=queue[index];index=index+1
        local fx=(fence==anchor and anchorX) or fence.x
        for _,hero in ipairs(heroList) do
            if not tankSet[hero] and touchingTank(fence,hero,fx) then
                tankSet[hero]=true
                -- A shared tank joins nearby fences into the same clash.
                -- Separate lanes and remote groups never reinforce it.
                for _,other in ipairs(enemies or {}) do
                    local ox=(other==anchor and anchorX) or other.x
                    if touchingTank(other,hero,ox) then addFence(other) end
                end
            end
        end
    end
    local tankCount,fenceCount=0,0
    for _ in pairs(tankSet) do tankCount=tankCount+1 end
    for _ in pairs(fenceSet) do fenceCount=fenceCount+1 end
    return tankCount,fenceCount
end

local function currentFenceTier()
    local tier = tonumber(activeMapBattleTier) or 1
    return math.max(1,math.min(3,tier))
end

function EnemyFence.maxHPForTier(tier)
    tier = math.max(1,math.min(3,tonumber(tier) or 1))
    if tier == 2 then
        return math.floor(EnemyFence.MAX_HP * 1.25 + 0.5)
    elseif tier == 3 then
        return math.floor(EnemyFence.MAX_HP * 1.50 + 0.5)
    end
    return EnemyFence.MAX_HP
end

local function fenceAsset()
    if not asset then return nil end
    return asset.Fence_Cover or asset.fence_cover
end

EnemyFence.HIT_SOUND_COOLDOWN = 0.12
EnemyFence._lastHitSoundTime = EnemyFence._lastHitSoundTime or -999

local function randomFenceHitSound()
    local now = ElapsedTime or 0
    if now - (EnemyFence._lastHitSoundTime or -999) < EnemyFence.HIT_SOUND_COOLDOWN then return end
    if playRandomGateHitSound and playRandomGateHitSound() then
        EnemyFence._lastHitSoundTime = now
    end
end

function EnemyFence.attach(enemy,slotIndex,slotCount)
    if not enemy then return false end
    if enemy.unitType ~= "ethan" and enemy.unitType ~= "szczur" then return false end

    enemy._fenceActive = true
    local fenceMaxHP = EnemyFence.maxHPForTier(currentFenceTier())
    enemy._fenceHP = fenceMaxHP
    enemy._fenceMaxHP = fenceMaxHP
    enemy._fenceSlotIndex = slotIndex or 1
    enemy._fenceSlotCount = slotCount or 1
    enemy._fenceLineX = EnemyFence.LINE_X + math.random(-10,10)
    -- Bazowa linia, do ktorej Fence ZAWSZE najpierw dochodzi po spawnie.
    -- Dopiero po jej osiagnieciu uruchamia sie logika HOLD/ADVANCE.
    enemy._fenceBaseLineX = enemy._fenceLineX
    enemy._fenceReachedBaseLine = false

    -- Nie budujemy juz sztywnej formacji po osi Y. Tarczownik zachowuje
    -- wysokosc, na ktorej wszedl na arene; to usuwa dryf calego muru w gore.
    -- Sloty zostaja tylko jako metadane grupy / do ewentualnego debugowania.
    local minY = StageLayout and StageLayout.moveMinY or 0
    local maxY = StageLayout and StageLayout.moveMaxY or GAME_H
    local spawnY = tonumber(enemy.y) or GAME_H * 0.50
    enemy._fenceLineY = math.max(minY,math.min(maxY,spawnY))
    enemy._fenceAttackTimer = 0.35 + math.random() * 0.45
    enemy._fenceForceOffset = 0

    enemy.target = nil
    return true
end

function EnemyFence.isActive(enemy)
    return enemy and enemy._fenceActive == true and (enemy._fenceHP or 0) > 0
end

function EnemyFence.breakShield(enemy,reason)
    -- absorbDamage can call this after reducing shield HP to exactly zero.
    if not enemy or enemy._fenceActive ~= true then return false end

    table.insert(enemyFenceDrops,{
        x = enemy.x or 0,
        y = enemy.y or 0,
        timer = EnemyFence.DROP_LIFE,
        life = EnemyFence.DROP_LIFE,
        scale = (enemy.scale or 1.50) * (UNIT_VISUAL_SCALE or 2.20),
        angle = (reason == "janky_drag") and 90 or (78 + math.random(-10,10)),
        facing = enemy.facing or 1
    })

    enemy._fenceActive = false
    enemy._fenceHP = 0
    enemy._fenceBrokenBy = reason or "damage"
    enemy._fenceLineX = nil
    enemy._fenceBaseLineX = nil
    enemy._fenceReachedBaseLine = nil
    enemy._fenceLineY = nil
    enemy._fenceSlotIndex = nil
    enemy._fenceSlotCount = nil
    enemy._fenceAttackTimer = nil
    enemy._fenceForceOffset = nil
    enemy.target = nil
    enemy.state = "idle"
    enemy.isMoving = false
    return true
end

function EnemyFence.breakAll(reason)
    local broken = 0
    for _,enemy in ipairs(enemies or {}) do
        if EnemyFence.isActive(enemy) then
            if EnemyFence.breakShield(enemy,reason or "spartan") then
                broken = broken + 1
            end
        end
    end
    return broken
end

function EnemyFence.absorbDamage(enemy,amount,hitData)
    if not EnemyFence.isActive(enemy) then return false end

    local shieldDamage = math.max(0,tonumber(amount) or 0)
    local source = hitData and hitData.source or nil
    local heroClass = getHeroDevelopmentClass and getHeroDevelopmentClass(source) or nil

    -- CLASS ROLE: BLEED BYPASS.
    -- Wariat/Krakowiak nie zuzywaja swojego trafienia na Fence_Cover:
    -- hit przechodzi bezposrednio do HP nosiciela tarczy.
    if heroClass == "bleed" then
        return false
    end
    if heroClass == "tank" then
        -- Sasha ma mocniejszy bonus kontra aktywna tarcze FENCE.
        -- 25 bazowego DMG * 4 = 100,
        -- czyli Tier I (200 HP) schodzi w 2 trafienia.
        local isSasha = source and source.unitType == "sasha"

        if isSasha then
            shieldDamage = shieldDamage * 4
        else
            shieldDamage = shieldDamage * 2
        end
    end
    shieldDamage = math.max(1,math.floor(shieldDamage + 0.5))

    enemy._fenceHP = math.max(0,(enemy._fenceHP or EnemyFence.MAX_HP)-shieldDamage)

    if groundBlood and groundBlood.triggerFenceHitParticles then
        local hitX = (enemy.x or 0) - GAME_W * 0.012
        local hitY = (enemy.y or 0) + GAME_H * 0.010
        groundBlood:triggerFenceHitParticles(hitX,hitY)
    end
    randomFenceHitSound()

    if enemy._fenceHP <= 0 then
        EnemyFence.breakShield(enemy,"damage")
    end

    -- Caly hit zuzywa sie na oslonie. Nie ma spilloveru do HP wlasciciela.
    return true,shieldDamage
end

function EnemyFence.updateCarrier(enemy,dt,heroTargets)
    if not EnemyFence.isActive(enemy) then return false end
    if enemy.dead or enemy.removed then return false end

    enemy.target = nil

    -- Recalculate the local physical clash every frame, including losses.
    -- FENCE > TANK  -> Fence dzialaja jak dawniej i normalnie spychaja wszystkich HERO,
    -- FENCE = TANK  -> mur stoi; Fence nie spycha i nie przechodzi przez TANK-i,
    -- TANK > FENCE  -> hold at contact; shields still require damage.
    local tankForce,fenceForce = EnemyFence.getForceBalance(enemy,heroTargets)
    local forceState = "fence_advantage"
    if fenceForce > 0 and tankForce == fenceForce then
        forceState = "stalemate"
    elseif fenceForce > 0 and tankForce > fenceForce then
        forceState = "tank_advantage"
    end

    local targetX = enemy._fenceLineX or EnemyFence.LINE_X
    local targetY = enemy._bullCleanV2TargetY or enemy._fenceLineY or (enemy.y or GAME_H*0.50)
    local ex = enemy.x or targetX
    local ey = enemy.y or targetY

    -- BULL_COVER ma pierwszenstwo nad zwyklym FENCE ADVANCE.
    -- Dopoki klin nie wypusci eskorty, Fence trzyma sie ZA Bykami i nie
    -- probuje samodzielnie zdobywac swojej standardowej linii srodkowej.
    local bullCoverTargetX = nil
    if BullTactic and BullTactic.getFenceTargetX then
        bullCoverTargetX = BullTactic.getFenceTargetX(enemy)
    end

    ------------------------------------------------
    -- FENCE ADVANCE SAFETY
    --
    -- Gdy na arenie nie ma zadnego zywego frontlinera gracza
    -- (MELEE / TANK / BLEED), aktywny Fence nie stoi bezuzytecznie
    -- na starej linii. Cala linia zdobywa teren w lewo, az pod strefe Izzy.
    --
    -- Gdy pojawi sie choc jeden frontliner, Fence NIE COFA sie do starej
    -- pozycji. Zamraza aktualna pozycje jako nowa linie HOLD. Jesli ostatni
    -- frontliner zginie, natarcie jest kontynuowane od tego miejsca.
    ------------------------------------------------
    local hasLivingFrontliner = false
    for _,hero in ipairs(heroTargets or heroes or {}) do
        if hero and not hero.removed and hero.isAlive and hero:isAlive() and hero.team == "hero" then
            local cls = getHeroDevelopmentClass and getHeroDevelopmentClass(hero) or nil
            if cls == "melee" or cls == "tank" or cls == "bleed" then
                hasLivingFrontliner = true
                break
            end
        end
    end

    local baseLineX = enemy._fenceBaseLineX or EnemyFence.LINE_X

    if bullCoverTargetX then
        targetX = bullCoverTargetX
        enemy._fenceLineX = bullCoverTargetX
        enemy._fenceAdvanceMode = false
    else

    -- ETAP 1: najpierw tarczownik MUSI dojsc do swojej bazowej linii frontu.
    -- Obecnosc MELEE/TANK/BLEED na arenie nie moze zatrzymac go przy bramie.
    -- Wszystkie zasady kontaktu, pushu i przewagi TANK vs FENCE nadal dzialaja
    -- podczas tego marszu.
    if not enemy._fenceReachedBaseLine then
        targetX = baseLineX
        enemy._fenceLineX = baseLineX
        enemy._fenceAdvanceMode = false

        -- Fence spawnuje sie po prawej i idzie w lewo. Tolerancja zapobiega
        -- oscylowaniu wokol linii po malych knockbackach / krokach animacji.
        if ex <= baseLineX + 4 then
            enemy._fenceReachedBaseLine = true
        end
    end

    -- ETAP 2: dopiero po dojsciu do bazowej linii uruchamiamy HOLD/ADVANCE.
    if enemy._fenceReachedBaseLine then
        if hasLivingFrontliner then
            -- HOLD CURRENT LINE: nigdy nie cofamy sie do bazowego LINE_X.
            enemy._fenceLineX = ex
            targetX = ex
            enemy._fenceAdvanceMode = false
        else
            -- ADVANCE: brak MELEE/TANK/BLEED = zdobywamy teren az pod Izzy.
            local izzyX = (izzy and izzy.x) or (StageLayout and StageLayout.combatLeftX) or GAME_W*0.10
            local minAdvanceX = izzyX + GAME_W*0.065
            enemy._fenceLineX = minAdvanceX
            targetX = minAdvanceX
            enemy._fenceAdvanceMode = true
        end
    end

    end -- bullCoverTargetX / zwykla logika FENCE

    local dx = targetX-ex

    local moved = false

    -- Przy remisie lub przewadze TANK-ow Fence nie moze fizycznie przejsc
    -- przez stojacy przed nim TANK. Przy przewadze Fence wszystko dziala jak dawniej.
    local tankBlocksForwardMove = false
    if forceState ~= "fence_advantage" then
        for _,hero in ipairs(heroTargets or heroes or {}) do
            if hero and not hero.removed and hero.isAlive and hero:isAlive() and hero.team == "hero" then
                local cls = getHeroDevelopmentClass and getHeroDevelopmentClass(hero) or nil
                if cls == "tank" then
                    if touchingTank(enemy,hero) then
                        tankBlocksForwardMove = true
                        break
                    end
                end
            end
        end
    end

    -- Ruch tarczownika jest przede wszystkim poziomy. Jezeli jego normalny
    -- ruch prowadzi w lewo, a lokalny TANK trzyma linie, Fence zatrzymuje sie
    -- na kontakcie zamiast wchodzic w sprite i przechodzic na druga strone.
    if math.abs(dx) > 4 then
        local movingForwardIntoHeroes = dx < 0
        if not (movingForwardIntoHeroes and tankBlocksForwardMove) then
            local xStep = math.min(math.abs(dx),EnemyFence.MOVE_SPEED*dt)
            local nextX=ex+((dx<0) and -xStep or xStep)
            if movingForwardIntoHeroes then
                -- Stop at the first physical contact, including a long frame
                -- that would otherwise step through the contact boundary.
                for _,hero in ipairs(heroTargets or heroes or {}) do
                    if contactTank(hero)
                        and math.abs((hero.y or 0)-ey)<=EnemyFence.CONTACT_RADIUS_Y then
                        local contactX=(hero.x or 0)+EnemyFence.CONTACT_RADIUS_X
                        if ex>contactX and nextX<=contactX then
                            local tanks,fences=EnemyFence.getForceBalance(enemy,heroTargets,contactX)
                            if tanks>=fences then nextX=contactX end
                        end
                    end
                end
            end
            enemy.x=nextX
            moved=math.abs(nextX-ex)>0.001
        end
    end

    -- Contact may have begun during this movement. Do not apply a single
    -- frame of push using the stale pre-contact balance.
    tankForce,fenceForce=EnemyFence.getForceBalance(enemy,heroTargets)
    forceState="fence_advantage"
    if tankForce>0 and tankForce>=fenceForce then
        forceState=(tankForce==fenceForce) and "stalemate" or "tank_advantage"
    end

    -- Y jest praktycznie zamrozone. Korygujemy tylko duzy przypadkowy drift
    -- (np. po knockbacku) i bardzo wolno: max ok. 12 px/s, z martwa strefa 8 px.
    local dy = targetY-ey
    if math.abs(dy) > 8 then
        local ySpeed = (enemy._bullCleanV2 or enemy._pavelCoverFence or enemy._ethanAssaultFence) and GAME_H*0.16 or 12
        local yStep = math.min(math.abs(dy),ySpeed*dt)
        enemy.y = ey + ((dy < 0) and -yStep or yStep)
        moved = true
    end

    if enemy._ethanAssaultGroup then
        EnemyFence.checkEthanAssault(enemy._ethanAssaultGroup,heroTargets)
    end

    -- Fizyczny nacisk tarczy + kontaktowy damage. Push nadal dotyczy wszystkich
    -- HERO w kontakcie, ale pojedynczy atak Fence trafia tylko jeden cel, zeby
    -- osiem tarczownikow nie zamienialo kazdego ticka w globalne AoE.
    local contactTarget = nil
    local contactDist = math.huge
    for _,hero in ipairs(heroTargets or heroes or {}) do
        if hero and not hero.removed and hero.isAlive and hero:isAlive() and hero.team == "hero" then
            local hx = hero.x or 0
            local hy = hero.y or 0
            local ex2 = enemy.x or 0
            local ey2 = enemy.y or 0
            local heroClass = getHeroDevelopmentClass and getHeroDevelopmentClass(hero) or nil
            if heroClass ~= "bleed"
            and not hero._bleedBreakthroughActive
            and math.abs(hy-ey2) <= EnemyFence.CONTACT_RADIUS_Y
            and hx <= ex2 + GAME_W*0.024
            and hx >= ex2 - EnemyFence.CONTACT_RADIUS_X
            then
                local minX = StageLayout and StageLayout.combatLeftX or GAME_W*0.08

                -- TAKTYKA SILY:
                -- tylko przewaga Fence pozwala na normalny push.
                -- Przy remisie albo przewadze TANK-ow caly front przestaje spychac.
                local fenceMayPush =
                    (forceState == "fence_advantage")
                    and hero._tacticalSpartanFormation ~= true
                    and hero._tacticalWallFormation ~= true
                if fenceMayPush then
                    hero.x = math.max(minX,hx-EnemyFence.PUSH_SPEED*dt)
                end
                local d = math.abs(hx-ex2) + math.abs(hy-ey2)*0.35
                if d < contactDist then
                    contactDist = d
                    contactTarget = hero
                end
            end
        end
    end

    enemy._fenceAttackTimer = math.max(0,(enemy._fenceAttackTimer or 0)-dt)
    if contactTarget and enemy._fenceAttackTimer <= 0 then
        local tier = currentFenceTier()
        local damage = EnemyFence.CONTACT_DAMAGE[tier] or EnemyFence.CONTACT_DAMAGE[1]
        -- Fence contact bypasses CombatSystem, so apply the same boss curve here once.
        if getBoloMinionDamageMultiplier then
            damage=math.floor(damage*getBoloMinionDamageMultiplier(contactTarget,{source=enemy,type='melee'})+.5)
        end
        local hpBefore = contactTarget.hp or 0
        if contactTarget.takeDamage then
            contactTarget:takeDamage(damage,{
                type = "melee",
                source = enemy,
                fenceContact = true
            })
        end
        local hpAfter = contactTarget.hp or hpBefore
        local actualDamage = math.max(0,hpBefore-hpAfter)

        -- Ten sam feedback co przy pozostalych trafieniach ENEMY -> HERO:
        -- niebieski uciekajacy damage text (styl damageHero).
        if combatText and actualDamage > 0 then
            local shownDamage = math.floor(actualDamage + 0.5)
            combatText:add(
                contactTarget.x or 0,
                (contactTarget.y or 0) + GAME_H * 0.06,
                "-" .. tostring(shownDamage),
                "damageHero"
            )
        end

        if gameAudioCombatImpact and actualDamage > 0 then
            gameAudioCombatImpact(contactTarget,{
                type = "melee",
                source = enemy,
                fenceContact = true
            },actualDamage)
        end
        local span = math.max(0,EnemyFence.ATTACK_COOLDOWN_MAX-EnemyFence.ATTACK_COOLDOWN_MIN)
        enemy._fenceAttackTimer = EnemyFence.ATTACK_COOLDOWN_MIN + math.random()*span
    end

    enemy.isMoving = moved
    if moved then
        enemy.state = "walk"
        if enemy.updateWalkAnimation then enemy:updateWalkAnimation(dt) end
    else
        enemy.state = "idle"
        if enemy.updateIdleAnimation then enemy:updateIdleAnimation(dt) end
    end
    -- Fence movement bypasses the carrier's normal update.
    if enemy.updateBloodBursts then enemy:updateBloodBursts(dt) end
    return true
end

function EnemyFence.reset()
    enemyFenceDrops = {}
end

function EnemyFence.update(dt)
    for i=#enemyFenceDrops,1,-1 do
        local d=enemyFenceDrops[i]
        d.timer=(d.timer or 0)-dt
        if d.timer<=0 then table.remove(enemyFenceDrops,i) end
    end
end

function EnemyFence.drawDropObjects()
    local img=fenceAsset()
    if not img then return end
    for _,d in ipairs(enemyFenceDrops or {}) do
        local alpha=255
        if (d.timer or 0)<0.30 then alpha=math.floor(255*math.max(0,(d.timer or 0)/0.30)) end
        pushMatrix(); pushStyle()
        translate(d.x,d.y-GAME_H*0.010)
        rotate(d.angle or 90)
        scale((d.scale or 3.30)*(d.facing or 1),d.scale or 3.30)
        tint(255,alpha)
        sprite(img,0,0)
        popStyle(); popMatrix()
    end
end

function EnemyFence.drawOverlay(enemy)
    if not EnemyFence.isActive(enemy) then return end
    local img=fenceAsset()
    if not img then return end

    local s=(enemy.scale or 1.50)*(UNIT_VISUAL_SCALE or 2.20)
    local facing=enemy.facing or 1
    -- Ethan ma asset bazowo zwrocony w lewo i nie jest flipowany w swoim draw().
    if enemy.unitType == "ethan" then facing=1 end

    pushMatrix(); pushStyle()
    translate(enemy.x or 0,enemy.y or 0)
    scale(s*facing,s)
    tint(255,enemy.alpha or 255)
    sprite(img,0,0)
    popStyle(); popMatrix()
end

-- Globalne wrappery, zeby Main/CombatSystem nie musialy znac tabeli EnemyFence.
function attachEnemyFence(enemy,slotIndex,slotCount) return EnemyFence.attach(enemy,slotIndex,slotCount) end
function isEnemyFenceActive(enemy) return EnemyFence.isActive(enemy) end
function enemyFenceAbsorbDamage(enemy,amount,hitData) return EnemyFence.absorbDamage(enemy,amount,hitData) end
function updateEnemyFenceCarrier(enemy,dt,heroTargets) return EnemyFence.updateCarrier(enemy,dt,heroTargets) end
function updateEnemyFenceSystem(dt) return EnemyFence.update(dt) end

-- S_RUN: fixed local cover, maximum two Pavels per shield. No reassignment.
EnemyFence.PAVEL_COVER_GAP = GAME_W * 0.024
EnemyFence.PAVEL_COVER_MAX_X = GAME_W * 0.070
EnemyFence.PAVEL_COVER_MAX_Y = GAME_H * 0.040

local function coverAlive(unit)
    return unit and not unit.removed and unit.isAlive and unit:isAlive()
end

function EnemyFence.registerPavelCover(enemy, group, kind)
    group.pavelCoverFences = group.pavelCoverFences or {}
    if kind == 'fence' then
        local refs = group.pavelCoverFences
        refs[#refs+1] = enemy
        group.pavelCoverLastFence=enemy
        enemy._pavelCoverAssigned=0
        enemy._pavelCoverFence = true
        local low = StageLayout.moveMinY + GAME_H*0.010
        local high = StageLayout.moveMaxY - GAME_H*0.010
        local count = math.max(1, group.pavelCoverFenceCount or 1)
        local t = count == 1 and 0.5 or (#refs-1)/(count-1)
        enemy._fenceLineY = low+(high-low)*t
    elseif kind == 'pavel' or kind == 'fence_pavel' then
        group.pavelCoverPavelsSpawned = (group.pavelCoverPavelsSpawned or 0)+1
        local shield = group.pavelCoverLastFence
        if shield and (shield._pavelCoverAssigned or 0)<2 then
            shield._pavelCoverAssigned=(shield._pavelCoverAssigned or 0)+1
            enemy._pavelCoverShield = shield
            enemy._pavelCoverSlot = shield._pavelCoverAssigned
        end
    end
end

function EnemyFence.getPavelCoverAnchor(pavel)
    local shield = pavel and pavel._pavelCoverShield
    if not coverAlive(pavel) or not coverAlive(shield)
        or not EnemyFence.isActive(shield)
        or pavel.isDragged or shield.isDragged
        or pavel._carriedByHeroBin or shield._carriedByHeroBin then return nil end
    return shield
end

-- Formation positioning and generic teammate separation must not move the
-- same unit in opposite directions every frame. Released units are ordinary.
function EnemyFence.isPavelCoverPositionControlled(unit)
    if not coverAlive(unit) or unit.isDragged or unit._carriedByHeroBin then return false end
    if unit._pavelCoverFence and EnemyFence.isActive(unit) then return true end
    return EnemyFence.getPavelCoverAnchor(unit) ~= nil
end

function EnemyFence.getPavelCoverShield(pavel, source)
    local shield = EnemyFence.getPavelCoverAnchor(pavel)
    if not shield then return nil end
    local dx = (pavel.x or 0)-(shield.x or 0)
    if dx < 0 or dx > EnemyFence.PAVEL_COVER_MAX_X
        or math.abs((pavel.y or 0)-(shield.y or 0)) > EnemyFence.PAVEL_COVER_MAX_Y then return nil end
    -- An attacker who got behind the shield bypasses this frontal cover.
    if source and source.x and source.x > (shield.x or 0)+GAME_W*0.012 then return nil end
    return shield
end

function EnemyFence.followCoveredPavel(pavel, dt)
    local shield = EnemyFence.getPavelCoverAnchor(pavel)
    if not shield then return false end
    local tx = shield.x+EnemyFence.PAVEL_COVER_GAP
    local ty = shield.y+((pavel._pavelCoverSlot == 2) and 1 or -1)*GAME_H*0.010
    local step = EnemyFence.MOVE_SPEED*(dt or 0)
    local dx,dy = tx-pavel.x,ty-pavel.y
    local oldX,oldY=pavel.x,pavel.y
    pavel.x = pavel.x+math.max(-step,math.min(step,dx))
    pavel.y = StageLayout.clampMoveY(pavel.y+math.max(-step,math.min(step,dy)))
    -- Only real movement changes walk/idle; subpixel settling is not walking.
    pavel.isMoving = math.abs(pavel.x-oldX)>0.5 or math.abs(pavel.y-oldY)>0.5
    if pavel.state ~= 'throw' and pavel.state ~= 'punch' then
        pavel.state = pavel.isMoving and 'walk' or 'idle'
        if pavel.isMoving and pavel.updateWalkAnimation then pavel:updateWalkAnimation(dt) end
    end
    if shield.stageEntryComplete ~= false and pavel.x <= StageLayout.combatRightX then
        if pavel.stageEntryComplete == false then pavel.combatEntryGrace=0.25 end
        pavel.stageEntryComplete=true
        pavel.entryComplete=true
    end
    return true
end

function EnemyFence.syncPavelCoverPositions()
    for _,pavel in ipairs(enemies or {}) do
        local shield=EnemyFence.getPavelCoverAnchor(pavel)
        if shield then
            -- Safety after separation/push: rear rank never crosses its shield.
            pavel.x=math.max(pavel.x,shield.x+EnemyFence.PAVEL_COVER_GAP)
        end
    end
end

function EnemyFence.pavelCoverVisualTarget(target, source)
    return EnemyFence.getPavelCoverShield(target,source) or target
end

function EnemyFence.pavelCoverAimPoint(list, x, y, source)
    if not source or source.team ~= 'hero' then return x,y end
    local nearest,distance=nil,math.huge
    for _,enemy in ipairs(list or {}) do
        if coverAlive(enemy) then
            local d=(enemy.x-x)^2+(enemy.y-y)^2
            if d<distance then nearest,distance=enemy,d end
        end
    end
    if nearest and distance <= (GAME_W*0.075)^2 then
        local shield=EnemyFence.getPavelCoverShield(nearest,source)
        if shield then return shield.x,shield.y end
    end
    return x,y
end

function EnemyFence.snapshotPavelCoverBlast(list, source)
    local context={shields={},cover={},hit={}}
    for _,enemy in ipairs(list or {}) do
        if coverAlive(enemy) then
            if enemy._pavelCoverFence and EnemyFence.isActive(enemy) then context.shields[enemy]=true end
            local shield=EnemyFence.getPavelCoverShield(enemy,source)
            if shield then
                context.cover[enemy]=shield
                context.shields[shield]=true
            end
        end
    end
    return context
end

local function coverShieldHit(system, shield, amount, data, context)
    if context and context.hit[shield] then return end
    if context then context.hit[shield]=true end
    if not EnemyFence.isActive(shield) then return end
    local absorbed,shown=EnemyFence.absorbDamage(shield,amount,data)
    if absorbed and system.combatText then
        system.combatText:add(shield.x,shield.y+GAME_H*0.06,
            '-'..tostring(math.floor((shown or amount)+0.5)),'damageEnemy')
    end
end

-- Runs AFTER normal damage upgrades exactly once. A blast snapshot prevents
-- target order or a breaking shield from changing protection within one blast.
function EnemyFence.resolvePavelCoverHit(system, target, amount, data)
    local source=data.source
    local ranged=data.type=='brick' or data.type=='bottle' or data.type=='aoe'
    if not ranged or not source or (source.team~='hero' and source.team~='hero_effect') then
        return amount,data,false
    end
    local context=data.pavelCoverBlast
    if context and context.shields[target] then
        coverShieldHit(system,target,amount,data,context)
        return 0,data,true
    end
    local shield=context and context.cover[target]
        or (not context and EnemyFence.getPavelCoverShield(target,source))
    if not shield then return amount,data,false end
    coverShieldHit(system,shield,amount,data,context)
    local copy={}
    for k,v in pairs(data) do copy[k]=v end
    copy.bleed=nil
    copy.bleedDamage=nil
    copy.bleedDuration=nil
    copy.bleedInterval=nil
    copy.stun=nil
    copy.noOverkill=true
    copy.pavelCoverShrapnel=true
    if data.type == 'brick' or data.type == 'bottle' then
        copy.shrapnelPercent=math.random(35,60)
    else
        copy.shrapnelPercent=math.random(20,50)
    end
    copy.type='cover_shrapnel'
    amount=math.max(0,math.floor(amount*copy.shrapnelPercent/100+0.5))
    copy.amount=amount
    return amount,copy,false
end
function drawEnemyFenceOverlay(enemy) return EnemyFence.drawOverlay(enemy) end
function drawEnemyFenceDrops() return EnemyFence.drawDropObjects() end
function breakEnemyFence(enemy,reason) return EnemyFence.breakShield(enemy,reason) end
function breakAllEnemyFences(reason) return EnemyFence.breakAll(reason) end
function resetEnemyFenceSystem() return EnemyFence.reset() end

-- BREAKTHROUGH: movement coordination only; no shared shield damage immunity.
local function assaultAlive(unit)
    return unit and not unit.removed and not unit.isDragged and not unit._carriedByHeroBin
        and unit.isAlive and unit:isAlive()
end

function EnemyFence.releaseEthanAssault(group,reason)
    if not group or group.ethanAssaultReleased then return end
    group.ethanAssaultReleased=true
    group.ethanAssaultReleaseReason=reason
    for _,unit in ipairs(group.ethanAssaultRunners or {}) do
        if assaultAlive(unit) then
            unit.target=nil
            unit.state='idle'
            unit.isMoving=false
            -- Po zwolnieniu Ethan trzyma swoj pas (Ethan:getMovementTargetPoint).
            unit._fanLaneY=unit.y
        end
    end
end

function EnemyFence.registerEthanAssault(unit,group,kind)
    if kind~='fence' and kind~='ethan' then return end
    group.ethanAssaultFences=group.ethanAssaultFences or {}
    group.ethanAssaultRunners=group.ethanAssaultRunners or {}
    if not group.ethanAssaultExpectedFences then
        local count=0
        for _,k in ipairs(group.kinds or {}) do if k=='fence' then count=count+1 end end
        group.ethanAssaultExpectedFences=count
    end
    unit._ethanAssaultGroup=group
    if kind=='fence' then
        group.ethanAssaultFences[#group.ethanAssaultFences+1]=unit
        unit._ethanAssaultFence=true
        local n=math.max(1,group.ethanAssaultExpectedFences)
        local slot=#group.ethanAssaultFences
        local low=StageLayout.moveMinY+GAME_H*.015
        local high=StageLayout.moveMaxY-GAME_H*.015
        unit._fenceLineY=low+(high-low)*(n==1 and .5 or (slot-1)/(n-1))
    else
        local slot=#group.ethanAssaultRunners+1
        group.ethanAssaultRunners[slot]=unit
        unit._ethanAssaultSlot=slot
        unit._ethanAssaultAnchor=group.ethanAssaultFences[((slot-1)%math.max(1,#group.ethanAssaultFences))+1]
        unit.target=nil
    end
end

function EnemyFence.isEthanAssaultHeld(unit)
    local g=unit and unit._ethanAssaultGroup
    return g and not g.ethanAssaultReleased and not unit._ethanAssaultFence and assaultAlive(unit)
end

function EnemyFence.checkEthanAssault(group,heroTargets)
    if not group or group.ethanAssaultReleased then return end
    local contactHeroes={}
    local seen={}
    local function add(hero)
        if hero and not seen[hero] then seen[hero]=true;contactHeroes[#contactHeroes+1]=hero end
    end
    for _,hero in ipairs(heroes or {}) do add(hero) end
    for _,hero in ipairs(heroTargets or {}) do add(hero) end
    add(izzy)
    local count=0
    for _,fence in ipairs(group.ethanAssaultFences or {}) do
        if assaultAlive(fence) and EnemyFence.isActive(fence) then
            count=count+1
            if fence.stageEntryComplete~=false then
                for _,hero in ipairs(contactHeroes) do
                    if assaultAlive(hero) and hero.team=='hero'
                        and math.abs(hero.y-fence.y)<=EnemyFence.CONTACT_RADIUS_Y
                        and hero.x<=fence.x+GAME_W*.024
                        and hero.x>=fence.x-EnemyFence.CONTACT_RADIUS_X then
                        EnemyFence.releaseEthanAssault(group,'hero_contact')
                        return
                    end
                end
                -- No enemy ahead: do not wait forever at the normal hold line.
                if fence.x<=(fence._fenceBaseLineX or EnemyFence.LINE_X)+4 then
                    EnemyFence.releaseEthanAssault(group,'line_reached')
                    return
                end
            end
        end
    end
    if count==0 and #(group.ethanAssaultFences or {})>=(group.ethanAssaultExpectedFences or 0) then
        EnemyFence.releaseEthanAssault(group,'shields_lost')
    end
end

-- Biegacz trzyma sie tarczy nr (slot % liczba tarcz). Gdy jego tarcza padnie
-- albo jeszcze nie weszla, bierze najblizsza kolejna zywa - nie zawsze pierwsza,
-- bo wtedy caly szturm ustawial sie gesiego za jedna tarcza ("waz").
local function assaultAnchor(unit)
    local g=unit._ethanAssaultGroup
    local f=unit._ethanAssaultAnchor
    local fences=g.ethanAssaultFences or {}
    local n=math.max(1,g.ethanAssaultExpectedFences or #fences,#fences)
    local want=((unit._ethanAssaultSlot or 1)-1)%n+1
    local preferred=fences[want]
    if preferred and preferred~=f and assaultAlive(preferred) and EnemyFence.isActive(preferred) then
        unit._ethanAssaultAnchor=preferred
        return preferred
    end
    if assaultAlive(f) and EnemyFence.isActive(f) then return f end
    for step=0,#fences-1 do
        local other=fences[(want-1+step)%math.max(1,#fences)+1]
        if assaultAlive(other) and EnemyFence.isActive(other) then
            unit._ethanAssaultAnchor=other
            return other
        end
    end
end

local function assaultPosition(unit,fence)
    local group=unit._ethanAssaultGroup
    local n=math.max(1,group.ethanAssaultExpectedFences or 1)
    local slot=unit._ethanAssaultSlot or 1
    local row=math.floor((slot-1)/n)
    local gap=GAME_W*(.035+math.floor(row/2)*.018)
    -- Za tarcza dwa rzedy obok siebie (gora/dol), dopiero potem kolejne glebiej.
    local y=fence.y+((row%2==0) and -1 or 1)*GAME_H*.028
    return fence.x+gap,StageLayout.clampMoveY(y),gap
end

function EnemyFence.followAssaultEthan(unit,dt,heroTargets)
    if not EnemyFence.isEthanAssaultHeld(unit) then return false end
    local group=unit._ethanAssaultGroup
    EnemyFence.checkEthanAssault(group,heroTargets)
    if group.ethanAssaultReleased then return false end
    local fence=assaultAnchor(unit)
    unit.target=nil
    if not fence then unit.state='idle';unit.isMoving=false;return true end
    local tx,ty,gap=assaultPosition(unit,fence)
    local ox,oy=unit.x,unit.y
    local step=EnemyFence.MOVE_SPEED*(dt or 0)
    unit.x=math.max(fence.x+gap,unit.x+math.max(-step,math.min(step,tx-unit.x)))
    unit.y=StageLayout.clampMoveY(unit.y+math.max(-step,math.min(step,ty-unit.y)))
    unit.isMoving=math.abs(unit.x-ox)+math.abs(unit.y-oy)>.01
    unit.state=unit.isMoving and 'walk' or 'idle'
    if unit.isMoving and unit.updateWalkAnimation then unit:updateWalkAnimation(dt)
    elseif unit.updateIdleAnimation then unit:updateIdleAnimation(dt) end
    if unit.x<=StageLayout.combatRightX then
        if unit.stageEntryComplete==false then unit.combatEntryGrace=.25 end
        unit.stageEntryComplete=true
    end
    if unit.updateBloodBursts then unit:updateBloodBursts(dt) end
    return true
end

function EnemyFence.syncEthanAssaultPositions()
    for _,unit in ipairs(enemies or {}) do
        if EnemyFence.isEthanAssaultHeld(unit) then
            local fence=assaultAnchor(unit)
            if fence then
                local _,_,gap=assaultPosition(unit,fence)
                unit.x=math.max(unit.x,fence.x+gap)
            end
        end
    end
end
