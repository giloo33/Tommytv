-- StageHUD.lua | 2026-12-12
-- Hooligan Numer Jeden by Tomasz Ortyl
-- V47 | +N HP Izzy: czarny -> czerwony w polowie lotu, luk, 52 -> 120, biala obwodka, trafia w pasek i znika
-- WAVE END BLINK | koniec areny: ostatnia fala (np. 04) miga czerwono/czarno i drga zamiast 00
-- FINAL MINIS PULSE | max wave number (04) pulses +25% every 1.5 s during the last two minis of the last wave
-- HERO-ONLY DECK COUNTER V1 | DECK shows remaining HERO cards only
-- IZZY HUD 14 SEGMENTS | visual only, maxHP unchanged
-- IZZY LIFE DAMAGE FX
-- IZZY HUD LEFT BAR
-- WAVE BOARD + WAVE TRANSITIONS
-- StageHUD HUD_GATE_5PCT_MOTION 2026-08-19
-- GATE HUD: czarny panel bez zmiany koloru, biały procent,
-- pulse głównego procentu + czerwone -5% przy każdym przekroczonym progu 5%.

StageHUD = class()

function StageHUD:init()
    self.fontName = "VCROSDMono"

    ------------------------------------------------
    -- NOWY GORNY HUD / ARMY DECK LAYOUT
    ------------------------------------------------
    self.topBarLeft = 0.0
    self.topBarRight = 2560.0
    self.topBarTopH = 104.6
    self.topBarBottomH = 268.6

    self.deckLabelLeft = 1484.2
    self.deckLabelRight = 1805.5
    self.deckLabelTopH = 130.0
    self.deckLabelBottomH = 243.2
    self.deckFontSize = 86.4

    self.universalBoardW = 341.8
    self.universalBoardH = 268.9
    self.universalBoardCenterH = 402.5
    self.cardsBoardCenterX = (self.deckLabelLeft + self.deckLabelRight) * 0.5

    self.boardTitleLeft = 13.0
    self.boardTitleRight = 328.7
    self.boardTitleTopH = 18.8
    self.boardTitleBottomH = 72.3

    -- KARTY board: lewa liczba = pozostale w draw pile,
    -- prawa liczba = zuzyte HERO czekajace na reshuffle.
    self.cardsDeckLocalX = 90.8
    self.cardsUsedLocalX = 257.7
    self.cardsNumberLocalH = 176.3
    self.cardsNumberFontSize = 88.0
    self.cardsSmallLabelLocalH = 236.0

    ------------------------------------------------
    -- HERO DEAD -> USED DECK COUNTER FX
    ------------------------------------------------
    self.heroDeadDeckFX = {}
    self.heroDeadDeckTravelDuration = 0.58
    self.heroDeadDeckDissolveDuration = 0.16

    self.cardsUsedPulseTimer = 0
    self.cardsUsedPulseDuration = 0.24
    self.cardsUsedPulseScale = 0.20

    ------------------------------------------------
    -- MASTER 2560 x 1440
    -- H = współrzędna liczona od GÓRY obrazu.
    ------------------------------------------------

    -- CZARNY PANEL GATE
    self.gateBodyLeft = 1830.0
    self.gateBodyRight = 2560.0
    self.gateTopH = 104.6
    self.gateBottomH = 268.6

    -- CZUBEK LEWEGO TRÓJKĄTA
    self.gateTipX = 1803.0
    self.gateTipH = 186.6
    self.gateTipJoinX = 1832.0

    -- BIAŁY PANEL "GATE"
    self.labelLeft = 1902.7
    self.labelRight = 2223.7
    self.labelTopH = 130.0
    self.labelBottomH = 243.2

    self.gateFontSize = 86.4

    ------------------------------------------------
    -- PROCENT HP BRAMY
    -- Dokładny docelowy zakres wysokości z projektu:
    -- H = 153 .. 218  => 65 px wysokości glifu.
    ------------------------------------------------
    self.percentTopH = 153.0
    self.percentBottomH = 218.0
    self.percentTargetHeight = self.percentBottomH - self.percentTopH
    self.percentBaseFontSize = 96.0 -- punkt startowy; faktyczny rozmiar dopasowuje textSize()

    ------------------------------------------------
    -- WAVE BOARD
    -- MASTER 2560x1440
    --
    -- wave_board:
    -- X 1902.7 -> 2244.5
    -- H 268.5  -> 568.8
    --
    -- lokalnie na wave_board:
    -- CURRENT: x 90.8 / H 176.3
    -- MAX:     x 257.7 / H 176.3
    ------------------------------------------------

    self.waveBoardLeft = 1902.7
    self.waveBoardRight = 2244.5
    self.waveBoardTopH = 268.5
    self.waveBoardBottomH = 568.8

    self.waveBoardW =
        self.waveBoardRight -
        self.waveBoardLeft

    self.waveBoardH =
        self.waveBoardBottomH -
        self.waveBoardTopH

    self.waveCurrentLocalX = 90.8
    self.waveCurrentLocalH = 176.3

    self.waveMaxLocalX = 257.7
    self.waveMaxLocalH = 176.3

    self.waveFontSize = 108.0

    -- animacja zmiany numeru fali
    self.waveDisplayedValue = nil
    self.waveIncomingValue = nil
    self.waveOutgoingValue = nil

    self.waveTransitionTimer = 0
    self.waveTransitionDuration = 0.68

    -- subtelne pulsowanie ostatniej fali 10
    self.wavePulseClock = 0
    self.waveFinalPulseAmount = 0.045
    self.waveFinalPulseSpeed = 3.2

    -- KONCOWKA ARENY: liczba fal (np. 04) pulsuje w dwoch ostatnich minifalach.
    self.waveMaxPulseAmount = 0.25
    self.waveMaxPulsePeriod = 1.5
    self.waveMaxPulseClock = nil

    ------------------------------------------------
    -- IZZY HUD - LEWY PASEK
    ------------------------------------------------

    self.izzyBodyLeft = 0.0
    self.izzyBodyRight = 1246.8
    self.izzyTopH = self.gateTopH
    self.izzyBottomH = self.gateBottomH

    self.izzyTipX = 1280.0
    self.izzyTipH = 186.2
    self.izzyTipJoinX = 1244.8

    self.menuLeft = 87.6
    self.menuRight = 301.1
    self.menuTopH = 130.0
    self.menuBottomH = 243.2
    self.menuFontSize = self.gateFontSize

    self.izzyLabelLeft = 320.0
    self.izzyLabelRight = 641.0
    self.izzyLabelTopH = 130.0
    self.izzyLabelBottomH = 243.2
    self.izzyFontSize = self.gateFontSize

    self.izzyLifeCount = 14
    self.izzyLifeFirstLeft = 656.4
    self.izzyLifeW = 50.0
    self.izzyLifeH = 113.2
    self.izzyLifeGap = 5.8
    self.izzyLifeTopH = 130.0
    self.izzyLifeBottomH = 243.2

    ------------------------------------------------
    -- IZZY LIFE DAMAGE FX
    ------------------------------------------------

    self.izzyLastHP = nil

    -- ostatni zywy segment lekko drga/pulsuje po trafieniu
    self.izzyLifePulseSegment = nil
    self.izzyLifePulseTimer = 0
    self.izzyLifePulseDuration = 0.34
    self.izzyLifePulseScale = 0.055
    self.izzyLifePulseKick = 2.8

    -- kopia utraconego segmentu odlatuje i zanika
    self.izzyLostLifeFX = {}
    self.izzyLostLifeFXDuration = 0.76
    ------------------------------------------------
    -- DAMAGE FEEDBACK
    ------------------------------------------------
    self.damagePulseTimer = 0
    self.damagePulseDuration = 0.28
    self.damagePulseScale = 0.22 -- wyraźny pop głównego procentu
    self.damagePulseKickY = 4.0

    self.floatingTexts = {}
    self.floatLife = 0.82
    self.floatFontSize = 46.0

    self.izzyHealGainFX = {}
    self.izzyHealTravelDuration = 0.60
    self.izzyHealHoldDuration = 0.25
