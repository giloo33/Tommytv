-- DefeatScreen.lua | 2026-12-04
-- Hooligan Numer Jeden by Tomasz Ortyl
-- SECOND CHANCE | SecondChanceScreen: from column 7 with the heart left on the map, Izzy gets up, runagain voice, PLAY FROM COLUMN 7 / END RUN (with confirm)
-- IZZY DEFEAT SCREEN

DefeatScreen = class()
DefeatScreen.deathVoiceDuration = 12.199184

function DefeatScreen.getDeathVoice()
    if Localization and Localization.currentLanguage == "EN" then
        return "Easy_Przegrana_UK",13.792653061
    end
    return "dzwiek_smierc_izzy",DefeatScreen.deathVoiceDuration
end


function DefeatScreen:init(izzyUnit, onBack)

    self.onBack = onBack
    self.timer = 0

    self.startX =
        izzyUnit
        and
        izzyUnit.x
        or
        GAME_W * 0.50

    self.startY =
        izzyUnit
        and
        izzyUnit.y
        or
        GAME_H * 0.50

    self.startFacing =
        izzyUnit
        and
        izzyUnit.facing
        or
        1

    self.izzyBaseScale =
        (
            izzyUnit
            and
            izzyUnit.scale
            or
            1.50
        )
        *
        (
            UNIT_VISUAL_SCALE
            or
            2.20
        )

    self.izzyImage =
        (
            izzyUnit
            and
            izzyUnit.deadFrame
        )
        or
        asset.izzy_dead_01

    self.bloodImage =
        asset.blood_stain_04

    self.targetX = GAME_W * 0.50
    self.targetY = GAME_H * 0.50

    self.targetIzzyMultiplier = 2.8

    -- stain_04 powiekszona o 30%
    self.bloodScale =
        (
            EFFECT_VISUAL_SCALE
            or
            2.00
        ) * 1.30

    ------------------------------------------------
    -- TIMING - WOLNA SEKWENCJA DEFEAT
    --
    -- 0.00 -> 2.00 s:
    -- walka powoli wygasa do czerni,
    -- IZZY zostaje jeszcze w miejscu smierci.
    --
    -- 2.00 -> 3.35 s:
    -- IZZY rosnie i przesuwa sie do srodka.
    -- Pod nim fade'em pojawia sie blood_stain_04.
    --
    -- od 3.55 s:
    -- pulsujace YOU'RE DEAD! + YOU'RE NO HERO.
    --
    -- Polowa nagrania:
    -- Przycisk KONIEC.
    ------------------------------------------------

    self.worldSlowScale = 0.24
    self.worldFreezeAt = 2.00

    self.moveStart = 2.00
    self.moveDuration = 1.35

    self.blackoutStart = 0.00
    self.blackoutDuration = 2.00

    self.bloodFadeStart = 2.15
    self.bloodFadeDuration = 0.85

    local _,voiceDuration = DefeatScreen.getDeathVoice()
    self.deathVoiceDuration = voiceDuration
    self.deadTextStart = 3.55
    self.heroTextStart = 3.78
    self.buttonStart = self.deadTextStart + self.deathVoiceDuration * 0.5

    self.textFadeDuration = 0.40

    self.deadTextPulseSpeed = 4.2
    self.deadTextPulseAmount = 0.08

    ------------------------------------------------
    -- TYPO
    ------------------------------------------------

    self.fontName = "VCROSDMono"
    self.deadFontSize = 150
    self.heroFontSize = 88
    self.buttonFontSize = 44

    ------------------------------------------------
    -- BUTTON
    ------------------------------------------------

    self.buttonW = 760
    self.buttonH = 112
    self.buttonX = GAME_W * 0.50
    self.buttonY = GAME_H * 0.13
end


function DefeatScreen:clamp01(v)
    return math.max(0, math.min(1, v))
end


function DefeatScreen:easeOutCubic(p)

    p = self:clamp01(p)

    return
        1 -
        (1 - p) ^
        3
end


