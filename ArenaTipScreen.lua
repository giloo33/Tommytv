-- ArenaTipScreen.lua | 2026-12-11
-- Hooligan Numer Jeden by Tomasz Ortyl
-- ANDROID V19 | bez strzalek miedzy kartami, GO jako duzy prosty bialy napis z wiekszym polem klikniecia. iPad bez zmian
-- MODERN FIX | menu screens use clearScreenBlack() instead of background(0): in Codea modern background() no longer covered the game underneath
-- 10 ekranow porad przed arena + tryb loading / READY 3 2 1 + losowy tekst + GO.
-- Preview TWORCA: LEWO / GO / PRAWO.

ArenaTipScreen = class()

function ArenaTipScreen:init(onBack,onContinue,options)
    self.onBack = onBack
    self.onContinue = onContinue or onBack
    self.options = options or {}
    self.previewMode = self.options.previewMode == true
    self.fontName = "VCROSDMono"

    self.time = 0
    self.phase = "tip"
    self.phaseTimer = 0
    self.done = false

    -- Loading contract: dzis arena jest gotowa od razu; w przyszlosci loader
    -- moze utworzyc ekran z loadingReady=false i wywolac setLoadingReady(true).
    self.loadingReady = self.options.loadingReady ~= false

    local en = Localization and Localization.currentLanguage == "EN"
    self.english = en
    self.readyDuration = en and 1.880816327 or 2.272653
    self.readySecondCue = en and 0.892336 or 1.086689
    self.readyQuestion = en and "READY?" or "GOTOWY?"
    self.readyAnswer = en and "WE ARE!" or "BO MY TAK!"
    self.readyVoiceKey = en and "Easy_Gotowy_UK" or "izzy_gotowy"
    self.countdownDuration = en and 3.866122449 or 3.239184
    self.countdownCues = en and {0,0.980045,1.861950,2.768073} or {0,0.771950,1.509705,2.337551}
    self.countdownVoiceKey = en and "Easy_Odliczanie_UK" or "izzy_odliczanie"
    self.countdownCall = en and "GET AT 'EM!" or "NA NICH!"

    ------------------------------------------------
    -- FINALNY TEKST PRZED ARENA
    -- Po READY -> 3 -> 2 -> 1 losujemy jeden tekst.
    -- Ekran czeka na klikniecie GO; nie przechodzi juz sam.
    ------------------------------------------------
    self.actionTexts = en and {
        "FAITH, PRIDE, CREATINE",
        "US OR THEM.\nMY MONEY'S ON US!",
        "FIGHT TODAY\nPARTY TOMORROW",
        "FIGHT LIKE A PROPER\nFOOTBALL HOOLIGAN",
        "BULK MEANS POWER",
        "TODAY'S THE DAY",
        "KEEP IT TIDY, LADS!",
        "ALL TOGETHER, GET AT 'EM!"
    } or {
        "BOG, HONOR, KREATYNA",
        "ALBO MY, ALBO ONI,\nALE RACZEJ MY!",
        "DZISIAJ BITWA\nJUTRO IMPREZA",
        "WALCZ JAK NA KIBOLA\nPRZYSTALO",
        "MASA ROWNA SIE SILA",
        "NADSZEDL DZIEN DZISIEJSZY",
        "KIBIC = PORZADEK!",
        "CALA EKIPA NA NICH!"
    }
    self.actionText = nil

    self.pulseSpeed = 2.15
    self.pulseAmount = 0.055
    self.floatSpeed = 1.35
    self.floatXAmount = 22
    self.floatYAmount = 11
    self.angleWaveAmount = 1.35

    self.cardX = {
        GAME_W * 0.285,
        GAME_W * 0.500,
        GAME_W * 0.715
    }

    self.cardY = GAME_H * 0.565 + 105
    self.cardScale = 1.18 * 1.20

    self.cardAngles = {}
    self.cardPulsePhase = {}
    for i=1,3 do
        self.cardAngles[i] = math.random(-30,30) / 10
        self.cardPulsePhase[i] = (i-1) * 1.55
    end

    self.arrowAsset = nil
    if asset then
        local ok,result = pcall(function()
            return asset.red_arrow_r
        end)
        if ok then self.arrowAsset = result end
    end

    self.goButton = {
        x = GAME_W * 0.5,
        y = 118,
        w = 260,
        h = 112
    }
    -- Android (maly ekran): wieksze pole klikniecia GO.
    if IS_MODERN_RUNTIME then
        self.goButton.y = 130
        self.goButton.w = 480
        self.goButton.h = 200
    end

    self.leftButton = {
        x = GAME_W * 0.5 - 235,
        y = 118,
        w = 180,
        h = 112
    }

    self.rightButton = {
        x = GAME_W * 0.5 + 235,
        y = 118,
        w = 180,
        h = 112
    }

    self.cardRenderer = nil
    if BattleCardHUD then
        self.cardRenderer = BattleCardHUD(nil,nil,nil,nil,nil)
    end

    ------------------------------------------------
    -- PRAWDZIWE PULE KART
    ------------------------------------------------
    self.blueFreePool = {
        "free_respect_3",
        "free_respect_5",
        "free_respect_8",
        "free_bin_x1",
        "free_bin_x2",
        "free_next_hero_x2",
        "free_next_hero_x3",
        "free_cooldown_reset",
        "free_next_hero_zero",
        "free_quick_street",
        "free_reset_hero_hp",
        "free_plus_hero_2",
        "free_plus_hero_3",
        "free_izzy_hp_50",
        "free_izzy_hp_100"
    }

    self.goldPool = {
        "free_arena_damage_x15",
        "free_arena_hp_x15",
        "free_arena_attack_speed_x125",
        "free_arena_support_x15",
        "free_arena_damage_x2",
        "free_arena_hp_x2",
        "free_arena_overkill_all"
    }

    self.startUnlockedCardPool = {
        "free_arena_damage_plus5",
        "free_arena_damage_plus10",
        "free_arena_hp_plus10",
        "free_arena_support_plus5",
        "free_arena_bleed_plus5"
    }

    self.tacticPool = {
        "tactical_spartan",
        "tactical_wall",
        "tactical_artillery",
        "tactical_bloody_street",
        "tactical_everyone_out",
        "tactical_stun",
        "tactical_bombardment",
        "tactical_army",
        "tactical_no_mercy",
        "tactical_bin_attack"
    }

    self.tipDefinitions = self:buildTipDefinitions()

    local requestedIndex = tonumber(self.options.startIndex)
    if not requestedIndex then
        requestedIndex = self.previewMode and 1 or math.random(1,#self.tipDefinitions)
    end

    self.tipIndex = math.max(1,math.min(#self.tipDefinitions,math.floor(requestedIndex)))
end

function ArenaTipScreen:setLoadingReady(ready)
    self.loadingReady = ready == true
end

function ArenaTipScreen:isLoadingReady()
    return self.loadingReady == true
end

function ArenaTipScreen:pickUnique(list,count)
    local work = {}
    for i,v in ipairs(list or {}) do work[i] = v end
    for i=#work,2,-1 do
        local j = math.random(1,i)
        work[i],work[j] = work[j],work[i]
    end
    local out = {}
    for i=1,math.min(count or 0,#work) do out[#out+1] = work[i] end
    return out
end

function ArenaTipScreen:blueCard(id)
    return {kind="blue",id=id}
end

function ArenaTipScreen:heroCard(id)
    return {kind="hero",id=id}
end

function ArenaTipScreen:tacticCard(id)
    -- TAKTYKA korzysta z prawdziwego czerwonego renderera w drawBlueCardFace().
    return {kind="blue",id=id}
end

function ArenaTipScreen:respectPlusOneCard()
    return {kind="respect_plus_one"}
end

function ArenaTipScreen:filterExistingBlueIds(list)
    local out = {}
    for _,id in ipairs(list or {}) do
        if BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[id] then
            out[#out+1] = id
        end
    end
    return out
end

function ArenaTipScreen:getRealBlueFreePool()
    local out = {}
    local ids = BlueCardTestData and BlueCardTestData.freeGalleryIds or self.blueFreePool

    for _,id in ipairs(ids or {}) do
        local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[id] or nil
        if def
            and def.cardFamily == "FREE"
            and def.tacticalVisual ~= true
            and def.arenaVisual ~= true
        then
            out[#out+1] = id
        end
    end

    if #out < 3 then
        out = {"free_respect_3","free_respect_5","free_next_hero_x2"}
    end
    return out
end

function ArenaTipScreen:getRealTacticalPool()
    local out = {}
    local ids = BlueCardTestData and BlueCardTestData.tacticalGalleryIds or self.tacticPool

    for _,id in ipairs(ids or {}) do
        local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[id] or nil
        if def and (def.cardFamily == "TACTICAL" or def.tacticalVisual == true) then
            out[#out+1] = id
        end
    end

    if #out < 3 then
        out = {"tactical_spartan","tactical_wall","tactical_artillery"}
    end
    return out
end

function ArenaTipScreen:buildTipDefinitions()
    local blueIds = self:pickUnique(self:getRealBlueFreePool(),3)
    local goldIds = self:pickUnique(self:filterExistingBlueIds(self.goldPool),3)
    local startIds = self:pickUnique(self:filterExistingBlueIds(self.startUnlockedCardPool),3)
    local tacticIds = self:pickUnique(self:getRealTacticalPool(),3)

    if #blueIds < 3 then blueIds = {"free_respect_3","free_next_hero_x2","free_izzy_hp_50"} end
    if #goldIds < 3 then goldIds = {"free_arena_damage_x15","free_arena_hp_x15","free_arena_damage_x2"} end
    if #startIds < 3 then startIds = {"free_arena_damage_plus5","free_arena_damage_plus10","free_arena_hp_plus10"} end
    if #tacticIds < 3 then tacticIds = {"tactical_spartan","tactical_wall","tactical_artillery"} end

    return {
        {
            key="build_progress",
            label="ROZWIJAJ SWOICH HERO",
            labelEN="UPGRADE YOUR HEROES",
            cards={
                self:blueCard("ranged_build_damage_x125"),
                self:blueCard("ranged_build_damage_x150"),
                self:blueCard("ranged_build_damage_x200")
            }
        },
        {
            key="free_cards",
            label="KARTY BLUE ZAGRASZ ZA FREE",
            labelEN="PLAY BLUE CARDS FOR FREE",
            cards={self:blueCard(blueIds[1]),self:blueCard(blueIds[2]),self:blueCard(blueIds[3])}
        },
        {
            key="gold_cards",
            label="KARTY GOLD ZAGRASZ ZA FREE",
            labelEN="PLAY GOLD CARDS FOR FREE",
            cards={self:blueCard(goldIds[1]),self:blueCard(goldIds[2]),self:blueCard(goldIds[3])}
        },
        {
            key="discover_cards",
            label="ODKRYWAJ NOWE KARTY",
            labelEN="UNLOCK NEW CARDS",
            cards={self:blueCard(startIds[1]),self:blueCard(startIds[2]),self:blueCard(startIds[3])}
        },
        {
            key="discover_heroes",
            label="ODKRYWAJ NOWYCH HERO",
            labelEN="UNLOCK NEW HEROES",
            cards={self:heroCard("franco"),self:heroCard("anna"),self:heroCard("szajba")}
        },
        {
            key="fight_blocks",
            label="WALCZ Z BLOKADAMI",
            labelEN="BREAK THROUGH BLOCKADES",
            cards={self:heroCard("sasha"),self:heroCard("szajba"),self:heroCard("krakowiak")}
        },
        {
            key="attack_range",
            label="ATAKUJ Z DYSTANSU",
            labelEN="ATTACK FROM A DISTANCE",
            cards={self:heroCard("franco"),self:heroCard("sebix"),self:heroCard("ojciec")}
        },
        {
            key="tactics",
            label="ZAGRAJ TRZY KARTY TAKTYKI",
            labelEN="PLAY UP TO 3 TACTICAL CARDS",
            cards={self:tacticCard(tacticIds[1]),self:tacticCard(tacticIds[2]),self:tacticCard(tacticIds[3])}
        },
        {
            key="respect",
            label="PRZYSPIESZAJ WZROST RESPEKTU",
            labelEN="EARN RESPECT FASTER",
            cards={self:respectPlusOneCard(),self:blueCard("free_respect_3"),self:blueCard("free_respect_5")}
        },
        {
            key="combo",
            label="TWORZ MOCNE KOMBINACJE",
            labelEN="BUILD POWERFUL COMBOS",
            cards={
                self:blueCard("ranged_build_damage_x200"),
                self:blueCard("free_arena_damage_plus10"),
                self:blueCard("free_arena_damage_x2")
            }
        }
    }
end

function ArenaTipScreen:getCurrentTip()
    return self.tipDefinitions[self.tipIndex] or self.tipDefinitions[1]
end

function ArenaTipScreen:isInside(t,b)
    return t.x >= b.x-b.w*0.5 and t.x <= b.x+b.w*0.5
       and t.y >= b.y-b.h*0.5 and t.y <= b.y+b.h*0.5
end

function ArenaTipScreen:drawArrow(x,y)
    -- Android: bez strzalek (odstepy miedzy kartami zostaja).
    if IS_MODERN_RUNTIME then return end
    if not self.arrowAsset then return end
    pushStyle()
    spriteMode(CENTER)
    tint(255)
    sprite(self.arrowAsset,x,y,132,82)
    noTint()
    popStyle()
end

function ArenaTipScreen:drawGameCard(card,x,y,angle,scaleValue)
    if not card or not self.cardRenderer then return end
    local finalScale = scaleValue or self.cardScale

    if card.kind == "respect_plus_one" then
        if self.cardRenderer.drawCombatRespectVisualCard then
            self.cardRenderer:drawCombatRespectVisualCard(1,x,y,finalScale,angle or 0,255)
        end
        return
    end

    pushMatrix()
    translate(x,y)
    rotate(angle or 0)
    scale(finalScale)
    translate(-self.cardRenderer.CARD_W*0.5,-self.cardRenderer.CARD_H*0.5)

    local savedRespect = respect
    respect = 999

    if card.kind == "hero" and self.cardRenderer.drawHeroCardFace then
        self.cardRenderer:drawHeroCardFace(card.id,nil)
    elseif card.kind == "blue" and self.cardRenderer.drawBlueCardFace then
        self.cardRenderer:drawBlueCardFace(card.id)
    end

    respect = savedRespect
    popMatrix()
end

function ArenaTipScreen:drawSmallButton(btn,label,active)
    if active == nil then active = true end
    local img = asset and asset.universal_button_sm or nil

    pushStyle()
    if img then
        spriteMode(CENTER)
        if active then tint(255) else tint(115,115,115,255) end
        sprite(img,btn.x,btn.y,btn.w,btn.h)
        noTint()
    else
        rectMode(CENTER)
        noStroke()
        fill(active and 255 or 85)
        rect(btn.x,btn.y,btn.w,btn.h)
    end

    font(self.fontName)
    textMode(CENTER)
    fontSize(68)
    local textAlpha = active and 255 or 125
    fill(0,0,0,220)
    text(label,btn.x-3,btn.y)
    text(label,btn.x+3,btn.y)
    text(label,btn.x,btn.y-3)
    text(label,btn.x,btn.y+3)
    fill(255,255,255,textAlpha)
    text(label,btn.x,btn.y)
    popStyle()
end

function ArenaTipScreen:drawGoButton()
    local active =
        self.previewMode
        or (self.phase == "tip" and self.loadingReady)
        or self.phase == "action"

    -- Android: prosty, duzy, bialy napis GO (bez tla i obwodki).
    if IS_MODERN_RUNTIME then
        pushStyle()
        font(self.fontName)
        textMode(CENTER)
        fontSize(140)
        fill(255,255,255,active and 255 or 110)
        text("GO",self.goButton.x,self.goButton.y)
        popStyle()
        return
    end
    self:drawSmallButton(self.goButton,"GO",active)
end

function ArenaTipScreen:drawPreviewButtons()
    if not self.previewMode then return end
    self:drawSmallButton(self.leftButton,"<",true)
    self:drawSmallButton(self.rightButton,">",true)
end

function ArenaTipScreen:finish()
    if self.done then return end
    self.done = true
    self:stopCountdownVoice()
    if self.onContinue then
        local cb = self.onContinue
        self.onContinue = nil
        cb()
    end
end

function ArenaTipScreen:stopCountdownVoice()
    if self.countdownVoice and self.countdownVoice.stop then
        pcall(function()self.countdownVoice:stop()end)
    end
    self.countdownVoice=nil
end

function ArenaTipScreen:playCountdownVoice(key)
    self:stopCountdownVoice()
    local volume=GameAudio and GameAudio.sfxVolume or .8
    if GameAudio and GameAudio.enabled==false then volume=0 end
    local ok,source=pcall(function()
        local clip=asset[key]
        if clip then return sound(clip,volume,1,0,false) end
    end)
    if ok then self.countdownVoice=source end
end

function ArenaTipScreen:update(dt)
    if self.done then return end
    dt = math.max(0,dt or DeltaTime or 0)
    self.time = (self.time or 0) + dt
    if self.previewMode then return end
    if isScreenPixelTransitionActive and isScreenPixelTransitionActive() then return end
    -- Start once, only when the countdown is visible, after any pixel reveal.
    if self.phase=="ready" and not self.readyVoiceStarted then
        self.readyVoiceStarted=true
        self:playCountdownVoice(self.readyVoiceKey)
    end
    self.phaseTimer = (self.phaseTimer or 0) + dt
    if self.phase == "ready" and self.phaseTimer >= self.readyDuration then
        self.phase = "countdown"
        self.phaseTimer = 0
        self:playCountdownVoice(self.countdownVoiceKey)
    elseif self.phase == "countdown" and self.phaseTimer >= self.countdownDuration then
        self:stopCountdownVoice()
        self.phase = "action"
        self.phaseTimer = 0
        self.actionText = self.actionTexts[math.random(#self.actionTexts)]
    end
end

function ArenaTipScreen:getAnimationTime()
    if ElapsedTime ~= nil then return ElapsedTime end
    return self.time or 0
end

function ArenaTipScreen:drawTip()
    local tip = self:getCurrentTip()
    local animatedPos = {}

    for i,def in ipairs(tip.cards or {}) do
        local phase = self.cardPulsePhase[i] or 0
        local t = self:getAnimationTime()
        local pulse = 1 + math.sin(t*self.pulseSpeed+phase)*self.pulseAmount
        local moveX = math.sin(t*self.floatSpeed+phase*1.17)*self.floatXAmount
        local moveY = math.sin(t*(self.floatSpeed*0.83)+phase+0.8)*self.floatYAmount
        local angleWave = math.sin(t*(self.floatSpeed*0.72)+phase*0.91)*self.angleWaveAmount
        local x = self.cardX[i] + moveX
        local y = self.cardY + moveY
        local angle = (self.cardAngles[i] or 0) + angleWave

        animatedPos[i] = {x=x,y=y}
        self:drawGameCard(def,x,y,angle,self.cardScale*pulse)
    end

    if animatedPos[1] and animatedPos[2] and animatedPos[3] then
        self:drawArrow((animatedPos[1].x+animatedPos[2].x)*0.5,(animatedPos[1].y+animatedPos[2].y)*0.5)
        self:drawArrow((animatedPos[2].x+animatedPos[3].x)*0.5,(animatedPos[2].y+animatedPos[3].y)*0.5)
    end

    local textT = self:getAnimationTime()
    local textX = GAME_W*0.5 + math.sin(textT*1.12)*9
    local textY = GAME_H*0.225 + 50 + math.sin(textT*1.48+0.7)*7
    local textScale = 1 + math.sin(textT*1.85+0.35)*0.025

    pushStyle()
    pushMatrix()
    translate(textX,textY)
    scale(textScale)
    font(self.fontName)
    textMode(CENTER)
    fill(255)
    fontSize(120)
    local label = (self.english and tip.labelEN) or tip.label or ""
    text(label,0,0)
    popMatrix()
    popStyle()

    if self.previewMode then
        pushStyle()
        font(self.fontName)
        textMode(CENTER)
        fontSize(28)
        fill(255,225,80)
        text(string.format("%d / %d",self.tipIndex,#self.tipDefinitions),GAME_W*0.5,205)
        popStyle()
    end

    self:drawGoButton()
    self:drawPreviewButtons()
end

function ArenaTipScreen:drawCountdownPhase()
    pushStyle()
    font(self.fontName)
    textMode(CENTER)

    if self.phase == "ready" then
        local p = self.phaseTimer / math.max(0.001,self.readyDuration)
        local pulse = 1 + 0.06*math.sin((ElapsedTime or self.time)*5.2)
        local alpha = 255
        if p > 0.82 then alpha = 255*math.max(0,1-(p-0.82)/0.18) end
        fontSize(165*pulse)
        fill(255,255,255,alpha)
        text(self.phaseTimer<self.readySecondCue and self.readyQuestion or self.readyAnswer,GAME_W*0.5,GAME_H*0.53)

    elseif self.phase == "countdown" then
        local cues=self.countdownCues
        local index=1
        for i=2,#cues do if self.phaseTimer>=cues[i] then index=i end end
        local labels={"3","2","1",self.countdownCall}
        local localT=self.phaseTimer-cues[index]
        local scaleV=1+.16*(1-math.min(1,localT/.6))
        fontSize((index==4 and 165 or 220)*scaleV)
        fill(255)
        text(labels[index],GAME_W*.5,GAME_H*.53)

    elseif self.phase == "action" then
        local pulse = 1.0 + 0.10*math.sin((ElapsedTime or self.time)*8.0)
        local label = self.actionText or self.actionTexts[1]
        local lines={}
        for value in label:gmatch("[^\n]+") do lines[#lines+1]=value end
        local baseSize=155
        fontSize(baseSize)
        local measuredWidth=0
        for _,value in ipairs(lines) do measuredWidth=math.max(measuredWidth,textSize(value) or 0) end
        -- Account for maximum pulse so the text always fits within the margins.
        local maxWidth=GAME_W*.86/1.10
        if measuredWidth>maxWidth then baseSize=baseSize*maxWidth/measuredWidth end
        local size=baseSize*pulse
        fontSize(size)
        fill(255,235,35,255)
        for i,value in ipairs(lines) do
            text(value,GAME_W*.5,GAME_H*.53+((#lines+1)/2-i)*size*1.15)
        end

        -- Arena rusza dopiero po swiadomym kliknieciu GO.
        self:drawGoButton()
    end

    popStyle()
end

function ArenaTipScreen:draw()
    clearScreenBlack()
    if drawMainMenuPixelBackground then drawMainMenuPixelBackground(self) end

    if self.phase == "tip" then
        self:drawTip()
    else
        self:drawCountdownPhase()
    end
end

function ArenaTipScreen:previousTip()
    self.tipIndex = self.tipIndex - 1
    if self.tipIndex < 1 then self.tipIndex = #self.tipDefinitions end
end

function ArenaTipScreen:nextTip()
    self.tipIndex = self.tipIndex + 1
    if self.tipIndex > #self.tipDefinitions then self.tipIndex = 1 end
end

function ArenaTipScreen:touched(touch)
    if not touch or touch.state ~= BEGAN then return false end

    ------------------------------------------------
    -- FINAL PRZED ARENA:
    -- po 3-2-1 ekran czeka na GO.
    ------------------------------------------------
    if self.phase == "action" then
        if self:isInside(touch,self.goButton) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self:finish()
        end
        return true
    end

    if self.phase ~= "tip" then return true end

    if self.previewMode and self:isInside(touch,self.leftButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:previousTip()
        return true
    end

    if self.previewMode and self:isInside(touch,self.rightButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:nextTip()
        return true
    end

    if self:isInside(touch,self.goButton) then
        if not self.previewMode and not self.loadingReady then
            return true
        end

        if gameAudioMenuClick then gameAudioMenuClick() end

        if self.previewMode then
            self:finish()
        else
            self.phase = "ready"
            self.phaseTimer = 0
        end
        return true
    end

    return true
end
