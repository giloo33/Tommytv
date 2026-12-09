-- AchievementManager.lua | 2026-12-09
-- Hooligan Numer Jeden by Tomasz Ortyl
-- RELEASE | removed status text file write to the shared iPad files pack (it made the Android export bundle a second copy of the project, +110 MB)
-- FILM REVEAL | CALA HISTORIA (FILM) is listed as a pending unlock reward until its after-arena screen is acknowledged (filmRevealScreens); the bonus scene still waits in FILMIKI
-- FILM 13 | finale film (Bolo defeat) can be unlocked outside the 12-film count; also unlocked for players who already beat the game
-- REQUIRES | achievements may need a second achievement first (def.requires); completing it re-checks the dependants
-- NO MERCY LIVE | 33 kills in one arena with no hero death, checked on every kill (package enemies count too)
-- PLAYTEST | enemy kills and hero deaths feed STATYSTYKI TESTU (story only)
-- FREE FIGHT | reward label for MODE achievements
-- META progress, unlock queries, counters, conditions and developer status export.

AchievementManager = class()

function AchievementManager:init(saveManager)
    self.saveManager = saveManager
    self.battleState = nil
    self.dirty = false
    self.flushTimer = 0
    self:ensureState()
    -- Po obnizeniu progow: postep juz powyzej nowego progu odblokowuje od razu
    -- (nagroda pokaze sie po najblizszej arenie).
    if AchievementData and AchievementData.byMetric and self.state then
        for metric in pairs(AchievementData.byMetric) do
            self:refreshMetric(metric,true)
        end
        self:save()
    end
end

function AchievementManager:ensureState()
    if not self.saveManager then return end
    if not self.saveManager.meta then self.saveManager:loadMeta() end

    local state = self.saveManager.meta.achievements
    if type(state) ~= "table" then state = {} end

    state.version = state.version or 1
    state.counters = state.counters or {}
    state.completed = state.completed or {}
    state.storyFilms = state.storyFilms or {}
    -- Plansza "ODKRYLES UKRYTY FILM" po arenie (osobno od revealedRewards,
    -- ktore steruje jednorazowym odtworzeniem sceny w menu FILMIKI).
    state.filmRevealScreens = state.filmRevealScreens or {}
    -- Existing progress predates the reveal screen integration. Mark only those
    -- historical unlocks seen once; new completions are shown after the arena.
    if type(state.revealedRewards) ~= "table" then
        state.revealedRewards = {}
        for id,done in pairs(state.completed) do
            if done == true then state.revealedRewards[id] = true end
        end
        self.saveManager:saveMeta()
    end

    self.saveManager.meta.achievements = state
    self.state = state

    ------------------------------------------------
    -- SYNCHRONIZACJA ACHIEVEMENTOW METRYCZNYCH
    --
    -- Gdy zmieniamy katalog/prog achievementu, stary zapis moze miec
    -- juz nabity licznik, ale nie miec ustawionego completed.
    -- Przy zmianie progressVersion przeliczamy wszystkie achievementy
    -- oparte o metric bez zerowania licznikow.
    ------------------------------------------------
    local catalogVersion =
        AchievementData
        and tonumber(AchievementData.progressVersion)
        or 1

    if (tonumber(state.version) or 1) < catalogVersion then
        local changed = false

        for _,def in ipairs(AchievementData and AchievementData.list or {}) do
            if def.metric and def.target then
                local current =
                    tonumber(state.counters[def.metric])
                    or 0

                if current >= def.target and state.completed[def.id] ~= true then
                    state.completed[def.id] = true
                    changed = true
                end
            end
        end

        state.version = catalogVersion

        if changed and self.saveManager then
            self.saveManager:saveMeta()
        end
    end
end

function AchievementManager:save()
    if self.saveManager then
        self.saveManager:saveMeta()
    end
    self.dirty = false
    self.flushTimer = 0
end

function AchievementManager:markDirty()
    self.dirty = true
end

