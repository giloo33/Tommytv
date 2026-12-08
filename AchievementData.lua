-- AchievementData.lua | 2026-12-08
-- Hooligan Numer Jeden by Tomasz Ortyl
-- ACH TEXTS PL | HERO KLASY MELEE/RANGED MUSZA ZABIC X PRZECIWNIKOW; Boniek: ZABIJ 2000 PRZECIWNIKOW KOZIOLEM; RANGED HERO MUSZA ZADAC LACZNIE 250 000 / 666 666 DAMAGE
-- FILM 13 | finalFilmId = 13 (Bolo defeat finale in FILMIKI, outside the 12-film count)
-- FINAL SCENE | CALA HISTORIA needs BOTH: all 12 story films AND beating the game (requires=game_completed)
-- EN TITLES | UKONCZ GRE -> BEAT THE GAME, SMIETNIKI (TAKTYKA) -> BIN ATTACK (TACTIC) on the EN version
-- EASIER ACHIEVEMENTS | +5 RESPECT 80, +8 RESPECT 40, NEXT HERO X2 80, NEXT HERO X3 40, +100 HP IZZY 75, +2 HERO 70, +3 HERO 33, HP X2 99, NO MERCY 33 kills, BINS 10 101 damage
-- ALBERCIK | hero_alberto: 4000 melee kills (was 10 000)
-- FREE FIGHT | new achievement UKONCZ GRE (reward: FREE FIGHT mode)
-- Centralna definicja achievementow, startowych unlockow i tekstow LOCKED.

AchievementData = {}

-- Bump przy zmianie progow / definicji, zeby nowy katalog
-- byl rozpoznawany jako aktualna wersja.
AchievementData.progressVersion = 8
AchievementData.storyFilmCount = 12
-- FILMIK 13 = final po pokonaniu Bolo. Poza licznikiem 12 filmikow
-- (osiagniecie CALA HISTORIA nadal liczy 12 filmikow fabularnych).
AchievementData.finalFilmId = 13

AchievementData.startUnlockedHeroes = {
    chudy=true,
    jobless=true,
    sebix=true,
    ojciec=true,
    sasha=true,
    maria=true,
    wariat=true
}

AchievementData.startUnlockedCards = {
    free_respect_3=true,
    free_next_hero_zero=true,
    free_quick_street=true,
    free_izzy_hp_50=true,
    free_arena_damage_plus5=true,
    free_arena_damage_plus10=true,
    free_arena_hp_plus10=true,
    free_arena_support_plus5=true,
    free_arena_bleed_plus5=true
}

