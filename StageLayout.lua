-- StageLayout.lua | 2026-11-30
-- Hooligan Numer Jeden by Tomasz Ortyl
-- ENTRY FAN V4 | released assault runners keep their own height through the gate (no snap to gate Y)
-- ENTRY FAN V3 | package units with _packageLaneY enter to their lane
-- ENTRY FAN V2 | assault / Pavel-cover shields enter straight to their own lane
-- ENTRY FAN V1 | single enemies fan out over the lane band after the gate (no more snake line)
-- COMBAT ENTRY GRACE V1 | 0.25 s before HERO can acquire newly active ENEMY
StageLayout = {}

-- Pas walki podniesiony o 80 px względem pierwotnego ustawienia.
-- Master/top-Y: 784..1120  => Codea: 320..656
StageLayout.moveMinY = 320
StageLayout.moveMaxY = 656

-- Stała linia wybiegania przez bramę.
-- Master/top-Y H = 985 => Codea Y = 455.
-- To jest bezpośrednia pozycja y jednostki podczas przejścia.
StageLayout.enemyExitCenterY = 455
StageLayout.enemyEntrySpreadStartX = 2280
StageLayout.combatRightX = 2040

StageLayout.izzyX = 320
StageLayout.izzyY = 400

-- Hitbox dużej bramy
StageLayout.gateHitLeft = 2190
StageLayout.gateHitRight = 2367
StageLayout.gateHitBottom = 469
StageLayout.gateHitTop = 649
StageLayout.gateHitCenterX = (StageLayout.gateHitLeft + StageLayout.gateHitRight) * 0.5
StageLayout.gateHitCenterY = (StageLayout.gateHitBottom + StageLayout.gateHitTop) * 0.5

-- Warstwy stadionu 1:1
StageLayout.stadiumFgX = 2462
StageLayout.stadiumFgY = 165.8
StageLayout.stadiumFgW = 98
StageLayout.stadiumFgH = 515

StageLayout.gateOpenBackX = 2118.8
StageLayout.gateOpenBackY = 459.1
StageLayout.gateOpenBackW = 86
StageLayout.gateOpenBackH = 382

StageLayout.gateOpenFrontX = 2360.3
StageLayout.gateOpenFrontY = 179.1
StageLayout.gateOpenFrontW = 114
StageLayout.gateOpenFrontH = 508

StageLayout.gateClosedX = 2118.8
StageLayout.gateClosedY = 178.1
StageLayout.gateClosedW = 356
StageLayout.gateClosedH = 663

-- Skośna granica po zakończeniu wejścia
StageLayout.enemyGateLineAX = 2090
StageLayout.enemyGateLineAY = 550
StageLayout.enemyGateLineBX = 2280
StageLayout.enemyGateLineBY = 240

function StageLayout.enemyGateMaxX(y)
    local ay = StageLayout.enemyGateLineAY
    local by = StageLayout.enemyGateLineBY
    local t = (y - ay) / (by - ay)
    t = math.max(0, math.min(1, t))
    return StageLayout.enemyGateLineAX +
        (StageLayout.enemyGateLineBX - StageLayout.enemyGateLineAX) * t
end

function StageLayout.clampMoveY(y)
    return math.max(StageLayout.moveMinY, math.min(StageLayout.moveMaxY, y))
end

function StageLayout.randomEnemyExitY()
    return StageLayout.enemyExitCenterY
end

function StageLayout.findEntryCombatY(enemy)
    local bestHero = nil
    local bestX = -math.huge
    local bestDY = math.huge

    for _, hero in ipairs(heroes or {}) do
        local alive = hero and not hero.removed and
            ((hero.isAlive and hero:isAlive()) or
             (hero.dead ~= true and (hero.hp == nil or hero.hp > 0)))
        if alive then
            local hx = hero.x or 0
            local dy = math.abs((hero.y or StageLayout.enemyExitCenterY) - StageLayout.enemyExitCenterY)
            if hx > bestX or (math.abs(hx-bestX) < 0.01 and dy < bestDY) then
                bestHero = hero
                bestX = hx
                bestDY = dy
            end
        end
    end

    if bestHero then
        return StageLayout.clampMoveY(bestHero.y or StageLayout.enemyExitCenterY)
    end
    return StageLayout.enemyExitCenterY