function AchievementManager:update(dt)
    if not self.dirty then return end
    self.flushTimer = (self.flushTimer or 0) + (dt or 0)
    if self.flushTimer >= 0.50 then
        self:save()
    end
end

function AchievementManager:completeAllAchievements()
    self:ensureState()

    for _,def in ipairs(AchievementData and AchievementData.list or {}) do
        if def.rewardType ~= "FILM" then
            self.state.completed[def.id] = true
            -- Developer's bulk unlock is not an earned post-arena reward.
            self.state.revealedRewards[def.id] = true
            if def.metric and def.target then
                local current = tonumber(self.state.counters[def.metric]) or 0
                if current < def.target then
                    self.state.counters[def.metric] = def.target
                end
            end
        end
    end

    self:save()
    return true
end

function AchievementManager:resetProgress()
    if self.saveManager and self.saveManager.resetAchievements then
        self.saveManager:resetAchievements()
    end
    self:ensureState()
end

function AchievementManager:isDeveloperUnlockAll()
    return self.saveManager and self.saveManager:isDeveloperUnlockAll() == true
end

function AchievementManager:getCounter(metric)
    self:ensureState()
    return tonumber(self.state.counters[metric]) or 0
end

function AchievementManager:setCounter(metric,value,skipSave)
    if not metric then return 0 end
    self:ensureState()
    self.state.counters[metric] = math.max(0,tonumber(value) or 0)
    self:refreshMetric(metric,true)
    if skipSave then self:markDirty() else self:save() end
    return self.state.counters[metric]
end

function AchievementManager:add(metric,amount,skipSave)
    if not metric then return 0 end
    if self:isDeveloperUnlockAll() then return self:getCounter(metric) end
    amount = tonumber(amount) or 1
    local value = self:getCounter(metric) + amount
    self.state.counters[metric] = math.max(0,value)
    self:refreshMetric(metric,true)
    if skipSave then self:markDirty() else self:save() end
    return self.state.counters[metric]
end

function AchievementManager:isCompleted(id)
    self:ensureState()
    return self.state.completed[id] == true
end

function AchievementManager:complete(id,skipSave)
    local def = AchievementData and AchievementData.get(id) or nil
    if not def or (def.rewardType~="FILM" and self:isDeveloperUnlockAll()) then return false end
    self:ensureState()
    if self.state.completed[id] == true then return false end
    self.state.completed[id] = true

    if def.rewardType == "HERO" and HeroRoster and HeroRoster.unlock then
        HeroRoster.unlock(def.rewardId)
    end

    -- Osiagniecia czekajace na to jako drugi warunek (np. CALA HISTORIA
    -- po UKONCZ GRE) sprawdzamy od razu jeszcze raz.
    for _,other in ipairs(AchievementData.list or {}) do
        if other.requires == id and other.metric then
            self:refreshMetric(other.metric,true)
        end
    end

    if skipSave then self:markDirty() else self:save() end
    return true
end

function AchievementManager:refreshMetric(metric,skipSave)
    if not AchievementData or not AchievementData.byMetric then return end
    local ids = AchievementData.byMetric[metric] or {}
    local changed = false

    for _,id in ipairs(ids) do
        local def = AchievementData.get(id)
        if def and def.target and self:getCounter(metric) >= def.target
            and (not def.requires or self.state.completed[def.requires] == true) then
            if self:complete(id,true) then changed = true end
        end
    end

    if changed and not skipSave then self:save() end
end

-- Ordered rewards that were genuinely unlocked but not yet acknowledged with GO.
-- Kept in META so a defeat or app restart does not silently discard rewards.
function AchievementManager:getPendingUnlockRewards()
    self:ensureState()
    local result, seen = {}, {}
    for _,def in ipairs(AchievementData and AchievementData.list or {}) do
        if self.state.completed[def.id] == true
            and self.state.revealedRewards[def.id] ~= true
            and (def.rewardType == "CARD" or def.rewardType == "HERO"
                or (def.rewardType == "FILM" and self.state.filmRevealScreens[def.id] ~= true))
            and def.rewardId ~= nil then
            local key = tostring(def.rewardType)..":"..tostring(def.rewardId)
            if not seen[key] then
                result[#result+1] = {
                    achievementId=def.id,
                    rewardType=def.rewardType,
                    rewardId=def.rewardId,
                    screenOnly=def.rewardType == "FILM" or nil
                }
                seen[key] = true
            end
        end
    end
    return result
