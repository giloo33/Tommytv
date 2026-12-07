-- StageClearScreen.lua | 2026-12-07
-- Hooligan Numer Jeden by Tomasz Ortyl
-- SECOND CHANCE REWIND | battleInfo.rewindFrom: BUILD cells lost since arena 6 blink, then vanish back to the saved state; GO after the rewind
-- MODERN FIX | menu screens use clearScreenBlack() instead of background(0): in Codea modern background() no longer covered the game underneath
-- FREE FIGHT | team progress in FREE FIGHT ignores the story run card log
-- TEAM DEV | title shows team BUILD percent (ROZWOJ EKIPY 85%)
-- TEAM DEV | teamDevelopment mode: same build summary opened from the pause menu (title ROZWOJ EKIPY, button POWROT)
-- AWAY DAYS: HOOLIGAN REVENGE
--
-- NOWY EKRAN PODSUMOWANIA:
-- - czarne tlo
-- - ARENA ZALICZONA
-- - 5 klas w osobnych rzedach
-- - aktualne permanentne statystyki BUILD
-- - progres wykorzystanych BUILD X / WSZYSTKIE
-- - GO -> szybki fade napisow -> pixel reveal WORLD MAP
--
-- Przejscie z areny (STAGE CLEARED + wybiegajacy HERO + czarne piksele)
-- pozostaje w Main.lua. Ten ekran zaczyna sie dopiero po jego zakonczeniu.

StageClearScreen = class()


------------------------------------------------
-- INIT
------------------------------------------------

function StageClearScreen:init(
    heroes,
    izzyUnit,
    onContinue,
    buildCardIds,
    battleInfo
)
    self.onContinue = onContinue
    self.buildCardIds = buildCardIds or {}
    self.battleInfo = battleInfo or {}

    -- DRUGA SZANSA: liczby BUILD na klase sprzed cofniecia (stan "teraz").
    -- Komorki ponad zapisanym stanem migaja, a potem znikaja.
    self.rewindFrom = self.battleInfo.rewindFrom
    self.rewindBlinkAt = 1.55
    self.rewindAt = 2.85
    self.rewindFadeTime = 0.35

    self.fontName = "VCROSDMono"
    self.timer = 0
    self.phase = "summary"
    self.skipAnimations = false

    ------------------------------------------------
    -- TEMPO
    ------------------------------------------------
    self.titleDuration = 0.32
    self.rowDelay = 0.17
    self.rowDuration = 0.34
    self.goDelay = 0.18

    self.exitActive = false
    self.exitTimer = 0
    self.exitDuration = 0.28
    self.exitTriggered = false

    ------------------------------------------------
    -- KLASY
    ------------------------------------------------
    self.classOrder = {
        "MELEE",
        "BLEED",
        "RANGED",
        "TANK",
        "SUPPORT"
    }

    self.classColors = {
        MELEE   = color(90,205,255,255),
        BLEED   = color(255,55,55,255),
        RANGED  = color(255,220,40,255),
        TANK    = color(70,220,100,255),
        SUPPORT = color(205,90,225,255)
    }

    ------------------------------------------------
    -- LAYOUT 2560x1440
    ------------------------------------------------
    self.titleX = GAME_W * 0.5
    self.titleY = GAME_H - 150
    self.titleSize = 120

    self.rowLeft = 125
    self.rowRight = GAME_W - 125
    self.rowW = self.rowRight - self.rowLeft
    self.rowH = 146

    self.firstRowY = GAME_H - 350
    self.rowStep = 184

    self.classX = 340
    self.progressTextX = 690

    self.statX = {
        1000,
        1305,
        1610
    }

    self.progressCellsStartX = 1875
    self.progressCellW = 34
    self.progressCellH = 34
    self.progressCellGap = 11

    self.goButton = {
        x = GAME_W * 0.5,
        y = 82,
        w = 430,
        h = 105
    }

    ------------------------------------------------
    -- RENDERER - UZYWAMY TYCH SAMYCH IKON CO NA KARTACH
    ------------------------------------------------
    self.renderer =
        BattleCardHUD
        and BattleCardHUD(
            nil,nil,nil,nil,nil
        )
        or nil

    ------------------------------------------------
    -- PROGRES BUILD
    ------------------------------------------------
    self.usedBuildByClass = {
        MELEE = {},
        BLEED = {},
        RANGED = {},
        TANK = {},
        SUPPORT = {}
    }

    self.newBuildByClass = {
        MELEE = {},
        BLEED = {},
        RANGED = {},
        TANK = {},
        SUPPORT = {}
    }

    self.totalBuildByClass = {
        MELEE = 0,
        BLEED = 0,
        RANGED = 0,
        TANK = 0,
        SUPPORT = 0
    }

    self:buildProgressData()
