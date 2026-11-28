-- GasGrenade.lua | 2026-11-28
-- Hooligan Numer Jeden by Tomasz Ortyl
-- DEFLECT FIX | nearest Sasha in range deflects; deflected gas stuns everyone inside (HERO + ENEMY)
-- Granat gazowy Pana Andrzeja.
-- Osobny obiekt projectile jak Bottle / Brick:
-- lot po paraboli -> ladowanie -> granat zostaje na ziemi -> 10 s gazu.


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

GasGrenade = class()

local GAS_COLORS = {
    {92,92,92},
    {128,128,128},
    {166,166,166},
    {208,208,208},
    {244,244,244},
    {255,255,255}
}

local GAS_SIZES = {30,21,15,9}

local function gasClamp(v,a,b)
    return math.max(a,math.min(b,v))
end

local function gasAlive(unit)
    return unit
        and not unit.removed
        and unit.isAlive
        and unit:isAlive()
end

function GasGrenade:init(owner,targetX,targetY)
    self.owner = owner
    self.team = "enemy"

    ------------------------------------------------
    -- START / TARGET
    ------------------------------------------------
    self.x = owner and owner.x or GAME_W * 0.80
    self.y = owner and (owner.y + GAME_H * 0.040) or GAME_H * 0.50

    self.startX = self.x
    self.startY = self.y

    self.targetX = targetX or (self.x - GAME_W * 0.22)
    self.targetY = gasClamp(
        targetY or self.y,
        StageLayout and StageLayout.moveMinY or GAME_H*0.15,
        StageLayout and StageLayout.moveMaxY or GAME_H*0.85
    )

    ------------------------------------------------
    -- LOT - zgodnie z Bottle / Brick
    ------------------------------------------------
    local dx = self.targetX - self.startX
    local dy = self.targetY - self.startY
    local distance = math.sqrt(dx*dx + dy*dy)

    self.flightSpeed = GAME_W * 0.50
    self.flightTimer = 0
    self.flightDuration = math.max(0.30,distance / self.flightSpeed)

    -- Mocniejsza parabola niz butelka: granat ma byc bardzo czytelny.
    self.arcHeight = math.min(
        GAME_H * 0.105,
        distance * 0.22
    )

    self.rotation = 0
    self.rotationSpeed = 540
    self.groundY = self.startY

    ------------------------------------------------
    -- GRAFIKA
    -- Asset jest przygotowany w skali postaci.
    ------------------------------------------------
    self.image = asset.pand_granate
    self.scale = (owner and owner.scale) or 1.50

    ------------------------------------------------
    -- GAZ
    ------------------------------------------------
    -- Gaz Pana Andrzeja: 10 s, 6 DMG/s (bylo 4) + STUN 2 s po wyladowaniu.
    self.gasDuration = 10.0
    self.gasTimer = 0
    self.tickTimer = 0
    self.tickInterval = 1.0
    self.damagePerTick = 6

    ------------------------------------------------
    -- BOLO BOSS GAS
    --
    -- Ta sama grafika i obszar co gaz Pana Andrzeja,
    -- ale 5 s, 4 DMG/s i jednorazowy STUN 2 s po ladowaniu.
    ------------------------------------------------
    self.boloBossGas =
        owner
        and owner.unitType == "bolo"
        or false

    -- STUN 2 s po wyladowaniu: Bolo i (od teraz) Pan Andrzej.
    self.boloStunDuration = 2.0

    self.boloStunnedHeroes = {}

    if self.boloBossGas then
        self.gasDuration = 5.0
        self.damagePerTick = 4
    end

    self.radiusX = GAME_W * 0.115
    self.radiusY = GAME_H * 0.145

    -- Wizualny gaz moze szerzej wyjsc poza damage area.
    self.visualRadiusX = GAME_W * 0.185
    self.visualRadiusY = GAME_H * 0.235

    self.particles = {}
    self.emitTimer = 0
    self.emitInterval = 0.10

    self.state = "flight"
    self.removed = false

    ------------------------------------------------
    -- SASHA / ODBICIE
    ------------------------------------------------
    self.sashaDeflectChecked = false
    self.wasDeflectedBySasha = false
    self.deflectedBy = nil

    -- Po odbiciu granat leci niska parabola i po ladowaniu
    -- jeszcze krotko toczy sie w prawo.
    self.rollTimer = 0
    self.rollDuration = 0.28
    self.rollStartX = nil
    self.rollTargetX = nil
end

