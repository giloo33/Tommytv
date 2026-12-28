-- DeveloperScreen.lua | 2026-12-13
-- Hooligan Numer Jeden by Tomasz Ortyl
-- SAMOUCZEK V3 | pelny samouczek JAK GRAC (opis karty, punkty 1-11, plansze klas), jak w Codea
-- SAMOUCZEK | GameTutorial: punkt 1 (respekt, koszt karty, zagranie Kozla), lapka tutorial_hand, DALEJ/POMIN
-- DEMO GRY | ekran zakupu: platnosc Google Play, CHWILECZKE..., DZIEKI! GRA ODBLOKOWANA; DEMO_FILM_TEST wylaczony
-- FILM 11 | bieg: 9 ziomali, po kwestii Izzy staje, ekipa podchodzi, "O Jezu... moja pikawa" || DEMO FILM | ekran zakupu z muzyka filmiku 10 || karty 50 px nizej, 2 wrogow przed Izzym, izzyalc2 przy biciu || glos demo_09 na ekranie zakupu || filmik KONIEC DEMO (poscig, twarz, worek, mapa, karty BUILD, karty z achievementow, sklep z butami, bieg ekipy, ekran zakupu); glosy demo_01..08 _pl/_eng; TEST: FINAL w FILMIKACH odtwarza ten filmik (DEMO_FILM_TEST)
-- STARTUP V21 | logo na ekranie startowym o 30% wieksze (srodek na 81% wysokosci)
-- STARTUP V20 | Izzy z workiem o 8% nizej (sznurek nie wchodzi na logo), napis KREATYWNY TOMEK o 10% wiekszy (88)
-- STARTUP SCREEN | ekran startowy 4 s: logo 30% mniejsze u gory, Izzy z workiem na srodku, na dole KREATYWNY TOMEK PREZENTUJE (czerwony), potem menu
-- FILM 05 | dinner scene: table at the vertical screen centre, Izzy 205 px lower (feet on the chair-leg line)
-- HERO FILM VOICE | new-hero welcome/bio voice retried every 0.15 s for 1.2 s when it fails to start (no free channel); source kept referenced
-- FILM 13B | SCENA SPECJALNA replaced by the new scene (Izzy face, solo run, crew talk, crew run, Franco + Angela), voices 13sc_01..06 pl/eng; old brawl scene and final_01..03 voices removed
-- CREDITS | back arrow top-left (exits credits); bottom END button replaced by PRIVACY POLICY; privacy screen: PL top / EN bottom split by a dashed line
-- FILM 07 | Izzy pain sounds izzyalc1 (1.0 s) and izzyalc2 (1.9 s) after the fight starts; cut when the fight ends so they do not overlap Bolo
-- FILM 01 | Angela line 3 re-recorded: PL rysiubalboa (OJ TY RYSIU... OWSIANA MATCHE), EN rickybalboaeng (RICKY BALBOA), captions timed to the new audio
-- CREDITS | contact e-mail under ALL RIGHTS RESERVED; SUNO / ELEVENLABS marked as AI generated
-- READIMAGE | uses readImageCompat() instead of deprecated readImage (modern warning)
-- MODERN FIX | menu screens use clearScreenBlack() instead of background(0): in Codea modern background() no longer covered the game underneath
-- EN TITLES | statusTitle may be a {PL,EN} table (UKONCZ GRE / SMIETNIKI (TAKTYKA) now in English on EN)
-- SECOND CHANCE | arena summary row DRUGA SZANSA UZYTA (from column 7, red); playtest stat UZYTE DRUGIE SZANSE
-- INTRO SKIP | after the intro was watched once, a yellow GRAJ button next to DALEJ jumps straight to team select
-- VOICE DIAG 3 | counts every sound() call in the session (wrapper) to see if voices die after a fixed number of sounds
-- VOICE DIAG 2 | session voice counters (tries / failed / distinct files / last file) in STATYSTYKI TESTU
-- VOICE DIAG | STATYSTYKI TESTU shows Codea sound buffer (used / limit) to check if dialogue silence comes from a full buffer
-- VOICE FIX 2 | story scenes keep finished voice sources referenced (no GC stop of a reused channel) and do not stop a line that already ended
-- VOICE FIX | story scenes retry a voice line that failed to start (shows GLOS NIE RUSZYL if it keeps failing)
-- PLAYTEST | creator menu STATYSTYKI TESTU (play time, runs, arenas, kills until Bolo is beaten)
-- BONUS FILM | Izzy's last line +25% louder than the fight effects
-- BONUS FILM | brawl hit sounds + hero pain voices (as in the intro fight)
-- BONUS FILM | creator menu button SCENA SPECJALNA
-- BONUS FILM | voices final_01..03 _pl/_eng with captions synced to the recordings
-- BONUS FILM | special scene after 12 films: Izzy talk, solo run with line, crew brawl, Izzy's last line on arrival
-- Glosy filmikow: trzymamy referencje do ostatnich zrodel dzwieku.
-- Porzucone zrodlo zbierane przez GC moglo zatrzymac kanal audio,
-- ktory w tym czasie dostala juz nastepna kwestia (cisza w srodku sceny).
VOICE_SOURCE_HOLD = VOICE_SOURCE_HOLD or {}
function holdVoiceSource(source)
    if not source then return end
    local hold=VOICE_SOURCE_HOLD
    hold[#hold+1]=source
    while #hold>8 do table.remove(hold,1) end
end
-- DIAGNOSTYKA GLOSOW (sesja): proby, porazki, rozne pliki, ostatni plik.
VOICE_DIAG = VOICE_DIAG or {tries=0,fails=0,files={},distinct=0,last="-",lastFail="-"}
function voiceDiagNote(name,ok)
    local d = VOICE_DIAG
    name = tostring(name or "?")
    d.tries = d.tries+1
    if not d.files[name] then d.files[name] = true;d.distinct = d.distinct+1 end
    d.last = name
    if not ok then d.fails = d.fails+1;d.lastFail = name end
end
-- DIAGNOSTYKA: licznik WSZYSTKICH wywolan sound() w sesji (efekty + glosy).
-- Sprawdzamy, czy glosy milkna zawsze po podobnej liczbie dzwiekow.
if sound and not SOUND_DIAG_WRAPPED then
    SOUND_DIAG_WRAPPED = true
    SOUND_DIAG = {calls=0,errors=0}
    local rawSound = sound
    sound = function(...)
        local d = SOUND_DIAG
        d.calls = d.calls+1
        local ok,a,b,c = pcall(rawSound,...)
        if not ok then d.errors = d.errors+1;error(a,2) end
        if a == nil then d.errors = d.errors+1 end
        return a,b,c
    end
end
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
            local ok,img=pcall(function() return readImageCompat(asset[key]) end)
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
    -- INTRO SKIP: po pierwszym pelnym obejrzeniu intro obok DALEJ jest GRAJ
    -- (prosto do wyboru skladu). Obsluga dotyku w Main (stan story_intro).
    if self.playShortcut then
        local p=self:playBounds()
        fill(255,220,40);rect(p.x,p.y,p.w,p.h)
        fill(0);text(en and "PLAY" or "GRAJ",p.x,p.y)
        self.playShownAt=ElapsedTime or 0
    end
    popStyle()
end
function CutsceneSkip:playBounds()
    local b=self:bounds()
    return {x=b.x+b.w+60,y=b.y,w=b.w,h=b.h}
end
function CutsceneSkip:hitPlay(t)
    if not self.playShortcut or not t or t.state~=BEGAN then return false end
    -- Tylko gdy przycisk jest faktycznie widoczny (narysowany w ostatnich klatkach).
    if not self.playShownAt or (ElapsedTime or 0)-self.playShownAt>0.25 then return false end
    local p=self:playBounds()
    return math.abs(t.x-p.x)<=p.w*.5 and math.abs(t.y-p.y)<=p.h*.5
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
    self.bonusFilmButton = {x=420,y=GAME_H*.56,w=620,h=80}
    self.defeatTestButton = {x=GAME_W*.82,y=GAME_H*.72,w=620,h=80}
    self.randomTestButton = {x=GAME_W*.82,y=GAME_H*.80,w=620,h=80}
    self.testDefeatScreen = nil
    self.arenaInfoButton = {x=GAME_W*.82,y=GAME_H*.56,w=620,h=80}
    self.teamDevelopmentButton = {x=GAME_W*.82,y=GAME_H*.64,w=620,h=80}
    self.playtestButton = {x=GAME_W*.82,y=GAME_H*.48,w=620,h=80}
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


-- STATYSTYKI TESTU: czas gry, runy, areny, zabici (do konca gry - pokonania Bolo).
function DeveloperScreen:drawPlaytest()
    clearScreenBlack()
    if drawMainMenuPixelBackground then drawMainMenuPixelBackground(self) end
    local en = Localization and Localization.currentLanguage == "EN"
    local d = PlaytestStats and PlaytestStats:get() or {}
    local function hms(sec)
        sec = math.floor(tonumber(sec) or 0)
        return string.format("%d:%02d:%02d",math.floor(sec/3600),math.floor(sec/60)%60,sec%60)
    end
    local function num(v)
        if achievementManager and achievementManager.formatNumber then return achievementManager:formatNumber(v or 0) end
        return tostring(v or 0)
    end
    pushStyle()
    font(self.fontName);textMode(CENTER);fill(235,40,40);fontSize(90)
    text(en and "PLAYTEST STATS" or "STATYSTYKI TESTU",GAME_W*.5,GAME_H*.89)
    fontSize(34);fill(255,220,40)
    local status = d.finished
        and ((en and "GAME COMPLETED: " or "GRA UKONCZONA: ")..tostring(d.finishDate or "-"))
        or (en and "COUNTING... (STOPS WHEN BOLO IS BEATEN)" or "LICZENIE TRWA... (STOP PO POKONANIU BOLO)")
    text(status,GAME_W*.5,GAME_H*.847)
    -- DIAGNOSTYKA GLOSOW: bufor dzwiekow Codea (limit / zajete).
    -- Gdy dialogi zamilkna, "zajete" przy limicie = przyczyna to pelny bufor.
    local okB,maxB,curB = pcall(function() return soundBufferSize() end)
    local function mb(v)
        if type(v) ~= "number" then return tostring(v) end
        return string.format("%.2f",v)
    end
    local bufText
    if okB then
        bufText = (en and "SOUND BUFFER  USED: " or "BUFOR DZWIEKU  ZAJETE: ")..mb(curB)
            ..(en and "  /  LIMIT: " or "  /  LIMIT: ")..mb(maxB)
    else
        bufText = (en and "SOUND BUFFER: NOT AVAILABLE (" or "BUFOR DZWIEKU: BRAK DANYCH (")..tostring(maxB)..")"
    end
    fill(120,200,255)
    text(bufText,GAME_W*.5,GAME_H*.817)
    local vd = VOICE_DIAG or {}
    fontSize(28)
    text((en and "VOICES THIS SESSION: TRIES " or "GLOSY W TEJ SESJI: PROBY ")..tostring(vd.tries or 0)
        ..(en and "  FAILED " or "  NIEUDANE ")..tostring(vd.fails or 0)
        ..(en and "  FILES " or "  ROZNE PLIKI ")..tostring(vd.distinct or 0)
        ..(en and "  LAST: " or "  OSTATNI: ")..tostring(vd.last or "-"),GAME_W*.5,GAME_H*.789)
    local sd = SOUND_DIAG or {}
    text((en and "ALL SOUNDS THIS SESSION: " or "WSZYSTKIE DZWIEKI W SESJI: ")..tostring(sd.calls or 0)
        ..(en and "  EMPTY/ERROR: " or "  PUSTE/BLAD: ")..tostring(sd.errors or 0),GAME_W*.5,GAME_H*.763)
    fontSize(34)
    local rows = {
        {en and "STARTED" or "START POMIARU",tostring(d.startDate or "-")},
        {en and "TOTAL PLAY TIME" or "CZAS GRY (CALOSC)",hms(d.time)},
        {en and "TIME IN BATTLE" or "CZAS W WALCE",hms(d.battleTime)},
        {en and "RUNS STARTED" or "ROZPOCZETE RUNY",num(d.runsStarted)},
        {en and "RUNS WON" or "RUNY WYGRANE",num(d.runsWon)},
        {en and "RUNS LOST (DEFEAT)" or "RUNY PRZEGRANE (SMIERC)",num(d.runsLost)},
        {en and "RUNS ABANDONED" or "RUNY PRZERWANE (MENU)",num(d.runsQuit)},
        {en and "SECOND CHANCES USED" or "UZYTE DRUGIE SZANSE",num(d.secondChances)},
        {en and "ARENAS WON" or "WYGRANE ARENY",num(d.arenasWon)},
        {en and "ENEMIES KILLED" or "ZABICI WROGOWIE",num(d.enemiesKilled)},
        {en and "HEROES LOST" or "POLEGLI HERO",num(d.heroesLost)}
    }
    fontSize(46)
    for i,r in ipairs(rows) do
        local y = GAME_H*(.72-(i-1)*.053)
        textMode(CORNER)
        fill(255);local w = textSize(r[1]);text(r[1],GAME_W*.47-w,y-23)
        fill(97,225,151);text(r[2],GAME_W*.53,y-23)
    end
    textMode(CENTER)
    popStyle()
    self:drawStoryMenuButton(self.playtestBack,en and "BACK" or "WROC")
    local armed = (self.playtestResetArmed or 0) > (ElapsedTime or 0)
    self:drawStoryMenuButton(self.playtestReset,armed and (en and "TAP AGAIN = RESET" or "DOTKNIJ = RESET")
        or (en and "RESET STATS" or "RESET STATYSTYK"))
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
    clearScreenBlack()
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
    ["ZAGRANO ULEPSZENIA"] = "BUILDS PLAYED",
    ["DRUGA SZANSA UZYTA"] = "SECOND CHANCE USED"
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
    -- Od 7. kolumny: DRUGA SZANSA UZYTA TAK/NIE (na czerwono).
    if result.secondChanceUsed ~= nil then
        local en = Localization and Localization.currentLanguage == "EN"
        local value = result.secondChanceUsed and (en and "YES" or "TAK") or (en and "NO" or "NIE")
        self.arenaInfoRows[#self.arenaInfoRows+1] = {"DRUGA SZANSA UZYTA",value,{255,70,70}}
    end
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
    clearScreenBlack()
    if drawMainMenuPixelBackground then drawMainMenuPixelBackground(self) end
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
    local infoRows = self.arenaInfoRows or ARENA_INFO_PREVIEW_ROWS
    local rowStep = #infoRows > 5 and .056 or .064
    for i,row in ipairs(infoRows) do
        local y = h*(.451-(i-1)*rowStep)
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
    if self.mode == "PLAYTEST" then
        self:drawPlaytest()
        return
    end
    if self.mode == "ARENA_INFO_TEST" then
        self:drawArenaInfo()
        return
    end
    if self.mode == "DEFEAT_TEST" and self.testDefeatScreen then
        clearScreenBlack()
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
        clearScreenBlack()
        for i,film in ipairs(HeroUnlockFilm.choices) do
            self:drawStoryMenuButton(self:heroFilmMenuButton(i),film.name)
        end
        self:drawStoryMenuButton(self:heroFilmMenuButton(6),"WROC")
        return
    end

    clearScreenBlack()
    self:drawStoryMenuButton(self.heroFilmsButton,"NOWY HERO")
    local en = Localization and Localization.currentLanguage == "EN"
    self:drawStoryMenuButton(self.arenaInfoButton,en and "ARENA SUMMARY" or "INFO ARENY")
    self:drawStoryMenuButton(self.teamDevelopmentButton,en and "TEAM PROGRESS" or "ROZWOJ DRUZYNY")
    self:drawStoryMenuButton(self.playtestButton,en and "PLAYTEST STATS" or "STATYSTYKI TESTU")
    self:drawStoryMenuButton(self.defeatTestButton,"TEST SMIERCI IZZY")
    self:drawStoryMenuButton(self.randomTestButton,"TEST RANDOM")
    self:drawStoryMenuButton(self.boxingLoadingButton,"TEST LADOWANIA")
    if self.onCampaignPreview then
        self:drawStoryMenuButton(self.campaignPreviewButton,"INTRO + 01-12")
        self:drawStoryMenuButton(self.finalePreviewButton,en and "BOLO FINALE (13)" or "FINAL PO BOLO (13)")
        self:drawStoryMenuButton(self.bonusFilmButton,en and "BONUS SCENE" or "SCENA SPECJALNA")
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
    if self.mode == "PLAYTEST" then
        if touch.state == BEGAN then
            if self:isInside(touch,self.playtestBack) then
                if gameAudioMenuClick then gameAudioMenuClick() end
                self.mode = "MENU"
            elseif self:isInside(touch,self.playtestReset) then
                if gameAudioMenuClick then gameAudioMenuClick() end
                -- Reset wymaga drugiego dotkniecia w ciagu 3 s.
                if (self.playtestResetArmed or 0) > (ElapsedTime or 0) then
                    if PlaytestStats then PlaytestStats:reset() end
                    self.playtestResetArmed = nil
                else
                    self.playtestResetArmed = (ElapsedTime or 0)+3
                end
            end
        end
        return true
    end
    if self.mode == "MENU" and touch.state == BEGAN and self:isInside(touch,self.playtestButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self.mode = "PLAYTEST"
        self.playtestBack = {x=GAME_W*.32,y=GAME_H*.09,w=520,h=100}
        self.playtestReset = {x=GAME_W*.68,y=GAME_H*.09,w=520,h=100}
        return true
    end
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
    if self.mode == "DEFEAT_TEST" and self.testDefeatScreen then
        return self.testDefeatScreen:touched(touch)
    end
    if self.mode == "MENU" and touch.state == BEGAN and self:isInside(touch,self.defeatTestButton) then
        self:openDefeatPreview()
        return true
    end

    if self.mode=="MENU" and touch.state==BEGAN and self.onCampaignPreview then
        if self:isInside(touch,self.bonusFilmButton) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self.onCampaignPreview("bonus")
            return true
        end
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
        local ok,img=pcall(function() return readImageCompat(asset[name]) end)
        if ok and img then self.frames[i]=img else self.missing[#self.missing+1]=name end
    end
    local en=Localization and Localization.currentLanguage=="EN"
    -- Uzywane tylko jako portret Izziego (rozdzial 1) i CREDITS (rozdzial 5).
    self.pages={""}
    self.chapter=chapter or 1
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
-- Strzalka powrotu w lewym gornym rogu (ten sam wyglad co mapa / Team Select).
local CREDITS_BACK_X = 105
local CREDITS_BACK_Y_FROM_TOP = 90
CREDITS_PRIVACY_W = 760

function drawCreditsBackArrow()
    local cx=CREDITS_BACK_X
    local cy=(GAME_H or 1440)-CREDITS_BACK_Y_FROM_TOP
    local pixel=15
    local shape={{-2,0},{-1,1},{-1,-1},{0,2},{0,-2},{1,3},{1,-3}}
    pushStyle()
    rectMode(CENTER);noStroke()
    fill(0,0,0,230)
    for _,p in ipairs(shape) do rect(cx+p[1]*pixel+4,cy+p[2]*pixel-4,pixel+7,pixel+7) end
    fill(255,215,25,255)
    for _,p in ipairs(shape) do rect(cx+p[1]*pixel,cy+p[2]*pixel,pixel,pixel) end
    popStyle()
end

local function hitCreditsBackArrow(t)
    return math.abs(t.x-CREDITS_BACK_X)<=95
        and math.abs(t.y-((GAME_H or 1440)-CREDITS_BACK_Y_FROM_TOP))<=80
end

function IzzyTalkPreview:drawCredits()
    clearScreenBlack()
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
        {"AUDIO", "MUSIC - SUNO (AI GENERATED)", "SOUND EFFECTS - ELEVENLABS (AI GENERATED)"},
        {"ANIMATION", "KREATYWNY TOMEK"},
        {"PROGRAMMING", "KREATYWNY TOMEK"},
        {"DISTRIBUTION", "KREATYWNY TOMEK"}
    } or {
        {"TWORCA GRY", "KREATYWNY TOMEK"},
        {"DZWIEK", "MUZYKA - SUNO (WYGENEROWANA PRZEZ AI)", "EFEKTY DZWIEKOWE - ELEVENLABS (WYGENEROWANE PRZEZ AI)"},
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
    text((en and "ALL RIGHTS RESERVED" or "WSZELKIE PRAWA ZASTRZEZONE").." - KREATYWNY TOMEK",cx,250)
    text("tom.ortyl@icloud.com",cx,208)
    if not self.hideCreditsButton then
        rectMode(CENTER);noStroke();fill(255);rect(cx,95,CREDITS_PRIVACY_W,110)
        fill(0);fontSize(48);text(en and "PRIVACY POLICY" or "POLITYKA PRYWATNOSCI",cx,95)
    end
    drawCreditsBackArrow()
    popStyle()
end

-- Polityka prywatnosci: jeden ekran, u gory PL, na dole EN, przedzielone przerywana linia.
local PRIVACY_TEXT = {
    PL={
        title="POLITYKA PRYWATNOSCI",
        lines={
            "GRA NIE ZBIERA, NIE WYSYLA I NIE UDOSTEPNIA ZADNYCH DANYCH OSOBOWYCH.",
            "NIE ZAWIERA REKLAM ANI SLEDZENIA. PELNA WERSJA: ZAKUP PRZEZ GOOGLE PLAY.",
            "POSTEP GRY I USTAWIENIA SA ZAPISYWANE WYLACZNIE NA TWOIM URZADZENIU",
            "I ZNIKAJA PO ODINSTALOWANIU GRY.",
            "KONTAKT: tom.ortyl@icloud.com"
        },
        date="OBOWIAZUJE OD: 2026-12-28"
    },
    EN={
        title="PRIVACY POLICY",
        lines={
            "THE GAME DOES NOT COLLECT, SEND OR SHARE ANY PERSONAL DATA.",
            "NO ADS, NO TRACKING. FULL VERSION: IN-APP PURCHASE VIA GOOGLE PLAY.",
            "GAME PROGRESS AND SETTINGS ARE STORED ONLY ON YOUR DEVICE",
            "AND ARE REMOVED WHEN YOU UNINSTALL THE GAME.",
            "CONTACT: tom.ortyl@icloud.com"
        },
        date="EFFECTIVE DATE: 2026-12-28"
    }
}

local function drawPrivacyHalf(data,cx,top)
    fontSize(62);fill(255,235,35)
    text(data.title,cx,top-95)
    fontSize(38);fill(255)
    local y=top-200
    for _,line in ipairs(data.lines) do
        text(line,cx,y)
        y=y-62
    end
    fontSize(28);fill(175)
    text(data.date,cx,y-18)
end

function IzzyTalkPreview:drawPrivacy()
    clearScreenBlack()
    drawMainMenuPixelBackground(self)
    pushStyle()
    font(self.fontName);textMode(CENTER)
    local w=GAME_W or 2560
    local h=GAME_H or 1440
    local cx=w*.5
    local mid=h*.5
    drawPrivacyHalf(PRIVACY_TEXT.PL,cx,h)
    drawPrivacyHalf(PRIVACY_TEXT.EN,cx,mid)
    -- przerywana linia na srodku wysokosci
    rectMode(CENTER);noStroke();fill(175)
    for x=160,w-160,60 do rect(x+16,mid,32,6) end
    drawCreditsBackArrow()
    popStyle()
end
function IzzyTalkPreview:draw()
    if self.creditsActive and self.privacyOpen then self:drawPrivacy();return end
    if self.creditsActive then self:drawCredits();return end
    clearScreenBlack()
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
            fill(255)
            text(shown,line.x,line.y)
        end
    end
    fontSize(28);fill(170);textMode(CENTER)
    text(self.en and "TAP: REVEAL / NEXT" or "DOTKNIJ: ODSLON / DALEJ",1900,100)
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
        if (self.creditsTime or 0)<1 then return true end
        if self.privacyOpen then
            if hitCreditsBackArrow(t) then
                if gameAudioMenuClick then gameAudioMenuClick() end
                self.privacyOpen=false
            end
            return true
        end
        if hitCreditsBackArrow(t) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self:finishScene()
        elseif not self.hideCreditsButton and math.abs(t.x-(GAME_W or 2560)*.5)<=CREDITS_PRIVACY_W/2
            and math.abs(t.y-95)<=55 then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self.privacyOpen=true
        end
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

-- Shared read-only achievement browser: three entries per page.
-- These three display labels also apply when older project tabs supply the rows.
local achievementStatusLabels={
    free_plus_hero_2={title="+2 HERO",
        PL="KARTA - +2 LOSOWE HERO",EN="CARD - +2 RANDOM HEROES"},
    free_plus_hero_3={title="+3 HERO",
        PL="KARTA - +3 LOSOWE HERO",EN="CARD - +3 RANDOM HEROES"},
    tactic_bin_attack={title={PL="SMIETNIKI (TAKTYKA)",EN="BIN ATTACK (TACTIC)"},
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
    clearScreenBlack()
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
            local st=statusLabel and statusLabel.title or def.statusTitle
            if type(st)=="table" then st=st[en and "EN" or "PL"] or st.PL end
            local label=st or r.label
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


-- Ekipa w filmikach: imie (uklad w scenach) + prefiks grafik postaci.
StoryCrewHeroes={
        {name="KOZIOL",prefix="sasha"},
        {name="BONIEK",prefix="szajba"},
        {name="FRANCO",prefix="franco"},
        {name="CWANIAK",prefix="wariat"},
        {name="BIMBER",prefix="ojciec"},
        {name="CHUDY",prefix="chudy"},
        {name="HANYS",prefix="sebix"},
        {name="MARIA",prefix="maria"},
        {name="ALBERCIK",prefix="alberto"},
        {name="ANNA",prefix="anna"},
        {name="MACZETA",prefix="krak"},
        {name="LACHU",prefix="citizen"}
    }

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
-- Napisy dawnego pelnego intro: zostala tylko linia 1 (filmik otwierajacy PL).
local INTRO_CAPTIONS = {
    {{0,"NO WIEC..."},{1.03,"WSZYSTKO"},{1.66,"ZACZELO SIE TAK!"}}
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
    local ok,img=pcall(function() return readImageCompat(asset[name]) end)
    if ok and img then return img end
end

local function introWalk(frames,t)
    if #frames>0 then return frames[math.floor(t/.11)%#frames+1] end
end

function BlackArenaIntroPreview:init(onBack,tier,_,options)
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
    for order,hero in ipairs(StoryCrewHeroes) do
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
end

function BlackArenaIntroPreview:fightFrame(key)
    if not key then return nil end
    if self.fightFrames[key]==nil then
        local ok,img=pcall(readImageCompat,key)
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
    clearScreenBlack()
    if self.closed then return end
    local scene=self.scenes[self.index]
    local kind,line=scene[1],scene[2]
    pushStyle()
    noSmooth();noStroke();noTint();spriteMode(CENTER)
    if kind=="finaleTitle" then
        font("VCROSDMono");fontSize(100);textMode(CENTER);fill(255)
        local en=Localization and Localization.currentLanguage=="EN"
        text(en and "HOOLIGAN NUMBER ONE" or "HOOLIGAN NUMER JEDEN",self.width*.5,self.height*.55)
    elseif kind=="portrait" then
        -- Filmiki z portretem Izziego tez maja tlo MAIN MENU pod grafika.
        drawStoryBackground(self)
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




HeroUnlockFilm=class()
HeroUnlockFilm.choices={
    {id="alberto",name="ALBERCIK",prefix="alberto",voice="Easy_Voice_12_Albercik",duration=5.328980,
        captions={{0,"ALBERCIK!"},{1.10,"SZYBKI I ZWINNY BOKSER."},
            {3.11,"KOMBINACJA CIOSOW"},{4.19,"I SZYBKOSC!"}},
        uk={voice="alfie_new_uk",duration=5.721,captions={
            {0,"ALFIE!"},
            {0.83,"A PROPER"},
            {1.382,"GEORDIE LAD."},
            {2.51,"QUICK FEET,"},
            {3.25,"QUICKER HANDS."},
            {4.29,"WATCH THAT"},
            {4.879,"ONE-TWO!"}
        }}},
    {id="franco",name="FRANCO",prefix="franco",voice="Easy_Voice_13_Franco",duration=7.627755,
        captions={{0,"FRANKO!"},{.90,"RZUCA GRUBYMI BERTAMI!"},
            {2.85,"RANI WSZYSTKICH"},{3.70,"W OKOLICY WYBUCHU"},
            {4.98,"I DO TEGO BRONI SIE"},{6.25,"W WALCE WRECZ!"}},
        uk={voice="franco_new_uk",duration=6.348,captions={
            {0,"FRANCO!"},
            {0.95,"WEARSIDE THROUGH"},
            {1.921,"AND THROUGH."},
            {3.03,"WHEN HIS"},
            {3.459,"FIREWORKS GO OFF,"},
            {4.57,"THE WHOLE"},
            {5.213,"LOT FEEL IT!"}
        }}},
    {id="szajba",name="BONIEK",prefix="szajba",voice="Easy_Voice_14_Boniek",duration=9.639184,
        captions={{0,"BONIEK!"},{1.01,"WIELKI I OWLOSIONY"},
            {2.44,"JAK WIELKA STOPA."},{4.12,"TO KOLEJNY TANK,"},
            {5.20,"DOBRY NA PRZEBITKI"},{6.23,"PRZEZ BARYKADY."},
            {7.47,"POTRAFI OBALAC PRZECIWNIKA!"}},
        uk={voice="bigben_new_uk",duration=6.766,captions={
            {0,"BIG BEN!"},
            {1.13,"NORTH LONDON"},
            {1.842,"SINCE HE WAS"},
            {2.554,"A KID."},
            {3.29,"HELMET ON,"},
            {4.013,"BARRICADES GONE!"},
            {5.43,"C'MON BENNY!"}
        }}},
    {id="anna",name="ANNA",prefix="anna",voice="Easy_Voice_15_Anna",duration=6.608980,
        captions={{0,"JEST I ANNA!"},{1.35,"NASZ DRUGI SUPPORT!"},
            {2.91,"ROZDAJE ROZNE DODATKI"},{4.12,"W CZASIE GRY,"},
            {4.92,"ROZWINIE NASZA EKIPE!"}},
        uk={voice="anna_new_uk",duration=6.426,captions={
            {0,"HERE'S ANNA!"},
            {1.13,"A PROPER GIRL"},
            {1.994,"FROM SOUTH LONDON."},
            {3.63,"HER TONICS"},
            {4.185,"KEEP US GOING"},
            {4.905,"WHEN WE'RE KNACKERED!"}
        }}},
    {id="krakowiak",name="MACZETA",prefix="krak",voice="Easy_Voice_16_Maczeta",duration=7.392653,
        captions={{0,"KOLEJNY BLEED W EKIPIE."},{1.92,"MACZETA"},
            {2.42,"TO WLASNIE MACZETA"},{3.55,"W RECE I KRWAWIENIE"},
            {4.96,"PO CIOSIE."},{5.79,"DOBRY NA ETHANA!"}},
        uk={voice="machete_new_uk",duration=7.079,captions={
            {0,"HERE'S MACHETE!"},
            {1.25,"A SCOUSER"},
            {1.9,"FOR LIFE."},
            {2.73,"HE NEVER"},
            {3.294,"BACKS DOWN."},
            {4.37,"HE'S RIGHT"},
            {4.884,"BEHIND YOU,"},
            {5.59,"MACHETE AND ALL!"}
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
        self:startVoice(self.welcomeVoice)
    end
    if self.elapsed>=arrived and not self.bioStarted then
        self.bioStarted=true
        self.stage:stopNarration()
        self:startVoice(self.bio.voice)
    end
    -- Glos nie wystartowal (brak wolnego kanalu): ponawiamy co 0.15 s przez max. 1.2 s.
    local r=self.voiceRetry
    if r and not self.ready then
        r.left=r.left-dt;r.wait=r.wait-dt
        if r.left<=0 then
            self.voiceRetry=nil
        elseif r.wait<=0 then
            r.wait=.15
            self.stage:playNamedVoice(r.name)
            if not self.stage.diagnostics[r.name] then
                self.voiceRetry=nil
                if self.stage.voiceSource and holdVoiceSource then holdVoiceSource(self.stage.voiceSource) end
            end
        end
    end
    if self.elapsed>=arrived+self.bio.duration and not self.ready then
        self.ready=true
        self.stage:stopNarration()
    end
    if self.stage.rain then self.stage.rain:update(dt) end
end

function HeroUnlockFilm:startVoice(name)
    self.voiceRetry=nil
    self.stage:playNamedVoice(name)
    if self.stage.voiceSource and holdVoiceSource then holdVoiceSource(self.stage.voiceSource) end
    if self.stage.diagnostics[name] then self.voiceRetry={name=name,left=1.2,wait=.15} end
end

function HeroUnlockFilm:draw()
    clearScreenBlack()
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

-- Zoom Izziego z workiem DOKLADNIE jak w menu glownym (MainMenu:drawIzzyPortrait):
-- ten sam obszar pod logo -> fitTitleScene -> x2. Uklad liczony jak w MainMenu:init
-- (logoX, logo 1200 px, napis pod logo 80 px). Liczone raz i zapamietane.
function BoxingLoadingPreview:menuSceneZoom()
    if self._menuSceneZoom then return self._menuSceneZoom end
    local zoom=self.zoom*1.10
    if GameTitleLogo and GameTitleLogo.load then
        local w,h=GAME_W or 2560,GAME_H or 1440
        local _,_,logoH=GameTitleLogo.load()
        local logoX=w*0.25+100
        local logoY=h-70-logoH*.5
        local subtitleY=logoY-logoH*.5-70
        local top=math.max(155,subtitleY-80*.5-30)
        local ok,_,fit=pcall(function() return self:fitTitleScene(logoX,35,top,w*.5-35) end)
        if ok and fit then zoom=fit*2 end
    end
    self._menuSceneZoom=zoom
    return zoom
end

function BoxingLoadingPreview:draw()
    clearScreenBlack()
    local w,h=GAME_W or 2560,GAME_H or 1440
    -- Ekran LOADING: Izzy + worek w rozmiarze z menu glownego, nisko na ekranie,
    -- zeby worek nie wchodzil na logo (bylo h*.5-80, teraz o 150 px nizej).
    -- Bez napisu LOADING.
    local x,y=w*.5,h*.5-80-150
    local z=self:menuSceneZoom()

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
    font("VCROSDMono")
    textMode(CENTER)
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
    -- Ekran startowy trwa 4 s (3.65 s + 0.35 s sciemnienia), potem menu.
    self.minDuration=3.65
    self.fadeDuration=.35
    self.fadeTime=nil
    self.framesDrawn=0
    self.hideBackButton=true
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
-- Ekran startowy: wszystko na srodku szerokosci. Gora logo (30% mniejsze),
-- srodek Izzy z workiem, dol KREATYWNY TOMEK PREZENTUJE (czerwony).
function StartupLoadingScreen:drawStartupScene()
    clearScreenBlack()
    local w,h=GAME_W or 2560,GAME_H or 1440
    local x=w*.5
    local z=self:menuSceneZoom()
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    if self.logo then
        local logo=self.logo
        local fit=math.min(w*.40/logo.width,h*.21/logo.height)
        local size=fit*1.10*.70*1.30*(1+.025*math.sin(self.elapsed*3))
        sprite(logo,x,h*.81,logo.width*size,logo.height*size)
    end
    popStyle()
    self:drawScene(x,h*.36,z)
    pushStyle()
    font("VCROSDMono")
    textMode(CENTER)
    fontSize(88)
    fill(230,35,40,255)
    local en=Localization and Localization.currentLanguage=="EN"
    text(en and "KREATYWNY TOMEK PRESENTS" or "KREATYWNY TOMEK PREZENTUJE",x,h*.11)
    popStyle()
end
function StartupLoadingScreen:draw()
    self:drawStartupScene()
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
    {name="rysiubalboa", seconds=4.989375, angela=true, captions={
        {0,"OJ TY RYSIU! TY MISIACZKU!..."},
        {2.90,"CHODZ, POSTAWISZ MI"},
        {3.88,"OWSIANA MATCHE!"}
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
    {name="rickybalboaeng",seconds=4.362458,angela=true,captions={
        {0,"COME ON THEN, RICKY BALBOA."},
        {1.90,"YOU CAN BUY ME A MACCHIATO."},
        {3.62,"HEHE!"}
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
        voiceDiagNote(line.file or line.name,ok and source~=nil)
        if ok and source then
            self.voiceSource=source
            holdVoiceSource(source)
            self.voiceRetry=nil
            self.missingVoice=nil
        else
            -- Plik jest, ale dzwiek nie ruszyl (np. brak wolnego kanalu):
            -- Main ponowi probe przez chwile.
            local clip
            pcall(function()
                clip=line.file and (asset .. line.file) or (asset[line.name] or asset[line.name..".wav"])
            end)
            if clip then self.voiceRetry={clip=clip,left=1.2,wait=.15} end
            self.missingVoice=(clip and "GLOS NIE RUSZYL: " or "BRAK WAV: ")..(line.file or (line.name..".wav"))
        end
    end
end

function FirstMeetingPreview:stopVoice()
    self.voiceRetry=nil
    -- Kwestia, ktora juz wybrzmiala, nie jest zatrzymywana: jej kanal
    -- mogl zostac przydzielony nowemu dzwiekowi.
    local line=self.line and self.voices and self.voices[self.line]
    local ended=line and line.seconds and self.shotTime and self.shotTime>=line.seconds-.05
    if self.voiceSource and not ended then pcall(function() self.voiceSource:stop() end) end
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
    clearScreenBlack()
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
    clearScreenBlack()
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
    {name="sweetheart_listenyn",seconds=5.642,captions={
        {0,"SWEETHEART,"},
        {0.93,"LISTEN..."},
        {1.99,"WHO'S THAT"},
        {2.565,"CUE BALL BLOKE"},
        {3.73,"WHO LOOKS LIKE"},
        {4.48,"HE'S ON STEROIDS?"}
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
    clearScreenBlack()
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
    clearScreenBlack()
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
local DINNER_IZZY_DROP = 205   -- Izzy nizej: stopy na linii nog krzesel (stol na srodku ekranu)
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
    -- Scena na srodku ekranu (pionowo).
    self.tableY=self.height*.5
    local groundY=self.tableY+(boxingVisibleBottom(self.tableScene) or -150)
    self.izzy=loadBoxingArt()
    local zoom=1.5*(UNIT_VISUAL_SCALE or 2.20)*INTRO_ACTOR_ZOOM
    local stand=self.izzy.stand
    local back=self.izzy.backFrame
    self.izzyY=groundY-(stand and (stand.height*.5+(boxingVisibleBottom(stand) or -stand.height*.5)) or 0)*zoom
    self.izzyBackY=groundY-(back and (back.height*.5+(boxingVisibleBottom(back) or -back.height*.5)) or 0)*zoom
    self.izzyY=self.izzyY-DINNER_IZZY_DROP
    self.izzyBackY=self.izzyBackY-DINNER_IZZY_DROP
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
    clearScreenBlack()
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
    {name="och_little_tiger",seconds=7.158,angela=true,captions={
        {0,"OOH, YOU"},
        {1.35,"LITTLE TIGER!"},
        {2.33,"MY CHROME DOME"},
        {3.346,"TEDDY BEAR..."},
        {4.77,"HAVE YOU SEEN?"},
        {5.67,"THE NEW"},
        {6.19,"IPHONE'S OUT!"}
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
    clearScreenBlack()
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

-- Jeki bolu Izziego podczas bitki (sekundy od startu sceny "fight").
local BOLO_FIGHT_PAIN = {
    {at=1.0,name="izzyalc1"},
    {at=1.9,name="izzyalc2"}
}

function BoloFightPreview:playPain(name)
    if GameAudio and GameAudio.enabled==false then return end
    local volume=GameAudio and GameAudio.sfxVolume or .8
    local found=false
    local ok,source=pcall(function()
        local key=asset[name] or asset[name..".wav"]
        if key then
            found=true
            return sound(key,volume,1,0,false)
        end
    end)
    if ok and source then
        self.painSources=self.painSources or {}
        self.painSources[#self.painSources+1]=source
    end
    if not found then
        self.diagnostics[name]="BRAK DZWIEKU: DODAJ "..name..".wav DO ASSETS"
    end
end

function BoloFightPreview:stopPain()
    for _,source in ipairs(self.painSources or {}) do
        pcall(function() source:stop() end)
    end
    self.painSources=nil
end

function BoloFightPreview:close()
    self:stopPain()
    BlackArenaIntroPreview.close(self)
end

function BoloFightPreview:update(dt)
    local wasFight=self.index==2
    BlackArenaIntroPreview.update(self,dt)
    if self.closed then return end
    if self.index==2 then
        self.painPlayed=self.painPlayed or {}
        for i,cue in ipairs(BOLO_FIGHT_PAIN) do
            if not self.painPlayed[i] and self.time>=cue.at then
                self.painPlayed[i]=true
                self:playPain(cue.name)
            end
        end
    elseif wasFight then
        -- Koniec bitki: wycisz jeki, zeby nie wchodzily na kwestie Bolo.
        self:stopPain()
    end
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
    clearScreenBlack()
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
    for _,hero in ipairs(StoryCrewHeroes) do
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
    }},
    {name="demo_08_pl",seconds=3.318,captions={{0,"O JEZU..."},{.90,"MOJA..."},{2.00,"PIKAWA..."}}}
}

local ESTATE_RUN_VOICES_UK = {
    {name="11_Izzy_01_UK",seconds=8.907755102,captions={
        {0,"CARDIO, LADS!"},
        {1.297,"WE'VE GOT TO MOVE"},
        {2.251,"LIKE PANTHERS IN THE JUNGLE!"},
        {3.836,"BOLO'S PAID OFF THE COPPERS."},
        {5.37,"NOW THEY'VE GOT BACKUP!"},
        {6.77,"KEEP TOGETHER! ONE, TWO!"}
    }},
    {name="demo_08_eng",seconds=2.926,captions={{0,"OH..."},{.40,"GOD..."},{1.75,"MY TICKER..."}}}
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
    for _,hero in ipairs(StoryCrewHeroes) do choices[#choices+1]=hero end
    -- 9 ziomali za Izzym, w luzniejszym, losowym szyku.
    for index=1,math.min(9,#choices) do
        local hero=table.remove(choices,math.random(#choices))
        local row=(index-1)%2
        local column=math.floor((index-1)/2)
        pacePhase=math.random()*math.pi*2
        paceRate=1.2+math.random()*.8
        local frames=boxingFrames(hero.prefix.."_walk",4)
        self.runners[#self.runners+1]={
            frames=frames,idle=introImage(hero.prefix.."_idle_01"),
            x=self.width*(.5-.085-column*.095-row*.02+(math.random()-.5)*.035),
            y=INTRO_CREW_Y+2+row*38,phase=math.random()*.35,
            pacePhase=pacePhase,paceRate=paceRate,
            approach=self.width*(.025+math.random()*.03)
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
    elseif self.line==1 then
        -- Po kwestii biegna jeszcze 1 s, potem Izzy staje, ziomale podchodza blizej.
        if self.shotTime>=self.voices[1].seconds+1.0 and not self.stopAt then
            self.stopAt=self.elapsed
            self.stopScroll=math.floor(self.elapsed*ESTATE_SCROLL_SPEED)%ESTATE_TILE_WIDTH
            for _,r in ipairs(self.runners) do
                local drift=r.paceRate and 42*math.sin(self.elapsed*r.paceRate+r.pacePhase) or 0
                r.stopX=r.x+drift
            end
        end
        if self.stopAt and self.elapsed>=self.stopAt+.9 then self:playLine(2) end
    elseif self.shotTime>=self.voices[2].seconds+.5 then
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
    clearScreenBlack()
    drawStoryBackground(self)
    pushStyle()
    noSmooth()
    noTint()
    spriteMode(CENTER)
    self:drawTiles(self.stopScroll or math.floor(self.elapsed*ESTATE_SCROLL_SPEED)%ESTATE_TILE_WIDTH)
    drawStoryAtmosphere(self,true)

    for _,runner in ipairs(self.runners) do
        local frame,x
        if self.stopAt then
            -- Izzy stoi; reszta w 0.8 s podchodzi troche blizej i staje.
            local p=introClamp((self.elapsed-self.stopAt)/.8)
            x=runner.stopX+(runner.approach or 0)*p
            if p<1 and runner.approach then
                frame=introWalk(runner.frames,self.elapsed*1.2+runner.phase) or runner.idle
            else
                frame=runner.idle
            end
        else
            local drift=runner.paceRate and 42*math.sin(self.elapsed*runner.paceRate+runner.pacePhase) or 0
            local t=self.elapsed*1.7+runner.phase+drift*.004
            frame=introWalk(runner.frames,t) or runner.idle
            x=runner.x+drift
        end
        BlackArenaIntroPreview.drawActor(self,frame,x,runner.y,1)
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
    for _,hero in ipairs(roster or StoryCrewHeroes) do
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
    clearScreenBlack()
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
    {name="get_lost_gold_digger",seconds=12.748,captions={
        {0,"GET LOST,"},
        {1.05,"YOU GOLD-DIGGER!"},
        {2.05,"GO FLOG PANTS"},
        {2.759,"DOWN THE MARKET"},
        {3.576,"WITH YOUR"},
        {4.067,"SLAPHEAD MATE."},
        {5.39,"I DON'T NEED"},
        {6.011,"THAT KIND"},
        {6.476,"OF LOVE!"},
        {7.15,"I'M HOOLIGAN"},
        {7.901,"NUMBER ONE!"},
        {8.99,"I RUN THIS"},
        {9.643,"TOWN NOW,"},
        {10.39,"AND I'LL DECIDE"},
        {11.193,"WHO I KNOCK"},
        {11.781,"ABOUT WITH!"}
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
    clearScreenBlack()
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
    {name="that_baldy_gangster",seconds=18.286,captions={
        {0,"THAT BALDY"},
        {0.853,"GANGSTER BOLO"},
        {2.17,"THINKS HE CAN"},
        {2.83,"STRUT ROUND"},
        {3.388,"OUR PATCH AND"},
        {4.047,"TAKE ME FOR"},
        {4.606,"A MUG!"},
        {5.37,"ME TODAY,"},
        {6.19,"YOU TOMORROW."},
        {7.31,"YOU, YOU,"},
        {7.79,"AND YOU TOO,"},
        {8.877,"GOAT!"},
        {9.81,"GET THE LADS"},
        {10.336,"TOGETHER."},
        {11.07,"TIME TO GIVE"},
        {11.758,"BOLO'S LOT"},
        {12.332,"A PROPER HIDING!"},
        {13.69,"FOR OUR PATCH,"},
        {14.63,"FOR OUR GIRLS,"},
        {15.53,"AND FOR OUR"},
        {16.19,"BLOODY PRIDE!"},
        {17.35,"GET AT 'EM!"}
    }}
}

function RallyPreview:init(onBack)
    local starters={}
    for _,hero in ipairs(StoryCrewHeroes) do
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
        clearScreenBlack()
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

-- =========================================================
-- SCENA SPECJALNA (nagroda "CALA HISTORIA": ukonczona gra + 12 filmikow)
-- 1) twarz Izzy  2) Izzy biegnie sam  3) Izzy stoi i gada z ekipa
-- 4) Izzy z ekipa biegna do Franco  5) Franco z Andzela, Izzy staje: "O nie..."
-- 6) Andzela: "No hejka, tygrysku..." -> koniec.
-- Nagrania: 13sc_0Xpl / 13sc_0Xeng (scena 5 i 6 takze pod nazwami z wgrania).
-- Czasy napisow = start linii w sekundach od poczatku nagrania (pauzy w WAV).
-- =========================================================
local BONUS_FILM_VOICES = {
    PL = {
        {name="13sc_01pl",seconds=4.441,captions={
            {0,"TYLE NERWOW,"},
            {.9,"CO MI ZJADLA"},
            {1.62,"TA KOBIETA..."},
            {2.88,"TO NIKT MI"},
            {3.55,"NIE ZJADL."}
        }},
        {name="13sc_02pl",seconds=5.146,captions={
            {.16,"KUP MI TO..."},
            {1.39,"IZZY, KUP MI TAMTO..."},
            {3.22,"IZZY, KUP MI SRAMTO..."}
        }},
        {name="13sc_03pl",seconds=7.967,captions={
            {.08,"A NAJLEPSZE JAK..."},
            {1.28,"POZYCZYLA ODE MNIE 100 ZLOTY"},
            {3.2,"NA ZABIEG KOTA..."},
            {4.48,"REKONSTRUKCJA OGONA..."},
            {6.22,"A ONA NAWET KOTA NIE MIALA!"}
        }},
        {name="13sc_04pl",seconds=8.516,captions={
            {.95,"LECIMY DO FRANCO..."},
            {2.48,"W KONCU POZNAL JAKAS DZIEWUCHE..."},
            {4.56,"NA INTERNETACH..."},
            {5.87,"DALEJ,"},
            {6.45,"BO ZABIERA JA ZARAZ NA IBIZE!"}
        }},
        {name="13sc_05pl",alt={"14sc_05pl","14_sc_05pl"},seconds=1.881,captions={
            {.06,"O NIE..."}
        }},
        {name="13sc_06pl",alt={"15sc_01pl","15_sc_01pl"},seconds=2.586,angela=true,captions={
            {.22,"NO HEJKA,"},
            {1.41,"TYGRYSKU..."}
        }}
    },
    EN = {
        {name="13sc_01eng",seconds=5.251,captions={
            {0,"THAT WOMAN"},
            {.75,"PUT ME THROUGH"},
            {1.4,"SO MUCH STRESS..."},
            {2.83,"NOBODY'S EVER"},
            {3.41,"MESSED WITH MY HEAD"},
            {4.3,"LIKE THAT."}
        }},
        {name="13sc_02eng",seconds=5.486,captions={
            {.6,"BUY ME THIS..."},
            {1.94,"IZZY, BUY ME THAT..."},
            {3.54,"IZZY, BUY ME THIS CRAP..."}
        }},
        {name="13sc_03eng",seconds=9.326,captions={
            {.07,"AND GET THIS..."},
            {1.74,"SHE BORROWED A HUNDRED BUCKS OFF ME"},
            {3.95,"FOR HER CAT'S SURGERY..."},
            {5.65,"A TAIL RECONSTRUCTION..."},
            {7.45,"AND SHE DIDN'T EVEN HAVE A CAT!"}
        }},
        {name="13sc_04eng",seconds=8.829,captions={
            {.96,"WE'RE HEADING TO FRANCO'S..."},
            {2.7,"HE FINALLY MET SOME GIRL..."},
            {4.54,"ONLINE..."},
            {5.74,"COME ON, HE'S TAKING HER"},
            {6.6,"TO IBIZA ANY MINUTE!"}
        }},
        {name="13sc_05eng",alt={"14_sc_05eng","14sc_05eng"},seconds=1.881,captions={
            {.08,"OH NO..."}
        }},
        {name="13sc_06eng",alt={"15sc_01eng","15_sc_01eng"},seconds=2.429,angela=true,captions={
            {.14,"WELL HEY THERE,"},
            {1.2,"TIGER..."}
        }}
    }
}
local BONUS_ENTER_SPEED = .30     -- wbieganie ekipy w scenie 5 (szerokosci ekranu / s)
local BONUS_IZZY_STOP = .46       -- gdzie Izzy staje przed Franco i Andzela
local BONUS_SILENCE = 1.0         -- chwila ciszy zanim Izzy powie "O nie..."
local BONUS_ANGELA_GAP = .45      -- przerwa miedzy "O nie..." a Andzela
local BONUS_END_HOLD = 1.1        -- po ostatniej kwestii, przed wyciemnieniem

local BonusFilm = class()

function BonusFilm:portraitShot(index)
    local film=self
    return BlackArenaIntroPreview(function() film:startShot(film.shotIndex+1) end,nil,nil,
        {openingOnly=true,portraitVoice=self.voices[index]})
end

function BonusFilm:stopVoice()
    if self.voiceSource then pcall(function() self.voiceSource:stop() end) end
    self.voiceSource=nil
end

function BonusFilm:drawLineCaption()
    local line=self.line
    local t=self.lineTime or 0
    if not line or t>=line.seconds then return end
    local index=#line.captions
    while index>1 and t<line.captions[index][1] do index=index-1 end
    local cue=line.captions[index]
    if t<cue[1] then return end
    local nextCue=line.captions[index+1]
    local finish=nextCue and nextCue[1] or line.seconds
    local alpha=255*math.min(introClamp((t-cue[1])/.18),introClamp((finish-t)/.26))
    font("VCROSDMono");textMode(CENTER);fontSize(103)
    drawIntroCaption(cue[2],103,self.elapsed,alpha,self.width*.5,self.captionY or (self.height-250),
        self.width*.92,textSize(cue[2]),255,255,255)
end

function BonusFilm:finish()
    if self.closed then return end
    self.closed=true
    self:stopVoice()
    if self.sub and self.sub.stopNarration then self.sub:stopNarration() end
    self.sub=nil
    if self.onFinished then self.onFinished() end
end

function BonusFilm:close() self:finish() end

function BonusFilm:drawFade(length)
    local t=self.shotTime
    local alpha=0
    if t<.3 then alpha=1-t/.3 end
    if t>length then alpha=introClamp((t-length)/INTRO_FADE) end
    if alpha>0 then
        rectMode(CORNER);noStroke();fill(0,255*alpha)
        rect(0,0,self.width,self.height)
    end
end

function BonusFilm:drawRun()
    EstateRunPreview.drawTiles(self,math.floor(self.shotTime*ESTATE_SCROLL_SPEED*1.25)%ESTATE_TILE_WIDTH)
    drawStoryAtmosphere(self,true)
    local frame=introWalk(self.art.walk,self.shotTime*1.9) or self.art.stand
    BlackArenaIntroPreview.drawActor(self,frame,self.width*.5,INTRO_CREW_Y+2,1)
end

function BonusFilm:touched(touch)
    if CutsceneSkip:hit(touch,self.elapsed) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:finish()
    end
    return true
end

function BonusFilm:init(onFinished)
    self.onFinished=onFinished
    self.width=GAME_W or 2560
    self.height=GAME_H or 1440
    self.en=Localization and Localization.currentLanguage=="EN"
    self.voices=self.en and BONUS_FILM_VOICES.EN or BONUS_FILM_VOICES.PL
    self.elapsed=0
    self.tile=introImage("petla_bieg")
    self.art=loadBoxingArt()
    self:buildCrew()
    self.franco={idle=introImage("franco_idle_01"),frames=boxingFrames("franco_idle",3)}
    self.angela={idle=introImage("anga_idle_01")}
    self:startShot(1)
end

-- Szostka z ekipy (bez Franco - on czeka z Andzela) w ukladzie jak w biegu ekipy.
function BonusFilm:buildCrew()
    local choices={}
    for _,hero in ipairs(StoryCrewHeroes) do
        if hero.prefix~="franco" then choices[#choices+1]=hero end
    end
    self.crew={}
    local pacePhase,paceRate
    for index=1,math.min(6,#choices) do
        local hero=table.remove(choices,math.random(#choices))
        local row=(index-1)%2
        local column=math.floor((index-1)/2)
        if row==0 then
            pacePhase=math.random()*math.pi*2
            paceRate=1.4+math.random()*.55
        end
        self.crew[#self.crew+1]={
            walk=boxingFrames(hero.prefix.."_walk",4),
            idleFrames=boxingFrames(hero.prefix.."_idle",3),
            idle=introImage(hero.prefix.."_idle_01"),
            dx=-(.095+column*.12+row*.014),row=row,
            phase=math.random()*.35,pacePhase=pacePhase+row*math.pi,paceRate=paceRate
        }
    end
end

function BonusFilm:startShot(index)
    self.shotIndex=index
    self.shotTime=0
    self.sub=nil
    self.line=nil
    if index==1 then
        self.sub=self:portraitShot(1)
    elseif index==2 then
        self.shot="run"
        self:playVoice(2)
    elseif index==3 then
        self.shot="talk"
        self:playVoice(3)
    elseif index==4 then
        self.shot="crewrun"
        self:playVoice(4)
    elseif index==5 then
        self.shot="arrival"
        self.enterX=-self.width*.25
        self.stopAt=nil
        self.ohNoAt=nil
        self.angelaAt=nil
    else
        self:finish()
    end
end

function BonusFilm:playVoice(index)
    self:stopVoice()
    local line=self.voices[index]
    self.line=line
    self.lineTime=0
    if not line or (isGameAudioEnabled and not isGameAudioEnabled()) then return end
    local volume=getGameSfxVolume and getGameSfxVolume() or 1
    local names={line.name}
    for _,n in ipairs(line.alt or {}) do names[#names+1]=n end
    local ok,source
    for _,n in ipairs(names) do
        ok,source=pcall(function()
            local clip=asset[n] or asset[n..".wav"]
            if clip then return sound(clip,volume) end
        end)
        if ok and source then break end
    end
    voiceDiagNote(line.name,ok and source~=nil)
    if ok and source then self.voiceSource=source;holdVoiceSource(source);self.missingVoice=nil
    else self.missingVoice="BRAK WAV: "..line.name..".wav" end
end

function BonusFilm:shotLength()
    local v=self.voices
    if self.shot=="run" then return (v[2] and v[2].seconds or 4)+.35 end
    if self.shot=="talk" then return (v[3] and v[3].seconds or 6)+.6 end
    if self.shot=="crewrun" then return (v[4] and v[4].seconds or 6)+.35 end
    if self.angelaAt then return self.angelaAt+(v[6] and v[6].seconds or 2.5)+BONUS_END_HOLD end
    return math.huge
end

function BonusFilm:updateArrival(dt)
    local target=self.width*BONUS_IZZY_STOP
    if self.enterX<target then
        self.enterX=math.min(target,self.enterX+self.width*BONUS_ENTER_SPEED*dt)
        return
    end
    if not self.stopAt then self.stopAt=self.shotTime end
    if not self.ohNoAt and self.shotTime>=self.stopAt+BONUS_SILENCE then
        self.ohNoAt=self.shotTime
        self:playVoice(5)
    end
    local ohNo=self.voices[5] and self.voices[5].seconds or 1.8
    if self.ohNoAt and not self.angelaAt and self.shotTime>=self.ohNoAt+ohNo+BONUS_ANGELA_GAP then
        self.angelaAt=self.shotTime
        self:playVoice(6)
    end
end

function BonusFilm:update(dt)
    if self.closed then return end
    dt=math.max(0,math.min(dt or 0,.12))
    self.elapsed=self.elapsed+dt
    if self.sub then
        self.sub:update(dt)
        return
    end
    self.shotTime=self.shotTime+dt
    if self.line then self.lineTime=(self.lineTime or 0)+dt end
    if self.shot=="arrival" then self:updateArrival(dt) end
    if self.shotTime>=self:shotLength()+INTRO_FADE then
        self:stopVoice()
        self.line=nil
        self:startShot(self.shotIndex+1)
    end
end

local function bonusIdle(frames,idle,t)
    if frames and #frames>0 then return frames[math.floor(t/.3)%#frames+1] end
    return idle
end

-- Ekipa za Izzy; mode: "run" (bieg w miejscu), "walk" (wbiega) albo "stand".
function BonusFilm:drawCrew(izzyX,mode,izzyFacing)
    local t=self.shotTime
    local actors={}
    for _,c in ipairs(self.crew) do
        local drift=(mode=="run" and c.paceRate) and 42*math.sin(t*c.paceRate+c.pacePhase) or 0
        local img
        if mode=="stand" then img=bonusIdle(c.idleFrames,c.idle,t+c.phase)
        else img=introWalk(c.walk,t*1.7+c.phase+drift*.004) or c.idle end
        actors[#actors+1]={img=img,x=izzyX+self.width*c.dx+drift,y=INTRO_CREW_Y+2+c.row*38,facing=1}
    end
    local izzy
    if mode=="stand" then
        izzy=bonusIdle(self.art.idle,self.art.stand,t)
    else
        izzy=introWalk(self.art.walk,t*1.7) or self.art.stand
    end
    actors[#actors+1]={img=izzy,x=izzyX,y=INTRO_CREW_Y+2,facing=izzyFacing or 1}
    table.sort(actors,function(a,b) return a.y>b.y end)
    for _,a in ipairs(actors) do
        BlackArenaIntroPreview.drawActor(self,a.img,a.x,a.y,a.facing)
    end
end

function BonusFilm:drawShot()
    if self.shot=="run" then
        self:drawRun()
    elseif self.shot=="talk" then
        -- Stoja jak w biegu ekipy; Izzy odwrocony do ziomali.
        EstateRunPreview.drawTiles(self,0)
        drawStoryAtmosphere(self,true)
        self:drawCrew(self.width*.5,"stand",-1)
    elseif self.shot=="crewrun" then
        EstateRunPreview.drawTiles(self,math.floor(self.shotTime*ESTATE_SCROLL_SPEED)%ESTATE_TILE_WIDTH)
        drawStoryAtmosphere(self,true)
        self:drawCrew(self.width*.5,"run",1)
    else
        EstateRunPreview.drawTiles(self,0)
        drawStoryAtmosphere(self,true)
        local t=self.shotTime
        local y=INTRO_CREW_Y+2
        BlackArenaIntroPreview.drawActor(self,
            bonusIdle(self.franco.frames,self.franco.idle,t),self.width*.70,y,-1)
        BlackArenaIntroPreview.drawActor(self,self.angela.idle,self.width*.79,y,-1)
        local walking=self.enterX<self.width*BONUS_IZZY_STOP
        self:drawCrew(self.enterX,walking and "walk" or "stand",1)
    end
end

function BonusFilm:draw()
    clearScreenBlack()
    if self.closed then return end
    if self.sub then
        self.sub:draw()
    else
        drawStoryBackground(self)
        pushStyle()
        noSmooth();noTint();spriteMode(CENTER)
        self:drawShot()
        self:drawLineCaption()
        if self.missingVoice then
            font("VCROSDMono");textMode(CENTER);fontSize(28);fill(255,140,115)
            text(self.missingVoice,self.width*.5,self.height*.08)
        end
        self:drawFade(self:shotLength())
        popStyle()
    end
    pushStyle()
    CutsceneSkip:draw(self.elapsed,self.en)
    popStyle()
end

CampaignFilms.bonus = function(onFinished) return BonusFilm(onFinished) end

-- =========================================================
-- FILMIK "KONIEC DEMO" (po ukonczeniu kolumny 2 mapy).
-- Ujecia: 1 poscig, 2 twarz, 3 worek, 4 mapa, 5 karty BUILD,
-- 6 karty z achievementow, 7 sklep z butami, 8 bieg ekipy,
-- 9 ekran zakupu (ODBLOKUJ PELNA GRE / MENU).
-- Glosy: demo_01..08 _pl/_eng (24 kHz).
-- =========================================================
local DEMO_FILM_VOICES = {
    PL = {
        {name="demo_01_pl",seconds=2.691,captions={{0,"SPODOBALO SIE?"},{1.35,"CHCESZ GRAC DALEJ?"}}},
        {name="demo_02_pl",seconds=2.926,captions={{0,"WYKUP GRE..."},{1.15,"BEDE MIAL NA KREATYNE."}}},
        {name="demo_03_pl",seconds=3.318,captions={{0,"PRZEJDZ CALA DROGE"},{1.50,"AZ DO FINALOWEJ WALKI!"}}},
        {name="demo_04_pl",seconds=2.586,captions={{0,"ROZWIJAJ EKIPE"},{1.30,"KARTAMI BUILD!"}}},
        {name="demo_05_pl",seconds=2.847,captions={{0,"ODKRYWAJ NOWE KARTY"},{1.40,"W ACHIEVEMENTACH!"}}},
        {name="demo_06_pl",seconds=2.429,captions={{0,"POZNAJ CALA"},{1.10,"HISTORIE IZZIEGO."}}},
        {name="demo_07_pl",seconds=2.194,captions={{0,"WALCZ O HONOR EKIPY!"}}},
        {name="demo_08_pl",seconds=3.318,captions={{0,"O JEZU..."},{.90,"MOJA..."},{2.00,"PIKAWA..."}}},
        {name="demo_09_pl",seconds=3.239,captions={{0,"WYSKAKUJ Z GOTOWKI, ZIOM!"},{1.85,"EKIPA CZEKA!"}}},
        reward={name="izzy_skarb_nagroda",seconds=2.038,captions={{0,"TA KARTA TRAFIA DO TWOJEGO DECKU!"}}}
    },
    EN = {
        {name="demo_01_eng",seconds=2.194,captions={{0,"LIKED IT?"},{.95,"WANNA KEEP PLAYING?"}}},
        {name="demo_02_eng",seconds=3.318,captions={{0,"BUY THE FULL GAME..."},{1.45,"I NEED CASH FOR CREATINE."}}},
        {name="demo_03_eng",seconds=2.586,captions={{0,"GO ALL THE WAY"},{1.10,"TO THE FINAL FIGHT!"}}},
        {name="demo_04_eng",seconds=2.508,captions={{0,"LEVEL UP YOUR CREW"},{1.20,"WITH BUILD CARDS!"}}},
        {name="demo_05_eng",seconds=2.351,captions={{0,"UNLOCK NEW CARDS"},{1.10,"THROUGH ACHIEVEMENTS!"}}},
        {name="demo_06_eng",seconds=2.351,captions={{0,"DISCOVER IZZY'S"},{1.10,"WHOLE STORY."}}},
        {name="demo_07_eng",seconds=2.116,captions={{0,"FIGHT FOR THE CREW'S HONOR!"}}},
        {name="demo_08_eng",seconds=2.926,captions={{0,"OH..."},{.40,"GOD..."},{1.75,"MY TICKER..."}}},
        {name="demo_09_eng",seconds=3.082,captions={{0,"COUGH UP THE CASH, BRO!"},{1.60,"THE CREW'S WAITING!"}}},
        reward={name="Easy_Skarb_Nagroda_UK",seconds=2.508,captions={{0,"THIS CARD GOES INTO YOUR DECK!"}}}
    }
}
local DEMO_PRICE_PL = "27,99 ZL"
local DEMO_PRICE_EN = "$6.99"
local DEMO_CHASE_ENEMIES = {
    {walk="byk_walk",hit="byk_punch"},{walk="ethan_walk",hit="ethan_punch"},
    {walk="london_walk",hit="london_hit"},{walk="pala_walk",hit="pala_hit"},
    {walk="pavel_walk",hit="pavel_punch"},{walk="szczur_walk",hit="szczur_punch"}
}
local DEMO_CHASE_CATCH = 3.0     -- kiedy wrogowie dopadaja Izzy'ego
local DEMO_CHASE_BEAT = 1.6      -- jak dlugo go okladaja
local DEMO_CHASE_END = 6.9       -- dlugosc ujecia 1
local DEMO_CHASE_RISE = 1.0      -- po ilu s od odejscia wrogow Izzy wstaje
local DEMO_IZZY_DOWN = 30        -- lezacy Izzy nizej o 30 px

DemoEndFilm = class()
DemoEndFilm.playVoice = BonusFilm.playVoice
DemoEndFilm.stopVoice = BonusFilm.stopVoice
DemoEndFilm.drawLineCaption = BonusFilm.drawLineCaption

function DemoEndFilm:init(onFinished,options)
    self.onFinished=onFinished
    self.musicScale=.40          -- muzyka menu cicho (40%) pod filmikiem
    self.options=options or {}
    self.width=GAME_W or 2560
    self.height=GAME_H or 1440
    self.en=Localization and Localization.currentLanguage=="EN"
    self.voices=self.en and DEMO_FILM_VOICES.EN or DEMO_FILM_VOICES.PL
    self.elapsed=0
    self.tile=introImage("petla_bieg")
    self.art=loadBoxingArt()
    self.izzyDead=introImage("izzy_dead_01")
    self.zoom=1.5*(UNIT_VISUAL_SCALE or 2.20)*INTRO_ACTOR_ZOOM
    self.cardRenderer=BattleCardHUD and BattleCardHUD(nil,nil,nil,nil,nil) or nil
    self:startShot(self.options.endOnly and 9 or 1)
end

------------------------------------------------
-- Pomocnicze
------------------------------------------------
local function demoFrames(prefix)
    local frames=boxingFrames(prefix,4)
    if #frames==0 then
        local one=introImage(prefix.."_01")
        if one then frames={one} end
    end
    return frames
end

function DemoEndFilm:pickHeroes(count,excluded)
    local pool={}
    for _,hero in ipairs(StoryCrewHeroes) do
        if hero.prefix~=excluded then pool[#pool+1]=hero end
    end
    local out={}
    for i=1,math.min(count,#pool) do out[#out+1]=table.remove(pool,math.random(#pool)) end
    return out
end

function DemoEndFilm:finish()
    if self.closed then return end
    self.closed=true
    self:stopVoice()
    if self.shop then self.shop:stopVoice() end
    if self.sub and self.sub.stopNarration then self.sub:stopNarration() end
    self.sub=nil
    if self.onFinished then self.onFinished(self.purchased==true) end
end

function DemoEndFilm:close() self:finish() end

function DemoEndFilm:shotLength()
    local s=self.shot
    local v=self.voices
    if s=="chase" then return DEMO_CHASE_END end
    if s=="bag" then return 2.0+(v[2].seconds)+.35 end
    if s=="map" then return v[3].seconds+.45 end
    if s=="build" then return v[4].seconds+.9 end
    if s=="reveal" then return self.rewardAt and self.rewardAt+v.reward.seconds+.35 or math.huge end
    if s=="shop" then return self.shopWalkAt and self.shopWalkAt+2.0 or math.huge end
    if s=="crew" then return self.tickerAt and self.tickerAt+v[8].seconds+.4 or math.huge end
    return math.huge
end

function DemoEndFilm:drawFade()
    if self.shot=="buy" then return end
    local t=self.shotTime
    local length=self:shotLength()
    local alpha=0
    if t<.3 then alpha=1-t/.3 end
    if t>length then alpha=math.max(alpha,introClamp((t-length)/INTRO_FADE)) end
    if alpha>0 then
        rectMode(CORNER);noStroke();fill(0,255*alpha)
        rect(0,0,self.width,self.height)
    end
end

------------------------------------------------
-- Ujecia
------------------------------------------------
function DemoEndFilm:startShot(index)
    self:stopVoice()
    self.line=nil
    self.shotIndex=index
    self.shotTime=0
    self.sub=nil
    local film=self
    if index==1 then
        self.shot="chase"
        self:setupChase()
    elseif index==2 then
        self.shot="portrait"
        self.sub=BlackArenaIntroPreview(function() film:startShot(film.shotIndex+1) end,nil,nil,
            {openingOnly=true,portraitVoice=self.voices[1]})
    elseif index==3 then
        self.shot="bag"
        self:setupBag()
    elseif index==4 then
        self.shot="map"
        self:setupMap()
        self:playVoice(3)
    elseif index==5 then
        self.shot="build"
        self:playVoice(4)
    elseif index==6 then
        self.shot="reveal"
        self.rewardAt=nil
        self.particles={}
        self:playVoice(5)
    elseif index==7 then
        self.shot="shop"
        self:setupShop()
        self:playVoice(6)
    elseif index==8 then
        self.shot="crew"
        self.tickerAt=nil
        self.crew=nil
        BonusFilm.buildCrew(self)
        self:playVoice(7)
    elseif index==9 then
        self.shot="buy"
        self:setupBuy()
    else
        self:finish()
    end
end

-- 1. POSCIG -----------------------------------------------------------
function DemoEndFilm:setupChase()
    self.chaseHeroes={}
    for i,hero in ipairs(self:pickHeroes(3)) do
        self.chaseHeroes[i]={walk=boxingFrames(hero.prefix.."_walk",4),
            x=self.width*(.60+i*.07),row=(i-1)%2,phase=math.random()*.4}
    end
    self.chaseEnemies={}
    for i=1,8 do
        local def=DEMO_CHASE_ENEMIES[math.random(#DEMO_CHASE_ENEMIES)]
        -- 2 wrogow na linii przed Izzym (row 0), 6 za nim (row 1)
        local row=(i<=2) and 0 or 1
        local slot=(i<=2) and 0 or math.floor((i-3)/2)
        local side=(i%2==0) and 1 or -1
        self.chaseEnemies[i]={
            walk=demoFrames(def.walk),hit=demoFrames(def.hit),
            x=-self.width*(.08+slot*.075)-math.random(0,40),row=row,
            -- miejsce przy lezacym Izzym (wokol niego)
            surroundX=self.width*.5+side*self.width*(.055+slot*.035),
            facingAtBeat=side>0 and 1 or -1,
            phase=math.random()*.5
        }
    end
    self.chaseScroll=0
    self.hitClock=0
    self.izzyOuch=false
    self.particles={}
end

-- Krew z pikseli przy uderzeniu (bez plam na ziemi).
function DemoEndFilm:spawnBlood(x,y)
    local reds={{200,20,30},{150,10,20},{235,45,45}}
    for _=1,16 do
        local a=math.pi*(.15+math.random()*.7)
        local v=260+math.random()*420
        self.particles[#self.particles+1]={x=x+math.random(-30,30),y=y,vx=math.cos(a)*v,vy=math.sin(a)*v,
            life=.45+math.random()*.35,age=0,size=math.random(8,14),c=reds[math.random(#reds)]}
    end
end

function DemoEndFilm:updateChase(dt)
    local t=self.shotTime
    local W=self.width
    if t<DEMO_CHASE_CATCH then
        self.chaseScroll=self.chaseScroll+ESTATE_SCROLL_SPEED*1.25*dt
        for _,h in ipairs(self.chaseHeroes) do h.x=h.x+W*.055*dt end
        for _,e in ipairs(self.chaseEnemies) do
            local target=e.surroundX
            local speed=(target-e.x)/math.max(.05,DEMO_CHASE_CATCH-t)
            e.x=e.x+speed*dt
        end
    else
        -- ekipa ucieka dalej, wrogowie stoja wokol Izzy'ego, potem biegna za ekipa
        for _,h in ipairs(self.chaseHeroes) do h.x=h.x+W*.42*dt end
        if t>DEMO_CHASE_CATCH+DEMO_CHASE_BEAT then
            for _,e in ipairs(self.chaseEnemies) do e.x=e.x+W*.48*dt end
        else
            self.hitClock=self.hitClock+dt
            if not self.izzyOuch and t>=DEMO_CHASE_CATCH+.25 then
                self.izzyOuch=true
                if sound and asset and not (isGameAudioEnabled and not isGameAudioEnabled()) then
                    pcall(function()
                        local clip=asset.izzyalc2 or asset["izzyalc2.wav"]
                        if clip then sound(clip,getGameSfxVolume and getGameSfxVolume() or 1) end
                    end)
                end
            end
            if self.hitClock>=.22 then
                self.hitClock=0
                self:playHitSound()
                self:spawnBlood(W*.5,INTRO_CREW_Y+2+19-DEMO_IZZY_DOWN+40)
            end
        end
    end
    for i=#self.particles,1,-1 do
        local p=self.particles[i]
        p.age=p.age+dt
        p.x=p.x+p.vx*dt;p.y=p.y+p.vy*dt
        p.vx=p.vx*.95;p.vy=p.vy-1500*dt
        if p.age>=p.life then table.remove(self.particles,i) end
    end
end

function DemoEndFilm:playHitSound()
    if not sound or not asset or (isGameAudioEnabled and not isGameAudioEnabled()) then return end
    local names={"Fight_punching_bag_h_#3-1795718602587.wav","Fight_karate_bag_one_#3-1795718649785.wav"}
    self.hitIndex=(self.hitIndex or 0)%#names+1
    pcall(function()
        sound(asset .. names[self.hitIndex],(getGameSfxVolume and getGameSfxVolume() or 1)*.7,1,0,false)
    end)
end

function DemoEndFilm:drawChase()
    local t=self.shotTime
    local W=self.width
    local running=t<DEMO_CHASE_CATCH
    EstateRunPreview.drawTiles(self,math.floor(self.chaseScroll)%ESTATE_TILE_WIDTH)
    drawStoryAtmosphere(self,true)
    local y0=INTRO_CREW_Y+2
    local actors={}
    for _,h in ipairs(self.chaseHeroes) do
        actors[#actors+1]={img=introWalk(h.walk,t*1.9+h.phase),x=h.x,y=y0+h.row*38,facing=1}
    end
    local beating=not running and t<=DEMO_CHASE_CATCH+DEMO_CHASE_BEAT
    for _,e in ipairs(self.chaseEnemies) do
        local img,facing
        if beating then
            img=(#e.hit>0 and e.hit[math.floor((t+e.phase)/.16)%#e.hit+1]) or introWalk(e.walk,t)
            -- grafika wroga patrzy w lewo: ci z lewej strony obracaja sie do Izzy'ego
            if e.surroundX<W*.5 then facing=-1 else facing=1 end
        else
            img=introWalk(e.walk,t*1.9+e.phase)
            facing=-1                -- biegna w prawo
        end
        actors[#actors+1]={img=img,x=e.x,y=y0+e.row*38,facing=facing,depth=y0+e.row*38}
    end
    local izzy,izzyY=nil,y0+19
    if running then izzy=introWalk(self.art.walk,t*1.9) or self.art.stand
    elseif t>=DEMO_CHASE_CATCH+DEMO_CHASE_BEAT+DEMO_CHASE_RISE then
        izzy=introWalk(self.art.idle,t*.42) or self.art.stand
    else
        izzy=self.izzyDead or self.art.stand
        izzyY=y0+19-DEMO_IZZY_DOWN
    end
    actors[#actors+1]={img=izzy,x=W*.5,y=izzyY,facing=1,depth=y0+19}
    table.sort(actors,function(a,b) return (a.depth or a.y)>(b.depth or b.y) end)
    for _,a in ipairs(actors) do
        BlackArenaIntroPreview.drawActor(self,a.img,a.x,a.y,a.facing)
    end
    noStroke();rectMode(CENTER)
    for _,p in ipairs(self.particles or {}) do
        fill(p.c[1],p.c[2],p.c[3],255*(1-p.age/p.life))
        rect(math.floor(p.x/4)*4,math.floor(p.y/4)*4,p.size,p.size)
    end
    if t>DEMO_CHASE_CATCH+DEMO_CHASE_BEAT+.3 then
        local a=255*introClamp((t-DEMO_CHASE_CATCH-DEMO_CHASE_BEAT-.3)/.35)
        local label=self.en and "END OF DEMO" or "KONIEC DEMO"
        font("VCROSDMono");textMode(CENTER);fontSize(150)
        drawIntroCaption(label,150,self.elapsed,a,W*.5,self.height-230,W*.92,textSize(label),235,25,35)
    end
end

-- 3. WOREK ------------------------------------------------------------
function DemoEndFilm:setupBag()
    local box=GrandmaBoxingPreview(nil)
    box.silent=false
    self.box=box
    self.boxStopped=false
end

function DemoEndFilm:updateBag(dt)
    local box=self.box
    if self.shotTime<2.0 then
        BoxingLoadingPreview.update(box,dt)
    else
        box.elapsed=box.elapsed+dt
        if not self.boxStopped then
            self.boxStopped=true
            -- Z miejsca, w ktorym byl: dwa kroki do tylu (twarza do worka) i stoi.
            local _,x,_,facing=box:pose()
            self.boxFromX=x or 0
            self.boxFacing=facing or 1
            self.boxRestX=self.boxFromX-self.boxFacing*24
            self.boxStopAt=box.elapsed
            self:playVoice(2)
        end
    end
end

function DemoEndFilm:drawBag()
    local box=self.box
    drawStoryBackground(box)
    BlackArenaIntroPreview.drawFence(box)
    drawStoryAtmosphere(box,box.trainingRain)
    if self.boxStopped then
        local film=self
        box.pose=function(b)
            local p=introClamp((b.elapsed-film.boxStopAt)/.5)
            local x=film.boxFromX+(film.boxRestX-film.boxFromX)*p
            if p<1 then
                return introWalk(b.walk,(.5-(b.elapsed-film.boxStopAt))) or b.stand,x,0,film.boxFacing
            end
            return introWalk(b.idle,b.elapsed*.42) or b.stand,x,0,film.boxFacing
        end
    else
        box.pose=nil
    end
    box:drawScene(box.bagX,box.bagY,box.zoom)
end

-- 4. MAPA -------------------------------------------------------------
function DemoEndFilm:setupMap()
    local map=WorldMapScreen(nil,nil,nil,nil,nil,nil)
    self.map=map
    -- trasa: start -> ... -> kolumna 5 (Izzy w polowie drogi) -> 3 pola dalej
    local path={"start"}
    local id="start"
    for _=1,8 do
        local out=map:getOutgoing(id)
        if #out==0 then break end
        id=out[math.random(#out)]
        path[#path+1]=id
    end
    self.mapPath=path
    local startIndex=math.max(1,#path-3)
    for i=1,startIndex do
        map.completed[path[i]]=true
        if i>1 then map.completedEdges[map:getEdgeKey(path[i-1],path[i])]=true end
    end
    self.mapIndex=startIndex
    map.currentNodeId=path[startIndex]
    map.travel=nil
    self.mapStepAt=.25
    self.mapStepTime=(self.voices[3].seconds-.2)/3
    local x=map:getNodeVisualPosition(map.nodeById[map.currentNodeId])
    map.scrollX=math.max(0,math.min(map.maxScroll,x-self.width*.42))
end

function DemoEndFilm:updateMap(dt)
    local map=self.map
    map.time=(map.time or 0)+dt
    local path=self.mapPath
    if map.travel then
        map.travel.progress=map.travel.progress+dt/math.max(.3,self.mapStepTime*.85)
        if map.travel.progress>=1 then
            local to=map.travel.toId
            map.completed[to]=true
            map.completedEdges[map:getEdgeKey(map.travel.fromId,to)]=true
            map.currentNodeId=to
            map.travel=nil
        end
    elseif self.mapIndex<#path and self.shotTime>=self.mapStepAt then
        map.travel={fromId=path[self.mapIndex],toId=path[self.mapIndex+1],progress=0}
        self.mapIndex=self.mapIndex+1
        self.mapStepAt=self.shotTime+self.mapStepTime
    end
    -- kamera jedzie za Izzym
    local node=map.nodeById[map.currentNodeId]
    local x=map:getNodeVisualPosition(node)
    if map.travel then
        local a=map:getNodeVisualPosition(map.nodeById[map.travel.fromId])
        local b=map:getNodeVisualPosition(map.nodeById[map.travel.toId])
        local p=map.travel.progress
        x=a+(b-a)*p*p*(3-2*p)
    end
    local target=math.max(0,math.min(map.maxScroll,x-self.width*.42))
    map.scrollX=map.scrollX+(target-map.scrollX)*math.min(1,dt*3)
end

function DemoEndFilm:drawMap()
    local map=self.map
    map:drawBackground()
    map:drawConnections()
    map:drawCompletedConnections()
    map:drawNodes()
    map:drawStartMarker()
    map:drawIzzy()
end

-- 5. KARTY BUILD ------------------------------------------------------
local DEMO_BUILD_CARDS={"ranged_build_damage_x125","ranged_build_damage_x150","ranged_build_damage_x200"}
local DEMO_CARD_SCALE=1.18*1.20*1.30

function DemoEndFilm:drawCardFace(id,x,y,scaleX,scaleY,angle,back)
    local r=self.cardRenderer
    if not r then return end
    pushMatrix()
    translate(x,y)
    rotate(angle or 0)
    scale(scaleX,scaleY)
    translate(-r.CARD_W*.5,-r.CARD_H*.5)
    local saved=respect
    respect=999
    if back then r:drawLockedCardBack(true)
    elseif r.drawBlueCardFace then r:drawBlueCardFace(id) end
    respect=saved
    popMatrix()
end

function DemoEndFilm:drawBuild()
    drawMainMenuPixelBackground(self)
    local W=self.width
    local xs={W*.285,W*.5,W*.715}
    local spread=(self.voices[4].seconds-.3)/3
    for i,id in ipairs(DEMO_BUILD_CARDS) do
        local t=self.shotTime-(.15+(i-1)*spread)
        if t>0 then
            local p=introClamp(t/.28)
            local pop=1+.18*math.sin(math.pi*p)
            local s=DEMO_CARD_SCALE*(.55+.45*p)*pop
            pushStyle();tint(255,255*p)
            self:drawCardFace(id,xs[i],self.height*.52-50,s,s,(i-2)*-2.5,false)
            popStyle()
        end
    end
end

-- 6. KARTY Z ACHIEVEMENTOW -------------------------------------------
local DEMO_CARD_Y_DROP=50   -- karty BUILD i z achievementow 50 px nizej
local DEMO_REVEAL_CARDS={
    {id="free_respect_5",color={97,201,255}},
    {id="free_arena_damage_x2",color={255,200,60}},
    {id="melee_build_damage_x150",color={97,201,255}}
}

function DemoEndFilm:spawnBurst(x,y,color)
    for _=1,46 do
        local a=math.random()*math.pi*2
        local v=380+math.random()*720
        self.particles[#self.particles+1]={x=x,y=y,vx=math.cos(a)*v,vy=math.sin(a)*v,
            life=.55+math.random()*.45,age=0,size=math.random(8,16),c=color}
    end
end

function DemoEndFilm:updateReveal(dt)
    local spread=(self.voices[5].seconds-.2)/3
    self.flipDone=self.flipDone or {}
    for i,card in ipairs(DEMO_REVEAL_CARDS) do
        local start=.2+(i-1)*spread
        if not self.flipDone[i] and self.shotTime>=start+.42 then
            self.flipDone[i]=true
            self:spawnBurst(self.width*({.285,.5,.715})[i],self.height*.52-DEMO_CARD_Y_DROP,card.color)
        end
    end
    if not self.rewardAt and self.shotTime>=self.voices[5].seconds+.15 then
        self.rewardAt=self.shotTime
        self:stopVoice()
        local line=self.voices.reward
        local saved=self.voices[10]
        self.voices[10]=line
        self:playVoice(10)
        self.voices[10]=saved
    end
    for i=#self.particles,1,-1 do
        local p=self.particles[i]
        p.age=p.age+dt
        p.x=p.x+p.vx*dt;p.y=p.y+p.vy*dt
        p.vx=p.vx*.92;p.vy=p.vy*.92-600*dt
        if p.age>=p.life then table.remove(self.particles,i) end
    end
end

function DemoEndFilm:drawReveal()
    drawMainMenuPixelBackground(self)
    local W=self.width
    local xs={W*.285,W*.5,W*.715}
    local spread=(self.voices[5].seconds-.2)/3
    for i,card in ipairs(DEMO_REVEAL_CARDS) do
        local t=self.shotTime-(.2+(i-1)*spread)
        local p=introClamp(t/.42)
        local sx=math.abs(math.cos(math.pi*p))
        local back=p<.5
        self:drawCardFace(card.id,xs[i],self.height*.52-DEMO_CARD_Y_DROP,DEMO_CARD_SCALE*math.max(.02,sx),DEMO_CARD_SCALE,0,back)
    end
    noStroke();rectMode(CENTER)
    for _,p in ipairs(self.particles or {}) do
        local a=255*(1-p.age/p.life)
        fill(p.c[1],p.c[2],p.c[3],a)
        rect(math.floor(p.x/4)*4,math.floor(p.y/4)*4,p.size,p.size)
    end
end

-- 7. SKLEP Z BUTAMI (filmik 2: BLIK czy gotowka, odchodza) -----------
function DemoEndFilm:setupShop()
    local shop=ShoeShopPreview(nil)
    shop.shotTime=0
    self.shop=shop
    self.shopPhase="intro"
    self.shopWalkAt=nil
end

function DemoEndFilm:updateShop(dt)
    local shop=self.shop
    if self.shopPhase=="intro" then
        shop.elapsed=shop.elapsed+dt
        if self.shotTime>=self.voices[6].seconds+.15 then
            self:stopVoice()
            self.line=nil
            self.shopPhase="blik"
            shop:playLine(2)
        end
    elseif self.shopPhase=="blik" then
        local seconds=shop.voices[2].seconds
        if shop.shotTime+dt<seconds then
            -- tylko ruch krokow Izzy'ego z oryginalu (bez przejscia do kwestii 3)
            shop.elapsed=shop.elapsed+dt
            shop.shotTime=shop.shotTime+dt
            local steps=0
            for _,cue in ipairs({1.34,2.02}) do steps=steps+introClamp((shop.shotTime-cue)/.34) end
            shop.izzyStepOffset=12*shop.zoom*steps
        else
            shop.shotTime=seconds+.01
            shop.elapsed=shop.elapsed+dt
            shop.walkStartedAt=shop.elapsed
            self.shopPhase="walk"
            self.shopWalkAt=self.shotTime
        end
    else
        shop.elapsed=shop.elapsed+dt
    end
end

function DemoEndFilm:drawShop()
    local shop=self.shop
    -- ShoeShopPreview:draw rysuje tez swoj przycisk pominiecia i napis.
    shop.fading=false
    shop:draw()
end

-- 8. BIEG EKIPY + "O JEZU... MOJA PIKAWA" ----------------------------
function DemoEndFilm:updateCrew(dt)
    if not self.tickerAt and self.shotTime>=self.voices[7].seconds+.2 then
        self.tickerAt=self.shotTime
        self:playVoice(8)
    end
end

function DemoEndFilm:drawCrewShot()
    if self.tickerAt then
        EstateRunPreview.drawTiles(self,self.crewStopScroll or 0)
        drawStoryAtmosphere(self,true)
        BonusFilm.drawCrew(self,self.width*.5,"stand",1)
    else
        local scroll=math.floor(self.shotTime*ESTATE_SCROLL_SPEED)%ESTATE_TILE_WIDTH
        self.crewStopScroll=scroll
        EstateRunPreview.drawTiles(self,scroll)
        drawStoryAtmosphere(self,true)
        BonusFilm.drawCrew(self,self.width*.5,"run",1)
    end
end

-- 9. EKRAN ZAKUPU -----------------------------------------------------
function DemoEndFilm:setupBuy()
    self:playVoice(9)            -- "Wyskakuj z gotowki, ziom! Ekipa czeka!"
    self.musicId="storytheme_07_12" -- ekran zakupu: muzyka z filmiku 10
    self.captionY=self.height-115 -- napis nad logo, nie na nim
    self.logo,self.logoW,self.logoH=GameTitleLogo.load()
    self.buyButton={x=self.width*.5,y=self.height*.36,w=1240,h=150}
    self.menuButton={x=self.width*.5,y=self.height*.17,w=520,h=120}
    self.buyMessage=nil
end

function DemoEndFilm:drawBuy()
    drawMainMenuPixelBackground(self)
    local W,H=self.width,self.height
    local t=self.shotTime
    pushStyle()
    spriteMode(CENTER)
    if self.logo then
        sprite(self.logo,W*.5,H*.70,self.logoW,self.logoH)
    end
    local pulse=1+.035*math.sin(t*4)
    local b=self.buyButton
    rectMode(CENTER);noStroke()
    fill(235,25,35)
    rect(b.x,b.y,b.w*pulse,b.h*pulse)
    font("VCROSDMono");textMode(CENTER)
    fill(255);fontSize(66*pulse)
    local price=(FullGame and FullGame.displayPrice and FullGame.displayPrice())
        or (self.en and DEMO_PRICE_EN or DEMO_PRICE_PL)
    local label=(self.en and "UNLOCK FULL GAME - " or "ODBLOKUJ PELNA GRE - ")..price
    if self.buying then label=self.en and "PLEASE WAIT..." or "CHWILECZKE..." end
    text(label,b.x,b.y)
    local m=self.menuButton
    fill(255);rect(m.x,m.y,m.w,m.h)
    fill(0);fontSize(64);text("MENU",m.x,m.y)
    if self.buyMessage then
        fill(255,220,90);fontSize(46)
        text(self.buyMessage,W*.5,H*.26)
    end
    if self.thanksAt then
        -- Po zakupie: 2 s podziekowania na calym ekranie.
        local a=255*introClamp((self.elapsed-self.thanksAt)/.25)
        rectMode(CORNER);fill(0,0,0,a*.85);rect(0,0,W,H)
        fill(235,25,35,a);fontSize(150)
        text(self.en and "THANKS!" or "DZIEKI!",W*.5,H*.58)
        fill(255,255,255,a);fontSize(80)
        text(self.en and "FULL GAME UNLOCKED" or "GRA ODBLOKOWANA",W*.5,H*.42)
    end
    popStyle()
end

-- Zakup przez Google Play (FullGame w Main.lua). Wynik przychodzi z opoznieniem.
function DemoEndFilm:updateBuy(dt)
    if self.thanksAt then
        if self.elapsed-self.thanksAt>=2.0 then
            self.purchased=true
            self:finish()
        end
        return
    end
    if not self.buying or not FullGame then return end
    FullGame.poll()
    if FullGame.isOwned() then
        self.buying=false
        self.buyMessage=nil
        self.thanksAt=self.elapsed
        self:stopVoice()
        self.line=nil
        return
    end
    if FullGame.seq==self.buySeq then return end
    local st=FullGame.status
    if st=="cancel" then
        self.buying=false
    elseif st=="pending" then
        self.buying=false
        self.buyMessage=self.en and "PAYMENT PENDING - THE GAME UNLOCKS WHEN IT CLEARS"
            or "PLATNOSC W TOKU - GRA ODBLOKUJE SIE PO JEJ ZAKSIEGOWANIU"
    elseif st=="error" or st=="unavailable" then
        self.buying=false
        self.buyMessage=self.en and "GOOGLE PLAY UNAVAILABLE - TRY AGAIN LATER"
            or "GOOGLE PLAY NIEDOSTEPNY - SPROBUJ POZNIEJ"
    end
end

local function demoInside(t,b)
    return t.x>=b.x-b.w*.5 and t.x<=b.x+b.w*.5 and t.y>=b.y-b.h*.5 and t.y<=b.y+b.h*.5
end

function DemoEndFilm:touchBuy(touch)
    if touch.state~=BEGAN then return end
    if self.thanksAt then return end
    if demoInside(touch,self.buyButton) then
        if self.buying then return end
        if gameAudioMenuClick then gameAudioMenuClick() end
        if FullGame and FullGame.canBuy and FullGame.canBuy() then
            self.buyMessage=nil
            self.buying=true
            self.buySeq=FullGame.buy()
        elseif self.options.onBuy then
            self.options.onBuy(self)
        else
            -- TEST (Codea): platnosci jeszcze nie ma.
            self.buyMessage=self.en and "TEST: GOOGLE PAY WINDOW WILL OPEN HERE" or "TEST: TU OTWORZY SIE OKNO PLATNOSCI GOOGLE"
        end
    elseif demoInside(touch,self.menuButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:finish()
    end
end

------------------------------------------------
-- Petla
------------------------------------------------
function DemoEndFilm:update(dt)
    if self.closed then return end
    dt=math.max(0,math.min(dt or 0,.12))
    self.elapsed=self.elapsed+dt
    if self.sub then
        self.sub:update(dt)
        return
    end
    self.shotTime=self.shotTime+dt
    if self.line then self.lineTime=(self.lineTime or 0)+dt end
    local s=self.shot
    if s=="chase" then self:updateChase(dt)
    elseif s=="bag" then self:updateBag(dt)
    elseif s=="map" then self:updateMap(dt)
    elseif s=="reveal" then self:updateReveal(dt)
    elseif s=="shop" then self:updateShop(dt)
    elseif s=="crew" then self:updateCrew(dt)
    elseif s=="buy" then self:updateBuy(dt) end
    if s~="buy" and self.shotTime>=self:shotLength()+INTRO_FADE then
        self:startShot(self.shotIndex+1)
    end
end

function DemoEndFilm:draw()
    clearScreenBlack()
    if self.closed then return end
    if self.sub then
        self.sub:draw()
    else
        if self.shot=="chase" or self.shot=="crew" then
            drawStoryBackground(self)
        end
        pushStyle()
        noSmooth();noTint();spriteMode(CENTER)
        local s=self.shot
        if s=="chase" then self:drawChase()
        elseif s=="bag" then self:drawBag()
        elseif s=="map" then self:drawMap()
        elseif s=="build" then self:drawBuild()
        elseif s=="reveal" then self:drawReveal()
        elseif s=="shop" then self:drawShop()
        elseif s=="crew" then self:drawCrewShot()
        elseif s=="buy" then self:drawBuy() end
        popStyle()
        pushStyle()
        if s~="shop" or self.shopPhase=="intro" then self:drawLineCaption() end
        self:drawFade()
        popStyle()
    end
    if self.shot~="buy" and self.shot~="shop" then
        pushStyle()
        CutsceneSkip:draw(self.elapsed,self.en)
        popStyle()
    end
end

function DemoEndFilm:touched(touch)
    if self.shot=="buy" then
        self:touchBuy(touch)
        return true
    end
    if CutsceneSkip:hit(touch,self.elapsed) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self:stopVoice()
        if self.shop then self.shop:stopVoice() end
        if self.sub and self.sub.stopNarration then self.sub:stopNarration() end
        self:startShot(9)
    end
    return true
end

CampaignFilms.demoEnd = function(onFinished,options) return DemoEndFilm(onFinished,options) end


-- TEST DEMO (Codea): przycisk FINAL / END STORY w menu FILMIKI odtwarza filmik KONIEC DEMO.
-- Po testach ustawic false (albo usunac) - wtedy wraca scena finalowa.
DEMO_FILM_TEST = false
if DEMO_FILM_TEST then
    CampaignFilms.bonus = function(onFinished) return DemoEndFilm(onFinished) end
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


------------------------------------------------------------------
-- SAMOUCZEK "JAK GRAC" (GameTutorial)
-- Prawdziwa walka w trybie pokazowym: staly uklad reki, gra stoi
-- w waznych momentach, lapka zagrywa karty sztucznym dotykiem,
-- napisy wylatuja od Izziego i czekaja na DALEJ.
-- Zaczepy w Main.lua: draw (dt), draw (nakladka), touched.
-- Punkty 1-11 wg docs/PLAN_SAMOUCZEK.md.
------------------------------------------------------------------
GameTutorial = GameTutorial or {active=false}
local GT = GameTutorial

-- Czubek palca w PNG tutorial_hand (248x248), od lewego gornego rogu.
GT.HAND_W = 248
GT.HAND_TIP_X = 24
GT.HAND_TIP_Y = 52.8

GT.CAPTION_SIZE = 88
GT.CAPTION_LINE = 106
GT.CAPTION_X = 1280
GT.CAPTION_Y = 700
GT.NEXT_BOX = {x=2300,y=175,w=380,h=130}
GT.SKIP_BOX = {x=260,y=175,w=380,h=130}
GT.TOUCH_ID = 9001
GT.AUTO_LINE = 2.5

-- Kolory klas: napis (jasny) i apla (ciemniejsza).
GT.CLASS_TEXT = {
    BLEED = {255,45,45}, MELEE = {80,130,255}, TANK = {70,210,70},
    RANGED = {255,205,0}, SUPPORT = {195,100,255}
}
GT.CLASS_PLATE = {
    BLEED = {210,20,30}, MELEE = {35,60,190}, TANK = {20,130,20},
    RANGED = {225,165,0}, SUPPORT = {140,40,190}
}

-- Plansze taktyczne: kolejnosc, karty (id hero) i napisy.
GT.BOARDS = {
    {cls="RANGED",  heroes={"sebix","ojciec","franco"}},
    {cls="TANK",    heroes={"sasha","szajba"}},
    {cls="BLEED",   heroes={"wariat","krakowiak"}},
    {cls="SUPPORT", heroes={"maria","anna"}},
    {cls="MELEE",   heroes={"chudy","jobless","alberto"}}
}

GT.TEXT = {
    PL = {
        title = "JAK GRAC",
        next = "DALEJ", skip = "POMIN", yes = "TAK", no = "NIE",
        skipQ = {"POMINAC SAMOUCZEK?", "NIE ZOBACZYSZ GO", "JUZ WIECEJ."},
        aDmg = {"TO JEST DMG,", "CZYLI SILA CIOSU."},
        aHp = {"TO JEST HP,", "CZYLI ZYCIE."},
        aRsp = {"TO JEST RESPEKT,", "CZYLI KOSZT KARTY."},
        aBand = {"A TO JEST", {"KOLOR KLASY.", "TANK"}},
        respect = {"TO JEST RESPEKT.", "TYM PLACISZ", "ZA SWOJA EKIPE."},
        cost = {"TYLE KOSZTUJE", "ZAGRANIE TEJ KARTY."},
        drag = {"PRZECIAGNIJ KARTE", "NA ARENE, A HERO", "RUSZY DO WALKI."},
        moreCards = {"JESLI MASZ RESPEKT,", "MOZESZ ZAGRAC", "INNE KARTY."},
        order = {"NASZA EKIPA", "ROBI PORZADEK."},
        build = {"KARTY BUILD ROZWIJAJA", "HERO DANEJ KLASY."},
        classColor = {"KOLOR KARTY = KLASA HERO."},
        stats = {
            "ZMIENIAJA ONE:",
            {seg = {{"DMG", "SILE,"}, {"HP", "ZYCIE,"}}},
            {seg = {{"SPD", "SZYBKOSC CIOSU,"}}},
            {seg = {{"R", "CENE,"}, {"OVR", "ZASIEG."}}}
        },
        buildCost = {"KOSZT KARTY BUILD", "TO 3 RESPEKT."},
        gold1 = {"KARTY GOLD", "ZAGRASZ ZA FREE."},
        gold2 = {"ZMIENIAJA ONE", "WSZYSTKICH HERO."},
        gold3 = {"POPATRZ, JAK", "ROSNIE HP."},
        blue1 = {"KARTY BLUE", "TEZ SA ZA FREE."},
        blue2 = {"MAJA OGOLNY EFEKT."},
        tactic1 = {"KARTY TAKTYKI: MAX 3.", "KAZDA ZAGRASZ", "RAZ NA CALY RUN."},
        tactic2 = {"TA KARTA", "SKOPIUJE TWOJ TEAM."},
        goal1 = {"CELEM GRY JEST", "PRZETRWAC 4 FALE,"},
        goal2 = {"ROZBIC BRAME"},
        goal3 = {"I ZDOBYC TERYTORIUM!"},
        deck1 = {"TU SA KARTY W TALII,", "A OBOK POLEGLI HERO."},
        deck2 = {"GDY TALIA SIE SKONCZY,", "POLEGLI WRACAJA DO GRY."},
        life = {"TU MASZ MOJE ZYCIE...", "NIE POZWOL MI ZGINAC!"},
        boardText = {
            RANGED = {"MASZ W EKIPIE RANGEROW.", "UZYJ ICH PRZECIW", "ICH RANGEROM."},
            TANK = {"TWOJE TANKI", "ROZBIJAJA BLOKADY I MURY."},
            BLEED = {"TWOI NOZOWNICY", "ZATRZYMUJA ICH BIEGACZY."},
            SUPPORT = {"DZIEWCZYNY Z SUPPORTU", "POMAGAJA NA ARENIE."},
            MELEE = {"MELEE TEZ SA WAZNI.", "UZUPELNIAJA EKIPE."}
        },
        ready = {"POKAZ, JAKI Z CIEBIE", "CHULIGAN!!!"},
        kickoff = {"CZAS NA ROZROBE!"},
        once = "TEN SAMOUCZEK POJAWIA SIE TYLKO RAZ"
    },
    EN = {
        title = "HOW TO PLAY",
        next = "NEXT", skip = "SKIP", yes = "YES", no = "NO",
        skipQ = {"SKIP THE TUTORIAL?", "YOU WON'T SEE IT", "AGAIN."},
        aDmg = {"THIS IS DMG,", "THE HIT DAMAGE."},
        aHp = {"THIS IS HP,", "THE HEALTH."},
        aRsp = {"THIS IS RESPECT,", "THE CARD COST."},
        aBand = {"AND THIS IS", {"THE CLASS COLOR.", "TANK"}},
        respect = {"THIS IS RESPECT.", "YOU PAY WITH IT", "FOR YOUR CREW."},
        cost = {"THIS IS WHAT IT COSTS", "TO PLAY THIS CARD."},
        drag = {"DRAG THE CARD", "ONTO THE ARENA,", "AND YOUR HERO JOINS IN."},
        moreCards = {"IF YOU HAVE RESPECT,", "YOU CAN PLAY", "MORE CARDS."},
        order = {"OUR CREW", "CLEANS UP."},
        build = {"BUILD CARDS LEVEL UP", "HEROES OF ONE CLASS."},
        classColor = {"CARD COLOR = HERO CLASS."},
        stats = {
            "THEY CHANGE:",
            {seg = {{"DMG", "DAMAGE,"}, {"HP", "HEALTH,"}}},
            {seg = {{"SPD", "HIT SPEED,"}}},
            {seg = {{"R", "COST,"}, {"OVR", "RANGE."}}}
        },
        buildCost = {"A BUILD CARD COSTS", "3 RESPECT."},
        gold1 = {"GOLD CARDS", "ARE FREE TO PLAY."},
        gold2 = {"THEY CHANGE", "ALL YOUR HEROES."},
        gold3 = {"WATCH THE HP", "GO UP."},
        blue1 = {"BLUE CARDS", "ARE FREE TOO."},
        blue2 = {"THEY HAVE A", "GENERAL EFFECT."},
        tactic1 = {"TACTIC CARDS: MAX 3.", "EACH CAN BE PLAYED", "ONCE PER RUN."},
        tactic2 = {"THIS ONE", "COPIES YOUR TEAM."},
        goal1 = {"YOUR GOAL IS TO", "SURVIVE 4 WAVES,"},
        goal2 = {"SMASH THE GATE"},
        goal3 = {"AND TAKE THE TURF!"},
        deck1 = {"HERE ARE YOUR DECK CARDS", "AND YOUR FALLEN HEROES."},
        deck2 = {"WHEN THE DECK RUNS OUT,", "THE FALLEN COME BACK."},
        life = {"THIS IS MY LIFE...", "DON'T LET ME DIE!"},
        boardText = {
            RANGED = {"YOU'VE GOT RANGERS.", "USE THEM AGAINST", "THEIR RANGERS."},
            TANK = {"YOUR TANKS", "SMASH BLOCKADES AND WALLS."},
            BLEED = {"YOUR KNIFE GUYS", "STOP THEIR RUNNERS."},
            SUPPORT = {"THE SUPPORT GIRLS", "HELP OUT ON THE ARENA."},
            MELEE = {"MELEE GUYS MATTER TOO.", "THEY ROUND OUT THE CREW."}
        },
        ready = {"SHOW THEM WHAT", "A HOOLIGAN YOU ARE!!!"},
        kickoff = {"TIME TO KICK OFF!"},
        once = "THIS TUTORIAL SHOWS ONLY ONCE"
    }
}

local function gtClamp(v) return math.max(0, math.min(1, v)) end
local function gtEaseOut(t) t = gtClamp(t); return 1 - (1 - t) * (1 - t) end
local function gtEaseInOut(t) t = gtClamp(t); return t * t * (3 - 2 * t) end
local function gtBack(t)
    t = gtClamp(t)
    local c = 1.6
    return 1 + (c + 1) * (t - 1) ^ 3 + c * (t - 1) ^ 2
end
local GT_OUTLINE = {{-4,0},{4,0},{0,-4},{0,4},{-3,-3},{3,3},{-3,3},{3,-3}}

function GT:lang()
    local en = Localization and Localization.currentLanguage == "EN"
    return en and self.TEXT.EN or self.TEXT.PL
end

function GT:handImage()
    if self._hand == nil then
        local ok, img = pcall(function() return readImageCompat(asset["tutorial_hand"]) end)
        self._hand = (ok and img) or false
    end
    return self._hand or nil
end

------------------------------------------------------------------
-- OSLONY: samouczek nie nalicza achievementow, statystyk,
-- zuzycia TACTICAL ani wygranej areny.
------------------------------------------------------------------
function GT:installGuards()
    self.guards = {}
    local am = achievementManager
    if am then
        self.guards.am = am
        am.add = function(s, metric) return s:getCounter(metric) end
        am.setCounter = function(s, metric) return s:getCounter(metric) end
        am.complete = function() return false end
    end
    if saveManager then
        self.guards.sm = saveManager
        saveManager.markTacticalUsed = function() return true end
    end
    if PlaytestStats and PlaytestStats.add then
        self.guards.psAdd = PlaytestStats.add
        PlaytestStats.add = function() end
    end
    if startStageClearIfNeeded then
        self.guards.stageClear = startStageClearIfNeeded
        startStageClearIfNeeded = function() return false end
    end
end

function GT:removeGuards()
    local g = self.guards
    if not g then return end
    if g.am then g.am.add, g.am.setCounter, g.am.complete = nil, nil, nil end
    if g.sm then g.sm.markTacticalUsed = nil end
    if g.psAdd then PlaytestStats.add = g.psAdd end
    if g.stageClear then startStageClearIfNeeded = g.stageClear end
    self.guards = nil
end

------------------------------------------------------------------
-- START / KONIEC
------------------------------------------------------------------
function GT:start(onDone)
    self.onDone = onDone
    resetBattleRunForTeamSelect("STANDARD")
    developerBossTestActive = false
    activeMapBattleNodeId = nil
    activeMapBattleNodeType = "tutorial"
    activeMapBattleTier = 1
    activeMapBattleColumn = 1
    activeNormalFightScenarioFamily = "TUTORIAL"

    -- Talia: hero z reki + Bimber jako pierwsza dobierana karta.
    selectedBattleHeroDeck = {"ojciec","sebix","sasha","maria","wariat","chudy","chudy","jobless",
        "sebix","sasha","maria","wariat"}
    selectedBattleHeroes = getUniqueHeroIds(selectedBattleHeroDeck)
    selectedBattleTacticCards = {"tactical_army"}
    selectedBattleBlueDeck = selectedBattleTacticCards

    -- 4 fale tylko na liczniku; wrogow wypuszcza sam samouczek.
    LEVEL_1_WAVES = {}
    for i = 1, 4 do
        LEVEL_1_WAVES[i] = {enemies={pala=1}, spawnInterval=.5, nextDelay=1, overlapLiving=0}
    end
    setupBattleHeroButtons()
    levelWaveWaitTimer = 99999

    local dm = battleDeckManager
    local function card(kind, id)
        local c = dm:makeCard(kind, id)
        c.lockRemaining = 0
        return c
    end
    dm.hand = {
        card("hero", "sebix"),
        card("blue", "free_quick_street"),
        card("hero", "sasha"),
        card("blue", "free_arena_hp_x15"),
        card("hero", "maria"),
        card("hero", "wariat"),
        card("blue", "tank_build_damage_x125")
    }
    -- Bimber wchodzi jako pierwszy po zagraniu Kozla.
    if dm.heroDrawPile then
        for i = #dm.heroDrawPile, 1, -1 do
            if dm.heroDrawPile[i] == "ojciec" then table.remove(dm.heroDrawPile, i) end
        end
        table.insert(dm.heroDrawPile, "ojciec")
        table.insert(dm.heroDrawPile, 1, "ojciec")
    end
    for k in pairs(heroCooldownRemaining or {}) do heroCooldownRemaining[k] = 0 end

    if GameArenaOpeningVoice then GameArenaOpeningVoice.pending = false end
    if izzy then
        izzy.x = izzy.homeX or izzy.x
        izzy.state = "stand"
        izzy.isMoving = false
        izzy.facing = 1
    end
    if IzzyArenaStart then IzzyArenaStart.arena, IzzyArenaStart.izzy = enemies, izzy end
    -- 3 respektu na start: starczy na Kozla, kolejnych hero i BUILD.
    respect = 3

    self:installGuards()

    gameState = "battle"
    self.active = true
    self.frozen = true
    self.phase = "title"
    self.phaseTime = 0
    self.phaseStep = 0
    self.time = 0
    self.caption = nil
    self.oldCaptions = {}
    self.nextVisible = false
    self.nextTime = 0
    self.waitNext = nil
    self.skipAsk = false
    self.hand = {x = GAME_W + 300, y = 300, alpha = 0, pressed = false}
    self.handFrom = nil
    self.handFade = false
    self.act = nil
    self.anat = nil
    self.ring = nil
    self.board = nil
    self.feeding = false
    self.spawnQueue = {}
    self.firstEthan = nil
    return true
end

function GT:finish(skipped)
    if not self.active then return end
    self:releaseAnatomy()
    self:releaseFakeTouch()
    self.active = false
    self.frozen = false
    self.board = nil
    self.act = nil
    self:removeGuards()
    resetBattleRunForTeamSelect()
    if resetRunDevelopment then resetRunDevelopment() end
    if stopIzzyVoice then stopIzzyVoice() end
    local done = self.onDone
    self.onDone = nil
    if done then done(skipped == true) end
end

------------------------------------------------------------------
-- SZTUCZNY DOTYK (lapka gra jak palec gracza)
------------------------------------------------------------------
function GT:fakeTouch(state, gx, gy)
    self.feeding = true
    local sx = GAME_VIEW_X + gx * GAME_SCALE
    local sy = GAME_VIEW_Y + gy * GAME_SCALE
    pcall(touched, {x = sx, y = sy, state = state, id = self.TOUCH_ID, tapCount = 1, deltaX = 0, deltaY = 0})
    self.feeding = false
end

function GT:releaseFakeTouch()
    local a = self.act
    if a and a.down then
        self:fakeTouch(ENDED, a.x, a.y)
        a.down = false
    end
end

------------------------------------------------------------------
-- NAPISY OD IZZIEGO
-- Linia: "tekst" albo {"tekst", "KLASA"/"HP"/"DMG"/...} (kolor/ikona).
------------------------------------------------------------------
function GT:say(lines, opts)
    if self.caption then
        self.caption.fading = 0
        table.insert(self.oldCaptions, self.caption)
    end
    opts = opts or {}
    local sx, sy = 400, 640
    if izzy then sx, sy = izzy.x or sx, (izzy.y or 400) + 250 end
    local x, y = opts.x or self.CAPTION_X, opts.y or self.CAPTION_Y
    if opts.still then sx, sy = x, y end
    self.caption = {lines = lines, t = 0, sx = sx, sy = sy, x = x, y = y, small = opts.small}
    self.nextVisible = false
end

function GT:clearCaption()
    if self.caption then
        self.caption.fading = 0
        table.insert(self.oldCaptions, self.caption)
        self.caption = nil
    end
end

function GT:showNext()
    if not self.nextVisible then
        self.nextVisible = true
        self.nextTime = 0
    end
end

------------------------------------------------------------------
-- LAPKA
------------------------------------------------------------------
function GT:moveHand(tx, ty, duration)
    local h = self.hand
    self.handFade = false
    self.handFrom = {x = h.x, y = h.y, tx = tx, ty = ty, t = 0, d = duration or .6}
end

-- Lapka pojawia sie (z boku, gdy byla schowana) i jedzie do celu.
function GT:pointAt(tx, ty)
    local h = self.hand
    if h.alpha <= 0 then h.x, h.y = tx + 420, ty - 260 end
    self:moveHand(tx, ty, .7)
end

function GT:updateHand(dt)
    local h = self.hand
    if self.handFade or self.board then
        h.alpha = math.max(0, h.alpha - dt * 700)
    else
        h.alpha = math.min(255, h.alpha + dt * 900)
    end
    local m = self.handFrom
    if m then
        m.t = m.t + dt
        local p = gtEaseInOut(m.t / m.d)
        h.x = m.x + (m.tx - m.x) * p
        h.y = m.y + (m.ty - m.y) * p
        if m.t >= m.d then self.handFrom = nil end
    end
end

function GT:handArrived()
    return self.handFrom == nil
end

------------------------------------------------------------------
-- POZYCJE NA EKRANIE
------------------------------------------------------------------
function GT:respectTarget()
    if respectHUD and respectHUD.getCurrentNumberPosition then
        local x, y = respectHUD:getCurrentNumberPosition()
        return x + 62, y - 30
    end
    return 460, 1030
end

function GT:waveTarget()
    local s = stageHUD
    if s and s.waveBoardLeft then
        return s.waveBoardLeft + (s.waveCurrentLocalX or 90) + 40,
            GAME_H - (s.waveBoardTopH + (s.waveCurrentLocalH or 176)) - 20
    end
    return 2030, 975
end

function GT:gateTarget()
    if stageHUD and stageHUD.getPercentCenter then
        local x, y = stageHUD:getPercentCenter()
        return x - 95, y - 25
    end
    return 2390, 1220
end

function GT:cardsTarget()
    local s = stageHUD
    if s and s.cardsBoardCenterX then
        local left = s.cardsBoardCenterX - s.universalBoardW * .5
        local topH = s.universalBoardCenterH - s.universalBoardH * .5
        return left + s.cardsDeckLocalX + 10, GAME_H - (topH + s.cardsNumberLocalH) - 62
    end
    return 1600, 1010
end

-- Niebieska liczba poleglych hero (lapka ponizej, liczba widoczna).
function GT:fallenTarget()
    if stageHUD and stageHUD.getCardsUsedNumberPosition then
        local x, y = stageHUD:getCardsUsedNumberPosition()
        return x + 10, y - 62
    end
    return 1760, 1000
end

function GT:lifeTarget()
    if stageHUD and stageHUD.getIzzyLifeBarTarget then
        local x, y = stageHUD:getIzzyLifeBarTarget()
        return x, y - 25
    end
    return 1000, 1250
end

function GT:findHandSlot(kind, id)
    local hand = battleDeckManager and battleDeckManager:getHand() or {}
    for slot = 1, 8 do
        local c = hand[slot]
        if c and c.kind == kind and (id == nil or c.id == id) then return slot, c end
    end
    return nil
end

-- Najtansza gotowa karta MELEE na rece.
function GT:findMeleeSlot()
    local hand = battleDeckManager and battleDeckManager:getHand() or {}
    local best, bestCost
    for slot = 1, 8 do
        local c = hand[slot]
        if c and c.kind == "hero" and (c.lockRemaining or 0) <= 0
            and HeroCardTestData and HeroCardTestData.getHero then
            local h = HeroCardTestData.getHero(c.id)
            if h and h.className == "MELEE" then
                local cost = getHeroRespectCost and getHeroRespectCost(c.id) or 1
                if not bestCost or cost < bestCost then best, bestCost = slot, cost end
            end
        end
    end
    return best
end

-- Punkt chwytu karty: nisko, przy nazwie, zeby lapka nie zaslaniala kosztu.
function GT:cardGrab(slot)
    if not battleCardHUD or not slot then return nil end
    local x, y = battleCardHUD:getCardVisualPose(slot)
    if not x then return nil end
    return x - 40, math.max(14, y - 90)
end

function GT:tacticGrab()
    local hud = battleCardHUD
    if not hud or not hud.tacticalSlots then return nil end
    for i, slot in ipairs(hud.tacticalSlots) do
        if slot and not slot.used then
            local x, y = hud:getTacticalVisualTransform(slot, i)
            return x, y - 20, i
        end
    end
    return nil
end

------------------------------------------------------------------
-- ZAGRANIE KARTY LAPKA
-- spec = {kind,id,target={x,y}, hold=true -> czeka na act.release}
------------------------------------------------------------------
function GT:playCard(spec)
    self.act = {kind = spec.kind, id = spec.id, target = spec.target or {760, 470},
        hold = spec.hold, step = 0, t = 0, onHeld = spec.onHeld, onDone = spec.onDone,
        fade = spec.fade ~= false}
end

-- Zwolnienie trzymanej karty; po zagraniu wywola onDone.
function GT:releaseHeld(onDone)
    local a = self.act
    if a then
        a.release = true
        a.onDone = onDone
    elseif onDone then
        onDone(false)
    end
end

function GT:actGrabPoint(a)
    if a.kind == "tactic" then
        local x, y = self:tacticGrab()
        return x, y
    end
    local slot
    if a.kind == "melee" then slot = self:findMeleeSlot()
    else slot = self:findHandSlot(a.kind, a.id) end
    a.slot = slot
    return self:cardGrab(slot)
end

function GT:updateAct(dt)
    local a = self.act
    if not a then return end
    a.t = a.t + dt
    local hud = battleCardHUD
    if a.step == 0 then
        local x, y = self:actGrabPoint(a)
        if not x then
            -- Karty nie ma (jeszcze): czekamy, po 6 s rezygnujemy.
            if a.t > 6 then
                self.act = nil
                if a.onDone then a.onDone(false) end
            end
            return
        end
        self:pointAt(x, y)
        a.step, a.t = 1, 0
    elseif a.step == 1 then
        if not self:handArrived() then return end
        if hud and hud.handTransition then return end
        local x, y = self:actGrabPoint(a)
        if not x then a.step, a.t = 0, 0; return end
        self.hand.x, self.hand.y = x, y
        self.hand.pressed = true
        a.sx, a.sy, a.x, a.y, a.down = x, y, x, y, true
        if a.slot and battleDeckManager then
            local c = battleDeckManager:getHand()[a.slot]
            a.cardId = c and c.id
        end
        self:fakeTouch(BEGAN, x, y)
        a.step, a.t = 2, 0
    elseif a.step == 2 then
        -- Wyciagniecie karty o ~75 px (taktyka u gory: w dol).
        local p = gtEaseOut(a.t / .35)
        local dir = a.kind == "tactic" and -1 or 1
        a.x, a.y = a.sx, a.sy + 75 * p * dir
        self:fakeTouch(MOVING, a.x, a.y)
        self.hand.x, self.hand.y = a.x, a.y
        if a.t >= .35 then
            if a.hold then
                a.step = 3
                if a.onHeld then a.onHeld() end
            else
                a.step, a.t = 4, 0
            end
        end
    elseif a.step == 3 then
        if a.release then a.step, a.t = 4, 0 end
    elseif a.step == 4 then
        if (a.kind == "hero" or a.kind == "melee") and a.cardId then
            local cost = getHeroRespectCost and getHeroRespectCost(a.cardId) or 0
            if (respect or 0) < cost then respect = cost end
        elseif a.kind == "blue" and a.id and a.id:find("_build_") then
            if (respect or 0) < 3 then respect = 3 end
        end
        a.px, a.py = a.x, a.y
        a.step, a.t = 5, 0
    elseif a.step == 5 then
        local dur = .9
        local p = gtEaseInOut(a.t / dur)
        local tx, ty = a.target[1], a.target[2]
        local up = gtEaseOut(math.min(1, p * 1.8))
        a.x = a.px + (tx - a.px) * p
        a.y = a.py + (ty - a.py) * up
        self:fakeTouch(MOVING, a.x, a.y)
        self.hand.x, self.hand.y = a.x, a.y
        if a.t >= dur then
            self:fakeTouch(ENDED, a.x, a.y)
            a.down = false
            self.hand.pressed = false
            if a.fade then self.handFade = true end
            self.act = nil
            self.ring = nil
            if a.onDone then a.onDone(true) end
        end
    end
end

------------------------------------------------------------------
-- WROGOWIE (samouczek wypuszcza ich sam, brama otwiera sie sama)
------------------------------------------------------------------
local GT_SPAWN = {
    ethan = function(i) return spawnTestEthan and spawnTestEthan(i) end,
    byk = function(i) return spawnTestByk and spawnTestByk(i) end,
    london = function(i) return spawnTestLondon and spawnTestLondon(i) end,
    pavel = function(i) return spawnTestPavel and spawnTestPavel(i) end
}

function GT:spawnEnemy(kind, index)
    local before = #(enemies or {})
    local fn = GT_SPAWN[kind]
    if fn then pcall(fn, index or 1) end
    local list = enemies or {}
    if #list > before then return list[#list] end
    return nil
end

-- Kolejka wrogow: {{kind, opoznienie do nastepnego}, ...}
function GT:queueEnemies(list)
    self.spawnQueue = {}
    for i, e in ipairs(list) do self.spawnQueue[i] = {kind = e[1], delay = e[2] or .8} end
    self.spawnTimer = 0
    self.spawnIndex = 0
end

function GT:updateSpawns(dt)
    local q = self.spawnQueue
    if not q or #q == 0 then return end
    self.spawnTimer = (self.spawnTimer or 0) - dt
    if self.spawnTimer > 0 then return end
    local e = table.remove(q, 1)
    self.spawnIndex = (self.spawnIndex or 0) + 1
    local unit = self:spawnEnemy(e.kind, ((self.spawnIndex - 1) % 4) + 1)
    if unit and e.kind == "ethan" and not self.firstEthan then self.firstEthan = unit end
    self.spawnTimer = e.delay
end

local function gtAlive(u)
    return u and not u.removed and u.isAlive and u:isAlive()
end

function GT:livingEnemies()
    local n = 0
    for _, e in ipairs(enemies or {}) do
        if gtAlive(e) then n = n + 1 end
    end
    return n
end

------------------------------------------------------------------
-- ZACZEPY Z MAIN.LUA
------------------------------------------------------------------
-- Wywolywane raz na klatke w walce; zwraca dt dla logiki walki.
function GT:battleDt(dt)
    if not self.active then return dt end
    dt = dt or 0
    self:update(dt)
    if not self.active then return dt end
    -- Izzy w samouczku nie moze zginac.
    if izzy and izzy.maxHP and izzy.hp and izzy.hp < izzy.maxHP * .6 then izzy.hp = izzy.maxHP * .6 end
    if self.frozen then
        if izzy and izzy.updateIdleAnimation and izzy.state == "stand" then izzy:updateIdleAnimation(dt) end
        if battleCardHUD and battleCardHUD.update then battleCardHUD:update(dt) end
        -- Lecace -RSP / +RSP koncza lot takze w pauzie.
        if respectHUD and respectHUD.update then respectHUD:update(dt) end
        return 0
    end
    return dt
end

-- Wszystkie prawdziwe dotkniecia ida do samouczka (DALEJ / POMIN).
function GT:touched(touch)
    if not self.active or self.feeding then return false end
    if touch.state ~= BEGAN then return true end
    local gt = gameTouch(touch)
    local function inside(b, scaleV)
        scaleV = scaleV or 1
        return math.abs(gt.x - b.x) <= b.w * .5 * scaleV and math.abs(gt.y - b.y) <= b.h * .5 * scaleV
    end
    if self.skipAsk then
        if inside({x = 1080, y = 560, w = 300, h = 120}) then
            self.skipAsk = false
            self:finish(true)
        elseif inside({x = 1480, y = 560, w = 300, h = 120}) then
            self.skipAsk = false
        end
        return true
    end
    if inside(self.SKIP_BOX, 1.15) then
        self.skipAsk = true
        return true
    end
    if self.nextVisible and self.nextTime > .25 and inside(self.NEXT_BOX, 1.15) then
        self.nextVisible = false
        if playGameSound then pcall(playGameSound, "ui_click") end
        self:onNext()
        return true
    end
    return true
end

------------------------------------------------------------------
-- SCENARIUSZ
-- Kazda faza: krok 0 = wejscie; DALEJ -> waitNext (faza lub funkcja).
------------------------------------------------------------------
function GT:setPhase(name)
    self.phase = name
    self.phaseTime = 0
    self.phaseStep = 0
    self.nextVisible = false
    self.waitNext = nil
end

-- Napis + DALEJ po chwili.
function GT:sayWait(lines, nextPhase, opts)
    self:say(lines, opts)
    self.waitNext = nextPhase
    self.nextAt = self.phaseTime + ((opts and opts.delay) or 1.0)
end

-- DALEJ pojawi sie za "delay" s (czas fazy).
function GT:waitFor(nextPhase, delay)
    self.waitNext = nextPhase
    self.nextAt = self.phaseTime + (delay or .9)
end

function GT:onNext()
    local p = self.waitNext
    if not p then return end
    self.waitNext = nil
    if type(p) == "function" then p() else self:clearCaption(); self:setPhase(p) end
end

function GT:freeze() self.frozen = true end
function GT:unfreeze() self.frozen = false end

function GT:update(dt)
    if self.skipAsk then return end
    self.time = self.time + dt
    self.phaseTime = self.phaseTime + dt
    if self.nextVisible then self.nextTime = self.nextTime + dt end
    if self.caption then self.caption.t = self.caption.t + dt end
    for i = #self.oldCaptions, 1, -1 do
        local c = self.oldCaptions[i]
        c.fading = c.fading + dt
        if c.fading > .35 then table.remove(self.oldCaptions, i) end
    end
    self:updateHand(dt)
    self:updateAct(dt)
    if not self.frozen then self:updateSpawns(dt) end
    if self.ring then self.ring.t = self.ring.t + dt end
    if self.board then self.board.t = self.board.t + dt end

    -- Respekt rosnie, choc reszta gry stoi (tylko na poczatku).
    if self.frozen and (self.phase == "title" or self.phase == "1A" or self.phase == "1B") then
        if updateRespect then updateRespect(dt) end
    end

    local fn = self["phase_" .. self.phase]
    if fn then fn(self, dt, self.phaseTime) end

    if self.waitNext and not self.nextVisible and self.phaseTime >= (self.nextAt or 0) then
        self:showNext()
    end
end

------------------------------------------------------------------
-- PUNKT 1: respekt, koszt, zagranie
------------------------------------------------------------------
GT["phase_title"] = function(self, dt, t)
    if t > 2.6 then self:setPhase("0A") end
end

------------------------------------------------------------------
-- PUNKT 0: OPIS KARTY (karta Kozla wyciagnieta nad reke)
------------------------------------------------------------------
-- Gdzie stoi karta: x jak karta taktyki, y w polowie miedzy taktyka a reka.
function GT:anatomyTarget()
    local hud = battleCardHUD
    local x, topY = 844, 858
    if hud and hud.tacticalSlots and hud.tacticalSlots[1] then
        local tx, ty, _, ts = hud:getTacticalVisualTransform(hud.tacticalSlots[1], 1)
        if tx then x = tx; topY = ty - hud.CARD_H * .5 * (ts or 1) end
    end
    local handTop = 276
    if hud and battleDeckManager then
        for i = 1, #battleDeckManager:getHand() do
            local _, vy = hud:getCardVisualPose(i)
            if vy then handTop = math.max(handTop, vy + hud.CARD_H * .5) end
        end
    end
    return x, (topY + handTop) * .5
end

-- Punkt na karcie (lokalne wspolrzedne karty 260x372, y w gore) -> ekran.
function GT:anatomyPoint(lx, ly)
    local hud = battleCardHUD
    local an = self.anat
    if not hud or not an then return 1280, 600 end
    local cy, s = hud:getDragVisualPose(an.y, hud:getFanY(an.slot))
    local cx = hud.dragX or an.x
    return cx + (lx - hud.CARD_W * .5) * s, cy + (ly - hud.CARD_H * .5) * s
end

function GT:anatomyCaption(lines)
    local hud = battleCardHUD
    local an = self.anat
    local s = (hud and hud.dragScale or 1.25) + .035
    local x = (hud and hud.dragX or 844) + 130 * s + 640
    local cy = an and an.cy or 600
    self:sayWait(lines, nil, {x = x, y = cy + 40})
end

-- Lapka wskazuje punkt na karcie, napis po prawej, DALEJ -> nastepna faza.
local function gtAnatomyPhase(name, lx, ly, key, nextPhase)
    GT["phase_" .. name] = function(self, dt, t)
        if self.phaseStep == 0 then
            self.phaseStep = 1
            self.hand.pressed = false
            self:moveHand(self:anatomyPoint(lx, ly))
            self:anatomyCaption(self:lang()[key])
            self.waitNext = nextPhase
        end
    end
end

GT["phase_0A"] = function(self, dt, t)
    local hud = battleCardHUD
    if self.phaseStep == 0 then
        local slot = self:findHandSlot("hero", "sasha")
        local gx, gy = self:cardGrab(slot)
        if not gx then
            if t > 4 then self:setPhase("1A") end
            return
        end
        self:pointAt(gx, gy)
        self.anat = {slot = slot}
        self.phaseStep = 1
    elseif self.phaseStep == 1 then
        if not self:handArrived() or (hud and hud.handTransition) then return end
        local an = self.anat
        local gx, gy = self:cardGrab(an.slot)
        if not gx then self.anat = nil; self:setPhase("1A"); return end
        an.sx, an.sy, an.x, an.y = gx, gy, gx, gy
        an.oldScale = hud.dragScale
        hud.dragScale = 1.25
        self.hand.x, self.hand.y = gx, gy
        self.hand.pressed = true
        self:fakeTouch(BEGAN, gx, gy)
        an.down = true
        local tx, cy = self:anatomyTarget()
        an.tx, an.cy = tx, cy
        -- Srodek karty = dotyk + uniesienie wizualne.
        an.ty = cy - (hud.dragLiftVisual or 18)
        an.t = 0
        self.phaseStep = 2
    elseif self.phaseStep == 2 then
        local an = self.anat
        an.t = an.t + dt
        local p = gtEaseInOut(an.t / .75)
        an.x = an.sx + (an.tx - an.sx) * p
        an.y = an.sy + (an.ty - an.sy) * p
        self:fakeTouch(MOVING, an.x, an.y)
        self.hand.x, self.hand.y = an.x, an.y
        if an.t >= .75 then
            self.phaseStep = 3
            self:setPhase("0B")
        end
    end
end

-- Pozycje z ukladu karty hero (prawa kolumna: DMG, HP, RESPEKT; pasek u gory).
gtAnatomyPhase("0B", 236, 296, "aDmg", "0C")
gtAnatomyPhase("0C", 236, 225, "aHp", "0D")
gtAnatomyPhase("0D", 236, 161, "aRsp", "0E")
gtAnatomyPhase("0E", 222, 354, "aBand", "0F")

-- Karta wraca do reki, lecimy dalej z punktem 1.
GT["phase_0F"] = function(self, dt, t)
    local an = self.anat
    if not an then self:setPhase("1A"); return end
    if self.phaseStep == 0 then
        self.phaseStep = 1
        self.handFade = true
        an.px, an.py, an.t = an.x, an.y, 0
    elseif self.phaseStep == 1 then
        an.t = an.t + dt
        local p = gtEaseInOut(an.t / .5)
        an.x = an.px + (an.sx - an.px) * p
        an.y = an.py + (an.sy - an.py) * p
        self:fakeTouch(MOVING, an.x, an.y)
        if an.t >= .5 then
            self:releaseAnatomy()
            self.phaseStep = 2
        end
    elseif self.phaseStep == 2 and t > .95 then
        self:setPhase("1A")
    end
end

function GT:releaseAnatomy()
    local an = self.anat
    if not an then return end
    if an.down then
        self:fakeTouch(ENDED, an.x, an.y)
        an.down = false
    end
    if battleCardHUD and an.oldScale then battleCardHUD.dragScale = an.oldScale end
    self.hand.pressed = false
    self.anat = nil
end

GT["phase_1A"] = function(self, dt, t)
    if self.phaseStep == 0 then
        local tx, ty = self:respectTarget()
        self.hand.x, self.hand.y = 1500, 300
        self:moveHand(tx, ty, .8)
        self:sayWait(self:lang().respect, "1B")
        self.phaseStep = 1
    end
end

GT["phase_1B"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self.phaseStep = 1
        self:playCard{kind = "hero", id = "sasha", hold = true, onHeld = function()
            self:say(self:lang().cost)
            self.ring = {t = 0}
            self:waitFor("1C", .9)
        end}
    end
end

GT["phase_1C"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self.ring = nil
        self:say(self:lang().drag)
        self.phaseStep = 1
    elseif self.phaseStep == 1 and t > 1.0 then
        self.phaseStep = 2
        self:releaseHeld(function()
            self:unfreeze()
            self.stepAt = self.phaseTime
            self.phaseStep = 3
        end)
    elseif self.phaseStep == 3 and t > self.stepAt + 1.0 then
        self:clearCaption()
        self:setPhase("2")
    end
end

------------------------------------------------------------------
-- PUNKT 2-3: brama, kolejne karty, wrogowie, Bimber
------------------------------------------------------------------
GT["phase_2"] = function(self, dt, t)
    -- Gra leci: Koziol biegnie, respekt rosnie.
    if t > 1.6 then
        self:freeze()
        self:setPhase("3A")
    end
end

GT["phase_3A"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self:pointAt(self:respectTarget())
        self:sayWait(self:lang().moreCards, "3B")
        self.phaseStep = 1
    end
end

GT["phase_3B"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self:unfreeze()
        self.phaseStep = 1
        self:playCard{kind = "hero", id = "sebix", target = {700, 560}, fade = false, onDone = function()
            self:playCard{kind = "hero", id = "wariat", target = {820, 400}, onDone = function()
                self:queueEnemies({{"ethan", 1.1}, {"byk", 1.1}, {"london", 1.1}, {"pavel", 1.0}})
                self.phaseStep = 2
                self.stepAt = self.phaseTime
            end}
        end}
    elseif self.phaseStep == 2 then
        -- Bimber: czekamy az karta sie naladuje i zagrywamy (celuje w Pavla).
        local _, c = self:findHandSlot("hero", "ojciec")
        local waited = self.phaseTime - self.stepAt
        if c and waited > 2.5 then
            if (c.lockRemaining or 0) > 0 and waited > 5 then c.lockRemaining = 0 end
            if (c.lockRemaining or 0) <= 0 and not self.act then
                if heroCooldownRemaining then heroCooldownRemaining.ojciec = 0 end
                self.phaseStep = 3
                self:playCard{kind = "hero", id = "ojciec", target = {640, 480}, onDone = function()
                    self.phaseStep = 4
                    self.stepAt = self.phaseTime
                end}
            end
        elseif not c and waited > 7 then
            self.phaseStep = 4
            self.stepAt = self.phaseTime
        end
    elseif self.phaseStep == 4 and self.phaseTime - self.stepAt > 1.2 then
        self:freeze()
        self:setPhase("3C")
    end
end

GT["phase_3C"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self:sayWait(self:lang().order, "3D")
        self.phaseStep = 1
    end
end

GT["phase_3D"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self:unfreeze()
        self.phaseStep = 1
    elseif self.phaseStep == 1 then
        -- Cwaniak kladzie Ethana i bierze sie za Londona: pauza.
        local ethanDown = self.firstEthan and not gtAlive(self.firstEthan)
        if (ethanDown and t > 1.5) or t > 9 then
            self.phaseStep = 2
            self.stepAt = t
        end
    elseif self.phaseStep == 2 and t > self.stepAt + 1.0 then
        self:freeze()
        self:setPhase("4A")
    end
end

------------------------------------------------------------------
-- PUNKT 4: karty BUILD
------------------------------------------------------------------
GT["phase_4A"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self.phaseStep = 1
        self:playCard{kind = "blue", id = "tank_build_damage_x125", hold = true, target = {1150, 640},
            onHeld = function()
                self:say(self:lang().build)
                self:waitFor("4B", .9)
            end}
    end
end

-- Kolor karty = klasa, potem co zmieniaja (symbole), potem koszt.
GT["phase_4B"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self:sayWait(self:lang().classColor, "4S")
        self.phaseStep = 1
    end
end

GT["phase_4S"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self:sayWait(self:lang().stats, "4K", {delay = 1.4})
        self.phaseStep = 1
    end
end

GT["phase_4K"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self:pointAt(self:respectTarget())
        self:sayWait(self:lang().buildCost, "4C")
        self.phaseStep = 1
    end
end

GT["phase_4C"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self.phaseStep = 1
        -- Lapka wraca z licznika na trzymana karte i ja zagrywa.
        local a = self.act
        if a then self:moveHand(a.x, a.y, .4) end
        self.phaseStep = 3
    elseif self.phaseStep == 3 and self:handArrived() then
        self.hand.pressed = true
        self.phaseStep = 1
        self:releaseHeld(function()
            self:unfreeze()
            self.stepAt = self.phaseTime
            self.phaseStep = 2
        end)
    elseif self.phaseStep == 2 and t > self.stepAt + 1.3 then
        self:freeze()
        self:setPhase("5A")
    end
end

------------------------------------------------------------------
-- PUNKT 5-6: GOLD i BLUE (za free)
------------------------------------------------------------------
local function gtFreeCardPhases(prefix, id, texts, runTime, after)
    -- Napis 1 przy wyciagnietej karcie, kolejne po DALEJ, na koniec zagranie.
    GT["phase_" .. prefix .. "A"] = function(self, dt, t)
        if self.phaseStep == 0 then
            self.phaseStep = 1
            self.freeTextIndex = 1
            self:playCard{kind = "blue", id = id, hold = true, target = {1150, 640}, onHeld = function()
                self:say(self:lang()[texts[1]])
                self:waitFor(#texts > 1 and (prefix .. "B") or (prefix .. "C"), .9)
            end}
        end
    end
    GT["phase_" .. prefix .. "B"] = function(self, dt, t)
        if self.phaseStep == 0 then
            self.freeTextIndex = (self.freeTextIndex or 1) + 1
            local last = self.freeTextIndex >= #texts
            self:sayWait(self:lang()[texts[self.freeTextIndex]], last and (prefix .. "C") or (prefix .. "B"))
            self.phaseStep = 1
        end
    end
    GT["phase_" .. prefix .. "C"] = function(self, dt, t)
        if self.phaseStep == 0 then
            self.phaseStep = 1
            self:releaseHeld(function()
                self:unfreeze()
                self.stepAt = self.phaseTime
                self.phaseStep = 2
            end)
        elseif self.phaseStep == 2 and t > self.stepAt + runTime then
            after(self)
        end
    end
end

-- GOLD: dluzej w ruchu, zeby bylo widac rosnace HP na kartach.
gtFreeCardPhases("5", "free_arena_hp_x15", {"gold1", "gold2", "gold3"}, 2.2, function(self)
    self:freeze()
    self:setPhase("6A")
end)
gtFreeCardPhases("6", "free_quick_street", {"blue1", "blue2"}, 1.2, function(self)
    self:setPhase("6D")
end)

-- Po BLUE gra leci: 2 karty MELEE i wieksza fala wrogow.
GT["phase_6D"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self.phaseStep = 1
        self:playCard{kind = "melee", target = {760, 520}, fade = false, onDone = function()
            self:playCard{kind = "melee", target = {700, 420}, onDone = function()
                self:queueEnemies({
                    {"ethan", .55}, {"ethan", .55}, {"ethan", .55},
                    {"london", .55}, {"london", .55},
                    {"byk", .55}, {"byk", 2.0},
                    {"pavel", .6}, {"pavel", .6}, {"pavel", .6}
                })
                self.phaseStep = 2
                self.stepAt = self.phaseTime
            end}
        end}
    elseif self.phaseStep == 2 and #(self.spawnQueue or {}) == 0 then
        self.phaseStep = 3
        self.stepAt = self.phaseTime
    elseif self.phaseStep == 3 and self.phaseTime > self.stepAt + 2.5 then
        self:freeze()
        self:setPhase("7A")
    end
end

------------------------------------------------------------------
-- PUNKT 7: karta taktyki (ARMIA)
------------------------------------------------------------------
GT["phase_7A"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self.phaseStep = 1
        self:playCard{kind = "tactic", hold = true, target = {1100, 620}, onHeld = function()
            self:say(self:lang().tactic1, {x = 1560})
            self:waitFor("7B", .9)
        end}
    end
end

GT["phase_7B"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self:sayWait(self:lang().tactic2, "7C", {x = 1560})
        self.phaseStep = 1
    end
end

GT["phase_7C"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self.phaseStep = 1
        self:releaseHeld(function()
            self:unfreeze()
            self.stepAt = self.phaseTime
            self.phaseStep = 2
        end)
    elseif self.phaseStep == 2 then
        -- Kopie rozprawiaja sie z wrogami; pauza gdy arena pusta.
        local wait = self.phaseTime - self.stepAt
        if (self:livingEnemies() == 0 and wait > 2) or wait > 16 then
            self:freeze()
            self:setPhase("8A")
        end
    end
end

------------------------------------------------------------------
-- PUNKT 8: cel gry, rozbicie bramy
------------------------------------------------------------------
GT["phase_8A"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self:pointAt(self:waveTarget())
        self:sayWait(self:lang().goal1, "8B")
        self.phaseStep = 1
    end
end

GT["phase_8B"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self:pointAt(self:gateTarget())
        self:sayWait(self:lang().goal2, "8C")
        self.phaseStep = 1
    end
end

GT["phase_8C"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self.handFade = true
        self:sayWait(self:lang().goal3, "8D")
        self.phaseStep = 1
    end
end

GT["phase_8D"] = function(self, dt, t)
    if self.phaseStep == 0 then
        -- Resztki wrogow znikaja, licznik fal na 4/4, atak na brame.
        for _, e in ipairs(enemies or {}) do
            if gtAlive(e) then
                e.hp = 0
                if e.takeDamage then pcall(e.takeDamage, e, 99999) end
            end
        end
        self.spawnQueue = {}
        levelWaveIndex = #LEVEL_1_WAVES
        gateAssaultStarted = true
        if gate and gate.setVulnerable then gate:setVulnerable(true) end
        self:unfreeze()
        self.phaseStep = 1
    elseif self.phaseStep == 1 then
        local done = gate and (gate.destroyed or (gate.hp or 1) <= 0)
        if done or t > 20 then
            self.phaseStep = 2
            self.stepAt = t
        end
    elseif self.phaseStep == 2 and t > self.stepAt + .6 then
        self:freeze()
        self:setPhase("9A")
    end
end

------------------------------------------------------------------
-- PUNKT 9: licznik CARDS i zycie Izziego
------------------------------------------------------------------
GT["phase_9A"] = function(self, dt, t)
    if self.phaseStep == 0 then
        -- Pokazowe liczby na liczniku CARDS (talia / polegli).
        local dm = battleDeckManager
        if dm and dm.heroDrawPile and #dm.heroDrawPile < 3 then
            for _, id in ipairs({"chudy","sebix","maria","sasha"}) do table.insert(dm.heroDrawPile, id) end
        end
        if dm and dm.heroDiscard and #dm.heroDiscard == 0 then
            for _, id in ipairs({"wariat","jobless"}) do table.insert(dm.heroDiscard, id) end
        end
        self:pointAt(self:cardsTarget())
        self:sayWait(self:lang().deck1, "9B", {delay = 1.8})
        self.phaseStep = 1
    elseif self.phaseStep == 1 and t > 1.3 then
        self:pointAt(self:fallenTarget())
        self.phaseStep = 2
    end
end

GT["phase_9B"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self:sayWait(self:lang().deck2, "9C")
        self.phaseStep = 1
    end
end

GT["phase_9C"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self:pointAt(self:lifeTarget())
        self:sayWait(self:lang().life, function()
            self:clearCaption()
            self.handFade = true
            self.boardIndex = 1
            self:setPhase("10")
        end)
        self.phaseStep = 1
    end
end

------------------------------------------------------------------
-- PUNKT 10: plansze klas (czarne tlo z pikselami)
------------------------------------------------------------------
GT["phase_10"] = function(self, dt, t)
    if self.phaseStep == 0 then
        local b = self.BOARDS[self.boardIndex]
        self.board = {cls = b.cls, heroes = b.heroes, t = 0}
        self:sayWait(self:lang().boardText[b.cls], function()
            self:clearCaption()
            if self.boardIndex < #self.BOARDS then
                self.boardIndex = self.boardIndex + 1
                self:setPhase("10")
            else
                self.board = nil
                self:setPhase("11A")
            end
        end, {still = true, y = 330, delay = 1.4})
        self.phaseStep = 1
    end
end

------------------------------------------------------------------
-- PUNKT 11: koniec
------------------------------------------------------------------
GT["phase_11A"] = function(self, dt, t)
    if self.phaseStep == 0 then
        self.handFade = true
        self:sayWait(self:lang().ready, "11B")
        self.phaseStep = 1
    end
end

GT["phase_11B"] = function(self, dt, t)
    if self.phaseStep == 0 then
        local L = self:lang()
        self:sayWait(L.kickoff, function() self:finish(false) end, {small = L.once})
        self.phaseStep = 1
    end
end

------------------------------------------------------------------
-- RYSOWANIE
------------------------------------------------------------------
function GT:drawOutlined(str, x, y, r, g, b, a)
    fill(0, 0, 0, a)
    for _, o in ipairs(GT_OUTLINE) do text(str, x + o[1], y + o[2]) end
    fill(r, g, b, a)
    text(str, x, y)
end

function GT:drawStatIcon(tag, x, y, s)
    local hud = battleCardHUD
    if not hud then return end
    pushStyle()
    if tag == "HP" and hud.drawArenaHeartIcon then hud:drawArenaHeartIcon(x, y, s)
    elseif tag == "DMG" and hud.drawArenaDmgIcon then hud:drawArenaDmgIcon(x, y, s)
    elseif tag == "SPD" and hud.drawArenaTimerIcon then hud:drawArenaTimerIcon(x, y, s)
    elseif tag == "OVR" and hud.drawBuildOverkillIcon then hud:drawBuildOverkillIcon(x, y, s)
    elseif tag == "R" and hud.drawBuildRespectIcon then hud:drawBuildRespectIcon(x, y, s) end
    popStyle()
end

function GT:drawCaption(c, fadeOut)
    local appear = gtBack(c.t / .45)
    local alpha = 255 * gtClamp(c.t / .25)
    local rise = 0
    if fadeOut then
        alpha = 255 * (1 - gtClamp(c.fading / .3))
        rise = 40 * gtClamp(c.fading / .3)
        appear = 1
    end
    if alpha <= 0 then return end
    local p = gtEaseOut(c.t / .45)
    if fadeOut then p = 1 end
    local cx = c.sx + (c.x - c.sx) * p
    local cy = c.sy + (c.y - c.sy) * p + rise
    local pulse = 1 + .025 * math.sin(self.time * 5.2)
    local s = math.max(.12, .15 + .85 * appear) * pulse
    local n = #c.lines
    pushMatrix()
    translate(cx, cy)
    scale(s)
    font("VCROSDMono")
    textMode(CENTER)
    fontSize(self.CAPTION_SIZE)
    for i, line in ipairs(c.lines) do
        local y = ((n + 1) * .5 - i) * self.CAPTION_LINE
        local str, tag = line, nil
        if type(line) == "table" then str, tag = line[1], line[2] end
        if type(line) == "table" and line.seg then
            -- Symbole z kart + slowa w jednej linii, wysrodkowane.
            local function tw(x) if textSize then return (textSize(x)) end return #x * 53 end
            -- Szerokosc i skala symbolu (DMG / OVR to trzy litery).
            local ICON = {DMG = {160, 1.0}, OVR = {160, 1.0}, HP = {105, 1.3}, SPD = {100, 1.3}, R = {80, 1.5}}
            local gapIcon, gapSeg = 24, 64
            local total = 0
            for k, sg in ipairs(line.seg) do
                local ic = ICON[sg[1]] or {100, 1.6}
                total = total + ic[1] + gapIcon + tw(sg[2]) + (k > 1 and gapSeg or 0)
            end
            local x = -total * .5
            for k, sg in ipairs(line.seg) do
                if k > 1 then x = x + gapSeg end
                local ic = ICON[sg[1]] or {100, 1.6}
                local iconW = ic[1]
                pushMatrix()
                translate(x + iconW * .5, y)
                scale(ic[2])
                self:drawStatIcon(sg[1], 0, 0, 1)
                popMatrix()
                font("VCROSDMono")
                fontSize(self.CAPTION_SIZE)
                local w = tw(sg[2])
                textMode(CENTER)
                self:drawOutlined(sg[2], x + iconW + gapIcon + w * .5, y, 255, 255, 255, alpha)
                x = x + iconW + gapIcon + w
            end
        elseif tag and not self.CLASS_TEXT[tag] then
            -- Statystyka: ikona z kart po lewej od napisu.
            local w = #str * 48
            if textSize then w = textSize(str) end
            pushMatrix()
            translate(-w * .5 - 40, y)
            scale(1.5)
            self:drawStatIcon(tag, 0, 0, 1)
            popMatrix()
            font("VCROSDMono")
            textMode(CENTER)
            fontSize(self.CAPTION_SIZE)
            self:drawOutlined(str, 45, y, 255, 255, 255, alpha)
        else
            local col = (tag and self.CLASS_TEXT[tag]) or {255, 255, 255}
            self:drawOutlined(str, 0, y, col[1], col[2], col[3], alpha)
        end
    end
    if c.small then
        fontSize(51)
        local y = ((n + 1) * .5 - n) * self.CAPTION_LINE - 95
        self:drawOutlined(c.small, 0, y, 255, 255, 255, alpha)
    end
    popMatrix()
end

function GT:drawRedPlate(label, x, y, w, h, size, alpha, rgb)
    local pulse = 1 + .04 * math.sin(self.time * 4.2)
    rgb = rgb or {200, 28, 38}
    rectMode(CENTER)
    noStroke()
    fill(rgb[1], rgb[2], rgb[3], alpha or 255)
    rect(x, y, w * pulse, h * pulse)
    font("VCROSDMono")
    textMode(CENTER)
    fontSize(size * pulse)
    fill(255, 255, 255, alpha or 255)
    text(label, x, y)
end

function GT:drawHand()
    local h = self.hand
    if h.alpha <= 0 then return end
    local img = self:handImage()
    local s = h.pressed and .9 or 1
    local w = self.HAND_W * s
    local left = h.x - self.HAND_TIP_X * s
    local bottom = h.y + self.HAND_TIP_Y * s - w
    if h.pressed then
        noFill()
        stroke(255, 255, 255, 160)
        strokeWidth(6)
        ellipse(h.x, h.y, 70 + 12 * math.sin(self.time * 8))
        noStroke()
    end
    if img then
        tint(255, 255, 255, h.alpha)
        spriteMode(CORNER)
        sprite(img, left, bottom, w, w)
        noTint()
    else
        fill(255, 255, 255, h.alpha)
        noStroke()
        ellipse(h.x, h.y, 40)
    end
end

function GT:drawCostRing()
    local r = self.ring
    if not r or not battleCardHUD or not battleCardHUD.dragActive or not battleCardHUD.getDragVisualPose then return end
    local hud = battleCardHUD
    local fanY = hud:getFanY(hud.dragSlot)
    local y, sc = hud:getDragVisualPose(hud.dragY or fanY, fanY)
    local x = hud.dragX
    -- Koszt RESPECT na karcie hero: srodek (195.9; 211.15 od gory).
    local cx = x + (195.9 - hud.CARD_W * .5) * sc
    local cy = y + ((hud.CARD_H - 211.15) - hud.CARD_H * .5) * sc
    local pulse = 1 + .12 * math.sin(r.t * 7)
    noFill()
    stroke(255, 230, 40, 255)
    strokeWidth(8)
    ellipse(cx, cy, 105 * sc * pulse)
    noStroke()
end

-- Karta hero (albo rewers, gdy hero nieodkryty) w srodku x,y.
function GT:isHeroOpen(id)
    local info = HeroRoster and HeroRoster.data and HeroRoster.data[id]
    if HeroRoster and HeroRoster.unlocked and HeroRoster.unlocked[id] ~= nil then
        return HeroRoster.unlocked[id] == true
    end
    return info and info.startUnlocked == true
end

function GT:isBaseHero(id)
    local info = HeroRoster and HeroRoster.data and HeroRoster.data[id]
    return info and info.startUnlocked == true
end

function GT:drawBoardCard(id, x, y, sc, face, sx)
    local hud = battleCardHUD
    if not hud then return end
    pushMatrix()
    translate(x, y)
    scale(sc * (sx or 1), sc)
    translate(-hud.CARD_W * .5, -hud.CARD_H * .5)
    local savedRespect = respect
    respect = 999
    if face and hud.drawHeroCardFace then
        hud:drawHeroCardFace(id, nil)
    elseif hud.drawLockedCardBack then
        hud:drawLockedCardBack(true)
    end
    respect = savedRespect
    popMatrix()
end

function GT:drawBoard()
    local b = self.board
    if not b then return end
    rectMode(CENTER)
    noStroke()
    fill(0, 0, 0, 255)
    rect(GAME_W * .5, GAME_H * .5, GAME_W + 40, GAME_H + 40)
    if drawMainMenuPixelBackground then pcall(drawMainMenuPixelBackground, self) end

    local plate = self.CLASS_PLATE[b.cls] or {200, 28, 38}
    local a = 255 * gtClamp(b.t / .3)
    self:drawRedPlate(b.cls, GAME_W * .5, 1240, 740, 150, 110, a, plate)

    -- Jak plansze LUCK: najpierw rewersy, po 0.5 s odwracaja sie
    -- tylko hero dostepni na starcie gry; reszta zostaje rewersem.
    local n = #b.heroes
    local gap = 400
    local sc = 1.2
    local startX = GAME_W * .5 - (n - 1) * gap * .5
    for i, id in ipairs(b.heroes) do
        local ct = b.t - .15 - (i - 1) * .12
        if ct > 0 then
            local x = startX + (i - 1) * gap
            local pop = math.max(.2, gtBack(ct / .35))
            local face, sx = false, 1
            local flipAt = .5 + .35 + (i - 1) * .25
            if self:isBaseHero(id) then
                local fp = gtClamp((b.t - flipAt) / .32)
                sx = math.abs(math.cos(fp * math.pi))
                face = fp >= .5
                if fp <= 0 then sx = 1 end
            end
            self:drawBoardCard(id, x, 790, sc * pop, face, math.max(.02, sx))
            -- Blysk przy odkryciu karty.
            local ft = b.t - (flipAt + .16)
            if self:isBaseHero(id) and ft > 0 and ft < .4 then
                local f = 1 - ft / .4
                rectMode(CENTER)
                noStroke()
                fill(255, 255, 255, 210 * f)
                rect(x, 790, 260 * sc * (1 + .2 * (1 - f)), 372 * sc * (1 + .2 * (1 - f)))
            end
        end
    end
end

function GT:draw()
    if not self.active then return end
    local L = self:lang()
    pushStyle()

    self:drawBoard()

    if self.phase == "title" then
        local a = 255 * math.min(gtClamp(self.phaseTime / .3), gtClamp((2.6 - self.phaseTime) / .4))
        self:drawRedPlate(L.title, GAME_W * .5, GAME_H * .56, 900, 150, 110, a)
    end

    self:drawCostRing()

    for _, c in ipairs(self.oldCaptions) do self:drawCaption(c, true) end
    if self.caption then self:drawCaption(self.caption, false) end

    if not self.board then self:drawHand() end

    if self.nextVisible then
        local a = 255 * gtClamp(self.nextTime / .25)
        local b = self.NEXT_BOX
        self:drawRedPlate(L.next, b.x, b.y, b.w, b.h, 79, a)
    end

    -- POMIN: bialy przycisk na dole po lewej (lustro DALEJ).
    local sb = self.SKIP_BOX
    rectMode(CENTER)
    noStroke()
    fill(255, 255, 255, 235)
    rect(sb.x, sb.y, sb.w, sb.h)
    font("VCROSDMono")
    textMode(CENTER)
    fontSize(79)
    fill(0, 0, 0, 255)
    text(L.skip, sb.x, sb.y)

    if self.skipAsk then
        fill(0, 0, 0, 190)
        rect(GAME_W * .5, GAME_H * .5, GAME_W + 40, GAME_H + 40)
        fontSize(self.CAPTION_SIZE)
        for i, line in ipairs(L.skipQ) do
            self:drawOutlined(line, GAME_W * .5, 900 - (i - 1) * self.CAPTION_LINE, 255, 255, 255, 255)
        end
        self:drawRedPlate(L.yes, 1080, 560, 300, 120, 64, 255)
        fill(255, 255, 255, 235)
        rect(1480, 560, 300, 120)
        fontSize(64)
        fill(0, 0, 0, 255)
        text(L.no, 1480, 560)
    end

    popStyle()
end
