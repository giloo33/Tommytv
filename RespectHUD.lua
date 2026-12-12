-- RespectHUD.lua | 2026-12-12
-- Hooligan Numer Jeden by Tomasz Ortyl
-- V47 | -N RSP: licznik spada od razu, napis lukiem odlatuje z licznika za lewa krawedz; FREE +N RSP lukiem jak +1/+3 z walki
-- V45 | wszystkie napisy respektu niebieskie; -N RSP i +N RSP (FREE) wylatuja z karty w rozmiarze 95, +20% w locie, znikaja nad licznikiem
-- V42 | lecace -N w kolorze aktualnego respektu (niebieski); liczba RESPECT zmienia sie przy dolocie -N i +N (logika bez zmian)
-- RESPECT COLORS | aktualny respekt niebieski, maksymalny czerwony (zamiana)
-- FILE INFO: 2026-08-22 02:00
-- RespectHUD.lua
-- MAIN-ADAPTER: wizualizacja istniejacego respect / respectMax z Main.
-- Asset: respect_plansza
-- Hooligans / 2026-08-20 00:29
-- INFO: 2-DIGIT RESPECT + GROW-TO-TARGET SPEND ANIMATION

RespectHUD = class()

function RespectHUD:init()
    -- Universal board, zachowany stary srodek RESPECT.
    self.boardW = 341.8
    self.boardH = 268.9
    self.boardCenterX = (320.0 + 634.7) * 0.5
    self.boardCenterH = (264.5 + 540.5) * 0.5

    self.boardLeft = self.boardCenterX - self.boardW * 0.5
    self.boardRight = self.boardCenterX + self.boardW * 0.5
    self.boardTopH = self.boardCenterH - self.boardH * 0.5
    self.boardBottomH = self.boardCenterH + self.boardH * 0.5

    self.titleLocalLeft = 13.0
    self.titleLocalRight = 328.7
    self.titleLocalTopH = 18.8
    self.titleLocalBottomH = 72.3

    -- LICZBY RESPECT maja teraz dokladnie ten sam uklad lokalny
    -- co liczby WAVE: ta sama linia H i ten sam rozmiar fontu.
    self.numberCurrentLocalX = 90.8
    self.numberMaxLocalX = 257.7
    self.numberLocalH = 176.3

    self.currentAbsoluteX = self.boardLeft + self.numberCurrentLocalX
    self.currentAbsoluteH = self.boardTopH + self.numberLocalH
    self.maxAbsoluteX = self.boardLeft + self.numberMaxLocalX
    self.maxAbsoluteH = self.boardTopH + self.numberLocalH

    self.fontName = "VCROSDMono"
    self.numberFontSize = 108

    self.flyingCosts = {}
    self.flyingGains = {}
    self.numberPulse = 0
    self.numberPulseDuration = 0.18

    self.maxNumberPulse = 0
    self.maxNumberPulseDuration = 0.26
    self.flyingMaxBonuses = {}
end

function RespectHUD:hToY(h)
    return (GAME_H or 1440) - h
end

function RespectHUD:getCurrentNumberPosition()
    return self.currentAbsoluteX, self:hToY(self.currentAbsoluteH)
end

function RespectHUD:getMaxNumberPosition()
    return self.maxAbsoluteX, self:hToY(self.maxAbsoluteH)
end

function RespectHUD:update(dt)
    dt = dt or DeltaTime or 0

    if self.numberPulse > 0 then
        self.numberPulse = math.max(0, self.numberPulse - dt)
    end

    if self.maxNumberPulse > 0 then
        self.maxNumberPulse = math.max(0, self.maxNumberPulse - dt)
    end

    for i = #self.flyingMaxBonuses, 1, -1 do
        local fx = self.flyingMaxBonuses[i]
        fx.t = fx.t + dt

        if
            not fx.hitTriggered
            and
            fx.t >= fx.travelDuration
        then
            fx.hitTriggered = true

            respectMax =
                (respectMax or 15)
                +
                fx.amount

            self.maxNumberPulse =
                self.maxNumberPulseDuration
        end

        if fx.t >= fx.duration then
            table.remove(
                self.flyingMaxBonuses,
                i
            )
        end
    end

    for i = #self.flyingCosts, 1, -1 do
        local fx = self.flyingCosts[i]
        fx.t = fx.t + dt
        if fx.t >= fx.duration then
            table.remove(self.flyingCosts, i)
        elseif not fx.hitTriggered and fx.t >= fx.travelDuration then
            fx.hitTriggered = true
            self.numberPulse = self.numberPulseDuration
        end
    end

    for i = #self.flyingGains, 1, -1 do
        local fx = self.flyingGains[i]
        fx.t = fx.t + dt
        if fx.t >= fx.duration then
            table.remove(self.flyingGains, i)
        elseif not fx.hitTriggered and fx.t >= fx.travelDuration then
            fx.hitTriggered = true
            self.numberPulse = self.numberPulseDuration
        end
    end