AchievementData.list = {
    ------------------------------------------------
    -- HERO
    ------------------------------------------------
    {
        id="hero_alberto", category="HERO", rewardType="HERO", rewardId="alberto",
        metric="kills_melee", target=4000,
        PL={"HERO KLASY MELEE MUSZA","ZABIC 4000 PRZECIWNIKOW"},
        EN={"KILL 4000 ENEMIES","WITH MELEE HEROES"}
    },
    {
        id="hero_franco", category="HERO", rewardType="HERO", rewardId="franco",
        metric="kills_ranged", target=5000,
        PL={"HERO KLASY RANGED MUSZA","ZABIC 5000 PRZECIWNIKOW"},
        EN={"KILL 5000 ENEMIES","WITH RANGED HEROES"}
    },
    {
        id="hero_szajba", category="HERO", rewardType="HERO", rewardId="szajba",
        metric="kills_sasha", target=2000,
        PL={"ZABIJ 2000 PRZECIWNIKOW","KOZIOLEM"},
        EN={"KILL 2000 ENEMIES","WITH KOZIOL"}
    },
    {
        id="hero_anna", category="HERO", rewardType="HERO", rewardId="anna",
        metric="hero_play:maria", target=150,
        PL={"PRZYWOLAJ MARIE","150 RAZY PODCZAS WALK"},
        EN={"SUMMON MARIA","150 TIMES IN BATTLES"}
    },
    {
        id="hero_krakowiak", category="HERO", rewardType="HERO", rewardId="krakowiak",
        metric="wariat_bleed_damage", target=3000,
        PL={"ZADAJ CWANIAKIEM","3000 BLEED DAMAGE"},
        EN={"DEAL 3000 BLEED DAMAGE","WITH CWANIAK"}
    },

    ------------------------------------------------
    -- FREE
    ------------------------------------------------
    {
        id="free_respect_5", category="FREE", rewardType="CARD", rewardId="free_respect_5",
        metric="card_play:free_respect_3", target=80,
        PL={"ZAGRAJ 80 RAZY","KARTE +3 RESPECT"},
        EN={"PLAY +3 RESPECT","80 TIMES"}
    },
    {
        id="free_respect_8", category="FREE", rewardType="CARD", rewardId="free_respect_8",
        metric="card_play:free_respect_5", target=40,
        PL={"ZAGRAJ 40 RAZY","KARTE +5 RESPECT"},
        EN={"PLAY +5 RESPECT","40 TIMES"}
    },
    {
        id="free_bin_x1", category="FREE", rewardType="CARD", rewardId="free_bin_x1",
        metric="hero_play:franco", target=50,
        PL={"ZAGRAJ FRANCO","50 RAZY"},
        EN={"PLAY FRANCO","50 TIMES"}
    },
    {
        id="free_bin_x2", category="FREE", rewardType="CARD", rewardId="free_bin_x2",
        metric="hero_play:franco", target=250,
        PL={"ZAGRAJ FRANCO","250 RAZY"},
        EN={"PLAY FRANCO","250 TIMES"}
    },
    {
        id="free_next_hero_x2", category="FREE", rewardType="CARD", rewardId="free_next_hero_x2",
        metric="card_play:free_quick_street", target=80,
        PL={"ZAGRAJ 80 RAZY","+1 HERO"},
        EN={"PLAY +1 HERO","80 TIMES"}
    },
    {
        id="free_next_hero_x3", category="FREE", rewardType="CARD", rewardId="free_next_hero_x3",
        metric="card_play:free_next_hero_x2", target=40,
        PL={"ZAGRAJ 40 RAZY","NEXT HERO X2"},
        EN={"PLAY NEXT HERO X2","40 TIMES"}
    },
    {
        id="free_cooldown_reset", category="FREE", rewardType="CARD", rewardId="free_cooldown_reset",
        metric="respect_spent", target=10000,
        PL={"WYDAJ LACZNIE","10 000 RESPECT"},
        EN={"SPEND A TOTAL OF","10 000 RESPECT"}
    },
    {
        id="free_reset_hero_hp", category="FREE", rewardType="CARD", rewardId="free_reset_hero_hp",
        condition=true,
        PL={"MIEJ JEDNOCZESNIE NA ARENIE","HERO WSZYSTKICH 5 KLAS"},
        EN={"HAVE HEROES FROM ALL 5 CLASSES","ON THE ARENA AT THE SAME TIME"}
    },
    {
        id="free_izzy_hp_100", category="FREE", rewardType="CARD", rewardId="free_izzy_hp_100",
        metric="card_play:free_izzy_hp_50", target=75,
        PL={"ZAGRAJ 75 RAZY","+50 HP IZZY"},
        EN={"PLAY +50 HP IZZY","75 TIMES"}
    },
    {
        id="free_plus_hero_2", category="FREE", rewardType="CARD", rewardId="free_plus_hero_2",
        statusTitle="+2 HERO", rewardLabel={PL="KARTA - +2 LOSOWE HERO",EN="CARD - +2 RANDOM HEROES"},
        metric="card_play:free_quick_street", target=70,
        PL={"ZAGRAJ 70 RAZY","+1 HERO"},
        EN={"PLAY +1 HERO","70 TIMES"}
    },
    {
        id="free_plus_hero_3", category="FREE", rewardType="CARD", rewardId="free_plus_hero_3",
        statusTitle="+3 HERO", rewardLabel={PL="KARTA - +3 LOSOWE HERO",EN="CARD - +3 RANDOM HEROES"},
        metric="card_play:free_plus_hero_2", target=33,
        PL={"ZAGRAJ 33 RAZY","+2 HERO"},
        EN={"PLAY +2 HERO","33 TIMES"}
    },

    ------------------------------------------------
    -- GOLD
    ------------------------------------------------
    {
        id="gold_damage_x15", category="GOLD", rewardType="CARD", rewardId="free_arena_damage_x15",
        metric="total_damage", target=1000000,
        PL={"ZADAJ LACZNIE","1 000 000 DAMAGE"},
        EN={"DEAL A TOTAL OF","1 000 000 DAMAGE"}
    },
    {
        id="gold_damage_x2", category="GOLD", rewardType="CARD", rewardId="free_arena_damage_x2",
        metric="total_damage", target=2000000,
        PL={"ZADAJ LACZNIE","2 000 000 DAMAGE"},
        EN={"DEAL A TOTAL OF","2 000 000 DAMAGE"}
    },
    {
        id="gold_hp_x15", category="GOLD", rewardType="CARD", rewardId="free_arena_hp_x15",
        metric="hero_damage_taken", target=500000,
        PL={"HERO MUSZA PRZYJAC LACZNIE","500 000 DAMAGE"},
        EN={"HEROES MUST TAKE A TOTAL OF","500 000 DAMAGE"}
    },
    {
        id="gold_hp_x2", category="GOLD", rewardType="CARD", rewardId="free_arena_hp_x2",
        metric="izzy_hp_upgrade_plays", target=99,
        PL={"ZAGRAJ 99 RAZY","ULEPSZENIE HP IZZY"},
        EN={"PLAY IZZY HP UPGRADES","99 TIMES"}
    },
    {
        id="gold_attack_speed_x125", category="GOLD", rewardType="CARD", rewardId="free_arena_attack_speed_x125",
        metric="ranged_damage", target=250000,
        PL={"RANGED HERO MUSZA ZADAC","LACZNIE 250 000 DAMAGE"},
        EN={"DEAL 250 000 DAMAGE","WITH RANGED HEROES"}
    },
    {
        id="gold_support_x15", category="GOLD", rewardType="CARD", rewardId="free_arena_support_x15",
        metric="maria_healing", target=100000,
        PL={"ULECZ MARIA LACZNIE","100 000 HP"},
        EN={"HEAL A TOTAL OF 100 000 HP","WITH MARIA"}
    },
    {
        id="gold_overkill_all", category="GOLD", rewardType="CARD", rewardId="free_arena_overkill_all",
        condition=true,
        PL={"W JEDNYM RUNIE ROZWIN DO KONCA","SCIEZKE DAMAGE JEDNEJ KLASY"},
        EN={"IN ONE RUN COMPLETE","ONE CLASS DAMAGE PATH"}
    },

    ------------------------------------------------
    -- TACTICAL
    ------------------------------------------------
    {
        id="tactic_spartan", category="TACTIC", rewardType="CARD", rewardId="tactical_spartan",
        condition=true,
        PL={"UKONCZ ARENE UZYWAJAC TYLKO","MELEE, SUPPORT I RANGED"},
        EN={"COMPLETE AN ARENA USING ONLY","MELEE, SUPPORT AND RANGED"}
    },
    {
        id="tactic_wall", category="TACTIC", rewardType="CARD", rewardId="tactical_wall",
        condition=true,
        PL={"UKONCZ ARENE UZYWAJAC TYLKO","TANK, SUPPORT I RANGED"},
        EN={"COMPLETE AN ARENA USING ONLY","TANK, SUPPORT AND RANGED"}
    },
    {
        id="tactic_artillery", category="TACTIC", rewardType="CARD", rewardId="tactical_artillery",
        condition=true, minimumAlive=4,
        PL={"UKONCZ ARENE MAJAC JEDNOCZESNIE","4 FRANCO NA ARENIE"},
        EN={"COMPLETE AN ARENA WITH","4 FRANCO ALIVE AT ONCE"}
    },
    {
        id="tactic_bloody_street", category="TACTIC", rewardType="CARD", rewardId="tactical_bloody_street",
        condition=true,
        PL={"UKONCZ ARENE UZYWAJAC TYLKO","BLEED, SUPPORT I RANGED"},
        EN={"COMPLETE AN ARENA USING ONLY","BLEED, SUPPORT AND RANGED"}
    },
    {
        id="tactic_everyone_out", category="TACTIC", rewardType="CARD", rewardId="tactical_everyone_out",
        condition=true,
        PL={"UKONCZ ARENE MAJAC JEDNOCZESNIE","WSZYSTKICH 12 ROZNYCH HERO"},
        EN={"COMPLETE AN ARENA WITH","ALL 12 UNIQUE HEROES ALIVE"}
    },
    {
        id="tactic_stun", category="TACTIC", rewardType="CARD", rewardId="tactical_stun",
        metric="enemies_stunned", target=250,
        PL={"OGLUSZ LACZNIE","250 PRZECIWNIKOW"},
        EN={"STUN A TOTAL OF","250 ENEMIES"}
    },
    {
        id="tactic_bombardment", category="TACTIC", rewardType="CARD", rewardId="tactical_bombardment",
        metric="ranged_damage", target=666666,
        PL={"RANGED HERO MUSZA ZADAC","LACZNIE 666 666 DAMAGE"},
        EN={"DEAL A TOTAL OF 666 666 DAMAGE","WITH RANGED HEROES"}
    },
    {
        id="tactic_army", category="TACTIC", rewardType="CARD", rewardId="tactical_army",
        condition=true,
        PL={"ZAGRAJ WSZYSTKIE KARTY HERO Z TALII I REKI","WSZYSCY HERO Z TALII MUSZA BYC ZYWI"},
        EN={"PLAY EVERY HERO CARD FROM YOUR DECK AND HAND","WITH ALL DECK HEROES ALIVE AT ONCE"}
    },
    {
        id="tactic_no_mercy", category="TACTIC", rewardType="CARD", rewardId="tactical_no_mercy",
        condition=true,
        noMercyKills=33,
        PL={"ZABIJ 33 PRZECIWNIKOW W JEDNEJ ARENIE","BEZ SMIERCI ZADNEGO HERO"},
        EN={"KILL 33 ENEMIES IN ONE ARENA","WITHOUT ANY HERO DYING"}
    },
    {
        id="tactic_bin_attack", category="TACTIC", rewardType="CARD", rewardId="tactical_bin_attack",
        statusTitle={PL="SMIETNIKI (TAKTYKA)",EN="BIN ATTACK (TACTIC)"},
        rewardLabel={PL="KARTA - SMIETNIK X2 OD RAZU + 3 KARTY SMIETNIK X2 DO PULI",
            EN="CARD - 2 BINS NOW + 3 BIN X2 CARDS TO THE DRAW POOL"},
        metric="bin_damage", target=10101,
        PL={"ZADAJ SMIETNIKAMI LACZNIE","10 101 DAMAGE"},
        EN={"DEAL A TOTAL OF 10 101 DAMAGE","WITH BINS"}
    },
    {
        id="story_all_films", category="FILMIKI", rewardType="FILM", rewardId="story_bonus",
        metric="story_films_unlocked", target=AchievementData.storyFilmCount,
        -- Scena finalowa opowiada o zakonczeniu: wymaga tez ukonczenia gry.
        requires="game_completed",
        title={PL="CALA HISTORIA", EN="THE WHOLE STORY"},
        rewardLabel={PL="SCENA SPECJALNA", EN="BONUS SCENE"},
        PL={"UKONCZ GRE + ODKRYJ","WSZYSTKIE 12 FILMIKOW FABULARNYCH"},
        EN={"BEAT THE GAME +","UNLOCK ALL 12 STORY FILMS"}
    },
    {
        id="game_completed", category="FINAL", rewardType="MODE", rewardId="free_fight",
        metric="game_completed", target=1,
        title={PL="UKONCZ GRE", EN="BEAT THE GAME"},
        statusTitle={PL="UKONCZ GRE",EN="BEAT THE GAME"},
        rewardLabel={PL="TRYB WOLNA ARENA", EN="FREE FIGHT MODE"},
        PL={"POKONAJ BOLO W FINALE","I UKONCZ GRE"},
        EN={"DEFEAT BOLO IN THE FINALE","AND BEAT THE GAME"}
    }
}

AchievementData.byId = {}
AchievementData.byHeroReward = {}
AchievementData.byCardReward = {}
AchievementData.byMetric = {}

for _,def in ipairs(AchievementData.list) do
    AchievementData.byId[def.id] = def

    if def.rewardType == "HERO" then
        AchievementData.byHeroReward[def.rewardId] = def.id
    elseif def.rewardType == "CARD" then
        AchievementData.byCardReward[def.rewardId] = def.id
    end

    if def.metric then
        AchievementData.byMetric[def.metric] = AchievementData.byMetric[def.metric] or {}
        table.insert(AchievementData.byMetric[def.metric],def.id)
    end
end

function AchievementData.get(id)
    return AchievementData.byId[id]
end

function AchievementData.getAchievementForHero(heroId)
    return AchievementData.byHeroReward[heroId]
end

function AchievementData.getAchievementForCard(cardId)
    return AchievementData.byCardReward[cardId]
end
