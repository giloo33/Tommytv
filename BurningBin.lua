-- BurningBin.lua | 2026-12-07
-- Hooligan Numer Jeden by Tomasz Ortyl
-- BIN RELEASE POSITION | carried units get up where they were carried (explosion spot) instead of jumping 125-260 px behind the bin; hero bin keeps enemies out of the gate
-- BIN RELEASE FIX | carried heroes return to their previous state (Hanys froze in the non-existent "idle")
-- BONK STOP | enemy ram bin explodes on contact with Szajba (Boniek), carries nobody further
-- GOAT DEFLECT V2 | Sasha deflects enemy bins 75% (Wall 100%), every Sasha rolls, deflected bin hits like a hero bin
-- EXPLOSION POOL | hit for the primary/carried, pool split equally in 1.5x radius
BurningBin = class()

function BurningBin:playExplosionSound()
    return playCombatExplosionSound and playCombatExplosionSound() or false
end

function BurningBin:init(enemies, options)
    options = options or {}

    self.targets = enemies or {}
    -- kompatybilnosc ze starszym kodem BLUE
    self.enemies = self.targets

    self.team = options.team or "hero_effect"
    self.targetTeam = options.targetTeam or "enemy"
    self.direction = options.direction or 1
    self.facing = self.direction >= 0 and 1 or -1

    ------------------------------------------------
    -- TRYBY
    -- classic  = stary wybuchajacy BIN (ENEMY pozostaje bez zmian)
    -- hero_ram = HERO: zbiera max 4 ENEMY i jedzie do bramy
    -- enemy_ram = ENEMY: zbiera max 4 HERO i jedzie do linii Izzy
    ------------------------------------------------
    self.mode = options.mode or "classic"
    self.isHeroRamBin = self.mode == "hero_ram"
    self.isEnemyRamBin = self.mode == "enemy_ram"
    self.isRamBin = self.isHeroRamBin or self.isEnemyRamBin

    -- Lista przeciwnikow, na ktora enemy BIN zostanie przekierowany
    -- po udanym odbiciu przez Sashe.
    self.returnTargets = options.returnTargets or {}
    self.sashaDeflectChecked = false
    self.wasDeflectedBySasha = false

    ------------------------------------------------
    -- RUCH / SKALA
    ------------------------------------------------
    self.scale = 1.50
    self.speed = options.speed or (GAME_W * 0.37)

    if options.x ~= nil then
        self.x = options.x
    elseif self.direction >= 0 then
        self.x = -GAME_W * 0.055
    else
        self.x = GAME_W * 1.055
    end
    self.y = options.y or self:pickSpawnY()

    self.frameTime = 0.075
    self.frameTimer = 0
    self.frameIndex = 1

    self.rollFrames = {
        asset.bin_roll_01,
        asset.bin_roll_02,
        asset.bin_roll_03
    }

    self.blastFrames = {
        asset.bin_blast_01,
        asset.bin_blast_02,
        asset.bin_blast_03
    }

    self.deadFrame = asset.bin_dead_01

    ------------------------------------------------
    -- DAMAGE
    ------------------------------------------------
    self.directDamage = options.directDamage or 30
    self.aoeDamage = options.aoeDamage or 18

    -- HERO RAM: damage dopiero przy uderzeniu w brame.
    self.carryDamage = options.carryDamage or 40
    self.gateDamage = 0 -- SMIETNIK nigdy nie zadaje damage bramie
    self.gateTarget = options.gateTarget
    self.maxCarry = options.maxCarry or 4
    self.carriedTargets = {}
    self.carriedLookup = {}
    self.boomTextItem = nil

    self.hitRadiusX = GAME_W * 0.030
    self.hitRadiusY = GAME_H * 0.055

    -- Obszar fizycznego "zgarniania" przez grafike HERO BIN.
    self.carryRadiusX = GAME_W * 0.040
    self.carryRadiusY = GAME_H * 0.060

    self.aoeRadiusX = GAME_W * 0.070
    self.aoeRadiusY = GAME_H * 0.065

    ------------------------------------------------
    -- BLAST
    ------------------------------------------------
    self.blastTimer = 0
    self.blastFrameIndex = 1
    self.blastFrameDurations = {
        0.10,  -- blast 1 normalnie
        0.18,  -- blast 2 rośnie i zanika
        0.50   -- blast 3: trzy dymy z fade przez pół sekundy
    }

    -- Ostatnia klatka blast_03 jest rysowana 3x,
    -- kazda w lekko innym miejscu.
    self.finalBlastOffsets = {
        {x = math.random(-24, -8), y = math.random(-10, 12)},
        {x = math.random(-5, 8),   y = math.random(-18, 8)},
        {x = math.random(10, 26),  y = math.random(-8, 16)}
    }

    ------------------------------------------------
    -- WRAK
    -- bin_dead_01 pojawia sie natychmiast przy wybuchu i zanika
    -- razem z calym efektem blast. Nie ma osobnego stanu DEAD.
    ------------------------------------------------
    self.blastElapsed = 0
    self.blastTotalDuration = 0.10 + 0.18 + 0.50

    ------------------------------------------------
    -- SZARY PIXELOWY SLAD / KURZ ZA KOSZEM
    ------------------------------------------------
    self.trailParticles = {}
    self.trailSpawnTimer = 0
    self.trailSpawnInterval = 0.035
    self.trailLifeMin = 0.28
    self.trailLifeMax = 0.52

    -- Pula wybuchu: dzielona po rowno na pozostale jednostki w zasiegu.
    self.explosionPool = options.explosionPool
    self.poolRadiusScale = options.poolRadiusScale or 1.5
    -- HERO: obrazenia czytane z Berthy Franco w chwili wybuchu.
    self.copyFrancoBertha = options.copyFrancoBertha == true
    self.minHit = options.minHit or 0

    self.state = "roll"
    self.removed = false
    self.didImpact = false
    self.rollingSoundSource = nil
    self:startRollingSound()
