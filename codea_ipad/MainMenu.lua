-- MainMenu.lua | 2026-12-13
-- Hooligan Numer Jeden by Tomasz Ortyl
-- CODEA (iPad) | nowe menu z Androida (FILMIKI, naglowki, podpis) + przycisk TWORCA zostaje; FILMIKI: SAMOUCZEK na cytrynowym tle pod FILMIK 13 / FINAL
-- DEMO PODGLAD | przycisk FINAL w FILMIKACH = DEMO, zawsze odblokowany gdy DEMO_FILM_TEST
-- V46 | FINAL: pikselowy blysk jak na kartach (tez zablokowany) || V43 | FINAL/END STORY srebrny (odblokowany z blyskiem); podpowiedz po dotknieciu zablokowanego filmiku (fade 0.5/2.5/0.5, szybka zmiana 0.15), rozmiar 46
-- V42 | FILMIKI: czerwony naglowek, siatka 3x4 bialych pol (ODBLOKUJ na czerwono), zlota SCENA FINALOWA, BACK jako napis, falowanie; podpis AUTOR: KREATYWNY TOMEK
-- BG PIXELS | kwadraty w tle: 188 zamiast 250, jasnosc 22-50 zamiast 8-28 (widoczne na AMOLED)
-- RELEASE | creator (TWORCA) button removed from main menu; DeveloperScreen.lua kept (holds the films)
-- BONUS SCENE | entering FILMIKI no longer auto-plays the bonus scene; it plays only from the SCENA FINALOWA button
-- FILM 13 | FILMIKI: FILMIK 13 (Bolo defeat finale) bottom-left, SCENA FINALOWA moved bottom-right
-- FINAL SCENE | locked label: beat the game + unlock all 12 scenes
-- READIMAGE | uses readImageCompat() instead of deprecated readImage (modern warning)
-- MODERN FIX | menu screens use clearScreenBlack() instead of background(0): in Codea modern background() no longer covered the game underneath
-- BONUS FILM | FILMIKI: 13th field SCENA FINALOWA under the two columns (red while locked)
-- FREE FIGHT | new bottom button WOLNA ARENA / FREE FIGHT (red and locked until the game is beaten)
-- LOGO GRY | PL: wmap_logo, EN: logo_gry_uk (HOOLIGAN ONE).
-- Brak pliku -> awaryjnie logo drugiego jezyka. Oba pliki maja ten sam
-- rozmiar; w menu i na ekranie koncowym logo ma szerokosc 1200 px.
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

-- MainMenu.lua | 2026-09-16 00:00
-- START / CONTINUE / KARTY / TWORCA / OPCJE

MainMenu = class()

