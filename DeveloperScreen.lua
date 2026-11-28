-- DeveloperScreen.lua | 2026-11-28 14:44
-- Hooligan Numer Jeden by Tomasz Ortyl
-- Campaign and previews can run before the main menu has defined its logo helper.
if not GameTitleLogo then
    -- Kopia z MainMenu.lua: PL wmap_logo, EN logo_gry_uk, awaryjnie drugi jezyk.
    GameTitleLogo = {width=1200}
    function GameTitleLogo.keys()
        if Localization and Localization.currentLanguage=="EN" then return "logo_gry_uk","wmap_logo" end
        return "wmap_logo","logo_gry_uk"
    end
    function GameTitleLogo.image()
        local function image(key)
            local ok,img=pcall(function() return readImage(asset[key]) end)
            if ok then return img end
        end
        local primary,backup=GameTitleLogo.keys()
        return image(primary) or image(backup)
    end
    function GameTitleLogo.load()
        local img=GameTitleLogo.image()
        local w=GameTitleLogo.width or 1200
        local h=img and w*img.height/img.width or 400
        return img,w,h,340
    end
    function GameTitleLogo.subtitle(x,y,alpha,size)
        pushStyle();font("VCROSDMono");fontSize(size or 72);textMode(CENTER)
        local en=Localization and Localization.currentLanguage=="EN"
        fill(255,255,255,alpha or 255);text(en and "HOOLIGAN REVENGE" or "ZEMSTA CHULIGANA",x,y);popStyle()
    end
end

-- One skip button shared by every cinematic, matching the first Izzy talk.
CutsceneSkip = {}
function CutsceneSkip:bounds()
    return {x=(GAME_W or 2560)*.5,y=140,w=470,h=130}
end
function CutsceneSkip:hit(t,elapsed,bounds)
    if not t or t.state~=BEGAN or (elapsed or 0)<2 then return false end
    local b=bounds or self:bounds()
    return math.abs(t.x-b.x)<=b.w*.5 and math.abs(t.y-b.y)<=b.h*.5
end
function CutsceneSkip:draw(elapsed,en,bounds,label)
    if self.suppressed or (elapsed or 0)<2 then return end
    local b=bounds or self:bounds()
    pushStyle();rectMode(CENTER);noStroke();fill(255)
    rect(b.x,b.y,b.w,b.h)
    font("VCROSDMono");fontSize(64);textMode(CENTER);fill(0)
    text(label or (en and "SKIP" or "POMIN"),b.x,b.y)
    popStyle()
end

-- DeveloperScreen.lua | 2026-09-22
-- Menu TWORCA + podglad STAGE CLEAR + STORY 01.

local FirstMeetingPreview
local ShoeShopPreview
local FenceConversationPreview
local PhoneCallPreview
local DinnerPreview
local AtMomsPreview
local BoloFightPreview
local GrandmaBoxingPreview
local CrewTrainingPreview
local ChudyTrainingPreview
local EstateRunPreview
local FinalBriefingPreview
local FinalePreview
local RallyPreview
DeveloperScreen = class()

function DeveloperScreen:init(saveManager,onBack,onZomoTest,onBoloTest,onCampaignPreview)

    self.saveManager = saveManager
    self.onBack = onBack
    self.onZomoTest = onZomoTest
    self.onBoloTest = onBoloTest
    self.onCampaignPreview = onCampaignPreview
    self.fontName = "VCROSDMono"

    self.unlockButton = {
        x = GAME_W*0.5,
        y = GAME_H*.71,
        w = 820,
        h = 96
    }

    self.realLocksButton = {
        x = GAME_W*0.5,
        y = GAME_H*.62,
        w = 820,
        h = 96
    }

    self.statusButton = {
        x = GAME_W*0.5,
        y = GAME_H*.53,
        w = 820,
        h = 88
    }

    self.runLogButton = {
        x = GAME_W*0.5,
        y = GAME_H*.44,
        w = 820,
        h = 88
    }

    self.resetAchievementsButton = {
        x = GAME_W*0.5,
        y = GAME_H*.35,
        w = 820,
        h = 84
    }

    self.boxingLoadingButton = {x=420,y=GAME_H*.80,w=620,h=80}
    self.campaignPreviewButton = {x=420,y=GAME_H*.72,w=620,h=80}
    self.finalePreviewButton = {x=420,y=GAME_H*.64,w=620,h=80}
    self.defeatTestButton = {x=GAME_W*.82,y=GAME_H*.72,w=620,h=80}
    self.randomTestButton = {x=GAME_W*.82,y=GAME_H*.80,w=620,h=80}
    self.testDefeatScreen = nil
    self.flagTestButton = {x=GAME_W*.82,y=GAME_H*.40,w=620,h=80}
    self.kozakButton = {x=GAME_W*.82,y=GAME_H*.48,w=620,h=80}
    self.arenaInfoButton = {x=GAME_W*.82,y=GAME_H*.56,w=620,h=80}
    self.teamDevelopmentButton = {x=GAME_W*.82,y=GAME_H*.64,w=620,h=80}
    self.arenaInfoBackButton = {x=GAME_W*.5,y=GAME_H*.09,w=560,h=98}

    self.heroFilmsButton = {x=GAME_W*.18,y=GAME_H*.235,w=285,h=72}

    self.zomoTestButton = {
        x = GAME_W*0.39,
        y = GAME_H*.168,
        w = 390,
        h = 72
    }

    self.boloTestButton = {
        x = GAME_W*0.61,
        y = GAME_H*.168,
        w = 390,
        h = 72
    }

    self.luckyCardButton = {
        x = GAME_W*0.39,
        y = GAME_H*.108,
        w = 390,
        h = 68
    }
    self.eliteCardButton = {
        x = GAME_W*0.61,
        y = GAME_H*.108,
        w = 390,
        h = 68
    }

    self.backButton = {
        x = GAME_W*0.5,
        y = GAME_H*.042,
        w = 560,
        h = 62
    }

    self.message = nil
    self.messageTimer = 0

    -- Prosty tekstowy podglad achievementow.
    self.mode = "MENU"
    self.statusRows = {}
    self.statusScroll = 0
    self.statusMaxScroll = 0
    self.statusTouchY = nil
    self.statusRowH = 88
    self.statusCategoryH = 64

    self.runLog = nil
    self.runLogRows = {}
    self.runLogScroll = 0
    self.runLogMaxScroll = 0
    self.runLogTouchY = nil
    self.testStageClearScreen = nil
    self.storyPreview = nil
    self.testTreasureScreen = nil
end


function DeveloperScreen:isInside(t,b)

    return
        t.x >= b.x-b.w*0.5
        and
        t.x <= b.x+b.w*0.5
        and
        t.y >= b.y-b.h*0.5
        and
        t.y <= b.y+b.h*0.5
end


function DeveloperScreen:drawButton(b,label,active)

    pushStyle()

    rectMode(CENTER)
    noStroke()

    if active == false then
        fill(80)
    else
        fill(255)
    end

    rect(
        b.x,
        b.y,
        b.w,
        b.h
    )

    fill(0)
    font(self.fontName)
    fontSize(58)
    textMode(CENTER)

    text(
        label,
        b.x,
        b.y
    )

    popStyle()
end


function DeveloperScreen:drawStoryMenuButton(b,label)
    pushStyle()
    rectMode(CENTER)
    noStroke()
    fill(255)
    rect(b.x,b.y,b.w,b.h)
    fill(0)
    font(self.fontName)
    fontSize(38)
    textMode(CENTER)
    text(label,b.x,b.y)
    popStyle()
end


function DeveloperScreen:openAchievementsStatus()
    self.achievementView=AchievementStatusView(function()
        self.achievementView=nil;self.mode="MENU"
    end)
    self.mode="STATUS"
end

function DeveloperScreen:wrapStatusText(txt,maxChars)
    txt = tostring(txt or "")
    maxChars = maxChars or 44
    local lines = {}
    local current = ""

    for word in string.gmatch(txt,"%S+") do
        if current == "" then
            current = word
        elseif #current + 1 + #word <= maxChars then
            current = current .. " " .. word
        else
            table.insert(lines,current)
            current = word
        end
    end

    if current ~= "" then
        table.insert(lines,current)
    end

    if #lines == 0 then
        table.insert(lines,"")
    end

    return lines
end


function DeveloperScreen:drawStatus()
    if self.achievementView then self.achievementView:draw() end
end