end


------------------------------------------------
-- COMPATIBILITY Z AKTUALNYM MAIN
------------------------------------------------

function StageClearScreen:beginPostParade()
    self.phase = "summary"
    self.timer = 0
    self.skipAnimations = false
end

function StageClearScreen:enterSummary()
    self.phase = "summary"
    self.timer = 0
    self.skipAnimations = false
end


------------------------------------------------
-- HELPERY
------------------------------------------------

function StageClearScreen:clamp01(v)
    return math.max(
        0,
        math.min(
            1,
            tonumber(v) or 0
        )
    )
end

function StageClearScreen:easeOutCubic(t)
    t = self:clamp01(t)
    local u = 1 - t
    return 1 - u*u*u
end

function StageClearScreen:easeInOut(t)
    t = self:clamp01(t)

    if t < 0.5 then
        return 2*t*t
    end

    local u = -2*t + 2
    return 1 - (u*u)/2
end

function StageClearScreen:getClassKey(className)
    return
        string.lower(
            tostring(className or "")
        )
end

function StageClearScreen:getBuildClassForCard(id)
    local def =
        BlueCardTestData
        and BlueCardTestData.cards
        and BlueCardTestData.cards[id]
        or nil

    if not def then
        return nil
    end

    local cls =
        string.upper(
            tostring(
                def.buildClass
                or
                (
                    def.simpleLayout
                    and def.simpleLayout.target
                )
                or ""
            )
        )

    if self.usedBuildByClass[cls] then
        return cls
    end

    return nil
end


------------------------------------------------
-- BUILD PROGRESS
------------------------------------------------

function StageClearScreen:buildProgressData()

    ------------------------------------------------
    -- 1. ILE BUILD ISTNIEJE DLA KAZDEJ KLASY
    ------------------------------------------------
    if
        BlueCardTestData
        and BlueCardTestData.cards
    then
        for id,def in pairs(
            BlueCardTestData.cards
        ) do
            if
                def
                and def.cardFamily == "BUILD"
            then
                local cls =
                    string.upper(
                        tostring(
                            def.buildClass
                            or
                            (
                                def.simpleLayout
                                and def.simpleLayout.target
                            )
                            or ""
                        )
                    )

                if self.totalBuildByClass[cls] ~= nil then
                    self.totalBuildByClass[cls] =
                        self.totalBuildByClass[cls]
                        + 1
                end
            end
        end
    end

    ------------------------------------------------
    -- 2. BUILD ZAGRANE W CALYM RUNIE
    ------------------------------------------------
    local run =
        saveManager
        and saveManager.getRun
        and saveManager:getRun()
        or nil

    local log =
        run
        and run.cardLog
        or nil
    -- WOLNA ARENA: liczy sie tylko ta walka, nie run fabularny.
    if self.battleInfo and self.battleInfo.freeFight then log = nil end

    if
        log
        and log.entries
    then
        for _,entry in ipairs(
            log.entries
        ) do
            if
                entry
                and entry.category == "BUILD"
                and entry.cardId
            then
                local cls =
                    self:getBuildClassForCard(
                        entry.cardId
                    )

                if cls then
                    self.usedBuildByClass[cls][entry.cardId] =
                        true
                end
            end
        end
    end

    ------------------------------------------------
    -- 3. BUILD ZDOBYTE WLASNIE NA TEJ ARENIE
    ------------------------------------------------
    for _,id in ipairs(
        self.buildCardIds
        or {}
    ) do
        local cls =
            self:getBuildClassForCard(
                id
            )

        if cls then
            self.newBuildByClass[cls][id] =
                true

            self.usedBuildByClass[cls][id] =
                true
        end
    end