end

-- V47: wydanie RESPECT. Licznik spada od razu (respect juz odjety);
-- "-N RSP" powieksza sie na liczbie, potem lukiem w gore i w lewo
-- wylatuje za lewa krawedz na wysokosci srodka ekranu, od polowy drogi zanika.
function RespectHUD:animateSpend(amount, sourceX, sourceY)
    if not amount or amount <= 0 then return end
    local x0, y0 = self:getCurrentNumberPosition()
    self.numberPulse = self.numberPulseDuration
    table.insert(self.flyingCosts, {
        amount = amount,
        startX = x0,
        startY = y0,
        t = 0,
        swellDuration = 0.15,
        flightDuration = 0.90,
        duration = 1.05,
        sign = -1,
        outbound = true,
        hitTriggered = true
    })
end

-- V47: FREE +3/+5/+8 - ten sam lot lukiem co +1/+3 z walki.
function RespectHUD:animateCardGain(amount, sourceX, sourceY)
    self:animateGain(amount, sourceX or GAME_W * 0.5, sourceY or GAME_H * 0.35)
end

function RespectHUD:animateGain(amount, sourceX, sourceY, label)
    amount = math.floor(tonumber(amount) or 0)

    if amount <= 0 then
        return
    end

    local targetX, targetY = self:getCurrentNumberPosition()

    table.insert(self.flyingGains, {
        amount = amount,
        label = label or ("+" .. tostring(amount) .. " RSP"),
        startX = sourceX or GAME_W * 0.5,
        startY = sourceY or GAME_H * 0.65,
        targetX = targetX,
        targetY = targetY,
        t = 0,
        travelDuration = 0.58,
        dissolveDuration = 0.24,
        duration = 0.82,
        hitTriggered = false
    })
end

function RespectHUD:animateMaxBonus(
    amount,
    sourceX,
    sourceY
)

    amount =
        math.floor(
            tonumber(amount)
            or 0
        )

    if amount <= 0 then
        return
    end

    local targetX, targetY =
        self:getMaxNumberPosition()

    table.insert(
        self.flyingMaxBonuses,
        {
            amount = amount,
            startX = sourceX or GAME_W * 0.5,
            startY = sourceY or GAME_H * 0.65,
            targetX = targetX,
            targetY = targetY,
            t = 0,
            travelDuration = 0.58,
            dissolveDuration = 0.24,
            duration = 0.82,
            hitTriggered = false
        }
    )
end


local function respectEaseOutCubic(t)
    local u = 1 - t
    return 1 - u * u * u
end

function RespectHUD:drawFlyingCosts()
    pushStyle()
    font(self.fontName)
    textMode(CENTER)
    local baseSize = self.numberFontSize * 0.88
    for _, fx in ipairs(self.flyingCosts) do
        local x, y, size, alpha = fx.startX, fx.startY, baseSize, 255
        if fx.t < fx.swellDuration then
            -- Powiekszenie w miejscu (95 -> 114).
            local p = fx.t / fx.swellDuration
            size = baseSize * (1 + 0.20 * (1 - (1 - p) * (1 - p)))
        else
            local p = math.min(1, (fx.t - fx.swellDuration) / fx.flightDuration)
            local e = p * p * (3 - 2 * p)
            -- Krzywa: najpierw lekko w gore, potem w dol i w lewo za ekran.
            local cx, cy = fx.startX - 40, fx.startY + 230
            local ex, ey = -260, (GAME_H or 1440) * 0.5
            local u = 1 - e
            x = u * u * fx.startX + 2 * u * e * cx + e * e * ex
            y = u * u * fx.startY + 2 * u * e * cy + e * e * ey
            size = baseSize * (1.20 - 0.35 * e)
            if p > 0.5 then alpha = 255 * (1 - (p - 0.5) / 0.5) end
        end
        fill(20, 70, 235, alpha)
        fontSize(size)
        text("-" .. string.format("%d", math.floor(fx.amount + 0.0001)) .. " RSP", x, y)
    end
    popStyle()
end