end

------------------------------------------------
-- WACHLARZ WEJSCIA
-- Pojedynczy wrogowie (bez rzedu Ethanow) celowali dotad w Y najbardziej
-- wysunietego HERO, wiec szli gesiego jeden za drugim ("waz").
-- Teraz kolejni wrogowie rozchodza sie za brama na rozne wysokosci:
-- srodek, gora, dol, pol-gora, pol-dol... wokol linii najblizszego HERO.
-- Formacje (plot, klin bykow, korytarz/eskorta ZOMO, szturm Ethanow) bez zmian.
------------------------------------------------
StageLayout.fanEntryPattern = {0, 1, -1, 0.5, -0.5, 0.75, -0.75, 0.25, -0.25}
StageLayout.fanEntryIndex = 0

function StageLayout.canFanEntry(enemy)
    local t = tostring(enemy.unitType or "")
    return not enemy._bullCoverMode
        and not enemy._fenceActive
        and not enemy._ethanAssaultGroup
        and not enemy._zomoCorridorRole
        and not enemy._zomoEscortMinX
        and not enemy._pavelCoverShield
        and not enemy._pavelCoverFence
        and t:sub(1,4) ~= "zomo"
end

function StageLayout.nextFanEntryY(centerY)
    local pattern = StageLayout.fanEntryPattern
    StageLayout.fanEntryIndex = StageLayout.fanEntryIndex % #pattern + 1
    local band = StageLayout.moveMaxY - StageLayout.moveMinY
    local half = band * 0.45
    -- Srodek wachlarza odsuniety od krawedzi, zeby gora/dol nie zlewaly sie.
    local c = math.max(StageLayout.moveMinY + half, math.min(StageLayout.moveMaxY - half, centerY))
    local jitter = (math.random() - 0.5) * band * 0.06
    return StageLayout.clampMoveY(c + pattern[StageLayout.fanEntryIndex] * half + jitter)
end

