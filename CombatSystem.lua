-- CombatSystem.lua | 2026-11-30
-- Hooligan Numer Jeden by Tomasz Ortyl
-- IZZY BUILD | Izzy melee hits use MELEE build, brick/bottle use RANGED build
-- OVERKILL V1 | 50% class / 100% ALL, shared pool, no chain
-- TACTICAL V3 | czasowe mnozniki damage / bleed
CombatSystem = class()

function CombatSystem:init(combatText)

    self.combatText =
    combatText
end


-- =========================================================
-- LICZBY BEZ ZBĘDNEGO .0
-- 48.0 -> "48"
-- 7.5  -> "7.5"
-- =========================================================

function CombatSystem:formatNumber(value)

    value =
        tonumber(value)
        or 0

    return tostring(
        math.floor(
            value + 0.5
        )
    )
end


-- =========================================================
-- DAMAGE
-- =========================================================

-- Continuous boss-finale pressure, evaluated per hit/tick from unmodified stats.
function getBoloMinionDamageMultiplier(target,hitData)
    local boss=boloBossRef
    if not boss or boloBossSpawned~=true or boloBossDefeated
        or boss.dead or boss.removed or not boss.isAlive or not boss:isAlive()
        or not target or target.team~='hero' then return 1 end
    local kind=hitData and hitData.type
    if kind~='melee' and kind~='brick' and kind~='bottle' and kind~='bleed' then return 1 end
    local source=hitData and hitData.source
    local minions={pala=true,szczur=true,ethan=true,london=true,pavel=true,byk=true,
        zomo1=true,zomo_tarcza=true,zomo_andrzej=true}
    local eligible=false
    for _=1,5 do
        if not source then break end
        local id=source.unitType or source.summonType
        if source.team=='enemy' and minions[id] then eligible=true;break end
        source=source.owner or source.actor or source.source
    end
    if not eligible then return 1 end
    local ratio=math.max(0,math.min(1,(boss.hp or 0)/math.max(1,boss.maxHP or 1)))
    if ratio>=.70 then return 1 end
    if ratio>=.35 then return 1+(.70-ratio)/.35*.60 end
    return 1.60+(.35-ratio)/.35*.60
end

