-- StoryPreview.lua | 2026-12-04
-- Hooligan Numer Jeden by Tomasz Ortyl
-- VOICE DIAG 2 | intro narration counted in the playtest voice counters
local StoryPreviewArmy
-- StoryPreview.lua | 2026-09-29
-- STORY 01: IZI + ANGELA / park / Bolo i ekipa.
--
-- Wymagane nowe assety:
-- story_bg
-- anga_idle_01
-- anga_walk_01
-- anga_walk_02
-- anga_walk_03
-- anga_walk_04
--
-- Pozostale assety pochodza z aktualnej gry.
-- Brak polskich znakow w dialogach celowo: VCROSDMono ich nie obsluguje.

StoryPreview = class()

local STORY_W = GAME_W or 2560
local STORY_H = GAME_H or 1440

-- Poprzedni pas byl jeszcze za nisko.
-- Caly ruch przesuniety kolejne 50 px DO GORY.
-- Uklad Codea liczy Y od dolu:
-- poprzednio 338.1..406.8 -> teraz 388.1..456.8.
local PATH_Y_MIN = 388.1
local PATH_Y_MAX = 456.8
local PATH_Y = (PATH_Y_MIN + PATH_Y_MAX) * 0.5

-- Teksty ok. 440 px od gory obrazu.
local DIALOG_CENTER_Y = STORY_H - 440
local DIALOG_DURATION = 3.0
local DIALOG_FONT_SIZE = 103       -- ok. +25% wzgledem 82
local DIALOG_LINE_STEP = 138       -- wiekszy odstep miedzy liniami

-- Koncowka z logo
local LOGO_CENTER_X = 1271.7
-- Pozycja podana od gory grafiki: 494.3 px.
local LOGO_CENTER_Y = STORY_H - 494.3
local LOGO_FADE_DURATION = 0.90
local LOGO_GO_DELAY = 2.20

local function clamp(v,a,b)
    return math.max(a, math.min(b,v))
end

local function lerp(a,b,t)
    return a + (b-a)*t
end

local function inside(t,b)
    return
        t.x >= b.x-b.w*0.5 and
        t.x <= b.x+b.w*0.5 and
        t.y >= b.y-b.h*0.5 and
        t.y <= b.y+b.h*0.5
end

local function animFrame(frames,t,frameTime)
    if not frames or #frames == 0 then
        return nil
    end

    local index =
        math.floor(
            (t or 0) /
            (frameTime or 0.11)
        ) % #frames + 1

    return frames[index]
end

local function splitLines(txt)
    local lines = {}

    for line in string.gmatch(
        tostring(txt or "") .. "\n",
        "(.-)\n"
    ) do
        table.insert(lines,line)
    end

    if #lines == 0 then
        table.insert(lines,"")
    end

    return lines
end


-- =========================================================
-- RYSOWANIE POSTACI
--
-- x/y = punkt stop / dolnej krawedzi sprite'a.
-- Dla Iziego i Angeli:
-- facing = 1  -> naturalna orientacja assetu (w prawo)
-- facing = -1 -> mirror (w lewo)
-- Enemy zachowuja swoja dotychczasowa konwencje w tej scenie.
-- =========================================================

local function drawUnit(img,x,y,facing,baseScale)
    if not img then return end

    pushMatrix()
    pushStyle()

    translate(x,y)

    local s =
        (baseScale or 1.5) *
        (UNIT_VISUAL_SCALE or 2.20)

    scale(
        s * (facing or 1),
        s
    )

    local h = img.height or 0

    -- y oznacza stopy, wiec przesuwamy srodek grafiki o polowe wysokosci.
    sprite(
        img,
        0,
        h*0.5
    )

    popStyle()
    popMatrix()
end


