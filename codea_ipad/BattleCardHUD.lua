-- BattleCardHUD.lua | 2026-12-21
-- Hooligan Numer Jeden by Tomasz Ortyl
-- CODEA FIX | pasek klasy na kartach: rectMode(CORNER) przed paskiem (nowa Codea po textMode(CENTER) rysowala go od srodka -> przesuniety w lewo i w dol)
-- PIE FIX 2 | tort odliczania rysowany liniami (pierscienie lukow); bez mesh() i setContext, ktore w Codea nie dzialaly
-- V47 | bez litery R przy FREE +3; bez starego komunikatu BUILD; napis efektu z biala obwodka
-- V45 | tort odliczania 20% mniejszy (kolko 86) i polprzezroczysty (tort 170, tlo 120, obwodka 140)
-- V44 | odliczanie na kartach jako cytrynowy tort (stoper) w czarnym kolku z biala obwodka, 62% wysokosci karty; bez liczb
-- V42 | liczby odliczania na kartach (HERO, BUILD, FREE, GOLD, karta aktywna) czerwone 235,25,35 z czarna obwodka
-- HAND DIM 158 | nieaktywne karty w rece 158/255 (bylo 210, -25%); blokada + brak respektu = jedna nakladka
-- ANDROID V20 | FREE / ARENA o 20% mniejsze (35 / 40), bez obrysu
-- ANDROID PLAIN CARDS | gladkie tla kart (HERO kremowe, TACTICAL czerwone, BUILD bez kratki, zlota 242,184,48). V16: bez nazwy klasy na kartach HERO, dobrany rozmiar napisow zapamietany. V19: wiekszy prosty napis FREE / TA ARENA, prosty rewers bez ramy, L-ek i obwodek. iPad bez zmian
-- SPEED COLOR | card play caption and card hop color for SPEED: light blue (90,200,255) instead of black
-- CARD PLAY CAPTION | one big label (e.g. "DAMAGE +5", "HP X2", "RESPECT -1") at the card drop point, mid-screen height, 120 px like NOT ENOUGH RESPECT +20%, grows while fading (1.65 s), stat colors, thin black outline; small labels over hand cards removed (hop stays)
-- CARD UPGRADE LABELS | +30% size, white outline, labels fly to the screen center and finish fading there
-- CARD UPGRADE FX | BUILD / blue arena / gold arena cards: all affected hand HERO cards hop at once with a sweep, label in the APTECZKA bonusBurst style colored by stat (DMG red, HP green, RESPECT blue, SPEED black, SUPPORT purple, BLEED red); sparks removed
-- FREE PULSE | blue FREE cards in hand (after the 3 s lock): same glow + sweep as gold, in light blue
-- LOCK DIM | 3 s draw lock overlay 210/255 (was 125), same as inactive cards
-- GOLD PULSE | gold cards in hand (after the 3 s lock): pulsing pixel gold glow behind the card + faster, stronger golden light sweep every 2 s
-- BUILD EXIT | a played BUILD card leaves like a tactical card: zoom, spin and fly off the left edge (instead of the discard arc)
-- BUILD PULSE | playable BUILD cards in hand breathe (+3.5% every 2.5 s) and get a pixel light sweep every 3.2 s; only when affordable and not locked
-- TACTICAL DRAG | tactical cards are dragged like hand cards (tap = shake only); drop anywhere activates: instant cards grow, spin and fly off the left edge, timed cards fly from the drop point to the countdown column; a rejected card glides back to its slot
-- CARD EDGE FIX | procedural card backgrounds: base rect inset 2 px (hero/tactical/free/gold-blue/build) - no white jagged fringe on rotated cards in Codea modern
-- HAND DIM | inactive hand cards dimmed 210/255 (was 127)
-- OVERKILL + IZZY FREE V1 | OVR gold + HP FREE cards
-- HERO-ONLY RECYCLE V1 | BLUE expires in place; recycle counter is HERO only
-- TEAM SELECT CAROUSEL V1 | tactical slots come from player selection; old backs removed
-- TACTICAL HUD V2 | centered between RESPECT/CARDS + continuous subtle motion
-- TOP TACTICAL TEST | WALL / SPARTAN / BLOODY STREET
-- BATTLE CARD HUD - 6 HERO + 1 TEAM
-- SASHA TEAM CARD TEST: koszt 5 RESPECT + 25 s cooldown + aktywacja obrony.

BattleCardHUD = class()

BattleCardHUD.CARD_W = 260
BattleCardHUD.CARD_H = 372

BattleCardHUD.SLOT_X = {
    656.5, 864.3, 1072.2, 1280.0, 1487.8, 1695.7, 1903.5
}

-- H od gory ekranu.
BattleCardHUD.SLOT_H = 1328.6

function BattleCardHUD:init(deckManager, respectHUD, onHeroActivate, onTeamActivate, onBlueActivate)
    self.deckManager = deckManager
    self.respectHUD = respectHUD
    self.onHeroActivate = onHeroActivate
    self.onTeamActivate = onTeamActivate
    self.onBlueActivate = onBlueActivate

    -- TEAM cooldown is owned by the HUD in this build.
    -- Start ready; after a successful TEAM activation it counts down from 25 s.
    self.teamCooldownDuration = 25.0
    self.teamCooldownRemaining = 0.0

    self.fontName = "VCROSDMono"
    self.holdDelay = 0.45
    self.holdMoveTolerance = 30

    self.touchSlot = nil
    self.touchTimer = 0
    self.touchHoldActive = false
    self.touchStartX = 0
    self.touchStartY = 0

    ------------------------------------------------
    -- REGULARNY WACHLARZ REKI
    -- Srodek najwyzej, skrajne nizej i obrocone na zewnatrz.
    ------------------------------------------------
    self.slotAngles = {
        -9, -6, -3, 0, 3, 6, 9
    }

    self.fanYOffset = {
        -52, -30, -12, 0, -12, -30, -52
    }

    ------------------------------------------------
    -- TOUCH / HOLD / DRAG
    ------------------------------------------------
    self.dragThreshold = 34
    self.playReleaseLift = 135
    self.dragLiftVisual = 18
    self.dragScale = 1.06
    self.dragReturnDuration = 0.18

    self.dragActive = false
    self.dragX = 0
    self.dragY = 0
    self.dragSlot = nil
    self.dragReturn = nil

    ------------------------------------------------
    -- ZYWA / SORTOWALNA REKA
    -- Kazda karta ma swoja aktualna pozycje i cel.
    -- Slot jest tylko kolejnoscia logiczna, nie sztywnym hitboxem.
    ------------------------------------------------
    self.handVisuals = {}
    self.handVisualFollow = 14.0
    self.handReorderLiftLimit = 92
    self.handReorderDeadZone = 18

    -- COMPACT HAND + IDLE MOTION
    -- Gdy fizycznie brakuje kart, zajete karty sa centrowane bez luk.
    -- Logiczne indeksy slotow pozostaja bez zmian.
    self.handIdleTime = 0
    self.handIdleMoveX = 1.8
    self.handIdleMoveY = 4.0
    self.handIdleAngle = 0.55
    self.handIdleSpeed = 1.35

    -- STAGE CLEAR: karty uciekaja w dol od prawej do lewej.
    self.stageEndExit = nil
    self.stageEndExitStagger = 0.085
    self.stageEndExitDuration = 0.42
    self.stageEndExitDrop = 520
    self.stageEndExitDriftX = 26

    -- ODDAJ 3 KARTY: zywy, pauzowany modal wymiany 1-3 kart.
    self.dropCardsRemaining = 0
    self.discardModalActive = false
    self.discardModalPhase = nil -- "opening" / "choosing" / "confirming" / "resume_delay"
    self.discardModalFade = 0
    self.discardModalFadeDuration = 0.30
    self.discardModalMax = 3
    self.discardModalCardScale = 1.50
    self.discardModalDimAlpha = 150
    self.discardSelected = {}
    self.discardModalDrag = nil
    self.discardModalConfirmTimer = 0
    self.discardModalConfirmDuration = 0.46
    self.discardModalResumeDelay = 1.00
    self.discardExchangeStagger = 0.30
    self.discardModalResumeTimer = 0
    self.discardModalSelectY = GAME_H * 0.56 - 90
    self.discardModalSpacing = 430
    self.discardModalDropThresholdY = GAME_H * 0.38
    -- MODAL WYMIANY: panel wg makiety 2560x1440.
    -- Wspolrzedne z Affinity maja Y liczony od gory,
    -- dlatego w Codea przeliczamy je na Y od dolu.
    self.discardModalPanelW = 1856.2
    self.discardModalPanelH = 1138.1
    self.discardModalPanelX = 1194.0
    self.discardModalPanelY = GAME_H - 748.8
    self.discardModalPanelAlpha = 0.75 * 255
    self.discardModalPanelRadius = 0

    -- Napis u gory.
    self.discardModalTitleX = 1194.0
    self.discardModalTitleY = GAME_H - 348.0
    self.discardModalTitleFontSize = 100

    -- Asset ok_button.png, ORYGINALNY rozmiar.
    self.discardModalOKX = 2138.2
    self.discardModalOKY = GAME_H - 748.6

    -- Feedback, gdy gracz naciska OK bez wybrania choc jednej karty.
    self.discardModalWarningTimer = 0
    self.discardModalOKShakeTimer = 0

    self.previewScale = 1.55
    self.previewY = 430
    self.previewRiseDuration = 0.24
    self.previewReturnDelay = 1.00
    self.previewReturnDuration = 0.28
    self.preview = nil

    ------------------------------------------------
    -- HAND HUD ANIMATIONS
    --
    -- Zagrana karta leci w lewo, pozostale przesuwaja
    -- sie plynnie o slot, a nowa karta wchodzi z prawej.
    ------------------------------------------------
    self.handTransition = nil
    self.handTransitionDuration = 0.34
    self.discardFlightDuration = 0.48
    self.discardTargetX = -self.CARD_W * 0.42
    self.discardArcHeight = GAME_H * 0.155
    self.discardEndLift = GAME_H * 0.030

    self.incomingStartX = GAME_W + self.CARD_W * 0.85
    self.incomingArcHeight = GAME_H * 0.040

    -- Koniec timera PENDING:
    -- zuzyta ACTION karta odlatuje w lewo poza plansze i znika.
    -- Nie zasila juz starego BLUE recycle / licznika zuzytych kart.
    self.pendingExpireDuration = 0.46
    self.pendingExpireScale = 1.08
    self.pendingRecycleTargetX = -260
    self.pendingRecycleTargetYTop = 620
    self.pendingRecycleArc = GAME_H * 0.028
    self.pendingRecycleTilt = -10

    ------------------------------------------------
    -- NIEBIESKI LICZNIK KART DO ODZYSKANIA
    -- Przy kazdej zmianie wartosci robi wyrazny "POP":
    -- szybkie powiekszenie + powrot do normalnego rozmiaru.
    ------------------------------------------------
    self.cardsUsedPulseTimer = 0
    self.cardsUsedPulseDuration = 0.34
    self.cardsUsedPulseScale = 0.28

    ------------------------------------------------
    -- LIVE HERO DAMAGE NA KARTACH
    -- Trwale upgrady klasy zmieniaja liczbe DMG na zywo.
    -- Przy zmianie sama cyfra robi krotki POP/puls.
    ------------------------------------------------
    self.heroDamageDisplayCache = {}
    self.heroDamagePulseTimers = {}
    self.heroDamagePulseDuration = 0.46
    self.heroDamagePulseScale = 0.24

    -- Delikatne "NIE MOZESZ" dla zablokowanej karty.
    self.cardShakes = {}
    self.cardShakeDuration = 0.30
    self.cardShakeAmplitude = 10

    ------------------------------------------------
    -- PENDING CARDS
    -- Logiczne 3 sloty; wizualnie wszystkie karty sa ulozone
    -- pionowo przy lewej krawedzi areny.
    ------------------------------------------------
    self.pendingCardW = 198.2
    self.pendingCardH = 283.5
    self.pendingFlightDuration = 0.55
    self.pendingPulseTime = 0

    -- Y podane przez Tomka sa od gory planszy 2560x1440.
    self.pendingSlots = {
        { x = 816.1,  yTop = 431.1, angle =  5.8, card = nil, flight = nil },
        { x = 1015.6, yTop = 421.8, angle =  0.0, card = nil, flight = nil },
        { x = 1215.1, yTop = 432.8, angle = -5.8, card = nil, flight = nil }
    }

    ------------------------------------------------
    -- TACTICAL | 3 STALE SLOTY NAD REKA
    -- TEST: SPARTAN / GO HERO / STUN.
    -- Karty sa poza deckiem, kosztuja 0 i znikaja po uzyciu.
    ------------------------------------------------
    self.tacticalPulseTime = 0
    self.tacticalPulsePeriod = 5.5
    self.tacticalCardW = self.pendingCardW
    self.tacticalCardH = self.pendingCardH
    -- TACTICAL DRAG: wyjscie karty natychmiastowej (powiekszenie + obrot + odlot w lewo).
    self.tacticalExitFx = {}
    self.tacticalExitDuration = 0.80
    self.tacticalExitGrowTime = 0.16
    self.tacticalExitGrowScale = 1.55
    self.tacticalExitSpin = 540
    self.tacticalDragScale = 1.08
    self.tacticalReturnDuration = 0.18
    self.tacticalSlots = {
        { x = 843.1, yTop = 431.1, angle =  5.8, id = "tactical_wall",          used = false, motionPhase = 0.2 },
        { x = 1061.1, yTop = 421.8, angle =  0.0, id = "tactical_spartan",       used = false, motionPhase = 2.3 },
        { x = 1279.1, yTop = 432.8, angle = -5.8, id = "tactical_bloody_street", used = false, motionPhase = 4.4 }
    }

    -- FREE RESPECT: szybki ekranowy burst ikony R.
    self.freeRespectBurst = nil

    ------------------------------------------------
    -- COMBAT RESPECT DROP +3
    -- Oddzielny od fizycznej karty FREE +3 RESPECT.
    ------------------------------------------------
    self.combatRespectDrop = nil
    self.combatCooldownDrop = nil
    self.cooldownHitParticles = {}

    self._layoutHandSize = nil
    self:ensureHandLayout()
end

function BattleCardHUD:setTacticalCards(cardIds)

    ------------------------------------------------
    -- TACTICAL sa wybierane przez gracza: 0-3 sztuki.
    -- Brak wybranej karty = pusty slot. Bez testowych fallbackow.
    ------------------------------------------------
    cardIds =
        cardIds
        or {}

    for i = 1,3 do

        local slot =
            self.tacticalSlots
            and self.tacticalSlots[i]
            or nil

        if slot then

            slot.id = cardIds[i]
            slot.used = (slot.id and saveManager and saveManager.isTacticalUsed and saveManager:isTacticalUsed(slot.id)) or false
        end
    end
end


function BattleCardHUD:startFreeRespectBurst()
    self.freeRespectBurst = {
        t = 0,
        growDuration = 0.22,
        holdDuration = 0.10,
        fadeDuration = 0.30,
        duration = 0.62
    }
end

function BattleCardHUD:updateFreeRespectBurst(dt)
    local fx = self.freeRespectBurst
    if not fx then return end

    fx.t = (fx.t or 0) + (dt or 0)
    if fx.t >= (fx.duration or 0.62) then
        self.freeRespectBurst = nil
    end
end

function BattleCardHUD:drawFreeRespectBurst()
    local fx = self.freeRespectBurst
    if not fx then return end

    local grow = fx.growDuration or 0.22
    local hold = fx.holdDuration or 0.10
    local fade = fx.fadeDuration or 0.30
    local t = fx.t or 0

    local scaleValue
    local alphaValue

    if t <= grow then
        local p = math.max(0, math.min(1, t / grow))
        local eased = 1 - (1-p)*(1-p)*(1-p)
        scaleValue = 0.60 + (3.35 - 0.60) * eased
        alphaValue = 255
    elseif t <= grow + hold then
        scaleValue = 3.35
        alphaValue = 255
    else
        local p = math.max(0, math.min(1, (t-grow-hold) / fade))
        scaleValue = 3.35 + 0.30 * p
        alphaValue = 255 * (1-p)
    end

    pushStyle()
    pushMatrix()
    resetMatrix()

    local c = color(20,70,235,alphaValue)
    self:drawFreeLetterIcon(
        "R",
        (GAME_W or 2560) * 0.5,
        (GAME_H or 1440) * 0.53,
        c,
        scaleValue
    )

    popMatrix()
    popStyle()
end


------------------------------------------------
-- COMBAT RESPECT DROP +3
------------------------------------------------

local function battleCardLerp(a,b,t)
    return a + (b-a) * t
end

local function battleCardClamp01(v)
    return math.max(0, math.min(1, v or 0))
end

function BattleCardHUD:getCombatRespectTarget()
    ------------------------------------------------
    -- COMBAT DROP TARGET = TABLICA RESPEKT W LEWYM HUD.
    --
    -- Nie uzywamy ogolnego hud.x/hud.y, bo RespectHUD nie
    -- wystawia stabilnego srodka tablicy. W ukladzie master
    -- 2560x1440 licznik RESPEKT siedzi ok. X=470 / Y=1022.
    -- Skalujemy to razem z GAME_W/GAME_H.
    ------------------------------------------------
    return
        (GAME_W or 2560) * (470.0 / 2560.0),
        (GAME_H or 1440) * (1022.0 / 1440.0)
end

function BattleCardHUD:startCombatRespectDrop(x, y, amount)
    -- Jeden aktywny drop naraz. To tylko efekt wizualny; nie dotyka decku.
    if self.combatRespectDrop then return false end

    self.combatRespectDrop = {
        phase = "card",
        t = 0,
        startX = x or (GAME_W or 2560) * 0.65,
        startY = y or (GAME_H or 1440) * 0.50,
        amount = amount or 3,
        duration = 1.00,
        swayPhase = math.random() * math.pi * 2,
        collected = false
    }

    return true
end

function BattleCardHUD:startCombatCooldownDrop(x, y)
    -- Osobny efekt wizualny; nie dotyka decku, galerii ani puli FREE.
    -- Najpierw schodzi do prawej strony reki, potem przelatuje po calej
    -- rece w lewo jako mala obracajaca sie karta ze zlotym pixel trail.
    if self.combatCooldownDrop then return false end

    self.combatCooldownDrop = {
        t = 0,
        startX = x or (GAME_W or 2560) * 0.65,
        startY = y or (GAME_H or 1440) * 0.50,
        duration = 1.05,
        approachPart = 0.32,
        sweepStarted = false,
        hiddenApplied = false,
        hitSlots = {},
        halvedHeroIds = {},
        collected = false
    }

    return true
end

