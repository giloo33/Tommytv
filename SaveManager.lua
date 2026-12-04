-- SaveManager.lua | 2026-12-04
-- Hooligan Numer Jeden by Tomasz Ortyl
-- SECOND CHANCE | separate save of the run after arena 6 (saveSecondChance / hasSecondChance / takeSecondChance), cleared with the run
-- FREE FIGHT | tactical cards used only within the fight; card log of the story run is not touched during FREE FIGHT
-- META SAVE + RUN SAVE + OST
-- AchievementManager podpinamy w kolejnym etapie.

SaveManager = class()

function SaveManager:init()

    self.metaKey = "away_days_meta_v1"
    self.runKey  = "away_days_run_v1"
    -- DRUGA SZANSA: kopia runu po 6. arenie (serduszko na 7. kolumnie).
    self.secondChanceKey = "away_days_second_chance_v1"

    self.meta = nil
    self.run = nil

    self:loadMeta()
    self:loadRun()
end


function SaveManager:copy(value,seen)

    if type(value) ~= "table" then
        return value
    end

    seen = seen or {}

    if seen[value] then
        return seen[value]
    end

    local result = {}
    seen[value] = result

    for k,v in pairs(value) do
        result[self:copy(k,seen)] = self:copy(v,seen)
    end

    return result
end


function SaveManager:defaultMeta()

    return {
        version = 1,

        ------------------------------------------------
        -- AchievementManager zacznie zapisywac tutaj.
        ------------------------------------------------
        achievements = {
            version = 1,
            counters = {},
            completed = {}
        },

        ------------------------------------------------
        -- OST = ostatni STARTOWY team zatwierdzony GO.
        -- Nie jest nadpisywany przez Team Manager w runie.
        ------------------------------------------------
        lastTeam = {
            heroDeck = {},
            tacticalCards = {}
        },

        ------------------------------------------------
        -- TRUE = wszystkie karty/postacie dostepne testowo.
        -- Nie oznacza ukonczenia achievementow.
        ------------------------------------------------
        developerUnlockAll = false,

        ------------------------------------------------
        -- Jednorazowy reset progresu achievementow po zmianie balansu.
        -- Zwiekszamy numer tylko wtedy, gdy swiadomie chcemy wyzerowac META.
        ------------------------------------------------
        achievementResetEpoch = 1,

        ------------------------------------------------
        -- Ostatni zakonczony/przerwany run: chronologiczny
        -- log kart BUILD/FREE/GOLD/TACTIC (bez HERO).
        ------------------------------------------------
        lastRunCardLog = {
            arenaIndex = 0,
            entries = {}
        }
    }
end


function SaveManager:defaultRun()

    return {
        version = 1,
        active = false,

        heroDeck = {},
        tacticalCards = {},
        usedTacticalCards = {},

        ------------------------------------------------
        -- Na razie przygotowane pod przyszly system HP.
        ------------------------------------------------
        izzyHP = 300,
        izzyMaxHP = 300,

        runBonusCards = {},

        ------------------------------------------------
        -- Stan achievementow ograniczonych do jednego RUNU.
        -- Np. pelna sciezka DAMAGE jednej klasy (RYKOSZET).
        ------------------------------------------------
        achievementRun = {
            buildCardsPlayed = {}
        },

        ------------------------------------------------
        -- Biezacy log testowy kart runu.
        ------------------------------------------------
        cardLog = {
            arenaIndex = 0,
            currentArenaType = nil,
            currentTier = 1,
            entries = {}
        },

        ------------------------------------------------
        -- Stabilny stan mapy pomiedzy wyborami.
        ------------------------------------------------
        mapState = nil
    }
end


function SaveManager:encode(data)

    if
        json
        and json.encode
    then

        local ok,result =
            pcall(
                json.encode,
                data
            )

        if ok then
            return result
        end
    end

    return nil
end


function SaveManager:decode(raw)

    if
        not raw
        or raw == ""
    then
        return nil
    end

    if
        json
        and json.decode
    then

        local ok,result =
            pcall(
                json.decode,
                raw
            )

        if
            ok
            and type(result) == "table"
        then
            return result
        end
    end

    return nil
end


function SaveManager:write(key,data)

    local raw =
        self:encode(
            data
        )

    if
        not raw
        or not saveLocalData
    then
        return false
    end

    local ok =
        pcall(
            saveLocalData,
            key,
            raw
        )

    return ok == true
end


function SaveManager:read(key)

    if not readLocalData then
        return nil
    end

    local ok,raw =
        pcall(
            readLocalData,
            key
        )

    if not ok then
        return nil
    end

    return
        self:decode(
            raw
        )
