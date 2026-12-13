-- CardBrowserScreen.lua | 2026-12-12
-- Hooligan Numer Jeden by Tomasz Ortyl
-- V43 | apla naglowka 880x130 (bylo 900x150)
-- V42 | naglowek KARTY/CARDS i RUN DECK w pulsujacym czerwonym prostokacie; kolor wybranej kategorii: HERO bialy, BUILD zolty, TACTICAL czerwony, FREE blekitny
-- MODERN FIX | menu screens use clearScreenBlack() instead of background(0): in Codea modern background() no longer covered the game underneath
-- AWAY DAYS: HOOLIGAN REVENGE
-- NEW CARD GALLERY
-- HERO / BUILD / TACTICAL / FREE
-- 12 kart na stronie: 6 + 6
-- Long press HERO -> duzy podglad techniczny + historia.

CardBrowserScreen = class()

function CardBrowserScreen:init(onBack,options)
    options = options or {}
    self.runDeckMode = options.runDeckMode == true
    self.runDeckCurrentTier = math.max(1,math.min(3,tonumber(options.currentTier) or 1))
    self.runDeckCounts = options.counts or {}
    self.runDeckDisabledIds = options.disabledIds or {}
    self.onBack = onBack
    self.fontName = "VCROSDMono"

    -- Tlo jak w MAIN MENU (czern + ruchome piksele). Podglad talii runu
    -- wyglada tak samo jak galeria KARTY z menu.
    self.backgroundPixels =
        MainMenu
        and MainMenu.createBackgroundPixels
        and MainMenu.createBackgroundPixels()
        or {}

    self.renderer =
        BattleCardHUD
        and BattleCardHUD(nil,nil,nil,nil,nil)
        or nil

    self.category = "hero"
    self.page = 1
    self.cardsPerPage = 12

    self.menuCenterY = GAME_H*.795

    self.menuFontSize = 58
    self.menuWordGap = 180

    -- Nowy podzial galerii: HERO / BUILD.
    -- Stare ACTION Tier I-III nie sa juz pokazywane.
    self.menuTabs = {
        { key="hero",  labelPL="HERO",  labelEN="HERO" },
        { key="build", labelPL="BUILD", labelEN="BUILD" },
        { key="tactical", labelPL="TACTICAL", labelEN="TACTICAL" },
        { key="free", labelPL="FREE", labelEN="FREE" }
    }

    self.menuHitH = 105
    self.menuLayout = {}

    self.cardW =
        (self.renderer and self.renderer.CARD_W)
        or 260

    self.cardH =
        (self.renderer and self.renderer.CARD_H)
        or 372

    self.cardScale = 1.0
    self.cardTiltMin = -2.5
    self.cardTiltMax =  2.5
    self.cardTiltCache = {}

    self.cardFirstX = 518.1
    self.cardGap = 44.7
    self.cardStep = self.cardW + self.cardGap

    self.cardY = {
        GAME_H - 550.9,
        GAME_H - 980.7
    }

    self.leftArrow = {
        x = 263.7,
        y = GAME_H - 736.9,
        w = 66.3,
        h = 230.7
    }

    self.rightArrow = {
        x = 2296.3,
        y = GAME_H - 736.9,
        w = 66.3,
        h = 230.7
    }

    self.pageSlide = {
        active = false,
        dir = 0,
        t = 0,
        duration = 0.30,
        fromPage = 1,
        toPage = 1
    }

    self.backButton = {x=GAME_W*.5,y=GAME_H*.08,w=520,h=100}

    self.heroIds = {
        "sebix",
        "alberto",
        "chudy",
        "krakowiak",
        "sasha",
        "wariat",
        "szajba",
        "ojciec",
        "franco",
        "maria",
        "jobless",
        "anna"
    }

    ------------------------------------------------
    -- NOWY GRACZ: 5 startowo odblokowanych HERO.
    -- Tymczasowo statycznie, do czasu AchievementManagera.
    ------------------------------------------------
    self.startUnlockedHeroIds = {
        chudy=true,      -- Skinny
        jobless=true,
        sebix=true,
        ojciec=true,     -- Father
        sasha=true
    }

    self.buildIds = {}
    self.tacticalIds = {}
    self.freeIds = {}
    self:rebuildBuildList()
    self:rebuildTacticalList()
    self:rebuildFreeList()

    if self.runDeckMode then
        self.heroIds = options.heroIds or {}
        self.buildIds = options.buildIds or {}
        self.tacticalIds = options.tacticalIds or {}
        self.freeIds = options.freeIds or {}
    end

    self:rebuildMenuLayout()

    ------------------------------------------------
    -- LONG PRESS HERO
    ------------------------------------------------
    self.holdCandidate = nil
    self.holdStartTime = 0
    self.holdStartX = 0
    self.holdStartY = 0
    self.holdDelay = 0.42
    self.holdMoveCancel = 34
    self.holdTriggered = false

    self.heroInfoPopup =
        HeroInfoPopup
        and HeroInfoPopup()
        or nil

    self.freeInfoPopup =
        FreeInfoPopup
        and FreeInfoPopup()
        or nil

    self.buildInfoPopup =
        BuildInfoPopup
        and BuildInfoPopup()
        or nil

    self.tacticalInfoPopup =
        TacticalInfoPopup
        and TacticalInfoPopup()
        or nil

    self.lockedHeroInfoPopup =
        LockedHeroInfoPopup
        and LockedHeroInfoPopup()
        or nil