end

function AchievementManager:markUnlockRewardRevealed(item)
    if not item or not item.achievementId then return end
    self:ensureState()
    -- FILM: tylko plansza po arenie; scena nadal czeka w menu FILMIKI.
    if item.rewardType == "FILM" and item.screenOnly then
        self.state.filmRevealScreens[item.achievementId] = true
        self:save()
        return
    end
    self.state.revealedRewards[item.achievementId] = true
    -- Other achievements can theoretically give the same reward; mark them too.
    for _,def in ipairs(AchievementData and AchievementData.list or {}) do
        if self.state.completed[def.id] == true
            and def.rewardType == item.rewardType
            and def.rewardId == item.rewardId then
            self.state.revealedRewards[def.id] = true
        end
    end
    self:save()
end

function AchievementManager:isStoryFilmUnlocked(column)
    self:ensureState()
    if self.state.storyFilms[tostring(column)] == true then return true end
    -- FILMIK 13 (pokonanie Bolo): odblokowany rowniez wstecz, jesli gra
    -- zostala juz ukonczona przed dodaniem tego filmiku do menu.
    if column == AchievementData.finalFilmId then
        return self:getCounter("game_completed") >= 1
    end
    return false
end

function AchievementManager:unlockStoryFilm(column)
    if type(column)~="number" or column%1~=0 or column<1 then return false end
    if column>AchievementData.storyFilmCount and column~=AchievementData.finalFilmId then return false end
    if self:isStoryFilmUnlocked(column) then return false end
    self.state.storyFilms[tostring(column)] = true
    local count = 0
    for i=1,AchievementData.storyFilmCount do
        if self.state.storyFilms[tostring(i)] then count=count+1 end
    end
    self:setCounter("story_films_unlocked",count)
    return true
end

function AchievementManager:hasPendingStoryBonus()
    return self:isCompleted("story_all_films")
        and not self.state.revealedRewards.story_all_films
end

function AchievementManager:markStoryBonusRevealed()
    local def=AchievementData.get("story_all_films")
    self:markUnlockRewardRevealed({
        achievementId=def.id,rewardType=def.rewardType,rewardId=def.rewardId
    })
end

function AchievementManager:getProgress(id)
    local def = AchievementData and AchievementData.get(id) or nil
    if not def then return 0,nil end
    if def.metric and def.target then
        return math.min(self:getCounter(def.metric),def.target),def.target
    end
    return self:isCompleted(id) and 1 or 0,1
end

function AchievementManager:isHeroUnlocked(heroId)
    if not heroId then return false end
    if self:isDeveloperUnlockAll() then return true end
    if AchievementData and AchievementData.startUnlockedHeroes[heroId] then return true end

    local achievementId = AchievementData and AchievementData.getAchievementForHero(heroId) or nil
    return achievementId and self:isCompleted(achievementId) or false
end

function AchievementManager:isCardUnlocked(cardId)
    if not cardId then return false end
    if self:isDeveloperUnlockAll() then return true end

    local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[cardId] or nil
    if def and def.cardFamily == "BUILD" then return true end

    if AchievementData and AchievementData.startUnlockedCards[cardId] then return true end

    local achievementId = AchievementData and AchievementData.getAchievementForCard(cardId) or nil
    return achievementId and self:isCompleted(achievementId) or false
end

function AchievementManager:isTacticalUnlocked(cardId)
    return self:isCardUnlocked(cardId)
end

