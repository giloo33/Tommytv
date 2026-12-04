-- BigBertha.lua | 2026-12-04
-- Hooligan Numer Jeden by Tomasz Ortyl
-- BYK DEFLECT TIMEOUT | a Bertha waiting for a Byk deflect that never comes (Byk interrupted, removed, stunned) explodes after 0.45 s instead of hanging in the air forever
-- PACKAGE BERTHA | optional areaDamage: core = damage, rest of blast = areaDamage
-- FRANCO BOOM AUDIO V1 | 3 warianty + globalny limiter anty-spam

-- Krotki slad pikselowy pocisku: 25 -> 10 px, zanika po 0.22 s.
-- Pozycje probkujemy podczas draw, bez zmiany fizyki rzutu.
local function drawProjectileFlightTrail(projectile, palette)
    local x, y = projectile.x, projectile.y
    if not x or not y then return end
    local dt = math.min(0.05, math.max(0, DeltaTime or 0.016))
    local trail = projectile._shortPixelTrail or {}
    projectile._shortPixelTrail = trail
    local prev = projectile._shortPixelTrailLast
    if prev then
        local dx,dy = x-prev.x,y-prev.y
        if dx*dx+dy*dy > 16 and dx*dx+dy*dy < (GAME_W*0.25)^2 then
            -- Dodatkowy punkt miedzy klatkami zapobiega dziurom przy szybkim locie.
            trail[#trail+1] = {x=prev.x+dx*0.45,y=prev.y+dy*0.45,age=0}
            trail[#trail+1] = {x=prev.x+dx*0.85,y=prev.y+dy*0.85,age=0}
        end
    end
    projectile._shortPixelTrailLast = {x=x,y=y}
    pushStyle()
    rectMode(CENTER)
    noStroke()
    for i=#trail,1,-1 do
        local q=trail[i]
        q.age=q.age+dt
        if q.age>=0.22 then
            table.remove(trail,i)
        else
            local t=q.age/0.22
            local size=25-15*t
            local c=palette[((i-1)%#palette)+1]
            fill(c[1],c[2],c[3],math.floor(175*(1-t)))
            rect(q.x,q.y,size,size)
        end
    end
    popStyle()
end

BigBertha = class()

FRANCO_BOOM_AUDIO = FRANCO_BOOM_AUDIO or {
    lastGlobalTime = -999,
    globalCooldown = 0.34,
    chance = 0.60
}

local function francoBoomNow()
    if ElapsedTime then return ElapsedTime end
    if os and os.clock then return os.clock() end
    return 0
end

local function tryPlayFrancoBoomSound()
    if not sound or not asset then
        return false
    end

    local now = francoBoomNow()
    local state = FRANCO_BOOM_AUDIO

    if now - (state.lastGlobalTime or -999) < (state.globalCooldown or 0.34) then
        return false
    end

    -- Przy wielu Franco nie gramy kazdego wybuchu.
    -- Pierwszy po dluzszej ciszy ma pewnosc odtworzenia, kolejne sa losowane.
    local longSilence = now - (state.lastGlobalTime or -999) >= 0.90
    if not longSilence and math.random() >= (state.chance or 0.60) then
        return false
    end

    local ok = playCombatExplosionSound and playCombatExplosionSound()

    if not ok then
        return false
    end

    state.lastGlobalTime = now
    return true
end

function BigBertha:init(
    owner,
    targetX,
    targetY,
    enemies,
    damage
)
    self.owner = owner
    self.enemies = enemies or {}
    self.damage = math.max(20, tonumber(damage) or 20)

    self.x = owner and owner.x or 0
    self.y = owner and owner.y + GAME_H * 0.045 or 0

    self.startX = self.x
    self.startY = self.y

    self.targetX = targetX or self.x
    self.targetY = targetY or self.y

    if EnemyFence and EnemyFence.pavelCoverAimPoint then
        self.targetX,self.targetY=EnemyFence.pavelCoverAimPoint(
            self.enemies,self.targetX,self.targetY,owner)
    end

    ------------------------------------------------
    -- LOT
    --
    -- Ta sama prędkość co Bottle.lua,
    -- parabola odrobinę wyższa.
    ------------------------------------------------
    self.flightSpeed = GAME_W * 0.58
    self.flightTimer = 0

    local dx = self.targetX - self.startX
    local dy = self.targetY - self.startY

    local distance =
        math.sqrt(dx * dx + dy * dy)

    self.flightDuration =
        math.max(
            0.28,
            distance / self.flightSpeed
        )

    self.arcHeight =
        math.min(
            GAME_H * 0.075,
            distance * 0.20
        )

    self.rotation = 0
    self.rotationSpeed = 600

    ------------------------------------------------
    -- AOE
    ------------------------------------------------
    -- Taki sam zasieg jak duze pole Anny.
    -- Logical game pixels (arena 2560 x 1440).
    self.blastRadius = 240
    self.blastCoreRadius = 60
    self.blastEdgeFactor = 0.25
    self.radiusX = self.blastRadius
    self.radiusY = self.blastRadius

    self.didDamage = false

    ------------------------------------------------
    -- GRAFIKI
    ------------------------------------------------
    self.flightFrame = asset.big_bertha

    self.smokeFrames = {
        asset.blast_01,
        asset.blast_02,
        asset.blast_03,
        asset.blast_04,
        asset.blast_05
    }

    self.smokeFrame = 1
    self.smokeTimer = 0
    self.smokeFrameTime = 0.10

    self.state = "flight"
    self.removed = false

    -- Skala lecącego pocisku bez zmian.
    self.scale = 1.0

    -- Skala efektu wybuchu blast_01..05.
    self.blastScale = 1.5

    ------------------------------------------------
    -- ZAPALONA BIG BERTHA: PIKSELOWE ISKRY
    --
    -- Pojawiaja sie dopiero w koncowej czesci lotu.
    -- Po wybuchu sa natychmiast usuwane.
    ------------------------------------------------
    self.sparks = {}
    self.sparkTimer = 0
    self.sparkInterval = 0.035
    self.sparkColorIndex = 0
    self.sparkStartProgress = 0.52

    ------------------------------------------------
    -- ODBICIE PRZEZ BYKA
    ------------------------------------------------

    self.bykDeflectChecked = false
    self.bykDeflectPending = false
    -- Bezpiecznik jak w Brick.lua: Byk odbija po 0.16 s; jesli odbicie
    -- nie nastapi (Byk przerwany / usuniety), Bertha nie wisi w powietrzu.
    self.bykDeflectPendingTimer = 0
    self.bykDeflectPendingTimeout = 0.45

    self.reflected = false
    self.reflectedTarget = nil
    self.reflectedHeroes = nil

    -- true = po odbiciu wybuch ma ranić HERO
    self.damageHeroes = false

    -- false = bezpieczny tor, wybuch tylko wizualny
    self.safeReflection = false

    ------------------------------------------------
    -- ODBICIE W KAMERĘ
    ------------------------------------------------

    self.cameraReflection = false
    self.cameraElapsed = 0
    self.cameraDuration = 0.58

    self.cameraStartX = 0
    self.cameraStartY = 0

    -- Losowy punkt wybuchu "przed ekranem".
    self.cameraTargetX = 0
    self.cameraTargetY = 0

    self.cameraScale = 1.0
    self.cameraEndScale = 5.2

    self.cameraDriftDirection = 1
    self.cameraDriftAmount = GAME_W * 0.05
    self.cameraRiseAmount = GAME_H * 0.10

    -- Wybuch przed kamerą jest znacznie większy.
    self.cameraBlastScale = 3.8
end

function BigBertha:startReflectionToHero(
    x,
    y,
    hero,
    heroes
)

    if
        self.state ~= "flight"
        or
        not hero
    then
        return false
    end

    self.bykDeflectPending = false
    self.reflected = true
    self.reflectedTarget = hero
    self.reflectedHeroes = heroes or {}
    self.damageHeroes = true
    self.safeReflection = false

    self.startX = x
    self.startY = y
    self.x = x
    self.y = y

    self.targetX = hero.x
    self.targetY = hero.y

    self.flightTimer = 0

    local dx =
        self.targetX -
        self.startX

    local dy =
        self.targetY -
        self.startY

    local distance =
        math.sqrt(
            dx * dx +
            dy * dy
        )

    -- zachowuje ciężką prędkość Big Berthy
    self.flightDuration =
        math.max(
            0.28,
            distance /
            self.flightSpeed
        )

    -- ciężka, ale wyraźna parabola
    self.arcHeight =
        math.min(
            GAME_H * 0.085,
            distance * 0.22
        )

    self.state = "flight"

    return true
end


function BigBertha:startSafeReflection(
    x,
    y,
    direction
)

    if self.state ~= "flight" then
        return false
    end

    self.bykDeflectPending = false
    self.reflected = true
    self.reflectedTarget = nil
    self.reflectedHeroes = nil
    self.damageHeroes = false
    self.safeReflection = true

    self.startX = x
    self.startY = y
    self.x = x
    self.y = y

    local side =
        direction or 1

    self.targetX =
        x +
        side *
        GAME_W * 0.28

    self.targetY =
        y +
        GAME_H * 0.18

    self.flightTimer = 0

    local dx =
        self.targetX -
        self.startX

    local dy =
        self.targetY -
        self.startY

    local distance =
        math.sqrt(
            dx * dx +
            dy * dy
        )

    self.flightDuration =
        math.max(
            0.32,
            distance /
            self.flightSpeed
        )

    self.arcHeight =
        GAME_H * 0.105

    self.state = "flight"

    return true
end


function BigBertha:startReflectionToCamera(
    x,
    y
)

    if self.state ~= "flight" then
        return false
    end

    self.bykDeflectPending = false

    self.reflected = true
    self.reflectedTarget = nil
    self.reflectedHeroes = nil

    self.damageHeroes = false
    self.safeReflection = true

    self.cameraReflection = true
    self.cameraElapsed = 0

    self.cameraStartX = x
    self.cameraStartY = y

    ------------------------------------------------
    -- LOSOWY PUNKT "PRZED NOSEM"
    --
    -- Duży obszar ekranu, jak zaznaczone X na screenie:
    -- od lewej do prawej i od środka wysoko w górę.
    ------------------------------------------------

    self.cameraTargetX =
        GAME_W *
        (
            0.12 +
            math.random() * 0.76
        )

    self.cameraTargetY =
        GAME_H *
        (
            0.48 +
            math.random() * 0.30
        )

    self.x = x
    self.y = y

    self.cameraScale = 1.0

    if math.random() < 0.5 then
        self.cameraDriftDirection = -1
    else
        self.cameraDriftDirection = 1
    end

    self.cameraDriftAmount =
        GAME_W *
        (
            0.035 +
            math.random() * 0.060
        )

    self.cameraRiseAmount =
        GAME_H *
        (
            0.070 +
            math.random() * 0.080
        )

    self.state = "camera_flight"

    return true
end


function BigBertha:updateCameraFlight(dt)

    self.cameraElapsed =
        self.cameraElapsed + dt

    local t =
        math.min(
            self.cameraElapsed /
            self.cameraDuration,
            1
        )

    ------------------------------------------------
    -- LOT DO LOSOWEGO PUNKTU NA EKRANIE
    ------------------------------------------------

    local easeT =
        t * t *
        (
            3 -
            2 * t
        )

    self.x =
        self.cameraStartX +
        (
            self.cameraTargetX -
            self.cameraStartX
        ) *
        easeT

    self.y =
        self.cameraStartY +
        (
            self.cameraTargetY -
            self.cameraStartY
        ) *
        easeT

    -- Lekki dodatkowy łuk ku górze.
    self.y =
        self.y +
        math.sin(
            math.pi * t
        ) *
        GAME_H * 0.045

    self.rotation =
        self.rotation +
        self.rotationSpeed *
        1.8 *
        dt

    self.cameraScale =
        1.0 +
        (
            self.cameraEndScale -
            1.0
        ) *
        t * t

    if t >= 1 then

        -- Wybuch tuż przed kamerą.
        self.cameraReflection = false
        self.safeReflection = true
        self.damageHeroes = false

        self.state = "smoke"
        self.smokeFrame = 1
        self.smokeTimer = 0
    end
end



function BigBertha:spawnSpark()

    self.sparkColorIndex =
        (self.sparkColorIndex or 0) + 1

    local isYellow =
        self.sparkColorIndex % 2 == 0

    table.insert(
        self.sparks,
        {
            x = self.x + math.random(-8, 8),
            y = self.y + math.random(-7, 7),

            vx = math.random(-70, 35),
            vy = math.random(-35, 75),

            life = 0.18 + math.random() * 0.18,
            age = 0,

            size = math.random(5, 8),

            r = 255,
            g = isYellow and 210 or 55,
            b = isYellow and 35 or 20
        }
    )
end


function BigBertha:updateSparks(dt, progress)

    self.sparkTimer =
        (self.sparkTimer or 0) + dt

    if
        self.state == "flight"
        and
        progress
        and
        progress >= (self.sparkStartProgress or 0.52)
        and
        progress < 1
    then

        while
            self.sparkTimer >=
            (self.sparkInterval or 0.035)
        do
            self.sparkTimer =
                self.sparkTimer -
                (self.sparkInterval or 0.035)

            self:spawnSpark()
        end
    else
        self.sparkTimer = 0
    end

    for i = #self.sparks, 1, -1 do
        local p = self.sparks[i]

        p.age = p.age + dt

        if p.age >= p.life then
            table.remove(self.sparks, i)
        else
            p.x = p.x + p.vx * dt
            p.y = p.y + p.vy * dt

            p.vy = p.vy - 180 * dt
        end
    end
end


function BigBertha:drawSparks()

    if
        not self.sparks
        or
        #self.sparks <= 0
    then
        return
    end

    pushStyle()
    noStroke()
    rectMode(CENTER)

    for _, p in ipairs(self.sparks) do

        local alpha =
            255 *
            math.max(
                0,
                1 - p.age / p.life
            )

        fill(
            p.r,
            p.g,
            p.b,
            alpha
        )

        rect(
            p.x,
            p.y,
            p.size,
            p.size
        )
    end

    popStyle()
end

-- Scale the final upgraded hit, including flat damage, before shield handling.
function BigBertha:getBlastDamageFactor(x,y)
    local radius = self.blastRadius or 240
    local core = self.blastCoreRadius or 60
    local edge = self.blastEdgeFactor or 0.25
    local dx,dy = x-self.x,y-self.y
    local distanceSquared = dx*dx+dy*dy
    if distanceSquared > radius*radius then return nil end
    local distance = math.sqrt(distanceSquared)
    if distance <= core then return 1 end
    return 1-(1-edge)*(distance-core)/(radius-core)
end

function BigBertha:explode()

    if self.didDamage then
        return
    end

    self.didDamage = true

    ------------------------------------------------
    -- AUDIO WYBUCHU FRANCO
    -- Globalny limiter obejmuje wszystkie jednostki Franco / ARTYLERIE.
    -- Safe reflection bez faktycznego wybuchu pozostaje bez dzwieku.
    ------------------------------------------------
    if not self.safeReflection or self.damageHeroes then
        tryPlayFrancoBoomSound()
    end

    -- Po wybuchu lont/iskry natychmiast znikaja.
    self.sparks = {}
    self.sparkTimer = 0


    ------------------------------------------------
    -- ODBITA BERTHA -> HERO
    ------------------------------------------------

    if self.damageHeroes then

        for _, hero in ipairs(
            self.reflectedHeroes or {}
        ) do

            if
                hero
                and
                hero.isAlive
                and
                hero:isAlive()
                and
                hero.team == "hero"
            then

                local blastFactor = self:getBlastDamageFactor(hero.x,hero.y)
                if blastFactor then
                    -- Bertha z pakietu: centrum = damage, reszta wybuchu = areaDamage.
                    local amount,falloff = self.damage,blastFactor
                    if self.areaDamage then
                        if blastFactor < 1 then amount = self.areaDamage end
                        falloff = nil
                    end

                    if combatSystem then

                        combatSystem:damage(
                            hero,
                            {
                                amount = amount,
                                bigBerthaFalloff = falloff,
                                source = self.owner,
                                type = "aoe"
                            }
                        )
                    end
                end
            end
        end


    ------------------------------------------------
    -- NORMALNA BERTHA FRANCO -> ENEMY
    ------------------------------------------------

    elseif not self.safeReflection then

        local coverBlast = EnemyFence and EnemyFence.snapshotPavelCoverBlast
            and EnemyFence.snapshotPavelCoverBlast(self.enemies,self.owner) or nil
        for _, enemy in ipairs(
            self.enemies or {}
        ) do

            if
                enemy
                and
                enemy.isAlive
                and
                enemy:isAlive()
                and
                enemy.team == "enemy"
            then

                local blastFactor = self:getBlastDamageFactor(enemy.x,enemy.y)
                if blastFactor then

                    if combatSystem then

                        combatSystem:damage(
                            enemy,
                            {
                                amount = self.damage,
                                bigBerthaFalloff = blastFactor,
                                source = self.owner,
                                type = "aoe",
                                pavelCoverBlast = coverBlast
                            }
                        )
                    end
                end
            end
        end
    end


    ------------------------------------------------
    -- PIXEL FIRE BURST: Franco / ARTYLERIA
    ------------------------------------------------
    if groundBlood and groundBlood.spawnFireBurst
    and not self.damageHeroes and not self.safeReflection then
        local power = self.artilleryProjectile and 1.45 or 1.00
        groundBlood:spawnFireBurst(self.x,self.y,power,self.damage)
    end


    if combatText then

        combatText:add(
            self.x,
            self.y + GAME_H * 0.045,
            "BOOOM",
            "boom"
        )
    end


    self.state = "smoke"
    self.smokeFrame = 1
    self.smokeTimer = 0
end


function BigBertha:updateFlight(dt)

    ------------------------------------------------
    -- ODBITA BERTHA ŚLEDZI WYBRANEGO HERO
    ------------------------------------------------

    if
        self.reflected
        and
        self.damageHeroes
        and
        self.reflectedTarget
        and
        self.reflectedTarget.isAlive
        and
        self.reflectedTarget:isAlive()
    then

        self.targetX =
            self.reflectedTarget.x

        self.targetY =
            self.reflectedTarget.y
    end


    self.flightTimer = self.flightTimer + dt

    if self.bykDeflectPending then
        self.bykDeflectPendingTimer = (self.bykDeflectPendingTimer or 0) + dt
        if self.bykDeflectPendingTimer >= (self.bykDeflectPendingTimeout or 0.45) then
            -- Odbicie nie przyszlo: leci/wybucha normalnie.
            self.bykDeflectPending = false
            self.bykDeflectPendingTimer = 0
        end
    else
        self.bykDeflectPendingTimer = 0
    end

    local progress =
        math.min(
            self.flightTimer /
            self.flightDuration,
            1
        )

    self:updateSparks(
        dt,
        progress
    )

    self.rotation =
        self.rotation +
        self.rotationSpeed * dt

    self.x =
        self.startX +
        (self.targetX - self.startX) *
        progress

    local baseY =
        self.startY +
        (self.targetY - self.startY) *
        progress

    local arc =
        4 *
        self.arcHeight *
        progress *
        (1 - progress)

    self.y =
        baseY +
        arc

    if progress >= 1 then

        if self.bykDeflectPending then
            return
        end

        self.x = self.targetX
        self.y = self.targetY
        self:explode()
    end
end

function BigBertha:updateSmoke(dt)
    self.smokeTimer = self.smokeTimer + dt

    if self.smokeTimer >= self.smokeFrameTime then
        self.smokeTimer =
            self.smokeTimer -
            self.smokeFrameTime

        self.smokeFrame =
            self.smokeFrame + 1

        if self.smokeFrame >
        #self.smokeFrames then
            self.removed = true
        end
    end
end

function BigBertha:update(dt)
    if self.removed then return end

    if self.state == "flight" then
        self:updateFlight(dt)

    elseif self.state == "camera_flight" then
        self:updateCameraFlight(dt)

    elseif self.state == "smoke" then
        self:updateSmoke(dt)
    end
end

function BigBertha:draw()
    if self.removed then return end
    if self.state == "flight" or self.state == "camera_flight" then
        drawProjectileFlightTrail(self, {{255,202,35},{226,56,25}})
    else
        self._shortPixelTrail = nil
        self._shortPixelTrailLast = nil
    end


    -- Iskry sa w swiecie gry, niezaleznie od obrotu sprite'a.
    self:drawSparks()

    local img = nil

    if
        self.state == "flight"
        or
        self.state == "camera_flight"
    then
        img = self.flightFrame

    elseif self.state == "smoke" then
        img = self.smokeFrames[self.smokeFrame]
    end

    if not img then return end

    pushMatrix()
    pushStyle()

    translate(self.x, self.y)

    if
        self.state == "flight"
        or
        self.state == "camera_flight"
    then
        rotate(self.rotation)
    end

    if self.state == "smoke" then

        if self.safeReflection then
            scale(self.cameraBlastScale * (EFFECT_VISUAL_SCALE or 2.00))
        else
            scale(self.blastScale * (EFFECT_VISUAL_SCALE or 2.00))
        end

    elseif self.state == "camera_flight" then

        scale(self.cameraScale * (EFFECT_VISUAL_SCALE or 2.00))

    else

        scale(self.scale * (EFFECT_VISUAL_SCALE or 2.00))
    end

    sprite(img, 0, 0)

    popStyle()
    popMatrix()
end