end

function StageHUD:yFromTop(h)
    return GAME_H - h
end

function StageHUD:getPercentCenter()
    local x = (self.labelRight + self.gateBodyRight) * 0.5
    local h = (self.percentTopH + self.percentBottomH) * 0.5
    return x, self:yFromTop(h)
end

-- Dopasowuje realną wysokość glifów do zakresu H=153..218,
-- zamiast zgadywać fontSize na podstawie metryki fontu.
function StageHUD:getPercentFontSize(textValue)
    pushStyle()
    font(self.fontName)
    fontSize(self.percentBaseFontSize)
    local _, measuredH = textSize(textValue or "100%")
    popStyle()

    if not measuredH or measuredH <= 0 then
        return self.percentBaseFontSize
    end

    return self.percentBaseFontSize * (self.percentTargetHeight / measuredH)
end

function StageHUD:drawGateBackground()
    -- Tlo rysuje drawTopBarBackground().
end

function StageHUD:drawGateLabelBox()
    local topY = self:yFromTop(self.labelTopH)
    local bottomY = self:yFromTop(self.labelBottomH)

    pushStyle()
    noStroke()
    fill(255, 255, 255, 255)
    rectMode(CORNER)
    rect(
        self.labelLeft,
        bottomY,
        self.labelRight - self.labelLeft,
        topY - bottomY
    )
    popStyle()
end

function StageHUD:drawIzzyBackground()
    -- Tlo rysuje drawTopBarBackground().
end

function StageHUD:drawTopBarBackground()
    local topY = self:yFromTop(self.topBarTopH)
    local bottomY = self:yFromTop(self.topBarBottomH)

    pushStyle()
    noStroke()
    fill(0, 0, 0, 255)
    rectMode(CORNER)
    rect(
        self.topBarLeft,
        bottomY,
        self.topBarRight - self.topBarLeft,
        topY - bottomY
    )
    popStyle()
end

function StageHUD:drawDeckLabel()
    self:drawIzzyWhiteBox(
        self.deckLabelLeft,
        self.deckLabelRight,
        self.deckLabelTopH,
        self.deckLabelBottomH
    )

    local centerH =
        (self.deckLabelTopH + self.deckLabelBottomH) * 0.5

    pushStyle()
    font(self.fontName)
    fontSize(self.deckFontSize)
    textMode(CENTER)
    fill(235, 25, 35, 255)
    text(
        "DECK",
        (self.deckLabelLeft + self.deckLabelRight) * 0.5,
        self:yFromTop(centerH)
    )
    popStyle()
end

function StageHUD:getBoardTitle(enValue, plValue)
    if Localization and Localization.currentLanguage == "PL" then
        return plValue
    end
    return enValue
end

function StageHUD:drawUniversalBoard(centerX, centerH, title)
    local img = asset and asset.universal_board or nil

    if img then
        pushStyle()
        spriteMode(CENTER)
        tint(255, 255, 255, 255)
        sprite(
            img,
            centerX,
            self:yFromTop(centerH),
            self.universalBoardW,
            self.universalBoardH
        )
        noTint()
        popStyle()
    end

    local left = centerX - self.universalBoardW * 0.5
    local topH = centerH - self.universalBoardH * 0.5

    local titleCenterX =
        left + (self.boardTitleLeft + self.boardTitleRight) * 0.5

    local titleCenterH =
        topH + (self.boardTitleTopH + self.boardTitleBottomH) * 0.5

    pushStyle()
    font(self.fontName)
    fontSize(39)
    textMode(CENTER)
    fill(0, 0, 0, 255)
    text(title, titleCenterX, self:yFromTop(titleCenterH))
    popStyle()
