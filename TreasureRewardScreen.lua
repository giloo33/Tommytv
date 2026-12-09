-- TreasureRewardScreen.lua | 2026-12-09
-- Hooligan Numer Jeden by Tomasz Ortyl
-- NO DUPLICATE | free_cooldown_reset added to exclusion list
-- NO DUPLICATE | TREASURE/ELITE/RANDOM skip TREASURE_NO_DUPLICATE cards already owned (permanent or this run); full pool fallback
-- MODERN FIX | menu screens use clearScreenBlack() instead of background(0): in Codea modern background() no longer covered the game underneath
-- MODERN FIX | LUCK reward card drawn directly (no setContext buffer) - card background was invisible in Codea modern
-- TREASURE V11 | reveal-time shake ramps with fade; no static-to-shake jump
-- TREASURE V10 | all rewards shake; fade message at design Y1250; GO after reveal
-- TREASURE V9 | title font 75 px, white
-- TREASURE V8 | continuous gold pixel streams + living gold card
-- TREASURE V7 | gold reward yellow pixel fireworks
-- TREASURE V6 | padded reveal buffer prevents card clipping
-- TREASURE V5 | buffered true crossfade 0-100% for revealed card
-- TREASURE V4 | no extra black header bar
-- TREASURE V3 | smooth simultaneous crossfade; no reveal flash
-- TREASURE V2 | 1 GOLD + 2 FREE; rejected fly; selected moves to center before reveal
-- TREASURE REWARD V1 | 3 face-down cards -> choose 1 -> reveal -> GO
-- AWAY DAYS: HOOLIGAN REVENGE

TreasureRewardScreen = class()


function TreasureRewardScreen:init(onContinue,rewardMode)

    self.onContinue = onContinue
    self.rewardMode = tostring(rewardMode or "TREASURE")
    self.luckyVoiceEnabled = self.rewardMode == "TREASURE" or self.rewardMode == "ELITE_GOLD"
    self.luckyIntroPlayed = false
    self.luckyRewardPlayed = false

    self.fontName = "VCROSDMono"

    -- Rewers TREASURE korzysta z tego samego proceduralnego wzoru
    -- co zablokowane karty w Card Browserze (AWAY DAYS).
    self.lockedReverseImage = nil

    self.cardRenderer =
        BattleCardHUD
        and BattleCardHUD(
            nil,nil,nil,nil,nil
        )
        or nil

    ------------------------------------------------
    -- GOTOWE OBRAZY KART DO PRAWDZIWEGO FADE
    ------------------------------------------------
    self.rewardImageCache = {}

    self.time = 0

    ------------------------------------------------
    -- TITLE
    ------------------------------------------------
    self.headerH = 165

    local titleEN = Localization and Localization.currentLanguage == "EN"
    self.title =
        self.rewardMode == "ELITE_GOLD"
        and (titleEN and "PICK YOUR GOLD ELITE REWARD" or "WYBIERZ ZLOTA NAGRODE ELITE")
        or (titleEN and "ONE OF THESE THREE IS YOURS" or "JEDNA Z TYCH TRZECH JEST TWOJA")

    ------------------------------------------------
    -- CARD SIZE - EXACT USER SIZE
    ------------------------------------------------
    self.cardW = 528
    self.cardH = 735

    self.cardY =
        GAME_H * 0.535

    self.cardCenters = {
        GAME_W * 0.5 - 665,
        GAME_W * 0.5,
        GAME_W * 0.5 + 665
    }

    ------------------------------------------------
    -- FIXED RANDOM ROTATION PER CARD
    ------------------------------------------------
    self.cardAngles = {}

    for i=1,3 do
        self.cardAngles[i] =
            -3
            +
            math.random()
            *
            6
    end

    ------------------------------------------------
    -- REWARD POOL
    -- All currently available FREE / GOLD cards.
    ------------------------------------------------
    self.rewardPool =
        self:buildRewardPool()

    self.hiddenRewards =
        self:pickThreeRewards()

    ------------------------------------------------
    -- STATE
    ------------------------------------------------
    self.selectedIndex = nil
    self.selectedRewardId = nil

    self.phase = "waiting"
    self.phaseTime = 0

    -- 1) rejected cards fly away
    -- 2) selected card glides to center
    -- 3) reveal happens only after it reaches center
    self.moveDuration = 0.52
    self.revealDuration = 0.92
    self.flyDuration = 0.72

    self.fly = {}

    ------------------------------------------------
    -- GOLD REWARD BURST
    ------------------------------------------------
    self.goldBurstParticles = {}
    self.goldBurstTriggered = false

    ------------------------------------------------
    -- CIAGLY GOLD CELEBRATION
    ------------------------------------------------
    self.goldStreamActive = false
    self.goldStreamTimer = 0
    self.goldStreamNextBurst = 0
    self.goldCardShakePhase = math.random() * math.pi * 2

    ------------------------------------------------
    -- GO
    ------------------------------------------------
    self.goButton = {
        x = GAME_W - 165,
        y = 86,
        w = 260,
        h = 112
    }

    ------------------------------------------------
    -- AMBIENT / BRANDING - same family as TeamSelect
    ------------------------------------------------
    self.brandingMinAlpha = 26
    self.brandingMaxAlpha = 76
    self.brandingPulsePeriod = 5.0

    self.backgroundPixels = {}
    for i=1,250 do
        local size=math.random(10,78)
        local speed=math.random(6,24)
        local a=math.random()*math.pi*2
        table.insert(self.backgroundPixels,{x=math.random()*GAME_W,y=math.random()*GAME_H,size=size,vx=math.cos(a)*speed,vy=math.sin(a)*speed,shade=math.random(8,28),alpha=math.random(80,180),phase=math.random()*math.pi*2})
    end

    self.ambientPixels = {}

    for i=1,44 do

        local large =
            i % 5 == 0

        table.insert(
            self.ambientPixels,
            {
                x = math.random() * GAME_W,
                y = math.random() * GAME_H,
                size =
                    large
                    and math.random(28,62)
                    or math.random(8,24),
                speed =
                    large
                    and math.random(4,10)
                    or math.random(8,22),
                phase = math.random() * math.pi * 2,
                driftX = math.random(-10,10),
                colorIndex = math.random(1,4)
            }
        )
    end