function StoryPreview:init(onBack, onFinish)
    -- Developer STORY 01 previews the new army speech; live intro keeps the park scene.
    if onFinish == nil then
        self.armyPreview = StoryPreviewArmy(2,onBack)
        return
    end

    self.onBack = onBack
    self.onFinish = onFinish
    self.isGameIntro = (onFinish ~= nil)
    self.finished = false
    self.fontName = "VCROSDMono"

    self.bg = asset.story_bg

    self.logoImage,self.logoWidth,self.logoHeight=GameTitleLogo.load()

    ------------------------------------------------
    -- IZI
    ------------------------------------------------
    self.izi = {
        x = STORY_W*0.15,
        y = PATH_Y,
        facing = 1,
        scale = 1.50
    }

    self.iziWalk = {
        asset.izzy_walk_01,
        asset.izzy_walk_02,
        asset.izzy_walk_03,
        asset.izzy_walk_04
    }

    self.iziStand = asset.izzy_stand_01
    self.iziPunch = asset.izzy_punch_01
    self.iziKick = asset.izzy_kick_01
    self.iziDead = asset.izzy_dead_01

    ------------------------------------------------
    -- ANGELA
    ------------------------------------------------
    self.angela = {
        x = STORY_W*0.11,
        y = PATH_Y+4,
        facing = 1,
        scale = 1.50
    }

    self.angelaIdle = asset.anga_idle_01

    self.angelaWalk = {
        asset.anga_walk_01,
        asset.anga_walk_02,
        asset.anga_walk_03,
        asset.anga_walk_04
    }

    ------------------------------------------------
    -- ENEMY
    --
    -- Wbiegaja z PRAWEJ w LEWO, wiec przy wejściu facing=1
    -- (bez flipu), zgodnie z aktualnymi klasami Ethan/Szczur itd.
    ------------------------------------------------
    self.enemies = {
        {
            name="ETHAN1",
            scale=1.50,
            x=STORY_W+140,
            y=PATH_Y-20,
            facing=1,
            delay=0.00,
            walk={
                asset.ethan_walk_01,
                asset.ethan_walk_02 or asset.ethan_walk_01,
                asset.ethan_walk_03 or asset.ethan_walk_01,
                asset.ethan_walk_04 or asset.ethan_walk_01
            },
            idle=asset.ethan_idle_01,
            attack1=asset.ethan_punch_01,
            attack2=asset.ethan_kick_01
        },
        {
            name="ETHAN2",
            scale=1.50,
            x=STORY_W+210,
            y=PATH_Y+18,
            facing=1,
            delay=0.18,
            walk={
                asset.ethan_walk_01,
                asset.ethan_walk_02 or asset.ethan_walk_01,
                asset.ethan_walk_03 or asset.ethan_walk_01,
                asset.ethan_walk_04 or asset.ethan_walk_01
            },
            idle=asset.ethan_idle_01,
            attack1=asset.ethan_punch_01,
            attack2=asset.ethan_kick_01
        },
        {
            name="SZCZUR1",
            scale=1.50,
            x=STORY_W+280,
            y=PATH_Y-10,
            facing=1,
            delay=0.36,
            walk={
                asset.szczur_walk_01,
                asset.szczur_walk_02,
                asset.szczur_walk_03,
                asset.szczur_walk_04
            },
            idle=asset.szczur_idle_01,
            attack1=asset.szczur_punch_01,
            attack2=asset.szczur_punch_02
        },
        {
            name="SZCZUR2",
            scale=1.50,
            x=STORY_W+350,
            y=PATH_Y+24,
            facing=1,
            delay=0.54,
            walk={
                asset.szczur_walk_01,
                asset.szczur_walk_02,
                asset.szczur_walk_03,
                asset.szczur_walk_04
            },
            idle=asset.szczur_idle_01,
            attack1=asset.szczur_punch_01,
            attack2=asset.szczur_punch_02
        },
        {
            name="LONDON",
            scale=1.50,
            x=STORY_W+420,
            y=PATH_Y-24,
            facing=1,
            delay=0.72,
            walk={
                asset.london_walk_01,
                asset.london_walk_02 or asset.london_walk_01,
                asset.london_walk_03 or asset.london_walk_01,
                asset.london_walk_04 or asset.london_walk_01
            },
            idle=asset.london_idle_01,
            attack1=asset.london_hit_01,
            attack2=asset.london_hit_02 or asset.london_hit_01
        },
        {
            name="PAVEL",
            scale=1.40,
            x=STORY_W+490,
            y=PATH_Y+8,
            facing=1,
            delay=0.90,
            walk={
                asset.pavel_walk_01,
                asset.pavel_walk_02,
                asset.pavel_walk_03,
                asset.pavel_walk_04
            },
            idle=asset.pavel_idle_01,
            attack1=asset.pavel_punch_01,
            attack2=asset.pavel_punch_02 or asset.pavel_punch_01
        },
        {
            name="BYK",
            scale=1.50,
            x=STORY_W+560,
            y=PATH_Y+27,
            facing=1,
            delay=1.08,
            walk={
                asset.byk_walk_01,
                asset.byk_walk_02,
                asset.byk_walk_03,
                asset.byk_walk_04
            },
            idle=asset.byk_idle_01,
            attack1=asset.byk_punch_01,
            attack2=asset.byk_punch_02 or asset.byk_punch_01
        },
        {
            name="BOLO",
            scale=1.70,
            x=STORY_W+640,
            y=PATH_Y-14,
            facing=1,
            delay=1.26,
            walk={
                asset.bolo_walk_01,
                asset.bolo_walk_02,
                asset.bolo_walk_03,
                asset.bolo_walk_04
            },
            idle=asset.bolo_idle_01,
            talk=asset.bolo_talk_01 or asset.bolo_idle_01,
            attack1=asset.bolo_punch_02 or asset.bolo_punch_01,
            attack2=asset.bolo_kick_01 or asset.bolo_punch_02
        }
    }

    ------------------------------------------------
    -- MIEJSCA SCENY
    ------------------------------------------------
    self.iziTalkX = STORY_W*0.47
    self.angelaWalkPairOffsetX = -88

    -- Angela najpierw wyprzedza Iziego i ustawia sie po prawej,
    -- potem obraca sie do niego twarza.
    self.angelaTalkX = self.iziTalkX + 150

    -- Po wejściu enemy chowa sie ZA Izzym, po jego lewej.
    self.angelaWatchX = self.iziTalkX - 200

    ------------------------------------------------
    -- FLOW
    ------------------------------------------------
    self.phase = "PAIR_WALK"
    self.t = 0
    self.phaseT = 0

    self.dialogIndex = 0
    self.dialogTimer = 0

    self.preFightIndex = 0
    self.preFightTimer = 0

    self.finalDialogTimer = 0
    self.logoTimer = 0
    self.entryAngelaSpoken = false
    self.entryAngelaIndex = 0
    self.entryAngelaTimer = 0
    self.enemyEntryElapsed = 0 -- independent motion clock: dialogue never freezes the entry
    self.entryAngelaDialogs = {
        "BOLO, MOWILAM CI,",
        "MIEDZY NAMI NIC NIE MA, GRUZINIE."
    }
    self.fightTaunts = {
        {text="ALE CIENIAS!", rgb={240,65,65}, at=0.55, enemyIndex=1},
        {text="BIJE SIE JAK BABA!", rgb={116,215,255}, at=2.75, enemyIndex=3},
        {text="ON NIBY TAKI KOZAK?", rgb={142,245,153}, at=4.95, enemyIndex=5},
        {text="LAC GO, CHLOPAKI!\nGRUZIN GORA!", rgb={211,162,255}, at=7.15, enemyIndex=7}
    }
    self.poopTriggered = false
    self.poopParticles = {}
    -- Podane wspolrzedne ekranu od gory, Codea Y jest od dolu.
    self.poopX = 2299.3
    self.poopY = STORY_H - 1102.0
    self.poopText = "WDEPNELAM W KUPE,\nWSZYSTKO PRZEZ CIEBIE, CIENIASIE!"

    self.dialogs = {
        {speaker="IZI", text="I JA WTEDY DO TEGO GRUZINA,\nMOWIE: WYNOCHA Z MOJEGO TERENU."},
        {speaker="IZI", text="A ON DO MNIE MOWI:\nJEZU, ALE Z CIEBIE KOZAK."},
        {speaker="ANGELA", text="A PODOBA CI SIE MOJA\nROZOWA BLUZKA?"},
        {speaker="IZI", text="NO, BARDZO LADNY KOLOR.\nALE CO TY MI O BLUZCE,\nJAK GRUZINI SIE TU PANOSZA."},
        {speaker="ANGELA", text="TY NAPRAWDE JESTES TAKI KOZAK?\nWIDZE, ZE NIE JESTES CIENIASEM."}
    }

    self.preFightDialogs = {
        {
            speaker="BOLO",
            text="CO TO ZA CIENIAS SIE Z TOBA BUJA?\nANGELA, WEZ SIE ZA GRUZINA."
        },
        {
            speaker="IZI",
            text="SAM JESTES CIENIAS, GRUZINIE.\nJA JESTEM KOZAK."
        },
        {
            speaker="BOLO",
            text="TY KOZAK?\nHA, HA, HA, HA."
        }
    }

    self.finalText =
        "POPIERDULKA Z CIEBIE,\nA NIE KOZAK."
    -- Krotki okrzyk uciekajacej ekipy: ten sam styl i kolor co BOLO.
    self.enemyExitLaugh = "HA HA HA, XD.\nJAKI SLABEUSZ!"


    ------------------------------------------------
    -- WALKA
    ------------------------------------------------
    self.fightT = 0
    self.fightDuration = 10.0
    self.nextHitAt = 0

    -- Ustawienia otoczenia Iziego jak podczas normalnej walki.
    self.fightOffsets = {
        {-170,-28},
        { 165,-24},
        {-125, 25},
        { 120, 28},
        {-235,  5},
        { 225, 12},
        { -70,-34},
        {  65, 34}
    }

    self.flash = 0
    self.shakeX = 0
    self.shakeY = 0

    ------------------------------------------------
    -- EFEKTY KRWI Z PRAWDZIWEGO SYSTEMU GRY
    ------------------------------------------------
    self.storyBlood = nil

    if GroundBlood then
        local ok,obj =
            pcall(
                function()
                    return GroundBlood()
                end
            )

        if ok then
            self.storyBlood = obj
        end
    end

    self.bloodFrames = {
        asset.blood_01,
        asset.blood_02,
        asset.blood_03,
        asset.blood_04
    }

    -- Taka sama plama krwi jak na ekranie przegranej.
    self.bloodStainImage = asset.blood_stain_04
    -- Pomniejszona o ok. 2/3 wzgledem poprzedniej wersji.
    self.bloodStainScale =
        (EFFECT_VISUAL_SCALE or 2.00) * 1.30

    self.burstFrame = 1
    self.burstTimer = 0
    self.burstVisible = false
    self.burstFacing = 1

    ------------------------------------------------
    -- WYJSCIE
    ------------------------------------------------
    self.enemyExitSpeed = 470
    self.angelaExitSpeed = 320
    self.angelaFinalStopX = nil

    ------------------------------------------------
    -- UI PODGLADU
    ------------------------------------------------
    self.backButton = {
        x=170,
        y=86,
        w=250,
        h=76
    }

    self.goButton = {
        x=GAME_W*0.5,
        y=140,
        w=470,
        h=130
    }
    self.phase="NARRATION"
    self.izi.x=self.iziTalkX
    self.angela.x=self.angelaTalkX
    self.angela.facing=-1
    self.narrationDuration=12.120816
    self.sceneDuration=self.narrationDuration+2
    self.narrationCues={0,2.7,4.3,7.3,9.8}
    self.narrationCaptions={
        "KAZDY KIBOL CHCE BYC KOZAKIEM.",
        "KASA, FURY I KOBIETY.",
        "NIESTETY U NAS ROZPANOSZYL SIE GRUZIN BOLO,",
        "OPROCZ SPUSZCZENIA MI WPINDOLU,",
        "ZABRAL TEZ MOJA ANGELE."
    }
    self.dialogs={};self.preFightDialogs={};self.entryAngelaDialogs={};self.fightTaunts={}
    self.voiceStarted=false;self.voiceSource=nil