function DefeatScreen:update(dt)
    self.timer =
        self.timer +
        (dt or 0)
    -- Dopiero gotowa plansza posmiertna; nie moment utraty HP.
    if not self.deathVoicePlayed and self.timer >= self.deadTextStart then
        if self.timer >= (self.nextDeathVoiceAttempt or 0) then
            self.nextDeathVoiceAttempt=self.timer+0.5
            if self:playDeathVoice() and self.timer < self.buttonStart then
                self.buttonStart = self.timer + self.deathVoiceDuration * 0.5
            end
        end
    end
end


-- The screen can also work with Main versions without the shared voice channel.
function DefeatScreen:playDeathVoice()
    if self.deathVoicePlayed then return true end
    if isGameAudioEnabled and not isGameAudioEnabled() then return false end
    local volume=getGameSfxVolume and getGameSfxVolume() or 0.8
    if volume<=0 then return false end

    if playIzzyVoice then
        local ok,played=pcall(playIzzyVoice,"death",true)
        if ok and played then
            self.deathVoicePlayed=true
            return true
        end
    end

    local voiceKey=DefeatScreen.getDeathVoice()
    local ok,source=pcall(function()
        local voiceAsset=asset[voiceKey]
        if not voiceAsset then error("Brak asset."..voiceKey) end
        return sound(voiceAsset,volume,1.0,0,false)
    end)
    if not ok then
        if not self.deathVoiceErrorPrinted then
            print("DefeatScreen: nie mozna odtworzyc "..voiceKey..".wav: "..tostring(source))
            self.deathVoiceErrorPrinted=true
        end
        return false
    end
    self.deathVoiceSource=source
    if source then pcall(function() source.looping=false end) end
    self.deathVoicePlayed=true
    return true
end

function DefeatScreen:getWorldTimeScale()

    if self.timer < self.worldFreezeAt then
        return self.worldSlowScale
    end

    return 0
end


function DefeatScreen:getMoveProgress()

    return
        self:easeOutCubic(
            (
                self.timer -
                self.moveStart
            )
            /
            self.moveDuration
        )
end


function DefeatScreen:getBlackAlpha()

    local p =
        self:clamp01(
            (
                self.timer -
                self.blackoutStart
            )
            /
            self.blackoutDuration
        )

    return 255 * p
end


function DefeatScreen:getFade(startTime)

    return
        self:clamp01(
            (
                self.timer -
                startTime
            )
            /
            self.textFadeDuration
        )
end


function DefeatScreen:getIzzyTransform()

    local p =
        self:getMoveProgress()

    local x =
        self.startX +
        (
            self.targetX -
            self.startX
        )
        *
        p

    local y =
        self.startY +
        (
            self.targetY -
            self.startY
        )
        *
        p

    local multiplier =
        1 +
        (
            self.targetIzzyMultiplier -
            1
        )
        *
        p

    return
        x,
        y,
        self.izzyBaseScale *
        multiplier
end


function DefeatScreen:drawBlackout()

    local alpha =
        self:getBlackAlpha()

    if alpha <= 0 then
        return
    end

    pushStyle()
    noStroke()
    rectMode(CORNER)

    fill(
        0,
        0,
        0,
        alpha
    )

    rect(
        0,
        0,
        GAME_W,
        GAME_H
    )

    popStyle()
end


function DefeatScreen:getBloodAlpha()

    return
        255 *
        self:clamp01(
            (
                self.timer -
                self.bloodFadeStart
            )
            /
            self.bloodFadeDuration
        )
end


function DefeatScreen:drawBlood(x, y)

    if not self.bloodImage then
        return
    end

    local ok, w, h =
        pcall(
            spriteSize,
            self.bloodImage
        )

    if
        not ok
        or
        not w
        or
        not h
    then
        return
    end

    local alpha =
        self:getBloodAlpha()

    if alpha <= 0 then
        return
    end

    local p =
        alpha / 255

    local scaleIn =
        0.86 +
        0.14 *
        p

    pushStyle()

    tint(
        255,
        255,
        255,
        alpha
    )

    sprite(
        self.bloodImage,
        x,
        y - GAME_H * 0.070,
        w * self.bloodScale * scaleIn,
        h * self.bloodScale * scaleIn
    )

    popStyle()
