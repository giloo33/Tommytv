-- RunPauseMenu.lua | 2026-12-01
-- Hooligan Numer Jeden by Tomasz Ortyl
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
        {key="resume",labelPL="WZNOW",labelEN="RESUME",x=GAME_W*.5,y=GAME_H*.65,w=720,h=104},
        {key="deck",labelPL="DECK",labelEN="DECK",x=GAME_W*.5,y=GAME_H*.545,w=720,h=104},
        {key="development",labelPL="ROZWOJ EKIPY",labelEN="TEAM PROGRESS",x=GAME_W*.5,y=GAME_H*.44,w=720,h=104},
        {key="options",labelPL="OPCJE",labelEN="OPTIONS",x=GAME_W*.5,y=GAME_H*.335,w=720,h=104},
        {key="quit",labelPL="MENU GLOWNE",labelEN="MAIN MENU",x=GAME_W*.5,y=GAME_H*.23,w=720,h=104}
    }
    self.sliders={
        {key="music",labelPL="MUZYKA",labelEN="MUSIC",x=GAME_W*.5,y=GAME_H*.57,w=900,h=100},
        {key="sfx",labelPL="EFEKTY",labelEN="EFFECTS",x=GAME_W*.5,y=GAME_H*.39,w=900,h=100}
    }
    self.backButton={x=GAME_W*.5,y=GAME_H*.20,w=720,h=110,labelPL="POWROT",labelEN="BACK"}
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
    rectMode(CENTER);fill(255);rect(b.x,b.y,b.w,b.h)
    fill(0);fontSize(54);text(isPL and b.labelPL or b.labelEN,b.x,b.y)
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
    rectMode(CORNER);noStroke();fill(0,0,0,210);rect(0,0,GAME_W,GAME_H)
    font(self.fontName);textMode(CENTER);fontSize(92);fill(255)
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
                if self.onQuit then self.onQuit() end
            end
            return true
        end
    end
    return true
end