function AchievementManager:getAchievementForReward(rewardType,rewardId)
    if not AchievementData then return nil end
    if rewardType == "HERO" then
        return AchievementData.getAchievementForHero(rewardId)
    end
    return AchievementData.getAchievementForCard(rewardId)
end

function AchievementManager:getLockedLines(rewardType,rewardId,language)
    local id = self:getAchievementForReward(rewardType,rewardId)
    local def = id and AchievementData.get(id) or nil
    if not def then
        return {"BRAK ACHIEVEMENTU"}
    end

    local lang = language == "EN" and "EN" or "PL"
    local source = def[lang] or def.PL or {}
    local lines = {}
    for _,line in ipairs(source) do table.insert(lines,line) end

    if def.metric and def.target then
        table.insert(lines,"")
        local current,target = self:getProgress(id)
        table.insert(lines,string.format("%s / %s",self:formatNumber(current),self:formatNumber(target)))
    end

    return lines
end

function AchievementManager:formatNumber(value)
    local s = tostring(math.floor(tonumber(value) or 0))
    local sign = ""
    if string.sub(s,1,1) == "-" then sign="-"; s=string.sub(s,2) end
    local out = ""
    while #s > 3 do
        out = " "..string.sub(s,-3)..out
        s = string.sub(s,1,#s-3)
    end
    return sign..s..out
end

------------------------------------------------
-- EVENT API / BATTLE STATE
------------------------------------------------

function AchievementManager:beginBattle(heroDeck)
    local deck = heroDeck or {}
    self.battleState = {
        heroDeckSize = #deck,
        heroTotals = {},
        livingDeckCards = {},
        heroCardClassesPlayed = {},
        heroDeaths = 0,
        heroSpawns = 0,
        enemyKills = 0,
        totalDamage = 0,
        buildPlays = 0,
        elapsed = 0,
        izzyDamageTaken = 0
    }
end

function AchievementManager:ensureBattleState()
    if not self.battleState then
        self:beginBattle({})
    end
    return self.battleState
end

-- Per-arena totals for the 12 hero TYPES, including every copy and dead units.
-- Separate from permanent unlocks: developer unlock mode still records these.
local battleHeroOrder={"sebix","alberto","chudy","krakowiak","sasha","wariat",
    "szajba","ojciec","franco","maria","jobless","anna"}
function AchievementManager:getBattleHeroTotals(heroId)
    local valid=false
    for _,id in ipairs(battleHeroOrder) do if heroId==id then valid=true;break end end
    if not valid then return nil end -- Izzy, enemy and unattributed effects excluded.
    local b=self:ensureBattleState()
    b.heroTotals=b.heroTotals or {}
    b.heroTotals[heroId]=b.heroTotals[heroId] or {heroId=heroId,plays=0,damage=0,kills=0}
    return b.heroTotals[heroId]
end
function AchievementManager:getBattleHeroSummary()
    local result={heroes={},winner=nil}
    local totals=self.battleState and self.battleState.heroTotals or {}
    for _,id in ipairs(battleHeroOrder) do
        local v=totals[id] or {}
        local row={heroId=id,plays=v.plays or 0,damage=v.damage or 0,kills=v.kills or 0}
        result.heroes[#result.heroes+1]=row
        local best=result.winner
        if row.damage>0 and (not best or row.damage>best.damage
            or (row.damage==best.damage and row.kills>best.kills)
            or (row.damage==best.damage and row.kills==best.kills and row.plays>best.plays)) then
            result.winner=row
        end
    end
    return result -- Snapshot; presentation must not modify battle counters.
end

function AchievementManager:recordHeroPlayed(heroId)
    local stats=self:getBattleHeroTotals(heroId)
    if stats then stats.plays=stats.plays+1 end
    local className = getHeroDevelopmentClass and getHeroDevelopmentClass(heroId) or nil
    if className then self:ensureBattleState().heroCardClassesPlayed[className] = true end
    self:add("hero_play:"..tostring(heroId),1)
end

function AchievementManager:recordHeroSpawned(heroId,deckCardUID)
    local b = self:ensureBattleState()
    b.heroSpawns = b.heroSpawns + 1
    if deckCardUID then b.livingDeckCards[tostring(deckCardUID)] = true end
end

function AchievementManager:recordHeroDeath(heroId,deckCardUID)
    local b = self:ensureBattleState()
    b.heroDeaths = (b.heroDeaths or 0) + 1
    if PlaytestStats and not (FreeFight and FreeFight.active) then PlaytestStats:add("heroesLost",1,true) end
    if deckCardUID then b.livingDeckCards[tostring(deckCardUID)] = nil end
end

function AchievementManager:recordCardPlayed(cardId)
    local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[cardId] or nil
    if def and def.cardFamily == "BUILD" then
        self:recordBuildCardPlayed(cardId)
        return
    end

    self:add("card_play:"..tostring(cardId),1,true)
    if cardId == "free_izzy_hp_50" or cardId == "free_izzy_hp_100" then
        self:add("izzy_hp_upgrade_plays",1,true)
    end
    self:save()
end

function AchievementManager:recordBuildCardPlayed(cardId)
    if not cardId then return end
    self:ensureBattleState()
    local state=self.battleState
    state.buildPlays = state.buildPlays + 1
    state.pendingBuildCards=state.pendingBuildCards or {}
    state.pendingBuildCards[cardId]=true
end

function AchievementManager:buildCheckpointState()
    local runState=self.saveManager:getAchievementRunState()
    for id in pairs(self.battleState and self.battleState.pendingBuildCards or {}) do
        runState.buildCardsPlayed[id]=true
    end
    return runState
end

function AchievementManager:confirmBuildCheckpoint(runState)
    local pending=self.battleState and self.battleState.pendingBuildCards
    if not pending or not next(pending) then return end
    self.battleState.pendingBuildCards=nil
    for id in pairs(pending) do self:add("card_play:"..tostring(id),1,true) end
    local developerOverride=self:isDeveloperUnlockAll()
    local paths = {
        {"melee_build_damage_x125","melee_build_damage_x150","melee_build_damage_x200"},
        {"ranged_build_damage_x125","ranged_build_damage_x150","ranged_build_damage_x200"},
        {"tank_build_damage_x125","tank_build_damage_x150","tank_build_damage_x200"},
        {"bleed_build_bleed_x125","bleed_build_bleed_x150","bleed_build_bleed_x200"}
    }

    for _,path in ipairs(paths) do
        local completePath = true
        for _,id in ipairs(path) do
            if runState.buildCardsPlayed[id] ~= true then
                completePath = false
                break
            end
        end
        if completePath then
            -- Podczas dev override nie modyfikujemy prawdziwego META progressu.
            if not developerOverride then
                self:complete("gold_overkill_all",true)
            end
            break
        end
    end
    self:save()
end

function AchievementManager:recordRespectSpent(amount)
    self:add("respect_spent",math.max(0,tonumber(amount) or 0))
end

function AchievementManager:recordBattleCompleted(livingHeroes)
    self:add("battles_completed",1,true)
    self:evaluateBattleCompletion(livingHeroes)
    self:save()
end

function AchievementManager:recordEnemyKilled(heroId,className)
    local stats=self:getBattleHeroTotals(heroId)
    if stats then stats.kills=stats.kills+1 end
    local b = self:ensureBattleState()
    b.enemyKills = (b.enemyKills or 0) + 1
    if PlaytestStats and not (FreeFight and FreeFight.active) then PlaytestStats:add("enemiesKilled",1,true) end

    if not self:isCompleted("tactic_no_mercy") then self:checkNoMercy() end

    local c = string.lower(tostring(className or ""))
    if c ~= "" then self:add("kills_"..c,1,true) end
    if heroId == "sasha" then self:add("kills_sasha",1,true) end
end

function AchievementManager:recordDamage(amount,heroId,className,damageKind)
    amount = math.max(0,tonumber(amount) or 0)
    if amount <= 0 then return end
    local stats=self:getBattleHeroTotals(heroId)
    if stats then stats.damage=stats.damage+amount end
    local b = self:ensureBattleState()
    b.totalDamage = b.totalDamage + amount
    self:add("total_damage",amount,true)
    if string.lower(tostring(className or "")) == "ranged" then
        self:add("ranged_damage",amount,true)
    end
    if heroId == "wariat" and string.lower(tostring(damageKind or "")) == "bleed" then
        self:add("wariat_bleed_damage",amount,true)
    end
end

function AchievementManager:recordHeroDamageTaken(amount,heroId)
    amount = math.max(0,tonumber(amount) or 0)
    if amount <= 0 then return end

    -- GOLD HP dotyczy przyjetego damage przez przywolanych HERO.
    -- Izzy nie nabija tego licznika.
    if heroId ~= "izzy" then
        self:add("hero_damage_taken",amount,true)
    end

    if heroId == "izzy" then
        local b = self:ensureBattleState()
        b.izzyDamageTaken = (b.izzyDamageTaken or 0) + amount
    end
end

function AchievementManager:recordHealing(amount,heroId)
    amount = math.max(0,tonumber(amount) or 0)
    if amount > 0 and heroId == "maria" then self:add("maria_healing",amount) end
end

function AchievementManager:recordEnemyStunned(count)
    self:add("enemies_stunned",math.max(0,tonumber(count) or 1))
end

function AchievementManager:recordBinDamage(amount)
    self:add("bin_damage",math.max(0,tonumber(amount) or 0))
end

function AchievementManager:evaluateLiveConditions(livingHeroes)
    local list = livingHeroes or {}
    local classSeen = {}
    local unique = {}
    local franco = 0
    local livingDeckCardCount = 0

    for _,hero in ipairs(list) do
        if hero and not hero.dead and not hero.removed and hero.team == "hero" then
            local id = hero.summonType or hero.unitType
            if id and id ~= "izzy" then
                unique[id] = true
                local className = getHeroDevelopmentClass and getHeroDevelopmentClass(id) or nil
                if className then classSeen[className] = true end
                if id == "franco" then franco = franco + 1 end
                if hero._deckCardUID then livingDeckCardCount = livingDeckCardCount + 1 end
            end
        end
    end

    if classSeen.melee and classSeen.ranged and classSeen.tank and classSeen.support and classSeen.bleed then
        self:complete("free_reset_hero_hp",true)
    end

    local b = self:ensureBattleState()
    if (b.heroDeckSize or 0) > 0 and livingDeckCardCount >= (b.heroDeckSize or 0) then
        self:complete("tactic_army",true)
    end

    return {
        classSeen = classSeen,
        unique = unique,
        franco = franco,
        livingDeckCardCount = livingDeckCardCount
    }
end

function AchievementManager:evaluateBattleCompletion(livingHeroes)
    local b = self:ensureBattleState()
    local live = self:evaluateLiveConditions(livingHeroes)
    local used = b.heroCardClassesPlayed or {}

    local function onlyAllowed(primary,a,b2)
        if used[primary] ~= true then return false end
        for className,value in pairs(used) do
            if value and className ~= primary and className ~= a and className ~= b2 then
                return false
            end
        end
        return true
    end

    if onlyAllowed("melee","support","ranged") then self:complete("tactic_spartan",true) end
    if onlyAllowed("tank","support","ranged") then self:complete("tactic_wall",true) end
    if onlyAllowed("bleed","support","ranged") then self:complete("tactic_bloody_street",true) end

    local artillery = AchievementData.get("tactic_artillery")
    if artillery and (live.franco or 0) >= artillery.minimumAlive then
        self:complete("tactic_artillery",true)
    end

    local uniqueCount = 0
    for _ in pairs(live.unique or {}) do uniqueCount = uniqueCount + 1 end
    if uniqueCount >= 12 then self:complete("tactic_everyone_out",true) end

    self:checkNoMercy()
end

-- NO MERCY: 33 zabitych w jednej arenie, zanim zginie jakikolwiek HERO.
-- Sprawdzane na biezaco (kazde zabojstwo) i na koncu areny.
function AchievementManager:checkNoMercy()
    if FreeFight and FreeFight.active then return end
    local b = self:ensureBattleState()
    local def = AchievementData.get("tactic_no_mercy")
    local need = def and def.noMercyKills or 33
    if (b.enemyKills or 0) >= need and (b.heroDeaths or 0) <= 0 then
        self:complete("tactic_no_mercy",true)
    end
end


function AchievementManager:getRewardLabel(def,language)
    if not def then return "?" end
    local lang = language == "EN" and "EN" or "PL"

    if def.rewardType == "FILM" then
        return def.title[lang]
    end
    if def.rewardType == "MODE" then
        return (def.rewardLabel and def.rewardLabel[lang]) or (def.title and def.title[lang]) or "MODE"
    end
    if def.rewardType == "HERO" then
        local hero = HeroRoster and HeroRoster.data and HeroRoster.data[def.rewardId] or nil
        local displayName = HeroInfoData and HeroInfoData.getDisplayName
            and HeroInfoData.getDisplayName(def.rewardId,lang)
        return displayName or (hero and hero.name) or string.upper(tostring(def.rewardId or def.id))
    end

    local card = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[def.rewardId] or nil
    if card then
        local loc = card[lang] or card.PL or card.EN
        if loc then
            local parts = {}
            local title = tostring(loc.title or "")
            if title ~= "" then table.insert(parts,title) end
            for _,line in ipairs(loc.lines or {}) do
                local v = tostring(line or "")
                if v ~= "" then table.insert(parts,v) end
            end
            if #parts > 0 then return table.concat(parts," ") end
        end
    end

    return string.upper(tostring(def.rewardId or def.id))
end

function AchievementManager:buildStatusRows(language)
    local rows = {}
    local currentCategory = nil
    for _,def in ipairs(AchievementData and AchievementData.list or {}) do
        if currentCategory ~= def.category then
            currentCategory = def.category
            table.insert(rows,{kind="CATEGORY",label=currentCategory})
        end

        local progress
        if def.metric and def.target then
            local current,target = self:getProgress(def.id)
            progress = self:formatNumber(current).." / "..self:formatNumber(target)
        else
            progress = ""
        end

        local lang = language == "EN" and "EN" or "PL"
        local descLines = def[lang] or def.PL or def.EN or {}
        local description = table.concat(descLines,"  ")

        table.insert(rows,{
            kind="ACHIEVEMENT",
            id=def.id,
            label=self:getRewardLabel(def,language),
            description=description,
            progress=progress,
            state=self:isCompleted(def.id) and "UNLOCKED" or "LOCKED"
        })
    end
    return rows
end

------------------------------------------------
-- DEV STATUS
------------------------------------------------
function AchievementManager:buildStatusText(language)
    language=language or (Localization and Localization.currentLanguage) or "PL"
    local title=language=="EN" and "ACHIEVEMENT STATUS" or "STATUS ACHIEVEMENTOW"
    local lines = {
        title,
        "================================",
        ""
    }

    for _,row in ipairs(self:buildStatusRows(language)) do
        if row.kind == "CATEGORY" then
            table.insert(lines,"")
            table.insert(lines,"["..row.label.."]")
        else
            table.insert(lines,string.format("%-28s %-22s %s",row.label,row.progress,row.state))
        end
    end

    return table.concat(lines,"\n")
end

function AchievementManager:exportStatusText()
    local text = self:buildStatusText()
    print(text)

    -- RELEASE | bez zapisu pliku do wspolnego pakietu plikow iPada: samo odwolanie
    -- sprawialo, ze eksport Android dolaczal caly ten pakiet
    -- (druga kopia projektu, +110 MB).
    local saved = false

    if saveLocalData then
        pcall(saveLocalData,"achievement_status_text",text)
    end

    return text,saved
end
