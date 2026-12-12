-- NewCardUnlockScreen.lua | 2026-12-12
-- Hooligan Numer Jeden by Tomasz Ortyl
-- V46 | napis TA KARTA NA STALE JEST TWOJA! / THIS CARD IS YOURS FOR GOOD! (styl i rozmiar 75 jak w skarbie)
-- Achievement reveal V3: achievement title -> unlock title -> equal-size reverse -> flip -> class-colored celebration -> GO.

NewCardUnlockScreen = class()

function NewCardUnlockScreen:init(reward,onContinue)
    if type(reward)=="table" then
        self.rewardType = tostring(reward.rewardType or "CARD")
        self.rewardId = reward.rewardId
    else
        self.rewardType = "CARD"
        self.rewardId = reward
    end

    self.cardId = self.rewardType=="CARD" and self.rewardId or nil
    self.heroId = self.rewardType=="HERO" and self.rewardId or nil
    self.onContinue = onContinue
    self.fontName = "VCROSDMono"
    self.timer = 0

    -- Czytelne, etapowe reveal. Karta od pierwszej klatki swojego etapu ma docelowy rozmiar.
    self.achievementTitleDuration = 2.50
    self.unlockTitleDuration = 2.50
    self.titleDuration = self.achievementTitleDuration + self.unlockTitleDuration
    self.reverseDuration = 1.55
    self.flipDuration = 0.42
    self.postRevealDelay = 0.65

    self.cardW = 528
    self.cardH = 755.5
    self.cardX = GAME_W*0.5
    -- Reveal podniesiony o ok. 100 px wzgledem poprzedniej wersji.
    self.cardY = GAME_H*0.49 + 100

    self.goButton = {x=GAME_W*0.5,y=82,w=430,h=104}
    self.renderer = BattleCardHUD and BattleCardHUD(nil,nil,nil,nil,nil) or nil
    self.reverseImage = nil

    self.pixels = {}
    for i=1,250 do
        local size=math.random(10,78)
        local speed=math.random(6,24)
        local angle=math.random()*math.pi*2
        self.pixels[#self.pixels+1]={
            x=math.random()*GAME_W,y=math.random()*GAME_H,size=size,
            vx=math.cos(angle)*speed,vy=math.sin(angle)*speed,
            shade=math.random(8,28),alpha=math.random(80,180),phase=math.random()*math.pi*2
        }
    end

    self.burstParticles={}
    self.streamTimer=0
    self.nextStream=0
    self.revealTriggered=false
end

function NewCardUnlockScreen:clamp01(v) return math.max(0,math.min(1,v or 0)) end
function NewCardUnlockScreen:isInside(t,r) return t.x>=r.x-r.w*.5 and t.x<=r.x+r.w*.5 and t.y>=r.y-r.h*.5 and t.y<=r.y+r.h*.5 end
function NewCardUnlockScreen:isPL() return Localization and Localization.currentLanguage=="PL" end

function NewCardUnlockScreen:getAchievementTitle()
    return self:isPL() and "UKONCZONY ACHIEVEMENT" or "ACHIEVEMENT COMPLETE"
end

function NewCardUnlockScreen:getTitle()
    if self.rewardType=="HERO" then return self:isPL() and "ODKRYTY HERO" or "HERO UNLOCKED" end
    return self:isPL() and "ODKRYTA KARTA" or "CARD UNLOCKED"
end

function NewCardUnlockScreen:getAddedText()
    if self.rewardType=="HERO" then return self:isPL() and "TEN HERO NA STALE JEST TWOJ!" or "THIS HERO IS YOURS FOR GOOD!" end
    return self:isPL() and "TA KARTA NA STALE JEST TWOJA!" or "THIS CARD IS YOURS FOR GOOD!"
end

