-- TeamManagerScreen.lua | 2026-12-08
-- Hooligan Numer Jeden by Tomasz Ortyl
-- ASSET WARNINGS | cancel_cl_x / cancel_cl_X read as asset["name"]: no Codea missing-asset warning
-- MODERN FIX | menu screens use clearScreenBlack() instead of background(0): in Codea modern background() no longer covered the game underneath
-- TEAM MANAGER V4 | no top BACK; GO same 75px style as RESET
-- TEAM MANAGER V3 | TEAM MANAGER title; RESET; MAX feedback; branding +30%
-- TEAM MANAGER V2 | real changes vs initial composition; same HERO restored = no change
-- TEAM MANAGER V1 | replace max 6 HERO, Tactical untouched
-- AWAY DAYS: HOOLIGAN REVENGE

TeamManagerScreen = class()


function TeamManagerScreen:init(heroDeck,onConfirm,onCancel,options)

    self.onConfirm = onConfirm
    self.onCancel = onCancel
    self.options = options or {}

    self.fontName = "VCROSDMono"

    -- Tlo jak w MAIN MENU: czern + ruchome ciemne piksele.
    self.backgroundPixels =
        MainMenu
        and MainMenu.createBackgroundPixels
        and MainMenu.createBackgroundPixels()
        or {}

    self.cardRenderer =
        BattleCardHUD
        and BattleCardHUD(
            nil,nil,nil,nil,nil
        )
        or nil

    ------------------------------------------------
    -- TYLKO ODBLOKOWANI HERO
    --
    -- TEAM MANAGER miedzy arenami ma korzystac z tych samych
    -- prawdziwych blokad co poczatkowy CHOOSE TEAM.
    -- Developer ODBLOKUJ WSZYSTKO nadal dziala przez AchievementManager.
    ------------------------------------------------
    self.heroIds = {}

    local rosterOrder =
        HeroRoster
        and HeroRoster.order
        or {
            "chudy",
            "alberto",
            "jobless",
            "sebix",
            "ojciec",
            "franco",
            "krakowiak",
            "wariat",
            "sasha",
            "szajba",
            "maria",
            "anna"
        }

    for _,id in ipairs(rosterOrder) do
        local unlocked = false

        if
            achievementManager
            and achievementManager.isHeroUnlocked
        then
            unlocked =
                achievementManager:isHeroUnlocked(id)
                == true
        elseif
            HeroRoster
            and HeroRoster.isUnlocked
        then
            unlocked =
                HeroRoster.isUnlocked(id)
                == true
        end

        if unlocked then
            table.insert(self.heroIds,id)
        end
    end

    -- Bezpiecznik: normalnie zawsze istnieja startowi HERO.
    -- Gdyby stan unlockow nie byl jeszcze zainicjalizowany,
    -- nie zostawiamy karuzeli z zerowa liczba kart.
    if #self.heroIds == 0 then
        for _,id in ipairs(rosterOrder) do
            local info =
                HeroRoster
                and HeroRoster.data
                and HeroRoster.data[id]
                or nil

            if info and info.startUnlocked == true then
                table.insert(self.heroIds,id)
            end
        end
    end

    self.maxHeroCopies = 6

    ------------------------------------------------
    -- ZACHOWUJEMY DOKLADNY ROZMIAR STARTOWEGO DECKU.
    ------------------------------------------------
    self.initialDeckSize =
        #(heroDeck or {})

    ------------------------------------------------
    -- TRYB TEAM MANAGERA
    --
    -- Domyslnie TEAM node na mapie = PELNA WYMIANA calego decku.
    -- Ekran przed zwykla/ELITE/BOSS arena przekazuje maxChanges=6.
    ------------------------------------------------
    self.maxChanges =
        math.max(
            0,
            math.floor(
                tonumber(self.options.maxChanges)
                or self.initialDeckSize
            )
        )

    self.fullExchange =
        self.options.fullExchange == true
        or self.maxChanges >= self.initialDeckSize

    self.heroDeck = {}
    self.heroCopies = {}
    self.initialHeroCopies = {}

    for _,id in ipairs(self.heroIds) do
        self.heroCopies[id] = 0
        self.initialHeroCopies[id] = 0
    end

    for _,id in ipairs(heroDeck or {}) do

        table.insert(
            self.heroDeck,
            id
        )

        self.heroCopies[id] =
            (self.heroCopies[id] or 0)
            +
            1

        self.initialHeroCopies[id] =
            (self.initialHeroCopies[id] or 0)
            +
            1
    end

    ------------------------------------------------
    -- changesUsed NIE liczy klikniec.
    -- To realna roznica wzgledem skladu wejsciowego.
    ------------------------------------------------
    self.changesUsed = 0
    self.pendingRemoved = 0

    self.heroCenterIndex = 3

    self.carouselCenterX = GAME_W * 0.5
    -- Karuzela dokladnie na srodku ekranu (w poziomie byla juz symetryczna).
    self.heroCarouselY = GAME_H * 0.5

    -- Te same proporcje kart HERO co w poczatkowym Team Select.
    self.heroCardW = 357.6
    self.heroCardH = 511.6
    self.heroStepX = 396.0
    self.edgeScale = 286.5 / 357.6
    self.sideScale = 1.00
    self.centerScale = 1.00

    self.slideDuration = 0.18
    self.heroSlide = nil
    self.time = 0
    self.cardTapPulse = {}

    -- Tytul w dwoch liniach (TEAM / MANAGER), 120 px.
    self.titleY = GAME_H - 115
    self.titleLineStep = 130

    self.leftArrow = {x=280,y=self.heroCarouselY,w=92,h=110}
    self.rightArrow = {x=2280,y=self.heroCarouselY,w=92,h=110}

    self.changeCounter = {
        x=GAME_W*0.5,y=self.heroCarouselY-395,w=900,h=110
    }
    self.heroCounter = {
        x=GAME_W*0.5,y=92,w=450,h=157.5
    }
    self.goButton = {
        x=GAME_W-220,y=92,w=382.5,h=157.5
    }

    self.resetButton = {
        x=220,
        y=92,
        w=382.5,
        h=157.5
    }

    self.maxFeedback = nil

    self.backButton = {
        x=105,y=GAME_H-90,w=150,h=105
    }