function MainMenu:init(onStart,onContinue,onCards,onCreator,hasContinue,onFilm,onCredits,onFreeFight)

    self.onStart = onStart
    self.onContinue = onContinue
    self.onCards = onCards
    self.onCreator = onCreator
    self.onFilm = onFilm
    self.onCredits = onCredits
    self.onFreeFight = onFreeFight

    self.hasContinue =
        hasContinue == true

    self.screen = "main"
    self.fontName = "VCROSDMono"

    ------------------------------------------------
    -- UKLAD 2 KOLUMN:
    -- LEWA = logo + podtytul
    -- PRAWA = menu
    -- Oba bloki sa celowo zblizone do osi srodka o 100 px.
    ------------------------------------------------
    self.menuX = GAME_W * 0.75 - 100

    local x =
        self.menuX

    local w =
        720

    local h =
        100

    -- Prawy blok menu jest wycentrowany w prawej polowie ekranu.
    local menuCenterY = GAME_H * 0.50
    local menuStep = 145

    self.startButton = {
        x=x,y=menuCenterY + menuStep*2,w=w,h=h
    }

    self.continueButton = {
        x=x,y=menuCenterY + menuStep,w=w,h=h
    }

    self.cardsButton = {
        x=x,y=menuCenterY,w=w,h=h
    }

    self.creatorButton = {
        x=x,y=menuCenterY - menuStep,w=w,h=h
    }

    self.optionsButton = {
        x=x,y=menuCenterY - menuStep*2,w=w,h=h
    }

    self.achievementsButton={x=self.menuX,y=menuCenterY-menuStep*3,w=w,h=h,floatPhase=2.6}

    self.creditsButton={x=x,y=0,w=w,h=h,floatPhase=2.7}
    self.filmsButton={x=x,y=0,w=w,h=h,floatPhase=1.8}
    -- WOLNA ARENA: ostatni przycisk (nagroda za ukonczenie gry).
    self.freeFightButton={x=x,y=0,w=w,h=h,floatPhase=0.9}
    self.freeFightHint=0
    -- CODEA: menu TWORCA zostaje (podglad filmikow, samouczka, testy).
    for i,button in ipairs({self.startButton,self.continueButton,self.cardsButton,self.filmsButton,
        self.creatorButton,self.optionsButton,self.achievementsButton,self.creditsButton,
        self.freeFightButton}) do
        button.y=menuCenterY+(5-i)*118
    end

    -- Pod dwiema kolumnami: FILMIK 13 (pokonanie Bolo) z lewej,
    -- SCENA FINALOWA (nagroda za 12 filmikow) z prawej.
    -- V42: siatka 3 x 4 (rzedami), pod nia FILMIK 13 + SCENA FINALOWA.
    self.filmButtons={}
    for column=1,AchievementData.storyFilmCount do
        local col=(column-1)%3
        local row=math.floor((column-1)/3)
        self.filmButtons[column]={
            x=GAME_W*.5+(col-1)*720,y=1075-row*150,w=640,h=112,floatPhase=column*.7
        }
    end
    local finalFilm=AchievementData.finalFilmId or 13
    self.filmButtons[finalFilm]={x=GAME_W*.5-380,y=1075-4*150,w=680,h=112,floatPhase=13*.7}
    self.bonusFilmButton={x=GAME_W*.5+380,y=1075-4*150,w=680,h=112,floatPhase=14*.7}
    -- SAMOUCZEK: na srodku pod FILMIK 13 / FINAL, zawsze dostepny.
    self.tutorialFilmButton={x=GAME_W*.5,y=1075-5*150,w=680,h=112,floatPhase=15*.7}

    self.polishButton = {
        x=GAME_W*0.50,y=GAME_H*0.66,w=720,h=100
    }

    self.englishButton = {
        x=GAME_W*0.50,y=GAME_H*0.55,w=720,h=100
    }

    self.soundButton = {
        x=GAME_W*0.50,y=GAME_H*0.40,w=720,h=100
    }

    self.musicVolumeSlider = {
        x=GAME_W*0.50,y=GAME_H*0.31,w=720,h=42
    }
    self.sfxVolumeSlider = {
        x=GAME_W*0.50,y=GAME_H*0.20,w=720,h=42
    }
    self.draggingSlider = nil

    self.backButton = {
        x=GAME_W*0.50,y=GAME_H*0.08,w=520,h=100
    }

    ------------------------------------------------
    -- LEWA KOLUMNA
    ------------------------------------------------
    -- Logo + ZEMSTA CHULIGANA traktujemy jako jeden wspolny blok.
    -- W poziomie calosc jest wycentrowana w lewej polowie ekranu.
    self.logoX = GAME_W * 0.25 + 100
    self.subtitleX = self.logoX

    self.logoImage,self.logoWidth,self.logoHeight,self.legacyLogoHeight = GameTitleLogo.load()
    self.logoLanguage = Localization and Localization.currentLanguage or "PL"
    -- Top-left title block; preserve the logo width and aspect ratio.
    self.logoY = GAME_H - 70 - self.logoHeight*.5
    self.subtitleSize = 80
    self.subtitleY = self.logoY - self.logoHeight*.5 - 70
    -- Sam napis 15 px wyzej; subtitleY dalej wyznacza uklad sceny Izziego.
    self.subtitleTextY = self.subtitleY + 15
    -- Napis pod logo: puls skali + plynne przejscie bialy <-> czerwony.
    -- subtitleColorFade = sekundy jednego przejscia (bialy->czerwony),
    -- pelny cykl bialy->czerwony->bialy trwa 2x tyle.
    self.subtitleColorFade = 4.0
    self.subtitleRed = {235,30,40}

    -- Reuse the two existing portrait frames, silently.
    self.izzyMenuFrames = {}
    for _,i in ipairs({2,3}) do
        local ok,img=pcall(function()
            return readImageCompat(asset[string.format("izzy_talk_%02d",i)])
        end)
        if ok and img then self.izzyMenuFrames[i]=img end
    end
    self.izzyMenuFrame=2
    self.izzyMenuTimer=0
    self.izzyMenuDuration=4+math.random()
    local size=math.min(1254,math.max(400,self.subtitleY-15))
    self.izzyMenuPortrait={x=self.logoX,y=size*.5-70,w=size,h=size}

    ------------------------------------------------
    -- ZYWE TLO: bardzo ciemne, wolno dryfujace piksele/kwadraty.
    -- Gestosc x2, rozmiar do ok. 78 px (+30%).
    ------------------------------------------------
    self.backgroundPixels = MainMenu.createBackgroundPixels()

    ------------------------------------------------
    -- Delikatny ruch logo
    ------------------------------------------------
    self.logoFloatAmplitude = 3
    self.logoFloatSpeed = 0.90
    self.logoPulseSpeed = 1.25
    self.logoPulseAmount = 0.03

    ------------------------------------------------
    -- Delikatne plywanie przyciskow (tylko wizualne).
    -- Hitboxy pozostaja na bazowych pozycjach.
    ------------------------------------------------
    self.floatAmplitude = 5
    self.floatSpeed = 1.10

    self.startButton.floatPhase = 0.00
    self.continueButton.floatPhase = 0.75
    self.cardsButton.floatPhase = 1.50
    self.creatorButton.floatPhase = 2.25
    self.optionsButton.floatPhase = 3.00

    self.polishButton.floatPhase = 0.40
    self.englishButton.floatPhase = 1.35
    self.soundButton.floatPhase = 1.85
    self.backButton.floatPhase = 2.30