end

function StageHUD:getCardsUsedNumberPosition()

    local left =
        self.cardsBoardCenterX
        -
        self.universalBoardW * 0.5

    local topH =
        self.universalBoardCenterH
        -
        self.universalBoardH * 0.5

    local x =
        left
        +
        self.cardsUsedLocalX

    local y =
        self:yFromTop(
            topH
            +
            self.cardsNumberLocalH
        )

    return x, y
end


function StageHUD:animateHeroDeadToDeck(
    sourceX,
    sourceY,
    onArrive
)

    local targetX, targetY =
        self:getCardsUsedNumberPosition()

    table.insert(
        self.heroDeadDeckFX,
        {
            text = "DEAD",
            startX = sourceX or GAME_W * 0.5,
            startY = sourceY or GAME_H * 0.5,
            targetX = targetX,
            targetY = targetY,
            t = 0,
            arrived = false,
            onArrive = onArrive
        }
    )
end


function StageHUD:updateHeroDeadDeckFX(dt)

    if self.cardsUsedPulseTimer > 0 then
        self.cardsUsedPulseTimer =
            math.max(
                0,
                self.cardsUsedPulseTimer - dt
            )
    end

    for i = #self.heroDeadDeckFX, 1, -1 do

        local fx =
            self.heroDeadDeckFX[i]

        fx.t =
            (fx.t or 0)
            +
            dt

        if
            not fx.arrived
            and
            fx.t >= self.heroDeadDeckTravelDuration
        then

            fx.arrived = true

            -- Najpierw karta trafia do discard, wiec licznik zmienia
            -- wartosc dokladnie w momencie uderzenia napisu DEAD.
            if fx.onArrive then
                fx.onArrive()
                fx.onArrive = nil
            end

            self.cardsUsedPulseTimer =
                self.cardsUsedPulseDuration
        end

        local totalDuration =
            self.heroDeadDeckTravelDuration
            +
            self.heroDeadDeckDissolveDuration

        if fx.t >= totalDuration then
            table.remove(
                self.heroDeadDeckFX,
                i
            )
        end
    end
end


function StageHUD:drawHeroDeadDeckFX()

    pushStyle()
    font(self.fontName)
    textMode(CENTER)

    for _, fx in ipairs(
        self.heroDeadDeckFX
    ) do

        local travelP =
            math.min(
                1,
                fx.t
                /
                self.heroDeadDeckTravelDuration
            )

        local u = 1 - travelP
        local easeOut =
            1 - u * u * u

        local x =
            fx.startX
            +
            (fx.targetX - fx.startX)
            *
            easeOut

        local y =
            fx.startY
            +
            (fx.targetY - fx.startY)
            *
            easeOut

        -- Lekki luk jak w CombatText / animacjach HUD.
        if travelP < 1 then
            y =
                y
                +
                math.sin(
                    travelP * math.pi
                )
                *
                GAME_H * 0.055
        end

        local size =
            42
            +
            (72 - 42)
            *
            travelP

        local alpha = 255

        if fx.t >= self.heroDeadDeckTravelDuration then

            local dissolveP =
                math.min(
                    1,
                    (fx.t - self.heroDeadDeckTravelDuration)
                    /
                    self.heroDeadDeckDissolveDuration
                )

            x = fx.targetX
            y = fx.targetY

            size =
                72
                *
                (1 + 0.18 * dissolveP)

            alpha =
                255
                *
                (1 - dissolveP)
        end

        fill(
            90,
            190,
            255,
            alpha
        )

        fontSize(size)

        text(
            fx.text,
            x,
            y
        )
    end

    popStyle()
end


function StageHUD:drawCardsBoard(deckManager)
    self:drawUniversalBoard(
        self.cardsBoardCenterX,
        self.universalBoardCenterH,
        self:getBoardTitle("CARDS", "KARTY")
    )

    local deckCount = 0
    local usedHeroCount = 0

    if deckManager then
        deckCount = deckManager:getHeroDrawPileCount()
        usedHeroCount = deckManager:getHeroDiscardCount()
    end

    local left = self.cardsBoardCenterX - self.universalBoardW * 0.5
    local topH = self.universalBoardCenterH - self.universalBoardH * 0.5

    local deckX = left + self.cardsDeckLocalX
    local usedX = left + self.cardsUsedLocalX
    local numberY = self:yFromTop(topH + self.cardsNumberLocalH)
    local labelY = self:yFromTop(topH + self.cardsSmallLabelLocalH)

    pushStyle()
    font(self.fontName)
    textMode(CENTER)

    fill(235, 25, 35, 255)
    fontSize(self.cardsNumberFontSize)
    text(string.format("%02d", math.max(0, deckCount)), deckX, numberY)

    local usedPulse = 0

    if self.cardsUsedPulseTimer > 0 then
        usedPulse =
            self.cardsUsedPulseTimer
            /
            self.cardsUsedPulseDuration
    end

    fill(20, 70, 235, 255)
    fontSize(
        self.cardsNumberFontSize
        *
        (
            1
            +
            self.cardsUsedPulseScale
            *
            usedPulse
        )
    )

    text(
        string.format(
            "%02d",
            math.max(
                0,
                usedHeroCount
            )
        ),
        usedX,
        numberY
    )

    fontSize(18)
    fill(0, 0, 0, 255)
    text("DECK", deckX, labelY)
    text("HERO", usedX, labelY)

    popStyle()