end


function CardBrowserScreen:isInside(px,py,r)
    if not r then return false end
    return
        px >= r.x - r.w * 0.5
        and px <= r.x + r.w * 0.5
        and py >= r.y - r.h * 0.5
        and py <= r.y + r.h * 0.5
end


function CardBrowserScreen:isHeroUnlocked(heroId)
    if self.runDeckMode then return true end
    if achievementManager then
        return achievementManager:isHeroUnlocked(heroId)
    end
    return HeroRoster and HeroRoster.isUnlocked and HeroRoster.isUnlocked(heroId) or false
end

function CardBrowserScreen:isCollectionCardUnlocked(cardId)
    if self.runDeckMode then return true end
    if self.category == "build" then return true end
    if achievementManager then
        return achievementManager:isCardUnlocked(cardId)
    end
    return false
end


function CardBrowserScreen:getLanguage()
    return
        (Localization and Localization.currentLanguage)
        or "PL"
end

function CardBrowserScreen:getTabLabel(tab)
    if self:getLanguage() == "EN" then
        return tab.labelEN
    end
    return tab.labelPL
end

function CardBrowserScreen:rebuildBuildList()
    self.buildIds = {}

    if not BlueCardTestData then
        return
    end

    local cards = BlueCardTestData.cards or {}
    local seen = {}

    local function addCard(id)
        if seen[id] then return end
        local def = cards[id]
        if not def or def.cardFamily ~= "BUILD" then return end

        seen[id] = true
        table.insert(self.buildIds,id)
    end

    -- Pelny katalog BUILD do podgladu. Nie musi byc jeszcze aktywna pula walki.
    if BlueCardTestData.buildGalleryIds and #BlueCardTestData.buildGalleryIds > 0 then
        for _,id in ipairs(BlueCardTestData.buildGalleryIds) do addCard(id) end
    else
        -- Fallback: stary porzadek Tier I -> II -> III.
        for _,id in ipairs(BlueCardTestData.tier1Ids or {}) do addCard(id) end
        for _,id in ipairs(BlueCardTestData.tier2Ids or {}) do addCard(id) end
        for _,id in ipairs(BlueCardTestData.tier3Ids or {}) do addCard(id) end
    end

    -- Bezpieczny fallback dla przyszlych BUILD, ktore nie trafily jeszcze do list tierow.
    local missing = {}
    for id,def in pairs(cards) do
        if not seen[id] and def and def.cardFamily == "BUILD" then
            table.insert(missing,id)
        end
    end

    table.sort(missing)
    for _,id in ipairs(missing) do addCard(id) end
end


