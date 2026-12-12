-- RunPauseMenu.lua | 2026-12-12
-- Hooligan Numer Jeden by Tomasz Ortyl
-- V42 | przyciski +15% (828x120, napis 62); MENU GLOWNE czerwone z bialym napisem; TAK w potwierdzeniu czerwone z bialym napisem
-- MODERN FIX | pause menu dim 85% (217/255, was 210 = 82%), rect also covers the screen edges
-- EXIT CONFIRM | MENU GLOWNE asks first (pulsing question, TAK/NIE): on the map the run is saved, in battle the run is abandoned, in WOLNA ARENA the fight ends with the score
-- Pause and in-game audio options.
-- TEAM DEV | new ROZWOJ EKIPY button: build summary screen available any time from the pause menu
RunPauseMenu = class()

function RunPauseMenu:init(onResume,onDeck,onQuit)
    self.onResume=onResume
    self.onDeck=onDeck
    self.onQuit=onQuit
    self.active=false
    self.fontName="VCROSDMono"
    self.view="pause"
    self.buttons={
        {key="resume",labelPL="WZNOW",labelEN="RESUME",x=GAME_W*.5,y=GAME_H*.65,w=828,h=120},
        {key="deck",labelPL="DECK",labelEN="DECK",x=GAME_W*.5,y=GAME_H*.545,w=828,h=120},
        {key="development",labelPL="ROZWOJ EKIPY",labelEN="TEAM PROGRESS",x=GAME_W*.5,y=GAME_H*.44,w=828,h=120},
        {key="options",labelPL="OPCJE",labelEN="OPTIONS",x=GAME_W*.5,y=GAME_H*.335,w=828,h=120},
        {key="quit",labelPL="MENU GLOWNE",labelEN="MAIN MENU",x=GAME_W*.5,y=GAME_H*.23,w=828,h=120}
    }
    self.sliders={
        {key="music",labelPL="MUZYKA",labelEN="MUSIC",x=GAME_W*.5,y=GAME_H*.57,w=900,h=100},
        {key="sfx",labelPL="EFEKTY",labelEN="EFFECTS",x=GAME_W*.5,y=GAME_H*.39,w=900,h=100}
    }
    self.backButton={x=GAME_W*.5,y=GAME_H*.20,w=720,h=110,labelPL="POWROT",labelEN="BACK"}
    self.confirmYes={x=GAME_W*.5-420,y=GAME_H*.30,w=600,h=120}
    self.confirmNo={x=GAME_W*.5+420,y=GAME_H*.30,w=600,h=120}
end

-- Tresc pytania zalezy od miejsca: mapa (zapis), walka (utrata runu), WOLNA ARENA.
function RunPauseMenu:confirmTexts(isPL)
    if FreeFight and FreeFight.active and gameState=="battle" then
        return isPL and "ZAKONCZYC WALKE?" or "END THE FIGHT?",
            isPL and "WYNIK ZOSTANIE ZAPISANY W TABELI" or "YOUR SCORE WILL BE SAVED",
            isPL and "WROCISZ DO MENU GLOWNEGO" or "YOU WILL RETURN TO THE MAIN MENU",
            {255,220,40}
    end
    if gameState=="world_map_test" then
        return isPL and "WYJSC DO MENU?" or "QUIT TO MENU?",
            isPL and "POSTEP RUNU ZOSTANIE ZAPISANY" or "YOUR RUN WILL BE SAVED",
            isPL and "WROCISZ DO NIEGO PRZEZ KONTYNUUJ" or "RESUME IT WITH CONTINUE",
            {255,220,40}
    end
    return isPL and "PRZERWAC RUN?" or "ABANDON THE RUN?",
        isPL and "POSTEP RUNU ZOSTANIE UTRACONY" or "YOUR RUN PROGRESS WILL BE LOST",
        isPL and "TEJ DECYZJI NIE MOZNA COFNAC" or "THIS CANNOT BE UNDONE",
        {255,90,70}
end

function RunPauseMenu:drawConfirm(isPL)
    self.confirmTime=(self.confirmTime or 0)+(DeltaTime or 0)
    local title,line1,line2,lineColor=self:confirmTexts(isPL)
    local pulse=.5+.5*math.sin(self.confirmTime*4.2)
    fontSize(118+pulse*14);fill(235,40,40,190+65*pulse)
    text(title,GAME_W*.5,GAME_H*.62)
    fontSize(40);fill(lineColor[1],lineColor[2],lineColor[3])
    text(line1,GAME_W*.5,GAME_H*.49)
    fill(255);text(line2,GAME_W*.5,GAME_H*.44)
    rectMode(CENTER)
    fill(200,28,38)
    rect(self.confirmYes.x,self.confirmYes.y,self.confirmYes.w,self.confirmYes.h)
    fill(255)
    rect(self.confirmNo.x,self.confirmNo.y,self.confirmNo.w,self.confirmNo.h)
    fontSize(60)
    fill(255);text(isPL and "TAK" or "YES",self.confirmYes.x,self.confirmYes.y)
    fill(0);text(isPL and "NIE" or "NO",self.confirmNo.x,self.confirmNo.y)
end

function RunPauseMenu:open()
    self.active=true;self.view="pause";self.dragging=nil;self.dragTouchId=nil;self.devScreen=nil
