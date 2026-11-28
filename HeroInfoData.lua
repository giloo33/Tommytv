-- HeroInfoData.lua | 2026-11-28 17:07
-- Hooligan Numer Jeden by Tomasz Ortyl
-- AWAY DAYS: HOOLIGAN REVENGE
-- Centralna baza danych dla duzego podgladu kart HERO.

HeroInfoData = {}

HeroInfoData.heroes = {
    sebix = {
        name = "HANYS",
        nameEN = "BRICK",
        className = "RANGED",
        background = "range_card_b",
        image = "sebix_pc_card",
        hp = 60,
        attackSpeed = "0.50s",
        traitsPL = {"RZUCA CEGLOWKA", "TRZYMA SIE Z TYLU", "TYLKO DYSTANS"},
        traitsEN = {"BRICK THROWER", "BACKLINE FIGHTER", "RANGED ONLY"},
        storyPL = "Byly zawodnik chorzowskiej ekipy. Wychowany na chorzowskich osiedlach. Mistrz szybkiego i celnego rzutu cegla.",
        storyEN = "Merseyside born and bred. Raised on Liverpool's estates, Brick made his name with a quick, accurate brick throw."
    },

    alberto = {
        name = "ALBERCIK",
        nameEN = "ALFIE",
        className = "MELEE",
        background = "melee_card_p",
        image = "alberto_pc_card",
        hp = 80,
        attackSpeed = "0.60s",
        traitsPL = {"BOKSER", "SZYBKOSC", "KOMBINACJA CIOSOW"},
        traitsEN = {"BOXER", "QUICK HANDS", "PUNCH COMBO"},
        storyPL = "Rodowity warszawiak z Pragi. Warszawa to miasto jego zycia. Tu nauczyl sie poslugiwac rekawicami bokserskimi. Znany w kregach chuliganow. Szybki i zwinny.",
        storyEN = "Newcastle born and bred. A proper Geordie lad, he learned to box on Tyneside. Quick on his feet, quicker with his hands."
    },

    chudy = {
        name = "CHUDY",
        nameEN = "SKINNY",
        className = "MELEE",
        background = "melee_card_p",
        image = "chudy_pc_card",
        hp = 40,
        attackSpeed = "1.43s",
        traitsPL = {"BOKSER", "KROTKI DYSTANS", "SZYBKI RESET"},
        traitsEN = {"BOXER", "CLOSE RANGE", "QUICK RECOVERY"},
        storyPL = "Chudy to krakus z czerwonej strony miasta, z krwi i kosci. Ma za soba przeszlosc w roznych ekipach z osiedla i w klatkach MMA. Szybka kombinacja piesciami to jego specjalnosc.",
        storyEN = "A Manc through and through. Skinny learned his trade in MMA cages and can rattle off a punch combo before you see it coming."
    },

    krakowiak = {
        name = "MACZETA",
        nameEN = "MACHETE",
        className = "BLEED",
        background = "bleed_card_p",
        image = "krakowiak_pc_card",
        hp = 70,
        attackSpeed = "0.60s",
        traitsPL = {"NOZOWNIK", "ZADAJE KRWAWIENIE", "BLOKUJE ETHANA"},
        traitsEN = {"BLADE FIGHTER", "CAUSES BLEEDING", "BLOCKS ETHAN"},
        storyPL = "Wychowany z maczeta w reku, pracuje jako rzeznik. Krakow to jego miasto, a jego barwy sa czerwone. Nie znosi tych w pasach!",
        storyEN = "A Scouser for life. He's a butcher by trade, never backs down, and never forgets a derby defeat."
    },

    sasha = {
        name = "KOZIOL",
        nameEN = "GOAT",
        className = "TANK",
        background = "tank_card_p",
        image = "sasha_pc_card",
        hp = 100,
        attackSpeed = "1.50s",
        traitsPL = {"PALKA", "SILA", "PRZEBIJANIE BLOKAD"},
        traitsEN = {"BASEBALL BAT", "RAW POWER", "BREAKS BLOCKADES"},
        storyPL = "Poznaniak, ktory za swoje miasto zrobi wszystko. Dzieki kombinacji sterydow i \"pyr\" zyskal mase i sile. Jego kij bejsbolowy pomaga w rozwalaniu blokad.",
        storyEN = "West London through and through. Built like a brick wall, he brings a baseball bat for anything that blocks his way."
    },

    wariat = {
        name = "CWANIAK",
        nameEN = "DODGER",
        className = "BLEED",
        background = "bleed_card_p",
        image = "wariat_pc_card",
        hp = 50,
        attackSpeed = "1.00s",
        traitsPL = {"NOZOWNIK", "ZADAJE KRWAWIENIE", "PODWOJNY CIOS"},
        traitsEN = {"BUTTERFLY KNIFE", "CAUSES BLEEDING", "DOUBLE STRIKE"},
        storyPL = "Wroclawianin z dziada pradziada. Wroclaw to dla niego stolica Polski. Nauczyl sie do perfekcji obslugiwac noz motylkowy. Zadaje dwa krwawiace ciosy.",
        storyEN = "West Country through and through. To him, Plymouth is the centre of the universe. His butterfly knife comes out fast and strikes twice."
    },

    szajba = {
        name = "BONIEK",
        nameEN = "BIG BEN",
        className = "TANK",
        background = "tank_card_p",
        image = "szajba_pc_card",
        hp = 120,
        attackSpeed = "1.60s",
        traitsPL = {"CHWYT", "SILA", "WYTRZYMALOSC"},
        traitsEN = {"GRAPPLER", "RAW POWER", "TOUGHNESS"},
        storyPL = "Jego tata tak kochal pilke, ze dal mu na imie Boniek. Lodz jest dla niego czerwona. Na kazda ustawke przychodzi w kasku, zeby lepiej znosic ciosy. Dobry na blokady.",
        storyEN = "North London since he was a kid. His old man raised him on Saturday scraps. He wears a helmet to every one and makes short work of blockades."
    },

    ojciec = {
        name = "BIMBER",
        nameEN = "THE LAD",
        className = "RANGED",
        background = "range_card_b",
        image = "ojciec_pc_card",
        hp = 45,
        attackSpeed = "2.00s",
        traitsPL = {"RZUT BUTELKA", "BLEED", "CIOS BUTELKA"},
        traitsEN = {"BOTTLE THROW", "CAUSES BLEEDING", "BOTTLE STRIKE"},
        storyPL = "Dumny syn Podlasia. Kocha Bialystok, wiec pedzi bimber. Butelki, ktore przy tym gromadzi, wykorzystuje do walki.",
        storyEN = "Norfolk's finest. The Lad makes his own moonshine and saves every empty bottle for the next scrap."
    },

    franco = {
        name = "FRANCO",
        nameEN = "FRANCO",
        className = "RANGED",
        background = "range_card_b",
        image = "Franco_pc_card",
        hp = 60,
        attackSpeed = "2.80s",
        traitsPL = {"PIROTECHNIK", "ZASIEG WYBUCHU", "WALKA WRECZ"},
        traitsEN = {"PYROTECHNICIAN", "BLAST RADIUS", "CLOSE COMBAT"},
        storyPL = "Czarne serce Warszawy. Rodowity warszawiak, kocha swoje miasto od dziecka i zna sie na pirotechnice. Ciezko mu bylo wspolpracowac z ekipa z drugiego brzegu Wisly, ale dla Izziego sie przemogl.",
        storyEN = "Wearside through and through, and he knows his fireworks. Working with a Geordie took some convincing, but Izzy talked him round."
    },

    maria = {
        name = "MARIA",
        nameEN = "MARY",
        className = "SUPPORT",
        background = "support_card_p",
        image = "maria_pc_card",
        hp = 45,
        attackSpeed = "-",
        traitsPL = {"APTECZKA", "WALKA WRECZ", "SUPPORT"},
        traitsEN = {"FIRST AID KIT", "CLOSE COMBAT", "TEAM SUPPORT"},
        storyPL = "Gdanszczanka z charakterem. Studiowala medycyne w Gdansku, wiec jej rola na ustawkach jest opatrywanie rannych chuliganow.",
        storyEN = "A Manc with a medical degree. When the crew comes back battered, she's the one who patches them up."
    },

    anna = {
        name = "ANNA",
        nameEN = "ANNA",
        className = "SUPPORT",
        background = "support_card_p",
        image = "anna_pc_card",
        hp = 50,
        attackSpeed = "7.00s",
        traitsPL = {"WITAMINY", "SUPPORT", "WALKA WRECZ"},
        traitsEN = {"VITAMINS", "TEAM SUPPORT", "CLOSE COMBAT"},
        storyPL = "Anna jest z Krakowa, a jej barwy to bialo-czerwone pasy. Wychowala sie na krakowskich osiedlach. Zna rozne mikstury, ktore pomagaja ekipie w walce.",
        storyEN = "A proper girl from South London. Her homemade tonics keep the crew going when everyone else is running on empty."
    },

    jobless = {
        name = "LACHU",
        nameEN = "SLATS",
        className = "MELEE",
        background = "melee_card_p",
        image = "Citizen_pc_card",
        hp = 40,
        attackSpeed = "1.20s",
        traitsPL = {"SZTACHETA", "SZYBKOSC"},
        traitsEN = {"FENCE SLAT", "QUICK ON HIS FEET"},
        storyPL = "Lachu z Nowego Sacza. Wiernie reprezentuje swoje miasto i zawsze pierwszy pcha sie do walki ze swoja sztacheta w rece.",
        storyEN = "East End born and bred. Slats is always first into a scrap, fence slat in hand."
    }
}

function HeroInfoData.get(id)
    return HeroInfoData.heroes[id]
end

function HeroInfoData.getDisplayName(id,language)
    local info = HeroInfoData.get(id)
    if not info then return nil end
    local lang = language or (Localization and Localization.currentLanguage)
    return (lang == "EN" and info.nameEN) or info.name
end

function HeroInfoData.resolveAsset(name)
    if not asset or not name then
        return nil
    end

    local ok, value = pcall(function()
        return asset[name]
    end)

    if ok then
        return value
    end

    return nil
end

function HeroInfoData.getDamageText(id)
    local hero =
        HeroCardTestData
        and HeroCardTestData.getHero
        and HeroCardTestData.getHero(id)
        or nil

    if hero then
        return hero.damageText or tostring(hero.damage or 0)
    end

    return "-"
end

function HeroInfoData.getRespect(id)
    local hero =
        HeroCardTestData
        and HeroCardTestData.getHero
        and HeroCardTestData.getHero(id)
        or nil

    if hero and hero.respect ~= nil then
        return hero.respect
    end

    local roster =
        HeroRoster
        and HeroRoster.data
        and HeroRoster.data[id]
        or nil

    return roster and roster.baseCost or "-"
end
