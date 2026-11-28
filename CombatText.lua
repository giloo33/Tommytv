-- CombatText.lua | 2026-09-13 22:25
CombatText = class()

function CombatText:init()

    self.items = {}


    ------------------------------------------------
    -- FONT
    ------------------------------------------------

    self.fontName =
    "VCROSDMono"


    ------------------------------------------------
    -- STYLE
    ------------------------------------------------

    self.styles = {

        ------------------------------------------------
        -- ZWYKŁE OBRAŻENIA
        --
        -- Kolor zależy od drużyny celu:
        -- HERO  = jasny niebieski
        -- ENEMY = jasny czerwono-pomarańczowy
        ------------------------------------------------

        damage = {
            size = 30,
            r = 255,
            g = 255,
            b = 255,
            effect = "burst"
        },

        damageHero = {
            size = 30,
            r = 90,
            g = 190,
            b = 255,
            effect = "burst"
        },

        damageEnemy = {
            size = 30,
            r = 255,
            g = 110,
            b = 90,
            effect = "burst"
        },

        heal = {
            size = 30,
            r = 80,
            g = 255,
            b = 120
        },

        ------------------------------------------------
        -- APTECZKA:
        -- ten sam zielony kolor co heal,
        -- ale pulsujący / powiększający efekt bonusBurst.
        ------------------------------------------------

        healBurst = {
            size = 30,
            r = 80,
            g = 255,
            b = 120,
            effect = "bonusBurst"
        },

        ------------------------------------------------
        -- TECZKA ANNY:
        -- identyczny bonusBurst jak Apteczka, tylko jasnoniebieski.
        ------------------------------------------------
        annaBurst = {
            size = 30,
            r = 135,
            g = 220,
            b = 255,
            effect = "bonusBurst"
        },

        bonusDamage = {
            size = 14,
            r = 80,
            g = 255,
            b = 120
        },

        bonusHP = {
            size = 17,
            r = 255,
            g = 80,
            b = 80,
            effect = "bonusBurst"
        },

        bleed = {
            size = 30,
            r = 255,
            g = 45,
            b = 45,
            effect = "burst"
        },

        stun = {
            size = 30,
            r = 255,
            g = 145,
            b = 40,
            effect = "burst"
        },

        boom = {
            size = 30,
            r = 0,
            g = 0,
            b = 0,
            effect = "burst"
        },

        bang = {
            size = 30,
            r = 0,
            g = 0,
            b = 0,
            effect = "bonusBurst"
        },

        touchdown = {
            size = 30,
            r = 0,
            g = 0,
            b = 0,
            effect = "bonusBurst"
        },

        wtf = {
            size = 30,
            r = 90,
            g = 190,
            b = 255,
            effect = "bonusBurst"
        },

        bullseye = {
            size = 30,
            r = 255,
            g = 255,
            b = 255,
            effect = "bonusBurst"
        },

        rage = {
            size = 18,
            r = 255,
            g = 45,
            b = 45,
            effect = "burst"
        },

        cute = {
            size = 17,
            r = 255,
            g = 110,
            b = 180,
            effect = "bonusBurst"
        },

        revenge = {
            size = 19,
            r = 255,
            g = 45,
            b = 45,
            effect = "bonusBurst"
        },

        ------------------------------------------------
        -- ANNA: TECZKI
        ------------------------------------------------

        annaDamage = {
            size = 17,
            r = 255,
            g = 110,
            b = 90,
            effect = "bonusBurst"
        },

        annaSpeed = {
            size = 17,
            r = 90,
            g = 190,
            b = 255,
            effect = "bonusBurst"
        },

        annaStun = {
            size = 17,
            r = 255,
            g = 45,
            b = 45,
            effect = "burst"
        },

        supportBuff = {
            size = 16,
            r = 90,
            g = 220,
            b = 255,
            effect = "bonusBurst"
        },

        team = {
            size = 17,
            r = 90,
            g = 190,
            b = 255,
            effect = "burst"
        },

        ------------------------------------------------
        -- SPARTA: duzy bialy okrzyk calej ekipy.
        -- Start 1.73x, wzrost do 4.00x, lot w gore + fade.
        ------------------------------------------------
        sparta = {
            size = 17,
            r = 255,
            g = 255,
            b = 255,
            effect = "spartaShout"
        },

        sparta1 = {
            size = 17,
            r = 255,
            g = 255,
            b = 255,
            effect = "spartaShout"
        },

        sparta2 = {
            size = 17,
            r = 255,
            g = 255,
            b = 255,
            effect = "spartaShout"
        },

        sparta3 = {
            size = 17,
            r = 255,
            g = 255,
            b = 255,
            effect = "spartaShout"
        },

        ------------------------------------------------
        -- SMIETNIK: BOOM JADACY Z KOSZEM + FINAL
        ------------------------------------------------
        binBoomRide = {
            size = 155,
            r = 245, g = 35, b = 45,
            outline = 0,
            effect = "binBoomRide"
        },

        binBoomImpact = {
            size = 207,
            r = 0, g = 0, b = 0,
            outline = 255,
            effect = "binBoomImpact"
        },

        ------------------------------------------------
        -- IZZY: DUZY SHOUT LECACY DO SRODKA
        ------------------------------------------------

        izzyCall = {
            size = 100,
            r = 255,
            g = 255,
            b = 255,
            effect = "izzyCall"
        },

        teamCall = {
            size = 22,
            r = 255,
            g = 255,
            b = 255,
            effect = "teamCall"
        },

        ------------------------------------------------
        -- BOLO: IDENTYCZNY RUCH / SKALA / CZAS JAK IZZY teamCall.
        -- Jedyna roznica: zolty tekst + czarna obwodka.
        ------------------------------------------------
        boloCall = {
            size = 100,
            r = 245, g = 52, b = 62,
            outlineR = 0, outlineG = 0, outlineB = 0,
            effect = "izzyCall"
        },
        boloDeflect = {
            -- Pojedynczy pomaranczowy napis jak STUN, bez obwodki.
            size = 30,
            r = 255, g = 145, b = 40,
            effect = "burst"
        },

        ------------------------------------------------
        -- BOLO RAGE:
        -- ten sam schemat ruchu co teamCall, ale ogromny tekst.
        ------------------------------------------------
        boloRageCall = {
            size = 120,
            r = 255,
            g = 220,
            b = 20,
            outlineR = 0,
            outlineG = 0,
            outlineB = 0,
            effect = "teamCall"
        },

        ------------------------------------------------
        -- BOLO: DWUFAZOWY SHOUT BOSSA
        ------------------------------------------------
        bossCall = {
            size = 135,
            r = 220,
            g = 35,
            b = 35,
            outlineR = 255,
            outlineG = 255,
            outlineB = 255,
            effect = "bossCall"
        },

        ------------------------------------------------
        -- HERO COMBAT BARK
        -- Krotki okrzyk nad walczacym HERO.
        ------------------------------------------------

        combatBark = {
            size = 42,
            r = 255,
            g = 255,
            b = 255,
            effect = "combatBark"
        },

        ------------------------------------------------
        -- BUILD CARD NOTICE
        -- Duzy komunikat potwierdzajacy zagranie BUILD.
        ------------------------------------------------
        buildNotice = {
            size = 135,
            r = 255,
            g = 255,
            b = 255,
            outlineR = 0, outlineG = 0, outlineB = 0,
            effect = "buildNotice"
        },

        buildNoticeMelee = {
            size = 135,
            r = 85, g = 185, b = 255,
            outlineR = 255, outlineG = 255, outlineB = 255,
            effect = "buildNotice"
        },

        buildNoticeRanged = {
            size = 135,
            r = 255, g = 220, b = 45,
            outlineR = 0, outlineG = 0, outlineB = 0,
            effect = "buildNotice"
        },

        buildNoticeTank = {
            size = 135,
            r = 70, g = 205, b = 95,
            outlineR = 255, outlineG = 255, outlineB = 255,
            effect = "buildNotice"
        },

        buildNoticeSupport = {
            size = 135,
            r = 180, g = 90, b = 235,
            outlineR = 255, outlineG = 255, outlineB = 255,
            effect = "buildNotice"
        },

        buildNoticeBleed = {
            size = 135,
            r = 215, g = 45, b = 55,
            outlineR = 255, outlineG = 255, outlineB = 255,
            effect = "buildNotice"
        },

        ------------------------------------------------
        -- CHUDY: OSTATNI ZRYW
        ------------------------------------------------

        lastStand = {
            size = 19,
            r = 255,
            g = 45,
            b = 45,
            effect = "burst"
        }
    }