end

function StageHUD:drawIzzyWhiteBox(leftX, rightX, topH, bottomH)

    local topY = self:yFromTop(topH)
    local bottomY = self:yFromTop(bottomH)

    pushStyle()
    noStroke()
    fill(255, 255, 255, 255)
    rectMode(CORNER)

    rect(
        leftX,
        bottomY,
        rightX - leftX,
        topY - bottomY
    )

    popStyle()
end


function StageHUD:drawIzzyLabels()

    self:drawIzzyWhiteBox(
        self.menuLeft,
        self.menuRight,
        self.menuTopH,
        self.menuBottomH
    )

    self:drawIzzyWhiteBox(
        self.izzyLabelLeft,
        self.izzyLabelRight,
        self.izzyLabelTopH,
        self.izzyLabelBottomH
    )

    local centerH =
        (self.izzyLabelTopH + self.izzyLabelBottomH) * 0.5

    local centerY =
        self:yFromTop(centerH)

    pushStyle()
    font(self.fontName)
    textMode(CENTER)
    fill(0, 0, 0, 255)

    fontSize(self.menuFontSize)
    text(
        "MENU",
        (self.menuLeft + self.menuRight) * 0.5,
        centerY
    )

    fontSize(self.izzyFontSize)
    text(
        "IZZY",
        (self.izzyLabelLeft + self.izzyLabelRight) * 0.5,
        centerY
    )

    popStyle()
end


function StageHUD:getIzzyLivingSegments(izzyUnit)

    if
        not izzyUnit
        or
        not izzyUnit.maxHP
        or
        izzyUnit.maxHP <= 0
    then
        return 0
    end

    local hp =
        math.max(
            0,
            izzyUnit.hp or 0
        )

    if hp <= 0 then
        return 0
    end

    local ratio =
        math.min(
            1,
            hp / izzyUnit.maxHP
        )

    return
        math.min(
            self.izzyLifeCount,
            math.ceil(
                ratio *
                self.izzyLifeCount
                -
                0.000001
            )
        )
end


function StageHUD:getIzzySegmentsForHP(
    hp,
    maxHP
)

    maxHP =
        math.max(
            1,
            maxHP or 1
        )

    hp =
        math.max(
            0,
            hp or 0
        )

    if hp <= 0 then
        return 0
    end

    local ratio =
        math.min(
            1,
            hp / maxHP
        )

    return
        math.min(
            self.izzyLifeCount,
            math.ceil(
                ratio *
                self.izzyLifeCount
                -
                0.000001
            )
        )
end


function StageHUD:getIzzyLifeSegmentCenter(
    segmentIndex
)

    local left =
        self.izzyLifeFirstLeft +
        (segmentIndex - 1) *
        (
            self.izzyLifeW +
            self.izzyLifeGap
        )

    local x =
        left +
        self.izzyLifeW * 0.5

    local centerH =
        (
            self.izzyLifeTopH +
            self.izzyLifeBottomH
        ) * 0.5

    local y =
        self:yFromTop(
            centerH
        )

    return x, y
end


function StageHUD:spawnIzzyLostLifeFX(
    segmentIndex,
    delay
)

    local x, y =
        self:getIzzyLifeSegmentCenter(
            segmentIndex
        )

    table.insert(
        self.izzyLostLifeFX,
        {
            x = x,
            y = y,
            timer = 0,
            delay = delay or 0,

            -- lekki dryf w prawo/lewo
            drift =
                (
                    segmentIndex % 2 == 0
                )
                and 24
                or -24
        }
    )
end


function StageHUD:updateIzzyDamageFeedback(
    izzyUnit,
    dt
)

    dt = dt or 0

    if self.izzyLifePulseTimer > 0 then

        self.izzyLifePulseTimer =
            math.max(
                0,
                self.izzyLifePulseTimer - dt
            )
    end

    for i =
        #self.izzyLostLifeFX,
        1,
        -1
    do

        local fx =
            self.izzyLostLifeFX[i]

        fx.timer =
            fx.timer + dt

        if
            fx.timer >=
            (
                (fx.delay or 0)
                +
                self.izzyLostLifeFXDuration
            )
        then

            table.remove(
                self.izzyLostLifeFX,
                i
            )
        end
    end

    if
        not izzyUnit
        or
        not izzyUnit.maxHP
    then

        self.izzyLastHP = nil
        return
    end

    local currentHP =
        math.max(
            0,
            izzyUnit.hp or 0
        )

    if self.izzyLastHP == nil then

        self.izzyLastHP =
            currentHP

        return
    end

    ------------------------------------------------
    -- TYLKO REALNE OTRZYMANIE OBRAZEN
    ------------------------------------------------

    if currentHP < self.izzyLastHP then

        local oldSegments =
            self:getIzzySegmentsForHP(
                self.izzyLastHP,
                izzyUnit.maxHP
            )

        local newSegments =
            self:getIzzySegmentsForHP(
                currentHP,
                izzyUnit.maxHP
            )

        ------------------------------------------------
        -- Ostatni zywy segment po trafieniu pulsuje.
        ------------------------------------------------

        if newSegments > 0 then

            self.izzyLifePulseSegment =
                newSegments

            self.izzyLifePulseTimer =
                self.izzyLifePulseDuration
        else

            self.izzyLifePulseSegment =
                nil
        end

        ------------------------------------------------
        -- Kazdy utracony czerwony segment zostawia
        -- polprzezroczysta "rozmyta" kopie, ktora odlatuje.
        ------------------------------------------------

        if newSegments < oldSegments then

            local lostIndex = 0

            for segment =
                oldSegments,
                newSegments + 1,
                -1
            do

                lostIndex =
                    lostIndex + 1

                self:spawnIzzyLostLifeFX(
                    segment,
                    (lostIndex - 1) * 0.045
                )
            end
        end
    end

    self.izzyLastHP =
        currentHP