end


function MainMenu:isInside(touch,button)

    return
        touch.x >= button.x-button.w*0.5
        and
        touch.x <= button.x+button.w*0.5
        and
        touch.y >= button.y-button.h*0.5
        and
        touch.y <= button.y+button.h*0.5
end


function MainMenu:drawButton(button,label,active)

    pushStyle()

    local t = ElapsedTime or 0
    local phase = button.floatPhase or 0
    local drawY = button.y + math.sin(t*self.floatSpeed + phase)*self.floatAmplitude

    rectMode(CENTER)
    noStroke()

    if active == false then
        fill(85,85,85,255)
    else
        fill(255,255,255,255)
    end

    rect(
        button.x,
        drawY,
        button.w,
        button.h
    )

    if active == false then
        fill(25,25,25,255)
    else
        fill(0,0,0,255)
    end

    font(self.fontName)
    fontSize(66)
    textMode(CENTER)

    text(
        label,
        button.x,
        drawY
    )

    popStyle()
end


function MainMenu:drawLogoBlock()
    -- Zmiana jezyka w OPCJACH od razu podmienia logo (PL / EN).
    local language = Localization and Localization.currentLanguage or "PL"
    if self.logoLanguage ~= language then
        self.logoLanguage = language
        self.logoImage,self.logoWidth,self.logoHeight,self.legacyLogoHeight = GameTitleLogo.load()
    end

    pushStyle()

    local t = ElapsedTime or 0

    local offsetX =
        math.sin(t*self.logoFloatSpeed) * self.logoFloatAmplitude

    local offsetY =
        math.cos(t*self.logoFloatSpeed) * self.logoFloatAmplitude

    local scalePulse =
        1.0 + math.sin(t*self.logoPulseSpeed) * self.logoPulseAmount

    if self.logoImage then
        spriteMode(CENTER)
        sprite(
            self.logoImage,
            self.logoX + offsetX,
            self.logoY + offsetY,
            self.logoWidth * scalePulse,
            self.logoHeight * scalePulse
        )
    end

    local fade = self.subtitleColorFade or 4.0
    local k = 0.5 - 0.5*math.cos(t*math.pi/fade)
    local red = self.subtitleRed or {235,30,40}
    fill(255+(red[1]-255)*k, 255+(red[2]-255)*k, 255+(red[3]-255)*k)
    font(self.fontName)
    fontSize(self.subtitleSize*scalePulse)
    textMode(CENTER)

    text(
        Localization.currentLanguage=="EN" and "HOOLIGAN REVENGE" or "ZEMSTA CHULIGANA",
        self.subtitleX + offsetX*0.35,
        (self.subtitleTextY or self.subtitleY) + offsetY*0.35
    )

    popStyle()