function StageLayout.updateEnemyEntry(enemy, dt)
    if not enemy or enemy.removed or enemy.dead or enemy.dying or enemy.isDragged then
        return false
    end
    if enemy.stageEntryComplete == nil then enemy.stageEntryComplete = false end
    if enemy.stageEntryComplete then return false end

    ------------------------------------------------
    -- BIEGACZ SZTURMU ZA PLOTAMI zwolniony jeszcze w bramie:
    -- zachowuje SWOJA wysokosc (pas za tarcza) i tylko dobiega do linii
    -- aktywacji. Wczesniej zwykle wejscie ustawialo mu Y bramy (455),
    -- co dawalo nagly "waz" tuz po zwolnieniu szturmu.
    ------------------------------------------------
    if enemy._ethanAssaultGroup and not enemy._ethanAssaultFence then
        local speed = enemy.moveSpeed or GAME_W * 0.08
        enemy.x = enemy.x - speed * dt
        enemy.y = StageLayout.clampMoveY(enemy.y or StageLayout.enemyExitCenterY)
        enemy.facing = enemy.entryFacing or 1
        enemy.isMoving = true
        if enemy.state ~= "dead" then enemy.state = "walk" end
        if enemy.updateWalkAnimation then enemy:updateWalkAnimation(dt) end
        if enemy.x <= StageLayout.combatRightX then
            enemy.x = StageLayout.combatRightX
            enemy.stageEntryComplete = true
            enemy.combatEntryGrace = 0.25
            enemy._fanLaneY = enemy._fanLaneY or enemy.y
            enemy.isMoving = false
            return false
        end
        return true
    end

    local offset = enemy._ethanEntryOffsetY
    local exitY = StageLayout.clampMoveY(StageLayout.enemyExitCenterY + (offset or 0))
    enemy.stageEntryY = exitY
    if enemy.stageEntryCombatY == nil then
        local combatY = StageLayout.findEntryCombatY(enemy)
        if offset then
            -- Rzad Ethanow: caly rzad dostaje jeden pas wachlarza (pierwszy w rzedzie
            -- losuje pas, reszta rzedu go dzieli), odstepy rzedu zostaja.
            if StageLayout.canFanEntry(enemy) then
                if (enemy._ethanRowSlot or 1) == 1 or not StageLayout.lastRowFanY then
                    StageLayout.lastRowFanY = StageLayout.nextFanEntryY(combatY)
                end
                combatY = StageLayout.lastRowFanY
            end
            -- Zachowaj odstepy rzedu do wejscia na pas walki, takze przy jego krawedzi.
            combatY = math.max(StageLayout.moveMinY + 48, math.min(StageLayout.moveMaxY - 48, combatY))
            combatY = combatY + offset * 1.4
        elseif enemy._packageLaneY then
            -- Jednostka pakietu (plot) wchodzi na swoj pas.
            combatY = enemy._packageLaneY
        elseif (enemy._ethanAssaultFence or enemy._pavelCoverFence) and enemy._fenceLineY then
            -- Tarcza szturmu / oslony Pavela wchodzi od razu na SWOJ pas.
            -- Wczesniej wszystkie tarcze celowaly w Y najblizszego HERO, wiec
            -- na linii aktywacji stawaly w jednym miejscu, a Ethanowie za nimi
            -- tworzyli weza; tarcze rozjezdzaly sie dopiero po wejsciu.
            combatY = enemy._fenceLineY
        elseif StageLayout.canFanEntry(enemy) then
            combatY = StageLayout.nextFanEntryY(combatY)
        end
        enemy.stageEntryCombatY = combatY
    end

    local speed = enemy.moveSpeed or GAME_W * 0.08
    enemy.x = enemy.x - speed * dt
    -- CLEAN ESCORT: do not pass the actual advancing shield wall while
    -- StageLayout is still responsible for the entrance walk.
    if enemy._zomoEscortMinX then
        enemy.x = math.max(enemy.x,enemy._zomoEscortMinX)
    end
    -- BULL MOBILE ESCORT: even during entry, fast followers cannot pass
    -- the actual walking bulls. Release is handled by BullTactic itself.
    if enemy._bullCoverMode and BullTactic and BullTactic.getEscortFloor then
        local bullFloor = BullTactic.getEscortFloor(enemy,enemies)
        enemy._bullCoverHoldMinX = bullFloor
        if bullFloor then enemy.x = math.max(enemy.x,bullFloor) end
    end

    if enemy.x > StageLayout.enemyEntrySpreadStartX then
        enemy.y = exitY
    else
        local span = StageLayout.enemyEntrySpreadStartX - StageLayout.combatRightX
        local p = (StageLayout.enemyEntrySpreadStartX - enemy.x) / math.max(1, span)
        p = math.max(0, math.min(1, p))
        p = p*p*(3-2*p)
        local targetY = StageLayout.clampMoveY(enemy.stageEntryCombatY or exitY)
        enemy.y = exitY + (targetY-exitY)*p
    end

    -- Nie wszystkie ENEMY assety maja ten sam kierunek bazowy.
    -- Np. citizen_* Joblessa patrzy w PRAWO, wiec jego wejscie
    -- musi byc od pierwszej klatki odbite w LEWO.
    enemy.facing = enemy.entryFacing or 1
    enemy.isMoving = true
    if enemy.state ~= "dead" then enemy.state = "walk" end
    if enemy.updateWalkAnimation then enemy:updateWalkAnimation(dt) end

    if enemy.x <= StageLayout.combatRightX then
        enemy.x = StageLayout.combatRightX
        enemy.y = StageLayout.clampMoveY(enemy.stageEntryCombatY or enemy.y)

        ------------------------------------------------
        -- COMBAT ENTRY GRACE
        --
        -- ENEMY od tej chwili ma juz normalne AI i moze ruszac /
        -- wybierac target, ale przez 0.25 s nie moze zostac wybrany
        -- jako NOWY target przez HERO.
        --
        -- To nie jest invulnerability: AoE / pocisk juz lecacy /
        -- inne bezposrednie efekty nadal moga zadac obrazenia.
        ------------------------------------------------
        enemy.stageEntryComplete = true
        enemy.combatEntryGrace = 0.25
        -- Pas wachlarza: Ethan trzyma go w drodze do celu (Ethan:getMovementTargetPoint).
        if StageLayout.canFanEntry(enemy) then
            enemy._fanLaneY = enemy.y
        end

        enemy.isMoving = false
        return false
    end
    return true
end