end


function StageHUD:drawIzzyLostLifeFX()

    if
        #self.izzyLostLifeFX == 0
    then
        return
    end

    for _, fx in ipairs(
        self.izzyLostLifeFX
    ) do

        local localTime =
            fx.timer -
            (fx.delay or 0)

        if localTime >= 0 then

            local p =
                math.min(
                    1,
                    localTime /
                    self.izzyLostLifeFXDuration
                )

            local ease =
                1 -
                (1 - p) *
                (1 - p)

            local x =
                fx.x +
                fx.drift *
                ease

            local y =
                fx.y +
                GAME_H *
                0.075 *
                ease

            local scaleValue =
                1.0 +
                0.75 *
                ease

            -- start przy ok. 50% opacity, potem zanika
            local alpha =
                128 *
                (1 - p)

            if asset.live_sq then

                pushStyle()

                ------------------------------------------------
                -- "BLUR" - kilka delikatnych kopii dookola,
                -- plus glowna polprzezroczysta kopia.
                ------------------------------------------------

                local haloAlpha =
                    alpha * 0.18

                tint(
                    255,
                    255,
                    255,
                    haloAlpha
                )

                local blurOffset = 6

                sprite(
                    asset.live_sq,
                    x - blurOffset,
                    y,
                    self.izzyLifeW * scaleValue,
                    self.izzyLifeH * scaleValue
                )

                sprite(
                    asset.live_sq,
                    x + blurOffset,
                    y,
                    self.izzyLifeW * scaleValue,
                    self.izzyLifeH * scaleValue
                )

                sprite(
                    asset.live_sq,
                    x,
                    y - blurOffset,
                    self.izzyLifeW * scaleValue,
                    self.izzyLifeH * scaleValue
                )

                sprite(
                    asset.live_sq,
                    x,
                    y + blurOffset,
                    self.izzyLifeW * scaleValue,
                    self.izzyLifeH * scaleValue
                )

                tint(
                    255,
                    255,
                    255,
                    alpha
                )

                sprite(
                    asset.live_sq,
                    x,
                    y,
                    self.izzyLifeW * scaleValue,
                    self.izzyLifeH * scaleValue
                )

                noTint()
                popStyle()
            end
        end
    end
end


function StageHUD:drawIzzyLife(izzyUnit)

    local living =
        self:getIzzyLivingSegments(
            izzyUnit
        )
    self._izzyLivingSeen = living

    local centerH =
        (self.izzyLifeTopH + self.izzyLifeBottomH) * 0.5

    local y =
        self:yFromTop(centerH)

    for i = 1, self.izzyLifeCount do

        local left =
            self.izzyLifeFirstLeft +
            (i - 1) *
            (self.izzyLifeW + self.izzyLifeGap)

        local x =
            left +
            self.izzyLifeW * 0.5

        local image = nil

        if i <= living then
            image = asset.live_sq
        else
            image = asset.nolive_sq
        end

        if image then

            local drawX = x
            local drawY = y
            local drawW = self.izzyLifeW
            local drawH = self.izzyLifeH

            ------------------------------------------------
            -- OSTATNI ZYWY CZERWONY SEGMENT PO TRAFIENIU
            -- lekko drga i pulsuje.
            ------------------------------------------------

            if
                i <= living
                and
                i ==
                self.izzyLifePulseSegment
                and
                self.izzyLifePulseTimer > 0
            then

                local pulseT =
                    self.izzyLifePulseTimer /
                    self.izzyLifePulseDuration

                local wave =
                    math.sin(
                        pulseT *
                        math.pi *
                        6
                    )

                local scaleValue =
                    1 +
                    self.izzyLifePulseScale *
                    math.abs(wave)

                drawX =
                    drawX +
                    wave *
                    self.izzyLifePulseKick

                drawW =
                    drawW *
                    scaleValue

                drawH =
                    drawH *
                    scaleValue
            end

            sprite(
                image,
                drawX,
                drawY,
                drawW,
                drawH
            )
        else
            pushStyle()
            noStroke()
            rectMode(CENTER)

            if i <= living then
                fill(225, 25, 25, 255)
            else
                fill(255, 255, 255, 255)
            end

            rect(
                x,
                y,
                self.izzyLifeW,
                self.izzyLifeH
            )

            popStyle()
        end
    end
end


function StageHUD:getIzzyLifeBarTarget()
    local totalW = (self.izzyLifeCount * self.izzyLifeW) + ((self.izzyLifeCount - 1) * self.izzyLifeGap)
    local centerX = self.izzyLifeFirstLeft + totalW * 0.5
    local centerH = (self.izzyLifeTopH + self.izzyLifeBottomH) * 0.5
    return centerX, self:yFromTop(centerH)
end

function StageHUD:animateIzzyHealGain(amount, sourceX, sourceY, label)
    local targetX, targetY = self:getIzzyLifeBarTarget()

    table.insert(self.izzyHealGainFX, {
        amount = amount or 0,
        label = label or ("+" .. tostring(amount or 0) .. " HP"),
        sourceX = sourceX or targetX,
        sourceY = sourceY or (GAME_H * 0.16),
        targetX = targetX,
        targetY = targetY,
        timer = 0,
        travel = self.izzyHealTravelDuration,
        hold = self.izzyHealHoldDuration
    })
end