function NewCardUnlockScreen:drawPixels()
    pushStyle(); rectMode(CENTER); noStroke()
    local t=ElapsedTime or 0
    for _,p in ipairs(self.pixels) do
        local m=p.size*1.5
        local x=((p.x+p.vx*t+m)%(GAME_W+m*2))-m
        local y=((p.y+p.vy*t+m)%(GAME_H+m*2))-m
        local pulse=.82+.18*math.sin(t*.45+p.phase)
        local s=math.floor(p.shade*pulse+.5)
        fill(s,s,s,p.alpha); rect(x,y,p.size,p.size)
    end
    popStyle()
end

function NewCardUnlockScreen:getReverseImage()
    if self.reverseImage then return self.reverseImage end
    if not self.renderer or not self.renderer.drawLockedCardBack then return nil end
    local pad=28
    local baseW=self.renderer.CARD_W or 211.33
    local baseH=self.renderer.CARD_H or 302.4
    local img=image(baseW+pad*2,baseH+pad*2)
    setContext(img); background(0,0,0,0)
    pushMatrix(); translate(pad,pad); self.renderer:drawLockedCardBack(true); popMatrix()
    setContext()
    self.reverseImage=img
    return img
end

function NewCardUnlockScreen:drawReverse(alpha,scaleX,scaleY,angle,xOff,yOff)
    if not self.renderer or not self.renderer.drawLockedCardBack then return end

    -- Rewers rysujemy BEZPOSREDNIO tym samym ukladem transformacji co face.
    -- Dzieki temu jego widoczny prostokat ma zawsze dokladnie cardW x cardH
    -- i nie zalezy od zadnych buforow / przezroczystych marginesow obrazka.
    pushStyle(); pushMatrix()
    translate(self.cardX+(xOff or 0),self.cardY+(yOff or 0))
    rotate(angle or 0)

    local baseW=self.renderer.CARD_W or 260
    local baseH=self.renderer.CARD_H or 372

    scale(
        (self.cardW/baseW)*(scaleX or 1),
        (self.cardH/baseH)*(scaleY or 1)
    )
    translate(-baseW*.5,-baseH*.5)

    tint(255,255,255,alpha or 255)
    self.renderer:drawLockedCardBack(true)
    noTint()

    popMatrix(); popStyle()
end

function NewCardUnlockScreen:drawFace(alpha,scaleX,scaleY,angle,xOff,yOff)
    if not self.renderer then return end
    pushStyle(); pushMatrix()
    translate(self.cardX+(xOff or 0),self.cardY+(yOff or 0))
    rotate(angle or 0)
    local baseW=self.renderer.CARD_W or 211.33
    local baseH=self.renderer.CARD_H or 302.4
    scale((self.cardW/baseW)*(scaleX or 1),(self.cardH/baseH)*(scaleY or 1))
    translate(-baseW*.5,-baseH*.5)
    tint(255,255,255,alpha or 255)
    if self.rewardType=="HERO" and self.renderer.drawHeroCardFace then
        self.renderer:drawHeroCardFace(self.heroId,nil)
    elseif self.renderer.drawBlueCardFace then
        self.renderer:drawBlueCardFace(self.cardId)
    end
    noTint(); popMatrix(); popStyle()
end

function NewCardUnlockScreen:spawnBurst(count)
    count=count or 54
    local heroBurst = self.rewardType=="HERO"
    for i=1,count do
        local a=math.random()*math.pi*2
        local speed=heroBurst and math.random(220,650) or math.random(180,560)
        local colorKind=math.random(1,6)
        local r,g,b
        if heroBurst then
            -- HERO: duze, jasne blekitne piksele jak kolor kart HERO.
            r,g,b=105,205,255
            if colorKind==2 then r,g,b=135,220,255
            elseif colorKind==3 then r,g,b=175,232,255
            elseif colorKind==4 then r,g,b=205,242,255
            elseif colorKind==5 then r,g,b=75,180,245
            elseif colorKind==6 then r,g,b=255,255,255 end
        else
            -- Pozostale unlocki korzystaja z celebracji GOLD/TREASURE.
            r,g,b=255,215,25
            if colorKind==2 then r,g,b=255,228,62
            elseif colorKind==3 then r,g,b=255,239,112
            elseif colorKind==4 then r,g,b=255,248,175
            elseif colorKind==5 then r,g,b=255,255,255 end
        end
        self.burstParticles[#self.burstParticles+1]={
            x=self.cardX+math.random(-150,150), y=self.cardY+math.random(-220,220),
            vx=math.cos(a)*speed, vy=math.sin(a)*speed,
            size=heroBurst and math.random(18,48) or math.random(10,30),
            life=0, maxLife=heroBurst and math.random(85,150)/100 or math.random(70,130)/100,
            gravity=heroBurst and math.random(50,120) or math.random(70,150),
            spin=math.random(-180,180), angle=math.random(-15,15),
            r=r,g=g,b=b
        }
    end