end


------------------------------------------------
-- NO DUPLICATE | karty, ktorych druga kopia nic nie daje.
-- Jesli gracz juz ma taka karte (odblokowana na stale albo zdobyta
-- w tym runie), nie pojawia sie w losowaniu SKARB / ELITE / RANDOM.
-- Kolejne ID dopisujemy tutaj.
------------------------------------------------
TREASURE_NO_DUPLICATE = TREASURE_NO_DUPLICATE or {
    free_arena_overkill_all = true,
    free_cooldown_reset = true
}

function TreasureRewardScreen:isRewardAlreadyOwned(id)
    -- Stala kopia w talii (karta odblokowana achievementem).
    if achievementManager and achievementManager.isCardUnlocked
        and achievementManager:isCardUnlocked(id) then
        return true
    end
    -- Kopia zdobyta w biezacym runie.
    local bonus =
        (worldMapScreen and worldMapScreen.runBonusCards)
        or (saveManager and saveManager.getRun and saveManager:getRun()
            and saveManager:getRun().runBonusCards)
        or {}
    for _,owned in ipairs(bonus) do
        if owned == id then return true end
    end
    return false
end

function TreasureRewardScreen:isRewardExcluded(id)
    return TREASURE_NO_DUPLICATE[id] == true and self:isRewardAlreadyOwned(id)
end

function TreasureRewardScreen:buildRewardPool()
    local pool = self:buildRewardPoolRaw(true)
    -- Zabezpieczenie: gdyby wykluczenia oproznily pule, wracamy do pelnej.
    if #pool <= 0 then pool = self:buildRewardPoolRaw(false) end
    return pool
end

function TreasureRewardScreen:buildRewardPoolRaw(useExclusions)
    local pool = {}

    -- TREASURE/ELITE to nagrody tylko na biezacy run.
    -- Celowo ignorujemy permanentne blokady achievementow.
    if BlueCardTestData and BlueCardTestData.freeGalleryIds then
        for _,id in ipairs(BlueCardTestData.freeGalleryIds) do
            local def = BlueCardTestData.cards and BlueCardTestData.cards[id] or nil
            if def and not (useExclusions and self:isRewardExcluded(id)) then
                if self.rewardMode == "ELITE_GOLD" then
                    if self:isGoldReward(id) then table.insert(pool,id) end
                else
                    table.insert(pool,id)
                end
            end
        end
    end

    if #pool <= 0 and self.rewardMode ~= "ELITE_GOLD" then
        pool = {
            "free_respect_3","free_respect_5","free_respect_8",
            "free_bin_x1","free_bin_x2",
            "free_next_hero_x2","free_next_hero_x3",
            "free_cooldown_reset","free_next_hero_zero","free_quick_street",
            "free_reset_hero_hp","free_plus_hero_2","free_plus_hero_3",
            "free_arena_damage_plus5","free_arena_damage_plus10",
            "free_arena_hp_plus10","free_arena_support_plus5","free_arena_bleed_plus5",
            "free_arena_damage_x15","free_arena_hp_x15","free_arena_attack_speed_x125",
            "free_arena_support_x15","free_arena_damage_x2","free_arena_hp_x2",
            "free_arena_overkill_all","free_izzy_hp_50","free_izzy_hp_100"
        }
    end

    return pool
end


function TreasureRewardScreen:isGoldReward(id)

    -- ELITE: wyłącznie prawdziwe karty GOLD z AchievementData.
    -- arenaVisual/arenaScope nie wystarcza, bo korzystają z nich też zwykłe FREE.
    if AchievementData and AchievementData.getAchievementForCard and AchievementData.get then
        local achievementId = AchievementData.getAchievementForCard(id)
        local achievementDef = achievementId and AchievementData.get(achievementId) or nil
        return achievementDef ~= nil and achievementDef.category == "GOLD"
    end

    return false
end