function RespectHUD:drawFlyingGains()

    pushStyle()
    font(self.fontName)
    textMode(CENTER)

    for _, fx in ipairs(self.flyingGains) do

        local travelP =
            math.min(
                1,
                fx.t / fx.travelDuration
            )

        local e =
            respectEaseOutCubic(
                travelP
            )

        local x =
            fx.startX +
            (fx.targetX - fx.startX) * e

        local y =
            fx.startY +
            (fx.targetY - fx.startY) * e

        if travelP < 1 then
            y =
                y +
                math.sin(
                    travelP * math.pi
                ) * 55
        end

        local startSize = 52
        local targetSize = self.numberFontSize * 0.88

        local size =
            startSize +
            (targetSize - startSize) * travelP

        local alpha = 255

        if fx.t >= fx.travelDuration then

            local dissolveT =
                math.min(
                    1,
                    (fx.t - fx.travelDuration)
                    /
                    fx.dissolveDuration
                )

            x = fx.targetX
            y = fx.targetY

            size =
                targetSize *
                (1 + 0.22 * dissolveT)

            alpha =
                255 *
                (1 - dissolveT)
        end

        fill(20, 70, 235, alpha)
        fontSize(size)
        text(fx.label, x, y)
    end

    popStyle()
end


function RespectHUD:drawFlyingMaxBonuses()

    pushStyle()
    font(self.fontName)
    textMode(CENTER)

    for _, fx in ipairs(
        self.flyingMaxBonuses
    ) do

        local travelP =
            math.min(
                1,
                fx.t / fx.travelDuration
            )

        local e =
            respectEaseOutCubic(
                travelP
            )

        local x =
            fx.startX +
            (fx.targetX - fx.startX) * e

        local y =
            fx.startY +
            (fx.targetY - fx.startY) * e

        if travelP < 1 then
            y =
                y +
                math.sin(
                    travelP * math.pi
                ) * 55
        end

        local startSize = 64
        local targetSize = self.numberFontSize

        local size =
            startSize +
            (targetSize - startSize) * travelP

        local alpha = 255

        if fx.t >= fx.travelDuration then

            local dissolveT =
                math.min(
                    1,
                    (fx.t - fx.travelDuration)
                    /
                    fx.dissolveDuration
                )

            x = fx.targetX
            y = fx.targetY

            size =
                targetSize *
                (1 + 0.22 * dissolveT)

            alpha =
                255 *
                (1 - dissolveT)
        end

        fill(
            20,
            70,
            235,
            alpha
        )

        fontSize(size)

        text(
            "+" ..
            tostring(fx.amount),
            x,
            y
        )
    end

    popStyle()
end


function RespectHUD:draw()
    local img = asset and asset.universal_board or nil

    if img then
        pushStyle()
        spriteMode(CENTER)
        tint(255, 255, 255, 255)
        sprite(
            img,
            self.boardCenterX,
            self:hToY(self.boardCenterH),
            self.boardW,
            self.boardH
        )
        noTint()
        popStyle()
    end

    local title =
        (
            Localization
            and
            Localization.currentLanguage == "PL"
        )
        and
        "RESPEKT"
        or
        "RESPECT"

    local titleX =
        self.boardLeft +
        (self.titleLocalLeft + self.titleLocalRight) * 0.5

    local titleH =
        self.boardTopH +
        (self.titleLocalTopH + self.titleLocalBottomH) * 0.5

    pushStyle()
    font(self.fontName)
    fontSize(39)
    textMode(CENTER)
    fill(0, 0, 0, 255)
    text(title, titleX, self:hToY(titleH))
    popStyle()

    local currentX, currentY = self:getCurrentNumberPosition()
    local maxX, maxY = self:getMaxNumberPosition()

    local pulse = 0
    if self.numberPulse > 0 then
        pulse = self.numberPulse / self.numberPulseDuration
    end

    pushStyle()
    font(self.fontName)
    textMode(CENTER)

    -- V42: liczba zmienia sie dopiero, gdy lecace -N / +N doleci do tablicy.
    -- Logika gry (respect) zmienia sie od razu; to tylko wyswietlanie.
    local shown = respect or 0
    for _, fx in ipairs(self.flyingCosts) do
        if not fx.hitTriggered and not fx.outbound then shown = shown - (fx.sign or -1) * (fx.amount or 0) end
    end
    for _, fx in ipairs(self.flyingGains) do
        if not fx.hitTriggered then shown = shown - (fx.amount or 0) end
    end
    shown = math.max(0, math.min(respectMax or shown, shown))

    fill(20, 70, 235, 255)
    fontSize(self.numberFontSize * (1 + 0.13 * pulse))
    text(string.format("%02d", math.floor(shown + 0.001)), currentX, currentY)

    local maxPulse = 0

    if self.maxNumberPulse > 0 then
        maxPulse =
            self.maxNumberPulse /
            self.maxNumberPulseDuration
    end

    fill(235, 25, 35, 255)
    fontSize(
        self.numberFontSize *
        (1 + 0.18 * maxPulse)
    )

    text(
        string.format(
            "%02d",
            math.floor(
                (respectMax or 0)
                + 0.001
            )
        ),
        maxX,
        maxY
    )

    popStyle()

    self:drawFlyingCosts()
    self:drawFlyingGains()
    self:drawFlyingMaxBonuses()
end