end

function StageClearScreen:countSet(t)
    local count = 0

    for _,value in pairs(
        t
        or {}
    ) do
        if value == true then
            count = count + 1
        end
    end

    return count
end

function StageClearScreen:getPreviewClassData(className)
    local preview =
        self.battleInfo
        and self.battleInfo.developerPreview == true
        and self.battleInfo.previewData
        or nil

    if not preview then
        return nil
    end

    return preview[className]
end

function StageClearScreen:getUsedBuildCount(className)
    local base = self:getBaseUsedBuildCount(className)
    local old = self.rewindFrom and tonumber(self.rewindFrom[className])
    if old and old > base and self.timer < self.rewindAt then
        return old
    end
    return base
end

function StageClearScreen:getBaseUsedBuildCount(className)
    local preview = self:getPreviewClassData(className)
    if preview and preview.used ~= nil then
        return math.max(0,math.floor(tonumber(preview.used) or 0))
    end

    return
        self:countSet(
            self.usedBuildByClass[className]
        )
end

function StageClearScreen:getNewBuildCount(className)
    local preview = self:getPreviewClassData(className)
    if preview and preview.new ~= nil then
        return math.max(0,math.floor(tonumber(preview.new) or 0))
    end

    return
        self:countSet(
            self.newBuildByClass[className]
        )
end

function StageClearScreen:getTotalBuildCount(className)
    local preview = self:getPreviewClassData(className)
    if preview and preview.total ~= nil then
        return math.max(1,math.floor(tonumber(preview.total) or 11))
    end

    local total =
        tonumber(
            self.totalBuildByClass[className]
        )
        or 0

    if total <= 0 then
        total = 11
    end

    return total
end


------------------------------------------------
-- STATYSTYKI PERMANENTNE BUILD
------------------------------------------------

function StageClearScreen:getPermanentUpgrade(className)

    local key =
        self:getClassKey(
            className
        )

    local up =
        permanentClassUpgrades
        and permanentClassUpgrades[key]
        or nil

    return up or {}
end

function StageClearScreen:formatMultiplier(v)
    v = tonumber(v) or 1

    local rounded =
        math.floor(
            v * 100
            + 0.5
        )
        /
        100

    local textValue =
        string.format(
            "%.2f",
            rounded
        )

    if string.sub(textValue,-1) == "0" then
        textValue =
            string.sub(
                textValue,
                1,
                -2
            )
    end

    return "X" .. textValue
end

function StageClearScreen:getClassStats(className)

    local preview =
        self:getPreviewClassData(
            className
        )

    if preview and preview.stats then
        local result = {}

        for i,stat in ipairs(preview.stats) do
            result[i] = {
                icon = stat.icon,
                label = stat.label,
                value = stat.value
            }
        end

        return result
    end

    local up =
        self:getPermanentUpgrade(
            className
        )

    if className == "SUPPORT" then
        return {
            {
                icon = "support",
                label = "SUPPORT",
                value =
                    self:formatMultiplier(
                        up.supportEffectMultiplier
                        or up.powerMultiplier
                        or 1
                    )
            },
            {
                icon = "hp",
                label = "HP",
                value =
                    self:formatMultiplier(
                        up.hpMultiplier
                        or 1
                    )
            },
            {
                icon = "speed",
                label = "SPEED",
                value =
                    self:formatMultiplier(
                        up.attackSpeedMultiplier
                        or 1
                    )
            }
        }
    end

    if className == "BLEED" then
        return {
            {
                -- Jedna wartosc BUILD POWER wzmacnia teraz jednoczesnie
                -- zwykly hit oraz krwawienie. Ikona krwi jasno odroznia
                -- ten DMG od standardowego DAMAGE innych klas.
                icon = "bleed",
                label = "DMG",
                value =
                    self:formatMultiplier(
                        up.bleedDamageMultiplier
                        or up.damageMultiplier
                        or 1
                    )
            },
            {
                icon = "hp",
                label = "HP",
                value =
                    self:formatMultiplier(
                        up.hpMultiplier
                        or 1
                    )
            },
            {
                icon = "speed",
                label = "SPEED",
                value =
                    self:formatMultiplier(
                        up.attackSpeedMultiplier
                        or 1
                    )
            }
        }
    end

    return {
        {
            icon = "damage",
            label = "DMG",
            value =
                self:formatMultiplier(
                    up.damageMultiplier
                    or 1
                )
        },
        {
            icon = "hp",
            label = "HP",
            value =
                self:formatMultiplier(
                    up.hpMultiplier
                    or 1
                )
        },
        {
            icon = "speed",
            label = "SPEED",
            value =
                self:formatMultiplier(
                    up.attackSpeedMultiplier
                    or 1
                )
        }
    }