function CombatSystem:damage(target, hitData)

    if
        not target
        or
        target.dead
        or
        target.removed
    then

        return 0
    end


    hitData =
        hitData or {}


    local amount =
        math.max(
            0,
            hitData.amount or 0
        )


    ------------------------------------------------
    -- NOWE PROSTE DAMAGE MELEE
    -- +10 i +20 dodajemy do kazdego normalnego trafienia
    -- CHUDY / ALBERTO / JOBLESS.
    -- +25% mnozy wynik po dodatkach.
    ------------------------------------------------
    local meleeSource =
        hitData.source
        and hitData.source.team == "hero"
        and
        (
            hitData.source.summonType == "chudy"
            or hitData.source.unitType == "chudy"
            or hitData.source.summonType == "alberto"
            or hitData.source.unitType == "alberto"
            or hitData.source.summonType == "jobless"
            or hitData.source.unitType == "jobless"
        )

    if
        meleeSource
        and hitData.type ~= "bleed"
        and meleeCardEffects
    then
        if (meleeCardEffects.damage10Timer or 0) > 0 then
            amount =
                amount
                + 10 * (meleeCardEffects.damage10Power or 1)
        end

        if (meleeCardEffects.damage20Timer or 0) > 0 then
            amount =
                amount
                + 20 * (meleeCardEffects.damage20Power or 1)
        end

        if
            (meleeCardEffects.damage25Timer or 0) > 0
            or (meleeCardEffects.hardFistsTimer or 0) > 0
        then
            amount =
                amount
                * (1 + 0.25 * (meleeCardEffects.damage25Power or 1))
        end
    end


    ------------------------------------------------
    -- BLUE MELEE: KNOCKOUT
    -- Przez 20 s liczymy WSZYSTKIE bezposrednie trafienia MELEE.
    -- Kazde 5. trafienie dostaje +20 DMG.
    ------------------------------------------------
    if
        meleeSource
        and hitData.type ~= "bleed"
        and meleeCardEffects
        and (meleeCardEffects.knockoutTimer or 0) > 0
    then
        meleeCardEffects.knockoutHitCount =
            (meleeCardEffects.knockoutHitCount or 0)
            +
            1

        if meleeCardEffects.knockoutHitCount >= 5 then
            meleeCardEffects.knockoutHitCount = 0

            amount =
                amount
                +
                20

            hitData.meleeKnockout =
                true
        end
    end



    ------------------------------------------------
    -- BLUE RANGED
    ------------------------------------------------

    local rangedSource =
        hitData.source
        and hitData.source.team == "hero"
        and
        (
            hitData.source.summonType == "sebix"
            or hitData.source.unitType == "sebix"
            or hitData.source.summonType == "ojciec"
            or hitData.source.unitType == "ojciec"
            or hitData.source.summonType == "franco"
            or hitData.source.unitType == "franco"
        )

    ------------------------------------------------
    -- NOWE PROSTE DAMAGE TANK
    -- SASHA / JANKY(SZAJBA)
    ------------------------------------------------
    local tankHeroSource =
        hitData.source
        and hitData.source.team == "hero"
        and
        (
            hitData.source.summonType == "sasha"
            or hitData.source.unitType == "sasha"
            or hitData.source.summonType == "szajba"
            or hitData.source.unitType == "szajba"
        )

    if tankHeroSource and hitData.type ~= "bleed" and tankCardEffects then
        if (tankCardEffects.damage10Timer or 0) > 0 then amount = amount + 10 * (tankCardEffects.damage10Power or 1) end
        if (tankCardEffects.damage20Timer or 0) > 0 then amount = amount + 20 * (tankCardEffects.damage20Power or 1) end
        if (tankCardEffects.damage25Timer or 0) > 0 then amount = amount * (1 + 0.25 * (tankCardEffects.damage25Power or 1)) end
    end


    ------------------------------------------------
    -- NOWE PROSTE DAMAGE BLEED
    -- CRACOV / WARSAW BOY / FATHER.
    -- Dotyczy normalnych trafien bohaterow, nie tickow BLEED.
    -- +10 i +20 sa addytywne, potem +25%.
    ------------------------------------------------
    local bleedHeroSource =
        hitData.source
        and hitData.source.team == "hero"
        and
        (
            hitData.source.summonType == "krakowiak"
            or hitData.source.unitType == "krakowiak"
            or hitData.source.summonType == "wariat"
            or hitData.source.unitType == "wariat"
            or hitData.source.summonType == "ojciec"
            or hitData.source.unitType == "ojciec"
        )

    if
        bleedHeroSource
        and hitData.type ~= "bleed"
        and hitData.type ~= "bleed_finisher"
        and bleedCardEffects
    then
        if (bleedCardEffects.damage10Timer or 0) > 0 then
            amount =
                amount
                + 10 * (bleedCardEffects.damage10Power or 1)
        end

        if (bleedCardEffects.damage20Timer or 0) > 0 then
            amount =
                amount
                + 20 * (bleedCardEffects.damage20Power or 1)
        end

        if (bleedCardEffects.damage25Timer or 0) > 0 then
            amount =
                amount
                * (1 + 0.25 * (bleedCardEffects.damage25Power or 1))
        end
    end


    ------------------------------------------------
    -- NOWE PROSTE DAMAGE RANGED
    -- +10 i +20 sa dodatkiem do kazdego normalnego trafienia.
    -- +25% mnozy wynik po dodatkach.
    -- BLEED nie jest tutaj liczony jako normalny hit RANGED.
    ------------------------------------------------
    if
        rangedSource
        and hitData.type ~= "bleed"
        and rangedCardEffects
    then
        if (rangedCardEffects.damage10Timer or 0) > 0 then
            amount =
                amount
                + 10 * (rangedCardEffects.damage10Power or 1)
        end

        if (rangedCardEffects.damage20Timer or 0) > 0 then
            amount =
                amount
                + 20 * (rangedCardEffects.damage20Power or 1)
        end

        if
            (rangedCardEffects.damage25Timer or 0) > 0
            or (rangedCardEffects.heavyFireTimer or 0) > 0
        then
            amount =
                amount
                * (1 + 0.25 * (rangedCardEffects.damage25Power or 1))
        end
    end

    ------------------------------------------------
    -- ACTION TIER II / III - PERMANENTNY ROZWOJ KLASY
    -- +5/+10 liczy sie na KAZDE bezposrednie trafienie.
    -- X1.5 / X2 mnoza wynik po dodatkach.
    -- 20% HIT X2 losuje osobno dla kazdego bezposredniego hitu.
    ------------------------------------------------
    local developmentClass =
        getHeroDevelopmentClass
        and getHeroDevelopmentClass(hitData.source)
        or nil

    -- IZZY rosnie z druzyna: cios/kopniak liczy sie jak MELEE,
    -- cegla/butelka jak RANGED (te same BUILD, +5/+10 i mnozniki areny).
    if not developmentClass and hitData.source
        and (hitData.source.unitType == "izzy" or hitData.source == izzy) then
        developmentClass = (hitData.type == "melee") and "melee" or "ranged"
    end

    local permanentUpgrade =
        developmentClass
        and getPermanentClassUpgrade
        and getPermanentClassUpgrade(developmentClass)
        or nil

    local directHeroHit =
        hitData.source
        and hitData.source.team == "hero"
        and hitData.type ~= "bleed"
        and hitData.type ~= "bleed_finisher"
        and hitData.type ~= "status"
        and hitData.type ~= "overkill"

    ------------------------------------------------
    -- CLASS ROLE: MELEE FINISHER
    -- MELEE zadaje +30% bezposredniego DMG celom, ktore PRZED ciosem
    -- maja mniej niz 40% MAX HP. Dotyczy Chudego / Jobless / Alberto.
    ------------------------------------------------
    if
        directHeroHit
        and developmentClass == "melee"
        and target
        and target.team == "enemy"
        and (target.maxHP or 0) > 0
        and ((target.hp or 0) / target.maxHP) < 0.40
    then
        amount = amount * 1.30
        hitData.meleeFinisher = true
    end

    if directHeroHit and permanentUpgrade and developmentClass ~= "support" then
        -- Trwały class flatDamage jest częścią bazowego BUILD-u i
        -- wchodzi przed mnożniki klasy.
        local classFlat =
            permanentClassUpgrades
            and permanentClassUpgrades[developmentClass]
            and (permanentClassUpgrades[developmentClass].flatDamage or 0)
            or 0

        amount = amount + classFlat
        amount = amount * (permanentUpgrade.damageMultiplier or 1)

        if
            (permanentUpgrade.hitX2Chance or 0) > 0
            and math.random() < permanentUpgrade.hitX2Chance
        then
            amount = amount * 2
            hitData.classHitX2 = true
        end
    end

    ------------------------------------------------
    -- NIEBIESKIE +5 / +10 DAMAGE - KOLEJNOŚĆ KART
    --
    -- Offset jest już historycznie przemnożony tylko przez te
    -- BUILD/GOLD mnożniki, które zostały dobrane PO nim.
    -- Dlatego dodajemy go tutaj, po bazowym mnożniku klasy.
    ------------------------------------------------
    if directHeroHit then
        local arenaFlat =
            getArenaSequentialDamageFlat
            and getArenaSequentialDamageFlat(developmentClass)
            or 0

        amount = amount + arenaFlat
    end

    ------------------------------------------------
    -- ACTION TIER III: ALL DAMAGE X2
    -- Globalny permanentny mnoznik wszystkich bezposrednich
    -- trafien HERO. Dwie kopie stackuja sie: X2 -> X4.
    ------------------------------------------------
    if directHeroHit and hitData.source then
        if (hitData.source._tacticalSpartanBuffTimer or 0) > 0 then amount = amount * 2 end
        if (hitData.source._tacticalWallBuffTimer or 0) > 0 then amount = amount * 2 end
        if (hitData.source._tacticalArtilleryTimer or 0) > 0 then amount = amount * 2 end
        if (hitData.source._tacticalEveryoneOutTimer or 0) > 0 then amount = amount * 2 end
        if (hitData.source._tacticalNoMercyTimer or 0) > 0 then amount = amount * 2 end

        -- KRWAWICA: tylko BLEED x2. Bez mnozenia zwyklego ciosu Krakowiaka.
        if hitData.source._tacticalBloodStreet and hitData.bleed then
            if hitData.bleed.damage then
                hitData.bleed.damage = hitData.bleed.damage * 2
            end
            if hitData.bleedDamage then
                hitData.bleedDamage = hitData.bleedDamage * 2
            end
        end
    end

    -- BULL_COVER / ANTY-KLIN: tylko aktywne MELEE, ktore faktycznie weszly
    -- w klin, dostaja +15% DMG przeciw oznaczonym Bykom tej taktyki.
    if directHeroHit
        and hitData.source
        and hitData.source._bullAntiWedgeActive == true
        and target
        and target.unitType == "byk"
        and isBullCoverEnemyActive
        and isBullCoverEnemyActive(target)
    then
        amount = amount * 1.15
    end

    if directHeroHit then
        amount =
            amount
            * (allDamagePermanentMultiplier or 1)
    end

    ------------------------------------------------
    -- ANNA: procentowy DAMAGE CASE.
    -- Nakladamy go PO rozwoju klasy, dlatego Anna skaluje sie razem
    -- z mocnym late-game buildem zamiast doklejac stale +4 DMG.
    ------------------------------------------------
    if
        directHeroHit
        and hitData.source._annaDamageFactor
        and hitData.source._annaDamageFactor > 1
    then
        amount = amount * hitData.source._annaDamageFactor
    end


    ------------------------------------------------
    -- PODWOJNY STRZAL
    -- Nie mnozy juz DMG.
    -- Sebix / Ojciec / Franco tworza po dwa fizyczne pociski.
    ------------------------------------------------

    ------------------------------------------------
    -- SCIANA / THE WALL
    -- RANGED otrzymuja -30% DMG przez 10 s.
    ------------------------------------------------
    local rangedTarget =
        target
        and target.team == "hero"
        and
        (
            target.summonType == "sebix"
            or target.unitType == "sebix"
            or target.summonType == "ojciec"
            or target.unitType == "ojciec"
            or target.summonType == "franco"
            or target.unitType == "franco"
        )

    if
        rangedTarget
        and rangedCardEffects
        and (rangedCardEffects.safePositionTimer or 0) > 0
    then
        amount =
            amount
            * 0.70
    end



    ------------------------------------------------
    -- BLUE TANK: GLOBALNA OCHRONA HERO
    -- TWARDA GARDA: -30% DMG / 10 s
    -- NIE DO RUSZENIA: -50% DMG / 10 s
    ------------------------------------------------
    if
        target
        and target.team == "hero"
        and tankCardEffects
    then
        if (tankCardEffects.hardGuardTimer or 0) > 0 then
            amount = amount * 0.70
        end

        if (tankCardEffects.unmovableTimer or 0) > 0 then
            amount = amount * 0.50
        end

    end

    ------------------------------------------------
    -- BLUE: BRAK KRWI
    -- Krwawiacy ENEMY zadaja -30% DMG przez 10 s.
    ------------------------------------------------

    if
        statusSystem
        and statusSystem.isBrakKrwiActiveForSource
        and statusSystem:isBrakKrwiActiveForSource(hitData.source)
    then
        amount =
            amount *
            (statusSystem.brakKrwiMultiplier or 0.70)
    end

    -- Big Bertha radial falloff applies to the complete upgraded hit,
    -- before rounding, Fence absorption and Pavel shrapnel.
    if hitData.type == "aoe" and hitData.bigBerthaFalloff ~= nil then
        amount = amount * math.max(0,math.min(1,hitData.bigBerthaFalloff))
    end

    -- Includes direct attacks, enemy projectiles and each bleed tick; excludes
    -- Bolo, gas, bombardment owners, bins and all HERO damage.
    amount=amount*getBoloMinionDamageMultiplier(target,hitData)

    -- Koncowe obrazenia zawsze sa pelna liczba.
    amount =
        math.floor(
            amount + 0.5
        )

    hitData.amount =
        amount

    if amount <= 0 then
        return 0
    end


    ------------------------------------------------
    -- S_RUN cover: upgrades above are applied once to the incoming hit.
    -- The shield receives full damage; its Pavel takes only 20-50% shrapnel.
    ------------------------------------------------
    if EnemyFence and EnemyFence.resolvePavelCoverHit then
        local handled
        amount,hitData,handled=EnemyFence.resolvePavelCoverHit(self,target,amount,hitData)
        if handled or amount<=0 then return 0 end
    end

    ------------------------------------------------
    -- ENEMY FENCE COVER
    -- Dopóki płot żyje, cały hit trafia w jego osobne HP.
    -- Nie generujemy krwi / overkillu / HP damage właściciela.
    ------------------------------------------------
    if
        target
        and target.team == "enemy"
        and enemyFenceAbsorbDamage
    then
        local absorbed, shieldDamage = enemyFenceAbsorbDamage(target,amount,hitData)
        if absorbed then
            local binSource = hitData and hitData.source or nil
            if
                achievementManager
                and binSource
                and binSource.isBurningBin == true
                and binSource.team == "hero_effect"
                and target.team == "enemy"
            then
                achievementManager:recordBinDamage(
                    math.max(0,tonumber(shieldDamage) or 0)
                )
            end

            -- Fence ma osobne HP, wiec standardowy blok CombatText ponizej
            -- nie zostanie juz wykonany. Pokazujemy tutaj ten sam uciekajacy
            -- tekst obrazen co dla zwyklego ENEMY.
            if self.combatText then
                local shownDamage = math.max(
                    1,
                    math.floor((tonumber(shieldDamage) or tonumber(amount) or 0) + 0.5)
                )
                self.combatText:add(
                    target.x or 0,
                    (target.y or 0) + GAME_H * 0.06,
                    "-" .. self:formatNumber(shownDamage),
                    "damageEnemy"
                )
            end

            local source = hitData and hitData.source
            if gameAudioHeroHit and source and source.team == "hero"
            and hitData.type ~= "bleed" and hitData.type ~= "status"
            then
                gameAudioHeroHit(source)
            end
            if gameAudioCombatImpact then
                gameAudioCombatImpact(target,hitData,0)
            end
            return amount
        end
    end

    ------------------------------------------------
    -- ZADAJ OBRAŻENIA
    ------------------------------------------------

    local hpBefore = target.hp or 0

    target:takeDamage(
        amount,
        hitData
    )

    local hpAfter = target.hp or hpBefore
    local actualDamage = math.max(0,(hpBefore or 0) - hpAfter)

    -- Achievement SMIETNIK: liczymy realnie zdjete HP.
    local binSource = hitData and hitData.source or nil
    if
        achievementManager
        and actualDamage > 0
        and binSource
        and binSource.isBurningBin == true
        and binSource.team == "hero_effect"
        and target.team == "enemy"
    then
        achievementManager:recordBinDamage(actualDamage)
    end

    if gameAudioCombatImpact then
        gameAudioCombatImpact(target,hitData,actualDamage)
    end

    -- Pilot audio HERO: zwykly skuteczny atak ma losowa szanse odtworzyc
    -- jeden z trzech sampli postaci. Globalny limiter chroni miks przy
    -- kilkudziesieciu jednostkach na arenie.
    local heroSoundSource = hitData and hitData.source
    if gameAudioHeroHit
    and heroSoundSource
    and heroSoundSource.team == "hero"
    and target.team == "enemy"
    and not target.isStructure
    and hitData.type ~= "bleed"
    and hitData.type ~= "status"
    and hitData.type ~= "overkill"
    then
        gameAudioHeroHit(heroSoundSource)
    end

    ------------------------------------------------
    -- OVERKILL - lokalny spill tylko na przeciwnikow stojacych obok.
    -- 50% / 100% oznacza procent NADWYŻKI ponad HP zabitego celu.
    -- Caly spill jest dzielony rowno miedzy cele w promieniu, zeby
    -- nie tworzyc rekurencyjnych lawin obrazen.
    ------------------------------------------------
    if
        not hitData.noOverkill
        and target.team == "enemy"
        and target.dead
        and directHeroHit
        and amount > hpBefore
        and (
            (permanentUpgrade and (permanentUpgrade.overkill or 0) > 0)
            or
            (
                arenaCardUpgrades
                and
                (arenaCardUpgrades.overkill or 0) > 0
            )
            or
            (
                hitData.source
                and
                hitData.source._tacticalWallOverkill
            )
        )
        and combatSystem
    then
        local classPower =
            (
                permanentUpgrade
                and permanentUpgrade.overkill
            )
            or 0

        local allPower =
            (
                arenaCardUpgrades
                and arenaCardUpgrades.overkill
            )
            or 0

        local wallPower =
            (
                hitData.source
                and hitData.source._tacticalWallOverkill
            )
            and 1.0
            or 0

        local overkillPower =
            math.max(
                classPower,
                allPower,
                wallPower
            )

        local spillTotal =
            (amount - hpBefore)
            *
            overkillPower

        local nearby = {}
        local radius = GAME_W * 0.0625
        local r2 = radius * radius

        for _,enemy in ipairs(enemies or {}) do
            if
                enemy ~= target
                and enemy
                and not enemy.dead
                and not enemy.removed
                and enemy.isAlive
                and enemy:isAlive()
            then
                local dx = (enemy.x or 0) - (target.x or 0)
                local dy = (enemy.y or 0) - (target.y or 0)
                if dx*dx + dy*dy <= r2 then
                    table.insert(nearby, enemy)
                end
            end
        end

        table.sort(nearby,function(a,b)
            local adx=(a.x or 0)-(target.x or 0); local ady=(a.y or 0)-(target.y or 0)
            local bdx=(b.x or 0)-(target.x or 0); local bdy=(b.y or 0)-(target.y or 0)
            return adx*adx+ady*ady < bdx*bdx+bdy*bdy
        end)
        -- Jedna pula jest dzielona rowno miedzy WSZYSTKICH
        -- zywych ENEMY w promieniu.
        if spillTotal > 0 and #nearby > 0 then
            local share = spillTotal / #nearby
            for _,enemy in ipairs(nearby) do
                self:damage(
                    enemy,
                    {
                        amount = share,
                        type = "overkill",
                        source = nil,
                        noOverkill = true
                    }
                )
            end
        end
    end


    ------------------------------------------------
    -- HERO COMBAT BARK
    --
    -- Jedno poprawne trafienie = jedna proba 1/3.
    -- Sasha jest obslugiwany raz na zamach bezposrednio
    -- w Sasha.lua, zeby jego AOE nie dawalo kilku losowan.
    ------------------------------------------------

    local barkSource =
        hitData.source

    local barkSourceId =
        barkSource
        and (
            barkSource.summonType
            or barkSource.unitType
        )

    if
        heroVoiceSystem
        and barkSource
        and barkSource.team == "hero"
        and barkSourceId ~= "sasha"
        and hitData.type ~= "bleed"
        and hitData.type ~= "status"
        and not target.isStructure
    then
        heroVoiceSystem:tryCombatBark(
            barkSource
        )
    end


    ------------------------------------------------
    -- RZADKIE OCHLAPANIE EKRANU KRWIĄ
    --
    -- ScreenBlood sam losuje 10% szansy.
    -- Wywołujemy tylko przy realnym damage.
    ------------------------------------------------

    if screenBlood and not target.isStructure then

        screenBlood:trigger()
    end


    ------------------------------------------------
    -- PLAMY KRWI NA ZIEMI
    ------------------------------------------------

    if
        groundBlood
        and
        target
        and
        not target.isStructure
    then

        groundBlood:trigger(
            target.x,
            target.y,
            heroes,
            enemies
        )
    end


    -- PIXEL BLOOD: odprysk przy kazdym trafieniu + mocniejszy burst przy smierci.
    if groundBlood and target and not target.isStructure then
        local hitDirection = 0
        if hitData.source and hitData.source.x and target.x then
            hitDirection = (target.x >= hitData.source.x) and 1 or -1
        elseif hitData.direction then
            hitDirection = hitData.direction
        end
        if groundBlood.triggerHitParticles then
            -- Dodatkowy kierunkowy strzal krwi tylko przy ciosie,
            -- ktory NAKLADA BLEED. Same ticki BLEED nie tworza kreski.
            local isBleedStrike = hitData.bleed ~= nil
            groundBlood:triggerHitParticles(
                target.x,target.y,amount,hitDirection,isBleedStrike
            )
        end
        if target.dead and groundBlood.triggerDeathBurst then
            groundBlood:triggerDeathBurst(target.x,target.y,amount,hitDirection)
        end
    end


    ------------------------------------------------
    -- TEKST DAMAGE / PAIN
    ------------------------------------------------

    if self.combatText then

        if hitData.lastStand then

            self.combatText:add(
                target.x,
                target.y +
                GAME_H * 0.06,

                Localization and Localization.currentLanguage == "EN" and "OUCH!" or "PAIN",

                "lastStand"
            )

        else

            local damageStyle =
                "damage"

            if target.team == "hero" then

                damageStyle =
                    "damageHero"

            elseif target.team == "enemy" then

                damageStyle =
                    "damageEnemy"
            end


            self.combatText:add(
                target.x,
                target.y +
                GAME_H * 0.06,

                "-" ..
                self:formatNumber(amount),

                damageStyle
            )
        end



        ------------------------------------------------
        -- KNOCKOUT - co 5. trafienie aktywnego MELEE buffu.
        ------------------------------------------------
        if hitData.meleeKnockout then
            self.combatText:add(
                target.x,
                target.y +
                GAME_H * 0.095,
                "KNOCKOUT!",
                "bonusBurst"
            )
        end


        ------------------------------------------------
        -- DEAD
        --
        -- Przy śmierci jednostki pokazujemy dodatkowy napis
        -- w tym samym stylu i kolorze co zwykłe obrażenia
        -- dla danej drużyny.
        ------------------------------------------------

        if target.dead then

            local deadStyle =
                "damage"

            if target.team == "hero" then

                deadStyle =
                    "damageHero"

            elseif target.team == "enemy" then

                deadStyle =
                    "damageEnemy"
            end


            self.combatText:add(
                target.x,
                target.y +
                GAME_H * 0.095,

                target.isStructure and "BREACH!" or "DEAD",

                deadStyle
            )
        end


        ------------------------------------------------
        -- BLEED
        --
        -- Dokładnie ten sam model co PAIN:
        -- CombatSystem widzi flagę w hitData i sam
        -- wysyła specjalny napis do CombatText.
        --
        -- Tick bleed nie ma hitData.bleed, więc kolejne
        -- -3 pokazują się normalnie jako damage.
        ------------------------------------------------

        if
            hitData.bleed
            and
            hitData.type ~= "bleed"
        then

            self.combatText:add(
                target.x,
                target.y +
                GAME_H * 0.085,

                "BLEED",

                "bleed"
            )
        end


    end


    ------------------------------------------------
    -- STATUSY Z HIT DATA
    ------------------------------------------------

    if statusSystem and not target.isStructure then

        statusSystem:applyFromHit(
            target,
            hitData
        )
    end


    return amount