function DeveloperScreen:openRunCardLog()
    self.runLog =
        self.saveManager
        and self.saveManager.getRunCardLogForDebug
        and self.saveManager:getRunCardLogForDebug()
        or { source = "LAST", entries = {} }

    self.runLogRows = {}
    local lastArena = nil
    for _,entry in ipairs(self.runLog.entries or {}) do
        local arena = tonumber(entry.arena) or 0
        if arena ~= lastArena then
            self.runLogRows[#self.runLogRows+1] = {
                kind = "ARENA",
                arena = arena,
                arenaType = tostring(entry.arenaType or "FIGHT"),
                tier = tonumber(entry.tier) or 1
            }
            lastArena = arena
        end
        self.runLogRows[#self.runLogRows+1] = { kind = "CARD", entry = entry }
    end

    self.runLogScroll = 0
    self.runLogTouchY = nil
    self.mode = "CARDLOG"

    local topY = GAME_H - 245
    local bottomY = 280
    local contentH = 0
    for _,row in ipairs(self.runLogRows) do
        contentH = contentH + (row.kind == "ARENA" and 62 or 62)
    end
    self.runLogMaxScroll = math.max(0,contentH-(topY-bottomY)+35)
end

function DeveloperScreen:drawRunCardLog()
    background(0)
    local isPL = Localization.currentLanguage == "PL"
    local source = self.runLog and self.runLog.source or "LAST"

    pushStyle()
    fill(255)
    font(self.fontName)
    textMode(CENTER)
    fontSize(54)
    text(isPL and "DZIENNIK KART RUNU" or "RUN CARD LOG",GAME_W*0.5,GAME_H-78)
    fontSize(25)
    fill(255,225,80)
    text(
        source == "CURRENT"
        and (isPL and "BIEZACY RUN" or "CURRENT RUN")
        or (isPL and "OSTATNI RUN" or "LAST RUN"),
        GAME_W*0.5,GAME_H-130
    )
    popStyle()

    local leftX = 150
    local topY = GAME_H - 215
    local bottomY = 280

    pushStyle()
    clip(55,bottomY,GAME_W-110,topY-bottomY)
    font(self.fontName)
    textMode(CORNER)

    local y = topY + self.runLogScroll
    if #(self.runLogRows or {}) == 0 then
        fill(180)
        fontSize(30)
        text(isPL and "BRAK ZAGRANYCH KART W OSTATNIM RUNIE." or "NO CARDS PLAYED IN THE LAST RUN.",leftX,y-70)
    else
        for _,row in ipairs(self.runLogRows) do
            y = y - 62
            if y >= bottomY-65 and y <= topY+65 then
                if row.kind == "ARENA" then
                    fill(255,225,80)
                    fontSize(28)
                    local typeName = string.upper(row.arenaType or "FIGHT")
                    text(
                        string.format("ARENA %d   |   %s   |   TIER %d",row.arena or 0,typeName,row.tier or 1),
                        leftX,y+15
                    )
                else
                    local e = row.entry or {}
                    fill(255)
                    fontSize(27)
                    text(string.format("#%03d",tonumber(e.index) or 0),leftX,y+15)

                    if e.category == "BUILD" then fill(170,220,255)
                    elseif e.category == "GOLD" then fill(255,225,80)
                    elseif e.category == "TACTIC" then fill(255,175,120)
                    else fill(205) end
                    text(tostring(e.category or "CARD"),leftX+125,y+15)

                    fill(255)
                    text(tostring(e.label or e.cardId or "?"),leftX+355,y+15)
                end
            end
        end
    end
    noClip()
    popStyle()

    self:drawButton(self.backButton,L("back"),true)
end


function DeveloperScreen:openDefeatPreview()
    if not DefeatScreen then
        self.message="BRAK DEFEATSCREEN.LUA"
        self.messageTimer=2
        return
    end
    local function open()
        self.testDefeatScreen=DefeatScreen({
            x=GAME_W*.50,y=GAME_H*.46,facing=1,scale=1.50,
            deadFrame=asset.izzy_dead_01
        },function()
            if stopIzzyVoice then stopIzzyVoice() end
            local function close()
                if self.testDefeatScreen and self.testDefeatScreen.deathVoiceSource then
                    pcall(function() self.testDefeatScreen.deathVoiceSource:stop() end)
                end
                self.testDefeatScreen=nil
                self.mode="MENU"
            end
            if startScreenPixelTransition then
                startScreenPixelTransition(close)
            else close() end
        end)
        self.mode="DEFEAT_TEST"
    end
    if startScreenPixelTransition then startScreenPixelTransition(open)
    else open() end
end

function DeveloperScreen:closeRewardPreview()
    self.testTreasureScreen=nil
    self.mode="MENU"
end

function DeveloperScreen:openRewardPreview(rewardMode)
    self.mode="REWARD_TEST"
    self.testTreasureScreen=TreasureRewardScreen(function()
        self:closeRewardPreview()
    end,rewardMode)
end

function DeveloperScreen:openRandomPreview()
    if not TreasureRewardScreen or not TreasureRewardScreen.createRandomChoice then
        self.message="BRAK TREASUREREWARDSCREEN.LUA"
        self.messageTimer=2
        return
    end
    self.mode="REWARD_TEST"
    self.testTreasureScreen=TreasureRewardScreen.createRandomChoice(function(outcome)
        if outcome=="SKARB" then
            self:openRewardPreview("TREASURE")
        else
            self:closeRewardPreview()
        end
    end,true)
end

function DeveloperScreen:update(dt)
    if self.mode == "STAGE_TEST" and self.testStageClearScreen and self.testStageClearScreen.update then
        self.testStageClearScreen:update(dt or DeltaTime or 0)
    elseif self.mode == "STORY_TEST" and self.storyPreview and self.storyPreview.update then
        self.storyPreview:update(dt or DeltaTime or 0)
    end
end

local ARENA_INFO_LABELS_EN = {
    ["POKONANI PRZECIWNICY"] = "ENEMIES DEFEATED",
    ["NAJWIECEJ POKONANYCH"] = "MOST KILLS",
    ["LACZNE ZADANE OBRAZENIA"] = "TOTAL DAMAGE",
    ["CZAS WALKI"] = "BATTLE TIME",
    ["ZAGRANO ULEPSZENIA"] = "BUILDS PLAYED"
}

local ARENA_INFO_PREVIEW_ROWS = {
    {"POKONANI PRZECIWNICY","86"},
    {"NAJWIECEJ POKONANYCH","FRANCO / 24",{255,220,40}},
    {"LACZNE ZADANE OBRAZENIA","12 480"},
    {"CZAS WALKI","3:42"},
    {"ZAGRANO ULEPSZENIA","4"}
}

function DeveloperScreen:drawArenaInfo()
    ArenaInfoScreen.draw(self)
end

ArenaInfoScreen = class()

local ARENA_INFO_CLASS_COLORS = {
    melee = {90,205,255},
    ranged = {255,220,40},
    tank = {70,220,100},
    bleed = {255,55,55},
    support = {205,90,225}
}

local function formatArenaInfoNumber(n)
    local digits = tostring(math.floor((tonumber(n) or 0) + .5))
    local grouped = digits:reverse():gsub("(%d%d%d)","%1 ")
    return grouped:gsub(" $",""):reverse()
end

function ArenaInfoScreen:init(result,onContinue)
    self.fontName = "VCROSDMono"
    self.arenaInfoBackButton = {x=GAME_W*.5,y=GAME_H*.09,w=560,h=98}
    self.onContinue = onContinue
    result = result or {}
    self.heroSpawns = formatArenaInfoNumber(result.heroSpawns)
    self.heroDeaths = formatArenaInfoNumber(result.heroDeaths)
    local leader = result.killLeader
    local leaderText,leaderColor = "-",nil
    if leader then
        local hero = HeroRoster and HeroRoster.data and HeroRoster.data[leader.heroId]
        local displayName = HeroInfoData and HeroInfoData.getDisplayName
            and HeroInfoData.getDisplayName(leader.heroId)
        leaderText = (displayName or (hero and hero.name) or string.upper(leader.heroId))
            .. " / " .. formatArenaInfoNumber(leader.kills)
        leaderColor = ARENA_INFO_CLASS_COLORS[getHeroDevelopmentClass(leader.heroId)]
    end
    local seconds = math.floor(result.elapsed or 0)
    self.arenaInfoRows = {
        {"POKONANI PRZECIWNICY",formatArenaInfoNumber(result.enemyKills)},
        {"NAJWIECEJ POKONANYCH",leaderText,leaderColor},
        {"LACZNE ZADANE OBRAZENIA",formatArenaInfoNumber(result.totalDamage)},
        {"CZAS WALKI",string.format("%d:%02d",math.floor(seconds/60),seconds%60)},
        {"ZAGRANO ULEPSZENIA",formatArenaInfoNumber(result.buildPlays)}
    }
end

function ArenaInfoScreen:touched(touch)
    if not touch or touch.state ~= BEGAN or not self.onContinue
        or not DeveloperScreen.isInside(self,touch,self.arenaInfoBackButton) then return end
    if gameAudioMenuClick then gameAudioMenuClick() end
    local done = self.onContinue
    self.onContinue = nil
    done()
end

function ArenaInfoScreen:draw()
    local w,h = GAME_W,GAME_H
    local en = Localization and Localization.currentLanguage == "EN"
    background(0)
    pushStyle()
    font(self.fontName)
    textAlign(CENTER)
    textMode(CENTER)
    fill(255)
    fontSize(108)
    text(en and "ARENA SUMMARY" or "INFO ARENY",w*.5,h*.86)

    fill(97,201,255)
    fontSize(72)
    text(en and "HEROES DEPLOYED" or "WYSTAWIENI HERO",w*.29,h*.72)
    fontSize(146)
    text(self.heroSpawns or "29",w*.29,h*.62)

    fill(255,95,95)
    fontSize(72)
    text(en and "HEROES LOST" or "STRACENI HERO",w*.71,h*.72)
    fontSize(146)
    text(self.heroDeaths or "9",w*.71,h*.62)

    noStroke()
    fill(130)
    rectMode(CENTER)
    for i=0,48 do
        rect(w*(.12+i*.76/48),h*.52,9,9)
    end

    fontSize(72)
    for i,row in ipairs(self.arenaInfoRows or ARENA_INFO_PREVIEW_ROWS) do
        local y = h*(.451-(i-1)*.064)
        fill(232)
        textMode(CORNER)
        local label = (en and ARENA_INFO_LABELS_EN[row[1]]) or row[1]
        local _,labelHeight = textSize(label)
        text(label,w*.12,y-labelHeight*.5)
        if row[3] then fill(table.unpack(row[3])) else fill(255) end
        local valueWidth,valueHeight = textSize(row[2])
        text(row[2],w*.88-valueWidth,y-valueHeight*.5)
    end
    popStyle()

    local buttonText = self.arenaInfoRows and (en and "CONTINUE" or "DALEJ")
        or (en and "BACK" or "WROC")
    DeveloperScreen.drawButton(self,self.arenaInfoBackButton,buttonText,true)
end

function DeveloperScreen:draw()
    if self.mode == "ARENA_INFO_TEST" then
        self:drawArenaInfo()
        return
    end
    if self.mode=="FLAG_TEST" and self.flagPreview then
        self.flagPreview:update(DeltaTime or 0.016)
        self.flagPreview:draw()
        return
    end
    if self.mode=="KOZAK_TEST" and self.kozakPreview then
        self.kozakPreview:update(DeltaTime or .016)
        self.kozakPreview:draw()
        return
    end
    if self.mode == "DEFEAT_TEST" and self.testDefeatScreen then
        background(0)
        if not (isScreenPixelTransitionActive and isScreenPixelTransitionActive()) then
            self.testDefeatScreen:update(DeltaTime or 0.016)
        end
        self.testDefeatScreen:draw()
        return
    end
    if self.mode == "STORY_TEST" and self.storyPreview then
        local preview=self.storyPreview
        if preview.update then
            preview:update(DeltaTime or 0.016)
        end
        preview:draw()
        return
    end

    if self.mode == "REWARD_TEST" and self.testTreasureScreen then
        -- Use the same screens as the map without granting run rewards.
        self.testTreasureScreen:update(DeltaTime or 0.016)
        self.testTreasureScreen:draw()
        return
    end

    if self.mode == "STAGE_TEST" and self.testStageClearScreen then
        -- DeveloperScreen nie zawsze dostaje osobny update w kazdym flow Main,
        -- wiec podglad aktualizujemy rowniez w draw().
        if self.testStageClearScreen.update then
            self.testStageClearScreen:update(DeltaTime or 0.016)
        end
        self.testStageClearScreen:draw()
        return
    end

    if self.mode == "STATUS" then
        self:drawStatus()
        return
    elseif self.mode == "CARDLOG" then
        self:drawRunCardLog()
        return
    end

    if self.mode=="HERO_FILM_MENU" then
        background(0)
        for i,film in ipairs(HeroUnlockFilm.choices) do
            self:drawStoryMenuButton(self:heroFilmMenuButton(i),film.name)
        end
        self:drawStoryMenuButton(self:heroFilmMenuButton(6),"WROC")
        return
    end

    background(0)
    self:drawStoryMenuButton(self.heroFilmsButton,"NOWY HERO")
    self:drawStoryMenuButton(self.flagTestButton,"TEST FLAG - 12 HERO")
    self:drawStoryMenuButton(self.kozakButton,"KOZAK ARENY")
    local en = Localization and Localization.currentLanguage == "EN"
    self:drawStoryMenuButton(self.arenaInfoButton,en and "ARENA SUMMARY" or "INFO ARENY")
    self:drawStoryMenuButton(self.teamDevelopmentButton,en and "TEAM PROGRESS" or "ROZWOJ DRUZYNY")
    self:drawStoryMenuButton(self.defeatTestButton,"TEST SMIERCI IZZY")
    self:drawStoryMenuButton(self.randomTestButton,"TEST RANDOM")
    self:drawStoryMenuButton(self.boxingLoadingButton,"TEST LADOWANIA")
    if self.onCampaignPreview then
        self:drawStoryMenuButton(self.campaignPreviewButton,"INTRO + 01-12")
        self:drawStoryMenuButton(self.finalePreviewButton,en and "BOLO FINALE (13)" or "FINAL PO BOLO (13)")
    end

    pushStyle()

    fill(255)
    font(self.fontName)
    fontSize(105)
    textMode(CENTER)

    text(
        Localization.currentLanguage == "PL"
        and "TWORCA"
        or "CREATOR",
        GAME_W*0.5,
        GAME_H*0.82
    )

    popStyle()

    local all =
        self.saveManager
        and
        self.saveManager:isDeveloperUnlockAll()

    self:drawButton(
        self.unlockButton,
        Localization.currentLanguage == "PL"
        and "ODBLOKUJ WSZYSTKO"
        or "UNLOCK ALL",
        all
    )

    self:drawButton(
        self.realLocksButton,
        Localization.currentLanguage == "PL"
        and "PRAWDZIWE BLOKADY"
        or "REAL LOCKS",
        not all
    )

    self:drawButton(
        self.statusButton,
        Localization.currentLanguage == "PL"
        and "ACHIEVEMENTS STATUS"
        or "ACHIEVEMENTS STATUS",
        true
    )

    self:drawButton(
        self.runLogButton,
        Localization.currentLanguage == "PL"
        and "RUN CARD LOG"
        or "RUN CARD LOG",
        true
    )

    self:drawButton(
        self.resetAchievementsButton,
        Localization.currentLanguage == "PL"
        and "RESET ACHIEVEMENTOW"
        or "RESET ACHIEVEMENTS",
        true
    )

    self:drawButton(
        self.zomoTestButton,
        Localization.currentLanguage == "PL"
        and "TEST ZOMO"
        or "ZOMO TEST",
        true
    )

    self:drawButton(
        self.boloTestButton,
        Localization.currentLanguage == "PL"
        and "TEST BOLO"
        or "BOLO TEST",
        true
    )

    self:drawButton(self.luckyCardButton,"LUCKY CARD",true)
    self:drawButton(self.eliteCardButton,"ELITE AWARD CARD",true)

    self:drawButton(
        self.backButton,
        L("back"),
        true
    )

    if self.message and self.messageTimer > 0 then
        pushStyle()
        font(self.fontName)
        fontSize(34)
        textMode(CENTER)
        fill(255,225,80)
        text(self.message,GAME_W*0.5,GAME_H*0.075)
        popStyle()
        self.messageTimer = math.max(0,self.messageTimer-(DeltaTime or 0.016))
    end
end


function DeveloperScreen:applyUnlockMode(enabled)

    ------------------------------------------------
    -- DEV OVERRIDE
    -- ODBLOKUJ WSZYSTKO nie dotyka prawdziwego META progressu.
    -- PRAWDZIWE BLOKADY po prostu wylaczaja override i wracaja
    -- do ostatnio zapisanego stanu achievementow.
    ------------------------------------------------
    if self.saveManager then
        self.saveManager:setDeveloperUnlockAll(enabled)
    end

    if applyDeveloperUnlockMode then
        applyDeveloperUnlockMode()
    elseif HeroRoster then
        if enabled and HeroRoster.unlockAll then
            HeroRoster.unlockAll()
        elseif HeroRoster.resetUnlocks then
            HeroRoster.resetUnlocks()
        end
    end

    self.message = enabled
        and "TEST: WSZYSTKO ODBLOKOWANE"
        or "PRZYWROCONO PRAWDZIWY PROGRES"
    self.messageTimer = 2.0
end


function DeveloperScreen:heroFilmMenuButton(index)
    return {x=GAME_W*.5,y=GAME_H*(.84-(index-1)*.13),w=740,h=92}
end

function DeveloperScreen:touched(touch)

    if not touch then return false end
    if self.mode == "ARENA_INFO_TEST" then
        if touch.state == BEGAN and self:isInside(touch,self.arenaInfoBackButton) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self.mode = "MENU"
        end
        return true
    end
    if self.mode == "MENU" and touch.state == BEGAN and self:isInside(touch,self.arenaInfoButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self.mode = "ARENA_INFO_TEST"
        return true
    end
    if self.mode=="HERO_FILM_MENU" then
        if touch.state~=BEGAN then return true end
        for i,film in ipairs(HeroUnlockFilm.choices) do
            if self:isInside(touch,self:heroFilmMenuButton(i)) then
                if gameAudioMenuClick then gameAudioMenuClick() end
                self.storyPreview=HeroUnlockFilm(film.id,function()
                    self.storyPreview=nil
                    self.mode="HERO_FILM_MENU"
                end)
                self.mode="STORY_TEST"
                return true
            end
        end
        if self:isInside(touch,self:heroFilmMenuButton(6)) then self.mode="MENU" end
        return true
    end
    if self.mode=="MENU" and touch.state==BEGAN and self:isInside(touch,self.heroFilmsButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self.mode="HERO_FILM_MENU"
        return true
    end
    if self.mode=="FLAG_TEST" and self.flagPreview then
        return self.flagPreview:touched(touch)
    end
    if self.mode=="MENU" and touch.state==BEGAN and self:isInside(touch,self.flagTestButton) then
        self.flagPreview=AllHeroFlagsPreview(function()
            self.flagPreview=nil
            self.mode="MENU"
        end)
        self.mode="FLAG_TEST"
        return true
    end
    if self.mode=="KOZAK_TEST" and self.kozakPreview then
        return self.kozakPreview:touched(touch)
    end
    if self.mode=="MENU" and touch.state==BEGAN and self:isInside(touch,self.kozakButton) then
        self:openKozakPreview()
        return true
    end
    if self.mode == "DEFEAT_TEST" and self.testDefeatScreen then
        return self.testDefeatScreen:touched(touch)
    end
    if self.mode == "MENU" and touch.state == BEGAN and self:isInside(touch,self.defeatTestButton) then
        self:openDefeatPreview()
        return true
    end

    if self.mode=="MENU" and touch.state==BEGAN and self.onCampaignPreview then
        local finaleOnly=self:isInside(touch,self.finalePreviewButton)
        if finaleOnly or self:isInside(touch,self.campaignPreviewButton) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self.onCampaignPreview(finaleOnly)
            return true
        end
    end

    if self.mode=="MENU" and touch.state==BEGAN and self:isInside(touch,self.boxingLoadingButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self.storyPreview=BoxingLoadingPreview(function()
            self.storyPreview=nil
            self.mode="MENU"
        end)
        self.mode="STORY_TEST"
        return true
    end

    if self.mode == "STORY_TEST" and self.storyPreview then
        return self.storyPreview:touched(touch)
    end

    if self.mode == "REWARD_TEST" and self.testTreasureScreen then
        return self.testTreasureScreen:touched(touch)
    end

    if self.mode == "STAGE_TEST" and self.testStageClearScreen then
        return self.testStageClearScreen:touched(touch)
    end

    if self.mode == "CARDLOG" then
        if touch.state == BEGAN then
            if self:isInside(touch,self.backButton) then
                if gameAudioMenuClick then gameAudioMenuClick() end
                self.mode = "MENU"
                self.runLogTouchY = nil
                return true
            end
            self.runLogTouchY = touch.y
            return true
        elseif touch.state == MOVING then
            if self.runLogTouchY then
                local dy = touch.y-self.runLogTouchY
                self.runLogScroll = math.max(0,math.min(self.runLogMaxScroll,self.runLogScroll+dy))
                self.runLogTouchY = touch.y
            end
            return true
        elseif touch.state == ENDED or touch.state == CANCELLED then
            self.runLogTouchY = nil
            return true
        end
        return true
    end

    if self.mode == "STATUS" then
        return self.achievementView and self.achievementView:touched(touch) or true
    end

    if touch.state ~= BEGAN then
        return false
    end

    if self:isInside(touch,self.unlockButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end

        self:applyUnlockMode(
            true
        )

        return true
    end

    if self:isInside(touch,self.realLocksButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end

        self:applyUnlockMode(
            false
        )

        return true
    end

    if self:isInside(touch,self.statusButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:openAchievementsStatus()
        return true
    end

    if self:isInside(touch,self.runLogButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:openRunCardLog()
        return true
    end

    if self:isInside(touch,self.randomTestButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:openRandomPreview()
        return true
    end

    if self:isInside(touch,self.luckyCardButton)
        or self:isInside(touch,self.eliteCardButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        if TreasureRewardScreen then
            local elite = self:isInside(touch,self.eliteCardButton)
            self:openRewardPreview(elite and "ELITE_GOLD" or "TREASURE")
        else
            self.message = "BRAK TREASUREREWARDSCREEN.LUA"
            self.messageTimer = 2
        end
        return true
    end

    if self:isInside(touch,self.zomoTestButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        if self.onZomoTest then
            self.onZomoTest()
        end
        return true
    end

    if self:isInside(touch,self.boloTestButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        if self.onBoloTest then
            self.onBoloTest()
        end
        return true
    end

    if self:isInside(touch,self.teamDevelopmentButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end

        if StageClearScreen then
            ------------------------------------------------
            -- LOSOWY PODGLAD ROZWOJU.
            -- Nie zmienia prawdziwego save'a ani BUILD-ow gracza.
            ------------------------------------------------
            local function pickMultiplier()
                local values = {1.00,1.10,1.20,1.25,1.50,1.75,2.00}
                return values[math.random(1,#values)]
            end

            local function fmt(v)
                local txt = string.format("%.2f",v)
                if string.sub(txt,-1)=="0" then txt=string.sub(txt,1,-2) end
                return "X"..txt
            end

            local function classPreview(a,b,c)
                local used = math.random(1,9)
                local newCount = math.random(0,math.min(2,used))
                return {
                    used = used,
                    total = 11,
                    new = newCount,
                    stats = {
                        {icon=a[1],label=a[2],value=fmt(pickMultiplier())},
                        {icon=b[1],label=b[2],value=fmt(pickMultiplier())},
                        {icon=c[1],label=c[2],value=fmt(pickMultiplier())}
                    }
                }
            end

            local previewData = {
                MELEE = classPreview(
                    {"damage","DMG"},
                    {"hp","HP"},
                    {"speed","SPEED"}
                ),
                BLEED = classPreview(
                    {"bleed","DMG"},
                    {"hp","HP"},
                    {"speed","SPEED"}
                ),
                RANGED = classPreview(
                    {"damage","DMG"},
                    {"hp","HP"},
                    {"speed","SPEED"}
                ),
                TANK = classPreview(
                    {"damage","DMG"},
                    {"hp","HP"},
                    {"speed","SPEED"}
                ),
                SUPPORT = classPreview(
                    {"support","SUPPORT"},
                    {"hp","HP"},
                    {"speed","SPEED"}
                )
            }

            self.mode = "STAGE_TEST"

            self.testStageClearScreen = StageClearScreen(
                {},
                nil,
                function()
                    self.testStageClearScreen = nil
                    self.mode = "MENU"
                end,
                {},
                {
                    tier = math.random(1,3),
                    nodeType = "fight",
                    developerPreview = true,
                    previewData = previewData
                }
            )

            -- Podglad zaczyna sie od normalnej animacji ARENA ZALICZONA
            -- i pieciu rzedow, tak jak po prawdziwej arenie.
            if self.testStageClearScreen.beginPostParade then
                self.testStageClearScreen:beginPostParade()
            end
        end

        return true
    end

    if self:isInside(touch,self.resetAchievementsButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        if achievementManager then
            achievementManager:resetProgress()
        elseif self.saveManager and self.saveManager.resetAchievements then
            self.saveManager:resetAchievements()
        end
        if applyDeveloperUnlockMode then applyDeveloperUnlockMode() end
        self.message = "ACHIEVEMENTY ZRESETOWANE"
        self.messageTimer = 2.0
        return true
    end

    if self:isInside(touch,self.backButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end

        if self.onBack then
            self.onBack()
        end

        return true
    end

    return false
end

-- Shared narration screen: campaign playback and developer previews.
IzzyTalkPreview = class()
function IzzyTalkPreview:init(onBack,chapter,options)
    self.isGameCutscene=options and options.isGameCutscene==true
    self.onPlay=(chapter or 1)==1 and options and options.onPlay or nil
    self.skip={x=(GAME_W or 2560)*.5,y=140,w=470,h=130}
    self.onBack=onBack
    self.fontName="VCROSDMono"
    self.portrait={x=698.9,y=865.8,w=1254,h=1254} -- centre Y from TOP
    self.textBox={left=1400,right=2400,top=200,bottom=1250}
    self.fontSize=132
    self.lineStep=156
    self.charsPerSecond=30
    self.frameTime=0.12
    self.sequence={2,1,3,1,2,3,1,3}
    self.frames={}
    self.missing={}
    for i=1,3 do
        local name=string.format("izzy_talk_%02d",i)
        local ok,img=pcall(function() return readImage(asset[name]) end)
        if ok and img then self.frames[i]=img else self.missing[#self.missing+1]=name end
    end
    local en=Localization and Localization.currentLanguage=="EN"
    self.pages={"OKEJ.","W SKROCIE...","JESTEM ROMAN,",
        "EEEE... TO ZNACZY IZI,","A MOJA HISTORIA\nZACZELA SIE TAK!"}
    self.chapter=chapter or 1
    if self.chapter==2 then
        self.pages=en and {
            "WELL.",
            "IT HAPPENS TO THE BEST OF US.",
            "BESIDES, THERE WERE SEVERAL OF THEM.",
            "AND I HAPPENED TO HAVE SORE MUSCLES.",
            "ANYWAY, I CANNOT HANDLE THIS ALONE.",
            "SO I GATHERED A CREW FROM ALL OVER POLAND.",
            "LEGIA WARSZAWA.",
            "SLASK WROCLAW.",
            "WISLA KRAKOW.",
            "RUCH CHORZOW.",
            "WIDZEW LODZ.",
            "JAGIELLONIA BIALYSTOK.",
            "SANDECJA.",
            "POLONIA WARSZAWA.",
            "LECH POZNAN.",
            "CRACOVIA.",
            "LECHIA GDANSK.",
            "YES. YOU HEARD ME. ALL OF THEM TOGETHER.",
            "THE FIRST THREE DAYS THEY ARGUED ONLINE.",
            "ON DAY FOUR WE AGREED",
            "NOT TO TALK ABOUT FOOTBALL FOR NOW,",
            "BECAUSE IF WE WANTED TO BE FOOTBALLERS,",
            "WE WOULD BE PLAYING FOOTBALL.",
            "WE HAD A COMMON CAUSE:",
            "SORT OUT BOLO AND HIS GANG,",
            "BECAUSE POLISH FAN CULTURE SHOULD BE POLISH.",
            "WAIT!",
            "LET ME JUST TALK TO THE LADS!",
            "THEN THE CREW IS YOURS.",
        } or {
            "NO.",
            "ZDARZA SIE NAJLEPSZYM.",
            "POZA TYM BYLO ICH KILKU.",
            "A JA AKURAT MIALEM ZAKWASY.",
            "W KAZDYM RAZIE SAM TEGO NIE OGARNE.",
            "ZEBRALEM WIEC EKIPE Z CALEJ POLSKI.",
            "LEGIA WARSZAWA.",
            "SLASK WROCLAW.",
            "WISLA KRAKOW.",
            "RUCH CHORZOW.",
            "WIDZEW LODZ.",
            "JAGIELLONIA BIALYSTOK.",
            "SANDECJA.",
            "POLONIA WARSZAWA.",
            "LECH POZNAN.",
            "CRACOVIA.",
            "LECHIA GDANSK.",
            "TAK. DOBRZE SLYSZYCIE. WSZYSTKICH RAZEM.",
            "PIERWSZE TRZY DNI KLOCILI SIE W INTERNECIE.",
            "CZWARTEGO USTALILISMY,",
            "ZE NA RAZIE NIE ROZMAWIAMY O PILCE,",
            "BO GDYBYSMY CHCIELI BYC PILKARZAMI,",
            "TO GRALIBYSMY W PILKE.",
            "MIELISMY WSPOLNA SPRAWE:",
            "ZROBIC PORZADEK Z BOLO I JEGO BANDA,",
            "BO POLSKA KIBICOWSKA MA BYC POLSKA.",
            "CZEKAJ!",
            "TYLKO POGADAM Z CHLOPAKAMI!",
            "I ODDAJE CI EKIPE.",
        }
    end
    if self.chapter==3 then
        self.pages=en and {
            "ALL RIGHT. THE CREW IS HERE.",
            "NOW IT IS YOUR JOB TO LEAD THEM.",
            "UPGRADE US. PICK YOUR SQUAD. SEND US INTO BATTLE.",
            "JUST USE YOUR HEAD.",
            "TOGETHER WE WILL GET ANDZ... BACK.",
            "OH, SORRY.",
            "I GOT DISTRACTED AGAIN.",
            "WE WILL BEAT BOLO,",
            "TAKE BACK OUR STREETS",
            "AND SHOW THEM WHO IS IN CHARGE!",
            "YOU COMMAND. WE DO THE WORK.",
            "LET'S GO!"
        } or {
            "DOBRA. EKIPA JEST.",
            "TERAZ TWOIM ZADANIEM JEST NIA POKIEROWAC.",
            "ROZWIJAJ NAS. DOBIERAJ SKLAD. WYSYLAJ DO WALKI.",
            "TYLKO Z GLOWA.",
            "ODBIJEMY RAZEM ANDZ...",
            "O, SORKI.",
            "ZNOWU SIE ZAMYSLILEM.",
            "POKONAMY BOLO,",
            "ODZYSKAMY NASZE ULICE",
            "I POKAZEMY, KTO TU RZADZI!",
            "TY DOWODZISZ. MY ROBIMY ROBOTE.",
            "NO TO JEDZIEMY!"
        }
    end
    -- Campaign placement: after Tier II, before Tier III.
    if self.chapter==4 then
        self.pages=en and {
            "WE ARE DOING WELL.",
            "WE ARE REALLY GIVING THEM A BEATING,",
            "BUT THE BASTARDS BRIBED THE POLICE.",
            "SO, WATCH OUT FOR ZOMO!"
        } or {
            "DOBRZE NAM IDZIE.",
            "LEJEMY ICH KONKRETNIE,",
            "ALE GNOJKI PRZEKUPILI POLICJE.",
            "TAKZE, UWAGA NA ZOMOWCOW!"
        }
    end
    if self.chapter==5 then
        self.pages={
            "NO I\nKONIEC.",
            "W TEN WLASNIE\nSPOSOB\nZOSTALES\nLEGENDA.",
            "PAMIETAJ MORDO,\nMORDA TO NIE\nSZKLANKA.",
            "NIE ZBIJE SIE.\nCZASEM TRZEBA\nWALCZYC O SWOJE.",
            "ALE ROBIC TEZ\nMADRE RUCHY.",
            "GLOWA DO GORY,\nZACISNIJ PIESCI\nI BEDZIE DOBRZE.",
            "DZIEKI ZA GRE."
        }
    end
    self.clubStyles={
        ["LEGIA WARSZAWA."]={rgb={35,210,80}},
        ["WISLA KRAKOW."]={rgb={245,45,45}},
        ["RUCH CHORZOW."]={rgb={40,125,255}},
        ["WIDZEW LODZ."]={rgb={245,45,45}},
        ["JAGIELLONIA BIALYSTOK."]={rgb={255,190,35}},
        ["SANDECJA."]={rgb={175,175,175}},
        ["POLONIA WARSZAWA."]={rgb={0,0,0},outline=true},
        ["LECH POZNAN."]={rgb={40,125,255}},
        ["SLASK WROCLAW."]={rgb={40,190,80}},
        ["CRACOVIA."]={stripes=true},
        ["LECHIA GDANSK."]={rgb={35,210,80}}
    }
    if self.chapter==1 then
        self.voiceDuration=7.471020
        self.voiceCues={0,.65,1.45,2.65,4.4}
        self.voiceMouth={0,1,1,1,1,1,1,1,0,0,0,0,0,1,1,1,1,1,1,1,0,0,0,0,0,0,1,1,1,1,1,1,1,1,1,1,0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,1,1,1,1,1,0,0,0,0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0}
    end
    if self.chapter==6 then
        self.pages={"DOBRA ROBOTA ZIOMAL!","DZIEKI ZA GRE","I ZAWSZE:",
            "GLOWA PROSTO,","BARKI DO GORY,","KLATA WYPIETA!",
            "JESTES HULIGAN\nNUMER JEDEN!"}
        self.voiceDuration=9.795918367346939
        self.voiceCues={0,1.65,2.8,3.4,4.8,6.05,7.25}
        self.voiceMouth={0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,0,0,1,1,1,1,1,1,1,1,0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,1,1,1,1,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0}
    end
    self.en=en;self.back={x=200,y=80,w=320,h=90}
    self:restart()
end
function IzzyTalkPreview:stopNarration()
    if self.voiceSource and self.voiceSource.stop then pcall(function() self.voiceSource:stop() end) end
    self.voiceSource=nil
end
function IzzyTalkPreview:restart()
    self:stopNarration()
    self.voiceStarted=false;self.voiceTime=0;self.voiceError=nil
    self.page=1;self.elapsed=0;self.hold=0;self.finished=false;self.frame=2;self.totalTime=0;self.exitCalled=false
end
function IzzyTalkPreview:characterEnd(value,pos)
    local first=value:byte(pos) or 0
    local bytes=first>=240 and 4 or first>=224 and 3 or first>=192 and 2 or 1
    return math.min(#value,pos+bytes-1)
end
function IzzyTalkPreview:visibleCount()
    local value=self.pages[self.page]
    local remaining=math.floor(self.elapsed*self.charsPerSecond)
    local pos=1
    while pos<=#value and remaining>0 do
        pos=self:characterEnd(value,pos)+1
        remaining=remaining-1
    end
    return pos-1
end
function IzzyTalkPreview:update(dt)
    dt=math.max(0,math.min(dt or .016,.1))
    if self.creditsActive then self.creditsTime=(self.creditsTime or 0)+dt;return end
    self.totalTime=(self.totalTime or 0)+dt
    if self.finished then self.frame=2;return end
    if (self.chapter==1 or self.chapter==6) and self.voiceDuration then
        if not self.voiceStarted then
            self.voiceStarted=true
            local volume=GameAudio and GameAudio.sfxVolume or .8
            if GameAudio and GameAudio.enabled==false then volume=0 end
            -- Static ASCII asset key, matching Codea's imported asset name.
            local ok,source=pcall(function()
                if self.chapter==6 then return sound(asset.scenka_final_03,volume,1,0,false) end
                return sound(asset.wstep_03_newintro,volume,1,0,false)
            end)
            if ok and source then
                self.voiceSource=source
            else
                self.voiceError=self.chapter==6 and "BRAK GLOSU: DODAJ scenka_final_03.wav" or "BRAK GLOSU: DODAJ wstep_03_newintro.wav"
                print("INTRO VOICE: "..tostring(source))
            end
        end
        self.voiceTime=self.voiceTime+dt
        for i=#self.voiceCues,1,-1 do
            if self.voiceTime>=self.voiceCues[i] then self.page=i;break end
        end
        -- Full subtitle at its cue; automatic pages follow the recorded voice.
        self.elapsed=#self.pages[self.page]/self.charsPerSecond+1
        local speaking=self.voiceMouth[math.floor(self.voiceTime/.08)+1]==1
        self.frame=speaking and self.sequence[math.floor(self.voiceTime/self.frameTime)%#self.sequence+1] or 2
        if self.voiceTime>=self.voiceDuration+.3 then
            self:stopNarration();self.finished=true;self.frame=2
            if self.isGameCutscene then self:finishScene() end
        end
        return
    end
    local textValue=self.pages[self.page]
    self.elapsed=self.elapsed+dt
    local n=self:visibleCount()
    if n<#textValue then
        local c=textValue:sub(math.max(1,n),math.max(1,n))
        if n==0 or c:match("[%s%.,!%?%:]") then self.frame=2
        else self.frame=self.sequence[math.floor(self.elapsed/self.frameTime)%#self.sequence+1] end
    else
        self.frame=2;self.hold=self.hold+dt
        if self.hold>=math.max(1.6,#textValue*.025) then self:advance() end
    end
end
function IzzyTalkPreview:advance()
    if self.page<#self.pages then self.page=self.page+1;self.elapsed=0;self.hold=0;self.frame=2
    else
        self.finished=true;self.frame=2
        if self.isGameCutscene or self.chapter==5 then self:finishScene() end
    end
end
function IzzyTalkPreview:finishScene()
    self:stopNarration()
    if self.chapter==5 and not self.creditsActive then
        if self.creditsOpening then return end
        self.creditsOpening=true
        local function showCredits()
            self.creditsActive=true
            self.creditsTime=0
            self.creditsOpening=false
        end
        if startScreenPixelTransition and startScreenPixelTransition(showCredits) then return end
        showCredits()
        return
    end
    if self.exitCalled then return end
    self.exitCalled=true
    if self.onBack then self.onBack() end
end
function IzzyTalkPreview:wrap(value)
    local lines,starts={},{}
    local pos=1
    local width=self.textBox.right-self.textBox.left
    while pos<=#value do
        local lastFit=pos-1
        local lastSpace=nil
        local i=pos
        while i<=#value do
            local charEnd=self:characterEnd(value,i)
            if value:sub(i,charEnd)=="\n" then break end
            if textSize(value:sub(pos,charEnd))>width then break end
            lastFit=charEnd
            if value:sub(i,charEnd)==" " then lastSpace=i end
            i=charEnd+1
        end
        local stop=lastFit
        if lastFit<#value and value:sub(i,i)~="\n" and lastSpace and lastSpace>pos then stop=lastSpace-1 end
        stop=math.max(self:characterEnd(value,pos),stop)
        lines[#lines+1]=value:sub(pos,stop)
        starts[#starts+1]=pos
        pos=stop+1
        while value:sub(pos,pos)==" " or value:sub(pos,pos)=="\n" do pos=pos+1 end
    end
    return lines,starts
end
function IzzyTalkPreview:textLayout()
    local lines,starts=self:wrap(self.pages[self.page])
    local _,height=textSize("Ag")
    height=height or self.fontSize
    local step=self.lineStep
    if #lines>1 then
        step=math.min(step,(self.textBox.bottom-self.textBox.top-height)/(#lines-1))
    end
    local centerX=(self.textBox.left+self.textBox.right)/2
    local centerY=(GAME_H or 1440)-(self.textBox.top+self.textBox.bottom)/2
    local blockHeight=height+math.max(0,#lines-1)*step
    local layout={}
    for i,line in ipairs(lines) do
        local width=textSize(line)
        layout[i]={value=line,start=starts[i],x=centerX-width/2,
            y=centerY+blockHeight/2-height-(i-1)*step}
    end
    return layout
end
function IzzyTalkPreview:drawCredits()
    background(0)
    drawMainMenuPixelBackground(self)
    pushStyle()
    font(self.fontName);textMode(CENTER)
    local cx=(GAME_W or 2560)*.5
    local h=GAME_H or 1440
    local en = Localization and Localization.currentLanguage == "EN"
    fontSize(76);fill(255,235,35)
    text(en and "HOOLIGAN NUMBER ONE" or "HOOLIGAN NUMER JEDEN",cx,h-130)
    local roles = en and {
        {"GAME CREATOR", "KREATYWNY TOMEK"},
        {"AUDIO", "MUSIC - SUNO", "SOUND EFFECTS - ELEVENLABS"},
        {"ANIMATION", "KREATYWNY TOMEK"},
        {"PROGRAMMING", "KREATYWNY TOMEK"},
        {"DISTRIBUTION", "KREATYWNY TOMEK"}
    } or {
        {"TWORCA GRY", "KREATYWNY TOMEK"},
        {"DZWIEK", "MUZYKA - SUNO", "EFEKTY DZWIEKOWE - ELEVENLABS"},
        {"ANIMACJA", "KREATYWNY TOMEK"},
        {"KODOWANIE", "KREATYWNY TOMEK"},
        {"DYSTRYBUCJA", "KREATYWNY TOMEK"}
    }
    local y = h-285
    for _,role in ipairs(roles) do
        fontSize(38);fill(175);text(role[1],cx,y)
        fontSize(50);fill(255)
        for i=2,#role do
            y = y-54
            text(role[i],cx,y)
        end
        y = y-101
    end
    fontSize(30);fill(175)
    text((en and "ALL RIGHTS RESERVED" or "WSZELKIE PRAWA ZASTRZEZONE").." - KREATYWNY TOMEK",cx,215)
    if not self.hideCreditsButton then
        rectMode(CENTER);noStroke();fill(255);rect(cx,95,470,110)
        fill(0);fontSize(54);text(en and "END" or "KONIEC",cx,95)
    end
    popStyle()
end
function IzzyTalkPreview:draw()
    if self.creditsActive then self:drawCredits();return end
    background(0)
    pushStyle()
    spriteMode(CENTER)
    local img=self.frames[self.frame] or self.frames[2] or self.frames[1] or self.frames[3]
    if img then
        noTint();noSmooth()
        sprite(img,self.portrait.x,(GAME_H or 1440)-self.portrait.y,self.portrait.w,self.portrait.h)
    end
    font(self.fontName);fontSize(self.fontSize);textMode(CORNER);fill(255)
    -- Centre the full, measured text block before revealing any characters.
    local layout=self:textLayout()
    local count=self:visibleCount()
    for _,line in ipairs(layout) do
        local shown=line.value:sub(1,math.max(0,count-line.start+1))
        if shown~="" then
            local style=self.chapter==2 and self.clubStyles[self.pages[self.page]]
            if style and style.stripes then
                local pos=1
                while pos<=#shown do
                    local charEnd=self:characterEnd(shown,pos)
                    if pos%2==1 then fill(255) else fill(245,45,45) end
                    text(shown:sub(pos,charEnd),line.x+textSize(line.value:sub(1,pos-1)),line.y)
                    pos=charEnd+1
                end
            else
                if style and style.outline then
                    fill(255)
                    for dx=-3,3 do for dy=-3,3 do
                        if dx~=0 or dy~=0 then text(shown,line.x+dx,line.y+dy) end
                    end end
                end
                if style then fill(style.rgb[1],style.rgb[2],style.rgb[3]) else fill(255) end
                text(shown,line.x,line.y)
            end
        end
    end
    fontSize(28);fill(170);textMode(CENTER)
    text((self.chapter==1 or self.chapter==6) and "" or (self.en and "TAP: REVEAL / NEXT" or "DOTKNIJ: ODSLON / DALEJ"),1900,100)
    text(self.finished and (self.en and "END - TAP TO REPLAY" or "KONIEC - DOTKNIJ, ABY POWTORZYC") or (tostring(self.page).." / "..#self.pages),1900,55)
    if self.isGameCutscene then
        if self.onPlay then
            local skip,play=self:introButtonBounds()
            CutsceneSkip:draw(self.totalTime,self.en,skip)
            CutsceneSkip:draw(self.totalTime,self.en,play,self.en and "PLAY" or "GRAJ")
        else
            CutsceneSkip:draw(self.totalTime,self.en)
        end
    else
        fill(255);fontSize(38);text(self.en and "BACK" or "POWROT",self.back.x,self.back.y)
    end
    if self.voiceError then
        fontSize(30);fill(255,90,90)
        text(self.voiceError,(GAME_W or 2560)/2,(GAME_H or 1440)-85)
    end
    if #self.missing>0 then
        fontSize(24);fill(255,90,90)
        text("BRAK: "..table.concat(self.missing,", "),(GAME_W or 2560)/2,(GAME_H or 1440)-45)
    end
    popStyle()
end
-- The campaign intro alone offers a shortcut to the first team selection.
function IzzyTalkPreview:introButtonBounds()
    local b=CutsceneSkip:bounds()
    local offset=(b.w+40)*.5
    return {x=b.x-offset,y=b.y,w=b.w,h=b.h},
        {x=b.x+offset,y=b.y,w=b.w,h=b.h}
end
function IzzyTalkPreview:playNow()
    if self.exitCalled or not self.onPlay then return end
    self.exitCalled=true
    self:stopNarration()
    self.onPlay()
end
function IzzyTalkPreview:touched(t)
    if not t or t.state~=BEGAN then return false end
    if self.creditsOpening then return true end
    if self.creditsActive then
        if (self.creditsTime or 0)>=1 and math.abs(t.x-(GAME_W or 2560)*.5)<=235
            and math.abs(t.y-95)<=55 then self:finishScene() end
        return true
    end
    if self.isGameCutscene then
        if self.exitCalled then return true end
        local skip,play
        if self.onPlay then skip,play=self:introButtonBounds() end
        if play and CutsceneSkip:hit(t,self.totalTime,play) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self:playNow()
        elseif CutsceneSkip:hit(t,self.totalTime,skip) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self:finishScene()
        end
        return true
    end
    if (self.chapter==1 or self.chapter==6) and self.voiceDuration then
        local b=self.back
        if math.abs(t.x-b.x)<=b.w/2 and math.abs(t.y-b.y)<=b.h/2 then self:finishScene()
        elseif self.finished then self:restart() end
        return true
    end
    local b=self.back
    if math.abs(t.x-b.x)<=b.w/2 and math.abs(t.y-b.y)<=b.h/2 then
        if self.onBack then self.onBack() end
    elseif self.finished then self:restart()
    elseif self:visibleCount()<#self.pages[self.page] then
        self.elapsed=#self.pages[self.page]/self.charsPerSecond+.01;self.frame=2;self.hold=0
    else self:advance() end
    return true
end

-- Read-only cinema player: no run, map, unlock or combat state is modified.
FullStoryPreview=class()
function FullStoryPreview:init(onBack,savedFlags,firstScene)
    self.savedFlags=savedFlags
    self.onBack=onBack;self.index=firstScene or 1;self.elapsed=0;self.finished=false
    self.names={"INTRO","PO TIERZE I","PO TIERZE II",
        "TIER III","FINAL Z BOLO","PODZIEKOWANIE","LOGO","TWORCY"}
    self:createCurrent()
end
function FullStoryPreview:createCurrent()
    self.elapsed=0
    local index=self.index
    local function done()
        if not self.finished and self.index==index then self:advance() end
    end
    local options={isGameCutscene=true}
    if index==1 then self.current=BlackArenaIntroPreview(done)
    elseif index>=2 and index<=5 then
        self.current=BlackArenaIntroPreview(done,index-1,self.savedFlags,{campaign=true})
    elseif index==6 then self.current=IzzyTalkPreview(done,6,options)
    elseif index==7 then self.current=CampaignEndingLogo(done)
    elseif index==8 then
        self.current=IzzyTalkPreview(nil,5)
        self.current.creditsActive=true;self.current.creditsTime=0
        self.current.hideCreditsButton=true
    end
end
function FullStoryPreview:stopCurrent()
    local c=self.current
    if not c then return end
    if c.stopNarration then c:stopNarration()
    elseif c.voiceSource then pcall(function()c.voiceSource:stop()end);c.voiceSource=nil end
end
function FullStoryPreview:advance()
    if self.transitioning or self.finished then return end
    self:stopCurrent()
    self.transitioning=true
    local function nextScene()
        if self.finished then return end
        self.index=self.index+1
        if self.index>#self.names then
            self.finished=true;self.transitioning=false;self.current=nil
            if self.onBack then self.onBack() end
        else
            self:createCurrent();self.transitioning=false
        end
    end
    if startScreenPixelTransition and startScreenPixelTransition(nextScene) then return end
    nextScene()
end
function FullStoryPreview:close()
    if self.transitioning or self.finished then return end
    self:stopCurrent();self.transitioning=true
    local function leave()
        if self.finished then return end
        self.finished=true;self.current=nil;self.transitioning=false
        if self.onBack then self.onBack() end
    end
    if startScreenPixelTransition and startScreenPixelTransition(leave) then return end
    leave()
end
function FullStoryPreview:update(dt)
    if self.finished or self.transitioning then return end
    if isScreenPixelTransitionActive and isScreenPixelTransitionActive() then return end
    dt=math.max(0,dt or .016)
    self.elapsed=self.elapsed+dt
    local c=self.current
    if c and c.update then c:update(dt) end
    if not self.transitioning and ((self.index==7 and self.elapsed>=6)
        or (self.index==8 and self.elapsed>=12)) then self:advance() end
end
function FullStoryPreview:draw()
    if self.current and self.current.draw then
        CutsceneSkip.suppressed=true
        local ok,err=pcall(function()self.current:draw()end)
        CutsceneSkip.suppressed=false
        if not ok then error(err) end
    else background(0) end
    if self.finished then return end
    local finaleReady=self.index==5 and self.current and self.current.index==3
    CutsceneSkip:draw(self.elapsed,Localization and Localization.currentLanguage=="EN",nil,
        finaleReady and "DALEJ" or nil)
    pushStyle();rectMode(CENTER);noStroke();fill(0,0,0,180)
    rect(180,(GAME_H or 1440)-70,300,80)
    fill(255);font("VCROSDMono");fontSize(34);textMode(CENTER)
    text("ZAMKNIJ",180,(GAME_H or 1440)-70);popStyle()
end
function FullStoryPreview:touched(t)
    if not t or t.state~=BEGAN or self.finished or self.transitioning then return true end
    if isScreenPixelTransitionActive and isScreenPixelTransitionActive() then return true end
    if math.abs(t.x-180)<=150 and math.abs(t.y-((GAME_H or 1440)-70))<=40 then
        self:close()
    elseif CutsceneSkip:hit(t,self.elapsed) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:advance()
    end
    return true
end

-- Shared read-only achievement browser: three entries per page.
-- These three display labels also apply when older project tabs supply the rows.
local achievementStatusLabels={
    free_plus_hero_2={title="+2 HERO",
        PL="KARTA - +2 LOSOWE HERO",EN="CARD - +2 RANDOM HEROES"},
    free_plus_hero_3={title="+3 HERO",
        PL="KARTA - +3 LOSOWE HERO",EN="CARD - +3 RANDOM HEROES"},
    tactic_bin_attack={title="SMIETNIKI (TAKTYKA)",
        PL="KARTA - SMIETNIK X2 OD RAZU + 3 KARTY SMIETNIK X2 DO PULI",
        EN="CARD - 2 BINS NOW + 3 BIN X2 CARDS TO THE DRAW POOL"},
}

-- Tlo MAIN MENU (ruchome ciemne piksele) dla ACHIEVEMENTOW i CREDITS.
-- Piksele tworzone leniwie przy pierwszym rysowaniu ekranu.
function drawMainMenuPixelBackground(owner)
    if not MainMenu or not MainMenu.createBackgroundPixels or not MainMenu.drawBackgroundPixels then return end
    if not owner.backgroundPixels then owner.backgroundPixels=MainMenu.createBackgroundPixels() end
    MainMenu.drawBackgroundPixels(owner)
end

AchievementStatusView=class()
function AchievementStatusView:init(onBack)
    self.onBack=onBack;self.page=1;self.perPage=3
    self.fontName="VCROSDMono"
    self.lang=Localization and Localization.currentLanguage=="EN" and "EN" or "PL"
    self.entries={}
    local rows=achievementManager and achievementManager:buildStatusRows(self.lang) or {}
    local defs={}
    for _,def in ipairs(AchievementData and AchievementData.list or {}) do defs[def.id]=def end
    for _,row in ipairs(rows) do
        if row.kind=="ACHIEVEMENT" then
            row.def=defs[row.id];self.entries[#self.entries+1]=row
        end
    end
    self.pages=math.max(1,math.ceil(#self.entries/self.perPage))
    self.back={x=250,y=100,w=370,h=110}
    self.prev={x=920,y=100,w=300,h=110}
    self.next={x=1640,y=100,w=300,h=110}
end
function AchievementStatusView:fitText(label,x,y,size,width,done,colour)
    label=tostring(label or "")
    font(self.fontName);fontSize(size);textMode(CORNER)
    local measured=textSize(label)
    if measured>width then fontSize(size*width/measured) end
    local tw,th=textSize(label)
    fill(0)
    for _,o in ipairs({{-3,0},{3,0},{0,-3},{0,3}}) do text(label,x+o[1],y+o[2]) end
    fill(colour or color(255));text(label,x,y)
    if done then stroke(125,235,145);strokeWidth(3);line(x,y+th*.5,x+tw,y+th*.5);noStroke() end
end
function AchievementStatusView:wrap(label,width,size)
    font(self.fontName);fontSize(size)
    local lines={};local current=""
    for word in tostring(label or ""):gmatch("%S+") do
        local trial=current=="" and word or current.." "..word
        if current~="" and textSize(trial)>width then lines[#lines+1]=current;current=word else current=trial end
    end
    if current~="" then lines[#lines+1]=current end
    return lines
end
function AchievementStatusView:button(b,label,active)
    rectMode(CENTER);noStroke();fill(active and color(255) or color(70));rect(b.x,b.y,b.w,b.h)
    font(self.fontName);fontSize(42);textMode(CENTER);fill(active and color(0) or color(140));text(label,b.x,b.y)
end
function AchievementStatusView:draw()
    local w,h=GAME_W or 2560,GAME_H or 1440
    background(0)
    drawMainMenuPixelBackground(self)
    pushStyle()
    font(self.fontName);fontSize(66);fill(255);textMode(CENTER)
    local en=self.lang=="EN"
    text(en and "ACHIEVEMENTS" or "STATUS ACHIEVEMENTOW",w*.5,h-90)
    local complete=0
    for _,r in ipairs(self.entries) do if achievementManager:isCompleted(r.id) then complete=complete+1 end end
    fontSize(30);text((en and "COMPLETED: " or "UKONCZONE: ")..complete.." / "..#self.entries,w*.5,h-150)
    local first=(self.page-1)*3+1
    for slot=1,3 do
        local r=self.entries[first+slot-1]
        if r then
            local done=achievementManager:isCompleted(r.id)
            local y=h-250-(slot-1)*340
            rectMode(CENTER);stroke(0);strokeWidth(4)
            fill(done and color(30,195,75) or color(235,30,40));rect(175,y+20,64,64);noStroke()
            local def=r.def or {}
            local statusLabel=achievementStatusLabels[r.id]
            local label=statusLabel and statusLabel.title or def.statusTitle or r.label
            self:fitText(label,260,y,48,w-490,done,color(255))
            local desc=self:wrap(r.description,w-520,38)
            local descSize=#desc>2 and 32 or 38
            desc=self:wrap(r.description,w-520,descSize)
            for j,s in ipairs(desc) do
                self:fitText(s,260,y-65-(j-1)*39,descSize,w-520,done,color(235))
            end
            local current,target
            if def.metric and def.target then current,target=achievementManager:getProgress(r.id)
            else current,target=done and 1 or 0,1 end
            current=tonumber(current) or 0;target=math.max(1,tonumber(target) or 1)
            local percent=math.floor(math.min(1,current/target)*100)
            local progress=achievementManager:formatNumber(current).." / "..achievementManager:formatNumber(target).." = "..percent.."%"
            self:fitText(progress,260,y-200,42,w-520,done,color(255,235,90))
            local rewardLabel=statusLabel and statusLabel[self.lang]
                or (def.rewardLabel and def.rewardLabel[self.lang]) or r.rewardLabel
            local reward=(en and "REWARD: " or "NAGRODA: ")..(rewardLabel or ((def.rewardType or "").." - "..(label or "")))
            self:fitText(reward,260,y-255,34,w-520,done,color(160,210,255))
            stroke(210);strokeWidth(2);line(260,y-300,w-220,y-300);noStroke()
        end
    end
    if #self.entries==0 then fontSize(42);fill(255);textMode(CENTER);text(en and "NO ACHIEVEMENTS" or "BRAK ACHIEVEMENTOW",w*.5,h*.5) end
    self:button(self.back,en and "BACK" or "POWROT",true)
    self:button(self.prev,"<",self.page>1);self:button(self.next,">",self.page<self.pages)
    fontSize(38);fill(255);textMode(CENTER);text(self.page.." / "..self.pages,w*.5,100)
    popStyle()
end
function AchievementStatusView:touched(t)
    if not t or t.state~=BEGAN then return true end
    local function hit(b)return math.abs(t.x-b.x)<=b.w*.5 and math.abs(t.y-b.y)<=b.h*.5 end
    if hit(self.back) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        if self.onBack then self.onBack() end
    elseif hit(self.prev) and self.page>1 then
        self.page=self.page-1;if gameAudioMenuClick then gameAudioMenuClick() end
    elseif hit(self.next) and self.page<self.pages then
        self.page=self.page+1;if gameAudioMenuClick then gameAudioMenuClick() end
    end
    return true
end


-- Trial presentation only; the real arena counter lives in AchievementManager.
function DeveloperScreen:openKozakPreview()
    local result=achievementManager and achievementManager.getBattleHeroSummary
        and achievementManager:getBattleHeroSummary() or nil
    local sample=not (result and result.winner)
    if sample then result={winner={heroId="sebix",plays=54,damage=18420,kills=137}} end
    local function back()self.kozakPreview=nil;self.mode="MENU"end
    self.kozakPreview=KozakKolejkiScreen(result,function()
        local function summary()
            self.kozakPreview=nil
            self.mode="STAGE_TEST"
            self.testStageClearScreen=StageClearScreen({},nil,function()
                self.testStageClearScreen=nil;self.mode="MENU"
            end,{}, {developerPreview=true,tier=1,nodeType="fight"})
            if self.testStageClearScreen.beginPostParade then
                self.testStageClearScreen:beginPostParade()
            end
        end
        if startScreenPixelTransition and startScreenPixelTransition(summary) then return end
        summary()
    end,back,sample)
    self.mode="KOZAK_TEST"
end

KozakKolejkiScreen=class()
function KozakKolejkiScreen:init(result,onContinue,onBack,sample)
    self.winner=result and result.winner
    self.onContinue=onContinue;self.onBack=onBack;self.sample=sample
    self.timer=0;self.leaving=false;self.voiceStarted=false
    self.phase="announcement";self.phaseTime=0;self.revealed=false
    self.introDuration=2.768980;self.pauseDuration=.4;self.flipDuration=.72
    self.cardY=850;self.cardCenters={GAME_W*.5,GAME_W*.5,GAME_W*.5}
    self.goldBurstParticles={}
    self.renderer=BattleCardHUD and BattleCardHUD(nil,nil,nil,nil,nil) or nil
    self.button={x=GAME_W*.5,y=140,w=470,h=130}
end
function KozakKolejkiScreen:playVoice(key)
    local volume=GameAudio and GameAudio.sfxVolume or .8
    if GameAudio and GameAudio.enabled==false then volume=0 end
    local ok,source=pcall(function()return sound(asset[key],volume,1,0,false)end)
    if ok then self.voiceSource=source end
end
function KozakKolejkiScreen:startAnnouncement()
    if self.voiceStarted or self.leaving then return end
    if isScreenPixelTransitionActive and isScreenPixelTransitionActive() then return end
    self.voiceStarted=true
    self:playVoice("kozak_areny_intro")
end
function KozakKolejkiScreen:stopAnnouncement()
    if self.voiceSource and self.voiceSource.stop then
        pcall(function()self.voiceSource:stop()end)
    end
    self.voiceSource=nil
end
function KozakKolejkiScreen:spawnRevealSparks()
    if TreasureRewardScreen and TreasureRewardScreen.spawnGoldBurst then
        TreasureRewardScreen.spawnGoldBurst(self)
    end
end
function KozakKolejkiScreen:revealWinner()
    if self.revealed then return end
    self.revealed=true
    self:spawnRevealSparks()
    self:stopAnnouncement()
    if self.winner then self:playVoice("kozak_areny_zwyciezca") end
end
function KozakKolejkiScreen:update(dt)
    if self.leaving then return end
    self:startAnnouncement()
    if not self.voiceStarted then return end
    if isScreenPixelTransitionActive and isScreenPixelTransitionActive() then return end
    dt=math.max(0,dt or 0)
    self.timer=self.timer+dt
    self.phaseTime=self.phaseTime+dt
    if TreasureRewardScreen and TreasureRewardScreen.updateGoldBurst then
        TreasureRewardScreen.updateGoldBurst(self,dt)
    end
    if self.phase=="announcement" and self.phaseTime>=self.introDuration then
        self.phaseTime=self.phaseTime-self.introDuration;self.phase="pause"
    end
    if self.phase=="pause" and self.phaseTime>=self.pauseDuration then
        self.phaseTime=self.phaseTime-self.pauseDuration;self.phase="flip"
        self:spawnRevealSparks()
    end
    if self.phase=="flip" then
        if self.phaseTime>=self.flipDuration*.5 then self:revealWinner()end
        if self.phaseTime>=self.flipDuration then self.phase="shown";self.phaseTime=0 end
    end
end
function KozakKolejkiScreen:formatNumber(n)
    local s=tostring(math.floor((tonumber(n) or 0)+.5));local out=""
    while #s>3 do out=" "..s:sub(-3)..out;s=s:sub(1,-4)end
    return s..out
end
function KozakKolejkiScreen:draw()
    background(0)
    pushStyle();font("VCROSDMono");textMode(CENTER);fill(255)
    local titlePulse=1+.035*math.sin(self.timer*4.5)
    fontSize(120*titlePulse);text("KOZAK ARENY",GAME_W*.5,GAME_H-150)
    local w=self.winner
    if w then
        if self.renderer then
            local r=self.renderer
            local zoom=1.4*1.15*(1+.035*math.sin(self.timer*3.2))
            local angle=4*math.sin(self.timer*2.8)
            local flipScale=1
            if self.phase=="flip" then
                flipScale=math.max(.015,math.abs(math.cos(math.pi*math.min(1,self.phaseTime/self.flipDuration))))
            end
            pushMatrix();translate(GAME_W*.5,self.cardY);rotate(angle);scale(zoom*flipScale,zoom)
            translate(-r.CARD_W*.5,-r.CARD_H*.5)
            if self.revealed then r:drawHeroCardFace(w.heroId,nil)
            else r:drawLockedCardBack(true)end
            popMatrix()
        end
        if self.revealed then
            fill(255);fontSize(52)
            text("ZAGRANIA KARTY: "..self:formatNumber(w.plays),GAME_W*.5,475)
            fill(255,75,65)
            text("ZADANE OBRAZENIA: "..self:formatNumber(w.damage),GAME_W*.5,395)
            fill(255)
            text("POKONANI PRZECIWNICY: "..self:formatNumber(w.kills),GAME_W*.5,315)
        end
    elseif self.revealed then
        fontSize(58);text("BRAK ZADANYCH OBRAZEN",GAME_W*.5,760)
    end
    if TreasureRewardScreen and TreasureRewardScreen.drawGoldBurst then
        TreasureRewardScreen.drawGoldBurst(self)
    end
    fontSize(26);fill(150)
    if not self.liveArenaResult then
        text(self.sample and "PODGLAD - DANE PRZYKLADOWE" or "PODGLAD - DANE Z OSTATNIEJ / AKTUALNEJ WALKI",GAME_W*.5,45)
    end
    if self.revealed then
        local b=self.button
        rectMode(CENTER);noStroke();fill(255);rect(b.x,b.y,b.w,b.h)
        fill(0);fontSize(64);text("DALEJ",b.x,b.y)
    end
    if self.onBack then fill(180);fontSize(30);text("POWROT",150,GAME_H-65)end
    popStyle()
end
function KozakKolejkiScreen:touched(t)
    if not t or t.state~=BEGAN or self.leaving then return true end
    if self.onBack and math.abs(t.x-150)<=120 and math.abs(t.y-(GAME_H-65))<=40 then
        self.leaving=true;self:stopAnnouncement();self.onBack();return true
    end
    local b=self.button
    if self.revealed and math.abs(t.x-b.x)<=b.w*.5 and math.abs(t.y-b.y)<=b.h*.5 then
        self.leaving=true;self:stopAnnouncement()
        if gameAudioMenuClick then gameAudioMenuClick() end
        if self.onContinue then self.onContinue()end
    end
    return true
end


-- Standalone developer preview: does not grant flags or alter the run.
HanysFlagPreview=class()
function HanysFlagPreview:init(onBack,heroAssets)
    self.onBack=onBack
    -- Shared layout, text and voice; future heroes only provide their assets.
    self.heroAssets=heroAssets or {
        flag="ruch_flaga",back="ruch_hanys",idle="sebix_idle_01",
        walk={"sebix_walk_01","sebix_walk_02","sebix_walk_03","sebix_walk_04"}
    }
    self.voiceStarted=false
    self.timer=0
    self.size=574
    self.speed=GAME_W*0.08125*2 -- Double gameplay movement speed
    self.startX=-self.size/2
    self.arrival=(1280-self.startX)/self.speed
    self.turnAt=self.arrival+0.5
    self.voiceAt=self.turnAt-0.5
    self.fadeStart=self.turnAt+2+1
    self.fadeEnd=self.fadeStart+1
    self.departure=self.fadeEnd+1
    self.doneAt=self.departure+(GAME_W+self.size/2-1280)/self.speed
    self.button={x=1280,y=130,w=540,h=100}
    self.images={}
    self.missing={}
    local names={"siatka_podklad",self.heroAssets.flag,self.heroAssets.back,self.heroAssets.idle}
    for _,name in ipairs(self.heroAssets.walk) do names[#names+1]=name end
    for _,name in ipairs(names) do
        local ok,img=pcall(function()return readImage(asset[name])end)
        if ok and img then self.images[name]=img
        else self.missing[#self.missing+1]=name end
    end
end
function HanysFlagPreview:update(dt)
    self.timer=self.timer+math.max(0,dt or 0)
    if not self.voiceStarted and self.timer>=self.voiceAt then
        self.voiceStarted=true
        local volume=GameAudio and GameAudio.sfxVolume or .8
        if GameAudio and GameAudio.enabled==false then volume=0 end
        local ok,source=pcall(function()return sound(asset.flaga_barwy,volume,1,0,false)end)
        if ok then self.voiceSource=source end
    end
end
function HanysFlagPreview:stopVoice()
    if self.voiceSource and self.voiceSource.stop then
        pcall(function()self.voiceSource:stop()end)
    end
    self.voiceSource=nil
end
function HanysFlagPreview:draw()
    background(0)
    pushStyle()
    noSmooth();noTint();spriteMode(CENTER)
    local h=GAME_H or 1440
    local function image(name,x,top,w,hh)
        local img=self.images[name]
        if img then sprite(img,x,h-top,w,hh) end
    end
    -- Asset sizes are preserved: both PNGs are 300 x 450.
    image("siatka_podklad",1280,616.3,300,450)
    local alpha=math.max(0,math.min(1,(self.timer-self.fadeStart)))
    if alpha>0 then
        tint(255,255*alpha)
        image(self.heroAssets.flag,1280,616.3,300,450)
        noTint()
    end
    local t=self.timer
    local moving=t<self.arrival or t>=self.departure
    local back=t>=self.turnAt and t<self.departure
    local x=1280
    if t<self.arrival then x=self.startX+self.speed*t
    elseif t>=self.departure then x=1280+self.speed*(t-self.departure) end
    if t<self.doneAt then
        local name=self.heroAssets.idle
        if back then name=self.heroAssets.back
        elseif moving then name=self.heroAssets.walk[math.floor(t/0.12)%#self.heroAssets.walk+1] end
        image(name,x,790,574,574)
    end
    local titlePulse=1+.035*math.sin(self.timer*4.5)
    font("VCROSDMono");fontSize(120*titlePulse);textMode(CENTER);fill(255)
    text("DUMNIE REPREZENTUJ",1280,h-242)
    text("SWOJE BARWY!",1280,h-1078)
    if t>=self.doneAt and not self.hideContinue then
        rectMode(CENTER);noStroke();fill(255)
        local b=self.button
        rect(b.x,b.y,b.w,b.h)
        fill(0);fontSize(56);text("DALEJ",b.x,b.y)
    end
    if #self.missing>0 then
        fill(255,100,100);fontSize(24)
        text("BRAK PNG: "..table.concat(self.missing,", "),1280,45)
    end
    popStyle()
end
function HanysFlagPreview:touched(t)
    if self.leaving or t.state~=BEGAN or self.timer<self.doneAt then return true end
    local b=self.button
    if math.abs(t.x-b.x)<=b.w/2 and math.abs(t.y-b.y)<=b.h/2 then
        self.leaving=true
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:stopVoice()
        if self.onBack then self.onBack() end
    end
    return true
end


-- Same shared scene for all heroes; names match the supplied asset screenshots.
ClubFlagHeroes={
        {name="KOZIOL",back="lech_koziol",flag="lech_flaga",prefix="sasha"},
        {name="BONIEK",back="widzew_boniek",flag="widzew_flaga",prefix="szajba"},
        {name="FRANCO",back="polonia_franco",flag="polonia_flaga",prefix="franco"},
        {name="CWANIAK",back="slask_cwaniak",flag="slask_flaga",prefix="wariat"},
        {name="BIMBER",back="jaga_bimber",flag="jaga_flaga",prefix="ojciec"},
        {name="CHUDY",back="wisla_chudy",flag="wisla1_flaga",prefix="chudy"},
        {name="HANYS",back="ruch_hanys",flag="ruch_flaga",prefix="sebix"},
        {name="MARIA",back="lechia_maria",flag="lechia_flaga",prefix="maria"},
        {name="ALBERCIK",back="legia_albercik",flag="legia_flaga",prefix="alberto"},
        {name="ANNA",back="cracovia_anna",flag="cracovia_flaga",prefix="anna"},
        {name="MACZETA",back="wisla_maczeta",flag="wisla2_flaga",prefix="krak"},
        {name="LACHU",back="sandecja_lachu",flag="sandecja_flaga",prefix="citizen"}
    }

AllHeroFlagsPreview=class()
function AllHeroFlagsPreview:init(onBack)
    self.onBack=onBack
    self.index=1
    self.entries=ClubFlagHeroes
    self:openCurrent()
end
function AllHeroFlagsPreview:openCurrent()
    local entry=self.entries[self.index]
    local assets={flag=entry.flag,back=entry.back,idle=entry.prefix.."_idle_01",walk={}}
    for i=1,4 do assets.walk[i]=string.format("%s_walk_%02d",entry.prefix,i) end
    self.current=HanysFlagPreview(function()
        if self.onBack then self.onBack() end
    end,assets)
    self.current.hideContinue=self.index<#self.entries
end
function AllHeroFlagsPreview:update(dt)
    self.current:update(dt)
    if self.index<#self.entries and self.current.timer>=self.current.doneAt+1 then
        self.current:stopVoice()
        self.index=self.index+1
        self:openCurrent()
    end
end
function AllHeroFlagsPreview:draw()
    self.current:draw()
    pushStyle();font("VCROSDMono");fontSize(30);textMode(CENTER);fill(255)
    text(tostring(self.index).." / "..tostring(#self.entries).."   "..self.entries[self.index].name,1280,(GAME_H or 1440)-70)
    popStyle()
end
function AllHeroFlagsPreview:touched(t)
    if self.index==#self.entries then return self.current:touched(t) end
    return true
end

-- Developer-only intro. The production story continues to use its original entry point.
BlackArenaIntroPreview = class()

local INTRO_DROP = 200
local INTRO_CREW_Y = (388.1+456.8)*.5-INTRO_DROP
local INTRO_FENCE_TOP = 616.3 + INTRO_DROP
local INTRO_FADE = .45
local INTRO_ACTOR_ZOOM = 1.25
local INTRO_BACKSTEP_SECONDS = .96
local FINALE_STEP_AT = 16.144
local FINALE_STEP_SECONDS = .42
-- Cue starts are seconds from the start of each WAV.
local INTRO_CAPTIONS = {
    {{0,"NO WIEC..."},{1.03,"WSZYSTKO"},{1.66,"ZACZELO SIE TAK!"}},
    {{0,"NASTEPNYM RAZEM"},{.80,"NIE PODBIJAJ DO MOJEJ LASKI!"},{2.50,"FAJFUSIE!!!"}},
    {{0,"NO, W SUMIE"},{.94,"MIAL RACJE,"},{1.90,"ALE...PRZECIEZ"},
        {3.49,"NIE POWIEM"},{3.98,"CHLOPAKOM..."},{4.57,"ZE POSZLO"},{5.06,"O DZIEWCZYNE!"}},
    {{0,"CHLOPAKI! ON MI PODPROWADZIL HAJS!"},{2.78,"HAJS NA PIROTECHNIKE!"}},
    {{0,"NIE BEDZIE NAM SIE TU"},{1.15,"JAKIS GRUZINSKI GANGUS"},{2.62,"BUJAL PO REJONIE!"},
        {4.06,"DZIS JA - JUTRO TY, CHUDY, I TY, KOZIOL..."},
        {7.49,"I TY TEZ, HANYS! RAZEM MUSIMY POKAZAC,"},
        {10.27,"KTO RZADZI W POLSCE, PSIA MAC!"}},
    {{0,"MAMY TU HULIGANKE WISLY KRAKOW!"},{2.54,"SANDECJI! RUCHU! JAGIELLONII!"},
        {5.61,"LECHA! LECHII! I SLASKA!"},{8.69,"A BEDZIE NAS POTEM WIECEJ, HEHE!"}},
    {{0,"BO NIE BEDZIE GRUZIN PLUL NAM W TWARZ!"},{2.34,"I ZABIERAL KOBIETY!"},
        {3.80,"EEE, TO ZNACZY... ZABIERAL HAJS."},{6.51,"BOG! HONOR! HULIGANKA!"},
        {9.18,"JAAAZDAAA Z NIM!"}},
    {{0,"I ELEGANCKO!"},{1.415,"PIERWSZY ETAP ZA NAMI,"},
        {2.76,"BEDA O NAS PISAC KIEDYS NA INTERNETACH."},{5.65,"EKIPY HULIGANOW Z CALEJ POLSKI"},
        {8.38,"HULIGANI UNITED, HEHE!"},{10.54,"JEDZIEMY DALEJ!"}},
    {{0,"LEJEMY ICH AZ MILO!"},{1.81,"TERAZ BEDZIE TRUDNIEJ!"},
        {3.488,"GRUZIN PRZEKUPIL POLICJE!"},{5.655,"BIALE KASKI JUZ NAS ATAKOWALY"},
        {7.962,"ALE TERAZ WYSLALY CALY GARNIZON"},{10.366,"Z PALAMI W LAPACH!"},
        {11.99,"NO ALE, HEHE."},{12.802,"KTO PALA NIE ZAROBI"},
        {14.995,"TEN NIE HULIGAN!"},{16.245,"JAAAZDAAA!"}},
    {{0,"NASTAL DZIEN DZISIEJSZY!"},{1.852,"MAMY TO, FINALOWA MUCKA Z BOLEM!"},
        {4.785,"CZAS POGONIC TA HOLOTE"},{6.6,"TAM SKAD PRZYSZLI!"},
        {7.921,"PELNA NAPINKA I JAZDA Z TEMATEM!"},{10.381,"NA NIIIIIIICHHHHH HEHE!"}},
    {{0,"PACH! PACH! PACH!"},{2.151,"I TWOJ GRUZINSKI KOCHAS SPI!"},
        {4.635,"WOLNA JESTEM, IZZY KOCHAM CIE..."},{7.523,"IZZY, MIEDZY BOLEM A MNA NIC NIE MA,"},
        {10.567,"A TFUUU KLAMCZUCHO!"},{12.617,"TERAZ BIERZ GO I WYPAD"},
        {14.148,"NA RYNEK GACIE SPRZEDAWAC!"},{FINALE_STEP_AT,"TU JEST NASZ REJON!"},
        {17.270,"NASZEJ EKIPY!"},{18.549,"A JA JESTEM IZZY!"},
        {20.271,"HULIGAN NUMER JEDEN! HEHE!"},{21.938,"WYYYPAADDDD!"}}
}
local INTRO_TEXT_OUTLINE={{-7,0},{7,0},{0,-7},{0,7},{-5,-5},{5,5},{-5,5},{5,-5}}
local INTRO_VOICE_SECONDS = {2.926,3.632,5.800,4.598,12.748,11.077,10.606,13.949,17.633,12.121,23.876}
local INTRO_REVEALS = {
    {1.35,"CHUDY"}, {2.54,"LACHU"}, {3.58,"HANYS"}, {4.48,"BIMBER"},
    {5.61,"KOZIOL"}, {6.39,"MARIA"}, {7.33,"CWANIAK"}
}
-- The new-run intro always shows the seven original starters.
local INTRO_STARTER_POSITIONS = {
    CHUDY={1040,-6}, LACHU={1195,17}, HANYS={1330,-22}, BIMBER={1480,11},
    KOZIOL={1635,-18}, MARIA={1785,15}, CWANIAK={1940,-9}
}

local function introClamp(x)
    return math.max(0,math.min(1,x))
end

local function introImage(name)
    local ok,img=pcall(function() return readImage(asset[name]) end)
    if ok and img then return img end
end

local function introWalk(frames,t)
    if #frames>0 then return frames[math.floor(t/.11)%#frames+1] end
end

function BlackArenaIntroPreview:init(onBack,tier,savedFlags,options)
    self.onBack=onBack
    if options and options.openingOnly then
        self.campaign=true
        self.portraitVoice=options.portraitVoice
        self.elapsed=0
        self.width=GAME_W or 2560
        self.height=GAME_H or 1440
        self.portrait=IzzyTalkPreview(nil,1)
        self.scenes={{"portrait",1}}
        self.index=1
        self.time=0
        self.diagnostics={}
        return
    end
    self.campaign=options and options.campaign==true
    local welcomeHero=options and options.welcomeHero
    self.tier=tier
    self.elapsed=0
    self.width=GAME_W or 2560
    self.height=GAME_H or 1440
    self.fence=introImage("siatka_podklad")
    if not tier or (tier==4 and not welcomeHero) then self.smallBloodStain=introImage("blood_stain_01") end
    if tier and tier>=2 and not welcomeHero then
        local flagLimit=tier==2 and 3 or 6
        local records=runClubFlags and #runClubFlags>0 and runClubFlags or savedFlags
        self.flags={}
        local seen={}
        local candidates={}
        for _,record in ipairs(records or {}) do
            local hero=ClubFlagHeroes[tonumber(record.heroIndex)]
            if hero and not seen[hero.flag] then
                seen[hero.flag]=true
                candidates[#candidates+1]=hero.flag
            end
        end
        while #self.flags<flagLimit and #candidates>0 do
            local name=table.remove(candidates,math.random(#candidates))
            local image=introImage(name)
            if image then self.flags[#self.flags+1]=image end
        end
    end
    self.rain=RainLayer and RainLayer() or nil
    self.portrait=IzzyTalkPreview(nil,1)
    self.crewY=INTRO_CREW_Y
    if not tier then
        self.fight=StoryPreview(nil,function() end)
        self.crewY=self.fight.izi.y-INTRO_DROP
        self.fight.getAngelaImage=function() return nil end
        self.fight.izi.x=self.width*.5
        self.fightFrames={}
        local highestOffset=0
        for _,off in ipairs(self.fight.fightOffsets) do highestOffset=math.max(highestOffset,off[2]) end
        -- The uppermost fighter's feet line up with Izzy's feet in the crew shot.
        local depth=.44
        self.fight.izi.y=self.crewY+2-highestOffset*depth*INTRO_ACTOR_ZOOM
        for i,e in ipairs(self.fight.enemies) do
            local off=self.fight.fightOffsets[i]
            local side=off[1]>0 and 1 or -1
            e.x=self.fight.izi.x+off[1]
            e.y=self.fight.izi.y+off[2]*depth
            e.introX=e.x
            e.retreatX=e.x+(e.name=="BOLO" and 0 or side*180)
            e.facing=side
        end
    end
    self.izzyStand=introImage("izzy_stand_01")
    self.izzyWalk={}
    for i=1,4 do
        local picture=introImage(string.format("izzy_walk_%02d",i))
        if picture then self.izzyWalk[#self.izzyWalk+1]=picture end
    end
    self.crew={}
    self.byName={}
    local entries={}
    for order,hero in ipairs(ClubFlagHeroes) do
        local position=INTRO_STARTER_POSITIONS[hero.name]
        if tier then
            local id=({citizen="jobless",krak="krakowiak"})[hero.prefix] or hero.prefix
            if id==welcomeHero then
                position=false
            elseif achievementManager and achievementManager.isHeroUnlocked then
                position=achievementManager:isHeroUnlocked(id)
            elseif HeroRoster and HeroRoster.isUnlocked then
                position=HeroRoster.isUnlocked(id)
            end
        end
        if position then entries[#entries+1]={hero=hero,position=position,order=order} end
    end
    if tier then
        for i=#entries,2,-1 do
            local j=math.random(i)
            entries[i],entries[j]=entries[j],entries[i]
        end
    end
    if tier==2 or tier==3 then
        -- Keep whole pairs and count Izzy toward the 20 actors on screen.
        local maxPairs=math.floor((20-1)/2)
        for i=#entries,maxPairs+1,-1 do entries[i]=nil end
    end
    -- Offset the second row by at least two slots when there is room.
    local rowShift=0
    if tier and #entries>=4 then rowShift=math.random(2,#entries-2)
    elseif tier and #entries>=2 then rowShift=1 end
    for i,entry in ipairs(entries) do
        local hero=entry.hero
        local idle=introImage(hero.prefix.."_idle_01")
        local idleFrames={idle,introImage(hero.prefix.."_idle_02") or idle}
        local walk={}
        for frame=1,4 do
            local img=introImage(string.format("%s_walk_%02d",hero.prefix,frame))
            if img then walk[#walk+1]=img end
        end
        for copy=1,tier and tier<4 and 2 or 1 do
            local x,y
            if tier==4 then
                x=150+((i-1)%6)*120+(i>6 and 55 or 0)
                y=(i>6 and 51 or -12)+(i%3-1)*6
            elseif tier then
                local spacing=math.min(155,(self.width-1260)/math.max(1,#entries-1))
                local slot=copy==2 and (i-1+rowShift)%#entries or i-1
                x=1020+slot*spacing+(copy==2 and spacing*.46 or 0)+math.random(-5,5)
                y=(copy==1 and 35 or -28)+((slot+1)%3-1)*9
            else
                x,y=entry.position[1],entry.position[2]
            end
            local unit={x=x,y=self.crewY+y,idle=idle,idleFrames=idleFrames,
                idleOffset=(entry.order*.07+(copy-1)*.19)%.38,walk=walk,name=hero.name,order=entry.order}
            self.crew[#self.crew+1]=unit
            self.byName[unit.name]=unit
        end
    end
    table.sort(self.crew,function(a,b) return a.y>b.y end)
    if tier==4 then
        self.finaleIzzyIdle={
            introImage("izzy_idle_01") or self.izzyStand,
            introImage("izzy_idle_02")
        }
        if welcomeHero then
            self.diagnostics={}
            return
        end
        self.boloDead=introImage("bolo_dead_01")
        self.boloStand=introImage("bolo_idle_01")
        self.angelaStand=introImage("anga_idle_01")
        self.boloWalk={}
        self.angelaWalk={}
        for i=1,4 do
            local bolo=introImage(string.format("bolo_walk_%02d",i))
            local angela=introImage(string.format("anga_walk_%02d",i))
            if bolo then self.boloWalk[#self.boloWalk+1]=bolo end
            if angela then self.angelaWalk[#self.angelaWalk+1]=angela end
        end
        self.scenes={{"finale",11},{"finaleExit",nil,2.65},{"finaleWait",nil,math.huge},
            {"finaleTitle",nil,math.huge}}
    elseif tier then
        self.scenes={{"crew",7+tier},{"crewExit",nil,2.5}}
    else
        self.scenes={
            {"portrait",1}, {"fight",nil,2.9}, {"bolo",2}, {"gangExit",nil,1.8},
            {"portrait",3}, {"crew",4}, {"crew",5}, {"crew",6}, {"crew",7},
            {"crewExit",nil,2.5}
        }
    end
    self.index=1
    self.time=0
    self.diagnostics={}
end

function BlackArenaIntroPreview:stopNarration()
    if self.voiceSource then pcall(function() self.voiceSource:stop() end) end
    self.voiceSource=nil
end

function BlackArenaIntroPreview:close()
    if self.closed then return end
    self.closed=true
    self:stopNarration()
    if self.onBack then self.onBack() end
end

function BlackArenaIntroPreview:voiceName(line)
    if self.portraitVoice then return self.portraitVoice.name end
    local speaker=line==2 and "Bolo" or "Easy"
    return string.format("%s-Voice-%02d",speaker,line)
end

function BlackArenaIntroPreview:playVoice(line)
    self:playNamedVoice(self:voiceName(line),line==1 and not self.portraitVoice and "izzy_voice")
end

function BlackArenaIntroPreview:playNamedVoice(name,fallback)
    if GameAudio and GameAudio.enabled==false then return end
    local volume=GameAudio and GameAudio.sfxVolume or .8
    local underscore=name:gsub("-", "_")
    local candidates={name,underscore,name:lower(),underscore:lower()}
    if fallback then candidates[#candidates+1]=fallback end
    for _,candidate in ipairs(candidates) do
        for _,suffix in ipairs({"",".wav"}) do
            local ok,source=pcall(function()
                local key=asset[candidate..suffix]
                if key then return sound(key,volume,1,0,false) end
            end)
            if ok and source then
                self.voiceSource=source
                self.diagnostics[name]=nil
                return
            end
        end
    end
    self.diagnostics[name]="BRAK GLOSU: DODAJ "..name..".wav DO ASSETS"
end

function BlackArenaIntroPreview:fadeIn(index)
    if self.tier then return index==1 end
    return index==1 or index==2 or index==5 or index==6
end

function BlackArenaIntroPreview:fadeOut(index)
    if self.tier==4 then return false end
    if self.tier then return index==2 end
    return index==1 or index==4 or index==5 or index==10
end

function BlackArenaIntroPreview:voiceDuration(line)
    if self.portraitVoice then return self.portraitVoice.seconds end
    return INTRO_VOICE_SECONDS[line]
end

function BlackArenaIntroPreview:update(dt)
    if self.closed then return end
    dt=math.max(0,dt or 0)
    self.elapsed=self.elapsed+dt
    local scene=self.scenes[self.index]
    local kind,line=scene[1],scene[2]
    local delay=self:fadeIn(self.index) and .18 or 0
    local duration=(line and self:voiceDuration(line)+delay or scene[3])
        +(self:fadeOut(self.index) and INTRO_FADE or 0)
    self.time=self.time+dt
    if line and not self.voiceStarted and self.time>=delay then
        self.voiceStarted=true
        self:playVoice(line)
    end
    if self.rain and kind~="portrait" then self.rain:update(dt) end
    local fight=self.fight
    if kind=="fight" or kind=="bolo" or kind=="gangExit" then
        fight:updateBlood(dt)
        fight.flash=math.max(0,fight.flash-dt)
        fight.shakeX=fight.shakeX*math.max(0,1-dt*12)
        fight.shakeY=fight.shakeY*math.max(0,1-dt*12)
    end
    if kind=="fight" then
        fight.phase="FIGHT"
        fight.fightT=self.time
        if self.time>=fight.nextHitAt then
            fight:triggerHit()
            fight.nextHitAt=self.time+.32
        end
    elseif kind=="bolo" or kind=="gangExit" then
        fight.iziUnconscious=true
        fight.downAt=0
        fight.t=fight.t+dt
        fight.phase=kind=="bolo" and "ENEMY_STAND" or "ENEMY_EXIT"
        fight.phaseT=self.time
        for i,e in ipairs(fight.enemies) do
            if kind=="bolo" then
                local progress=introClamp(self.time/INTRO_BACKSTEP_SECONDS)
                local step=progress-math.sin(progress*4*math.pi)*.055
                e.x=e.introX+(e.retreatX-e.introX)*step
            else
                local progress=introClamp((self.time-(i%3)*.06)/(1.28+(i%4)*.1))
                e.x=e.retreatX+(self.width+700-e.retreatX)*progress
                if progress>0 then e.facing=-1 end
            end
        end
    end
    if kind=="crew" then self.speechTime=(self.speechTime or 0)+dt end
    if self.time>=duration then
        self:stopNarration()
        self.index=self.index+1
        self.time=0
        self.voiceStarted=false
        if not self.scenes[self.index] then self:close() end
    end
end

function BlackArenaIntroPreview:drawFence()
    if not self.fence then return end
    spriteMode(CENTER)
    local y=self.height-INTRO_FENCE_TOP
    for left=0,self.width-1,300 do
        sprite(self.fence,left+150,y,300,450)
    end
    for slot,flag in ipairs(self.flags or {}) do
        local x=self.width*.5+(slot-(#self.flags+1)*.5)*(300+50)
        sprite(flag,x,y,300,450)
    end
end

function BlackArenaIntroPreview:fightFrame(key)
    if not key then return nil end
    if self.fightFrames[key]==nil then
        local ok,img=pcall(readImage,key)
        self.fightFrames[key]=(ok and img) or key
    end
    return self.fightFrames[key]
end

function BlackArenaIntroPreview:boloSpeaking()
    return self.time%.27<.15
end

function BlackArenaIntroPreview:drawFight(kind)
    local fight=self.fight
    pushMatrix()
    translate(fight.izi.x+fight.shakeX,fight.izi.y+fight.shakeY)
    scale(INTRO_ACTOR_ZOOM)
    translate(-fight.izi.x,-fight.izi.y)
    local getEnemyImage=fight.getEnemyImage
    local getIzzyImage=fight.getIzzyImage
    fight.getEnemyImage=function(scene,enemy,index)
        local key
        if kind=="fight" or (kind=="gangExit" and enemy.x>enemy.retreatX) then
            key=getEnemyImage(scene,enemy,index)
        elseif enemy.name=="BOLO" then
            key=kind=="bolo" and self:boloSpeaking() and enemy.talk or enemy.idle
        elseif kind=="bolo" and self.time<INTRO_BACKSTEP_SECONDS and enemy.walk and #enemy.walk>0 then
            local frames=enemy.walk
            local frame=#frames-math.floor(self.time/INTRO_BACKSTEP_SECONDS*#frames*2)%#frames
            key=frames[frame] or enemy.idle
        else
            key=enemy.idle
        end
        return self:fightFrame(key)
    end
    fight.getIzzyImage=function(scene) return self:fightFrame(getIzzyImage(scene)) end
    if fight.iziUnconscious then
        self:drawSmallBloodStain(fight.izi.x,fight.izi.y+185/INTRO_ACTOR_ZOOM,
            245/INTRO_ACTOR_ZOOM,255*introClamp(fight.t/.45))
    end
    fight:drawUnitsSorted()
    fight:drawBloodBurst()
    if fight.storyBlood and fight.storyBlood.drawEffects then fight.storyBlood:drawEffects() end
    fight.getEnemyImage=getEnemyImage
    fight.getIzzyImage=getIzzyImage
    popMatrix()
end

function BlackArenaIntroPreview:drawActor(img,x,y,facing)
    if not img then return end
    local size=1.5*(UNIT_VISUAL_SCALE or 2.20)*INTRO_ACTOR_ZOOM
    pushMatrix()
    translate(x,y)
    scale(size*facing,size)
    sprite(img,0,img.height*.5)
    popMatrix()
end

function BlackArenaIntroPreview:drawCrew(exiting)
    local t=self.speechTime or 0
    local cycle=t%2.65
    local stride=cycle<.44 and cycle/.44
        or (cycle<1.22 and 1 or 1-introClamp((cycle-1.22)/.44))
    local izzyMoving=cycle<.44 or (cycle>=1.22 and cycle<1.66)
    local izzyX=765-(self.tier and 30 or 0)+stride*65
    if exiting then izzyX=izzyX+self.time*1100 end
    local izzyFrame=(exiting or izzyMoving) and introWalk(self.izzyWalk,exiting and self.time or t) or self.izzyStand
    self:drawActor(izzyFrame,izzyX,self.crewY+2,1)
    for _,unit in ipairs(self.crew) do
        local delay=self.tier and 0 or (unit.order%4)*.06
        local run=exiting and math.max(0,self.time-delay) or 0
        local idle=unit.idleFrames[math.floor((t+unit.idleOffset)/.28)%2+1] or unit.idle
        local image=run>0 and introWalk(unit.walk,run) or idle
        self:drawActor(image,unit.x+run*1100,unit.y,(run>0 or (self.tier and exiting)) and 1 or -1)
    end
end

function BlackArenaIntroPreview:drawReveal()
    for _,cue in ipairs(INTRO_REVEALS) do
        local t=self.time-cue[1]
        local unit=self.byName[cue[2]]
        if t>=0 and t<1.05 and unit then
            local size=(UNIT_VISUAL_SCALE or 2.20)*INTRO_ACTOR_ZOOM
            local height=(unit.idle and unit.idle.height or 120)*size*1.5
            local alpha=introClamp((1.05-t)/.48)*255
            rectMode(CENTER)
            for i=1,20 do
                local angle=i*2.39996
                local radius=size*(15+(i%6)*5+42*t)
                local x=unit.x+math.cos(angle)*radius
                local y=unit.y+height*.62+math.sin(angle)*radius*.5+size*34*t
                fill(255,155+(i%4)*30,45+(i%4)*32,alpha)
                local pixel=size*(2+i%4)
                rect(x,y,pixel,pixel)
            end
            font("VCROSDMono");fontSize(62);textMode(CENTER)
            local y=math.max(unit.y+height+36,self.height-INTRO_FENCE_TOP+250)+88*t
            fill(0,0,0,alpha)
            for _,offset in ipairs(INTRO_TEXT_OUTLINE) do
                text(unit.name,unit.x+offset[1],y+offset[2])
            end
            fill(255,224,90,alpha);text(unit.name,unit.x,y)
        end
    end
end

local function drawIntroCaption(caption,size,t,alpha,x,y,maxWidth,width,r,g,b)
    local fit=math.min(1,maxWidth/math.max(1,width))
    fontSize(size*fit*(1+.025*math.sin(t*5.2)))
    fill(0,0,0,alpha)
    for _,offset in ipairs(INTRO_TEXT_OUTLINE) do
        text(caption,x+offset[1],y+offset[2])
    end
    fill(r,g,b,alpha)
    text(caption,x,y)
end

function BlackArenaIntroPreview:captionCues(line)
    if self.portraitVoice then return self.portraitVoice.captions end
    return INTRO_CAPTIONS[line]
end

function BlackArenaIntroPreview:drawCaption(line,portrait)
    local t=self.time-(self:fadeIn(self.index) and .18 or 0)
    local duration=self:voiceDuration(line)
    if t<0 or t>=duration then return end
    local cues=self:captionCues(line)
    local index=#cues
    while t<cues[index][1] do index=index-1 end
    local start=cues[index][1]
    local finish=cues[index+1] and cues[index+1][1] or duration
    local caption=cues[index][2]
    local alpha=255*math.min(introClamp((t-start)/.18),introClamp((finish-t)/.18))

    font("VCROSDMono");textMode(CENTER);fontSize(103)
    local width=textSize(caption)
    local x,y,maxWidth=self.width*.5,self.height-250,self.width*.92
    if portrait then
        local box=self.portrait.textBox
        x=(box.left+box.right)*.5
        y=self.height-(box.top+box.bottom)*.5
        -- Keep the font large by letting the line start nearer the portrait.
        maxWidth=(self.width-x)*2-90
        local needed=math.min(width*1.025,self.width*.65)
        if needed>maxWidth then
            x=self.width-45-needed*.5
            maxWidth=needed
        end
    end
    drawIntroCaption(caption,103,t,alpha,x,y,maxWidth,width*1.025,255,255,255)
end

function BlackArenaIntroPreview:drawSmallBloodStain(x,y,width,alpha)
    local image=self.smallBloodStain
    if not image then return end
    local w,h=spriteSize(image)
    if not w or w<=0 or not h then return end
    pushStyle()
    spriteMode(CENTER)
    tint(255,alpha or 255)
    sprite(image,x,y,width,width*h/w)
    popStyle()
end

function BlackArenaIntroPreview:drawFinale(kind)
    local y=self.crewY+2
    local boloX=self.width*.5+100
    local angelaX=self.width*.66+100
    self:drawSmallBloodStain(boloX-40,y-24+125,245)
    for _,unit in ipairs(self.crew) do
        local frame=math.floor((self.elapsed+unit.idleOffset)/.28)%2+1
        self:drawActor(unit.idleFrames[frame] or unit.idle,unit.x,unit.y,1)
    end
    local stepTime=kind=="finale" and (self.time-.18-FINALE_STEP_AT) or FINALE_STEP_SECONDS
    local step=introClamp(stepTime/FINALE_STEP_SECONDS)
    local idle=self.finaleIzzyIdle[math.floor(self.elapsed/.28)%2+1] or self.finaleIzzyIdle[1]
    local moving=step>0 and step<1
    local izzy=moving and introWalk(self.izzyWalk,stepTime) or idle
    self:drawActor(izzy,990+step*30,y,1)
    if kind=="finale" then
        self:drawActor(self.boloDead,boloX,y-24,1)
        self:drawActor(self.angelaStand,angelaX,y,-1)
    elseif kind=="finaleExit" then
        local run=math.max(0,self.time-.35)
        self:drawActor(run>0 and introWalk(self.boloWalk,run) or self.boloStand,
            boloX+run*880,y,-1)
        self:drawActor(run>0 and introWalk(self.angelaWalk,run) or self.angelaStand,
            angelaX+run*880,y,1)
    end
end

-- TLO FILMIKOW = tlo MAIN MENU (czern + ruchome ciemne piksele).
-- Rysowane zaraz po background(0), czyli POD wszystkimi grafikami sceny.
local function drawStoryBackground(scene)
    if not MainMenu or not MainMenu.createBackgroundPixels or not MainMenu.drawBackgroundPixels then return end
    if not scene.backgroundPixels then scene.backgroundPixels=MainMenu.createBackgroundPixels() end
    MainMenu.drawBackgroundPixels(scene)
end

-- Atmosfera nad scena: juz tylko deszcz (piksele sa w drawStoryBackground).
local function drawStoryAtmosphere(scene,withRain)
    if withRain and RainLayer then
        if not scene.storyRain then scene.storyRain=RainLayer() end
        local time=ElapsedTime or scene.elapsed
        local previous=scene.storyRainTime or time
        scene.storyRainTime=time
        scene.storyRain:update(math.max(0,math.min(time-previous,.12)))
        scene.storyRain:draw()
    end
end

function BlackArenaIntroPreview:draw()
    background(0)
    if self.closed then return end
    local scene=self.scenes[self.index]
    local kind,line=scene[1],scene[2]
    pushStyle()
    noSmooth();noStroke();noTint();spriteMode(CENTER)
    if kind=="finaleTitle" then
        font("VCROSDMono");fontSize(100);textMode(CENTER);fill(255)
        text("HOOLIGAN NUMER JEDEN",self.width*.5,self.height*.55)
    elseif kind=="portrait" then
        local narrator=self.portrait
        local frames=narrator.frames
        local speaking=self.time>=.18 and self.time<self:voiceDuration(line)+.18
        local pose=speaking and narrator.sequence[math.floor(self.time/.12)%#narrator.sequence+1] or 2
        local picture=frames[pose] or frames[2] or frames[1] or frames[3]
        local p=narrator.portrait
        if picture then sprite(picture,p.x,self.height-p.y,p.w,p.h) end
    else
        if self.storyPixels then drawStoryBackground(self) end
        self:drawFence()
        if self.rain then
            pushStyle();self.rain:draw();popStyle()
        end
        if kind=="crew" or kind=="crewExit" then self:drawCrew(kind=="crewExit")
        elseif self.tier==4 then self:drawFinale(kind)
        else self:drawFight(kind) end
    end
    if line then self:drawCaption(line,kind=="portrait") end
    if line==6 then self:drawReveal() end
    local duration=line and self:voiceDuration(line)+(self:fadeIn(self.index) and .18 or 0) or scene[3]
    local fade=self:fadeIn(self.index) and (1-introClamp(self.time/INTRO_FADE)) or 0
    if self:fadeOut(self.index) then
        fade=math.max(fade,introClamp((self.time-duration)/INTRO_FADE))
    end
    rectMode(CORNER);fill(0,0,0,255*fade);rect(0,0,self.width,self.height)
    local diagnostic=line and self.diagnostics[self:voiceName(line)]
    if not self.fence and kind~="portrait" and kind~="finaleTitle" then diagnostic="BRAK PNG: siatka_podklad" end
    if diagnostic then
        fontSize(26);textMode(CENTER);fill(255,100,100)
        text(diagnostic,self.width*.5,25)
    end
    popStyle()
    local en=Localization and Localization.currentLanguage=="EN"
    local continue=self.campaign or self.continueLabel or kind=="finaleWait"
    CutsceneSkip:draw(self.elapsed,en,self:backBounds(),
        continue and (en and "CONTINUE" or "DALEJ") or (en and "BACK" or "WROC"))
end

-- Przycisk zawsze na srodku, jak w pozostalych filmikach
-- (wczesniej scena bojki z Bolo miala go po lewej stronie).
function BlackArenaIntroPreview:backBounds()
    return CutsceneSkip:bounds()
end

function BlackArenaIntroPreview:touched(t)
    if CutsceneSkip:hit(t,self.elapsed,self:backBounds()) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        if not self.campaign and self.scenes[self.index][1]=="finaleWait" then
            self.index=self.index+1
            self.time=0
        else
            self:close()
        end
    end
    return true
end


-- Reuse the original animated logo and KONIEC button after Izzy's farewell.
CampaignEndingLogo=class()
function CampaignEndingLogo:init(onFinished)
    self.onFinished=onFinished
    self.scene=5
    self.dialogs={{"END"}}
    self.step=1
    self.stepT=0
    self.fontName="VCROSDMono"
    self.logoImage,self.logoWidth,self.logoHeight=GameTitleLogo.load()
end
function CampaignEndingLogo:update(dt)
    self.stepT=self.stepT+math.max(0,dt or 0)
end
function CampaignEndingLogo:draw()
    background(0)
    StoryChapterPreview.drawEnd(self)
end
function CampaignEndingLogo:touched(t)
    local w,h=GAME_W or 2560,GAME_H or 1440
    if self.onFinished and t and t.state==BEGAN and self.stepT>=2
        and math.abs(t.x-w*.5)<=300 and math.abs(t.y-(h*.29-150))<=85 then
        local done=self.onFinished
        self.onFinished=nil
        done()
    end
    return true
end


HeroUnlockFilm=class()
HeroUnlockFilm.choices={
    {id="alberto",name="ALBERCIK",prefix="alberto",voice="Easy_Voice_12_Albercik",duration=5.328980,
        captions={{0,"ALBERCIK!"},{1.10,"SZYBKI I ZWINNY BOKSER."},
            {3.11,"KOMBINACJA CIOSOW"},{4.19,"I SZYBKOSC!"}},
        uk={voice="Easy_Alfie_UK",duration=5.407346939,captions={
            {0.125,"ALFIE! TOON ARMY LAD."},
            {2.097,"QUICK FEET, QUICKER HANDS."},{3.997,"WATCH THAT ONE-TWO!"}
        }}},
    {id="franco",name="FRANCO",prefix="franco",voice="Easy_Voice_13_Franco",duration=7.627755,
        captions={{0,"FRANKO!"},{.90,"RZUCA GRUBYMI BERTAMI!"},
            {2.85,"RANI WSZYSTKICH"},{3.70,"W OKOLICY WYBUCHU"},
            {4.98,"I DO TEGO BRONI SIE"},{6.25,"W WALCE WRECZ!"}},
        uk={voice="Easy_Franco_UK",duration=6.191020408,captions={
            {0.068,"FRANCO!"},{0.929,"BLACK CATS THROUGH AND THROUGH."},
            {2.921,"WHEN HIS FIREWORKS GO OFF,"},{4.412,"THE WHOLE LOT FEEL IT!"}
        }}},
    {id="szajba",name="BONIEK",prefix="szajba",voice="Easy_Voice_14_Boniek",duration=9.639184,
        captions={{0,"BONIEK!"},{1.01,"WIELKI I OWLOSIONY"},
            {2.44,"JAK WIELKA STOPA."},{4.12,"TO KOLEJNY TANK,"},
            {5.20,"DOBRY NA PRZEBITKI"},{6.23,"PRZEZ BARYKADY."},
            {7.47,"POTRAFI OBALAC PRZECIWNIKA!"}},
        uk={voice="Easy_Big_Ben_UK",duration=6.426122449,captions={
            {0,"BIG BEN!"},{1.178,"GOONER SINCE HE WAS A KID."},
            {2.961,"HELMET ON, BARRICADES GONE!"},{5.138,"C'MON BENNY!"}
        }}},
    {id="anna",name="ANNA",prefix="anna",voice="Easy_Voice_15_Anna",duration=6.608980,
        captions={{0,"JEST I ANNA!"},{1.35,"NASZ DRUGI SUPPORT!"},
            {2.91,"ROZDAJE ROZNE DODATKI"},{4.12,"W CZASIE GRY,"},
            {4.92,"ROZWINIE NASZA EKIPE!"}},
        uk={voice="Easy_Anna_UK",duration=6.112653061,captions={
            {0.058,"HERE'S ANNA!"},{1.130,"AN EAGLES FAN FROM SOUTH LONDON."},
            {3.421,"HER TONICS KEEP US"},{4.537,"GOING WHEN WE'RE KNACKERED!"}
        }}},
    {id="krakowiak",name="MACZETA",prefix="krak",voice="Easy_Voice_16_Maczeta",duration=7.392653,
        captions={{0,"KOLEJNY BLEED W EKIPIE."},{1.92,"MACZETA"},
            {2.42,"TO WLASNIE MACZETA"},{3.55,"W RECE I KRWAWIENIE"},
            {4.96,"PO CIOSIE."},{5.79,"DOBRY NA ETHANA!"}},
        uk={voice="Easy_Machete_UK",duration=7.079183673,captions={
            {0.076,"HERE'S MACHETE!"},{1.313,"A RED FOR LIFE."},
            {2.703,"YOU'LL NEVER WALK ALONE."},{4.478,"HE'S RIGHT BEHIND YOU,"},
            {5.755,"MACHETE AND ALL!"}
        }}}
}

local HERO_FILM_TITLE_SECONDS=2
local HERO_FILM_ENTRANCE_SECONDS=2.586
local HERO_FILM_INTRO_VOICE="Easy_Voice_17_NewHero"

function HeroUnlockFilm.find(heroId)
    for _,film in ipairs(HeroUnlockFilm.choices) do
        if film.id==heroId then return film end
    end
end

function HeroUnlockFilm:init(heroId,onContinue)
    self.isHeroUnlockFilm=true
    self.film=assert(HeroUnlockFilm.find(heroId))
    self.english=Localization and Localization.currentLanguage=="EN"
    self.bio=(self.english and self.film.uk) or self.film
    self.welcomeVoice=self.english and "Easy_Nowy_Hero_UK" or HERO_FILM_INTRO_VOICE
    self.onContinue=onContinue
    self.stage=BlackArenaIntroPreview(nil,4,nil,{welcomeHero=heroId})
    self.elapsed=0
    self.idle={introImage(self.film.prefix.."_idle_01"),introImage(self.film.prefix.."_idle_02")}
    self.walk={}
    for i=1,4 do
        local frame=introImage(string.format("%s_walk_%02d",self.film.prefix,i))
        if frame then self.walk[#self.walk+1]=frame end
    end
end

function HeroUnlockFilm:update(dt)
    if self.finished then return end
    dt=math.max(0,dt or 0)
    self.elapsed=self.elapsed+dt
    local start=HERO_FILM_TITLE_SECONDS
    local arrived=start+HERO_FILM_ENTRANCE_SECONDS
    if self.elapsed>=start and not self.welcomeStarted then
        self.welcomeStarted=true
        self.stage:playNamedVoice(self.welcomeVoice)
    end
    if self.elapsed>=arrived and not self.bioStarted then
        self.bioStarted=true
        self.stage:stopNarration()
        self.stage:playNamedVoice(self.bio.voice)
    end
    if self.elapsed>=arrived+self.bio.duration and not self.ready then
        self.ready=true
        self.stage:stopNarration()
    end
    if self.stage.rain then self.stage.rain:update(dt) end
end

function HeroUnlockFilm:draw()
    background(0)
    local stage=self.stage
    local entering=self.elapsed-HERO_FILM_TITLE_SECONDS
    local bioTime=entering-HERO_FILM_ENTRANCE_SECONDS
    local x,y=stage.width*.5,stage.crewY+2
    pushStyle()
    noSmooth();noTint();noStroke();spriteMode(CENTER)
    stage:drawFence()
    if stage.rain then pushStyle();stage.rain:draw();popStyle() end
    for _,unit in ipairs(stage.crew) do
        local frame=math.floor((self.elapsed+unit.idleOffset)/.28)%2+1
        stage:drawActor(unit.idleFrames[frame] or unit.idle,unit.x,unit.y,1)
    end
    local idle=math.floor(self.elapsed/.28)%2+1
    stage:drawActor(stage.finaleIzzyIdle[idle] or stage.finaleIzzyIdle[1],990,y,1)
    if entering>=0 then
        local progress=introClamp(entering/HERO_FILM_ENTRANCE_SECONDS)
        local heroX=x+(stage.width+260-x)*(1-progress)
        local pose=progress<1 and introWalk(self.walk,entering) or self.idle[idle] or self.idle[1]
        stage:drawActor(pose,heroX,y,-1)
    end
    local title=self.elapsed<1 and "ACHIEVEMENT"
        or (self.english and "HERO UNLOCKED" or "ODKRYTY HERO")
    local caption,size=title,190
    if entering>=0 then
        caption=self.english and "WE'VE GOT A NEW FACE IN THE CREW!"
            or "MAMY NOWEGO CHULIGANA W EKIPIE!"
        size=103
        if bioTime>=0 then
            caption=nil
            if not self.ready then
                for _,cue in ipairs(self.bio.captions) do
                    if bioTime>=cue[1] then caption=cue[2] else break end
                end
            end
        end
    end
    font("VCROSDMono");textMode(CENTER)
    if caption then
        fontSize(size)
        local width=textSize(caption)
        drawIntroCaption(caption,size,self.elapsed,255,x,stage.height-250,stage.width*.92,
            width,255,255,255)
    end
    local activeVoice=self.bioStarted and self.bio.voice or self.welcomeVoice
    local diagnostic=stage.diagnostics[activeVoice]
    if diagnostic then fontSize(26);fill(255,100,100);text(diagnostic,x,25) end
    popStyle()
    if self.ready then
        CutsceneSkip:draw(self.elapsed,self.english,nil,self.english and "CONTINUE" or "DALEJ")
    end
end

function HeroUnlockFilm:touched(touch)
    if not self.finished and self.ready and CutsceneSkip:hit(touch,self.elapsed) then
        self.finished=true
        if gameAudioMenuClick then gameAudioMenuClick() end
        if self.onContinue then self.onContinue() end
    end
    return true
end

-- Shared animation for the title screen and the loading preview.
BoxingLoadingPreview = class()

-- Coordinates in the original artwork, measured from its upper left.
local BOXING_BAG_PIVOT = {x=62,y=0}
local BOXING_STANCE = {x=34.6,y=62}
local BOXING_PUNCH_DURATION = .28
local BOXING_IMPACT = .085
local BOXING_STEP = 12
local BOXING_RUN_DISTANCE = 100
local BOXING_ARC_DEPTH = 26

local function boxingFrames(prefix,limit)
    local frames={}
    for i=1,limit do
        local frame=introImage(string.format("%s_%02d",prefix,i))
        if frame then frames[#frames+1]=frame end
    end
    return frames
end

-- Ignore transparent padding below Izzy's feet when laying out the caption.
local function boxingVisibleBottom(frame)
    if not frame or not frame.get then return nil end
    for y=1,frame.height do
        for x=1,frame.width do
            local _,_,_,alpha=frame:get(x,y)
            if alpha>0 then return y-1-frame.height*.5 end
        end
    end
end

local boxingArt
local function loadBoxingArt()
    if boxingArt then return boxingArt end
    local art={
        bag=introImage("worek"),
        backFrame=introImage("izzy_back"),
        walk=boxingFrames("izzy_walk",4),
        idle=boxingFrames("izzy_idle",2),
        punch=boxingFrames("izzy_punch",8)
    }
    art.stand=art.idle[1] or introImage("izzy_stand_01")
    local lowestFoot=boxingVisibleBottom(art.backFrame)
    for _,frame in ipairs(art.walk) do
        local bottom=boxingVisibleBottom(frame)
        if bottom and (not lowestFoot or bottom<lowestFoot) then lowestFoot=bottom end
    end
    art.lowestStep=(lowestFoot or -10)-BOXING_ARC_DEPTH
    if art.bag and art.backFrame and #art.punch>0 then boxingArt=art end
    return art
end

function BoxingLoadingPreview:init(onBack,silent)
    self.onBack=onBack
    self.silent=silent
    self.elapsed=0
    self.hitAge=math.huge
    self.hitCount=0
    for key,value in pairs(loadBoxingArt()) do self[key]=value end
    self.stanceY=(self.bag and self.bag.height*.5 or 62)-BOXING_STANCE.y
    self.zoom=1.5*(UNIT_VISUAL_SCALE or 2.20)*INTRO_ACTOR_ZOOM
    if not silent then self.logo=GameTitleLogo.image() end

    self:queueSide(1,true)

    local missing={}
    if not self.bag then missing[#missing+1]="worek.png" end
    if not self.backFrame then missing[#missing+1]="izzy_back.png" end
    if not silent and not self.logo then missing[#missing+1]="wmap_logo / logo_gry_uk" end
    if #self.punch==0 then missing[#missing+1]="izzy_punch_01" end
    if #missing>0 then self.missing=table.concat(missing," / ") end
end

function BoxingLoadingPreview:queueSide(facing,entering)
    local stance=-(BOXING_BAG_PIVOT.x-BOXING_STANCE.x)*facing
    local rest=stance-BOXING_STEP*facing
    local from=entering and rest-BOXING_RUN_DISTANCE*facing or rest
    local phases={
        {kind=entering and "run" or "step",duration=entering and .85 or .24,
            from=from,to=stance,facing=facing}
    }

    local seriesCount=math.random(2,3)
    for series=1,seriesCount do
        if series>1 then
            phases[#phases+1]={kind="wait",duration=.34,x=rest,facing=facing}
            phases[#phases+1]={kind="step",duration=.24,from=rest,to=stance,facing=facing}
        end
        local punches=series==1 and 2 or 3
        phases[#phases+1]={kind="punch",duration=punches*BOXING_PUNCH_DURATION,x=stance,facing=facing}
        phases[#phases+1]={kind="step",duration=.28,from=stance,to=rest,facing=facing}
    end
    phases[#phases+1]={kind="arc",duration=1.36,from=rest,to=-rest,facing=facing}
    self.phases=phases
    self.phaseIndex=1
    self.phaseTime=0
end

local boxingBagHits = {
    "Fight_karate_bag_one_#3-1795718649785.wav",
    "Fight_punching_bag_h_#3-1795718602587.wav",
}

function BoxingLoadingPreview:impact(facing)
    if not self.bag or #self.punch==0 then return end
    self.hitAge=0
    self.hitFacing=facing
    self.hitCount=self.hitCount+1
    if self.silent then return end
    if not sound or not asset or (isGameAudioEnabled and not isGameAudioEnabled()) then return end
    local index=(self.hitCount-1)%#boxingBagHits+1
    local ok,clip=pcall(function() return asset .. boxingBagHits[index] end)
    if ok and clip then
        sound(clip,getGameSfxVolume and getGameSfxVolume() or 1,1,0,false)
    end
end

function BoxingLoadingPreview:update(dt)
    dt=math.max(0,math.min(dt or 0,.12))
    self.elapsed=self.elapsed+dt
    while dt>0 do
        local phase=self.phases[self.phaseIndex]
        local previous=self.phaseTime
        local remaining=phase.duration-previous
        local step=math.min(dt,remaining)
        local current=previous+step
        self.hitAge=self.hitAge+step
        if phase.kind=="punch" then
            local lastHit=math.floor((current-BOXING_IMPACT)/BOXING_PUNCH_DURATION)
            local hitAt=lastHit*BOXING_PUNCH_DURATION+BOXING_IMPACT
            if lastHit>=0 and previous<hitAt and hitAt<=current then
                self:impact(phase.facing)
                self.hitAge=self.hitAge+current-hitAt
            end
        end
        dt=dt-step
        if step>=remaining then
            self.phaseIndex=self.phaseIndex+1
            self.phaseTime=0
            if self.phaseIndex>#self.phases then self:queueSide(-phase.facing,false) end
        else
            self.phaseTime=current
        end
    end
end

function BoxingLoadingPreview:pose()
    local phase=self.phases[self.phaseIndex]
    local t=self.phaseTime
    local progress=introClamp(t/phase.duration)
    local idle=introWalk(self.idle,self.elapsed*.42) or self.stand
    local frame=idle
    local facing=phase.facing
    local x=phase.x or (phase.from+(phase.to-phase.from)*progress)
    local y=0
    if phase.kind=="punch" and #self.punch>0 then
        local beat=t%BOXING_PUNCH_DURATION
        if beat<BOXING_IMPACT and #self.punch>1 then
            frame=self.punch[1]
        elseif beat>=BOXING_IMPACT and beat<.205 then
            local first=#self.punch>1 and 2 or 1
            local spread=#self.punch-first+1
            local index=first+math.floor((beat-BOXING_IMPACT)/(.205-BOXING_IMPACT)*spread)
            frame=self.punch[math.min(index,#self.punch)]
        end
    elseif phase.kind=="arc" then
        x=phase.from*math.cos(math.pi*progress)
        y=-BOXING_ARC_DEPTH*math.sin(math.pi*progress)
        frame=introWalk(self.walk,t) or idle
        if progress>=.40 and progress<=.60 and self.backFrame then
            frame=self.backFrame
            facing=1
        elseif progress>.50 then
            facing=-facing
        end
    elseif phase.from then
        local pace=phase.kind=="run" and 1.65 or 1
        local walkTime=t*pace
        if (phase.to-phase.from)*facing<0 then walkTime=(phase.duration-t)*pace end
        frame=introWalk(self.walk,walkTime) or idle
    end
    return frame,x,y,facing
end

function BoxingLoadingPreview:drawScene(x,y,z)
    local image,offsetX,offsetY,facing=self:pose()
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    if self.bag then
        local bag=self.bag
        local angle=0
        if self.hitAge<.8 then
            angle=self.hitFacing*8*math.sin(self.hitAge*13)*math.exp(-self.hitAge*5)
        end
        pushMatrix()
        translate(x,y+(bag.height*.5-BOXING_BAG_PIVOT.y)*z)
        rotate(angle)
        sprite(bag,(bag.width*.5-BOXING_BAG_PIVOT.x)*z,
            (BOXING_BAG_PIVOT.y-bag.height*.5)*z,bag.width*z,bag.height*z)
        popMatrix()
    end
    if image then
        pushMatrix()
        translate(x+offsetX*z,y+(self.stanceY+offsetY)*z)
        scale(facing*z,z)
        sprite(image,0,0)
        popMatrix()
    end
    if self.hitAge<.115 then
        local fade=1-self.hitAge/.115
        local side=self.hitFacing
        noStroke()
        rectMode(CENTER)
        fill(250,225,166,245*fade)
        for i=-1,1 do
            rect(x-side*(8+math.abs(i)*2+5*(1-fade))*z,
                y+(7+i*(4+5*(1-fade)))*z,2*z,2*z)
        end
    end
    popStyle()
end

function BoxingLoadingPreview:fitTitleScene(x,bottom,top,right)
    local halfW,halfH=62,62
    local function include(frame)
        if frame then
            halfW=math.max(halfW,frame.width*.5)
            halfH=math.max(halfH,frame.height*.5)
        end
    end
    include(self.stand)
    include(self.backFrame)
    for _,frames in ipairs({self.walk,self.idle,self.punch}) do
        for _,frame in ipairs(frames) do include(frame) end
    end
    local reach=BOXING_BAG_PIVOT.x-BOXING_STANCE.x+BOXING_STEP+halfW
    local bagHalfHeight=self.bag and self.bag.height*.5+5 or 0
    local upper=math.max(halfH+self.stanceY,bagHalfHeight)
    local lower=math.max(halfH+BOXING_ARC_DEPTH-self.stanceY,bagHalfHeight)
    local zoom=math.min(self.zoom,(top-bottom)/(upper+lower),
        (x-35)/(reach+BOXING_RUN_DISTANCE),(right-x)/reach)
    return bottom+(top-bottom+(lower-upper)*zoom)*.5,zoom
end

function BoxingLoadingPreview:draw()
    background(0)
    local w,h=GAME_W or 2560,GAME_H or 1440
    -- Ekran LOADING: Izzy + worek 30 px nizej (bylo h*.5-50) i 10% wieksi.
    -- Animacja w menu glownym i w filmikach ma wlasny uklad - bez zmian.
    local x,y=w*.5,h*.5-50-30
    local z=self.zoom*1.10

    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    if self.logo then
        local logo=self.logo
        local fit=math.min(w*.40/logo.width,h*.21/logo.height)
        local size=fit*1.10*(1+.025*math.sin(self.elapsed*3))
        sprite(logo,x,h*.825,logo.width*size,logo.height*size)
    end
    popStyle()

    self:drawScene(x,y,z)

    pushStyle()
    local pulse=(1+math.sin(self.elapsed*4))/2
    font("VCROSDMono")
    fontSize(90+9.6*(pulse-.5))
    textMode(CENTER)
    fill(255,180+75*pulse)
    local lowestStepY=y+(self.stanceY+self.lowestStep)*z
    local loadingY=math.min(lowestStepY-60,math.max(lowestStepY*.5,h*.185))
    text(self.loadingText or "LOADING...",x,loadingY)
    if self.missing then
        fontSize(28)
        fill(255,140,115)
        text("BRAK ASSETOW: "..self.missing,x,h*.08)
    end
    popStyle()
    if self.hideBackButton then return end
    local en=Localization and Localization.currentLanguage=="EN"
    CutsceneSkip:draw(self.elapsed,en,{x=x,y=76,w=300,h=66},en and "BACK" or "WROC")
end

function BoxingLoadingPreview:touched(touch)
    if CutsceneSkip:hit(touch,self.elapsed,{x=(GAME_W or 2560)*.5,y=76,w=300,h=66}) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self.onBack()
    end
    return true
end

-- EKRAN LADOWANIA PRZY STARCIE GRY (Main.lua: setup)
-- Ten sam ekran co TEST LADOWANIA, ale bez przycisku WROC i z napisem PL/EN.
-- Kroki startu wykonuje po jednym na klatke (pierwsza klatka tylko rysuje),
-- konczy sie po wszystkich krokach, ale nie wczesniej niz minDuration,
-- a na koniec plynnie wygasza ekran do czerni.
StartupLoadingScreen = class(BoxingLoadingPreview)
function StartupLoadingScreen:init(steps,onDone)
    BoxingLoadingPreview.init(self,nil,false)
    self.steps=steps or {}
    self.stepIndex=0
    self.onDone=onDone
    self.minDuration=1.5
    self.fadeDuration=.35
    self.fadeTime=nil
    self.framesDrawn=0
    self.hideBackButton=true
    local en=Localization and Localization.currentLanguage=="EN"
    self.loadingText=en and "LOADING..." or "LADOWANIE..."
end
function StartupLoadingScreen:update(dt)
    -- Ciezkie kroki daja dlugie klatki; animacja dostaje najwyzej 1/20 s.
    BoxingLoadingPreview.update(self,math.min(dt or 0,.05))
    if self.framesDrawn<1 then return end
    if self.stepIndex<#self.steps then
        self.stepIndex=self.stepIndex+1
        self.steps[self.stepIndex]()
        return
    end
    if not self.fadeTime then
        if self.elapsed>=self.minDuration then self.fadeTime=0 end
        return
    end
    self.fadeTime=self.fadeTime+math.min(dt or 0,.05)
    if self.fadeTime>=self.fadeDuration and self.onDone then
        local done=self.onDone
        self.onDone=nil
        done()
    end
end
function StartupLoadingScreen:draw()
    BoxingLoadingPreview.draw(self)
    self.framesDrawn=self.framesDrawn+1
    if self.fadeTime then
        pushStyle();noStroke();rectMode(CORNER)
        fill(0,0,0,255*introClamp(self.fadeTime/self.fadeDuration))
        rect(0,0,GAME_W or 2560,GAME_H or 1440)
        popStyle()
    end
end
function StartupLoadingScreen:touched(touch)
    return true
end

-- Scene 01 uses the title scene's boxing poses, impacts and character scale.
FirstMeetingPreview = class(BoxingLoadingPreview)

local MEETING_ENTRY_SECONDS = 1.8
local MEETING_STEP_DELAY = .18
local MEETING_STEP_SECONDS = .38
local MEETING_STEP_DISTANCE = 12
local MEETING_VOICES = {
    {name="01_Angela_01", seconds=5.328980, angela=true, captions={
        {0,"NO CZESC, SILACZU!"},
        {1.74,"ALE TY MASZ MIESNIE!"},
        {3.82,"JESTEM ANDRZELIKA!"}
    }},
    {name="01_Izzy_01", seconds=4.911020, captions={
        {0,"EEEE, NO HEJKA, JESTEM RYSIEK..."},
        {3.31,"ALE MOWIA NA MNIE IZZY!"}
    }},
    {name="01_Angela_02", seconds=6.034286, angela=true, captions={
        {0,"NO TO CHODZ, TY ROCKY BALBOA, GRRR!"},
        {3.75,"POSTAWISZ MI MACZIATTO, HIHI!"}
    }},
    {name="01_Izzy_02", seconds=2.037551, captions={
        {0,"POSTAWIE... CO?"}
    }}
}

local MEETING_VOICES_UK = {
    {name="01_Angela_01_UK",seconds=4.048979592,angela=true,captions={
        {0,"HEY, MUSCLES!"},
        {1.369,"LOOK AT THOSE ARMS!"},
        {3.2,"I'M ANGELA."}
    }},
    {name="01_Izzy_01_UK",seconds=4.675918367,captions={
        {0,"ER... HI. I'M RICKY..."},
        {2.777,"BUT EVERYONE CALLS ME IZZY."}
    }},
    {name="01_Angela_02_UK",seconds=7.000816327,angela=true,captions={
        {0,"COME ON THEN, ROCKY BALBOA."},
        {3.376,"GRRR!"},
        {4.535,"YOU CAN BUY ME A MACCHIATO."},
        {6.138,"HEHE!"}
    }},
    {name="01_Izzy_02_UK",seconds=2.037551020,captions={
        {0,"BUY YOU A... WHAT?"}
    }}
}

function FirstMeetingPreview:init(onBack)
    local en=Localization and Localization.currentLanguage=="EN"
    self.voices=en and MEETING_VOICES_UK or MEETING_VOICES
    BoxingLoadingPreview.init(self,onBack,true)
    self.silent=false
    self.phaseIndex=2 -- Start at the bag, on the first punching phase.
    self.width=GAME_W or 2560
    self.height=GAME_H or 1440
    self.bagX=self.width*.5
    -- Anchor Izzy's idle image exactly as in HeroUnlockFilm:draw().
    local izzyCenterY=INTRO_CREW_Y+2+(self.stand and self.stand.height*.5 or 0)*self.zoom
    self.bagY=izzyCenterY-self.stanceY*self.zoom
    self.fence=introImage("siatka_podklad")
    self.angelaIdle=introImage("anga_idle_01")
    self.angelaWalk=boxingFrames("anga_walk",4)
    self.angelaStartX=self.width+self.zoom*40
    self.angelaAtBagX=self.bagX+self.zoom*44
    self.angelaX=self.angelaStartX
    self.footY=izzyCenterY+(boxingVisibleBottom(self.stand) or 0)*self.zoom
    self.angelaY=self.footY-(boxingVisibleBottom(self.angelaIdle) or 0)*self.zoom
    self.shot="entry"
    self.shotTime=0
end

function FirstMeetingPreview:playLine(index)
    local line=self.voices[index]
    self.line=index
    self.shotTime=0
    if not isGameAudioEnabled or isGameAudioEnabled() then
        local ok,source=pcall(function()
            local clip
            if line.file then
                clip=asset .. line.file
            else
                clip=asset[line.name] or asset[line.name..".wav"]
            end
            if clip then return sound(clip,getGameSfxVolume and getGameSfxVolume() or 1) end
        end)
        if ok and source then
            self.voiceSource=source
        else
            self.missingVoice="BRAK WAV: "..(line.file or (line.name..".wav"))
        end
    end
end

function FirstMeetingPreview:stopVoice()
    if self.voiceSource then pcall(function() self.voiceSource:stop() end) end
    self.voiceSource=nil
end

function FirstMeetingPreview:close()
    if self.closed then return end
    self.closed=true
    self:stopVoice()
    if self.onBack then self.onBack() end
end

function FirstMeetingPreview:update(dt)
    dt=math.max(0,math.min(dt or 0,.12))
    self.shotTime=self.shotTime+dt
    if self.shot=="entry" then
        BoxingLoadingPreview.update(self,dt)
        local progress=introClamp(self.shotTime/MEETING_ENTRY_SECONDS)
        self.angelaX=self.angelaStartX+(self.angelaAtBagX-self.angelaStartX)*progress
        if progress>=1 then
            local _,offsetX,offsetY=BoxingLoadingPreview.pose(self)
            self.izzyStartX=self.bagX+offsetX*self.zoom
            self.izzyX=self.izzyStartX
            self.izzyY=offsetY
            self.shot="dialogue"
            self:playLine(1)
        end
        return
    end

    self.elapsed=self.elapsed+dt
    self.hitAge=self.hitAge+dt
    if self.shot=="dialogue" then
        if self.line==1 then
            local stepTime=self.shotTime-MEETING_STEP_DELAY
            local progress=introClamp(stepTime/MEETING_STEP_SECONDS)
            self.izzyX=self.izzyStartX+MEETING_STEP_DISTANCE*self.zoom*progress
        end
        if self.shotTime<self.voices[self.line].seconds then return end
        self:stopVoice()
        if self.line<3 then
            self:playLine(self.line+1)
        else
            self.shot="exit"
            self.shotTime=0
        end
    elseif self.shot=="exit" then
        local speed=self.width*.16
        self.angelaX=math.max(-self.width*.15,self.angelaX-speed*dt)
        if self.angelaX<self.izzyX-self.zoom*26 then
            self.izzyMoving=true
        end
        if self.izzyMoving then
            self.izzyX=math.max(-self.width*.15,self.izzyX-speed*dt)
        end
        if self.line==3 and self.izzyX<=self.width/3 then
            self:playLine(4)
        elseif self.line==4 and self.shotTime>=self.voices[4].seconds then
            self:stopVoice()
            self.shot="fade"
            self.shotTime=0
        end
    elseif self.shotTime>=INTRO_FADE+.15 then
        self:close()
    end
end

function FirstMeetingPreview:pose()
    if self.shot=="entry" then return BoxingLoadingPreview.pose(self) end
    local frame=introWalk(self.idle,self.elapsed*.42) or self.stand
    if self.izzyMoving then
        frame=introWalk(self.walk,self.elapsed) or frame
    elseif self.shot=="dialogue" and self.line==1 then
        local stepTime=self.shotTime-MEETING_STEP_DELAY
        if stepTime>=0 and stepTime<MEETING_STEP_SECONDS then
            frame=introWalk(self.walk,stepTime) or frame
        end
    end
    return frame,
        (self.izzyX-self.bagX)/self.zoom,self.izzyY or 0,self.izzyMoving and -1 or 1
end

function FirstMeetingPreview:drawCaption(x,y,maxWidth)
    local line=self.voices[self.line]
    local t=self.shotTime
    if not line or t>=line.seconds then return end

    local index=#line.captions
    while t<line.captions[index][1] do index=index-1 end
    local cue=line.captions[index]
    local nextCue=line.captions[index+1]
    local finish=nextCue and nextCue[1] or line.seconds
    local alpha=255*math.min(introClamp((t-cue[1])/.18),introClamp((finish-t)/.26))
    local caption=cue[2]

    font("VCROSDMono")
    textMode(CENTER)
    fontSize(103)
    local width=textSize(caption)
    local color=cue[3] or (line.angela and {255,140,207} or {255,255,255})
    drawIntroCaption(caption,103,self.elapsed,alpha,x or self.width*.5,y or self.height-250,
        maxWidth or self.width*.92,
        width,color[1],color[2],color[3])
end

function FirstMeetingPreview:draw()
    background(0)
    drawStoryBackground(self)
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    BlackArenaIntroPreview.drawFence(self)
    drawStoryAtmosphere(self)
    self:drawScene(self.bagX,self.bagY,self.zoom)

    local moving=self.shot=="entry" or self.shot=="exit" or self.shot=="fade"
    local angela=moving and introWalk(self.angelaWalk,self.elapsed*1.45) or self.angelaIdle
    if angela then
        pushMatrix()
        translate(self.angelaX,self.angelaY)
        scale(-self.zoom,self.zoom)
        sprite(angela,0,0)
        popMatrix()
    end
    if self.shot=="dialogue" or (self.shot=="exit" and self.line==4) then
        self:drawCaption()
    end
    if self.shot=="fade" then
        rectMode(CORNER)
        noStroke()
        fill(0,255*introClamp(self.shotTime/INTRO_FADE))
        rect(0,0,self.width,self.height)
    else
        local en=Localization and Localization.currentLanguage=="EN"
        CutsceneSkip:draw(self.elapsed,en,nil,en and "CONTINUE" or "DALEJ")
        local missing=self.missingVoice or self.missing
        if missing then
            fill(255,140,115)
            fontSize(28)
            text(missing,self.width*.5,self.height*.08)
        end
    end
    popStyle()
end

function FirstMeetingPreview:touched(touch)
    if CutsceneSkip:hit(touch,self.elapsed) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:close()
    end
    return true
end


ShoeShopPreview = class()
ShoeShopPreview.playLine=FirstMeetingPreview.playLine
ShoeShopPreview.stopVoice=FirstMeetingPreview.stopVoice
ShoeShopPreview.drawCaption=FirstMeetingPreview.drawCaption
ShoeShopPreview.close=FirstMeetingPreview.close

local SHOP_ANGELA_STEP_CUE = 6.43
local SHOP_ANGELA_STEP_SECONDS = .38
local SHOP_ANGELA_STEP_DISTANCE = 12
local SHOP_IZZY_STEP_CUES = {1.34,2.02}
local SHOP_IZZY_STEP_SECONDS = .34
local SHOP_DRESS_CUE = 2.97
local SHOP_SHOE_FADE = .55
local SHOP_VOICES = {
    {name="02_Angela_01",seconds=8.437551,angela=true,captions={
        {0,"LADNE TE BUTY, CO PYSIACZKU?"},
        {2.40,"SZKODA ZE ICH NIE KUPIE..."},
        {4.00,"BO NIE MAM TERAZ KASIORKI..."},
        {5.69,"NO POPATRZ, CHCESZ PIEKNA KOBIETE?"}
    }},
    {name="02_Izzy_01",seconds=2.925714,captions={
        {0,"NO KUMAM, BLIK CZY GOTOWKA?"}
    }},
    {name="02_Angela_02",seconds=4.989388,angela=true,captions={
        {0,"OJ NIE MUSIALES, DZIEKUJE!"},
        {2.16,"A WIESZ ZE..."},
        {SHOP_DRESS_CUE,"OBOK MAJA LADNE SUKIENKI!?"}
    }},
    {name="02_Izzy_02",seconds=3.082449,captions={
        {0,"CHCIALEM KUPIC KREATYNE, EHHH!"}
    }}
}

local SHOP_VOICES_UK = {
    {name="02_Angela_01_UK",seconds=6.269387755,angela=true,captions={
        {0,"NICE SHOES, AREN'T THEY, BABE?"},
        {2.135,"SHAME I'M SKINT."},
        {3.778,"YOU DO WANT ME LOOKING GORGEOUS,"},
        {5.38,"DON'T YOU?"}
    }},
    {name="02_Izzy_01_UK",seconds=3.395918367,captions={
        {0,"YEAH, I GET IT..."},
        {2.257,"CARD OR CASH?"}
    }},
    {name="02_Angela_02_UK",seconds=5.146122449,angela=true,captions={
        {0,"OH, YOU SHOULDN'T HAVE!"},
        {1.808,"THANKS! OOH..."},
        {2.835,"HAVE YOU SEEN THE DRESSES"},
        {4.25,"NEXT DOOR?"}
    }},
    {name="02_Izzy_02_UK",seconds=2.768979592,captions={
        {0,"I ONLY CAME OUT"},
        {1.28,"TO BUY CREATINE..."}
    }}
}

function ShoeShopPreview:init(onBack)
    self.onBack=onBack
    self.width=GAME_W or 2560
    self.height=GAME_H or 1440
    self.elapsed=0
    self.angelaStepOffset=0
    self.izzyStepOffset=0
    local en=Localization and Localization.currentLanguage=="EN"
    self.voices=en and SHOP_VOICES_UK or SHOP_VOICES
    self.angelaStepCue=en and 4.35 or SHOP_ANGELA_STEP_CUE
    self.dressCue=en and 2.835 or SHOP_DRESS_CUE
    self.shop=introImage("sklep_podklad")
    self.shoes=introImage("Buty") or introImage("buty")
    self.zoom=1.5*(UNIT_VISUAL_SCALE or 2.20)*INTRO_ACTOR_ZOOM
    local izzy=loadBoxingArt()
    self.izzyWalk=izzy.walk
    self.izzy=izzy.idle
    self.izzyStand=izzy.stand
    self.angela=boxingFrames("anga_idle",2)
    self.angelaWalk=boxingFrames("anga_walk",4)
    local izzyCenterY=INTRO_CREW_Y+2+(self.izzyStand and self.izzyStand.height*.5 or 0)*self.zoom
    local footY=izzyCenterY+(boxingVisibleBottom(self.izzyStand) or 0)*self.zoom
    self.izzyY=izzyCenterY
    self.angelaY=footY-(boxingVisibleBottom(self.angela[1]) or 0)*self.zoom
end

function ShoeShopPreview:update(dt)
    local step=math.max(0,math.min(dt or 0,.12))
    self.elapsed=self.elapsed+step
    if not self.line then
        if self.elapsed>=.25 then self:playLine(1) end
        return
    end
    self.shotTime=self.shotTime+step
    if self.line==1 then
        local progress=introClamp((self.shotTime-self.angelaStepCue)/SHOP_ANGELA_STEP_SECONDS)
        self.angelaStepOffset=SHOP_ANGELA_STEP_DISTANCE*self.zoom*progress
    elseif self.line==2 then
        local steps=0
        for _,cue in ipairs(SHOP_IZZY_STEP_CUES) do
            steps=steps+introClamp((self.shotTime-cue)/SHOP_IZZY_STEP_SECONDS)
        end
        self.izzyStepOffset=SHOP_ANGELA_STEP_DISTANCE*self.zoom*steps
    end
    if self.fading then
        if self.shotTime>=INTRO_FADE+.15 then self:close() end
    elseif self.shotTime>=self.voices[self.line].seconds then
        self:stopVoice()
        if self.line<#self.voices then
            self:playLine(self.line+1)
            if self.line==#self.voices then self.walkStartedAt=self.elapsed end
        else
            self.fading=true
            self.shotTime=0
        end
    end
end

function ShoeShopPreview:draw()
    background(0)
    drawStoryBackground(self)
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    local centerX=self.width*.5
    local separation=200
    if self.shop then
        sprite(self.shop,centerX,self.height-INTRO_FENCE_TOP,300,450)
    end
    drawStoryAtmosphere(self)

    local walking=self.walkStartedAt~=nil
    local walkTime=walking and self.elapsed-self.walkStartedAt or 0
    local distance=self.width*.09*walkTime
    local angela=introWalk(self.angela,self.elapsed*.42)
    local izzy=introWalk(self.izzy,self.elapsed*.42) or self.izzyStand
    if walking then
        angela=introWalk(self.angelaWalk,walkTime) or angela
        izzy=introWalk(self.izzyWalk,walkTime) or izzy
    elseif self.line==1 then
        local stepTime=self.shotTime-self.angelaStepCue
        if stepTime>=0 and stepTime<SHOP_ANGELA_STEP_SECONDS then
            angela=introWalk(self.angelaWalk,stepTime) or angela
        end
    elseif self.line==2 then
        for index,cue in ipairs(SHOP_IZZY_STEP_CUES) do
            local stepTime=self.shotTime-cue
            if stepTime>=0 and stepTime<SHOP_IZZY_STEP_SECONDS then
                izzy=introWalk(self.izzyWalk,stepTime*.6+(index-1)*.22) or izzy
            end
        end
    end
    local angelaX=centerX-separation+self.angelaStepOffset-distance
    if angela then
        pushMatrix()
        translate(angelaX,self.angelaY)
        scale(walking and -self.zoom or self.zoom,self.zoom)
        sprite(angela,0,0)
        popMatrix()
    end
    if izzy then
        pushMatrix()
        translate(centerX+separation-self.izzyStepOffset-distance,self.izzyY)
        scale(-self.zoom,self.zoom)
        sprite(izzy,0,0)
        popMatrix()
    end
    if angela and self.shoes and not walking then
        local opacity=1
        if self.line==3 then
            opacity=1-introClamp((self.shotTime-self.dressCue)/SHOP_SHOE_FADE)
        end
        if opacity>0 then
            local glow=50+20*math.sin(self.elapsed*4)
            local pulse=self.zoom*(1+.17*math.sin(self.elapsed*4))
            local width,height=self.shoes.width*pulse,self.shoes.height*pulse
            tint(255,158,222,glow*opacity)
            sprite(self.shoes,angelaX,self.angelaY,width+10,height+10)
            tint(255,255,255,255*opacity)
            sprite(self.shoes,angelaX,self.angelaY,width,height)
            noTint()
        end
    end

    if self.fading then
        rectMode(CORNER)
        noStroke()
        fill(0,255*introClamp(self.shotTime/INTRO_FADE))
        rect(0,0,self.width,self.height)
    else
        self:drawCaption()
        local en=Localization and Localization.currentLanguage=="EN"
        CutsceneSkip:draw(self.elapsed,en,nil,en and "CONTINUE" or "DALEJ")
        if self.missingVoice then
            fontSize(28)
            fill(255,140,115)
            text(self.missingVoice,centerX,self.height*.08)
        end
    end
    popStyle()
end

function ShoeShopPreview:touched(touch)
    if CutsceneSkip:hit(touch,self.elapsed) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:close()
    end
    return true
end


FenceConversationPreview = class()
FenceConversationPreview.playLine=FirstMeetingPreview.playLine
FenceConversationPreview.stopVoice=FirstMeetingPreview.stopVoice
FenceConversationPreview.drawCaption=FirstMeetingPreview.drawCaption
FenceConversationPreview.close=FirstMeetingPreview.close

local FENCE_ANGELA_STEP_CUE = 5.34
local FENCE_ANGELA_STEP_SECONDS = .22
local FENCE_ANGELA_STEP_INTERVAL = .28
local FENCE_ANGELA_STEP_DISTANCE = 34

local FENCE_ANGELA_REPLY = {
    name="03_Angela_01",seconds=6.191020,angela=true,captions={
        {0,"NIKT TY MOJ MISIU PYSIU!"},
        {2.32,"PYTAL O NUMER, ALE..."},
        {3.87,"GDZIE JA Z TAKIM MIERNOTA, HIHI!"}
    }
}
local FENCE_VOICES = {
    {name="03_Bolo_01",seconds=4.048980,captions={
        {0,"ANDRZELA, A TEN SZCZYL..."},
        {1.85,"CO CIE Z NIM WIDZIELI, TO KTO?"}
    }},
    FENCE_ANGELA_REPLY,
    {name="03_Izzy_01",seconds=3.787755,captions={
        {0,"SLUCHAJ... A TEN STERYDZIARZ Z GRUZJI,"},
        {2.86,"TO KTO?"}
    }},
    FENCE_ANGELA_REPLY
}

local FENCE_ANGELA_REPLY_UK = {name="03_Angela_01_UK",seconds=6.608979592,angela=true,captions={
        {0,"NO ONE, BABE."},
        {1.365,"HE ASKED FOR MY NUMBER,"},
        {2.681,"BUT... AS IF I'D GO"},
        {4.12,"FOR A LOSER LIKE THAT! HEHE!"}
    }}

local FENCE_VOICES_UK = {
    {name="03_Bolo_01_UK",seconds=3.082448980,captions={
        {0,"ANGELA..."},
        {0.895,"WHO'S THAT LITTLE TOSSER"},
        {2.06,"YOU WERE SEEN WITH?"}
    }},
    FENCE_ANGELA_REPLY_UK,
    {name="03_Izzy_01_UK",seconds=5.067755102,captions={
        {0,"SWEETHEART, LISTEN..."},
        {1.998,"WHO'S THAT GYPSY BLOKE"},
        {3.2,"WHO LOOKS LIKE"},
        {3.96,"HE'S ON STEROIDS?"}
    }},
    FENCE_ANGELA_REPLY_UK
}

function FenceConversationPreview:init(onBack)
    self.onBack=onBack
    self.width=GAME_W or 2560
    self.height=GAME_H or 1440
    self.elapsed=0
    self.shotTime=0
    self.phase="opening"
    local en=Localization and Localization.currentLanguage=="EN"
    self.voices=en and FENCE_VOICES_UK or FENCE_VOICES
    self.angelaStepCue=en and 5.71 or FENCE_ANGELA_STEP_CUE
    self.fence=introImage("siatka_podklad")
    self.angela=boxingFrames("anga_idle",2)
    self.angelaWalk=boxingFrames("anga_walk",4)
    self.angelaOffset=0
    self.bolo=boxingFrames("bolo_idle",2)
    self.boloTalk=introImage("bolo_talk_01")
    self.izzy=loadBoxingArt()
end

function FenceConversationPreview:update(dt)
    local step=math.max(0,math.min(dt or 0,.12))
    self.elapsed=self.elapsed+step
    self.shotTime=self.shotTime+step
    if self.phase=="dialogue" and (self.line==2 or self.line==4) then
        local t=self.shotTime-self.angelaStepCue
        local first=introClamp(t/FENCE_ANGELA_STEP_SECONDS)
        local second=introClamp((t-FENCE_ANGELA_STEP_INTERVAL)/FENCE_ANGELA_STEP_SECONDS)
        self.angelaOffset=FENCE_ANGELA_STEP_DISTANCE*(first+second)
    end

    if self.phase=="opening" and self.shotTime>=.25 then
        self.phase="dialogue"
        self:playLine(1)
    elseif self.phase=="dialogue" and self.shotTime>=self.voices[self.line].seconds then
        self:stopVoice()
        if self.line==2 or self.line==#self.voices then
            self.phase=self.line==2 and "fade_out" or "ending"
            self.shotTime=0
        else
            self:playLine(self.line+1)
        end
    elseif self.phase=="fade_out" and self.shotTime>=INTRO_FADE then
        self.secondShot=true
        self.angelaOffset=0
        self.phase="fade_in"
        self.shotTime=0
    elseif self.phase=="fade_in" and self.shotTime>=INTRO_FADE then
        self.phase="dialogue"
        self:playLine(3)
    elseif self.phase=="ending" and self.shotTime>=INTRO_FADE+.15 then
        self:close()
    end
end

function FenceConversationPreview:draw()
    background(0)
    drawStoryBackground(self)
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    BlackArenaIntroPreview.drawFence(self)
    drawStoryAtmosphere(self)

    local idleTime=self.elapsed*.42
    local angela=introWalk(self.angela,idleTime)
    if self.phase=="dialogue" and (self.line==2 or self.line==4) then
        local t=self.shotTime-self.angelaStepCue
        if t>=0 and t<FENCE_ANGELA_STEP_SECONDS then
            angela=introWalk(self.angelaWalk,t) or angela
        elseif t>=FENCE_ANGELA_STEP_INTERVAL and t<FENCE_ANGELA_STEP_INTERVAL+FENCE_ANGELA_STEP_SECONDS then
            angela=introWalk(self.angelaWalk,t-FENCE_ANGELA_STEP_INTERVAL+.22) or angela
        end
    end
    local x=self.width*.5
    local y=INTRO_CREW_Y+2
    if self.secondShot then
        local izzy=introWalk(self.izzy.idle,idleTime) or self.izzy.stand
        BlackArenaIntroPreview.drawActor(self,izzy,x-185,y,1)
        BlackArenaIntroPreview.drawActor(self,angela,x+185-self.angelaOffset,y,-1)
    else
        local bolo=introWalk(self.bolo,idleTime)
        if self.phase=="dialogue" and self.line==1 and self.shotTime%.27<.15 then
            bolo=self.boloTalk or bolo
        end
        BlackArenaIntroPreview.drawActor(self,angela,x-185+self.angelaOffset,y,1)
        -- Bolo's original sprite already faces left.
        BlackArenaIntroPreview.drawActor(self,bolo,x+185,y,1)
    end

    if self.phase=="dialogue" then self:drawCaption() end
    if self.phase=="fade_out" or self.phase=="fade_in" or self.phase=="ending" then
        local opacity=introClamp(self.shotTime/INTRO_FADE)
        if self.phase=="fade_in" then opacity=1-opacity end
        rectMode(CORNER)
        noStroke()
        fill(0,255*opacity)
        rect(0,0,self.width,self.height)
    else
        local en=Localization and Localization.currentLanguage=="EN"
        CutsceneSkip:draw(self.elapsed,en,nil,en and "CONTINUE" or "DALEJ")
        if self.missingVoice then
            fontSize(28)
            fill(255,140,115)
            text(self.missingVoice,x,self.height*.08)
        end
    end
    popStyle()
end

function FenceConversationPreview:touched(touch)
    if CutsceneSkip:hit(touch,self.elapsed) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:close()
    end
    return true
end


PhoneCallPreview = class()
PhoneCallPreview.playLine=FirstMeetingPreview.playLine
PhoneCallPreview.stopVoice=FirstMeetingPreview.stopVoice
PhoneCallPreview.drawCaption=FirstMeetingPreview.drawCaption
PhoneCallPreview.close=FirstMeetingPreview.close

local PHONE_RING_SECONDS = 2
local PHONE_RING = {
    file="MACHTech-Modern_smartphone_vi-Elevenlabs.wav",
    seconds=PHONE_RING_SECONDS,
    captions={{0,""}}
}
local PHONE_CALL_VOICES = {
    PHONE_RING,
    PHONE_RING,
    {name="04_Angela_01",seconds=5.250612,angela=true,captions={
        {0,"NO ILE BEDE CZEKALA AZ..."},
        {1.14,"PRZYNIESIESZ TE ZAKUPY?"},
        {2.67,"JESZCZE BOBIKA TRZEBA..."},
        {3.70,"DO WETERYNARZA ZAWIESC!"}
    }},
    {name="04_Izzy_01",seconds=3.317551,captions={
        {0,"TAK, TAK, JUZ..."},
        {1.64,"WSZYSTKO POD..."},
        {2.34,"KONTROLA!"}
    }},
    {name="04_Angela_02",seconds=8.437574,angela=true,captions={
        {0,"POTEM ZATANKUJ AUTO, ZA SWOJE!"},
        {2.11,"I ODSTAW MI POD DOM MAMY!"},
        {3.96,"WROC NA PIECHOTE!"},
        {5.26,"WEZ SIE ZA SIEBIE!..."},
        {7.45,"MISIU PYSIU!"}
    }}
}

local PHONE_CALL_VOICES_UK = {
    PHONE_RING,
    PHONE_RING,
    {name="04_Angela_01_UK",seconds=5.799183673,angela=true,captions={
        {0,"HOW MUCH LONGER"},
        {0.86,"AM I MEANT TO WAIT"},
        {1.74,"FOR THAT SHOPPING?"},
        {2.583,"AND YOU STILL NEED TO"},
        {3.75,"TAKE PUPPY TO THE VET!"}
    }},
    {name="04_Izzy_01_UK",seconds=4.832653061,captions={
        {0,"YEAH, YEAH, I'M ON IT..."},
        {2.534,"EVERYTHING'S UNDER..."},
        {3.878,"CONTROL!"}
    }},
    {name="04_Angela_02_UK",seconds=7.392653061,angela=true,captions={
        {0,"THEN FILL UP THE CAR."},
        {1.6,"YOU'RE PAYING!"},
        {2.775,"DROP IT OFF AT MY MUM'S"},
        {4.374,"AND WALK BACK!"},
        {5.036,"GET YOUR ACT TOGETHER..."},
        {6.436,"CUPCAKE!"}
    }}
}

function PhoneCallPreview:init(onBack)
    self.onBack=onBack
    self.width=GAME_W or 2560
    self.height=GAME_H or 1440
    self.elapsed=0
    self.shotTime=0
    local en=Localization and Localization.currentLanguage=="EN"
    self.voices=en and PHONE_CALL_VOICES_UK or PHONE_CALL_VOICES
    self.phone=introImage("telefon")
    self.narrator=IzzyTalkPreview(nil,1)
    if self.phone then
        -- Bound the base size so large PNG exports still fit after the 2× zoom.
        self.phoneScale=2*math.min(1,self.height*.52/self.phone.height,self.width*.55/self.phone.width)
        local bottom=boxingVisibleBottom(self.phone) or -self.phone.height*.5
        self.phoneY=-bottom*self.phoneScale-6
    end
end

function PhoneCallPreview:update(dt)
    local step=math.max(0,math.min(dt or 0,.12))
    self.elapsed=self.elapsed+step
    self.shotTime=self.shotTime+step
    if not self.line then
        self:playLine(1)
    elseif self.fading then
        if self.shotTime>=INTRO_FADE+.15 then self:close() end
    elseif self.shotTime>=self.voices[self.line].seconds then
        self:stopVoice()
        if self.line<#self.voices then
            self:playLine(self.line+1)
        else
            self.fading=true
            self.shotTime=0
        end
    end
end

function PhoneCallPreview:drawPhone(ringing)
    if not self.phone then return end
    local shake=ringing and math.sin(self.shotTime*62)*10 or 0
    sprite(self.phone,self.width*.5+shake,self.phoneY,self.phone.width*self.phoneScale,self.phone.height*self.phoneScale)
end

function PhoneCallPreview:draw()
    background(0)
    drawStoryBackground(self)
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    drawStoryAtmosphere(self)
    local x=self.width*.5
    if self.line==4 then
        local narrator=self.narrator
        local pose=narrator.sequence[math.floor(self.shotTime/narrator.frameTime)%#narrator.sequence+1]
        local frames=narrator.frames
        local picture=frames[pose] or frames[2] or frames[1] or frames[3]
        local p=narrator.portrait
        if picture then sprite(picture,p.x,self.height-p.y,p.w,p.h) end
        local box=narrator.textBox
        self:drawCaption((box.left+box.right)*.5,self.height-(box.top+box.bottom)*.5,box.right-box.left)
    else
        self:drawPhone(self.line and self.line<=2)
        if self.line and self.line>2 and not self.fading then
            self:drawCaption()
        end
    end

    if self.fading then
        rectMode(CORNER)
        noStroke()
        fill(0,255*introClamp(self.shotTime/INTRO_FADE))
        rect(0,0,self.width,self.height)
    else
        local en=Localization and Localization.currentLanguage=="EN"
        CutsceneSkip:draw(self.elapsed,en,nil,en and "CONTINUE" or "DALEJ")
        local diagnostic=self.missingVoice or (not self.phone and "BRAK PNG: telefon")
        if diagnostic then
            fontSize(28)
            fill(255,140,115)
            text(diagnostic,x,self.height*.08)
        end
    end
    popStyle()
end

function PhoneCallPreview:touched(touch)
    if CutsceneSkip:hit(touch,self.elapsed) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:close()
    end
    return true
end


DinnerPreview = class()
DinnerPreview.playLine=FirstMeetingPreview.playLine
DinnerPreview.stopVoice=FirstMeetingPreview.stopVoice
DinnerPreview.drawCaption=FirstMeetingPreview.drawCaption
DinnerPreview.close=FirstMeetingPreview.close

local DINNER_PACING_PERIOD = 5
local DINNER_VOICES = {
    {name="05_Izzy_01",seconds=2.429388,pauseAfter=.45,captions={{0,"ECH, ZNOW JEJ NIE MA!"}}},
    PHONE_RING,
    PHONE_RING,
    {name="05_Angela_01",seconds=4.989410,angela=true,captions={
        {0,"MUSIALAM ZOSTAC W PRACY!"},
        {2.40,"NIE CZEKAJ! BUZKAAAAA!"}
    }},
    {name="05_Izzy_02",seconds=2.429388,captions={
        {0,"EHHH, TO TY..."},
        {1.32,"MASZ PRACE?"}
    }}
}

local DINNER_VOICES_UK = {
    {name="05_Izzy_01_UK",seconds=3.866122449,pauseAfter=.45,captions={
        {0,"OH, FOR GOD'S SAKE..."},
        {2.139,"SHE'S NOT HERE..."},
        {3.03,"AGAIN."}
    }},
    PHONE_RING,
    PHONE_RING,
    {name="05_Angela_01_UK",seconds=4.127369615,angela=true,captions={
        {0,"I'VE HAD TO STAY LATE AT WORK!"},
        {2.048,"DON'T WAIT UP!"},
        {3.109,"KISSEEES!"}
    }},
    {name="05_Izzy_02_UK",seconds=4.440816327,captions={
        {0,"OH... WHAT'S A SURPRISE."},
        {2.701,"WAIT, YOU'VE GOT A JOB?"}
    }}
}

function DinnerPreview:init(onBack)
    self.onBack=onBack
    self.width=GAME_W or 2560
    self.height=GAME_H or 1440
    self.elapsed=0
    self.shotTime=0
    local en=Localization and Localization.currentLanguage=="EN"
    self.voices=en and DINNER_VOICES_UK or DINNER_VOICES
    self.tableScene=introImage("stol_kolacja")
    self.tableX=self.width*.5
    self.tableY=self.height-INTRO_FENCE_TOP
    local groundY=self.tableY+(boxingVisibleBottom(self.tableScene) or -150)
    self.izzy=loadBoxingArt()
    local zoom=1.5*(UNIT_VISUAL_SCALE or 2.20)*INTRO_ACTOR_ZOOM
    local stand=self.izzy.stand
    local back=self.izzy.backFrame
    self.izzyY=groundY-(stand and (stand.height*.5+(boxingVisibleBottom(stand) or -stand.height*.5)) or 0)*zoom
    self.izzyBackY=groundY-(back and (back.height*.5+(boxingVisibleBottom(back) or -back.height*.5)) or 0)*zoom
    self.pacingHalfWidth=self.tableScene and self.tableScene.width*.5 or 225
end

function DinnerPreview:pacingPosition()
    local phase=(self.elapsed/DINNER_PACING_PERIOD)%1
    local progress=1-4*math.min(phase,1-phase)
    return self.tableX+self.pacingHalfWidth*progress,phase<.5 and -1 or 1
end

function DinnerPreview:update(dt)
    local step=math.max(0,math.min(dt or 0,.12))
    self.elapsed=self.elapsed+step
    self.shotTime=self.shotTime+step
    if not self.line then
        if self.elapsed>=DINNER_PACING_PERIOD then self:playLine(1) end
    elseif self.fading then
        if self.shotTime>=INTRO_FADE+.15 then self:close() end
    else
        local line=self.voices[self.line]
        if self.shotTime>=line.seconds+(line.pauseAfter or 0) then
            self:stopVoice()
            if self.line<#self.voices then
                if self.line==3 then
                    self.izzyStopX,self.izzyStopFacing=self:pacingPosition()
                end
                self:playLine(self.line+1)
            else
                self.fading=true
                self.shotTime=0
            end
        end
    end
end

function DinnerPreview:drawSteam()
    -- Emitter coordinates are measured from the PNG's top-left corner.
    local x=self.tableX-self.tableScene.width*.5+225
    local y=self.tableY+self.tableScene.height*.5-217
    rectMode(CENTER)
    noStroke()
    for i=0,8 do
        local age=(self.elapsed/1.8+i/9)%1
        local size=4+i%3*2
        local drift=math.sin(i*2.4+age*5)*22*age
        fill(255,255,255,155*math.min(age*12,1-age))
        rect(math.floor(x+drift+.5),math.floor(y+85*age+.5),size,size)
    end
end

function DinnerPreview:draw()
    background(0)
    drawStoryBackground(self)
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    if self.tableScene then
        self:drawSteam()
        sprite(self.tableScene,self.tableX,self.tableY,self.tableScene.width,self.tableScene.height)
    end
    drawStoryAtmosphere(self)

    local frame=introWalk(self.izzy.idle,self.elapsed*.42) or self.izzy.stand
    local x,y,facing=self.izzyStopX,self.izzyY,self.izzyStopFacing
    if not x then
        x,facing=self:pacingPosition()
        frame=introWalk(self.izzy.walk,self.elapsed*.75) or frame
    elseif self.line==4 and self.izzy.backFrame then
        frame,y,facing=self.izzy.backFrame,self.izzyBackY,1
    end
    BlackArenaIntroPreview.drawActor(self,frame,x,y,facing)

    if self.fading then
        rectMode(CORNER)
        noStroke()
        fill(0,255*introClamp(self.shotTime/INTRO_FADE))
        rect(0,0,self.width,self.height)
    else
        if self.voices[self.line]~=PHONE_RING then self:drawCaption() end
        local en=Localization and Localization.currentLanguage=="EN"
        CutsceneSkip:draw(self.elapsed,en,nil,en and "CONTINUE" or "DALEJ")
        local diagnostic=self.missingVoice or (not self.tableScene and "BRAK PNG: stol_kolacja")
        if diagnostic then
            fontSize(28)
            fill(255,140,115)
            text(diagnostic,self.tableX,self.height*.08)
        end
    end
    popStyle()
end

function DinnerPreview:touched(touch)
    if CutsceneSkip:hit(touch,self.elapsed) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:close()
    end
    return true
end


AtMomsPreview = class(PhoneCallPreview)

local AT_MOMS_PORTRAIT_SECONDS = 2
local AT_MOMS_VOICES = {
    {name="06_Bolo_01",seconds=3.866122,captions={
        {0,"KUPIE CI WSZYSTKO CO CHCESZ ANDZELA!"},
        {2.29,"TYLKO EURO WYMIENIE!"}
    }},
    {name="06_Angela_01",seconds=5.642449,angela=true,captions={
        {0,"O TY TYGRYSKU!"},
        {1.40,"GRUZINSKI MISIACZKU, WIDZIALES?"},
        {3.79,"NOWY IPHONE WYSZEDL!"}
    }},
    PHONE_RING,
    PHONE_RING,
    {name="06_Angela_02",seconds=4.896984,angela=true,captions={
        {0,"JESTEM U MAMY BO..."},
        {1.55,"MA JELITOWKE, BEDE JUTRO."},
        {3.65,"TESKNIE!"}
    }}
}

local AT_MOMS_VOICES_UK = {
    {name="06_Bolo_01_UK",seconds=4.832653061,captions={
        {0,"I'LL BUY YOU WHATEVER"},
        {1.22,"YOU WANT, ANGELA!"},
        {2.254,"JUST LET ME FLOG"},
        {3.4,"MY GOLD CHAIN FIRST!"}
    }},
    {name="06_Angela_01_UK",seconds=6.765714286,angela=true,captions={
        {0,"OOH, YOU LITTLE TIGER!"},
        {1.234,"MY GYPSY TEDDY BEAR..."},
        {2.997,"HAVE YOU SEEN?"},
        {4.401,"THE NEW IPHONE'S OUT!"}
    }},
    PHONE_RING,
    PHONE_RING,
    {name="06_Angela_02_UK",seconds=7.079206349,angela=true,captions={
        {0,"I'M AT MUM'S."},
        {1.17,"SHE'S GOT THE RUNS."},
        {2.638,"UGH, MUST'VE BEEN"},
        {3.79,"SOMETHING SHE ATE."},
        {5.079,"I'LL BE BACK TOMORROW."},
        {6.369,"MISS YOU!"}
    }}
}

function AtMomsPreview:init(onBack)
    PhoneCallPreview.init(self,onBack)
    local en=Localization and Localization.currentLanguage=="EN"
    self.voices=en and AT_MOMS_VOICES_UK or AT_MOMS_VOICES
    self.shot="couple"
    self.bolo=boxingFrames("bolo_idle",2)
    self.boloTalk=introImage("bolo_talk_01")
    self.boloWalk=boxingFrames("bolo_walk",4)
    self.angela=boxingFrames("anga_idle",2)
    self.angelaWalk=boxingFrames("anga_walk",4)
end

function AtMomsPreview:update(dt)
    local step=math.max(0,math.min(dt or 0,.12))
    self.elapsed=self.elapsed+step
    self.shotTime=self.shotTime+step
    if not self.line then
        if self.shotTime>=.25 then self:playLine(1) end
    elseif self.fading then
        if self.shotTime>=INTRO_FADE+.15 then self:close() end
    elseif self.shot=="portrait" or self.shot=="reaction" then
        if self.shotTime>=AT_MOMS_PORTRAIT_SECONDS then
            if self.shot=="portrait" then
                self.shot="phone"
                self:playLine(3)
            else
                self.fading=true
                self.shotTime=0
            end
        end
    elseif self.shotTime>=self.voices[self.line].seconds then
        self:stopVoice()
        if self.line==2 then
            self.shot="portrait"
            self.shotTime=0
        elseif self.line<#self.voices then
            self:playLine(self.line+1)
        else
            self.shot="reaction"
            self.shotTime=0
        end
    end
end

local AT_MOMS_HEART = {
    "0110110",
    "1111111",
    "1111111",
    "0111110",
    "0011100",
    "0001000"
}

function AtMomsPreview:drawCouple()
    local x,y=self.width*.5,INTRO_CREW_Y+2
    local walking=self.line==2 and math.max(0,self.shotTime-2.35) or 0
    local idleTime=self.elapsed*.42
    local bolo=introWalk(self.bolo,idleTime)
    local angela=introWalk(self.angela,idleTime)
    if walking>0 then
        bolo=introWalk(self.boloWalk,walking) or bolo
        angela=introWalk(self.angelaWalk,walking) or angela
    elseif self.line==1 and self.shotTime%.27<.15 then
        bolo=self.boloTalk or bolo
    end

    local shift=walking*self.width*.085
    BlackArenaIntroPreview.drawActor(self,bolo,x-145-shift,y,walking>0 and 1 or -1)
    BlackArenaIntroPreview.drawActor(self,angela,x+145-shift,y,-1)
    if self.elapsed<2.1 then
        rectMode(CENTER)
        noStroke()
        for heart=0,2 do
            local age=introClamp((self.elapsed-heart*.23)/1.6)
            local hx=x+(heart-1)*73
            local hy=y+265+age*85+(heart%2)*35
            fill(255,112,182,230*math.min(age*6,1-age))
            for row,pattern in ipairs(AT_MOMS_HEART) do
                for column=1,#pattern do
                    if pattern:sub(column,column)=="1" then
                        rect(hx+(column-4)*5,hy-(row-1)*5,5,5)
                    end
                end
            end
        end
    end
    self:drawCaption()
end

function AtMomsPreview:draw()
    background(0)
    drawStoryBackground(self)
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    drawStoryAtmosphere(self)
    if self.shot=="couple" then
        self:drawCouple()
    elseif self.shot=="portrait" or self.shot=="reaction" then
        local narrator=self.narrator
        local picture=narrator.frames[2] or narrator.frames[1] or narrator.frames[3]
        local p=narrator.portrait
        if picture then sprite(picture,self.width*.5,self.height-p.y,p.w,p.h) end
    else
        self:drawPhone(self.voices[self.line]==PHONE_RING)
        if self.line==5 and not self.fading then self:drawCaption() end
    end

    if self.fading then
        rectMode(CORNER)
        noStroke()
        fill(0,255*introClamp(self.shotTime/INTRO_FADE))
        rect(0,0,self.width,self.height)
    else
        local en=Localization and Localization.currentLanguage=="EN"
        CutsceneSkip:draw(self.elapsed,en,nil,en and "CONTINUE" or "DALEJ")
        local diagnostic=self.missingVoice or (self.shot=="phone" and not self.phone and "BRAK PNG: telefon")
        if diagnostic then
            fontSize(28)
            fill(255,140,115)
            text(diagnostic,self.width*.5,self.height*.08)
        end
    end
    popStyle()
end


BoloFightPreview = class(BlackArenaIntroPreview)

local BOLO_FIGHT_CAPTIONS = {
    {0,"PRZESTAN LAZIC ZA MOJA ANDZELA, DZIWAKU!"},
    {2.75,"WRACAJ DO PSYCHIATRYKA!"}
}

local BOLO_FIGHT_VOICE_UK = {
    name="07_Bolo_01_UK",seconds=4.519183673,captions={
        {0,"STOP HANGING AROUND"},
        {1.329,"MY ANGELA, YOU FREAK!"},
        {2.977,"GET BACK TO THE LOONY BIN!"}
    }
}

function BoloFightPreview:init(onBack)
    BlackArenaIntroPreview.init(self,onBack)
    self.storyPixels=true
    self.continueLabel=true
    self.rain=nil
    self.english=Localization and Localization.currentLanguage=="EN"
    -- Start at the fight and stop after the gang exits. Keep the original cue indices.
    self.scenes={false,self.scenes[2],self.scenes[3],self.scenes[4]}
    self.index=2
end

function BoloFightPreview:update(dt)
    BlackArenaIntroPreview.update(self,dt)
    if self.index==3 then
        self.fight.iziUnconscious=true
        self.fight.downAt=0
    end
end

function BoloFightPreview:voiceName()
    return self.english and BOLO_FIGHT_VOICE_UK.name or "07_Bolo_01"
end

function BoloFightPreview:voiceDuration()
    return self.english and BOLO_FIGHT_VOICE_UK.seconds or 4.440816
end

function BoloFightPreview:captionCues()
    return self.english and BOLO_FIGHT_VOICE_UK.captions or BOLO_FIGHT_CAPTIONS
end

function BoloFightPreview:boloSpeaking()
    local t=self.time
    local voiced
    if self.english then
        voiced=(t>=.078 and t<2.540) or (t>=2.977 and t<4.243)
    else
        voiced=(t>=.135 and t<2.636) or (t>=2.868 and t<4.269)
    end
    return voiced and BlackArenaIntroPreview.boloSpeaking(self)
end


GrandmaBoxingPreview = class(BoxingLoadingPreview)
GrandmaBoxingPreview.playLine=FirstMeetingPreview.playLine
GrandmaBoxingPreview.stopVoice=FirstMeetingPreview.stopVoice
GrandmaBoxingPreview.drawCaption=FirstMeetingPreview.drawCaption
GrandmaBoxingPreview.close=FirstMeetingPreview.close

local GRANDMA_CAPTION_COLOR = {255,225,70}
local GRANDMA_BOXING_VOICES = {
    {name="08_Izzy_01",seconds=9.090612,captions={
        {0,"ALE JESTEM GLUPI, ALE JESTEM GLUPI."},
        {3.02,"JAK MOGLEM SIE TAK NABRAC?"},
        {4.90,"A BABCIA MOWILA:"},
        {6.11,"ZOSTAW JA W SPOKOJU,",GRANDMA_CAPTION_COLOR},
        {7.36,"TO JAKAS LAMPUCERA!",GRANDMA_CAPTION_COLOR}
    }}
}

local GRANDMA_BOXING_VOICES_UK = {
    {name="08_Izzy_01_UK",seconds=9.874285714,captions={
        {0,"WHAT A MUG. WHAT A BLOODY MUG!"},
        {3.267,"HOW DID I FALL FOR THAT?"},
        {5.052,"NAN DID WARN ME..."},
        {6.836,"STEER CLEAR OF HER, LOVE.",GRANDMA_CAPTION_COLOR},
        {8.350,"SHE'S A RIGHT TART!",GRANDMA_CAPTION_COLOR}
    }}
}

function GrandmaBoxingPreview:init(onBack)
    BoxingLoadingPreview.init(self,onBack,true)
    self.silent=false
    self.phaseIndex=2
    self.width=GAME_W or 2560
    self.height=GAME_H or 1440
    local en=Localization and Localization.currentLanguage=="EN"
    self.voices=en and GRANDMA_BOXING_VOICES_UK or GRANDMA_BOXING_VOICES
    self.fence=introImage("siatka_podklad")
    self.bagX=self.width*.5
    local izzyCenterY=INTRO_CREW_Y+2+(self.stand and self.stand.height*.5 or 0)*self.zoom
    self.bagY=izzyCenterY-self.stanceY*self.zoom
end

function GrandmaBoxingPreview:update(dt)
    local step=math.max(0,math.min(dt or 0,.12))
    if not self.line then self:playLine(1) end
    self.shotTime=self.shotTime+step
    if self.fading then
        if self.shotTime>=INTRO_FADE+.15 then self:close() end
        return
    end
    BoxingLoadingPreview.update(self,step)
    if self.shotTime>=self.voices[1].seconds then
        self:stopVoice()
        self.fading=true
        self.shotTime=0
    end
end

function GrandmaBoxingPreview:draw()
    background(0)
    drawStoryBackground(self)
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    BlackArenaIntroPreview.drawFence(self)
    drawStoryAtmosphere(self,self.trainingRain)
    self:drawScene(self.bagX,self.bagY,self.zoom)

    if self.fading then
        rectMode(CORNER)
        noStroke()
        fill(0,255*introClamp(self.shotTime/INTRO_FADE))
        rect(0,0,self.width,self.height)
    else
        self:drawCaption()
        local en=Localization and Localization.currentLanguage=="EN"
        CutsceneSkip:draw(self.elapsed,en,nil,en and "CONTINUE" or "DALEJ")
        local diagnostic=self.missingVoice or self.missing
        if diagnostic then
            fontSize(28)
            fill(255,140,115)
            text(diagnostic,self.width*.5,self.height*.08)
        end
    end
    popStyle()
end

function GrandmaBoxingPreview:touched(touch)
    if CutsceneSkip:hit(touch,self.elapsed) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:close()
    end
    return true
end


CrewTrainingPreview = class(GrandmaBoxingPreview)

local CREW_TRAINING_VOICES = {
    {name="09_Izzy_01",seconds=10.109388,captions={
        {0,"JESTESMY CORAZ LEPSI..."},
        {1.62,"CORAZ SILNIEJSI..."},
        {2.97,"JAK TYSON W SWOIM PRIME."},
        {4.73,"JESZCZE KILKA USTAWEK..."},
        {6.08,"I MIASTO JEST NASZE."},
        {7.57,"POGONIMY TEGO..."},
        {8.45,"GRUZINSKIEGO FAJFUSA!"}
    }},
    {name="09_Izzy_02",seconds=2.925714,captions={
        {0,"PACH, PACH, PACH!"},
        {1.16,"LEWA! PRAWA!"}
    }}
}

local CREW_TRAINING_VOICES_UK = {
    {name="09_Izzy_01_UK",seconds=9.874285714,captions={
        {0,"WE'RE GETTING BETTER."},
        {1.258,"GETTING STRONGER."},
        {2.528,"LIKE TYSON IN HIS PRIME."},
        {4.405,"A COUPLE MORE SCRAPS"},
        {5.51,"AND THIS TOWN'S OURS."},
        {7.032,"WE'LL SEND THAT"},
        {7.727,"BLOODY MUPPET"},
        {8.56,"BOLO PACKING!"}
    }},
    {name="09_Izzy_02_UK",seconds=3.004081633,captions={
        {0,"BAM, BAM, BAM!"},
        {1.529,"LEFT! RIGHT!"}
    }}
}

function CrewTrainingPreview:init(onBack,excludedHero)
    GrandmaBoxingPreview.init(self,onBack)
    self.trainingRain=true
    local en=Localization and Localization.currentLanguage=="EN"
    self.voices=en and CREW_TRAINING_VOICES_UK or CREW_TRAINING_VOICES
    BoxingLoadingPreview.queueSide(self,-1,false)
    self.phaseIndex=2
    self.idleX=self.phases[2].x

    local unlocked,other={},{}
    for _,hero in ipairs(ClubFlagHeroes) do
        local id=({citizen="jobless",krak="krakowiak"})[hero.prefix] or hero.prefix
        local group=achievementManager and achievementManager.isHeroUnlocked
            and achievementManager:isHeroUnlocked(id) and unlocked or other
        if hero.prefix~=excludedHero then group[#group+1]=hero end
    end
    self.crew={}
    for slot=1,8 do
        local group=#unlocked>0 and unlocked or other
        if #group==0 then break end
        local hero=table.remove(group,math.random(#group))
        local row=math.floor((slot-1)/4)
        local column=(slot-1)%4
        self.crew[#self.crew+1]={
            frames=boxingFrames(hero.prefix.."_idle",2),
            x=self.bagX+self.width*(.137+column*.070+row*.021)+math.random(-22,22),
            y=INTRO_CREW_Y+2+(1-row)*46+math.random(-12,12),
            phase=math.random()*.45
        }
    end
end

function CrewTrainingPreview:update(dt)
    local step=math.max(0,math.min(dt or 0,.12))
    if not self.line then self:playLine(1) end
    self.shotTime=self.shotTime+step
    if self.fading then
        if self.shotTime>=INTRO_FADE+.15 then self:close() end
        return
    end
    if self.line==2 then BoxingLoadingPreview.update(self,step)
    else self.elapsed=self.elapsed+step end
    if self.shotTime>=self.voices[self.line].seconds then
        self:stopVoice()
        if self.line==1 then
            self:playLine(2)
        else
            self.fading=true
            self.shotTime=0
        end
    end
end

function CrewTrainingPreview:pose()
    if self.line==2 then return BoxingLoadingPreview.pose(self) end
    return introWalk(self.idle,self.elapsed*.42) or self.stand,self.idleX,0,1
end

function CrewTrainingPreview:drawScene(x,y,zoom)
    BoxingLoadingPreview.drawScene(self,x,y,zoom)
    for _,hero in ipairs(self.crew) do
        local frame=introWalk(hero.frames,self.elapsed*.42+hero.phase)
        BlackArenaIntroPreview.drawActor(self,frame,hero.x,hero.y,-1)
    end
end


ChudyTrainingPreview = class(CrewTrainingPreview)

local CHUDY_TRAINING_VOICES = {
    {name="10_Chudy_01",seconds=7.000816,captions={
        {0,"DZIEKI, EASY, ZA WSKAZOWKI!"},
        {1.91,"LEWA, PRAWA, PACH, PACH PACH!"},
        {4.27,"ALE WCHODZE W NICH TERAZ..."},
        {5.70,"JAK W MASLO!!!"}
    }},
    {name="10_Izzy_01",seconds=4.440816,captions={
        {0,"DOBRA, WYLUZUJ TROCHE..."},
        {2.07,"ODSTAW STERYDY... JEZUUU!"}
    }}
}

local CHUDY_TRAINING_VOICES_UK = {
    {name="10_Chudy_01_UK",seconds=7.888979592,captions={
        {0,"CHEERS FOR THE TIPS, IZZY!"},
        {1.86,"LEFT, RIGHT,"},
        {2.764,"BAM, BAM, BAM!"},
        {4.165,"I'M TEARING THROUGH 'EM NOW..."},
        {5.754,"LIKE A HOT KNIFE"},
        {6.76,"THROUGH BUTTER!"}
    }},
    {name="10_Izzy_01_UK",seconds=4.832653061,captions={
        {0,"ALL RIGHT, CALM DOWN, MATE..."},
        {2.229,"LAY OFF THE STEROIDS."},
        {3.685,"JEEEESUS!"}
    }}
}

function ChudyTrainingPreview:init(onBack)
    CrewTrainingPreview.init(self,onBack,"chudy")
    local en=Localization and Localization.currentLanguage=="EN"
    self.voices=en and CHUDY_TRAINING_VOICES_UK or CHUDY_TRAINING_VOICES
    self.izzyIdle,self.izzyWalk,self.izzyStand=self.idle,self.walk,self.stand
    self.idle=boxingFrames("chudy_idle",2)
    self.walk=boxingFrames("chudy_walk",4)
    self.punch=boxingFrames("chudy_punch",2)
    self.stand=self.idle[1]
    self:queueSide()
end

function ChudyTrainingPreview:queueSide()
    local stance=-(BOXING_BAG_PIVOT.x-BOXING_STANCE.x)
    local rest=stance-BOXING_STEP
    self.phases={
        {kind="punch",duration=2*BOXING_PUNCH_DURATION,x=stance,facing=1},
        {kind="step",duration=.28,from=stance,to=rest,facing=1},
        {kind="step",duration=.26,from=rest,to=stance,facing=1},
        {kind="punch",duration=3*BOXING_PUNCH_DURATION,x=stance,facing=1},
        {kind="step",duration=.28,from=stance,to=rest,facing=1},
        {kind="step",duration=.26,from=rest,to=stance,facing=1}
    }
    self.phaseIndex=1
    self.phaseTime=0
end

function ChudyTrainingPreview:pose()
    return BoxingLoadingPreview.pose(self)
end

function ChudyTrainingPreview:update(dt)
    local step=math.max(0,math.min(dt or 0,.12))
    if self.fading then
        self.shotTime=self.shotTime+step
        if self.shotTime>=INTRO_FADE+.15 then self:close() end
        return
    end
    BoxingLoadingPreview.update(self,step)
    if not self.line then
        if self.elapsed>=2 then self:playLine(1) end
        return
    end
    self.shotTime=self.shotTime+step
    if self.line==2 then self.izzyStepTime=self.shotTime end
    if self.shotTime>=self.voices[self.line].seconds then
        self:stopVoice()
        if self.line==1 then
            self:playLine(2)
            self.izzyStepTime=0
        else
            self.fading=true
            self.shotTime=0
        end
    end
end

function ChudyTrainingPreview:drawScene(x,y,zoom)
    CrewTrainingPreview.drawScene(self,x,y,zoom)
    local t=self.izzyStepTime
    local izzy=introWalk(self.izzyIdle,self.elapsed*.42) or self.izzyStand
    local offset=t and 48*introClamp(t/.38) or 0
    if t and t<.38 then izzy=introWalk(self.izzyWalk,t) or izzy end
    BlackArenaIntroPreview.drawActor(self,izzy,x-360+offset,INTRO_CREW_Y+2,1)
end


EstateRunPreview = class()
EstateRunPreview.playLine=FirstMeetingPreview.playLine
EstateRunPreview.stopVoice=FirstMeetingPreview.stopVoice
EstateRunPreview.drawCaption=FirstMeetingPreview.drawCaption
EstateRunPreview.close=FirstMeetingPreview.close

local ESTATE_TILE_WIDTH,ESTATE_TILE_HEIGHT = 300,450
local ESTATE_SCROLL_SPEED = 330
local ESTATE_RUN_VOICES = {
    {name="11_Izzy_01",seconds=7.888980,captions={
        {0,"KARDIO, MUSIMY BYC JAK..."},
        {1.85,"PANTERY W DZUNGLI!"},
        {2.99,"BOLO OPLACIL MUNDUROWYCH..."},
        {4.63,"WIEC MAJA POSILKI!"},
        {5.98,"RAZEM! RAZ DWA!"}
    }}
}

local ESTATE_RUN_VOICES_UK = {
    {name="11_Izzy_01_UK",seconds=8.907755102,captions={
        {0,"CARDIO, LADS!"},
        {1.297,"WE'VE GOT TO MOVE"},
        {2.251,"LIKE PANTHERS IN THE JUNGLE!"},
        {3.836,"BOLO'S PAID OFF THE COPPERS."},
        {5.37,"NOW THEY'VE GOT BACKUP!"},
        {6.77,"KEEP TOGETHER! ONE, TWO!"}
    }}
}

function EstateRunPreview:init(onBack)
    self.onBack=onBack
    self.width=GAME_W or 2560
    self.height=GAME_H or 1440
    self.elapsed=0
    self.shotTime=0
    local en=Localization and Localization.currentLanguage=="EN"
    self.voices=en and ESTATE_RUN_VOICES_UK or ESTATE_RUN_VOICES
    self.tile=introImage("petla_bieg")

    local art=loadBoxingArt()
    self.runners={{frames=art.walk,idle=art.stand,x=self.width*.5,y=INTRO_CREW_Y+2,phase=0}}
    local choices={}
    local pacePhase,paceRate
    for _,hero in ipairs(ClubFlagHeroes) do choices[#choices+1]=hero end
    for index=1,math.min(6,#choices) do
        local hero=table.remove(choices,math.random(#choices))
        local row=(index-1)%2
        local column=math.floor((index-1)/2)
        if row==0 then
            pacePhase=math.random()*math.pi*2
            paceRate=1.4+math.random()*.55
        end
        local frames=boxingFrames(hero.prefix.."_walk",4)
        self.runners[#self.runners+1]={
            frames=frames,idle=introImage(hero.prefix.."_idle_01"),
            x=self.width*(.5-.095-column*.12-row*.014),
            y=INTRO_CREW_Y+2+row*38,phase=math.random()*.35,
            pacePhase=pacePhase+row*math.pi,paceRate=paceRate
        }
    end
    table.sort(self.runners,function(a,b) return a.y>b.y end)
end

function EstateRunPreview:update(dt)
    local step=math.max(0,math.min(dt or 0,.12))
    self.elapsed=self.elapsed+step
    self.shotTime=self.shotTime+step
    if not self.line then
        if self.elapsed>=.35 then self:playLine(1) end
    elseif self.fading then
        if self.shotTime>=INTRO_FADE+.15 then self:close() end
    elseif self.shotTime>=self.voices[1].seconds then
        self:stopVoice()
        self.fading=true
        self.shotTime=0
    end
end

function EstateRunPreview:drawTiles(offset)
    if self.tile then
        local y=self.height-INTRO_FENCE_TOP
        for x=-offset,self.width-1,ESTATE_TILE_WIDTH do
            sprite(self.tile,x+ESTATE_TILE_WIDTH*.5,y,ESTATE_TILE_WIDTH,ESTATE_TILE_HEIGHT)
        end
    else
        font("VCROSDMono")
        fontSize(28)
        textMode(CENTER)
        fill(255,140,115)
        text("BRAK PNG: petla_bieg",self.width*.5,self.height-250)
    end
end

function EstateRunPreview:draw()
    background(0)
    drawStoryBackground(self)
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    self:drawTiles(math.floor(self.elapsed*ESTATE_SCROLL_SPEED)%ESTATE_TILE_WIDTH)
    drawStoryAtmosphere(self,true)

    for _,runner in ipairs(self.runners) do
        local drift=runner.paceRate and 42*math.sin(self.elapsed*runner.paceRate+runner.pacePhase) or 0
        local t=self.elapsed*1.7+runner.phase+drift*.004
        local frame=introWalk(runner.frames,t) or runner.idle
        BlackArenaIntroPreview.drawActor(self,frame,runner.x+drift,runner.y,1)
    end

    if self.fading then
        rectMode(CORNER)
        noStroke()
        fill(0,255*introClamp(self.shotTime/INTRO_FADE))
        rect(0,0,self.width,self.height)
    else
        self:drawCaption()
        local en=Localization and Localization.currentLanguage=="EN"
        CutsceneSkip:draw(self.elapsed,en,nil,en and "CONTINUE" or "DALEJ")
        if self.missingVoice then
            fontSize(28)
            fill(255,140,115)
            text(self.missingVoice,self.width*.5,self.height*.08)
        end
    end
    popStyle()
end

function EstateRunPreview:touched(touch)
    if CutsceneSkip:hit(touch,self.elapsed) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:close()
    end
    return true
end


FinalBriefingPreview = class()
FinalBriefingPreview.playLine=FirstMeetingPreview.playLine
FinalBriefingPreview.stopVoice=FirstMeetingPreview.stopVoice
FinalBriefingPreview.drawCaption=FirstMeetingPreview.drawCaption
FinalBriefingPreview.close=FirstMeetingPreview.close
FinalBriefingPreview.drawTiles=EstateRunPreview.drawTiles

local FINAL_BRIEFING_VOICES = {
    {name="12_Izzy_01",seconds=16.770612,captions={
        {0,"JA, WY!"},
        {1.20,"RAZEM DOSZLISMY DO..."},
        {2.57,"MOMENTU GDZIE CZAS NA FINAL!"},
        {4.26,"TERAZ POPATRZCIE..."},
        {5.35,"ILU NAS TU STOI,..."},
        {6.60,"ILU Z WAS WALCZY O REJON..."},
        {8.17,"O MOJA ZEMSTE!"},
        {9.53,"NA TE CHWILE CZEKALEM..."},
        {11.10,"OD TAMTEGO DNIA."},
        {12.36,"DOBRA, CHLOPAKI."},
        {13.58,"IDZIEMY PO BOLO!"},
        {14.81,"NADSZEDL DZIEN DZISIEJSZY!"}
    }}
}
local FINAL_BRIEFING_STEP_CUES={1.42,4.44,9.83,13.70}
local FINAL_BRIEFING_STEP_SECONDS=.38

local FINAL_BRIEFING_VOICES_UK = {
    {name="12_Izzy_01_UK",seconds=18.128979592,captions={
        {0,"ME AND YOU LOT."},
        {1.519,"WE'VE COME THIS FAR TOGETHER."},
        {3.258,"NOW IT'S TIME TO SETTLE IT!"},
        {5.119,"GO ON, LOOK AROUND."},
        {6.686,"LOOK HOW MANY"},
        {7.43,"OF US ARE HERE."},
        {8.474,"YOU'RE FIGHTING FOR"},
        {9.326,"OUR PATCH..."},
        {10.298,"AND HELPING ME GET EVEN."},
        {12.194,"I'VE BEEN WAITING FOR THIS"},
        {13.38,"SINCE THAT DAY."},
        {14.583,"RIGHT, LADS."},
        {15.447,"WE'RE COMING FOR BOLO."},
        {16.862,"TODAY'S THE DAY!"}
    }}
}

function FinalBriefingPreview:init(onBack,roster)
    self.onBack=onBack
    self.width=GAME_W or 2560
    self.height=GAME_H or 1440
    self.elapsed=0
    self.shotTime=0
    if not roster then self.tile=introImage("petla_bieg") end
    local en=Localization and Localization.currentLanguage=="EN"
    self.voices=en and FINAL_BRIEFING_VOICES_UK or FINAL_BRIEFING_VOICES
    self.stepCues=FINAL_BRIEFING_STEP_CUES
    self.exitSpeed=self.width*.36

    local art=loadBoxingArt()
    self.izzy={idle=art.idle,walk=art.walk,stand=art.stand,x=self.width*.25,y=INTRO_CREW_Y+2,phase=0}
    self.crew={}
    local choices={}
    local framesByHero={}
    for _,hero in ipairs(roster or ClubFlagHeroes) do
        choices[#choices+1]=hero
        if not roster then choices[#choices+1]=hero end
    end
    for index=1,math.min(20,#choices) do
        local hero=table.remove(choices,math.random(#choices))
        local frames=framesByHero[hero]
        if not frames then
            frames={idle=boxingFrames(hero.prefix.."_idle",2),walk=boxingFrames(hero.prefix.."_walk",4)}
            framesByHero[hero]=frames
        end
        local row=math.floor((index-1)/7)
        local column=(index-1)%7
        local starterPosition=roster and INTRO_STARTER_POSITIONS[hero.name]
        self.crew[#self.crew+1]={
            idle=frames.idle,walk=frames.walk,
            x=self.width*(.46+column*.060+row*.014)+math.random(-32,32),
            y=starterPosition and INTRO_CREW_Y+starterPosition[2]
                or INTRO_CREW_Y+2+(1-row)*48+math.random(-12,12),
            phase=math.random()*.36
        }
    end
    table.sort(self.crew,function(a,b) return a.y>b.y end)
    self.exitDuration=(self.width+300-self.izzy.x+38)/self.exitSpeed
end

function FinalBriefingPreview:update(dt)
    local step=math.max(0,math.min(dt or 0,.12))
    self.elapsed=self.elapsed+step
    self.shotTime=self.shotTime+step
    if not self.line then
        self:playLine(1)
    elseif self.fading then
        if self.shotTime>=INTRO_FADE+.15 then self:close() end
    elseif self.exiting then
        if self.shotTime>=self.exitDuration then
            self.fading=true
            self.shotTime=0
        end
    elseif self.shotTime>=self.voices[1].seconds then
        self:stopVoice()
        self.exiting=true
        self.shotTime=0
    end
end

function FinalBriefingPreview:draw()
    background(0)
    drawStoryBackground(self)
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    self:drawTiles(0)
    drawStoryAtmosphere(self)

    local running=self.exiting
    local travel=running and (self.fading and self.exitDuration or self.shotTime)*self.exitSpeed or 0
    local t=self.elapsed
    for _,hero in ipairs(self.crew) do
        local frames=running and hero.walk or hero.idle
        local pose=introWalk(frames,t*(running and 1.75 or .42)+hero.phase) or hero.idle[1]
        BlackArenaIntroPreview.drawActor(self,pose,hero.x+travel,hero.y,running and 1 or -1)
    end

    local izzy=self.izzy
    local pose=introWalk(izzy.idle,t*.42) or izzy.stand
    local x=izzy.x+travel
    if running then
        pose=introWalk(izzy.walk,t*1.75) or pose
    else
        for index,cue in ipairs(self.stepCues) do
            local stepTime=self.shotTime-cue
            local direction=index%2==1 and 1 or -1
            x=x+direction*38*introClamp(stepTime/FINAL_BRIEFING_STEP_SECONDS)
            if stepTime>=0 and stepTime<FINAL_BRIEFING_STEP_SECONDS then
                local walkTime=direction==1 and stepTime or FINAL_BRIEFING_STEP_SECONDS-stepTime
                pose=introWalk(izzy.walk,walkTime) or pose
            end
        end
    end
    BlackArenaIntroPreview.drawActor(self,pose,x,izzy.y,1)

    if self.fading then
        rectMode(CORNER)
        noStroke()
        fill(0,255*introClamp(self.shotTime/INTRO_FADE))
        rect(0,0,self.width,self.height)
    else
        if not running then self:drawCaption() end
        local en=Localization and Localization.currentLanguage=="EN"
        CutsceneSkip:draw(self.elapsed,en,nil,en and "CONTINUE" or "DALEJ")
        if self.missingVoice then
            fontSize(28)
            fill(255,140,115)
            text(self.missingVoice,self.width*.5,self.height*.08)
        end
    end
    popStyle()
end

function FinalBriefingPreview:touched(touch)
    if CutsceneSkip:hit(touch,self.elapsed) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:close()
    end
    return true
end


FinalePreview = class()
FinalePreview.playLine=FirstMeetingPreview.playLine
FinalePreview.stopVoice=FirstMeetingPreview.stopVoice
FinalePreview.drawCaption=FirstMeetingPreview.drawCaption
FinalePreview.close=FirstMeetingPreview.close
FinalePreview.drawTiles=EstateRunPreview.drawTiles

local FINALE_VOICES = {
    {name="13_Izzy_01",seconds=3.631020,captions={
        {0,"HA, NO I CO?"},
        {1.52,"I TRZEBA BYLO KOZACZYC, BOLO?"}
    }},
    {name="13_Angela_01",seconds=5.642449,angela=true,captions={
        {0,"IZZY,..."},
        {.77,"TO Z BOLEM TO TYLKO ZARTY,..."},
        {2.68,"GDZIE JA Z TAKIM PATAFIANEM?"},
        {5.07,"NO CO TY!"}
    }},
    {name="13_Izzy_02",seconds=12.591020,captions={
        {0,"SPADAJ, BLACHARO!"},
        {1.57,"IDZ SOBIE Z TYM GRUZINEM..."},
        {2.94,"GACIE NA RYNKU SPRZEDAWAC."},
        {4.44,"NIE POTRZEBUJE TAKIEJ MILOSCI!"},
        {6.31,"JESTEM CHULIGAN NUMER JEDEN!"},
        {8.20,"TERAZ TO JA RZADZE MIASTEM..."},
        {9.91,"I SAM SOBIE BEDE WYBIERAL,"},
        {11.30,"Z KIM SIE ZADAJE!"}
    }},
    {name="13_Bolo_01",seconds=3.709388,captions={
        {0,"NIE CHCE MIEC NIC WSPOLNEGO..."},
        {1.57,"Z TAKA BABA JAK TA RASZPLA!"}
    }},
    {name="13_Angela_02",seconds=2.925714,angela=true,captions={
        {0,"OJ, NIE, CZEKAJ! BOLO"}
    }}
}
local FINALE_VOICES_UK = {
    {name="13_Izzy_01_UK",seconds=4.597551020,captions={
        {0,"HA! WHAT NOW?"},
        {1.92,"HAD TO PLAY THE HARD MAN,"},
        {3.306,"DIDN'T YOU, BOLO?"}
    }},
    {name="13_Angela_01_UK",seconds=6.922448980,angela=true,captions={
        {0,"IZZY..."},
        {1.346,"I WAS ONLY MESSING"},
        {2.65,"ABOUT WITH BOLO."},
        {3.73,"AS IF I'D GO FOR"},
        {4.866,"A MUPPET LIKE HIM."},
        {5.932,"COME ON!"}
    }},
    {name="13_Izzy_02_UK",seconds=11.964081633,captions={
        {0,"GET LOST,"},
        {1.123,"YOU GOLD-DIGGER!"},
        {2.112,"GO FLOG PANTS"},
        {3.15,"DOWN THE MARKET"},
        {3.91,"WITH YOUR GYPSY MATE."},
        {4.88,"I DON'T NEED THAT"},
        {5.82,"KIND OF LOVE!"},
        {6.63,"I'M HOOLIGAN NUMBER ONE!"},
        {8.398,"I RUN THIS TOWN NOW,"},
        {9.72,"AND I'LL DECIDE"},
        {10.57,"WHO I KNOCK ABOUT WITH!"}
    }},
    {name="13_Bolo_01_UK",seconds=3.239183673,captions={
        {0,"I WANT NOTHING TO DO"},
        {1.375,"WITH A HAG LIKE HER!"}
    }},
    {name="13_Angela_02_UK",seconds=2.690612245,angela=true,captions={
        {0,"OH NO, WAIT!"},
        {1.555,"BOLO!"}
    }}
}

local FINALE_ANGELA_STEP_SECONDS=.25
local FINALE_ANGELA_STEP_INTERVAL=.31
local FINALE_ANGELA_STEP_DISTANCE=43
local FINALE_ANGELA_APPROACH_SECONDS=2*FINALE_ANGELA_STEP_INTERVAL+FINALE_ANGELA_STEP_SECONDS
local FINALE_IZZY_RETREAT_SECONDS=.42
local FINALE_IZZY_RETREAT_DISTANCE=42
local FINALE_CENTER_SECONDS=1.05
local FINALE_BOLO_LEAD=48
local FINALE_WALL_FADE_SECONDS=.55

function FinalePreview:init(onBack)
    self.onBack=onBack
    self.width=GAME_W or 2560
    self.height=GAME_H or 1440
    self.elapsed=0
    self.shotTime=0
    self.shot="dialogue"
    self.english=Localization and Localization.currentLanguage=="EN"
    self.voices=self.english and FINALE_VOICES_UK or FINALE_VOICES
    self.tile=introImage("petla_bieg")
    self.smallBloodStain=introImage("blood_stain_01")
    self.izzy=loadBoxingArt()
    self.boloDead=introImage("bolo_dead_01")
    self.boloIdle=boxingFrames("bolo_idle",2)
    self.boloTalk=introImage("bolo_talk_01")
    self.boloWalk=boxingFrames("bolo_walk",4)
    self.angelaIdle=boxingFrames("anga_idle",2)
    self.angelaWalk=boxingFrames("anga_walk",4)
    self.logo=GameTitleLogo.load()
    self.izzyX=990
    self.boloX=self.width*.5
    self.angelaX=self.width*.66+100
    self.exitSpeed=self.width*.36
end

function FinalePreview:update(dt)
    local step=math.max(0,math.min(dt or 0,.12))
    self.elapsed=self.elapsed+step
    self.shotTime=self.shotTime+step
    if not self.line then
        self:playLine(1)
    elseif self.shot=="approach" then
        if self.shotTime>=FINALE_ANGELA_APPROACH_SECONDS then
            self.angelaX=self.angelaX-3*FINALE_ANGELA_STEP_DISTANCE
            self.shot="dialogue"
            self:playLine(2)
        end
    elseif self.shot=="exiting" then
        self.exitTime=self.exitTime+step
        local boloX=self.boloX+self.exitTime*self.exitSpeed
        if not self.angelaChaseAt and boloX>=self.angelaX+FINALE_BOLO_LEAD then
            self.angelaChaseAt=self.exitTime
            self:playLine(5)
        elseif self.angelaChaseAt then
            local angelaX=self.angelaX+(self.exitTime-self.angelaChaseAt)*self.exitSpeed
            if angelaX>=self.width+300 and self.shotTime>=self.voices[5].seconds then
                self:stopVoice()
                self.shot="center"
                self.shotTime=0
            end
        end
    elseif self.shot=="center" then
        if self.shotTime>=FINALE_CENTER_SECONDS then
            self.shot="logo"
            self.shotTime=0
        end
    elseif self.shot=="dialogue" and self.shotTime>=self.voices[self.line].seconds then
        self:stopVoice()
        if self.line==1 then
            self.shot="approach"
            self.shotTime=0
        elseif self.line==4 then
            self.shot="exiting"
            self.exitTime=0
            self.shotTime=0
        else
            self:playLine(self.line+1)
        end
    end
end

function FinalePreview:draw()
    background(0)
    drawStoryBackground(self)
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    local wallAlpha=self.shot=="logo" and 1-introClamp(self.shotTime/FINALE_WALL_FADE_SECONDS) or 1
    if wallAlpha>0 then
        tint(255,255*wallAlpha)
        self:drawTiles(0)
        noTint()
    end
    drawStoryAtmosphere(self)
    local y=INTRO_CREW_Y+2
    local t=self.shotTime
    local idleTime=self.elapsed*.42
    BlackArenaIntroPreview.drawSmallBloodStain(self,self.boloX-40,y-24+125,245)

    if self.shot~="center" and self.shot~="logo" then
        local angela=introWalk(self.angelaIdle,idleTime)
        local angelaX=self.angelaX
        if self.shot=="approach" then
            for step=0,2 do
                local stepTime=t-step*FINALE_ANGELA_STEP_INTERVAL
                angelaX=angelaX-FINALE_ANGELA_STEP_DISTANCE*introClamp(stepTime/FINALE_ANGELA_STEP_SECONDS)
                if stepTime>=0 and stepTime<FINALE_ANGELA_STEP_SECONDS then
                    angela=introWalk(self.angelaWalk,stepTime+step*.22) or angela
                end
            end
        end

        if self.shot=="exiting" then
            local boloTime=self.exitTime
            local bolo=introWalk(self.boloWalk,boloTime*1.7) or self.boloIdle[1]
            BlackArenaIntroPreview.drawActor(self,bolo,self.boloX+boloTime*self.exitSpeed,y,-1)
            if self.angelaChaseAt then
                local chaseTime=boloTime-self.angelaChaseAt
                angela=introWalk(self.angelaWalk,chaseTime*1.7) or angela
                BlackArenaIntroPreview.drawActor(self,angela,angelaX+chaseTime*self.exitSpeed,y,1)
            else
                BlackArenaIntroPreview.drawActor(self,angela,angelaX,y,-1)
            end
        else
            if self.line==4 then
                local bolo=introWalk(self.boloIdle,idleTime)
                if t%.27<.15 then bolo=self.boloTalk or bolo end
                BlackArenaIntroPreview.drawActor(self,bolo,self.boloX,y,1)
            else
                BlackArenaIntroPreview.drawActor(self,self.boloDead,self.boloX,y-24,1)
            end
            BlackArenaIntroPreview.drawActor(self,angela,angelaX,y,-1)
        end
    end

    local izzy=introWalk(self.izzy.idle,idleTime) or self.izzy.stand
    local izzyX=self.izzyX
    if self.line and self.line>=3 then
        local retreat=self.line==3 and introClamp(t/FINALE_IZZY_RETREAT_SECONDS) or 1
        izzyX=izzyX-FINALE_IZZY_RETREAT_DISTANCE*retreat
        if retreat<1 then izzy=introWalk(self.izzy.walk,FINALE_IZZY_RETREAT_SECONDS-t) or izzy end
    end
    if self.shot=="center" then
        izzyX=izzyX+(self.width*.5-izzyX)*introClamp(t/FINALE_CENTER_SECONDS)
        izzy=introWalk(self.izzy.walk,t*1.35) or izzy
    elseif self.shot=="logo" then
        izzyX=self.width*.5
        izzy=self.izzy.backFrame or izzy
    end
    BlackArenaIntroPreview.drawActor(self,izzy,izzyX,y,1)

    if self.shot=="logo" then
        local alpha=255*introClamp(t/FINALE_WALL_FADE_SECONDS)
        if self.logo then
            local zoom=math.min(self.width*.54/self.logo.width,self.height*.28/self.logo.height)
            zoom=zoom*(1+.035*math.sin(t*4.5))
            tint(255,alpha)
            sprite(self.logo,self.width*.5,self.height*.68,self.logo.width*zoom,self.logo.height*zoom)
            noTint()
        end
        -- Styl napisu pod logo z MAIN MENU: puls razem z logo + plynne
        -- przejscie bialy <-> czerwony (4 s na przejscie). 15 px wyzej.
        local pulse=1+.035*math.sin(t*4.5)
        local k=.5-.5*math.cos(t*math.pi/4.0)
        font("VCROSDMono")
        textMode(CENTER)
        fontSize(76*pulse)
        fill(255+(235-255)*k,255+(30-255)*k,255+(40-255)*k,alpha)
        text(self.english and "THANKS FOR PLAYING" or "DZIEKI ZA GRE",self.width*.5,self.height*.47+15)
    elseif self.shot=="dialogue" or (self.shot=="exiting" and self.angelaChaseAt) then
        self:drawCaption()
    end

    local en=Localization and Localization.currentLanguage=="EN"
    CutsceneSkip:draw(self.elapsed,en,nil,en and "CONTINUE" or "DALEJ")
    if self.missingVoice then
        fontSize(28)
        fill(255,140,115)
        text(self.missingVoice,self.width*.5,self.height*.08)
    end
    popStyle()
end

function FinalePreview:touched(touch)
    if CutsceneSkip:hit(touch,self.elapsed) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:close()
    end
    return true
end


local STORY_SCENES = {
    FirstMeetingPreview,
    ShoeShopPreview,
    FenceConversationPreview,
    PhoneCallPreview,
    DinnerPreview,
    AtMomsPreview,
    BoloFightPreview,
    GrandmaBoxingPreview,
    CrewTrainingPreview,
    ChudyTrainingPreview,
    EstateRunPreview,
    FinalBriefingPreview,
    FinalePreview
}

RallyPreview = class(FinalBriefingPreview)

local RALLY_VOICES = {
    {name="08B_Izzy_01",seconds=15.725714,captions={
        {0,"NIE BEDZIE SIE NAM..."},
        {1.18,"JAKIS GRUZINSKI MAFIOZO..."},
        {2.69,"BUJAL PO REJONIE I..."},
        {3.84,"ROBIL MNIE W BAMBUKO!"},
        {5.09,"DZIS JA, JUTRO TY, TY I TY TEZ KOZIOL!"},
        {8.72,"ZBIERAMY EKIPE I CZAS NA OKLEP!"},
        {10.94,"WALCZYC O REJON, O KOBIETY I O HONOR."},
        {13.62,"PSIA JEGO MAC! NA NICH!"}
    }}
}

local RALLY_VOICES_UK = {
    {name="08B_Izzy_01_UK",seconds=17.240816327,captions={
        {0,"THAT GYPSY GANGSTER BOLO"},
        {1.465,"THINKS HE CAN STRUT ROUND"},
        {2.685,"OUR PATCH AND TAKE ME FOR A MUG!"},
        {4.992,"ME TODAY, YOU TOMORROW."},
        {6.830,"YOU, YOU, AND YOU TOO, GOAT!"},
        {9.085,"GET THE LADS TOGETHER."},
        {10.294,"TIME TO GIVE BOLO'S"},
        {11.652,"LOT A PROPER HIDING!"},
        {12.923,"FOR OUR PATCH, FOR OUR GIRLS,"},
        {14.487,"AND FOR OUR BLOODY PRIDE!"},
        {16.336,"GET AT 'EM!"}
    }}
}

function RallyPreview:init(onBack)
    local starters={}
    for _,hero in ipairs(ClubFlagHeroes) do
        if INTRO_STARTER_POSITIONS[hero.name] then starters[#starters+1]=hero end
    end
    FinalBriefingPreview.init(self,onBack,starters)
    self.fence=introImage("siatka_podklad")
    local en=Localization and Localization.currentLanguage=="EN"
    self.voices=en and RALLY_VOICES_UK or RALLY_VOICES
    self.stepCues={}
    for index,cue in ipairs({1.3,4.5,7.5,10.2,12.2,14.3}) do
        self.stepCues[index]=cue+math.random()*.32
    end
end

function RallyPreview:drawTiles()
    BlackArenaIntroPreview.drawFence(self)
end


-- Campaign and gallery use the same scenes as the creator previews.
CampaignFilms = {}

local STORY_OPENING_VOICE_UK={
    name="Easy_Voice_01_UK",seconds=3.474285714,captions={
        {0,"RIGHT, THEN..."},
        {1.556,"HERE'S HOW IT"},
        {2.298,"ALL KICKED OFF!"}
    }
}

local STORY_TEASER_VOICE={
    name="Intro_Historia",seconds=9.482449,captions={
        {0,"O CZYM JEST"},
        {.68,"TA HISTORIA?!"},
        {1.72,"KOBIETA, MILOSC,"},
        {3.20,"CHULIGANKA"},
        {4.03,"CZYLI WLADZA!"},
        {5.13,"WIECEJ DOWIESZ SIE"},
        {6.20,"ODKRYWAJAC KOLEJNE"},
        {7.34,"ETAPY GRY"},
        {8.00,"KIERUJAC MOJA"},
        {8.73,"EKIPA!"}
    }
}

local STORY_TEASER_VOICE_UK={
    name="Intro_Historia_UK",seconds=11.389387755,captions={
        -- Krotkie linie jak w PL, rozlozone na cale nagranie (11.39 s).
        {0,"SO WHAT'S THIS"},
        {1.031,"ALL ABOUT, THEN?"},
        {2.164,"A WOMAN."},
        {2.886,"LOVE."},
        {3.453,"HOOLIGANISM."},
        {4.381,"IT'S ALL"},
        {5.102,"ABOUT POWER!"},
        {6.030,"TAKE CHARGE"},
        {6.906,"OF MY CREW"},
        {7.730,"AND SEE HOW"},
        {8.606,"IT ALL PLAYS OUT,"},
        {9.792,"ONE STAGE"},
        {10.565,"AT A TIME!"}
    }
}

local FLASHBACK_TITLE_SECONDS=1.5
local FLASHBACK_FADE_SECONDS=.35
local FlashbackFilm=class()

function FlashbackFilm:init(scene)
    self.scene=scene
    self.english=Localization and Localization.currentLanguage=="EN"
    self.openingTime=0
end

function FlashbackFilm:update(dt)
    local previous=self.openingTime
    local finish=FLASHBACK_TITLE_SECONDS+FLASHBACK_FADE_SECONDS
    self.openingTime=math.min(finish,previous+math.max(0,dt or 0))
    if previous>=finish then self.scene:update(dt) end
end

function FlashbackFilm:draw()
    local t=self.openingTime
    if t<FLASHBACK_TITLE_SECONDS then
        background(0)
        local fadeIn=introClamp(t/.24)
        local fadeOut=introClamp((FLASHBACK_TITLE_SECONDS-t)/.30)
        local opacity=math.min(fadeIn,fadeOut)
        local pulse=1+.035*math.sin(t*4.5)
        pushStyle()
        font("VCROSDMono")
        fontSize(187.5*pulse)
        textMode(CENTER)
        fill(255,155,55,255*opacity*opacity*(3-2*opacity))
        text(self.english and "BACK THEN" or "KIEDYS",(GAME_W or 2560)*.5,(GAME_H or 1440)*.5)
        popStyle()
        return
    end

    self.scene:draw()
    local remaining=FLASHBACK_TITLE_SECONDS+FLASHBACK_FADE_SECONDS-t
    if remaining>0 then
        pushStyle()
        rectMode(CORNER)
        noStroke()
        fill(0,0,0,255*remaining/FLASHBACK_FADE_SECONDS)
        rect(0,0,GAME_W or 2560,GAME_H or 1440)
        popStyle()
    end
end

function FlashbackFilm:touched(touch)
    if self.openingTime<FLASHBACK_TITLE_SECONDS+FLASHBACK_FADE_SECONDS then return true end
    return self.scene:touched(touch)
end

function FlashbackFilm:close()
    self.scene:close()
end

function CampaignFilms.create(id,onFinished)
    if id=="opening" or id=="storyTeaser" then
        local en=Localization and Localization.currentLanguage=="EN"
        local voice
        if id=="opening" then
            voice=en and STORY_OPENING_VOICE_UK or nil
        else
            voice=en and STORY_TEASER_VOICE_UK or STORY_TEASER_VOICE
        end
        return BlackArenaIntroPreview(onFinished,nil,nil,{
            openingOnly=true,portraitVoice=voice
        })
    elseif id=="8B" then
        return RallyPreview(onFinished)
    elseif id=="bonus" then
        -- Assign the special scene constructor once its recording is ready.
        return CampaignFilms.bonus and CampaignFilms.bonus(onFinished)
    end
    local constructor=STORY_SCENES[id]
    if not constructor then return end
    local scene=constructor(onFinished)
    if id>=1 and id<=6 then return FlashbackFilm(scene) end
    return scene
end
