-- HeroVoiceSystem.lua | 2026-11-28 17:01
-- Hooligan Numer Jeden by Tomasz Ortyl
-- CENTRALNY SYSTEM WYPOWIEDZI HERO
-- PL / EN, bez polskich znakow diakrytycznych.
--
-- Dwa rodzaje:
-- 1. ACTION - konkretne zdarzenia Szajby/Marii/Sashy.
-- 2. RARE CHATTER - jeden losowy zywy HERO co 24-40 sekund.

HeroVoiceSystem = class()

function HeroVoiceSystem:init(combatTextRef)
    self.combatText = combatTextRef

    -- Pierwsza wypowiedz pojawia sie szybciej, zeby system
    -- zawsze dal o sobie znac podczas normalnej planszy.
    -- Pierwszy pojawia sie szybko do testu.
    -- Kolejne: jeden losowy HERO co 24-40 sekund.
    self.chatterTimer = 12 + math.random() * 6

    -- COMBAT BARK:
    -- wspolny dla calej druzyny, max jeden co 1.5 s.
    self.combatBarkCooldown = 0

    self.action = {
        szajba = {
            heal_received = { PL = "DZIEKI!", EN = "CHEERS, MATE!" },
            ground_attack  = { PL = "ROZRUBA!", EN = "DOWN YOU GO!" }
        },

        maria = {
            medkit_throw = { PL = "BIERZCIE!", EN = "CATCH!" }
        },

        sasha = {
            bat_hit       = { PL = "BANG!", EN = "WHACK!" },
            bin_deflect   = { PL = "TOUCHDOWN!", EN = "BACK IT GOES!" },
            brick_deflect = { PL = "FLY BABY!", EN = "OFF YOU GO!" }
        }
    }

    -- Rzadkie okrzyki: miasto i charakter postaci (bez nazw klubow).
    self.rare = {
        sebix = { PL = "CEGLA Z CHORZOWA LECI!", EN = "BRICKS FROM THE MERSEY!" },
        alberto = { PL = "WARSZAWA, GARDA W GORE!", EN = "HOWAY, MAN! HANDS UP!" },
        chudy = { PL = "DO KLATKI Z NIMI!", EN = "INTO THE CAGE, LADS!" },
        krakowiak = { PL = "KRAKOWSKI RZEZNIK WCHODZI!", EN = "THE SCOUSE BUTCHER'S IN!" },
        sasha = { PL = "PYRY, DO BOJU!", EN = "BATTER UP, LADS!" },
        wariat = { PL = "WROCLAW ATAKUJE!", EN = "OOH ARR, PLYMOUTH!" },
        szajba = { PL = "LODZ JEST CZERWONA!", EN = "HELMETS ON, LADS!" },
        ojciec = { PL = "BIALYSTOK SZALEJE!", EN = "NORFOLK'S FINEST!" },
        franco = { PL = "CZARNE SERCA WARSZAWA!", EN = "LIGHT 'EM UP, WEARSIDE!" },
        maria = { PL = "GDANSK GORA!", EN = "MANC MEDIC, COMING THROUGH!" },
        jobless = { PL = "DO BOJU, NOWY SACZ!", EN = "EAST END, GET STUCK IN!" },
        anna = { PL = "MIKSTURA GOTOWA, KRAKOW!", EN = "SOUTH LONDON, DRINK UP!" }
    }
end


-- =========================================================
-- COMBAT BARKS
-- 1/3 szansy na poprawne trafienie.
-- Jeden wspolny okrzyk calej druzyny maks. co 1.5 s.
-- =========================================================

function HeroVoiceSystem:getCombatClass(unit)
    if not unit then
        return nil
    end

    local id =
        unit.summonType
        or unit.unitType

    -- BLEED ma pierwszenstwo przed technicznym melee/ranged.
    if
        id == "krakowiak"
        or id == "wariat"
    then
        return "BLEED"
    end

    if
        id == "chudy"
        or id == "alberto"
        or id == "jobless"
    then
        return "MELEE"
    end

    if
        id == "sebix"
        or id == "franco"
        or id == "ojciec"
    then
        return "RANGED"
    end

    if
        id == "sasha"
        or id == "szajba"
    then
        return "TANK"
    end

    if
        id == "maria"
        or id == "anna"
    then
        return "SUPPORT"
    end

    return nil
end