end


function DefeatScreen:drawIzzy(x, y, drawScale)

    if not self.izzyImage then
        return
    end

    pushMatrix()
    pushStyle()

    translate(x, y)

    scale(
        drawScale *
        self.startFacing,
        drawScale
    )

    tint(
        255,
        255,
        255,
        255
    )

    sprite(
        self.izzyImage,
        0,
        0
    )

    popStyle()
    popMatrix()
end


function DefeatScreen:drawTexts()

    pushStyle()

    font(self.fontName)
    textMode(CENTER)

    local english=Localization and Localization.currentLanguage=="EN"
    local deadText=english and "NICE ONE, MATE. NOW I'M DEAD!" or "NO I TAK GRALES, ZE NIE ZYJE!"
    local heroText=english and "GO ON, HAVE ANOTHER GO!" or "NO ALE SPROBUJ JESZCZE RAZ!"

    local deadAlpha =
        255 *
        self:getFade(
            self.deadTextStart
        )

    fill(
        255,
        255,
        255,
        deadAlpha
    )

    local deadPulse =
        1.0

    if self.timer >= self.deadTextStart then

        deadPulse =
            1.0 +
            self.deadTextPulseAmount *
            (
                0.5 +
                0.5 *
                math.sin(
                    (
                        self.timer -
                        self.deadTextStart
                    )
                    *
                    self.deadTextPulseSpeed
                )
            )
    end

    -- Fit the longer sentence with room for the full pulse animation.
    fontSize(self.deadFontSize)
    local width=textSize(deadText)
    local fittedSize=math.min(self.deadFontSize,
        self.deadFontSize*GAME_W*.90/math.max(1,width*(1+self.deadTextPulseAmount)))
    fontSize(fittedSize*deadPulse)
    text(deadText,GAME_W*.50,GAME_H*.79)

    local heroAlpha =
        255 *
        self:getFade(
            self.heroTextStart
        )

    fill(
        255,
        255,
        255,
        heroAlpha
    )

    fontSize(
        self.heroFontSize
    )

    text(
        heroText,
        GAME_W * 0.50,
        GAME_H * 0.68
    )

    popStyle()
end


function DefeatScreen:drawBackButton()

    local p =
        self:getFade(
            self.buttonStart
        )

    if p <= 0 then
        return
    end

    local alpha =
        255 *
        p

    pushStyle()

    rectMode(CENTER)
    noStroke()

    fill(
        255,
        255,
        255,
        alpha
    )

    rect(
        self.buttonX,
        self.buttonY,
        self.buttonW,
        self.buttonH
    )

    font(self.fontName)
    textMode(CENTER)

    fill(
        0,
        0,
        0,
        alpha
    )

    fontSize(
        self.buttonFontSize
    )

    text(
        L("back_to_team"),
        self.buttonX,
        self.buttonY
    )

    popStyle()
end


function DefeatScreen:draw()

    -- najpierw cala walka wygasa do czerni
    self:drawBlackout()

    local x, y, drawScale =
        self:getIzzyTransform()

    -- stain_04 zawsze pod IZZY
    self:drawBlood(
        x,
        y
    )

    self:drawIzzy(
        x,
        y,
        drawScale
    )

    self:drawTexts()
    self:drawBackButton()
end


function DefeatScreen:touched(touch)

    if
        not touch
        or
        touch.state ~= BEGAN
        or
        self.timer < self.buttonStart
    then
        return false
    end

    local halfW =
        self.buttonW * 0.5

    local halfH =
        self.buttonH * 0.5

    local inside =
        touch.x >= self.buttonX - halfW
        and
        touch.x <= self.buttonX + halfW
        and
        touch.y >= self.buttonY - halfH
        and
        touch.y <= self.buttonY + halfH

    if inside and self.onBack then
        if self.deathVoiceSource then
            pcall(function() self.deathVoiceSource:stop() end)
            self.deathVoiceSource=nil
        end
        if stopIzzyVoice then stopIzzyVoice() end
        self.onBack()
        return true
    end

    return false
end