-- V47: "+N HP" startuje czarny na karcie, lukiem leci do paska zycia,
-- rosnie 52 -> 120, w polowie lotu zmienia kolor na czerwony, biala obwodka;
-- trafia w pasek (pasek pulsuje) i znika.
function StageHUD:drawIzzyHealGains()
    if #self.izzyHealGainFX == 0 then
        return
    end

    pushStyle()
    font(self.fontName)
    textMode(CENTER)

    for _, item in ipairs(self.izzyHealGainFX) do
        local travel = item.travel or self.izzyHealTravelDuration
        local hold = item.hold or self.izzyHealHoldDuration
        local t = item.timer or 0
        local x, y, size, alpha, mix

        if t <= travel then
            local p = math.min(1, math.max(0, t / travel))
            local e = 1 - (1 - p) * (1 - p) * (1 - p)
            x = item.sourceX + (item.targetX - item.sourceX) * e
            y = item.sourceY + (item.targetY - item.sourceY) * e + math.sin(p * math.pi) * 120
            size = 52 + (120 - 52) * p
            alpha = 255
            mix = math.min(1, math.max(0, (p - 0.35) / 0.30))
        else
            local d = math.min(1, math.max(0, (t - travel) / hold))
            x = item.targetX
            y = item.targetY
            size = 120 * (1 + 0.15 * d)
            alpha = 255 * (1 - d)
            mix = 1
        end

        fontSize(size)
        local o = math.max(2, 3 * size / 120)
        fill(255, 255, 255, alpha)
        for _,off in ipairs({{-o,0},{o,0},{0,-o},{0,o},{-o,-o},{o,o},{-o,o},{o,-o}}) do
            text(item.label or "+HP", x + off[1], y + off[2])
        end
        fill(235 * mix, 25 * mix, 35 * mix, alpha)
        text(item.label or "+HP", x, y)
    end

    popStyle()
end

function StageHUD:drawIzzyHUD(izzyUnit)

    self:drawIzzyBackground()
    self:drawIzzyLabels()
    self:drawIzzyLife(izzyUnit)
    self:drawIzzyLostLifeFX()
    self:drawIzzyHealGains()
end


-- Wywoływane przez Gate:takeDamage().
-- Floating text powstaje TYLKO za przekroczenie pełnego progu 5%.
-- Przykłady:
-- 100 -> 97 : nic nie odlatuje
-- 100 -> 95 : -5%
-- 96  -> 94 : -5% (przekroczony próg 95)
-- 96  -> 84 : -5%, -5% (95 i 90)
function StageHUD:onGateDamaged(oldHP, newHP, maxHP)
    maxHP = math.max(1, maxHP or 1)
    oldHP = math.max(0, oldHP or 0)
    newHP = math.max(0, newHP or 0)

    if newHP >= oldHP then
        return
    end

    local oldExact = math.max(0, math.min(100, (oldHP / maxHP) * 100))
    local newExact = math.max(0, math.min(100, (newHP / maxHP) * 100))

    -- Każde realne trafienie powoduje krótkie drgnięcie/powiększenie procentu.
    self.damagePulseTimer = self.damagePulseDuration

    -- Liczymy progi 5%, które zostały przekroczone w dół.
    local firstThreshold = math.floor((oldExact - 0.0001) / 5) * 5

    for threshold = firstThreshold, 5, -5 do
        if oldExact > threshold and newExact <= threshold then
            local x, y = self:getPercentCenter()

            -- Kilka progów z jednego dużego ciosu lekko rozsuwa się w poziomie
            -- i czasie, żeby napisy nie leżały idealnie jeden na drugim.
            local index = #self.floatingTexts + 1
            local side = (index % 2 == 0) and 1 or -1

            table.insert(self.floatingTexts, {
                text = "-5%",
                x = x,
                y = y,
                timer = 0,
                delay = (index - 1) * 0.055,
                life = self.floatLife,
                driftDirection = side
            })
        end
    end
end

function StageHUD:update(dt)
    dt = dt or 0

    self:updateHeroDeadDeckFX(
        dt
    )

    self.wavePulseClock =
        (self.wavePulseClock or 0)
        +
        dt

    -- Zegar pulsu liczby fal startuje od zera, gdy zaczyna sie koncowka,
    -- dzieki temu pierwszy puls zawsze rusza plynnie od 100%.
    if isArenaFinalMiniWavesActive and isArenaFinalMiniWavesActive() then
        self.waveMaxPulseClock = (self.waveMaxPulseClock or 0) + dt
    else
        self.waveMaxPulseClock = nil
    end

    if
        self.waveTransitionTimer
        and
        self.waveTransitionTimer > 0
    then

        self.waveTransitionTimer =
            math.max(
                0,
                self.waveTransitionTimer - dt
            )

        if self.waveTransitionTimer <= 0 then

            self.waveDisplayedValue =
                self.waveIncomingValue
                or
                self.waveDisplayedValue

            self.waveOutgoingValue = nil
            self.waveIncomingValue = nil
        end
    end

    if self.damagePulseTimer > 0 then
        self.damagePulseTimer = math.max(0, self.damagePulseTimer - dt)
    end

    for i = #self.izzyHealGainFX, 1, -1 do
        local item = self.izzyHealGainFX[i]
        item.timer = (item.timer or 0) + dt
        if not item.hit and item.timer >= (item.travel or self.izzyHealTravelDuration) then
            item.hit = true
            if (self._izzyLivingSeen or 0) > 0 then
                self.izzyLifePulseSegment = self._izzyLivingSeen
                self.izzyLifePulseTimer = self.izzyLifePulseDuration
            end
        end

        if item.timer >= ((item.travel or self.izzyHealTravelDuration) + (item.hold or self.izzyHealHoldDuration)) then
            table.remove(self.izzyHealGainFX, i)
        end
    end

    for i = #self.floatingTexts, 1, -1 do
        local item = self.floatingTexts[i]
        item.timer = (item.timer or 0) + dt

        if item.timer >= ((item.delay or 0) + (item.life or self.floatLife)) then
            table.remove(self.floatingTexts, i)
        end
    end