end


-- WSPOLNE TLO MAIN MENU: czern + wolno dryfujace ciemne piksele.
-- Uzywane tez przez TEAM MANAGER i podglad kart / talii runu:
--   self.backgroundPixels = MainMenu.createBackgroundPixels()
--   background(0); MainMenu.drawBackgroundPixels(self)
function MainMenu.createBackgroundPixels()
    local pixels = {}
    for i=1,188 do
        local size = math.random(10,78)
        local speed = math.random(6,24)
        local angle = math.random() * math.pi * 2
        local shade = math.random(22,50)
        table.insert(pixels,{
            x = math.random() * GAME_W,
            y = math.random() * GAME_H,
            size = size,
            vx = math.cos(angle) * speed,
            vy = math.sin(angle) * speed,
            shade = shade,
            alpha = math.random(80,180),
            phase = math.random() * math.pi * 2
        })
    end
    return pixels
end

function MainMenu:drawBackgroundPixels()

    pushStyle()
    rectMode(CENTER)
    noStroke()

    local t = ElapsedTime or 0

    for _,p in ipairs(self.backgroundPixels or {}) do
        local margin = (p.size or 20) * 1.5
        local spanX = GAME_W + margin * 2
        local spanY = GAME_H + margin * 2

        local x = ((p.x + (p.vx or 0) * t + margin) % spanX) - margin
        local y = ((p.y + (p.vy or 0) * t + margin) % spanY) - margin

        -- Minimalny puls jasnosci, nadal w zakresie czern / bardzo ciemna szarosc.
        local pulse = 0.82 + 0.18 * math.sin(t * 0.45 + (p.phase or 0))
        local shade = math.floor((p.shade or 16) * pulse + 0.5)

        fill(shade,shade,shade,p.alpha or 120)
        rect(x,y,p.size,p.size)
    end

    popStyle()
end


function MainMenu:updateIzzyPortrait(dt)
    self.izzyMenuTimer=self.izzyMenuTimer+math.max(0,dt or 0)
    while self.izzyMenuTimer>=self.izzyMenuDuration do
        self.izzyMenuTimer=self.izzyMenuTimer-self.izzyMenuDuration
        self.izzyMenuFrame=self.izzyMenuFrame==2 and 3 or 2
        self.izzyMenuDuration=self.izzyMenuFrame==3 and 2 or (4+math.random())
    end
end

function MainMenu:drawIzzyPortrait()
    if self.izzyTraining==nil and BoxingLoadingPreview and BoxingLoadingPreview.fitTitleScene then
        local ok,training=pcall(BoxingLoadingPreview,nil)
        self.izzyTraining=false
        if ok and training.bag and #training.punch>0 then
            self.trainingY,self.trainingZoom=training:fitTitleScene(
                self.logoX,35,math.max(155,self.subtitleY-self.subtitleSize*.5-30),GAME_W*.5-35)
            self.izzyTraining=training
        end
    end
    if self.izzyTraining then
        self.izzyTraining:update(DeltaTime or 0)
        self.izzyTraining:drawScene(self.logoX,self.trainingY-75,self.trainingZoom*2)
        return
    end

    local img=self.izzyMenuFrames[self.izzyMenuFrame] or self.izzyMenuFrames[2] or self.izzyMenuFrames[3]
    if not img then return end
    local p=self.izzyMenuPortrait
    pushStyle();spriteMode(CENTER);noTint()
    sprite(img,p.x,p.y,p.w,p.h)
    popStyle()
end

function MainMenu:drawMain()
    if self.achievementView then self.achievementView:draw();return end
    self:drawButton(self.achievementsButton,Localization.currentLanguage=="EN" and "ACHIEVEMENTS" or "ACHIEVEMENTY",true)

    self:drawButton(self.creditsButton,Localization.currentLanguage=="EN" and "CREDITS" or "TWORCA GRY",true)
    self:drawButton(self.filmsButton,Localization.currentLanguage=="EN" and "CUTSCENES" or "FILMIKI",true)

    self:updateIzzyPortrait(DeltaTime or 0)
    self:drawIzzyPortrait()
    self:drawLogoBlock()

    self:drawButton(
        self.startButton,
        L("start"),
        true
    )

    self:drawButton(
        self.continueButton,
        Localization.currentLanguage == "PL"
        and "KONTYNUUJ"
        or "CONTINUE",
        self.hasContinue
    )

    self:drawButton(
        self.cardsButton,
        Localization.currentLanguage == "PL"
        and "KARTY"
        or "CARDS",
        true
    )

    self:drawButton(
        self.creatorButton,
        Localization.currentLanguage == "PL"
        and "TWORCA"
        or "DEVELOPER",
        true
    )

    self:drawButton(
        self.optionsButton,
        L("options"),
        true
    )

    self:drawFreeFightButton()
    self:drawAuthorCredit()