end


function StoryPreview:restart()
    if self.voiceSource and self.voiceSource.stop then pcall(function()self.voiceSource:stop()end) end
    local cb = self.onBack
    local finish = self.onFinish
    self:init(cb, finish)
end


-- =========================================================
-- DIALOGI
-- =========================================================

function StoryPreview:startDialog(index)
    self.dialogIndex = index
    self.dialogTimer = 0
end


function StoryPreview:nextDialog()
    if self.dialogIndex < #self.dialogs then
        self:startDialog(self.dialogIndex+1)
    else
        self.phase = "ENEMY_ENTRY"
        self.phaseT = 0
        self.enemyEntryElapsed = 0

        -- Angela nadal jest odwrocona do Iziego i ucieka od wbiegajacych enemy.
        self.angela.facing = -1
    end
end


function StoryPreview:startPreFight(index)
    self.preFightIndex = index
    self.preFightTimer = 0
end


function StoryPreview:nextPreFight()
    if self.preFightIndex < #self.preFightDialogs then
        self:startPreFight(self.preFightIndex+1)
    else
        self.phase = "FIGHT"
        self.phaseT = 0
        self.fightT = 0
        self.nextHitAt = 0.15
    end
end


-- =========================================================
-- AUDIO / HIT FX
-- =========================================================

function StoryPreview:playFightHit()

    if gameAudioFightKick then
        pcall(
            function()
                gameAudioFightKick(
                    {
                        source={
                            unitType="story_enemy"
                        }
                    }
                )
            end
        )

    elseif playGameSound then

        local n = math.random(1,15)

        pcall(
            function()
                playGameSound(
                    string.format(
                        "fightkick_%02d",
                        n
                    )
                )
            end
        )
    end
end


function StoryPreview:playIzzyPain()

    if gameAudioPain then
        pcall(
            function()
                gameAudioPain(
                    {
                        unitType="izzy",
                        summonType="izzy",
                        team="hero"
                    }
                )
            end
        )
    end
end


function StoryPreview:triggerHit()

    self.flash = 0.050

    self.shakeX =
        math.random(-6,6)

    self.shakeY =
        math.random(-3,3)

    self.burstVisible = true
    self.burstFrame = 1
    self.burstTimer = 0

    -- blood_01..04 bazowo leci lewo -> prawo.
    self.burstFacing =
        math.random() < 0.5
        and 1
        or -1

    if
        self.storyBlood
        and
        self.storyBlood.triggerHitParticles
    then
        pcall(
            function()
                self.storyBlood:triggerHitParticles(
                    self.izi.x,
                    self.izi.y + 58,
                    math.random(10,25),
                    self.burstFacing,
                    false
                )
            end
        )
    end

    self:playFightHit()

    if math.random() < 0.42 then
        self:playIzzyPain()
    end
end


function StoryPreview:updateBlood(dt)

    if self.burstVisible then

        self.burstTimer =
            self.burstTimer + dt

        if self.burstTimer >= 0.05 then

            self.burstTimer =
                self.burstTimer - 0.05

            self.burstFrame =
                self.burstFrame + 1

            if self.burstFrame > #self.bloodFrames then
                self.burstFrame = 1
                self.burstVisible = false
            end
        end
    end

    if self.storyBlood then
        pcall(
            function()
                self.storyBlood:update(
                    dt,
                    {},
                    {}
                )
            end
        )
    end
end


-- =========================================================
-- UPDATE
-- =========================================================

function StoryPreview:finishIntro()
    if self.finished then return end
    if self.voiceSource and self.voiceSource.stop then pcall(function()self.voiceSource:stop()end) end
    self.voiceSource=nil
    self.finished = true
    if gameAudioMenuClick then gameAudioMenuClick() end
    if self.onFinish then
        self.onFinish()
    elseif self.onBack then
        self.onBack()
    end
end

function StoryPreview:triggerPoopSplash()
    if self.poopTriggered then return end
    self.poopTriggered = true
    -- Emituj dokladnie w zadanym punkcie mapy (Y od gory przeliczone w init).
    -- Widocznosc NAD Angela zapewnia drawPoopSplash po drawUnitsSorted.
    local originX = self.poopX
    local originY = self.poopY
    for i=1,24 do
        local direction = (i%2 == 0) and 1 or -1
        local size = ({30,20,10})[(i-1)%3+1]
        local spread = 12 + math.random()*19
        self.poopParticles[#self.poopParticles+1] = {
            x=originX + direction*math.random()*6,
            y=originY + math.random()*10,
            vx=direction*spread,
            vy=22+math.random()*20,
            size=size,
            age=0,
            life=.78+math.random()*.22,
            shade=(i-1)%3+1
        }
    end
end

function StoryPreview:drawPoopSplash()
    pushStyle()
    noStroke()
    rectMode(CENTER)
    for _,p in ipairs(self.poopParticles) do
        local progress = p.age/p.life
        local alpha=255*math.max(0,1-progress*progress)
        if p.shade == 1 then fill(103,54,23,alpha)
        elseif p.shade == 2 then fill(179,105,49,alpha)
        else fill(218,151,73,alpha) end
        rect(p.x,p.y,p.size,p.size)
    end
    popStyle()
end

-- Cztery niezalezne, kolorowe odzywki podczas pobicia (jak combat call).
function StoryPreview:drawFightTaunts()
    if self.phase ~= "FIGHT" then return end
    for _,line in ipairs(self.fightTaunts) do
        local t=self.fightT-line.at
        local duration=2.05
        if t>=0 and t<duration then
            local e=self.enemies[line.enemyIndex or 1]
            local sx=(e and e.x) or STORY_W*.62
            local sy=((e and e.y) or PATH_Y)+210
            self:drawStoryMovingBlock(
                line.text,t,duration,sx,sy,
                line.rgb[1],line.rgb[2],line.rgb[3],
                42,40,48
            )
        end
    end
end

