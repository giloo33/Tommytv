-- TeamSelectCarouselScreen.lua | 2026-12-12
-- Hooligan Numer Jeden by Tomasz Ortyl
-- V42 | kwadrat usuwania czerwony ~50%; licznik HEROES czerwony z bialym napisem przy 24-26
-- MODERN FIX | menu screens use clearScreenBlack() instead of background(0): in Codea modern background() no longer covered the game underneath
-- REBUILD V2 | dual rollover HERO + TACTICAL | 2560x1440
-- +/-3 deg card tilt, gentle bob, max 6 copies, remove X, white enlarged counters

TeamSelectCarouselScreen = class()

local GW, GH = 2560, 1440

function TeamSelectCarouselScreen:init(onConfirm,onBack,onLoadLastTeam)
    self.onConfirm = onConfirm
    self.onBack = onBack
    self.onLoadLastTeam = onLoadLastTeam
    self.time = 0

    self.fontName = "VCROSDMono"

    self.cardRenderer = BattleCardHUD and BattleCardHUD(nil,nil,nil,nil,nil) or nil

    self.heroIds = {
        "chudy","alberto","jobless","sebix","ojciec","franco",
        "krakowiak","wariat","sasha","szajba","maria","anna"
    }

    self.startUnlockedHeroIds = {
        chudy=true,
        jobless=true,
        sebix=true,
        ojciec=true,
        sasha=true,
        maria=true,
        wariat=true
    }

    -- Keep the project's tactical pool if it exists; otherwise this can be filled later.
    -- TACTICAL: prawdziwa pula z BlueCardTestData.tacticalGalleryIds.
    -- Lista jest lokalna celowo: ekran nie moze wystartowac z pusta pula
    -- z powodu kolejnosci inicjalizacji globali w Codea.
    self.tacticalIds = {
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


    self.heroIndex = 1
    self.tacticalIndex = 1

    self.heroDeck = {}
    self.heroCopies = {}
    for _,id in ipairs(self.heroIds) do self.heroCopies[id] = 0 end

    self.selectedTactical = {}
    self.selectedTacticalSet = {}

    self.minHeroCards = 24
    self.maxHeroCards = 26
    self.maxHeroCopies = 6
    self.maxTacticalCards = 3

    -- Exact HERO geometry supplied by user.
    self.heroSlots = {
        {dx=-2, x=523.5,  y=GH-485.9, w=286.5, h=409.9},
        {dx=-1, x=884.0,  y=GH-485.9, w=357.6, h=511.6},
        {dx= 0, x=1280.0, y=GH-485.9, w=357.6, h=511.6},
        {dx= 1, x=1676.0, y=GH-485.9, w=357.6, h=511.6},
        {dx= 2, x=2036.5, y=GH-485.9, w=286.5, h=409.9},
    }

    -- Exact TACTICAL geometry supplied by user.
    -- Values interpreted as 263.7 x 377.3 and design Y=1024.2 from top.
    self.tacticalSlots = {
        {dx=-2, x=692.7,  y=GH-1024.2, w=206.1, h=294.9},
        {dx=-1, x=977.6,  y=GH-1024.2, w=263.7, h=377.3},
        {dx= 0, x=1280.0, y=GH-1024.2, w=263.7, h=377.3},
        {dx= 1, x=1591.9, y=GH-1024.2, w=263.7, h=377.3},
        {dx= 2, x=1867.3, y=GH-1024.2, w=206.1, h=294.9},
    }

    -- Arrows ~90 px outside the outer cards.
    self.heroLeftArrow  = {x=280,  y=GH-485.9, w=92, h=110}
    self.heroRightArrow = {x=2280, y=GH-485.9, w=92, h=110}
    self.tacLeftArrow   = {x=500,  y=GH-1024.2, w=72, h=86}
    self.tacRightArrow  = {x=2060, y=GH-1024.2, w=72, h=86}

    self.backButton = {x=105, y=GH-90, w=150, h=105}

    -- Bottom line:
    -- OST | RESET | HERO 0/26 | TACTIC 0/3 | GO
    -- Wycentrowany rownomiernie na calej szerokosci.
    self.lastButton  = {x=250,  y=92, w=382.5, h=157.5}
    self.resetButton = {x=750,  y=92, w=382.5, h=157.5}
    self.heroCounter = {x=1280, y=92, w=450,   h=157.5}
    self.tacCounter  = {x=1810, y=92, w=450,   h=157.5}
    self.goButton    = {x=2310, y=92, w=382.5, h=157.5}

    self.heroSlide = nil
    self.tacSlide = nil
    self.slideDuration = 0.18

    self.tapPulse = {}
    self.maxFeedback = nil
end

function TeamSelectCarouselScreen:wrap(i,n)
    if n <= 0 then return 1 end
    while i < 1 do i=i+n end
    while i > n do i=i-n end
    return i
end

function TeamSelectCarouselScreen:inside(x,y,r)
    return r and x>=r.x-r.w/2 and x<=r.x+r.w/2 and y>=r.y-r.h/2 and y<=r.y+r.h/2
end

function TeamSelectCarouselScreen:isHeroUnlocked(heroId)
    if achievementManager then
        return achievementManager:isHeroUnlocked(heroId)
    end
    return HeroRoster and HeroRoster.isUnlocked and HeroRoster.isUnlocked(heroId) or false
end

function TeamSelectCarouselScreen:isTacticalUnlocked(cardId)
    if achievementManager then
        return achievementManager:isTacticalUnlocked(cardId)
    end
    return false
end

function TeamSelectCarouselScreen:drawBackground()
    clearScreenBlack()
    if mainMenu and mainMenu.drawBackgroundPixels then
        mainMenu:drawBackgroundPixels()
    end
end

function TeamSelectCarouselScreen:outlinedText(s,x,y,size,c)
    pushStyle()
    font(self.fontName)
    fontSize(size)
    textMode(CENTER)
    fill(0,0,0,230)
    text(s,x-3,y); text(s,x+3,y); text(s,x,y-3); text(s,x,y+3)
    fill(c or color(255))
    text(s,x,y)
    popStyle()
end

function TeamSelectCarouselScreen:drawHeader()
    local en = Localization and Localization.currentLanguage == "EN"
    -- Tytul 100 px, zolty jak strzalki, delikatnie pulsujacy (jak TEAM MANAGER).
    local pulse = 1 + 0.03 * math.sin((self.time or ElapsedTime or 0) * 2.4)
    self:outlinedText(en and "CHOOSE YOUR TEAM" or "WYBIERZ SWOJ TEAM",GW/2,GH-92,100*pulse,color(255,215,25))
end

function TeamSelectCarouselScreen:drawPixelArrow(r,dir,small)
    local p = small and 11 or 15
    local pts={{-2,0},{-1,1},{-1,-1},{0,2},{0,-2},{1,3},{1,-3}}
    pushStyle()
    rectMode(CENTER); noStroke()
    pushMatrix()
    translate(r.x,r.y)
    scale(dir,1)
    fill(0,0,0,230)
    for _,q in ipairs(pts) do rect(q[1]*p+4,q[2]*p-4,p+7,p+7) end
    fill(255,215,25)
    for _,q in ipairs(pts) do rect(q[1]*p,q[2]*p,p,p) end
    popMatrix()
    popStyle()
end

function TeamSelectCarouselScreen:drawButton(r,label,active,size,red)
    pushStyle()
    rectMode(CENTER)
    noStroke()
    if red then fill(200,28,38) else fill(active == false and 150 or 255) end
    rect(r.x,r.y,r.w,r.h)

    font(self.fontName)
    textMode(CENTER)
    local fontPx = size or 75
    fontSize(fontPx)
    local width = textSize(label)
    if width > r.w-36 then
        fontSize(fontPx*(r.w-36)/width)
    end
    fill(red and 255 or 0)
    text(label,r.x,r.y)
    popStyle()
end

function TeamSelectCarouselScreen:slideOffset(slide,step)
    if not slide then return 0 end
    local p=math.min(1,slide.t/self.slideDuration)
    local e=1-(1-p)^3
    return slide.dir*step*(1-e)
end

function TeamSelectCarouselScreen:heroStep()
    return 401
end

function TeamSelectCarouselScreen:tacStep()
    return 312
end

function TeamSelectCarouselScreen:startHeroScroll(dir)
    self.heroIndex=self:wrap(self.heroIndex+dir,#self.heroIds)
    self.heroSlide={dir=dir,t=0}
end

function TeamSelectCarouselScreen:startTacScroll(dir)
    if #self.tacticalIds==0 then return end
    self.tacticalIndex=self:wrap(self.tacticalIndex+dir,#self.tacticalIds)
    self.tacSlide={dir=dir,t=0}
end

function TeamSelectCarouselScreen:cardAngle(key)
    local h=0
    for i=1,#key do h=(h*33+string.byte(key,i))%9973 end
    return -3 + (h%601)/100
end

function TeamSelectCarouselScreen:cardBob(key)
    local h=0
    for i=1,#key do h=(h*31+string.byte(key,i))%10007 end
    local phase=(h%628)/100
    return math.sin(self.time*1.35+phase)*4.5
end

function TeamSelectCarouselScreen:drawHeroCard(id,slot,x)
    if not self.cardRenderer then return end
    local bw=self.cardRenderer.CARD_W or 260
    local bh=self.cardRenderer.CARD_H or 372
    local pulse=self.tapPulse["h:"..id] or 0
    local yy=slot.y+self:cardBob("h:"..id..":"..tostring(slot.dx))
    local angle=self:cardAngle("h:"..id..":"..tostring(slot.dx))
    pushMatrix()
    translate(x,yy)
    rotate(angle)
    scale(slot.w/bw*(1+0.05*pulse),slot.h/bh*(1+0.05*pulse))
    translate(-bw/2,-bh/2)
    local oldRespect=respect
    respect=999
    if self:isHeroUnlocked(id) then
        self.cardRenderer:drawHeroCardFace(id,nil)
    else
        self.cardRenderer:drawLockedCardBack()
    end
    respect=oldRespect
    popMatrix()

    if self:isHeroUnlocked(id) then
        local n=self.heroCopies[id] or 0
        if n>0 then
            self:outlinedText(tostring(n),x,yy,slot.dx==0 and 188 or 144,color(255,170,0))
        end
    end
end

function TeamSelectCarouselScreen:drawTacticalCard(id,slot,x)
    if not self.cardRenderer or not id then return end

    local bw=self.cardRenderer.CARD_W or 260
    local bh=self.cardRenderer.CARD_H or 372
    local pulse=self.tapPulse["t:"..tostring(id)] or 0
    local yy=slot.y+self:cardBob("t:"..tostring(id)..":"..tostring(slot.dx))
    local angle=self:cardAngle("t:"..tostring(id)..":"..tostring(slot.dx))

    pushMatrix()
    translate(x,yy)
    rotate(angle)
    scale(slot.w/bw*(1+0.05*pulse),slot.h/bh*(1+0.05*pulse))
    translate(-bw*0.5,-bh*0.5)

    local savedRespect=respect
    local savedCooldown=self.cardRenderer.teamCooldownRemaining
    respect=999
    self.cardRenderer.teamCooldownRemaining=0

    if self:isTacticalUnlocked(id) then
        self.cardRenderer:drawBlueCardFace(id)
    else
        self.cardRenderer:drawLockedCardBack()
    end

    respect=savedRespect
    self.cardRenderer.teamCooldownRemaining=savedCooldown
    popMatrix()

    local order=nil
    for i,v in ipairs(self.selectedTactical) do
        if v==id then order=i break end
    end
    if order then
        self:outlinedText(tostring(order),x,yy,144,color(255,170,0))
    end
end


function TeamSelectCarouselScreen:drawRemoveX(r,visible)
    if not visible then return nil end
    local size=58
    local cx=r.x
    local cy=r.y-r.h*0.5+30
    pushStyle()
    rectMode(CENTER); noStroke(); fill(220,30,30,128)
    rect(cx,cy,size+22,size+22)
    stroke(255); strokeWidth(7)
    line(cx-17,cy-17,cx+17,cy+17)
    line(cx-17,cy+17,cx+17,cy-17)
    popStyle()
    return {x=cx,y=cy,w=size+28,h=size+28}
end

function TeamSelectCarouselScreen:showMax(kind,id,x,y)
    self.maxFeedback={kind=kind,id=id,x=x,y=y,t=0,duration=0.85}
    self.tapPulse[(kind=="hero" and "h:" or "t:")..tostring(id)]=1
end

function TeamSelectCarouselScreen:drawMaxFeedback()
    local m=self.maxFeedback
    if not m then return end
    local p=math.min(1,m.t/m.duration)
    local yy=m.y+95*p
    local alpha=255*(1-p)
    self:outlinedText("MAX",m.x,yy,86,color(255,170,0,alpha))
end


function TeamSelectCarouselScreen:drawHeroRollover()
    local slide=self:slideOffset(self.heroSlide,self:heroStep())
    self._heroHit={}
    for _,slot in ipairs(self.heroSlots) do
        local idx=self:wrap(self.heroIndex+slot.dx,#self.heroIds)
        local id=self.heroIds[idx]
        local x=slot.x+slide
        self:drawHeroCard(id,slot,x)
        local yy=slot.y+self:cardBob("h:"..id..":"..tostring(slot.dx))
        local hit={id=id,x=x,y=yy,w=slot.w,h=slot.h}
        hit.removeRect=self:drawRemoveX(hit,(self.heroCopies[id] or 0)>0)
        table.insert(self._heroHit,hit)
    end
    self:drawPixelArrow(self.heroLeftArrow,1,false)
    self:drawPixelArrow(self.heroRightArrow,-1,false)
end

function TeamSelectCarouselScreen:drawTacRollover()
    local slide=self:slideOffset(self.tacSlide,self:tacStep())
    self._tacHit={}
    if #self.tacticalIds>0 then
        for _,slot in ipairs(self.tacticalSlots) do
            local idx=self:wrap(self.tacticalIndex+slot.dx,#self.tacticalIds)
            local id=self.tacticalIds[idx]
            local x=slot.x+slide
            self:drawTacticalCard(id,slot,x)
            local yy=slot.y+self:cardBob("t:"..tostring(id)..":"..tostring(slot.dx))
            local hit={id=id,x=x,y=yy,w=slot.w,h=slot.h}
            hit.removeRect=self:drawRemoveX(hit,self.selectedTacticalSet[id]==true)
            table.insert(self._tacHit,hit)
        end
    end
    self:drawPixelArrow(self.tacLeftArrow,1,true)
    self:drawPixelArrow(self.tacRightArrow,-1,true)
end

function TeamSelectCarouselScreen:drawBottom()
    local en = Localization and Localization.currentLanguage == "EN"

    local bob1=math.sin(self.time*1.20)*3
    local bob2=math.sin(self.time*1.20+1.0)*3
    local bob3=math.sin(self.time*1.20+2.0)*3
    local bob4=math.sin(self.time*1.20+3.0)*3
    local bob5=math.sin(self.time*1.20+4.0)*3

    local function moved(r,dy)
        return {
            x=r.x,
            y=r.y+dy,
            w=r.w,
            h=r.h
        }
    end

    self:drawButton(
        moved(self.lastButton,bob1),
        en and "LAST TEAM" or "OST",
        true
    )

    self:drawButton(
        moved(self.resetButton,bob2),
        "RESET",
        true
    )

    local hr =
        moved(
            self.heroCounter,
            bob3
        )

    local tr =
        moved(
            self.tacCounter,
            bob4
        )

    local heroReady =
        #self.heroDeck >= self.minHeroCards
        and #self.heroDeck <= self.maxHeroCards

    local heroLabel = en and "HEROES" or "HERO"
    local tacticLabel = en and "TACTICS" or "TACTIC"
    self:drawButton(hr,string.format("%s %d/%d",heroLabel,#self.heroDeck,self.maxHeroCards),true,66,heroReady)
    self:drawButton(tr,string.format("%s %d/%d",tacticLabel,#self.selectedTactical,self.maxTacticalCards),true,66)

    ------------------------------------------------
    -- TACTICAL jest opcjonalny: 0-3.
    -- GO aktywuje sie przy 24-26 HERO.
    ------------------------------------------------
    self:drawButton(
        moved(self.goButton,bob5),
        "GO",
        heroReady
    )
end


function TeamSelectCarouselScreen:drawBack()
    self:drawPixelArrow(self.backButton,1,false)
end

function TeamSelectCarouselScreen:draw()
    self:drawBackground()
    self:drawHeader()
    self:drawHeroRollover()
    self:drawTacRollover()
    self:drawBack()
    self:drawBottom()
    self:drawMaxFeedback()
end

function TeamSelectCarouselScreen:update(dt)
    dt=dt or DeltaTime or 0
    self.time=self.time+dt
    if self.heroSlide then
        self.heroSlide.t=self.heroSlide.t+dt
        if self.heroSlide.t>=self.slideDuration then self.heroSlide=nil end
    end
    if self.tacSlide then
        self.tacSlide.t=self.tacSlide.t+dt
        if self.tacSlide.t>=self.slideDuration then self.tacSlide=nil end
    end
    for k,v in pairs(self.tapPulse) do
        v=math.max(0,v-dt*5)
        if v==0 then self.tapPulse[k]=nil else self.tapPulse[k]=v end
    end
    if self.maxFeedback then
        self.maxFeedback.t=self.maxFeedback.t+dt
        if self.maxFeedback.t>=self.maxFeedback.duration then self.maxFeedback=nil end
    end
end

function TeamSelectCarouselScreen:addHero(id,x,y)
    if not self:isHeroUnlocked(id) then
        return true
    end

    if #self.heroDeck>=self.maxHeroCards or (self.heroCopies[id] or 0)>=self.maxHeroCopies then
        self:showMax("hero",id,x or GW/2,y or GH/2)
        return true
    end
    table.insert(self.heroDeck,id)
    self.heroCopies[id]=(self.heroCopies[id] or 0)+1
    self.tapPulse["h:"..id]=1
    return true
end

function TeamSelectCarouselScreen:removeHero(id)
    if (self.heroCopies[id] or 0)<=0 then return false end
    for i=#self.heroDeck,1,-1 do
        if self.heroDeck[i]==id then
            table.remove(self.heroDeck,i)
            self.heroCopies[id]=self.heroCopies[id]-1
            self.tapPulse["h:"..id]=1
            return true
        end
    end
    return false
end

function TeamSelectCarouselScreen:toggleTactical(id,x,y)
    if not self:isTacticalUnlocked(id) then
        return true
    end

    -- Ponowne klikniecie wybranej karty nie usuwa jej: pokazuje MAX.
    -- Usuwanie jest tylko przez X.
    if self.selectedTacticalSet[id] or #self.selectedTactical>=self.maxTacticalCards then
        self:showMax("tactical",id,x or GW/2,y or GH/2)
        return true
    end
    self.selectedTacticalSet[id]=true
    table.insert(self.selectedTactical,id)
    self.tapPulse["t:"..tostring(id)]=1
    return true
end

function TeamSelectCarouselScreen:resetSelection()

    self.heroDeck = {}
    self.heroCopies = {}

    for _,id in ipairs(self.heroIds) do
        self.heroCopies[id] = 0
    end

    self.selectedTactical = {}
    self.selectedTacticalSet = {}

    self.maxFeedback = nil

    return true
end


function TeamSelectCarouselScreen:applySelection(data)

    if type(data) ~= "table" then
        return false
    end

    local heroes =
        data.heroes
        or data.heroDeck
        or {}

    local tactical =
        data.tactical
        or data.tacticalCards
        or {}

    if #heroes <= 0 then
        return false
    end

    self:resetSelection()

    for _,id in ipairs(heroes) do

        if
            self.heroCopies[id] ~= nil
            and
            #self.heroDeck < self.maxHeroCards
            and
            self.heroCopies[id] < self.maxHeroCopies
        then

            table.insert(
                self.heroDeck,
                id
            )

            self.heroCopies[id] =
                self.heroCopies[id]
                +
                1
        end
    end

    for _,id in ipairs(tactical) do

        -- Migracja starego zapisu: LAST STAND zostal zastapiony BOMBARDOWANIEM.
        if id == "tactical_last_stand" then
            id = "tactical_bombardment"
        end

        if
            self:isTacticalUnlocked(id)
            and #self.selectedTactical < self.maxTacticalCards
            and not self.selectedTacticalSet[id]
        then

            table.insert(
                self.selectedTactical,
                id
            )

            self.selectedTacticalSet[id] =
                true
        end
    end

    return true
end


function TeamSelectCarouselScreen:restoreLast()

    local data = nil

    if self.onLoadLastTeam then
        data =
            self.onLoadLastTeam()
    end

    ------------------------------------------------
    -- Fallback tylko dla zgodnosci ze starym testem.
    ------------------------------------------------
    if
        not data
        and LAST_TEAM_SELECTION
    then
        data =
            LAST_TEAM_SELECTION
    end

    return
        self:applySelection(
            data
        )
end


function TeamSelectCarouselScreen:confirm()

    if
        #self.heroDeck < self.minHeroCards
        or #self.heroDeck > self.maxHeroCards
    then
        return false
    end

    LAST_TEAM_SELECTION = {
        heroes = {
            table.unpack(
                self.heroDeck
            )
        },
        tactical = {
            table.unpack(
                self.selectedTactical
            )
        }
    }

    selectedBattleHeroDeck = {
        table.unpack(
            self.heroDeck
        )
    }

    selectedBattleTacticCards = {
        table.unpack(
            self.selectedTactical
        )
    }

    local unique = {}
    local seen = {}

    for _,id in ipairs(self.heroDeck) do

        if not seen[id] then

            seen[id] = true

            table.insert(
                unique,
                id
            )
        end
    end

    selectedBattleHeroes =
        unique

    if self.onConfirm then

        self.onConfirm(
            self.heroDeck,
            unique,
            self.selectedTactical
        )
    end

    return true
end


function TeamSelectCarouselScreen:touched(t)
    if not t or t.state~=BEGAN then return false end
    local x,y=t.x,t.y

    if self:inside(x,y,self.backButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        if self.onBack then self.onBack() end
        return true
    end
    if self:inside(x,y,self.lastButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:restoreLast()
        return true
    end

    if self:inside(x,y,self.resetButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:resetSelection()
        return true
    end
    if self:inside(x,y,self.heroLeftArrow) then if playGameSound then playGameSound("ui_back_scroll_sound") end; self:startHeroScroll(-1); return true end
    if self:inside(x,y,self.heroRightArrow) then if playGameSound then playGameSound("ui_back_scroll_sound") end; self:startHeroScroll(1); return true end
    if self:inside(x,y,self.tacLeftArrow) then if playGameSound then playGameSound("ui_back_scroll_sound") end; self:startTacScroll(-1); return true end
    if self:inside(x,y,self.tacRightArrow) then if playGameSound then playGameSound("ui_back_scroll_sound") end; self:startTacScroll(1); return true end

    if self:inside(x,y,self.goButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        return self:confirm()
    end

    for _,r in ipairs(self._heroHit or {}) do
        if r.removeRect and self:inside(x,y,r.removeRect) then
            return self:removeHero(r.id)
        end
    end
    for _,r in ipairs(self._tacHit or {}) do
        if r.removeRect and self:inside(x,y,r.removeRect) then
            self.selectedTacticalSet[r.id]=nil
            for i=#self.selectedTactical,1,-1 do
                if self.selectedTactical[i]==r.id then table.remove(self.selectedTactical,i); break end
            end
            self.tapPulse["t:"..tostring(r.id)]=1
            return true
        end
    end
    for _,r in ipairs(self._heroHit or {}) do
        if self:inside(x,y,r) then return self:addHero(r.id,r.x,r.y) end
    end
    for _,r in ipairs(self._tacHit or {}) do
        if self:inside(x,y,r) then return self:toggleTactical(r.id,r.x,r.y) end
    end

    return false
end