end

-- V42: podpis autora pod ostatnim przyciskiem (styl komunikatu o przerwanej grze).
function MainMenu:fullGameButtonRect()
    local b=self.freeFightButton
    local h=b.h*.78
    return {x=b.x,y=b.y-b.h*.5-28-h*.5,w=b.w,h=h}
end

function MainMenu:showFullGameButton()
    return FullGame~=nil and not FullGame.isOwned()
end

function MainMenu:drawAuthorCredit()
    if (self.freeFightHint or 0)>0 then return end
    local b=self.freeFightButton
    local en=Localization.currentLanguage=="EN"
    -- DEMO: zamiast podpisu czerwony przycisk PELNA WERSJA (do zakupu).
    if self:showFullGameButton() then
        local r=self:fullGameButtonRect()
        local pulse=1+.03*math.sin((ElapsedTime or 0)*4)
        pushStyle();rectMode(CENTER);noStroke();fill(235,25,35)
        rect(r.x,r.y,r.w*pulse,r.h*pulse)
        font(self.fontName);textMode(CENTER);fill(255);fontSize(58*pulse)
        text(en and "FULL VERSION" or "PELNA WERSJA",r.x,r.y)
        popStyle()
        return
    end
    pushStyle();font(self.fontName);textMode(CENTER);fill(235,40,40);fontSize(34)
    text(en and "BY KREATYWNY TOMEK" or "AUTOR: KREATYWNY TOMEK",b.x,b.y-b.h*.5-42)
    popStyle()
end

-- WOLNA ARENA: zablokowana = czerwony przycisk z informacja jak odblokowac.
function MainMenu:drawFreeFightButton()
    local b=self.freeFightButton
    local en=Localization.currentLanguage=="EN"
    local unlocked=FreeFight and FreeFight.isUnlocked and FreeFight:isUnlocked()
    if unlocked then
        self:drawButton(b,en and "FREE FIGHT" or "WOLNA ARENA",true)
        return
    end
    pushStyle()
    local t=ElapsedTime or 0
    local drawY=b.y+math.sin(t*self.floatSpeed+(b.floatPhase or 0))*self.floatAmplitude
    rectMode(CENTER);noStroke();fill(200,28,38,255);rect(b.x,drawY,b.w,b.h)
    font(self.fontName);textMode(CENTER);fill(255)
    fontSize(50);text(en and "FREE FIGHT" or "WOLNA ARENA",b.x,drawY+16)
    fontSize(26);text(en and "LOCKED - BEAT THE GAME" or "ZABLOKOWANE - UKONCZ GRE",b.x,drawY-28)
    popStyle()
    if (self.freeFightHint or 0)>0 then
        self.freeFightHint=self.freeFightHint-(DeltaTime or 0)
        pushStyle();font(self.fontName);textMode(CENTER);fill(255,220,40);fontSize(30)
        text(en and "DEFEAT BOLO IN THE STORY TO UNLOCK" or "POKONAJ BOLO W FABULE, ABY ODBLOKOWAC",b.x,b.y-b.h*.5-26)
        popStyle()
    end
end


function MainMenu:drawAudioSlider(slider,volume,labelPL,labelEN)
    pushStyle()
    local left = slider.x-slider.w*0.5
    local knobX = left+slider.w*volume

    font(self.fontName)
    fontSize(44)
    textMode(CENTER)
    fill(255)
    local prefix = Localization.currentLanguage == "PL" and labelPL or labelEN
    text(prefix.."  "..tostring(math.floor(volume*100+0.5)).."%",slider.x,slider.y+62)

    rectMode(CENTER)
    noStroke()
    fill(95,95,95,255)
    rect(slider.x,slider.y,slider.w,14)
    fill(255)
    rect((left+knobX)*0.5,slider.y,math.max(4,knobX-left),14)
    fill(230,35,40,255)
    rect(knobX,slider.y,34,52)
    popStyle()
