-- EnemyTacticsData.lua | 2026-12-07
-- Hooligan Numer Jeden by Tomasz Ortyl
-- BULL FINALE | F4/m10 BULL_COVER = ONE group (was 3 x same Byk group + fences): T1 13 Byk+2 Ethan+2 Pavel; T2 15 Byk+3 Ethan+3 London+5 Pala+1 bin; T3 15 Byk+4 Ethan+3 London+6 Pala+1 bin
-- Centralne dane taktyk ENEMY + BASIC PACKS + scenariusze zwyklych FIGHT.
-- ELITE/BOSS pozostaja poza tym systemem.

ENEMY_TACTICS = {
    SHIELD_RANGED = {
        [1] = { fence = 2, pavel = 2 },
        [2] = { fence = 4, pavel = 4, escort = { ethan = 2 } },
        [3] = { fence = 6, pavel = 6, escort = { byk = 2, ethan = 2 } },
        -- S4 = ELITE / late-game wall. Duza sciana + duzy ranged.
        [4] = { fence = 20, pavel = 20, escort = { byk = 8, ethan = 8 } }
    },

    BULL_COVER = {
        [1] = { byk = 1, pala = 4, pavel = 2 },
        [2] = { byk = 2, pala = 10, pavel = 3, escort = { ethan = 1 } },
        [3] = { byk = 3, pala = 20, pavel = 5, escort = { ethan = 2 } },
        -- S4: Byki startuja pierwsze. Fence ruszaja chwile pozniej,
        -- doganiaja je i maja wejsc w kontakt z HERO praktycznie razem.
        [4] = {
            fence = 15,
            byk = 15,
            pala = 24,
            pavel = 10,
            escort = { ethan = 8 },
            bullFenceDelay = 0.95
        }
    },

    BREAKTHROUGH = {
        [0] = { ethan = 3, london = 2 },
        [1] = { fence = 2, ethan = 3 },
        [2] = { fence = 3, ethan = 4, london = 2 },
        [3] = { fence = 4, byk = 2, ethan = 10, london = 3, pavel = 2 },
        -- S4: pelne przelamanie. Fence kupuja czas, Ethan jest rdzeniem szturmu.
        [4] = { fence = 10, byk = 4, ethan = 20, london = 3, pavel = 3 }
    }
}
function getEnemyTacticConfig(name, strength, countScale)
    local family = ENEMY_TACTICS and ENEMY_TACTICS[name]
    if not family then return nil end

    local requested = math.floor(tonumber(strength) or 1)
    local s
    if requested == 0 and family[0] then
        s = 0
    else
        s = math.max(1, math.min(4, requested))
    end

    local src = family[s]
    if not src then return nil end

    local scale = tonumber(countScale) or 1
    if math.abs(scale - 1) < 0.0001 then
        return src
    end

    local function scaledCount(v)
        return math.max(0, math.floor((tonumber(v) or 0) * scale + 0.5))
    end

    local out = {}
    for k,v in pairs(src) do
        if k == 'escort' and type(v) == 'table' then
            local escort = {}
            for ek,ev in pairs(v) do escort[ek] = scaledCount(ev) end
            out[k] = escort
        elseif type(v) == 'number' and k ~= 'bullFenceDelay' then
            out[k] = scaledCount(v)
        else
            out[k] = v
        end
    end
    return out
end

-- BASIC_[poziom]_[wariant]
-- Poziomy 1-2 = Tier I, 3-4 = Tier II, 5-6 = Tier III.
BASIC_ENEMY_PACKS = {
    [1] = {
        [1] = { pala = 2 },
        [2] = { pavel = 2 },
        [3] = { szczur = 3 },
        [4] = { byk = 1 },
        [5] = { ethan = 1 },
        [6] = { london = 2 }
    },
    [2] = {
        [1] = { pala = 3, szczur = 1 },
        [2] = { pavel = 3, szczur = 2 },
        [3] = { szczur = 6 },
        [4] = { byk = 2 },
        [5] = { ethan = 2, pala = 2 },
        [6] = { london = 2, byk = 1, pavel = 1 }
    },
    [3] = {
        [1] = { pala = 4, szczur = 2 },
        [2] = { pavel = 3, szczur = 3 },
        [3] = { szczur = 8 },
        [4] = { byk = 2, pala = 2 },
        [5] = { ethan = 3, pala = 2 },
        [6] = { london = 2, byk = 1, pavel = 2 }
    },
    [4] = {
        [1] = { pala = 5, szczur = 3 },
        [2] = { pavel = 4, szczur = 4 },
        [3] = { szczur = 10 },
        [4] = { byk = 3, pala = 2 },
        [5] = { ethan = 4, pala = 2, szczur = 2 },
        [6] = { london = 3, byk = 1, pavel = 2 }
    },
    [5] = {
        [1] = { pala = 6, szczur = 4 },
        [2] = { pavel = 4, szczur = 5 },
        [3] = { szczur = 12 },
        [4] = { byk = 3, pala = 4 },
        [5] = { ethan = 5, pala = 3, szczur = 2 },
        [6] = { london = 3, byk = 2, pavel = 2 }
    },
    [6] = {
        [1] = { pala = 8, szczur = 4 },
        [2] = { pavel = 5, szczur = 6 },
        [3] = { szczur = 14 },
        [4] = { byk = 4, pala = 4 },
        [5] = { ethan = 6, pala = 4, szczur = 3 },
        [6] = { london = 4, byk = 2, pavel = 3 }
    }
}

local function copyPack(src)
    local out = {}
    for k,v in pairs(src or {}) do out[k] = v end
    return out
end

function getBasicEnemyPack(level, variant)
    local tier = BASIC_ENEMY_PACKS[math.max(1, math.min(6, math.floor(tonumber(level) or 1)))]
    if not tier then return {} end
    return copyPack(tier[math.max(1, math.min(6, math.floor(tonumber(variant) or 1)))] or {})
end

local function B(level, variant, opts)
    local out = getBasicEnemyPack(level, variant)
    for k,v in pairs(opts or {}) do out[k] = v end
    return out
end

local function T(name, strength, opts)
    local out = { _tactic = name, strength = strength }
    for k,v in pairs(opts or {}) do out[k] = v end
    return out
end

local function MASS(counts, opts)
    local out = copyPack(counts)
    out._burst = true
    for k,v in pairs(opts or {}) do out[k] = v end
    return out
end

local function wave(groups, opts)
    local out = {
        groups = groups,
        spawnInterval = 0.08,
        groupDelay = 0.70,
        nextDelay = 1.05,
        overlapLiving = 0,
        groupWaitForClear = true,
        groupAdvanceLiving = 0,
        groupClearDelay = 0.30
    }
    for k,v in pairs(opts or {}) do out[k] = v end
    return out
end

-- Relacje miedzy grupami:
-- FOLLOW = _waitForClear=false + _delay
-- TOGETHER = _waitForClear=false + bardzo maly _delay
-- AFTER_CLEAR = domyslne _waitForClear=true
local FOLLOW = { _waitForClear = false, _delay = 1.00 }
local TOGETHER = { _waitForClear = false, _delay = 0.20 }
local function O(base, extra)
    local out = {}
    for k,v in pairs(base or {}) do out[k] = v end
    for k,v in pairs(extra or {}) do out[k] = v end
    return out
end

local function FENCE_MASS(fenceCount, counts, opts)
    local fenceOpts = { fence = fenceCount, _waitForClear = false, _delay = 0.45 }
    local massOpts = { _burst = true, _waitForClear = true, _clearDelay = 0.18 }
    for k,v in pairs(opts or {}) do massOpts[k] = v end
    return fenceOpts, MASS(counts, massOpts)
end

