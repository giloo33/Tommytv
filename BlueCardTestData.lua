-- BlueCardTestData.lua | 2026-12-01
-- Hooligan Numer Jeden by Tomasz Ortyl
-- FREE FIGHT | BUILD pool by stage: tier I, when exhausted +II, then +III
-- OVERKILL + IZZY FREE V1 | class 50%, ALL 100%, +50/+100 HP IZZY
-- AWAY DAYS: HOOLIGAN REVENGE

BlueCardTestData = {}

BlueCardTestData.order = {
    "ranged_build_damage_x125",
    "ranged_build_hp_x125",
    "ranged_build_speed_x110",
    "ranged_build_damage_x150",
    "ranged_build_hp_x150",
    "ranged_build_speed_x120",
    "ranged_build_respect_minus1",
    "ranged_build_overkill_on",
    "ranged_build_damage_x200",
    "ranged_build_hp_x200",
    "ranged_build_speed_x125",
    "melee_build_damage_x125",
    "melee_build_hp_x125",
    "melee_build_speed_x110",
    "melee_build_damage_x150",
    "melee_build_hp_x150",
    "melee_build_speed_x120",
    "melee_build_respect_minus1",
    "melee_build_overkill_on",
    "melee_build_damage_x200",
    "melee_build_hp_x200",
    "melee_build_speed_x125",
    "tank_build_damage_x125",
    "tank_build_hp_x125",
    "tank_build_speed_x110",
    "tank_build_damage_x150",
    "tank_build_hp_x150",
    "tank_build_speed_x120",
    "tank_build_respect_minus1",
    "tank_build_overkill_on",
    "tank_build_damage_x200",
    "tank_build_hp_x200",
    "tank_build_speed_x125",
    "bleed_build_bleed_x125",
    "bleed_build_hp_x125",
    "bleed_build_speed_x110",
    "bleed_build_bleed_x150",
    "bleed_build_hp_x150",
    "bleed_build_speed_x120",
    "bleed_build_respect_minus1",
    "bleed_build_overkill_on",
    "bleed_build_bleed_x200",
    "bleed_build_hp_x200",
    "bleed_build_speed_x125",
    "support_build_effect_x125",
    "support_build_hp_x125",
    "support_build_speed_x110",
    "support_build_effect_x150",
    "support_build_hp_x150",
    "support_build_speed_x120",
    "support_build_respect_minus1",
    "support_build_effect_x200",
    "support_build_hp_x200",
    "support_build_speed_x125",
}
BlueCardTestData.cards = {}