end

function MainMenu:setAudioSliderFromTouch(sliderName,touch)
    local slider = sliderName == "music" and self.musicVolumeSlider or self.sfxVolumeSlider
    local left = slider.x-slider.w*0.5
    local value = math.max(0,math.min(1,(touch.x-left)/slider.w))
    if sliderName == "music" then
        if setGameMusicVolume then setGameMusicVolume(value) end
    else
        if setGameSfxVolume then setGameSfxVolume(value) end
    end
    return true
end

function MainMenu:drawOptions()

    pushStyle()

    fill(255)
    font(self.fontName)
    fontSize(84)
    textMode(CENTER)

    text(
        L("language"),
        GAME_W*0.50,
        GAME_H*0.80
    )

    popStyle()

    local plLabel =
        Localization.currentLanguage == "PL"
        and ("> "..L("polish").." <")
        or L("polish")

    local enLabel =
        Localization.currentLanguage == "EN"
        and ("> "..L("english").." <")
        or L("english")

    self:drawButton(
        self.polishButton,
        plLabel,
        true
    )

    self:drawButton(self.englishButton,enLabel,true)

    local soundLabel
    if Localization.currentLanguage == "PL" then
        soundLabel = (isGameAudioEnabled and isGameAudioEnabled()) and "DZWIEK: WL." or "DZWIEK: WYL."
    else
        soundLabel = (isGameAudioEnabled and isGameAudioEnabled()) and "SOUND ON" or "SOUND OFF"
    end
    self:drawButton(self.soundButton,soundLabel,true)

    local musicVolume = getGameMusicVolume and getGameMusicVolume() or 0.55
    local sfxVolume = getGameSfxVolume and getGameSfxVolume() or 0.80
    self:drawAudioSlider(self.musicVolumeSlider,musicVolume,"MUZYKA","MUSIC")
    self:drawAudioSlider(self.sfxVolumeSlider,sfxVolume,"EFEKTY","SFX")

    self:drawButton(self.backButton,L("back"),true)
end


function MainMenu:drawFilms()
    local en=Localization.currentLanguage=="EN"
    local t=ElapsedTime or 0
    local function bob(b)
        return b.y+math.sin(t*self.floatSpeed+(b.floatPhase or 0))*self.floatAmplitude
    end
    pushStyle()
    font(self.fontName)
    textMode(CENTER)
    rectMode(CENTER)
    noStroke()
    -- Naglowek: czerwony prostokat, bialy napis.
    fill(200,28,38,255);rect(GAME_W*.5,GAME_H*.87,900,150)
    fill(255);fontSize(96)
    text(en and "CUTSCENES" or "FILMIKI",GAME_W*.5,GAME_H*.87)
    for column,button in pairs(self.filmButtons) do
        local unlocked=achievementManager and achievementManager:isStoryFilmUnlocked(column)
        local y=bob(button)
        fill(255);rect(button.x,y,button.w,button.h)
        fontSize(60)
        if unlocked then
            fill(0);text((en and "SCENE " or "FILMIK ")..column,button.x,y)
        else
            fill(220,25,35);text(en and "UNLOCK" or "ODBLOKUJ",button.x,y)
        end
    end
    -- V46: FINAL / END STORY srebrny + pikselowy ukosny blysk jak na kartach w HUD
    -- (0.4 s co 2 s); zablokowany przygaszony ze slabszym blyskiem.
    local b=self.bonusFilmButton
    local y=bob(b)
    local bonusUnlocked=DEMO_FILM_TEST or (achievementManager and achievementManager:isCompleted("story_all_films"))
    local label=en and "END STORY" or "FINAL"
    if DEMO_FILM_TEST then label="DEMO" end
    if bonusUnlocked then fill(196,199,206,255) else fill(118,120,126,255) end
    rect(b.x,y,b.w,b.h)
    self:drawFinalShine(b,y,t,bonusUnlocked and 1 or .55)
    if bonusUnlocked then fill(0) else fill(62,63,68,255) end
    fontSize(60)
    text(label,b.x,y)
    -- SAMOUCZEK: cytrynowe tlo, granatowy napis.
    local tb=self.tutorialFilmButton
    local ty=bob(tb)
    fill(255,244,110,255);rect(tb.x,ty,tb.w,tb.h)
    fill(22,36,120,255);fontSize(60)
    text(en and "TUTORIAL" or "SAMOUCZEK",tb.x,ty)
    self:drawFilmHint()
    -- BACK: sam duzy bialy napis.
    fill(255);fontSize(84)
    text(L("back"),self.backButton.x,bob(self.backButton))
    popStyle()