end


function TeamManagerScreen:wrapIndex(index,count)

    while index < 1 do
        index = index + count
    end

    while index > count do
        index = index - count
    end

    return index
end


function TeamManagerScreen:stablePhase(key)

    local hash = 0

    for i=1,#key do
        hash =
            (
                hash * 31
                +
                string.byte(key,i)
            )
            %
            100003
    end

    return
        (hash % 1000)
        /
        1000
        *
        math.pi
        *
        2
end


function TeamManagerScreen:isInside(px,py,r)

    if not r then
        return false
    end

    return
        px >= r.x-r.w*0.5
        and px <= r.x+r.w*0.5
        and py >= r.y-r.h*0.5
        and py <= r.y+r.h*0.5
end


function TeamManagerScreen:drawBackground()
    clearScreenBlack()
    if MainMenu and MainMenu.drawBackgroundPixels then
        MainMenu.drawBackgroundPixels(self)
    end
end


function TeamManagerScreen:drawOutlinedText(value,x,y,size,mainColor)

    pushStyle()

    font(self.fontName)
    fontSize(size)
    textMode(CENTER)

    fill(0,0,0,230)

    text(value,x-3,y)
    text(value,x+3,y)
    text(value,x,y-3)
    text(value,x,y+3)

    fill(
        mainColor
        or color(255)
    )

    text(value,x,y)

    popStyle()
end