function CardBrowserScreen:rebuildTacticalList()
    self.tacticalIds = {}

    if not BlueCardTestData then
        return
    end

    local cards = BlueCardTestData.cards or {}
    for _,id in ipairs(BlueCardTestData.tacticalGalleryIds or {}) do
        local def = cards[id]
        if def and def.cardFamily == "TACTICAL" then
            table.insert(self.tacticalIds,id)
        end
    end
end


function CardBrowserScreen:rebuildFreeList()
    self.freeIds = {}

    if not BlueCardTestData then
        return
    end

    local cards = BlueCardTestData.cards or {}
    for _,id in ipairs(BlueCardTestData.freeGalleryIds or {}) do
        local def = cards[id]
        if def and def.cardFamily == "FREE" then
            table.insert(self.freeIds,id)
        end
    end
end

function CardBrowserScreen:getIds()
    if self.category == "build" then
        return self.buildIds
    elseif self.category == "tactical" then
        return self.tacticalIds
    elseif self.category == "free" then
        return self.freeIds
    end
    return self.heroIds
end

function CardBrowserScreen:getPageCount()
    if self.category == "hero" and not self.runDeckMode then
        return 1
    end

    return
        math.max(
            1,
            math.ceil(#self:getIds() / self.cardsPerPage)
        )
end

function CardBrowserScreen:setCategory(category)
    if
        category ~= "hero"
        and category ~= "build"
        and category ~= "tactical"
        and category ~= "free"
    then
        return
    end

    self.category = category
    self.page = 1
    self:resetCardTilts()
    self:cancelHold()
end

function CardBrowserScreen:resetCardTilts()
    self.cardTiltCache = {}
end

function CardBrowserScreen:getCardTilt(page,slot,id)
    local key =
        tostring(self.category)
        .. ":" .. tostring(page)
        .. ":" .. tostring(slot)
        .. ":" .. tostring(id or "")

    local angle = self.cardTiltCache[key]

    if angle == nil then
        angle =
            self.cardTiltMin
            + math.random()
            * (self.cardTiltMax - self.cardTiltMin)

        self.cardTiltCache[key] = angle
    end

    return angle
end

function CardBrowserScreen:cardBob(key)
    local h=0
    key=tostring(key or "")
    for i=1,#key do h=(h*31+string.byte(key,i))%10007 end
    local phase=(h%628)/100
    return math.sin((ElapsedTime or 0)*1.35+phase)*4.5
end

function CardBrowserScreen:rebuildMenuLayout()
    pushStyle()
    font(self.fontName)
    fontSize(self.menuFontSize)

    local widths = {}
    local totalW = 0

    for i,tab in ipairs(self.menuTabs) do
        widths[i] = textSize(self:getTabLabel(tab))
        totalW = totalW + widths[i]
    end

    totalW =
        totalW
        + self.menuWordGap
        * math.max(0,#self.menuTabs-1)

    local cursor =
        GAME_W * 0.5
        - totalW * 0.5

    self.menuLayout = {}

    for i,tab in ipairs(self.menuTabs) do
        local w = widths[i]
        local cx = cursor + w * 0.5

        self.menuLayout[i] = {
            key = tab.key,
            label = self:getTabLabel(tab),
            x = cx,
            y = self.menuCenterY,
            w = w + 60,
            h = self.menuHitH
        }

        cursor = cursor + w

        if i < #self.menuTabs then
            self.menuLayout[i].separatorX =
                cursor + self.menuWordGap * 0.5

            cursor = cursor + self.menuWordGap
        end
    end

    popStyle()
end

function CardBrowserScreen:drawBackground()
    clearScreenBlack()
    if MainMenu and MainMenu.drawBackgroundPixels then
        MainMenu.drawBackgroundPixels(self)
    end
end

function CardBrowserScreen:drawMenu()
    self:rebuildMenuLayout()

    pushStyle()
    font(self.fontName)
    textMode(CENTER)
    -- V42: tytul w pulsujacym czerwonym prostokacie (jak FILMIKI).
    local pulse = 1 + 0.03 * math.sin((ElapsedTime or 0) * 2.4)
    local en = self:getLanguage()=="EN"
    local title = self.runDeckMode and "RUN DECK"
        or (en and "CARDS" or "KARTY")
    rectMode(CENTER)
    noStroke()
    fill(200,28,38,255)
    rect(GAME_W*.5,GAME_H*.87,880*pulse,130*pulse)
    fontSize(96 * pulse)
    fill(255)
    text(title,GAME_W*.5,GAME_H*.87)
    fontSize(self.menuFontSize)

    -- Wybrana kategoria w kolorze rodziny kart, reszta biala.
    local tabColors = {
        hero = {255,255,255},
        build = {255,220,40},
        tactical = {235,25,35},
        free = {90,200,255}
    }
    for i,item in ipairs(self.menuLayout) do
        local c = self.category == item.key and tabColors[item.key] or nil
        if c then
            fill(c[1],c[2],c[3],255)
        else
            fill(255,255,255,255)
        end
        text(item.label,item.x,item.y)
    end

    popStyle()
end

function CardBrowserScreen:getBuildTierForId(id)
    if not BlueCardTestData then return nil end
    for tier,list in ipairs({BlueCardTestData.tier1Ids or {},BlueCardTestData.tier2Ids or {},BlueCardTestData.tier3Ids or {}}) do
        for _,cid in ipairs(list) do if cid==id then return tier end end
    end
    return nil
end

function CardBrowserScreen:getRunDeckCount(id)
    if not self.runDeckMode then return nil end
    return math.max(0,math.floor(tonumber(self.runDeckCounts[id]) or 0))
end

function CardBrowserScreen:drawCard(id,x,y,angle)
    if not self.renderer or not id then
        return
    end

    pushMatrix()
    translate(x,y)
    rotate(angle or 0)
    scale(self.cardScale)
    translate(-self.cardW*0.5,-self.cardH*0.5)

    local savedRespect = respect
    local savedTeamCooldown = self.renderer.teamCooldownRemaining

    respect = 999
    self.renderer.teamCooldownRemaining = 0

    if self.category == "hero" then
        if self:isHeroUnlocked(id) then
            self.renderer:drawHeroCardFace(id,nil,true)
        else
            self.renderer:drawLockedCardBack()
        end
    else
        if self:isCollectionCardUnlocked(id) then
            self.renderer:drawBlueCardFace(id)
        else
            self.renderer:drawLockedCardBack()
        end
    end

    respect = savedRespect
    self.renderer.teamCooldownRemaining = savedTeamCooldown

    if self.runDeckMode then
        local faded = self.runDeckDisabledIds[id] == true
        if self.category == "build" then
            local tier = self:getBuildTierForId(id)
            if tier ~= nil and tier ~= self.runDeckCurrentTier then faded = true end
        end

        if faded then
            pushStyle()
            rectMode(CORNER)
            noStroke()
            fill(0,0,0,155)
            rect(0,0,self.cardW,self.cardH)
            popStyle()
        end

        local count = self:getRunDeckCount(id)
        pushStyle()
        font(self.fontName)
        fontSize(58)
        textMode(CENTER)
        local tx,ty=self.cardW*0.5,self.cardH*0.5
        fill(0,0,0,235)
        text("X"..tostring(count),tx-3,ty)
        text("X"..tostring(count),tx+3,ty)
        text("X"..tostring(count),tx,ty-3)
        text("X"..tostring(count),tx,ty+3)
        fill(255)
        text("X"..tostring(count),tx,ty)
        popStyle()
    end

    popMatrix()
end

function CardBrowserScreen:easeOutCubic(t)
    local u = 1-t
    return 1-u*u*u
end

function CardBrowserScreen:startPageSlide(dir)
    if self.pageSlide.active then
        return
    end

    local target = self.page + dir
    if target < 1 or target > self:getPageCount() then
        return
    end

    self.pageSlide.active = true
    self.pageSlide.dir = dir
    self.pageSlide.t = 0
    self.pageSlide.fromPage = self.page
    self.pageSlide.toPage = target
    self:cancelHold()
end

function CardBrowserScreen:updatePageSlide()
    if not self.pageSlide.active then
        return
    end

    self.pageSlide.t =
        self.pageSlide.t
        + (DeltaTime or 0.016)

    if self.pageSlide.t >= self.pageSlide.duration then
        self.page = self.pageSlide.toPage
        self.pageSlide.active = false
        self.pageSlide.t = 0
    end
end

function CardBrowserScreen:drawCardsForPage(page,offsetX,alphaMul)
    local ids = self:getIds()
    local first = (page-1)*self.cardsPerPage+1

    pushStyle()
    tint(255,255,255,math.floor(255*(alphaMul or 1)))

    for slot=1,self.cardsPerPage do
        local id = ids[first+slot-1]

        if id then
            local row = slot <= 6 and 1 or 2
            local col = ((slot-1)%6)+1
            local x =
                self.cardFirstX
                + (col-1)*self.cardStep
                + (offsetX or 0)
            local y = self.cardY[row] + self:cardBob(self.category..":"..tostring(page)..":"..tostring(slot)..":"..tostring(id))
            local angle = self:getCardTilt(page,slot,id)

            self:drawCard(id,x,y,angle)
        end
    end

    noTint()
    popStyle()
end

function CardBrowserScreen:drawCards()
    self:updatePageSlide()

    if not self.pageSlide.active then
        self:drawCardsForPage(self.page,0,1)
        return
    end

    local raw =
        math.min(
            1,
            self.pageSlide.t
            / self.pageSlide.duration
        )

    local e = self:easeOutCubic(raw)
    local dir = self.pageSlide.dir
    local travel = GAME_W * 0.82

    self:drawCardsForPage(
        self.pageSlide.fromPage,
        -dir*travel*e,
        1-0.22*e
    )

    self:drawCardsForPage(
        self.pageSlide.toPage,
        dir*travel*(1-e),
        0.78+0.22*e
    )
end

function CardBrowserScreen:drawPixelArrow(r,dir,small,enabled)
    local p = small and 11 or 15
    local pts={{-2,0},{-1,1},{-1,-1},{0,2},{0,-2},{1,3},{1,-3}}
    local alpha = enabled == false and 75 or 255

    pushStyle()
    rectMode(CENTER)
    noStroke()
    pushMatrix()
    translate(r.x,r.y)
    scale(dir,1)

    fill(0,0,0,math.floor(230*alpha/255))
    for _,q in ipairs(pts) do
        rect(q[1]*p+4,q[2]*p-4,p+7,p+7)
    end

    fill(255,215,25,alpha)
    for _,q in ipairs(pts) do
        rect(q[1]*p,q[2]*p,p,p)
    end

    popMatrix()
    popStyle()
end

function CardBrowserScreen:drawPageNavigation()
    if self.category == "hero" and not self.runDeckMode then
        return
    end

    local pageCount = self:getPageCount()
    self:drawPixelArrow(self.leftArrow,1,false,self.page > 1)
    self:drawPixelArrow(self.rightArrow,-1,false,self.page < pageCount)
end

function CardBrowserScreen:drawBackArrow()
    local button = self.backButton
    pushStyle()
    rectMode(CENTER)
    noStroke()
    fill(255)
    rect(button.x,button.y,button.w,button.h)
    fill(0)
    font(self.fontName)
    fontSize(66)
    textMode(CENTER)
    text(L("back"),button.x,button.y)
    popStyle()
end

------------------------------------------------
-- LONG PRESS
------------------------------------------------

function CardBrowserScreen:getVisibleHeroCardAt(px,py)
    if self.category ~= "hero" or self.pageSlide.active then
        return nil
    end

    local ids = self.heroIds

    -- Od konca, zeby przy ewentualnym nakladaniu trafic wizualnie gorna karte.
    for slot=self.cardsPerPage,1,-1 do
        local id = ids[slot]

        if id then
            local row = slot <= 6 and 1 or 2
            local col = ((slot-1)%6)+1

            local cx = self.cardFirstX+(col-1)*self.cardStep
            local cy = self.cardY[row] + self:cardBob("hero:1:"..tostring(slot)..":"..tostring(id))
            local angle = self:getCardTilt(1,slot,id)

            local dx = px-cx
            local dy = py-cy

            local rad = math.rad(-angle)
            local lx = dx*math.cos(rad)-dy*math.sin(rad)
            local ly = dx*math.sin(rad)+dy*math.cos(rad)

            if
                math.abs(lx) <= self.cardW*self.cardScale*0.5
                and
                math.abs(ly) <= self.cardH*self.cardScale*0.5
            then
                return {
                    id = id,
                    x = cx,
                    y = cy,
                    angle = angle,
                    slot = slot,
                    category = "hero",
                    locked = not self:isHeroUnlocked(id)
                }
            end
        end
    end

    return nil
end

function CardBrowserScreen:getVisibleCollectionCardAt(px,py)
    if
        self.category=="hero"
        or self.pageSlide.active
    then
        return nil
    end

    local ids=self:getIds()
    local first=(self.page-1)*self.cardsPerPage+1

    for slot=self.cardsPerPage,1,-1 do
        local id=ids[first+slot-1]

        if id then
            local row=slot<=6 and 1 or 2
            local col=((slot-1)%6)+1
            local cx=self.cardFirstX+(col-1)*self.cardStep
            local cy=self.cardY[row] + self:cardBob(self.category..":"..tostring(self.page)..":"..tostring(slot)..":"..tostring(id))
            local angle=self:getCardTilt(self.page,slot,id)

            local dx=px-cx
            local dy=py-cy
            local rad=math.rad(-angle)
            local lx=dx*math.cos(rad)-dy*math.sin(rad)
            local ly=dx*math.sin(rad)+dy*math.cos(rad)

            if
                math.abs(lx)<=self.cardW*self.cardScale*0.5
                and
                math.abs(ly)<=self.cardH*self.cardScale*0.5
            then
                return {
                    id=id,
                    x=cx,
                    y=cy,
                    angle=angle,
                    slot=slot,
                    category=self.category,
                    locked=not self:isCollectionCardUnlocked(id)
                }
            end
        end
    end

    return nil
end


function CardBrowserScreen:cancelHold()
    self.holdCandidate = nil
    self.holdTriggered = false
end

function CardBrowserScreen:updateHeroHold()
    if
        not self.holdCandidate
        or self.holdTriggered
        or (
            self.heroInfoPopup
            and self.heroInfoPopup:isVisible()
        )
        or (
            self.freeInfoPopup
            and self.freeInfoPopup:isVisible()
        )
        or (
            self.buildInfoPopup
            and self.buildInfoPopup:isVisible()
        )
        or (
            self.tacticalInfoPopup
            and self.tacticalInfoPopup:isVisible()
        )
        or (
            self.lockedHeroInfoPopup
            and self.lockedHeroInfoPopup:isVisible()
        )
    then
        return
    end

    if
        (ElapsedTime-self.holdStartTime)
        >= self.holdDelay
    then
        self.holdTriggered=true

        local card=self.holdCandidate

        if card.locked == true and card.category ~= "hero" then
            if self.lockedHeroInfoPopup then
                self.lockedHeroInfoPopup:open(
                    card.id,
                    card.x,
                    card.y,
                    card.angle,
                    "CARD"
                )
            end

        elseif card.category=="free" then
            if self.freeInfoPopup then
                self.freeInfoPopup:open(
                    card.id,
                    card.x,
                    card.y,
                    card.angle
                )
            end

        elseif card.category=="build" then
            if self.buildInfoPopup then
                self.buildInfoPopup:open(
                    card.id,
                    card.x,
                    card.y,
                    card.angle
                )
            end

        elseif card.category=="tactical" then
            if self.tacticalInfoPopup then
                self.tacticalInfoPopup:open(
                    card.id,
                    card.x,
                    card.y,
                    card.angle
                )
            end

        else
            if card.locked == true then
                if self.lockedHeroInfoPopup then
                    self.lockedHeroInfoPopup:open(
                        card.id,
                        card.x,
                        card.y,
                        card.angle,
                        "HERO"
                    )
                end
            elseif self.heroInfoPopup then
                self.heroInfoPopup:open(
                    card.id,
                    card.x,
                    card.y,
                    card.angle
                )
            end
        end
    end
end


function CardBrowserScreen:draw()
    self:updateHeroHold()

    self:drawBackground()
    self:drawMenu()
    self:drawCards()
    self:drawPageNavigation()
    self:drawBackArrow()

    if self.heroInfoPopup then
        self.heroInfoPopup:draw()
    end

    if self.freeInfoPopup then
        self.freeInfoPopup:draw()
    end

    if self.buildInfoPopup then
        self.buildInfoPopup:draw()
    end

    if self.tacticalInfoPopup then
        self.tacticalInfoPopup:draw()
    end

    if self.lockedHeroInfoPopup then
        self.lockedHeroInfoPopup:draw()
    end
end

function CardBrowserScreen:touched(touch)
    if not touch then
        return false
    end

    ------------------------------------------------
    -- OTWARTY POPUP ma pierwszenstwo.
    ------------------------------------------------
    if
        self.heroInfoPopup
        and self.heroInfoPopup:isVisible()
    then
        return self.heroInfoPopup:touched(touch)
    end

    if
        self.freeInfoPopup
        and self.freeInfoPopup:isVisible()
    then
        return self.freeInfoPopup:touched(touch)
    end

    if
        self.buildInfoPopup
        and self.buildInfoPopup:isVisible()
    then
        return self.buildInfoPopup:touched(touch)
    end

    if
        self.tacticalInfoPopup
        and self.tacticalInfoPopup:isVisible()
    then
        return self.tacticalInfoPopup:touched(touch)
    end

    if
        self.lockedHeroInfoPopup
        and self.lockedHeroInfoPopup:isVisible()
    then
        return self.lockedHeroInfoPopup:touched(touch)
    end

    ------------------------------------------------
    -- RUCH / PUSZCZENIE LONG PRESS
    ------------------------------------------------
    if touch.state == MOVING then
        if self.holdCandidate then
            local dx = touch.x-self.holdStartX
            local dy = touch.y-self.holdStartY

            if
                dx*dx+dy*dy
                > self.holdMoveCancel*self.holdMoveCancel
            then
                self:cancelHold()
            end
        end

        return self.holdCandidate ~= nil
    end

    if touch.state == ENDED or touch.state == CANCELLED then
        local hadHold = self.holdCandidate ~= nil
        self:cancelHold()
        return hadHold
    end

    if touch.state ~= BEGAN then
        return false
    end

    ------------------------------------------------
    -- POWROT
    ------------------------------------------------
    if self:isInside(touch.x,touch.y,self.backButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        if self.onBack then
            self.onBack()
        end
        return true
    end

    ------------------------------------------------
    -- MENU
    ------------------------------------------------
    for _,item in ipairs(self.menuLayout) do
        if self:isInside(touch.x,touch.y,item) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self:setCategory(item.key)
            return true
        end
    end

    ------------------------------------------------
    -- HERO LONG PRESS
    ------------------------------------------------
    if self.category == "hero" then
        local card =
            self:getVisibleHeroCardAt(
                touch.x,
                touch.y
            )

        if card then
            self.holdCandidate = card
            self.holdStartTime = ElapsedTime
            self.holdStartX = touch.x
            self.holdStartY = touch.y
            self.holdTriggered = false
            return true
        end
    end

    ------------------------------------------------
    -- BUILD / TACTICAL / FREE LONG PRESS
    ------------------------------------------------
    if
        self.category=="build"
        or self.category=="tactical"
        or self.category=="free"
    then
        local card =
            self:getVisibleCollectionCardAt(
                touch.x,
                touch.y
            )

        if card then
            self.holdCandidate=card
            self.holdStartTime=ElapsedTime
            self.holdStartX=touch.x
            self.holdStartY=touch.y
            self.holdTriggered=false
            return true
        end
    end

    ------------------------------------------------
    -- STRONY BUILD / TACTICAL / FREE
    ------------------------------------------------
    if self.category ~= "hero" then
        if self:isInside(touch.x,touch.y,self.leftArrow) then
            self:startPageSlide(-1)
            return true
        end

        if self:isInside(touch.x,touch.y,self.rightArrow) then
            self:startPageSlide(1)
            return true
        end
    end

    return false
end