end

-- V46: ukosny pas swiatla z pikselowych schodkow 12 px (jak drawBuildShine kart).
function MainMenu:drawFinalShine(b,cy,t,strength)
    local period,sweep=2.0,0.40
    local lt=(t or 0)%period
    if lt>sweep then return end
    local p=lt/sweep
    local W,H=b.w,b.h
    local slope=.45
    local travel=W+H*slope+120
    local center=-60+travel*p
    local fade=math.sin(p*math.pi)*(strength or 1)
    local left,bottom=b.x-W*.5,cy-H*.5
    pushStyle();rectMode(CORNER);noStroke()
    for _,layer in ipairs({{54,80},{26,170}}) do
        local half,alpha=layer[1]*.5,layer[2]*fade
        fill(255,255,255,alpha)
        local yy=0
        while yy<H do
            local h=math.min(12,H-yy)
            local cx=center-(yy+h*.5)*slope
            local x0=math.max(0,cx-half)
            local x1=math.min(W,cx+half)
            if x1>x0 then rect(left+x0,bottom+yy,x1-x0,h) end
            yy=yy+12
        end
    end
    popStyle()
end

-- V43: podpowiedz pod dolnym rzedem: 0.5 s pojawienie, 2.5 s, 0.5 s znikanie.
-- Nowe dotkniecie w trakcie: stary napis gasnie w 0.15 s, potem nowy.
function MainMenu:showFilmHint(txt)
    local h=self.filmHint
    local a=h and self:filmHintAlpha(h) or 0
    if a>0.01 then
        self.filmHintSwitch={text=h.text,a0=a,t=0}
        self.filmHint={text=txt,age=-0.15}
    else
        self.filmHint={text=txt,age=0}
    end
end

function MainMenu:filmHintAlpha(h)
    local age=h.age or 0
    if age<0 then return 0 end
    if age<0.5 then return age/0.5 end
    if age<3.0 then return 1 end
    if age<3.5 then return (3.5-age)/0.5 end
    return 0
end

function MainMenu:drawFilmHint()
    local dt=DeltaTime or 0
    local tb=self.tutorialFilmButton
    local y=tb.y-tb.h*.5-52
    pushStyle();font(self.fontName);textMode(CENTER);fontSize(46)
    local sw=self.filmHintSwitch
    if sw then
        sw.t=sw.t+dt
        local a=sw.a0*math.max(0,1-sw.t/0.15)
        fill(235,40,40,255*a);text(sw.text,GAME_W*.5,y)
        if sw.t>=0.15 then self.filmHintSwitch=nil end
    end
    local h=self.filmHint
    if h then
        h.age=h.age+dt
        local a=self:filmHintAlpha(h)
        if a>0 then fill(235,40,40,255*a);text(h.text,GAME_W*.5,y) end
        if h.age>=3.5 then self.filmHint=nil end
    end
    popStyle()
end

function MainMenu:draw()

    clearScreenBlack()
    self:drawBackgroundPixels()

    if self.screen == "options" then
        self:drawOptions()
    elseif self.screen == "films" then
        self:drawFilms()
    else
        self:drawMain()
    end
end