end


------------------------------------------------
-- ANIMACJA
------------------------------------------------

function StageClearScreen:getTitleProgress()
    if self.skipAnimations then
        return 1
    end

    return
        self:easeOutCubic(
            self.timer
            /
            self.titleDuration
        )
end

function StageClearScreen:getRowProgress(index)
    if self.skipAnimations then
        return 1
    end

    local start =
        self.titleDuration
        +
        (index - 1)
        *
        self.rowDelay

    return
        self:easeOutCubic(
            (
                self.timer
                -
                start
            )
            /
            self.rowDuration
        )
end

function StageClearScreen:hasRewind()
    if self._hasRewind == nil then
        self._hasRewind = false
        for _,className in ipairs(self.classOrder or {}) do
            local old = self.rewindFrom and tonumber(self.rewindFrom[className])
            if old and old > self:getBaseUsedBuildCount(className) then
                self._hasRewind = true
            end
        end
    end
    return self._hasRewind
end

function StageClearScreen:getGoStartTime()
    if self.rewindFrom and self:hasRewind() then
        return self.rewindAt + self.rewindFadeTime + self.goDelay
    end
    return
        self.titleDuration
        +
        (#self.classOrder - 1)
        *
        self.rowDelay
        +
        self.rowDuration
        +
        self.goDelay
end

function StageClearScreen:getGoProgress()
    if self.skipAnimations then
        return 1
    end

    return
        self:easeOutCubic(
            (
                self.timer
                -
                self:getGoStartTime()
            )
            /
            0.28
        )
end

function StageClearScreen:isSequenceComplete()
    return
        self.skipAnimations
        or
        self.timer
        >=
        self:getGoStartTime()
end

function StageClearScreen:getExitAlpha()
    if not self.exitActive then
        return 1
    end

    return
        1
        -
        self:easeInOut(
            self.exitTimer
            /
            self.exitDuration
        )
end


------------------------------------------------
-- UPDATE
------------------------------------------------

function StageClearScreen:update(dt)

    dt =
        tonumber(dt)
        or 0

    if not self.exitActive then
        self.timer =
            self.timer
            +
            dt

        return
    end

    self.exitTimer =
        self.exitTimer
        +
        dt

    if
        self.exitTimer
        <
        self.exitDuration
    then
        return
    end

    if self.exitTriggered then
        return
    end

    self.exitTriggered = true

    local callback =
        self.onContinue

    if
        startScreenPixelTransition
        and callback
    then
        local started =
            startScreenPixelTransition(
                function()
                    callback()
                end,
                {
                    startCovered = true,
                    holdDuration = 0.14,
                    revealDuration = 0.58
                }
            )

        if started then
            return
        end
    end

    if callback then
        callback()
    end
end


------------------------------------------------
-- TEKST Z OBWODKA
------------------------------------------------

function StageClearScreen:drawOutlinedText(
    txt,
    x,
    y,
    size,
    fillColor,
    alpha
)
    alpha =
        math.floor(
            255
            *
            self:clamp01(
                alpha == nil
                and 1
                or alpha
            )
        )

    pushStyle()

    font(self.fontName)
    fontSize(size)
    textMode(CENTER)

    local o =
        math.max(
            3,
            size * 0.035
        )

    fill(
        0,
        0,
        0,
        alpha
    )

    local offsets = {
        {-o,0},
        {o,0},
        {0,-o},
        {0,o},
        {-o,-o},
        {o,o},
        {-o,o},
        {o,-o}
    }

    for _,d in ipairs(offsets) do
        text(
            txt,
            x + d[1],
            y + d[2]
        )
    end

    local c =
        fillColor
        or color(
            255,
            255,
            255,
            255
        )

    fill(
        c.r,
        c.g,
        c.b,
        alpha
    )

    text(
        txt,
        x,
        y
    )

    popStyle()
end


------------------------------------------------
-- IKONY - TE SAME CO NA KARTACH
------------------------------------------------

function StageClearScreen:drawStatIcon(
    iconType,
    x,
    y,
    alpha
)
    if
        not self.renderer
    then
        return
    end

    pushStyle()

    tint(
        255,
        255,
        255,
        math.floor(
            255
            *
            self:clamp01(alpha)
        )
    )

    if
        iconType == "damage"
        and self.renderer.drawArenaDmgIcon
    then
        self.renderer:drawArenaDmgIcon(
            x,
            y,
            0.60
        )

    elseif
        iconType == "hp"
        and self.renderer.drawArenaHeartIcon
    then
        self.renderer:drawArenaHeartIcon(
            x,
            y + 2,
            0.60
        )

    elseif
        iconType == "speed"
        and self.renderer.drawArenaTimerIcon
    then
        self.renderer:drawArenaTimerIcon(
            x,
            y + 1,
            0.64
        )

    elseif
        iconType == "support"
        and self.renderer.drawArenaSupportIcon
    then
        self.renderer:drawArenaSupportIcon(
            x,
            y + 1,
            0.62
        )

    elseif
        iconType == "bleed"
        and self.renderer.drawBuildBleedIcon
    then
        self.renderer:drawBuildBleedIcon(
            x,
            y + 1,
            0.68
        )
    end

    noTint()
    popStyle()
end


------------------------------------------------
-- JEDNA STATYSTYKA
------------------------------------------------

function StageClearScreen:drawStat(
    stat,
    x,
    y,
    alpha
)
    self:drawStatIcon(
        stat.icon,
        x - 72,
        y,
        alpha
    )

    pushStyle()

    font(self.fontName)
    textMode(LEFT)

    fill(
        165,
        165,
        165,
        255 * alpha
    )

    fontSize(28)

    text(
        stat.label,
        x - 22,
        y + 23
    )

    fill(
        255,
        255,
        255,
        255 * alpha
    )

    fontSize(50)

    text(
        stat.value,
        x - 22,
        y - 19
    )

    popStyle()
end


------------------------------------------------
-- PROGRES X / TOTAL + POLA
------------------------------------------------

function StageClearScreen:drawBuildProgress(
    className,
    rowY,
    alpha
)
    local used =
        self:getUsedBuildCount(
            className
        )

    local total =
        self:getTotalBuildCount(
            className
        )

    local newly =
        self:getNewBuildCount(
            className
        )

    local rewindBase = self:getBaseUsedBuildCount(className)
    local rewindOld = self.rewindFrom and tonumber(self.rewindFrom[className]) or nil

    pushStyle()

    font(self.fontName)
    textMode(CENTER)
    fontSize(38)

    fill(
        255,
        255,
        255,
        255 * alpha
    )

    text(
        tostring(used)
        ..
        " / "
        ..
        tostring(total),
        self.progressTextX,
        rowY + 18
    )

    fontSize(23)

    fill(
        120,
        120,
        120,
        255 * alpha
    )

    text(
        "BUILD",
        self.progressTextX,
        rowY - 30
    )

    local cellW =
        self.progressCellW

    local gap =
        self.progressCellGap

    local totalW =
        total * cellW
        +
        math.max(
            0,
            total - 1
        )
        *
        gap

    local startX =
        self.progressCellsStartX

    local maxW =
        self.rowRight
        -
        self.progressCellsStartX

    if totalW > maxW and total > 0 then
        cellW =
            math.max(
                18,
                (
                    maxW
                    -
                    math.max(
                        0,
                        total - 1
                    )
                    *
                    7
                )
                /
                total
            )

        gap = 7
    end

    for i = 1,total do

        local x =
            startX
            +
            (i - 1)
            *
            (
                cellW
                +
                gap
            )

        local filled =
            i <= used

        local isNew =
            newly > 0
            and
            i > used - newly
            and
            i <= used

        rectMode(CORNER)
        strokeWidth(
            isNew
            and 5
            or 3
        )

        if isNew then
            local pulse =
                0.70
                +
                0.30
                *
                (
                    0.5
                    +
                    0.5
                    *
                    math.sin(
                        self.timer * 7.5
                        +
                        i
                    )
                )

            stroke(
                255,
                255,
                255,
                255 * alpha * pulse
            )

        else
            stroke(
                75,
                75,
                75,
                255 * alpha
            )
        end

        -- DRUGA SZANSA: komorki do zabrania migaja, potem gasna.
        local removing = rewindOld and i > rewindBase and i <= rewindOld
        local cellAlpha = 1
        if removing then
            if self.timer >= self.rewindBlinkAt and self.timer < self.rewindAt then
                local on = math.sin((self.timer - self.rewindBlinkAt) * 18) > 0
                cellAlpha = on and 1 or 0.25
                stroke(255, 255, 255, 255 * alpha * cellAlpha)
                strokeWidth(5)
            elseif self.timer >= self.rewindAt then
                local p = math.min(1, (self.timer - self.rewindAt) / self.rewindFadeTime)
                if p < 1 then
                    filled = true
                    cellAlpha = 1 - p
                end
            end
        end

        if filled then
            local c =
                self.classColors[className]
                or color(255)

            fill(
                c.r,
                c.g,
                c.b,
                220 * alpha * cellAlpha
            )
        else
            fill(
                20,
                20,
                20,
                255 * alpha
            )
        end

        rect(
            x,
            rowY - self.progressCellH * 0.5,
            cellW,
            self.progressCellH
        )
    end

    popStyle()
end


------------------------------------------------
-- RZAD KLASY
------------------------------------------------

function StageClearScreen:drawClassRow(
    index,
    className,
    globalAlpha
)
    local p =
        self:getRowProgress(
            index
        )

    if p <= 0 then
        return
    end

    local alpha =
        p
        *
        globalAlpha

    local rowY =
        self.firstRowY
        -
        (index - 1)
        *
        self.rowStep

    local slide =
        -90
        *
        (
            1
            -
            p
        )

    pushMatrix()
    translate(
        slide,
        0
    )

    pushStyle()

    stroke(
        70,
        70,
        70,
        115 * alpha
    )

    strokeWidth(2)

    line(
        self.rowLeft,
        rowY - self.rowH * 0.5,
        self.rowRight,
        rowY - self.rowH * 0.5
    )

    popStyle()

    self:drawOutlinedText(
        className,
        self.classX,
        rowY,
        72,
        self.classColors[className],
        alpha
    )

    self:drawBuildProgress(
        className,
        rowY,
        alpha
    )

    local stats =
        self:getClassStats(
            className
        )

    for statIndex,stat in ipairs(
        stats
    ) do
        self:drawStat(
            stat,
            self.statX[statIndex],
            rowY,
            alpha
        )
    end

    popMatrix()
end


------------------------------------------------
-- TITLE
------------------------------------------------

-- Procent odkrytych BUILD calego teamu (wszystkie klasy razem).
function StageClearScreen:getTeamProgressPercent()
    local used,total = 0,0
    for _,className in ipairs(self.classOrder) do
        local t = self:getTotalBuildCount(className)
        used = used + math.min(t,self:getUsedBuildCount(className))
        total = total + t
    end
    if total <= 0 then return 0 end
    return math.floor(used/total*100+0.5)
end

function StageClearScreen:drawTitle(
    globalAlpha
)
    local p =
        self:getTitleProgress()

    if p <= 0 then
        return
    end

    local alpha =
        p
        *
        globalAlpha

    local pulse =
        1
        +
        0.018
        *
        math.sin(
            self.timer * 4.5
        )

    local red =
        235
        +
        20
        *
        (
            0.5
            +
            0.5
            *
            math.sin(
                self.timer * 2.7
            )
        )

    local green =
        28
        +
        34
        *
        (
            0.5
            +
            0.5
            *
            math.sin(
                self.timer * 2.1
                +
                1.2
            )
        )

    local en = Localization and Localization.currentLanguage == "EN"
    local title =
        self.battleInfo
        and self.battleInfo.teamDevelopment
        and (en and "TEAM PROGRESS" or "ROZWOJ EKIPY")
        or self.battleInfo
        and self.battleInfo.defeat
        and (en and "RUN OVER" or "KONIEC RUNU")
        or (en and "TEAM PROGRESS" or "ARENA ZALICZONA")

    if self.battleInfo and self.battleInfo.teamDevelopment then
        title = title .. " " .. self:getTeamProgressPercent() .. "%"
    end

    pushMatrix()

    translate(
        self.titleX,
        self.titleY
    )

    scale(
        pulse
    )

    self:drawOutlinedText(
        title,
        0,
        0,
        self.titleSize,
        color(
            red,
            green,
            35,
            255
        ),
        alpha
    )

    popMatrix()
end


------------------------------------------------
-- GO
------------------------------------------------

function StageClearScreen:drawGoButton(
    globalAlpha
)
    local p =
        self:getGoProgress()

    if p <= 0 then
        return
    end

    local alpha =
        p
        *
        globalAlpha

    local button =
        self.goButton

    pushStyle()

    rectMode(CENTER)
    noStroke()

    fill(
        255,
        255,
        255,
        255 * alpha
    )

    rect(
        button.x,
        button.y,
        button.w,
        button.h
    )

    fill(
        0,
        0,
        0,
        255 * alpha
    )

    font(self.fontName)
    fontSize(66)
    textMode(CENTER)

    local goLabel = "GO"
    if self.battleInfo and self.battleInfo.teamDevelopment then
        goLabel = (Localization and Localization.currentLanguage == "EN") and "BACK" or "POWROT"
    end

    text(
        goLabel,
        button.x,
        button.y
    )

    popStyle()
end


------------------------------------------------
-- DRAW
------------------------------------------------

function StageClearScreen:draw()

    clearScreenBlack()
    if drawMainMenuPixelBackground then drawMainMenuPixelBackground(self) end

    local alpha =
        self:getExitAlpha()

    self:drawTitle(
        alpha
    )

    for index,className in ipairs(
        self.classOrder
    ) do
        self:drawClassRow(
            index,
            className,
            alpha
        )
    end

    self:drawGoButton(
        alpha
    )
end


------------------------------------------------
-- TOUCH
------------------------------------------------

function StageClearScreen:isInside(
    touch,
    rectData
)
    if
        not touch
        or not rectData
    then
        return false
    end

    return
        touch.x
        >=
        rectData.x
        -
        rectData.w * 0.5
        and
        touch.x
        <=
        rectData.x
        +
        rectData.w * 0.5
        and
        touch.y
        >=
        rectData.y
        -
        rectData.h * 0.5
        and
        touch.y
        <=
        rectData.y
        +
        rectData.h * 0.5
end

function StageClearScreen:touched(touch)

    if
        not touch
        or touch.state ~= BEGAN
    then
        return false
    end

    if self.exitActive then
        return true
    end

    if not self:isSequenceComplete() then
        if self.rewindFrom and self:hasRewind() then
            -- Tap przewija od razu do stanu po cofnieciu.
            self.timer = math.max(self.timer, self:getGoStartTime())
        else
            self.skipAnimations = true
        end
        return true
    end

    if
        self:isInside(
            touch,
            self.goButton
        )
    then
        if gameAudioMenuClick then gameAudioMenuClick() end
        -- ROZWOJ EKIPY z menu pauzy: od razu wracamy do menu, bez przejscia.
        if self.battleInfo and self.battleInfo.teamDevelopment then
            if self.onContinue then self.onContinue() end
            return true
        end
        self.exitActive = true
        self.exitTimer = 0
        return true
    end

    return true
end