end


local function filterTacticalCards(cardIds)
    local result, seen = {}, {}
    local cards = BlueCardTestData and BlueCardTestData.cards or {}
    for _,id in ipairs(type(cardIds) == "table" and cardIds or {}) do
        local def = cards[id]
        if def and def.cardFamily == "TACTICAL" and not seen[id] then
            result[#result + 1] = id
            seen[id] = true
            if #result == 3 then break end
        end
    end
    return result
end


function SaveManager:loadMeta()

    local loaded =
        self:read(
            self.metaKey
        )

    if
        type(loaded) ~= "table"
    then
        loaded =
            self:defaultMeta()
    end

    loaded.achievements =
        loaded.achievements
        or {
            version = 1,
            counters = {},
            completed = {}
        }

    loaded.achievements.version =
        loaded.achievements.version
        or 1

    loaded.achievements.counters =
        loaded.achievements.counters
        or {}

    loaded.achievements.completed =
        loaded.achievements.completed
        or {}

    loaded.lastTeam =
        loaded.lastTeam
        or {
            heroDeck = {},
            tacticalCards = {}
        }

    loaded.lastTeam.heroDeck =
        loaded.lastTeam.heroDeck
        or {}

    loaded.lastTeam.tacticalCards = filterTacticalCards(loaded.lastTeam.tacticalCards)

    if loaded.developerUnlockAll == nil then
        loaded.developerUnlockAll = false
    end

    ------------------------------------------------
    -- TEST 2026-09-13: swiadomie zerujemy caly progres achievementow
    -- po zmianie progow. To jest migracja jednorazowa: po pierwszym
    -- uruchomieniu epoch zostaje zapisany i kolejne starty juz niczego
    -- nie zeruja.
    ------------------------------------------------
    local requiredAchievementResetEpoch = 1
    local savedAchievementResetEpoch = tonumber(loaded.achievementResetEpoch) or 0
    local didResetAchievements = false

    if savedAchievementResetEpoch < requiredAchievementResetEpoch then
        loaded.achievements = {
            version = 1,
            counters = {},
            completed = {}
        }
        loaded.developerUnlockAll = false
        loaded.achievementResetEpoch = requiredAchievementResetEpoch
        didResetAchievements = true
    end

    loaded.lastRunCardLog =
        loaded.lastRunCardLog
        or { arenaIndex = 0, entries = {} }
    loaded.lastRunCardLog.entries = loaded.lastRunCardLog.entries or {}

    self.meta =
        loaded

    if didResetAchievements then
        self:saveMeta()
    end

    return
        self:copy(
            self.meta
        )
end


function SaveManager:saveMeta()

    if not self.meta then
        self.meta =
            self:defaultMeta()
    end

    return
        self:write(
            self.metaKey,
            self.meta
        )
end


function SaveManager:loadRun()

    local loaded =
        self:read(
            self.runKey
        )

    if
        type(loaded) ~= "table"
    then
        loaded =
            self:defaultRun()
    end

    if loaded.active ~= true then
        loaded =
            self:defaultRun()
    end

    loaded.achievementRun =
        loaded.achievementRun
        or { buildCardsPlayed = {} }

    loaded.achievementRun.buildCardsPlayed =
        loaded.achievementRun.buildCardsPlayed
        or {}

    loaded.cardLog =
        loaded.cardLog
        or { arenaIndex = 0, currentArenaType = nil, currentTier = 1, entries = {} }
    loaded.usedTacticalCards = loaded.usedTacticalCards or {}
    loaded.tacticalCards = filterTacticalCards(loaded.tacticalCards)

    loaded.cardLog.entries = loaded.cardLog.entries or {}
    loaded.cardLog.arenaIndex = tonumber(loaded.cardLog.arenaIndex) or 0
    loaded.cardLog.currentTier = tonumber(loaded.cardLog.currentTier) or 1

    self.run =
        loaded

    return
        self:copy(
            self.run
        )
end


function SaveManager:saveRun()

    if not self.run then
        self.run =
            self:defaultRun()
    end

    return
        self:write(
            self.runKey,
            self.run
        )
end


function SaveManager:hasActiveRun()

    return
        self.run ~= nil
        and
        self.run.active == true
end


function SaveManager:getRun()

    if not self:hasActiveRun() then
        return nil
    end

    return
        self:copy(
            self.run
        )
end


function SaveManager:startNewRun(heroDeck,tacticalCards)

    -- Jezeli swiadomie startujemy nowy run, zachowaj log poprzedniego
    -- zanim zostanie nadpisany.
    self:archiveCurrentRunCardLog()
    self:clearSecondChance()

    self.run =
        self:defaultRun()

    self.run.active =
        true

    self.run.heroDeck =
        self:copy(
            heroDeck
            or {}
        )

    self.run.tacticalCards =
        self:copy(
            tacticalCards
            or {}
        )

    self:saveRun()

    return
        self:getRun()
end


function SaveManager:updateRun(heroDeck,tacticalCards,mapState,achievementRun)

    if not self:hasActiveRun() then
        return false
    end

    local previousRun
    if achievementRun then
        previousRun=self.run
        self.run=self:copy(self.run)
    end

    if heroDeck then
        self.run.heroDeck =
            self:copy(
                heroDeck
            )
    end

    if tacticalCards then
        self.run.tacticalCards =
            self:copy(
                tacticalCards
            )
    end

    if mapState then

        self.run.mapState =
            self:copy(
                mapState
            )

        self.run.runBonusCards =
            self:copy(
                mapState.runBonusCards
                or self.run.runBonusCards
                or {}
            )
    end

    if achievementRun then self.run.achievementRun=self:copy(achievementRun) end

    local saved=self:saveRun()
    if not saved and previousRun then self.run=previousRun end
    return saved
end


function SaveManager:clearRun()

    self:archiveCurrentRunCardLog()
    self:clearSecondChance()

    self.run =
        self:defaultRun()

    return
        self:saveRun()
end



function SaveManager:markTacticalUsed(cardId)
    -- WOLNA ARENA: zuzycie TACTICAL tylko w tej walce, run fabularny bez zmian.
    if FreeFight and FreeFight.active then
        if cardId then FreeFight.usedTactical = FreeFight.usedTactical or {};FreeFight.usedTactical[tostring(cardId)] = true end
        return true
    end
    if not self:hasActiveRun() or not cardId then return false end
    self.run.usedTacticalCards = self.run.usedTacticalCards or {}
    self.run.usedTacticalCards[tostring(cardId)] = true
    return self:saveRun()
end

function SaveManager:isTacticalUsed(cardId)
    if FreeFight and FreeFight.active then
        return FreeFight.usedTactical ~= nil and FreeFight.usedTactical[tostring(cardId)] == true
    end
    if not self:hasActiveRun() then return false end
    self.run.usedTacticalCards = self.run.usedTacticalCards or {}
    return self.run.usedTacticalCards[tostring(cardId)] == true
end

function SaveManager:getUsedTacticalCards()
    if FreeFight and FreeFight.active then return self:copy(FreeFight.usedTactical or {}) end
    if not self:hasActiveRun() then return {} end
    self.run.usedTacticalCards = self.run.usedTacticalCards or {}
    return self:copy(self.run.usedTacticalCards)
end

------------------------------------------------
-- ACHIEVEMENT RUN STATE
------------------------------------------------

function SaveManager:getAchievementRunState()

    if not self:hasActiveRun() then
        return { buildCardsPlayed = {} }
    end

    self.run.achievementRun =
        self.run.achievementRun
        or { buildCardsPlayed = {} }

    self.run.achievementRun.buildCardsPlayed =
        self.run.achievementRun.buildCardsPlayed
        or {}

    return self:copy(self.run.achievementRun)
end


function SaveManager:setAchievementRunState(state)

    if not self:hasActiveRun() then
        return false
    end

    self.run.achievementRun =
        self:copy(
            state
            or { buildCardsPlayed = {} }
        )

    self.run.achievementRun.buildCardsPlayed =
        self.run.achievementRun.buildCardsPlayed
        or {}

    return self:saveRun()
end




------------------------------------------------
-- DEV RUN CARD LOG
------------------------------------------------

function SaveManager:archiveCurrentRunCardLog()
    if
        not self.run
        or self.run.active ~= true
        or not self.run.cardLog
        or #(self.run.cardLog.entries or {}) == 0
    then
        return false
    end

    if not self.meta then self:loadMeta() end
    self.meta.lastRunCardLog = self:copy(self.run.cardLog)
    self.meta.lastRunCardLog.archived = true
    return self:saveMeta()
end

function SaveManager:beginCardLogArena(arenaType,tier)
    if not self:hasActiveRun() then return false end

    self.run.cardLog =
        self.run.cardLog
        or { arenaIndex = 0, currentArenaType = nil, currentTier = 1, entries = {} }

    self.run.cardLog.entries = self.run.cardLog.entries or {}
    self.run.cardLog.arenaIndex = (tonumber(self.run.cardLog.arenaIndex) or 0) + 1
    self.run.cardLog.currentArenaType = tostring(arenaType or "FIGHT")
    self.run.cardLog.currentTier = math.max(1,math.min(3,tonumber(tier) or 1))

    return self:saveRun()
end

function SaveManager:appendRunCardLog(cardId,category,label)
    if not self:hasActiveRun() then return false end
    -- WOLNA ARENA nie dopisuje kart do logu runu fabularnego.
    if FreeFight and FreeFight.active then return false end
    if category == "HERO" then return false end

    self.run.cardLog =
        self.run.cardLog
        or { arenaIndex = 0, currentArenaType = nil, currentTier = 1, entries = {} }
    self.run.cardLog.entries = self.run.cardLog.entries or {}

    local entries = self.run.cardLog.entries
    entries[#entries+1] = {
        index = #entries + 1,
        arena = tonumber(self.run.cardLog.arenaIndex) or 0,
        arenaType = self.run.cardLog.currentArenaType or "FIGHT",
        tier = tonumber(self.run.cardLog.currentTier) or 1,
        category = tostring(category or "CARD"),
        cardId = tostring(cardId or "?"),
        label = tostring(label or cardId or "?")
    }

    return self:saveRun()
end

function SaveManager:getRunCardLogForDebug()
    if
        self:hasActiveRun()
        and self.run.cardLog
        and #(self.run.cardLog.entries or {}) > 0
    then
        local result = self:copy(self.run.cardLog)
        result.source = "CURRENT"
        return result
    end

    if not self.meta then self:loadMeta() end
    local result = self:copy(self.meta.lastRunCardLog or { arenaIndex = 0, entries = {} })
    result.source = "LAST"
    return result
end


------------------------------------------------
-- OST
------------------------------------------------

function SaveManager:saveLastTeam(heroDeck,tacticalCards)

    if not self.meta then
        self:loadMeta()
    end

    self.meta.lastTeam = {
        heroDeck =
            self:copy(
                heroDeck
                or {}
            ),

        tacticalCards =
            self:copy(
                tacticalCards
                or {}
            )
    }

    return
        self:saveMeta()
end


function SaveManager:getLastTeam()

    if not self.meta then
        self:loadMeta()
    end

    local last =
        self.meta.lastTeam
        or {}

    if
        #(last.heroDeck or {})
        <=
        0
    then
        return nil
    end

    return {
        heroes =
            self:copy(
                last.heroDeck
                or {}
            ),

        tactical =
            self:copy(
                last.tacticalCards
                or {}
            )
    }
end



------------------------------------------------
-- ACHIEVEMENTS META
------------------------------------------------

function SaveManager:resetAchievements()

    if not self.meta then
        self:loadMeta()
    end

    self.meta.achievements = {
        version = 1,
        counters = {},
        completed = {}
    }

    self:saveMeta()

    return self:copy(self.meta.achievements)
end

function SaveManager:getAchievementState()

    if not self.meta then
        self:loadMeta()
    end

    return self:copy(self.meta.achievements or {})
end

------------------------------------------------
-- DEVELOPER UNLOCK OVERRIDE
------------------------------------------------

function SaveManager:setDeveloperUnlockAll(enabled)

    if not self.meta then
        self:loadMeta()
    end

    self.meta.developerUnlockAll =
        enabled == true

    self:saveMeta()

    return
        self.meta.developerUnlockAll
end


function SaveManager:isDeveloperUnlockAll()

    if not self.meta then
        self:loadMeta()
    end

    return
        self.meta.developerUnlockAll
        == true
end


------------------------------------------------
-- DRUGA SZANSA
-- Jedna kopia runu na run. Zapisywana, gdy Izzy zostawia serduszko
-- na polu 7. kolumny; zuzywana (i kasowana) przy GRAJ OD 7. KOLUMNY.
------------------------------------------------

function SaveManager:saveSecondChance(runCopy)
    if type(runCopy)~="table" then return false end
    return self:write(self.secondChanceKey,runCopy)
end

function SaveManager:hasSecondChance()
    if not self:hasActiveRun() then return false end
    local data=self:read(self.secondChanceKey)
    return type(data)=="table" and data.active==true
end

function SaveManager:clearSecondChance()
    if saveLocalData then pcall(saveLocalData,self.secondChanceKey,nil) end
end

-- Zwraca kopie i od razu ja kasuje (druga szansa jest jednorazowa).
function SaveManager:takeSecondChance()
    local data=self:read(self.secondChanceKey)
    self:clearSecondChance()
    if type(data)~="table" or data.active~=true then return nil end
    return data
end