function StoryPreview:update(dt)
    if self.armyPreview then return self.armyPreview:updateNarratedArmy(dt) end
    if self.finished then return end
    dt=math.max(0,dt or .016)
    if not self.voiceStarted then
        self.voiceStarted=true
        local volume=GameAudio and GameAudio.sfxVolume or .8
        if GameAudio and GameAudio.enabled==false then volume=0 end
        local ok,source=pcall(function() return sound(asset.wstep_01_newintro,volume,1,0,false) end)
        if voiceDiagNote then voiceDiagNote('wstep_01_newintro',ok and source~=nil) end
        if ok and source then self.voiceSource=source
        else self.voiceError="BRAK GLOSU: DODAJ wstep_01_newintro.wav" end
    end
    self.t=math.min(self.sceneDuration,self.t+dt)
    local t=self.t
    self.flash=math.max(0,self.flash-dt)
    self.shakeX=lerp(self.shakeX,0,math.min(1,dt*12))
    self.shakeY=lerp(self.shakeY,0,math.min(1,dt*12))
    self:updateBlood(dt)
    if t<4.3 then self.phase="NARRATION"
    elseif t<6.3 then
        self.phase="ENEMY_ENTRY";self.enemyEntryElapsed=t-4.3
        local p=clamp((t-4.3)/2,0,1)
        self.angela.x=lerp(self.angelaTalkX,self.angelaWatchX,p)
        self.angela.facing=-1
        for i,e in ipairs(self.enemies) do
            local off=self.fightOffsets[i] or {120,0}
            local u=clamp((t-4.3-(i-1)*.035)/(2-(i-1)*.035),0,1)
            e.x=lerp(STORY_W+180+i*45,self.izi.x+off[1],u)
            e.y=lerp(PATH_Y,self.izi.y+off[2],u)
            e.facing=e.x>self.izi.x and 1 or -1
        end
    elseif t<9.2 then
        self.phase="FIGHT";self.fightT=t-6.3
        self.angela.x=self.angelaWatchX;self.angela.facing=1
        for i,e in ipairs(self.enemies) do
            local off=self.fightOffsets[i] or {120,0}
            e.x=self.izi.x+off[1];e.y=self.izi.y+off[2]
            e.facing=e.x>self.izi.x and 1 or -1
        end
        if t>=(self.narrationNextHit or 6.3) then
            self:triggerHit();self.narrationNextHit=t+.32
        end
    else
        self.iziUnconscious=true
        self.downAt=self.downAt or 9.2
        self.phase=t<self.narrationDuration and "ENEMY_STAND" or "ENEMY_EXIT"
        self.phaseT=math.max(0,t-self.narrationDuration)
        self.angela.x=self.angelaWatchX
        if not self.exitPositions then
            self.exitPositions={}
            for i,e in ipairs(self.enemies) do
                local off=self.fightOffsets[i] or {120,0}
                self.exitPositions[i]={x=self.izi.x+off[1],y=self.izi.y+off[2],
                    delay=(i%3)*.065,duration=1.25+(i%4)*.12}
            end
        end
        for i,e in ipairs(self.enemies) do
            local p=self.exitPositions[i]
            e.x=p.x;e.y=p.y
            e.facing=e.x>self.izi.x and 1 or -1
            if self.phase=="ENEMY_EXIT" then
                local u=clamp((self.phaseT-p.delay)/p.duration,0,1)
                e.x=lerp(p.x,STORY_W+300+i*40,u)
                if self.phaseT>=p.delay then e.facing=-1 end
            end
        end
        self.angela.facing=1
        self.angelaRunning=self.phase=="ENEMY_EXIT" and self.phaseT>.35
        if self.angelaRunning then
            self.angela.x=lerp(self.angelaWatchX,STORY_W+240,
                clamp((self.phaseT-.35)/1.65,0,1))
        end
    end
    if t>=self.sceneDuration then self:finishIntro() end
end


function StoryPreview:getIzzyImage()

    if self.iziUnconscious then return self.iziDead end

    if self.phase == "PAIR_WALK" then
        return
            animFrame(
                self.iziWalk,
                self.t,
                0.11
            )
    end

    if self.phase == "FIGHT" then

        local beat =
            math.floor(
                self.fightT/0.22
            ) % 5

        if beat == 0 then
            return self.iziPunch
        elseif beat == 2 then
            return self.iziKick
        end

        return self.iziStand
    end

    if
        self.phase == "ENEMY_EXIT"
        or
        self.phase == "ANGELA_FINAL_TURN"
        or
        self.phase == "FINAL_DIALOG"
        or
        self.phase == "ANGELA_EXIT"
        or
        self.phase == "ANGELA_POOP_DIALOG"
        or
        self.phase == "LOGO"
        or
        self.phase == "END"
    then
        return self.iziDead
    end

    return self.iziStand
end


function StoryPreview:getAngelaImage()

    if
        self.phase == "PAIR_WALK"
        or
        self.phase == "ANGELA_STEP_AHEAD"
        or
        self.phase == "ANGELA_EXIT"
    then
        return
            animFrame(
                self.angelaWalk,
                self.t,
                0.11
            )
    end

    if self.phase == "ENEMY_ENTRY" then
        if self.angela.x > self.angelaWatchX + 1 then
            return
                animFrame(
                    self.angelaWalk,
                    self.t,
                    0.11
                )
        end

        return self.angelaIdle
    end

    if self.phase == "ENEMY_EXIT" then
        if self.angelaRunning then return animFrame(self.angelaWalk,self.t,.085) end
        return self.angelaIdle
    end

    return self.angelaIdle
end


function StoryPreview:getEnemyImage(e,index)

    if not e then return nil end

    if self.phase == "ENEMY_ENTRY" or self.phase == "ANGELA_ENTRY_DIALOG" then
        local targetX = STORY_W*0.68 + ((index or 1)-1)*54
        if e.x <= targetX+1 then
            return e.idle or (e.walk and e.walk[1])
        end
        return animFrame(e.walk, math.max(0,self.enemyEntryElapsed-(e.delay or 0)),0.11)
    end

    if self.phase == "PREFIGHT_DIALOG" and e.name == "BOLO" then
        local d = self.preFightDialogs[self.preFightIndex]
        if d and d.speaker == "BOLO" then
            -- 0.5 s idle, 0.5 s talk; pozostali stoja normalnie.
            if (self.preFightTimer % 1.0) >= 0.5 then
                return e.talk or e.idle
            end
        end
    end

    if
        self.phase == "ENEMY_STAND"
        or
        self.phase == "PREFIGHT_DIALOG"
    then
        return
            e.idle or
            (e.walk and e.walk[1])
    end

    if self.phase == "FIGHT" then

        local beat =
            math.floor(
                self.fightT/0.26 +
                (index or 1)*0.37
            ) % 5

        if beat == 0 then
            return e.attack1 or e.idle
        elseif beat == 1 then
            return e.attack2 or e.attack1 or e.idle
        end

        return
            e.idle or
            (e.walk and e.walk[1])
    end

    if self.phase == "ENEMY_EXIT" then
        local p=self.exitPositions and self.exitPositions[index]
        if p and self.phaseT<p.delay then return e.idle end
        return
            animFrame(
                e.walk,
                self.phaseT +
                (index or 1)*0.07,
                0.11
            )
    end

    return
        e.idle or
        (e.walk and e.walk[1])
end


-- =========================================================
-- KREW
-- =========================================================