------------------------------------------------
-- NEW BUILD CARD CATALOG v2 | ALL 5 CLASSES
-- 50 kart wizualnych BUILD: 10 na klase.
-- Na tym etapie katalog/galeria. Mechaniki pozostalych klas
-- beda podpinane po odcieciu starego systemu kart.
------------------------------------------------
local allBuildCards = {
    ranged_build_damage_x125 = {
        cardFamily="BUILD", buildClass="RANGED", permanent=true, actionDeckCopies=1,
        buildStat="damageMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="DAMAGE",target="RANGED"},
        PL={lines={"X1.25","DAMAGE","RANGED"}}, EN={lines={"X1.25","DAMAGE","RANGED"}}
    },
    ranged_build_hp_x125 = {
        cardFamily="BUILD", buildClass="RANGED", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="HP",target="RANGED"},
        PL={lines={"X1.25","HP","RANGED"}}, EN={lines={"X1.25","HP","RANGED"}}
    },
    ranged_build_speed_x110 = {
        cardFamily="BUILD", buildClass="RANGED", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.10,
        simpleLayout={value="X1.10",effect="ATTACK SPEED",target="RANGED"},
        PL={lines={"X1.10","ATTACK SPEED","RANGED"}}, EN={lines={"X1.10","ATTACK SPEED","RANGED"}}
    },
    ranged_build_damage_x150 = {
        cardFamily="BUILD", buildClass="RANGED", permanent=true, actionDeckCopies=1,
        buildStat="damageMultiplier", buildValue=1.50,
        simpleLayout={value="X1.5",effect="DAMAGE",target="RANGED"},
        PL={lines={"X1.5","DAMAGE","RANGED"}}, EN={lines={"X1.5","DAMAGE","RANGED"}}
    },
    ranged_build_hp_x150 = {
        cardFamily="BUILD", buildClass="RANGED", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=1.50,
        simpleLayout={value="X1.5",effect="HP",target="RANGED"},
        PL={lines={"X1.5","HP","RANGED"}}, EN={lines={"X1.5","HP","RANGED"}}
    },
    ranged_build_speed_x120 = {
        cardFamily="BUILD", buildClass="RANGED", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.20,
        simpleLayout={value="X1.20",effect="ATTACK SPEED",target="RANGED"},
        PL={lines={"X1.20","ATTACK SPEED","RANGED"}}, EN={lines={"X1.20","ATTACK SPEED","RANGED"}}
    },
    ranged_build_respect_minus1 = {
        cardFamily="BUILD", buildClass="RANGED", permanent=true, actionDeckCopies=1,
        buildStat="respectCostReduction", buildValue=1,
        simpleLayout={value="-1",effect="RESPECT",target="RANGED"},
        PL={lines={"-1","RESPECT","RANGED"}}, EN={lines={"-1","RESPECT","RANGED"}}
    },
    ranged_build_damage_x200 = {
        cardFamily="BUILD", buildClass="RANGED", permanent=true, actionDeckCopies=1,
        buildStat="damageMultiplier", buildValue=2.00,
        simpleLayout={value="X2",effect="DAMAGE",target="RANGED"},
        PL={lines={"X2","DAMAGE","RANGED"}}, EN={lines={"X2","DAMAGE","RANGED"}}
    },
    ranged_build_hp_x200 = {
        cardFamily="BUILD", buildClass="RANGED", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=2.00,
        simpleLayout={value="X2",effect="HP",target="RANGED"},
        PL={lines={"X2","HP","RANGED"}}, EN={lines={"X2","HP","RANGED"}}
    },
    ranged_build_speed_x125 = {
        cardFamily="BUILD", buildClass="RANGED", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="ATTACK SPEED",target="RANGED"},
        PL={lines={"X1.25","ATTACK SPEED","RANGED"}}, EN={lines={"X1.25","ATTACK SPEED","RANGED"}}
    },
    melee_build_damage_x125 = {
        cardFamily="BUILD", buildClass="MELEE", permanent=true, actionDeckCopies=1,
        buildStat="damageMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="DAMAGE",target="MELEE"},
        PL={lines={"X1.25","DAMAGE","MELEE"}}, EN={lines={"X1.25","DAMAGE","MELEE"}}
    },
    melee_build_hp_x125 = {
        cardFamily="BUILD", buildClass="MELEE", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="HP",target="MELEE"},
        PL={lines={"X1.25","HP","MELEE"}}, EN={lines={"X1.25","HP","MELEE"}}
    },
    melee_build_speed_x110 = {
        cardFamily="BUILD", buildClass="MELEE", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.10,
        simpleLayout={value="X1.10",effect="ATTACK SPEED",target="MELEE"},
        PL={lines={"X1.10","ATTACK SPEED","MELEE"}}, EN={lines={"X1.10","ATTACK SPEED","MELEE"}}
    },
    melee_build_damage_x150 = {
        cardFamily="BUILD", buildClass="MELEE", permanent=true, actionDeckCopies=1,
        buildStat="damageMultiplier", buildValue=1.50,
        simpleLayout={value="X1.5",effect="DAMAGE",target="MELEE"},
        PL={lines={"X1.5","DAMAGE","MELEE"}}, EN={lines={"X1.5","DAMAGE","MELEE"}}
    },
    melee_build_hp_x150 = {
        cardFamily="BUILD", buildClass="MELEE", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=1.50,
        simpleLayout={value="X1.5",effect="HP",target="MELEE"},
        PL={lines={"X1.5","HP","MELEE"}}, EN={lines={"X1.5","HP","MELEE"}}
    },
    melee_build_speed_x120 = {
        cardFamily="BUILD", buildClass="MELEE", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.20,
        simpleLayout={value="X1.20",effect="ATTACK SPEED",target="MELEE"},
        PL={lines={"X1.20","ATTACK SPEED","MELEE"}}, EN={lines={"X1.20","ATTACK SPEED","MELEE"}}
    },
    melee_build_respect_minus1 = {
        cardFamily="BUILD", buildClass="MELEE", permanent=true, actionDeckCopies=1,
        buildStat="respectCostReduction", buildValue=1,
        simpleLayout={value="-1",effect="RESPECT",target="MELEE"},
        PL={lines={"-1","RESPECT","MELEE"}}, EN={lines={"-1","RESPECT","MELEE"}}
    },
    melee_build_damage_x200 = {
        cardFamily="BUILD", buildClass="MELEE", permanent=true, actionDeckCopies=1,
        buildStat="damageMultiplier", buildValue=2.00,
        simpleLayout={value="X2",effect="DAMAGE",target="MELEE"},
        PL={lines={"X2","DAMAGE","MELEE"}}, EN={lines={"X2","DAMAGE","MELEE"}}
    },
    melee_build_hp_x200 = {
        cardFamily="BUILD", buildClass="MELEE", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=2.00,
        simpleLayout={value="X2",effect="HP",target="MELEE"},
        PL={lines={"X2","HP","MELEE"}}, EN={lines={"X2","HP","MELEE"}}
    },
    melee_build_speed_x125 = {
        cardFamily="BUILD", buildClass="MELEE", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="ATTACK SPEED",target="MELEE"},
        PL={lines={"X1.25","ATTACK SPEED","MELEE"}}, EN={lines={"X1.25","ATTACK SPEED","MELEE"}}
    },
    tank_build_damage_x125 = {
        cardFamily="BUILD", buildClass="TANK", permanent=true, actionDeckCopies=1,
        buildStat="damageMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="DAMAGE",target="TANK"},
        PL={lines={"X1.25","DAMAGE","TANK"}}, EN={lines={"X1.25","DAMAGE","TANK"}}
    },
    tank_build_hp_x125 = {
        cardFamily="BUILD", buildClass="TANK", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="HP",target="TANK"},
        PL={lines={"X1.25","HP","TANK"}}, EN={lines={"X1.25","HP","TANK"}}
    },
    tank_build_speed_x110 = {
        cardFamily="BUILD", buildClass="TANK", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.10,
        simpleLayout={value="X1.10",effect="ATTACK SPEED",target="TANK"},
        PL={lines={"X1.10","ATTACK SPEED","TANK"}}, EN={lines={"X1.10","ATTACK SPEED","TANK"}}
    },
    tank_build_damage_x150 = {
        cardFamily="BUILD", buildClass="TANK", permanent=true, actionDeckCopies=1,
        buildStat="damageMultiplier", buildValue=1.50,
        simpleLayout={value="X1.5",effect="DAMAGE",target="TANK"},
        PL={lines={"X1.5","DAMAGE","TANK"}}, EN={lines={"X1.5","DAMAGE","TANK"}}
    },
    tank_build_hp_x150 = {
        cardFamily="BUILD", buildClass="TANK", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=1.50,
        simpleLayout={value="X1.5",effect="HP",target="TANK"},
        PL={lines={"X1.5","HP","TANK"}}, EN={lines={"X1.5","HP","TANK"}}
    },
    tank_build_speed_x120 = {
        cardFamily="BUILD", buildClass="TANK", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.20,
        simpleLayout={value="X1.20",effect="ATTACK SPEED",target="TANK"},
        PL={lines={"X1.20","ATTACK SPEED","TANK"}}, EN={lines={"X1.20","ATTACK SPEED","TANK"}}
    },
    tank_build_respect_minus1 = {
        cardFamily="BUILD", buildClass="TANK", permanent=true, actionDeckCopies=1,
        buildStat="respectCostReduction", buildValue=1,
        simpleLayout={value="-1",effect="RESPECT",target="TANK"},
        PL={lines={"-1","RESPECT","TANK"}}, EN={lines={"-1","RESPECT","TANK"}}
    },
    tank_build_damage_x200 = {
        cardFamily="BUILD", buildClass="TANK", permanent=true, actionDeckCopies=1,
        buildStat="damageMultiplier", buildValue=2.00,
        simpleLayout={value="X2",effect="DAMAGE",target="TANK"},
        PL={lines={"X2","DAMAGE","TANK"}}, EN={lines={"X2","DAMAGE","TANK"}}
    },
    tank_build_hp_x200 = {
        cardFamily="BUILD", buildClass="TANK", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=2.00,
        simpleLayout={value="X2",effect="HP",target="TANK"},
        PL={lines={"X2","HP","TANK"}}, EN={lines={"X2","HP","TANK"}}
    },
    tank_build_speed_x125 = {
        cardFamily="BUILD", buildClass="TANK", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="ATTACK SPEED",target="TANK"},
        PL={lines={"X1.25","ATTACK SPEED","TANK"}}, EN={lines={"X1.25","ATTACK SPEED","TANK"}}
    },
    bleed_build_bleed_x125 = {
        cardFamily="BUILD", buildClass="BLEED", permanent=true, actionDeckCopies=1,
        buildStat="bleedDamageMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="BLEED DAMAGE",target="BLEED"},
        PL={lines={"X1.25","BLEED DAMAGE","BLEED"}}, EN={lines={"X1.25","BLEED DAMAGE","BLEED"}}
    },
    bleed_build_hp_x125 = {
        cardFamily="BUILD", buildClass="BLEED", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="HP",target="BLEED"},
        PL={lines={"X1.25","HP","BLEED"}}, EN={lines={"X1.25","HP","BLEED"}}
    },
    bleed_build_speed_x110 = {
        cardFamily="BUILD", buildClass="BLEED", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.10,
        simpleLayout={value="X1.10",effect="ATTACK SPEED",target="BLEED"},
        PL={lines={"X1.10","ATTACK SPEED","BLEED"}}, EN={lines={"X1.10","ATTACK SPEED","BLEED"}}
    },
    bleed_build_bleed_x150 = {
        cardFamily="BUILD", buildClass="BLEED", permanent=true, actionDeckCopies=1,
        buildStat="bleedDamageMultiplier", buildValue=1.50,
        simpleLayout={value="X1.5",effect="BLEED DAMAGE",target="BLEED"},
        PL={lines={"X1.5","BLEED DAMAGE","BLEED"}}, EN={lines={"X1.5","BLEED DAMAGE","BLEED"}}
    },
    bleed_build_hp_x150 = {
        cardFamily="BUILD", buildClass="BLEED", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=1.50,
        simpleLayout={value="X1.5",effect="HP",target="BLEED"},
        PL={lines={"X1.5","HP","BLEED"}}, EN={lines={"X1.5","HP","BLEED"}}
    },
    bleed_build_speed_x120 = {
        cardFamily="BUILD", buildClass="BLEED", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.20,
        simpleLayout={value="X1.20",effect="ATTACK SPEED",target="BLEED"},
        PL={lines={"X1.20","ATTACK SPEED","BLEED"}}, EN={lines={"X1.20","ATTACK SPEED","BLEED"}}
    },
    bleed_build_respect_minus1 = {
        cardFamily="BUILD", buildClass="BLEED", permanent=true, actionDeckCopies=1,
        buildStat="respectCostReduction", buildValue=1,
        simpleLayout={value="-1",effect="RESPECT",target="BLEED"},
        PL={lines={"-1","RESPECT","BLEED"}}, EN={lines={"-1","RESPECT","BLEED"}}
    },
    bleed_build_bleed_x200 = {
        cardFamily="BUILD", buildClass="BLEED", permanent=true, actionDeckCopies=1,
        buildStat="bleedDamageMultiplier", buildValue=2.00,
        simpleLayout={value="X2",effect="BLEED DAMAGE",target="BLEED"},
        PL={lines={"X2","BLEED DAMAGE","BLEED"}}, EN={lines={"X2","BLEED DAMAGE","BLEED"}}
    },
    bleed_build_hp_x200 = {
        cardFamily="BUILD", buildClass="BLEED", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=2.00,
        simpleLayout={value="X2",effect="HP",target="BLEED"},
        PL={lines={"X2","HP","BLEED"}}, EN={lines={"X2","HP","BLEED"}}
    },
    bleed_build_speed_x125 = {
        cardFamily="BUILD", buildClass="BLEED", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="ATTACK SPEED",target="BLEED"},
        PL={lines={"X1.25","ATTACK SPEED","BLEED"}}, EN={lines={"X1.25","ATTACK SPEED","BLEED"}}
    },
    support_build_effect_x125 = {
        cardFamily="BUILD", buildClass="SUPPORT", permanent=true, actionDeckCopies=1,
        buildStat="supportEffectMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="EFFECT",target="SUPPORT"},
        PL={lines={"X1.25","EFFECT","SUPPORT"}}, EN={lines={"X1.25","EFFECT","SUPPORT"}}
    },
    support_build_hp_x125 = {
        cardFamily="BUILD", buildClass="SUPPORT", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="HP",target="SUPPORT"},
        PL={lines={"X1.25","HP","SUPPORT"}}, EN={lines={"X1.25","HP","SUPPORT"}}
    },
    support_build_speed_x110 = {
        cardFamily="BUILD", buildClass="SUPPORT", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.10,
        simpleLayout={value="X1.10",effect="ATTACK SPEED",target="SUPPORT"},
        PL={lines={"X1.10","ATTACK SPEED","SUPPORT"}}, EN={lines={"X1.10","ATTACK SPEED","SUPPORT"}}
    },
    support_build_effect_x150 = {
        cardFamily="BUILD", buildClass="SUPPORT", permanent=true, actionDeckCopies=1,
        buildStat="supportEffectMultiplier", buildValue=1.50,
        simpleLayout={value="X1.5",effect="EFFECT",target="SUPPORT"},
        PL={lines={"X1.5","EFFECT","SUPPORT"}}, EN={lines={"X1.5","EFFECT","SUPPORT"}}
    },
    support_build_hp_x150 = {
        cardFamily="BUILD", buildClass="SUPPORT", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=1.50,
        simpleLayout={value="X1.5",effect="HP",target="SUPPORT"},
        PL={lines={"X1.5","HP","SUPPORT"}}, EN={lines={"X1.5","HP","SUPPORT"}}
    },
    support_build_speed_x120 = {
        cardFamily="BUILD", buildClass="SUPPORT", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.20,
        simpleLayout={value="X1.20",effect="ATTACK SPEED",target="SUPPORT"},
        PL={lines={"X1.20","ATTACK SPEED","SUPPORT"}}, EN={lines={"X1.20","ATTACK SPEED","SUPPORT"}}
    },
    support_build_respect_minus1 = {
        cardFamily="BUILD", buildClass="SUPPORT", permanent=true, actionDeckCopies=1,
        buildStat="respectCostReduction", buildValue=1,
        simpleLayout={value="-1",effect="RESPECT",target="SUPPORT"},
        PL={lines={"-1","RESPECT","SUPPORT"}}, EN={lines={"-1","RESPECT","SUPPORT"}}
    },
    support_build_effect_x200 = {
        cardFamily="BUILD", buildClass="SUPPORT", permanent=true, actionDeckCopies=1,
        buildStat="supportEffectMultiplier", buildValue=2.00,
        simpleLayout={value="X2",effect="EFFECT",target="SUPPORT"},
        PL={lines={"X2","EFFECT","SUPPORT"}}, EN={lines={"X2","EFFECT","SUPPORT"}}
    },
    support_build_hp_x200 = {
        cardFamily="BUILD", buildClass="SUPPORT", permanent=true, actionDeckCopies=1,
        buildStat="hpMultiplier", buildValue=2.00,
        simpleLayout={value="X2",effect="HP",target="SUPPORT"},
        PL={lines={"X2","HP","SUPPORT"}}, EN={lines={"X2","HP","SUPPORT"}}
    },
    support_build_speed_x125 = {
        cardFamily="BUILD", buildClass="SUPPORT", permanent=true, actionDeckCopies=1,
        buildStat="attackSpeedMultiplier", buildValue=1.25,
        simpleLayout={value="X1.25",effect="ATTACK SPEED",target="SUPPORT"},
        PL={lines={"X1.25","ATTACK SPEED","SUPPORT"}}, EN={lines={"X1.25","ATTACK SPEED","SUPPORT"}}
    },

    -- OVERKILL: 4 klasowe BUILD-y od etapu rozwoju Tier II.
    -- Na razie katalog + wyglad; mechanika rozlewania DMG bedzie podpieta osobno.
    ranged_build_overkill_on = {
        cardFamily="BUILD", buildClass="RANGED", permanent=true, actionDeckCopies=1, tier=3,
        buildStat="overkillEnabled", buildValue=true,
        simpleLayout={value="",effect="RYKOSZET",target="RANGED"},
        PL={lines={"RYKOSZET","RANGED"}}, EN={lines={"OVERKILL","ON","RANGED"}}
    },
    melee_build_overkill_on = {
        cardFamily="BUILD", buildClass="MELEE", permanent=true, actionDeckCopies=1, tier=3,
        buildStat="overkillEnabled", buildValue=true,
        simpleLayout={value="",effect="RYKOSZET",target="MELEE"},
        PL={lines={"RYKOSZET","MELEE"}}, EN={lines={"OVERKILL","ON","MELEE"}}
    },
    tank_build_overkill_on = {
        cardFamily="BUILD", buildClass="TANK", permanent=true, actionDeckCopies=1, tier=3,
        buildStat="overkillEnabled", buildValue=true,
        simpleLayout={value="",effect="RYKOSZET",target="TANK"},
        PL={lines={"RYKOSZET","TANK"}}, EN={lines={"OVERKILL","ON","TANK"}}
    },
    bleed_build_overkill_on = {
        cardFamily="BUILD", buildClass="BLEED", permanent=true, actionDeckCopies=1, tier=3,
        buildStat="overkillEnabled", buildValue=true,
        simpleLayout={value="",effect="RYKOSZET",target="BLEED"},
        PL={lines={"RYKOSZET","BLEED"}}, EN={lines={"OVERKILL","ON","BLEED"}}
    }
}
for id,def in pairs(allBuildCards) do
    -- Tier wizualny dla wszystkich 50 BUILD, nie tylko aktywnej testowej puli RANGED.
    if string.find(id,"_x125$") or string.find(id,"_x110$") then
        def.tier = 1
    elseif string.find(id,"_x150$") or string.find(id,"_x120$") or string.find(id,"respect_minus1$") then
        def.tier = 2
    elseif string.find(id,"_x200$") then
        def.tier = 3
    end
    BlueCardTestData.cards[id] = def