function MainMenu:touched(touch)
    if not touch then return false end
    if self.screen=="films" then
        if touch.state~=BEGAN then return true end
        if self:isInside(touch,self.backButton) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self.screen="main"
            return true
        end
        local en=Localization.currentLanguage=="EN"
        if self:isInside(touch,self.tutorialFilmButton) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            if self.onFilm then self.onFilm("tutorial") end
            return true
        end
        if self:isInside(touch,self.bonusFilmButton) then
            if DEMO_FILM_TEST or (achievementManager and achievementManager:isCompleted("story_all_films")) then
                if gameAudioMenuClick then gameAudioMenuClick() end
                if self.onFilm then self.onFilm("bonusReplay") end
            else
                self:showFilmHint(en and "BEAT THE GAME + ALL 12 SCENES" or "UKONCZ GRE + 12 FILMIKOW")
            end
            return true
        end
        for column,button in ipairs(self.filmButtons) do
            if self:isInside(touch,button) then
                if achievementManager and achievementManager:isStoryFilmUnlocked(column) then
                    if self.onFilm then self.onFilm(column) end
                elseif column==(AchievementData.finalFilmId or 13) then
                    self:showFilmHint(en and "DEFEAT BOLO" or "POKONAJ BOLO")
                else
                    self:showFilmHint((en and "FINISH ARENA " or "UKONCZ ARENE ")..column)
                end
                break
            end
        end
        return true
    end
    if self.achievementView then return self.achievementView:touched(touch) end
    if self.screen=="main" and touch.state==BEGAN and self:isInside(touch,self.achievementsButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self.achievementView=AchievementStatusView(function()self.achievementView=nil end)
        return true
    end

    if self.screen == "options" then
        local function insideSlider(slider)
            return touch.x >= slider.x-slider.w*0.5-24
                and touch.x <= slider.x+slider.w*0.5+24
                and touch.y >= slider.y-44 and touch.y <= slider.y+44
        end

        if touch.state == BEGAN then
            if insideSlider(self.musicVolumeSlider) then
                self.draggingSlider = "music"
                self:setAudioSliderFromTouch("music",touch)
                return true
            elseif insideSlider(self.sfxVolumeSlider) then
                self.draggingSlider = "sfx"
                self:setAudioSliderFromTouch("sfx",touch)
                if gameAudioMenuClick then gameAudioMenuClick() end
                return true
            end
        elseif touch.state == MOVING and self.draggingSlider then
            self:setAudioSliderFromTouch(self.draggingSlider,touch)
            return true
        elseif (touch.state == ENDED or touch.state == CANCELLED) and self.draggingSlider then
            self:setAudioSliderFromTouch(self.draggingSlider,touch)
            self.draggingSlider = nil
            return true
        end

        if touch.state ~= BEGAN then return false end

        if self:isInside(touch,self.polishButton) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            SetLanguage("PL")
            return true
        end
        if self:isInside(touch,self.englishButton) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            SetLanguage("EN")
            return true
        end
        if self:isInside(touch,self.soundButton) then
            local wasEnabled = isGameAudioEnabled and isGameAudioEnabled()
            if wasEnabled and gameAudioMenuClick then gameAudioMenuClick() end
            if setGameAudioEnabled then setGameAudioEnabled(not wasEnabled) end
            if (not wasEnabled) and gameAudioMenuClick then gameAudioMenuClick() end
            return true
        end
        if self:isInside(touch,self.backButton) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            self.screen = "main"
            return true
        end
        return false
    end

    if touch.state ~= BEGAN then return false end

    if self:isInside(touch,self.freeFightButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        if FreeFight and FreeFight.isUnlocked and FreeFight:isUnlocked() then
            if self.onFreeFight then self.onFreeFight() end
        else
            self.freeFightHint=2.5
        end
        return true
    end

    if self:isInside(touch,self.filmsButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        self.screen="films"
        return true
    end

    if self:isInside(touch,self.startButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end

        if self.onStart then
            self.onStart()
        end

        return true
    end

    if
        self.hasContinue
        and
        self:isInside(
            touch,
            self.continueButton
        )
    then
        if gameAudioMenuClick then gameAudioMenuClick() end

        if self.onContinue then
            self.onContinue()
        end

        return true
    end

    if self:isInside(touch,self.cardsButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end

        if self.onCards then
            self.onCards()
        end

        return true
    end

    if self:isInside(touch,self.creatorButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end

        if self.onCreator then
            self.onCreator()
        end

        return true
    end

    if self:isInside(touch,self.creditsButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        if self.onCredits then self.onCredits() end
        return true
    end

    if self:showFullGameButton() and (self.freeFightHint or 0)<=0
        and self:isInside(touch,self:fullGameButtonRect()) then
        if gameAudioMenuClick then gameAudioMenuClick() end
        if openFullGameOffer then openFullGameOffer() end
        return true
    end

    if self:isInside(touch,self.optionsButton) then
        if gameAudioMenuClick then gameAudioMenuClick() end

        self.screen =
            "options"

        return true
    end

    return false
end