end

function BurningBin:resolveDamage()
    if not self.copyFrancoBertha or not getFrancoBerthaDamage then return end
    local hit = math.max(self.minHit or 0, getFrancoBerthaDamage())
    self.directDamage = hit
    self.carryDamage = hit
    self.explosionPool = hit * 2
end

-- Zwraca false, gdy kosz nie ma puli (stary AOE zostaje).
function BurningBin:splitExplosionPool(exclude)
    local pool = tonumber(self.explosionPool) or 0
    if pool <= 0 then return false end
    local scale = self.poolRadiusScale or 1.5
    local rx,ry = self.aoeRadiusX*scale,self.aoeRadiusY*scale
    local list = {}
    for _, unit in ipairs(self.targets or {}) do
        if self:isLivingEnemy(unit) and not (exclude and exclude[unit])
            and math.abs((unit.x or 0)-self.x) <= rx
            and math.abs((unit.y or 0)-self.y) <= ry then
            list[#list+1] = unit
        end
    end
    if #list == 0 then return true end
    local share = math.max(1,math.floor(pool/#list+0.5))
    for _, unit in ipairs(list) do
        self:damageEnemy(unit, share, "aoe")
    end
    return true
end


function BurningBin:startRollingSound()
    if self.rollingSoundSource then
        return
    end

    if not sound or not asset then return end
    if isGameAudioEnabled and not isGameAudioEnabled() then return end

    local resolved, clip = pcall(function()
        return asset .. "Rolling_iron_#2-1795721400673.wav"
    end)
    if not resolved or not clip then return end

    local volume = 1.0
    if type(getGameSfxVolume) == "function" then
        volume = getGameSfxVolume()
    end

    local ok, source = pcall(
        sound,
        clip,
        volume,
        1.0,   -- pitch
        0.0,   -- pan
        true   -- loop tylko podczas jazdy
    )

    if ok and source then
        self.rollingSoundSource = source

        pcall(function()
            source.looping = true
        end)
    end
end


function BurningBin:stopRollingSound()
    local source = self.rollingSoundSource
    if not source then
        return
    end

    pcall(function()
        source.looping = false
    end)

    pcall(function()
        source:stop()
    end)

    self.rollingSoundSource = nil
end


function BurningBin:syncRollingSound()
    local shouldPlay =
        not self.removed
        and self.state == "roll"

    if type(isGameAudioEnabled) == "function"
    and not isGameAudioEnabled()
    then
        shouldPlay = false
    end

    if shouldPlay then
        self:startRollingSound()
    else
        self:stopRollingSound()
    end
end


function BurningBin:isLivingEnemy(enemy)
    return enemy
        and not enemy.removed
        and enemy.team == self.targetTeam
        and enemy.isAlive
        and enemy:isAlive()
end


function BurningBin:pickSpawnY()
    local living = {}

    for _, enemy in ipairs(self.targets or {}) do
        if self:isLivingEnemy(enemy) then
            table.insert(living, enemy)
        end
    end

    if #living > 0 then
        local target = living[math.random(1, #living)]
        return target.y or (GAME_H * 0.28)
    end

    return GAME_H * (0.22 + math.random() * 0.15)
end


function BurningBin:findFirstCollision()
    local best = nil
    local bestDistance = math.huge

    for _, enemy in ipairs(self.targets or {}) do
        if self:isLivingEnemy(enemy) then
            local signedDx = ((enemy.x or 0) - self.x) * self.direction
            local dy = math.abs((enemy.y or 0) - self.y)

            if signedDx >= -self.hitRadiusX
            and signedDx <= self.hitRadiusX
            and dy <= self.hitRadiusY
            and math.abs(signedDx) < bestDistance then
                best = enemy
                bestDistance = math.abs(signedDx)
            end
        end
    end

    return best
end


function BurningBin:damageEnemy(enemy, amount, damageType)
    if not self:isLivingEnemy(enemy) then
        return false
    end

    if combatSystem then
        combatSystem:damage(
            enemy,
            {
                amount = amount,
                source = self,
                type = damageType or "impact"
            }
        )
        return true
    end

    return false
end


------------------------------------------------
-- HERO BIN RAM: ZBIERANIE ENEMY
------------------------------------------------

function BurningBin:canCarry(enemy)
    return
        self.isRamBin
        and #self.carriedTargets < self.maxCarry
        and self:isLivingEnemy(enemy)
        and not self.carriedLookup[enemy]
        and enemy ~= izzy
        and enemy.unitType ~= "izzy"
        and not enemy.isBoss
        and not enemy._carriedByHeroBin
end

function BurningBin:captureEnemy(enemy)
    if not self:canCarry(enemy) then
        return false
    end

    self.carriedLookup[enemy] = true
    table.insert(self.carriedTargets, enemy)

    if gameAudioHardHit then gameAudioHardHit() end

    enemy._carriedByHeroBin = self
    -- Stan sprzed porwania: HERO wracaja do niego po wypuszczeniu
    -- (np. HANYS nie ma stanu "idle" i stal w miejscu na zawsze).
    if enemy._binPrevState == nil and enemy.state ~= "carried" then
        enemy._binPrevState = enemy.state
    end
    enemy.target = nil
    enemy.isMoving = false
    enemy.state = "carried"

    return true
end

function BurningBin:collectAlongPath(oldX, newX)
    if not self.isRamBin
    or #self.carriedTargets >= self.maxCarry then
        return
    end

    local minX = math.min(oldX, newX) - self.carryRadiusX
    local maxX = math.max(oldX, newX) + self.carryRadiusX

    local candidates = {}

    for _, enemy in ipairs(self.targets or {}) do
        if self:canCarry(enemy) then
            local ex = enemy.x or 0
            local ey = enemy.y or 0

            if ex >= minX
            and ex <= maxX
            and math.abs(ey - self.y) <= self.carryRadiusY then
                table.insert(candidates, enemy)
            end
        end
    end

    table.sort(candidates, function(a,b)
        return ((a.x or 0) - (b.x or 0)) * self.direction < 0
    end)

    for _, enemy in ipairs(candidates) do
        if #self.carriedTargets >= self.maxCarry then break end
        if self.isEnemyRamBin and self:trySashaDeflect(enemy) then
            return
        end
        -- BONIEK (Szajba) jest dla smietnika jak koniec areny: kosz wybucha
        -- od razu na nim, z normalnymi obrazeniami, i nie zabiera nikogo dalej.
        if self.isEnemyRamBin
            and (enemy.unitType == "szajba" or enemy.summonType == "szajba") then
            self._bonkStop = enemy
            self:explodeHeroRam()
            return
        end
        self:captureEnemy(enemy)
    end
end

function BurningBin:updateCarriedPositions()
    local offsets = {
        {x=GAME_W*0.024, y= GAME_H*0.014},
        {x=GAME_W*0.031, y=-GAME_H*0.014},
        {x=GAME_W*0.041, y= GAME_H*0.031},
        {x=GAME_W*0.047, y=-GAME_H*0.031}
    }

    for i, enemy in ipairs(self.carriedTargets or {}) do
        if self:isLivingEnemy(enemy) then
            local o = offsets[i] or offsets[#offsets]
            enemy.x = self.x + o.x * self.direction
            enemy.y = self.y + o.y
            enemy.isMoving = false
            enemy.state = "carried"

            if enemy.facing ~= nil then
                enemy.facing = -self.direction
            end
        end
    end
end

function BurningBin:getGateImpactX()
    if self.isEnemyRamBin then
        -- Fixed HERO activation line, even when Izzy is moving.
        return (StageLayout and StageLayout.izzyX) or GAME_W * 0.125
    end
    local g = self.gateTarget
    if g and g.hitLeft then
        return g.hitLeft - self.hitRadiusX * 0.50
    end

    if StageLayout and StageLayout.gateHitLeft then
        return StageLayout.gateHitLeft - self.hitRadiusX * 0.50
    end

    return GAME_W * 0.86
end

function BurningBin:releaseCarriedSurvivors()
    for i, enemy in ipairs(self.carriedTargets or {}) do
        if enemy then
            enemy._carriedByHeroBin = nil

            local previousState = enemy._binPrevState
            enemy._binPrevState = nil
            if enemy.isAlive and enemy:isAlive() then
                enemy.target = nil
                if enemy.team == "hero" and previousState then
                    -- HERO: kazdy ma wlasne stany (combat/walk/attack...),
                    -- "idle" nie jest przez wszystkich obslugiwany.
                    enemy.state = (previousState == "pick" or previousState == "throw")
                        and "combat" or previousState
                    if enemy.unitType ~= "sebix" and (previousState == "pick" or previousState == "throw") then
                        enemy.state = previousState
                    end
                else
                    enemy.state = "idle"
                end
                enemy.isMoving = false
                -- Wstaja tam, gdzie jechali (miejsce wybuchu), bez teleportu.
                -- Dawniej: ustawiani ZA koszem -> skok 125-260 px wstecz.
                if self.direction >= 0 then
                    -- HERO BIN przy bramie: nikt nie zostaje w bramie,
                    -- najwyzej cofamy do linii uderzenia kosza.
                    local gateLine = self:getGateImpactX() - GAME_W * 0.010 * (i - 1)
                    enemy.x = math.min(enemy.x or gateLine, gateLine)
                else
                    -- ENEMY BIN: bohaterowie zostaja przed koszem, w polu gry.
                    enemy.x = math.max(enemy.x or self.x, GAME_W * 0.04)
                end
                if StageLayout and StageLayout.clampMoveY then
                    enemy.y = StageLayout.clampMoveY(enemy.y)
                end

                ------------------------------------------------
                -- FENCE RELEASE FIX
                --
                -- HERO RAM potrafi zabrac aktywnego FENCE daleko od jego
                -- normalnej linii. Jezeli tarczownik zdazyl juz wczesniej
                -- osiagnac baze, mial _fenceReachedBaseLine = true. Po
                -- wypuszczeniu przy bramie EnemyFence uznawal wtedy jego
                -- NOWA pozycje za linie HOLD i tarczownik zostawal tam na
                -- stale.
                --
                -- Po wypuszczeniu aktywnej tarczy wymuszamy ponowne dojscie
                -- do linii formacji (albo do pozycji BULL_COVER, jezeli ta
                -- taktyka nadal jest aktywna). Nie teleportujemy go: wraca
                -- tam normalnym ruchem EnemyFence.
                ------------------------------------------------
                if EnemyFence and EnemyFence.isActive and EnemyFence.isActive(enemy) then
                    enemy._fenceReachedBaseLine = false
                    enemy._fenceAdvanceMode = false

                    if enemy._fenceBaseLineX ~= nil then
                        enemy._fenceLineX = enemy._fenceBaseLineX
                    elseif EnemyFence.LINE_X ~= nil then
                        enemy._fenceBaseLineX = EnemyFence.LINE_X
                        enemy._fenceLineX = EnemyFence.LINE_X
                    end
                end

                -- Standardowy aktywny FENCE powinien po wypuszczeniu patrzec
                -- znowu w lewo, czyli w strone HERO, a nie w strone spawnu ENEMY.
                if enemy.facing ~= nil then
                    enemy.facing = 1
                end
            end
        end
    end
    self.carriedTargets = {}
    self.carriedLookup = {}
end

function BurningBin:explodeHeroRam()
    if self.didImpact then return end
    self.didImpact = true

    self:stopRollingSound()
    self:playExplosionSound()

    -- Usuwamy BOOM jadacy ze smietnikiem i robimy finalny rozrzut.
    if combatText then
        if self.boomTextItem and combatText.removeItem then
            combatText:removeItem(self.boomTextItem)
        end

        if combatText.spawnBinBoomFinal then
            combatText:spawnBinBoomFinal(self.x, self.y)
        end
    end

    self:resolveDamage()

    -- Trafienie przy bramie (HERO BIN) lub linii aktywacji HERO (ENEMY BIN).
    local carried = {}
    for _, enemy in ipairs(self.carriedTargets or {}) do
        carried[enemy] = true
        if self:isLivingEnemy(enemy) then
            self:damageEnemy(enemy, self.carryDamage, "bin_ram")
        end
    end
    -- Boniek, na ktorym kosz sie zatrzymal, dostaje pelne trafienie.
    local bonk = self._bonkStop
    if bonk and not carried[bonk] then
        carried[bonk] = true
        if self:isLivingEnemy(bonk) then
            self:damageEnemy(bonk, self.carryDamage, "bin_ram")
        end
    end
    self:splitExplosionPool(carried)

    -- SMIETNIK NIE ZADAJE DAMAGE BRAMIE.
    -- Moze fizycznie dojechac do konca trasy i wykonac finalny impact,
    -- ale Gate HP pozostaje nietkniete.

    -- Mocniejsza, wymuszona plama krwi tylko wtedy, gdy faktycznie
    -- dowiezlismy ludzi do finalnego uderzenia.
    if #self.carriedTargets > 0
    and groundBlood
    and groundBlood.triggerBinImpact then
        groundBlood:triggerBinImpact(self.x, self.y)
    end

    self:releaseCarriedSurvivors()

    self.state = "blast"
    self.blastTimer = 0
    self.blastElapsed = 0
    self.blastFrameIndex = 1
end


function BurningBin:explode(primaryTarget)
    if self.didImpact then return end
    self.didImpact = true

    self:stopRollingSound()
    self:playExplosionSound()

    ------------------------------------------------
    -- PIERWSZY TRAFIONY ENEMY
    ------------------------------------------------
    self:resolveDamage()

    if primaryTarget then
        if gameAudioHardHit then gameAudioHardHit() end
        self:damageEnemy(primaryTarget, self.directDamage, "impact")
    end

    ------------------------------------------------
    -- AOE WOKOL PUNKTU ZDERZENIA
    ------------------------------------------------
    local pooled = self:splitExplosionPool(primaryTarget and {[primaryTarget]=true} or nil)
    for _, enemy in ipairs(pooled and {} or self.targets or {}) do
        if self:isLivingEnemy(enemy) then
            local dx = math.abs((enemy.x or 0) - self.x)
            local dy = math.abs((enemy.y or 0) - self.y)

            if dx <= self.aoeRadiusX
            and dy <= self.aoeRadiusY then
                self:damageEnemy(enemy, self.aoeDamage, "aoe")
            end
        end
    end

    if combatText then
        combatText:add(
            self.x,
            self.y + GAME_H * 0.055,
            "BIN BOOM",
            "revenge"
        )
    end

    self.state = "blast"
    self.blastTimer = 0
    self.blastElapsed = 0
    self.blastFrameIndex = 1
end


function BurningBin:spawnTrailParticles()
    local count = math.random(2, 3)
    local behind = -self.direction

    for _ = 1, count do
        local life = self.trailLifeMin + math.random() * (self.trailLifeMax - self.trailLifeMin)
        local size = math.random(6, 13)

        table.insert(
            self.trailParticles,
            {
                x = self.x + behind * math.random(18, 56),
                y = self.y - math.random(12, 34) + math.random(-8, 8),
                vx = behind * math.random(20, 55),
                vy = math.random(-18, 24),
                life = life,
                maxLife = life,
                size = size,
                gray = math.random(105, 175)
            }
        )
    end
end


function BurningBin:updateTrailParticles(dt)
    for i = #self.trailParticles, 1, -1 do
        local p = self.trailParticles[i]
        p.life = p.life - dt

        if p.life <= 0 then
            table.remove(self.trailParticles, i)
        else
            p.x = p.x + p.vx * dt
            p.y = p.y + p.vy * dt
            p.vy = p.vy + 22 * dt
        end
    end
end


function BurningBin:drawTrailParticles()
    if not self.trailParticles then return end

    pushStyle()
    noStroke()
    rectMode(CENTER)

    for _, p in ipairs(self.trailParticles) do
        local t = math.max(0, math.min(1, p.life / p.maxLife))
        local alpha = math.floor(170 * t)
        fill(p.gray, p.gray, p.gray, alpha)
        rect(p.x, p.y, p.size, p.size)
    end

    popStyle()
end


function BurningBin:trySashaDeflect(target)
    -- Tylko enemy BIN jadacy w lewo moze byc odbity przez Sashe.
    if self.direction >= 0
    or self.targetTeam ~= "hero"
    or not target
    or target.unitType ~= "sasha" then
        return false
    end

    -- Kazdy Koziol na drodze kosza losuje osobno (raz na pare kosz-Koziol).
    self.sashaChecked = self.sashaChecked or {}
    if self.sashaChecked[target] then return false end
    self.sashaChecked[target] = true

    if target.canDeflectBurningBin
    and not target:canDeflectBurningBin() then
        return false
    end

    -- Szansa 75%, z aktywna karta MUR 100%.
    local chance = 0.75
    if target.isWallDeflectActive and target:isWallDeflectActive() then chance = 1.0 end
    if math.random() >= chance then
        return false
    end

    if target.startBinDeflect
    and not target:startBinDeflect() then
        return false
    end

    ------------------------------------------------
    -- TOUCHDOWN: kosz zmienia strone i wraca w enemy.
    ------------------------------------------------
    if self.isEnemyRamBin then
        self:releaseCarriedSurvivors()
        self.carriedTargets = {}
        self.carriedLookup = {}
        self.mode = "hero_ram"
        self.isHeroRamBin = true
        self.isEnemyRamBin = false
        self.isRamBin = true
    end

    -- NAGRODA: odbity kosz bije jak smietnik HERO (kopia Berthy Franco, pula x2).
    self.copyFrancoBertha = true
    self.minHit = PACKAGE_SETTINGS and PACKAGE_SETTINGS.heroBinMinHit or 40
    self.poolRadiusScale = PACKAGE_SETTINGS and PACKAGE_SETTINGS.binRadiusScale or 1.5

    self.team = "hero_effect"
    self.targetTeam = "enemy"
    self.direction = 1
    self.facing = 1
    self.targets = self.returnTargets or {}
    self.enemies = self.targets
    self.wasDeflectedBySasha = true

    -- Minimalnie odsuwamy kosz od Sashy, zeby wizualnie wyszedl
    -- spod klatki uderzenia i od razu ruszyl z powrotem w prawo.
    self.x = (target.x or self.x) + self.hitRadiusX * 0.70

    return true
end


function BurningBin:updateRoll(dt)
    self.frameTimer = self.frameTimer + dt

    if self.frameTimer >= self.frameTime then
        self.frameTimer = self.frameTimer - self.frameTime
        self.frameIndex = self.frameIndex + 1

        if self.frameIndex > #self.rollFrames then
            self.frameIndex = 1
        end
    end

    local oldX = self.x
    self.x = self.x + self.speed * self.direction * dt

    self.trailSpawnTimer = self.trailSpawnTimer - dt
    while self.trailSpawnTimer <= 0 do
        self:spawnTrailParticles()
        self.trailSpawnTimer = self.trailSpawnTimer + self.trailSpawnInterval
    end

    ------------------------------------------------
    -- NOWY HERO SMIETNIK
    ------------------------------------------------
    if self.isRamBin then
        if not self.boomTextItem
        and combatText
        and combatText.addBinBoom then
            self.boomTextItem = combatText:addBinBoom(self)
        end

        self:collectAlongPath(oldX, self.x)
        self:updateCarriedPositions()

        if (not self.isEnemyRamBin and self.x >= self:getGateImpactX())
        or (self.isEnemyRamBin and self.x <= self:getGateImpactX()) then
            self.x = self:getGateImpactX()
            self:updateCarriedPositions()
            self:explodeHeroRam()
        end

        return
    end

    ------------------------------------------------
    -- STARY CLASSIC BIN - ENEMY / ODBITY SASHA
    -- Nienaruszona logika: pierwszy kontakt -> explode.
    ------------------------------------------------
    local hit = self:findFirstCollision()
    if hit then
        if self:trySashaDeflect(hit) then
            return
        end

        self:explode(hit)
        return
    end

    if (self.direction >= 0 and self.x > GAME_W * 1.08)
    or (self.direction < 0 and self.x < -GAME_W * 0.08) then
        self.removed = true
        self:stopRollingSound()
    end
end


function BurningBin:updateBlast(dt)
    self.blastElapsed = (self.blastElapsed or 0) + dt
    self.blastTimer = self.blastTimer + dt

    local currentDuration = self.blastFrameDurations[self.blastFrameIndex] or 0.10

    if self.blastTimer >= currentDuration then
        self.blastTimer = self.blastTimer - currentDuration
        self.blastFrameIndex = self.blastFrameIndex + 1

        if self.blastFrameIndex > #self.blastFrames then
            self.removed = true
        end
    end
end


function BurningBin:update(dt)
    if self.removed then
        self:stopRollingSound()
        self:releaseCarriedSurvivors()
        return
    end

    self:syncRollingSound()
    self:updateTrailParticles(dt)

    if self.state == "roll" then
        self:updateRoll(dt)
    elseif self.state == "blast" then
        self:updateBlast(dt)
    end
end


function BurningBin:drawSpriteScaled(img, x, y, scaleValue, alpha, facing)
    if not img then return end

    pushMatrix()
    pushStyle()

    translate(x, y)

    -- Dokladnie ten sam mechanizm skalowania co standardowi HERO.
    -- Asset Codea nie ma pol .width / .height, wiec skale nakladamy
    -- macierza zamiast wyliczac szerokosc sprite'a.
    local visualScale = (scaleValue or 1.0) * (UNIT_VISUAL_SCALE or 2.20)
    local face = facing or 1
    scale(visualScale * face, visualScale)

    tint(255,255,255,alpha or 255)
    sprite(img, 0, 0)

    noTint()
    popStyle()
    popMatrix()
end


function BurningBin:getBlastVisuals()
    local idx = self.blastFrameIndex or 1
    local dur = self.blastFrameDurations[idx] or 0.10
    local t = 0

    if dur > 0 then
        t = math.max(0, math.min(1, self.blastTimer / dur))
    end

    if idx == 1 then
        -- blast 1 normalnie
        return self.scale, 255
    elseif idx == 2 then
        -- blast 2: rośnie nawet do x5 i jednocześnie zanika
        local scaleValue = 2.0 + (3.0 * t)
        local alphaValue = math.floor(255 * (1 - t))
        return scaleValue, alphaValue
    else
        -- blast 3: trzy dymy znikające przez pół sekundy
        return 2.0, math.floor(190 * (1 - t))
    end
end


function BurningBin:getWreckAlpha()
    local total = self.blastTotalDuration or 0.78
    local elapsed = self.blastElapsed or 0
    local t = math.max(0, math.min(1, elapsed / total))
    return math.floor(255 * (1 - t))
end


function BurningBin:draw()
    if self.removed then return end

    -- Slad zawsze pod koszem / wybuchem.
    self:drawTrailParticles()

    if self.state == "roll" then
        self:drawSpriteScaled(
            self.rollFrames[self.frameIndex],
            self.x,
            self.y,
            self.scale,
            255,
            self.facing
        )
        return
    end

    if self.state == "blast" then
        -- Wrak pojawia sie NATYCHMIAST w chwili trafienia i zanika
        -- rowno z calym wybuchem. Nie znika i nie wraca po blascie.
        self:drawSpriteScaled(
            self.deadFrame,
            self.x,
            self.y,
            self.scale,
            self:getWreckAlpha(),
            self.facing
        )

        local frame = self.blastFrames[self.blastFrameIndex]
        local blastScale, blastAlpha = self:getBlastVisuals()

        if self.blastFrameIndex == 3 then
            -- blast 3: trzy różne dymy, lekko różne skale i pozycje,
            -- znikające przez pół sekundy.
            local smokeScales = {1.70, 2.00, 1.85}
            for i, offset in ipairs(self.finalBlastOffsets) do
                self:drawSpriteScaled(
                    frame,
                    self.x + offset.x,
                    self.y + offset.y,
                    smokeScales[i] or blastScale,
                    blastAlpha
                )
            end
        else
            self:drawSpriteScaled(
                frame,
                self.x,
                self.y,
                blastScale,
                blastAlpha
            )
        end
        return
    end

end