end

function StageHUD:drawFloatingTexts()
    pushStyle()
    font(self.fontName)
    textMode(CENTER)

    for _, item in ipairs(self.floatingTexts) do
        local delay = item.delay or 0
        local timer = item.timer or 0

        if timer >= delay then
            local life = item.life or self.floatLife
            local progress = math.min(1, math.max(0, (timer - delay) / life))

            -- Ten sam charakter ruchu co CombatText "burst":
            -- szybki pop, ease-out do góry, lekki boczny drift i fade.
            local easeOut = 1 - (1 - progress) * (1 - progress)
            local rise = GAME_H * 0.072 * easeOut
            local drift = math.sin(progress * math.pi * 1.35) *
                          GAME_W * 0.003 * (item.driftDirection or 1)

            local popScale
            if progress < 0.12 then
                local p = progress / 0.12
                popScale = 0.72 + 0.63 * p
            else
                local p = (progress - 0.12) / 0.88
                popScale = 1.35 + 0.38 * p
            end

            local alpha = 255
            if progress > 0.42 then
                local fadeProgress = (progress - 0.42) / 0.58
                alpha = 255 * (1 - 0.85 * fadeProgress)
            end

            fill(255, 45, 45, alpha)
            fontSize(self.floatFontSize * popScale)
            text(item.text, item.x + drift, item.y + rise)
        end
    end

    popStyle()
end

function StageHUD:drawGateInfo(gate)
    self:drawGateBackground()
    self:drawGateLabelBox()

    local wave = LEVEL_1_WAVES and LEVEL_1_WAVES[levelWaveIndex or 0]
    local showingBolo = wave and wave.bossEncounter == true
    local hudTarget = gate
    if showingBolo then
        -- 100% before boss entry, actual boss HP after spawn, 0% on death.
        hudTarget = boloBossRef or {hp=50000,maxHP=50000}
    end
    local gatePercent = 100
    if hudTarget and hudTarget.maxHP and hudTarget.maxHP > 0 then
        gatePercent = math.floor(
            math.max(0, math.min(1, (hudTarget.hp or 0) / hudTarget.maxHP)) * 100 + 0.5
        )
    end

    local labelCenterX = (self.labelLeft + self.labelRight) * 0.5
    local labelCenterH = (self.labelTopH + self.labelBottomH) * 0.5
    local labelCenterY = self:yFromTop(labelCenterH)
    local percentCenterX, percentCenterY = self:getPercentCenter()

    pushStyle()
    font(self.fontName)
    textMode(CENTER)

    -- GATE
    fill(0, 0, 0, 255)
    fontSize(self.gateFontSize)
    text(showingBolo and "BOLO" or L("gate"), labelCenterX, labelCenterY)

    -- PROCENT: ZAWSZE BIAŁY. Tylko krótkie powiększenie/drgnięcie po trafieniu.
    local percentText = tostring(gatePercent) .. "%"
    local fittedFontSize = self:getPercentFontSize(percentText)

    local pulse = 0
    local kickY = 0
    if self.damagePulseTimer > 0 then
        local t = 1 - (self.damagePulseTimer / self.damagePulseDuration)
        -- Wyraźny POP: szybko rośnie, potem wraca do 100%.
        pulse = math.sin(t * math.pi)
        kickY = math.sin(t * math.pi * 2) * self.damagePulseKickY * (1 - t)
    end

    fill(255, 255, 255, 255)
    fontSize(fittedFontSize * (1 + self.damagePulseScale * pulse))
    text(percentText, percentCenterX, percentCenterY + kickY)

    popStyle()

    self:drawFloatingTexts()
end

function StageHUD:getWaveCurrentPosition()
    -- Stara absolutna pozycja cyfry WAVE.
    return 1993.5, self:yFromTop(444.8)
end

function StageHUD:getWaveMaxPosition()
    -- Stara absolutna pozycja cyfry MAX WAVE.
    return 2160.4, self:yFromTop(444.8)
end

function StageHUD:getWaveTargetValue(
    waveIndex,
    waveCount
)

    waveCount =
        waveCount
        or
        10

    ------------------------------------------------
    -- Przed startem pierwszej fali pokazujemy 01.
    ------------------------------------------------

    local value =
        math.max(
            1,
            math.floor(
                waveIndex
                or
                0
            )
        )

    value =
        math.min(
            waveCount,
            value
        )

    ------------------------------------------------
    -- Po zakonczeniu ostatniej fali licznik przechodzi na 00.
    -- W aktualnym Main gateAssaultStarted ustawia sie dopiero,
    -- gdy fala 10 zostala zakonczona i nie ma juz enemy.
    ------------------------------------------------

    -- Po ostatniej fali licznik zostaje na ostatniej fali
    -- (miga czerwono/czarno w drawWaveInfo), nie przechodzi na 00.

    return value
end


function StageHUD:startWaveTransition(
    newValue
)

    if
        self.waveDisplayedValue
        ==
        newValue
    then
        return
    end

    self.waveOutgoingValue =
        self.waveDisplayedValue

    self.waveIncomingValue =
        newValue

    self.waveTransitionTimer =
        self.waveTransitionDuration
end


function StageHUD:drawWaveBoard()
    local centerX = (self.waveBoardLeft + self.waveBoardRight) * 0.5

    self:drawUniversalBoard(
        centerX,
        self.universalBoardCenterH,
        self:getBoardTitle("WAVE", "FALA")
    )
