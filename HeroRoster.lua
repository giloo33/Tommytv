-- HeroRoster.lua | 2026-11-28 17:18
-- Hooligan Numer Jeden by Tomasz Ortyl
-- HeroRoster.lua
-- Centralna baza 10 HERO dla wyboru skladu i buttonow walki.
-- Hooligans / 2026-08-20
-- FIX: safe living-copies iteration / Codea

HeroRoster = {}

HeroRoster.order = {
    "chudy",
    "sebix",
    "alberto",
    "wariat",
    "krakowiak",
    "ojciec",
    "sasha",
    "maria",
    "szajba",
    "franco",
    "jobless",
    "anna"
}

HeroRoster.data = {
    chudy = {
        id = "chudy",
        name = "CHUDY",
        buttonAssetName = "button_chudy",
        baseCost = 1,
        cooldown = 5.0,
        startUnlocked = true
    },

    sebix = {
        id = "sebix",
        name = "HANYS",
        buttonAssetName = "button_sebix",
        baseCost = 2,
        cooldown = 10.0,
        startUnlocked = true
    },

    alberto = {
        id = "alberto",
        name = "ALBERCIK",
        buttonAssetName = "button_alberto",
        baseCost = 3,
        cooldown = 5.0,
        startUnlocked = false
    },

    wariat = {
        id = "wariat",
        name = "CWANIAK",
        buttonAssetName = "button_wariat",
        baseCost = 2,
        cooldown = 8.0,
        startUnlocked = true
    },

    krakowiak = {
        id = "krakowiak",
        name = "MACZETA",
        buttonAssetName = "button_krakowiak",
        baseCost = 3,
        cooldown = 10.0,
        startUnlocked = false
    },

    ojciec = {
        id = "ojciec",
        name = "BIMBER",
        buttonAssetName = "button_ojciec",
        baseCost = 3,
        cooldown = 10.0,
        startUnlocked = true
    },

    sasha = {
        id = "sasha",
        name = "KOZIOL",
        buttonAssetName = "button_sasha",
        baseCost = 3,
        cooldown = 10.0,
        startUnlocked = true
    },

    maria = {
        id = "maria",
        name = "MARIA",
        buttonAssetName = "button_maria",
        baseCost = 4,
        cooldown = 15.0,
        startUnlocked = true
    },

    szajba = {
        id = "szajba",
        name = "BONIEK",
        buttonAssetName = "button_szajba",
        baseCost = 4,
        cooldown = 15.0,
        startUnlocked = false
    },

    franco = {
        id = "franco",
        name = "FRANCO",
        buttonAssetName = "button_franco",
        baseCost = 4,
        cooldown = 10.0,
        startUnlocked = false
    },

    jobless = {
        id = "jobless",
        name = "LACHU",
        buttonAssetName = "Citizen_pc_card",
        baseCost = 2,
        cooldown = 5.0,
        startUnlocked = true
    },

    anna = {
        id = "anna",
        name = "ANNA",
        buttonAssetName = "anna_idle_01",
        baseCost = 4,
        cooldown = 15.0,
        startUnlocked = false
    }
}

-- Stan odblokowania jest osobny od danych bazowych,
-- zeby kampania mogla go zmieniac bez modyfikowania tabeli HERO.
HeroRoster.unlocked = {}

function HeroRoster.resetUnlocks()
    HeroRoster.unlocked = {}

    for _, id in ipairs(HeroRoster.order) do
        local info = HeroRoster.data[id]
        HeroRoster.unlocked[id] = info and info.startUnlocked == true
    end
end

function HeroRoster.unlock(id)
    if HeroRoster.data[id] then
        HeroRoster.unlocked[id] = true
    end
end

function HeroRoster.lock(id)
    if HeroRoster.data[id] then
        HeroRoster.unlocked[id] = false
    end
end

function HeroRoster.unlockAll()
    for _, id in ipairs(HeroRoster.order) do
        HeroRoster.unlocked[id] = true
    end
end

function HeroRoster.isUnlocked(id)
    return HeroRoster.unlocked[id] == true
end

function HeroRoster.get(id)
    return HeroRoster.data[id]
end

function HeroRoster.getButtonAsset(id)
    local info = HeroRoster.data[id]
    if not info or not asset then
        return nil
    end

    return asset[info.buttonAssetName]
end

function HeroRoster.getLivingCopies(id, heroesList)
    -- ODPORNE NA WYWOŁANIE Z KROPKĄ I DWUKROPKIEM.
    -- Jeśli starszy HeroButton poda zły drugi argument,
    -- nie próbujemy robić ipairs() po funkcji/stringu.
    if id == HeroRoster then
        id = heroesList
        heroesList = _G.heroes
    end

    if type(heroesList) ~= "table" then
        heroesList = _G.heroes
    end

    if type(heroesList) ~= "table" then
        heroesList = {}
    end

    local count = 0

    for _, hero in ipairs(heroesList) do
        if hero
            and not hero.removed
            and not hero.dead
            and hero.summonType == id
        then
            count = count + 1
        end
    end

    return count
end

-- Koszt kolejnej kopii:
-- 1. sztuka = baza
-- 2. sztuka = baza x2
-- 3. sztuka = baza x4
-- 4. sztuka = baza x8
function HeroRoster.getRespectCost(id, heroesList)
    -- Obsługa zarówno HeroRoster.getRespectCost(...),
    -- jak i przypadkowego HeroRoster:getRespectCost(...).
    if id == HeroRoster then
        id = heroesList
        heroesList = _G.heroes
    end

    local info = HeroRoster.data[id]
    if not info then
        return math.huge
    end

    local livingCopies = HeroRoster.getLivingCopies(id, heroesList)
    return info.baseCost * (2 ^ livingCopies)
end

function HeroRoster.getUnlockedList()
    local result = {}

    for _, id in ipairs(HeroRoster.order) do
        if HeroRoster.isUnlocked(id) then
            table.insert(result, id)
        end
    end

    return result
end

HeroRoster.resetUnlocks()

-- Club affiliations; identifiers stay compatible with saved runs.