-- Duzy tytul w dwoch liniach na srodku u gory.
-- Zwykly manager: bialy, delikatny puls.
-- Finalowy (pelna wymiana przed Bolo): czerwony, mocniejszy puls.
function TeamManagerScreen:drawTitle()
    local t = self.time or 0
    local final = self.fullExchange
    local pulse = final
        and (1 + 0.07 * math.sin(t * 4.2))
        or (1 + 0.03 * math.sin(t * 2.4))
    local size = 120 * pulse
    local mainColor = final
        and color(235, 30, 40, 200 + 55 * (0.5 + 0.5 * math.sin(t * 4.2)))
        or color(255)
    local step = self.titleLineStep or 130
    self:drawOutlinedText("TEAM", GAME_W * 0.5, self.titleY, size, mainColor)
    self:drawOutlinedText("MANAGER", GAME_W * 0.5, self.titleY - step, size, mainColor)
end


function TeamManagerScreen:getSlideOffset()

    if not self.heroSlide then
        return 0
    end

    local p =
        math.max(
            0,
            math.min(
                1,
                self.heroSlide.elapsed
                /
                self.heroSlide.duration
            )
        )

    local eased =
        1-(1-p)*(1-p)*(1-p)

    return
        self.heroSlide.direction
        *
        self.heroStepX
        *
        (1-eased)
end


function TeamManagerScreen:startScroll(direction)

    direction =
        direction < 0
        and -1
        or 1

    self.heroCenterIndex =
        self:wrapIndex(
            self.heroCenterIndex + direction,
            #self.heroIds
        )

    self.heroSlide = {
        elapsed = 0,
        duration = self.slideDuration,
        direction = direction
    }

    if playGameSound then
        playGameSound("ui_back_scroll_sound")
    end
end


function TeamManagerScreen:getCardFloat(id)

    local phase =
        self:stablePhase(id)

    return
        math.sin(
            self.time*1.7 + phase
        ) * 5.5,

        math.sin(
            self.time*1.15 + phase*0.73
        ) * 3.5,

        math.sin(
            self.time*1.3 + phase*1.11
        ) * 1.0
end