function BattleCardHUD:getCooldownSweepEndpoints()
    local hand = self.deckManager and self.deckManager:getHand() or {}
    local occupied = self:getOccupiedHandLayout(hand)

    local leftX = 1280 - 620
    local rightX = 1280 + 620
    local y = self:getSlotY() + self.CARD_H * 0.18

    if #occupied > 0 then
        local firstSlot = occupied[1]
        local lastSlot = occupied[#occupied]
        local lx, ly = self:getCompactPose(firstSlot, hand)
        local rx, ry = self:getCompactPose(lastSlot, hand)

        leftX = (lx or leftX) - self.CARD_W * 0.28
        rightX = (rx or rightX) + self.CARD_W * 0.28
        y = ((ly or y) + (ry or y)) * 0.5 + self.CARD_H * 0.18
    end

    return leftX, rightX, y
end

function BattleCardHUD:spawnCooldownHitPixels(x, y)
    self.cooldownHitParticles = self.cooldownHitParticles or {}

    for i = 1, 14 do
        local angle = math.random() * math.pi * 2
        local speed = 55 + math.random() * 95
        table.insert(
            self.cooldownHitParticles,
            {
                x = x + math.random(-22,22),
                y = y + math.random(-18,18),
                vx = math.cos(angle) * speed,
                vy = math.sin(angle) * speed + 28,
                life = 0.28 + math.random() * 0.18,
                maxLife = 0.46,
                size = math.random(14,28)
            }
        )
    end
end

function BattleCardHUD:updateCooldownHitPixels(dt)
    local list = self.cooldownHitParticles or {}
    for i = #list, 1, -1 do
        local p = list[i]
        p.life = (p.life or 0) - (dt or 0)
        if p.life <= 0 then
            table.remove(list, i)
        else
            p.x = (p.x or 0) + (p.vx or 0) * (dt or 0)
            p.y = (p.y or 0) + (p.vy or 0) * (dt or 0)
            p.vy = (p.vy or 0) - 85 * (dt or 0)
        end
    end
end

function BattleCardHUD:drawCooldownHitPixels()
    local list = self.cooldownHitParticles or {}
    if #list == 0 then return end

    pushStyle()
    noStroke()
    rectMode(CENTER)

    for _, p in ipairs(list) do
        local life = math.max(0, math.min(1, (p.life or 0) / (p.maxLife or 0.46)))
        local size = (p.size or 20) * (0.55 + 0.45 * life)
        fill(255, 199, 36, 220 * life)
        rect(p.x or 0, p.y or 0, size, size)
        if size > 18 then
            fill(255, 239, 126, 150 * life)
            rect((p.x or 0)+size*0.23, (p.y or 0)+size*0.20, size*0.34, size*0.34)
        end
    end

    popStyle()
end

function BattleCardHUD:updateCombatCooldownDrop(dt)
    local fx = self.combatCooldownDrop
    if not fx then return end

    fx.t = (fx.t or 0) + (dt or 0)

    local duration = fx.duration or 1.05
    local p = battleCardClamp01((fx.t or 0) / duration)
    local approachPart = fx.approachPart or 0.32

    if p >= approachPart then
        local hand = self.deckManager and self.deckManager:getHand() or {}
        local occupied = self:getOccupiedHandLayout(hand)
        local leftX, rightX = self:getCooldownSweepEndpoints()
        local q = battleCardClamp01((p - approachPart) / (1 - approachPart))
        local e = q*q*(3-2*q)
        local sweepX = battleCardLerp(rightX, leftX, e)

        if not fx.hiddenApplied then
            fx.hiddenApplied = true
            local visibleHeroIds = {}
            for _, slot in ipairs(occupied or {}) do
                local card = self.deckManager and self.deckManager:getHandCard(slot) or nil
                if card and card.kind == "hero" and card.id then
                    visibleHeroIds[card.id] = true
                end
            end
            -- Zaznaczamy rowniez niewidoczne typy jako juz obsluzone,
            -- zeby koncowy bezpiecznik nie podzielil ich drugi raz.
            for heroId, remaining in pairs(heroCooldownRemaining or {}) do
                if
                    (remaining or 0) > 0
                    and visibleHeroIds[heroId] ~= true
                then
                    fx.halvedHeroIds[heroId] = true
                end
            end

            if applyCombatCooldownHalfToAll then
                applyCombatCooldownHalfToAll(visibleHeroIds)
            end
        end

        for _, slot in ipairs(occupied or {}) do
            if not fx.hitSlots[slot] then
                local card = self.deckManager and self.deckManager:getHandCard(slot) or nil
                if card and card.kind == "hero" then
                    local cx, cy = self:getCompactPose(slot, hand)
                    cx = cx or self:getSlotX(slot)
                    cy = cy or self:getFanY(slot)

                    if sweepX <= cx + self.CARD_W * 0.08 then
                        fx.hitSlots[slot] = true
                        self:startCardShake(slot)
                        self:spawnCooldownHitPixels(cx, cy + self.CARD_H * 0.08)

                        if card.id and not fx.halvedHeroIds[card.id] then
                            fx.halvedHeroIds[card.id] = true
                            if applyCombatCooldownHalf then
                                applyCombatCooldownHalf(card.id)
                            end
                        end
                    end
                end
            end
        end
    end

    if fx.t >= duration then
        -- Bezpiecznik: jezeli przez nietypowy layout cos nie dostalo efektu,
        -- na koncu dopinamy pozostale cooldowny tylko raz.
        local excluded = fx.halvedHeroIds or {}
        if applyCombatCooldownHalfToAll then
            applyCombatCooldownHalfToAll(excluded)
        end
        self.combatCooldownDrop = nil
    end
end

function BattleCardHUD:updateCombatRespectDrop(dt)
    local fx = self.combatRespectDrop
    if not fx then return end

    fx.t = (fx.t or 0) + (dt or 0)

    if fx.t >= (fx.duration or 1.00) then
        if not fx.collected then
            fx.collected = true
            local tx, ty = self:getCombatRespectTarget()
            if collectCombatRespectDrop then
                -- Dodanie RESPECT uruchamia istniejacy zolty animateGain w RespectHUD.
                collectCombatRespectDrop(fx.amount or 3, tx, ty)
            else
                respect = math.min(
                    respectMax or 15,
                    (respect or 0) + (fx.amount or 3)
                )
            end
        end
        self.combatRespectDrop = nil
    end
end

function BattleCardHUD:drawCombatRespectVisualCard(amount, x, y, scaleValue, angleValue, alphaValue)
    amount = tonumber(amount) or 3

    if amount ~= 1 then
        self:drawCardAt(
            {kind="blue", id="free_respect_3"},
            x, y, scaleValue, angleValue, alphaValue
        )
        return
    end

    -- +1 RESPECT jest TYLKO wizualizacja dropu bojowego.
    -- Nie tworzymy free_respect_1 w BlueCardTestData, decku ani galerii.
    local baseDef =
        BlueCardTestData
        and BlueCardTestData.cards
        and BlueCardTestData.cards["free_respect_3"]
        or nil

    if not baseDef then
        -- Awaryjnie zachowaj pelny design +3, jesli definicja nie jest dostepna.
        self:drawCardAt(
            {kind="blue", id="free_respect_3"},
            x, y, scaleValue, angleValue, alphaValue
        )
        return
    end

    local visualDef = {}
    for k,v in pairs(baseDef) do visualDef[k] = v end

    local function copyLanguage(src)
        if type(src) ~= "table" then return src end
        local dst = {}
        for k,v in pairs(src) do
            if k == "lines" and type(v) == "table" then
                local lines = {}
                for i,line in ipairs(v) do
                    local s = tostring(line or "")
                    s = s:gsub("%+3", "+1")
                    lines[i] = s
                end
                dst[k] = lines
            else
                dst[k] = v
            end
        end
        return dst
    end

    visualDef.PL = copyLanguage(baseDef.PL)
    visualDef.EN = copyLanguage(baseDef.EN)

    pushMatrix()
    translate(x,y)
    rotate(angleValue or 0)
    scale(scaleValue or 1.0)
    translate(-self.CARD_W*0.5,-self.CARD_H*0.5)

    pushStyle()
    local a = alphaValue or 255
    if a < 255 then tint(255,255,255,a) end
    self:drawFreeCardFace(visualDef,"combat_respect_plus_1_visual_only")
    noTint()
    popStyle()
    popMatrix()
end

function BattleCardHUD:drawCombatCooldownVisualCard(x, y, scaleValue, angleValue, alphaValue)
    local baseDef =
        BlueCardTestData
        and BlueCardTestData.cards
        and BlueCardTestData.cards["free_respect_3"]
        or nil

    if not baseDef then
        self:drawCardAt(
            {kind="blue", id="free_respect_3"},
            x, y, scaleValue, angleValue, alphaValue
        )
        return
    end

    local visualDef = {}
    for k,v in pairs(baseDef) do visualDef[k] = v end

    -- Ten drop ma tylko wyglad FREE. Nie istnieje jako karta w danych/decku.
    visualDef.freeIcon = "C"
    visualDef.freeRespectCard = nil
    visualDef.respectGainGross = nil
    visualDef.PL = {title="", lines={"COOLDOWN", "/2"}}
    visualDef.EN = {title="", lines={"COOLDOWN", "/2"}}

    pushMatrix()
    translate(x,y)
    rotate(angleValue or 0)
    scale(scaleValue or 1.0)
    translate(-self.CARD_W*0.5,-self.CARD_H*0.5)

    pushStyle()
    local a = alphaValue or 255
    if a < 255 then tint(255,255,255,a) end
    self:drawFreeCardFace(visualDef,"combat_cooldown_half_visual_only")
    noTint()
    popStyle()
    popMatrix()
end

function BattleCardHUD:drawCombatCooldownDrop()
    local fx = self.combatCooldownDrop
    if not fx then return end

    local duration = fx.duration or 1.05
    local p = battleCardClamp01((fx.t or 0) / duration)
    local approachPart = fx.approachPart or 0.32
    local leftX, rightX, handY = self:getCooldownSweepEndpoints()

    local x, y, cardScale, angle
    local sweepProgress = 0

    if p < approachPart then
        ------------------------------------------------
        -- ETAP 1: od miejsca dropu do prawego konca reki.
        -- Lekki luk w dol, bez lotu do HUD-u.
        ------------------------------------------------
        local q = battleCardClamp01(p / approachPart)
        local e = q*q*(3-2*q)
        local sx = fx.startX or rightX
        local sy = fx.startY or handY
        local cx = math.max(sx, rightX) + (GAME_W or 2560) * 0.055
        local cy = handY + (GAME_H or 1440) * 0.12
        local inv = 1 - e

        x = inv*inv*sx + 2*inv*e*cx + e*e*rightX
        y = inv*inv*sy + 2*inv*e*cy + e*e*handY
        cardScale = battleCardLerp(0.36, 0.25, e)
        angle = e * 300
    else
        ------------------------------------------------
        -- ETAP 2: szybki sweep po calej rece PRAWO -> LEWO.
        ------------------------------------------------
        local q = battleCardClamp01((p - approachPart) / (1 - approachPart))
        local e = q*q*(3-2*q)
        sweepProgress = q
        x = battleCardLerp(rightX, leftX, e)
        y = handY + math.sin(q * math.pi * 2.0) * 7
        cardScale = battleCardLerp(0.25, 0.18, q)
        angle = 300 + q * 1080

        ------------------------------------------------
        -- ZLOTY PIXEL TRAIL.
        -- 30-40 px na masterze, gasnie za lecaca karta.
        ------------------------------------------------
        pushStyle()
        noStroke()
        rectMode(CENTER)

        local trailCount = 13
        for i = 1, trailCount do
            local lag = i * 0.028
            local tq = math.max(0, q - lag)
            local te = tq*tq*(3-2*tq)
            local px = battleCardLerp(rightX, leftX, te)
            local py = handY + math.sin(tq * math.pi * 2.0) * 7
            local life = 1 - (i / (trailCount + 1))
            local size = battleCardLerp(38, 24, i / trailCount)
            local jitterY = ((i % 3) - 1) * 7

            fill(255, 199, 36, 205 * life)
            rect(px, py + jitterY, size, size)

            if i % 2 == 0 then
                fill(255, 238, 115, 145 * life)
                rect(px + 12, py - 10 - jitterY * 0.25, size * 0.46, size * 0.46)
            end
        end

        popStyle()
    end

    local alpha = 255
    if p > 0.90 then
        alpha = 255 * (1 - ((p - 0.90) / 0.10))
    end

    self:drawCombatCooldownVisualCard(
        x, y, cardScale, angle, math.max(0, alpha)
    )
end

function BattleCardHUD:drawCombatRespectDrop()
    local fx = self.combatRespectDrop
    if not fx then return end

    local p = battleCardClamp01((fx.t or 0) / (fx.duration or 1.00))
    local eased = p*p*(3-2*p)
    local tx, ty = self:getCombatRespectTarget()

    -- Karta leci bezposrednio po skosie do tablicy RESPEKT po lewej.
    -- Koniec trajektorii wypada dokladnie na liczniku, gdzie karta znika.
    local sway = math.sin((fx.swayPhase or 0) + p * math.pi * 3.0) * (10 * (1-p))
    local x = battleCardLerp(fx.startX or tx, tx, eased) + sway
    local y = battleCardLerp(fx.startY or ty, ty, eased)
    local angle = math.sin((fx.swayPhase or 0) + p * math.pi * 3.0) * (5 * (1-p))

    -- Do polowy karta rosnie, potem kurczy sie i znika dokladnie na RESPECT HUD.
    local scaleValue
    if p < 0.50 then
        local q = p / 0.50
        scaleValue = battleCardLerp(0.66, 0.94, q)
    else
        local q = (p - 0.50) / 0.50
        scaleValue = battleCardLerp(0.94, 0.08, q)
    end

    local alpha = 255
    if p > 0.72 then
        alpha = 255 * (1 - ((p - 0.72) / 0.28))
    end

    ------------------------------------------------
    -- JASNONIEBIESKI PIXEL TRAIL RESPECT.
    -- Delikatniejszy i krotszy od zlotej smugi CD /2.
    ------------------------------------------------
    pushStyle()
    noStroke()
    rectMode(CENTER)

    local trailCount = 9
    for i = 1, trailCount do
        local lagP = math.max(0, p - i * 0.035)
        local lagE = lagP*lagP*(3-2*lagP)
        local lagSway = math.sin((fx.swayPhase or 0) + lagP * math.pi * 3.0) * (10 * (1-lagP))
        local px = battleCardLerp(fx.startX or tx, tx, lagE) + lagSway
        local py = battleCardLerp(fx.startY or ty, ty, lagE)
        local life = 1 - (i / (trailCount + 1))
        local size = battleCardLerp(28, 16, i / trailCount)
        local jy = ((i % 3) - 1) * 6

        fill(82, 201, 255, 185 * life)
        rect(px, py + jy, size, size)

        if i % 2 == 0 then
            fill(177, 235, 255, 120 * life)
            rect(px + 9, py - 7 - jy * 0.20, size * 0.42, size * 0.42)
        end
    end

    popStyle()

    self:drawCombatRespectVisualCard(
        fx.amount or 3,
        x, y, scaleValue, angle, math.max(0, alpha)
    )
end

function BattleCardHUD:getTeamRespectCost()
    return 5
end

function BattleCardHUD:getBlueRespectCost(cardId)
    local def =
        BlueCardTestData
        and BlueCardTestData.cards
        and BlueCardTestData.cards[cardId]
        or nil

    return
        def
        and def.respectCost
        or 0
end

function BattleCardHUD:getHandSize()
    local size =
        self.deckManager
        and self.deckManager.handSize
        or 7
    return math.max(1, math.min(8, math.floor(size)))
end

function BattleCardHUD:ensureHandLayout()
    local size = self:getHandSize()
    if self._layoutHandSize == size then return end

    self._layoutHandSize = size
    self.SLOT_X = {}

    local centerX = 1280.0
    local span = 1247.0
    local spacing = size > 1 and span / (size - 1) or 0

    for i=1,size do
        self.SLOT_X[i] = centerX + (i - (size + 1) * 0.5) * spacing
    end

    if size == 8 then
        self.slotAngles = {-9.0,-6.4,-3.8,-1.3,1.3,3.8,6.4,9.0}
        self.fanYOffset = {-52,-34,-18,-5,-5,-18,-34,-52}
    else
        self.slotAngles = {-9,-6,-3,0,3,6,9}
        self.fanYOffset = {-52,-30,-12,0,-12,-30,-52}
    end
end

function BattleCardHUD:getSlotX(slotIndex)
    self:ensureHandLayout()
    return self.SLOT_X[slotIndex] or 1280.0
end

function BattleCardHUD:randomizeSlotAngle(slotIndex)
    -- Stary losowy przechyl zostawiamy wylaczony.
    -- Reka ma teraz staly, czytelny wachlarz 7/8 kart.
    self:ensureHandLayout()
end

local function battleCardEaseOutCubic(t)
    t = math.max(0, math.min(1, t or 0))
    local u = 1 - t
    return 1 - u * u * u
end

local function battleCardEaseInOut(t)
    t = math.max(0, math.min(1, t or 0))
    return t * t * (3 - 2 * t)
end

function BattleCardHUD:getSlotY()
    return GAME_H - self.SLOT_H
end


function BattleCardHUD:getFanY(slotIndex)
    self:ensureHandLayout()
    return
        self:getSlotY()
        +
        (
            self.fanYOffset
            and self.fanYOffset[slotIndex]
            or 0
        )
end


function BattleCardHUD:getFanAngle(slotIndex)
    self:ensureHandLayout()
    return
        self.slotAngles
        and self.slotAngles[slotIndex]
        or 0
end


------------------------------------------------
-- ZYWA REKA: POZYCJE / HITBOX / REORDER
------------------------------------------------

function BattleCardHUD:getOccupiedHandLayout(handOverride)
    local hand = handOverride or (self.deckManager and self.deckManager:getHand()) or {}
    local occupied = {}

    for slotIndex = 1, self:getHandSize() do
        if hand[slotIndex] then
            occupied[#occupied + 1] = slotIndex
        end
    end

    return occupied
end

function BattleCardHUD:getCompactPose(slotIndex, handOverride)
    local occupied = self:getOccupiedHandLayout(handOverride)
    local count = #occupied
    if count <= 0 then
        return 1280.0, self:getSlotY(), 0
    end

    local rank = nil
    for i, logicalSlot in ipairs(occupied) do
        if logicalSlot == slotIndex then
            rank = i
            break
        end
    end

    if not rank then
        return self:getSlotX(slotIndex), self:getFanY(slotIndex), self:getFanAngle(slotIndex)
    end

    local centerX = 1280.0
    local fullSpan = 1247.0
    local fullSize = self:getHandSize()
    local spacing = fullSize > 1 and fullSpan / (fullSize - 1) or 0
    local x = centerX + (rank - (count + 1) * 0.5) * spacing

    local norm = 0
    if count > 1 then
        norm = (rank - (count + 1) * 0.5) / ((count - 1) * 0.5)
    end

    local angle = 9.0 * norm
    local yOffset = -52.0 * (math.abs(norm) ^ 1.35)
    local y = self:getSlotY() + yOffset

    return x, y, angle
end

function BattleCardHUD:getIdlePoseOffset(visual)
    if not visual or self.stageEndExit then
        return 0,0,0
    end

    local t = self.handIdleTime or 0
    local phase = visual.motionPhase or 0
    local speed = self.handIdleSpeed or 1.35

    local ox = math.sin(t * speed * 0.72 + phase) * (self.handIdleMoveX or 1.8)
    local oy = math.sin(t * speed + phase * 1.17) * (self.handIdleMoveY or 4.0)
    local oa = math.sin(t * speed * 0.58 + phase * 0.83) * (self.handIdleAngle or 0.55)return ox,oy,oa
end

function BattleCardHUD:startStageEndExit()
    if self.stageEndExit then return false end

    -- Koniec planszy natychmiast konczy interakcje z reka.
    self.handTransition = nil
    self.preview = nil
    self.dragActive = false
    self.dragSlot = nil
    self.dragReturn = nil
    self.touchSlot = nil
    self.touchHoldActive = false

    self:snapHandVisualsToTargets()

    local occupied = self:getOccupiedHandLayout()
    local items = {}
    local order = 0

    -- Prawa -> lewa. Dziala tak samo dla 7 i 8 kart oraz dla niepelnej reki.
    for i = #occupied, 1, -1 do
        local slotIndex = occupied[i]
        local card = self.deckManager and self.deckManager:getHandCard(slotIndex) or nil
        if card then
            local uid = card.uid or tostring(card)
            items[uid] = {
                delay = order * (self.stageEndExitStagger or 0.085),
                duration = self.stageEndExitDuration or 0.42
            }
            order = order + 1
        end
    end

    self.stageEndExit = {
        time = 0,
        items = items
    }

    return true
end

function BattleCardHUD:updateStageEndExit(dt)
    if not self.stageEndExit then return end
    self.stageEndExit.time = (self.stageEndExit.time or 0) + math.max(0, dt or 0)
end

function BattleCardHUD:getStageEndExitOffset(card)
    local fx = self.stageEndExit
    if not fx or not card then return 0,0,0 end

    local uid = card.uid or tostring(card)
    local item = fx.items and fx.items[uid] or nil
    if not item then return 0,0,0 end

    local raw = ((fx.time or 0) - (item.delay or 0)) / math.max(0.001, item.duration or 0.42)
    raw = math.max(0, math.min(1, raw))
    local p = raw * raw * (3 - 2 * raw)

    local ox = (self.stageEndExitDriftX or 26) * p
    local oy = -(self.stageEndExitDrop or 520) * p
    local oa = 4.0 * p

    return ox,oy,oa
end

function BattleCardHUD:getHandVisual(card, slotIndex)
    if not card then return nil end

    local uid = card.uid or tostring(card)
    local visual = self.handVisuals[uid]

    local tx, ty, baseAngle = self:getCompactPose(slotIndex)

    -- Kazda nowa karta dostaje raz wylosowane lekkie nachylenie.
    -- Offset zostaje przypisany do UID karty, wiec nie losuje sie ponownie
    -- przy kazdym przeliczeniu / przesunieciu reki.
    local randomOffset =
        visual
        and visual.randomAngleOffset
        or (math.random() * 6 - 3)

    local ta =
        (baseAngle or 0)
        + randomOffset

    if not visual then
        visual = {
            uid = uid,
            x = tx,
            y = ty,
            angle = ta,
            targetX = tx,
            targetY = ty,
            targetAngle = ta,
            randomAngleOffset = randomOffset,
            motionPhase = math.random() * math.pi * 2
        }
        self.handVisuals[uid] = visual
    else
        visual.targetX = tx
        visual.targetY = ty
        visual.targetAngle = ta
        visual.randomAngleOffset = randomOffset
    end

    return visual
end


function BattleCardHUD:updateHandVisuals(dt)
    if not self.deckManager then return end

    local alive = {}
    local hand = self.deckManager:getHand() or {}

    for slotIndex = 1, self:getHandSize() do
        local card = hand[slotIndex]
        if card then
            local uid = card.uid or tostring(card)
            alive[uid] = true

            local visual = self:getHandVisual(card, slotIndex)

            -- Podczas klasycznej animacji zagrania rysuje handTransition.
            -- Stan wizualny tylko sledzi cele, by po jej koncu nie bylo skoku.
            if not self.handTransition then
                local follow = self.handVisualFollow or 14.0
                local k = 1 - math.exp(-follow * math.max(0, dt or 0))
                local canMove = true

                if visual.exchangeFlyDelay ~= nil then
                    visual.exchangeFlyDelay =
                        visual.exchangeFlyDelay - math.max(0, dt or 0)

                    if visual.exchangeFlyDelay > 0 then
                        canMove = false
                    else
                        visual.exchangeFlyDelay = nil

                        if not visual.exchangeFlySoundPlayed then
                            self:playCardFlyInSound()
                            visual.exchangeFlySoundPlayed = true
                        end
                    end
                end

                if canMove then
                    visual.x = visual.x + (visual.targetX - visual.x) * k
                    visual.y = visual.y + (visual.targetY - visual.y) * k
                    visual.angle = visual.angle + (visual.targetAngle - visual.angle) * k
                end
            end
        end
    end

    for uid,_ in pairs(self.handVisuals or {}) do
        if not alive[uid] then
            self.handVisuals[uid] = nil
        end
    end
end


function BattleCardHUD:snapHandVisualsToTargets()
    if not self.deckManager then return end
    for slotIndex = 1, self:getHandSize() do
        local card = self.deckManager:getHandCard(slotIndex)
        if card then
            local visual = self:getHandVisual(card, slotIndex)
            visual.x = visual.targetX
            visual.y = visual.targetY
            visual.angle = visual.targetAngle
        end
    end
end


function BattleCardHUD:getCardVisualPose(slotIndex)
    local card =
        self.deckManager
        and self.deckManager:getHandCard(slotIndex)
        or nil

    if not card then
        return nil, nil, nil
    end

    local visual = self:getHandVisual(card, slotIndex)
    local idleX,idleY,idleA = self:getIdlePoseOffset(visual)
    local exitX,exitY,exitA = self:getStageEndExitOffset(card)
    return
        visual.x + idleX + exitX,
        visual.y + idleY + exitY,
        visual.angle + idleA + exitA
end


function BattleCardHUD:containsVisualCard(slotIndex, px, py)
    local card =
        self.deckManager
        and self.deckManager:getHandCard(slotIndex)
        or nil

    if not card then return false end

    local x, y, angle = self:getCardVisualPose(slotIndex)
    if not x then return false end

    -- Punkt dotyku obracamy odwrotnie do karty, dzieki czemu hitbox
    -- zgadza sie z faktycznym wachlarzem, a nie ze starym prostokatnym slotem.
    local dx = px - x
    local dy = py - y
    local rad = math.rad(-(angle or 0))
    local ca = math.cos(rad)
    local sa = math.sin(rad)

    local lx = dx * ca - dy * sa
    local ly = dx * sa + dy * ca

    return
        math.abs(lx) <= self.CARD_W * 0.5
        and math.abs(ly) <= self.CARD_H * 0.5
end


function BattleCardHUD:findReorderTargetSlot(dragX, currentSlot)
    if not self.deckManager then return currentSlot end

    local hand = self.deckManager:getHand() or {}
    local lastOccupied = 0
    for i = 1, self:getHandSize() do
        if hand[i] then lastOccupied = i end
    end

    if lastOccupied <= 0 then return currentSlot end

    local bestSlot = currentSlot
    local bestDist = math.huge

    for slotIndex = 1, lastOccupied do
        local card = hand[slotIndex]
        if card then
            local visual = self:getHandVisual(card, slotIndex)
            local tx = visual.targetX or self:getSlotX(slotIndex)
            local dist = math.abs((dragX or tx) - tx)
            if dist < bestDist then
                bestDist = dist
                bestSlot = slotIndex
            end
        end
    end

    return bestSlot
end


function BattleCardHUD:tryReorderDraggedCard()
    if
        not self.dragActive
        or not self.dragSlot
        or not self.deckManager
        or not self.deckManager.moveHandCard
    then
        return false
    end

    local currentSlot = self.dragSlot
    local startY = self:getFanY(currentSlot)
    local lift = math.max(0, (self.dragY or startY) - startY)

    -- Gdy karta idzie wyraznie do gory, przestajemy sortowac:
    -- to staje sie gest zagrania.
    if lift > (self.handReorderLiftLimit or 92) then
        return false
    end

    local targetSlot =
        self:findReorderTargetSlot(
            self.dragX,
            currentSlot
        )

    if
        targetSlot
        and targetSlot ~= currentSlot
    then
        local targetX = self:getSlotX(targetSlot)
        if math.abs((self.dragX or targetX) - targetX) <= self.CARD_W * 0.58 then
            local moved =
                self.deckManager:moveHandCard(
                    currentSlot,
                    targetSlot
                )

            if moved then
                self.dragSlot = targetSlot
                self.touchSlot = targetSlot

                -- Po zmianie kolejnosci pozostale karty natychmiast dostaja
                -- nowe cele; same dojada do nich plynnie w update().
                for i = 1, self:getHandSize() do
                    local card = self.deckManager:getHandCard(i)
                    if card then
                        self:getHandVisual(card, i)
                    end
                end
                return true
            end
        end
    end

    return false
end


------------------------------------------------
-- TACTICAL TOP 3
------------------------------------------------
function BattleCardHUD:getTacticalSlotY(slot)
    if not slot then return 0 end
    return GAME_H - (slot.yTop or 0)
end

function BattleCardHUD:getTacticalVisualTransform(
    slot,
    slotIndex
)

    if not slot then
        return 0,0,0,1
    end

    local t =
        self.tacticalPulseTime
        or 0

    local phase =
        slot.motionPhase
        or
        (slotIndex or 1) * 1.73

    ------------------------------------------------
    -- STALE, SUBTELNE "ZYCIE" KART TAKTYCZNYCH.
    -- Ruch jest maly, wiec karty nadal sa latwe do klikniecia.
    ------------------------------------------------
    local x =
        (slot.x or 0)
        +
        math.sin(
            t * 1.35 + phase
        )
        *
        4.5

    -- Lekkie potrzasniecie karty, ktorej nie mozna teraz zagrac.
    if slot.rejectShakeAt then
        local age = (ElapsedTime or 0) - slot.rejectShakeAt
        if age >= 0 and age < 0.40 then
            x = x + math.sin(age * 60) * 10 * (1 - age / 0.40)
        else
            slot.rejectShakeAt = nil
        end
    end

    local y =
        self:getTacticalSlotY(slot)
        +
        math.sin(
            t * 1.85 + phase * 1.17
        )
        *
        6.0

    local angle =
        (slot.angle or 0)
        +
        math.sin(
            t * 1.10 + phase * 0.83
        )
        *
        1.2

    -- Powrot odrzuconej / anulowanej karty z miejsca puszczenia do slotu.
    if slot.returnAt then
        local rAge = (ElapsedTime or 0) - slot.returnAt
        local rDur = self.tacticalReturnDuration or 0.18
        if rAge >= 0 and rAge < rDur then
            local q = rAge / rDur
            q = 1 - (1 - q) * (1 - q)
            x = (slot.returnFromX or x) + (x - (slot.returnFromX or x)) * q
            y = (slot.returnFromY or y) + (y - (slot.returnFromY or y)) * q
            angle = angle * q
        else
            slot.returnAt = nil
        end
    end

    local scalePulse =
        1
        +
        0.018
        *
        (
            0.5
            +
            0.5
            *
            math.sin(
                t * 1.55 + phase
            )
        )

    return
        x,
        y,
        angle,
        scalePulse
end


function BattleCardHUD:getTacticalSlotAtTouch(px,py)
    local scaleValue = (self.tacticalCardW or 198.2) / self.CARD_W
    local halfW = self.CARD_W * scaleValue * 0.5
    local halfH = self.CARD_H * scaleValue * 0.5

    for i,slot in ipairs(self.tacticalSlots or {}) do
        if slot and not slot.used then

            local cx,cy =
                self:getTacticalVisualTransform(
                    slot,
                    i
                )

            if
                px >= cx-halfW
                and px <= cx+halfW
                and py >= cy-halfH
                and py <= cy+halfH
            then
                return i,slot
            end
        end
    end
    return nil,nil
end

------------------------------------------------
-- KARTA TACTICAL, KTOREJ NIE MOZNA TERAZ ZAGRAC
-- Potrzasniecie karty + glos Izziego + duzy napis (styl napisow Bolo
-- z intro walki finalowej, 40 px nizej): blekit z czerwona obwodka,
-- fade in / fade out, razem 2 s.
------------------------------------------------
BattleCardHUD.REJECT_CAPTION_SECONDS = 2.0

function BattleCardHUD:rejectTacticalCard(slot)
    local now = ElapsedTime or 0
    if slot then slot.rejectShakeAt = now end
    self.tacticalRejectCaptionAt = now

    -- Glos: nie powtarzamy, dopoki poprzedni sie nie skonczyl.
    if now < (self.tacticalRejectVoiceUntil or 0) then return end
    local en = Localization and Localization.currentLanguage == "EN"
    local key = en and "you_cant_play_card" or "tej_karty_nie_zagrasz"
    local duration = en and 2.351 or 2.194
    if isGameAudioEnabled and not isGameAudioEnabled() then return end
    local volume = getGameSfxVolume and getGameSfxVolume() or .8
    if volume <= 0 then return end
    local ok = pcall(function()
        local clip = asset[key]
        if not clip then return end
        if stopIzzyVoice then stopIzzyVoice() end
        sound(clip,volume,1,0,false)
    end)
    if ok then self.tacticalRejectVoiceUntil = now + duration end
end

function BattleCardHUD:drawTacticalRejectCaption()
    local start = self.tacticalRejectCaptionAt
    if not start then return end
    local total = BattleCardHUD.REJECT_CAPTION_SECONDS
    local age = (ElapsedTime or 0) - start
    if age < 0 or age >= total then
        self.tacticalRejectCaptionAt = nil
        return
    end
    local alpha = math.min(1, age / 0.25, (total - age) / 0.35)
    local en = Localization and Localization.currentLanguage == "EN"
    local line = en and "YOU CAN'T PLAY THAT CARD NOW!" or "TEJ KARTY NIE ZAGRASZ TERAZ!"
    local w,h = GAME_W or 2560, GAME_H or 1440
    local x,y = w * .5, h * .60 - 50 - 40
    local pulse = 1 + .025 * math.sin(age * 5)
    pushStyle()
    font("VCROSDMono"); fontSize(100 * pulse); textMode(CENTER)
    local width = textSize(line)
    if width > w * .9 then fontSize(100 * pulse * w * .9 / width) end
    fill(220, 30, 40, 255 * alpha)
    for _,o in ipairs({{-5,0},{5,0},{0,-5},{0,5}}) do text(line, x + o[1], y + o[2]) end
    fill(120, 210, 255, 255 * alpha)
    text(line, x, y)
    popStyle()
end

function BattleCardHUD:activateTacticalSlot(index, releaseX, releaseY)
    local slot = self.tacticalSlots and self.tacticalSlots[index] or nil
    if not slot or slot.used or not slot.id then return false end

    local pendingDuration =
        self:getTacticalPendingDuration(slot.id)

    -- Czasowa TACTICAL musi miec miejsce w PENDING zanim zostanie odpalona.
    if pendingDuration and not self:canAddPendingCard() then
        self:rejectTacticalCard(slot)
        return false
    end

    local ok = true
    if self.onTeamActivate then
        ok = self.onTeamActivate(slot.id,false) == true
    end

    -- Np. SPARTAN w trakcie MURU (i odwrotnie): karta zostaje w slocie.
    if not ok then
        self:rejectTacticalCard(slot)
        return false
    end

    if ok then
        slot.used = true
        if saveManager and saveManager.markTacticalUsed then
            saveManager:markTacticalUsed(slot.id)
        end
        if saveManager and saveManager.appendRunCardLog then
            local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[slot.id] or nil
            local lang = Localization and Localization.currentLanguage or "PL"
            local txt = def and (lang=="EN" and def.EN or def.PL) or nil
            local label = txt and (txt.title or txt.description) or slot.id
            saveManager:appendRunCardLog(slot.id,"TACTICAL",label)
        end
        self:playRandomCardPlaySound()

        local px,py,pAngle =
            self:getTacticalVisualTransform(
                slot,
                index
            )
        local startScale = (self.tacticalCardW or 198.2) / self.CARD_W
        if releaseX and releaseY then
            -- Karta startuje dokladnie tam, gdzie zostala puszczona.
            px,py,pAngle = releaseX,releaseY,0
            startScale = startScale * (self.tacticalDragScale or 1.08)
        end

        if not pendingDuration then
            -- Natychmiastowa: efekt juz dziala, karta robi wyjscie w lewo.
            table.insert(self.tacticalExitFx,{
                id = slot.id, x = px, y = py,
                angle = pAngle or 0, scale = startScale, t = 0
            })
        end

        if pendingDuration then
            self:addPendingCard(
                slot.id,
                px,
                py,
                pendingDuration,
                nil
            )
        end

        return true
    end

    return false
end

function BattleCardHUD:drawTacticalTopSlots()

    local baseScale =
        (self.tacticalCardW or 198.2)
        /
        self.CARD_W

    local dragIndex = self._tacticalDragActive and self._tacticalTouchIndex or nil

    for i,slot in ipairs(self.tacticalSlots or {}) do

        if
            slot
            and not slot.used
            and slot.id
            and i ~= dragIndex
        then

            local card = {
                kind="blue",
                id=slot.id
            }

            local x,y,angle,motionScale =
                self:getTacticalVisualTransform(
                    slot,
                    i
                )

            self:drawCardAt(
                card,
                x,
                y,
                baseScale * motionScale,
                angle,
                255
            )
        end
    end

    -- Karta trzymana palcem: prosto, lekko powiekszona, nad wszystkim.
    local dragSlot = dragIndex and self.tacticalSlots[dragIndex] or nil
    if dragSlot and dragSlot.id and not dragSlot.used and dragSlot.dragX then
        self:drawCardAt(
            {kind="blue",id=dragSlot.id},
            dragSlot.dragX,
            dragSlot.dragY,
            baseScale * (self.tacticalDragScale or 1.08),
            0,
            255
        )
    end

    self:drawTacticalExitFx()
end

------------------------------------------------
-- TACTICAL EXIT: szybkie powiekszenie, obrot wokol wlasnej osi
-- i odlot za lewa krawedz ekranu.
------------------------------------------------
function BattleCardHUD:updateTacticalExitFx(dt)
    local list = self.tacticalExitFx
    if not list then return end
    local dur = self.tacticalExitDuration or 0.80
    for i = #list,1,-1 do
        local fx = list[i]
        fx.t = (fx.t or 0) + (dt or 0)
        if fx.t >= dur then table.remove(list,i) end
    end
end

function BattleCardHUD:getTacticalExitPose(fx)
    local dur = self.tacticalExitDuration or 0.80
    local grow = self.tacticalExitGrowTime or 0.16
    local t = fx.t or 0
    local g = math.min(1, t / grow)
    g = 1 - (1 - g) * (1 - g) * (1 - g)
    local scaleV = fx.scale * (1 + ((self.tacticalExitGrowScale or 1.55) - 1) * g)

    local p = math.max(0, math.min(1, t / dur))
    local spin = (self.tacticalExitSpin or 540) * (p * p * (3 - 2 * p))

    -- Odlot rusza po powiekszeniu i przyspiesza do lewej krawedzi.
    local m = math.max(0, math.min(1, (t - grow * 0.6) / (dur - grow * 0.6)))
    local mx = m * m
    local endX = -self.CARD_W * scaleV * 0.9
    local x = fx.x + (endX - fx.x) * mx
    local y = fx.y + math.sin(m * math.pi) * GAME_H * 0.05
    return x, y, (fx.angle or 0) + spin, scaleV
end

function BattleCardHUD:drawTacticalExitFx()
    for _,fx in ipairs(self.tacticalExitFx or {}) do
        local x,y,angle,scaleV = self:getTacticalExitPose(fx)
        -- Zagrana BUILD jest juz oplacona: bez przyciemnienia "za malo RESPECT".
        self._suppressUnavailableDim = fx.noDim == true
        self:drawCardAt({kind="blue",id=fx.id}, x, y, scaleV, angle, 255)
        self._suppressUnavailableDim = false
    end
end


------------------------------------------------
-- PENDING CARDS
------------------------------------------------

function BattleCardHUD:getPendingSlotY(slot)
    if not slot then
        return 0
    end

    return
        GAME_H
        -
        (slot.yTop or 0)
end


function BattleCardHUD:getFirstFreePendingSlot()
    for i = 1, #(self.pendingSlots or {}) do
        local slot = self.pendingSlots[i]

        if
            slot
            and
            slot.card == nil
            and
            slot.flight == nil
            and
            slot.expire == nil
        then
            return i
        end
    end

    return nil
end


function BattleCardHUD:canAddPendingCard()
    return
        self:getFirstFreePendingSlot()
        ~= nil
end


function BattleCardHUD:getBlueTimedDuration(cardId)

    -- JEDYNE czasowe karty FREE, ktore maja wisiec w PENDING.
    local durations = {
        free_cooldown_reset = 10.0
    }

    return durations[cardId]
end


function BattleCardHUD:isBlueTimedCard(cardId)
    return
        self:getBlueTimedDuration(cardId)
        ~= nil
end


function BattleCardHUD:isConditionalWaitingCard(cardId)
    -- Stare warunkowe BLUE nie korzystaja juz z PENDING.
    return false
end

function BattleCardHUD:isConditionalWaitingReady(cardId)
    return false
end


function BattleCardHUD:getFirstPendingSlotByCardId(cardId)
    for i = 1, #(self.pendingSlots or {}) do
        local slot = self.pendingSlots[i]

        if
            slot
            and slot.card
            and slot.card.kind == "blue"
            and slot.card.id == cardId
        then
            return i
        end
    end

    return nil
end


function BattleCardHUD:hasPendingNextHeroCard(cardId)
    return
        self:getFirstPendingSlotByCardId(cardId)
        ~= nil
end

function BattleCardHUD:isFreeNextHeroWaitingCard(cardId)
    return
        cardId == "free_next_hero_x2"
        or cardId == "free_next_hero_x3"
        or cardId == "free_next_hero_zero"
end


function BattleCardHUD:getTacticalPendingDuration(cardId)
    if cardId == "tactical_stun" then
        return 25.0
    end

    if cardId == "tactical_no_mercy" then
        return 60.0
    end

    if cardId == "tactical_bombardment" then
        -- 30 pociskow po 3/s + 3 BigBertha + 5 smietnikow.
        -- Cala sekwencja scheduler'a trwa ok. 16.5 s.
        return 16.5
    end

    return nil
end


function BattleCardHUD:isTruePendingCard(cardId)
    return
        cardId == "tactical_stun"
        or cardId == "tactical_no_mercy"
        or cardId == "tactical_bombardment"
        or cardId == "free_next_hero_x2"
        or cardId == "free_next_hero_x3"
        or cardId == "free_cooldown_reset"
        or cardId == "free_next_hero_zero"
end


function BattleCardHUD:isLeftEdgePendingCard(cardId)
    -- Tylko zatwierdzone karty PENDING trafiaja do lewej kolumny.
    return self:isTruePendingCard(cardId)
end


function BattleCardHUD:getPendingVisualTransform(slot, slotIndex, card)
    local id = card and card.id or nil
    if self:isLeftEdgePendingCard(id) then
        -- NEXT HERO x2 / x3 oraz RESET COOLDOWN korzystaja z jednej
        -- lewej strefy oczekiwania. Gdy jest ich kilka, ustawiamy je
        -- jedna pod druga z lekkim nachodzeniem.
        local order = 1
        local count = 0

        for i = 1, #(self.pendingSlots or {}) do
            local s = self.pendingSlots[i]
            if s and s.card and self:isLeftEdgePendingCard(s.card.id) then
                count = count + 1
                if i < (slotIndex or 1) then
                    order = order + 1
                end
            elseif s and s.flight and s.flight.card and self:isLeftEdgePendingCard(s.flight.card.id) then
                count = count + 1
                if i < (slotIndex or 1) then
                    order = order + 1
                end
            end
        end

        -- Karta ma wysokosc ok. 283.5 px. Dajemy wyrazny odstep,
        -- zeby nawet trzy jednoczesne PENDING nie nachodzily na siebie.
        local spacing = 320
        local centerY = GAME_H * 0.50
        local y = centerY + ((count + 1) * 0.5 - order) * spacing

        -- Delikatny przechyl jak w dotychczasowym NEXT HERO,
        -- ale kazda karta dostaje go tylko raz przy zagraniu.
        local angle = slot.waitingTilt or -40

        return 92, y, angle
    end

    return slot.x, self:getPendingSlotY(slot), slot.angle or 0
end


function BattleCardHUD:clearPendingCard(slot)
    local card = slot.card or (slot.flight and slot.flight.card)
    if card and card.kind == "blue" and card.uid and self.deckManager then
        self.deckManager:commitBluePending(card.uid)
    end

    slot.card = nil
    slot.flight = nil
    slot.pendingType = nil
    slot.duration = nil
    slot.remaining = nil
    slot.waitingTilt = nil
end

function BattleCardHUD:consumePendingNextHeroCard(cardId)
    local slotIndex =
        self:getFirstPendingSlotByCardId(cardId)

    if not slotIndex then
        return false
    end

    local slot =
        self.pendingSlots[slotIndex]

    self:clearPendingCard(slot)

    return true
end


-- Zgodnosc ze starym +2 MELEE, jesli gdzies zostala stara karta.
function BattleCardHUD:hasMeleePendingPlusTwo()
    return
        self:hasPendingNextHeroCard("plus_2_melee")
end


function BattleCardHUD:consumeMeleePendingPlusTwo()
    return
        self:consumePendingNextHeroCard("plus_2_melee")
end

function BattleCardHUD:isNextEffectTarget(cardId)
    local def =
        BlueCardTestData
        and BlueCardTestData.cards
        and BlueCardTestData.cards[cardId]
        or nil

    return
        def
        and def.nextEffectTarget == true
        or false
end


function BattleCardHUD:getPendingNextEffectMultipliers(cardId)
    if not self:isNextEffectTarget(cardId) then
        return 1,1,false,false
    end

    local power =
        self:hasPendingNextHeroCard("next_effect_x2")

    local timer =
        self:hasPendingNextHeroCard("next_effect_timer_x2")

    return
        power and 2 or 1,
        timer and 2 or 1,
        power,
        timer
end


function BattleCardHUD:isMeleeHeroCardId(cardId)
    return
        cardId == "chudy"
        or
        cardId == "alberto"
        or
        cardId == "jobless"
end


function BattleCardHUD:addPendingCard(cardId, sourceX, sourceY, duration, cardUID)
    local slotIndex =
        self:getFirstFreePendingSlot()

    if not slotIndex then
        return false
    end

    local slot =
        self.pendingSlots[slotIndex]

    local pendingType =
        duration
        and duration > 0
        and "timed"
        or "waiting"

    slot.pendingType =
        pendingType

    slot.expire = nil
    slot.waitingTilt = nil

    -- Staly losowy przechyl dla kazdej karty PENDING.
    -- Losujemy raz przy zagraniu, a nie co klatke.
    if self:isLeftEdgePendingCard(cardId) then
        slot.waitingTilt = -(35 + math.random() * 10)
    end

    slot.duration =
        duration
        or nil

    slot.remaining =
        duration
        or nil

    slot.flight = {
        card = {
            kind = "blue",
            id = cardId,
            uid = cardUID
        },
        sourceX = sourceX,
        sourceY = sourceY,
        progress = 0
    }

    return true
end


function BattleCardHUD:updatePendingCards(dt)
    self.pendingPulseTime =
        (self.pendingPulseTime or 0)
        +
        (dt or 0)

    for i = 1, #(self.pendingSlots or {}) do
        local slot =
            self.pendingSlots[i]

        if slot then
            local justActivatedFromWaiting = false

            ------------------------------------------------
            -- HERO 0 RESPECT:
            -- Main ustawia nextHeroRespectFree=false po zagraniu nastepnego HERO.
            -- Wtedy usuwamy karte z PENDING.
            ------------------------------------------------
            if
                slot.pendingType == "waiting"
                and slot.card
                and slot.card.id == "free_next_hero_zero"
                and nextHeroRespectFree ~= true
                and not slot.flight
            then
                self:clearPendingCard(slot)
            end

            ------------------------------------------------
            -- WAITING CONDITIONAL CARDS
            -- Karta zajmuje slot bez odliczania. Gdy warunek zostanie
            -- spelniony, odpala sie automatycznie i dopiero wtedy
            -- zaczyna sie jej normalny timer.
            ------------------------------------------------
            if
                slot.pendingType == "waiting"
                and slot.card
                and slot.card.kind == "blue"
                and slot.card.id ~= "free_next_hero_zero"
                and not slot.flight
                and self.onBlueActivate
            then
                local waitingId = slot.card.id

                if self:isConditionalWaitingReady(waitingId) then
                    local started =
                        self.onBlueActivate(
                            waitingId,
                            slot.x,
                            self:getPendingSlotY(slot),
                            0
                        ) == true

                    if started then
                        local duration =
                            self:getBlueTimedDuration(waitingId)

                        if duration and duration > 0 then
                            slot.pendingType = "timed"
                            slot.duration = duration
                            slot.remaining = duration
                            justActivatedFromWaiting = true
                        else
                            self:clearPendingCard(slot)
                        end
                    end
                end
            end

            ------------------------------------------------
            -- TIMED:
            -- Liczymy czas od momentu zagrania karty.
            -- Dzięki temu wizualizacja i prawdziwy buff koncza sie
            -- praktycznie w tym samym momencie.
            ------------------------------------------------
            if
                slot.pendingType == "timed"
                and slot.remaining
                and not justActivatedFromWaiting
            then
                slot.remaining =
                    math.max(
                        0,
                        slot.remaining
                        -
                        (dt or 0)
                    )

                if slot.remaining <= 0 then

                    if slot.card then

                        slot.expire = {
                            card = slot.card,
                            timer = 0,
                            duration =
                                self.pendingExpireDuration
                                or 0.46,
                            recycleCommitted = true
                        }
                    end

                    self:clearPendingCard(slot)
                end
            end

            if slot.expire then
                slot.expire.timer =
                    (slot.expire.timer or 0)
                    +
                    (dt or 0)

                local expireDuration =
                    slot.expire.duration
                    or 0.46

                local expireRaw =
                    math.max(
                        0,
                        math.min(
                            1,
                            slot.expire.timer
                            /
                            expireDuration
                        )
                    )

                -- ACTION jest juz obsluzona przez osobna pule ACTION w DeckManager.
                -- Po wygasnieciu nie dopisujemy jej do starego BLUE recycle.

                if
                    slot.expire.timer
                    >=
                    expireDuration
                then
                    slot.expire = nil
                end
            end

            if slot.flight then
                local flight =
                    slot.flight

                flight.progress =
                    math.min(
                        1,
                        (flight.progress or 0)
                        +
                        (dt or 0)
                        /
                        (self.pendingFlightDuration or 0.55)
                    )

                if flight.progress >= 1 then
                    slot.card =
                        flight.card

                    slot.flight =
                        nil
                end
            end
        end
    end
end

function BattleCardHUD:drawPendingCardFace(card, x, y, w, h, angle, pulse, alphaValue)
    if not card then
        return
    end

    local scaleX =
        (w or self.pendingCardW)
        /
        self.CARD_W

    local scaleY =
        (h or self.pendingCardH)
        /
        self.CARD_H

    local pulseScale =
        pulse
        and
        (
            1
            +
            math.sin(
                (self.pendingPulseTime or 0)
                *
                4.2
            )
            *
            0.018
        )
        or 1

    local waitingWiggle = self:isLeftEdgePendingCard(card.id)
    local wiggleX, wiggleY, wiggleAngle = 0, 0, 0
    if waitingWiggle then
        local t = self.pendingPulseTime or 0
        wiggleX = math.sin(t * 7.0) * 4.0
        wiggleY = math.cos(t * 5.5) * 2.5
        wiggleAngle = math.sin(t * 6.2) * 1.8
    end

    pushMatrix()
    translate(
        x + wiggleX,
        y + wiggleY
    )
    rotate(
        (angle or 0) + wiggleAngle
    )
    scale(
        scaleX * pulseScale,
        scaleY * pulseScale
    )
    translate(
        -self.CARD_W * 0.5,
        -self.CARD_H * 0.5
    )

    if card.kind == "hero" then
        self:drawHeroCardFace(
            card.id,
            nil
        )

    elseif card.kind == "blue" then
        self:drawBlueCardFace(
            card.id
        )
    end

    popMatrix()
end



-- V44: tort odliczania (stoper). frac 1 = pelne kolko, 0 = puste.
-- Ubywa od godziny 12 zgodnie ze wskazowkami zegara.
-- Tort z samych linii: koncentryczne pierscienie lukow (bez mesh i bez setContext,
-- ktore w Codea nie dzialaja). Odcinki sie nie nakladaja, wiec przezroczystosc jest rowna.
function BattleCardHUD:drawLinePie(cx, cy, r, frac)
    local sweep = 2 * math.pi * frac
    local start = math.pi * 0.5
    local w = 3
    lineCapMode(SQUARE)
    strokeWidth(w)
    local rr = w * 0.5
    while rr <= r do
        local segs = math.max(3, math.ceil(rr * sweep / 4))
        local px, py = cx + math.cos(start) * rr, cy + math.sin(start) * rr
        for i = 1, segs do
            local t = start - sweep * (i / segs)
            local nx, ny = cx + math.cos(t) * rr, cy + math.sin(t) * rr
            line(px, py, nx, ny)
            px, py = nx, ny
        end
        rr = rr + w
    end
    -- krawedzie klina, zeby brzeg byl rowny
    line(cx, cy, cx + math.cos(start) * r, cy + math.sin(start) * r)
    if frac < 0.999 then
        local e = start - sweep
        line(cx, cy, cx + math.cos(e) * r, cy + math.sin(e) * r)
    end
end

function BattleCardHUD:drawCooldownPie(cx, cy, frac)
    frac = math.max(0, math.min(1, frac or 0))
    -- V45: 20% mniejsze i polprzezroczyste.
    local r = 37
    pushStyle()
    noStroke()
    fill(0, 0, 0, 120)
    ellipse(cx, cy, r * 2 + 12)
    noFill()
    stroke(255, 255, 255, 140)
    strokeWidth(3)
    ellipse(cx, cy, r * 2 + 12)
    noStroke()
    if frac > 0.001 then
        stroke(255, 232, 90, 170)
        self:drawLinePie(cx, cy, r - 1, frac)
    end
    popStyle()
end

function BattleCardHUD:drawPendingCountdown(slot, slotIndex)
    if
        not slot
        or slot.pendingType ~= "timed"
        or not slot.card
        or not slot.remaining
    then
        return
    end

    local drawX,drawY,drawAngle =
        self:getPendingVisualTransform(slot, slotIndex, slot.card)

    local seconds =
        math.max(
            1,
            math.ceil(slot.remaining)
        )

    -- Styl zgodny z pulsujacymi tekstami walki:
    -- VCROSDMono + lekki puls skali.
    local pulse =
        1
        +
        math.sin(
            (self.pendingPulseTime or 0)
            * 7.0
        )
        * 0.09

    pushMatrix()
    translate(
        drawX,
        drawY
    )
    rotate(
        drawAngle or 0
    )
    scale(
        pulse
    )

    pushStyle()
    font(
        self.fontName
        or "VCROSDMono"
    )
    fontSize(
        58
    )
    textAlign(
        CENTER
    )

    -- Delikatny ciemny cien, zeby cyfra byla czytelna
    -- niezaleznie od tekstu/tla samej karty.
    -- V44: tort zamiast liczby.
    local total = math.max(0.001, slot.duration or slot.remaining or 1)
    self:drawCooldownPie(0, 0, (slot.remaining or 0) / total)
    popStyle()

    popMatrix()
end


function BattleCardHUD:drawPendingBack(slot)
    if not slot then
        return
    end

    local back =
        self:getAssetByName(
            "front_card_deck"
        )

    if not back then
        return
    end

    pushMatrix()
    translate(
        slot.x,
        self:getPendingSlotY(slot)
    )
    rotate(
        slot.angle or 0
    )

    pushStyle()
    spriteMode(CENTER)
    tint(
        255,
        255,
        255,
        204
    )
    sprite(
        back,
        0,
        0,
        self.pendingCardW,
        self.pendingCardH
    )
    noTint()
    popStyle()

    popMatrix()
end


function BattleCardHUD:drawPendingCards()
    ------------------------------------------------
    -- STARE 3 ODWROCONE PODSTAWKI USUNIETE.
    -- PENDING rysuje tylko prawdziwe karty, ktore faktycznie dotarly.
    ------------------------------------------------

    -- Karty, ktore juz dotarly.
    for i = 1, #(self.pendingSlots or {}) do
        local slot =
            self.pendingSlots[i]

        if
            slot
            and
            slot.card
        then
            local drawX,drawY,drawAngle =
                self:getPendingVisualTransform(slot, i, slot.card)

            self:drawPendingCardFace(
                slot.card,
                drawX,
                drawY,
                self.pendingCardW,
                self.pendingCardH,
                drawAngle,
                true
            )

            self:drawPendingCountdown(
                slot,
                i
            )
        end
    end

    -- Karta, ktorej timer doszedl do zera:
    -- BLUE jest jednorazowe, wiec NIE leci do licznika POWROTU.
    -- Robimy tylko krotki puff + fade w miejscu PENDING.
    for i = 1, #(self.pendingSlots or {}) do
        local slot =
            self.pendingSlots[i]

        if
            slot
            and
            slot.expire
            and
            slot.expire.card
        then
            local ex =
                slot.expire

            local raw =
                math.max(
                    0,
                    math.min(
                        1,
                        (ex.timer or 0)
                        /
                        (ex.duration or 0.46)
                    )
                )

            local sourceX,sourceY,sourceAngle =
                self:getPendingVisualTransform(
                    slot,
                    i,
                    ex.card
                )

            local puff =
                math.sin(
                    raw
                    *
                    math.pi
                )

            local grow =
                1
                +
                0.13
                *
                puff

            local alpha =
                255
                *
                (
                    1
                    -
                    raw
                )

            local angle =
                (sourceAngle or 0)
                +
                4
                *
                raw

            self:drawPendingCardFace(
                ex.card,
                sourceX,
                sourceY,
                self.pendingCardW * grow,
                self.pendingCardH * grow,
                angle,
                false,
                alpha
            )
        end
    end


    -- Lecace karty rysujemy na koncu.
    for i = 1, #(self.pendingSlots or {}) do
        local slot =
            self.pendingSlots[i]

        if
            slot
            and
            slot.flight
        then
            local flight =
                slot.flight

            local raw =
                math.max(
                    0,
                    math.min(
                        1,
                        flight.progress or 0
                    )
                )

            local p =
                battleCardEaseInOut(
                    raw
                )

            local targetX,targetY,targetAngle =
                self:getPendingVisualTransform(slot, i, flight.card)

            local x =
                (flight.sourceX or targetX)
                +
                (
                    targetX
                    -
                    (flight.sourceX or targetX)
                )
                *
                p

            local y =
                (flight.sourceY or targetY)
                +
                (
                    targetY
                    -
                    (flight.sourceY or targetY)
                )
                *
                p

            local w =
                self.CARD_W
                +
                (
                    self.pendingCardW
                    -
                    self.CARD_W
                )
                *
                p

            local h =
                self.CARD_H
                +
                (
                    self.pendingCardH
                    -
                    self.CARD_H
                )
                *
                p

            local angle =
                (targetAngle or slot.angle or 0)
                *
                p

            self:drawPendingCardFace(
                flight.card,
                x,
                y,
                w,
                h,
                angle,
                false
            )
        end
    end
end



------------------------------------------------
-- HAND HUD ANIMATIONS
------------------------------------------------

function BattleCardHUD:copyHandSnapshot()
    local result = {}

    for i = 1, self:getHandSize() do
        result[i] =
            self.deckManager
            and self.deckManager:getHandCard(i)
            or nil
    end

    return result
end


function BattleCardHUD:isPendingVisualCard(card)
    if not card or card.kind ~= "blue" then
        return false
    end

    return
        card.id == "plus_2_melee"
        or card.id == "plus_2_next_hero"
        or card.id == "x2_next_hero"
        or
        self:isBlueTimedCard(
            card.id
        )
end


function BattleCardHUD:advanceSlotAnglesAfterConsume(slotIndex)
    -- Po zmianie reki pozycje sa przeliczane dla aktualnego limitu 7/8.
    self._layoutHandSize = nil
    self:ensureHandLayout()
end




------------------------------------------------
-- CARD UI SOUNDS
------------------------------------------------
function BattleCardHUD:playCardUISound(assetName)
    if playGameSound then
        return playGameSound(assetName)
    end
    return false
end

function BattleCardHUD:playRandomCardPlaySound()
    local variants = {
        "card_play_01",
        "card_play_02",
        "card_play_04"
    }

    self:playCardUISound(
        variants[math.random(1, #variants)]
    )
end

function BattleCardHUD:playCardFlyInSound()
    self:playCardUISound(
        "hand_card_fly_in"
    )
end


-- Dodatkowy dzwiek po udanym zagraniu karty z reki.
-- Karty BUILD, FREE i GOLD maja wspolny rodzaj "blue".
function BattleCardHUD:playCardEntrySound(card)
    if not card then return false end

    if card.kind == "hero" then
        return self:playCardUISound("heroin_01")
    end

    if card.kind == "blue" then
        return self:playCardUISound("buildcardin_01")
    end

    return false
end


function BattleCardHUD:beginHandTransition(slotIndex, playedCard, beforeHand)
    if not self.deckManager then
        return
    end

    local afterHand =
        self:copyHandSnapshot()

    local oldSlotByUID = {}
    local oldAngleByUID = {}
    local oldYByUID = {}
    local oldXByUID = {}

    for i = 1, self:getHandSize() do
        local oldCard =
            beforeHand
            and beforeHand[i]
            or nil

        if oldCard and oldCard.uid then
            oldSlotByUID[oldCard.uid] = i
            local oldX,oldY,oldA = self:getCompactPose(i, beforeHand)
            oldAngleByUID[oldCard.uid] =
                (
                    self._anglesBeforeConsume
                    and self._anglesBeforeConsume[i]
                )
                or oldA
            oldYByUID[oldCard.uid] = oldY
            oldXByUID[oldCard.uid] = oldX
        end
    end

    local movers = {}
    local hasIncomingCard = false

    for newSlot = 1, self:getHandSize() do
        local card =
            afterHand[newSlot]

        if card then
            local oldSlot =
                card.uid
                and oldSlotByUID[card.uid]
                or nil

            if oldSlot then
                table.insert(
                    movers,
                    {
                        card = card,
                        fromX = oldXByUID[card.uid] or self:getSlotX(oldSlot),
                        toX = select(1, self:getCompactPose(newSlot, afterHand)),
                        fromY = oldYByUID[card.uid] or self:getFanY(oldSlot),
                        toY = select(2, self:getCompactPose(newSlot, afterHand)),
                        fromAngle =
                            oldAngleByUID[card.uid]
                            or 0,
                        toAngle =
                            (
                                self:getHandVisual(card, newSlot)
                                and self:getHandVisual(card, newSlot).targetAngle
                            )
                            or 0,
                        incoming = false
                    }
                )
            else
                hasIncomingCard = true

                table.insert(
                    movers,
                    {
                        card = card,
                        fromX =
                            self.incomingStartX,
                        toX =
                            select(1, self:getCompactPose(newSlot, afterHand)),
                        fromY =
                            select(2, self:getCompactPose(newSlot, afterHand))
                            - GAME_H * 0.025,
                        toY =
                            select(2, self:getCompactPose(newSlot, afterHand)),
                        fromAngle =
                            11,
                        toAngle =
                            (
                                self:getHandVisual(card, newSlot)
                                and self:getHandVisual(card, newSlot).targetAngle
                            )
                            or 0,
                        incoming = true
                    }
                )
            end
        end
    end

    if hasIncomingCard then
        self:playCardFlyInSound()
    end

    self.handTransition = {
        timer = 0,
        duration =
            self.handTransitionDuration
            or 0.34,

        playedCard =
            playedCard,

        playedX =
            self._playedReleaseX
            or select(1, self:getCompactPose(slotIndex, beforeHand)),

        playedY =
            self._playedReleaseY
            or select(2, self:getCompactPose(slotIndex, beforeHand)),

        playedAngle =
            (
                self._anglesBeforeConsume
                and self._anglesBeforeConsume[slotIndex]
            )
            or 0,

        -- Karty PENDING maja juz swoj lot do gornych slotow,
        -- wiec nie dublujemy ich drugim lotem w lewo.
        discardPlayed =
            not self:isPendingVisualCard(
                playedCard
            ),

        movers = movers
    }

    -- BUILD EXIT: zagrana karta BUILD wylatuje jak karta TACTICAL
    -- (zoom + obrot wokol wlasnej osi + odlot za lewa krawedz).
    self:startCardUpgradeFx(playedCard)
    if self:isBuildCardRef(playedCard) and self.handTransition.discardPlayed then
        self.handTransition.discardPlayed = false
        table.insert(self.tacticalExitFx, {
            id = playedCard.id,
            x = self.handTransition.playedX,
            y = self.handTransition.playedY,
            angle = 0,
            scale = (self.dragScale or 1.06) + 0.035,
            t = 0,
            noDim = true
        })
    end

    self._playedReleaseX = nil
    self._playedReleaseY = nil

    self.preview = nil
end


function BattleCardHUD:updateHandTransition(dt)
    local tr =
        self.handTransition

    if not tr then
        return
    end

    tr.timer =
        (tr.timer or 0)
        +
        (dt or 0)

    if
        tr.timer
        >=
        (tr.duration or 0.34)
    then
        self.handTransition = nil
        self:snapHandVisualsToTargets()
    end
end


function BattleCardHUD:startCardShake(slotIndex)
    if not slotIndex then
        return
    end

    self.cardShakes[slotIndex] = {
        timer = 0,
        duration =
            self.cardShakeDuration
            or 0.30
    }
end


function BattleCardHUD:updateCardShakes(dt)
    for slotIndex, shake in pairs(self.cardShakes or {}) do
        shake.timer =
            (shake.timer or 0)
            +
            (dt or 0)

        if
            shake.timer
            >=
            (shake.duration or 0.30)
        then
            self.cardShakes[slotIndex] = nil
        end
    end
end


function BattleCardHUD:getCardShakeOffset(slotIndex)
    local shake =
        self.cardShakes
        and self.cardShakes[slotIndex]
        or nil

    if not shake then
        return 0
    end

    local duration =
        shake.duration
        or 0.30

    local p =
        math.max(
            0,
            math.min(
                1,
                (shake.timer or 0)
                /
                duration
            )
        )

    local fade =
        1 - p

    return
        math.sin(
            p
            *
            math.pi
            *
            8
        )
        *
        (self.cardShakeAmplitude or 10)
        *
        (shake.strong and 1.6 or 1)
        *
        fade
end


-- Karta nie mogla zostac zagrana: wraca do reki i dopiero PO
-- wyladowaniu wyraznie sie trzesie (wczesniej drzenie gaslo w locie).
-- reason == "respect": dodatkowo glos "Za malo respektu!".
function BattleCardHUD:rejectCard(slotIndex, reason)
    if reason == "respect" then
        self:startNotEnoughRespectCaption(self._playedReleaseX, self._playedReleaseY)
    end
    local returning = false
    if
        slotIndex
        and self._playedReleaseX
        and self._playedReleaseY
    then
        self.dragReturn = {
            slot = slotIndex,
            fromX = self._playedReleaseX,
            fromY = self._playedReleaseY,
            timer = 0,
            duration =
                self.dragReturnDuration
                or 0.18,
            shakeOnLand = true
        }
        returning = true
    end

    self._playedReleaseX = nil
    self._playedReleaseY = nil

    if not returning then
        self:startCardShake(slotIndex)
    end

    if reason == "respect" then
        self:playNotEnoughRespectVoice()
    end

    return true
end

-- Glos Izziego przy probie zagrania karty bez wystarczajacego respektu.
-- PL: za_malo_respektu.wav | EN: not_enough_respect.wav
-- Nie powtarza sie, dopoki poprzedni sie nie skonczy.
BattleCardHUD.NOT_ENOUGH_RESPECT_SECONDS = { PL = 1.802, EN = 1.959 }

function BattleCardHUD:playNotEnoughRespectVoice()
    local now = ElapsedTime or 0
    if now < (self.notEnoughRespectVoiceUntil or 0) then return end
    if isGameAudioEnabled and not isGameAudioEnabled() then return end
    local volume = getGameSfxVolume and getGameSfxVolume() or .8
    if volume <= 0 then return end
    local en = Localization and Localization.currentLanguage == "EN"
    local key = en and "not_enough_respect" or "za_malo_respektu"
    local ok,played = pcall(function()
        local clip = asset[key]
        if not clip then return false end
        if stopIzzyVoice then stopIzzyVoice() end
        sound(clip,volume,1,0,false)
        return true
    end)
    if ok and played then
        local seconds = BattleCardHUD.NOT_ENOUGH_RESPECT_SECONDS[en and "EN" or "PL"] or 2.0
        self.notEnoughRespectVoiceUntil = now + seconds
    end
end

------------------------------------------------
-- NAPIS "ZA MALO RESPEKTU!" / "NOT ENOUGH RESPECT!"
-- Pojawia sie (fade) w miejscu puszczenia karty, wielkosc jak napisy
-- Bolo (100), w niebieskim kolorze MAX z tarczy respektu. Potem odlatuje
-- lukiem do licznika respektu, maleje i rozplywa sie - jak +RSP
-- wpadajacy do puli (RespectHUD:drawFlyingGains).
------------------------------------------------
BattleCardHUD.RESPECT_CAPTION = {
    fadeIn = 0.25, hold = 0.55, travel = 0.60, dissolve = 0.25
}

function BattleCardHUD:startNotEnoughRespectCaption(x, y)
    local w,h = GAME_W or 2560, GAME_H or 1440
    self.notEnoughRespectFx = {
        startAt = ElapsedTime or 0,
        x = x or w * .5,
        y = y or h * .45
    }
end

function BattleCardHUD:drawNotEnoughRespectCaption()
    local fx = self.notEnoughRespectFx
    if not fx then return end
    local c = BattleCardHUD.RESPECT_CAPTION
    local age = (ElapsedTime or 0) - fx.startAt
    local flyAt = c.fadeIn + c.hold
    local total = flyAt + c.travel + c.dissolve
    if age < 0 or age >= total then
        self.notEnoughRespectFx = nil
        return
    end

    local w,h = GAME_W or 2560, GAME_H or 1440
    local en = Localization and Localization.currentLanguage == "EN"
    local line = en and "NOT ENOUGH RESPECT!" or "ZA MALO RESPEKTU!"

    pushStyle()
    font("VCROSDMono"); textMode(CENTER)

    -- Rozmiar startowy jak napisy Bolo; caly napis musi zmiescic sie w ekranie.
    local startSize = 100
    fontSize(startSize)
    local width = textSize(line)
    if width > w * .9 then startSize = startSize * w * .9 / width; fontSize(startSize); width = textSize(line) end
    local sx = math.max(width * .5 + 30, math.min(w - width * .5 - 30, fx.x))
    local sy = math.max(120, math.min(h - 120, fx.y))

    -- Cel: licznik respektu na tarczy. Dlugi napis maleje do malego,
    -- zeby "wpasc" w tarcze zamiast zaslonic HUD.
    local tx,ty = w * .5, h * .9
    local targetSize = 30
    if self.respectHUD and self.respectHUD.getCurrentNumberPosition then
        tx,ty = self.respectHUD:getCurrentNumberPosition()
    end

    local x,y,size,alpha = sx,sy,startSize,255
    if age < flyAt then
        alpha = 255 * math.min(1, age / c.fadeIn)
        size = startSize * (1 + .025 * math.sin(age * 5))
    elseif age < flyAt + c.travel then
        local p = (age - flyAt) / c.travel
        local e = 1 - (1 - p) ^ 3
        x = sx + (tx - sx) * e
        y = sy + (ty - sy) * e + math.sin(p * math.pi) * 55
        size = startSize + (targetSize - startSize) * p
    else
        local d = math.min(1, (age - flyAt - c.travel) / c.dissolve)
        x,y = tx,ty
        size = targetSize * (1 + .22 * d)
        alpha = 255 * (1 - d)
    end

    fontSize(size)
    local o = math.max(2, 5 * size / 100)
    fill(0, 0, 0, alpha)
    for _,off in ipairs({{-o,0},{o,0},{0,-o},{0,o}}) do text(line, x + off[1], y + off[2]) end
    fill(20, 70, 235, alpha)
    text(line, x, y)
    popStyle()
end

-- Wyladowanie karty po rejectCard: mocniejsze i dluzsze drzenie.
function BattleCardHUD:finishDragReturn()
    local r = self.dragReturn
    self.dragReturn = nil
    if r and r.shakeOnLand and r.slot then
        self:startCardShake(r.slot)
        local shake = self.cardShakes and self.cardShakes[r.slot]
        if shake then shake.duration = 0.45; shake.strong = true end
    end
end


function BattleCardHUD:update(dt)

    -- Swiat ma dt=0 podczas modala, ale sam UI nadal animuje fade i lot kart.
    local realDt = DeltaTime or dt or 0
    self.handIdleTime = (self.handIdleTime or 0) + math.max(0, realDt or 0)
    self:updateStageEndExit(realDt)
    self:updateDiscardModal(realDt)

    if
        self.cardsUsedPulseTimer
        and self.cardsUsedPulseTimer > 0
    then
        self.cardsUsedPulseTimer =
            math.max(
                0,
                self.cardsUsedPulseTimer
                -
                (dt or 0)
            )
    end
    dt = dt or DeltaTime or 0
    self.tacticalPulseTime = (self.tacticalPulseTime or 0) + dt
    self:updateTacticalExitFx(realDt)
    self:updateCardUpgradeFx(realDt)

    for heroId,timer in pairs(self.heroHPPulseTimers or {}) do
        self.heroHPPulseTimers[heroId] = math.max(0,timer-dt)
    end

    self:updatePendingCards(dt)
    self:updateFreeRespectBurst(dt)
    self:updateCombatRespectDrop(dt)
    self:updateCombatCooldownDrop(dt)
    self:updateCooldownHitPixels(dt)
    self:updateHandTransition(dt)
    self:updateHandVisuals(self.discardModalActive and realDt or dt)
    self:updateCardShakes(self.discardModalActive and realDt or dt)

    for heroId,timer in pairs(self.heroDamagePulseTimers or {}) do
        timer = math.max(0,(timer or 0) - dt)
        self.heroDamagePulseTimers[heroId] = timer
    end

    if self.dragReturn then
        self.dragReturn.timer =
            (self.dragReturn.timer or 0) + dt

        if
            self.dragReturn.timer
            >=
            (self.dragReturn.duration or self.dragReturnDuration or 0.18)
        then
            self:finishDragReturn()
        end
    end

    if self.deckManager and self.deckManager.update then
        self.deckManager:update(dt)
    end

    if (self.teamCooldownRemaining or 0) > 0 then
        self.teamCooldownRemaining = math.max(0, self.teamCooldownRemaining - dt)
    end

    if self.touchSlot then
        self.touchTimer = self.touchTimer + dt

        if
            not self.touchHoldActive
            and not self.dragActive
            and
            self.touchTimer >= self.holdDelay
        then
            self.touchHoldActive = true

            self.preview = {
                slot = self.touchSlot,
                phase = "rising",
                progress = 0,
                timer = 0
            }
        end
    end

    if self.preview then
        local p = self.preview

        if p.phase == "rising" then
            p.progress = math.min(1, p.progress + dt / self.previewRiseDuration)

            if p.progress >= 1 then
                p.phase = "held"
                p.progress = 1
            end

        elseif p.phase == "linger" then
            p.timer = (p.timer or 0) + dt

            if p.timer >= self.previewReturnDelay then
                p.phase = "returning"
                p.progress = 1
            end

        elseif p.phase == "returning" then
            p.progress = math.max(0, p.progress - dt / self.previewReturnDuration)

            if p.progress <= 0 then
                self.preview = nil
            end
        end
    end
end

function BattleCardHUD:contains(slotIndex, px, py)
    return self:containsVisualCard(slotIndex, px, py)
end

function BattleCardHUD:getSlotAtTouch(px, py)
    -- Przy zachodzacych kartach najpierw sprawdzamy te blizej srodka,
    -- czyli wizualnie bardziej "na wierzchu".
    local order = self:getHandSize() == 8 and {4,5,3,6,2,7,1,8} or {4,3,5,2,6,1,7}

    for _,slotIndex in ipairs(order) do
        if self:contains(slotIndex, px, py) then
            local card =
                self.deckManager
                and self.deckManager:getHandCard(slotIndex)
                or nil

            if card then
                return slotIndex
            end
        end
    end

    return nil
end

function BattleCardHUD:affinityToLocalY(y)
    return self.CARD_H - y
end

function BattleCardHUD:getRectFromAffinity(x1, y1, x2, y2)
    return x1, self.CARD_H - y2, x2 - x1, y2 - y1
end

-- Android: dobrany rozmiar napisu zapamietany (szukanie w kazdej klatce
-- zjadalo ~60% czasu na kartach HERO).
local FIT_CACHE, FIT_COUNT = {}, 0

function BattleCardHUD:drawCenteredTextFitted(txt, cx, cy, maxW, maxH, startSize, minSize, col)
    pushStyle()
    font(self.fontName)
    textMode(CENTER)

    local chosen, key = nil, nil
    if ANDROID_PLAIN_CARDS then
        key = tostring(txt) .. "|" .. maxW .. "|" .. maxH .. "|" .. startSize .. "|" .. minSize .. "|" .. tostring(self.fontName)
        chosen = FIT_CACHE[key]
    end

    if not chosen then
        chosen = minSize
        for size = startSize, minSize, -1 do
            fontSize(size)
            local w, h = textSize(txt)

            if w <= maxW and h <= maxH then
                chosen = size
                break
            end
        end
        if key then
            if FIT_COUNT > 4000 then FIT_CACHE, FIT_COUNT = {}, 0 end
            FIT_CACHE[key] = chosen
            FIT_COUNT = FIT_COUNT + 1
        end
    end

    fontSize(chosen)
    fill(col.r, col.g, col.b, col.a or 255)
    text(txt, cx, cy)
    popStyle()
end

function BattleCardHUD:drawTextInBox(txt, x1, y1, x2, y2, startSize, minSize, col)
    local rx, ry, rw, rh =
        self:getRectFromAffinity(x1, y1, x2, y2)

    self:drawCenteredTextFitted(
        txt,
        rx + rw * 0.5,
        ry + rh * 0.5,
        rw,
        rh,
        startSize,
        minSize,
        col
    )
end

function BattleCardHUD:drawRotatedLabel(txt, centerX, centerYFromTop, size, col)
    pushStyle()
    pushMatrix()

    translate(
        centerX,
        self:affinityToLocalY(centerYFromTop)
    )

    rotate(-90)

    font(self.fontName)
    fontSize(size)
    fill(col.r, col.g, col.b, col.a or 255)
    textMode(CENTER)
    text(txt, 0, 0)

    popMatrix()
    popStyle()
end


------------------------------------------------
-- BLEED CARDS V2
-- Wspolny layout 259.7 x 371.1, renderowany w CARD_W x CARD_H.
------------------------------------------------

function BattleCardHUD:isBleedHeroId(heroId)
    return
        heroId == "krakowiak"
        or heroId == "wariat"
end


function BattleCardHUD:getAssetByName(name)
    if not asset or not name then
        return nil
    end

    local ok, result =
        pcall(
            function()
                return asset[name]
            end
        )

    if ok then
        return result
    end

    return nil
end


function BattleCardHUD:drawProceduralHeroBackground(bandColor)
    local cardW = self.CARD_W or 260
    local cardH = self.CARD_H or 372
    local bandH = 36
    local pixelSize = 24

    pushStyle()
    rectMode(CORNER)
    noStroke()

    -- Jasna baza / stabilny pixel pattern.
    if ANDROID_PLAIN_CARDS then fill(246,238,214,255) else fill(239,239,239,255) end
    rect(2,2,cardW-4,cardH-4)  -- EDGE FIX: base inset 2 px, so it never shows as a white fringe outside the tiles/band

    local bodyTop = cardH - bandH
    local shades = {214,219,223,228,233,238,242}
    local y,row = 0,0

    while (not ANDROID_PLAIN_CARDS) and y < bodyTop do
        local tileH = math.min(pixelSize, bodyTop-y)
        local x,col = 0,0

        while x < cardW do
            local tileW = math.min(pixelSize, cardW-x)
            local seed = col*37 + row*53 + col*row*11
            local s = shades[(seed % #shades)+1]
            fill(s,s,s,255)
            rect(x,y,tileW,tileH)
            x = x + pixelSize
            col = col + 1
        end

        y = y + pixelSize
        row = row + 1
    end

    -- Delikatne pionowe refleksy z zaakceptowanego prototypu.
    if not ANDROID_PLAIN_CARDS then
        fill(255,255,255,92)
        rect(72.8 - 12.5, 2, 25, cardH-4)

        fill(255,255,255,64)
        rect(131 - 34, 2, 68, cardH-4)
    end

    font(self.fontName or "VCROSDMono")
    textMode(CENTER)
    fontSize(60)
    fill(0,0,0,43)

    local centerX = cardW * 0.5
    local centerY = cardH * 0.5
    local lineOffset = (60 + 19) * 0.5
    
    

    -- Pasek klasy. Celowo BEZ gwiazdki.
    rectMode(CORNER)  -- CODEA FIX: nowa Codea po textMode(CENTER) rysowala rect od srodka
    fill(bandColor)
    rect(0, cardH-bandH, cardW, bandH)

    popStyle()
    return true
end

function BattleCardHUD:drawBleedBackground()
    return self:drawProceduralHeroBackground(color(255,0,12))
end


function BattleCardHUD:drawBleedTextBox(
    txt,
    cx,
    cyFromTop,
    boxW,
    boxH,
    startSize,
    minSize,
    col
)
    self:drawCenteredTextFitted(
        string.upper(txt or ""),
        cx,
        self:affinityToLocalY(cyFromTop),
        boxW,
        boxH,
        startSize,
        minSize,
        col
    )
end


-- Delikatny obrys 2 px dla liczb statystyk HERO.
function BattleCardHUD:drawBleedOutlinedTextBox(
    txt,
    cx,
    cyFromTop,
    boxW,
    boxH,
    startSize,
    minSize,
    col
)
    local outline = color(0, 0, 0, 150)
    local d = 2

    self:drawBleedTextBox(txt, cx-d, cyFromTop, boxW, boxH, startSize, minSize, outline)
    self:drawBleedTextBox(txt, cx+d, cyFromTop, boxW, boxH, startSize, minSize, outline)
    self:drawBleedTextBox(txt, cx, cyFromTop-d, boxW, boxH, startSize, minSize, outline)
    self:drawBleedTextBox(txt, cx, cyFromTop+d, boxW, boxH, startSize, minSize, outline)

    self:drawBleedTextBox(txt, cx, cyFromTop, boxW, boxH, startSize, minSize, col)
end


function BattleCardHUD:drawBleedBranchLabel()
    self:drawBleedOutlinedTextBox(
        "BLEED",
        129.8,
        339.1,
        199,
        39,
        42,
        28,
        color(255, 75, 75)
    )
end


function BattleCardHUD:drawBleedImage(img, overlayText)
    if not img then
        return
    end

    pushStyle()
    spriteMode(CENTER)
    tint(255, 255, 255, 255)

    sprite(
        img,
        79.5,
        self:affinityToLocalY(121.0),
        115,
        155
    )

    noTint()
    popStyle()

    if overlayText and overlayText ~= "" then
        -- HERO X2: bialy napis z czarnym outline 2 px.
        if string.upper(tostring(overlayText)) == "X2" then
            self:drawBleedOutlinedTextBox(
                overlayText,
                79.5,
                121.0,
                102,
                58,
                54,
                28,
                color(255, 255, 255)
            )
        else
            self:drawBleedTextBox(
                overlayText,
                79.5,
                121.0,
                102,
                58,
                54,
                28,
                color(255, 255, 255)
            )
        end
    end
end


function BattleCardHUD:drawBleedRespect(value)
    self:drawBleedTextBox(
        tostring(value or 0),
        195.9,
        133.9,
        35,
        49,
        92,
        48,
        color(90, 215, 255)
    )
end


-- HERO CARD TEST:
-- stare pole RESPECT pokazuje teraz MAX HP (zielone),
-- a koszt RESPECT jest duza jasnoniebieska liczba na portrecie.
function BattleCardHUD:getHeroBaseMaxHP(hero)
    if not hero then
        return 0
    end

    if hero.health ~= nil then
        return tonumber(hero.health) or 0
    end

    if hero.maxHP ~= nil then
        return tonumber(hero.maxHP) or 0
    end

    if HeroInfoData and HeroInfoData.get then
        local info = HeroInfoData.get(hero.id)
        if info and info.hp ~= nil then
            return tonumber(info.hp) or 0
        end
    end

    if HeroRoster and HeroRoster.data and HeroRoster.data[hero.id] then
        local roster = HeroRoster.data[hero.id]
        return tonumber(
            roster.maxHP
            or roster.hp
            or roster.health
            or 0
        ) or 0
    end

    return 0
end

function BattleCardHUD:getLiveHeroMaxHPDisplay(hero)
    local baseHP = self:getHeroBaseMaxHP(hero)

    local up =
        getPermanentClassUpgrade
        and getPermanentClassUpgrade(hero and hero.id or nil)
        or nil

    local flatHP = up and (up.maxHP or 0) or 0
    local arenaFlatHP =
        up and (up.arenaFlatMaxHP or 0)
        or 0

    local hpMultiplier =
        up and (up.hpMultiplier or 1)
        or 1

    local value =
        (baseHP + flatHP)
        * hpMultiplier
        + arenaFlatHP

    value = math.ceil(value - 0.000001)

    return tostring(value)
end

function BattleCardHUD:getHeroHPPulseScale(hero, displayKey)
    if not hero or not hero.id then
        return 1
    end

    self.heroHPDisplayCache = self.heroHPDisplayCache or {}
    self.heroHPPulseTimers = self.heroHPPulseTimers or {}

    local old = self.heroHPDisplayCache[hero.id]

    if old == nil then
        self.heroHPDisplayCache[hero.id] = displayKey
    elseif old ~= displayKey then
        self.heroHPDisplayCache[hero.id] = displayKey
        self.heroHPPulseTimers[hero.id] = self.heroDamagePulseDuration or 0.46
    end

    local timer = self.heroHPPulseTimers[hero.id] or 0
    if timer <= 0 then
        return 1
    end

    local duration = self.heroDamagePulseDuration or 0.46
    local elapsed = 1 - math.max(0, math.min(1, timer / duration))
    local bump = math.sin(elapsed * math.pi)

    return 1 + bump * (self.heroDamagePulseScale or 0.24)
end

function BattleCardHUD:drawHeroHP(hero)
    local hpText = self:getLiveHeroMaxHPDisplay(hero)
    local pulse = self:getHeroHPPulseScale(hero, hpText)

    local cx = 195.9
    local cy = self:affinityToLocalY(147.15)

    pushMatrix()
    translate(cx, cy)
    scale(pulse)
    translate(-cx, -cy)

    self:drawBleedOutlinedTextBox(
        hpText,
        195.9,
        147.15,
        62,
        49,
        92,
        42,
        color(70, 220, 95)
    )

    popMatrix()
end

function BattleCardHUD:drawHeroRespectOnPortrait(value)
    -- RESPECT wraca do prawej kolumny statystyk:
    -- DAMAGE -> HP -> RESPECT.
    self:drawBleedOutlinedTextBox(
        tostring(value or 0),
        195.9,
        211.15,
        62,
        49,
        92,
        42,
        color(20, 70, 235)
    )
end


function BattleCardHUD:drawBleedSingleDamage(value)
    self:drawBleedOutlinedTextBox(
        tostring(value or 0),
        195.9,
        75.8,
        77.3,
        49.2,
        108,
        56,
        color(255, 70, 70)
    )
end


function BattleCardHUD:drawBleedDoubleInfo(topText, bottomText)
    self:drawBleedOutlinedTextBox(
        tostring(topText or ""),
        195.9,
        59.0,
        43.2,
        30.3,
        68,
        36,
        color(255, 70, 70)
    )

    self:drawBleedOutlinedTextBox(
        tostring(bottomText or ""),
        195.9,
        95.0,
        39.8,
        25.3,
        54,
        28,
        color(255, 70, 70)
    )
end


function BattleCardHUD:drawBleedHeroName(name)
    -- Jednolinijkowa nazwa HERO.
    self:drawBleedTextBox(
        name,
        129.8,
        268.6,
        227,
        45.2,
        76,
        36,
        color(0, 0, 0)
    )
end


function BattleCardHUD:drawBleedTwoLineName(line1, line2)
    self:drawBleedTextBox(
        line1,
        129.8,
        224.6,
        220,
        29.6,
        29,
        15,
        color(0, 0, 0)
    )

    self:drawBleedTextBox(
        line2,
        129.8,
        268.6,
        220,
        29.6,
        29,
        15,
        color(0, 0, 0)
    )
end


------------------------------------------------
-- LIVE DAMAGE HERO CARD
-- Pokazuje tylko trwale ACTION Tier II/III.
-- Krotkie EFFECT 10 SEK. nie zmieniaja liczby na karcie.
------------------------------------------------
function BattleCardHUD:getHeroBaseHitDisplay(hero)
    if not hero then
        return 0, nil
    end

    -- Combo / serie: upgrade DAMAGE dotyczy kazdego hitu osobno.
    if hero.id == "alberto" then
        return 15, "X2"
    end

    if hero.id == "wariat" then
        return 10, "X2"
    end

    if hero.id == "szajba" then
        return 25, "X2"
    end

    if hero.id == "ojciec" then
        return 7, "X3"
    end

    if hero.id == "franco" then
        return tonumber(hero.damage) or 16, "AOE"
    end

    return tonumber(hero.damage) or 0, nil
end

function BattleCardHUD:getLiveHeroTotalDamageDisplay(hero)
    if not hero then
        return "0"
    end

    local hitCount = 1
    if hero.id == "alberto" or hero.id == "szajba" then
        hitCount = 2
    elseif hero.id == "wariat" then
        hitCount = 2
    elseif hero.id == "ojciec" then
        hitCount = 3
    end

    local baseTotal = tonumber(hero.damage) or 0
    local up = getPermanentClassUpgrade and getPermanentClassUpgrade(hero.id) or nil
    local flat = up and (up.flatDamage or 0) or 0
    local arenaFlat = up and (up.arenaFlatDamage or 0) or 0
    local mult = up and (up.damageMultiplier or 1) or 1

    local value =
        (baseTotal + flat * hitCount)
        * mult
        + arenaFlat * hitCount
    value = math.floor(value + 0.5)

    return tostring(value)
end

function BattleCardHUD:getLiveHeroDamageDisplay(hero)
    local baseHit, sub = self:getHeroBaseHitDisplay(hero)

    local up = nil
    if getPermanentClassUpgrade then
        up = getPermanentClassUpgrade(hero and hero.id or nil)
    end

    local flat = up and (up.flatDamage or 0) or 0
    local arenaFlat = up and (up.arenaFlatDamage or 0) or 0
    local mult = up and (up.damageMultiplier or 1) or 1

    local value =
        (baseHit + flat)
        * mult
        + arenaFlat
    value = math.floor(value + 0.5)

    return tostring(value), sub
end

function BattleCardHUD:getHeroDamagePulseScale(hero, displayKey)
    if not hero or not hero.id then
        return 1
    end

    self.heroDamageDisplayCache = self.heroDamageDisplayCache or {}
    self.heroDamagePulseTimers = self.heroDamagePulseTimers or {}

    local old = self.heroDamageDisplayCache[hero.id]

    -- Pierwsze narysowanie tylko zapamietuje wartosc.
    if old == nil then
        self.heroDamageDisplayCache[hero.id] = displayKey
    elseif old ~= displayKey then
        self.heroDamageDisplayCache[hero.id] = displayKey
        self.heroDamagePulseTimers[hero.id] = self.heroDamagePulseDuration or 0.46
    end

    local timer = self.heroDamagePulseTimers[hero.id] or 0
    if timer <= 0 then
        return 1
    end

    local duration = self.heroDamagePulseDuration or 0.46
    local elapsed = 1 - math.max(0, math.min(1, timer / duration))
    local bump = math.sin(elapsed * math.pi)

    return 1 + bump * (self.heroDamagePulseScale or 0.24)
end

function BattleCardHUD:drawLiveHeroSingleDamage(hero, value)
    local key = tostring(value or "")
    local pulse = self:getHeroDamagePulseScale(hero, key)
    local cx = 195.9
    local cy = self:affinityToLocalY(75.8)

    pushMatrix()
    translate(cx, cy)
    scale(pulse)
    translate(-cx, -cy)
    self:drawBleedSingleDamage(value)
    popMatrix()
end

function BattleCardHUD:drawLiveHeroDoubleInfo(hero, topText, bottomText)
    local key = tostring(topText or "") .. "|" .. tostring(bottomText or "")
    local pulse = self:getHeroDamagePulseScale(hero, key)

    -- Pulsuje tylko zmieniajaca sie wartosc DMG, nie X2/X3/AOE.
    local cx = 195.9
    local cy = self:affinityToLocalY(59.0)

    pushMatrix()
    translate(cx, cy)
    scale(pulse)
    translate(-cx, -cy)
    self:drawBleedOutlinedTextBox(
        tostring(topText or ""),
        195.9,
        59.0,
        43.2,
        30.3,
        68,
        36,
        color(255,70,70)
    )
    popMatrix()

    self:drawBleedOutlinedTextBox(
        tostring(bottomText or ""),
        195.9,
        95.0,
        39.8,
        25.3,
        54,
        28,
        color(255,70,70)
    )
end

function BattleCardHUD:getBleedHeroAttackDisplay(hero)
    return self:getLiveHeroDamageDisplay(hero)
end


function BattleCardHUD:drawBleedHeroCard(hero, summonOverlay, respectCost)
    if not hero then
        return
    end

    self:drawBleedBackground()

    local img =
        HeroCardTestData
        and HeroCardTestData.resolveAsset(hero.spriteCandidates)
        or nil

    self:drawBleedImage(
        img,
        summonOverlay
    )

    local top, sub =
        self:getBleedHeroAttackDisplay(hero)

    if sub then
        self:drawLiveHeroDoubleInfo(
            hero,
            top,
            sub
        )
    else
        self:drawLiveHeroSingleDamage(
            hero,
            top
        )
    end

    self:drawHeroHP(hero)
    self:drawHeroRespectOnPortrait(
        respectCost
        or hero.respect
        or 0
    )

    self:drawBleedHeroName(
        hero.displayName
        or hero.id
        or ""
    )

    self:drawBleedBranchLabel()
end


function BattleCardHUD:drawBleedEffectCard(def)
    if not def then
        return
    end

    self:drawBleedBackground()

    local img =
        self:getAssetByName(
            def.iconAsset
        )

    -- Blood icons korzystaja z tego samego obszaru co portret HERO.
    self:drawBleedImage(
        img,
        nil
    )

    local layout =
        def.bleedLayout
        or {}

    self:drawBleedDoubleInfo(
        layout.effect or "",
        layout.sub or ""
    )

    self:drawBleedRespect(
        def.respectCost or 0
    )

    local language =
        (
            Localization
            and Localization.currentLanguage
        )
        or "PL"

    local copy =
        def[language]
        or def.PL
        or def.EN
        or {}

    self:drawBleedTwoLineName(
        copy.title or "",
        copy.line2 or ""
    )

    self:drawBleedBranchLabel()
end




------------------------------------------------
-- RANGED CARDS V1
------------------------------------------------

function BattleCardHUD:isRangedHeroId(heroId)
    return
        heroId == "sebix"
        or heroId == "ojciec"
        or heroId == "franco"
end


function BattleCardHUD:drawRangedBackground()
    return self:drawProceduralHeroBackground(color(255,181,0))
end


function BattleCardHUD:drawRangedBranchLabel()
    self:drawBleedOutlinedTextBox(
        "RANGED",
        129.8,
        339.1,
        199,
        39,
        42,
        28,
        color(255, 225, 80)
    )
end


function BattleCardHUD:getRangedHeroAttackDisplay(hero)
    return self:getLiveHeroDamageDisplay(hero)
end


function BattleCardHUD:drawRangedHeroCard(hero, summonOverlay, respectCost)
    if not hero then
        return
    end

    self:drawRangedBackground()

    local img =
        HeroCardTestData
        and HeroCardTestData.resolveAsset(
            hero.spriteCandidates
        )
        or nil

    self:drawBleedImage(
        img,
        summonOverlay
    )

    local top, sub =
        self:getRangedHeroAttackDisplay(
            hero
        )

    if sub then
        self:drawLiveHeroDoubleInfo(
            hero,
            top,
            sub
        )
    else
        self:drawLiveHeroSingleDamage(
            hero,
            top
        )
    end

    self:drawHeroHP(hero)
    self:drawHeroRespectOnPortrait(
        respectCost
        or hero.respect
        or 0
    )

    self:drawBleedHeroName(
        hero.displayName
        or hero.id
        or ""
    )

    self:drawRangedBranchLabel()
end


function BattleCardHUD:drawRangedEffectCard(def)
    if not def then
        return
    end

    self:drawRangedBackground()

    local img =
        def.iconAsset
        and self:getAssetByName(
            def.iconAsset
        )
        or nil

    if img then
        self:drawBleedImage(
            img,
            nil
        )
    end

    local layout =
        def.rangeLayout
        or {}

    -- Standardowy duzy parametr po prawej.
    -- Dla NA BUTELKI i ARTYLERII to po prostu duze "10S".
    if
        layout.sub
        and layout.sub ~= ""
    then
        self:drawBleedDoubleInfo(
            layout.effect or "",
            layout.sub or ""
        )
    else
        self:drawBleedSingleDamage(
            layout.effect or ""
        )
    end

    self:drawBleedRespect(
        def.respectCost or 0
    )

    local language =
        (
            Localization
            and Localization.currentLanguage
        )
        or "PL"

    local copy =
        def[language]
        or def.PL
        or def.EN
        or {}

    if
        copy.line2
        and copy.line2 ~= ""
    then
        self:drawBleedTwoLineName(
            copy.title or "",
            copy.line2 or ""
        )
    else
        self:drawBleedHeroName(
            copy.title or ""
        )
    end

    self:drawRangedBranchLabel()
end




------------------------------------------------
-- SUPPORT HERO CARDS V1
-- MARIA / ANNA
------------------------------------------------

function BattleCardHUD:isSupportHeroId(heroId)
    return
        heroId == "maria"
        or heroId == "anna"
end


function BattleCardHUD:drawSupportBackground()
    return self:drawProceduralHeroBackground(color(99,13,79))
end


function BattleCardHUD:drawSupportBranchLabel()
    self:drawBleedOutlinedTextBox(
        "SUPPORT",
        129.8,
        339.1,
        199,
        39,
        42,
        28,
        color(190, 100, 255)
    )
end


function BattleCardHUD:getSupportHeroMainText(hero)
    if not hero then
        return ""
    end

    if hero.id == "maria" then
        return "HP"
    end

    if hero.id == "anna" then
        return "SUP"
    end

    return ""
end


function BattleCardHUD:drawSupportHeroCard(
    hero,
    summonOverlay,
    respectCost
)
    if not hero then
        return
    end

    self:drawSupportBackground()

    local img =
        HeroCardTestData
        and HeroCardTestData.resolveAsset(
            hero.spriteCandidates
        )
        or nil

    self:drawBleedImage(
        img,
        summonOverlay
    )

    -- Zamiast pola DAMAGE:
    -- MARIA = HP
    -- ANNA  = SUP
    self:drawBleedSingleDamage(
        self:getSupportHeroMainText(hero)
    )

    self:drawHeroHP(hero)
    self:drawHeroRespectOnPortrait(
        respectCost
        or hero.respect
        or 0
    )

    self:drawBleedHeroName(
        hero.displayName
        or hero.id
        or ""
    )

    self:drawSupportBranchLabel()
end


------------------------------------------------
-- TANK CARDS V1
------------------------------------------------

function BattleCardHUD:isTankHeroId(heroId)
    return heroId == "sasha" or heroId == "szajba"
end

function BattleCardHUD:drawTankBackground()
    return self:drawProceduralHeroBackground(color(1,88,0))
end


function BattleCardHUD:drawTankBranchLabel()self:drawBleedOutlinedTextBox(
        "TANK",129.8,339.1,199,39,42,28,color(80, 220, 110)
    )
end

function BattleCardHUD:drawTankHeroCard(hero,summonOverlay,respectCost)
    if not hero then return end
    self:drawTankBackground()
    local img = HeroCardTestData and HeroCardTestData.resolveAsset(hero.spriteCandidates) or nil
    self:drawBleedImage(img,summonOverlay)
    local damageText = self:getLiveHeroTotalDamageDisplay(hero)
    self:drawLiveHeroSingleDamage(hero,damageText)
    self:drawHeroHP(hero)
    self:drawHeroRespectOnPortrait(respectCost or hero.respect or 0)
    self:drawBleedHeroName(hero.displayName or hero.id or "")
    self:drawTankBranchLabel()
end

function BattleCardHUD:drawTankEffectCard(def)
    if not def then return end
    self:drawTankBackground()
    local img = def.iconAsset and self:getAssetByName(def.iconAsset) or nil
    if img then self:drawBleedImage(img,nil) end

    local layout = def.tankLayout or {}
    self:drawBleedDoubleInfo(layout.effect or "",layout.sub or "")
    self:drawBleedRespect(def.respectCost or 0)

    local language=(Localization and Localization.currentLanguage) or "PL"
    local copy=def[language] or def.PL or def.EN or {}
    self:drawBleedTwoLineName(copy.title or "",copy.line2 or "")

    if layout.duration and layout.duration ~= "" then
        self:drawBleedTextBox(layout.duration,195.9,94.0,70,22,22,12,color(255,255,255))
    end

    self:drawTankBranchLabel()
end

------------------------------------------------
-- MELEE CARDS V1
------------------------------------------------

function BattleCardHUD:isMeleeHeroId(heroId)
    return heroId == "chudy" or heroId == "alberto" or heroId == "jobless"
end

function BattleCardHUD:drawMeleeBackground()
    return self:drawProceduralHeroBackground(color(13,13,99))
end


function BattleCardHUD:drawMeleeBranchLabel()
    self:drawBleedOutlinedTextBox(
        "MELEE",129.8,339.1,199,39,42,28,color(90, 170, 255)
    )
end

function BattleCardHUD:drawMeleeHeroCard(hero,summonOverlay,respectCost)
    if not hero then return end
    self:drawMeleeBackground()
    local img = HeroCardTestData and HeroCardTestData.resolveAsset(hero.spriteCandidates) or nil
    self:drawBleedImage(img,summonOverlay)
    local damageText = self:getLiveHeroTotalDamageDisplay(hero)
    self:drawLiveHeroSingleDamage(hero,damageText)
    self:drawHeroHP(hero)
    self:drawHeroRespectOnPortrait(respectCost or hero.respect or 0)
    self:drawBleedHeroName(hero.displayName or hero.id or "")
    self:drawMeleeBranchLabel()
end

function BattleCardHUD:drawMeleeEffectCard(def)
    if not def then return end
    self:drawMeleeBackground()

    local img = def.iconAsset and self:getAssetByName(def.iconAsset) or nil
    if img then
        self:drawBleedImage(img,nil)
    elseif def.PL and def.PL.title == "+2" then
        -- Brak finalnego assetu +2: tymczasowo duzy symbol w polu grafiki.
        self:drawBleedTextBox("+2",79.5,91.0,108,90,72,36,color(255,255,255))
    end

    local layout = def.meleeLayout or {}
    self:drawBleedDoubleInfo(layout.effect or "",layout.sub or "")
    self:drawBleedRespect(def.respectCost or 0)

    local language=(Localization and Localization.currentLanguage) or "PL"
    local copy=def[language] or def.PL or def.EN or {}
    self:drawBleedTwoLineName(copy.title or "",copy.line2 or "")

    -- KNOCKOUT ma jeszcze czas 20 SEC. - maly dopisek pod gornymi statami.
    if layout.duration and layout.duration ~= "" then
        self:drawBleedTextBox(layout.duration,195.9,94.0,70,22,22,12,color(255,255,255))
    end

    self:drawMeleeBranchLabel()
end

function BattleCardHUD:drawHeroSprite(hero)
    local spriteAsset =
        HeroCardTestData
        and
        HeroCardTestData.resolveAsset(hero.spriteCandidates)
        or
        nil

    if spriteAsset then
        pushStyle()
        spriteMode(CENTER)
        tint(255, 255, 255, 255)
        sprite(
            spriteAsset,
            96,
            self:affinityToLocalY(108.1),
            116,
            158
        )
        noTint()
        popStyle()
    end
end

function BattleCardHUD:drawClassLabel(hero)
    if ANDROID_PLAIN_CARDS then return end
    local label = string.upper(hero.className or "HERO")
    self:drawCenteredTextFitted(
        label, 125.0, self:affinityToLocalY(294.2),
        166, 42, 34, 20, color(252, 229, 101)
    )
end

function BattleCardHUD:drawHeroCardFace(heroId, button)
    local hero =
        HeroCardTestData
        and
        HeroCardTestData.getHero(heroId)
        or
        nil

    if not hero then
        return
    end

    -- Widoczny koszt musi korzystac z tej samej logiki co faktyczne pobranie RESPECT.
    -- Dzieki temu BUILD RESPECT -1 aktualizuje cyfre na karcie od razu i przez caly run.
    local visibleRespectCost =
        getHeroRespectCost
        and getHeroRespectCost(heroId)
        or hero.respect

    -- SUPPORT: MARIA / ANNA.
    if self:isSupportHeroId(heroId) then
        self:drawSupportHeroCard(
            hero,
            nil,
            visibleRespectCost
        )
        return
    end

    -- TANK: SASHA / JANKY.
    if self:isTankHeroId(heroId) then
        self:drawTankHeroCard(
            hero,
            nil,
            visibleRespectCost
        )
        return
    end

    -- RANGED: SEBIX / FATHER / FRANCO.
    if self:isRangedHeroId(heroId) then
        self:drawRangedHeroCard(
            hero,
            nil,
            visibleRespectCost
        )
        return
    end

    -- Nowy testowy layout tylko dla HERO z brancha BLEED.
    if self:isBleedHeroId(heroId) then
        self:drawBleedHeroCard(
            hero,
            nil,
            visibleRespectCost
        )
        return
    end

    -- Nowy layout dla HERO z brancha MELEE.
    if self:isMeleeHeroId(heroId) then
        self:drawMeleeHeroCard(
            hero,
            nil,
            visibleRespectCost
        )
        return
    end

    local bg =
        HeroCardTestData.resolveAsset({
            "hero_card_black",
            "hero_card_black_png"
        })

    if bg then
        pushStyle()
        spriteMode(CORNER)
        tint(255, 255, 255, 255)
        sprite(bg, 0, 0, self.CARD_W, self.CARD_H)
        noTint()
        popStyle()
    else
        -- Bezpieczny fallback: nigdy nie wracamy do starych card_*.png,
        -- bo maja wrysowane stare kwadraty TEAM.
        pushStyle()
        rectMode(CORNER)
        stroke(252, 229, 101, 255)
        strokeWidth(5)
        fill(8, 8, 12, 255)
        rect(0, 0, self.CARD_W, self.CARD_H)
        popStyle()
    end

    self:drawHeroSprite(hero)

    local damageText =
        hero.damageText
        or
        tostring(hero.damage or 0)

    -- DAMAGE: liczba jest ok. 2x wieksza wizualnie.
    -- Usuniety zostal stary pionowy napis DMG.
    self:drawCenteredTextFitted(
        damageText,
        169.0,
        self:affinityToLocalY(62.6),
        112,
        58,
        60,
        28,
        color(255, 0, 0)
    )

    self:drawRotatedLabel("RESPECT", 216.2, 131.8, 15, color(255, 255, 255))
    self:drawRotatedLabel("CLASS", 216.2, 294.2, 15, color(255, 255, 255))

    self:drawCenteredTextFitted(
        tostring(visibleRespectCost or 0),
        177.6,
        self:affinityToLocalY(131.8),
        72,
        70,
        66,
        30,
        color(255, 255, 255)
    )

    self:drawTextInBox(
        string.upper(hero.displayName or hero.id),
        35.4,
        191.5,
        224.2,
        235.3,
        42,
        18,
        color(255, 255, 255)
    )

    pushStyle()
    rectMode(CORNER)
    noStroke()
    fill(252, 229, 101, 255)

    local barX, barY, barW, barH =
        self:getRectFromAffinity(
            39.1,
            246.0,
            220.5,
            257.6
        )

    rect(barX, barY, barW, barH)
    popStyle()

    self:drawClassLabel(hero)

end

function BattleCardHUD:wrapWords(textValue, maxW, fontSizeValue)
    pushStyle()
    font(self.fontName)
    fontSize(fontSizeValue)

    local words = {}
    for word in string.gmatch(textValue or "", "%S+") do
        table.insert(words, word)
    end

    local lines = {}
    local current = ""

    for _, word in ipairs(words) do
        local candidate =
            current == ""
            and word
            or
            (current .. " " .. word)

        local w = textSize(candidate)

        if w <= maxW or current == "" then
            current = candidate
        else
            table.insert(lines, current)
            current = word
        end
    end

    if current ~= "" then
        table.insert(lines, current)
    end

    popStyle()
    return lines
end

function BattleCardHUD:getSimpleCardBackgroundName(cardId)

    local def =
        BlueCardTestData
        and BlueCardTestData.cards
        and BlueCardTestData.cards[cardId]
        or nil

    -- Wszystkie darmowe karty specjalne uzywaja zlotej ramki.
    if
        def
        and (
            def.freeRespectCard == true
            or def.freeActionCard == true
        )
    then
        return "cards_icon_bg_free"
    end

    local className = nil

    if string.find(cardId or "", "^ranged_") then
        className = "RANGED"
    elseif string.find(cardId or "", "^melee_") then
        className = "MELEE"
    elseif string.find(cardId or "", "^support_") then
        className = "SUPPORT"
    elseif string.find(cardId or "", "^tank_") then
        className = "TANK"
    elseif string.find(cardId or "", "^bleed_") then
        className = "BLEED"
    end

    if not className then
        return "cards_icon_bg"
    end

    -- Dawne EFEKTY nie zawsze maja jawny tier w surowej definicji,
    -- dlatego brak tieru = Tier I.
    local tier = 1
    if def and tonumber(def.tier) then
        tier = tonumber(def.tier)
    end

    tier = math.max(1, math.min(3, tier))

    if className == "RANGED" then
        return "range_card_b" .. tostring(tier)
    elseif className == "MELEE" then
        return "melee_card_p" .. tostring(tier)
    elseif className == "SUPPORT" then
        return "support_card_p" .. tostring(tier)
    elseif className == "TANK" then
        return "tank_card_p" .. tostring(tier)
    elseif className == "BLEED" then
        return "bleed_card_p" .. tostring(tier)
    end

    return "cards_icon_bg"
end

function BattleCardHUD:drawSimpleCardBackground(cardId)
    local bgName =
        self:getSimpleCardBackgroundName(cardId)

    local bg =
        self:getAssetByName(bgName)

    -- Bezpieczny fallback: jesli nowy asset nie jest jeszcze dodany
    -- do projektu, karta nadal sie narysuje na starym tle.
    if not bg and bgName ~= "cards_icon_bg" then
        bg =
            self:getAssetByName("cards_icon_bg")
    end

    if bg then
        pushStyle()
        spriteMode(CORNER)
        tint(255,255,255,255)
        sprite(bg, 0, 0, self.CARD_W, self.CARD_H)
        noTint()
        popStyle()
    else
        pushStyle()
        rectMode(CORNER)
        noStroke()
        fill(18,18,22,255)
        rect(0,0,self.CARD_W,self.CARD_H)
        popStyle()
    end
end

function BattleCardHUD:drawSimpleStatCard(def, cardId)
    if not def then return end

    self:drawSimpleCardBackground(cardId)

    local language =
        (Localization and Localization.currentLanguage)
        or "PL"
    local copy = def[language] or def.PL or def.EN or {}
    local lines = copy.lines or {}
    local layout = def.simpleLayout or {}

    local l1 = lines[1] or layout.value or ""
    local l2 = lines[2] or layout.effect or ""
    local l3 = lines[3] or layout.target or ""

    local bgName = self:getSimpleCardBackgroundName(cardId)
    local textColor =
        (bgName == "cards_icon_bg")
        and color(255,255,255)
        or color(0,0,0)

    -- ZLOTE / FREE:
    -- RESPECT (+3/+5/+7) oraz ODDAJ 3 KARTY sa centrowane
    -- jako caly blok tekstu na srodku karty.
    local isFree =
        def.freeRespectCard == true
        or def.freeActionCard == true

    if isFree then
        local used = {}
        if l1 ~= "" then table.insert(used,l1) end
        if l2 ~= "" then table.insert(used,l2) end
        if l3 ~= "" then table.insert(used,l3) end

        if #used == 1 then
            self:drawCenteredTextFitted(
                used[1],
                self.CARD_W*0.50,
                self.CARD_H*0.50,
                self.CARD_W*0.90,
                90,
                72,
                34,
                textColor
            )
        elseif #used == 2 then
            -- Caly dwuliniowy blok jest wycentrowany pionowo.
            self:drawCenteredTextFitted(
                used[1],
                self.CARD_W*0.50,
                self.CARD_H*0.57,
                self.CARD_W*0.90,
                80,
                72,
                34,
                textColor
            )
            self:drawCenteredTextFitted(
                used[2],
                self.CARD_W*0.50,
                self.CARD_H*0.43,
                self.CARD_W*0.90,
                80,
                64,
                30,
                textColor
            )
        else
            self:drawCenteredTextFitted(
                used[1] or "",
                self.CARD_W*0.50,
                self.CARD_H*0.64,
                self.CARD_W*0.90,
                72,
                68,
                32,
                textColor
            )
            self:drawCenteredTextFitted(
                used[2] or "",
                self.CARD_W*0.50,
                self.CARD_H*0.50,
                self.CARD_W*0.90,
                72,
                68,
                32,
                textColor
            )
            self:drawCenteredTextFitted(
                used[3] or "",
                self.CARD_W*0.50,
                self.CARD_H*0.36,
                self.CARD_W*0.90,
                72,
                60,
                28,
                textColor
            )
        end
        return
    end

    -- Wszystkie pozostale ACTION:
    -- tekst czarny, caly blok wycentrowany,
    -- odstepy miedzy liniami sa o ok. 5 px mniejsze.
    local footer = nil
    if def.permanent == true then
        footer = language == "EN" and "PERM." or "STALA"
    elseif layout.duration and layout.duration ~= "" then
        footer = tostring(layout.duration)
        if language ~= "EN" then
            footer = footer:gsub("SEC%.","SEK.")
        end
    end

    if footer then
        self:drawCenteredTextFitted(l1, self.CARD_W*0.50, self.CARD_H*0.675, self.CARD_W*0.90, 76, 72, 34, textColor)
        self:drawCenteredTextFitted(l2, self.CARD_W*0.50, self.CARD_H*0.525, self.CARD_W*0.90, 70, 58, 28, textColor)
        self:drawCenteredTextFitted(l3, self.CARD_W*0.50, self.CARD_H*0.375, self.CARD_W*0.90, 62, 48, 24, textColor)

        -- Napis czasu / STALA wiekszy o 15 px wzgledem starego 30 px.
        self:drawCenteredTextFitted(footer, self.CARD_W*0.50, self.CARD_H*0.225, self.CARD_W*0.86, 46, 45, 24, textColor)
    else
        local used = {}
        if l1 ~= "" then table.insert(used,l1) end
        if l2 ~= "" then table.insert(used,l2) end
        if l3 ~= "" then table.insert(used,l3) end

        if #used == 1 then
            self:drawCenteredTextFitted(used[1], self.CARD_W*0.50, self.CARD_H*0.50, self.CARD_W*0.90, 90, 72, 34, textColor)
        elseif #used == 2 then
            self:drawCenteredTextFitted(used[1], self.CARD_W*0.50, self.CARD_H*0.575, self.CARD_W*0.90, 80, 72, 34, textColor)
            self:drawCenteredTextFitted(used[2], self.CARD_W*0.50, self.CARD_H*0.425, self.CARD_W*0.90, 72, 58, 28, textColor)
        else
            self:drawCenteredTextFitted(used[1] or "", self.CARD_W*0.50, self.CARD_H*0.65, self.CARD_W*0.90, 76, 72, 34, textColor)
            self:drawCenteredTextFitted(used[2] or "", self.CARD_W*0.50, self.CARD_H*0.50, self.CARD_W*0.90, 70, 58, 28, textColor)
            self:drawCenteredTextFitted(used[3] or "", self.CARD_W*0.50, self.CARD_H*0.35, self.CARD_W*0.90, 62, 48, 24, textColor)
        end
    end
end

function BattleCardHUD:drawSimpleActionCard(def, cardId)
    if not def then return end

    self:drawSimpleCardBackground(cardId)

    local language =
        (Localization and Localization.currentLanguage)
        or "PL"
    local copy = def[language] or def.PL or def.EN or {}
    local lines = copy.lines or {}

    local bgName = self:getSimpleCardBackgroundName(cardId)
    local textColor =
        (bgName == "cards_icon_bg")
        and color(255,255,255)
        or color(0,0,0)

    local footer = nil
    if def.permanent == true then
        footer = language == "EN" and "PERM." or "STALA"
    elseif def.duration then
        local seconds = tonumber(def.duration)
        if seconds then
            footer = tostring(math.floor(seconds + 0.5)) .. (language == "EN" and " SEC." or " SEK.")
        else
            footer = language == "EN" and "10 SEC." or "10 SEK."
        end
    end

    if footer then
        -- Mniejsze odstepy miedzy kolejnymi liniami i blok wycentrowany.
        self:drawCenteredTextFitted(lines[1] or "", self.CARD_W*0.50, self.CARD_H*0.675, self.CARD_W*0.90, 76, 58, 26, textColor)
        self:drawCenteredTextFitted(lines[2] or "", self.CARD_W*0.50, self.CARD_H*0.525, self.CARD_W*0.90, 68, 52, 24, textColor)
        self:drawCenteredTextFitted(lines[3] or "", self.CARD_W*0.50, self.CARD_H*0.375, self.CARD_W*0.88, 58, 44, 22, textColor)

        -- Napis czasu powiekszony o 15 px.
        self:drawCenteredTextFitted(footer, self.CARD_W*0.50, self.CARD_H*0.225, self.CARD_W*0.86, 46, 45, 24, textColor)
        return
    end

    if #lines == 1 then
        self:drawCenteredTextFitted(lines[1], self.CARD_W*0.50, self.CARD_H*0.50, self.CARD_W*0.90, 90, 64, 28, textColor)
    elseif #lines == 2 then
        self:drawCenteredTextFitted(lines[1], self.CARD_W*0.50, self.CARD_H*0.575, self.CARD_W*0.90, 80, 60, 28, textColor)
        self:drawCenteredTextFitted(lines[2], self.CARD_W*0.50, self.CARD_H*0.425, self.CARD_W*0.88, 62, 46, 22, textColor)
    else
        self:drawCenteredTextFitted(lines[1] or "", self.CARD_W*0.50, self.CARD_H*0.65, self.CARD_W*0.90, 76, 58, 26, textColor)
        self:drawCenteredTextFitted(lines[2] or "", self.CARD_W*0.50, self.CARD_H*0.50, self.CARD_W*0.90, 68, 52, 24, textColor)
        self:drawCenteredTextFitted(lines[3] or "", self.CARD_W*0.50, self.CARD_H*0.35, self.CARD_W*0.88, 58, 44, 22, textColor)
    end
end




------------------------------------------------
-- TACTICAL | PROCEDURAL RED CARD v1
-- Visual only. Same geometry family as new cards,
-- but red pixel body + black top band. Tactical title is plain white; effect text keeps white outline.
------------------------------------------------
function BattleCardHUD:drawTacticalOutlinedText(txt, cx, cy, maxW, maxH, startSize, minSize)
    txt = tostring(txt or "")
    if txt == "" then return end

    local d = 2
    local white = color(255,255,255,255)
    local black = color(0,0,0,255)

    self:drawCenteredTextFitted(txt,cx-d,cy,maxW,maxH,startSize,minSize,white)
    self:drawCenteredTextFitted(txt,cx+d,cy,maxW,maxH,startSize,minSize,white)
    self:drawCenteredTextFitted(txt,cx,cy-d,maxW,maxH,startSize,minSize,white)
    self:drawCenteredTextFitted(txt,cx,cy+d,maxW,maxH,startSize,minSize,white)
    self:drawCenteredTextFitted(txt,cx-d,cy-d,maxW,maxH,startSize,minSize,white)
    self:drawCenteredTextFitted(txt,cx+d,cy-d,maxW,maxH,startSize,minSize,white)
    self:drawCenteredTextFitted(txt,cx-d,cy+d,maxW,maxH,startSize,minSize,white)
    self:drawCenteredTextFitted(txt,cx+d,cy+d,maxW,maxH,startSize,minSize,white)
    self:drawCenteredTextFitted(txt,cx,cy,maxW,maxH,startSize,minSize,black)
end

function BattleCardHUD:drawTacticalProceduralBackground()
    pushStyle()
    rectMode(CORNER)
    noStroke()

    local w = self.CARD_W
    local h = self.CARD_H
    local bandH = 36
    local pixel = 24
    local bodyTop = h-bandH

    -- Czerwona baza i stabilny pattern 24x24.
    fill(154,18,24,255)
    rect(2,2,w-4,h-4)  -- EDGE FIX: base inset 2 px, so it never shows as a white fringe outside the tiles/band

    local shades = {
        color(116,8,13,255),
        color(132,12,18,255),
        color(149,17,23,255),
        color(166,24,30,255),
        color(184,31,37,255),
        color(201,40,46,255),
        color(218,51,57,255)
    }

    local y,row = 0,0
    while (not ANDROID_PLAIN_CARDS) and y < bodyTop do
        local tileH = math.min(pixel,bodyTop-y)
        local x,col = 0,0
        while x < w do
            local tileW = math.min(pixel,w-x)
            local seed = col*37 + row*53 + col*row*11
            local c = shades[(seed % #shades)+1]
            fill(c)
            rect(x,y,tileW,tileH)
            x=x+pixel
            col=col+1
        end
        y=y+pixel
        row=row+1
    end

    pushStyle()
    font("VCROSDMono")
    textMode(CENTER)
    fontSize(60)
    fill(0,0,0,50)
    local centerX=w*0.5
    local centerY=h*0.5
    local off=(60+19)*0.5
    
    
    popStyle()

    -- Górny pasek Tactical: czarny i celowo pusty.
    fill(0,0,0,255)
    rectMode(CORNER)  -- CODEA FIX: jw.
    rect(0,h-bandH,w,bandH)

    popStyle()
end

function BattleCardHUD:drawTacticalCardFace(def, cardId)
    if not def then return end

    self:drawTacticalProceduralBackground()

    local language = (Localization and Localization.currentLanguage) or "PL"
    local copy = def[language] or def.PL or def.EN or {}
    local title = copy.title or ""
    local lines = copy.lines or {}

    -- Wspólny rytm Tactical: trzy równo rozłożone centra tekstu.
    local yTitle = self.CARD_H * 0.66
    local yMid   = self.CARD_H * 0.50
    local yLow   = self.CARD_H * 0.34

    self:drawCenteredTextFitted(
        title,
        self.CARD_W*0.50,
        yTitle,
        self.CARD_W*0.90,
        64,
        58,
        28,
        color(255,255,255,255)
    )

    if #lines <= 1 then
        -- Karty dwuczłonowe używają środkowego slotu; zachowują rytm całej serii.
        self:drawTacticalOutlinedText(
            lines[1] or "",
            self.CARD_W*0.50,
            yMid,
            self.CARD_W*0.88,
            78,
            72,
            32
        )
    else
        self:drawTacticalOutlinedText(
            lines[1] or "",
            self.CARD_W*0.50,
            yMid,
            self.CARD_W*0.88,
            72,
            68,
            30
        )
        self:drawTacticalOutlinedText(
            lines[2] or "",
            self.CARD_W*0.50,
            yLow,
            self.CARD_W*0.88,
            68,
            58,
            26
        )
    end
end



------------------------------------------------
-- FREE | PROCEDURAL BLUE CARD v2
-- Jasne blekitne piksele + blekitny pasek FREE + czarny tekst.
------------------------------------------------
function BattleCardHUD:drawFreeProceduralBackground()
    pushStyle()
    rectMode(CORNER)
    noStroke()

    local w = self.CARD_W
    local h = self.CARD_H
    local bandH = 36
    local pixel = 24
    local bodyTop = h-bandH

    fill(194,232,247,255)
    rect(2,2,w-4,h-4)  -- EDGE FIX: base inset 2 px, so it never shows as a white fringe outside the tiles/band
    local shades = {
        color(224,246,255,255),
        color(211,240,252,255),
        color(197,233,249,255),
        color(184,226,245,255),
        color(170,219,242,255),
        color(205,238,250,255),
        color(188,229,247,255)
    }

    local y,row = 0,0
    while (not ANDROID_PLAIN_CARDS) and y < bodyTop do
        local tileH = math.min(pixel,bodyTop-y)
        local x,col = 0,0
        while x < w do
            local tileW = math.min(pixel,w-x)
            local seed = col*37 + row*53 + col*row*11
            fill(shades[(seed % #shades)+1])
            rect(x,y,tileW,tileH)
            x=x+pixel
            col=col+1
        end
        y=y+pixel
        row=row+1
    end

    -- Duzy, delikatny watermark taki sam jezyk jak HERO / BUILD.
    pushStyle()
    font("VCROSDMono")
    textMode(CENTER)
    fontSize(60)
    fill(0,0,0,41)
    local centerX=w*0.5
    local centerY=h*0.5
    local off=(60+19)*0.5
    
    
    popStyle()

    -- Blekitny pasek FREE.
    fill(72,180,229,255)
    rectMode(CORNER)  -- CODEA FIX: jw.
    rect(0,h-bandH,w,bandH)
    stroke(0,0,0,90)
    strokeWidth(2)
    line(0,h-bandH,w,h-bandH)

    pushStyle()
    font("VCROSDMono")
    textMode(CENTER)
    -- Android (maly ekran): wiekszy, prosty czarny napis (przy 27 litery zlewaly sie w kleks)
    fontSize(ANDROID_PLAIN_CARDS and 35 or 27)
    if ANDROID_PLAIN_CARDS then noStroke() end
    fill(0,0,0,255)
    text("FREE",w*0.5,h-bandH*0.5-1)
    popStyle()

    popStyle()
end


------------------------------------------------
-- FREE | TA ARENA | RARE YELLOW CARD v1
-- Nasycone zolte piksele + zolty pasek + proceduralna ikona.
-- Ten wariant jest tylko wizualny; mechanika buffu zostanie podpieta osobno.
------------------------------------------------
function BattleCardHUD:drawArenaRareBackground(isBlue)
    pushStyle()
    rectMode(CORNER)
    noStroke()

    local w = self.CARD_W
    local h = self.CARD_H
    local bandH = 48
    local pixel = 24
    local bodyTop = h-bandH

    if isBlue then
        fill(120,175,255,255)
    else
        if ANDROID_PLAIN_CARDS then fill(242,184,48,255) else fill(255,228,56,255) end
    end
    rect(2,2,w-4,h-4)  -- EDGE FIX: base inset 2 px, so it never shows as a white fringe outside the tiles/band

    local shades
    if isBlue then
        shades = {
            color(220,235,255,255),
            color(195,220,255,255),
            color(166,203,255,255),
            color(137,185,250,255),
            color(110,164,238,255),
            color(183,214,255,255),
            color(148,194,250,255)
        }
    else
        shades = {
            color(255,247,145,255),
            color(255,239,104,255),
            color(255,229,65,255),
            color(255,216,35,255),
            color(247,199,16,255),
            color(255,234,82,255),
            color(250,210,27,255)
        }
    end

    local y,row=0,0
    while (not ANDROID_PLAIN_CARDS) and y<bodyTop do
        local tileH=math.min(pixel,bodyTop-y)
        local x,col=0,0
        while x<w do
            local tileW=math.min(pixel,w-x)
            local seed=col*41+row*61+col*row*13
            fill(shades[(seed % #shades)+1])
            rect(x,y,tileW,tileH)
            x=x+pixel
            col=col+1
        end
        y=y+pixel
        row=row+1
    end

    -- Delikatny jasny rozblysk pod ikona, zlozony z pikselowych kresek.
    pushMatrix()
    translate(w*0.5,h*0.665)
    stroke(255,250,190,150)
    strokeWidth(5)
    for a=0,330,30 do
        local r=math.rad(a)
        local x1=math.cos(r)*48
        local y1=math.sin(r)*48
        local x2=math.cos(r)*68
        local y2=math.sin(r)*68
        line(x1,y1,x2,y2)
    end
    popMatrix()

    pushStyle()
    font("VCROSDMono")
    textMode(CENTER)
    fontSize(60)
    fill(0,0,0,41)
    local centerX=w*0.5
    local centerY=h*0.5
    local off=(60+19)*0.5
    
    
    popStyle()

    -- Pasek TA ARENA.
    if isBlue then
        fill(70,135,235,255)
    else
        fill(255,205,0,255)
    end
    rectMode(CORNER)  -- CODEA FIX: jw.
    rect(0,h-bandH,w,bandH)
    stroke(0,0,0,255)
    strokeWidth(3)
    line(0,h-bandH,w,h-bandH)

    pushStyle()
    font("VCROSDMono")
    textMode(CENTER)
    fontSize(34)
    fill(0,0,0,255)
    local label = Localization and Localization.currentLanguage == "EN" and "ARENA" or "TA ARENA"
    if ANDROID_PLAIN_CARDS then
        noStroke()
        local sz = 40
        fontSize(sz)
        local tw = textSize(label)
        if tw > w*0.9 then sz = sz*w*0.9/tw end
        fontSize(sz)
    end
    text(label,w*0.5,h-bandH*0.5-1)
    popStyle()

    popStyle()
end

function BattleCardHUD:drawArenaDmgIcon(cx,cy,scaleValue)
    local s=scaleValue or 1
    local px=9*s
    local glyphs={
        D={"11110","10001","10001","10001","10001","10001","11110"},
        M={"10001","11011","10101","10101","10001","10001","10001"},
        G={"01111","10000","10000","10111","10001","10001","01110"}
    }
    local word={glyphs.D,glyphs.M,glyphs.G}
    local gw=5*px
    local gap=px
    local total=gw*3+gap*2
    local x0=cx-total*0.5
    local y0=cy+3.5*px
    pushStyle()
    rectMode(CORNER)
    noStroke()
    for gi,g in ipairs(word) do
        local bx=x0+(gi-1)*(gw+gap)
        for r,row in ipairs(g) do
            for c=1,#row do
                if row:sub(c,c)=="1" then
                    -- czarny pixelowy kontur
                    fill(0,0,0,255)
                    rect(bx+(c-1)*px-2*s,y0-r*px-2*s,px+4*s,px+4*s)
                end
            end
        end
    end
    for gi,g in ipairs(word) do
        local bx=x0+(gi-1)*(gw+gap)
        for r,row in ipairs(g) do
            for c=1,#row do
                if row:sub(c,c)=="1" then
                    local alt=(r+c+gi)%3
                    if alt==0 then fill(255,72,72,255)
                    elseif alt==1 then fill(255,45,45,255)
                    else fill(220,22,28,255) end
                    rect(bx+(c-1)*px,y0-r*px,px,px)
                end
            end
        end
    end
    popStyle()
end

function BattleCardHUD:drawArenaTimerIcon(cx,cy,scaleValue)
    local s=scaleValue or 1
    pushStyle()
    rectMode(CENTER)
    ellipseMode(CENTER)
    noStroke()

    -- Duzy, czysty stoper: geometryczne bryly zamiast drobnej matrycy pikseli.
    -- Czarna obwodka tarczy.
    fill(0,0,0,255)
    ellipse(cx,cy-4*s,92*s,92*s)

    -- Zolta obrecz i jasna tarcza.
    fill(255,210,28,255)
    ellipse(cx,cy-4*s,80*s,80*s)
    fill(255,248,188,255)
    ellipse(cx,cy-4*s,62*s,62*s)

    -- Koronka stopera.
    fill(0,0,0,255)
    rect(cx,cy+51*s,34*s,15*s)
    rect(cx,cy+62*s,18*s,12*s)
    fill(255,210,28,255)
    rect(cx,cy+51*s,24*s,7*s)
    rect(cx,cy+62*s,10*s,5*s)

    -- Boczne przyciski.
    fill(0,0,0,255)
    rect(cx+39*s,cy+35*s,17*s,10*s)
    fill(255,210,28,255)
    rect(cx+39*s,cy+35*s,10*s,5*s)

    -- Grube wskazowki.
    fill(0,0,0,255)
    rect(cx,cy+8*s,6*s,28*s)
    rect(cx+10*s,cy-4*s,23*s,6*s)
    fill(0,0,0,255)
    ellipse(cx,cy-4*s,10*s,10*s)

    -- Jasny blik.
    fill(255,255,230,200)
    rect(cx-17*s,cy+16*s,7*s,20*s)
    popStyle()
end

function BattleCardHUD:drawArenaSupportIcon(cx,cy,scaleValue)
    local s=scaleValue or 1
    pushStyle()
    rectMode(CENTER)
    noStroke()

    -- Czarny kontur krzyza.
    fill(0,0,0,255)
    rect(cx,cy,34*s,94*s)
    rect(cx,cy,94*s,34*s)

    -- Zolte wypelnienie.
    fill(99,13,79,255)
    rect(cx,cy,20*s,80*s)
    rect(cx,cy,80*s,20*s)

    -- Jasny pixel highlight.
    fill(190,100,255,255)
    rect(cx-5*s,cy+20*s,7*s,26*s)
    rect(cx-24*s,cy+5*s,26*s,7*s)
    popStyle()
end

function BattleCardHUD:drawArenaHeartIcon(cx,cy,scaleValue)
    local s=scaleValue or 1
    local px=12*s
    local pattern={
        "01100110",
        "11111111",
        "11111111",
        "11111111",
        "01111110",
        "00111100",
        "00011000"
    }
    local rows=#pattern
    local cols=#pattern[1]
    local startX=cx-(cols*px)*0.5
    local startY=cy+(rows*px)*0.5

    pushStyle()
    rectMode(CORNER)
    noStroke()

    -- Pikselowy czarny kontur, ten sam jezyk co DMG.
    for r,row in ipairs(pattern) do
        for c=1,#row do
            if row:sub(c,c)=="1" then
                fill(0,0,0,255)
                rect(startX+(c-1)*px-3*s,startY-r*px-3*s,px+6*s,px+6*s)
            end
        end
    end

    -- Zielone HP z lekkim zroznicowaniem pikseli.
    for r,row in ipairs(pattern) do
        for c=1,#row do
            if row:sub(c,c)=="1" then
                local alt=(r+c)%3
                if alt==0 then fill(85,225,110,255)
                elseif alt==1 then fill(55,195,85,255)
                else fill(35,165,68,255) end
                rect(startX+(c-1)*px,startY-r*px,px,px)
            end
        end
    end

    fill(165,255,180,230)
    rect(startX+1.4*px,startY-1.8*px,px*0.65,px*0.65)
    popStyle()
end

function BattleCardHUD:drawArenaRareCardFace(def,cardId)
    if not def then return end
    self:drawArenaRareBackground(def.arenaBlueVisual == true)

    local icon=def.arenaIcon
    local cx=self.CARD_W*0.5
    local cy=self.CARD_H*0.680
    if icon=="FIST" or icon=="DMG" then
        self:drawArenaDmgIcon(cx,cy,0.80)
    elseif icon=="HEART" then
        self:drawArenaHeartIcon(cx,cy+8,0.82)
    elseif icon=="TIMER" then
        self:drawArenaTimerIcon(cx,cy+4,0.90)
    elseif icon=="SUPPORT" then
        self:drawArenaSupportIcon(cx,cy+2,0.88)
    elseif icon=="OVR" then
        self:drawBuildOverkillIcon(cx,cy+2,0.88)
    elseif icon=="BLEED" then
        self:drawBuildBleedIcon(cx,cy+2,0.88)
    end

    local language=(Localization and Localization.currentLanguage) or "PL"
    local copy=def[language] or def.PL or def.EN or {}
    local title=copy.title or ""
    local value=(copy.lines and copy.lines[1]) or ""
    local black=color(0,0,0,255)

    if icon=="OVR" then
        if language=="PL" then
            self:drawCenteredTextFitted(
                "RYKO-",self.CARD_W*0.5,self.CARD_H*0.430,self.CARD_W*0.90,56,50,24,black
            )
            self:drawCenteredTextFitted(
                "SZET",self.CARD_W*0.5,self.CARD_H*0.310,self.CARD_W*0.90,54,48,23,black
            )
            self:drawCenteredTextFitted(
                "WSZYSCY",self.CARD_W*0.5,self.CARD_H*0.205,self.CARD_W*0.88,40,34,19,black
            )
        else
            self:drawCenteredTextFitted(
                "OVER-",self.CARD_W*0.5,self.CARD_H*0.430,self.CARD_W*0.90,52,46,23,black
            )
            self:drawCenteredTextFitted(
                "KILL",self.CARD_W*0.5,self.CARD_H*0.310,self.CARD_W*0.90,52,46,23,black
            )
            self:drawCenteredTextFitted(
                "ALL",self.CARD_W*0.5,self.CARD_H*0.205,self.CARD_W*0.88,42,36,20,black
            )
        end
    else
        self:drawCenteredTextFitted(
            title,self.CARD_W*0.5,self.CARD_H*0.415,self.CARD_W*0.90,58,54,28,black
        )
        self:drawCenteredTextFitted(
            value,self.CARD_W*0.5,self.CARD_H*0.255,self.CARD_W*0.86,86,80,38,black
        )
    end
end

function BattleCardHUD:drawFreeLetterIcon(letter,cx,cy,fillColor,scaleValue)
    local s=scaleValue or 1
    pushStyle()
    font("VCROSDMono")
    textMode(CENTER)
    fontSize(82*s)
    -- pixel-like heavy outline using 8 offsets.
    -- Outline dziedziczy alpha ikony, zeby ekranowy burst mogl plynnie zanikac.
    local iconAlpha = (fillColor and fillColor.a) or 255
    fill(0,0,0,iconAlpha)
    local o=3*s
    for dx=-1,1 do
        for dy=-1,1 do
            if dx~=0 or dy~=0 then text(letter,cx+dx*o,cy+dy*o) end
        end
    end
    fill(fillColor)
    text(letter,cx,cy)
    popStyle()
end

function BattleCardHUD:drawFreeBinIcon(cx,cy,scaleValue)
    local s=scaleValue or 1
    pushStyle()
    rectMode(CENTER)
    noStroke()
    -- wheels
    fill(0,0,0,255)
    ellipse(cx-27*s,cy-43*s,22*s,22*s)
    ellipse(cx+27*s,cy-43*s,22*s,22*s)
    fill(75,86,99,255)
    ellipse(cx-27*s,cy-43*s,12*s,12*s)
    ellipse(cx+27*s,cy-43*s,12*s,12*s)
    -- black body outline
    fill(0,0,0,255)
    rect(cx,cy,76*s,104*s)
    -- green body
    fill(54,151,70,255)
    rect(cx,cy+1*s,64*s,92*s)
    -- right lighter panel
    fill(87,181,93,255)
    rect(cx+18*s,cy+1*s,22*s,88*s)
    -- lid + handle
    fill(0,0,0,255)
    rect(cx,cy+59*s,88*s,14*s)
    rect(cx,cy+70*s,50*s,10*s)
    fill(68,171,78,255)
    rect(cx,cy+59*s,78*s,8*s)
    fill(82,188,91,255)
    rect(cx,cy+70*s,40*s,5*s)
    -- highlight
    fill(150,230,157,190)
    rect(cx-12*s,cy+15*s,6*s,52*s)
    popStyle()
end

function BattleCardHUD:drawFreeCardIcon(cx,cy,scaleValue,doubleCard,plusOne)
    local s=scaleValue or 1
    pushStyle()
    rectMode(CENTER)
    noStroke()
    local function oneCard(x,y,rot)
        pushMatrix()
        translate(x,y)
        rotate(rot or 0)
        fill(0,0,0,255)
        rect(0,0,64*s,88*s)
        fill(244,249,255,255)
        rect(0,0,54*s,78*s)
        fill(128,171,245,255)
        rect(0,0,38*s,56*s)
        fill(185,211,255,255)
        rect(-8*s,10*s,8*s,28*s)
        popMatrix()
    end
    if doubleCard then
        oneCard(cx+19*s,cy-6*s,-8)
        oneCard(cx-17*s,cy+5*s,7)
    else
        oneCard(cx,cy,5)
    end
    if plusOne then
        font("VCROSDMono")
        textMode(CENTER)
        fontSize(27*s)
        fill(0,0,0,255)
        text("+1",cx+2*s,cy)
    end
    popStyle()
end

function BattleCardHUD:drawFreeCardFace(def, cardId)
    if not def then return end

    self:drawFreeProceduralBackground()

    local language=(Localization and Localization.currentLanguage) or "PL"
    local copy=def[language] or def.PL or def.EN or {}
    local lines=copy.lines or {}
    local cx=self.CARD_W*0.5
    local cy=self.CARD_H*0.675

    ------------------------------------------------
    -- FREE korzysta z DOKLADNIE TYCH SAMYCH ikon statystyk
    -- co BUILD / GOLD.
    ------------------------------------------------
    local statIcon=def.freeStatIcon
    if statIcon=="DMG" then
        self:drawArenaDmgIcon(cx,cy,0.72)
    elseif statIcon=="HP" then
        self:drawArenaHeartIcon(cx,cy+5,0.72)
    elseif statIcon=="SUPPORT" then
        self:drawArenaSupportIcon(cx,cy+2,0.75)
    elseif statIcon=="BLEED" then
        self:drawBuildBleedIcon(cx,cy+2,0.82)
    else
        local icon=def.freeIcon
        if icon=="R" then
            self:drawFreeLetterIcon("R",cx,cy,color(20,70,235,255),0.90)
        elseif icon=="H" then
            self:drawFreeLetterIcon("H",cx,cy,color(255,181,0,255),0.90)
        elseif icon=="C" then
            self:drawFreeLetterIcon("C",cx,cy,color(43,181,211,255),0.90)
        elseif icon=="BIN" then
            self:drawFreeBinIcon(cx,cy-2,0.80)
        elseif icon=="CARD" then
            self:drawFreeCardIcon(cx,cy,0.84,false,true)
        elseif icon=="SHUFFLE" then
            self:drawFreeCardIcon(cx,cy,0.78,true,false)
        elseif icon=="HP" then
            self:drawArenaHeartIcon(cx,cy+5,0.72)
        end
    end

    local black=color(0,0,0,255)

    ------------------------------------------------
    -- Statystyczne FREE / TA ARENA:
    -- +5
    -- DAMAGE
    -- TA ARENA
    ------------------------------------------------
    if def.freeArenaStat then
        self:drawCenteredTextFitted(
            lines[1] or "",
            cx,self.CARD_H*0.455,self.CARD_W*0.88,70,68,34,black
        )
        self:drawCenteredTextFitted(
            lines[2] or def.freeArenaStat,
            cx,self.CARD_H*0.315,self.CARD_W*0.88,48,42,23,black
        )
        self:drawCenteredTextFitted(
            lines[3] or "",
            cx,self.CARD_H*0.175,self.CARD_W*0.90,42,38,19,black
        )
        return
    end

    local y1=self.CARD_H*0.405
    local y2=self.CARD_H*0.255

    if #lines<=1 then
        self:drawCenteredTextFitted(lines[1] or "",cx,y1,self.CARD_W*0.88,72,66,28,black)
    else
        self:drawCenteredTextFitted(lines[1] or "",cx,y1,self.CARD_W*0.90,64,58,25,black)
        self:drawCenteredTextFitted(lines[2] or "",cx,y2,self.CARD_W*0.90,58,52,23,black)
    end
end


------------------------------------------------
-- BUILD ICON CARD VISUAL v1
-- Jasne klasowe tla pozostaja bez zmian.
-- Ikona statystyki + mnoznik + nazwa klasy.
------------------------------------------------

function BattleCardHUD:drawBuildBleedIcon(cx,cy,scaleValue)
    local s=scaleValue or 1
    -- 13x13: wiecej pikseli ksztaltu, ale ten sam przyblizony rozmiar ikony co wczesniej.
    local px=6*s
    local pattern={
        "0000001000000",
        "0000011100000",
        "0000111110000",
        "0001111111000",
        "0011111111100",
        "0111111111110",
        "1111111111111",
        "1111111111111",
        "1111111111111",
        "1111111111111",
        "0111111111110",
        "0011111111100",
        "0000111110000"
    }
    local rows=#pattern
    local cols=#pattern[1]
    local startX=cx-(cols*px)*0.5
    local startY=cy+(rows*px)*0.5

    pushStyle()
    rectMode(CORNER)
    noStroke()

    for r,row in ipairs(pattern) do
        for c=1,#row do
            if row:sub(c,c)=="1" then
                fill(0,0,0,255)
                rect(startX+(c-1)*px-2.5*s,startY-r*px-2.5*s,px+5*s,px+5*s)
            end
        end
    end

    for r,row in ipairs(pattern) do
        for c=1,#row do
            if row:sub(c,c)=="1" then
                local alt=(r+c)%3
                if alt==0 then fill(255,50,58,255)
                elseif alt==1 then fill(220,18,30,255)
                else fill(185,8,20,255) end
                rect(startX+(c-1)*px,startY-r*px,px,px)
            end
        end
    end

    fill(255,145,150,225)
    rect(startX+2.0*px,startY-2.0*px,px*0.65,px*0.65)
    popStyle()
end

function BattleCardHUD:drawBuildRespectIcon(cx,cy,scaleValue)
    -- Ten sam, czystszy styl litery R co na nowych kartach FREE.
    self:drawFreeLetterIcon("R",cx,cy,color(20,70,235,255),scaleValue or 0.82)
end

function BattleCardHUD:drawBuildOverkillIcon(cx,cy,scaleValue)
    local s=scaleValue or 1
    pushStyle()
    font("VCROSDMono")
    textMode(CENTER)
    fontSize(64*s)

    -- Ten sam ciezki, pikselowy obrys co ikona R od RESPECT.
    local o=3*s
    fill(0,0,0,255)
    for dx=-1,1 do
        for dy=-1,1 do
            if dx~=0 or dy~=0 then
                text("OVR",cx+dx*o,cy+dy*o)
            end
        end
    end

    -- Wojskowy braz / oliwka. Litery dostaja lekko rozne odcienie,
    -- zeby skrot wygladal jak prosty pixel-camo, ale pozostal czytelny.
    fill(164,116,70,255)
    text("O",cx-46*s,cy)
    fill(181,132,78,255)
    text("V",cx,cy)
    fill(145,96,58,255)
    text("R",cx+46*s,cy)

    -- Kilka malych, kwadratowych akcentow moro wokol znaku.
    rectMode(CENTER)
    noStroke()
    fill(145,123,67,220)
    rect(cx-58*s,cy+25*s,7*s,7*s)
    rect(cx+11*s,cy-27*s,8*s,8*s)
    fill(72,68,39,220)
    rect(cx-8*s,cy+28*s,8*s,8*s)
    rect(cx+57*s,cy+18*s,7*s,7*s)
    popStyle()
end

function BattleCardHUD:drawBuildProceduralBackground(def)
    pushStyle()
    rectMode(CORNER)
    noStroke()

    local w=self.CARD_W
    local h=self.CARD_H
    local bandH=36
    local pixel=24
    local bodyTop=h-bandH

    -- Jasne kodowe tlo BUILD: ten sam spokojny charakter co zaakceptowana wersja.
    fill(238,240,242,255)
    rect(2,2,w-4,h-4)  -- EDGE FIX: base inset 2 px, so it never shows as a white fringe outside the tiles/band
    local shades={
        color(248,249,250,255), color(243,245,246,255),
        color(237,240,242,255), color(232,235,238,255),
        color(226,230,233,255), color(241,243,245,255),
        color(234,237,239,255)
    }
    local y,row=0,0
    while (not ANDROID_PLAIN_CARDS) and y<bodyTop do
        local tileH=math.min(pixel,bodyTop-y)
        local x,col=0,0
        while x<w do
            local tileW=math.min(pixel,w-x)
            local seed=col*37+row*53+col*row*11
            fill(shades[(seed % #shades)+1])
            rect(x,y,tileW,tileH)
            x=x+pixel
            col=col+1
        end
        y=y+pixel
        row=row+1
    end

    -- Jeden watermark, o ok. 5% mniej widoczny od poprzedniej wersji.
    font(self.fontName or "VCROSDMono")
    textMode(CENTER)
    fontSize(66)
    fill(0,0,0,40)
    local centerX=w*0.5
    local centerY=h*0.5
    local off=(66+19)*0.5
    
    

    local cls=(def and def.buildClass) or ""
    local stripe=color(80,80,80,255)
    if cls=="RANGED" then stripe=color(255,181,0,255)
    elseif cls=="MELEE" then stripe=color(13,13,99,255)
    elseif cls=="TANK" then stripe=color(1,88,0,255)
    elseif cls=="BLEED" then stripe=color(255,0,12,255)
    elseif cls=="SUPPORT" then stripe=color(99,13,79,255) end
    rectMode(CORNER)  -- CODEA FIX: jw.
    fill(stripe)
    rect(0,h-bandH,w,bandH)

    -- Tier jako 1/2/3 proceduralne pixel-stars.
    -- Każda gwiazdka ma REALNE pole 25x25 px i nigdy nie wychodzi poza pasek 36 px.
    local tier=math.max(1,math.min(3,tonumber(def and def.tier) or 1))
    local starSize=23
    local starGap=5
    local starGrid={
        "000010000",
        "000111000",
        "000111000",
        "111111111",
        "011111110",
        "001111100",
        "001101100",
        "011000110",
        "110000011",
    }
    local cell=starSize/#starGrid
    local totalW=tier*starSize+(tier-1)*starGap
    local firstX=(w-totalW)*0.5
    local firstY=h-bandH+(bandH-starSize)*0.5
    if cls=="RANGED" then
        fill(0,0,0,255)
    else
        fill(255,225,80,255)
    end
    noStroke()
    for i=1,tier do
        local sx=firstX+(i-1)*(starSize+starGap)
        for r,rowPattern in ipairs(starGrid) do
            for c=1,#rowPattern do
                if rowPattern:sub(c,c)=="1" then
                    rect(
                        sx+(c-1)*cell,
                        firstY+starSize-r*cell,
                        cell+0.35,
                        cell+0.35
                    )
                end
            end
        end
    end
    popStyle()
end

function BattleCardHUD:drawBuildCardFace(def,cardId)
    if not def then return end

    -- Kodowe jasne tlo BUILD + klasowy pasek/gwiazdki. Bez PNG.
    self:drawBuildProceduralBackground(def)

    local centerX=self.CARD_W*0.5
    local stat=def.buildStat or ""
    local iconY=self.CARD_H*0.690
    if stat=="damageMultiplier" then
        self:drawArenaDmgIcon(centerX,iconY,0.72)
    elseif stat=="hpMultiplier" then
        self:drawArenaHeartIcon(centerX,iconY+5,0.72)
    elseif stat=="attackSpeedMultiplier" then
        self:drawArenaTimerIcon(centerX,iconY+3,0.78)
    elseif stat=="supportEffectMultiplier" then
        self:drawArenaSupportIcon(centerX,iconY+2,0.75)
    elseif stat=="bleedDamageMultiplier" then
        self:drawBuildBleedIcon(centerX,iconY+2,0.82)
    elseif stat=="respectCostReduction" then
        self:drawBuildRespectIcon(centerX,iconY+1,0.82)
    elseif stat=="overkillEnabled" then
        self:drawBuildOverkillIcon(centerX,iconY+1,0.84)
    end

    local layout=def.simpleLayout or {}
    local value=layout.value or ""
    if value=="" then
        if stat=="respectCostReduction" then value="-1"
        elseif stat=="overkillEnabled" then value=""
        elseif def.buildValue then value="X"..tostring(def.buildValue) end
    end

    local statLabel=""
    if stat=="damageMultiplier" then
        statLabel="DAMAGE"
    elseif stat=="hpMultiplier" then
        statLabel="HP"
    elseif stat=="attackSpeedMultiplier" then
        statLabel="SPEED"
    elseif stat=="supportEffectMultiplier" then
        statLabel="SUPPORT"
    elseif stat=="bleedDamageMultiplier" then
        statLabel="BLEED DMG"
    elseif stat=="respectCostReduction" then
        statLabel="RESPECT"
    elseif stat=="overkillEnabled" then
        statLabel="RYKOSZET"
    end
    local buildEN=Localization and Localization.currentLanguage=="EN"
    if stat=="overkillEnabled" and buildEN then statLabel="OVERKILL" end

    local className=def.buildClass or layout.target or ""
    local black=color(0,0,0,255)

    -- Dwie linie efektu pozostaja czytelne nad etykieta klasy.
    -- RYKOSZET korzysta z tego samego rytmu co FREE X2 / SMIETNIK:
    -- dwie duze linie w tych samych wysokosciach zamiast malego napisu przy dole.
    if stat=="overkillEnabled" then
        self:drawCenteredTextFitted(
            buildEN and "OVER-" or "RYKO-",self.CARD_W*0.5,self.CARD_H*0.405,self.CARD_W*0.90,64,58,25,black
        )
        self:drawCenteredTextFitted(
            buildEN and "KILL" or "SZET",self.CARD_W*0.5,self.CARD_H*0.255,self.CARD_W*0.90,58,52,23,black
        )
    else
        self:drawCenteredTextFitted(
            value,self.CARD_W*0.5,self.CARD_H*0.455,self.CARD_W*0.88,70,68,34,black
        )
        self:drawCenteredTextFitted(
            statLabel,self.CARD_W*0.5,self.CARD_H*0.315,self.CARD_W*0.88,48,42,23,black
        )
    end

    -- Etykieta klasy BUILD ma teraz dokladnie ten sam styl, rozmiar
    -- i polozenie co etykieta klasy na kartach HERO.
    local classColor=color(255,255,255)
    if className=="RANGED" then
        classColor=color(255,225,80)
    elseif className=="MELEE" then
        classColor=color(90,170,255)
    elseif className=="TANK" then
        classColor=color(80,220,110)
    elseif className=="BLEED" then
        classColor=color(255,75,75)
    elseif className=="SUPPORT" then
        classColor=color(190,100,255)
    end

    self:drawBleedOutlinedTextBox(
        className,129.8,339.1,199,39,42,28,classColor
    )
end


------------------------------------------------
-- LOCKED / REVERSE CARD
-- Proceduralna karta zakryta: ciemna, 11x16 pikseli,

------------------------------------------------
function BattleCardHUD:drawLockedCardBack(showLogo)
    if showLogo == nil then
        showLogo = true
    end

    local w=self.CARD_W
    local h=self.CARD_H

    pushStyle()
    rectMode(CORNER)
    noStroke()

    ------------------------------------------------
    -- Baza: 11 kolumn x 16 rzedow.
    ------------------------------------------------
    local cols=11
    local rows=16
    local cellW=w/cols
    local cellH=h/rows

    local shades={
        color(7,7,8,255),
        color(12,12,14,255),
        color(18,18,21,255),
        color(24,24,28,255),
        color(31,31,36,255),
        color(40,40,46,255)
    }

    if ANDROID_PLAIN_CARDS then fill(34,34,38,255) else fill(9,9,10,255) end
    rect(0,0,w,h)

    for r=1,(ANDROID_PLAIN_CARDS and 0 or rows) do
        for c=1,cols do
            local seed =
                r*41
                + c*67
                + r*c*13

            local idx=(seed % #shades)+1
            fill(shades[idx])

            rect(
                (c-1)*cellW,
                (r-1)*cellH,
                cellW+1,
                cellH+1
            )
        end
    end

    ------------------------------------------------
    -- Delikatna ciemna rama.
    -- Android: prosty rewers (tlo + napisy), bez ramy, L-ek i obwodek.
    ------------------------------------------------
    if not ANDROID_PLAIN_CARDS then
    noFill()
    stroke(0,0,0,255)
    strokeWidth(7)
    rect(4,4,w-8,h-8)

    stroke(62,62,68,255)
    strokeWidth(3)
    rect(10,10,w-20,h-20)

    ------------------------------------------------
    -- Zolte L-ki.
    -- Geometrycznie odpowiadaja mniej wiecej:
    -- 2/3 kolumna i 2/3 rzad od gornej krawedzi
    -- oraz symetrycznie na dole.
    ------------------------------------------------
    local yellow=color(255,205,0,255)
    local black=color(0,0,0,210)

    local armW=cellW*0.88
    local armH=cellH*0.32
    local vertW=cellW*0.30
    local vertH=cellH*1.55

    local leftX=cellW*2.05-20
    local rightX=w-cellW*2.05+20
    local topY=h-cellH*2.55
    local bottomY=cellH*2.55

    local function drawL(x,y,sx,sy)
        pushMatrix()
        translate(x,y)
        scale(sx,sy)

        -- czarny pixel outline
        fill(black)
        rect(-3,-3,armW+6,armH+6)
        rect(-3,-3,vertW+6,vertH+6)

        fill(yellow)
        rect(0,0,armW,armH)
        rect(0,0,vertW,vertH)
        popMatrix()
    end

    -- Gora: prawdziwe gorne narozniki (ramiona schodza w dol).
    drawL(leftX,topY,1,-1)
    drawL(rightX,topY,-1,-1)

    -- Dol: prawdziwe dolne narozniki (ramiona ida w gore).
    drawL(leftX,bottomY,1,1)
    drawL(rightX,bottomY,-1,1)
    end
    noStroke()

    ------------------------------------------------
    -- Centralny tytul: czerwony HOOLIGAN z biala obwodka.
    -- Na prawej karcie popupu mozemy go wylaczyc.
    ------------------------------------------------
    if showLogo then
        font(self.fontName or "VCROSDMono")
        textMode(CENTER)
        local en=Localization and Localization.currentLanguage=="EN"
        local titleLines=en and {"HOOLIGAN","NUMBER","ONE"} or {"HOOLIGAN","NUMER","JEDEN"}
        local maxWidth=w*.76
        local lineStep=h*.145
        for i,label in ipairs(titleLines) do
            local size=52
            fontSize(size)
            local measured=textSize(label)
            if measured>maxWidth then size=size*maxWidth/measured end
            fontSize(size)
            local y=h*.5+(2-i)*lineStep
            if ANDROID_PLAIN_CARDS then
                if i==1 then fill(230,35,40,255) else fill(255,255,255,255) end
                text(label,w*.5,y)
            elseif i==1 then
                fill(255,255,255,255)
                for _,o in ipairs({{-3,0},{3,0},{0,-3},{0,3},{-2,-2},{-2,2},{2,-2},{2,2}}) do
                    text(label,w*.5+o[1],y+o[2])
                end
                fill(230,35,40,255);text(label,w*.5,y)
            else
                fill(0,0,0,170);text(label,w*.5+2,y-2)
                fill(255,255,255,255);text(label,w*.5,y)
            end
        end
    end

    popStyle()
end


function BattleCardHUD:drawBlueCardFace(cardId)
    if type(cardId) == "table" then
        cardId = cardId.id
    end

    local def =BlueCardTestData
        and BlueCardTestData.cards
        and BlueCardTestData.cards[cardId]
        or nil

    if not def then
        return
    end

    if def.cardFamily == "BUILD" then
        self:drawBuildCardFace(def,cardId)
        return
    end

    if def.cardFamily == "TACTICAL" or def.tacticalVisual == true then
        self:drawTacticalCardFace(def,cardId)
        return
    end

    if def.cardFamily == "FREE" or def.freeVisual == true then
        if def.arenaVisual == true then
            self:drawArenaRareCardFace(def,cardId)
        else
            self:drawFreeCardFace(def,cardId)
        end
        return
    end

    -- Nowy, uproszczony styl kart ACTION.
    if def.actionLayout then
        self:drawSimpleActionCard(def, cardId)
        return
    end

    -- Nowy, uproszczony styl kart statystycznych.
    if def.simpleLayout then
        self:drawSimpleStatCard(def, cardId)
        return
    end

    -- Piec kart efektowych BLEED.
    if def.bleedLayout then
        self:drawBleedEffectCard(def)
        return
    end

    -- Karty efektowe RANGED.
    if def.rangeLayout then
        self:drawRangedEffectCard(def)
        return
    end

    -- Karty efektowe MELEE.
    if def.meleeLayout then
        self:drawMeleeEffectCard(def)
        return
    end

    -- Karty efektowe TANK.
    if def.tankLayout then
        self:drawTankEffectCard(def)
        return
    end

    -- MARIA / ANNA x2.
    if def.supportHeroX2 and def.heroId then
        local hero =
            HeroCardTestData
            and HeroCardTestData.getHero(def.heroId)
            or nil

        self:drawSupportHeroCard(
            hero,
            "X2",
            def.respectCost or 0
        )
        return
    end

    -- SASHA / JANKY x2.
    if def.tankHeroX2 and def.heroId then
        local hero =
            HeroCardTestData
            and HeroCardTestData.getHero(def.heroId)
            or nil

        self:drawTankHeroCard(
            hero,
            "X2",
            def.respectCost or 0
        )
        return
    end

    -- SEBIX / FATHER / FRANCO x2.
    if def.rangeHeroX2 and def.heroId then
        local hero =
            HeroCardTestData
            and HeroCardTestData.getHero(def.heroId)
            or nil

        self:drawRangedHeroCard(
            hero,
            "X2",
            def.respectCost or 0
        )
        return
    end

    -- CHUDY / ALBERTO / JOBLESS x2.
    if def.meleeHeroX2 and def.heroId then
        local hero =
            HeroCardTestData
            and HeroCardTestData.getHero(def.heroId)
            or nil

        self:drawMeleeHeroCard(
            hero,
            "X2",
            def.respectCost or 0
        )
        return
    end

    -- CRACOV / WARSAW BOY / FATHER x2.
    if def.bleedHeroX2 and def.heroId then
        local hero =
            HeroCardTestData
            and HeroCardTestData.getHero(def.heroId)
            or nil

        self:drawBleedHeroCard(
            hero,
            "X2",
            def.respectCost or 0
        )
        return
    end

    local bg =
        BlueCardTestData.getBackgroundAsset
        and BlueCardTestData:getBackgroundAsset()
        or (asset and asset.hero_card_blue)

    if bg then
        pushStyle()
        spriteMode(CORNER)
        tint(255, 255, 255, 255)
        sprite(bg, 0, 0, self.CARD_W, self.CARD_H)
        noTint()
        popStyle()
    else
        pushStyle()
        rectMode(CORNER)
        stroke(70, 220, 255, 255)
        strokeWidth(5)
        fill(8, 16, 26, 255)
        rect(0, 0, self.CARD_W, self.CARD_H)
        popStyle()
    end

    local language =
        (Localization and Localization.currentLanguage)
        or "PL"

    local copy = def[language] or def.PL or def.EN or {}
    local title = copy.title or copy.line1 or ""
    local line2 = copy.line2 or ""
    local description = copy.description or ""

    if title ~= "" then
        self:drawTextInBox(
            string.upper(title),
            28, 42, 232, 94,
            34, 16,
            color(255, 255, 255)
        )
    end

    if line2 ~= "" then
        self:drawTextInBox(
            string.upper(line2),
            28, 96, 232, 142,
            31, 15,
            color(255, 255, 255)
        )
    end

    -- Karty powiazane z HERO pokazuja jego sprite, bez kosztu/cooldownu.
    local heroId = def.heroId or def.heroA
    local hero =
        heroId
        and HeroCardTestData
        and HeroCardTestData.getHero(heroId)
        or nil

    if hero then
        local spriteAsset = HeroCardTestData.resolveAsset(hero.spriteCandidates)
        if spriteAsset then
            pushStyle()
            spriteMode(CENTER)
            tint(255, 255, 255, 255)
            sprite(spriteAsset, 130, 196, 116, 158)
            noTint()
            popStyle()
        end
    elseif def.iconAsset and asset then
        local ok, icon = pcall(function() return asset[def.iconAsset] end)
        if ok and icon then
            pushStyle()
            spriteMode(CENTER)
            tint(255,255,255,255)
            sprite(icon, 130, 196, 118, 118)
            noTint()
            popStyle()
        end
    end

    if description ~= "" then
        self:drawTextInBox(
            string.upper(description),
            26, 274, 234, 338,
            24, 13,
            color(252, 229, 101)
        )
    end
end


function BattleCardHUD:getHeroAvailabilityState(card)
    if
        not card
        or card.kind ~= "hero"
    then
        return false, 0
    end

    local heroId = card.id

    local cooldown =
        (
            heroCooldownRemaining
            and heroCooldownRemaining[heroId]
        )
        or 0

    local cost =
        getHeroRespectCost
        and getHeroRespectCost(heroId)
        or 0

    local enoughRespect =
        (respect or 0) >= (cost or 0)

    return
        (cooldown > 0 or not enoughRespect),
        cooldown
end


function BattleCardHUD:drawHeroAvailabilityOverlay(card)
    local unavailable, cooldown =
        self:getHeroAvailabilityState(card)

    if (cooldown or 0) <= 0 and self._heroCdTotal and card then
        self._heroCdTotal[card.id] = nil
    end

    if not unavailable then
        return
    end

    -- V44: tort odliczania. Calkowity czas = najwiekszy widziany od startu
    -- cooldownu (logika gry pamieta tylko pozostaly czas).
    self._heroCdTotal = self._heroCdTotal or {}
    local id = card.id
    if cooldown > 0 then
        local tot = self._heroCdTotal[id]
        if not tot or cooldown > tot then tot = cooldown; self._heroCdTotal[id] = tot end
        self:drawCooldownPie(self.CARD_W * 0.5, self.CARD_H * 0.62, cooldown / tot)
    else
        self._heroCdTotal[id] = nil
    end
end


function BattleCardHUD:drawCardLock(card)
    if not card then return end
    local lock = card.lockRemaining or 0
    if lock <= 0 then return end
    pushStyle()
    rectMode(CORNER)
    noStroke()
    -- Karta juz przygaszona (brak respektu / cooldown) nie dostaje drugiej nakladki.
    if not self._cardAlreadyDimmed then
        fill(0, 0, 0, 158)
        rect(0, 0, self.CARD_W, self.CARD_H)
    end
    font(self.fontName)
    textMode(CENTER)
    fontSize(62)
    -- V44: tort odliczania blokady.
    if not card._lockTotal or lock > card._lockTotal then card._lockTotal = lock end
    self:drawCooldownPie(self.CARD_W * 0.5, self.CARD_H * 0.62, lock / card._lockTotal)
    popStyle()
end

function BattleCardHUD:drawCardAt(card, x, y, scaleValue, angleValue, alphaValue)
    if not card then
        return
    end

    pushMatrix()
    translate(
        x,
        y
    )
    rotate(
        angleValue or 0
    )
    scale(
        scaleValue or 1.0
    )
    translate(
        -self.CARD_W * 0.5,
        -self.CARD_H * 0.5
    )

    pushStyle()

    local unavailable = false
    local faceAlpha = alphaValue or 255
    if faceAlpha < 255 then
        tint(255, 255, 255, faceAlpha)
    end

    if card.kind == "hero" then
        unavailable = self:getHeroAvailabilityState(card)
        self:drawHeroCardFace(card.id, nil)
    elseif card.kind == "blue" then
        local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[card.id]
        unavailable = def and def.cardFamily == "BUILD"
            and not self._suppressUnavailableDim
            and (respect or 0) < self:getBlueRespectCost(card.id)
        self:drawBlueCardFace(card.id)
    end

    noTint()
    if unavailable then
        -- Draw in the card's own coordinates, without switching away from the arena render target.
        rectMode(CORNER)
        noStroke()
        fill(0, 0, 0, 158 * faceAlpha / 255)
        rect(0, 0, self.CARD_W, self.CARD_H)
    end
    self._cardAlreadyDimmed = unavailable

    -- Cooldown pozostaje czytelny nad przygaszona karta.
    self:drawHeroAvailabilityOverlay(card)

    self:drawCardLock(
        card
    )
    self._cardAlreadyDimmed = false

    noTint()
    popStyle()
    popMatrix()
end


function BattleCardHUD:drawSlot(slotIndex, x, y, scaleValue, angleValue)
    local card =
        self.deckManager
        and self.deckManager:getHandCard(
            slotIndex
        )
        or nil

    if not card then
        return
    end

    local shakeX =
        self:getCardShakeOffset(
            slotIndex
        )

    -- BUILD PULSE: grywalna karta BUILD "oddycha" i co chwile przelatuje po niej blysk.
    local buildPulse = self:isBuildPulseCard(card)
    local drawScale = scaleValue or 1.0
    local t = (self.handIdleTime or 0) + slotIndex * 0.37
    if buildPulse then
        local period = self.buildPulsePeriod or 2.5
        local b = 0.5 - 0.5 * math.cos(t / period * math.pi * 2)
        drawScale = drawScale * (1 + (self.buildPulseAmount or 0.035) * b)
    end

    -- CARD UPGRADE: objeta karta HERO podskakuje po zagraniu karty rozwoju.
    local upgradeP, upgradeFx = self:getCardUpgradePhase(card)
    if upgradeP then
        local hop = math.sin(upgradeP * math.pi)
        drawScale = drawScale * (1 + CARD_UPGRADE.cardScale * hop)
        y = (y or 0) + CARD_UPGRADE.cardLift * hop
    end

    -- GOLD: pulsujaca zlota poswiata pod karta + mocniejszy zloty blysk.
    -- FREE (niebieskie): to samo w jasnoniebieskim kolorze.
    local goldPulse = self:isGoldPulseCard(card)
    local freePulse = not goldPulse and self:isFreeBluePulseCard(card)
    if goldPulse then
        self:drawGoldGlow((x or 0) + shakeX, y, drawScale, angleValue, t)
    elseif freePulse then
        self:drawGoldGlow((x or 0) + shakeX, y, drawScale, angleValue, t, BattleCardHUD.freeGlowColor)
    end

    self:drawCardAt(
        card,
        (x or 0) + shakeX,
        y,
        drawScale,
        angleValue,
        255
    )

    if upgradeP then
        -- Blysk w kolorze statystyki (czarna SPEED -> bialy blysk, czarny bylby niewidoczny).
        local c = upgradeFx.color
        if c[1] + c[2] + c[3] < 60 then c = {255,255,255} end
        self:drawBuildShine((x or 0) + shakeX, y, drawScale, angleValue,
            upgradeP * CARD_UPGRADE.shineSweep,
            {period = 99, sweep = CARD_UPGRADE.shineSweep, r = c[1], g = c[2], b = c[3],
             layers = {{70, 120}, {34, 220}}})
    elseif buildPulse then
        self:drawBuildShine((x or 0) + shakeX, y, drawScale, angleValue, t)
    elseif goldPulse then
        self:drawBuildShine((x or 0) + shakeX, y, drawScale, angleValue, t, self.goldShineStyle)
    elseif freePulse then
        self:drawBuildShine((x or 0) + shakeX, y, drawScale, angleValue, t, self.freeShineStyle)
    end
end

-- Darmowa niebieska karta FREE (nie zlota) po zdjeciu 3 s blokady.
function BattleCardHUD:isFreeBluePulseCard(card)
    if not card or card.kind ~= "blue" or self.discardModalActive then return false end
    local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[card.id]
    if not def or def.cardFamily ~= "FREE" or def.arenaVisual == true then return false end
    if self.deckManager and self.deckManager.isCardLocked and self.deckManager:isCardLocked(card) then return false end
    return true
end

BattleCardHUD.freeGlowColor = {120, 210, 255}
BattleCardHUD.freeShineStyle = {
    period = 2.0, sweep = 0.40,
    r = 215, g = 245, b = 255,
    layers = {{54, 80}, {26, 170}}
}

-- Zlota karta (FREE ARENA, nie niebieska) po zdjeciu 3 s blokady.
function BattleCardHUD:isGoldPulseCard(card)
    if not card or card.kind ~= "blue" or self.discardModalActive then return false end
    local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[card.id]
    if not def or def.arenaVisual ~= true or def.arenaBlueVisual == true then return false end
    if self.deckManager and self.deckManager.isCardLocked and self.deckManager:isCardLocked(card) then return false end
    return true
end

BattleCardHUD.goldShineStyle = {
    period = 2.0, sweep = 0.40,
    r = 255, g = 236, b = 140,
    layers = {{54, 80}, {26, 170}}
}

-- Pikselowa aura: 3 warstwy coraz wiekszych prostokatow pod karta.
function BattleCardHUD:drawGoldGlow(x, y, scaleValue, angleValue, t, glowColor)
    local gr = glowColor and glowColor[1] or 255
    local gg = glowColor and glowColor[2] or 205
    local gb = glowColor and glowColor[3] or 40
    local period = self.goldGlowPeriod or 1.6
    local pulse = 0.5 - 0.5 * math.cos(t / period * math.pi * 2)
    local W,H = self.CARD_W, self.CARD_H
    pushMatrix()
    translate(x, y)
    rotate(angleValue or 0)
    scale(scaleValue or 1)
    pushStyle()
    rectMode(CENTER)
    noStroke()
    local rings = {{22, 40}, {14, 70}, {7, 110}}
    for _,ring in ipairs(rings) do
        local grow = ring[1] * (0.55 + 0.45 * pulse)
        fill(gr, gg, gb, ring[2] * (0.35 + 0.65 * pulse))
        rect(0, 0, W + grow * 2, H + grow * 2)
    end
    popStyle()
    popMatrix()
end

function BattleCardHUD:isBuildCardRef(card)
    if not card or card.kind ~= "blue" then return false end
    local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[card.id]
    return def ~= nil and def.cardFamily == "BUILD"
end

function BattleCardHUD:isBuildPulseCard(card)
    if not card or card.kind ~= "blue" or self.discardModalActive then return false end
    local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[card.id]
    if not def or def.cardFamily ~= "BUILD" then return false end
    if self.deckManager and self.deckManager.isCardLocked and self.deckManager:isCardLocked(card) then return false end
    return (respect or 0) >= self:getBlueRespectCost(card.id)
end

-- Ukosny pas swiatla przelatujacy przez karte. Rysowany pikselowymi
-- paskami 12 px (styl gry), zawsze w obrysie karty - bez maski i mesh.
function BattleCardHUD:drawBuildShine(x, y, scaleValue, angleValue, t, style)
    local period = (style and style.period) or self.buildShinePeriod or 3.2
    local sweep = (style and style.sweep) or self.buildShineSweep or 0.55
    local local_t = t % period
    if local_t > sweep then return end
    local p = local_t / sweep
    local W,H = self.CARD_W, self.CARD_H
    local slope = 0.45
    local travel = W + H * slope + 120
    local center = -60 + travel * p
    local step = 12

    pushMatrix()
    translate(x, y)
    rotate(angleValue or 0)
    scale(scaleValue or 1)
    translate(-W * 0.5, -H * 0.5)
    pushStyle()
    rectMode(CORNER)
    noStroke()
    local fade = math.sin(p * math.pi)
    local layers = (style and style.layers) or {{46, 55}, {22, 120}}
    local cr = (style and style.r) or 255
    local cg = (style and style.g) or 255
    local cb = (style and style.b) or 255
    for _,layer in ipairs(layers) do
        local half, alpha = layer[1] * 0.5, layer[2] * fade
        fill(cr, cg, cb, alpha)
        local yy = 0
        while yy < H do
            local h = math.min(step, H - yy)
            local cx = center - (yy + h * 0.5) * slope
            local x0 = math.max(0, cx - half)
            local x1 = math.min(W, cx + half)
            if x1 > x0 then rect(x0, yy, x1 - x0, h) end
            yy = yy + step
        end
    end
    popStyle()
    popMatrix()
end


------------------------------------------------
-- CARD UPGRADE FX (BUILD / niebieskie TA ARENA / zlote)
-- Po zagraniu karty rozwoju wszystkie objete karty HERO w rece naraz:
-- podskakuja z blyskiem, a nad kazda wyskakuje napis w stylu APTECZKI
-- (bonusBurst z CombatText: rozmiar 30, rosnie do 2.15x, unosi sie, fade).
--
-- SPIS KART (kolor napisu = statystyka):
--   DMG    czerwony  - BUILD damage, +5/+10 DMG (niebieskie), X1.5/X2 DMG (zlote)
--   HP     zielony   - BUILD hp, +10 HP (niebieska), X1.5/X2 HP (zlote)
--   RESPECT niebieski - BUILD -1 RESPECT
--   SPEED  czarny    - BUILD speed, X1.25 SPEED (zlota)
--   SUPPORT fioletowy - BUILD support, +5 SUPPORT (niebieska), X1.5 SUPPORT (zlota) - tylko SUPPORT
--   BLEED  czerwony  - BUILD bleed, +5 BLEED (niebieska) - tylko BLEED
--   RYKOSZET czerwony - BUILD rykoszet, RYKOSZET WSZYSCY (zlota)
-- BUILD dziala na karty swojej klasy; DMG/HP/SPEED/RYKOSZET z kart
-- niebieskich i zlotych na wszystkie karty HERO.
------------------------------------------------
CARD_UPGRADE = {
    cardTime = 0.45,    -- podskok karty
    cardScale = 0.12,
    cardLift = 25,
    shineSweep = 0.45,
    labelTime = 1.20,   -- lot od karty do srodka ekranu
    labelSize = 39,     -- APTECZKA (30) +30%
    labelOutline = 3    -- biala obwodka
}

-- NAPIS ZAGRANEJ KARTY: jeden duzy napis w miejscu puszczenia karty
-- (na wysokosci srodka ekranu). Start od razu w pelnym rozmiarze
-- ("ZA MALO RESPEKTU" 100 px +20%), potem rosnie i jednoczesnie zanika.
CARD_PLAY_CAPTION = {
    size = 120,         -- rozmiar startowy
    grow = 0.60,        -- koncowy rozmiar = size * (1 + grow)
    time = 1.65,        -- jak caly napis ZA MALO RESPEKTU
    fullAlpha = 0.25,   -- tyle sekund pelnej widocznosci, potem zanik
    outline = 3         -- V47: biala obwodka (przy 120 px)
}

-- Nazwy statystyk w napisie (oryginalne, bez tlumaczenia).
CARD_PLAY_STAT_NAME = {
    DMG = "DAMAGE", HP = "HP", SPEED = "SPEED", SUPPORT = "SUPPORT",
    BLEED = "BLEED", RESPECT = "RESPECT"
}

CARD_UPGRADE_COLORS = {
    DMG = {235,25,35},
    HP = {80,255,120},
    RESPECT = {20,70,235},
    SPEED = {90,200,255},   -- jasny niebieski
    SUPPORT = {190,100,255},
    BLEED = {235,25,35},
    OVERKILL = {235,25,35}
}

-- Niebieskie i zlote karty TA ARENA: statystyka, napis, klasa (nil = wszyscy HERO).
CARD_UPGRADE_ARENA = {
    free_arena_damage_plus5 = {"DMG","+5"},
    free_arena_damage_plus10 = {"DMG","+10"},
    free_arena_hp_plus10 = {"HP","+10"},
    free_arena_support_plus5 = {"SUPPORT","+5","SUPPORT"},
    free_arena_bleed_plus5 = {"BLEED","+5","BLEED"},
    free_arena_damage_x15 = {"DMG","X1.5"},
    free_arena_damage_x2 = {"DMG","X2"},
    free_arena_hp_x15 = {"HP","X1.5"},
    free_arena_hp_x2 = {"HP","X2"},
    free_arena_attack_speed_x125 = {"SPEED","X1.25"},
    free_arena_support_x15 = {"SUPPORT","X1.5","SUPPORT"},
    free_arena_overkill_all = {"OVERKILL",nil}
}

local BUILD_STAT_KIND = {
    damageMultiplier = "DMG",
    hpMultiplier = "HP",
    attackSpeedMultiplier = "SPEED",
    supportEffectMultiplier = "SUPPORT",
    bleedDamageMultiplier = "BLEED",
    respectCostReduction = "RESPECT",
    overkillEnabled = "OVERKILL"
}

function BattleCardHUD:getHeroCardClass(heroId)
    if self:isRangedHeroId(heroId) then return "RANGED" end
    if self:isMeleeHeroId(heroId) then return "MELEE" end
    if self:isTankHeroId(heroId) then return "TANK" end
    if self:isBleedHeroId(heroId) then return "BLEED" end
    if self:isSupportHeroId(heroId) then return "SUPPORT" end
    return nil
end

-- Zwraca: rodzaj statystyki, napis, klasa docelowa (nil = wszyscy) albo nil.
function BattleCardHUD:getCardUpgradeInfo(card)
    if not card or card.kind ~= "blue" then return nil end
    local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[card.id]
    if not def then return nil end
    local en = Localization and Localization.currentLanguage == "EN"
    if def.cardFamily == "BUILD" then
        local kind = BUILD_STAT_KIND[def.buildStat or ""]
        if not kind then return nil end
        local label
        if kind == "RESPECT" then
            label = "-1"
        elseif kind == "OVERKILL" then
            label = en and "OVERKILL" or "RYKOSZET"
        else
            local layout = def.simpleLayout or {}
            label = layout.value or (def.buildValue and ("X"..tostring(def.buildValue))) or "+"
        end
        return kind, label, string.upper(tostring(def.buildClass or ""))
    end
    local info = CARD_UPGRADE_ARENA[card.id]
    if not info then return nil end
    local label = info[2] or (en and "OVERKILL" or "RYKOSZET")
    return info[1], label, info[3]
end

function BattleCardHUD:startCardUpgradeFx(playedCard)
    local kind, label, cls = self:getCardUpgradeInfo(playedCard)
    if not kind or not self.deckManager then return end
    local color = CARD_UPGRADE_COLORS[kind]
    local name = CARD_PLAY_STAT_NAME[kind]
    self.cardPlayCaption = {
        text = name and (name.." "..tostring(label)) or tostring(label),
        color = color,
        x = self._playedReleaseX or (GAME_W or 2560) * 0.5,
        startAt = ElapsedTime or 0
    }
    -- Najpierw reka sie przesuwa (handTransition), potem wszystkie karty naraz.
    local delay = self.handTransitionDuration or 0.34
    self.cardUpgradeFx = self.cardUpgradeFx or {}
    for slotIndex = 1, self:getHandSize() do
        local card = self.deckManager:getHandCard(slotIndex)
        if card and card.kind == "hero" and card.uid
            and (cls == nil or cls == "" or self:getHeroCardClass(card.id) == cls) then
            table.insert(self.cardUpgradeFx, {
                uid = card.uid, color = color, label = label,
                delay = delay, t = 0
            })
        end
    end
end

function BattleCardHUD:updateCardUpgradeFx(dt)
    local list = self.cardUpgradeFx
    if not list then return end
    local total = math.max(CARD_UPGRADE.cardTime, CARD_UPGRADE.labelTime)
    for i = #list, 1, -1 do
        local fx = list[i]
        fx.t = fx.t + (dt or 0)
        if fx.t > fx.delay + total then table.remove(list, i) end
    end
    if #list == 0 then self.cardUpgradeFx = nil end
end

-- Faza podskoku (0..1) dla karty w rece albo nil.
function BattleCardHUD:getCardUpgradePhase(card)
    local list = self.cardUpgradeFx
    if not list or not card or not card.uid then return nil end
    for _,fx in ipairs(list) do
        if fx.uid == card.uid then
            local lt = fx.t - fx.delay
            if lt >= 0 and lt <= CARD_UPGRADE.cardTime then
                return lt / CARD_UPGRADE.cardTime, fx
            end
            return nil
        end
    end
    return nil
end

function BattleCardHUD:findHandPoseByUID(uid)
    if not uid or not self.deckManager then return nil end
    for slotIndex = 1, self:getHandSize() do
        local card = self.deckManager:getHandCard(slotIndex)
        if card and card.uid == uid then
            local vx, vy = self:getCardVisualPose(slotIndex)
            return vx or self:getSlotX(slotIndex), vy or self:getFanY(slotIndex)
        end
    end
    return nil
end

-- Napis zagranej karty (CARD_PLAY_CAPTION). Karty w rece nadal podskakuja
-- (getCardUpgradePhase), ale bez osobnych napisow nad kazda karta.
function BattleCardHUD:drawCardUpgradeFx()
    local fx = self.cardPlayCaption
    if not fx then return end
    local c = CARD_PLAY_CAPTION
    local age = (ElapsedTime or 0) - fx.startAt
    if age < 0 or age >= c.time then
        self.cardPlayCaption = nil
        return
    end
    local w, h = GAME_W or 2560, GAME_H or 1440
    local p = age / c.time
    local growth = 1 + c.grow * (1 - (1 - p) * (1 - p))
    local alpha = 255
    if age > c.fullAlpha then
        alpha = 255 * math.max(0, 1 - (age - c.fullAlpha) / (c.time - c.fullAlpha))
    end
    pushStyle()
    font("VCROSDMono")
    textMode(CENTER)
    -- Pozycja liczona dla rozmiaru startowego: caly napis miesci sie w ekranie.
    local size = c.size
    fontSize(size)
    local width = textSize(fx.text)
    if width > w * .9 then size = size * w * .9 / width; fontSize(size); width = textSize(fx.text) end
    local x = math.max(width * .5 + 30, math.min(w - width * .5 - 30, fx.x))
    local y = h * 0.5
    size = size * growth
    fontSize(size)
    local o = math.max(1, c.outline * size / c.size)
    fill(255, 255, 255, alpha)
    for _,off in ipairs({{-o,0},{o,0},{0,-o},{0,o},{-o,-o},{o,o},{-o,o},{o,-o}}) do text(fx.text, x + off[1], y + off[2]) end
    local col = fx.color or {255,255,255}
    fill(col[1], col[2], col[3], alpha)
    text(fx.text, x, y)
    popStyle()
end

function BattleCardHUD:drawHandTransition()
    local tr =
        self.handTransition

    if not tr then
        return false
    end

    local duration =
        tr.duration
        or 0.34

    local raw =
        math.max(
            0,
            math.min(
                1,
                (tr.timer or 0)
                /
                duration
            )
        )

    local p =
        battleCardEaseInOut(
            raw
        )

    local baseY =
        self:getSlotY()

    ------------------------------------------------
    -- KARTY, KTORE ZOSTAJA W RECE
    -- + NOWA KARTA WCHODZACA Z PRAWEJ
    ------------------------------------------------
    for _, mover in ipairs(tr.movers or {}) do
        local x =
            (mover.fromX or mover.toX)
            +
            (
                (mover.toX or 0)
                -
                (mover.fromX or mover.toX)
            )
            *
            p

        local angle =
            (mover.fromAngle or 0)
            +
            (
                (mover.toAngle or 0)
                -
                (mover.fromAngle or 0)
            )
            *
            p

        local scaleValue = 1.0

        if mover.incoming then
            -- Delikatne "wbicie" nowej karty na koniec reki.
            scaleValue =
                0.90
                +
                0.10
                *
                battleCardEaseOutCubic(
                    raw
                )
        end

        local moverY =
            (mover.fromY or baseY)
            +
            (
                (mover.toY or baseY)
                -
                (mover.fromY or baseY)
            )
            *
            p

        if mover.incoming then
            moverY =
                moverY
                +
                (self.incomingArcHeight or 0)
                *
                math.sin(
                    raw
                    *
                    math.pi
                )
        end

        self:drawCardAt(
            mover.card,
            x,
            moverY,
            scaleValue,
            angle,
            255
        )
    end

    ------------------------------------------------
    -- ZAGRANA KARTA
    -- Najpierw wychodzi do gory, potem po luku ucieka w lewo.
    -- W locie coraz mocniej przechyla sie w lewo.
    ------------------------------------------------
    if
        tr.discardPlayed
        and tr.playedCard
    then
        local discardRaw =
            math.max(
                0,
                math.min(
                    1,
                    (tr.timer or 0)
                    /
                    (self.discardFlightDuration or 0.48)
                )
            )

        local d =
            battleCardEaseInOut(
                discardRaw
            )

        -- Poczatkowo mniej ruchu X = karta najpierw "wyskakuje".
        local xProgress =
            d ^ 1.28

        local x =
            (tr.playedX or 0)
            +
            (
                (self.discardTargetX or 0)
                -
                (tr.playedX or 0)
            )
            *
            xProgress

        local y =
            (tr.playedY or baseY)
            +
            (self.discardArcHeight or GAME_H*0.155)
            *
            math.sin(
                d
                *
                math.pi
            )
            +
            (self.discardEndLift or 0)
            *
            d

        local scaleValue =
            1.0
            -
            0.24
            *
            d

        local angle =
            (tr.playedAngle or 0)
            -
            18
            *
            d

        local alpha =
            255
            *
            (
                1
                -
                0.18
                *
                d
            )

        self:drawCardAt(
            tr.playedCard,
            x,
            y,
            scaleValue,
            angle,
            alpha
        )
    end

    return true
end


function BattleCardHUD:drawCardsUsedPulse()

    if
        not self.cardsUsedPulseTimer
        or self.cardsUsedPulseTimer <= 0
        or not self.deckManager
    then
        return
    end

    local duration =
        self.cardsUsedPulseDuration
        or 0.34

    local elapsed =
        duration
        -
        self.cardsUsedPulseTimer

    local p =
        math.max(
            0,
            math.min(
                1,
                elapsed
                /
                duration
            )
        )

    -- Jedno mocne uderzenie:
    -- 1.00 -> 1.28 -> 1.00.
    local pulse =
        math.sin(
            p
            *
            math.pi
        )

    local scaleValue =
        1
        +
        (self.cardsUsedPulseScale or 0.28)
        *
        pulse

    local x =
        self.pendingRecycleTargetX
        or 1665

    local y =
        GAME_H
        -
        (
            self.pendingRecycleTargetYTop
            or 620
        )

    if
        stageHUD
        and
        stageHUD.getCardsUsedNumberPosition
    then
        x, y =
            stageHUD:getCardsUsedNumberPosition()
    end

    local count = 0

    if self.deckManager.getRecycleDiscardCount then
        count =
            self.deckManager:getRecycleDiscardCount()

    elseif self.deckManager.getHeroDiscardCount then
        count =
            self.deckManager:getHeroDiscardCount()
    end

    local baseSize = 88

    if
        stageHUD
        and
        stageHUD.cardsNumberFontSize
    then
        baseSize =
            stageHUD.cardsNumberFontSize
    end

    local fontName =
        (
            stageHUD
            and stageHUD.fontName
        )
        or self.fontName
        or "VCROSDMono"

    pushStyle()
    font(fontName)
    textMode(CENTER)

    -- Delikatny niebieski "ghost" pod cyfra przy samym popie.
    local ghostAlpha =
        85
        *
        pulse

    fill(
        90,
        180,
        255,
        ghostAlpha
    )

    fontSize(
        baseSize
        *
        (
            scaleValue
            +
            0.10 * pulse
        )
    )

    text(
        string.format(
            "%02d",
            math.max(
                0,
                math.floor(
                    count
                    or 0
                )
            )
        ),
        x,
        y
    )

    -- Glowna cyfra.
    fill(
        20,
        70,
        235,
        255
    )

    fontSize(
        baseSize
        *
        scaleValue
    )

    text(
        string.format(
            "%02d",
            math.max(
                0,
                math.floor(
                    count
                    or 0
                )
            )
        ),
        x,
        y
    )

    popStyle()
end




function BattleCardHUD:isDiscardModalActive()
    return self.discardModalActive == true
end

function BattleCardHUD:getDiscardSelectedTarget(index, count)
    count = math.max(1, count or #(self.discardSelected or {}))
    local centerX = GAME_W * 0.5
    local spacing = self.discardModalSpacing or 430
    return centerX + (index - (count + 1) * 0.5) * spacing,
           self.discardModalSelectY or GAME_H * 0.56
end

function BattleCardHUD:refreshDiscardSelectedTargets()
    local selected = self.discardSelected or {}
    for i,item in ipairs(selected) do
        item.targetX, item.targetY =
            self:getDiscardSelectedTarget(i, #selected)
    end
end

function BattleCardHUD:startDiscardModal()
    self.discardModalActive = true
    self.discardModalPhase = "opening"
    self.discardModalFade = 0
    self.discardSelected = {}
    self.discardModalDrag = nil
    self.discardModalConfirmTimer = 0
    self.discardModalResumeTimer = 0
    self.discardModalWarningTimer = 0
    self.discardModalOKShakeTimer = 0
    self:clearTouch()
    self.preview = nil
    self.dragReturn = nil
end

function BattleCardHUD:isInsideDiscardOK(x, y)
    local cx = self.discardModalOKX or 2138.2
    local cy = self.discardModalOKY or (GAME_H - 748.6)

    local w = 150
    local h = 78

    local okAsset = self:getAssetByName("ok_button")
    if okAsset then
        w = okAsset.width or w
        h = okAsset.height or h
    end

    return x >= cx-w*0.5 and x <= cx+w*0.5
       and y >= cy-h*0.5 and y <= cy+h*0.5
end

function BattleCardHUD:findDiscardSelectedAtTouch(px, py)
    for i = #(self.discardSelected or {}), 1, -1 do
        local item = self.discardSelected[i]
        local dx = px - (item.x or item.targetX or 0)
        local dy = py - (item.y or item.targetY or 0)
        local halfW = self.CARD_W * (self.discardModalCardScale or 1.5) * 0.5
        local halfH = self.CARD_H * (self.discardModalCardScale or 1.5) * 0.5
        if math.abs(dx) <= halfW and math.abs(dy) <= halfH then
            return i, item
        end
    end
    return nil, nil
end

function BattleCardHUD:addHandCardToDiscardSelection(slot, releaseX, releaseY)
    if #(self.discardSelected or {}) >= (self.discardModalMax or 3) then
        self:startCardShake(slot)
        return false
    end
    if not self.deckManager or not self.deckManager.takeHandCard then return false end

    local card = self.deckManager:takeHandCard(slot)
    if not card then return false end

    table.insert(self.discardSelected, {
        card = card,
        uid = card.uid,
        x = releaseX or GAME_W*0.5,
        y = releaseY or self.discardModalSelectY,
        targetX = releaseX or GAME_W*0.5,
        targetY = releaseY or self.discardModalSelectY
    })
    self:refreshDiscardSelectedTargets()

    -- Losowy dzwiek karty przy wybraniu jej do wymiany.
    self:playRandomCardPlaySound()

    for i=1,self:getHandSize() do
        local c = self.deckManager:getHandCard(i)
        if c then self:getHandVisual(c, i) end
    end
    return true
end

function BattleCardHUD:returnDiscardSelectedToHand(index, releaseX)
    local item = self.discardSelected and self.discardSelected[index]
    if not item or not item.card or not self.deckManager then return false end

    local hand = self.deckManager:getHand() or {}
    local occupied = 0
    for i=1,self:getHandSize() do if hand[i] then occupied = occupied + 1 end end

    local targetSlot = occupied + 1
    local bestDist = math.huge
    for i=1,occupied do
        local c = hand[i]
        if c then
            local v = self:getHandVisual(c, i)
            local d = math.abs((releaseX or 0) - (v.targetX or self:getSlotX(i)))
            if d < bestDist then
                bestDist = d
                targetSlot = i
            end
        end
    end

    local card = item.card
    local fromX, fromY = item.x, item.y
    table.remove(self.discardSelected, index)
    self.deckManager:insertHandCardObject(card, targetSlot)
    self:refreshDiscardSelectedTargets()

    local visual = self:getHandVisual(card, targetSlot)
    visual.x = releaseX or fromX or visual.targetX
    visual.y = fromY or self.discardModalSelectY
    visual.angle = 0

    for i=1,self:getHandSize() do
        local c = self.deckManager:getHandCard(i)
        if c then self:getHandVisual(c, i) end
    end
    return true
end

function BattleCardHUD:beginDiscardConfirmation()
    if #(self.discardSelected or {}) <= 0 then
        self.discardModalWarningTimer = 0
        self.discardModalOKShakeTimer = 0.42
        return false
    end

    self.discardModalWarningTimer = 0
    self.discardModalOKShakeTimer = 0
    self.discardModalPhase = "confirming"
    self.discardModalConfirmTimer = 0
    self.discardModalDrag = nil
    for _,item in ipairs(self.discardSelected or {}) do
        item.startConfirmX = item.x or item.targetX
        item.startConfirmY = item.y or item.targetY
    end
    return true
end

function BattleCardHUD:finishDiscardConfirmation()
    local before = {}
    for i=1,self:getHandSize() do
        local c = self.deckManager:getHandCard(i)
        if c and c.uid then before[c.uid] = true end
    end

    for _,item in ipairs(self.discardSelected or {}) do
        if self.deckManager.discardDetachedCard then
            self.deckManager:discardDetachedCard(item.card)
        end
    end
    self.discardSelected = {}

    if self.deckManager.refillDroppedSlots then
        self.deckManager:refillDroppedSlots()
    elseif self.deckManager.fillHand then
        self.deckManager:fillHand()
    end

    local launchX = GAME_W + self.CARD_W * 0.45
    local launchY = -self.CARD_H * 0.18
    local offset = 0
    for i=1,self:getHandSize() do
        local c = self.deckManager:getHandCard(i)
        if c and c.uid and not before[c.uid] then
            local v = self:getHandVisual(c, i)
            v.x = launchX + offset*42
            v.y = launchY - offset*24
            v.angle = -8

            -- Przy wymianie nowe karty wlatuja kolejno.
            -- 1. od razu, 2. po 0.30 s, 3. po 0.60 s.
            v.exchangeFlyDelay =
                offset * (self.discardExchangeStagger or 0.30)
            v.exchangeFlySoundPlayed = false

            offset = offset + 1
        end
    end

    self.discardModalPhase = "resume_delay"
    self.discardModalResumeTimer = 0
end

function BattleCardHUD:updateDiscardModal(realDt)
    if not self.discardModalActive then return end
    realDt = math.max(0, realDt or 0)

    self.discardModalWarningTimer =
        math.max(0, (self.discardModalWarningTimer or 0) - realDt)

    self.discardModalOKShakeTimer =
        math.max(0, (self.discardModalOKShakeTimer or 0) - realDt)

    if self.discardModalPhase == "opening" then
        self.discardModalFade = math.min(
            1,
            (self.discardModalFade or 0)
            + realDt/(self.discardModalFadeDuration or 0.30)
        )
        if self.discardModalFade >= 1 then
            self.discardModalPhase = "choosing"
        end

    elseif self.discardModalPhase == "confirming" then
        self.discardModalConfirmTimer =
            (self.discardModalConfirmTimer or 0) + realDt

        local raw = math.min(
            1,
            self.discardModalConfirmTimer/(self.discardModalConfirmDuration or 0.46)
        )
        local p = battleCardEaseInOut(raw)
        for _,item in ipairs(self.discardSelected or {}) do
            item.x = item.startConfirmX
            item.y = item.startConfirmY
                + (GAME_H + self.CARD_H - item.startConfirmY)*p
        end

        if raw >= 1 then
            self:finishDiscardConfirmation()
        end

    elseif self.discardModalPhase == "resume_delay" then
        self.discardModalResumeTimer =
            (self.discardModalResumeTimer or 0) + realDt

        local delay = self.discardModalResumeDelay or 1.0
        local fadeStart = math.max(0, delay-0.28)
        if self.discardModalResumeTimer >= fadeStart then
            self.discardModalFade =
                1-math.min(1,(self.discardModalResumeTimer-fadeStart)/0.28)
        end

        if self.discardModalResumeTimer >= delay then
            self.discardModalActive = false
            self.discardModalPhase = nil
            self.discardModalFade = 0
            self.discardModalDrag = nil
        end
    end

    if self.discardModalPhase == "choosing"
       or self.discardModalPhase == "opening" then
        local k = 1-math.exp(-12*realDt)
        for _,item in ipairs(self.discardSelected or {}) do
            item.x = (item.x or item.targetX)
                + ((item.targetX or item.x)-(item.x or item.targetX))*k
            item.y = (item.y or item.targetY)
                + ((item.targetY or item.y)-(item.y or item.targetY))*k
        end
    end
end

function BattleCardHUD:drawDiscardModalOverlay()
    -- Celowo puste.
    -- Nie przyciemniamy juz calego ekranu; ciemny panel jest rysowany
    -- lokalnie w drawDiscardModalTopLayer().
end


function BattleCardHUD:drawDiscardModalTopLayer()
    if not self.discardModalActive then return end

    local fade = math.max(0, math.min(1, self.discardModalFade or 0))
    if fade <= 0 then return end

    ------------------------------------------------
    -- 1. CIEMNY, MOCNO ZAOKRAGLONY PANEL
    ------------------------------------------------
    pushStyle()
    noStroke()
    fill(
        0,
        0,
        0,
        (self.discardModalPanelAlpha or (0.75*255)) * fade
    )

    local panelX = self.discardModalPanelX or 1194.0
    local panelY = self.discardModalPanelY or (GAME_H - 748.8)
    local panelW = self.discardModalPanelW or 1856.2
    local panelH = self.discardModalPanelH or 1138.1

    -- Prosty panel: zwykly prostokat bez zaokraglen.
    rectMode(CENTER)
    noStroke()
    rect(
        panelX,
        panelY,
        panelW,
        panelH
    )

    popStyle()

    ------------------------------------------------
    -- 2. JASNA REKA - NAD PANELEM
    -- Panel przyciemnia HUD i swiat, ale hand deck zostaje jasny.
    ------------------------------------------------
    if self.deckManager then
        for slotIndex = 7, 1, -1 do
            local card = self.deckManager:getHandCard(slotIndex)

            local draggingThisCard =
                self.discardModalDrag
                and not self.discardModalDrag.fromSelected
                and (
                    (
                        self.discardModalDrag.uid
                        and card
                        and card.uid
                        and self.discardModalDrag.uid == card.uid
                    )
                    or self.discardModalDrag.slot == slotIndex
                )

            if
                card
                and not draggingThisCard
            then
                local vx, vy, va =
                    self:getCardVisualPose(slotIndex)

                self:drawSlot(
                    slotIndex,
                    vx or self:getSlotX(slotIndex),
                    vy or self:getFanY(slotIndex),
                    1.0,
                    va or self:getFanAngle(slotIndex)
                )
            end
        end
    end

    ------------------------------------------------
    -- 3. WYBRANE KARTY - NAD PANELEM I REKA
    ------------------------------------------------
    for _,item in ipairs(self.discardSelected or {}) do
        if item.card then
            self:drawCardAt(
                item.card,
                item.x or item.targetX,
                item.y or item.targetY,
                self.discardModalCardScale or 1.50,
                0,
                255
            )
        end
    end

    if self.discardModalDrag and self.discardModalDrag.card then
        self:drawCardAt(
            self.discardModalDrag.card,
            self.discardModalDrag.x,
            self.discardModalDrag.y + (self.dragLiftVisual or 18),
            self.dragScale or 1.06,
            0,
            255
        )
    end

    ------------------------------------------------
    -- 4. NAGLOWEK
    ------------------------------------------------
    local title =
        (Localization and Localization.currentLanguage == "EN")
        and "SWAP UP TO 3 CARDS"
        or "WYMIEN MAKS 3 KARTY"

    pushStyle()
    font(self.fontName or "VCROSDMono")
    textMode(CENTER)
    fill(255,255,255,255*fade)
    fontSize(self.discardModalTitleFontSize or 100)
    text(
        title,
        self.discardModalTitleX or 1194.0,
        self.discardModalTitleY or (GAME_H - 348.0)
    )
    popStyle()

    ------------------------------------------------
    -- 5. OK BUTTON - ORYGINALNY ROZMIAR ASSETU
    ------------------------------------------------
    local okX = self.discardModalOKX or 2138.2
    local okY = self.discardModalOKY or (GAME_H - 748.6)

    if (self.discardModalOKShakeTimer or 0) > 0 then
        local phase = (self.discardModalOKShakeTimer or 0) * 58
        okX = okX + math.sin(phase) * 10
    end

    local okAsset = self:getAssetByName("ok_button")

    pushStyle()
    spriteMode(CENTER)
    tint(255,255,255,255*fade)

    if okAsset then
        -- Bez W/H: zachowujemy oryginalny rozmiar PNG.
        sprite(okAsset, okX, okY)
    else
        -- Bezpieczny fallback, gdy asset jeszcze nie istnieje.
        rectMode(CENTER)
        noStroke()
        fill(20,180,70,255*fade)
        rect(okX,okY,150,78,28)
        fill(255,255,255,255*fade)
        font(self.fontName or "VCROSDMono")
        fontSize(42)
        textMode(CENTER)
        text("OK",okX,okY)
    end

    popStyle()
end


function BattleCardHUD:getDragVisualPose(touchY, fanY)
    local scaleValue = self.dragScale or 1.06
    if touchY - fanY >= (self.playReleaseLift or 135) then
        scaleValue = scaleValue + 0.035
    end

    local y = touchY + (self.dragLiftVisual or 18)
    if self.touchStartY and touchY > self.touchStartY then
        local halfHeight = self.CARD_H * scaleValue * 0.5
        y = math.max(halfHeight, math.min(GAME_H - halfHeight, y))
    end
    return y, scaleValue
end

function BattleCardHUD:draw()
    if not self.deckManager then return end

    -- TACTICAL sa rysowane osobnym finalnym passem PO StageHUD,
    -- zeby zawsze lezaly na wierzchu bialych paneli HUD.
    self:drawPendingCards()

    -- Modal ODDAJ 3 KARTY przyciemnia swiat i pending,
    -- ale reka rysowana nizej pozostaje w pelnej jasnosci.
    self:drawDiscardModalOverlay()

    -- Pulse licznika POWROTU dotyczy teraz tylko poleglych HERO.
    self:drawCardsUsedPulse()

    if self:drawHandTransition() then
        self:drawCardUpgradeFx()
        self:drawFreeRespectBurst()
        return
    end

    local previewSlot =
        self.preview
        and self.preview.slot
        or nil

    local dragSlot =
        (
            self.discardModalActive
            and self.discardModalDrag
            and not self.discardModalDrag.fromSelected
            and self.discardModalDrag.slot
        )
        or
        (
            self.dragActive
            and self.dragSlot
            or nil
        )

    local returnSlot =
        self.dragReturn
        and self.dragReturn.slot
        or nil

    -- Od prawej do lewej: zachodzenie kart jak w wachlarzu.
    -- Uzywamy aktualnego limitu reki (7 albo 8), zeby dodatkowa
    -- karta byla normalnie rysowana rowniez po aktywacji +1 KARTA.
    for slotIndex = self:getHandSize(), 1, -1 do
        local card =
            self.deckManager:getHandCard(
                slotIndex
            )

        if
            card
            and slotIndex ~= previewSlot
            and slotIndex ~= dragSlot
            and slotIndex ~= returnSlot
        then
            local vx, vy, va =
                self:getCardVisualPose(slotIndex)

            self:drawSlot(
                slotIndex,
                vx or self:getSlotX(slotIndex),
                vy or self:getFanY(slotIndex),
                1.0,
                va or self:getFanAngle(slotIndex)
            )
        end
    end

    ------------------------------------------------
    -- POWROT ANULOWANEGO DRAGU DO WACHLARZA
    ------------------------------------------------
    if self.dragReturn then
        local r = self.dragReturn
        local card =
            self.deckManager:getHandCard(
                r.slot
            )

        if card then
            local raw =
                math.max(
                    0,
                    math.min(
                        1,
                        (r.timer or 0)
                        /
                        (r.duration or self.dragReturnDuration or 0.18)
                    )
                )

            local p =
                battleCardEaseInOut(raw)

            local visual =
                self:getHandVisual(
                    card,
                    r.slot
                )

            local tx =
                visual
                and visual.targetX
                or self:getSlotX(r.slot)

            local ty =
                visual
                and visual.targetY
                or self:getFanY(r.slot)

            local x =
                (r.fromX or tx)
                +
                (tx-(r.fromX or tx))*p

            local y =
                (r.fromY or ty)
                +
                (ty-(r.fromY or ty))*p

            local angle =
                0
                +
                self:getFanAngle(r.slot)*p

            local scaleValue =
                (self.dragScale or 1.06)
                +
                (1-(self.dragScale or 1.06))*p

            self:drawCardAt(
                card,
                x,
                y,
                scaleValue,
                angle,
                255
            )
        else
            self.dragReturn = nil
        end
    end

    ------------------------------------------------
    -- DRAG: karta odrywa sie od wachlarza i prostuje.
    ------------------------------------------------
    if self.dragActive and self.dragSlot then
        local card =
            self.deckManager:getHandCard(
                self.dragSlot
            )

        if card then
            local fanY = self:getFanY(self.dragSlot)
            local y, scaleValue = self:getDragVisualPose(self.dragY or fanY, fanY)

            self:drawCardAt(
                card,
                self.dragX,
                y,
                scaleValue,
                0,
                255
            )
        end
    end

    ------------------------------------------------
    -- HOLD PREVIEW
    ------------------------------------------------
    if self.preview then
        local slotIndex =
            self.preview.slot

        local card =
            self.deckManager:getHandCard(
                slotIndex
            )

        if card then
            local rawP =
                self.preview.progress or 0

            local easedP =
                self.preview.phase == "returning"
                and battleCardEaseInOut(rawP)
                or battleCardEaseOutCubic(rawP)

            local visualX, visualY =
                self:getCardVisualPose(slotIndex)

            local x =
                visualX
                or self:getSlotX(slotIndex)

            local baseY =
                visualY
                or self:getFanY(slotIndex)

            local y =
                baseY
                +
                (self.previewY-baseY)
                *
                easedP

            local scaleValue =
                1.0
                +
                (self.previewScale-1.0)
                *
                easedP

            local _, _, visualAngle =
                self:getCardVisualPose(slotIndex)

            local baseAngle =
                visualAngle
                or self:getFanAngle(slotIndex)

            self:drawSlot(
                slotIndex,
                x,
                y,
                scaleValue,
                baseAngle*(1-easedP)
            )
        else
            self.preview = nil
        end
    end

    self:drawCooldownHitPixels()
    self:drawCardUpgradeFx()
    self:drawFreeRespectBurst()
end

-- COMBAT +3 RESPECT: finalny pass ponad kartami TACTICAL.
function BattleCardHUD:drawCombatRespectDropTopLayer()
    self:drawCombatRespectDrop()
    self:drawCombatCooldownDrop()
end

function BattleCardHUD:clearTouch()
    self.touchSlot = nil
    self.touchTimer = 0
    self.touchHoldActive = false
    self.dragActive = false
    self.dragSlot = nil
    self.touchCardUID = nil
end


function BattleCardHUD:playIzzyCardReaction(card)
    if
        not card
        or (
            card.kind ~= "blue"
            and card.kind ~= "team"
        )
    then
        return
    end

    if
        heroVoiceSystem
        and izzy
        and heroVoiceSystem.playCardReaction
    then
        heroVoiceSystem:playCardReaction(
            card.id,
            izzy
        )
    end
end


function BattleCardHUD:touched(touch)
    if not touch then return false end

    -- Po zakonczeniu areny reka jest juz tylko animacja wyjscia.
    if self.stageEndExit then
        return true
    end

    -- Pauzowany modal ODDAJ 3 KARTY.
    -- Wybor jest gestem: karta musi zostac przeciagnięta z reki do gory.
    if self.discardModalActive then
        if self.discardModalPhase == "confirming"
           or self.discardModalPhase == "resume_delay" then
            return true
        end

        if touch.state == BEGAN then
            if self:isInsideDiscardOK(touch.x, touch.y) then
                self:beginDiscardConfirmation()
                return true
            end

            local selectedIndex, selectedItem =
                self:findDiscardSelectedAtTouch(touch.x, touch.y)

            if selectedItem then
                self.discardModalDrag = {
                    card = selectedItem.card,
                    uid = selectedItem.uid,
                    fromSelected = true,
                    selectedIndex = selectedIndex,
                    x = touch.x,
                    y = touch.y
                }
                table.remove(self.discardSelected, selectedIndex)
                self:refreshDiscardSelectedTargets()
                return true
            end

            local slot = self:getSlotAtTouch(touch.x, touch.y)
            if slot then
                local card = self.deckManager:getHandCard(slot)
                if card then
                    if #(self.discardSelected or {}) >= (self.discardModalMax or 3) then
                        -- Czwarta karta nie moze wejsc do wyboru.
                        -- Uzywamy istniejacego efektu shake karty.
                        self:startCardShake(slot)
                        return true
                    end

                    self.discardModalDrag = {
                        card = card,
                        uid = card.uid,
                        fromSelected = false,
                        slot = slot,
                        x = touch.x,
                        y = touch.y
                    }
                end
            end
            return true
        end

        if touch.state == MOVING then
            if self.discardModalDrag then
                self.discardModalDrag.x = touch.x
                self.discardModalDrag.y = touch.y
            end
            return true
        end

        if touch.state == ENDED then
            local drag = self.discardModalDrag
            self.discardModalDrag = nil
            if not drag then return true end

            if drag.fromSelected then
                if touch.y <= (self.discardModalDropThresholdY or GAME_H*0.38) then
                    local item = {
                        card = drag.card,
                        uid = drag.uid,
                        x = touch.x,
                        y = touch.y
                    }
                    local idx = math.min(
                        drag.selectedIndex or (#self.discardSelected+1),
                        #self.discardSelected+1
                    )
                    table.insert(self.discardSelected, idx, item)
                    self:returnDiscardSelectedToHand(idx, touch.x)
                else
                    local item = {
                        card = drag.card,
                        uid = drag.uid,
                        x = touch.x,
                        y = touch.y
                    }
                    local idx = math.min(
                        drag.selectedIndex or (#self.discardSelected+1),
                        #self.discardSelected+1
                    )
                    table.insert(self.discardSelected, idx, item)
                    self:refreshDiscardSelectedTargets()
                end
                return true
            end

            if touch.y >= (self.discardModalDropThresholdY or GAME_H*0.38) then
                self:addHandCardToDiscardSelection(
                    drag.slot,
                    touch.x,
                    touch.y
                )
            end
            return true
        end

        return true
    end

    -- KONIEC ARENY / ATAK NA BRAME:
    -- Gdy HERO rozpoczną już rozwalanie bramy, nie pozwalamy zagrywać
    -- żadnych nowych kart (HERO/FREE/GOLD/BUILD/TACTIC).
    if gateAssaultStarted == true then
        self._tacticalTouchIndex = nil
        self._tacticalDragActive = false
        self:clearTouch()
        return true
    end

    -- TACTICAL: przeciaganie jak karty z reki. Tap = tylko drgniecie,
    -- puszczenie po przeciagnieciu w dowolnym miejscu = aktywacja.
    if touch.state == BEGAN then
        local tacticalIndex = self:getTacticalSlotAtTouch(touch.x,touch.y)
        if tacticalIndex then
            self._tacticalTouchIndex = tacticalIndex
            self._tacticalTouchStartX = touch.x
            self._tacticalTouchStartY = touch.y
            self._tacticalDragActive = false
            return true
        end
    elseif touch.state == MOVING and self._tacticalTouchIndex then
        local slot = self.tacticalSlots[self._tacticalTouchIndex]
        local dx = touch.x - (self._tacticalTouchStartX or touch.x)
        local dy = touch.y - (self._tacticalTouchStartY or touch.y)
        local th = self.dragThreshold or 34
        if not self._tacticalDragActive and dx*dx + dy*dy >= th*th then
            self._tacticalDragActive = true
        end
        if self._tacticalDragActive and slot then
            slot.dragX = touch.x
            slot.dragY = touch.y
        end
        return true
    elseif (touch.state == ENDED or touch.state == CANCELLED) and self._tacticalTouchIndex then
        local idx = self._tacticalTouchIndex
        local slot = self.tacticalSlots[idx]
        local wasDrag = self._tacticalDragActive
        self._tacticalTouchIndex = nil
        self._tacticalDragActive = false
        if slot then
            local rx,ry = slot.dragX or touch.x, slot.dragY or touch.y
            slot.dragX,slot.dragY = nil,nil
            if wasDrag and touch.state == ENDED then
                if not self:activateTacticalSlot(idx,rx,ry) then
                    slot.returnFromX,slot.returnFromY = rx,ry
                    slot.returnAt = ElapsedTime or 0
                end
            elseif wasDrag then
                slot.returnFromX,slot.returnFromY = rx,ry
                slot.returnAt = ElapsedTime or 0
            else
                -- Sam tap: lekkie drgniecie, bez zagrania.
                slot.rejectShakeAt = ElapsedTime or 0
            end
        end
        return true
    end

    if self.handTransition then
        return true
    end

    if touch.state == BEGAN then
        if self.preview and not self.touchSlot then
            return true
        end

        local slot =
            self:getSlotAtTouch(
                touch.x,
                touch.y
            )

        if not slot then
            return false
        end

        self.touchSlot = slot
        self.touchTimer = 0
        self.touchHoldActive = false
        self.touchStartX = touch.x
        self.touchStartY = touch.y

        -- Zapamietujemy dotyk konkretnej karty znajdujacej sie faktycznie
        -- pod palcem; dalszy reorder moze zmienic numer jej slotu.
        local touchedCard = self.deckManager:getHandCard(slot)
        self.touchCardUID = touchedCard and touchedCard.uid or nil

        self.dragActive = false
        self.dragSlot = slot
        self.dragX = touch.x
        self.dragY = touch.y

        return true
    end

    if touch.state == MOVING then
        if not self.touchSlot then
            return self.preview ~= nil
        end

        local dx =
            touch.x-self.touchStartX

        local dy =
            touch.y-self.touchStartY

        local distance2 =
            dx*dx+dy*dy

        if
            not self.dragActive
            and
            distance2
            >=
            (self.dragThreshold or 34)
            *
            (self.dragThreshold or 34)
        then
            self.dragActive = true
            self.dragSlot = self.touchSlot

            if self.preview then
                self.preview.phase = "returning"
            end
        end

        if self.dragActive then
            self.dragX = touch.x
            self.dragY = touch.y
            self:tryReorderDraggedCard()
        end

        return true
    end

    if touch.state == ENDED then
        if not self.touchSlot then
            return self.preview ~= nil
        end

        local slot = self.touchSlot
        local wasHold = self.touchHoldActive
        local wasDrag = self.dragActive

        local visualX, visualY =
            self:getCardVisualPose(slot)

        local releaseX =
            wasDrag
            and touch.x
            or visualX
            or self:getSlotX(slot)

        local releaseY =
            wasDrag
            and touch.y
            or visualY
            or self:getFanY(slot)

        local startY =
            visualY
            or self:getFanY(slot)

        local releasedHighEnough =
            wasDrag
            and
            (
                releaseY-startY
                >=
                (self.playReleaseLift or 135)
            )

        ------------------------------------------------
        -- HOLD = tylko podglad.
        ------------------------------------------------
        if wasHold and not wasDrag then
            self:clearTouch()

            if self.preview then
                self.preview.phase = "linger"
                self.preview.progress = 1
                self.preview.timer = 0
            end

            return true
        end

        ------------------------------------------------
        -- TAP = tylko subtelne drgniecie. Nic nie zagrywa.
        ------------------------------------------------
        if not wasDrag then
            self:clearTouch()
            self:startCardShake(slot)
            return true
        end

        ------------------------------------------------
        -- DRAG cofnięty do reki / puszczony za nisko:
        -- anulowanie i plynny powrot do wachlarza.
        ------------------------------------------------
        local dragVisualY = self:getDragVisualPose(releaseY, self:getFanY(slot))
        if not releasedHighEnough then
            self.dragReturn = {
                slot = slot,
                fromX = releaseX,
                fromY = dragVisualY,
                timer = 0,
                duration =
                    self.dragReturnDuration
                    or 0.18
            }

            self:clearTouch()
            return true
        end

        ------------------------------------------------
        -- Dopiero RELEASE wysoko = proba zagrania.
        ------------------------------------------------
        self._playedReleaseX = releaseX
        self._playedReleaseY = dragVisualY

        self:clearTouch()

        local card = self.deckManager and self.deckManager:getHandCard(slot) or nil
        if not card then return true end

        -- ODDAJ 3 KARTY jest teraz obslugiwane przez pauzowany modal.

        if self.deckManager:isCardLocked(card) then return self:rejectCard(slot) end

        local sourceX =
            self._playedReleaseX
            or self:getSlotX(slot)

        local sourceY =
            self._playedReleaseY
            or self:getFanY(slot)
        local activated = false

        if card.kind == "hero" then
            local cost = getHeroRespectCost and getHeroRespectCost(card.id) or 0
            if (respect or 0) < cost then return self:rejectCard(slot,"respect") end
            if isHeroReady and not isHeroReady(card.id) then return self:rejectCard(slot) end

            ------------------------------------------------
            -- NEXT HERO COMBO
            -- Obie karty moga czekac jednoczesnie.
            -- Najpierw +2, potem X2:
            -- (1 + 2) * 2 = 6.
            ------------------------------------------------
            local usesPlusTwoNextHero =
                self:hasPendingNextHeroCard(
                    "plus_2_next_hero"
                )

            local usesX2NextHero =
                self:hasPendingNextHeroCard(
                    "x2_next_hero"
                )

            local usesFreeX2NextHero =
                self:hasPendingNextHeroCard(
                    "free_next_hero_x2"
                )

            local usesFreeX3NextHero =
                self:hasPendingNextHeroCard(
                    "free_next_hero_x3"
                )

            -- Zgodnosc ze starym +2 MELEE tylko dla MELEE HERO.
            local usesLegacyMeleePlusTwo =
                self:isMeleeHeroCardId(card.id)
                and
                self:hasMeleePendingPlusTwo()

            local totalExtraCopies = 0

            if usesPlusTwoNextHero then
                totalExtraCopies =
                    totalExtraCopies + 2
            end

            if usesLegacyMeleePlusTwo then
                totalExtraCopies =
                    totalExtraCopies + 2
            end

            card._pendingExtraCopies =
                totalExtraCopies > 0
                and totalExtraCopies
                or nil

            local nextHeroMultiplier = 1
            if usesX2NextHero then nextHeroMultiplier = nextHeroMultiplier * 2 end
            if usesFreeX2NextHero then nextHeroMultiplier = nextHeroMultiplier * 2 end
            if usesFreeX3NextHero then nextHeroMultiplier = nextHeroMultiplier * 3 end

            card._pendingHeroMultiplier =
                nextHeroMultiplier > 1
                and nextHeroMultiplier
                or nil

            if self.onHeroActivate then
                activated =
                    self.onHeroActivate(
                        card.id,
                        card
                    ) == true
            end

            if activated and usesPlusTwoNextHero then
                self:consumePendingNextHeroCard(
                    "plus_2_next_hero"
                )
            end

            if activated and usesX2NextHero then
                self:consumePendingNextHeroCard(
                    "x2_next_hero"
                )
            end

            if activated and usesFreeX2NextHero then
                self:consumePendingNextHeroCard(
                    "free_next_hero_x2"
                )
            end

            if activated and usesFreeX3NextHero then
                self:consumePendingNextHeroCard(
                    "free_next_hero_x3"
                )
            end

            if activated and usesLegacyMeleePlusTwo then
                self:consumeMeleePendingPlusTwo()
            end

            card._pendingExtraCopies = nil
            card._pendingHeroMultiplier = nil

            if activated and achievementManager then
                achievementManager:recordHeroPlayed(card.id)
                if cost > 0 then
                    achievementManager:recordRespectSpent(cost)
                end
            end

            if activated and self.respectHUD and self.respectHUD.animateSpend and cost > 0 then
                self.respectHUD:animateSpend(cost, sourceX, sourceY)
            end

        elseif card.kind == "blue" then

            local blueRespectCost =
                self:getBlueRespectCost(
                    card.id
                )

            if (respect or 0) < blueRespectCost then
                return self:rejectCard(slot,"respect")
            end

            ------------------------------------------------
            -- NOWY FREE +3 RESPECT
            -- FREE kosztuje 0 i daje dokladnie +3 RESPECT.
            ------------------------------------------------
            local isFreeRespect3 =
                card.id == "free_respect_3"

            local freeRespectCostAlreadySpent = false

            if isFreeRespect3 then
                if self.onBlueActivate then
                    activated = self.onBlueActivate(
                        card.id,
                        sourceX,
                        sourceY,
                        0,
                        1,
                        1,
                        1
                    ) == true
                end

                if activated then
                    -- V47: bez duzej litery R (napis +3 RSP wystarcza).
                end
            else

            local timedDuration =
                self:getBlueTimedDuration(
                    card.id
                )

            local effectPowerMultiplier,
                  effectTimerMultiplier,
                  consumeEffectPower,
                  consumeEffectTimer =
                self:getPendingNextEffectMultipliers(
                    card.id
                )

            local effectiveTimedDuration =
                timedDuration
                and timedDuration * effectTimerMultiplier
                or nil

            local waitingConditional = false

            -- HERO 0 RESPECT tez musi miec miejsce, bo po aktywacji
            -- czeka w PENDING do zagrania nastepnego HERO.
            if
                card.id == "free_next_hero_zero"
                and not self:canAddPendingCard()
            then
                return self:rejectCard(slot)
            end

            -- Wszystkie czasowe BLUE musza miec wolny slot u gory.
            if
                effectiveTimedDuration
                and
                not self:canAddPendingCard()
            then
                return self:rejectCard(slot)
            end

            -- MELEE +2 jest karta PENDING.
            -- Nie odpala jeszcze efektu bojowego: po zagraniu leci
            -- do pierwszego wolnego slotu pending.
            if
                card.id == "free_next_hero_x2"
                or card.id == "free_next_hero_x3"
            then
                activated =
                    self:addPendingCard(
                        card.id,
                        sourceX,
                        sourceY,
                        nil,
                        card.uid
                    ) == true

            -- Karty BLEED podpinamy bezposrednio do StatusSystem.
            elseif
                card.id == "krwotok"
                and statusSystem
                and statusSystem.activateKrwotok
            then
                activated =
                    statusSystem:activateKrwotok(
                        enemies or {}
                    ) == true

                if activated and combatText then
                    combatText:add(
                        sourceX,
                        sourceY + GAME_H * 0.04,
                        "BLEED X3",
                        "bleed"
                    )
                end

            elseif
                card.id == "brak_krwi"
                and statusSystem
                and statusSystem.activateBrakKrwi
            then
                activated =
                    statusSystem:activateBrakKrwi() == true

                if activated and combatText then
                    combatText:add(
                        sourceX,
                        sourceY + GAME_H * 0.04,
                        "-30% DMG",
                        "bleed"
                    )
                end

            elseif
                card.id == "czucie_krwi"
                and statusSystem
                and statusSystem.activateCzucieKrwi
            then
                activated =
                    statusSystem:activateCzucieKrwi() == true

                if activated and combatText then
                    combatText:add(
                        sourceX,
                        sourceY + GAME_H * 0.04,
                        (Localization and Localization.currentLanguage=="EN")
                            and "BLEED ATTACK!" or "ATAK NA BLEED",
                        "bleed"
                    )
                end

            elseif
                card.id == "otwarta_rana"
                and statusSystem
                and statusSystem.activateOtwartaRana
            then
                local ok, affected =
                    statusSystem:activateOtwartaRana(
                        enemies or {}
                    )

                activated = ok == true

                if activated and combatText then
                    combatText:add(
                        sourceX,
                        sourceY + GAME_H * 0.04,
                        "+10 BLEED",
                        "bleed"
                    )
                end

            elseif
                card.id == "wykrwawienie"
                and statusSystem
                and statusSystem.activateWykrwawienie
            then
                local ok, affected =
                    statusSystem:activateWykrwawienie(
                        enemies or {}
                    )

                activated = ok == true

                if activated and combatText then
                    combatText:add(
                        sourceX,
                        sourceY + GAME_H * 0.04,
                        "+25 DMG",
                        "bleed"
                    )
                end

            elseif
                self:isConditionalWaitingCard(card.id)
                and not self:isConditionalWaitingReady(card.id)
            then
                ------------------------------------------------
                -- KARTA WARUNKOWA:
                -- nie jest odrzucana. Zuzywa RESPECT i leci do PENDING,
                -- gdzie czeka bez timera do spelnienia warunku.
                ------------------------------------------------
                activated =
                    self:addPendingCard(
                        card.id,
                        sourceX,
                        sourceY,
                        nil,
                        card.uid
                    ) == true

                waitingConditional =
                    activated == true

            elseif self.onBlueActivate then
                local def =
                    BlueCardTestData
                    and BlueCardTestData.cards
                    and BlueCardTestData.cards[card.id]
                    or nil

                ------------------------------------------------
                -- NEXT HERO dziala rowniez na ACTION HERO x2/xN.
                --
                -- Nie sprawdzamy, czy karta jest "zwykla HERO".
                -- Jesli BLUE/ACTION faktycznie przywoluje HERO
                -- (def.heroId + def.copies), stosujemy te same
                -- pending modyfikatory matematycznie:
                --
                --     (def.copies + PLUS) * X2
                ------------------------------------------------
                local isHeroSummonAction =
                    def
                    and def.heroId
                    and def.copies

                local usesPlusTwoNextHero =
                    isHeroSummonAction
                    and self:hasPendingNextHeroCard(
                        "plus_2_next_hero"
                    )

                local usesX2NextHero =
                    isHeroSummonAction
                    and self:hasPendingNextHeroCard(
                        "x2_next_hero"
                    )

                local usesMeleePlusTwo =
                    isHeroSummonAction
                    and def.meleeHeroX2 == true
                    and self:hasMeleePendingPlusTwo()

                local pendingExtraCopies = 0

                if usesPlusTwoNextHero then
                    pendingExtraCopies =
                        pendingExtraCopies + 2
                end

                if usesMeleePlusTwo then
                    pendingExtraCopies =
                        pendingExtraCopies + 2
                end

                local pendingHeroMultiplier =
                    usesX2NextHero
                    and 2
                    or 1

                activated =
                    self.onBlueActivate(
                        card.id,
                        sourceX,
                        sourceY,
                        pendingExtraCopies,
                        effectPowerMultiplier,
                        effectTimerMultiplier,
                        pendingHeroMultiplier
                    ) == true

                if
                    activated
                    and card.id == "free_next_hero_zero"
                then
                    activated =
                        self:addPendingCard(
                            card.id,
                            sourceX,
                            sourceY,
                            nil,
                            card.uid
                        ) == true
                end

                if activated and usesPlusTwoNextHero then
                    self:consumePendingNextHeroCard(
                        "plus_2_next_hero"
                    )
                end

                if activated and usesX2NextHero then
                    self:consumePendingNextHeroCard(
                        "x2_next_hero"
                    )
                end

                if activated and usesMeleePlusTwo then
                    self:consumeMeleePendingPlusTwo()
                end

                if activated and consumeEffectPower then
                    self:consumePendingNextHeroCard(
                        "next_effect_x2"
                    )
                end

                if activated and consumeEffectTimer then
                    self:consumePendingNextHeroCard(
                        "next_effect_timer_x2"
                    )
                end
            end

            if
                activated
                and effectiveTimedDuration
                and not waitingConditional
            then
                activated =
                    self:addPendingCard(
                        card.id,
                        sourceX,
                        sourceY,
                        effectiveTimedDuration,
                        card.uid
                    ) == true
            end

            end -- legacy BLUE path; FREE RESPECT +3 obslugiwany wyzej

            if activated and blueRespectCost > 0 and not freeRespectCostAlreadySpent then
                respect =
                    math.max(
                        0,
                        (respect or 0) -
                        blueRespectCost
                    )

                if achievementManager then
                    achievementManager:recordRespectSpent(blueRespectCost)
                end

                if
                    self.respectHUD
                    and self.respectHUD.animateSpend
                then
                    self.respectHUD:animateSpend(
                        blueRespectCost,
                        sourceX,
                        sourceY
                    )
                end
            end

        end

        if activated then
            if achievementManager and card.kind == "blue" then
                achievementManager:recordCardPlayed(card.id)
            end

            -- DEV RUN CARD LOG: chronologicznie BUILD/FREE/GOLD/TACTIC, bez HERO.
            if saveManager and saveManager.appendRunCardLog and card.kind ~= "hero" then
                local logCategory,logLabel = self:getRunLogCardInfo(card)
                if logCategory then
                    saveManager:appendRunCardLog(card.id,logCategory,logLabel)
                end
            end

            -- BUILD: duzy ekranowy komunikat potwierdzajacy dokladnie
            -- jaki rozwoj zostal wlasnie zagrany.
            -- V47: stary komunikat BUILD (od dolu, w kolorze klasy) usuniety;
            -- zostaje jeden napis efektu (CARD_PLAY_CAPTION).

            if playClassBuildUpgradePulse then
                playClassBuildUpgradePulse(card.id)
            end

            -- Dzwiek fizycznego zagrania karty:
            -- losowo jeden z trzech wariantow.
            self:playRandomCardPlaySound()

            -- Druga warstwa audio od razu po dzwieku zagrania:
            -- HERO -> heroin_01
            -- BLUE (BUILD/FREE/GOLD) -> buildcardin_01
            self:playCardEntrySound(card)

            -- Jedna reakcja IZZY'EGO na jedna fizycznie zagrana
            -- karte BLUE/TEAM. Nie zalezy od liczby jednostek,
            -- trafien ani czasu trwania efektu.
            self:playIzzyCardReaction(
                card
            )

            local beforeHand =
                self:copyHandSnapshot()

            self._anglesBeforeConsume = {}
            for i = 1, self:getHandSize() do
                self._anglesBeforeConsume[i] =
                    self.slotAngles[i]
                    or 0
            end

            local pending = false
            if card.kind == "blue" and card.uid then
                for _,pendingSlot in ipairs(self.pendingSlots) do
                    local flight = pendingSlot.flight
                    if flight and flight.card.uid == card.uid then
                        pending = true
                        break
                    end
                end
            end

            self.deckManager:consumeSlot(slot, pending)

            if card.id == "three_cards_drop" then
                -- Karta wymiany znika od razu jak zuzyta; nie wisi w starej animacji.
                self:advanceSlotAnglesAfterConsume(slot)

                local oldUIDs = {}
                for _,oldCard in pairs(beforeHand or {}) do
                    if oldCard and oldCard.uid then
                        oldUIDs[oldCard.uid] = true
                    end
                end

                -- Jej zwykly zamiennik od razu korzysta z nowej, zywej reki.
                for i=1,self:getHandSize() do
                    local newCard = self.deckManager:getHandCard(i)
                    if newCard and newCard.uid and not oldUIDs[newCard.uid] then
                        local v = self:getHandVisual(newCard, i)
                        v.x = GAME_W + self.CARD_W*0.45
                        v.y = -self.CARD_H*0.18
                        v.angle = -8
                    end
                end

                self:startDiscardModal()
            else
                self:advanceSlotAnglesAfterConsume(
                    slot
                )

                self:beginHandTransition(
                    slot,
                    card,
                    beforeHand
                )
            end

            self._anglesBeforeConsume = nil
        else
            -- Karta faktycznie nie mogla zostac zagrana.
            self:rejectCard(
                slot
            )
        end
        return true
    end

    return self.touchSlot ~= nil or self.preview ~= nil
end

function BattleCardHUD:getBuildNoticeLabel(card)
    if not card then return nil end

    local def =
        BlueCardTestData
        and BlueCardTestData.cards
        and BlueCardTestData.cards[card.id]
        or nil

    if not def or def.cardFamily ~= "BUILD" then
        return nil
    end

    local layout = def.simpleLayout or {}
    local target = tostring(layout.target or def.buildClass or "BUILD")
    local value = tostring(layout.value or "")
    local effect = tostring(layout.effect or "")

    local parts = {target}
    if value ~= "" then parts[#parts+1] = value end
    if effect ~= "" then parts[#parts+1] = effect end

    return table.concat(parts," ")
end

function BattleCardHUD:getBuildNoticeStyle(card)
    local def =
        card
        and BlueCardTestData
        and BlueCardTestData.cards
        and BlueCardTestData.cards[card.id]
        or nil

    local className = string.upper(tostring(def and def.buildClass or ""))

    if className == "MELEE" then return "buildNoticeMelee" end
    if className == "RANGED" then return "buildNoticeRanged" end
    if className == "TANK" then return "buildNoticeTank" end
    if className == "SUPPORT" then return "buildNoticeSupport" end
    if className == "BLEED" then return "buildNoticeBleed" end

    return "buildNotice"
end

function BattleCardHUD:showBuildNotice(card)
    local label = self:getBuildNoticeLabel(card)
    if not label or label == "" or not combatText then return end

    -- Start niemal za rzedem kart. CombatText prowadzi napis
    -- do srodka ekranu, gdzie osiaga pelna widocznosc.
    combatText:add(
        GAME_W * 0.50,
        GAME_H * 0.095,
        label,
        self:getBuildNoticeStyle(card)
    )
end

function BattleCardHUD:getRunLogCardInfo(card)
    if not card or card.kind == "hero" then return nil,nil end

    local category = nil
    local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[card.id] or nil

    if card.kind == "team" then
        category = "TACTIC"
    elseif def and def.cardFamily == "BUILD" then
        category = "BUILD"
    else
        category = "FREE"
        local achievementId =
            AchievementData
            and AchievementData.byCardReward
            and AchievementData.byCardReward[card.id]
            or nil
        local achievementDef =
            achievementId
            and AchievementData.byId
            and AchievementData.byId[achievementId]
            or nil
        if achievementDef and achievementDef.category == "GOLD" then
            category = "GOLD"
        end
    end

    local label = tostring(card.id or "?")

    if def then
        if def.cardFamily == "BUILD" and def.simpleLayout then
            local l = def.simpleLayout
            local parts = {}
            if l.target and l.target ~= "" then parts[#parts+1] = tostring(l.target) end
            if l.effect and l.effect ~= "" then parts[#parts+1] = tostring(l.effect) end
            if l.value and l.value ~= "" then parts[#parts+1] = tostring(l.value) end
            if #parts > 0 then label = table.concat(parts," ") end
        else
            local lang = Localization and Localization.currentLanguage == "EN" and "EN" or "PL"
            local loc = def[lang] or def.PL or def.EN
            if loc then
                local parts = {}
                if loc.title and tostring(loc.title) ~= "" then parts[#parts+1] = tostring(loc.title) end
                for _,line in ipairs(loc.lines or {}) do
                    if tostring(line) ~= "" then parts[#parts+1] = tostring(line) end
                end
                if #parts > 0 then label = table.concat(parts," ") end
            end
        end
    elseif card.kind == "team" then
        label = tostring(card.id or "TACTIC")
    end

    return category,label
end