------------------------------------------------
-- SECOND CHANCE SCREEN
--
-- Ten sam ekran smierci, ale po zblizeniu Izzy WSTAJE.
-- Pokazywany tylko, gdy serduszko lezy na 7. kolumnie
-- (zapis DRUGIEJ SZANSY istnieje). Dwa wybory:
--   GRAJ OD 7. KOLUMNY  -> onRetry
--   KONIEC RUNU         -> pytanie TAK/NIE -> onEndRun
------------------------------------------------

SecondChanceScreen = class(DefeatScreen)

function SecondChanceScreen.getVoice()
    if Localization and Localization.currentLanguage == "EN" then
        return "runagaineng",6.844083
    end
    return "runagainpl",7.079208
end

function SecondChanceScreen:init(izzyUnit,onRetry,onEndRun)
    DefeatScreen.init(self,izzyUnit,nil)
    self.onRetry=onRetry
    self.onEndRun=onEndRun

    self.lyingImage=self.izzyImage
    self.standImage=asset.izzy_stand_01 or asset.izzy_idle_01
    self.idleFrames={asset.izzy_idle_01,asset.izzy_idle_02}
    self.heartImage=nil
    do
        local ok,img=pcall(function() return asset.heart_2ch end)
        if ok then self.heartImage=img end
    end

    -- Lezy po zblizeniu (3.35 s), potem wstaje.
    self.standStart=3.45
    self.standDuration=0.60
    self.heartStart=self.standStart+self.standDuration
    self.deadTextStart=self.heartStart+0.20
    self.heroTextStart=self.deadTextStart+0.23
    local _,voiceDuration=SecondChanceScreen.getVoice()
    self.voiceDuration=voiceDuration
    self.buttonStart=self.deadTextStart+math.min(3.5,voiceDuration*.5)

    -- Stojacy Izzy miesci sie miedzy napisami a przyciskami.
    self.standTop=GAME_H*.62
    self.standBottom=GAME_H*.25
    self.standY=(self.standTop+self.standBottom)*.5
    local frameH=nil
    pcall(function() local _,h=spriteSize(self.standImage);frameH=h end)
    local lyingScale=self.izzyBaseScale*self.targetIzzyMultiplier
    self.standScale=lyingScale
    if frameH and frameH>0 then
        self.standScale=math.min(lyingScale,(self.standTop-self.standBottom)/frameH)
    end

    self.retryButton={x=GAME_W*.5-470,y=GAME_H*.16,w=860,h=112}
    self.endButton={x=GAME_W*.5+470,y=GAME_H*.16,w=860,h=112}
    self.confirmYes={x=GAME_W*.5-420,y=GAME_H*.30,w=600,h=120}
    self.confirmNo={x=GAME_W*.5+420,y=GAME_H*.30,w=600,h=120}
    self.confirm=false
end

function SecondChanceScreen:update(dt)
    self.timer=self.timer+(dt or 0)
    if self.confirm then self.confirmTime=(self.confirmTime or 0)+(dt or 0) end
    if not self.voicePlayed and self.timer>=self.deadTextStart
        and self.timer>=(self.nextVoiceAttempt or 0) then
        self.nextVoiceAttempt=self.timer+0.5
        self:playVoice()
    end
end

function SecondChanceScreen:playVoice()
    if self.voicePlayed then return true end
    if isGameAudioEnabled and not isGameAudioEnabled() then self.voicePlayed=true return false end
    local volume=getGameSfxVolume and getGameSfxVolume() or 0.8
    if volume<=0 then self.voicePlayed=true return false end
    if stopIzzyVoice then stopIzzyVoice() end
    local key=SecondChanceScreen.getVoice()
    local ok,source=pcall(function()
        local a=asset[key]
        if not a then error("Brak asset."..key) end
        return sound(a,volume,1.0,0,false)
    end)
    if voiceDiagNote then voiceDiagNote(key,ok and source~=nil) end
    if not ok then
        if not self.voiceErrorPrinted then
            print("SecondChanceScreen: nie mozna odtworzyc "..key..".wav: "..tostring(source))
            self.voiceErrorPrinted=true
        end
        return false
    end
    self.voiceSource=source
    if source then pcall(function() source.looping=false end) end
    self.voicePlayed=true
    return true