function TeamManagerScreen:getVisibleCards()
    local result={}
    local slideX=self:getSlideOffset()
    local slots={
        {offset=-2,x=523.5,scale=self.edgeScale},
        {offset=-1,x=884.0,scale=1.00},
        {offset= 0,x=1280.0,scale=1.00},
        {offset= 1,x=1676.0,scale=1.00},
        {offset= 2,x=2036.5,scale=self.edgeScale}
    }
    for _,slot in ipairs(slots) do
        local index=self:wrapIndex(self.heroCenterIndex+slot.offset,#self.heroIds)
        local id=self.heroIds[index]
        local fx,fy,fa=self:getCardFloat(id)
        table.insert(result,{
            id=id,index=index,offset=slot.offset,
            x=slot.x+slideX+fx,y=self.heroCarouselY+fy,
            w=self.heroCardW*slot.scale,h=self.heroCardH*slot.scale,
            angle=fa,scale=slot.scale
        })
    end
    table.sort(result,function(a,b)
        return math.abs(a.offset)>math.abs(b.offset)
    end)
    return result
end

function TeamManagerScreen:drawHeroFace(info)

    if not self.cardRenderer then
        return
    end

    local baseW =
        self.cardRenderer.CARD_W
        or 260

    local baseH =
        self.cardRenderer.CARD_H
        or 372

    local tap =
        self.cardTapPulse[info.id]
        or 0

    pushMatrix()

    translate(info.x,info.y)
    rotate(info.angle)

    scale(
        info.w/baseW*(1+0.07*tap),
        info.h/baseH*(1+0.07*tap)
    )

    translate(
        -baseW*0.5,
        -baseH*0.5
    )

    local savedRespect =
        respect

    respect = 999

    self.cardRenderer:
        drawHeroCardFace(
            info.id,
            nil
        )

    respect =
        savedRespect

    popMatrix()
end


function TeamManagerScreen:drawCancelIcon(info)

    local size =
        math.max(
            52,
            math.min(
                72,
                info.w * 0.20
            )
        )

    local x =
        info.x

    local y =
        info.y
        -
        info.h * 0.39

    pushStyle()

    rectMode(CENTER)
    noStroke()

    fill(0,0,0,220)

    rect(
        x,
        y,
        size+18,
        size+18
    )

    noFill()
    stroke(0,0,0,220)
    strokeWidth(5)

    rect(
        x,
        y,
        size+18,
        size+18
    )

    local cancelAsset =
        asset
        and
        (
            asset["cancel_cl_x"]
            or asset["cancel_cl_X"]
        )
        or nil

    if cancelAsset then

        spriteMode(CENTER)
        tint(30,230,240,255)

        sprite(
            cancelAsset,
            x,
            y,
            size,
            size
        )

        noTint()

    else

        stroke(30,230,240,255)
        strokeWidth(8)

        line(
            x-size*0.27,
            y-size*0.27,
            x+size*0.27,
            y+size*0.27
        )

        line(
            x-size*0.27,
            y+size*0.27,
            x+size*0.27,
            y-size*0.27
        )
    end

    popStyle()

    return {
        x=x,
        y=y,
        w=size+22,
        h=size+22
    }
end


function TeamManagerScreen:drawHeroOverlay(info)

    local count =
        self.heroCopies[info.id]
        or 0

    if count <= 0 then
        return
    end

    self:drawOutlinedText(
        tostring(count),
        info.x,
        info.y,
        100*info.scale,
        color(30,230,240)
    )

    info.cancelRect =
        self:drawCancelIcon(info)
end


function TeamManagerScreen:drawArrow(info,direction)

    local pulse =
        1
        +
        0.045
        *
        math.sin(
            self.time * 4.2
        )

    pushMatrix()

    translate(info.x,info.y)
    scale(pulse*direction,pulse)

    pushStyle()

    rectMode(CENTER)
    noStroke()

    local pixel = 18

    local shape = {
        {-2,0},
        {-1,1},
        {-1,-1},
        {0,2},
        {0,-2},
        {1,3},
        {1,-3}
    }

    fill(0,0,0,210)

    for _,p in ipairs(shape) do
        rect(
            p[1]*pixel+5,
            p[2]*pixel-5,
            pixel+8,
            pixel+8
        )
    end

    fill(255,215,25,255)

    for _,p in ipairs(shape) do
        rect(
            p[1]*pixel,
            p[2]*pixel,
            pixel,
            pixel
        )
    end

    popStyle()
    popMatrix()
end


-- Przycisk w stylu MAIN MENU: bialy prostokat + czarny napis
-- (nieaktywny: szary prostokat + ciemny napis).
function TeamManagerScreen:drawBottomButton(r,label,active)
    pushStyle()
    rectMode(CENTER)
    noStroke()
    if active == false then fill(85,85,85,255) else fill(255,255,255,255) end
    rect(r.x,r.y,r.w,r.h)
    if active == false then fill(25,25,25,255) else fill(0,0,0,255) end
    font(self.fontName)
    fontSize(66)
    textMode(CENTER)
    text(label,r.x,r.y)
    popStyle()
end


function TeamManagerScreen:showMaxFeedback(id,x,y)

    self.maxFeedback = {
        id=id,
        x=x or GAME_W*0.5,
        y=y or self.heroCarouselY,
        t=0,
        duration=0.85
    }

    if id then
        self.cardTapPulse[id] = 1
    end
end


function TeamManagerScreen:drawMaxFeedback()

    local m =
        self.maxFeedback

    if not m then
        return
    end

    local p =
        math.min(
            1,
            m.t/m.duration
        )

    self:drawOutlinedText(
        "MAX",
        m.x,
        m.y + 95*p,
        86,
        color(
            255,
            170,
            0,
            255*(1-p)
        )
    )
end


function TeamManagerScreen:resetToInitialTeam()

    self.heroDeck = {}
    self.heroCopies = {}

    for _,id in ipairs(self.heroIds) do
        self.heroCopies[id] = 0
    end

    for _,id in ipairs(self.heroIds) do

        local count =
            self.initialHeroCopies[id]
            or 0

        self.heroCopies[id] =
            count

        for i=1,count do
            table.insert(
                self.heroDeck,
                id
            )
        end
    end

    self.pendingRemoved = 0
    self.changesUsed = 0
    self.maxFeedback = nil
end


function TeamManagerScreen:drawCounter()

    local limit =
        self.maxChanges
        or 0

    local en = Localization and Localization.currentLanguage == "EN"
    local label =
        self.fullExchange
        and (en and "FULL TEAM SWAP   " or "PELNA WYMIANA TEAMU   ")
        or (en and ("SWAP UP TO "..tostring(limit).." HEROES   ")
            or ("ZMIEN DO "..tostring(limit).." HERO   "))

    self:drawOutlinedText(
        label
        ..tostring(self.changesUsed)
        .."/"
        ..tostring(limit),
        self.changeCounter.x,self.changeCounter.y,91,color(255)
    )

    -- Licznik HERO na bialej plytce z czarnym napisem (styl przyciskow MAIN MENU).
    local r=self.heroCounter
    pushStyle()
    rectMode(CENTER); noStroke()
    fill(255,255,255,255); rect(r.x,r.y,r.w,r.h)
    fill(0,0,0,255); font(self.fontName); fontSize(66); textMode(CENTER)
    text("HERO "..tostring(#self.heroDeck).."/"..tostring(self.initialDeckSize),r.x,r.y)
    popStyle()
end

function TeamManagerScreen:calculateRealChanges()

    ------------------------------------------------
    -- Przy takim samym rozmiarze decku:
    -- suma NADWYZEK wzgledem skladu poczatkowego
    -- = liczba faktycznie wymienionych kart HERO.
    --
    -- np. 2x SEBIX -> usun SEBIX -> dodaj SEBIX = 0 zmian
    --      2x SEBIX -> usun SEBIX -> dodaj CHUDY = 1 zmiana
    ------------------------------------------------
    local addedDifferent = 0

    for _,id in ipairs(self.heroIds) do

        local current =
            self.heroCopies[id]
            or 0

        local initial =
            self.initialHeroCopies[id]
            or 0

        if current > initial then

            addedDifferent =
                addedDifferent
                +
                (
                    current
                    -
                    initial
                )
        end
    end

    return addedDifferent
end


function TeamManagerScreen:refreshRealChanges()

    self.changesUsed =
        self:calculateRealChanges()

    return self.changesUsed
end


function TeamManagerScreen:isReady()

    self:refreshRealChanges()

    return
        self.pendingRemoved == 0
        and
        #self.heroDeck
        ==
        self.initialDeckSize
        and
        self.changesUsed
        <=
        self.maxChanges
end


function TeamManagerScreen:drawGo()

    local ready =
        self:isReady()

    self:drawBottomButton(
        self.goButton,
        "GO",
        ready
    )
end


function TeamManagerScreen:drawBack()

    local cx =
        self.backButton.x

    local cy =
        self.backButton.y

    pushStyle()

    rectMode(CENTER)
    noStroke()

    local pixel = 14

    local shape = {
        {-2,0},
        {-1,1},
        {-1,-1},
        {0,2},
        {0,-2},
        {1,2},
        {1,-2},
        {2,2},
        {2,-2},
        {3,2},
        {3,-2}
    }

    fill(0,0,0,210)

    for _,p in ipairs(shape) do
        rect(
            cx+p[1]*pixel+4,
            cy+p[2]*pixel-4,
            pixel+6,
            pixel+6
        )
    end

    fill(255)

    for _,p in ipairs(shape) do
        rect(
            cx+p[1]*pixel,
            cy+p[2]*pixel,
            pixel,
            pixel
        )
    end

    popStyle()
end


function TeamManagerScreen:draw()

    self:drawBackground()
    self:drawTitle()

    local visible =
        self:getVisibleCards()

    for _,info in ipairs(visible) do
        self:drawHeroFace(info)
        self:drawHeroOverlay(info)
    end

    self._visible =
        visible

    self:drawArrow(
        self.leftArrow,
        1
    )

    self:drawArrow(
        self.rightArrow,
        -1
    )

    self:drawCounter()
    self:drawBottomButton(
        self.resetButton,
        "RESET",
        true
    )
    self:drawGo()
    self:drawMaxFeedback()
end


-- Glos Izziego po wejsciu: "Wymien max szesciu huliganow!" / "Swap up to six heroes!".
-- Startuje dopiero po zakonczeniu przejscia pikselowego.
TeamManagerScreen.INTRO_VOICE = {
    PL = {key = "wymienmax", seconds = 2.691},
    EN = {key = "swapami", seconds = 2.194}
}
-- Finalowy manager (pelna wymiana przed Bolo):
-- "Ostatnia szansa! Zmien kogo chcesz!" / "Last chance! Swap anyone you want!"
TeamManagerScreen.FINAL_VOICE = {
    PL = {key = "ostatnia_szansa_zmien", seconds = 3.004},
    EN = {key = "last_chance_swap", seconds = 2.926}
}

function TeamManagerScreen:updateIntroVoice()
    if self.introVoiceStarted then return end
    if isScreenPixelTransitionActive and isScreenPixelTransitionActive() then return end
    self.introVoiceStarted = true
    local voices
    if self.fullExchange then
        voices = TeamManagerScreen.FINAL_VOICE
    elseif self.maxChanges == 6 then
        voices = TeamManagerScreen.INTRO_VOICE
    else
        return
    end
    if isGameAudioEnabled and not isGameAudioEnabled() then return end
    local volume = getGameSfxVolume and getGameSfxVolume() or .8
    if volume <= 0 then return end
    local en = Localization and Localization.currentLanguage == "EN"
    local voice = voices[en and "EN" or "PL"]
    local ok,source = pcall(function()
        local clip = asset[voice.key]
        if not clip then return nil end
        if stopIzzyVoice then stopIzzyVoice() end
        return sound(clip,volume,1,0,false)
    end)
    if ok then self.introVoiceSource = source end
end

function TeamManagerScreen:stopIntroVoice()
    if self.introVoiceSource then
        pcall(function() self.introVoiceSource:stop() end)
    end
    self.introVoiceSource = nil
end

function TeamManagerScreen:update(dt)

    dt =
        dt
        or DeltaTime
        or 0

    self:updateIntroVoice()

    self.time =
        self.time
        +
        dt

    if self.heroSlide then

        self.heroSlide.elapsed =
            self.heroSlide.elapsed
            +
            dt

        if
            self.heroSlide.elapsed
            >=
            self.heroSlide.duration
        then
            self.heroSlide = nil
        end
    end

    for id,value in pairs(self.cardTapPulse) do

        value =
            math.max(
                0,
                value-dt*5.5
            )

        if value <= 0 then
            self.cardTapPulse[id] = nil
        else
            self.cardTapPulse[id] = value
        end
    end

    if self.maxFeedback then

        self.maxFeedback.t =
            self.maxFeedback.t
            +
            dt

        if
            self.maxFeedback.t
            >=
            self.maxFeedback.duration
        then
            self.maxFeedback = nil
        end
    end
end


function TeamManagerScreen:getHitCard(px,py)

    for i=#(self._visible or {}),1,-1 do

        local info =
            self._visible[i]

        if
            info.cancelRect
            and
            self:isInside(
                px,
                py,
                info.cancelRect
            )
        then
            return info,"cancel"
        end

        if
            self:isInside(
                px,
                py,
                info
            )
        then
            return info,"card"
        end
    end

    return nil,nil
end


function TeamManagerScreen:removeHero(id)

    ------------------------------------------------
    -- Mozna tymczasowo wyjac do maxChanges kart.
    -- Dla zwyklego managera miedzy arenami = 6.
    -- Dla TEAM node = caly aktualny deck.
    -- Sama operacja X NIE jest jeszcze zmiana.
    ------------------------------------------------
    if self.pendingRemoved >= self.maxChanges then
        return false
    end

    local copies =
        self.heroCopies[id]
        or 0

    if copies <= 0 then
        return false
    end

    for i=#self.heroDeck,1,-1 do

        if self.heroDeck[i] == id then

            table.remove(
                self.heroDeck,
                i
            )

            self.heroCopies[id] =
                copies-1

            self.pendingRemoved =
                self.pendingRemoved+1

            self:refreshRealChanges()

            self.cardTapPulse[id] = 1

            return true
        end
    end

    return false
end


function TeamManagerScreen:addHero(id,x,y)

    ------------------------------------------------
    -- Nie mozna zwiekszyc rozmiaru decku ponad wejściowy:
    -- jesli nic nie zostalo usuniete, pokaz MAX.
    ------------------------------------------------
    if self.pendingRemoved <= 0 then

        self:showMaxFeedback(
            id,
            x,
            y
        )

        return true
    end

    local copies =
        self.heroCopies[id]
        or 0

    if copies >= self.maxHeroCopies then

        self:showMaxFeedback(
            id,
            x,
            y
        )

        return true
    end

    table.insert(
        self.heroDeck,
        id
    )

    self.heroCopies[id] =
        copies+1

    local resultingChanges =
        self:calculateRealChanges()

    if resultingChanges > self.maxChanges then

        table.remove(
            self.heroDeck,
            #self.heroDeck
        )

        self.heroCopies[id] =
            copies

        self:showMaxFeedback(
            id,
            x,
            y
        )

        return true
    end

    self.pendingRemoved =
        self.pendingRemoved-1

    self.changesUsed =
        resultingChanges

    self.cardTapPulse[id] = 1

    return true
end


function TeamManagerScreen:getUniqueHeroes()

    local result = {}
    local seen = {}

    for _,id in ipairs(self.heroDeck) do

        if not seen[id] then

            seen[id] = true

            table.insert(
                result,
                id
            )
        end
    end

    return result
end


function TeamManagerScreen:touched(touch)

    if
        not touch
        or touch.state ~= BEGAN
    then
        return false
    end

    local x =
        touch.x

    local y =
        touch.y

    if
        self:isInside(
            x,
            y,
            self.resetButton
        )
    then

        self:resetToInitialTeam()

        return true
    end

    if
        self:isInside(
            x,
            y,
            self.goButton
        )
    then

        if
            self:isReady()
            and
            self.onConfirm
        then

            if gameAudioMenuClick then gameAudioMenuClick() end
            self:stopIntroVoice()
            self.onConfirm(
                self.heroDeck,
                self:getUniqueHeroes(),
                self.changesUsed
            )
        end

        return true
    end

    if
        self:isInside(
            x,
            y,
            self.leftArrow
        )
    then

        self:startScroll(-1)
        return true
    end

    if
        self:isInside(
            x,
            y,
            self.rightArrow
        )
    then

        self:startScroll(1)
        return true
    end

    local info,hit =
        self:getHitCard(
            x,
            y
        )

    if not info then
        return false
    end

    if hit == "cancel" then
        return self:removeHero(info.id)
    end

    if hit == "card" then
        return self:addHero(
            info.id,
            info.x,
            info.y
        )
    end

    return false
end