function StoryPreview:drawBloodBurst()

    if not self.burstVisible then
        return
    end

    local img =
        self.bloodFrames[
            self.burstFrame
        ]

    if not img then
        return
    end

    pushMatrix()
    pushStyle()

    translate(
        self.izi.x,
        self.izi.y+62
    )

    local s =
        1.65 *
        (EFFECT_VISUAL_SCALE or 2.00)

    scale(
        s*self.burstFacing,
        s
    )

    sprite(img,0,0)

    popStyle()
    popMatrix()
end


function StoryPreview:getBloodStainAlpha()
    if self.iziUnconscious then return 255*clamp((self.t-(self.downAt or 9.2))/.45,0,1) end

    if self.phase == "ENEMY_EXIT" then
        return 255 * clamp(self.phaseT / 0.70, 0, 1)
    end

    if
        self.phase == "ANGELA_FINAL_TURN"
        or
        self.phase == "FINAL_DIALOG"
        or
        self.phase == "ANGELA_EXIT"
        or
        self.phase == "ANGELA_POOP_DIALOG"
        or
        self.phase == "LOGO"
        or
        self.phase == "END"
    then
        return 255
    end

    return 0
end


function StoryPreview:drawBloodStain()

    if not self.bloodStainImage then
        return
    end

    local alpha = self:getBloodStainAlpha()
    if alpha <= 0 then
        return
    end

    local ok, w, h =
        pcall(
            spriteSize,
            self.bloodStainImage
        )

    if not ok or not w or not h then
        return
    end

    pushStyle()

    tint(255,255,255,alpha)
    spriteMode(CENTER)

    sprite(
        self.bloodStainImage,
        self.izi.x,
        self.izi.y - 18,
        w * self.bloodStainScale,
        h * self.bloodStainScale
    )

    popStyle()
end


function StoryPreview:getLogoAlpha()
    if self.phase ~= "LOGO" then
        return 0
    end

    return 255 * clamp(self.logoTimer / LOGO_FADE_DURATION, 0, 1)
end


function StoryPreview:drawLogoEnding()

    if self.phase ~= "LOGO" then
        return
    end

    if not self.logoImage then
        return
    end

    local alpha = self:getLogoAlpha()
    if alpha <= 0 then
        return
    end

    local t =
        math.max(
            0,
            self.logoTimer - LOGO_FADE_DURATION
        )

    local pulse =
        1.0 +
        0.03 *
        math.sin(t * 1.25)

    local floatY =
        math.sin(t * 0.90) * 3

    pushMatrix()
    pushStyle()

    translate(
        LOGO_CENTER_X,
        LOGO_CENTER_Y + floatY
    )

    scale(pulse,pulse)

    tint(255,255,255,alpha)
    spriteMode(CENTER)
    sprite(self.logoImage,0,0,self.logoWidth,self.logoHeight)
    noTint()
    GameTitleLogo.subtitle(0,-self.logoHeight*.5-80,alpha,72)

    popStyle()
    popMatrix()
end


function StoryPreview:drawGoButtonIfReady()
    if self.isGameIntro then CutsceneSkip:draw(self.t,Localization and Localization.currentLanguage=="EN");return end

    if self.isGameIntro then
        if self.t < 2.0 then return end
    else
        if self.phase ~= "LOGO" or self.logoTimer < LOGO_GO_DELAY then return end
    end

    local buttonTime = self.isGameIntro and (self.t - 2.0) or (self.logoTimer - LOGO_GO_DELAY)
    local fade =
        clamp(
            buttonTime / 0.35,
            0,
            1
        )

    pushStyle()
    rectMode(CENTER)
    noStroke()

    fill(255,255,255,255*fade)
    rect(
        self.goButton.x,
        self.goButton.y,
        self.goButton.w,
        self.goButton.h
    )

    fill(0,0,0,255*fade)
    font(self.fontName)
    fontSize(72)
    textMode(CENTER)
    text(
        self.isGameIntro and ((Localization and Localization.currentLanguage=="EN") and "SKIP" or "POMIN") or "GO",
        self.goButton.x,
        self.goButton.y
    )

    popStyle()
end


-- =========================================================
-- TEKST
-- =========================================================

function StoryPreview:getStorySpeakerOrigin(speaker)
    if speaker=="IZI" then
        return self.izi.x, (self.izi.y or PATH_Y)+210
    elseif speaker=="ANGELA" then
        return self.angela.x, (self.angela.y or PATH_Y)+210
    elseif speaker=="BOLO" then
        for _,e in ipairs(self.enemies or {}) do
            if e.name=="BOLO" then return e.x,(e.y or PATH_Y)+225 end
        end
    end
    return STORY_W*.5, PATH_Y+210
end