end

-- Pelny katalog do przegladu kart, niezalezny od aktualnej puli walki.
BlueCardTestData.buildGalleryIds = {
    "ranged_build_damage_x125",
    "ranged_build_hp_x125",
    "ranged_build_speed_x110",
    "ranged_build_damage_x150",
    "ranged_build_hp_x150",
    "ranged_build_speed_x120",
    "ranged_build_respect_minus1",
    "ranged_build_overkill_on",
    "ranged_build_damage_x200",
    "ranged_build_hp_x200",
    "ranged_build_speed_x125",
    "melee_build_damage_x125",
    "melee_build_hp_x125",
    "melee_build_speed_x110",
    "melee_build_damage_x150",
    "melee_build_hp_x150",
    "melee_build_speed_x120",
    "melee_build_respect_minus1",
    "melee_build_overkill_on",
    "melee_build_damage_x200",
    "melee_build_hp_x200",
    "melee_build_speed_x125",
    "tank_build_damage_x125",
    "tank_build_hp_x125",
    "tank_build_speed_x110",
    "tank_build_damage_x150",
    "tank_build_hp_x150",
    "tank_build_speed_x120",
    "tank_build_respect_minus1",
    "tank_build_overkill_on",
    "tank_build_damage_x200",
    "tank_build_hp_x200",
    "tank_build_speed_x125",
    "bleed_build_bleed_x125",
    "bleed_build_hp_x125",
    "bleed_build_speed_x110",
    "bleed_build_bleed_x150",
    "bleed_build_hp_x150",
    "bleed_build_speed_x120",
    "bleed_build_respect_minus1",
    "bleed_build_overkill_on",
    "bleed_build_bleed_x200",
    "bleed_build_hp_x200",
    "bleed_build_speed_x125",
    "support_build_effect_x125",
    "support_build_hp_x125",
    "support_build_speed_x110",
    "support_build_effect_x150",
    "support_build_hp_x150",
    "support_build_speed_x120",
    "support_build_respect_minus1",
    "support_build_effect_x200",
    "support_build_hp_x200",
    "support_build_speed_x125",
 }

