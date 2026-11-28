-- WorldMapScreen.lua | 2026-09-22 | WMAP 01 fixed layout
-- WORLD MAP CLEAN UI | no top bar, no ambient pixels, TeamSelect yellow BACK arrow
-- WORLD MAP V18 | TEAM node opens TeamManagerScreen; Tactical preserved
-- WORLD MAP V17 | legend adds hp_ic -> IZZY + HP
-- WORLD MAP V16 | smooth 0.65s camera tween after Izzy travel
-- WORLD MAP V15 | restored drawAmbientLife after merge
-- WORLD MAP V14 | direct node click; Izzy glides 0.75s; no GO button
-- WORLD MAP V13 | embedded TREASURE reward screen + run bonus storage
-- WORLD MAP V12 | legend moved to bottom: design Y1290 -> Codea Y150
-- WORLD MAP V11 | real what/treasure icons + Izzy x1.5 + centered scrolling legend
-- WORLD MAP V9 | vertical node jitter +/-20 px; paths follow visual node positions
-- WORLD MAP V8 | per-lane random specials: 3 ELITE + 1 ? + 1 TR + 1 HP + late TEAM
-- WORLD MAP V7 | 14 stages + guaranteed UNKNOWN/TREASURE/TEAM/HP per route
-- WORLD MAP V6 | guaranteed mid TEAM + one late HP on every route
-- WORLD MAP V5 | TeamSelect-style top bar + ambient pixel life
-- WORLD MAP V4 | static world-space pixel paths, no scroll wobble
-- WORLD MAP V3 FIX | restored node visual helper methods
-- WORLD MAP VISUAL V2 | native x2 Izzy + jittered icons + hand-drawn trimmed paths
-- WORLD MAP TEST V1 | 5120x1440 scroll + procedural nodes/connections
-- AWAY DAYS: HOOLIGAN REVENGE


------------------------------------------------
-- ARENA INTRO SCREEN | cytat -> ARENA / GO
------------------------------------------------

ArenaIntroQuotes = ArenaIntroQuotes or {
    PL = {
        {quote = "JESTEM HARDKOREM!", author = "HARDCORE"}
    },
    EN = {
        {quote = "READY FOR THE NEXT ROUND?", author = ""}
    }
}

local function arenaIntroGetLanguage()
    if Localization and Localization.currentLanguage then
        return Localization.currentLanguage
    end
    return "PL"
end

local function arenaIntroGetQuotes()
    local lang = arenaIntroGetLanguage()
    return ArenaIntroQuotes[lang] or ArenaIntroQuotes.PL or {}
end