NORMAL_FIGHT_SCENARIOS = {
    [1] = {
        BREAK_T = {
            -- TIER I / BREAKTHROUGH
            -- 10 mini-fal na pelna fale.
            -- Mini 1-9: kolejna rusza po wybiciu 75% WLASNEJ grupy.
            -- Mini 10: 100% clear calej fali, potem DOKLADNIE 2.0 s i kolejna pelna fala.

            -- FALA 1
            wave({
                {_random=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=3,london=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=4,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=4,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=2,ethan=4,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=5,london=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=2,ethan=4,london=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=6,london=2,byk=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,ethan=4,london=4,byk=1}
            }, {spawnInterval=0.018,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            -- FALA 2 | oddech / rozbudowa teamu
            wave({
                {ethan=4,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=4,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=4,london=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=4,london=3,byk=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=6,byk=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=6,london=4,byk=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=7,london=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=8,london=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=10,london=10,byk=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=3,ethan=10,london=10,byk=2}
            }, {spawnInterval=0.016,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            -- FALA 3
            wave({
                {ethan=4,london=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=4,london=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=5,london=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=2,ethan=4,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=2,ethan=5,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=2,ethan=6,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=2,ethan=7,london=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=2,ethan=7,london=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,ethan=8,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,ethan=10,london=5,byk=1}
            }, {spawnInterval=0.014,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            -- FALA 4
            wave({
                {ethan=3,london=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=3,london=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=4,london=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {ethan=4,london=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=2,ethan=4,london=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=2,ethan=6,london=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,ethan=8,london=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},

                -- MINIFALA 8
                {fence=6,ethan=8,london=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},

                -- MINIFALA 9
                {fence=6,ethan=10,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},

                -- MINIFALA 10
                {fence=8,ethan=12,london=10}
            }, {spawnInterval=0.014,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
        },

        S_RUN = {
            -- TIER I / S_RUN (PAVEL) / SCENARIUSZ 1
            -- 10 mini-fal na pelna fale; mini 1-9 = 75% wlasnej grupy, mini 10 = 100%.

            -- FALA 1
            wave({
                {_random=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=2,pavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,pavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,pavel=2,ethan=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,pavel=2,ethan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=3,pavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=3,byk=2,pavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=3,ethan=4,pavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=3,london=4,byk=1,pavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,london=3,ethan=3,pavel=6}
            }, {spawnInterval=0.018,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            -- FALA 2
            wave({
                {_random=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=2,pavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,pavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,pavel=2,ethan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,byk=1,pavel=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,ethan=2,pavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,byk=2,london=3,pavel=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,ethan=2,szczur=4,pavel=8}
            }, {spawnInterval=0.016,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            -- FALA 3
            wave({
                {_random=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,szczur=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,szczur=3,byk=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=4,byk=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=2,pavel=4,byk=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,ethan=2,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,byk=2,pavel=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,ethan=2,szczur=4,pavel=10}
            }, {spawnInterval=0.014,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            -- FALA 4 | Pavel + Fence/Byk jako rdzen scenariusza; Ethan wraca tylko w koncowce.
            wave({
                {fence=4,pavel=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,szczur=3,byk=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,london=8,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=6,szczur=6,byk=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=10,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},

                -- MINIFALA 7
                {fence=6,pavel=8,byk=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},

                -- MINIFALA 8
                {fence=6,pavel=6,szczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},

                -- MINIFALA 9: 4 Byk w KLINIE
                {london=3,szczur=8,ethan=5,bullByk=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},

                -- MINIFALA 10
                {fence=8,ethan=8,szczur=4,pavel=10}
            }, {spawnInterval=0.012,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true})
        },

        BULL_COVER = {
            -- TIER I / BULL_COVER / SCENARIUSZ 1
            -- KLIN jest jawny: tylko grupy bull* uruchamiaja BullTactic.
            -- Zwykle byk/fence poza tymi grupami zachowuja standardowe AI.
            -- FALA 1
            wave({
                {_random=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {byk=2,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {byk=2,london=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {byk=2,szczur=2,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=3,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {byk=2,london=2,szczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=4,ethan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=3,bullLondon=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=3,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullEthan=1,bullLondon=4}
            }, {spawnInterval=0.016,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            -- FALA 2
            -- M1 = ostatnia kontynuacja rozgrzewki.
            -- Od M2 kazda minifala ma rdzen CLEAN 4 Byk + 4 Fence.
            wave({
                {byk=2,london=2,szczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullLondon=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullLondon=3,bullSzczur=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullLondon=4,bullSzczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullLondon=4,bullSzczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullLondon=4,bullSzczur=4,bullEthan=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullSzczur=6,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullLondon=6,bullSzczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullLondon=6,bullSzczur=6,bullEthan=2,bullPavel=2}
            }, {spawnInterval=0.014,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            -- FALA 3
            -- M1-M7: CLEAN 5+5. M8-M9: 6+6. M10: 7+7.
            wave({
                {bullByk=5,bullFence=5,bullLondon=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=5,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=5,bullSzczur=4,bullLondon=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=5,bullLondon=4,bullSzczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=5,bullLondon=6,bullSzczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=5,bullSzczur=6,bullLondon=4,bullEthan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=5,bullLondon=6,bullSzczur=6,bullPavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullSzczur=8,bullLondon=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullSzczur=8,bullLondon=6,bullEthan=2,bullPavel=2,
                 _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0},
                 _waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=7,bullFence=7,bullLondon=6,bullSzczur=6,bullEthan=3,bullPavel=2,
                 _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10}
            }, {spawnInterval=0.013,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            -- FALA 4
            -- M1-M7: CLEAN 6+6. M8-M9: 8+8.
            -- M10: 10+10 + horda, potem natychmiast jeszcze 10 Bykow.
            wave({
                {bullByk=6,bullFence=6,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullLondon=4,bullSzczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullLondon=6,bullSzczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullLondon=6,bullSzczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullLondon=6,bullSzczur=6,bullEthan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullSzczur=8,bullLondon=6,bullEthan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullLondon=8,bullSzczur=8,bullPavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=8,bullFence=8,bullSzczur=8,bullLondon=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=8,bullFence=8,bullSzczur=8,bullLondon=8,bullEthan=2,bullPavel=2,
                 _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0},
                 _waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=10,bullFence=10,bullSzczur=8,bullLondon=8,bullEthan=3,bullPavel=3,
                 _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.50,_burningBinsMaxDelay=1.00,
                 _afterEnemyGroups={{bullByk=10,_immediateAfterSpawn=true}}}
            }, {spawnInterval=0.012,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true})
        },

        MIX = {
            wave({ B(1,1,FOLLOW), B(1,3), B(1,2,FOLLOW), B(1,5) }),
            wave({ B(1,4,FOLLOW), B(1,2,TOGETHER), B(1,3), B(2,5) }),
            wave({ MASS({pala=6,szczur=5,pavel=2,ethan=1,byk=1}), B(2,4,FOLLOW), B(1,6) }, {spawnInterval=0.03}),
            wave({ T('SHIELD_RANGED',1,O(FOLLOW,{_chainImmediate=true,_chainDelay=0.50})), B(2,1,TOGETHER), B(1,5), MASS({pala=8,szczur=7,pavel=3,ethan=3,london=2,byk=2}) }, {spawnInterval=0.03})
        }
    },

    [2] = {
        BREAK_T = {
            -- TIER II / BREAKTHROUGH / SCENARIUSZ 1
            -- 10 minifal; mini 1-9 = 75% wlasnej grupy, mini 10 = 100% calej fali.
            -- FALA 1
            wave({
                {_random=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=2, london=1, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=3, london=1, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=4, london=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=2, ethan=4, london=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=5, london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=2, ethan=4, london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=6, london=2, _burningBins=2, _burningBinsLead=2.0, _burningBinsBetween=0.08, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=4, ethan=4, london=4, byk=1, _burningBins=2, _burningBinsLead=2.0, _burningBinsBetween=0.08},
            }, {spawnInterval=0.018,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
            -- FALA 2
            wave({
                {ethan=4, london=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=4, london=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=4, london=4, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=4, london=3, byk=1, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=6, byk=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=6, london=4, byk=1, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=7, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=7, _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=7, london=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=10, london=5, byk=2, _burningBins=2, _burningBinsRandom=true, _burningBinsMinDelay=0.65, _burningBinsMaxDelay=1.35},
            }, {spawnInterval=0.016,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
            -- FALA 3
            wave({
                {ethan=4, london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=4, london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=5, london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=2, ethan=4, london=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=2, ethan=5, london=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=2, ethan=6, london=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=2, ethan=7, london=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=2, ethan=7, london=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=4, ethan=8, london=5, _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=4, ethan=10, london=3, byk=2, _burningBins=3, _burningBinsRandom=true, _burningBinsMinDelay=0.55, _burningBinsMaxDelay=1.1},
            }, {spawnInterval=0.014,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
            -- FALA 4
            wave({
                {ethan=3, london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=3, london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=4, london=4, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=4, london=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=2, ethan=4, szczur=7, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=2, ethan=6, szczur=7, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=4, ethan=8, szczur=7, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=4, ethan=8, szczur=7, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=6, ethan=8, _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=10, ethan=10, london=10, _burningBins=3, _burningBinsRandom=true, _burningBinsMinDelay=0.55, _burningBinsMaxDelay=1.1},
            }, {spawnInterval=0.014,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true})
        },

        S_RUN = {
            -- TIER II / S_RUN (PAVEL) / SCENARIUSZ 1
            -- 10 mini-fal; mini 1-9 = 75% wlasnej grupy, mini 10 = 100% calej fali.
            wave({
                {_random=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=2,pavel=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=2,pavel=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=2,pavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,pavel=4,ethan=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,pavel=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,byk=2,pavel=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,ethan=2,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,london=4,byk=2,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,london=3,ethan=2,pavel=8,_burningBins=2,_burningBinsLead=2.0,_burningBinsBetween=0.08}
            }, {spawnInterval=0.018,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
            wave({
                {_random=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=2,pavel=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,pavel=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,pavel=3,ethan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,pavel=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,byk=2,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,ethan=2,pavel=4,_afterBombardment={bricks=10,bottles=10,berthas=2,bins=0},_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,byk=3,london=4,pavel=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=7,ethan=2,szczur=4,pavel=10,_burningBins=2,_burningBinsRandom=true,_burningBinsMinDelay=0.65,_burningBinsMaxDelay=1.35}
            }, {spawnInterval=0.016,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
            wave({
                {_random=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,szczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,szczur=4,byk=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=5,byk=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=4,pavel=5,byk=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,ethan=2,pavel=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,byk=3,pavel=10,_afterBombardment={bricks=10,bottles=10,berthas=2,bins=0},_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=7,ethan=2,szczur=5,pavel=12,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10}
            }, {spawnInterval=0.014,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
            wave({
                {fence=5,pavel=7,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,szczur=4,byk=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,london=8,pavel=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=7,szczur=7,byk=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=11,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,pavel=9,byk=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=5,szczur=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=4,szczur=5,ethan=4,byk=2,_afterBombardment={bricks=10,bottles=10,berthas=2,bins=0},_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=7,ethan=4,szczur=5,pavel=12,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10}
            }, {spawnInterval=0.012,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true})
        },

        BULL_COVER = {
            -- TIER II / BULL_COVER / SCENARIUSZ 1
            -- "GLOUPKOWATY TIER": proste, brutalne masy Byk + Fence.
            -- Wszystkie glowne uklady Byk/Fence sa bull* = CLEAN/BULL_COVER.

            ------------------------------------------------
            -- FALA 1
            -- 1:1 z TIER I / S2.
            ------------------------------------------------
            wave({
                {_random=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {byk=2,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {byk=2,london=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {byk=2,szczur=2,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=3,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {byk=2,london=2,szczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=4,ethan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=3,bullLondon=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=3,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullEthan=1,bullLondon=4}
            }, {spawnInterval=0.016,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            ------------------------------------------------
            -- FALA 2
            ------------------------------------------------
            wave({
                {byk=2,london=2,szczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=4,bullByk=10,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=4,bullByk=10,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=4,bullByk=12,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=4,bullByk=12,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=4,bullByk=14,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=6,bullByk=12,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=5,bullByk=12,bullSzczur=6,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=6,bullByk=12,bullLondon=6,bullSzczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=5,bullByk=12,bullLondon=6,bullSzczur=6,bullPavel=2}
            }, {spawnInterval=0.013,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            ------------------------------------------------
            -- FALA 3
            ------------------------------------------------
            wave({
                {bullByk=5,bullFence=5,bullLondon=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=5,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=5,bullSzczur=4,bullLondon=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=5,bullLondon=4,bullSzczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=5,bullLondon=6,bullSzczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=5,bullSzczur=6,bullLondon=4,bullEthan=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=4,bullByk=10,bullLondon=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=5,bullByk=12,bullSzczur=8,bullLondon=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=6,bullByk=12,bullLondon=6,bullEthan=8,
                 _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0},
                 _afterEnemyGroups={
                    {byk=6,_immediateAfterSpawn=true}
                 },
                 _waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=8,bullByk=20}
            }, {spawnInterval=0.012,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            ------------------------------------------------
            -- FALA 4
            ------------------------------------------------
            wave({
                {bullByk=6,bullFence=6,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullLondon=4,bullSzczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullLondon=6,bullSzczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullLondon=6,bullSzczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullLondon=6,bullSzczur=6,bullEthan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=6,bullByk=6,bullSzczur=8,bullLondon=6,bullEthan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=6,bullByk=12,bullLondon=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=6,bullByk=14,bullSzczur=8,bullLondon=2,
                 _afterEnemyGroups={
                    {byk=2,_immediateAfterSpawn=true}
                 },
                 _waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=10,bullByk=20,bullSzczur=8,bullLondon=6,bullEthan=5,
                 _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0},
                 _waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullFence=15,bullByk=25,
                 _burningBins=4,_burningBinsRandom=true,
                 _burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10}
            }, {spawnInterval=0.011,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true})

        },

        MIX = {
            wave({ {pala=1,szczur=1,_waitForClear=true,_clearDelay=0.75}, {pavel=1,szczur=2,_waitForClear=true,_clearDelay=0.75}, {ethan=1,pala=1,szczur=2,_waitForClear=true,_clearDelay=0.75} }, {spawnInterval=0.34,groupDelay=0.90}),
            wave({ T('BREAKTHROUGH',1,O(FOLLOW,{_chainImmediate=true,_chainDelay=0.50})), B(3,4,TOGETHER), B(3,2), T('BULL_COVER',1) }),
            wave({
                {fence=8,_waitForClear=false,_delay=0.40},
                MASS({pala=8,szczur=8,pavel=5,ethan=5,london=2,byk=2}, {_waitForClear=true,_clearDelay=0.18})
            }, {spawnInterval=0.025,groupDelay=0.28,nextDelay=0.65}),
            wave({
                {fence=12,_waitForClear=false,_delay=0.36,_burningBins=2},
                T('BREAKTHROUGH',2,O(TOGETHER,{_chainImmediate=true,_chainDelay=0.28})),
                MASS({pala=10,szczur=8,pavel=6,ethan=6,london=3,byk=4}, {_waitForClear=true,_clearDelay=0.15})
            }, {preProjectileAssault={bricks=10,bottles=10,berthas=2,bins=0},spawnInterval=0.022,groupDelay=0.24,nextDelay=0.55})
        }
    },

    [3] = {
        BREAK_T = {
            -- TIER III / BREAKTHROUGH / SCENARIUSZ 1
            -- 10 minifal; mini 1-9 = 75% wlasnej grupy, mini 10 = 100% calej fali.
            -- FALA 1
            wave({
                {_random=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=2, london=2, szczur=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=2, szczur=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=3, london=1, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=5, london=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=6, london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=7, london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=8, london=4, _burningBins=3, _burningBinsRandom=true, _burningBinsMinDelay=0.65, _burningBinsMaxDelay=1.25, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=6, ethan=10, london=5, byk=2},
            }, {spawnInterval=0.017,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
            -- FALA 2
            wave({
                {ethan=4, london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=5, london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=5, szczur=4, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=6, london=4, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=6, szczur=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=7, szczur=4, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=8, london=4, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=8, london=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=10, london=5, byk=1, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=7, ethan=10, london=6, byk=2, _burningBins=3, _burningBinsRandom=true, _burningBinsMinDelay=0.55, _burningBinsMaxDelay=1.1},
            }, {spawnInterval=0.015,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
            -- FALA 3
            wave({
                {ethan=5, london=3, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=5, london=4, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=6, szczur=4, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=6, szczur=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=7, london=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=8, szczur=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=9, szczur=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=10, london=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=6, ethan=10, london=6, _afterBombardment={bricks=12,bottles=12,berthas=3,bins=0}, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=8, ethan=12, london=6, byk=3, _burningBins=3, _burningBinsRandom=true, _burningBinsMinDelay=0.5, _burningBinsMaxDelay=1.0},
            }, {spawnInterval=0.013,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
            -- FALA 4
            wave({
                {ethan=4, london=4, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=5, london=4, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=6, szczur=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {ethan=7, szczur=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=8, szczur=6, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=9, szczur=7, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=10, london=7, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=5, ethan=10, szczur=8, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=8, ethan=10, _afterBombardment={bricks=12,bottles=12,berthas=3,bins=0}, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12},
                {fence=12, ethan=14, london=8, byk=4, _burningBins=3, _burningBinsRandom=true, _burningBinsMinDelay=0.5, _burningBinsMaxDelay=1.0},
            }, {spawnInterval=0.013,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true})
        },

        S_RUN = {
            -- TIER III / S_RUN (PAVEL) / SCENARIUSZ 1
            wave({
                {_random=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=2,pavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,pavel=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,pavel=2,ethan=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=4,pavel=5,ethan=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,byk=2,pavel=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,ethan=2,pavel=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,london=5,byk=2,pavel=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=8,london=4,ethan=3,pavel=10,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.65,_burningBinsMaxDelay=1.25}
            }, {spawnInterval=0.017,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
            wave({
                {_random=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=3,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=4,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=4,pavel=5,ethan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=7,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,byk=2,pavel=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,ethan=3,pavel=6,_afterBombardment={bricks=12,bottles=12,berthas=3,bins=0},_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,byk=4,london=5,pavel=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=8,ethan=3,szczur=6,pavel=14,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10}
            }, {spawnInterval=0.015,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
            wave({
                {_random=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=4,szczur=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=4,szczur=5,byk=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=7,pavel=7,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=7,pavel=7,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=7,pavel=7,byk=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=5,pavel=7,byk=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,ethan=3,pavel=7,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,byk=4,pavel=14,_afterBombardment={bricks=12,bottles=12,berthas=3,bins=0},_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=9,ethan=3,szczur=7,pavel=15,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.50,_burningBinsMaxDelay=1.00}
            }, {spawnInterval=0.013,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),
            wave({
                {fence=6,pavel=9,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=4,szczur=5,byk=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,london=10,pavel=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=9,szczur=9,byk=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=7,pavel=14,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=7,pavel=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=6,pavel=10,byk=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=7,pavel=8,szczur=7,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {london=5,szczur=7,ethan=5,byk=3,_afterBombardment={bricks=12,bottles=12,berthas=3,bins=0},_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {fence=10,ethan=5,szczur=8,pavel=16,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.50,_burningBinsMaxDelay=1.00}
            }, {spawnInterval=0.013,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true})
        },

        BULL_COVER = {
            -- TIER III / BULL_COVER / SCENARIUSZ 1
            -- Progres wzgledem aktualnego TIER II:
            -- wiekszy front Byk + Fence, ale bez bezmyslnego spamowania.
            -- FALA 1: wejscie w T3, mocniejsze kliny od M5.
            wave({
                {_random=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {byk=2,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {byk=2,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {byk=2,szczur=2,london=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=5,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullLondon=4,bullSzczur=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=6,bullLondon=5,bullEthan=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=7,bullLondon=6,bullSzczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=7,bullFence=8,bullLondon=6,bullSzczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=8,bullFence=10,bullEthan=3,bullLondon=6,bullSzczur=4,
                 _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.60,_burningBinsMaxDelay=1.15}
            }, {spawnInterval=0.014,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            -- FALA 2: od poczatku wyrazny mur BULL_COVER.
            wave({
                {bullByk=4,bullFence=8,bullLondon=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=8,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=8,bullSzczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=8,bullLondon=4,bullEthan=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=6,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=7,bullLondon=5,bullPavel=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=7,bullFence=8,bullLondon=5,bullSzczur=7,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=8,bullFence=9,bullSzczur=10,bullLondon=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=8,bullFence=10,bullLondon=10,bullSzczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=9,bullFence=12,bullEthan=4,bullLondon=7,bullSzczur=4,
                 _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.05}
            }, {spawnInterval=0.013,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            -- FALA 3: ciezki nacisk i pierwsze mocne bombardowanie.
            wave({
                {bullByk=4,bullFence=4,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullLondon=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=4,bullSzczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=4,bullFence=6,bullLondon=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=6,bullLondon=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=7,bullSzczur=7,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=7,bullFence=8,bullSzczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=8,bullFence=9,bullSzczur=12,bullLondon=10,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=8,bullFence=10,bullLondon=6,bullSzczur=5,
                 _afterBombardment={bricks=12,bottles=12,berthas=3,bins=0},
                 _waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=9,bullFence=12,bullEthan=5,bullPavel=4,bullSzczur=5,
                 _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.50,_burningBinsMaxDelay=1.00}
            }, {spawnInterval=0.012,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true}),

            -- FALA 4: finalny test BULL_COVER T3.
            wave({
                {bullByk=5,bullFence=6,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=7,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=8,bullLondon=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=8,bullSzczur=6,bullPavel=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=5,bullFence=8,bullEthan=4,bullLondon=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=6,bullFence=9,bullSzczur=5,bullPavel=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=8,bullFence=10,bullPavel=4,bullSzczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=8,bullFence=11,bullSzczur=10,bullEthan=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=10,bullFence=12,bullSzczur=8,bullLondon=7,bullEthan=3,bullPavel=5,
                 _afterBombardment={bricks=12,bottles=12,berthas=3,bins=0},
                 _waitForClear=true,_clearRatio=0.75,_clearDelay=0.12},
                {bullByk=12,bullFence=14,bullEthan=5,bullLondon=8,bullSzczur=8,
                 _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.45,_burningBinsMaxDelay=0.90,
                 _afterBombardment={bricks=14,bottles=14,berthas=3,bins=0},
                 _afterEnemyGroups={
                    {bullByk=8,bullFence=8,bullEthan=4,bullLondon=5,bullSzczur=5}
                 }}
            }, {spawnInterval=0.011,groupDelay=0.20,groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true})
        },

        MIX = {
            wave({ {byk=1,pala=1,ethan=1,_waitForClear=true,_clearDelay=0.80}, {pavel=2,london=2,_waitForClear=true,_clearDelay=0.80}, {ethan=2,pavel=1,szczur=1,_waitForClear=true,_clearDelay=0.80} }, {spawnInterval=0.32,groupDelay=0.95}),
            wave({ T('SHIELD_RANGED',2,O(FOLLOW,{_chainImmediate=true,_chainDelay=0.45})), B(5,2,TOGETHER), B(5,5), T('BREAKTHROUGH',2) }),
            wave({
                {fence=12,_waitForClear=false,_delay=0.34},
                MASS({pala=12,szczur=10,pavel=8,ethan=8,london=4,byk=4}, {_waitForClear=true,_clearDelay=0.14})
            }, {preProjectileAssault={bricks=10,bottles=10,berthas=2,bins=0},spawnInterval=0.020,groupDelay=0.22,nextDelay=0.50}),
            wave({
                {fence=15,_waitForClear=false,_delay=0.32,_burningBins=3},
                T('BREAKTHROUGH',3,O(TOGETHER,{_chainImmediate=true,_chainDelay=0.25})),
                MASS({pala=14,szczur=12,pavel=10,ethan=10,london=5,byk=6}, {_waitForClear=true,_clearDelay=0.12})
            }, {preProjectileAssault={bricks=12,bottles=12,berthas=3,bins=0},spawnInterval=0.018,groupDelay=0.20,nextDelay=0.45})
        }
    }
}


-- =========================================================
-- ELITE SCENARIOS | 6 pelnych fal.
-- F1-F4 = dynamiczny MIX z gotowych normalnych scenariuszy tego samego tieru/scenariusza.
-- F5-F6 = stale, recznie balansowane fale ELITE.
-- ELITE na mapie wystepuje tylko w TIER II/III.
-- =========================================================

local function eliteStrictWave(groups, opts)
    local prepared = {}
    for i,g in ipairs(groups or {}) do
        local out = copyPack(g)
        if i < #(groups or {}) then
            out._waitForClear = true
            if out._clearRatio == nil then out._clearRatio = 0.75 end
            if out._clearDelay == nil then out._clearDelay = 0.12 end
        end
        prepared[i] = out
    end

    local waveOpts = {
        spawnInterval = 0.012,
        groupDelay = 0.20,
        groupWaitForClear = true,
        groupClearDelay = 0.12,
        nextDelay = 2.00,
        requireOwnWaveClear = true,
        strictMiniWaves = true
    }
    for k,v in pairs(opts or {}) do waveOpts[k] = v end
    return wave(prepared, waveOpts)
end

local function buildEliteTier2FinalWaves()
    local f5 = eliteStrictWave({
        {byk=3,london=4},
        {ethan=4,szczur=4},
        {bullByk=3,bullFence=4,bullPavel=4},
        {ethan=5,london=4,szczur=4},
        {bullByk=4,bullFence=5,bullLondon=4},
        {fence=5,ethan=6,pavel=5},
        {byk=4,szczur=8,london=5},
        {bullByk=4,bullFence=6,bullPavel=10},
        {ethan=12,london=10,szczur=6,_afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}},
        {bullByk=6,bullFence=8,bullEthan=9,bullLondon=8,bullPavel=8,
            _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10}
    }, {spawnInterval=0.011})

    local f6 = eliteStrictWave({
        {bullByk=4,bullFence=4,bullLondon=4},
        {ethan=6,szczur=6},
        {bullByk=4,bullFence=5,bullPavel=5},
        {london=8,szczur=8},
        {bullByk=5,bullFence=6,bullEthan=4},
        {fence=6,ethan=6,pavel=6},
        {byk=5,london=8,szczur=8},
        {bullByk=5,bullFence=7,bullPavel=8,_afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}},
        {ethan=8,london=8,szczur=6,_afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}},
        {bullByk=6,bullFence=7,bullEthan=7,bullLondon=7,bullSzczur=5,bullPavel=7,
            _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.50,_burningBinsMaxDelay=1.00}
    }, {spawnInterval=0.010})

    return f5, f6
end

local function buildEliteTier3FinalWaves()
    local f5 = eliteStrictWave({
        {byk=4,london=5},
        {ethan=6,szczur=6},
        {bullByk=4,bullFence=5,bullPavel=5},
        {ethan=7,london=6,szczur=6},
        {bullByk=5,bullFence=6,bullLondon=5},
        {fence=6,ethan=8,pavel=6},
        {byk=5,szczur=10,london=6},
        {bullByk=5,bullFence=7,bullPavel=10,_afterBombardment={bricks=12,bottles=12,berthas=3,bins=0}},
        {ethan=14,london=12,szczur=10,_afterBombardment={bricks=12,bottles=12,berthas=3,bins=0}},
        {bullByk=7,bullFence=9,bullEthan=12,bullLondon=10,bullPavel=10,
            _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.50,_burningBinsMaxDelay=0.95}
    }, {spawnInterval=0.009})

    local f6 = eliteStrictWave({
        {bullByk=5,bullFence=5,bullLondon=5},
        {ethan=8,szczur=8},
        {bullByk=5,bullFence=6,bullPavel=6},
        {london=10,szczur=10},
        {bullByk=6,bullFence=7,bullEthan=6},
        {fence=7,ethan=8,pavel=8},
        {byk=6,london=10,szczur=10},
        {bullByk=6,bullFence=8,bullPavel=10,_afterBombardment={bricks=12,bottles=12,berthas=3,bins=0}},
        {ethan=12,london=12,szczur=10,_afterBombardment={bricks=12,bottles=12,berthas=3,bins=0}},
        {bullByk=7,bullFence=9,bullEthan=10,bullLondon=10,bullSzczur=8,bullPavel=10,
            _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.45,_burningBinsMaxDelay=0.90}
    }, {spawnInterval=0.008})

    return f5, f6
end

function buildEliteScenario(tier, mapColumn)
    local tierNumber = math.max(1, math.min(3, math.floor(tonumber(tier) or 1)))
    local column = math.floor(tonumber(mapColumn) or (tierNumber * 4))
    local waves = {}
    local plan = {}

    -- F1-F4: identyczna zasada jak MIX. Losujemy CALA rodzine dla pelnej fali,
    -- ale zawsze z wlasciwego tieru i wlasciwego scenariusza kolumnowego.
    if buildMixedNormalFightScenario then
        local mixed, mixedPlan = buildMixedNormalFightScenario(tierNumber, column)
        for i=1,4 do
            if mixed and mixed[i] then waves[i] = mixed[i] end
            if mixedPlan then plan[i] = mixedPlan[i] end
        end
    end

    -- Awaryjny fallback, gdyby dynamiczny MIX nie byl dostepny.
    if not waves[1] then
        local fallback = getNormalFightScenario and getNormalFightScenario(tierNumber, 'BREAK_T', column) or nil
        for i=1,4 do
            if fallback and fallback[i] then
                waves[i] = fallback[i]
                plan[i] = 'BREAK_T'
            end
        end
    end

    if tierNumber >= 3 then
        waves[5], waves[6] = buildEliteTier3FinalWaves()
    else
        -- ELITE normalnie zaczyna sie dopiero w TIER II; TIER I korzysta tu z T2 jako bezpiecznego fallbacku.
        waves[5], waves[6] = buildEliteTier2FinalWaves()
    end

    return waves, plan
end

local NORMAL_ENEMY_COUNT_KEYS = {
    pala=true, pavel=true, szczur=true, byk=true, ethan=true, london=true,
    fence=true, fencePavel=true,
    bullByk=true, bullFence=true, bullEthan=true, bullLondon=true,
    bullPala=true, bullSzczur=true, bullPavel=true,
    _random=true
}

local function copyScenarioWithCountScale(src, scale)
    if type(src) ~= 'table' then return src end
    scale = tonumber(scale) or 1
    local out = {}
    for k,v in pairs(src) do
        if type(v) == 'table' then
            out[k] = copyScenarioWithCountScale(v, scale)
        elseif type(v) == 'number' and NORMAL_ENEMY_COUNT_KEYS[k] then
            out[k] = math.max(0, math.floor(v * scale + 0.5))
        else
            out[k] = v
        end
    end
    if src._tactic and math.abs(scale - 1) > 0.0001 then
        out._countScale = scale
    end
    return out
end

local function applyTier1BreakthroughStrength2(scenario)
    local out = copyScenarioWithCountScale(scenario, 1.0)
    if type(out) ~= "table" then return out end

    -- FALA 1: identyczna jak sila 1.

    -- FALA 2: mini 1-7 bez zmian; 8-10 mocniejsze Fence/Ethan.
    if out[2] and out[2].groups then
        out[2].groups[8]  = {fence=5, ethan=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12}
        out[2].groups[9]  = {fence=5, ethan=5, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12}
        out[2].groups[10] = {fence=5, ethan=10, london=5, byk=2}
    end

    -- FALA 3: pierwsze 5 bez zmian; druga polowa mocniej Ethan/Fence/Byk.
    if out[3] and out[3].groups then
        out[3].groups[6]  = {fence=2, ethan=6, byk=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12}
        out[3].groups[7]  = {fence=2, ethan=7, byk=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12}
        out[3].groups[8]  = {fence=2, ethan=7, byk=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12}
        out[3].groups[9]  = {fence=4, ethan=8, byk=2, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12}
        out[3].groups[10] = {fence=4, ethan=10, london=3, byk=2}
    end

    -- FALA 4: tylko mini 9 mocniejsza; mini 10 zostaje bez zmian.
    if out[4] and out[4].groups then
        out[4].groups[9] = {fence=6, ethan=8, _waitForClear=true, _clearRatio=0.75, _clearDelay=0.12}
    end

    return out
end


local function applyTier1SRunScenario2(scenario)
    local out = copyScenarioWithCountScale(scenario, 1.0)
    if type(out) ~= "table" then return out end

    -- FALA 1: spokojny poczatek, mocniej od mini 7.
    if out[1] and out[1].groups then
        local g = out[1].groups
        g[7]  = {fence=3,byk=2,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[8]  = {fence=3,ethan=4,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[9]  = {fence=3,london=4,byk=2,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[10] = {fence=6,london=3,ethan=3,pavel=7}
    end

    -- FALA 2: wiecej Pawla i mocniejsza oslona Fence/Byk.
    if out[2] and out[2].groups then
        local g = out[2].groups
        g[4]  = {fence=6,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[5]  = {london=3,pavel=3,ethan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[6]  = {fence=4,pavel=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[7]  = {london=6,szczur=6,byk=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[8]  = {fence=6,pavel=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[9]  = {london=6,szczur=7,byk=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[10] = {fence=6,ethan=4,szczur=4,pavel=10}
    end

    -- FALA 3: od mini 4 dokladamy Pawla, koncowka mocniejsza.
    if out[3] and out[3].groups then
        local g = out[3].groups
        g[4]  = {fence=6,pavel=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[5]  = {szczur=6,london=6,ethan=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[6]  = {fence=6,pavel=5,byk=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[7]  = {fence=3,pavel=5,byk=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[8]  = {szczur=10,london=10,ethan=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[9]  = {fence=4,byk=5,pavel=11,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[10] = {fence=7,ethan=4,szczur=6,pavel=11}
    end

    -- FALA 4: mocniejsza druga polowa i final.
    if out[4] and out[4].groups then
        local g = out[4].groups
        g[4]  = {fence=6,pavel=10,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[5]  = {fence=6,pavel=10,london=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[6]  = {fence=6,pavel=8,byk=4,szczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[7]  = {london=10,szczur=10,byk=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[8]  = {fence=6,pavel=8,byk=4,szczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[9]  = {szczur=12,pavel=10,byk=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[10] = {fence=10,pavel=15,szczur=15,london=10,ethan=2}
    end

    return out
end


local function applyTier2SRunScenario2(scenario)
    local out = copyScenarioWithCountScale(scenario, 1.0)
    if type(out) ~= "table" then return out end
    local sets = {
      [1]={{1,{_random=2}},{2,{london=2,pavel=2}},{3,{london=2,pavel=2,ethan=1}},{4,{london=2,pavel=3,ethan=1}},{5,{london=4,pavel=4,ethan=1}},{6,{fence=4,pavel=4}},{7,{fence=4,byk=2,pavel=4}},{8,{fence=4,ethan=2,pavel=5}},{9,{fence=4,london=4,byk=2,pavel=5}},{10,{fence=7,london=4,ethan=2,pavel=9,_burningBins=2,_burningBinsLead=2.0,_burningBinsBetween=0.08}}},
      [2]={{2,{london=2,pavel=3}},{3,{london=3,pavel=4}},{4,{fence=6,pavel=5}},{5,{london=4,pavel=4,ethan=2}},{6,{fence=5,pavel=6}},{7,{london=6,szczur=6,byk=2}},{8,{fence=6,pavel=5,_afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}}},{9,{london=6,szczur=7,byk=3}},{10,{fence=7,ethan=2,szczur=5,pavel=12,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10}}},
      [3]={{2,{london=3,szczur=4}},{3,{london=4,szczur=4,byk=1}},{4,{fence=6,pavel=6}},{5,{szczur=6,london=6,ethan=2}},{6,{fence=6,pavel=6,byk=2}},{7,{fence=4,pavel=6,byk=3}},{8,{szczur=10,london=10,ethan=5}},{9,{fence=5,byk=4,pavel=12,_afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}}},{10,{fence=8,ethan=3,szczur=6,pavel=13,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10}}},
      [4]={{1,{fence=5,pavel=8}},{2,{london=4,szczur=4,byk=3}},{3,{fence=5,london=9,pavel=5}},{4,{london=8,szczur=8,byk=3}},{5,{fence=7,pavel=12}},{6,{fence=7,pavel=6}},{7,{london=10,szczur=10,byk=3}},{8,{fence=6,pavel=6,szczur=6}},{9,{szczur=12,pavel=10,byk=5,_afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}}},{10,{fence=8,ethan=4,szczur=6,pavel=14,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10}}}
    }
    for wi,changes in pairs(sets) do if out[wi] and out[wi].groups then for _,it in ipairs(changes) do local i,g=it[1],it[2]; if i<10 then g._waitForClear=true; g._clearRatio=0.75; g._clearDelay=0.12 end; out[wi].groups[i]=g end end end
    return out
end

local function applyTier3SRunScenario2(scenario)
    local out = copyScenarioWithCountScale(scenario, 1.0)
    if type(out) ~= "table" then return out end
    local sets = {
      [1]={{1,{_random=3}},{2,{london=2,pavel=2}},{3,{london=3,pavel=2}},{4,{london=4,pavel=2,ethan=1}},{5,{london=5,pavel=5,ethan=1}},{6,{fence=5,pavel=5}},{7,{fence=5,byk=3,pavel=5}},{8,{fence=5,ethan=3,pavel=6}},{9,{fence=5,london=5,byk=3,pavel=7}},{10,{fence=8,london=5,ethan=3,pavel=11,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.65,_burningBinsMaxDelay=1.25}}},
      [2]={{2,{london=3,pavel=4}},{3,{london=4,pavel=5}},{4,{fence=7,pavel=6}},{5,{london=5,pavel=5,ethan=2}},{6,{fence=6,pavel=8}},{7,{london=8,szczur=8,byk=3}},{8,{fence=7,pavel=7,_afterBombardment={bricks=12,bottles=12,berthas=3,bins=0}}},{9,{london=8,szczur=9,byk=4}},{10,{fence=9,ethan=3,szczur=7,pavel=15,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10}}},
      [3]={{2,{london=4,szczur=5}},{3,{london=5,szczur=5,byk=2}},{4,{fence=7,pavel=8}},{5,{szczur=8,london=8,ethan=3}},{6,{fence=7,pavel=8,byk=3}},{7,{fence=5,pavel=8,byk=4}},{8,{szczur=12,london=12,ethan=5}},{9,{fence=6,byk=5,pavel=15,_afterBombardment={bricks=12,bottles=12,berthas=3,bins=0}}},{10,{fence=10,ethan=4,szczur=8,pavel=16,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.50,_burningBinsMaxDelay=1.00}}},
      [4]={{1,{fence=7,pavel=10}},{2,{london=5,szczur=5,byk=4}},{3,{fence=6,london=11,pavel=7}},{4,{london=10,szczur=10,byk=4}},{5,{fence=8,pavel=15}},{6,{fence=8,pavel=9}},{7,{london=12,szczur=12,byk=4}},{8,{fence=7,pavel=9,szczur=8}},{9,{szczur=14,pavel=12,byk=6,_afterBombardment={bricks=12,bottles=12,berthas=3,bins=0}}},{10,{fence=11,ethan=5,szczur=9,pavel=18,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.50,_burningBinsMaxDelay=1.00}}}
    }
    for wi,changes in pairs(sets) do if out[wi] and out[wi].groups then for _,it in ipairs(changes) do local i,g=it[1],it[2]; if i<10 then g._waitForClear=true; g._clearRatio=0.75; g._clearDelay=0.12 end; out[wi].groups[i]=g end end end
    return out
end

local function applyTier2BreakthroughScenario2(scenario)
    local out = copyScenarioWithCountScale(scenario, 1.0)
    if type(out) ~= "table" then return out end

    if out[1] and out[1].groups then
        local g = out[1].groups
        g[1]  = {_random=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[2]  = {ethan=2,szczur=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[3]  = {london=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[4]  = {ethan=2,szczur=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[5]  = {ethan=4,szczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[6]  = {fence=4,ethan=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[7]  = {fence=4,ethan=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[8]  = {fence=2,ethan=2,szczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[9]  = {ethan=6,szczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12,_burningBins=2,_burningBinsLead=2.0,_burningBinsBetween=0.08}
        g[10] = {fence=4,ethan=4,szczur=4,london=4,_burningBins=2,_burningBinsLead=2.0,_burningBinsBetween=0.08}
    end

    if out[2] and out[2].groups then
        local g = out[2].groups
        g[4] = {ethan=4,london=4,szczur=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[5] = {ethan=3,byk=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[6] = {ethan=3,london=3,byk=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[8] = {fence=5,ethan=7,szczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12,_afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}}
    end

    if out[3] and out[3].groups then
        local g = out[3].groups
        g[4] = {fence=2,ethan=4,szczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[5] = {fence=2,ethan=5,szczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[6] = {fence=2,ethan=6,szczur=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[7] = {fence=2,ethan=7,szczur=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
    end

    if out[4] and out[4].groups then
        local g = out[4].groups
        g[6] = {fence=3,ethan=7,szczur=7,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[7] = {fence=4,ethan=8,szczur=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[8] = {fence=4,ethan=8,szczur=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[9] = {fence=4,ethan=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12,_afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}}
        g[10] = {fence=10,ethan=12,london=8,szczur=8,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10}
    end

    return out
end

local function applyTier3BreakthroughScenario2(scenario)
    local out = copyScenarioWithCountScale(scenario, 1.0)
    if type(out) ~= "table" then return out end

    if out[1] and out[1].groups then
        local g=out[1].groups
        g[1]  = {london=2,_random=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[2]  = {ethan=2,szczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[3]  = {london=2,szczur=1,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[4]  = {ethan=2,szczur=2,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[5]  = {fence=5,ethan=4,szczur=3,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[6]  = {fence=5,ethan=5,szczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[7]  = {fence=5,ethan=6,szczur=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[8]  = {fence=5,ethan=6,szczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[9]  = {fence=5,ethan=8,szczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.65,_burningBinsMaxDelay=1.25}
        g[10] = {fence=7,ethan=8,london=5,szczur=6}
    end

    if out[2] and out[2].groups then
        local g=out[2].groups
        g[1]  = {ethan=4,szczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[2]  = {ethan=5,szczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[3]  = {ethan=5,london=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[4]  = {ethan=6,szczur=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[5]  = {fence=5,ethan=6,szczur=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[6]  = {fence=5,ethan=7,london=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[7]  = {fence=5,ethan=8,szczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[8]  = {fence=5,ethan=8,szczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[9]  = {fence=6,ethan=9,london=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[10] = {fence=8,ethan=10,london=5,szczur=6,byk=2,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10}
    end

    if out[3] and out[3].groups then
        local g=out[3].groups
        g[1]  = {ethan=5,szczur=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[2]  = {ethan=5,szczur=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[3]  = {ethan=6,london=4,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[4]  = {ethan=6,szczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[5]  = {fence=5,ethan=7,szczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[6]  = {fence=5,ethan=8,szczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[7]  = {fence=5,ethan=9,london=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[8]  = {fence=5,ethan=10,szczur=7,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[9]  = {fence=7,ethan=10,szczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12,_afterBombardment={bricks=12,bottles=12,berthas=3,bins=0}}
        g[10] = {fence=9,ethan=12,london=6,szczur=6,byk=2,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.50,_burningBinsMaxDelay=1.00}
    end

    if out[4] and out[4].groups then
        local g=out[4].groups
        g[1]  = {ethan=5,szczur=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[2]  = {ethan=5,london=5,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[3]  = {ethan=6,szczur=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[4]  = {ethan=7,london=6,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[5]  = {fence=5,ethan=8,szczur=7,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[6]  = {fence=5,ethan=9,szczur=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[7]  = {fence=5,ethan=10,london=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[8]  = {fence=6,ethan=10,szczur=8,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12}
        g[9]  = {fence=8,ethan=10,_waitForClear=true,_clearRatio=0.75,_clearDelay=0.12,_afterBombardment={bricks=12,bottles=12,berthas=3,bins=0}}
        g[10] = {fence=12,ethan=14,london=8,szczur=8,byk=3,_burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.50,_burningBinsMaxDelay=1.00}
    end

    return out
end

local function applyTier1BullCoverScenario1FinalGrouping(scenario)
    if type(scenario) == "table" and scenario[4] then
        scenario[4].keepChainedMiniNumber = true
    end
    return scenario
end

local function applyTier1BullCoverScenario2(scenario)
    -- S2 startuje jako pelna kopia aktualnego S1.
    -- Zmieniamy tylko wskazane minifale / rdzen CLEAN.
    local out = copyScenarioWithCountScale(scenario, 1.0)
    if type(out) ~= "table" then return out end

    local function strict(g, isLast)
        if not isLast then
            g._waitForClear = true
            g._clearRatio = 0.75
            g._clearDelay = 0.12
        end
        return g
    end

    ------------------------------------------------
    -- FALA 1
    -- 1:1 z aktualnym S1.
    ------------------------------------------------

    ------------------------------------------------
    -- FALA 2
    -- S1 bazowo: M2-M10 = 4+4.
    -- S2: M8-M10 podnosimy do CLEAN 5+5.
    ------------------------------------------------
    if out[2] and out[2].groups then
        local g = out[2].groups

        g[8] = strict({
            bullByk=5,
            bullFence=5,
            bullSzczur=6,
            bullLondon=4
        }, false)

        g[9] = strict({
            bullByk=5,
            bullFence=5,
            bullLondon=6,
            bullSzczur=6
        }, false)

        g[10] = strict({
            bullByk=5,
            bullFence=5,
            bullLondon=6,
            bullSzczur=6,
            bullEthan=2,
            bullPavel=2
        }, true)
    end

    ------------------------------------------------
    -- FALA 3
    -- S1 bazowo: M1-M7 = 5+5, M8-M9 = 6+6, M10 = 7+7.
    -- S2: M8-M9 = 7+7, M10 = 8+8.
    ------------------------------------------------
    if out[3] and out[3].groups then
        local g = out[3].groups

        g[8] = strict({
            bullByk=7,
            bullFence=7,
            bullSzczur=8,
            bullLondon=8
        }, false)

        g[9] = strict({
            bullByk=7,
            bullFence=7,
            bullSzczur=8,
            bullLondon=6,
            bullEthan=2,
            bullPavel=2,
            _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}
        }, false)

        g[10] = strict({
            bullByk=8,
            bullFence=8,
            bullLondon=6,
            bullSzczur=6,
            bullEthan=3,
            bullPavel=2,
            _burningBins=3,
            _burningBinsRandom=true,
            _burningBinsMinDelay=0.55,
            _burningBinsMaxDelay=1.10
        }, true)
    end

    ------------------------------------------------
    -- FALA 4
    -- S1 bazowo: M1-M7 = 6+6, M8-M9 = 8+8, M10 = 10+10.
    --
    -- S2:
    -- M6-M7 = 7+7
    -- M8 = 8+8 + 2 zwykle Byk luzem
    -- M9 = 9+9
    -- M10 = 10+10 + horda + smietniki
    --       -> bombardowanie
    --       -> 10 Byk
    --       -> 8 London + 3 Ethan + 3 Pavel
    ------------------------------------------------
    if out[4] and out[4].groups then
        local g = out[4].groups

        g[6] = strict({
            bullByk=7,
            bullFence=7,
            bullSzczur=8,
            bullLondon=6,
            bullEthan=2
        }, false)

        g[7] = strict({
            bullByk=7,
            bullFence=7,
            bullLondon=8,
            bullSzczur=8,
            bullPavel=2
        }, false)

        g[8] = strict({
            bullByk=8,
            bullFence=8,
            bullSzczur=8,
            bullLondon=6,
            byk=2
        }, false)

        g[9] = strict({
            bullByk=9,
            bullFence=9,
            bullSzczur=8,
            bullLondon=8,
            bullEthan=2,
            bullPavel=2,
            _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}
        }, false)

        g[10] = strict({
            bullByk=10,
            bullFence=10,
            bullSzczur=8,
            bullLondon=8,
            bullEthan=3,
            bullPavel=3,

            _burningBins=3,
            _burningBinsRandom=true,
            _burningBinsMinDelay=0.50,
            _burningBinsMaxDelay=1.00,

            _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0},

            _afterEnemyGroups={
                {
                    bullByk=10,
                    _immediateAfterSpawn=true
                },
                {
                    bullLondon=8,
                    bullEthan=3,
                    bullPavel=3,
                    _immediateAfterSpawn=true
                }
            }
        }, true)

        -- Wszystkie dopisane grupy finalu nadal sa logicznie M10.
        out[4].keepChainedMiniNumber = true
    end

    return out
end

local function applyTier2BullCoverScenario2(scenario)
    -- S2 = kopia nowego TIER II / S1, ale mocniejsza od FALI 2.
    -- Wszystkie glowne Byk/Fence pozostaja bull* = CLEAN/BULL_COVER.
    local out = copyScenarioWithCountScale(scenario, 1.0)
    if type(out) ~= "table" then return out end

    local function strict(g, isLast)
        if not isLast then
            g._waitForClear = true
            g._clearRatio = 0.75
            g._clearDelay = 0.12
        end
        return g
    end

    ------------------------------------------------
    -- FALA 1
    -- Bez zmian wzgledem S1.
    ------------------------------------------------

    ------------------------------------------------
    -- FALA 2
    -- Od M3: +2 Byk wszedzie, gdzie sa Byki.
    -- M9 + bombardowanie.
    -- M10 + 3 losowe/staggered Burning Bin.
    ------------------------------------------------
    if out[2] and out[2].groups then
        local g = out[2].groups

        g[3] = strict({bullFence=4,bullByk=12},false)
        g[4] = strict({bullFence=4,bullByk=14},false)
        g[5] = strict({bullFence=4,bullByk=14},false)
        g[6] = strict({bullFence=4,bullByk=16},false)
        g[7] = strict({bullFence=6,bullByk=14},false)

        g[8] = strict({
            bullFence=5,bullByk=14,
            bullSzczur=6,bullLondon=4
        },false)

        g[9] = strict({
            bullFence=6,bullByk=14,
            bullLondon=6,bullSzczur=6,
            _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}
        },false)

        g[10] = strict({
            bullFence=5,bullByk=14,
            bullLondon=6,bullSzczur=6,bullPavel=2,
            _burningBins=3,_burningBinsRandom=true,
            _burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10
        },true)
    end

    ------------------------------------------------
    -- FALA 3
    -- Kazda minifala z Byk/Fence dostaje +2 Byk +2 Fence.
    ------------------------------------------------
    if out[3] and out[3].groups then
        local g = out[3].groups

        g[1] = strict({bullByk=7,bullFence=7,bullLondon=2},false)
        g[2] = strict({bullByk=7,bullFence=7,bullLondon=4},false)
        g[3] = strict({bullByk=7,bullFence=7,bullSzczur=4,bullLondon=2},false)
        g[4] = strict({bullByk=7,bullFence=7,bullLondon=4,bullSzczur=4},false)
        g[5] = strict({bullByk=7,bullFence=7,bullLondon=6,bullSzczur=4},false)
        g[6] = strict({bullByk=7,bullFence=7,bullSzczur=6,bullLondon=4,bullEthan=4},false)
        g[7] = strict({bullFence=6,bullByk=12,bullLondon=6},false)
        g[8] = strict({bullFence=7,bullByk=14,bullSzczur=8,bullLondon=8},false)

        g[9] = strict({
            bullFence=8,bullByk=14,bullLondon=6,bullEthan=8,
            _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0},
            _afterEnemyGroups={
                {byk=6,_immediateAfterSpawn=true}
            }
        },false)

        g[10] = strict({
            bullFence=10,bullByk=22
        },true)
    end

    ------------------------------------------------
    -- FALA 4
    -- Kazda minifala z Byk/Fence dostaje +2 Byk +2 Fence.
    ------------------------------------------------
    if out[4] and out[4].groups then
        local g = out[4].groups

        g[1] = strict({bullByk=8,bullFence=8,bullLondon=4},false)
        g[2] = strict({bullByk=8,bullFence=8,bullLondon=4,bullSzczur=4},false)
        g[3] = strict({bullByk=8,bullFence=8,bullLondon=6,bullSzczur=4},false)
        g[4] = strict({bullByk=8,bullFence=8,bullLondon=6,bullSzczur=6},false)
        g[5] = strict({bullByk=8,bullFence=8,bullLondon=6,bullSzczur=6,bullEthan=2},false)
        g[6] = strict({bullFence=8,bullByk=8,bullSzczur=8,bullLondon=6,bullEthan=2},false)
        g[7] = strict({bullFence=8,bullByk=14,bullLondon=8},false)

        g[8] = strict({
            bullFence=8,bullByk=16,bullSzczur=8,bullLondon=2,
            _afterEnemyGroups={
                {byk=2,_immediateAfterSpawn=true}
            }
        },false)

        g[9] = strict({
            bullFence=12,bullByk=22,bullSzczur=8,bullLondon=6,bullEthan=5,
            _afterBombardment={bricks=10,bottles=10,berthas=2,bins=0}
        },false)

        g[10] = strict({
            bullFence=17,bullByk=27,
            _burningBins=4,_burningBinsRandom=true,
            _burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.10
        },true)
    end

    return out
end

local function applyTier3BullCoverScenario2(scenario)
    local out = copyScenarioWithCountScale(scenario, 1.0)
    if type(out) ~= "table" then return out end

    -- TIER III / BULL_COVER / SCENARIUSZ 2
    -- Ten sam rdzen co S1, ale od srodka kazdej fali wiecej szybkiego wsparcia,
    -- grubsze mury i mocniejsza koncowka. Statystyki enemy pozostaja te same.
    local sets = {
        [1]={
            {5,{bullByk=5,bullFence=6,bullLondon=5}},
            {6,{bullByk=5,bullFence=5,bullLondon=5,bullSzczur=4}},
            {7,{bullByk=6,bullFence=7,bullLondon=6,bullEthan=4}},
            {8,{bullByk=7,bullFence=8,bullLondon=6,bullSzczur=5}},
            {9,{bullByk=8,bullFence=9,bullLondon=7,bullSzczur=5}},
            {10,{bullByk=9,bullFence=11,bullEthan=4,bullLondon=7,bullSzczur=5,
                 _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.55,_burningBinsMaxDelay=1.05}}
        },

        [2]={
            {5,{bullByk=6,bullFence=7,bullLondon=5}},
            {6,{bullByk=7,bullFence=8,bullLondon=6,bullPavel=3}},
            {7,{bullByk=8,bullFence=9,bullLondon=6,bullSzczur=8}},
            {8,{bullByk=9,bullFence=10,bullSzczur=12,bullLondon=10}},
            {9,{bullByk=9,bullFence=11,bullLondon=11,bullSzczur=6,bullEthan=2}},
            {10,{bullByk=10,bullFence=13,bullEthan=5,bullLondon=8,bullSzczur=6,bullPavel=2,
                 _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.50,_burningBinsMaxDelay=0.95}}
        },

        [3]={
            {5,{bullByk=6,bullFence=7,bullLondon=4,bullSzczur=3}},
            {6,{bullByk=6,bullFence=8,bullSzczur=9,bullLondon=3}},
            {7,{bullByk=8,bullFence=9,bullSzczur=8,bullLondon=4}},
            {8,{bullByk=9,bullFence=10,bullSzczur=14,bullLondon=11}},
            {9,{bullByk=9,bullFence=11,bullLondon=7,bullSzczur=7,bullEthan=2,
                _afterBombardment={bricks=14,bottles=14,berthas=3,bins=0}}},
            {10,{bullByk=10,bullFence=13,bullEthan=6,bullPavel=5,bullSzczur=7,bullLondon=5,
                 _burningBins=3,_burningBinsRandom=true,_burningBinsMinDelay=0.45,_burningBinsMaxDelay=0.90}}
        },

        [4]={
            {5,{bullByk=6,bullFence=9,bullEthan=5,bullLondon=5}},
            {6,{bullByk=7,bullFence=10,bullSzczur=7,bullLondon=4,bullPavel=4}},
            {7,{bullByk=9,bullFence=11,bullSzczur=8,bullLondon=6,bullPavel=5}},
            {8,{bullByk=9,bullFence=12,bullSzczur=12,bullLondon=8,bullEthan=4}},
            {9,{bullByk=11,bullFence=14,bullSzczur=10,bullLondon=9,bullEthan=4,bullPavel=6,
                _afterBombardment={bricks=14,bottles=14,berthas=3,bins=0}}},
            {10,{bullByk=13,bullFence=16,bullEthan=6,bullLondon=10,bullSzczur=10,bullPavel=3,
                 _burningBins=4,_burningBinsRandom=true,_burningBinsMinDelay=0.40,_burningBinsMaxDelay=0.85,
                 _afterBombardment={bricks=16,bottles=16,berthas=4,bins=0},
                 _afterEnemyGroups={
                    {bullByk=9,bullFence=10,bullEthan=5,bullLondon=6,bullSzczur=6,bullPavel=2}
                 }}}
        }
    }

    for wi,changes in pairs(sets) do
        if out[wi] and out[wi].groups then
            for _,it in ipairs(changes) do
                local i,g=it[1],it[2]
                if i<10 then
                    g._waitForClear=true
                    g._clearRatio=0.75
                    g._clearDelay=0.12
                end
                out[wi].groups[i]=g
            end
        end
    end

    return out
end

local MIX_SOURCE_FAMILIES = { 'BREAK_T', 'S_RUN', 'BULL_COVER' }

function buildMixedNormalFightScenario(tier, mapColumn)
    local tierNumber = math.max(1, math.min(3, math.floor(tonumber(tier) or 1)))
    local column = math.floor(tonumber(mapColumn) or 1)
    local waves = {}
    local plan = {}

    -- MIX losuje raz na start areny CALA rodzine dla kazdej pelnej fali.
    -- Nie mieszamy minifal. Numer fali pozostaje ten sam: F1 bierze F1, itd.
    for waveIndex = 1, 4 do
        local family = MIX_SOURCE_FAMILIES[math.random(1, #MIX_SOURCE_FAMILIES)]
        local source = getNormalFightScenario(tierNumber, family, column)
        if source and source[waveIndex] then
            waves[waveIndex] = copyScenarioWithCountScale(source[waveIndex], 1.0)
            plan[waveIndex] = family
        end
    end

    -- Awaryjnie uzupelnij ewentualny brak fala z BREAKTHROUGH tego samego tieru/scenariusza.
    if #waves < 4 then
        local fallback = getNormalFightScenario(tierNumber, 'BREAK_T', column)
        for waveIndex = 1, 4 do
            if not waves[waveIndex] and fallback and fallback[waveIndex] then
                waves[waveIndex] = copyScenarioWithCountScale(fallback[waveIndex], 1.0)
                plan[waveIndex] = 'BREAK_T'
            end
        end
    end

    return waves, plan
end

function getNormalFightScenario(tier, family, mapColumn)
    local tierNumber = math.max(1, math.min(3, math.floor(tonumber(tier) or 1)))
    local column = math.floor(tonumber(mapColumn) or 1)

    -- MIX nie ma wlasnych fal: kazda arena sklada sie z 4 pelnych fal
    -- losowanych z gotowych BREAK_T / S_RUN / BULL_COVER tego samego tieru i scenariusza.
    if family == 'MIX' then
        local mixed = buildMixedNormalFightScenario(tierNumber, column)
        return mixed
    end

    local t = NORMAL_FIGHT_SCENARIOS[tierNumber]
    local scenario = t and t[family] or nil
    if not scenario then return nil end

    local withinTier = ((column - 1) % 4) + 1

    if family == 'BREAK_T' then
        -- Kazdy tier ma dwa recznie balansowane scenariusze:
        -- kolumny 1-2 = scenariusz 1, kolumny 3-4 = scenariusz 2.
        if withinTier >= 3 then
            if tierNumber == 1 then
                return applyTier1BreakthroughStrength2(scenario)
            elseif tierNumber == 2 then
                return applyTier2BreakthroughScenario2(scenario)
            elseif tierNumber == 3 then
                return applyTier3BreakthroughScenario2(scenario)
            end
        end
    elseif family == 'S_RUN' then
        -- Kazdy tier S_RUN: kolumny 1-2 = scenariusz 1, kolumny 3-4 = scenariusz 2.
        if withinTier >= 3 then
            if tierNumber == 1 then return applyTier1SRunScenario2(scenario)
            elseif tierNumber == 2 then return applyTier2SRunScenario2(scenario)
            elseif tierNumber == 3 then return applyTier3SRunScenario2(scenario) end
        end
    elseif family == 'BULL_COVER' then
        -- BULL_COVER: kolumny 1-2 = scenariusz 1, kolumny 3-4 = scenariusz 2.
        if withinTier >= 3 then
            if tierNumber == 1 then return applyTier1BullCoverScenario2(scenario)
            elseif tierNumber == 2 then return applyTier2BullCoverScenario2(scenario)
            elseif tierNumber == 3 then return applyTier3BullCoverScenario2(scenario) end
        end
    end

    return copyScenarioWithCountScale(scenario, 1.0)
end

function getNormalFightScenarioFamilies()
    return { 'BREAK_T', 'S_RUN', 'BULL_COVER', 'MIX' }
end

-- =========================================================
-- ZINTEGROWANY EARLY BALANCE (dawny osobny plik)
-- =========================================================
------------------------------------------------
-- HELPERY
------------------------------------------------

local function strictMini(group)
    local out = {}

    for k,v in pairs(group or {}) do
        out[k] = v
    end

    out._waitForClear = true
    out._clearRatio = 0.75
    out._clearDelay = 0.12

    return out
end


local function setFirstFour(wave1, g1, g2, g3, g4)

    if
        type(wave1) ~= "table"
        or type(wave1.groups) ~= "table"
    then
        return
    end

    wave1.groups[1] = strictMini(g1)
    wave1.groups[2] = strictMini(g2)
    wave1.groups[3] = strictMini(g3)
    wave1.groups[4] = strictMini(g4)
end


local function scenarioNumberFromColumn(mapColumn)

    local column =
        math.floor(
            tonumber(mapColumn)
            or 1
        )

    local withinTier =
        ((column - 1) % 4) + 1

    if withinTier >= 3 then
        return 2
    end

    return 1
end


------------------------------------------------
-- TIER II
------------------------------------------------

local function applyTier2Scenario1(family, scenario)

    if
        not scenario
        or not scenario[1]
    then
        return
    end

    if family == "BREAK_T" then

        -- 1) 2 losowe
        -- 2) 2 Ethan + 1 London
        -- 3) 3 London
        -- 4) 3 Ethan + 1 London
        setFirstFour(
            scenario[1],
            {
                _random = 2
            },
            {
                ethan = 2,
                london = 1
            },
            {
                london = 3
            },
            {
                ethan = 3,
                london = 1
            }
        )

    elseif family == "S_RUN" then

        -- 1) 3 losowe
        -- 2) 2 London + 1 Pavel
        -- 3) 2 London + 1 Pavel
        -- 4) 2 London + 2 Pavel
        setFirstFour(
            scenario[1],
            {
                _random = 3
            },
            {
                london = 2,
                pavel = 1
            },
            {
                london = 2,
                pavel = 1
            },
            {
                london = 2,
                pavel = 2
            }
        )

    elseif family == "BULL_COVER" then

        -- 1) 2 losowe
        -- 2) 2 Byk
        -- 3) 2 Byk + 1 London
        -- 4) 2 Byk + 2 Szczur
        setFirstFour(
            scenario[1],
            {
                _random = 2
            },
            {
                byk = 2
            },
            {
                byk = 2,
                london = 1
            },
            {
                byk = 2,
                szczur = 2
            }
        )
    end
end


local function applyTier2Scenario2(family, scenario)

    if
        not scenario
        or not scenario[1]
    then
        return
    end

    if family == "BREAK_T" then

        -- 1) 3 losowe
        -- 2) 2 Ethan + 1 Szczur
        -- 3) 3 London
        -- 4) 2 Ethan + 1 Szczur
        setFirstFour(
            scenario[1],
            {
                _random = 3
            },
            {
                ethan = 2,
                szczur = 1
            },
            {
                london = 3
            },
            {
                ethan = 2,
                szczur = 1
            }
        )

    elseif family == "S_RUN" then

        -- 1) 2 losowe
        -- 2) 2 London + 2 Pavel
        -- 3) 2 London + 2 Pavel + 1 Ethan
        -- 4) 2 London + 3 Pavel + 1 Ethan
        setFirstFour(
            scenario[1],
            {
                _random = 2
            },
            {
                london = 2,
                pavel = 2
            },
            {
                london = 2,
                pavel = 2,
                ethan = 1
            },
            {
                london = 2,
                pavel = 3,
                ethan = 1
            }
        )

    elseif family == "BULL_COVER" then

        -- Taki sam poczatek jak Tier II / scenariusz 1.
        setFirstFour(
            scenario[1],
            {
                _random = 2
            },
            {
                byk = 2
            },
            {
                byk = 2,
                london = 1
            },
            {
                byk = 2,
                szczur = 2
            }
        )
    end
end


------------------------------------------------
-- TIER III
------------------------------------------------

local function applyTier3Scenario1(family, scenario)

    if
        not scenario
        or not scenario[1]
    then
        return
    end

    if family == "BREAK_T" then

        -- 1) 3 losowe
        -- 2) 2 Ethan + 2 London + 2 Szczur
        -- 3) 2 Ethan + 2 Szczur
        -- 4) 3 Ethan + 1 London
        setFirstFour(
            scenario[1],
            {
                _random = 3
            },
            {
                ethan = 2,
                london = 2,
                szczur = 2
            },
            {
                ethan = 2,
                szczur = 2
            },
            {
                ethan = 3,
                london = 1
            }
        )

    elseif family == "S_RUN" then

        -- 1) 3 losowe
        -- 2) 2 Pavel + 2 London
        -- 3) 3 London + 2 Pavel
        -- 4) 3 London + 2 Pavel + 1 Ethan
        setFirstFour(
            scenario[1],
            {
                _random = 3
            },
            {
                pavel = 2,
                london = 2
            },
            {
                london = 3,
                pavel = 2
            },
            {
                london = 3,
                pavel = 2,
                ethan = 1
            }
        )

    elseif family == "BULL_COVER" then

        -- 1) 3 losowe
        -- 2) 2 Byk + 2 London
        -- 3) 2 Byk + 2 London
        -- 4) 2 Byk + 2 Szczur + 1 London
        setFirstFour(
            scenario[1],
            {
                _random = 3
            },
            {
                byk = 2,
                london = 2
            },
            {
                byk = 2,
                london = 2
            },
            {
                byk = 2,
                szczur = 2,
                london = 1
            }
        )
    end
end


local function applyTier3Scenario2(family, scenario)

    if
        not scenario
        or not scenario[1]
    then
        return
    end

    if family == "BREAK_T" then

        -- 1) 2 London + 2 losowe
        -- 2) 2 Ethan + 2 Szczur
        -- 3) 2 London + 1 Szczur
        -- 4) 2 Ethan + 2 Szczur
        setFirstFour(
            scenario[1],
            {
                london = 2,
                _random = 2
            },
            {
                ethan = 2,
                szczur = 2
            },
            {
                london = 2,
                szczur = 1
            },
            {
                ethan = 2,
                szczur = 2
            }
        )

    elseif family == "S_RUN" then

        -- 1) 3 losowe
        -- 2) 2 London + 2 Pavel
        -- 3) 3 London + 2 Pavel
        -- 4) 4 London + 2 Pavel + 1 Ethan
        setFirstFour(
            scenario[1],
            {
                _random = 3
            },
            {
                london = 2,
                pavel = 2
            },
            {
                london = 3,
                pavel = 2
            },
            {
                london = 4,
                pavel = 2,
                ethan = 1
            }
        )

    elseif family == "BULL_COVER" then

        -- Taki sam poczatek jak Tier III / scenariusz 1.
        setFirstFour(
            scenario[1],
            {
                _random = 3
            },
            {
                byk = 2,
                london = 2
            },
            {
                byk = 2,
                london = 2
            },
            {
                byk = 2,
                szczur = 2,
                london = 1
            }
        )
    end
end


------------------------------------------------
-- WBUDOWANY BALANS EARLY / PODPIECIE POD SYSTEM
------------------------------------------------

local originalGetNormalFightScenario =
    getNormalFightScenario


function getNormalFightScenario(
    tier,
    family,
    mapColumn
)

    local scenario =
        originalGetNormalFightScenario(
            tier,
            family,
            mapColumn
        )

    -- MIX jest skladany przez buildMixedNormalFightScenario().
    -- Wewnatrz niego wywolywane sa znowu BREAK_T / S_RUN / BULL_COVER,
    -- wiec nie modyfikujemy MIX drugi raz.
    if family == "MIX" then
        return scenario
    end

    if
        type(scenario) ~= "table"
        or not scenario[1]
    then
        return scenario
    end

    local tierNumber =
        math.max(
            1,
            math.min(
                3,
                math.floor(
                    tonumber(tier)
                    or 1
                )
            )
        )

    local scenarioNumber =
        scenarioNumberFromColumn(
            mapColumn
        )

    if tierNumber == 2 then

        if scenarioNumber == 1 then
            applyTier2Scenario1(
                family,
                scenario
            )
        else
            applyTier2Scenario2(
                family,
                scenario
            )
        end

    elseif tierNumber == 3 then

        if scenarioNumber == 1 then
            applyTier3Scenario1(
                family,
                scenario
            )
        else
            applyTier3Scenario2(
                family,
                scenario
            )
        end
    end

    return scenario
end

-- DODATEK 2026-09-28: TIER II / SCENARIUSZ 1 / FALE 1-4
-- AWAY DAYS: HOOLIGAN REVENGE
--
-- FINALNY TESTOWY BALANS:
-- TIER II / SCENARIUSZ 1
--
-- Zmieniamy TYLKO:
--   BREAK_T / S_RUN / BULL_COVER
--   fale 1-4 scenariusza 1.
--
-- TIER I pozostaje bez zmian.
-- TIER II scenariusz 2 pozostaje bez zmian.
-- TIER III pozostaje bez zmian.
--
-- MIX automatycznie korzysta z tych wersji, bo sklada swoje pelne fale
-- z BREAK_T / S_RUN / BULL_COVER przez getNormalFightScenario().
--
-- Ta sekcja jest teraz wbudowana bezposrednio w EnemyTacticsData.lua.


local function strictMini(group)

    local out = {}

    for k,v in pairs(group or {}) do
        out[k] = v
    end

    out._waitForClear = true
    out._clearRatio = 0.75
    out._clearDelay = 0.12

    return out
end


local function setMini(
    scenario,
    waveIndex,
    miniIndex,
    group
)

    local wave =
        scenario
        and scenario[waveIndex]
        or nil

    if
        not wave
        or type(wave.groups) ~= "table"
    then
        return
    end

    local out =
        strictMini(group)

    -- Minifala 10 i wewnetrzne sekwencje i tak sa domykane przez
    -- scheduler pelnej fali; flagi strict zostawiamy dla spojnosc.
    wave.groups[miniIndex] =
        out
end


local function isTier2Scenario1(
    tier,
    mapColumn
)

    local tierNumber =
        math.max(
            1,
            math.min(
                3,
                math.floor(
                    tonumber(tier)
                    or 1
                )
            )
        )

    if tierNumber ~= 2 then
        return false
    end

    local column =
        math.floor(
            tonumber(mapColumn)
            or 1
        )

    local withinTier =
        ((column - 1) % 4) + 1

    return withinTier <= 2
end


local function applyBreakthrough(scenario)

    ------------------------------------------------
    -- FALA 1
    ------------------------------------------------

    setMini(
        scenario,1,8,
        {
            fence=2,
            ethan=3,
            london=3
        }
    )

    setMini(
        scenario,1,9,
        {
            ethan=5,
            london=2,

            -- 2 smietniki W TRAKCIE minifali.
            _burningBins=2,
            _burningBinsRandom=true,
            _burningBinsMinDelay=0.65,
            _burningBinsMaxDelay=1.35
        }
    )

    setMini(
        scenario,1,10,
        {
            fence=4,
            ethan=4,
            london=3,

            _burningBins=2,
            _burningBinsRandom=true,
            _burningBinsMinDelay=0.65,
            _burningBinsMaxDelay=1.35
        }
    )

    ------------------------------------------------
    -- FALA 2
    ------------------------------------------------

    setMini(
        scenario,2,1,
        {
            ethan=3,
            london=2
        }
    )

    setMini(
        scenario,2,5,
        {
            ethan=4,
            byk=2
        }
    )

    -- mini 8 zostaje bez zmian.

    setMini(
        scenario,2,9,
        {
            fence=5,
            ethan=8,
            london=3
        }
    )

    setMini(
        scenario,2,10,
        {
            fence=5,
            ethan=10,
            london=5,
            byk=2,

            -- Smietniki maja wejsc W TRAKCIE, nie po wszystkim.
            _burningBins=2,
            _burningBinsRandom=true,
            _burningBinsMinDelay=0.55,
            _burningBinsMaxDelay=1.15,

            -- Potem jeszcze 8 Szczur, a na koniec 4 Ethan.
            _afterEnemyGroups={
                {
                    szczur=8
                },
                {
                    ethan=4
                }
            }
        }
    )

    ------------------------------------------------
    -- FALA 3
    ------------------------------------------------

    setMini(
        scenario,3,1,
        {
            ethan=3,
            london=2
        }
    )

    setMini(
        scenario,3,2,
        {
            ethan=3,
            london=3
        }
    )

    setMini(
        scenario,3,6,
        {
            fence=2,
            ethan=4,
            london=4
        }
    )

    setMini(
        scenario,3,9,
        {
            fence=4,
            ethan=8,
            london=5,

            _afterBombardment={
                bricks=10,
                bottles=10,
                berthas=2,
                bins=0
            },

            -- Po bombardowaniu druga grupa.
            _afterEnemyGroups={
                {
                    fence=4,
                    ethan=2
                }
            }
        }
    )

    setMini(
        scenario,3,10,
        {
            fence=4,
            ethan=10,
            london=3,
            byk=2,

            _burningBins=3,
            _burningBinsRandom=true,
            _burningBinsMinDelay=0.55,
            _burningBinsMaxDelay=1.10,

            _afterBombardment={
                bricks=10,
                bottles=10,
                berthas=2,
                bins=0
            },

            -- Po bombardowaniu finalny docisk.
            _afterEnemyGroups={
                {
                    fence=3,
                    ethan=10
                }
            }
        }
    )

    ------------------------------------------------
    -- FALA 4
    ------------------------------------------------

    setMini(
        scenario,4,1,
        {
            ethan=2,
            london=2
        }
    )
end


local function applySRun(scenario)

    ------------------------------------------------
    -- FALA 1
    ------------------------------------------------

    setMini(
        scenario,1,8,
        {
            fence=3,
            ethan=2,
            pavel=4
        }
    )

    setMini(
        scenario,1,9,
        {
            fence=3,
            london=3,
            byk=1,
            pavel=3
        }
    )

    setMini(
        scenario,1,10,
        {
            fence=4,
            london=3,
            ethan=2,
            pavel=6,

            _burningBins=2,
            _burningBinsRandom=true,
            _burningBinsMinDelay=0.65,
            _burningBinsMaxDelay=1.35
        }
    )

    ------------------------------------------------
    -- FALA 2
    ------------------------------------------------

    setMini(
        scenario,2,1,
        {
            _random=3
        }
    )

    setMini(
        scenario,2,5,
        {
            ethan=3,
            pavel=2,
            london=2
        }
    )

    -- mini 8 zostaje bez zmian.

    setMini(
        scenario,2,9,
        {
            -- Ustalenie: BEZ BYKOW.
            fence=5,
            szczur=5,
            london=4,
            pavel=6
        }
    )

    setMini(
        scenario,2,10,
        {
            fence=7,
            ethan=2,
            szczur=4,
            pavel=10,

            -- 2 smietniki w trakcie.
            _burningBins=2,
            _burningBinsRandom=true,
            _burningBinsMinDelay=0.55,
            _burningBinsMaxDelay=1.15,

            -- Potem powtorka: 4 Fence + 8 Pavel.
            _afterEnemyGroups={
                {
                    fence=4,
                    pavel=8
                }
            }
        }
    )

    ------------------------------------------------
    -- FALA 3
    ------------------------------------------------

    setMini(
        scenario,3,1,
        {
            _random=3
        }
    )

    setMini(
        scenario,3,2,
        {
            london=3,
            szczur=3
        }
    )

    setMini(
        scenario,3,6,
        {
            fence=4,
            pavel=5,
            byk=1
        }
    )

    setMini(
        scenario,3,9,
        {
            fence=5,
            byk=3,
            pavel=10,

            _afterBombardment={
                bricks=10,
                bottles=10,
                berthas=2,
                bins=0
            },

            _afterEnemyGroups={
                {
                    fence=4,
                    pavel=8
                }
            }
        }
    )

    setMini(
        scenario,3,10,
        {
            fence=7,
            ethan=2,
            szczur=5,
            pavel=12,

            _burningBins=3,
            _burningBinsRandom=true,
            _burningBinsMinDelay=0.55,
            _burningBinsMaxDelay=1.10,

            _afterBombardment={
                bricks=10,
                bottles=10,
                berthas=2,
                bins=0
            },

            _afterEnemyGroups={
                {
                    fence=3,
                    pavel=10
                }
            }
        }
    )

    ------------------------------------------------
    -- FALA 4
    ------------------------------------------------

    setMini(
        scenario,4,1,
        {
            fence=2,
            pavel=4
        }
    )

    setMini(
        scenario,4,2,
        {
            london=3,
            szczur=2,
            byk=2
        }
    )
end


local function applyBullCover(scenario)

    ------------------------------------------------
    -- FALA 1
    ------------------------------------------------

    setMini(
        scenario,1,8,
        {
            -- 3 Byki w klinie + 1 Fence + 2 London.
            bullByk=3,
            bullFence=1,
            bullLondon=2
        }
    )

    setMini(
        scenario,1,9,
        {
            bullByk=4,
            bullFence=2,
            bullLondon=2,
            bullSzczur=2
        }
    )

    setMini(
        scenario,1,10,
        {
            bullByk=4,
            bullFence=4,
            bullEthan=1,
            bullLondon=4,

            _burningBins=2,
            _burningBinsRandom=true,
            _burningBinsMinDelay=0.65,
            _burningBinsMaxDelay=1.35
        }
    )

    ------------------------------------------------
    -- FALA 2
    ------------------------------------------------

    setMini(
        scenario,2,1,
        {
            byk=2,
            london=2
        }
    )

    setMini(
        scenario,2,5,
        {
            bullByk=3,
            bullFence=1
        }
    )

    -- mini 8 zostaje bez zmian.

    setMini(
        scenario,2,9,
        {
            byk=4,
            london=10,
            szczur=2
        }
    )

    -- mini 10 zostaje bez zmian.

    ------------------------------------------------
    -- FALA 3
    ------------------------------------------------

    setMini(
        scenario,3,1,
        {
            byk=2,
            london=3
        }
    )

    setMini(
        scenario,3,2,
        {
            byk=2,
            london=3
        }
    )

    setMini(
        scenario,3,6,
        {
            bullByk=3,
            bullFence=3,
            bullSzczur=2
        }
    )

    setMini(
        scenario,3,9,
        {
            bullByk=4,
            bullFence=2,
            bullLondon=3,

            -- Dwa razy po 2 smietniki w trakcie = lacznie 4.
            _burningBins=4,
            _burningBinsRandom=true,
            _burningBinsMinDelay=0.45,
            _burningBinsMaxDelay=1.45,

            _afterBombardment={
                bricks=10,
                bottles=10,
                berthas=2,
                bins=0
            },

            _afterEnemyGroups={
                {
                    byk=4,
                    fence=2
                }
            }
        }
    )

    setMini(
        scenario,3,10,
        {
            -- Glowny, dotychczasowy klin.
            bullByk=5,
            bullFence=6,
            bullEthan=3,
            bullPavel=2,

            _burningBins=3,
            _burningBinsRandom=true,
            _burningBinsMinDelay=0.55,
            _burningBinsMaxDelay=1.10,

            _afterBombardment={
                bricks=10,
                bottles=10,
                berthas=2,
                bins=0
            },

            -- Uzytkownik podal: +5 Byk, potem znowu +5 Byk +3 Fence.
            _afterEnemyGroups={
                {
                    byk=5
                },
                {
                    byk=5,
                    fence=3
                }
            }
        }
    )

    ------------------------------------------------
    -- FALA 4
    ------------------------------------------------

    setMini(
        scenario,4,1,
        {
            byk=3,
            london=2
        }
    )
end


local previousGetNormalFightScenario =
    getNormalFightScenario


function getNormalFightScenario(
    tier,
    family,
    mapColumn
)

    local scenario =
        previousGetNormalFightScenario(
            tier,
            family,
            mapColumn
        )

    if
        family == "MIX"
        or not isTier2Scenario1(
            tier,
            mapColumn
        )
        or type(scenario) ~= "table"
    then
        return scenario
    end

    if family == "BREAK_T" then
        applyBreakthrough(scenario)

    elseif family == "S_RUN" then
        applySRun(scenario)

    elseif family == "BULL_COVER" then
        applyBullCover(scenario)
    end

    return scenario
end

-- 2026-10-14 | BULL CLEAN V2: TIER III / SCENARIUSZE 1-2
-- Baza: koncowy TIER II / S1 (razem z nadpisaniami powyzej).
-- S1: nowa F1; F2-F4 +1 kazdego obecnego typu ENEMY, takze posilkow.
-- S2: nowe S1 +1 kazdego obecnego typu; F3/F4 M8 +4 Fence,
-- M9 +2 Burning Bin; M10 dodatkowy ostrzal pomiedzy wyjsciami.
local bullCleanV2PreviousScenario = getNormalFightScenario
local bullCleanV2CountKeys = {
    'pala','szczur','ethan','pavel','london','byk','fence','fencePavel',
    'bullByk','bullFence','bullEthan','bullLondon','bullPala','bullSzczur','bullPavel',
    '_random'
}

local function bullCleanV2AddOne(group)
    for _,key in ipairs(bullCleanV2CountKeys) do
        if type(group[key])=='number' and group[key]>0 then group[key]=group[key]+1 end
    end
    for _,child in ipairs(group._afterEnemyGroups or {}) do bullCleanV2AddOne(child) end
end

local function bullCleanV2StrictGroup(group)
    group._waitForClear=true
    group._clearRatio=0.75
    group._clearDelay=0.12
    return group
end

local function bullCleanV2Bombardment()
    return {bricks=10,bottles=10,berthas=2,bins=0}
end

local function buildTier3BullCleanV2Scenario1()
    local out=bullCleanV2PreviousScenario(2,'BULL_COVER',5)
    local g=out[1].groups
    g[4]=bullCleanV2StrictGroup({bullFence=2,bullByk=4})
    g[5]=bullCleanV2StrictGroup({bullFence=3,bullByk=4})
    g[6]=bullCleanV2StrictGroup({bullFence=4,bullByk=4})
    g[7]=bullCleanV2StrictGroup({bullFence=4,bullByk=4,bullSzczur=2})
    g[8]=bullCleanV2StrictGroup({bullFence=4,bullByk=4,bullLondon=2,byk=2})
    for wave=2,4 do
        for _,group in ipairs(out[wave].groups) do bullCleanV2AddOne(group) end
    end
    -- Posilki pozostaja logicznie czescia swojej minifali.
    out[3].keepChainedMiniNumber=true
    out[4].keepChainedMiniNumber=true
    return out
end

local function buildTier3BullCleanV2Scenario2()
    local out=buildTier3BullCleanV2Scenario1()
    for wave=1,4 do
        for _,group in ipairs(out[wave].groups) do bullCleanV2AddOne(group) end
    end
    for wave=3,4 do
        local g=out[wave].groups
        g[8].bullFence=(g[8].bullFence or 0)+4
        g[9]._burningBins=(g[9]._burningBins or 0)+2
        g[9]._burningBinsRandom=true
        g[9]._burningBinsMinDelay=g[9]._burningBinsMinDelay or 0.55
        g[9]._burningBinsMaxDelay=g[9]._burningBinsMaxDelay or 1.10
    end
    -- F3 M10: glowny clean -> dotychczasowy ostrzal -> pierwsze posilki
    -- -> DODATKOWY ostrzal -> drugie posilki.
    local finale3=out[3].groups[10]
    local after3=finale3._afterEnemyGroups or {}
    if #after3>=2 then after3[1]._afterBombardment=bullCleanV2Bombardment() end

    -- F4 M10: Fence -> ostrzal -> Byki. Oba wyjscia to JEDNA formacja V2.
    -- clearRatio=0 przepuszcza przejscie po spawnie, bez zabijania oslony.
    local finale4=out[4].groups[10]
    local fences=finale4.bullFence
    local bulls=finale4.bullByk
    finale4.bullByk=nil
    finale4._clearRatio=0
    finale4._afterBombardment=bullCleanV2Bombardment()
    finale4._bullCleanV2SharedFormation=true
    finale4._bullCleanV2ExpectedFences=fences
    finale4._bullCleanV2ExpectedBulls=bulls
    finale4._afterEnemyGroups={{
        bullByk=bulls,
        _bullCleanV2SharedFormation=true,
        _bullCleanV2ExpectedFences=fences,
        _bullCleanV2ExpectedBulls=bulls
    }}
    return out
end

function getNormalFightScenario(tier,family,mapColumn)
    if tonumber(tier)==3 and family=='BULL_COVER' then
        local withinTier=((math.floor(tonumber(mapColumn) or 9)-1)%4)+1
        if withinTier>=3 then return buildTier3BullCleanV2Scenario2() end
        return buildTier3BullCleanV2Scenario1()
    end
    return bullCleanV2PreviousScenario(tier,family,mapColumn)
end

-- S_RUN / TIER I / S1: Pavel Fence (1 shield : 2 Pavels).
-- Tier I columns 1-2: S1; columns 3-4: independent S2 snapshot. Other tiers unchanged.
local pavelFencePreviousScenario=getNormalFightScenario

local function buildTier1PavelFenceScenario1()
    local groups={
        {
            {_random=3},
            {byk=2,pavel=2},
            {byk=2,pavel=3},
            {byk=2,szczur=2,pavel=2},
            {fence=2,pavel=4},
            {fence=2,pavel=4,szczur=2},
            {byk=4,pavel=2},
            {ethan=3,pavel=2},
            {ethan=3,london=3,pavel=2},
            {fence=3,pavel=6,ethan=2}
        },
        {
            {ethan=2,pavel=3},
            {ethan=2,pavel=2},
            {london=2,ethan=1,pavel=3},
            {fence=2,pavel=4,london=1},
            {fence=2,pavel=4,ethan=2},
            {fence=2,pavel=4,ethan=2},
            {fence=2,pavel=4,ethan=2},
            {fence=2,pavel=4,london=2},
            {fence=2,pavel=4,ethan=3},
            {fence=2,pavel=4,london=2,szczur=1,ethan=1}
        },
        {
            {ethan=2,pavel=2},
            {ethan=2,pavel=2,szczur=1},
            {fence=2,pavel=4,london=1,szczur=2},
            {fence=2,pavel=4,london=3,ethan=1},
            {fence=2,pavel=4,london=3,szczur=1},
            {fence=3,pavel=6,london=1,szczur=1,ethan=1},
            {fence=3,pavel=6,london=2,szczur=1,ethan=1},
            {fence=3,pavel=6,london=2,szczur=1,ethan=1},
            {fence=3,pavel=6,london=2,szczur=2,ethan=1},
            {fence=3,pavel=6,london=2,szczur=2,ethan=2}
        },
        {
            {szczur=2,london=2,pavel=2},
            {fence=2,pavel=4,london=2,szczur=2},
            {fence=2,pavel=4,london=3,szczur=1},
            {fence=2,pavel=4,london=3,szczur=1},
            {fence=3,pavel=6,london=3,szczur=2,ethan=2},
            {fence=3,pavel=6,london=4,szczur=2,ethan=3},
            {fence=3,pavel=6,london=3,szczur=3,ethan=2},
            {fence=3,pavel=6,london=5,szczur=2,ethan=2},
            {fence=4,pavel=8},
            {fence=5,pavel=10,szczur=4}
        }
    }
    local intervals={0.016,0.014,0.013,0.012}
    local result={}
    for wi,minis in ipairs(groups) do
        for mi,group in ipairs(minis) do
            -- Pavel is the main threat: replace every supporting Bull 1:1.
            if group.byk then
                group.ethan=(group.ethan or 0)+group.byk
                group.byk=nil
            end
            if group.fence then group._pavelCover=true end
            if mi<10 then
                group._waitForClear=true
                group._clearRatio=0.75
                group._clearDelay=0.12
            end
        end
        result[wi]=wave(minis,{
            spawnInterval=intervals[wi],groupDelay=0.20,
            groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,
            requireOwnWaveClear=true,strictMiniWaves=true
        })
    end
    return result
end

-- Frozen from S1 before its next difficulty reduction. Edit S1 independently.
local function buildTier1PavelFenceScenario2()
    local groups={
        {
            {_random=3},
            {byk=2,pavel=2},
            {byk=2,pavel=3},
            {byk=2,szczur=2,pavel=2},
            {fence=2,pavel=4},
            {fence=2,pavel=4,szczur=2},
            {byk=4,pavel=2},
            {ethan=3,pavel=2},
            {ethan=3,london=3,pavel=2},
            {fence=3,pavel=6,ethan=2}
        },
        {
            {byk=2,london=1,pavel=3},
            {fence=2,pavel=4,london=1},
            {fence=2,pavel=4,london=2},
            {fence=2,pavel=4,london=1},
            {fence=2,pavel=4,ethan=2},
            {fence=2,pavel=4,ethan=2},
            {fence=2,pavel=4,ethan=2,london=1},
            {fence=2,pavel=4,london=3},
            {fence=2,pavel=4,ethan=3},
            {fence=2,pavel=4,london=2,szczur=2,ethan=2}
        },
        {
            {fence=2,pavel=4,ethan=2},
            {fence=2,pavel=4,ethan=2},
            {fence=2,pavel=4,london=1,szczur=2},
            {fence=2,pavel=4,london=3,byk=1},
            {fence=2,pavel=4,london=3,szczur=1},
            {fence=3,pavel=6,london=2,szczur=2,ethan=1},
            {fence=3,pavel=6,london=2,szczur=2,ethan=1,byk=1},
            {fence=3,pavel=6,london=2,szczur=2,ethan=2},
            {fence=3,pavel=6,london=4,szczur=3,ethan=2},
            {fence=3,pavel=6,london=3,szczur=3,ethan=3}
        },
        {
            {fence=2,pavel=4,london=2,szczur=2},
            {fence=2,pavel=4,london=2,szczur=2},
            {fence=3,pavel=6,london=3,szczur=1},
            {fence=3,pavel=6,london=3,szczur=3},
            {fence=3,pavel=6,london=4,szczur=2,ethan=2,byk=1},
            {fence=4,pavel=8,london=4,szczur=2,ethan=3},
            {fence=4,pavel=8,london=4,szczur=4,ethan=2},
            {fence=4,pavel=8,london=5,szczur=4,ethan=3},
            {fence=5,pavel=10,london=6,szczur=2,ethan=1},
            {fence=5,pavel=10,london=6,szczur=4,ethan=2}
        }
    }
    local intervals={0.016,0.014,0.013,0.012}
    local result={}
    for wi,minis in ipairs(groups) do
        for mi,group in ipairs(minis) do
            -- Pavel is the main threat: replace every supporting Bull 1:1.
            if group.byk then
                group.ethan=(group.ethan or 0)+group.byk
                group.byk=nil
            end
            if group.fence then group._pavelCover=true end
            if mi<10 then
                group._waitForClear=true
                group._clearRatio=0.75
                group._clearDelay=0.12
            end
        end
        result[wi]=wave(minis,{
            spawnInterval=intervals[wi],groupDelay=0.20,
            groupWaitForClear=true,groupClearDelay=0.12,nextDelay=2.00,
            requireOwnWaveClear=true,strictMiniWaves=true
        })
    end
    return result
end

-- Pavel Fence progression: keep unit counts, scale stats through Main.lua.
-- Two scenarios per tier. Special events supplement the existing 75% scheduler.
local function buildHigherTierPavelFenceScenario(tier, scenarioIndex)
    local result
    if scenarioIndex == 2 then result=buildTier1PavelFenceScenario2()
    else result=buildTier1PavelFenceScenario1() end

    local function bins(waveIndex,miniIndex,count)
        local group=result[waveIndex].groups[miniIndex]
        group._burningBins=count
        group._burningBinsLead=0.65
        group._burningBinsBetween=1.20
    end
    local function bombardment(waveIndex,miniIndex)
        -- Trigger after this mini clears its normal threshold, before the next.
        result[waveIndex].groups[miniIndex]._afterBombardment={
            bricks=4,bottles=4,berthas=0,bins=0
        }
    end

    if tier == 2 then
        if scenarioIndex == 1 then
            bins(3,10,1)
        else
            bins(3,9,1)
            bins(4,10,1)
        end
        bombardment(4,9)
    else
        bins(2,10,1)
        bins(3,10,1)
        bins(4,10,scenarioIndex == 2 and 2 or 1)
        bombardment(3,9)
        bombardment(4,9)
    end
    return result
end

function getNormalFightScenario(tier,family,mapColumn)
    local tierNumber=tonumber(tier)
    local column=math.floor(tonumber(mapColumn) or ((tierNumber or 1)-1)*4+1)
    if family=='S_RUN' and tierNumber and tierNumber>=1 and tierNumber<=3 then
        local withinTier=((column-1)%4)+1
        local scenarioIndex=withinTier>=3 and 2 or 1
        if tierNumber>=2 then return buildHigherTierPavelFenceScenario(tierNumber,scenarioIndex) end
        if column>=1 and column<=4 then
            if scenarioIndex==2 then return buildTier1PavelFenceScenario2() end
            return buildTier1PavelFenceScenario1()
        end
    end
    return pavelFencePreviousScenario(tier,family,mapColumn)
end

-- 2026-10-28 | BREAKTHROUGH V2, two new scenarios per tier.
-- Tier I is the tested-flow baseline; higher tiers use existing stat scaling.
local breakthroughV2PreviousScenario=getNormalFightScenario
local breakthroughV2BaseGroups={
        {
            {_random=3},
            {ethan=2,london=1},
            {ethan=3,london=1},
            {ethan=3,szczur=2},
            {fence=1,ethan=3},
            {fence=2,ethan=4},
            {ethan=4,london=2},
            {fence=2,ethan=5,london=1},
            {fence=2,ethan=5,london=2,szczur=1},
            {fence=3,ethan=6,london=2}
        },
        {
            {ethan=3,london=1},
            {ethan=3,szczur=2},
            {fence=1,ethan=4,london=1},
            {fence=2,ethan=4},
            {fence=2,ethan=4,london=1},
            {fence=2,ethan=4,szczur=1},
            {fence=2,ethan=5,london=1},
            {fence=2,ethan=5,london=1,szczur=1},
            {fence=3,ethan=6,london=1,szczur=1},
            {fence=3,ethan=7,london=2,szczur=1}
        },
        {
            {ethan=3,london=1},
            {ethan=4,szczur=1},
            {fence=2,ethan=5,london=1},
            {fence=2,ethan=5,london=1,szczur=1},
            {fence=2,ethan=5,london=2,szczur=1},
            {fence=3,ethan=6,london=1,szczur=1},
            {fence=3,ethan=6,london=2,szczur=1},
            {fence=3,ethan=7,london=2,szczur=1},
            {fence=3,ethan=8,london=2,szczur=2},
            {fence=4,ethan=8,london=2,szczur=2}
        },
        {
            {ethan=4,london=1,szczur=1},
            {fence=2,ethan=5,london=1,szczur=1},
            {fence=2,ethan=6,london=2,szczur=1},
            {fence=2,ethan=6,london=2,szczur=1},
            {fence=3,ethan=7,london=2,szczur=1},
            {fence=3,ethan=8,london=2,szczur=1},
            {fence=3,ethan=8,london=2,szczur=2},
            {fence=4,ethan=9,london=2,szczur=2},
            {fence=4,ethan=10,london=2,szczur=2},
            {fence=4,ethan=10,szczur=4}
        }
    }
local breakthroughV2Scenario2Changes={
    [2]={[3]={fence=2,ethan=4,london=1},[5]={fence=2,ethan=5,london=1},[6]={fence=2,ethan=5,szczur=1},[8]={fence=3,ethan=6,london=1,szczur=1},[9]={fence=3,ethan=7,london=2,szczur=1},[10]={fence=4,ethan=8,london=2,szczur=1}},
    [3]={[3]={fence=2,ethan=6,london=1},[4]={fence=2,ethan=6,london=1,szczur=1},[5]={fence=3,ethan=6,london=2,szczur=1},[6]={fence=3,ethan=7,london=2,szczur=1},[7]={fence=3,ethan=8,london=2,szczur=1},[8]={fence=4,ethan=8,london=2,szczur=1},[9]={fence=4,ethan=9,london=3,szczur=2},[10]={fence=4,ethan=10,london=3,szczur=2}},
    [4]={[2]={fence=2,ethan=6,london=1,szczur=1},[3]={fence=3,ethan=7,london=2,szczur=1},[4]={fence=3,ethan=7,london=2,szczur=1},[5]={fence=3,ethan=8,london=2,szczur=2},[6]={fence=4,ethan=9,london=2,szczur=1},[7]={fence=4,ethan=10,london=2,szczur=2},[8]={fence=4,ethan=10,london=3,szczur=2},[9]={fence=5,ethan=11,london=3,szczur=2},[10]={fence=5,ethan=12,szczur=4}},
}
-- Tier I only: preserve the independent Tier II/III baselines.
local breakthroughTier1Cuts={
    [1]={[6]={ethan=1},[7]={ethan=1},[8]={ethan=2},[9]={ethan=1},[10]={ethan=1}},
    [2]={[3]={ethan=1,london=1},[4]={ethan=1},[5]={ethan=1},[6]={ethan=1},[7]={ethan=1},[8]={ethan=1},[9]={ethan=1,szczur=1}},
    [3]={[3]={ethan=1},[4]={ethan=1,szczur=1},[5]={ethan=1},[6]={ethan=1,szczur=1},[7]={ethan=1},[8]={ethan=1,szczur=1},[9]={ethan=1}},
    [4]={[1]={ethan=2},[2]={ethan=1,szczur=1},[3]={ethan=1},[4]={ethan=1},[5]={ethan=2},[6]={ethan=1},[7]={ethan=1},[8]={ethan=1,szczur=1,london=1},[9]={ethan=2}}
}
local breakthroughTier1Scenario1ExtraCuts={
 [1]={[3]={ethan=1},[4]={ethan=1},[9]={ethan=1,london=1}},
 [2]={[1]={ethan=1},[2]={ethan=1},[3]={ethan=1},[9]={ethan=1,fence=1}},
 [3]={[1]={ethan=1},[2]={ethan=1},[3]={ethan=1},[4]={ethan=1},[5]={ethan=1},[6]={fence=1,ethan=1},[7]={fence=1,ethan=1},[8]={ethan=1,london=1},[9]={ethan=2}},
 [4]={[2]={ethan=1},[3]={ethan=1},[4]={ethan=1},[5]={ethan=1},[6]={ethan=1},[7]={ethan=1},[8]={fence=1,ethan=1}}
}
local function buildBreakthroughV2(tier,scenarioIndex)
    local result={}
    local intervals={.018,.016,.014,.014}
    for wi,minis in ipairs(breakthroughV2BaseGroups) do
        local groups={}
        for mi,source in ipairs(minis) do
            if scenarioIndex==2 and breakthroughV2Scenario2Changes[wi]
                and breakthroughV2Scenario2Changes[wi][mi] then
                source=breakthroughV2Scenario2Changes[wi][mi]
            end
            local group={}
            for k,v in pairs(source) do group[k]=v end
            if tier==1 then
                local cuts=breakthroughTier1Cuts[wi] and breakthroughTier1Cuts[wi][mi]
                for kind,amount in pairs(cuts or {}) do
                    if scenarioIndex==2 and kind=='ethan' then amount=math.min(amount,1) end
                    local remaining=math.max(0,(group[kind] or 0)-amount)
                    group[kind]=remaining>0 and remaining or nil
                end
            end
            -- Gentle opening in both scenarios of Tier I and II only.
            if tier<=2 and wi==1 then
                if mi==1 then group._random=2 end
                if mi==2 then group.ethan=1;group.london=1 end
            end
            if tier==1 and scenarioIndex==1 then
                local cuts=breakthroughTier1Scenario1ExtraCuts[wi][mi]
                for kind,amount in pairs(cuts or {}) do
                    local remaining=(group[kind] or 0)-amount
                    assert(remaining>=0,"BREAKTHROUGH negative unit count")
                    group[kind]=remaining>0 and remaining or nil
                end
            end
            -- Small late-game reinforcement; no global +1 to every type.
            if tier==3 and ((wi==3 and mi>=9) or (wi==4 and mi>=8)) then
                group.london=(group.london or 0)+1
                if wi==4 and mi==10 then group.ethan=(group.ethan or 0)+1 end
            end
            if (group.fence or 0)>0 and (group.ethan or 0)>0 then group._ethanAssault=true end
            if mi<10 then
                group._waitForClear=true;group._clearRatio=.75;group._clearDelay=.12
            end
            groups[mi]=group
        end
        result[wi]=wave(groups,{
            spawnInterval=intervals[wi],groupDelay=.20,groupWaitForClear=true,
            groupClearDelay=.12,nextDelay=2.00,requireOwnWaveClear=true,strictMiniWaves=true
        })
    end
    local function bins(wi,mi,count)
        local g=result[wi].groups[mi]
        g._burningBins=count;g._burningBinsLead=.65;g._burningBinsBetween=1.20
    end
    local function bombard(wi)
        result[wi].groups[9]._afterBombardment={bricks=4,bottles=4,berthas=0,bins=0}
    end
    -- Same event budget as Pavel: units, stats and events stay separate knobs.
    if tier==2 then
        if scenarioIndex==1 then bins(3,10,1)
        else bins(3,9,1);bins(4,10,1) end
        bombard(4)
    elseif tier==3 then
        bins(2,10,1);bins(3,10,1);bins(4,10,scenarioIndex==2 and 2 or 1)
        bombard(3);bombard(4)
    end
    return result
end
function getNormalFightScenario(tier,family,mapColumn)
    if family=='BREAK_T' then
        local t=math.max(1,math.min(3,math.floor(tonumber(tier) or 1)))
        local column=math.floor(tonumber(mapColumn) or ((t-1)*4+1))
        local si=((column-1)%4)>=2 and 2 or 1
        return buildBreakthroughV2(t,si)
    end
    return breakthroughV2PreviousScenario(tier,family,mapColumn)
end

-- 2026-10-29 | User-approved small Bull Cover reinforcements.
local bullReinforcementPreviousScenario=getNormalFightScenario
local bullTier1Reinforcements={
 [1]={
  [1]={[3]=1,[4]=1,[5]=1,[6]=1,[7]=1,[8]=1,[9]=1},
  [2]={[2]=1,[3]=1,[4]=1,[5]=1,[6]=1,[7]=1,[8]=1,[9]=1},
  [4]={[4]=2,[8]=2}
 },
 [2]={
  [1]={[2]=1,[3]=1,[4]=1,[5]=1,[6]=1,[7]=1,[8]=1},
  [2]={[4]=1,[5]=1,[6]=1,[7]=1,[8]=1,[9]=2},
  [3]={[7]=2,[8]=2},
  [4]={[6]=1,[7]=1,[8]=1,[9]=1}
 }
}
function getNormalFightScenario(tier,family,mapColumn)
    local result=bullReinforcementPreviousScenario(tier,family,mapColumn)
    if family~='BULL_COVER' or not result then return result end
    local t=math.max(1,math.min(3,math.floor(tonumber(tier) or 1)))
    local column=math.floor(tonumber(mapColumn) or 1)
    local si=((column-1)%4)>=2 and 2 or 1
    for wi,w in ipairs(result) do
        for mi,g in ipairs(w.groups or {}) do
            local amount=0
            if t==1 then
                local cuts=bullTier1Reinforcements[si][wi]
                amount=cuts and cuts[mi] or 0
            elseif (wi==1 and mi>=5 and mi<=8)
                or (wi>=2 and wi<=4 and mi>=4 and mi<=8) then
                amount=1
            end
            -- Escorted additions keep the same formation/hold rules.
            local inFormation=false
            for kind,count in pairs(g) do
                if type(kind)=='string' and kind:sub(1,4)=='bull'
                    and type(count)=='number' and count>0 then inFormation=true;break end
            end
            if amount>0 then
                local kind=inFormation and 'bullEthan' or 'ethan'
                g[kind]=(g[kind] or 0)+amount
            end
            if t==1 and si==2 and wi==1 and mi==9 then
                local kind=inFormation and 'bullSzczur' or 'szczur'
                g[kind]=(g[kind] or 0)+1
            end
        end
    end
    -- Match the final Ethan/Pavel event schedule, including nested follow-up groups.
    -- Keep every enemy group, reinforcement and pacing setting intact.
    local function isEventKey(key)
        return key=="_afterBombardment" or key=="preProjectileAssault"
            or (type(key)=="string" and key:match("^_burningBins")~=nil)
    end
    local function clearEvents(node)
        for key,value in pairs(node) do
            if isEventKey(key) then node[key]=nil
            elseif type(value)=="table" then clearEvents(value) end
        end
    end
    clearEvents(result)
    local reference=bullReinforcementPreviousScenario(t,"BREAK_T",column)
    for wi,w in ipairs(result) do
        local referenceWave=reference and reference[wi]
        if referenceWave then
            for key,value in pairs(referenceWave) do
                if isEventKey(key) then
                    w[key]=type(value)=="table" and copyPack(value) or value
                end
            end
            for mi,g in ipairs(w.groups or {}) do
                local referenceGroup=referenceWave.groups and referenceWave.groups[mi]
                for key,value in pairs(referenceGroup or {}) do
                    if isEventKey(key) then
                        g[key]=type(value)=="table" and copyPack(value) or value
                    end
                end
            end
        end
    end
    -- Late-wave count cap: minifales 7-10 together, at most 1.60x
    -- the mean of Ethan and Pavel in the same tier/scenario/full wave.
    local pavelReference=bullReinforcementPreviousScenario(t,"S_RUN",column)
    local countKeys={"fence","byk","ethan","london","pavel","szczur","pala",
        "bullFence","bullByk","bullEthan","bullLondon","bullPavel","bullSzczur","bullPala","_random"}
    local function collect(group,nodes)
        nodes[#nodes+1]=group
        for _,extra in ipairs(group._afterEnemyGroups or {}) do collect(extra,nodes) end
    end
    local function lateNodes(w)
        local nodes={}
        for mi=7,10 do if w.groups[mi] then collect(w.groups[mi],nodes) end end
        return nodes
    end
    local function count(nodes)
        local total=0
        for _,g in ipairs(nodes) do
            for _,key in ipairs(countKeys) do total=total+(g[key] or 0) end
        end
        return total
    end
    for wi=3,4 do
        local w=result[wi]
        if w and reference and reference[wi] and pavelReference and pavelReference[wi] then
            local nodes=lateNodes(w)
            local target=math.floor(8*(count(lateNodes(reference[wi]))+count(lateNodes(pavelReference[wi])))/10)
            local excess=math.max(0,count(nodes)-target)
            for _,pair in ipairs({{"pavel","bullPavel"},{"london","bullLondon"},
                {"szczur","bullSzczur"},{"ethan","bullEthan"}}) do
                if excess<=0 then break end
                local slots={};local available=0
                for _,g in ipairs(nodes) do for _,key in ipairs(pair) do
                    local n=g[key] or 0
                    if n>0 then
                        available=available+n
                        slots[#slots+1]={group=g,key=key,n=n,index=#slots+1}
                    end
                end end
                local remove=math.min(excess,available)
                if remove>0 then
                    local assigned=0
                    for _,slot in ipairs(slots) do
                        local exact=remove*slot.n/available
                        slot.cut=math.floor(exact);slot.remainder=exact-slot.cut
                        assigned=assigned+slot.cut
                    end
                    table.sort(slots,function(a,b)
                        if a.remainder==b.remainder then return a.index<b.index end
                        return a.remainder>b.remainder
                    end)
                    for i=1,remove-assigned do slots[i].cut=slots[i].cut+1 end
                    for _,slot in ipairs(slots) do slot.group[slot.key]=slot.n-slot.cut end
                    excess=excess-remove
                end
            end
            -- Drop only empty follow-up groups after removing their last units.
            local function clean(group)
                local extras=group._afterEnemyGroups
                if not extras then return end
                for i=#extras,1,-1 do
                    clean(extras[i])
                    local nested={};collect(extras[i],nested)
                    if count(nested)==0 then table.remove(extras,i) end
                end
                if #extras==0 then group._afterEnemyGroups=nil end
            end
            for mi=7,10 do if w.groups[mi] then clean(w.groups[mi]) end end
        end
    end
    return result
end

-- User-directed late-wave reinforcements, after the previous count reduction.
local bullManualPreviousScenario=getNormalFightScenario
function getNormalFightScenario(tier,family,mapColumn)
    local result=bullManualPreviousScenario(tier,family,mapColumn)
    if family~="BULL_COVER" or not result then return result end
    local t=math.max(1,math.min(3,math.floor(tonumber(tier) or 1)))
    local column=math.floor(tonumber(mapColumn) or 1)
    local si=((column-1)%4)>=2 and 2 or 1
    local function add(wi,mi,kind,n)
        local g=result[wi].groups[mi]
        local formation=false
        for k,v in pairs(g) do
            if type(k)=="string" and k:sub(1,4)=="bull" and type(v)=="number" and v>0 then formation=true end
        end
        local key=formation and ({london="bullLondon",ethan="bullEthan",pavel="bullPavel",szczur="bullSzczur"})[kind] or kind
        key=key or kind
        g[key]=(g[key] or 0)+n
    end
    if t==1 then
        for wi=3,4 do for mi=7,10 do
            if si==1 then
                add(wi,mi,"london",2)
                if mi>=9 then add(wi,mi,"szczur",1);add(wi,mi,"ethan",1) end
            elseif wi==3 then
                add(wi,mi,"london",1);add(wi,mi,"szczur",1)
                if mi>=9 then add(wi,mi,"ethan",2) end
            else
                add(wi,mi,"london",1)
                if mi>=8 then add(wi,mi,"london",1);add(wi,mi,"szczur",1);add(wi,mi,"ethan",1) end
            end
        end end
    elseif t==2 and si==1 then
        add(3,8,"london",3);add(3,8,"ethan",4);add(3,8,"pavel",2)
        result[3].groups[8].byk=(result[3].groups[8].byk or 0)+2
        add(3,10,"pavel",2)
        add(4,8,"london",2);add(4,9,"london",2);add(4,10,"ethan",10)
        -- Smooth the remaining dips around the explicitly reinforced groups.
        for _,row in ipairs({{3,7,2,3,1,1},{3,9,10,12,5,4},{3,10,6,7,3,2},
            {4,7,2,3,1,1},{4,8,3,3,1,1},{4,9,3,3,1,1}}) do
            add(row[1],row[2],"london",row[3]);add(row[1],row[2],"ethan",row[4])
            add(row[1],row[2],"szczur",row[5]);add(row[1],row[2],"pavel",row[6])
        end
    else
        -- Remaining variants: gradual late-wave counts, using mixed escorts.
        local targets=t==2 and {[3]={25,32,38,44},[4]={30,38,48,54}}
            or (si==1 and {[3]={28,35,42,49},[4]={32,40,48,56}}
            or {[3]={30,38,46,54},[4]={35,44,53,62}})
        local keys={"fence","byk","ethan","london","pavel","szczur","pala","bullFence","bullByk","bullEthan","bullLondon","bullPavel","bullSzczur","bullPala","_random"}
        local function count(g)
            local n=0;for _,k in ipairs(keys) do n=n+(g[k] or 0) end
            for _,extra in ipairs(g._afterEnemyGroups or {}) do n=n+count(extra) end
            return n
        end
        local cycle={"london","ethan","szczur","london","ethan","pavel"}
        for wi=3,4 do for mi=7,10 do
            local deficit=math.max(0,targets[wi][mi-6]-count(result[wi].groups[mi]))
            for i=1,deficit do add(wi,mi,cycle[(i-1)%#cycle+1],1) end
        end end
    end
    return result
end

-- Tier I, scenario 1: revised lineups for waves 3 and 4.
local previousTierOneScenario = getNormalFightScenario
local bullWaveThreeLineups = {
    [4] = {bullFence=3, bullByk=5, bullLondon=4},
    [5] = {bullFence=3, bullByk=4, bullLondon=2, bullSzczur=2},
    [6] = {bullFence=3, bullByk=3, bullLondon=4, bullEthan=2, bullSzczur=2},
    [7] = {bullFence=3, bullByk=2, bullLondon=2, bullSzczur=6},
    [8] = {bullFence=4, bullByk=4, bullLondon=2, bullSzczur=2},
    [10] = {bullFence=6, bullByk=6, bullLondon=2, bullEthan=4, bullSzczur=4}
}

function getNormalFightScenario(tier, family, mapColumn)
    local result = previousTierOneScenario(tier, family, mapColumn)
    local column = math.floor(tonumber(mapColumn) or 1)
    if not result or tonumber(tier) ~= 1 or (column - 1) % 4 >= 2 then return result end

    local waveThree = result[3].groups
    local waveFour = result[4].groups
    if family == "BREAK_T" or family == "S_RUN" then
        waveFour[10].london = (waveFour[10].london or 0) + 13
        if family == "BREAK_T" then
            waveFour[3].ethan = 3
            waveFour[4].ethan = 3
        else
            local waveThreePavel = {2, 2, 2, 2, 3, 3, 3, 4, 5, 6}
            local waveFourPavel = {2, 2, 2, 2, 3, 3, 5, 5, 7, 10}
            for index, count in ipairs(waveThreePavel) do
                waveThree[index].pavel = count
                waveFour[index].pavel = waveFourPavel[index]
            end
        end
    elseif family == "BULL_COVER" then
        for index, lineup in pairs(bullWaveThreeLineups) do
            local group = waveThree[index]
            for _, key in ipairs({"bullFence", "bullByk", "bullLondon", "bullEthan", "bullSzczur", "bullPavel"}) do
                group[key] = lineup[key]
            end
        end
        waveThree[9].bullSzczur = 4

        local waveThreeFence = {3, 3, 3, 3, 4, 4, 4, 4, 5, 6}
        for index, count in ipairs(waveThreeFence) do
            waveThree[index].bullFence = count
        end
        for index = 1, 3 do
            waveThree[index].bullByk = 3
        end

        local fenceCounts = {3, 3, 3, 4, 4, 4, 5, 5, 5, 7}
        for index, count in ipairs(fenceCounts) do
            waveFour[index].bullFence = count
        end
        for index = 4, 5 do
            local group = waveFour[index]
            group.bullByk = 4
            group.bullLondon = 4
            group.bullSzczur = 4
            group.bullEthan = 2
        end
        waveFour[7].bullSzczur = 2
        waveFour[8].bullSzczur = 3
        waveFour[9].bullSzczur = 4
    end
    return result
end

-- Both scenarios use the same three groups for the last mini of wave 4.
local scenarioBeforeFinaleGroups = getNormalFightScenario
local finaleUnitsByTier = {10, 13, 15}

function getNormalFightScenario(tier, family, mapColumn)
    local result = scenarioBeforeFinaleGroups(tier, family, mapColumn)
    if family ~= "BULL_COVER" and family ~= "BREAK_T" and family ~= "S_RUN" then
        return result
    end

    local wave = result and result[4]
    if not (wave and wave.groups and wave.groups[10]) then return result end

    local tierIndex = math.max(1, math.min(3, math.floor(tonumber(tier) or 1)))
    local count = finaleUnitsByTier[tierIndex]
    local finale, secondGroup, thirdGroup
    if family == "BULL_COVER" then
        finale = {bullByk = count}
        secondGroup = {bullByk = count}
        thirdGroup = {bullByk = count, bullFence = 5}
    elseif family == "BREAK_T" then
        finale = {ethan = count}
        secondGroup = {ethan = count}
        thirdGroup = {ethan = count, fence = 5, _ethanAssault = true}
    else
        finale = {pavel = count}
        secondGroup = {pavel = count}
        thirdGroup = {pavel = count, fence = 5, _pavelCover = true}
    end

    finale._afterEnemyGroups = {secondGroup, thirdGroup}
    wave.groups[10] = finale
    return result
end


-- =========================================================
-- BULL_COVER FINAL F4/m10: JEDNA FALA (2026-12-07)
-- Zamiast 3 grup tych samych Bykow (10/13/15 x3 + 5 plotow), ktore
-- sztucznie przedluzaly walke, jedna grupa naraz.
-- Smietnik "w trakcie": wyjezdza losowo 0.6-1.2 s po starcie minifali.
-- =========================================================
local scenarioBeforeBullOneFinale = getNormalFightScenario
local BULL_ONE_FINALE = {
    {bullByk=13, bullEthan=2, bullPavel=2},
    {bullByk=15, bullEthan=3, bullLondon=3, bullPala=5, bins=1},
    {bullByk=15, bullEthan=4, bullLondon=3, bullPala=6, bins=1}
}

function getNormalFightScenario(tier, family, mapColumn)
    local result = scenarioBeforeBullOneFinale(tier, family, mapColumn)
    if family ~= "BULL_COVER" then return result end
    local wave = result and result[4]
    if not (wave and wave.groups and wave.groups[10]) then return result end

    local tierIndex = math.max(1, math.min(3, math.floor(tonumber(tier) or 1)))
    local src = BULL_ONE_FINALE[tierIndex]
    local finale = {}
    for k,v in pairs(src) do
        if k ~= "bins" then finale[k] = v end
    end
    if (src.bins or 0) > 0 then
        finale._burningBins = src.bins
        finale._burningBinsRandom = true
        finale._burningBinsMinDelay = 0.60
        finale._burningBinsMaxDelay = 1.20
    end
    wave.groups[10] = finale
    return result
end