-- AKTYWNA PULA TESTOWA TIER I: wszystkie 5 klas, po 3 BUILD.
-- 15 fizycznych kart, kazda tylko raz na cala plansze.
BlueCardTestData.tier1Ids = {
    "ranged_build_damage_x125",
    "ranged_build_hp_x125",
    "ranged_build_speed_x110",

    "melee_build_damage_x125",
    "melee_build_hp_x125",
    "melee_build_speed_x110",

    "tank_build_damage_x125",
    "tank_build_hp_x125",
    "tank_build_speed_x110",

    "bleed_build_bleed_x125",
    "bleed_build_hp_x125",
    "bleed_build_speed_x110",

    "support_build_effect_x125",
    "support_build_hp_x125",
    "support_build_speed_x110"
}

BlueCardTestData.tier2Ids = {
    "ranged_build_damage_x150",
    "ranged_build_hp_x150",
    "ranged_build_speed_x120",
    "ranged_build_respect_minus1",

    "melee_build_damage_x150",
    "melee_build_hp_x150",
    "melee_build_speed_x120",
    "melee_build_respect_minus1",

    "tank_build_damage_x150",
    "tank_build_hp_x150",
    "tank_build_speed_x120",
    "tank_build_respect_minus1",

    "bleed_build_bleed_x150",
    "bleed_build_hp_x150",
    "bleed_build_speed_x120",
    "bleed_build_respect_minus1",

    "support_build_effect_x150",
    "support_build_hp_x150",
    "support_build_speed_x120",
    "support_build_respect_minus1"
}