function HeroVoiceSystem:getCombatPools()
    return {
        BLEED = {
            { PL = "KRWAW!",          EN = "BLEED, THEN!" },
            { PL = "POTROJNA DZIURA!", EN = "THREE HOLES IN YOU!" },
            { PL = "CIEKNIESZ!",      EN = "YOU'RE LEAKING, MATE!" },
            { PL = "KREW!",           EN = "FIRST BLOOD!" },
            { PL = "LADNIE KRWAWI!",  EN = "THAT'S A NASTY ONE!" }
        },

        MELEE = {
            { PL = "W TWARZ!",       EN = "RIGHT IN THE FACE!" },
            { PL = "W ZEBY!",        EN = "HAVE THAT!" },
            { PL = "BOLALO?",        EN = "THAT HURT, DID IT?" },
            { PL = "OBITA MORDA!",   EN = "LOOK AT YOUR MUG!" }
        },

        RANGED = {
            { PL = "LECI!",          EN = "HEADS UP!" },
            { PL = "MASZ TO!",       EN = "THAT ONE'S YOURS!" },
            { PL = "W BANIAK!",      EN = "RIGHT ON THE BONCE!" },
            { PL = "ZJEDZ TO!",      EN = "EAT THAT!" }
        },

        TANK = {
            { PL = "DAWAJ TU!",      EN = "COME ON, THEN!" },
            { PL = "ANI KROKU!",     EN = "YOU'RE NOT GETTING PAST!" },
            { PL = "SLABIAKI!",      EN = "YOU LOT ARE SOFT!" },
            { PL = "CIENIASY!",      EN = "BUNCH OF WIMPS!" }
        },

        SUPPORT = {
            { PL = "DAWAC CHLOPAKI!", EN = "COME ON, LADS!" },
            { PL = "RAZEM!",          EN = "STICK TOGETHER!" },
            { PL = "SPOKOJNIE!",      EN = "KEEP YOUR HEADS!" }
        }
    }
end


function HeroVoiceSystem:tryCombatBark(unit, forcedText)
    if
        not unit
        or unit.dead
        or unit.removed
        or unit.team ~= "hero"
    then
        return false
    end

    if (self.combatBarkCooldown or 0) > 0 then
        return false
    end

    -- Dokladnie 1/3 szansy.
    if math.random(1, 3) ~= 1 then
        return false
    end

    local entry = nil

    if forcedText then
        entry = forcedText
    else
        local className =
            self:getCombatClass(unit)

        local pools =
            self:getCombatPools()

        local pool =
            className
            and pools[className]

        if not pool or #pool == 0 then
            return false
        end

        entry =
            pool[
                math.random(
                    1,
                    #pool
                )
            ]
    end

    local textValue =
        entry[
            self:getLanguage()
        ]
        or entry.PL

    if
        self:show(
            unit,
            textValue,
            "combatBark"
        )
    then
        self.combatBarkCooldown = 1.5
        return true
    end

    return false
end


function HeroVoiceSystem:trySashaBang(unit)
    return self:tryCombatBark(
        unit,
        {
            PL = "BANG!",
            EN = "WHACK!"
        }
    )
end


function HeroVoiceSystem:getLanguage()
    if Localization and Localization.currentLanguage == "EN" then
        return "EN"
    end
    return "PL"
end

function HeroVoiceSystem:nextChatterDelay()
    return 24 + math.random() * 16
end

function HeroVoiceSystem:show(unit, textValue, styleName)
    if not unit or unit.dead or unit.removed or not textValue then
        return false
    end

    local ct = self.combatText or combatText
    if not ct then
        return false
    end

    ct:add(
        unit.x,
        unit.y + GAME_H * 0.095,
        textValue,
        styleName or "teamCall"
    )

    return true
end

function HeroVoiceSystem:playAction(heroId, actionId, unit)
    local heroData = self.action[heroId]
    local entry = heroData and heroData[actionId]

    if not entry then
        return false
    end

    local textValue = entry[self:getLanguage()] or entry.PL
    return self:show(unit, textValue, "teamCall")
end

function HeroVoiceSystem:getRareCandidates(heroList)
    local candidates = {}

    for _, hero in ipairs(heroList or {}) do
        if hero and not hero.dead and not hero.removed then
            local heroId = hero.summonType or hero.unitType
            if self.rare[heroId] then
                table.insert(candidates, {
                    unit = hero,
                    heroId = heroId
                })
            end
        end
    end

    return candidates
end

function HeroVoiceSystem:update(dt, heroList, enemyList)
    dt = dt or DeltaTime or 0

    self.combatBarkCooldown =
        math.max(
            0,
            (self.combatBarkCooldown or 0) - dt
        )

    -- Timer chatteru liczy sie przez cala walke.
    -- Nie uzalezniamy go od chwilowych przerw miedzy falami
    -- ani od stanu listy enemies.
    self.chatterTimer =
        (self.chatterTimer or self:nextChatterDelay()) - dt

    if self.chatterTimer > 0 then
        return
    end

    local candidates =
        self:getRareCandidates(heroList)

    -- Jesli akurat nie ma zadnego HERO z wpisanym chatterem,
    -- nie kasujemy zdarzenia na kolejne 24-40 s.
    -- Sprobujemy ponownie za chwile.
    if #candidates == 0 then
        self.chatterTimer = 2.0
        return
    end

    local chosen =
        candidates[
            math.random(
                1,
                #candidates
            )
        ]

    local entry =
        self.rare[
            chosen.heroId
        ]

    local textValue =
        entry
        and (
            entry[self:getLanguage()]
            or entry.PL
        )

    if
        self:show(
            chosen.unit,
            textValue,
            "teamCall"
        )
    then
        -- Po udanej wypowiedzi wracamy do rzadkiego rytmu.
        self.chatterTimer =
            self:nextChatterDelay()
    else
        self.chatterTimer = 2.0
    end
end