end
function RunPauseMenu:close()
    self.active=false;self.view="pause";self.dragging=nil;self.dragTouchId=nil;self.devScreen=nil
end
function RunPauseMenu:isActive() return self.active==true end
function RunPauseMenu:isInside(px,py,b)
    return px>=b.x-b.w*.5 and px<=b.x+b.w*.5 and py>=b.y-b.h*.5 and py<=b.y+b.h*.5
end

function RunPauseMenu:sliderValue(slider)
    local getter=slider.key=="music" and getGameMusicVolume or getGameSfxVolume
    local value=getter and getter() or (slider.key=="music" and .55 or .80)
    return math.max(0,math.min(1,value))
end

function RunPauseMenu:setSlider(slider,x)
    local value=math.max(0,math.min(1,(x-(slider.x-slider.w*.5))/slider.w))
    local setter=slider.key=="music" and setGameMusicVolume or setGameSfxVolume
    if setter then setter(value) end
    -- A positive volume also restores audio disabled in the main menu.
    if value>0 and isGameAudioEnabled and not isGameAudioEnabled() and setGameAudioEnabled then
        setGameAudioEnabled(true)
    end
end

function RunPauseMenu:drawButton(b,isPL)
    -- V42: MENU GLOWNE czerwone z bialym napisem, reszta biala.
    rectMode(CENTER)
    if b.key=="quit" then fill(200,28,38) else fill(255) end
    rect(b.x,b.y,b.w,b.h)
    if b.key=="quit" then fill(255) else fill(0) end
    fontSize(62);text(isPL and b.labelPL or b.labelEN,b.x,b.y)
end

function RunPauseMenu:draw()
    if not self.active then return end
    if self.devScreen then
        -- ROZWOJ EKIPY: ten sam ekran co po zaliczeniu areny.
        self.devScreen:update(DeltaTime or 0)
        pushStyle()
        self.devScreen:draw()
        popStyle()
        return
    end
    local isPL=not Localization or Localization.currentLanguage~="EN"
    pushStyle()
    rectMode(CORNER);noStroke();fill(0,0,0,217);rect(-24,-24,GAME_W+48,GAME_H+48)
    font(self.fontName);textMode(CENTER)
    if self.view=="confirm" then
        self:drawConfirm(isPL)
        popStyle()
        return
    end
    fontSize(92);fill(255)
    text(self.view=="audio" and (isPL and "OPCJE" or "OPTIONS") or (isPL and "PAUZA" or "PAUSE"),GAME_W*.5,GAME_H*.78)
    if self.view=="audio" then
        for _,slider in ipairs(self.sliders) do
            local value=self:sliderValue(slider)
            fill(255);fontSize(54)
            text((isPL and slider.labelPL or slider.labelEN).."  "..math.floor(value*100+.5).."%",slider.x,slider.y+95)
            local left=slider.x-slider.w*.5
            rectMode(CORNER);fill(70);rect(left,slider.y-12,slider.w,24)
            fill(255,225,80);rect(left,slider.y-12,slider.w*value,24)
            rectMode(CENTER);fill(255);rect(left+slider.w*value,slider.y,32,76)
        end
        self:drawButton(self.backButton,isPL)
    else
        for _,b in ipairs(self.buttons) do self:drawButton(b,isPL) end
    end
    popStyle()
end

function RunPauseMenu:touched(touch)
    if not self.active or not touch then return false end
    if self.devScreen then
        self.devScreen:touched(touch)
        return true
    end
    if self.view=="audio" then
        if self.dragging then
            if touch.id~=self.dragTouchId then return true end
            if touch.state==MOVING or touch.state==ENDED then
                self:setSlider(self.dragging,touch.x)
            end
            if touch.state==ENDED or touch.state==CANCELLED then self.dragging=nil;self.dragTouchId=nil end
            return true
        end
        if touch.state==BEGAN then
            if self:isInside(touch.x,touch.y,self.backButton) then
                if gameAudioMenuClick then gameAudioMenuClick() end
                self.view="pause"
            else
                for _,slider in ipairs(self.sliders) do
                    if self:isInside(touch.x,touch.y,slider) then
                        self.dragging=slider;self.dragTouchId=touch.id
                        self:setSlider(slider,touch.x)
                        break
                    end
                end
            end
        end
        return true
    end
    if touch.state~=BEGAN then return true end
    if self.view=="confirm" then
        if self:isInside(touch.x,touch.y,self.confirmYes) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self.view="pause"
            if self.onQuit then self.onQuit() end
        elseif self:isInside(touch.x,touch.y,self.confirmNo) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self.view="pause"
        end
        return true
    end
    for _,b in ipairs(self.buttons) do
        if self:isInside(touch.x,touch.y,b) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            if b.key=="resume" then
                if self.onResume then self.onResume() end
            elseif b.key=="deck" then
                if self.onDeck then self.onDeck() end
            elseif b.key=="development" then
                if buildTeamDevelopmentScreen then
                    self.devScreen=buildTeamDevelopmentScreen(function() self.devScreen=nil end)
                end
            elseif b.key=="options" then
                self.view="audio"
            elseif b.key=="quit" then
                -- Najpierw pytanie (TAK/NIE), dopiero potem wyjscie.
                self.view="confirm";self.confirmTime=0
            end
            return true
        end
    end
    return true
end