function TreasureRewardScreen:pickThreeRewards()

    if self.rewardMode == "ELITE_GOLD" then
        local goldOnly = {}
        for _,id in ipairs(self.rewardPool or {}) do
            if self:isGoldReward(id) then table.insert(goldOnly,id) end
        end
        for i=#goldOnly,2,-1 do
            local j = math.random(1,i)
            goldOnly[i],goldOnly[j] = goldOnly[j],goldOnly[i]
        end
        if #goldOnly == 0 then return {} end
        local rewards = {}
        for i=1,3 do rewards[i] = goldOnly[((i-1) % #goldOnly) + 1] end
        return rewards
    end

    local gold = {}
    local regular = {}

    for _,id in ipairs(self.rewardPool or {}) do

        if self:isGoldReward(id) then
            table.insert(gold,id)
        else
            table.insert(regular,id)
        end
    end

    local function shuffleList(t)

        for i=#t,2,-1 do

            local j =
                math.random(
                    1,
                    i
                )

            t[i],t[j] =
                t[j],t[i]
        end
    end

    shuffleList(gold)
    shuffleList(regular)

    local rewards = {
        gold[1]
        or regular[1]
        or "free_respect_3",

        regular[1]
        or gold[1]
        or "free_respect_3",

        regular[2]
        or regular[1]
        or gold[1]
        or "free_respect_3"
    }

    ------------------------------------------------
    -- Mieszamy pozycje, zeby GOLD nie byl zawsze
    -- po lewej / srodku / prawej.
    ------------------------------------------------
    shuffleList(rewards)

    return rewards
end


function TreasureRewardScreen:spawnGoldBurst()

    local centerX =
        self.cardCenters[2]

    local centerY =
        self.cardY

    ------------------------------------------------
    -- JEDNA SERIA / STRUMIEN.
    -- Nie czyscimy particles, bo kolejne serie nakladaja sie.
    ------------------------------------------------
    local count =
        math.random(
            24,
            42
        )

    for i=1,count do

        ------------------------------------------------
        -- Kierunek mocno losowy, ale z lekkim naciskiem "na zewnatrz".
        ------------------------------------------------
        local angle =
            math.random()
            *
            math.pi
            *
            2

        local speed =
            math.random(
                180,
                560
            )

        local size =
            math.random(
                10,
                30
            )

        local colorKind =
            math.random(
                1,
                6
            )

        local r,g,b = 255,215,25

        if colorKind == 2 then
            r,g,b = 255,228,62
        elseif colorKind == 3 then
            r,g,b = 255,239,112
        elseif colorKind == 4 then
            r,g,b = 255,248,175
        elseif colorKind == 5 then
            r,g,b = 255,255,255
        end

        ------------------------------------------------
        -- Start nie zawsze z samego srodka:
        -- lekki rozrzut po powierzchni karty.
        ------------------------------------------------
        local spawnX =
            centerX
            +
            math.random(
                -120,
                120
            )

        local spawnY =
            centerY
            +
            math.random(
                -190,
                190
            )

        table.insert(
            self.goldBurstParticles,
            {
                x = spawnX,
                y = spawnY,
                vx = math.cos(angle) * speed,
                vy = math.sin(angle) * speed,
                size = size,
                life = 0,
                maxLife =
                    math.random(
                        70,
                        130
                    )
                    /
                    100,
                gravity =
                    math.random(
                        70,
                        150
                    ),
                spin =
                    math.random(
                        -180,
                        180
                    ),
                angle =
                    math.random(
                        -15,
                        15
                    ),
                r=r,
                g=g,
                b=b
            }
        )
    end
end




function TreasureRewardScreen:updateGoldBurst(dt)

    for i=#self.goldBurstParticles,1,-1 do

        local p =
            self.goldBurstParticles[i]

        p.life =
            p.life
            +
            dt

        if
            p.life
            >=
            p.maxLife
        then

            table.remove(
                self.goldBurstParticles,
                i
            )

        else

            p.vy =
                p.vy
                -
                p.gravity
                *
                dt

            p.x =
                p.x
                +
                p.vx
                *
                dt

            p.y =
                p.y
                +
                p.vy
                *
                dt

            p.angle =
                p.angle
                +
                p.spin
                *
                dt
        end
    end
end


function TreasureRewardScreen:updateGoldStream(dt)

    if not self.goldStreamActive then
        return
    end

    self.goldStreamTimer =
        self.goldStreamTimer
        +
        dt

    ------------------------------------------------
    -- PRZERYWANE STRUMIENIE:
    -- seria, chwila przerwy, kolejna seria.
    ------------------------------------------------
    if
        self.goldStreamTimer
        >=
        self.goldStreamNextBurst
    then

        self:spawnGoldBurst()

        self.goldStreamTimer =
            0

        self.goldStreamNextBurst =
            math.random(
                18,
                42
            )
            /
            100
    end
end


function TreasureRewardScreen:drawGoldBurst()

    if
        not self.goldBurstParticles
        or #self.goldBurstParticles <= 0
    then
        return
    end

    pushStyle()

    rectMode(CENTER)
    noStroke()

    for _,p in ipairs(self.goldBurstParticles) do

        local t =
            math.max(
                0,
                math.min(
                    1,
                    p.life
                    /
                    p.maxLife
                )
            )

        local alpha =
            255
            *
            (
                1
                -
                t
            )
            *
            (
                1
                -
                t
            )

        local scale =
            1
            -
            0.28
            *
            t

        pushMatrix()

        translate(
            p.x,
            p.y
        )

        rotate(
            p.angle
        )

        fill(
            p.r,
            p.g,
            p.b,
            alpha
        )

        rect(
            0,
            0,
            p.size * scale,
            p.size * scale
        )

        popMatrix()
    end

    popStyle()
end


function TreasureRewardScreen:stopLuckyVoice()
    if self.luckyVoiceSource and self.luckyVoiceSource.stop then
        pcall(function()self.luckyVoiceSource:stop()end)
    end
    self.luckyVoiceSource=nil
end

function TreasureRewardScreen:playLuckyVoice(key)
    self:stopLuckyVoice()
    if stopIzzyVoice then stopIzzyVoice() end
    local volume=GameAudio and GameAudio.sfxVolume or .8
    if GameAudio and GameAudio.enabled==false then volume=0 end
    local ok,source=pcall(function()return sound(asset[key],volume,1,0,false)end)
    if ok then self.luckyVoiceSource=source end
end

function TreasureRewardScreen:updateLuckyVoice()
    if not self.luckyVoiceEnabled or self.continueDelivered then return end
    if isScreenPixelTransitionActive and isScreenPixelTransitionActive() then return end
    if isRunOverlayActive and isRunOverlayActive() then return end
    if not self.luckyIntroPlayed then
        self.luckyIntroPlayed=true
        if self.phase=="waiting" then
            local en = Localization and Localization.currentLanguage=="EN"
            self:playLuckyVoice(en and "Easy_Skarb_Wybierz_UK" or "izzy_skarb_wybierz")
        end
    end
    -- Glos nagrody startuje razem z napisem "CARD ADDED TO YOUR DECK",
    -- czyli od poczatku odslaniania karty (wczesniej dopiero po pelnym
    -- odslonieciu, a szybkie GO go ucinalo).
    if (self.phase=="revealing" or self.phase=="revealed") and not self.luckyRewardPlayed then
        self.luckyRewardPlayed=true
        local en = Localization and Localization.currentLanguage=="EN"
        self:playLuckyVoice(en and "Easy_Skarb_Nagroda_UK" or "izzy_skarb_nagroda")
    end
end

function TreasureRewardScreen:update(dt)

    dt =
        dt or 0

    self.time =
        self.time
        +
        dt

    if self.phase ~= "waiting" then

        self.phaseTime =
            self.phaseTime
            +
            dt
    end

    ------------------------------------------------
    -- MOVING -> REVEALING
    ------------------------------------------------
    if
        self.phase == "moving"
        and
        self.phaseTime >= self.moveDuration
    then

        self.phase = "revealing"
        self.phaseTime = 0

        ------------------------------------------------
        -- ZLOTA KARTA = JEDNORAZOWY PIXELOWY FAJERWERK.
        ------------------------------------------------
        if
            not self.goldBurstTriggered
            and
            self:isGoldReward(
                self.selectedRewardId
            )
        then

            self.goldBurstTriggered =
                true

            self.goldStreamActive =
                true

            self.goldStreamTimer =
                0

            self.goldStreamNextBurst =
                0

            self:spawnGoldBurst()
        end
    end

    self:updateGoldBurst(
        dt
    )

    self:updateGoldStream(
        dt
    )

    ------------------------------------------------
    -- REVEALING -> REVEALED
    ------------------------------------------------
    if
        self.phase == "revealing"
        and
        self.phaseTime >= self.revealDuration
    then

        self.phase =
            "revealed"

        self.phaseTime =
            self.revealDuration
    end
    self:updateLuckyVoice()

end


function TreasureRewardScreen:drawBackground()
    -- Wspolny jezyk wizualny z MAIN MENU: czern + ruchome ciemne piksele.
    -- Stary pelnoekranowy asset tla byl nieczytelny i przykrywal nowe tlo.
    clearScreenBlack()
end


function TreasureRewardScreen:drawAmbientLife()
    -- Celowo wylaczone: kolorowe pasy/piksele konkurowaly z kartami.
end


function TreasureRewardScreen:drawBackgroundBranding()
    -- Bez dodatkowego brandingu: ekran nagrody ma miec to samo spokojne tlo co menu.
end

function TreasureRewardScreen:drawHeader()

    ------------------------------------------------
    -- Bez dodatkowego czarnego prostokata - tylko napis.
    ------------------------------------------------
    pushStyle()

    font(
        self.fontName
    )

    textMode(CENTER)
    fontSize(75)

    local x =
        GAME_W * 0.5

    local y =
        GAME_H - 84

    ------------------------------------------------
    -- Pixel outline jak na ekranie wyboru teamu.
    ------------------------------------------------
    fill(0,0,0,235)
    text(self.title,x-4,y)
    text(self.title,x+4,y)
    text(self.title,x,y-4)
    text(self.title,x,y+4)

    fill(255)

    text(
        self.title,
        x,
        y
    )

    popStyle()
end


function TreasureRewardScreen:getCardPulse(index)

    return
        1
        +
        0.018
        *
        math.sin(
            self.time * 2.0
            +
            index * 1.6
        )
end


function TreasureRewardScreen:getLockedReverseImage()

    if self.lockedReverseImage then
        return self.lockedReverseImage
    end

    if not self.cardRenderer or not self.cardRenderer.drawLockedCardBack then
        return nil
    end

    local pad = 18
    local w = self.cardRenderer.CARD_W
    local h = self.cardRenderer.CARD_H

    local img = image(w+pad*2,h+pad*2)
    setContext(img)
    background(0,0,0,0)

    pushMatrix()
    resetMatrix()
    translate(pad,pad)
    self.cardRenderer:drawLockedCardBack(true)
    popMatrix()

    setContext()

    self.lockedReverseImage = img
    return img
end


function TreasureRewardScreen:drawReverseCard(index,x,y,angle,alphaValue,scaleValue)
    -- LUCKY CARD: render the complete card back directly, without an
    -- intermediate setContext() texture. The previous buffered reverse
    -- could lose its lower edge in Codea, even with extra padding.
    local scaleV = scaleValue or 1.0
    local renderer = self.cardRenderer
    local sourceW = renderer and renderer.CARD_W or 260
    local sourceH = renderer and renderer.CARD_H or 372

    pushStyle()
    pushMatrix()
    translate(x,y)
    rotate(angle or 0)

    if renderer and renderer.drawLockedCardBack then
        -- drawLockedCardBack() paints the COMPLETE back within
        -- source coordinates [0,CARD_W] x [0,CARD_H]. Map that rectangle
        -- exactly to the same cardW/cardH used for face-up ELITE cards.
        scale(
            self.cardW / sourceW * scaleV,
            self.cardH / sourceH * scaleV
        )
        translate(-sourceW * 0.5, -sourceH * 0.5)
        renderer:drawLockedCardBack(true)
        -- The cards fade over a black stage during the brief reveal. Cover
        -- the procedural reverse with black rather than tinting primitives
        -- (tint() only controls sprite alpha in Codea).
        local fade = 255 - (alphaValue or 255)
        if fade > 0.5 then
            rectMode(CORNER)
            noStroke()
            fill(0,0,0,fade)
            rect(0,0,sourceW,sourceH)
        end
    else
        rectMode(CENTER)
        noStroke()
        fill(20,20,24,alphaValue or 255)
        rect(0,0,self.cardW * scaleV,self.cardH * scaleV)
    end

    popMatrix()
    popStyle()
end

function TreasureRewardScreen:getRewardImage(rewardId)

    if
        not rewardId
        or not self.cardRenderer
    then
        return nil
    end

    if self.rewardImageCache[rewardId] then
        return self.rewardImageCache[rewardId]
    end

    local cardW =
        self.cardRenderer.CARD_W

    local cardH =
        self.cardRenderer.CARD_H

    ------------------------------------------------
    -- BUFFER Z MARGINESEM:
    -- niektore nasze karty rysuja tekst / efekt minimalnie
    -- poza nominalnym CARD_W x CARD_H. Wczesniejszy bufor
    -- ucinal te elementy.
    ------------------------------------------------
    local padX =
        math.ceil(
            cardW * 0.16
        )

    local padY =
        math.ceil(
            cardH * 0.16
        )

    local bufferW =
        cardW
        +
        padX * 2

    local bufferH =
        cardH
        +
        padY * 2

    local img =
        image(
            bufferW,
            bufferH
        )

    setContext(
        img
    )

    background(
        0,
        0,
        0,
        0
    )

    pushMatrix()
    resetMatrix()

    self.cardRenderer:drawCardAt(
        {
            kind = "blue",
            id = rewardId
        },
        bufferW * 0.5,
        bufferH * 0.5,
        1.0,
        0,
        255
    )

    popMatrix()

    setContext()

    ------------------------------------------------
    -- Cache trzyma tez proporcje paddingu,
    -- zeby przy sprite nie zmniejszyc samej karty.
    ------------------------------------------------
    local entry = {
        image = img,
        cardW = cardW,
        cardH = cardH,
        bufferW = bufferW,
        bufferH = bufferH
    }

    self.rewardImageCache[rewardId] =
        entry

    return entry
end


function TreasureRewardScreen:drawRewardFace(rewardId,x,y,angle,alphaValue,scaleValue)
    -- MODERN FIX: draw the card straight to the screen. Codea modern lost the
    -- card background sprite inside the old setContext() buffer.
    local renderer=self.cardRenderer
    if not rewardId or not renderer or not renderer.drawCardAt then return end
    local scaleV=scaleValue or 1.0
    local sourceW=renderer.CARD_W or 260
    local sourceH=renderer.CARD_H or 372
    pushStyle()
    pushMatrix()
    translate(x,y)
    rotate(angle or 0)
    scale(self.cardW/sourceW*scaleV,self.cardH/sourceH*scaleV)
    renderer:drawCardAt({kind="blue",id=rewardId},0,0,1.0,0,255)
    -- Fade-in over the black stage: cover with black (tint() does not fade text/rects).
    local fade=255-(alphaValue or 255)
    if fade>0.5 then
        rectMode(CENTER)
        noStroke()
        fill(0,0,0,fade)
        rect(0,0,sourceW*1.32,sourceH*1.32)
    end
    popMatrix()
    popStyle()
end



function TreasureRewardScreen:drawMovingPixelBackground()
    pushStyle(); rectMode(CENTER); noStroke()
    local t=ElapsedTime or 0
    for _,p in ipairs(self.backgroundPixels or {}) do
        local m=(p.size or 20)*1.5
        local x=((p.x+(p.vx or 0)*t+m)%(GAME_W+m*2))-m
        local y=((p.y+(p.vy or 0)*t+m)%(GAME_H+m*2))-m
        local pulse=.82+.18*math.sin(t*.45+(p.phase or 0))
        local s=math.floor((p.shade or 16)*pulse+.5)
        fill(s,s,s,p.alpha or 120); rect(x,y,p.size,p.size)
    end
    popStyle()
end

function TreasureRewardScreen:drawCards()

    local centerX =
        self.cardCenters[2]

    for i=1,3 do

        local baseX =
            self.cardCenters[i]

        local baseY =
            self.cardY

        local angle =
            self.cardAngles[i]

        local pulse =
            self:getCardPulse(i)

        ------------------------------------------------
        -- WAITING
        ------------------------------------------------
        if self.phase == "waiting" then

            self:drawReverseCard(
                i,
                baseX,
                baseY,
                angle,
                255,
                pulse
            )

        ------------------------------------------------
        -- MOVING:
        -- rejected cards fly up;
        -- selected card glides to center while still face-down.
        ------------------------------------------------
        elseif self.phase == "moving" then

            local p =
                math.min(
                    1,
                    self.phaseTime
                    /
                    self.moveDuration
                )

            local ease =
                1
                -
                (
                    1-p
                )
                *
                (
                    1-p
                )

            if i ~= self.selectedIndex then

                local flyData =
                    self.fly[i]

                local flyP =
                    math.min(
                        1,
                        self.phaseTime
                        /
                        self.flyDuration
                    )

                local flyEase =
                    1
                    -
                    (
                        1-flyP
                    )
                    *
                    (
                        1-flyP
                    )

                local flyX =
                    baseX
                    +
                    (
                        flyData
                        and flyData.dx
                        or 0
                    )
                    *
                    flyEase

                local flyY =
                    baseY
                    +
                    (
                        GAME_H
                        +
                        self.cardH
                    )
                    *
                    flyEase

                local flyAngle =
                    angle
                    +
                    (
                        flyData
                        and flyData.spin
                        or 0
                    )
                    *
                    flyEase

                local alpha =
                    255
                    *
                    (
                        1
                        -
                        math.max(
                            0,
                            flyP-0.60
                        )
                        /
                        0.40
                    )

                    self:drawReverseCard(
                        i,
                        flyX,
                        flyY,
                        flyAngle,
                        alpha,
                        pulse
                    )

            else

                local selectedX =
                    baseX
                    +
                    (
                        centerX-baseX
                    )
                    *
                    ease

                local selectedAngle =
                    angle
                    *
                    (
                        1-ease
                    )

                local selectedScale =
                    pulse
                    *
                    (
                        1
                        +
                        0.025
                        *
                        math.sin(
                            p * math.pi
                        )
                    )

                    self:drawReverseCard(
                        i,
                        selectedX,
                        baseY,
                        selectedAngle,
                        255,
                        selectedScale
                    )
            end

        ------------------------------------------------
        -- REVEALING / REVEALED:
        -- chosen card is already at center.
        ------------------------------------------------
        else

            if i == self.selectedIndex then

                local p =
                    math.max(
                        0,
                        math.min(
                            1,
                            self.phaseTime
                            /
                            self.revealDuration
                        )
                    )

                ------------------------------------------------
                -- SMOOTH CROSSFADE:
                -- obie karty zmieniaja opacity jednoczesnie,
                -- bez flasha / skokowego reveal.
                ------------------------------------------------
                local smooth =
                    p
                    *
                    p
                    *
                    (
                        3
                        -
                        2*p
                    )

                local backAlpha =
                    255
                    *
                    (
                        1
                        -
                        smooth
                    )

                local faceAlpha =
                    255
                    *
                    smooth

                if backAlpha > 0.5 then

                    self:drawReverseCard(
                        i,
                        centerX,
                        baseY,
                        0,
                        backAlpha,
                        1.0
                    )
                end

                if faceAlpha > 0.5 then

                    local rewardX =
                        centerX

                    local rewardY =
                        baseY

                    local rewardAngle =
                        0

                    local rewardScale =
                        1.0

                    ------------------------------------------------
                    -- Po pelnym reveal GOLD delikatnie "zyje":
                    -- mikro-drganie + okresowy pulse.
                    ------------------------------------------------
                    if
                        self.phase == "revealing"
                        or
                        self.phase == "revealed"
                    then

                        ------------------------------------------------
                        -- KARTA ZACZYNA "ZYC" JUZ PODCZAS FADE-IN.
                        -- W revealing sila drgania rosnie od 0 razem
                        -- z widocznoscia karty, wiec nie ma skoku.
                        ------------------------------------------------
                        local liveStrength =
                            self.phase == "revealed"
                            and 1.0
                            or smooth

                        rewardX =
                            rewardX
                            +
                            math.sin(
                                self.time * 9.0
                                +
                                self.goldCardShakePhase
                            )
                            *
                            2.4
                            *
                            liveStrength

                        rewardY =
                            rewardY
                            +
                            math.sin(
                                self.time * 11.5
                                +
                                self.goldCardShakePhase * 0.7
                            )
                            *
                            1.8
                            *
                            liveStrength

                        rewardAngle =
                            math.sin(
                                self.time * 7.0
                                +
                                self.goldCardShakePhase
                            )
                            *
                            0.55
                            *
                            liveStrength

                        rewardScale =
                            1.0
                            +
                            0.022
                            *
                            (
                                0.5
                                +
                                0.5
                                *
                                math.sin(
                                    self.time * 2.15
                                )
                            )
                            *
                            liveStrength
                    end

                    self:drawRewardFace(
                        self.selectedRewardId,
                        rewardX,
                        rewardY,
                        rewardAngle,
                        faceAlpha,
                        rewardScale
                    )
                end
            end
        end
    end
end


function TreasureRewardScreen:drawRewardMessage()

    if
        self.phase ~= "revealing"
        and
        self.phase ~= "revealed"
    then
        return
    end

    local alpha = 0

    if self.phase == "revealing" then

        local p =
            math.max(
                0,
                math.min(
                    1,
                    self.phaseTime
                    /
                    self.revealDuration
                )
            )

        ------------------------------------------------
        -- TEN SAM SMOOTH FADE CO KARTA.
        ------------------------------------------------
        local smooth =
            p
            *
            p
            *
            (
                3
                -
                2*p
            )

        alpha =
            255
            *
            smooth

    else

        alpha =
            255
    end

    pushStyle()

    font(
        self.fontName
    )

    fontSize(
        75
    )

    textMode(CENTER)

    fill(
        255,
        255,
        255,
        alpha
    )

    ------------------------------------------------
    -- Projekt graficzny: Y=1250 od gory.
    -- Codea: 1440 - 1250 = 190.
    ------------------------------------------------
    text(
        (Localization and Localization.currentLanguage == "EN")
        and "CARD ADDED TO YOUR DECK"
        or "KARTA DODANA DO TWOJEGO DECKU",
        GAME_W * 0.5,
        190
    )

    popStyle()
end


function TreasureRewardScreen:drawGoButton()

    ------------------------------------------------
    -- GO aktywuje sie dopiero po pelnym reveal karty
    -- i pelnym fade napisu.
    ------------------------------------------------
    local active =
        self.phase == "revealed"

    pushStyle()

    rectMode(CENTER)
    noStroke()

    -- Styl MAIN MENU: bialy przycisk + czarny napis (nieaktywny: szary).
    if active then fill(255,255,255,255) else fill(85,85,85,255) end

    rect(
        self.goButton.x,
        self.goButton.y,
        self.goButton.w,
        self.goButton.h
    )

    font(
        self.fontName
    )

    fontSize(58)
    textMode(CENTER)

    if active then fill(0,0,0,255) else fill(25,25,25,255) end

    text(
        "GO",
        self.goButton.x,
        self.goButton.y
    )

    popStyle()
end


function TreasureRewardScreen:draw()
    self:drawBackground()
    self:drawMovingPixelBackground()
    self:drawAmbientLife()
    self:drawBackgroundBranding()
    self:drawHeader()

    ------------------------------------------------
    -- GOLD BURST JEST ZA KARTA, ALE NAD TLEM.
    ------------------------------------------------
    self:drawGoldBurst()

    self:drawCards()
    self:drawRewardMessage()
    self:drawGoButton()
end


function TreasureRewardScreen:pointInCard(px,py,index)

    local x =
        self.cardCenters[index]

    local y =
        self.cardY

    return
        math.abs(
            px-x
        )
        <=
        self.cardW * 0.5
        and
        math.abs(
            py-y
        )
        <=
        self.cardH * 0.5
end


function TreasureRewardScreen:pointInGo(px,py)

    return
        math.abs(
            px-self.goButton.x
        )
        <=
        self.goButton.w*0.5
        and
        math.abs(
            py-self.goButton.y
        )
        <=
        self.goButton.h*0.5
end


function TreasureRewardScreen:choose(index)

    if
        self.phase ~= "waiting"
        or not self.hiddenRewards[index]
    then
        return false
    end

    self.selectedIndex =
        index

    self.selectedRewardId =
        self.hiddenRewards[index]

    self.goldBurstTriggered =
        false

    self.goldBurstParticles = {}
    self.goldStreamActive = false
    self.goldStreamTimer = 0
    self.goldStreamNextBurst = 0

    self.phase =
        "moving"

    self.phaseTime =
        0

    ------------------------------------------------
    -- Random fly vectors for the two rejected cards.
    ------------------------------------------------
    for i=1,3 do

        if i ~= index then

            self.fly[i] = {
                dx = math.random(-180,180),
                spin = math.random(-18,18)
            }
        end
    end

    return true
end


function TreasureRewardScreen:touched(touch)

    if
        not touch
        or touch.state ~= BEGAN
    then
        return false
    end

    if self.continueDelivered then return true end

    if self.phase == "waiting" then

        for i=1,3 do

            if
                self:pointInCard(
                    touch.x,
                    touch.y,
                    i
                )
            then
                -- ELITE korzysta z tej samej animacji wyboru co TREASURE:
                -- dwie niewybrane odlatują, wybrana przesuwa się do środka.
                return
                    self:choose(
                        i
                    )
            end
        end

        return false
    end

    if
        self.phase == "revealed"
        and
        self:pointInGo(
            touch.x,
            touch.y
        )
    then

        self.goldStreamActive =
            false

        self.continueDelivered = true
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:stopLuckyVoice()
        if self.onContinue then

            self.onContinue(
                self.selectedRewardId
            )
        end

        return true
    end

    return false
end


-- RANDOM reveals one automatic event; treasure rewards remain a separate screen.
RandomEventRevealScreen = class()

-- Glos "TRAFILES NA..." | PL: izzy_random_trafiles_na, EN: Easy_Random_Trafiles_Na_UK
-- Zwraca klucz assetu i czas, po ktorym glos jest ucinany (nil = gra do konca).
RandomEventRevealScreen.voiceDurationPL=2.11
RandomEventRevealScreen.voiceDurationEN=3.0
function RandomEventRevealScreen.getVoice()
    if Localization and Localization.currentLanguage=="EN" then
        return "Easy_Random_Trafiles_Na_UK",RandomEventRevealScreen.voiceDurationEN
    end
    return "izzy_random_trafiles_na",RandomEventRevealScreen.voiceDurationPL
end

function RandomEventRevealScreen:init(onContinue,previewMode,forcedResult)
    self.onContinue=onContinue
    self.previewMode=previewMode==true
    self.time=0
    self.english=Localization and Localization.currentLanguage=="EN"
    self.voiceKey,self.voiceDuration=RandomEventRevealScreen.getVoice()
    -- Napis "TRAFILES NA..." trzyma sie co najmniej tak dlugo jak glos.
    self.introDuration=math.max(3.0,(self.voiceDuration or 0)+.3)
    self.fadeDuration=.45
    self.resultFadeDuration=.55
    self.voiceStarted=false
    self.continueDelivered=false
    self.fontName="VCROSDMono"
    -- Exactly 1/3 treasure, 2/3 combat; each combat family is equally likely.
    -- forcedResult: zapisany wczesniej wynik (powrot do nierozegranej walki).
    if forcedResult=="SKARB" or forcedResult=="BULL" or forcedResult=="ETHAN" or forcedResult=="PAVEL" then
        self.selectedRewardId=forcedResult
    elseif math.random(1,3)==1 then
        self.selectedRewardId="SKARB"
    else
        local families={"BULL","ETHAN","PAVEL"}
        self.selectedRewardId=families[math.random(1,#families)]
    end
    self.goButton={x=GAME_W*.5,y=180,w=470,h=130}
end

function RandomEventRevealScreen:stopVoice()
    if self.voiceSource then pcall(function()self.voiceSource:stop()end) end
    self.voiceSource=nil
end

function RandomEventRevealScreen:update(dt)
    if self.continueDelivered then return end
    if isScreenPixelTransitionActive and isScreenPixelTransitionActive() then return end
    if isRunOverlayActive and isRunOverlayActive() then return end
    local volume=getGameSfxVolume and getGameSfxVolume() or (GameAudio and GameAudio.sfxVolume or .8)
    if GameAudio and GameAudio.enabled==false then volume=0 end
    if not self.voiceStarted then
        self.voiceStarted=true
        if stopIzzyVoice then stopIzzyVoice() end
        if volume>0 then
            local key=self.voiceKey
            local ok,source=pcall(function()
                local clip=asset[key]
                if not clip then error("Brak asset."..key) end
                return sound(clip,volume,1,0,false)
            end)
            if not ok then print("RandomEventRevealScreen: nie mozna odtworzyc "..key..".wav: "..tostring(source)) end
            if ok then self.voiceSource=source end
        end
    end
    if volume<=0 then self:stopVoice()
    elseif self.voiceSource then pcall(function()self.voiceSource.volume=volume end) end
    self.time=self.time+math.max(0,dt or 0)
    if self.voiceDuration and self.time>=self.voiceDuration then self:stopVoice() end
end

function RandomEventRevealScreen:isReady()
    return self.time>=self.introDuration+self.fadeDuration+self.resultFadeDuration
end

function RandomEventRevealScreen:draw()
    background(0,0,0,255)
    pushStyle()
    font(self.fontName)
    textMode(CENTER)
    noStroke()
    local resultStart=self.introDuration+self.fadeDuration
    local pulse=1+.035*math.sin(self.time*4.6)
    if self.time<resultStart then
        local alpha=math.min(1,self.time/.25)
        if self.time>self.introDuration then
            alpha=1-(self.time-self.introDuration)/self.fadeDuration
        end
        fontSize(122*pulse)
        fill(255,255,255,255*math.max(0,alpha))
        text(self.english and "YOU'VE COPPED..." or "TRAFILES NA...",GAME_W*.5,GAME_H*.5)
    else
        local alpha=math.min(1,(self.time-resultStart)/self.resultFadeDuration)
        local treasure=self.selectedRewardId=="SKARB"
        fontSize(150*pulse)
        if treasure then fill(255,215,60,255*alpha) else fill(255,255,255,255*alpha) end
        local label
        if treasure then
            label=self.english and "SWAG!" or "SKARB"
        else
            label=(self.english and "RUCK: " or "WALKA: ")..self.selectedRewardId
        end
        text(label,GAME_W*.5,GAME_H*.5)
        if self:isReady() then
            local b=self.goButton
            rectMode(CENTER)
            fill(255,255,255,255)
            rect(b.x,b.y,b.w,b.h)
            fill(0,0,0,255)
            fontSize(64)
            text(self.english and "CONTINUE" or "DALEJ",b.x,b.y)
        end
    end
    popStyle()
end

function RandomEventRevealScreen:touched(touch)
    if self.continueDelivered then return true end
    if not touch or touch.state~=BEGAN or not self:isReady() then return true end
    if isScreenPixelTransitionActive and isScreenPixelTransitionActive() then return true end
    local b=self.goButton
    if math.abs(touch.x-b.x)<=b.w*.5 and math.abs(touch.y-b.y)<=b.h*.5 then
        self.continueDelivered=true
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:stopVoice()
        local callback=self.onContinue
        self.onContinue=nil
        if callback then callback(self.selectedRewardId) end
    end
    return true
end

function TreasureRewardScreen.createRandomChoice(onContinue,previewMode,forcedResult)
    return RandomEventRevealScreen(onContinue,previewMode,forcedResult)
end