end

function SecondChanceScreen:stopVoice()
    if self.voiceSource then
        -- Zakonczonego nagrania nie zatrzymujemy (patrz VOICE DIAG).
        if self.timer<self.deadTextStart+self.voiceDuration-.05 then
            pcall(function() self.voiceSource:stop() end)
        elseif holdVoiceSource then
            holdVoiceSource(self.voiceSource)
        end
        self.voiceSource=nil
    end
end

function SecondChanceScreen:getStandProgress()
    local p=self:clamp01((self.timer-self.standStart)/self.standDuration)
    return p*p*(3-2*p)
end

function SecondChanceScreen:getIzzyTransform()
    local x,y,lyingScale=DefeatScreen.getIzzyTransform(self)
    local p=self:getStandProgress()
    if p<=0 then return x,y,lyingScale end
    return x,y+(self.standY-y)*p,lyingScale+(self.standScale-lyingScale)*p
end

function SecondChanceScreen:drawSprite(img,x,y,drawScale,alpha,lift)
    if not img or alpha<=0 then return end
    pushMatrix();pushStyle()
    translate(x,y+(lift or 0))
    scale(drawScale*self.startFacing,drawScale)
    tint(255,255,255,alpha)
    sprite(img,0,0)
    popStyle();popMatrix()
end

function SecondChanceScreen:drawHeart(x,y,drawScale)
    if not self.heartImage then return end
    local a=self:clamp01((self.timer-self.heartStart)/0.40)
    if a<=0 then return end
    local okI,_,ih=pcall(spriteSize,self.standImage)
    local okH,hw,hh=pcall(spriteSize,self.heartImage)
    if not okI or not okH or not ih or not hh or hh<=0 then return end
    -- Jak na mapie: serduszko w rozmiarze klatki Izziego, 80%, 15/420 wyzej.
    local frameScale=ih*drawScale/hh
    local pulse=.5+.5*math.sin(self.timer*4.0)
    local s=frameScale*.80*(1+.07*pulse)
    local lift=ih*drawScale*15/420
    pushMatrix();pushStyle()
    translate(x,y+lift)
    scale(s,s)
    tint(255,255,255,(215+40*pulse)*a)
    sprite(self.heartImage,0,0)
    popStyle();popMatrix()
end