function GasGrenade:createParticle(initial)
    local c = GAS_COLORS[math.random(1,#GAS_COLORS)]

    local roll = math.random(1,100)
    local size
    if roll <= 20 then
        size = GAS_SIZES[1]
    elseif roll <= 48 then
        size = GAS_SIZES[2]
    elseif roll <= 78 then
        size = GAS_SIZES[3]
    else
        size = GAS_SIZES[4]
    end

    -- Gaz wychodzi Z GRANATU, a nie pojawia sie od razu jako gotowa plama.
    -- Kierunki tworza kilka szerokich "jezykow": lewo / srodek / prawo.
    local lane = math.random(1,100)
    local vx
    if lane <= 28 then
        vx = math.random(-125,-48)
    elseif lane <= 72 then
        vx = math.random(-38,38)
    else
        vx = math.random(48,125)
    end

    local vy = math.random(58,138)
    local age = initial and math.random()*1.35 or 0

    -- Przy pierwszym buchnieciu czesc czastek jest juz "w drodze",
    -- zeby chmura od razu byla czytelna, ale wszystkie wychodza z punktu granatu.
    local travel = age * (0.62 + math.random()*0.18)

    return {
        x = self.targetX + vx * travel,
        y = self.targetY + GAME_H*0.018 + vy * travel,
        vx = vx,
        vy = vy,
        sizePx = size,
        r = c[1],
        g = c[2],
        b = c[3],
        alpha = math.random(110,180),
        age = age,
        maxAge = 1.75 + math.random()*1.35
    }
end

function GasGrenade:respawnParticle(p)
    local fresh = self:createParticle(false)
    for k,v in pairs(fresh) do
        p[k] = v
    end
end

function GasGrenade:isIzzy(hero)

    return hero == izzy
        or hero.unitType == "izzy"
        or hero.summonType == "izzy"
end


function GasGrenade:stunUnit(unit)
    local duration = self.boloStunDuration or 2.0
    if statusSystem and statusSystem.applyStun then
        statusSystem:applyStun(unit,{duration = duration},self.deflectedBy or self.owner)
    else
        unit.stunTimer = math.max(unit.stunTimer or 0,duration)
    end
    if combatText then
        combatText:add(unit.x,unit.y + GAME_H * 0.075,"STUN","stun")
    end
end

-- Ogluszenie przy ladowaniu. Zwykly granat: tylko HERO w chmurze.
-- Granat odbity przez Sashe: wszyscy w zasiegu, HERO i ENEMY (bez Izzy).
function GasGrenade:applyBoloLandingStun()

    if (self.boloStunDuration or 0) <= 0 then
        return
    end

    self.boloStunnedHeroes =
        self.boloStunnedHeroes
        or {}
    local stunned = self.boloStunnedHeroes

    for _,hero in ipairs(heroes or {}) do
        if
            gasAlive(hero)
            and not self:isIzzy(hero)
            and self:isHeroInside(hero)
            and not stunned[hero]
        then
            stunned[hero] = true
            self:stunUnit(hero)
        end
    end

    if self.wasDeflectedBySasha then
        for _,enemy in ipairs(enemies or {}) do
            if self:isEnemyInside(enemy) and not stunned[enemy] then
                stunned[enemy] = true
                self:stunUnit(enemy)
            end
        end
    end
end


function GasGrenade:respawnParticle(p)
    local fresh = self:createParticle(false)
    for k,v in pairs(fresh) do
        p[k] = v
    end
end

function GasGrenade:isIzzy(hero)

    return hero == izzy
        or hero.unitType == "izzy"
        or hero.summonType == "izzy"
end


function GasGrenade:applyBoloLandingStun()

    if (self.boloStunDuration or 0) <= 0 then
        return
    end

    self.boloStunnedHeroes =
        self.boloStunnedHeroes
        or {}

    for _,hero in ipairs(heroes or {}) do

        if
            gasAlive(hero)
            and not self:isIzzy(hero)
            and self:isHeroInside(hero)
            and not self.boloStunnedHeroes[hero]
        then

            self.boloStunnedHeroes[hero] = true

            if
                statusSystem
                and statusSystem.applyStun
            then
                statusSystem:applyStun(
                    hero,
                    {
                        duration =
                            self.boloStunDuration
                            or 2.0
                    },
                    self.owner
                )

            else
                hero.stunTimer =
                    math.max(
                        hero.stunTimer or 0,
                        self.boloStunDuration
                        or 2.0
                    )
            end

            if combatText then
                combatText:add(
                    hero.x,
                    hero.y + GAME_H * 0.075,
                    "STUN",
                    "stun"
                )
            end
        end
    end
end


function GasGrenade:land()
    self.state = "gas"
    self.x = self.targetX
    self.y = self.targetY
    self.groundY = self.targetY
    self.rotation = -8
    self.gasTimer = 0
    self.tickTimer = 0
    self.emitTimer = 0

    -- Od razu gesty oblok, potem stale bucha z granatu.
    self.particles = {}
    for _=1,110 do
        table.insert(self.particles,self:createParticle(true))
    end

    -- BOLO: natychmiastowy jednorazowy STUN.
    -- Pierwsze -4 pojawi sie dopiero przy ticku gazu po 1 s,
    -- wiec komunikaty sa czytelnie rozdzielone.
    self:applyBoloLandingStun()
end

function GasGrenade:isHeroInside(hero)
    if not gasAlive(hero) then return false end

    local dx = ((hero.x or 0) - self.targetX) / math.max(1,self.radiusX)
    local dy = ((hero.y or 0) - self.targetY) / math.max(1,self.radiusY)

    return dx*dx + dy*dy <= 1.0
end

function GasGrenade:damageHero(hero)
    if not hero then return end

    -- Izzy pozostaje calkowicie odporny na oba warianty gazu.
    if self:isIzzy(hero) then
        return
    end

    if not self:isHeroInside(hero) then return end

    if combatSystem then
        combatSystem:damage(
            hero,
            {
                amount = self.damagePerTick,
                source = self.owner,
                type = "gas",
                panAndrzejGas = not self.boloBossGas,
                boloBossGas = self.boloBossGas
            }
        )
    elseif hero.takeDamage then
        hero:takeDamage(
            self.damagePerTick,
            {
                source = self.owner,
                type = "gas",
                panAndrzejGas = not self.boloBossGas,
                boloBossGas = self.boloBossGas
            }
        )
    end
end


function GasGrenade:isEnemyInside(enemy)
    if not gasAlive(enemy) then return false end

    local dx = ((enemy.x or 0) - self.targetX) / math.max(1,self.radiusX)
    local dy = ((enemy.y or 0) - self.targetY) / math.max(1,self.radiusY)

    return dx*dx + dy*dy <= 1.0
end


function GasGrenade:damageEnemy(enemy)
    if not self:isEnemyInside(enemy) then return end

    if combatSystem then
        combatSystem:damage(
            enemy,
            {
                amount = self.damagePerTick,
                source = self.deflectedBy or self.owner,
                type = "gas",
                panAndrzejGas = true,
                sashaGasDeflect = true
            }
        )
    elseif enemy.takeDamage then
        enemy:takeDamage(
            self.damagePerTick,
            {
                source = self.deflectedBy or self.owner,
                type = "gas",
                panAndrzejGas = true,
                sashaGasDeflect = true
            }
        )
    end
end


function GasGrenade:applyEnemyGasTick()
    for _,enemy in ipairs(enemies or {}) do
        self:damageEnemy(enemy)
    end
end


-- Najblizsza Sasha w zasiegu kija (przy kilku Saszach kazda moze odbic).
function GasGrenade:findSashaForDeflect()
    local hitX = GAME_W * 0.045
    local hitY = GAME_H * 0.085
    local best,bestD = nil,nil
    for _,hero in ipairs(heroes or {}) do
        if gasAlive(hero)
        and (hero.unitType == "sasha" or hero.summonType == "sasha")
        then
            local dx = math.abs((self.x or 0) - (hero.x or 0))
            local dy = math.abs((self.y or 0) - (hero.y or 0))
            if dx <= hitX and dy <= hitY then
                local d = dx*dx + dy*dy
                if not bestD or d < bestD then best,bestD = hero,d end
            end
        end
    end
    return best
end


function GasGrenade:trySashaDeflect()

    -- BOSS GAS Bolo nie jest odbijany przez Sasze.
    -- Ma pelnic role ochrony Bolo przed burstem RANGED.
    if self.boloBossGas then
        return false
    end

    if self.wasDeflectedBySasha or self.sashaDeflectChecked then
        return false
    end

    -- Granat musi faktycznie przeleciec blisko ktorejs Saszy.
    local sasha = self:findSashaForDeflect()
    if not sasha then return false end

    -- Jedno losowanie na ten konkretny granat: 30%.
    self.sashaDeflectChecked = true

    if math.random() >= 0.30 then
        return false
    end

    if sasha.canDeflectGas and not sasha:canDeflectGas() then
        return false
    end

    if sasha.startGasDeflect and not sasha:startGasDeflect() then
        return false
    end

    self.wasDeflectedBySasha = true
    self.deflectedBy = sasha
    self.team = "hero_effect"

    -- Nowy start w punkcie kontaktu z kijem.
    self.startX = self.x
    self.startY = self.y
    self.flightTimer = 0

    -- Losowy punkt prawej polowy: od linii srodkowej do linii aktywacji ENEMY.
    local minX = GAME_W * 0.50
    local maxX = (StageLayout and StageLayout.combatRightX) or (GAME_W * 0.80)
    if maxX < minX then maxX = GAME_W * 0.80 end

    self.targetX = minX + math.random() * math.max(1,maxX-minX)

    local minY = (StageLayout and StageLayout.moveMinY) or GAME_H * 0.15
    local maxY = (StageLayout and StageLayout.moveMaxY) or GAME_H * 0.85
    self.targetY = minY + math.random() * math.max(1,maxY-minY)

    local rdx = self.targetX - self.startX
    local rdy = self.targetY - self.startY
    local distance = math.sqrt(rdx*rdx + rdy*rdy)

    self.flightSpeed = GAME_W * 0.66
    self.flightDuration = math.max(0.24,distance / self.flightSpeed)

    -- Niska parabola po odbiciu.
    self.arcHeight = math.min(
        GAME_H * 0.048,
        distance * 0.10
    )

    self.rotationSpeed = 680
    return true
end


function GasGrenade:applyGasTick(heroTargets)
    -- Odbity granat staje sie bronia HERO i wtedy gaz rani ENEMY.
    if self.wasDeflectedBySasha then
        self:applyEnemyGasTick()
        return
    end

    local seen = {}

    for _,hero in ipairs(heroTargets or {}) do
        if hero and not seen[hero] then
            seen[hero] = true
            self:damageHero(hero)
        end
    end

    -- Izzy jest odporny, wiec nie wymuszamy osobnego ticka na nim.
end


function GasGrenade:updateFlight(dt)
    self.flightTimer = self.flightTimer + dt

    local t = gasClamp(
        self.flightTimer / math.max(0.05,self.flightDuration),
        0,
        1
    )

    self.x = self.startX + (self.targetX-self.startX)*t

    self.groundY =
        self.startY +
        (self.targetY-self.startY)*t

    self.y =
        self.groundY +
        math.sin(t*math.pi)*self.arcHeight

    self.rotation = self.rotation + self.rotationSpeed*dt

    -- Sasha moze odbic lecacy granat tylko raz.
    -- Po udanym odbiciu parametry lotu zostaja przeliczone od punktu kontaktu.
    if not self.wasDeflectedBySasha then
        if self:trySashaDeflect() then
            return
        end
    end

    if t >= 1 then
        if self.wasDeflectedBySasha then
            self.state = "roll"
            self.x = self.targetX
            self.y = self.targetY
            self.groundY = self.targetY
            self.rollTimer = 0
            self.rollStartX = self.targetX

            local maxX = (StageLayout and StageLayout.combatRightX) or (GAME_W*0.80)
            self.rollTargetX = math.min(
                maxX,
                self.targetX + GAME_W * (0.025 + math.random()*0.035)
            )
        else
            self:land()
        end
    end
end


function GasGrenade:updateRoll(dt)
    self.rollTimer = (self.rollTimer or 0) + dt

    local t = gasClamp(
        self.rollTimer / math.max(0.05,self.rollDuration or 0.28),
        0,
        1
    )

    self.x = (self.rollStartX or self.x)
        + ((self.rollTargetX or self.x) - (self.rollStartX or self.x)) * t

    self.y = self.targetY
    self.groundY = self.targetY
    self.rotation = self.rotation + 760 * dt

    if t >= 1 then
        self.targetX = self.x
        self.targetY = self.y
        self:land()
    end
end

function GasGrenade:updateGas(dt,heroTargets)
    self.gasTimer = self.gasTimer + dt
    self.tickTimer = self.tickTimer + dt
    self.emitTimer = self.emitTimer + dt

    while self.tickTimer >= self.tickInterval do
        self.tickTimer = self.tickTimer - self.tickInterval
        self:applyGasTick(heroTargets)
    end

    -- Ciagle "buchanie" bezposrednio z lezacego granatu.
    while self.emitTimer >= self.emitInterval do
        self.emitTimer = self.emitTimer - self.emitInterval

        for _=1,6 do
            local p = self:createParticle(false)
            p.x = self.targetX + math.random(-8,8)
            p.y = self.targetY + GAME_H*0.018 + math.random(-4,7)
            p.alpha = math.random(130,195)
            table.insert(self.particles,p)
        end
    end

    for i=#self.particles,1,-1 do
        local p = self.particles[i]
        p.age = (p.age or 0) + dt
        p.x = (p.x or self.targetX) + (p.vx or 0)*dt
        p.y = (p.y or self.targetY) + (p.vy or 0)*dt

        -- Dym szeroko rozchodzi sie od granatu. Zwalnia dopiero po chwili,
        -- zeby duze piksele zdazyly zbudowac wyrazne promieniste smugi.
        p.vx = (p.vx or 0) * math.max(0,1-dt*0.24)
        p.vy = (p.vy or 0) * math.max(0,1-dt*0.18)

        local dx = ((p.x or 0)-self.targetX) / math.max(1,self.visualRadiusX)
        local dy = ((p.y or 0)-self.targetY) / math.max(1,self.visualRadiusY)

        if p.age >= (p.maxAge or 2.0) or dx*dx+dy*dy > 1.28 then
            table.remove(self.particles,i)
        end
    end

    if self.gasTimer >= self.gasDuration then
        self.removed = true
    end
end

function GasGrenade:update(dt,heroTargets)
    if self.removed then return end

    if self.state == "flight" then
        self:updateFlight(dt)
    elseif self.state == "roll" then
        self:updateRoll(dt)
    elseif self.state == "gas" then
        self:updateGas(dt,heroTargets)
    end
end

function GasGrenade:drawFlight()
    if not self.image then return end
    drawProjectileFlightTrail(self, {{245,247,250},{205,224,231}})


    -- Cien na ziemi pod lecacym granatem.
    pushStyle()
    ellipseMode(CENTER)
    noStroke()
    fill(0,0,0,65)
    ellipse(
        self.x,
        (self.groundY or self.y)-GAME_H*0.008,
        GAME_W*0.026,
        GAME_H*0.014
    )
    popStyle()

    pushMatrix()
    pushStyle()
    translate(self.x,self.y)
    rotate(self.rotation)
    scale(
        self.scale*(UNIT_VISUAL_SCALE or 2.20),
        self.scale*(UNIT_VISUAL_SCALE or 2.20)
    )
    tint(255,255)
    sprite(self.image,0,0)
    popStyle()
    popMatrix()
end


function GasGrenade:drawRoll()
    if not self.image then return end

    pushStyle()
    ellipseMode(CENTER)
    noStroke()
    fill(0,0,0,70)
    ellipse(
        self.x,
        self.y - GAME_H*0.008,
        GAME_W*0.028,
        GAME_H*0.014
    )
    popStyle()

    pushMatrix()
    pushStyle()
    translate(self.x,self.y)
    rotate(self.rotation or 0)
    scale(
        self.scale * (UNIT_VISUAL_SCALE or 2.20),
        self.scale * (UNIT_VISUAL_SCALE or 2.20)
    )
    tint(255,255)
    sprite(self.image,0,0)
    popStyle()
    popMatrix()
end


function GasGrenade:drawGas()
    local life = gasClamp(1-self.gasTimer/math.max(0.01,self.gasDuration),0,1)
    local fadeIn = gasClamp(self.gasTimer/0.45,0,1)
    local fadeOut = gasClamp(life/0.15,0,1)
    local alphaMul = fadeIn*fadeOut

    -- Lezacy granat pozostaje widoczny przez cale 10 s.
    if self.image then
        pushMatrix()
        pushStyle()
        translate(self.targetX,self.targetY-GAME_H*0.010)
        rotate(-8)
        scale(
            self.scale*(UNIT_VISUAL_SCALE or 2.20),
            self.scale*(UNIT_VISUAL_SCALE or 2.20)
        )
        tint(255,235)
        sprite(self.image,0,0)
        popStyle()
        popMatrix()
    end

    -- TYLKO PIXELE. Bez bialych/szarych elips i bez gladkiej mgly.
    pushStyle()
    rectMode(CENTER)
    noStroke()

    -- Jasny rdzen bezposrednio przy granacie.
    fill(255,255,255,125*alphaMul)
    rect(
        math.floor(self.targetX+0.5),
        math.floor(self.targetY+GAME_H*0.022+0.5),
        30,
        30
    )

    for _,p in ipairs(self.particles) do
        local particleLife = gasClamp(1-(p.age or 0)/math.max(0.01,p.maxAge or 2),0,1)
        fill(
            p.r or 220,
            p.g or 220,
            p.b or 220,
            (p.alpha or 140)*particleLife*alphaMul
        )
        local s = p.sizePx or 15
        rect(
            math.floor((p.x or 0)+0.5),
            math.floor((p.y or 0)+0.5),
            s,
            s
        )
    end

    popStyle()
end

function GasGrenade:draw()
    if self.removed then return end

    if self.state == "flight" then
        self:drawFlight()
    elseif self.state == "roll" then
        self:drawRoll()
    elseif self.state == "gas" then
        self:drawGas()
    end
end