local function arenaIntroPickQuote()
    local pool = arenaIntroGetQuotes()
    if not pool or #pool <= 0 then
        return {quote = "", author = ""}
    end
    return pool[math.random(1, #pool)]
end

local function arenaIntroWrapText(textValue, maxWidth, fontName, fontPx)
    local textString = tostring(textValue or "")
    local lang = arenaIntroGetLanguage()

    local words = {}
    for w in textString:gmatch("%S+") do
        words[#words + 1] = w
    end

    -- Polski: nie zostawiamy samotnych jednoliterowych spojnikow / przyimkow
    -- na koncu wiersza. Laczmy je z nastepnym wyrazem.
    if lang == "PL" then
        local merged = {}
        local i = 1
        while i <= #words do
            local w = words[i]
            if #w == 1 and i < #words then
                merged[#merged + 1] = w .. " " .. words[i + 1]
                i = i + 2
            else
                merged[#merged + 1] = w
                i = i + 1
            end
        end
        words = merged
    end

    pushStyle()
    font(fontName or "VCROSDMono")
    fontSize(fontPx or 120)

    local lines = {}
    local current = ""

    for _, word in ipairs(words) do
        local candidate = (current == "") and word or (current .. " " .. word)
        local tw = textSize(candidate)
        if current == "" or tw <= maxWidth then
            current = candidate
        else
            lines[#lines + 1] = current
            current = word
        end
    end

    if current ~= "" then
        lines[#lines + 1] = current
    end

    popStyle()
    return lines
end

local function arenaIntroGetFightLabel(node)
    local family = node and node.scenarioFamily or nil
    if family == "BREAK_T" then return "ETHAN" end
    if family == "BULL_COVER" then return "BULL" end
    if family == "S_RUN" then return "PAVEL" end
    if family == "MIX" then return "MIX" end
    return "FIGHT"
end

local function arenaIntroResolveTitle(node, effectiveType)
    if node and node.worldMapZomo then return "ARENA", "ZOMO" end
    if effectiveType == "fight" then
        return "ARENA", arenaIntroGetFightLabel(node)
    elseif effectiveType == "elite" then
        return "ARENA", "ELITE"
    elseif effectiveType == "boss" then
        return "ARENA", "BOSS"
    elseif effectiveType == "team" then
        return "TEAM MANAGER", nil
    elseif effectiveType == "treasure" then
        return "LUCK", nil
    elseif effectiveType == "hp" then
        return "IZZY + HP", nil
    end
    return "ARENA", nil
end

ArenaIntroScreen = class()

function ArenaIntroScreen:init(node, effectiveType, onDone)
    self.node = node or {}
    self.effectiveType = effectiveType
    self.onDone = onDone
    self.fontName = "VCROSDMono"

    self.isRandomReveal = self.node and self.node.type == "unknown"
    self.quoteData = arenaIntroPickQuote()

    self.quoteFont = 120
    self.authorFont = 52
    self.maxTextWidth = GAME_W * 0.70
    self.quoteLines = arenaIntroWrapText(self.quoteData.quote, self.maxTextWidth, self.fontName, self.quoteFont)

    self.phase = self.isRandomReveal and "random" or "quote"
    self.phaseTimer = 0
    self.done = false

    self.randomDuration = self.isRandomReveal and 1.15 or 0
    self.quoteDuration = 4.00
    self.readyDuration = 2.00
    self.countdownDuration = 3.00
    self.titleDuration = 1.15
    self.goDuration = 0.85

    self.titleText, self.subtitleText = arenaIntroResolveTitle(self.node, self.effectiveType)
end

function ArenaIntroScreen:finish()
    if self.done then return end
    self.done = true
    if self.onDone then
        local cb = self.onDone
        self.onDone = nil
        cb()
    end
end

function ArenaIntroScreen:update(dt)
    dt = math.max(0, dt or 0)
    self.phaseTimer = (self.phaseTimer or 0) + dt

    if self.phase == "random" then
        if self.phaseTimer >= self.randomDuration then
            -- RANDOM ujawnia typ noda, a potem przechodzi przez ten sam
            -- rytual wejscia co zwykla arena.
            self.phase = "quote"
            self.phaseTimer = 0
        end
    elseif self.phase == "quote" then
        if self.phaseTimer >= self.quoteDuration then
            self.phase = "ready"
            self.phaseTimer = 0
        end
    elseif self.phase == "ready" then
        if self.phaseTimer >= self.readyDuration then
            self.phase = "countdown"
            self.phaseTimer = 0
        end
    elseif self.phase == "countdown" then
        if self.phaseTimer >= self.countdownDuration then
            self.phase = "title"
            self.phaseTimer = 0
        end
    elseif self.phase == "title" then
        if self.phaseTimer >= self.titleDuration then
            self.phase = "go"
            self.phaseTimer = 0
        end
    elseif self.phase == "go" then
        if self.phaseTimer >= self.goDuration then
            self:finish()
        end
    end
end

function ArenaIntroScreen:drawCenteredLines(lines, x, y, lineH, alpha)
    local totalH = (#lines - 1) * lineH
    local startY = y + totalH * 0.5
    for i, line in ipairs(lines) do
        text(line, x, startY - (i - 1) * lineH)
    end
end

function ArenaIntroScreen:draw()
    background(0, 0, 0, 255)

    pushStyle()
    textMode(CENTER)
    font(self.fontName)
    noStroke()

    if self.phase == "random" then
        local t = self.phaseTimer / math.max(0.001, self.randomDuration)
        local fade = math.min(1, 1 - math.max(0, t - 0.75) / 0.25)
        local pulse = 0.97 + 0.05 * (0.5 + 0.5 * math.sin((ElapsedTime or 0) * 5.6))

        fontSize(170 * pulse)
        fill(255, 255, 255, 255 * fade)
        text("RANDOM", GAME_W * 0.5, GAME_H * 0.54)

    elseif self.phase == "quote" then
        local t = self.phaseTimer / math.max(0.001, self.quoteDuration)
        local fade = 1
        if t > 0.82 then
            fade = math.max(0, 1 - (t - 0.82) / 0.18)
        end
        local pulse = 0.985 + 0.045 * (0.5 + 0.5 * math.sin((ElapsedTime or 0) * 4.8))

        fontSize(self.quoteFont * pulse)
        fill(255, 255, 255, 255 * fade)
        self:drawCenteredLines(self.quoteLines, GAME_W * 0.5, GAME_H * 0.60, self.quoteFont * 0.95, 255 * fade)

        fontSize(self.authorFont)
        fill(255, 215, 60, 235 * fade)
        text(self.quoteData.author or "", GAME_W * 0.5, GAME_H * 0.28)

    elseif self.phase == "ready" then
        local t = self.phaseTimer / math.max(0.001, self.readyDuration)
        local fade = 1
        if t > 0.82 then
            fade = math.max(0, 1 - (t - 0.82) / 0.18)
        end
        local pulse = 0.985 + 0.055 * (0.5 + 0.5 * math.sin((ElapsedTime or 0) * 5.2))
        local readyText = (arenaIntroGetLanguage() == "PL") and "GOTOWY?" or "READY?"

        fontSize(150 * pulse)
        fill(255, 255, 255, 255 * fade)
        text(readyText, GAME_W * 0.5, GAME_H * 0.54)

    elseif self.phase == "countdown" then
        -- Dokladnie 3 sekundy: 3 / 2 / 1, po jednej sekundzie na liczbe.
        local sec = math.floor(self.phaseTimer)
        local value = math.max(1, 3 - sec)
        local localT = self.phaseTimer - math.floor(self.phaseTimer)
        local scale = 1.0 + 0.16 * (1 - math.min(1, localT))
        local fade = 1.0
        if localT > 0.82 then
            fade = math.max(0, 1 - (localT - 0.82) / 0.18)
        end

        fontSize(210 * scale)
        fill(255, 255, 255, 255 * fade)
        text(tostring(value), GAME_W * 0.5, GAME_H * 0.54)

    elseif self.phase == "title" or self.phase == "go" then
        local showGo = self.phase == "go"
        local pulse = 0.985 + 0.05 * (0.5 + 0.5 * math.sin((ElapsedTime or 0) * 5.4))

        fontSize(150 * pulse)
        fill(255, 255, 255, 255)
        text(self.titleText or "ARENA", GAME_W * 0.5, GAME_H * 0.59)

        if self.subtitleText and self.subtitleText ~= "" then
            fontSize(78)
            fill(255, 215, 60, 250)
            text(self.subtitleText, GAME_W * 0.5, GAME_H * 0.43)
        end

        if showGo then
            local goPulse = 1.0 + 0.08 * (0.5 + 0.5 * math.sin((ElapsedTime or 0) * 8.0))
            fontSize(110 * goPulse)
            fill(255, 255, 255, 255)
            text("GO", GAME_W * 0.5, GAME_H * 0.26)
        end
    end

    popStyle()
end

function ArenaIntroScreen:touched(touch)
    return true
end


WorldMapScreen = class()


function WorldMapScreen:init(onBack,onBoss,onRunStateChanged,savedState,onBattle,onMenu)

    self.onBack = onBack
    self.onBoss = onBoss
    self.onRunStateChanged = onRunStateChanged
    self.savedState = savedState
    self.onBattle = onBattle
    self.onMenu = onMenu

    self.fontName = "VCROSDMono"

    self.worldW = 5120
    self.worldH = 1440

    self.scrollX = 0
    self.maxScroll =
        math.max(
            0,
            self.worldW - GAME_W
        )

    self.time = 0

    ------------------------------------------------
    -- ASSETY WORLD MAP
    -- Tlo wybieramy nizej po ustaleniu wariantu mapy 1/2/3.
    ------------------------------------------------
    self.backgroundImage = nil
    self.mapLogoImage=nil
    local logoOK,logoImage=pcall(function() return readImage(asset.wmap_logo) end)
    if logoOK and logoImage then self.mapLogoImage=logoImage end
    -- EN: logo HOOLIGAN ONE (logo_gry_uk) rysowane w miejscu i szerokosci wmap_logo.
    self.mapLogoW=self.mapLogoImage and self.mapLogoImage.width or nil
    self.mapLogoH=self.mapLogoImage and self.mapLogoImage.height or nil
    if Localization and Localization.currentLanguage=="EN" then
        local ukOK,ukImage=pcall(function() return readImage(asset.logo_gry_uk) end)
        if ukOK and ukImage then
            self.mapLogoImage=ukImage
            local w=self.mapLogoW or ukImage.width
            self.mapLogoW=w
            self.mapLogoH=w*ukImage.height/ukImage.width
        end
    end

    self.assets = {
        -- Legacy legend zostaje bez zmian do kolejnego etapu.
        fight =
            asset
            and asset.fight_ic
            or nil,

        hp =
            asset
            and (
                asset.wm_izzyhp_icon
                or asset.hp_ic
            )
            or nil,

        elite =
            asset
            and (
                asset.wm_elite_icon
                or asset.elite_ic
            )
            or nil,

        team =
            asset
            and (
                asset.wm_teamm_icon
                or asset.teammanager_ic
            )
            or nil,

        boss =
            asset
            and (
                asset.wm_boss_icon
                or asset.boss_ic
            )
            or nil,

        unknown =
            asset
            and (
                asset.wm_random_icon
                or asset.what_ic
            )
            or nil,

        treasure =
            asset
            and (
                asset.wm_luck_icon
                or asset.lick_ic
            )
            or nil,

        finish =
            asset
            and asset.wm_finish_icon
            or nil,

        -- Dokladnie te same klatki animacji co w Izzy.lua.
        izzyIdle = {
            asset and asset.izzy_idle_01 or nil,
            asset and asset.izzy_idle_02 or nil
        },

        izzyWalk = {
            asset and asset.izzy_walk_01 or nil,
            asset and asset.izzy_walk_02 or nil,
            asset and asset.izzy_walk_03 or nil,
            asset and asset.izzy_walk_04 or nil
        },

        izzyFallback =
            asset
            and asset.izzy_start_map
            or nil
    }

    self.scenarioIcons = {
        BREAK_T = asset and asset.wm_ethan_icon or nil,
        S_RUN = asset and asset.wm_pavel_icon or nil,
        BULL_COVER = asset and asset.wm_bull_icon or nil,
        MIX = asset and asset.wm_mix_icon or nil
    }

    ------------------------------------------------
    -- WMAP 01 | STALY UKLAD 5120 x 1440
    -- Wspolrzedne Y z projektu sa mierzone od GORY.
    -- Codea mierzy Y od DOLU, dlatego: CodeaY = 1440 - projektY.
    ------------------------------------------------
    self.startX = 473.7
    self.startY = self.worldH - 847.6

    self.rowY = {
        self.worldH - 514.0,
        self.worldH - 847.6,
        self.worldH - 1174.3
    }

    self.columnX = {
        942.4,
        1188.8,
        1376.7,
        1670.9,
        2144.1,
        2587.6,
        3038.6,
        3527.8,
        3775.0,
        4002.2,
        4234.7,
        4494.7
    }

    self.teamFinalX = 4713.2
    self.bossX = 4949.3

    ------------------------------------------------
    -- 12 kolumn x 3 punkty.
    -- 13 = FINAL TEAM MANAGER, 14 = BOSS.
    ------------------------------------------------
    self.nodes = {}
    self.nodeById = {}
    self.connections = {}

    self.seed =
        (
            self.savedState
            and
            tonumber(
                self.savedState.seed
            )
        )
        or
        (
            os
            and os.time
            and os.time()
        )
        or 1337

    self.rngState =
        math.max(
            1,
            self.seed % 2147483647
        )

    ------------------------------------------------
    -- WARIANT MAPY SWIATA
    -- Nowy run: wariant 1/2/3 jest wybierany raz na podstawie seeda.
    -- Wczytany run: zawsze zachowuje zapisany wariant.
    -- Stare zapisy bez pola worldMapVariant dostaja wariant 1,
    -- zeby nie zmieniac mapy w trakcie istniejacego runu.
    ------------------------------------------------
    local savedVariant =
        self.savedState
        and tonumber(self.savedState.worldMapVariant)
        or nil

    if savedVariant and savedVariant >= 1 and savedVariant <= 3 then
        self.worldMapVariant = math.floor(savedVariant)
    elseif self.savedState then
        self.worldMapVariant = 1
    else
        self.worldMapVariant =
            1 + (math.abs(math.floor(self.seed or 1)) % 3)
    end

    if asset then
        if self.worldMapVariant == 2 then
            self.backgroundImage = asset.wmap_02 or asset.wmap_01 or asset.map_bg_01
        elseif self.worldMapVariant == 3 then
            self.backgroundImage = asset.wmap_03 or asset.wmap_01 or asset.map_bg_01
        else
            self.backgroundImage = asset.wmap_01 or asset.map_bg_01
        end
    end

    self:generateMap()

    -- Jednorazowy patrol ZOMO: start przy BOSS, obszar kolumn 10-12.
    self.zomoPatrol = {column=13,lane=2,defeated=true}
    self.zomoTravel = nil
    self.zomoPendingNodeId = nil
    self.zomoAwaitingReward = false
    self.assets.zomoWalk = {
        asset and asset.zomo1_walk_01 or nil,
        asset and asset.zomo1_walk_02 or nil,
        asset and asset.zomo1_walk_03 or nil,
        asset and asset.zomo1_walk_04 or nil
    }

    ------------------------------------------------
    -- PROGRES TESTOWY
    ------------------------------------------------
    self.currentNodeId = "start"
    self.selectedNodeId = nil

    ------------------------------------------------
    -- RUN BONUS CARDS
    ------------------------------------------------
    self.runBonusCards = {}
    -- RANDOM: zapamietany wynik losowania walki (nodeId -> BULL/ETHAN/PAVEL).
    self.randomOutcomes = {}
    self.treasureScreen = nil
    self.teamManagerScreen = nil
    self.healScreen = nil
    self.nodeIntroScreen = nil
    self.completed = {
        start = true
    }

    -- Przebyte polaczenia rysujemy na czerwono pod ikonami.
    self.completedEdges = {}
    self.pendingTravelFromId = nil

    self.reachable = {}
    self:updateReachable()

    ------------------------------------------------
    -- RESTORE STABILNEGO RUN STATE
    ------------------------------------------------
    if self.savedState then
        self:applyRunState(
            self.savedState
        )
    end
    -- Po wznowieniu runu nie gubimy oczekujacego GOLD po ZOMO.
    if self.zomoAwaitingReward then self:openZomoGoldReward() end
    -- Jesli gra zostala zamknieta juz po kolizji, lecz przed wygrana ZOMO,
    -- CONTINUE wznawia przechwycenie zamiast pozwolic obejsc patrol.
    self._resumeZomoIntercept = self.zomoPendingNodeId ~= nil
        and not self.zomoPatrol.defeated and not self.zomoAwaitingReward

    ------------------------------------------------
    -- SCROLL / TOUCH
    ------------------------------------------------
    self.draggingMap = false
    self.draggingSlider = false

    self.touchStartX = 0
    self.touchStartY = 0
    self.scrollStart = 0
    self.touchMoved = false

    ------------------------------------------------
    -- IZZY TRAVEL
    -- Klikniecie noda = natychmiastowy wybor i ruch.
    ------------------------------------------------
    self.travel = nil
    self.travelDuration = 0.75

    ------------------------------------------------
    -- PLYNNA KAMERA / SCROLL PO DOJEDZIE IZZY'EGO
    ------------------------------------------------
    self.cameraTween = nil
    self.cameraTweenDuration = 0.65

    ------------------------------------------------
    -- TOP BAR
    ------------------------------------------------
    self.headerH = 165

    self.backButton = {
        x = 88,
        y = GAME_H - 82,
        w = 120,
        h = 105
    }

    self.menuButton = {
        x = GAME_W - 190,
        y = GAME_H - 82,
        w = 300,
        h = 105
    }

    ------------------------------------------------
    -- BOTTOM SCROLLBAR
    ------------------------------------------------
    self.slider = {
        x = 290,
        y = 58,
        w = 1540,
        h = 34,
        handleW = 390
    }

    ------------------------------------------------
    -- GO FIXED
    ------------------------------------------------
    self.goButton = {
        x = GAME_W - 165,
        y = 86,
        w = 260,
        h = 112
    }
end


------------------------------------------------
-- LOKALNY RNG - NIE DOTYKA math.randomseed GRY
------------------------------------------------

function WorldMapScreen:rand()

    self.rngState =
        (
            self.rngState
            *
            48271
        )
        %
        2147483647

    return
        self.rngState
        /
        2147483647
end


function WorldMapScreen:randInt(a,b)

    return
        a
        +
        math.floor(
            self:rand()
            *
            (
                b-a+1
            )
        )
end


function WorldMapScreen:shuffle(t)

    for i = #t,2,-1 do

        local j =
            self:randInt(
                1,
                i
            )

        t[i],t[j] =
            t[j],t[i]
    end
end


function WorldMapScreen:addNode(id,column,lane,x,y,nodeType)

    local node = {
        id = id,
        column = column,
        lane = lane,
        x = x,
        y = y,
        type = nodeType,

        ------------------------------------------------
        -- LEKKI RĘCZNY CHAOS WIZUALNY
        -- Stały dla danego noda: X ok. +/-10 px, Y +/-20 px, nie zmienia się co klatkę.
        ------------------------------------------------
        visualOffsetX = 0,
        visualOffsetY = 0,
        visualAngle = 0
    }

    -- Nowe tla maja przygotowane dokladne miejsca na ikonki i drogi.
    -- Nie dodajemy losowego jittera pozycji ani obrotu.
    node.visualOffsetX = 0
    node.visualOffsetY = 0
    node.visualAngle = 0

    table.insert(
        self.nodes,
        node
    )

    self.nodeById[id] =
        node

    return node
end


function WorldMapScreen:addConnection(fromId,toId)

    if
        not fromId
        or not toId
    then
        return
    end

    table.insert(
        self.connections,
        {
            from = fromId,
            to = toId
        }
    )
end

function WorldMapScreen:getEdgeKey(fromId,toId)
    return tostring(fromId) .. "->" .. tostring(toId)
end


function WorldMapScreen:assignFightScenarioFamilies()

    -- Trzy zwykle rodziny aren widoczne na mapie:
    -- ETHAN / PAVEL / BULL.
    local families = {
        "BREAK_T",
        "S_RUN",
        "BULL_COVER"
    }

    local previousByLane = {nil,nil,nil}

    for column=1,12 do
        local usedInColumn = {}

        for lane=1,3 do
            local nodeId =
                "c"
                .. tostring(column)
                .. "l"
                .. tostring(lane)

            local node = self.nodeById[nodeId]

            if node and node.type == "fight" and not node.worldMapZomo then
                local choices = {}

                for _,family in ipairs(families) do
                    if
                        not usedInColumn[family]
                        and family ~= previousByLane[lane]
                    then
                        table.insert(choices,family)
                    end
                end

                -- Gdyby ograniczenia zostawily pusty zbior,
                -- priorytetem jest brak dwoch takich samych ikon pionowo.
                if #choices <= 0 then
                    for _,family in ipairs(families) do
                        if not usedInColumn[family] then
                            table.insert(choices,family)
                        end
                    end
                end

                if #choices <= 0 then
                    choices = families
                end

                local family = choices[self:randInt(1,#choices)]
                node.scenarioFamily = family
                previousByLane[lane] = family
                usedInColumn[family] = true
            end
        end
    end
end


function WorldMapScreen:generateMap()

    self.nodes = {}
    self.nodeById = {}
    self.connections = {}

    ------------------------------------------------
    -- START
    ------------------------------------------------
    self:addNode(
        "start",
        0,
        2,
        self.startX,
        self.startY,
        "start"
    )

    ------------------------------------------------
    -- WMAP 01 | LOSOWANIE TYPOW POL
    --
    -- Kolumny 1-3:
    --   tylko zwykle areny (ETHAN/PAVEL/BULL)
    --
    -- Na KAZDEJ linii w kolumnach 4-12:
    --   2x LUCK
    --   1x RANDOM
    --   2x ZOMO (tylko kolumny 9-12)
    --   reszta zwykle areny
    --
    -- Nigdy nie stawiamy tej samej specjalnej ikonki
    -- jedna pod druga w tej samej kolumnie.
    -- ZOMO: najwyzej dwie linie w jednej kolumnie.
    ------------------------------------------------
    local laneTypes = {}

    for lane=1,3 do
        laneTypes[lane] = {}
        for column=1,12 do
            laneTypes[lane][column] = "fight"
        end
    end

    local function columnHasType(column,nodeType)
        for lane=1,3 do
            if laneTypes[lane][column] == nodeType then
                return true
            end
        end
        return false
    end

    local function validSpecialSlot(lane,column,nodeType)
        if column<4 or column>12 or laneTypes[lane][column]~="fight" then return false end
        if nodeType=="zomo" then
            if column<9 then return false end
            local count=0
            for row=1,3 do if laneTypes[row][column]=="zomo" then count=count+1 end end
            return count<2
        end
        return not columnHasType(column,nodeType)
    end

    -- Losujemy cala konfiguracje ponownie, jesli dany przebieg
    -- nie znajdzie wszystkich wymaganych slotow.
    local generated = false

    for attempt=1,200 do
        for lane=1,3 do
            for column=1,12 do
                laneTypes[lane][column] = "fight"
            end
        end

        local ok = true
        local specialPlan = {
            {type="zomo", count=2},
            {type="treasure", count=2},
            {type="unknown", count=1}
        }

        -- Zmieniamy kolejnosc linii w kazdym podejsciu,
        -- aby zadna linia nie miala stale pierwszenstwa.
        local lanes = {1,2,3}
        self:shuffle(lanes)

        for _,lane in ipairs(lanes) do
            for _,spec in ipairs(specialPlan) do
                for i=1,spec.count do
                    local candidates = {}

                    for column=4,12 do
                        if validSpecialSlot(lane,column,spec.type) then
                            table.insert(candidates,column)
                        end
                    end

                    self:shuffle(candidates)
                    local picked = candidates[1]

                    if not picked then
                        ok = false
                        break
                    end

                    laneTypes[lane][picked] = spec.type
                end

                if not ok then break end
            end

            if not ok then break end
        end

        if ok then
            generated = true
            break
        end
    end

    -- Bardzo ostrozny fallback; przy obecnych zasadach nie powinien
    -- nigdy byc potrzebny, ale mapa nie zostanie pusta po nietypowym RNG.
    if not generated then
        local fallback = {
            [1] = {[4]="treasure",[6]="unknown",[7]="treasure",[9]="zomo",[11]="zomo"},
            [2] = {[4]="unknown",[5]="treasure",[8]="treasure",[10]="zomo",[12]="zomo"},
            [3] = {[5]="unknown",[6]="treasure",[9]="treasure",[10]="zomo",[12]="zomo"}
        }

        for lane=1,3 do
            for column=1,12 do
                laneTypes[lane][column] = fallback[lane][column] or "fight"
            end
        end
    end

    ------------------------------------------------
    -- 12 x 3 NODE'Y W DOKLADNYCH PUNKTACH TLA
    ------------------------------------------------
    for column=1,12 do
        local x = self.columnX[column]

        for lane=1,3 do
            self:addNode(
                "c" .. tostring(column) .. "l" .. tostring(lane),
                column,
                lane,
                x,
                self.rowY[lane],
                laneTypes[lane][column]=="zomo" and "fight" or (laneTypes[lane][column] or "fight")
            )
            if laneTypes[lane][column]=="zomo" then
                local node=self.nodeById["c"..column.."l"..lane]
                node.worldMapZomo=true
                node.arenaKind="ZOMO"
                node.scenarioFamily="ZOMO_TEST"
            end
        end
    end

    -- Kazdy zwykly FIGHT dostaje rodzine scenariusza przy generowaniu.
    -- W jednej kolumnie zwykle areny nie powtarzaja tej samej ikonki pionowo.
    self:assignFightScenarioFamilies()

    ------------------------------------------------
    -- FINAL TEAM MANAGER
    ------------------------------------------------
    self:addNode(
        "team_final",
        13,
        2,
        self.teamFinalX,
        self.rowY[2],
        "team"
    )

    ------------------------------------------------
    -- BOSS
    ------------------------------------------------
    self:addNode(
        "boss",
        14,
        2,
        self.bossX,
        self.rowY[2],
        "boss"
    )

    ------------------------------------------------
    -- START -> PIERWSZA TROJKA
    ------------------------------------------------
    for lane=1,3 do
        self:addConnection(
            "start",
            "c1l" .. tostring(lane)
        )
    end

    ------------------------------------------------
    -- TRZY STALE DROGI PROSTE
    ------------------------------------------------
    for column=1,11 do
        for lane=1,3 do
            self:addConnection(
                "c" .. tostring(column) .. "l" .. tostring(lane),
                "c" .. tostring(column+1) .. "l" .. tostring(lane)
            )
        end
    end

    ------------------------------------------------
    -- STALE PRZEJSCIA MIEDZY LINIAMI
    -- Kazdy wariant mapy ma wlasny, recznie zaprojektowany uklad.
    ------------------------------------------------
    local extraEdgesByVariant = {
        [1] = {
            {"c3l1", "c4l2"},
            {"c4l3", "c5l2"},
            {"c6l2", "c7l1"},
            {"c7l2", "c8l3"},
            {"c8l1", "c9l2"},
            {"c9l3", "c10l2"}
        },

        [2] = {
            {"c2l1", "c3l2"},
            {"c3l3", "c4l2"},
            {"c5l2", "c6l1"},
            {"c6l2", "c7l3"},
            {"c8l3", "c9l2"},
            {"c9l1", "c10l2"}
        },

        [3] = {
            {"c3l3", "c4l2"},
            {"c4l2", "c5l1"},
            {"c5l1", "c6l2"},
            {"c7l2", "c8l3"},
            {"c8l2", "c9l1"},
            {"c9l3", "c10l2"}
        }
    }

    local extraEdges =
        extraEdgesByVariant[self.worldMapVariant]
        or extraEdgesByVariant[1]

    for _,edge in ipairs(extraEdges) do
        self:addConnection(edge[1],edge[2])
    end

    ------------------------------------------------
    -- KOLUMNA 12 -> FINAL TEAM MANAGER
    ------------------------------------------------
    for lane=1,3 do
        self:addConnection(
            "c12l" .. tostring(lane),
            "team_final"
        )
    end

    ------------------------------------------------
    -- FINAL TEAM MANAGER -> BOSS
    ------------------------------------------------
    self:addConnection(
        "team_final",
        "boss"
    )
end


function WorldMapScreen:getOutgoing(nodeId)

    local result = {}

    for _,edge in ipairs(self.connections) do

        if edge.from == nodeId then
            table.insert(
                result,
                edge.to
            )
        end
    end

    return result
end


function WorldMapScreen:getUnknownOutcome(node)
    if not node then return "fight" end
    local options = {"fight","fight","treasure"}
    local value = (tonumber(self.seed) or 1) + (tonumber(node.column) or 0)*97 + (tonumber(node.lane) or 0)*193
    return options[(math.abs(math.floor(value)) % #options) + 1]
end

function WorldMapScreen:getEffectiveNodeType(node)
    if not node then return nil end
    if node.type == "unknown" then return self:getUnknownOutcome(node) end
    return node.type
end


-- ZOMO CHASE | Izzy konczy krok jako pierwszy, potem patrol wykonuje
-- maksymalnie 1 ruch poziomy i 1 pionowy (nie uzywa polaczen mapy).
function WorldMapScreen:getZomoPosition(column,lane)
    if column >= 13 then return self.bossX,self.rowY[2] end
    return self.columnX[math.max(10,math.min(12,column))],
        self.rowY[math.max(1,math.min(3,lane))]
end

function WorldMapScreen:beginZomoTurn(nodeId)
    local p=self.zomoPatrol
    local node=self.nodeById[nodeId]
    if not node then return false end
    if not p or p.defeated or (node.column or 0)>12 then
        self:completeTravelTo(nodeId)
        return true
    end
    local fromX,fromY=self:getZomoPosition(p.column,p.lane)
    -- Przesuwamy sie w lewo do strefy patrolu; po dotarciu do niej
    -- probujemy przechwycic aktualna kolumne i linie Izziego.
    local targetCol=math.max(10,math.min(12,node.column or 10))
    local nextCol=p.column
    if nextCol>targetCol then nextCol=nextCol-1
    elseif nextCol<targetCol then nextCol=nextCol+1 end
    nextCol=math.max(10,math.min(12,nextCol))
    local nextLane=p.lane
    if node.lane and node.lane>=1 and node.lane<=3 then
        if nextLane<node.lane then nextLane=nextLane+1
        elseif nextLane>node.lane then nextLane=nextLane-1 end
    end
    -- Wejscie Izziego na pole zajete przez policje jest przechwyceniem
    -- przed jej ruchem. Nie pozwalamy ZOMO odejsc w tej samej turze.
    local alreadyOccupied=(p.column==node.column and p.lane==node.lane)
    if alreadyOccupied then nextCol,nextLane=p.column,p.lane end
    p.column,p.lane=nextCol,nextLane
    local toX,toY=self:getZomoPosition(nextCol,nextLane)
    local collision=alreadyOccupied or (node.column==nextCol and node.lane==nextLane)
    self.zomoTravel={nodeId=nodeId,fromX=fromX,fromY=fromY,toX=toX,toY=toY,
        timer=0,duration=0.62,collision=collision}
    if collision then self.zomoPendingNodeId=nodeId end
    self:notifyRunStateChanged()
    return true
end

function WorldMapScreen:startZomoIntercept(node)
    if not node or not self.zomoPendingNodeId then return false end
    local battleNode={
        id="ZOMO_INTERCEPT_"..tostring(node.id), type="fight", column=node.column,
        lane=node.lane, arenaKind="ZOMO", scenarioFamily="ZOMO_TEST",
        zomoIntercept=true, originalNodeId=node.id
    }
    if ScreenFlowController and ScreenFlowController.prepareBattle then
        return ScreenFlowController:prepareBattle(battleNode)
    end
    if self.onBattle then return self.onBattle(battleNode) end
    return false
end

-- ZOMO nie zalicza oryginalnego pola ani przebytej krawedzi.
function WorldMapScreen:completeZomoIntercept(deferSave)
    if not self.zomoPendingNodeId then return false end
    self.zomoPatrol.defeated=true
    self.zomoAwaitingReward=true
    self.zomoTravel=nil
    if not deferSave then self:notifyRunStateChanged() end
    return true
end

function WorldMapScreen:openZomoGoldReward()
    if not self.zomoAwaitingReward or self.treasureScreen then return false end
    return self:openEliteReward(function()
        self.zomoAwaitingReward=false
        local pendingId=self.zomoPendingNodeId
        self.zomoPendingNodeId=nil
        self:notifyRunStateChanged()
        local original=pendingId and self.nodeById[pendingId] or nil
        if original then self:resolveNodeAfterIntro(original,self:getEffectiveNodeType(original)) end
    end)
end

function WorldMapScreen:drawZomoPatrol()
    local p=self.zomoPatrol
    if not p or p.defeated then return end
    local wx,wy=self:getZomoPosition(p.column,p.lane)
    if self.zomoTravel then
        local t=self.zomoTravel
        local progress=math.max(0,math.min(1,t.timer/t.duration))
        progress=progress*progress*(3-2*progress)
        wx=t.fromX+(t.toX-t.fromX)*progress
        wy=t.fromY+(t.toY-t.fromY)*progress
    end
    local x=wx-self.scrollX
    if x< -250 or x> GAME_W+250 then return end
    local frames=self.assets.zomoWalk or {}
    local valid={}
    for _,f in ipairs(frames) do if f then valid[#valid+1]=f end end
    local frame=valid[1+math.floor(self.time/0.11)%math.max(1,#valid)]
    if frame then
        pushStyle()
        spriteMode(CENTER)
        tint(255)
        sprite(frame,x,wy+4,420,420)
        noTint()
        popStyle()
    end
end

function WorldMapScreen:startTravelTo(nodeId)

    if
        self.travel
        or not nodeId
        or not self.reachable[nodeId]
    then
        return false
    end

    local fromNode =
        self.nodeById[
            self.currentNodeId
        ]

    local toNode =
        self.nodeById[
            nodeId
        ]

    if
        not fromNode
        or not toNode
    then
        return false
    end

    self.selectedNodeId =
        nodeId

    -- Zapamietujemy konkretna krawedz, po ktorej ruszyl Izzy.
    self.pendingTravelFromId = fromNode.id

    self.travel = {
        fromId = fromNode.id,
        toId = toNode.id,
        timer = 0,
        progress = 0
    }

    return true
end


function WorldMapScreen:completeTravelTo(nodeId, afterPixelCover)

    local selected = self.nodeById[nodeId]
    if not selected then return false end

    local effectiveType = self:getEffectiveNodeType(selected)

    -- Po dojechaniu Izziego kazdy node korzysta z tego samego standardu:
    -- mapa jest przykrywana czarnymi pikselami, ekran docelowy powstaje pod
    -- pelna czernia, a potem ta sama maska go odslania. Dzieki temu MAPA ->
    -- TEAM MANAGER / EVENT ma zawsze pixelowy reveal. Dla czarnego ARENA TIP
    -- reveal jest po prostu niewidoczny, ale flow pozostaje identyczny.
    if not afterPixelCover and startScreenPixelTransition then
        local started = startScreenPixelTransition(
            function()
                self:completeTravelTo(nodeId, true)
            end,
            {
                holdDuration = 0.18,
                revealDuration = 0.68,
                skipReveal = false
            }
        )

        if started then
            return true
        end
    end

    ------------------------------------------------
    -- currentNodeId oznacza OSTATNI PRAWDZIWY CHECKPOINT.
    --
    -- Nie przesuwamy go przy samym dojechaniu do areny.
    -- arrivedVisualNodeId trzyma Izziego wizualnie na celu podczas
    -- przejscia, ale zapis nadal wskazuje poprzedni ukonczony node.
    ------------------------------------------------
    self.selectedNodeId = nil
    if self.zomoPendingNodeId == nodeId and not self.zomoPatrol.defeated then
        return self:startZomoIntercept(selected)
    end

    -- Stary ekran cytatow zostaje w kodzie tylko jako rollback/fallback,
    -- ale nie jest juz uzywany w normalnym flow. Nowy ARENA TIP / LOADING
    -- otwiera ScreenFlowController dopiero PO ewentualnym TEAM MANAGERZE.
    local needsIntro = false

    if needsIntro and ArenaIntroScreen then
        local copy = {}
        for k,v in pairs(selected) do copy[k]=v end

        -- RANDOM -> FIGHT musi ujawniac prawdziwa rodzine planszy,
        -- zeby ekran intro i realna arena pokazywaly to samo.
        if copy.type == "unknown" and effectiveType == "fight" and not copy.scenarioFamily then
            local families = {"BREAK_T","S_RUN","BULL_COVER"}
            copy.scenarioFamily = families[math.random(1,#families)]
        end

        self.nodeIntroScreen = ArenaIntroScreen(
            copy,
            effectiveType,
            function()
                self.nodeIntroScreen = nil

                -- GO: intro jest juz na zwyklej pelnej czerni.
                -- W TEJ SAMEJ funkcji tworzymy maske startujaca jako 100% czarna
                -- i natychmiast przelaczamy pod nia na battle. Nie ma fazy cover,
                -- wiec WORLD MAP nie moze juz mignac. Zostaje tylko reverse reveal.
                if
                    (effectiveType == "fight" or effectiveType == "elite" or effectiveType == "boss")
                    and startScreenPixelTransition
                then
                    local started = startScreenPixelTransition(
                        function()
                            self:resolveNodeAfterIntro(copy,effectiveType)
                        end,
                        {
                            startCovered = true,
                            holdDuration = 0.12,
                            revealDuration = 0.90
                        }
                    )
                    if started then return end
                end

                self:resolveNodeAfterIntro(copy,effectiveType)
            end
        )
        return true
    end

    return self:resolveNodeAfterIntro(selected,effectiveType)
end

function WorldMapScreen:markPendingTravelEdge(toId)
    if not self.pendingTravelFromId or not toId then
        return
    end

    self.completedEdges[
        self:getEdgeKey(
            self.pendingTravelFromId,
            toId
        )
    ] = true

    self.pendingTravelFromId = nil
end


function WorldMapScreen:resolveNodeAfterIntro(selected,effectiveType)
    if not selected then return false end

    if selected.type=="unknown" and not selected._randomRevealed then
        if not TreasureRewardScreen or not TreasureRewardScreen.createRandomChoice then return false end
        local delivered=false
        self.randomOutcomes=self.randomOutcomes or {}
        -- Wczesniej wylosowana (i nie wygrana) walka wraca z tym samym wynikiem.
        local revealScreen=TreasureRewardScreen.createRandomChoice(function(choice)
            if delivered then return end
            delivered=true
            local resolved={}
            for k,v in pairs(selected) do resolved[k]=v end
            resolved._randomRevealed=true
            local outcome=choice=="SKARB" and "treasure" or "fight"
            local families={BULL="BULL_COVER",ETHAN="BREAK_T",PAVEL="S_RUN"}
            resolved.scenarioFamily=families[choice]
            local function continueToResult()
                self.nodeIntroScreen=nil
                self:resolveNodeAfterIntro(resolved,outcome)
            end
            if startScreenPixelTransition then
                local started=startScreenPixelTransition(continueToResult,
                    {holdDuration=.18,revealDuration=.68,skipReveal=false})
                if started then return end
            end
            continueToResult()
        end,false,self.randomOutcomes[selected.id])
        self.nodeIntroScreen=revealScreen

        -- RANDOM BEZPIECZNIK: wynik jest znany juz przy otwarciu ekranu,
        -- wiec zapisujemy go ZANIM gracz go zobaczy.
        --  SKARB -> pole od razu jest zaliczonym checkpointem. Wyjscie z gry
        --           = Izzy stoi na nieaktywnym RANDOM, skarb przepada.
        --  WALKA -> jak zwykla walka: checkpoint zostaje na poprzednim polu,
        --           ale wynik jest zapamietany. Po CONTINUE gracz musi wrocic
        --           na RANDOM i dostaje te sama walke, bez ponownego losowania.
        if revealScreen.selectedRewardId=="SKARB" then
            self.randomOutcomes[selected.id]=nil
            self.currentNodeId=selected.id
            self.arrivedVisualNodeId=nil
            self:markPendingTravelEdge(selected.id)
            self.completed[selected.id]=true
            self:updateReachable()
        else
            self.randomOutcomes[selected.id]=revealScreen.selectedRewardId
        end
        self:notifyRunStateChanged()
        return true
    end

    -- Walki sa zaliczane dopiero po prawdziwym zwyciestwie.
    -- Nie zapisujemy tu ani noda, ani krawedzi.
    if effectiveType == "fight" or effectiveType == "elite" or effectiveType == "boss" then
        local battleNode = {}
        for k,v in pairs(selected) do battleNode[k]=v end
        battleNode.type = effectiveType
        battleNode.originalType = selected.type
        -- Nowy docelowy flow jest centralnie sterowany przez
        -- ScreenFlowController: pierwsza walka -> TIP, kolejne ->
        -- TEAM MANAGER (max 6 zmian) -> TIP -> READY 3 2 1 ACTION -> BATTLE.
        if ScreenFlowController and ScreenFlowController.prepareBattle then
            return ScreenFlowController:prepareBattle(battleNode)
        end

        -- Fallback dla projektu bez kontrolera flow.
        if effectiveType == "boss" then
            if self.onBoss then self.onBoss(battleNode) end
        elseif self.onBattle then
            self.onBattle(battleNode)
        end
        return true
    end

    ------------------------------------------------
    -- NODE BEZ WALKI:
    -- po dojechaniu od razu staje sie nowym checkpointem.
    ------------------------------------------------
    self.currentNodeId = selected.id
    self.arrivedVisualNodeId = nil
    self:markPendingTravelEdge(selected.id)
    self.completed[selected.id] = true

    if effectiveType == "treasure" then
        self:updateReachable()
        self:openTreasureReward()
        return true
    end

    if effectiveType == "team" then
        self:updateReachable()
        self:openTeamManager()
        return true
    end

    if effectiveType == "hp" then
        self:updateReachable()
        self:openHealScreen()
        return true
    end

    self:updateReachable()
    self:notifyRunStateChanged()

    local desired = (selected.x or 0) - GAME_W*0.43
    desired = math.max(0,math.min(self.maxScroll,desired))
    if math.abs(desired-self.scrollX)>1 then
        self.cameraTween={fromX=self.scrollX,toX=desired,timer=0}
    else
        self.scrollX=desired
    end

    return true
end


function WorldMapScreen:completeBattleNode(nodeId,deferSave)

    local node =
        self.nodeById
        and self.nodeById[nodeId]
        or nil

    local effectiveType = self:getEffectiveNodeType(node)
    if not node or (node.type ~= "unknown" and effectiveType ~= "fight" and effectiveType ~= "elite" and effectiveType ~= "boss") then
        return false
    end

    -- Bezpiecznik: po powrocie z walki jeszcze raz oznaczamy
    -- krawedz, gdyby run wrocil na mape przed zapisem tej informacji.
    self:markPendingTravelEdge(node.id)

    self.currentNodeId = node.id
    self.completed[node.id] = true
    self.selectedNodeId = nil
    self.arrivedVisualNodeId = nil

    -- Po powrocie z walki mapa otwiera sie przy wlasnie ukonczonym nodzie.
    self.scrollX =
        math.max(
            0,
            math.min(
                self.maxScroll,
                (node.x or 0) - GAME_W * 0.43
            )
        )

    self:updateReachable()
    if not deferSave then self:notifyRunStateChanged() end

    return true
end


function WorldMapScreen:updateReachable()

    self.reachable = {}

    local outgoing =
        self:getOutgoing(
            self.currentNodeId
        )

    for _,id in ipairs(outgoing) do
        self.reachable[id] =
            true
    end

    self.selectedNodeId =
        nil
end


function WorldMapScreen:exportRunState()

    local completedIds = {}

    for id,value in pairs(
        self.completed
        or {}
    ) do

        if value == true then
            table.insert(
                completedIds,
                id
            )
        end
    end

    table.sort(completedIds)

    local completedEdges = {}

    for key,value in pairs(self.completedEdges or {}) do
        if value == true then
            table.insert(completedEdges,key)
        end
    end

    table.sort(completedEdges)

    return {
        version = 7,
        zomoPatrol = {column=self.zomoPatrol.column,lane=self.zomoPatrol.lane,
            defeated=self.zomoPatrol.defeated},
        zomoPendingNodeId=self.zomoPendingNodeId,
        zomoAwaitingReward=self.zomoAwaitingReward,
        seed = self.seed,
        worldMapVariant = self.worldMapVariant,
        currentNodeId = self.currentNodeId,
        completedIds = completedIds,
        completedEdges = completedEdges,
        scrollX = self.scrollX,
        runBonusCards =
            self:getRunBonusCards(),
        randomOutcomes =
            self:getRandomOutcomes()
    }
end


function WorldMapScreen:applyRunState(state)

    if type(state) ~= "table" then
        return false
    end

    ------------------------------------------------
    -- CONTINUE / LOAD SAFETY
    -- Zapisany wariant mapy jest nadrzedny. Jezeli ekran zostal
    -- utworzony z innym wariantem, przebudowujemy cala mape z tego
    -- samego seeda, zanim odtworzymy progres gracza.
    ------------------------------------------------
    local savedVariant = tonumber(state.worldMapVariant)
    local desiredVariant = 1

    if savedVariant and savedVariant >= 1 and savedVariant <= 3 then
        desiredVariant = math.floor(savedVariant)
    end

    if desiredVariant ~= self.worldMapVariant then
        self.worldMapVariant = desiredVariant

        if asset then
            if self.worldMapVariant == 2 then
                self.backgroundImage = asset.wmap_02 or asset.wmap_01 or asset.map_bg_01
            elseif self.worldMapVariant == 3 then
                self.backgroundImage = asset.wmap_03 or asset.wmap_01 or asset.map_bg_01
            else
                self.backgroundImage = asset.wmap_01 or asset.map_bg_01
            end
        end

        -- generateMap korzysta z lokalnego RNG, wiec wracamy do
        -- identycznego stanu startowego seeda. Dzieki temu CONTINUE
        -- odtwarza nie tylko tlo i drogi, ale tez identyczne typy nodow.
        self.rngState =
            math.max(
                1,
                (tonumber(self.seed) or 1337) % 2147483647
            )

        self:generateMap()
    end

    local current =
        state.currentNodeId
        or "start"

    if not self.nodeById[current] then
        current = "start"
    end

    self.currentNodeId =
        current

    self.completed = {
        start = true
    }

    for _,id in ipairs(
        state.completedIds
        or {}
    ) do

        if self.nodeById[id] then
            self.completed[id] = true
        end
    end

    self.completed[
        self.currentNodeId
    ] =
        true

    self.completedEdges = {}

    for _,key in ipairs(
        state.completedEdges
        or {}
    ) do
        self.completedEdges[key] = true
    end

    self.runBonusCards = {}

    for _,id in ipairs(
        state.runBonusCards
        or {}
    ) do

        table.insert(
            self.runBonusCards,
            id
        )
    end

    self.randomOutcomes = {}
    if type(state.randomOutcomes) == "table" then
        for id,outcome in pairs(state.randomOutcomes) do
            if self.nodeById[id] and type(outcome) == "string" then
                self.randomOutcomes[id] = outcome
            end
        end
    end

    self.scrollX =
        tonumber(
            state.scrollX
        )
        or 0

    local zp=state.zomoPatrol
    if type(zp)=="table" then
        self.zomoPatrol={column=math.max(10,math.min(13,tonumber(zp.column) or 13)),
            lane=math.max(1,math.min(3,tonumber(zp.lane) or 2)),defeated=zp.defeated==true}
    end
    self.zomoPendingNodeId=state.zomoPendingNodeId
    self.zomoAwaitingReward=state.zomoAwaitingReward==true
    -- Fixed optional ZOMO nodes replace the old roaming patrol, also on CONTINUE.
    self.zomoPatrol.defeated=true
    self.zomoPendingNodeId=nil
    self.zomoAwaitingReward=false
    self.zomoTravel=nil
    if self.zomoPendingNodeId and not self.zomoPatrol.defeated then
        self.arrivedVisualNodeId=self.zomoPendingNodeId
    end
    self:clampScroll()
    self:updateReachable()

    self.travel = nil
    self.pendingTravelFromId = nil
    self.cameraTween = nil
    self.selectedNodeId = nil
    self.arrivedVisualNodeId = self.zomoPendingNodeId

    return true
end


function WorldMapScreen:notifyRunStateChanged()

    if self.onRunStateChanged then

        self.onRunStateChanged(
            self:exportRunState()
        )
    end
end


function WorldMapScreen:getRandomOutcomes()
    local copy = {}
    for id,outcome in pairs(self.randomOutcomes or {}) do
        copy[id] = outcome
    end
    return copy
end


function WorldMapScreen:getRunBonusCards()

    local copy = {}

    for _,id in ipairs(
        self.runBonusCards
        or {}
    ) do
        table.insert(
            copy,
            id
        )
    end

    return copy
end


function WorldMapScreen:openTreasureReward()

    if not TreasureRewardScreen then
        return false
    end

    self.treasureScreen =
        TreasureRewardScreen(
            function(rewardId)

                if rewardId then

                    table.insert(
                        self.runBonusCards,
                        rewardId
                    )
                end

                self.treasureScreen =
                    nil

                self:notifyRunStateChanged()
            end
        )

    return true
end


function WorldMapScreen:openEliteReward(onFinished)
    if not TreasureRewardScreen then return false end

    -- ELITE: cala pula GOLD, rowniez jeszcze nieodkryta.
    -- Nagroda jest tylko na ten run i nie odblokowuje achievementu.
    self.treasureScreen = TreasureRewardScreen(
        function(rewardId)
            if rewardId then table.insert(self.runBonusCards,rewardId) end
            self.treasureScreen = nil
            self:notifyRunStateChanged()
            if onFinished then onFinished() end
        end,
        "ELITE_GOLD"
    )
    return true
end


function WorldMapScreen:openTeamManager()

    if not TeamManagerScreen then
        return false
    end

    local currentDeck =
        selectedBattleHeroDeck
        or {}

    self.teamManagerScreen =
        TeamManagerScreen(
            currentDeck,

            function(newDeck,uniqueHeroes,changesUsed)

                selectedBattleHeroDeck =
                    newDeck
                    or {}

                selectedBattleHeroes =
                    uniqueHeroes
                    or {}

                ------------------------------------------------
                -- TACTICAL NIE SA DOTYKANE PRZEZ TEAM MANAGER.
                ------------------------------------------------
                self.teamManagerScreen =
                    nil

                self:notifyRunStateChanged()
            end,

            function()

                ------------------------------------------------
                -- CANCEL wraca do tej samej mapy.
                ------------------------------------------------
                self.teamManagerScreen =
                    nil
            end
        )

    return true
end


function WorldMapScreen:openHealScreen()

    if not HealScreen then
        return false
    end

    self.healScreen =
        HealScreen(
            function()

                ------------------------------------------------
                -- Visual-only version for now.
                -- Real Izzy HP = MAX will be connected later.
                ------------------------------------------------
                self.healScreen = nil

                self:notifyRunStateChanged()
            end
        )

    return true
end


function WorldMapScreen:clampScroll()

    self.scrollX =
        math.max(
            0,
            math.min(
                self.maxScroll,
                self.scrollX
            )
        )
end


function WorldMapScreen:update(dt)

    dt =
        dt or 0

    self.time =
        self.time
        +
        dt

    if self.travel then

        self.travel.timer =
            self.travel.timer
            +
            dt

        local p =
            math.min(
                1,
                self.travel.timer
                /
                self.travelDuration
            )

        self.travel.progress =
            p

        if p >= 1 then

            local targetId =
                self.travel.toId

            -- Dla FIGHT / ELITE / BOSS sama podroz NIE jest checkpointem.
            -- Krawedz walki zostanie zapisana dopiero po zwyciestwie
            -- w completeBattleNode(). Dla pozostalych nodow robi to
            -- resolveNodeAfterIntro().

            -- Po fizycznym dojechaniu Izzy ma zostac na celu podczas
            -- pixel-coveru. Bez tego po skasowaniu self.travel na moment
            -- wracal wizualnie do self.currentNodeId (poprzedni node).
            self.arrivedVisualNodeId = targetId

            self.travel =
                nil

            self:beginZomoTurn(targetId)
        end
    end
    if self.zomoTravel then
        local movement=self.zomoTravel
        movement.timer=movement.timer+dt
        if movement.timer>=movement.duration then
            self.zomoTravel=nil
            self:completeTravelTo(movement.nodeId)
        end
    end
    if self.cameraTween then

        self.cameraTween.timer =
            self.cameraTween.timer
            +
            dt

        local p =
            math.min(
                1,
                self.cameraTween.timer
                /
                self.cameraTweenDuration
            )

        ------------------------------------------------
        -- SMOOTHSTEP KAMERY
        ------------------------------------------------
        local ease =
            p
            *
            p
            *
            (
                3
                -
                2*p
            )

        self.scrollX =
            self.cameraTween.fromX
            +
            (
                self.cameraTween.toX
                -
                self.cameraTween.fromX
            )
            *
            ease

        self:clampScroll()

        if p >= 1 then

            self.scrollX =
                self.cameraTween.toX

            self:clampScroll()

            self.cameraTween =
                nil
        end
    end

end


------------------------------------------------
-- BACKGROUND
------------------------------------------------

-- Logo centre uses the same top-origin map coordinates as nodes and legend.
function WorldMapScreen:drawMapLogo()
    local img=self.mapLogoImage
    if not img then return end
    local pulse=1+math.sin((self.time or 0)*1.25)*.03
    pushStyle();spriteMode(CENTER);noTint()
    sprite(img,420.3-(self.scrollX or 0),self.worldH-391.2,
        (self.mapLogoW or img.width)*pulse,(self.mapLogoH or img.height)*pulse)
    popStyle()
end

function WorldMapScreen:drawBackground()

    if self.backgroundImage then

        pushStyle()

        spriteMode(CORNER)
        tint(255)

        sprite(
            self.backgroundImage,
            -self.scrollX,
            0,
            self.worldW,
            self.worldH
        )

        noTint()
        popStyle()

    else

        background(
            255,
            242,
            217,
            255
        )
    end
end


------------------------------------------------
-- PIKSELOWA LINIA
------------------------------------------------

function WorldMapScreen:drawPixelConnection(
    x1,y1,x2,y2,
    alpha,
    startGap,
    endGap,
    colorR,
    colorG,
    colorB
)

    ------------------------------------------------
    -- WAŻNE:
    -- CALA GEOMETRIA LINII LICZONA JEST W WORLD SPACE.
    -- scrollX jest odejmowany DOPIERO przy samym rysowaniu.
    -- Dzięki temu linia nie "faluje" podczas scrollowania.
    ------------------------------------------------

    local worldX1 = x1
    local worldY1 = y1
    local worldX2 = x2
    local worldY2 = y2

    local dx =
        worldX2 - worldX1

    local dy =
        worldY2 - worldY1

    local length =
        math.sqrt(
            dx*dx
            +
            dy*dy
        )

    if length <= 0 then
        return
    end

    ------------------------------------------------
    -- LINIA NIE WCHODZI POD IKONY.
    ------------------------------------------------
    local ux =
        dx / length

    local uy =
        dy / length

    local sg =
        startGap or 0

    local eg =
        endGap or 0

    worldX1 =
        worldX1
        +
        ux * sg

    worldY1 =
        worldY1
        +
        uy * sg

    worldX2 =
        worldX2
        -
        ux * eg

    worldY2 =
        worldY2
        -
        uy * eg

    dx =
        worldX2 - worldX1

    dy =
        worldY2 - worldY1

    length =
        math.sqrt(
            dx*dx
            +
            dy*dy
        )

    if length <= 8 then
        return
    end

    ------------------------------------------------
    -- CULLING W SCREEN SPACE, ale bez zmiany geometrii.
    ------------------------------------------------
    local screenX1 =
        worldX1
        -
        self.scrollX

    local screenX2 =
        worldX2
        -
        self.scrollX

    if
        math.max(
            screenX1,
            screenX2
        )
        <
        -80
        or
        math.min(
            screenX1,
            screenX2
        )
        >
        GAME_W + 80
    then
        return
    end

    local step = 21

    local count =
        math.max(
            1,
            math.floor(
                length / step
            )
        )

    local nx =
        -dy / length

    local ny =
        dx / length

    ------------------------------------------------
    -- FAZA liczona WYŁĄCZNIE z world coordinates.
    -- Scroll nie może jej zmienić.
    ------------------------------------------------
    local phase =
        (
            worldX1 * 0.013
            +
            worldY1 * 0.017
            +
            worldX2 * 0.007
            +
            worldY2 * 0.011
        )

    pushStyle()

    rectMode(CENTER)
    noStroke()

    fill(
        colorR or 0,
        colorG or 0,
        colorB or 0,
        alpha or 190
    )

    for i=1,count-1 do

        local p =
            i / count

        ------------------------------------------------
        -- NAJPIERW WORLD POSITION
        ------------------------------------------------
        local wx =
            worldX1
            +
            dx*p

        local wy =
            worldY1
            +
            dy*p

        local wobble =
            math.sin(
                i * 1.37
                +
                phase
            )
            *
            4.2
            +
            math.sin(
                i * 0.47
                +
                phase * 1.9
            )
            *
            2.2

        wx =
            wx
            +
            nx * wobble

        wy =
            wy
            +
            ny * wobble

        local along =
            math.sin(
                i * 2.11
                +
                phase * 0.6
            )
            *
            2.0

        wx =
            wx
            +
            (dx/length)
            *
            along

        wy =
            wy
            +
            (dy/length)
            *
            along

        ------------------------------------------------
        -- PIXEL SNAP TEŻ W WORLD SPACE.
        -- To jest kluczowe: scroll nie może ponownie kwantyzować
        -- układu pikseli względem ekranu.
        ------------------------------------------------
        wx =
            math.floor(
                wx / 3
            )
            *
            3

        wy =
            math.floor(
                wy / 3
            )
            *
            3

        ------------------------------------------------
        -- DOPIERO TERAZ SCROLL
        ------------------------------------------------
        local x =
            wx
            -
            self.scrollX

        local y =
            wy

        local pixel =
            8
            +
            (
                i % 4 == 0
                and 3
                or 0
            )

        rect(
            x,
            y,
            pixel,
            pixel
        )
    end

    popStyle()
end


function WorldMapScreen:getNodeBaseSize(node)

    if not node then
        return 96
    end

    if node.type == "boss" then
        return 118
    end

    if node.type == "team" then
        return 108
    end

    if
        node.type == "treasure"
        or node.type == "unknown"
    then
        return 100
    end

    return 96
end


function WorldMapScreen:getNodeVisualPosition(node)

    if not node then
        return 0,0
    end

    return
        (node.x or 0)
        +
        (node.visualOffsetX or 0),

        (node.y or 0)
        +
        (node.visualOffsetY or 0)
end


function WorldMapScreen:drawConnections()

    for _,edge in ipairs(self.connections) do

        local a =
            self.nodeById[
                edge.from
            ]

        local b =
            self.nodeById[
                edge.to
            ]

        if a and b then

            local ax,ay =
                self:getNodeVisualPosition(
                    a
                )

            local bx,by =
                self:getNodeVisualPosition(
                    b
                )

            local aSize =
                a.type == "start"
                and 86
                or self:getNodeBaseSize(a)

            local bSize =
                b.type == "start"
                and 86
                or self:getNodeBaseSize(b)

            local startGap =
                aSize * 0.5
                +
                14

            local endGap =
                bSize * 0.5
                +
                14

            ------------------------------------------------
            -- Wszystkie polaczenia widoczne od poczatku.
            ------------------------------------------------
            self:drawPixelConnection(
                ax,
                ay,
                bx,
                by,
                185,
                startGap,
                endGap
            )
        end
    end
end


function WorldMapScreen:drawCompletedConnections()

    for _,edge in ipairs(self.connections) do

        local key = self:getEdgeKey(edge.from,edge.to)

        local isCompletedEdge =
            self.completedEdges
            and self.completedEdges[key]
            == true

        -- Czerwony kolor pojawia sie dopiero po dotarciu Izziego
        -- do konca danego odcinka. Podczas ruchu droga pozostaje czarna.
        if isCompletedEdge then
            local a = self.nodeById[edge.from]
            local b = self.nodeById[edge.to]

            if a and b then
                local ax,ay = self:getNodeVisualPosition(a)
                local bx,by = self:getNodeVisualPosition(b)

                local aSize =
                    a.type == "start"
                    and 86
                    or self:getNodeBaseSize(a)

                local bSize =
                    b.type == "start"
                    and 86
                    or self:getNodeBaseSize(b)

                local startGap = aSize * 0.5 + 14
                local endGap = bSize * 0.5 + 14

                -- Ten sam pikselowy slad co czarna droga,
                -- ale przebyty fragment jest czerwony.
                -- Funkcja jest rysowana PRZED node'ami, wiec slad
                -- zawsze zostaje pod ikonami.
                self:drawPixelConnection(
                    ax,
                    ay,
                    bx,
                    by,
                    255,
                    startGap,
                    endGap,
                    225,
                    35,
                    40
                )
            end
        end
    end
end


------------------------------------------------
-- IKONY NODE
------------------------------------------------

function WorldMapScreen:getNodeAsset(nodeType,node)
    if node and node.worldMapZomo then return asset and asset.wm_zomo_icon end

    if
        node
        and node.type == "fight"
        and node.scenarioFamily
        and self.scenarioIcons
        and self.scenarioIcons[node.scenarioFamily]
    then
        return self.scenarioIcons[node.scenarioFamily]
    end

    return
        self.assets[nodeType]
end


function WorldMapScreen:drawTemporarySpecialIcon(
    node,
    x,
    y,
    size,
    alpha
)

    if
        not node
        or
        (
            node.type ~= "treasure"
            and node.type ~= "unknown"
        )
    then
        return false
    end

    pushStyle()
    pushMatrix()

    translate(
        x,
        y
    )

    rotate(
        node.visualAngle or 0
    )

    rectMode(CENTER)
    noStroke()

    ------------------------------------------------
    -- Jasny papierowy pixel tile, podobny rozmiarem
    -- do pozostalych ikon.
    ------------------------------------------------
    fill(
        255,
        255,
        255,
        math.min(
            225,
            alpha or 255
        )
    )

    rect(
        0,
        0,
        size * 0.88,
        size * 0.88
    )

    ------------------------------------------------
    -- Cienki czarny pixel border.
    ------------------------------------------------
    noFill()

    stroke(
        0,
        0,
        0,
        alpha or 255
    )

    strokeWidth(5)

    rect(
        0,
        0,
        size * 0.88,
        size * 0.88
    )

    font(
        self.fontName
    )

    textMode(CENTER)

    if node.type == "treasure" then

        fontSize(
            math.floor(
                size * 0.46
            )
        )

        fill(
            225,
            35,
            40,
            alpha or 255
        )

        text(
            "TR",
            0,
            0
        )

    else

        fontSize(
            math.floor(
                size * 0.62
            )
        )

        fill(
            0,
            0,
            0,
            alpha or 255
        )

        text(
            "?",
            0,
            0
        )
    end

    popMatrix()
    popStyle()

    return true
end


function WorldMapScreen:drawFallbackNode(
    node,
    x,
    y,
    size,
    alpha
)

    pushStyle()

    ellipseMode(CENTER)

    stroke(
        0,
        0,
        0,
        alpha
    )

    strokeWidth(5)

    fill(
        255,
        255,
        255,
        math.min(
            235,
            alpha
        )
    )

    ellipse(
        x,
        y,
        size,
        size
    )

    font(
        self.fontName
    )

    fontSize(
        24
    )

    textMode(CENTER)

    fill(
        0,
        0,
        0,
        alpha
    )

    text(
        string.upper(
            node.type
        ),
        x,
        y
    )

    popStyle()
end


function WorldMapScreen:drawNode(node)

    if
        not node
        or node.type == "start"
    then
        return
    end

    local worldX,worldY =
        self:getNodeVisualPosition(
            node
        )

    local x =
        worldX
        -
        self.scrollX

    local y =
        worldY

    if
        x < -140
        or x > GAME_W + 140
    then
        return
    end

    local isReachable =
        self.reachable[node.id]
        == true

    local isCompleted =
        self.completed[node.id]
        == true

    local isSelected =
        self.selectedNodeId
        ==
        node.id

    ------------------------------------------------
    -- Wszystkie ikonki sa od razu pelne i czytelne.
    -- Stan dostepnosci pokazujemy tylko przez halo / wybor.
    ------------------------------------------------
    local baseAlpha = 255

    ------------------------------------------------
    -- NOWA MAPA: wszystkie punkty maja staly rozmiar.
    -- Bez pulsowania / falowania niezaleznie od stanu noda.
    ------------------------------------------------
    local size =
        self:getNodeBaseSize(
            node
        )

    ------------------------------------------------
    -- WYBRANY NODE: ZOLTY PIXELOWY HALO
    ------------------------------------------------
    if isSelected then

        pushStyle()

        rectMode(CENTER)
        noFill()

        stroke(
            255,
            215,
            25,
            235
        )

        strokeWidth(7)

        rect(
            x,
            y,
            size + 34,
            size + 34
        )

        popStyle()
    end

    local icon =
        self:getNodeAsset(
            node.type,
            node
        )

    if icon then

        pushStyle()

        spriteMode(CENTER)

        tint(
            255,
            255,
            255,
            baseAlpha
        )

        pushMatrix()
        translate(
            x,
            y
        )
        rotate(
            node.visualAngle or 0
        )

        sprite(
            icon,
            0,
            0,
            size,
            size
        )

        popMatrix()

        noTint()
        popStyle()

    else

        self:drawFallbackNode(
            node,
            x,
            y,
            size,
            baseAlpha
        )
    end

    ------------------------------------------------
    -- FINISH OVERLAY
    -- Pojawia sie na zaliczonym polu dopiero gdy Izzy je opuszcza.
    ------------------------------------------------
    local hasLeftCompletedNode =
        isCompleted
        and (
            self.currentNodeId ~= node.id
            or (
                self.travel
                and self.travel.fromId == node.id
            )
        )

    if hasLeftCompletedNode and self.assets.finish then
        pushStyle()
        spriteMode(CENTER)
        tint(255)

        sprite(
            self.assets.finish,
            x,
            y,
            size * 0.92,
            size * 0.92
        )

        noTint()
        popStyle()
    end
end


function WorldMapScreen:drawNodes()

    for _,node in ipairs(self.nodes) do
        self:drawNode(
            node
        )
    end
end


------------------------------------------------
-- LEGENDA MAPY
-- World-space: przewija sie razem z pelnym plikiem 5120 px.
------------------------------------------------
-- LEGENDA MAPY | WMAP 01
-- Pozycja z projektu: Y = 336.8 od GORY.
-- Legenda jest w WORLD SPACE, wiec przesuwa sie razem z mapa.
------------------------------------------------

function WorldMapScreen:drawLegend()
    local en = Localization and Localization.currentLanguage == "EN"

    local y = self.worldH - 336.8
    local iconSize = 72
    local fontSizeValue = 43.2
    local gap = 30

    local groups = {
        {
            icons = {
                self.scenarioIcons and self.scenarioIcons.BREAK_T or nil,
                self.scenarioIcons and self.scenarioIcons.BULL_COVER or nil,
                self.scenarioIcons and self.scenarioIcons.S_RUN or nil
            },
            label = en and "- STANDARD ARENA" or "- ZWYKLA ARENA"
        },
        {
            icons = { asset and asset.wm_zomo_icon },
            label = "- ZOMO"
        },
        {
            icons = { self.assets.treasure },
            label = en and "- TREASURE" or "- SKARB"
        },
        {
            icons = { self.assets.unknown },
            label = "- RANDOM"
        },
        {
            icons = { self.assets.team },
            label = "- TEAM MANAGER"
        },
        {
            icons = { self.assets.boss },
            label = "- BOSS"
        }
    }

    pushStyle()
    font(self.fontName)
    fontSize(fontSizeValue)
    textMode(CORNER)
    textAlign(LEFT)

    ------------------------------------------------
    -- Najpierw liczymy calkowita szerokosc calej legendy,
    -- zeby wycentrowac ja wzgledem pelnego worldW = 5120.
    ------------------------------------------------
    local totalW = 0
    local measured = {}

    for groupIndex,group in ipairs(groups) do
        local groupW = 0

        for iconIndex,_ in ipairs(group.icons) do
            if iconIndex > 1 then
                groupW = groupW + gap
            end
            groupW = groupW + iconSize
        end

        groupW = groupW + gap

        local textW = textSize(group.label)
        groupW = groupW + textW

        measured[groupIndex] = {
            width = groupW,
            textW = textW
        }

        totalW = totalW + groupW

        if groupIndex < #groups then
            totalW = totalW + gap
        end
    end

    local xWorld = (self.worldW - totalW) * 0.5

    ------------------------------------------------
    -- Jedna linia: ikony + podpisy.
    ------------------------------------------------
    for groupIndex,group in ipairs(groups) do

        for iconIndex,icon in ipairs(group.icons) do
            local iconCenterWorldX = xWorld + iconSize * 0.5
            local screenX = iconCenterWorldX - self.scrollX

            if icon then
                pushStyle()
                spriteMode(CENTER)
                tint(255)
                sprite(
                    icon,
                    screenX,
                    y,
                    iconSize,
                    iconSize
                )
                noTint()
                popStyle()
            end

            xWorld = xWorld + iconSize

            if iconIndex < #group.icons then
                xWorld = xWorld + gap
            end
        end

        xWorld = xWorld + gap

        local screenTextX = xWorld - self.scrollX

        -- Bialy napis z delikatna czarna obwodka.
        local textY = y - fontSizeValue * 0.48
        local outline = 2

        fill(0,0,0,230)
        text(group.label, screenTextX - outline, textY)
        text(group.label, screenTextX + outline, textY)
        text(group.label, screenTextX, textY - outline)
        text(group.label, screenTextX, textY + outline)

        fill(255,255,255,255)
        text(
            group.label,
            screenTextX,
            textY
        )

        xWorld = xWorld + measured[groupIndex].textW

        if groupIndex < #groups then
            xWorld = xWorld + gap
        end
    end

    popStyle()
end


------------------------------------------------
-- AMBIENT LIFE
-- background -> ambient -> paths / nodes
------------------------------------------------

function WorldMapScreen:drawAmbientLife()

    pushStyle()

    rectMode(CORNER)
    noStroke()

    ------------------------------------------------
    -- DWA WOLNE PIXELOWE PASY
    ------------------------------------------------
    local bandH = 34

    for band = 1,2 do

        local y =
            (
                band == 1
                and GAME_H * 0.57
                or GAME_H * 0.12
            )

        local offset =
            (
                self.time
                *
                (
                    band == 1
                    and 22
                    or -17
                )
            )
            %
            48

        for x = -48 + offset,GAME_W+48,48 do

            local parity =
                (
                    math.floor(x/48)
                    +
                    band
                )
                %
                2

            fill(
                parity == 0 and 255 or 0,
                parity == 0 and 255 or 0,
                parity == 0 and 255 or 0,
                parity == 0 and 10 or 0
            )

            rect(
                x,
                y,
                26,
                bandH
            )
        end
    end

    ------------------------------------------------
    -- PLYWAJACE PIXELE
    ------------------------------------------------
    for _,p in ipairs(self.ambientPixels or {}) do

        local yy =
            (
                p.y
                +
                self.time * p.speed
            )
            %
            GAME_H

        local xx =
            (
                p.x
                +
                math.sin(
                    self.time * 0.45
                    +
                    p.phase
                )
                *
                (p.driftX or 0)
            )
            %
            GAME_W

        local alpha =
            16
            +
            30
            *
            (
                0.5
                +
                0.5
                *
                math.sin(
                    self.time * 1.2
                    +
                    p.phase
                )
            )

        local ci =
            p.colorIndex
            or 1

        if ci == 1 then
            fill(30,230,240,alpha)
        elseif ci == 2 then
            fill(255,215,25,alpha)
        elseif ci == 3 then
            fill(230,35,40,alpha)
        else
            fill(255,255,255,alpha * 0.72)
        end

        rect(
            xx,
            yy,
            p.size,
            p.size
        )
    end

    popStyle()
end


------------------------------------------------
-- START MARKER
-- Po pierwszym wyborze Izzy opuszcza START, a w jego
-- miejscu zostaje czerwone S z czarna obwodka.
------------------------------------------------

function WorldMapScreen:drawStartMarker()

    local hasLeftStart =
        self.currentNodeId ~= "start"
        or (
            self.travel
            and self.travel.fromId == "start"
        )

    if not hasLeftStart then
        return
    end

    local startNode =
        self.nodeById
        and self.nodeById.start

    if not startNode then
        return
    end

    local worldX,worldY =
        self:getNodeVisualPosition(startNode)

    local x = worldX - self.scrollX
    local y = worldY

    if x < -180 or x > GAME_W + 180 then
        return
    end

    if self.assets.finish then
        pushStyle()
        spriteMode(CENTER)
        tint(255)

        sprite(
            self.assets.finish,
            x,
            y,
            86,
            86
        )

        noTint()
        popStyle()
    end
end


------------------------------------------------
-- IZZY MARKER
------------------------------------------------

function WorldMapScreen:drawIzzy()

    local visualNodeId =
        self.arrivedVisualNodeId
        or self.currentNodeId

    local node =
        self.nodeById[visualNodeId]
        or self.nodeById.start

    if not node then
        return
    end

    local worldX = node.x
    local worldY = node.y

    ------------------------------------------------
    -- PLYNNY RUCH 0.75 s DO WYBRANEGO NODA.
    ------------------------------------------------
    if self.travel then
        local fromNode = self.nodeById[self.travel.fromId]
        local toNode = self.nodeById[self.travel.toId]

        if fromNode and toNode then
            local p =
                math.max(
                    0,
                    math.min(
                        1,
                        self.travel.progress or 0
                    )
                )

            local ease = p * p * (3 - 2*p)

            local fx,fy = self:getNodeVisualPosition(fromNode)
            local tx,ty = self:getNodeVisualPosition(toNode)

            worldX = fx + (tx-fx) * ease
            worldY = fy + (ty-fy) * ease
        end
    else
        worldX,worldY = self:getNodeVisualPosition(node)
    end

    local x = worldX - self.scrollX
    local y = worldY

    if x < -260 or x > GAME_W + 260 then
        return
    end

    ------------------------------------------------
    -- IZZY NA MAPIE:
    -- IDLE = 2 klatki / 0.28 s, identycznie jak w Izzy.lua
    -- WALK = 4 klatki / 0.11 s, identycznie jak w Izzy.lua
    ------------------------------------------------
    local frames = {}
    local frameTime = 0.28

    if self.travel then
        frameTime = 0.11
        for _,frame in ipairs(self.assets.izzyWalk or {}) do
            if frame then
                table.insert(frames,frame)
            end
        end
    else
        for _,frame in ipairs(self.assets.izzyIdle or {}) do
            if frame then
                table.insert(frames,frame)
            end
        end
    end

    local izzySprite = nil

    if #frames > 0 then
        local frameIndex =
            1
            + (
                math.floor(
                    (ElapsedTime or 0)
                    / frameTime
                )
                % #frames
            )

        izzySprite = frames[frameIndex]
    else
        izzySprite = self.assets.izzyFallback
    end

    if izzySprite then
        pushStyle()
        spriteMode(CENTER)
        tint(255)

        ------------------------------------------------
        -- Staly rozmiar Izziego na World Map.
        -- 420x420 to kompromis miedzy poprzednim zbyt malym 282
        -- i zbyt duzym 560. PNG pozostaje kwadratowy.
        ------------------------------------------------
        sprite(
            izzySprite,
            x,
            y + 4,
            420,
            420
        )

        noTint()
        popStyle()
    else
        pushStyle()
        ellipseMode(CENTER)
        noStroke()
        fill(220,35,40,255)
        ellipse(x,y,140,140)
        popStyle()
    end
end

------------------------------------------------
-- TOP BAR
------------------------------------------------

function WorldMapScreen:drawBackArrow()

    ------------------------------------------------
    -- Dokladnie ten sam jezyk wizualny co Team Select:
    -- zolty pikselowy trojkat + czarna obwodka.
    ------------------------------------------------
    local cx =
        105

    local cy =
        GAME_H - 90

    local pixel =
        15

    local shape = {
        {-2,0},
        {-1,1},
        {-1,-1},
        {0,2},
        {0,-2},
        {1,3},
        {1,-3}
    }

    pushStyle()

    rectMode(CENTER)
    noStroke()

    fill(
        0,
        0,
        0,
        230
    )

    for _,p in ipairs(shape) do

        rect(
            cx + p[1]*pixel + 4,
            cy + p[2]*pixel - 4,
            pixel + 7,
            pixel + 7
        )
    end

    fill(
        255,
        215,
        25,
        255
    )

    for _,p in ipairs(shape) do

        rect(
            cx + p[1]*pixel,
            cy + p[2]*pixel,
            pixel,
            pixel
        )
    end

    popStyle()

    self.backButton = {
        x = cx,
        y = cy,
        w = 150,
        h = 110
    }
end


function WorldMapScreen:drawMenuButton()
    local b=self.menuButton
    if not b then return end
    pushStyle()
    rectMode(CENTER)
    noStroke()
    fill(255)
    rect(b.x,b.y,b.w,b.h)
    font(self.fontName)
    fontSize(50)
    textMode(CENTER)
    fill(0)
    text("MENU",b.x,b.y)
    popStyle()
end

function WorldMapScreen:drawHeader()

    ------------------------------------------------
    -- Bez dodatkowego czarnego paska.
    -- Nowe tla beda mialy gotowy pasek w grafice.
    ------------------------------------------------

    self:drawBackArrow()

    pushStyle()

    font(
        self.fontName
    )

    textMode(CENTER)
    fontSize(72)

    local title =
        Localization and Localization.currentLanguage == "EN"
        and "WHAT NOW, IZZY?" or "TO CO TERAZ IZZY?"

    local x =
        GAME_W * 0.5

    local y =
        GAME_H - 84

    fill(0,0,0,235)
    text(title,x-4,y)
    text(title,x+4,y)
    text(title,x,y-4)
    text(title,x,y+4)

    fill(255)

    text(
        title,
        x,
        y
    )

    popStyle()
end


------------------------------------------------
-- BOTTOM SLIDER
------------------------------------------------

function WorldMapScreen:getSliderHandleX()

    if self.maxScroll <= 0 then
        return self.slider.x
    end

    local p =
        self.scrollX
        /
        self.maxScroll

    local travel =
        self.slider.w
        -
        self.slider.handleW

    return
        self.slider.x
        -
        self.slider.w * 0.5
        +
        self.slider.handleW * 0.5
        +
        travel * p
end


function WorldMapScreen:drawSlider()

    pushStyle()

    rectMode(CENTER)
    noStroke()

    ------------------------------------------------
    -- TRACK
    ------------------------------------------------
    fill(
        0,
        0,
        0,
        100
    )

    rect(
        self.slider.x,
        self.slider.y,
        self.slider.w,
        18
    )

    ------------------------------------------------
    -- HANDLE
    ------------------------------------------------
    local hx =
        self:getSliderHandleX()

    fill(
        0,
        0,
        0,
        225
    )

    rect(
        hx,
        self.slider.y,
        self.slider.handleW,
        34
    )

    fill(
        255,
        215,
        25,
        255
    )

    rect(
        hx,
        self.slider.y,
        self.slider.handleW - 16,
        14
    )

    popStyle()
end


------------------------------------------------
-- GO
------------------------------------------------

function WorldMapScreen:drawGoButton()

    local active =
        self.selectedNodeId
        ~= nil

    pushStyle()

    rectMode(CENTER)
    noStroke()

    fill(
        0,
        0,
        0,
        active and 245 or 150
    )

    rect(
        self.goButton.x,
        self.goButton.y,
        self.goButton.w,
        self.goButton.h
    )

    font(
        self.fontName
    )

    fontSize(
        58
    )

    textMode(CENTER)

    fill(
        active
        and 255
        or 120
    )

    text(
        "GO",
        self.goButton.x,
        self.goButton.y
    )

    popStyle()
end


function WorldMapScreen:draw()
    if self._resumeZomoIntercept then
        self._resumeZomoIntercept=false
        local pending=self.nodeById[self.zomoPendingNodeId]
        if pending then self:startZomoIntercept(pending) end
    end

    -- nodeIntroScreen moze zakonczyc sie wewnatrz update() i w callbacku
    -- ustawic self.nodeIntroScreen = nil w tej samej klatce.
    -- Trzymamy lokalna referencje, a po update rysujemy tylko wtedy,
    -- gdy intro nadal jest aktywne.
    local activeNodeIntro = self.nodeIntroScreen
    if activeNodeIntro then
        activeNodeIntro:update(DeltaTime or 0.016)

        if self.nodeIntroScreen == activeNodeIntro then
            activeNodeIntro:draw()
            return
        end
        -- Intro zakonczylo sie podczas update(). Jesli callback GO
        -- przelaczyl juz stan na battle, NIE wolno w tej samej klatce
        -- zejsc nizej i narysowac WORLD MAP pod maska. Zostawiamy czern,
        -- a od nastepnej klatki pod ta sama maska renderuje sie arena.
        if gameState ~= "world_map_test" then
            return
        end
    end

    if self.healScreen then

        self.healScreen:update(
            DeltaTime or 0
        )

        self.healScreen:draw()

        return
    end

    if self.teamManagerScreen then

        self.teamManagerScreen:update(
            DeltaTime or 0
        )

        self.teamManagerScreen:draw()

        return
    end

    if self.treasureScreen then

        self.treasureScreen:update(
            DeltaTime or 0
        )

        self.treasureScreen:draw()

        return
    end

    self:drawBackground()
    self:drawMapLogo()

    ------------------------------------------------
    -- CZYSTA MAPA:
    -- bez ambientowych / latajacych pikseli.
    ------------------------------------------------
    self:drawLegend()
    self:drawConnections()
    self:drawCompletedConnections()
    self:drawNodes()
    self:drawStartMarker()
    self:drawZomoPatrol()
    self:drawIzzy()

    ------------------------------------------------
    -- FIXED UI - NIE SCROLLUJE
    ------------------------------------------------
    self:drawHeader()
    self:drawMenuButton()
    -- Scrollbar intentionally hidden. Map still scrolls by drag / camera tween.
end


------------------------------------------------
-- TESTOWY ADVANCE
-- Pozwala przejsc cala trase bez podpinania jeszcze walk.
------------------------------------------------

function WorldMapScreen:advanceSelected()

    if not self.selectedNodeId then
        return false
    end

    return
        self:startTravelTo(
            self.selectedNodeId
        )
end


function WorldMapScreen:isInside(px,py,r)

    return
        px
        >=
        r.x-r.w*0.5
        and
        px
        <=
        r.x+r.w*0.5
        and
        py
        >=
        r.y-r.h*0.5
        and
        py
        <=
        r.y+r.h*0.5
end


function WorldMapScreen:setSliderFromX(px)

    local left =
        self.slider.x
        -
        self.slider.w*0.5
        +
        self.slider.handleW*0.5

    local right =
        self.slider.x
        +
        self.slider.w*0.5
        -
        self.slider.handleW*0.5

    local p =
        (
            px-left
        )
        /
        math.max(
            1,
            right-left
        )

    p =
        math.max(
            0,
            math.min(
                1,
                p
            )
        )

    self.scrollX =
        p
        *
        self.maxScroll

    self:clampScroll()
end


function WorldMapScreen:findReachableNodeAt(
    screenX,
    screenY
)

    local worldX =
        screenX
        +
        self.scrollX

    local best = nil
    local bestD2 = nil

    for id,_ in pairs(self.reachable) do

        local node =
            self.nodeById[id]

        if node then

            local dx =
                worldX
                -
                node.x

            local dy =
                screenY
                -
                node.y

            local d2 =
                dx*dx
                +
                dy*dy

            if
                d2 <= 95*95
                and
                (
                    not bestD2
                    or d2 < bestD2
                )
            then
                best =
                    node

                bestD2 =
                    d2
            end
        end
    end

    return best
end


function WorldMapScreen:touched(touch)

    if not touch then
        return false
    end
    if self.zomoTravel then return true end

    if self.nodeIntroScreen then
        self.nodeIntroScreen:touched(touch)
        return true
    end

    if self.healScreen then

        return
            self.healScreen:touched(
                touch
            )
    end

    if self.teamManagerScreen then

        return
            self.teamManagerScreen:touched(
                touch
            )
    end

    if self.treasureScreen then

        return
            self.treasureScreen:touched(
                touch
            )
    end


    ------------------------------------------------
    -- BEGAN
    ------------------------------------------------
    if touch.state == BEGAN then

        if self.menuButton and self:isInside(touch.x,touch.y,self.menuButton) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            if self.onMenu then self.onMenu() end
            return true
        end

        if
            self:isInside(
                touch.x,
                touch.y,
                self.backButton
            )
        then

            if gameAudioMenuClick then gameAudioMenuClick() end

            if self.onBack then
                self.onBack()
            end

            return true
        end

        if
            self.travel
            or self.cameraTween
        then
            return true
        end

        self.draggingMap =
            true

        self.touchStartX =
            touch.x

        self.touchStartY =
            touch.y

        self.scrollStart =
            self.scrollX

        self.touchMoved =
            false

        return true
    end

    ------------------------------------------------
    -- MOVING
    ------------------------------------------------
    if touch.state == MOVING then

        if self.draggingSlider then

            self:setSliderFromX(
                touch.x
            )

            return true
        end

        if self.draggingMap then

            local dx =
                touch.x
                -
                self.touchStartX

            local dy =
                touch.y
                -
                self.touchStartY

            if
                dx*dx
                +
                dy*dy
                >
                18*18
            then
                self.touchMoved =
                    true
            end

            self.scrollX =
                self.scrollStart
                -
                dx

            self:clampScroll()

            return true
        end
    end

    ------------------------------------------------
    -- ENDED
    ------------------------------------------------
    if touch.state == ENDED then

        if self.draggingSlider then

            self.draggingSlider =
                false

            return true
        end

        if self.draggingMap then

            self.draggingMap =
                false

            if not self.touchMoved then

                local node =
                    self:findReachableNodeAt(
                        touch.x,
                        touch.y
                    )

                if
                    node
                    and not self.travel
                then

                    local started = self:startTravelTo(
                        node.id
                    )

                    if started then
                        -- WORLD MAP AUDIO: wybor sciezki + losowe potwierdzenie Izzy.
                        if playGameSound then
                            playGameSound("levelchs_01")
                            if playIzzyVoice then playIzzyVoice("map") end
                        end
                    end
                end
            end

            return true
        end
    end

    return false
end