end

function NewCardUnlockScreen:updateBurst(dt)
    for i=#self.burstParticles,1,-1 do
        local p=self.burstParticles[i]; p.life=p.life+dt
        if p.life>=p.maxLife then table.remove(self.burstParticles,i) else
            p.vy=p.vy-p.gravity*dt; p.x=p.x+p.vx*dt; p.y=p.y+p.vy*dt; p.angle=p.angle+p.spin*dt
        end
    end
end

function NewCardUnlockScreen:drawBurst()
    pushStyle(); rectMode(CENTER); noStroke()
    for _,p in ipairs(self.burstParticles) do
        local t=self:clamp01(p.life/p.maxLife)
        local alpha=255*(1-t)*(1-t)
        local sc=1-.28*t
        pushMatrix(); translate(p.x,p.y); rotate(p.angle); fill(p.r,p.g,p.b,alpha); rect(0,0,p.size*sc,p.size*sc); popMatrix()
    end
    popStyle()
end

function NewCardUnlockScreen:playCardAddedVoice()
    self.cardAddedVoicePlayed = true
    if isGameAudioEnabled and not isGameAudioEnabled() then return end
    local volume = getGameSfxVolume and getGameSfxVolume() or .8
    if volume <= 0 then return end

    local en = Localization and Localization.currentLanguage == "EN"
    local key = en and "Easy_Skarb_Nagroda_UK" or "izzy_skarb_nagroda"
    local ok,source = pcall(function()
        local clip = asset[key]
        if not clip then return nil end
        if stopIzzyVoice then stopIzzyVoice() end
        return sound(clip,volume,1,0,false)
    end)
    if ok then self.cardAddedVoice = source end
end

function NewCardUnlockScreen:update(dt)
    dt=dt or 0
    self.timer=self.timer+dt
    local revealAt=self.titleDuration+self.reverseDuration+self.flipDuration*.5
    if not self.revealTriggered and self.timer>=revealAt then
        self.revealTriggered=true
        self:spawnBurst(72)
        self.streamTimer=0; self.nextStream=.20
    end
    if self.revealTriggered then
        self.streamTimer=self.streamTimer+dt
        if self.streamTimer>=self.nextStream and self.timer < self.titleDuration+self.reverseDuration+self.flipDuration+self.postRevealDelay+1.5 then
            self.streamTimer=0; self.nextStream=math.random(24,48)/100; self:spawnBurst(20)
        end
    end
    self:updateBurst(dt)
    if self.rewardType == "CARD" and not self.cardAddedVoicePlayed
        and self.timer >= self.titleDuration+self.reverseDuration+self.flipDuration then
        self:playCardAddedVoice()
    end
end

function NewCardUnlockScreen:drawPulsingTitle(textValue,localTime,duration)
    local p=self:clamp01(localTime/duration)
    local fadeIn=self:clamp01(p/0.16)
    local fadeOut=self:clamp01((1-p)/0.24)
    local alpha=255*math.min(fadeIn,fadeOut)
    local pulse=1+.04*math.sin(localTime*9.0)
    pushStyle(); font(self.fontName); textMode(CENTER); fill(255,255,255,alpha); fontSize(108*pulse)
    text(textValue,GAME_W*.5,GAME_H*.56)
    popStyle()