end


------------------------------------------------
-- DYNAMICZNY DAMAGE TEXT
--
-- Rzeczywisty bazowy rozmiar fontu, bez globalnego x2.30:
-- 1-30 = 30 px
-- 31-60 = 38 px
-- 61-100 = 48 px
-- 101+ = 60 px
------------------------------------------------

function CombatText:isDamageStyle(styleName)
    return
        styleName == "damage"
        or styleName == "damageHero"
        or styleName == "damageEnemy"
end

function CombatText:extractNumber(textValue)
    if type(textValue) == "number" then
        return math.abs(textValue)
    end
    local raw = string.match(tostring(textValue or ""), "%-?%d+%.?%d*")
    return math.abs(tonumber(raw) or 0)
end

function CombatText:getDamageFontSize(v)
    v = math.abs(tonumber(v) or 0)
    if v <= 30 then return 30 end
    if v <= 60 then return 38 end
    if v <= 100 then return 48 end
    return 60
end

function CombatText:getDamageRiseScale(v)
    v = math.abs(tonumber(v) or 0)
    if v <= 30 then return 1.00 end
    if v <= 100 then
        return 1.00 + ((v - 30) / 70) * 0.20
    end
    return 1.20
end


-- =========================================================
-- ADD
-- =========================================================

-- options (opcjonalnie): totalDuration = czas na ekranie dla izzyCall/boloCall,
-- interrupt = true -> napis wchodzi od razu, biezacy centralny napis znika.
function CombatText:add(x, y, textValue, styleName, options)

    styleName =
    styleName or
    "damage"


    ------------------------------------------------
    -- CHUDY: OSTATNI ZRYW
    --
    -- Jeśli CombatSystem wywoła styl "lastStand",
    -- nie pokazujemy liczby obrażeń.
    -- Zawsze wyświetlamy czerwone PAIN.
    ------------------------------------------------

    if styleName == "lastStand" then

        textValue = "PAIN"
    end


    local style =
    self.styles[
        styleName
    ] or
    self.styles.damage

    local bossDialogue = boloBossRef and not boloBossDefeated
    local centralSpeech = styleName == "izzyCall" or styleName == "boloCall"
        or styleName == "boloRageCall"
    if centralSpeech and options and options.interrupt then
        for _, existing in ipairs(self.items) do
            if existing.styleName == "izzyCall" or existing.styleName == "boloCall"
                or existing.styleName == "boloRageCall" then
                existing.timer = existing.duration
            end
        end
    elseif bossDialogue and centralSpeech then
        local busy = false
        for _, existing in ipairs(self.items) do
            if existing.styleName == "izzyCall" or existing.styleName == "boloCall"
                or existing.styleName == "boloRageCall" then
                busy = true
                break
            end
        end
        if busy or ((not self._drainingBossSpeech) and self.bossSpeechQueue
            and #self.bossSpeechQueue > 0) then
            self.bossSpeechQueue = self.bossSpeechQueue or {}
            table.insert(self.bossSpeechQueue,
                {x=x,y=y,value=textValue,style=styleName})
            return
        end
    end


    ------------------------------------------------
    -- TEAM CALL QUEUE
    --
    -- Gdy wchodzi nowy tekst IZZY/HERO, poprzedni nie stoi
    -- na srodku. Jesli jeszcze tam jest, od razu przechodzi
    -- w faze odlotu do gory. Dzieki temu nowy tekst moze
    -- wejsc na jego miejsce bez nakladania sie w centrum.
    ------------------------------------------------

    if style.effect == "teamCall" then
        for _, oldItem in ipairs(self.items) do
            if
                oldItem.style
                and (oldItem.style.effect == "teamCall" or oldItem.style.effect == "izzyCall")
            then
                local minDepartureTime =
                    oldItem.duration * 0.30

                if oldItem.timer < minDepartureTime then
                    oldItem.timer = minDepartureTime
                end
            end
        end
    end


    local item = {

        x = x or 0,
        y = y or 0,

        text = tostring(
        textValue or ""
        ),

        style = style,
        styleName = styleName,

        damageValue =
            self:isDamageStyle(styleName)
            and self:extractNumber(textValue)
            or 0,

        displaySize =
            self:isDamageStyle(styleName)
            and self:getDamageFontSize(self:extractNumber(textValue))
            or
            ((styleName == "heal" or styleName == "healBurst")
                and (self:extractNumber(textValue) >= 30 and 45 or 30)
                or style.size),

        damageMaxScale = 1.73,

        damageRiseScale =
            self:isDamageStyle(styleName)
            and self:getDamageRiseScale(self:extractNumber(textValue))
            or 1.00,

        timer = 0,
        duration =
        (
            style.effect == "izzyCall"
            and 2.75 -- 0.55 s dolotu + pelne 2.20 s od srodka ekranu
        )
        or
        (
            style.effect == "teamCall"
            and 2.05
        )
        or
        (
            style.effect == "bossCall"
            and 1.30
        )
        or
        (
            style.effect == "spartaShout"
            and 1.20
        )
        or
        (
            style.effect == "binBoomRide"
            and 0.95
        )
        or
        (
            style.effect == "binBoomImpact"
            and 0.78
        )
        or
        (
            style.effect == "combatBark"
            and 0.88
        )
        or
        (
            style.effect == "buildNotice"
            and 1.15
        )
        or
        (
            style.effect == "burst"
            and 0.82
        )
        or
        (
            style.effect == "bonusBurst"
            and 1.00
        )
        or 0.65,

        offsetX =
        math.random(
        -6,
        6
        ),

        offsetY =
        math.random(
        0,
        5
        ),

        driftDirection =
        math.random(
        0,
        1
        ) == 0
        and -1
        or 1,

        -- COMBAT BARK: kazdy napis jest odrobine inny.
        barkSizeScale =
            0.85 + math.random() * 0.30,

        barkRiseScale =
            0.88 + math.random() * 0.24,

        barkOffsetX =
            math.random(-30, 30),

        barkRotation =
            -2 + math.random() * 4
    }


    if options and options.totalDuration and style.effect == "izzyCall" then
        item.duration = math.max(.6,options.totalDuration)
        item.readDuration = math.max(.05,item.duration-0.55)
    end

    table.insert(
    self.items,
    item
    )

    return item
end


------------------------------------------------
-- HERO SMIETNIK / BOOM
------------------------------------------------

function CombatText:addBinBoom(owner)
    if not owner then return nil end

    local offsetY = GAME_H * 0.10
    local item = self:add(
        owner.x,
        owner.y + offsetY,
        "BOOM",
        "binBoomRide"
    )

    if item then
        item.followTarget = owner
        item.followOffsetY = offsetY
        item.offsetX = 0
        item.offsetY = 0
        -- Puls zaczyna sie, gdy napis miesci sie na arenie.
        item.waitForArenaEntry = true
    end

    return item
end

function CombatText:removeItem(targetItem)
    if not targetItem then return end

    for i = #self.items, 1, -1 do
        if self.items[i] == targetItem then
            table.remove(self.items, i)
            return
        end
    end
end

function CombatText:spawnBinBoomFinal(x, y)
    local item = self:add(x, y, "BOOM", "binBoomImpact")
    item.offsetX = 0
    item.offsetY = 0
end

-- =========================================================
-- UPDATE
-- =========================================================

function CombatText:update(dt)

    for i = #self.items, 1, -1 do

        local item =
        self.items[i]


        local removedNow = false

        if item.followTarget then
            if item.followTarget.removed then
                table.remove(self.items, i)
                removedNow = true
            else
                item.x = item.followTarget.x or item.x
                item.y =
                    (item.followTarget.y or item.y)
                    + (item.followOffsetY or 0)

                if item.waitForArenaEntry then
                    local inset = item.style.size * 1.4
                    item.waitForArenaEntry = item.x < inset or item.x > GAME_W - inset
                end
            end
        end

        if not removedNow and not item.waitForArenaEntry then
            item.timer =
            item.timer +
            dt

            if
            item.timer >=
            item.duration
            then

                table.remove(
                self.items,
                i
                )
            end
        end
    end
    -- One central announcement at a time during the Bolo encounter.
    if self.bossSpeechQueue and #self.bossSpeechQueue > 0 then
        local centralBusy = false
        for _, existing in ipairs(self.items) do
            if existing.styleName == "izzyCall" or existing.styleName == "boloCall"
                or existing.styleName == "boloRageCall" then
                centralBusy = true
                break
            end
        end
        if not centralBusy then
            local nextSpeech = table.remove(self.bossSpeechQueue, 1)
            self._drainingBossSpeech = true
            self:add(nextSpeech.x,nextSpeech.y,nextSpeech.value,nextSpeech.style)
            self._drainingBossSpeech = false
        end
    end
end


-- =========================================================
-- DRAW
-- =========================================================

function CombatText:draw()

    pushStyle()


    font(
    self.fontName
    )

    textMode(
    CENTER
    )


    for _, item in ipairs(self.items) do

        local progress =
        item.timer /
        item.duration


        progress =
        math.min(
        math.max(
        progress,
        0
        ),
        1
        )


        local rise
        local drift
        local alpha
        local popScale


        if item.style.effect == "izzyCall" then

            ------------------------------------------------
            -- IZZY: 0.55 s dolotu do srodka + PELNE 2.20 s
            -- czytelnego czasu liczonego dopiero od srodka.
            ------------------------------------------------

            local targetX = GAME_W * 0.50
            local targetY = GAME_H * 0.50
            local arriveDuration = 0.55
            local readDuration = item.readDuration or 2.20

            if item.timer < arriveDuration then
                local p = math.min(1,item.timer/arriveDuration)
                local e = 1-(1-p)*(1-p)*(1-p)

                rise = (targetY-item.y)*e
                drift = (targetX-item.x-item.offsetX)*e
                popScale = 0.86+(1.00-0.86)*e
                alpha = 255
            else
                local p = math.min(1,(item.timer-arriveDuration)/readDuration)
                local e = p*p*(3-2*p)

                rise =
                    (targetY-item.y)
                    + GAME_H*0.285*e

                drift =
                    (targetX-item.x-item.offsetX)
                    + math.sin(p*math.pi)*GAME_W*0.010*item.driftDirection

                popScale = 1.00+0.18*e

                -- Przez pierwsza polowe czasu po dotarciu do srodka
                -- tekst pozostaje praktycznie w pelni czytelny.
                local fadeStart = 0.50
                if p <= fadeStart then
                    alpha = 255
                else
                    local fp = (p-fadeStart)/(1-fadeStart)
                    alpha = 255*(1-fp*fp)
                end
            end


        elseif item.style.effect == "bossCall" then

            ------------------------------------------------
            -- BOLO: jedna linia na srodku, potem szybki odlot
            -- i fade. Druga fraza wchodzi zaraz po pierwszej.
            ------------------------------------------------

            local targetX = GAME_W * 0.50
            local targetY = GAME_H * 0.47
            local p = progress
            local e = p*p*(3-2*p)

            drift = targetX - item.x - item.offsetX
            rise = (targetY - item.y) + GAME_H * 0.14 * e
            popScale = 0.90 + 0.10 * math.min(1, p / 0.20)

            if p < 0.58 then
                alpha = 255
            else
                local fp = (p - 0.58) / 0.42
                alpha = 255 * (1 - fp*fp)
            end

        elseif item.style.effect == "teamCall" then

            local targetX = GAME_W * 0.50
            local targetY = GAME_H * 0.50

            if progress < 0.30 then
                local p = progress/0.30
                local e = 1-(1-p)*(1-p)*(1-p)

                rise = (targetY-item.y)*e
                drift = (targetX-item.x-item.offsetX)*e
                popScale = 0.82+(2.35-0.82)*e
                alpha = 225
            else
                local p = (progress-0.30)/0.70
                local e = p*p*(3-2*p)

                rise =
                    (targetY-item.y)
                    + GAME_H*0.285*e

                drift =
                    (targetX-item.x-item.offsetX)
                    + math.sin(p*math.pi)*GAME_W*0.010*item.driftDirection

                popScale = 2.35+0.95*e
                alpha = 225*(1-0.96*e)
            end

        elseif item.style.effect == "binBoomRide"
        or item.style.effect == "binBoomImpact" then
            local pulsePeak = 0.18
            local appear = math.min(progress / pulsePeak, 1)
            local fade = math.max((progress - pulsePeak) / (1 - pulsePeak), 0)

            rise = 0
            drift = 0
            popScale = 0.78 + 0.30 * (1 - (1 - appear)^2) - 0.08 * fade
            alpha = 255 * appear * (1 - fade * fade)

        elseif item.style.effect == "buildNotice" then

            ------------------------------------------------
            -- BUILD NOTICE
            -- Startuje zza kart HUD, dochodzi do centrum w 100%
            -- widocznosci, a potem od razu leci dalej w gore
            -- i plynnie zanika.
            ------------------------------------------------
            local centerPhase = 0.42
            drift = 0

            if progress <= centerPhase then
                local p = progress / centerPhase
                local e = 1 - (1-p)*(1-p)
                rise = GAME_H * 0.385 * e
                popScale = 0.82 + 0.18 * e
                alpha = 70 + (255 - 70) * e
            else
                local p = (progress - centerPhase) / (1-centerPhase)
                local e = 1 - (1-p)*(1-p)
                rise = GAME_H * 0.385 + GAME_H * 0.145 * e
                popScale = 1.00 + 0.05 * p
                alpha = 255 * math.max(0,1-p)
            end

        elseif item.style.effect == "combatBark" then

            ------------------------------------------------
            -- COMBAT BARK
            -- Puls / wzrost / fade jak dynamiczny CombatText,
            -- ale z kontrolowana losowoscia:
            -- rozmiar +/-15%, X +/-30 px,
            -- predkosc unoszenia +/-12%, rotacja +/-2 stopnie.
            ------------------------------------------------

            local easeOut =
                1 -
                (1 - progress) *
                (1 - progress)

            rise =
                GAME_H *
                0.060 *
                easeOut *
                (item.barkRiseScale or 1)

            drift =
                (item.barkOffsetX or 0)
                +
                math.sin(
                    progress *
                    math.pi *
                    1.20
                ) *
                GAME_W *
                0.0025 *
                item.driftDirection

            if progress < 0.14 then
                local p =
                    progress / 0.14

                popScale =
                    (
                        0.72 +
                        0.68 *
                        math.sin(
                            p *
                            math.pi *
                            0.5
                        )
                    )
                    *
                    (item.barkSizeScale or 1)
            else
                local p =
                    (
                        progress - 0.14
                    ) / 0.86

                popScale =
                    (
                        1.40 +
                        0.28 * p
                    )
                    *
                    (item.barkSizeScale or 1)
            end

            alpha =
                255 *
                (1 - progress)


        elseif item.style.effect == "spartaShout" then

            local easeOut = 1 - (1-progress)*(1-progress)

            rise =
                GAME_H *
                0.125 *
                easeOut

            drift =
                math.sin(progress*math.pi) *
                GAME_W *
                0.003 *
                item.driftDirection

            popScale =
                1.73 +
                (4.00 - 1.73) *
                easeOut

            alpha = 255

            if progress > 0.18 then
                local fadeProgress =
                    (progress - 0.18) / 0.82

                alpha =
                    255 *
                    math.max(0,1-fadeProgress)
            end

        elseif item.style.effect == "bonusBurst" then

            ------------------------------------------------
            -- BONUS / REVENGE:
            -- mocniejszy efekt niż zwykłe statusy.
            -- Najbardziej wyróżnia się pod koniec lotu.
            ------------------------------------------------

            local easeOut =
            1 -
            (1 - progress) *
            (1 - progress)


            rise =
            GAME_H *
            0.082 *
            easeOut


            drift =
            math.sin(
            progress *
            math.pi *
            1.20
            ) *
            GAME_W *
            0.003 *
            item.driftDirection


            if progress < 0.12 then

                local p =
                progress /
                0.12

                popScale =
                0.78 +
                0.72 *
                p

            else

                local p =
                (
                progress -
                0.12
                ) /
                0.88

                -- od 1.50 rośnie aż do 2.15 na końcu
                popScale =
                1.50 +
                0.65 *
                p
            end


            alpha = 255


            if progress > 0.50 then

                local fadeProgress =
                (
                progress -
                0.50
                ) /
                0.50

                alpha =
                255 *
                (
                    1 -
                    0.80 *
                    fadeProgress
                )
            end


        elseif item.style.effect == "burst" then

            ------------------------------------------------
            -- STATUS / SPECIAL:
            -- szybszy lot do góry + powiększanie + fade
            ------------------------------------------------

            local easeOut =
            1 -
            (1 - progress) *
            (1 - progress)


            rise =
            GAME_H *
            0.072 *
            easeOut


            drift =
            math.sin(
            progress *
            math.pi *
            1.35
            ) *
            GAME_W *
            0.003 *
            item.driftDirection


            if progress < 0.12 then

                local p =
                progress /
                0.12

                popScale =
                0.72 +
                0.63 *
                p

            else

                local p =
                (
                progress -
                0.12
                ) /
                0.88

                popScale =
                1.35 +
                0.38 *
                p
            end


            if self:isDamageStyle(item.styleName) then
                -- Wielkosc DAMAGE jest teraz wybierana bezposrednio
                -- z tabeli 30 / 38 / 48 / 60 px.
                rise = rise * (item.damageRiseScale or 1.00)
            end

            alpha = 255


            if progress > 0.42 then

                local fadeProgress =
                (
                progress -
                0.42
                ) /
                0.58

                ------------------------------------------------
                -- Specjalny napis rozpływa się do 15% opacity,
                -- a dopiero po zakończeniu duration znika.
                ------------------------------------------------

                alpha =
                255 *
                (
                    1 -
                    0.85 *
                    fadeProgress
                )
            end

        else

            ------------------------------------------------
            -- ZWYKŁE LICZBY DAMAGE / HEAL
            ------------------------------------------------

            rise =
            GAME_H *
            0.030 *
            progress


            drift =
            math.sin(
            progress *
            math.pi
            ) *
            GAME_W *
            0.004 *
            item.driftDirection


            alpha =
            255 *
            (1 - progress)


            popScale = 1


            if progress < 0.18 then

                local p =
                progress /
                0.18


                popScale =
                0.75 +
                0.60 *
                math.sin(
                p *
                math.pi *
                0.5
                )


            elseif progress < 0.32 then

                local p =
                (
                progress -
                0.18
                ) /
                0.14


                popScale =
                1.35 -
                0.35 *
                p
            end
        end


        ------------------------------------------------
        -- DRAW
        ------------------------------------------------

        pushMatrix()


        translate(
        item.x +
        item.offsetX +
        drift,

        item.y +
        item.offsetY +
        rise
        )


        if item.style.effect == "combatBark" then
            rotate(
                item.barkRotation or 0
            )
        end

        scale(
        popScale
        )


        fontSize(
        item.displaySize or item.style.size
        )


        if item.style.effect == "binBoomRide" or item.style.effect == "binBoomImpact" then
            local outlineColor = item.style.outline
            fill(outlineColor, outlineColor, outlineColor, alpha)
            local offset = 7
            text(item.text, -offset, 0)
            text(item.text, offset, 0)
            text(item.text, 0, -offset)
            text(item.text, 0, offset)
            text(item.text, -offset, -offset)
            text(item.text, -offset, offset)
            text(item.text, offset, -offset)
            text(item.text, offset, offset)
        end

        if item.style.effect == "buildNotice" then
            -- Obwodka zalezy od klasy BUILD.
            fill(
                item.style.outlineR or 0,
                item.style.outlineG or 0,
                item.style.outlineB or 0,
                alpha
            )
            local o = 4
            text(item.text,-o,0)
            text(item.text, o,0)
            text(item.text,0,-o)
            text(item.text,0, o)
        end

        ------------------------------------------------
        -- BOLO CALL:
        -- identyczny teamCall jak Izzy, ale z czarna obwodka.
        -- Rysujemy 8 kierunkow, zeby napis byl czytelny na arenie.
        ------------------------------------------------
        if item.styleName == "boloCall" or item.styleName == "boloRageCall" then
            fill(
                item.style.outlineR or 0,
                item.style.outlineG or 0,
                item.style.outlineB or 0,
                alpha
            )

            local o =
                item.styleName == "boloRageCall"
                and 6
                or 3

            text(item.text,-o, 0)
            text(item.text, o, 0)
            text(item.text, 0,-o)
            text(item.text, 0, o)
            text(item.text,-o,-o)
            text(item.text,-o, o)
            text(item.text, o,-o)
            text(item.text, o, o)
        end

        fill(
        item.style.r,
        item.style.g,
        item.style.b,
        alpha
        )


        text(
        item.text,
        0,
        0
        )


        popMatrix()
    end


    popStyle()
end
