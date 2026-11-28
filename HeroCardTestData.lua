-- HeroCardTestData.lua | 2026-11-28 17:18
-- Hooligan Numer Jeden by Tomasz Ortyl
-- HERO CARD TEST DATA
-- Nowy czytelny system kart HERO: jedna glowna klasa na karcie.
-- Bez starych kolorowych kwadratow TEAM.

HeroCardTestData = {}

HeroCardTestData.CARD_W = 260
HeroCardTestData.CARD_H = 372
HeroCardTestData.FONT_NAME = "VCROSDMono"

HeroCardTestData.order = {
    "szajba",
    "chudy",
    "sebix",
    "alberto",
    "wariat",
    "krakowiak",
    "ojciec",
    "sasha",
    "maria",
    "franco",
    "jobless",
    "anna"
}

HeroCardTestData.heroes = {
    szajba = {
        id = "szajba",
        displayName = "BONIEK",
        className = "TANK",
        damage = 50,
        damageText = "25x2",
        respect = 4,
        cooldown = 15,
        spriteCandidates = {"szajba_pc_card","SZAJBA_pc_card","szajba_idle_01"}
    },

    chudy = {
        id = "chudy",
        displayName = "CHUDY",
        className = "MELEE",
        damage = 24,
        respect = 1,
        cooldown = 5,
        spriteCandidates = {"chudy_pc_card","CHUDY_pc_card","chudy_idle_01"}
    },

    sebix = {
        id = "sebix",
        displayName = "HANYS",
        className = "RANGED",
        damage = 20,
        respect = 2,
        cooldown = 10,
        spriteCandidates = {"sebix_pc_card","SEBIX_pc_card","sebix_idle_01"}
    },

    alberto = {
        id = "alberto",
        displayName = "ALBERCIK",
        className = "MELEE",
        damage = 30,
        damageText = "15x2",
        respect = 3,
        cooldown = 5,
        spriteCandidates = {"alberto_pc_card","ALBERTO_pc_card","alberto_idle_01"}
    },

    wariat = {
        id = "wariat",
        displayName = "CWANIAK",
        className = "BLEED",
        damage = 20,
        damageText = "10x2",
        respect = 2,
        cooldown = 8,
        spriteCandidates = {"wariat_pc_card","WARIAT_pc_card","wariat_idle_01"}
    },

    krakowiak = {
        id = "krakowiak",
        displayName = "MACZETA",
        className = "BLEED",
        damage = 22,
        respect = 3,
        cooldown = 10,
        spriteCandidates = {"krakowiak_pc_card","KRAKOWIAK_pc_card","krak_idle_01","krakowiak_idle_01"}
    },

    ojciec = {
        id = "ojciec",
        displayName = "BIMBER",
        className = "RANGED",
        damage = 21,
        damageText = "7x3",
        respect = 3,
        cooldown = 10,
        spriteCandidates = {"ojciec_pc_card","OJCIEC_pc_card","ojciec_idle_01"}
    },

    sasha = {
        id = "sasha",
        displayName = "KOZIOL",
        className = "TANK",
        damage = 25,
        respect = 3,
        cooldown = 10,
        spriteCandidates = {"sasha_pc_card","SASHA_pc_card","sasha_idle_01"}
    },

    maria = {
        id = "maria",
        displayName = "MARIA",
        className = "SUPPORT",
        damage = 10,
        respect = 4,
        cooldown = 15,
        spriteCandidates = {"maria_pc_card","MARIA_pc_card","maria_idle_01"}
    },

    franco = {
        id = "franco",
        displayName = "FRANCO",
        className = "RANGED",
        damage = 20,
        respect = 4,
        cooldown = 10,
        spriteCandidates = {"Franco_pc_card","franco_pc_card","FRANCO_pc_card","franco_idle_01"}
    },

    jobless = {
        id = "jobless",
        displayName = "LACHU",
        className = "MELEE",
        health = 40,
        damage = 28,
        respect = 2,
        cooldown = 5,
        spriteCandidates = {"Citizen_pc_card","citizen_pc_card","CITIZEN_pc_card","citizen_idle_01"}
    },

    anna = {
        id = "anna",
        displayName = "ANNA",
        className = "SUPPORT",
        health = 50,
        damage = 16,
        damageText = "6+10",
        respect = 4,
        cooldown = 15,
        spriteCandidates = {"anna_pc_card","ANNA_pc_card","anna_idle_01"}
    }
}

function HeroCardTestData.resolveAsset(candidateNames)
    if not asset then
        return nil
    end

    for _, name in ipairs(candidateNames or {}) do
        local ok, result = pcall(function()
            return asset[name]
        end)

        if ok and result then
            return result
        end
    end

    return nil
end

local englishHeroCards = {}

function HeroCardTestData.getHero(id)
    local hero = HeroCardTestData.heroes[id]
    if not hero or not Localization or Localization.currentLanguage ~= "EN"
        or not HeroInfoData or not HeroInfoData.getDisplayName then return hero end

    local displayName = HeroInfoData.getDisplayName(id,"EN")
    if not displayName or displayName == hero.displayName then return hero end

    local localized = englishHeroCards[id]
    if not localized or localized.displayName ~= displayName then
        localized = {}
        for key,value in pairs(hero) do
            localized[key] = value
        end
        localized.displayName = displayName
        englishHeroCards[id] = localized
    end
    return localized
end

function HeroCardTestData.getHeroByIndex(index)
    local order = HeroCardTestData.order
    if #order == 0 then
        return nil
    end

    while index < 1 do
        index = index + #order
    end

    while index > #order do
        index = index - #order
    end

    local id = order[index]
    return HeroCardTestData.getHero(id), index
end

-- Club affiliations; identifiers stay compatible with saved runs.