function SecondChanceScreen:drawIzzy(x,y,drawScale)
    local p=self:getStandProgress()
    if p<1 then
        -- Wstawanie: lezacy znika, stojacy pojawia sie z malym podskokiem.
        self:drawSprite(self.lyingImage,x,y,drawScale,255*(1-p))
        local hop=math.sin(p*math.pi)*GAME_H*.025
        self:drawSprite(self.standImage,x,y,drawScale,255*p,hop)
        return
    end
    self:drawHeart(x,y,drawScale)
    local frames=self.idleFrames
    local img=frames[1+math.floor((self.timer-self.standStart-self.standDuration)/0.28)%#frames]
        or self.standImage
    self:drawSprite(img,x,y,drawScale,255)
end

function SecondChanceScreen:fitText(str,maxSize,maxW,pulseAmount)
    fontSize(maxSize)
    local w=textSize(str)
    return math.min(maxSize,maxSize*maxW/math.max(1,w*(1+(pulseAmount or 0))))
end

function SecondChanceScreen:drawTexts()
    pushStyle()
    font(self.fontName)
    textMode(CENTER)
    local en=Localization and Localization.currentLanguage=="EN"
    local line1=en and "YOU LOST. THEY PROPER BATTERED YOU!"
        or "PRZEGRALES, OBILI CIE! ...ALE ZASZEDLES DALEKO."
    local line2=en and "...BUT YOU GOT THIS FAR. YOU'VE STILL GOT ONE MORE SHOT."
        or "MASZ JESZCZE JEDNA ZAPISANA SZANSE!"

    local a1=255*self:getFade(self.deadTextStart)
    if a1>0 then
        local pulse=1+self.deadTextPulseAmount*(.5+.5*math.sin((self.timer-self.deadTextStart)*self.deadTextPulseSpeed))
        local size=self:fitText(line1,self.deadFontSize,GAME_W*.90,self.deadTextPulseAmount)
        fontSize(size*pulse)
        fill(255,220,40,a1)
        text(line1,GAME_W*.50,GAME_H*.79)
    end
    local a2=255*self:getFade(self.heroTextStart)
    if a2>0 then
        fontSize(self:fitText(line2,self.heroFontSize,GAME_W*.90))
        fill(255,255,255,a2)
        text(line2,GAME_W*.50,GAME_H*.68)
    end
    popStyle()
end

function SecondChanceScreen:drawButtonBox(b,label,color,alpha)
    rectMode(CENTER);noStroke()
    fill(color[1],color[2],color[3],alpha)
    rect(b.x,b.y,b.w,b.h)
    fill(0,0,0,alpha)
    fontSize(self:fitText(label,self.buttonFontSize,b.w-60))
    text(label,b.x,b.y)
end

function SecondChanceScreen:drawBackButton()
    local p=self:getFade(self.buttonStart)
    if p<=0 then return end
    local a=255*p
    local en=Localization and Localization.currentLanguage=="EN"
    pushStyle()
    font(self.fontName);textMode(CENTER)
    self:drawButtonBox(self.retryButton,en and "PLAY FROM COLUMN 7" or "GRAJ OD 7. KOLUMNY",{255,220,40},a)
    self:drawButtonBox(self.endButton,en and "END RUN" or "KONIEC RUNU",{255,255,255},a)
    fill(170,170,170,a)
    fontSize(30)
    text(en and "TEAM, CARDS AND IZZY'S HP RETURN TO AFTER ARENA 6"
        or "EKIPA, KARTY I HP IZZY'EGO WRACAJA DO STANU PO 6. ARENIE",GAME_W*.5,GAME_H*.075)
    popStyle()
end

function SecondChanceScreen:drawConfirm()
    local en=Localization and Localization.currentLanguage=="EN"
    local t=self.confirmTime or 0
    local pulse=.5+.5*math.sin(t*4.2)
    pushStyle()
    rectMode(CORNER);noStroke();fill(0,0,0,225)
    rect(0,0,GAME_W,GAME_H)
    font(self.fontName);textMode(CENTER)
    fontSize(118+pulse*14);fill(235,40,40,190+65*pulse)
    text(en and "ARE YOU SURE?" or "NA PEWNO?",GAME_W*.5,GAME_H*.62)
    fontSize(44);fill(255,90,70)
    text(en and "THIS IS YOUR LAST CHANCE" or "TO TWOJA OSTATNIA SZANSA",GAME_W*.5,GAME_H*.49)
    fill(255)
    text(en and "THE RUN WILL END" or "RUN ZOSTANIE ZAKONCZONY",GAME_W*.5,GAME_H*.44)
    self:drawButtonBox(self.confirmYes,en and "YES" or "TAK",{255,255,255},255)
    self:drawButtonBox(self.confirmNo,en and "NO" or "NIE",{255,255,255},255)
    popStyle()
end

function SecondChanceScreen:draw()
    DefeatScreen.draw(self)
    if self.confirm then self:drawConfirm() end
end

function SecondChanceScreen:isInsideBox(t,b)
    return math.abs(t.x-b.x)<=b.w*.5 and math.abs(t.y-b.y)<=b.h*.5
end

function SecondChanceScreen:touched(touch)
    if not touch or touch.state~=BEGAN or self.timer<self.buttonStart or self.done then return false end
    if self.confirm then
        if self:isInsideBox(touch,self.confirmYes) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self.done=true
            self:stopVoice()
            if self.onEndRun then self.onEndRun() end
            return true
        elseif self:isInsideBox(touch,self.confirmNo) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self.confirm=false
            return true
        end
        return false
    end
    if self:isInsideBox(touch,self.retryButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self.done=true
        self:stopVoice()
        if self.onRetry then self.onRetry() end
        return true
    elseif self:isInsideBox(touch,self.endButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self.confirm=true;self.confirmTime=0
        return true
    end
    return false
end