BlueCardTestData.tier3Ids = {
    "ranged_build_damage_x200",
    "ranged_build_hp_x200",
    "ranged_build_speed_x125",
    "ranged_build_overkill_on",

    "melee_build_damage_x200",
    "melee_build_hp_x200",
    "melee_build_speed_x125",
    "melee_build_overkill_on",

    "tank_build_damage_x200",
    "tank_build_hp_x200",
    "tank_build_speed_x125",
    "tank_build_overkill_on",

    "bleed_build_bleed_x200",
    "bleed_build_hp_x200",
    "bleed_build_speed_x125",
    "bleed_build_overkill_on",

    "support_build_effect_x200",
    "support_build_hp_x200",
    "support_build_speed_x125"
}

-- Stary always ACTION pool jest wyczyszczony. TACTICAL bedzie osobnym systemem.
BlueCardTestData.alwaysActionIds = {
    -- Niebieskie FREE: jedna fizyczna kopia na cala arene.
    "free_respect_3",
    "free_respect_5",
    "free_respect_8",
    "free_cooldown_reset",
    "free_quick_street",
    "free_next_hero_zero",
    "free_bin_x1",
    "free_bin_x2",
    "free_next_hero_x2",
    "free_next_hero_x3",

    -- Nowe niebieskie FREE: po 1 kopii na arene.
    "free_reset_hero_hp",
    "free_plus_hero_2",
    "free_plus_hero_3",

    -- Niebieskie FREE / TA ARENA: po 1 kopii, wracaja w kazdej nowej arenie.
    "free_arena_damage_plus5",
    "free_arena_damage_plus10",
    "free_arena_hp_plus10",
    "free_arena_support_plus5",
    "free_arena_bleed_plus5",

    -- Zlote FREE / TA ARENA: efekt trwa tylko do konca aktualnej areny.
    "free_arena_damage_x15",
    "free_arena_hp_x15",
    "free_arena_attack_speed_x125",
    "free_arena_support_x15",
    "free_arena_damage_x2",
    "free_arena_hp_x2",
    "free_arena_overkill_all",
    "free_izzy_hp_50",
    "free_izzy_hp_100"
}

local function assignBuildTier(ids,tier)
    for _,cardId in ipairs(ids or {}) do
        local def = BlueCardTestData.cards and BlueCardTestData.cards[cardId] or nil
        if def then
            def.cardFamily = "BUILD"
            def.tier = tier
            def.unlockWave = nil
        end
    end
end

assignBuildTier(BlueCardTestData.tier1Ids,1)
assignBuildTier(BlueCardTestData.tier2Ids,2)
assignBuildTier(BlueCardTestData.tier3Ids,3)

------------------------------------------------
-- RESPECT COSTS - GLOBAL BLUE / ACTION RULES
-- Standard BLUE/ACTION card: always 3 RESPECT.
-- HERO x2 card: (base HERO RESPECT x 2) - 1.
-- Cost is fixed per physical card; identical BLUE/ACTION cards
-- never increase each other's RESPECT cost.
------------------------------------------------
BlueCardTestData.standardRespectCost = 3
BlueCardTestData.handCooldown = 3.0

for _,def in pairs(BlueCardTestData.cards) do
    if def.freeRespectCard == true or def.freeActionCard == true then
        def.respectCost = 0
    else
        def.respectCost = BlueCardTestData.standardRespectCost
    end
end

function BlueCardTestData.getRespectCost(cardId)
    local def =
        BlueCardTestData.cards
        and BlueCardTestData.cards[cardId]
        or nil

    if not def then
        return 0
    end

    if def.freeRespectCard == true or def.freeActionCard == true then
        return 0
    end

    return BlueCardTestData.standardRespectCost
end

function BlueCardTestData:getBackgroundAsset()
    return asset and (asset.hero_card_blue or asset.hero_card_blue_png) or nil
end


------------------------------------------------
-- HIDDEN ACTION DECK
------------------------------------------------
function BlueCardTestData.isActionCard(cardId)
    local def =
        BlueCardTestData.cards
        and BlueCardTestData.cards[cardId]
        or nil

    return
        def
        and (def.cardFamily == "ACTION" or def.cardFamily == "BUILD")
        or false
end



------------------------------------------------
-- BUILD CLASS WEIGHTS / CLASS PROGRESS FOUNDATION
--
-- Aktualnie progres plansz nie jest jeszcze zapisywany, bo testujemy
-- jedna arene. Ten licznik daje juz jednak poprawna baze pod przyszly
-- Class XP: sklad HERO decku -> surowa waga sqrt(liczby kart klasy).
------------------------------------------------
function BlueCardTestData.getBuildClassWeights(heroDeck)
    local counts = {
        melee = 0,
        ranged = 0,
        tank = 0,
        bleed = 0,
        support = 0
    }

    for _,heroId in ipairs(heroDeck or {}) do
        local className =
            getHeroDevelopmentClass
            and getHeroDevelopmentClass(heroId)
            or nil

        if className and counts[className] ~= nil then
            counts[className] = counts[className] + 1
        end
    end

    local raw = {}
    local rawTotal = 0
    local heroTotal = 0

    for className,count in pairs(counts) do
        heroTotal = heroTotal + count
        local weight = count > 0 and math.sqrt(count) or 0
        raw[className] = weight
        rawTotal = rawTotal + weight
    end

    local percent = {}
    local heroPercent = {}

    for className,count in pairs(counts) do
        percent[className] =
            rawTotal > 0
            and (raw[className] / rawTotal) * 100
            or 0

        heroPercent[className] =
            heroTotal > 0
            and (count / heroTotal) * 100
            or 0
    end

    return {
        counts = counts,
        raw = raw,
        percent = percent,
        heroPercent = heroPercent,
        heroTotal = heroTotal
    }