function StoryPreview:drawStoryMovingBlock(txt,timer,duration,sx,sy,fillR,fillG,fillB,outR,outG,outB)
    txt=string.upper(tostring(txt or ""))
    timer=timer or 0
    duration=duration or DIALOG_DURATION
    sx=sx or STORY_W*.5
    sy=sy or PATH_Y+210

    local targetX=STORY_W*.5
    local targetY=DIALOG_CENTER_Y
    local arrive=math.min(.55,math.max(.22,duration*.24))
    local x,y,scaleMul,alpha
    if timer<arrive then
        local p=clamp(timer/arrive,0,1)
        local e=1-(1-p)*(1-p)*(1-p)
        x=sx+(targetX-sx)*e
        y=sy+(targetY-sy)*e
        scaleMul=.78+.22*e
        alpha=255*math.min(1,timer/.12)
    else
        local remain=math.max(.001,duration-arrive)
        local p=clamp((timer-arrive)/remain,0,1)
        local e=p*p*(3-2*p)
        x=targetX+math.sin(p*math.pi)*STORY_W*.008
        y=targetY+STORY_H*.20*e
        scaleMul=1+.05*math.sin(timer*5.2)+.08*e
        if p<=.58 then alpha=255 else
            local fp=(p-.58)/.42
            alpha=255*math.max(0,1-fp*fp)
        end
    end

    local lines=splitLines(txt)
    local blockH=(#lines-1)*DIALOG_LINE_STEP
    local startY=blockH*.5
    pushMatrix(); pushStyle(); translate(x,y); scale(scaleMul,scaleMul)
    font(self.fontName); fontSize(DIALOG_FONT_SIZE); textMode(CENTER)
    for i,line in ipairs(lines) do
        local ly=startY-(i-1)*DIALOG_LINE_STEP
        local outline=7
        fill(outR,outG,outB,alpha)
        text(line,-outline,ly); text(line,outline,ly); text(line,0,ly-outline); text(line,0,ly+outline)
        text(line,-outline,ly-outline); text(line,outline,ly-outline); text(line,-outline,ly+outline); text(line,outline,ly+outline)
        fill(fillR,fillG,fillB,alpha); text(line,0,ly)
    end
    popStyle(); popMatrix()
end

function StoryPreview:drawStoryText(txt,speaker,timer)
    local fillR,fillG,fillB=255,255,255
    local outR,outG,outB=90,90,100
    if speaker=="ANGELA" then
        fillR,fillG,fillB=255,85,175; outR,outG,outB=255,255,255
    elseif speaker=="BOLO" then
        fillR,fillG,fillB=75,220,100; outR,outG,outB=255,255,255
    end
    local sx,sy=self:getStorySpeakerOrigin(speaker)
    self:drawStoryMovingBlock(txt,timer,DIALOG_DURATION,sx,sy,fillR,fillG,fillB,outR,outG,outB)
end


-- =========================================================
-- UI
-- =========================================================

function StoryPreview:drawSmallButton(b,label)

    pushStyle()

    rectMode(CENTER)
    fill(0,0,0,205)
    stroke(255)
    strokeWidth(3)

    rect(
        b.x,b.y,b.w,b.h,12
    )

    fill(255)
    noStroke()
    font(self.fontName)
    fontSize(30)
    textMode(CENTER)

    text(
        label,
        b.x,
        b.y
    )

    popStyle()
end


-- =========================================================
-- SORTOWANIE PO WYSOKOSCI / DEPTH
--
-- Codea liczy Y od dolu:
-- wieksze Y = postac jest wyzej na ekranie -> rysujemy WCZESNIEJ (z tylu)
-- mniejsze Y = postac jest nizej na ekranie -> rysujemy POZNIEJ (z przodu)
-- =========================================================

function StoryPreview:drawUnitsSorted()

    local drawList = {}

    table.insert(
        drawList,
        {
            kind="ANGELA",
            y=self.angela.y or PATH_Y,
            order=1,
            draw=function()
                drawUnit(
                    self:getAngelaImage(),
                    self.angela.x,
                    self.angela.y,
                    self.angela.facing,
                    self.angela.scale
                )
            end
        }
    )

    local showEnemies =
        self.phase == "ENEMY_ENTRY"
        or
        self.phase == "ANGELA_ENTRY_DIALOG"
        or
        self.phase == "ENEMY_STAND"
        or
        self.phase == "ANGELA_ENTRY_DIALOG"
        or
        self.phase == "PREFIGHT_DIALOG"
        or
        self.phase == "FIGHT"
        or
        self.phase == "ENEMY_EXIT"

    if showEnemies then
        for i,e in ipairs(self.enemies) do
            local enemy = e
            local enemyIndex = i

            table.insert(
                drawList,
                {
                    kind="ENEMY",
                    y=enemy.y or PATH_Y,
                    order=10+enemyIndex,
                    draw=function()
                        drawUnit(
                            self:getEnemyImage(
                                enemy,
                                enemyIndex
                            ),
                            enemy.x,
                            enemy.y,
                            enemy.facing,
                            enemy.scale
                        )
                    end
                }
            )
        end
    end

    table.insert(
        drawList,
        {
            kind="IZI",
            y=self.izi.y or PATH_Y,
            order=100,
            draw=function()
                drawUnit(
                    self:getIzzyImage(),
                    self.izi.x,
                    self.izi.y,
                    self.izi.facing,
                    self.izi.scale
                )
            end
        }
    )

    table.sort(
        drawList,
        function(a,b)

            -- Wyzej na ekranie (wieksze Y) idzie najpierw, czyli za innymi.
            if math.abs((a.y or 0)-(b.y or 0)) > 0.5 then
                return (a.y or 0) > (b.y or 0)
            end

            -- Przy prawie tym samym Y stabilny tie-breaker.
            return (a.order or 0) < (b.order or 0)
        end
    )

    for _,item in ipairs(drawList) do
        item.draw()
    end
end


-- =========================================================
-- DRAW
-- =========================================================

function StoryPreview:draw()
    if self.armyPreview then return self.armyPreview:drawNarratedArmy() end
    pushMatrix();translate(self.shakeX or 0,self.shakeY or 0)
    pushStyle();spriteMode(CORNER)
    if self.bg then sprite(self.bg,0,0,STORY_W,STORY_H) else background(0) end
    popStyle()
    self:drawBloodStain();self:drawUnitsSorted();self:drawBloodBurst()
    if self.storyBlood and self.storyBlood.drawEffects then self.storyBlood:drawEffects() end
    popMatrix()
    local cue=1
    for i=#self.narrationCues,1,-1 do if self.t>=self.narrationCues[i] then cue=i;break end end
    local cueStart=self.narrationCues[cue]
    local cueEnd=self.narrationCues[cue+1] or self.narrationDuration
    local alpha=255*math.min(clamp((self.t-cueStart)/.22,0,1),clamp((cueEnd-self.t)/.25,0,1))
    local pulse=1+.025*math.sin(self.t*5.2)
    -- Narrator captions: fixed centre, 100 pixels higher, subtle pulse and fades.
    local lines,current={},""
    pushStyle();font(self.fontName);fontSize(DIALOG_FONT_SIZE*pulse);textMode(CENTER)
    for word in self.narrationCaptions[cue]:gmatch("%S+") do
        local trial=current=="" and word or current.." "..word
        if current~="" and textSize(trial)>STORY_W*.92 then
            lines[#lines+1]=current;current=word
        else current=trial end
    end
    lines[#lines+1]=current
    for i,line in ipairs(lines) do
        local y=STORY_H*.5+100+(#lines-1)*DIALOG_LINE_STEP*.5-(i-1)*DIALOG_LINE_STEP
        fill(0,0,0,alpha)
        for _,off in ipairs({{-7,0},{7,0},{0,-7},{0,7},{-5,-5},{5,-5},{-5,5},{5,5}}) do
            text(line,STORY_W*.5+off[1],y+off[2])
        end
        fill(255,255,255,alpha);text(line,STORY_W*.5,y)
    end
    if self.voiceError then fontSize(30);fill(255,90,90);text(self.voiceError,STORY_W*.5,STORY_H-70) end
    popStyle()
    if self.isGameIntro then CutsceneSkip:draw(self.t,Localization and Localization.currentLanguage=="EN")
    elseif not self.isGameIntro then self:drawSmallButton(self.backButton,"WROC") end
end


function StoryPreview:touched(t)
    if self.armyPreview then
        if t and t.state == BEGAN and inside(t,self.armyPreview.backButton) then
            self.armyPreview:finishScene();return true
        end
        return false
    end
    if not t or t.state~=BEGAN then return false end
    if (self.isGameIntro and CutsceneSkip:hit(t,self.t))
        or (not self.isGameIntro and inside(t,self.backButton)) then self:finishIntro();return true end
    return self.isGameIntro
end


do
StoryPreviewArmy = class()

local W = GAME_W or 2560
local H = GAME_H or 1440
local PATH_Y_MIN = 388.1
local PATH_Y_MAX = 456.8
local PATH_Y = (PATH_Y_MIN + PATH_Y_MAX) * 0.5
local DIALOG_Y = H - 440
local FONT_SIZE = 103
local LINE_STEP = 138
local DIALOG_TIME = 3.0
local POOP_X = 2299.3
local POOP_Y = H - 1102.0

local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
local function inside(t,b)
    return t.x>=b.x-b.w*.5 and t.x<=b.x+b.w*.5 and t.y>=b.y-b.h*.5 and t.y<=b.y+b.h*.5
end
local function splitLines(txt)
    local r={}
    for line in string.gmatch(tostring(txt or "").."\n","(.-)\n") do
        -- Story dialogue should never gain a visual extra row from an
        -- accidental blank line. Three text lines stay exactly 3 lines.
        if line ~= "" then
            r[#r+1]=line
        end
    end
    if #r==0 then r[1]="" end
    return r
end
local function a(name)
    if not asset or not name then return nil end
    local ok,v=pcall(function() return asset[name] end)
    return ok and v or nil
end
local function anim(frames,t,ft)
    if not frames or #frames==0 then return nil end
    return frames[math.floor((t or 0)/(ft or .11))%#frames+1]
end
local function drawUnit(img,x,y,facing,baseScale)
    if not img then return end
    pushMatrix(); pushStyle(); translate(x,y)
    local s=(baseScale or 1.5)*(UNIT_VISUAL_SCALE or 2.20)
    scale(s*(facing or 1),s)
    sprite(img,0,(img.height or 0)*.5)
    popStyle(); popMatrix()
end

local HERO_ASSETS={
 chudy={{"chudy_idle_01","chudy_idle_02"},{"chudy_walk_01","chudy_walk_02","chudy_walk_03","chudy_walk_04"}},
 sebix={{"sebix_idle_01","sebix_idle_02"},{"sebix_walk_01","sebix_walk_02","sebix_walk_03","sebix_walk_04"}},
 alberto={{"alberto_idle_01","alberto_idle_02"},{"alberto_walk_01","alberto_walk_02","alberto_walk_03","alberto_walk_04"}},
 wariat={{"wariat_idle_01","wariat_idle_02"},{"wariat_walk_01","wariat_walk_02","wariat_walk_03","wariat_walk_04"}},
 krakowiak={{"krak_idle_01","krak_idle_02"},{"krak_walk_01","krak_walk_02","krak_walk_03","krak_walk_04"}},
 ojciec={{"ojciec_idle_01","ojciec_idle_02"},{"ojciec_walk_01","ojciec_walk_02","ojciec_walk_03","ojciec_walk_04"}},
 sasha={{"sasha_idle_01","sasha_idle_02"},{"sasha_walk_01","sasha_walk_02","sasha_walk_03","sasha_walk_04"}},
 maria={{"maria_idle_01","maria_idle_02"},{"maria_walk_01","maria_walk_02","maria_walk_03","maria_walk_04"}},
 szajba={{"szajba_idle_01","szajba_idle_02"},{"szajba_walk_01","szajba_walk_02","szajba_walk_03","szajba_walk_04"}},
 franco={{"franco_idle_01","franco_idle_02"},{"franco_walk_01","franco_walk_02","franco_walk_03","franco_walk_04"}},
 jobless={{"citizen_idle_01","citizen_idle_02"},{"citizen_walk_01","citizen_walk_02","citizen_walk_03","citizen_walk_04"}},
 anna={{"anna_idle_01","anna_idle_02"},{"anna_walk_01","anna_walk_02","anna_walk_03","anna_walk_04"}}
}

local function unlockedHeroIds()
    local r={}
    local order=(HeroRoster and HeroRoster.order) or {"chudy","sebix","wariat","ojciec","sasha","maria","jobless"}
    for _,id in ipairs(order) do
        local yes=false
        if achievementManager and achievementManager.isHeroUnlocked then
            local ok,v=pcall(function() return achievementManager:isHeroUnlocked(id) end); yes=ok and v
        elseif HeroRoster and HeroRoster.isUnlocked then yes=HeroRoster.isUnlocked(id) end
        if yes then r[#r+1]=id end
    end
    if #r==0 then r={"chudy","sebix","wariat","ojciec","sasha","maria","jobless"} end
    return r
end

local function heroVisual(id)
    local d=HERO_ASSETS[id] or HERO_ASSETS.chudy
    local idleFrames={}
    for _,n in ipairs(d[1]) do
        local img=a(n)
        if img then idleFrames[#idleFrames+1]=img end
    end
    if #idleFrames==0 then idleFrames[1]=a("chudy_idle_01") end
    local walk={}
    for _,n in ipairs(d[2]) do walk[#walk+1]=a(n) or idleFrames[1] end
    return idleFrames,walk
end

function StoryPreviewArmy:init(scene,onBack,options)
    self.scene=math.max(2,math.min(5,tonumber(scene) or 2))
    self.onBack=onBack
    self.options=options or {}
    self.isGameCutscene=self.options.isGameCutscene==true
    self.liveArena=self.scene==5 and self.options.liveArena==true
    self.goDelay=2.0
    self.endHold=0
    self.fontName="VCROSDMono"
    self.bg=(self.scene==5 and not self.liveArena and (a("stadium_bg_01") or a("story_bg"))) or a("story_bg")
    self.t=0; self.step=1; self.stepT=0; self.finished=false
    self.startDelay=1.0; self.startDelayT=0; self.startReady=false
    self.activeCalls={}; self.callSerial=0
    self.units={}; self.poopParticles={}; self.poopTriggered=false
    self.backButton={x=175,y=82,w=260,h=72}
    self.goButton={x=W*.5,y=140,w=470,h=130}
    self.izi={x=W*.25,y=PATH_Y,facing=1,scale=1.5,run=false}
    self.iziIdleFrames={a("izzy_idle_01") or a("izzy_stand_01"), a("izzy_idle_02") or a("izzy_idle_01") or a("izzy_stand_01")}; self.iziIdle=self.iziIdleFrames[1]; self.iziWalk={a("izzy_walk_01"),a("izzy_walk_02"),a("izzy_walk_03"),a("izzy_walk_04")}
    self.angela={x=W+180,y=PATH_Y+4,facing=-1,scale=1.5,run=false,visible=false}
    self.angelaIdle=a("anga_idle_01"); self.angelaWalk={a("anga_walk_01"),a("anga_walk_02"),a("anga_walk_03"),a("anga_walk_04")}
    self.bolo={x=W*.62,y=PATH_Y-14,facing=1,scale=1.7,visible=false,dead=false}
    self.boloIdle=a("bolo_idle_01"); self.boloDead=a("bolo_dead_01") or a("bolo_idle_01")
    self.logoImage,self.logoWidth,self.logoHeight=GameTitleLogo.load()
    self:setupScene()
end

function StoryPreviewArmy:addHero(id,x,y,order)
    local idleFrames,walk=heroVisual(id)
    self.units[#self.units+1]={id=id,x=x,y=y or PATH_Y,facing=-1,scale=1.5,idleFrames=idleFrames,idle=idleFrames[1],walk=walk,run=false,speed=390,order=order or #self.units+1,visible=true,idleOffset=math.random()*0.32}
end

function StoryPreviewArmy:buildGroup(countMode)
    local ids=unlockedHeroIds(); local wanted={}
    if countMode==1 then
        for _,id in ipairs(ids) do wanted[#wanted+1]=id end
    elseif countMode==2 then
        for _,id in ipairs(ids) do wanted[#wanted+1]=id; wanted[#wanted+1]=id end
    else
        local target=math.min(20,math.max(15,#ids*2))
        local i=1; while #wanted<target do wanted[#wanted+1]=ids[i]; i=i%#ids+1 end
    end

    -- Group the HERO more naturally around a loose crowd position,
    -- scattered similarly to the enemy semicircle in STORY 01.
    local anchorX = W * 0.60
    local anchorY = PATH_Y + 8
    local rows = (countMode==1) and 2 or ((countMode==2) and 3 or 4)
    local rowCaps = (countMode==1) and {4,4} or ((countMode==2) and {5,5,6} or {5,5,5,5})
    local rowSpreadX = {320, 380, 440, 500}
    local rowOffsetY = {34, 4, -28, -58}

    local rowCounts = {}
    local row = 1
    for _,id in ipairs(wanted) do
        while row <= rows and rowCounts[row] and rowCounts[row] >= (rowCaps[row] or rowCaps[#rowCaps]) do
            row = row + 1
        end
        if row > rows then row = rows end
        rowCounts[row] = (rowCounts[row] or 0) + 1
        local slot = rowCounts[row]
        local total = rowCaps[row] or rowCaps[#rowCaps]
        local spread = rowSpreadX[row] or rowSpreadX[#rowSpreadX]
        local baseX = anchorX - spread * 0.5 + ((slot - 1) / math.max(1, total - 1)) * spread
        local jitterX = math.random(-24, 24)
        local jitterY = math.random(-10, 10)
        local x = baseX + jitterX
        local y = anchorY + (rowOffsetY[row] or 0) + jitterY
        self:addHero(id, x, y, #self.units + 1)
    end

    for _,u in ipairs(self.units) do
        u.facing = -1 -- all face Izi while standing in formation
    end
end

function StoryPreviewArmy:setupScene()
    if self.scene==2 then
        self:buildGroup(1)
        self.dialogs={}
        self.narrationDuration=22.047347
        self.narrationCues={0,2.3,5.0,6.4,10.2,12.0,15.1,18.5,20.8,21.5}
        self.narrationCaptions={
            "NO... ZBYTNIO SIE NIE OPIERALA,",
            "MOZE UDAWALA BYM ICH NIE SKRZYWDZIL.",
            "TAK CZY SRAK...",
            "NIE MOZE BYC TAK ZE GRUZINSKI KIBOL\nRZADZI W POLSCE.",
            "POLAK SE NIE POZWOLI!",
            "WIEC ZEBRALEM ARMIE POLSKICH KIBOLI,",
            "A TY GENIUSZU TAKTYKI\nMASZ NAMI POKIEROWAC",
            "TAK BY POLSKA BYLA GUROM\nW TEN DZIEN DZISIEJSZY!",
            "PSIA MAC!",
            "NA NICH!"
        }
    end
end

function StoryPreviewArmy:getUnitImage(u)
    if u.run then return anim(u.walk,self.t,.11) or u.idle end
    local frames=u.idleFrames or {u.idle}
    return anim(frames,self.t+(u.idleOffset or 0),.28) or u.idle
end
function StoryPreviewArmy:drawUnits()
    local list={}
    if self.izi.x>-250 and self.izi.x<W+250 then
        list[#list+1]={y=self.izi.y,draw=function()
            local img
            if self.izi.run then
                img=anim(self.iziWalk,self.t,.11) or self.iziIdle
            else
                img=anim(self.iziIdleFrames,self.t,.28) or self.iziIdle
            end
            drawUnit(img,self.izi.x,self.izi.y,self.izi.facing,self.izi.scale)
        end}
    end
    for _,u in ipairs(self.units) do
        if u.visible and u.x<W+300 then
            local uu=u
            list[#list+1]={y=u.y,draw=function()
                drawUnit(self:getUnitImage(uu),uu.x,uu.y,uu.facing,uu.scale)
            end}
        end
    end
    if self.bolo.visible then list[#list+1]={y=self.bolo.y,draw=function() drawUnit(self.bolo.dead and self.boloDead or self.boloIdle,self.bolo.x,self.bolo.y,self.bolo.facing,self.bolo.scale) end} end
    if self.angela.visible and self.angela.x>-250 and self.angela.x<W+250 then list[#list+1]={y=self.angela.y,draw=function() drawUnit(self.angela.run and (anim(self.angelaWalk,self.t,.11) or self.angelaIdle) or self.angelaIdle,self.angela.x,self.angela.y,self.angela.facing,self.angela.scale) end} end
    table.sort(list,function(a,b) return a.y>b.y end); for _,e in ipairs(list) do e.draw() end
end

function StoryPreviewArmy:finishScene()
    if self.finished then return end
    self.finished=true
    if self.voiceSource and self.voiceSource.stop then pcall(function()self.voiceSource:stop()end) end
    self.voiceSource=nil
    if self.onBack then self.onBack() end
end

function StoryPreviewArmy:drawGoButton()
    if self.isGameCutscene then CutsceneSkip:draw(self.t,Localization and Localization.currentLanguage=="EN") end
end

function StoryPreviewArmy:updateNarratedArmy(dt)
    if self.finished then return end
    dt=math.max(0,dt or .016)
    if not self.voiceStarted then
        self.voiceStarted=true
        local volume=GameAudio and GameAudio.sfxVolume or .8
        if GameAudio and GameAudio.enabled==false then volume=0 end
        local ok,source=pcall(function()return sound(asset.wstep_02_newintro,volume,1,0,false)end)
        if voiceDiagNote then voiceDiagNote('wstep_02_newintro',ok and source~=nil) end
        if ok and source then self.voiceSource=source
        else self.voiceError="BRAK GLOSU: DODAJ wstep_02_newintro.wav" end
    end
    self.t=math.min(self.narrationDuration+2,self.t+dt)
    if self.t>=self.narrationDuration then
        if not self.armyExit then
            self.armyExit={iziX=self.izi.x,units={}}
            for i,u in ipairs(self.units)do self.armyExit.units[i]=u.x;u.facing=1;u.run=true end
            self.izi.facing=1;self.izi.run=true
        end
        local elapsed=self.t-self.narrationDuration
        self.izi.x=self.armyExit.iziX+(W+300-self.armyExit.iziX)*clamp(elapsed/2,0,1)
        for i,u in ipairs(self.units)do
            local x=self.armyExit.units[i]
            u.x=x+(W+350+i*20-x)*clamp(elapsed/(1.65+(i%4)*.1),0,1)
        end
        if elapsed>=2 then self:finishScene() end
    end
end

function StoryPreviewArmy:drawNarratedArmy()
    pushStyle();spriteMode(CORNER)
    if self.bg then sprite(self.bg,0,0,W,H) else background(0) end
    popStyle();self:drawUnits()
    local cue=1
    for i=#self.narrationCues,1,-1 do if self.t>=self.narrationCues[i] then cue=i;break end end
    local finish=self.narrationCues[cue+1] or self.narrationDuration
    local alpha=255*math.min(clamp((self.t-self.narrationCues[cue])/.18,0,1),clamp((finish-self.t)/.18,0,1))
    pushStyle();font(self.fontName);fontSize(103*(1+.025*math.sin(self.t*5.2)));textMode(CENTER)
    local lines={}
    for paragraph in (self.narrationCaptions[cue].."\n"):gmatch("(.-)\n") do
        local current=""
        for word in paragraph:gmatch("%S+")do
            local trial=current=="" and word or current.." "..word
            if current~="" and textSize(trial)>W*.92 then lines[#lines+1]=current;current=word else current=trial end
        end
        lines[#lines+1]=current
    end
    for i,line in ipairs(lines)do
        local y=H*.5+100+(#lines-1)*69-(i-1)*138
        fill(0,0,0,alpha)
        for _,d in ipairs({{-7,0},{7,0},{0,-7},{0,7},{-5,-5},{5,5},{-5,5},{5,-5}})do text(line,W*.5+d[1],y+d[2])end
        fill(255,255,255,alpha);text(line,W*.5,y)
    end
    if self.voiceError then fontSize(30);fill(255,90,90);text(self.voiceError,W*.5,H-70)end
    popStyle()
    self:drawGoButton()
    if not self.isGameCutscene then
        pushStyle();font(self.fontName);fontSize(38);fill(255);textMode(CENTER);text("POWROT",self.backButton.x,self.backButton.y);popStyle()
    end
end

end