end


-- =========================================================
-- HEAL
-- =========================================================

function CombatSystem:heal(target, amount, source)

    if
        not target
        or
        target.dead
        or
        target.removed
    then

        return 0
    end


    amount =
        math.max(
            0,
            amount or 0
        )


    ------------------------------------------------
    -- SUPPORT POWER - wspolny rozwoj Marii i Anny.
    -- Dla Marii skaluje kazdy tick / porcje leczenia.
    ------------------------------------------------
    local sourceId =
        source
        and (source.summonType or source.unitType)
        or nil

    if sourceId == "maria" and getSupportPowerMultiplier then
        amount = amount * getSupportPowerMultiplier()

        if
            getSupportDoubleChance
            and math.random() < getSupportDoubleChance()
        then
            amount = amount * 2
        end
    end

    if amount <= 0 then
        return 0
    end


    local healed =
        target:heal(
            amount
        )

    if achievementManager and healed > 0 then
        achievementManager:recordHealing(healed,sourceId)
    end


    if
        healed > 0
        and
        self.combatText
    then

        self.combatText:add(
            target.x,
            target.y +
            GAME_H * 0.06,

            "+" ..
            tostring(healed) ..
            " HP",

            "heal"
        )
    end


    return healed
end-- =========================================================
-- BONUS DAMAGE TEXT
-- =========================================================

function CombatSystem:showBonusDamage(target, amount)

    if
        not target
        or
        not self.combatText
    then

        return
    end


    self.combatText:add(
        target.x,
        target.y +
        GAME_H * 0.075,

        "+" ..
        self:formatNumber(amount) ..
        " DMG",

        "bonusDamage"
    )
end


-- =========================================================
-- BONUS HP TEXT
-- =========================================================

function CombatSystem:showBonusHP(target, amount)

    if
        not target
        or
        not self.combatText
    then

        return
    end


    self.combatText:add(
        target.x,
        target.y +
        GAME_H * 0.075,

        "+" ..
        self:formatNumber(amount) ..
        " MAX HP",

        "bonusHP"
    )
end