end

function BlueCardTestData.getUnlockedActionPool(currentTier, heroDeck, acquiredBuildCards, runBonusCards)
    local result = {}

    local buildWeightInfo = BlueCardTestData.getBuildClassWeights(heroDeck or {})
    local buildRaw = buildWeightInfo.raw or {}
    local tier = math.max(1,math.min(3,math.floor(tonumber(currentTier) or 1)))
    acquiredBuildCards = acquiredBuildCards or {}

    local bonusCopies = {}
    for _,cardId in ipairs(runBonusCards or {}) do
        bonusCopies[cardId] = (bonusCopies[cardId] or 0) + 1
    end

    local activeIds = {}
    local tierIds = tier == 1 and BlueCardTestData.tier1Ids
        or tier == 2 and BlueCardTestData.tier2Ids
        or BlueCardTestData.tier3Ids

    -- BUILD: tylko aktualny tier. Poprzedni tier nie wraca.
    for _,cardId in ipairs(tierIds or {}) do
        table.insert(activeIds,cardId)
    end
    -- WOLNA ARENA: BUILD etapami - tier I, po wyczerpaniu I+II, potem I+II+III
    -- (zuzyte kopie nie wracaja). FREE / ZLOTE od poczatku.
    if FreeFight and FreeFight.active then
        activeIds = {}
        local stage = math.max(1,math.min(3,FreeFight.buildStage or 1))
        local lists = {BlueCardTestData.tier1Ids,BlueCardTestData.tier2Ids,BlueCardTestData.tier3Ids}
        for t = 1,stage do
            for _,cardId in ipairs(lists[t] or {}) do table.insert(activeIds,cardId) end
        end
    end

    -- FREE/GOLD: kopie bazowe i nagrody z runu wracaja na kazdej arenie.
    for _,cardId in ipairs(BlueCardTestData.alwaysActionIds or {}) do
        table.insert(activeIds,cardId)
    end

    for _,cardId in ipairs(activeIds) do
        local def = BlueCardTestData.cards and BlueCardTestData.cards[cardId] or nil
        local unlocked = def and (
            def.cardFamily == "BUILD"
            or not achievementManager
            or achievementManager:isCardUnlocked(cardId)
        )

        local bonus = bonusCopies[cardId] or 0
        if def and def.unlocked ~= false and (unlocked or bonus > 0) then
            local buildAllowed = true
            if def.cardFamily == "BUILD" then
                local className = string.lower(def.buildClass or "")
                buildAllowed = (tonumber(buildRaw[className]) or 0) > 0
                if acquiredBuildCards[cardId] == true then
                    buildAllowed = false
                end
            end

            local copies = def.actionDeckCopies or 1
            if def.actionDeckCopiesByTier then
                copies = def.actionDeckCopiesByTier[tier] or copies
            end
            local baseCopies = unlocked and copies or 0
            copies = math.max(1,math.floor(baseCopies + bonus))

            if buildAllowed then
                for _=1,copies do
                    table.insert(result,cardId)
                end
            end
        end
    end

    return result
end

------------------------------------------------
-- TACTICAL CARD CATALOG v2
-- 1-3 zatwierdzone: SPARTAN / GO HERO / STUN.
-- Aktualny test slotow: MUR / ARTYLERIA / KRWAWICA.
------------------------------------------------
local tacticalCards = {
    tactical_spartan = {
        cardFamily="TACTICAL",
        tacticalVisual=true,
        PL={title="SPARTAN", lines={"+8","MELEE"}},
        EN={title="SPARTAN", lines={"+8","MELEE"}}
    },
    tactical_wall = {
        cardFamily="TACTICAL",
        tacticalVisual=true,
        PL={title="MUR", lines={"+8","TANK"}},
        EN={title="THE WALL", lines={"+8","TANK"}}
    },
    tactical_artillery = {
        cardFamily="TACTICAL",
        tacticalVisual=true,
        PL={title="ARTYLERIA", lines={"+5","FRANCO"}},
        EN={title="ARTILLERY", lines={"+5","FRANCO"}}
    },
    tactical_bloody_street = {
        cardFamily="TACTICAL",
        tacticalVisual=true,
        PL={title="KRWAWICA", lines={"+6","MACZETA"}},
        EN={title="BLOODY STREET", lines={"+6","MACHETE"}}
    },
    tactical_everyone_out = {
        cardFamily="TACTICAL",
        tacticalVisual=true,
        PL={title="GO HERO", lines={"+10","HERO"}},
        EN={title="EVERYONE OUT", lines={"+10","HERO"}}
    },
    tactical_stun = {
        cardFamily="TACTICAL",
        tacticalVisual=true,
        PL={title="STUN", lines={"25 S"}},
        EN={title="STUN", lines={"25 S"}}
    },
    tactical_bombardment = {
        cardFamily="TACTICAL",
        tacticalVisual=true,
        PL={title="BOMBA", lines={"-RDOWANIE"}},
        EN={title="BOMBARDMENT", lines={"TACTICAL"}}
    },
    tactical_army = {
        cardFamily="TACTICAL",
        tacticalVisual=true,
        PL={title="ARMIA", lines={"SKOPIUJ","HERO"}},
        EN={title="ARMY", lines={"COPY","ALL HERO"}}
    },
    tactical_no_mercy = {
        cardFamily="TACTICAL",
        tacticalVisual=true,
        PL={title="MASAKRA", lines={"60 S","NO MERCY"}},
        EN={title="NO MERCY", lines={"60 S","NO MERCY"}}
    },
    tactical_bin_attack = {
        cardFamily="TACTICAL",
        tacticalVisual=true,
        PL={title="SMIETNIK", lines={"X2"}},
        EN={title="BIN ATTACK", lines={"X2"}}
    }
}