end

function NewCardUnlockScreen:drawTitleStage()
    if self.timer < self.achievementTitleDuration then
        self:drawPulsingTitle(self:getAchievementTitle(),self.timer,self.achievementTitleDuration)
    else
        local t=self.timer-self.achievementTitleDuration
        self:drawPulsingTitle(self:getTitle(),t,self.unlockTitleDuration)
    end
end

function NewCardUnlockScreen:draw()
    background(0); self:drawPixels(); self:drawBurst()

    if self.timer < self.titleDuration then
        self:drawTitleStage()
        return
    end

    local localT=self.timer-self.titleDuration
    local angle=0; local xOff=0; local yOff=0; local pulse=1

    if localT < self.reverseDuration then
        local p=self:clamp01(localT/self.reverseDuration)
        -- Drganie narasta do reveal; caly czas pelny, duzy rewers.
        local strength=.35+2.65*p*p
        angle=math.sin(localT*(7+10*p))*strength
        xOff=math.sin(localT*(13+8*p))*3.5*p
        yOff=math.sin(localT*(9+6*p))*2.0*p
        pulse=1+.018*math.sin(localT*4.2)
        self:drawReverse(255,pulse,pulse,angle,xOff,yOff)
        return
    end

    local flipT=localT-self.reverseDuration
    if flipT < self.flipDuration then
        local p=self:clamp01(flipT/self.flipDuration)
        if p<.5 then
            local sx=1-(p/.5)
            self:drawReverse(255,math.max(.02,sx),1,math.sin(localT*20)*1.2,0,0)
        else
            local sx=(p-.5)/.5
            self:drawFace(255,math.max(.02,sx),1,math.sin(localT*16)*.8,0,0)
        end
        return
    end

    -- Odkryta karta zyje subtelnie; bez skoku rozmiaru.
    local revealedT=flipT-self.flipDuration
    local liveAngle=math.sin(revealedT*7.0)*.65
    local liveX=math.sin(revealedT*9.0)*2.2
    local liveY=math.sin(revealedT*11.0)*1.5
    local livePulse=1+.018*(.5+.5*math.sin(revealedT*2.2))
    self:drawFace(255,livePulse,livePulse,liveAngle,liveX,liveY)

    if revealedT>=self.postRevealDelay then
        local p=self:clamp01((revealedT-self.postRevealDelay)/.30)
        pushStyle(); font(self.fontName); textMode(CENTER); fill(255,255,255,255*p); fontSize(75)
        text(self:getAddedText(),GAME_W*.5,190)
        popStyle()

        pushStyle(); rectMode(CENTER); noStroke(); fill(255,255,255,255*p)
        rect(self.goButton.x,self.goButton.y,self.goButton.w,self.goButton.h)
        fill(0,0,0,255*p); font(self.fontName); fontSize(64); textMode(CENTER); text("GO",self.goButton.x,self.goButton.y)
        popStyle()
    end
end

function NewCardUnlockScreen:touched(t)
    if not t or t.state~=BEGAN then return false end
    local readyAt=self.titleDuration+self.reverseDuration+self.flipDuration+self.postRevealDelay
    if self.timer<readyAt then
        -- Pierwszy tap nie pomija calej prezentacji; jedynie przyspiesza aktualny etap.
        if self.timer<self.titleDuration then self.timer=self.titleDuration
        elseif self.timer<self.titleDuration+self.reverseDuration then self.timer=self.titleDuration+self.reverseDuration
        elseif self.timer<self.titleDuration+self.reverseDuration+self.flipDuration then self.timer=self.titleDuration+self.reverseDuration+self.flipDuration
        else self.timer=readyAt end
        return true
    end
    if self:isInside(t,self.goButton) and self.onContinue then
        if self.cardAddedVoice then
            pcall(function() self.cardAddedVoice:stop() end)
            self.cardAddedVoice = nil
        end
        self.onContinue()
    end
    return true
end