end

function StageHUD:drawWaveNumber(
    value,
    x,
    y,
    scaleValue,
    alphaValue,
    redValue,
    greenValue,
    blueValue
)

    pushStyle()

    font(
        self.fontName
    )

    textMode(CENTER)

    fill(
        redValue,
        greenValue,
        blueValue,
        alphaValue
    )

    fontSize(
        self.waveFontSize *
        scaleValue
    )

    text(
        string.format(
            "%02d",
            math.max(
                0,
                math.floor(
                    value
                    or
                    0
                )
            )
        ),
        x,
        y
    )

    popStyle()
end


function StageHUD:drawWaveInfo(
    waveIndex,
    waveCount
)

    waveCount =
        waveCount
        or
        10

    self:drawWaveBoard()

    local currentX, currentY =
        self:getWaveCurrentPosition()

    local maxX, maxY =
        self:getWaveMaxPosition()

    local targetValue =
        self:getWaveTargetValue(
            waveIndex,
            waveCount
        )

    ------------------------------------------------
    -- Pierwsza klatka: ustawiamy licznik bez animacji.
    ------------------------------------------------

    if self.waveDisplayedValue == nil then

        self.waveDisplayedValue =
            targetValue
    end

    ------------------------------------------------
    -- Zmiana np. 01 -> 02 lub 10 -> 00.
    ------------------------------------------------

    if
        self.waveIncomingValue == nil
        and
        targetValue
        ~=
        self.waveDisplayedValue
    then

        self:startWaveTransition(
            targetValue
        )
    end

    ------------------------------------------------
    -- MAX WAVES: stale czarne 10.
    ------------------------------------------------

    local maxScale = 1.0
    if self.waveMaxPulseClock then
        local phase = self.waveMaxPulseClock / self.waveMaxPulsePeriod
        maxScale = 1.0 + self.waveMaxPulseAmount
            * (0.5 - 0.5 * math.cos(phase * math.pi * 2))
    end

    self:drawWaveNumber(
        waveCount,
        maxX,
        maxY,
        maxScale,
        255,
        0,
        0,
        0
    )

    ------------------------------------------------
    -- TRANSITION:
    -- stara fala mocno rosnie, odfruwa do gory i zanika.
    -- nowa wchodzi fade'em + lekkim popem.
    ------------------------------------------------

    if
        self.waveTransitionTimer
        and
        self.waveTransitionTimer > 0
        and
        self.waveOutgoingValue ~= nil
    then

        local p =
            1 -
            (
                self.waveTransitionTimer /
                self.waveTransitionDuration
            )

        p =
            math.max(
                0,
                math.min(
                    1,
                    p
                )
            )

        local easeOut =
            1 -
            (1 - p) *
            (1 - p)

        -- OUTGOING
        local outgoingScale =
            1.0 +
            1.45 *
            easeOut

        local outgoingY =
            currentY +
            GAME_H *
            0.075 *
            easeOut

        local outgoingAlpha =
            255 *
            (
                1 -
                easeOut
            )

        self:drawWaveNumber(
            self.waveOutgoingValue,
            currentX,
            outgoingY,
            outgoingScale,
            outgoingAlpha,
            235,
            35,
            35
        )

        -- INCOMING
        local incomingP =
            math.max(
                0,
                math.min(
                    1,
                    (p - 0.22) /
                    0.78
                )
            )

        local incomingScale =
            0.76 +
            0.24 *
            incomingP

        local incomingAlpha =
            255 *
            incomingP

        self:drawWaveNumber(
            self.waveIncomingValue
            or
            targetValue,
            currentX,
            currentY,
            incomingScale,
            incomingAlpha,
            235,
            35,
            35
        )

        return
    end

    ------------------------------------------------
    -- NORMALNY CURRENT WAVE.
    -- Fala 10 subtelnie pulsuje przez caly czas,
    -- dopoki nie zostanie zakonczona.
    ------------------------------------------------

    local scaleValue = 1.0

    -- Koniec areny (szturm na brame): ostatnia fala miga czerwono/czarno,
    -- mocno pulsuje i drga.
    if
        self.waveDisplayedValue == waveCount
        and
        gateAssaultStarted == true
    then
        local t = ElapsedTime or 0
        local red = math.floor(t * 4) % 2 == 0
        local s = 1.0 + 0.20 * (0.5 + 0.5 * math.sin(t * 14))
        self:drawWaveNumber(
            self.waveDisplayedValue,
            currentX + math.sin(t * 53) * 6,
            currentY + math.cos(t * 47) * 5,
            s,
            255,
            red and 235 or 0,
            red and 35 or 0,
            red and 35 or 0
        )
        return
    end

    if
        self.waveDisplayedValue == waveCount
        and
        gateAssaultStarted ~= true
    then

        scaleValue =
            1.0 +
            self.waveFinalPulseAmount *
            (
                0.5 +
                0.5 *
                math.sin(
                    self.wavePulseClock *
                    self.waveFinalPulseSpeed
                )
            )
    end

    self:drawWaveNumber(
        self.waveDisplayedValue,
        currentX,
        currentY,
        scaleValue,
        255,
        235,
        35,
        35
    )
end


function StageHUD:draw(gate, waveIndex, waveCount, deckManager)
    local dt = DeltaTime or 0

    self:update(dt)
    self:updateIzzyDamageFeedback(izzy, dt)

    self:drawTopBarBackground()

    self:drawIzzyHUD(izzy)
    self:drawDeckLabel()
    self:drawGateInfo(gate)

    self:drawCardsBoard(deckManager)
    self:drawHeroDeadDeckFX()
    self:drawWaveInfo(waveIndex, waveCount)
end