for id,def in pairs(tacticalCards) do
    BlueCardTestData.cards[id] = def
end

BlueCardTestData.tacticalGalleryIds = {
    "tactical_spartan",
    "tactical_wall",
    "tactical_artillery",
    "tactical_bloody_street",
    "tactical_everyone_out",
    "tactical_stun",
    "tactical_bombardment",
    "tactical_army",
    "tactical_no_mercy",
    "tactical_bin_attack"
}



------------------------------------------------
-- FREE CARD CATALOG v1 | VISUAL TEST ONLY
-- 13 kart nowego systemu. Bez podpietej mechaniki walki.
------------------------------------------------
local freeCardsNew = {
    free_respect_3 = {
        cardFamily="FREE", freeVisual=true, freeIcon="R",
        freeRespectCard=true, respectCost=0, respectGainGross=3, maxDeckCopies=1,
        PL={title="", lines={"+3","RESPECT"}},
        EN={title="", lines={"+3","RESPECT"}}
    },
    free_respect_5 = {
        cardFamily="FREE", freeVisual=true, freeIcon="R",
        freeRespectCard=true, respectCost=0, respectGainGross=5, maxDeckCopies=1,
        PL={title="", lines={"+5","RESPECT"}},
        EN={title="", lines={"+5","RESPECT"}}
    },
    free_respect_8 = {
        cardFamily="FREE", freeVisual=true, freeIcon="R",
        freeRespectCard=true, respectCost=0, respectGainGross=8, maxDeckCopies=1,
        PL={title="", lines={"+8","RESPECT"}},
        EN={title="", lines={"+8","RESPECT"}}
    },
    free_bin_x1 = {
        cardFamily="FREE", freeVisual=true, freeIcon="BIN",
        respectCost=0, maxDeckCopies=2, actionDeckCopies=2,
        PL={title="", lines={"X1","SMIETNIK"}},
        EN={title="", lines={"X1","BIN"}}
    },
    free_bin_x2 = {
        cardFamily="FREE", freeVisual=true, freeIcon="BIN",
        respectCost=0, maxDeckCopies=1,
        PL={title="", lines={"X2","SMIETNIK"}},
        EN={title="", lines={"X2","BIN"}}
    },
    free_next_hero_x2 = {
        cardFamily="FREE", freeVisual=true, freeIcon="H",
        respectCost=0, maxDeckCopies=1, waitingNextHeroMultiplier=2,
        PL={title="", lines={"NEXT HERO","X2"}},
        EN={title="", lines={"NEXT HERO","X2"}}
    },
    free_next_hero_x3 = {
        cardFamily="FREE", freeVisual=true, freeIcon="H",
        respectCost=0, maxDeckCopies=1, waitingNextHeroMultiplier=3,
        PL={title="", lines={"NEXT HERO","X3"}},
        EN={title="", lines={"NEXT HERO","X3"}}
    },
    free_cooldown_reset = {
        cardFamily="FREE", freeVisual=true, freeIcon="C",
        respectCost=0, maxDeckCopies=1,
        PL={title="", lines={"RESET","COOLDOWN"}},
        EN={title="", lines={"RESET","COOLDOWN"}}
    },
    free_next_hero_zero = {
        cardFamily="FREE", freeVisual=true, freeIcon="H",
        respectCost=0, maxDeckCopies=2, actionDeckCopies=2,
        PL={title="", lines={"HERO 0","RESPECT"}},
        EN={title="", lines={"HERO 0","RESPECT"}}
    },
    free_quick_street = {
        cardFamily="FREE", freeVisual=true, freeIcon="H",
        respectCost=0, maxDeckCopies=1,
        PL={title="", lines={"+1","HERO"}},
        EN={title="", lines={"+1","HERO"}}
    },
    ------------------------------------------------
    -- STARTOWE NIEBIESKIE FREE / TA ARENA
    -- Jedna fizyczna kopia kazdej karty w kazdej arenie.
    ------------------------------------------------
    free_reset_hero_hp = {
        cardFamily="FREE", freeVisual=true,
        freeStatIcon="HP", maxDeckCopies=1, startUnlocked=true,
        PL={
            title="RESET HP",
            lines={"RESET HP","WSZYSCY HERO"},
            info="Pelny reset HP dla wszystkich zywych HERO na arenie."
        },
        EN={
            title="RESET HP",
            lines={"RESET HP","ALL HEROES"},
            info="Fully restores HP for all living HEROES on the arena."
        }
    },

    free_plus_hero_2 = {
        cardFamily="FREE", freeVisual=true,
        freeIcon="H", maxDeckCopies=1, startUnlocked=true,
        PL={
            title="+2 HERO",
            lines={"+2 HERO"},
            info="Przywoluje 2 losowych HERO z aktualnego decku runu."
        },
        EN={
            title="+2 HERO",
            lines={"+2 HERO"},
            info="Summons 2 random HEROES from the current run deck."
        }
    },

    free_plus_hero_3 = {
        cardFamily="FREE", freeVisual=true,
        freeIcon="H", maxDeckCopies=1, startUnlocked=true,
        PL={
            title="+3 HERO",
            lines={"+3 HERO"},
            info="Przywoluje 3 losowych HERO z aktualnego decku runu."
        },
        EN={
            title="+3 HERO",
            lines={"+3 HERO"},
            info="Summons 3 random HEROES from the current run deck."
        }
    },

    free_arena_damage_plus10 = {
        cardFamily="FREE", freeVisual=true,
        freeArenaStat="DAMAGE", freeStatIcon="DMG",
        arenaScope=true, maxDeckCopies=1, startUnlocked=true,
        PL={
            title="DAMAGE",
            lines={"+10","DAMAGE","TA ARENA"},
            info="+10 DAMAGE dla wszystkich HERO do konca aktualnej areny."
        },
        EN={
            title="DAMAGE",
            lines={"+10","DAMAGE","THIS ARENA"},
            info="+10 DAMAGE for all HEROES until the end of the current arena."
        }
    },

    free_arena_damage_plus5 = {
        cardFamily="FREE", freeVisual=true,
        freeArenaStat="DAMAGE", freeStatIcon="DMG",
        arenaScope=true, maxDeckCopies=1, startUnlocked=true,
        PL={
            title="DAMAGE",
            lines={"+5","DAMAGE","TA ARENA"},
            info="+5 DAMAGE dla wszystkich HERO do konca aktualnej areny."
        },
        EN={
            title="DAMAGE",
            lines={"+5","DAMAGE","THIS ARENA"},
            info="+5 DAMAGE for all HEROES until the end of the current arena."
        }
    },

    free_arena_hp_plus10 = {
        cardFamily="FREE", freeVisual=true,
        freeArenaStat="HP", freeStatIcon="HP",
        arenaScope=true, maxDeckCopies=1, startUnlocked=true,
        PL={
            title="HP",
            lines={"+10","HP","TA ARENA"},
            info="+10 HP i +10 MAX HP dla wszystkich HERO do konca aktualnej areny."
        },
        EN={
            title="HP",
            lines={"+10","HP","THIS ARENA"},
            info="+10 HP and +10 MAX HP for all HEROES until the end of the current arena."
        }
    },

    free_arena_support_plus5 = {
        cardFamily="FREE", freeVisual=true,
        freeArenaStat="SUPPORT", freeStatIcon="SUPPORT",
        arenaScope=true, maxDeckCopies=1, startUnlocked=true,
        PL={
            title="SUPPORT",
            lines={"+5","SUPPORT","TA ARENA"},
            info="+5 do dzialania wszystkich HERO klasy SUPPORT do konca aktualnej areny."
        },
        EN={
            title="SUPPORT",
            lines={"+5","SUPPORT","THIS ARENA"},
            info="+5 SUPPORT EFFECT for all SUPPORT HEROES until the end of the current arena."
        }
    },

    free_arena_bleed_plus5 = {
        cardFamily="FREE", freeVisual=true,
        freeArenaStat="BLEED", freeStatIcon="BLEED",
        arenaScope=true, maxDeckCopies=1, startUnlocked=true,
        PL={
            title="BLEED",
            lines={"+5","BLEED","TA ARENA"},
            info="+5 do krwawienia zadawanego przez klase BLEED do konca aktualnej areny."
        },
        EN={
            title="BLEED",
            lines={"+5","BLEED","THIS ARENA"},
            info="+5 BLEED for BLEED-class HEROES until the end of the current arena."
        }
    },

    free_arena_damage_x15 = {
        cardFamily="FREE", freeVisual=true, arenaVisual=true, arenaIcon="FIST",
        arenaScope=true, tier=1, maxDeckCopies=1,
        PL={title="DAMAGE", lines={"X1.5"}},
        EN={title="DAMAGE", lines={"X1.5"}}
    },
    free_arena_hp_x15 = {
        cardFamily="FREE", freeVisual=true, arenaVisual=true, arenaIcon="HEART",
        arenaScope=true, tier=1, maxDeckCopies=1,
        PL={title="HP", lines={"X1.5"}},
        EN={title="HP", lines={"X1.5"}}
    },
    free_arena_attack_speed_x125 = {
        cardFamily="FREE", freeVisual=true, arenaVisual=true, arenaIcon="TIMER",
        arenaScope=true, tier=1, maxDeckCopies=1,
        PL={title="ATTACK SPEED", lines={"X1.25"}},
        EN={title="ATTACK SPEED", lines={"X1.25"}}
    },
    free_arena_support_x15 = {
        cardFamily="FREE", freeVisual=true, arenaVisual=true, arenaIcon="SUPPORT",
        arenaScope=true, tier=1, maxDeckCopies=1,
        PL={title="SUPPORT", lines={"X1.5"}},
        EN={title="SUPPORT", lines={"X1.5"}}
    },
    free_arena_damage_x2 = {
        cardFamily="FREE", freeVisual=true, arenaVisual=true, arenaIcon="FIST",
        arenaScope=true, tier=3, maxDeckCopies=1,
        PL={title="DAMAGE", lines={"X2"}},
        EN={title="DAMAGE", lines={"X2"}}
    },
    free_arena_hp_x2 = {
        cardFamily="FREE", freeVisual=true, arenaVisual=true, arenaIcon="HEART",
        arenaScope=true, tier=3, maxDeckCopies=1,
        PL={title="HP", lines={"X2"}},
        EN={title="HP", lines={"X2"}}
    }
,
    free_arena_overkill_all = {
        cardFamily="FREE", freeVisual=true, arenaVisual=true, arenaIcon="OVR",
        arenaScope=true, tier=3, maxDeckCopies=1,
        PL={title="RYKOSZET", lines={"WSZYSCY"}},
        EN={title="OVERKILL", lines={"ALL"}}
    },

    free_izzy_hp_50 = {
        cardFamily="FREE", freeVisual=true, freeIcon="HP",
        respectCost=0, maxDeckCopies=1, izzyHeal=50,
        PL={title="", lines={"+50","HP IZZY"}},
        EN={title="", lines={"+50","HP IZZY"}}
    },

    free_izzy_hp_100 = {
        cardFamily="FREE", freeVisual=true, freeIcon="HP",
        respectCost=0, maxDeckCopies=1, izzyHeal=100,
        PL={title="", lines={"+100","HP IZZY"}},
        EN={title="", lines={"+100","HP IZZY"}}
    }

}

for id,def in pairs(freeCardsNew) do
    BlueCardTestData.cards[id] = def
end

-- FREE pozostaje osobna rodzina wizualna, ale w walce jest jednorazowa.
-- Trzy testowe karty RESPECT sa wpuszczone do tej samej fizycznej puli
-- losowania co BUILD przez alwaysActionIds; nie maja gwarantowanego slotu.

BlueCardTestData.freeGalleryIds = {
    "free_respect_3",
    "free_respect_5",
    "free_respect_8",
    "free_bin_x1",
    "free_bin_x2",
    "free_next_hero_x2",
    "free_next_hero_x3",
    "free_cooldown_reset",
    "free_next_hero_zero",
    "free_quick_street",
    "free_reset_hero_hp",
    "free_plus_hero_2",
    "free_plus_hero_3",
    "free_arena_damage_plus5",
    "free_arena_damage_plus10",
    "free_arena_hp_plus10",
    "free_arena_support_plus5",
    "free_arena_bleed_plus5",
    "free_arena_damage_x15",
    "free_arena_hp_x15",
    "free_arena_attack_speed_x125",
    "free_arena_support_x15",
    "free_arena_damage_x2",
    "free_arena_hp_x2",
    "free_arena_overkill_all",
    "free_izzy_hp_50",
    "free_izzy_hp_100"
}
