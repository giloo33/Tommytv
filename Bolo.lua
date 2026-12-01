-- Bolo.lua | 2026-12-01
-- Hooligan Numer Jeden by Tomasz Ortyl
-- BOLO RUSH HOLD | rush waits 20 s after a Bolo bombardment and while fewer than 3 heroes live
-- BOSS ZOMO | HP-threshold rush ZOMO1 enter as a skirmish line
-- RUSH SIZE V1 | HP-threshold rushes sized by living heroes (small -> large, biggest at 10-5%), 15 s between rushes
-- BOLO SCALE V2 | visual scale 1.70
-- FINAL BOSS | 50000 HP / local cover / 3 HP phases / shuffled reinforcements

Bolo = class(Unit)

local function boloText(pl,en)
    if Localization and Localization.currentLanguage == "EN" then return en end
    return pl
end

function Bolo:init()

    Unit.init(
        self,
        GAME_W + GAME_W * 0.10,
        StageLayout.enemyExitCenterY
    )

    self.unitType = "bolo"
    self.team = "enemy"
    self.isBoss = true
    self.isMelee = true

    ------------------------------------------------
    -- STATS
    ------------------------------------------------
    self.maxHP = 50000
    self.hp = self.maxHP

    self.punchDamage = 65
    self.kickDamage = 90
    self.slamDamage = 80

    self.speedStat = 3
    self.moveSpeed = GAME_W * 0.052

    self.scale = 1.70
    self.corpseDuration = 2.4
    self.fadeDuration = 1.0

    self.minY = StageLayout.moveMinY
    self.maxY = StageLayout.moveMaxY

    ------------------------------------------------
    -- ENTRY
    ------------------------------------------------
    self.stageEntryComplete = false
    self.stageEntryY = StageLayout.enemyExitCenterY
    self.stageEntryCombatY = StageLayout.enemyExitCenterY
    self.entryFacing = 1

    ------------------------------------------------
    -- TARGET / RANGE
    ------------------------------------------------
    self.target = nil
    self.facing = 1

    self.attackDistanceX = GAME_W * 0.064
    self.attackDistanceY = GAME_H * 0.060

    ------------------------------------------------
    -- FRAMES
    ------------------------------------------------
    self.idleFrames = {
        asset.bolo_idle_01,
        asset.bolo_idle_02
    }

    self.walkFrames = {
        asset.bolo_walk_01,
        asset.bolo_walk_02,
        asset.bolo_walk_03,
        asset.bolo_walk_04
    }

    self.talkFrame = asset.bolo_talk_01
    self.punchPrepFrame = asset.bolo_punch_01
    self.punchHitFrame = asset.bolo_punch_02
    self.kickFrame = asset.bolo_kick_01
    self.slamPrepFrame = asset.bolo_slam_01
    self.slamHitFrame = asset.bolo_slam_02
    self.deadFrame = asset.bolo_dead_01

    ------------------------------------------------
    -- ANIMATION
    ------------------------------------------------
    self.state = "walk"

    self.walkFrame = 1
    self.walkTimer = 0
    self.walkFrameTime = 0.13

    self.idleFrame = 1
    self.idleTimer = 0
    self.idleFrameTime = 0.32

    ------------------------------------------------
    -- INTRO TALK
    ------------------------------------------------
    self.introStarted = false
    self.introDone = false
    self.introTimer = 0
    -- Glos intro: PL bolo_intro.wav / EN Bolo_Intro_UK.wav (Main.lua, battleVoiceUK).
    -- introDuration = dlugosc nagrania, introCues = sekundy, w ktorych
    -- pojawia sie kolejne 3 napisy. EN: 6 s, zdania co 2 s.
    self.introDuration = boloText(6.112653061224489, 6.0)
    self.introDialogueIndex = 0
    self.introDialogue = boloText({
        "WYNOCHA Z MOJEGO ARENU!",
        "DZANDABA! SAM WAS OPRAWIE",
        "JAK KOZE TATAR NA STEPACH!"
    }, {
        "GET OFF MY PATCH!",
        "KNUCKLES WILL SORT YOU LOT OUT!",
        "I'LL MAKE MINCEMEAT OF YOU!"
    })
    self.introCues=boloText({0,1.75,4.83},{0,2,4})
    self.introFrameTimer = 0
    self.introFrameTime = 0.30
    self.introTalkOn = false
    self.introTextShown = false

    ------------------------------------------------
    -- BASIC COMBO
    -- PUNCH 01 -> PUNCH 02 -> PUNCH 01 -> KICK -> PUNCH 01
    ------------------------------------------------
    self.comboPhase = 0
    self.comboTimer = 0
    self.comboHitDone = false
    self.comboCooldown = 0.65

    self.comboPunchWindup = 0.26
    self.comboPunchHold = 0.17
    self.comboReturn = 0.14
    self.comboKickWindup = 0.24
    self.comboKickHold = 0.19

    ------------------------------------------------
    -- SLAM
    ------------------------------------------------
    self.slamCooldown = 9.0
    self.slamTimer = 6.0
    self.slamPhase = 0
    self.slamAnimTimer = 0
    self.slamHitDone = false

    self.slamPrepTime = 0.72
    self.slamPauseTime = 0.28
    self.slamImpactHold = 0.28
    self.slamRecovery = 0.62

    -- Duza strefa przed bossem, ale nie cala plansza.
    self.slamRangeLeft = GAME_W * 0.24
    self.slamRangeRight = GAME_W * 0.05
    self.slamRangeY = GAME_H * 0.17

    self.slamPushMin = GAME_W * 0.0234
    self.slamPushMax = GAME_W * 0.0455
    self.slamPushSpeed = GAME_W * 0.42

    ------------------------------------------------
    -- 3 PHASES
    ------------------------------------------------
    self.bossPhase = 1
    self.phase2Triggered = false
    self.phase3Triggered = false

    self.reinforcementTimer = 10.0
    self.reinforcementInterval = 14.0

    ------------------------------------------------
    -- TAKTYCZNY RUCH BOLO
    ------------------------------------------------
    self.tacticalRetreatX = GAME_W * 0.64

    self.tacticalMinX = {
        [1] = GAME_W * 0.50,
        [2] = GAME_W * 0.47,
        [3] = GAME_W * 0.44
    }

    self.tacticalBehindFront = {
        [1] = GAME_W * 0.060,
        [2] = GAME_W * 0.040,
        [3] = GAME_W * 0.025
    }

    self.tacticalMoveSpeed =
        self.moveSpeed

    ------------------------------------------------
    -- LOSOWE TEKSTY BOLO
    ------------------------------------------------
    self.tauntTimer = 22.0 + math.random() * 8.0
    self.tauntMinDelay = 26.0
    self.tauntMaxDelay = 34.0
    self.tauntText = nil
    self.tauntLife = 0
    self.tauntDuration = 3.2
    self.tauntLastIndex = nil

    self.tauntPool = boloText({
        "WALCZYCIE JAK BABY!",
        "POPIERDOLKA, A NIE CHULIGAN!",
        "JAKIE SLABIAKI!",
        "NAWET NIE CZUJE!",
        "CO TO, KTO WAS UCZYL WALCZYC!",
        "SLABIAKI! JAK DZIECI!",
        "MOJA BABCIA LEPIEJ BILA KLAPKIEM!",
        "U WAS BABY SIE BIJA?",
        "HA HA HA HA, CIENIASY!",
        "O, HANYSY? MASAKRA!"
    }, {
        "IS THAT ALL YOU'VE GOT?",
        "CALL YOURSELF A HOOLIGAN? PATHETIC!",
        "YOU LOT ARE PATHETIC!",
        "DIDN'T EVEN FEEL THAT!",
        "WHO TAUGHT YOU LOT TO FIGHT?",
        "COME BACK WHEN YOU'VE GROWN UP!",
        "MY NAN HITS HARDER IN HER SLIPPERS!",
        "IS THIS YOUR FIRST SCRAP?",
        "HA HA! YOU LOT ARE A JOKE!",
        "OH, THE SCOUSERS? GIVE US A BREAK!"
    })

    ------------------------------------------------
    -- RAGE BOLO
    --
    -- Gdy przez 1.5 s Bolo zostaje bez zywej obstawy:
    -- +30% ruchu, +25% szybkosci ataku, slam gotowy od razu.
    -- RAGE konczy sie, gdy znow pojawi sie zywy ENEMY.
    ------------------------------------------------
    self.rageActive = false
    self.rageAloneTimer = 0
    self.rageTriggerDelay = 1.5
    self.rageMoveMultiplier = 1.30
    self.rageAttackSpeedMultiplier = 1.25
    self.rageSlamCooldown = 4.0
    self.rageFxTimer = 0

    ------------------------------------------------
    -- NAPISY DO NAGRAN WALKI
    -- Indeks = numer pliku: bolo_walka_0X.wav (PL) / Bolo_Walka_0X_UK.wav (EN).
    -- Pusty tekst = okrzyk bez napisu.
    -- voiceCaptionTime = ile sekund napis jest na ekranie (PL i EN).
    ------------------------------------------------
    self.voiceCaptionTime = 2.03
    self.voiceCaptions = boloText({
        "WALCZYC DURAKI!",
        "ZA CO WAM PLACE DZIEGI?!",
        "JAK GRUZINSKI TYGRYS! HAHA!",
        "HAHA",
        "A MASZ TY... PATAFIANCU!",
        "BRAC TYCH MALPICH SYNOW!"
    }, {
        "GET STUCK IN, YOU MUGS!",
        "WHAT AM I PAYING YOU FOR?!",
        "SORT 'EM OUT, NOW!",
        "OI! STOP FAFFING ABOUT!",
        "DO 'EM, LADS!",
        "MOVE IT, YOU MUPPETS!"
    })

    self.rageShoutPool = boloText({
        "SKOPIE WAM DUPSKA!"
    }, {
        "I'LL KICK YOUR ARSES!"
    })

    ------------------------------------------------
    -- BOSS GAS GRENADE
    --
    -- Pierwszy rzut po 6 s, potem co 14 s.
    -- Cel: najwieksze skupisko HERO.
    ------------------------------------------------
    self.gasCooldown = 14.0
    self.gasTimer = 6.0

    ------------------------------------------------
    -- RANGED DEFENSE
    --
    -- 50% mniej obrazen od RANGED HERO.
    -- Dodatkowo 30% pelnego DEFLECT dla cegiel i butelek.
    ------------------------------------------------
    self.rangedDamageMultiplier = 0.50
    self.projectileDeflectChance = 0.30

    ------------------------------------------------
    -- EMERGENCY PROTECTION
    --
    -- Gdy Bolo dostaje duzy burst w fazie 2/3,
    -- wzywa 10 FENCE + 10 ETHAN.
    ------------------------------------------------
    self.emergencyDamageAccum = 0
    self.emergencyDamageWindowTimer = 0
    self.emergencyDamageWindow = 3.0
    self.emergencyCooldownTimer = 0

    ------------------------------------------------
    -- FX
    ------------------------------------------------
    self.slamParticles = {}
end


function Bolo:getHealthRatio()
    if not self.maxHP or self.maxHP <= 0 then return 0 end
    return math.max(0,math.min(1,(self.hp or 0)/self.maxHP))
end


function Bolo:updateBossPhase()

    local ratio = self:getHealthRatio()
    local newPhase = 1

    if ratio <= 0.35 then
        newPhase = 3
    elseif ratio <= 0.70 then
        newPhase = 2
    end

    if newPhase == self.bossPhase then
        return
    end

    self.bossPhase = newPhase

    if newPhase == 2 then
        self.slamCooldown =
            self.rageActive
            and self.rageSlamCooldown
            or 7.0
        self.comboCooldown = 0.52
        self.reinforcementInterval = 9.9
        self.reinforcementTimer = 1.0

        if not self.phase2Triggered then
            self.phase2Triggered = true
            if queueBoloReinforcementWave then
                queueBoloReinforcementWave(2,true)
            end
        end

    elseif newPhase == 3 then
        self.slamCooldown =
            self.rageActive
            and self.rageSlamCooldown
            or 5.5
        self.comboCooldown = 0.40
        self.reinforcementInterval = 6.0
        self.reinforcementTimer = 0.8
        self.moveSpeed = GAME_W * 0.058

        if not self.phase3Triggered then
            self.phase3Triggered = true
            if queueBoloReinforcementWave then
                queueBoloReinforcementWave(3,true)
            end
        end
    end
end


function Bolo:updateReinforcements(dt)
    if not self.introDone then return end
    -- The 85% clear threshold owns timing; HP changes only choose the next pool.
    if queueBoloReinforcementWave then queueBoloReinforcementWave(self.bossPhase,false) end
end

function Bolo:isLivingUnit(unit)

    return
        unit
        and not unit.removed
        and unit.isAlive
        and unit:isAlive()
end


function Bolo:getLivingMinions()

    local list = {}

    for _,enemy in ipairs(enemies or {}) do

        if
            enemy ~= self
            and enemy.unitType ~= "bolo"
            and self:isLivingUnit(enemy)
        then
            table.insert(
                list,
                enemy
            )
        end
    end

    return list
end


function Bolo:getMinionFrontX()
    local shield,shieldScore,cluster,clusterScore
    local minions=self:getLivingMinions()
    for _,unit in ipairs(minions) do
        if not unit.isDragged and not unit._carriedByHeroBin
            and unit.stageEntryComplete~=false then
            local dx,dy=(unit.x or 0)-self.x,math.abs((unit.y or 0)-self.y)
            if dy<=GAME_H*0.16 and dx<=GAME_W*0.12 then
                local activeShield=(unit._fenceActive and (unit._fenceHP or 0)>0)
                    or unit.unitType=='zomo_tarcza'
                local score=math.abs(dx)+dy*2
                if activeShield and (not shieldScore or score<shieldScore) then
                    shield,shieldScore=unit,score
                elseif not unit.pushMode and not unit.breakthroughMode then
                    local count=0
                    for _,other in ipairs(minions) do
                        if other.stageEntryComplete~=false and not other.isDragged
                            and not other._carriedByHeroBin
                            and math.abs((other.x or 0)-(unit.x or 0))<=GAME_W*.065
                            and math.abs((other.y or 0)-(unit.y or 0))<=GAME_H*.08 then count=count+1 end
                    end
                    if count>=3 and (not clusterScore or score<clusterScore) then
                        cluster,clusterScore=unit,score
                    end
                end
            end
        end
    end
    self._coverAnchor=shield or cluster
    return self._coverAnchor and self._coverAnchor.x or nil
end

function Bolo:getCombatHeroes(heroTargets)
    local list,seen={},{}
    local ordinaryAlive=false
    local function add(hero)
        if not hero or seen[hero] or not self:isLivingUnit(hero) then return end
        seen[hero]=true
        if hero~=izzy and hero.unitType~='izzy' and hero.summonType~='izzy' then
            ordinaryAlive=true
            if not hero.isDragged and not hero._carriedByHeroBin
                and hero.stageEntryComplete~=false then list[#list+1]=hero end
        end
    end
    for _,hero in ipairs(heroes or {}) do add(hero) end
    for _,hero in ipairs(heroTargets or {}) do add(hero) end
    if not ordinaryAlive and self:isLivingUnit(izzy) then list[1]=izzy end
    return list
end

function Bolo:findTarget(heroTargets)
    local candidates=self:getCombatHeroes(heroTargets)
    self._localDefense=false
    self._finalIzzyPursuit=false
    local closest,closestDistance
    for _,hero in ipairs(candidates) do
        local dx,dy=(hero.x or 0)-self.x,(hero.y or 0)-self.y
        local d=dx*dx+dy*dy
        if math.abs(dx)<=self.attackDistanceX and math.abs(dy)<=self.attackDistanceY
            and (not closestDistance or d<closestDistance) then
            closest,closestDistance=hero,d
        end
    end
    if closest then self._localDefense=true;return closest end
    if #candidates==1 and (candidates[1]==izzy or candidates[1].unitType=='izzy') then
        self._finalIzzyPursuit=true;return candidates[1]
    end
    self:getMinionFrontX()
    local best,bestScore
    for _,hero in ipairs(candidates) do
        -- Do not chase distant infiltrators behind the boss.
        if (hero.x or 0)<=self.x+GAME_W*.025 then
            local dx,dy=(hero.x or 0)-self.x,(hero.y or 0)-self.y
            local score=dx*dx+dy*dy
            if self._coverAnchor then
                local ax,ay=(hero.x or 0)-self._coverAnchor.x,(hero.y or 0)-self._coverAnchor.y
                score=score*.35+ax*ax+ay*ay
            end
            if not bestScore or score<bestScore then best,bestScore=hero,score end
        end
    end
    return best
end

function Bolo:hasValidTarget()

    return
        self:isLivingUnit(
            self.target
        )
end


function Bolo:isTargetInMeleeRange(target)

    if not target then
        return false
    end

    return
        math.abs(
            (target.x or 0)
            - self.x
        )
        <= self.attackDistanceX
        and
        math.abs(
            (target.y or 0)
            - self.y
        )
        <= self.attackDistanceY
end


function Bolo:updateFacing()
    self.facing=(self._localDefense and self:hasValidTarget()
        and (self.target.x or 0)>self.x) and -1 or 1
end

function Bolo:updateTaunts(dt)

    self.tauntLife =
        math.max(
            0,
            (self.tauntLife or 0)
            - dt
        )

    self.tauntTimer =
        (self.tauntTimer or 0)
        - dt

    ------------------------------------------------
    -- Nie zaczynamy kolejnej kwestii, dopoki poprzednia
    -- ma jeszcze swoj czas prezentacji.
    ------------------------------------------------
    if
        self.tauntTimer > 0
        or self.tauntLife > 0
    then
        return
    end

    local pool =
        self.tauntPool
        or {}

    if
        #pool <= 0
        or not combatText
    then
        return
    end

    local index =
        math.random(
            1,
            #pool
        )

    if
        #pool > 1
        and index == self.tauntLastIndex
    then
        index =
            (index % #pool)
            + 1
    end

    self.tauntLastIndex =
        index

    self.tauntText =
        pool[index]

    ------------------------------------------------
    -- DOKLADNIE TEN SAM SYSTEM CO IZZY:
    -- CombatText + styl teamCall.
    ------------------------------------------------
    combatText:add(
        self.x,
        self.y + GAME_H * 0.105,
        self.tauntText,
        "boloCall"
    )

    self.tauntLife =
        self.tauntDuration

    self.tauntTimer =
        self.tauntMinDelay
        + math.random()
        * (
            self.tauntMaxDelay
            - self.tauntMinDelay
        )
end


function Bolo:drawTaunt()
    -- Puste celowo.
    -- Tekst Bolo rysuje teraz wspolny CombatText, identycznie jak u Izzy.
end


function Bolo:updateWalkAnimation(dt)
    self.walkTimer = self.walkTimer + dt
    if self.walkTimer >= self.walkFrameTime then
        self.walkTimer = self.walkTimer - self.walkFrameTime
        self.walkFrame = self.walkFrame % #self.walkFrames + 1
    end
end


function Bolo:updateIdleAnimation(dt)
    self.idleTimer = self.idleTimer + dt
    if self.idleTimer >= self.idleFrameTime then
        self.idleTimer = self.idleTimer - self.idleFrameTime
        self.idleFrame = self.idleFrame % #self.idleFrames + 1
    end
end


-- Wywolywane z Main.lua (updateBoloBattleVoice) po starcie okrzyku walki.
-- Napis ma styl boloCall jak drwiny, wchodzi od razu razem z glosem
-- (zastepuje biezacy napis zamiast czekac w kolejce) i jest na ekranie
-- voiceCaptionTime sekund; w tym czasie losowe drwiny nie startuja.
function Bolo:showVoiceCaption(index)
    local line=self.voiceCaptions and self.voiceCaptions[index]
    if not line or line=="" or not combatText then return false end
    local time=self.voiceCaptionTime or 2.03
    combatText:add(self.x,self.y+GAME_H*.105,line,"boloCall",{totalDuration=time,interrupt=true})
    self.tauntLife=math.max(self.tauntLife or 0,time)
    return true
end

function Bolo:startIntro()
    if self.introStarted then return end

    self.introStarted = true
    self.state = "intro"
    self.introTimer = 0
    self.introFrameTimer = 0
    self.introTalkOn = false

    self.introTextShown = true
    self.introDialogueIndex = 0
    self:advanceIntroDialogue()
    self._introVoicePlaying=playIzzyVoice and playIzzyVoice("bolo_intro",true) or false
end



-- Three consecutive boss entrance calls, identical layout/timing to Izzy's call.
function Bolo:advanceIntroDialogue()
    local nextIndex = (self.introDialogueIndex or 0) + 1
    if nextIndex > #(self.introDialogue or {}) then return end
    self.introDialogueIndex = nextIndex

end

function Bolo:updateIntro(dt)

    -- A paused/closed audio channel restarts the short speech together with its captions.
    if self._introVoicePlaying and GameIzzyVoice and GameIzzyVoice.context~="bolo_intro"
        and isIzzyBattleVoiceAllowed() and isGameAudioEnabled() and getGameSfxVolume()>0 then
        self.introTimer=0;self.introDialogueIndex=1
        self._introVoicePlaying=playIzzyVoice("bolo_intro",true)
    end
    self.introTimer = self.introTimer + dt
    for i=#self.introCues,1,-1 do
        if self.introTimer>=self.introCues[i] then self.introDialogueIndex=i;break end
    end
    self.introFrameTimer = self.introFrameTimer + dt

    if self.introFrameTimer >= self.introFrameTime then
        self.introFrameTimer = self.introFrameTimer - self.introFrameTime
        self.introTalkOn = not self.introTalkOn
        self.idleFrame = self.idleFrame % #self.idleFrames + 1
    end

    if self.introTimer >= self.introDuration then
        self.introDone = true
        self.introTalkOn=false
        if GameIzzyVoice and GameIzzyVoice.context=="bolo_intro" and stopIzzyVoice then stopIzzyVoice() end
        self.state = "idle"
        self.slamTimer = 3.2
        self.reinforcementTimer = 8.0
    end
end


function Bolo:startCombo()
    self.state = "combo"
    self.comboPhase = 1
    self.comboTimer = 0
    self.comboHitDone = false
end


function Bolo:damageTarget(target,amount,kind)
    if not target or not target.isAlive or not target:isAlive() then return end

    amount = math.floor(amount * self:getHealthRageDamageMultiplier() + 0.5)
    if combatSystem then
        combatSystem:damage(
            target,
            {
                amount = amount,
                type = kind or "melee",
                source = self
            }
        )
    else
        target:takeDamage(amount,{source=self,type=kind or "melee"})
    end
end


function Bolo:updateCombo(dt)

    self.comboTimer = self.comboTimer + dt

    if self.comboPhase == 1 then
        -- punch prep
        if self.comboTimer >= self.comboPunchWindup then
            self.comboPhase = 2
            self.comboTimer = 0
            self.comboHitDone = false
        end

    elseif self.comboPhase == 2 then
        -- punch impact
        if not self.comboHitDone then
            self.comboHitDone = true
            if self:hasValidTarget() and self:isTargetInMeleeRange(self.target) then
                self:damageTarget(self.target,self.punchDamage,"bolo_punch")
            end
        end

        if self.comboTimer >= self.comboPunchHold then
            self.comboPhase = 3
            self.comboTimer = 0
        end

    elseif self.comboPhase == 3 then
        -- back to punch prep
        if self.comboTimer >= self.comboReturn then
            self.comboPhase = 4
            self.comboTimer = 0
            self.comboHitDone = false
        end

    elseif self.comboPhase == 4 then
        -- kick
        if self.comboTimer >= self.comboKickWindup and not self.comboHitDone then
            self.comboHitDone = true
            if self:hasValidTarget() and self:isTargetInMeleeRange(self.target) then
                self:damageTarget(self.target,self.kickDamage,"bolo_kick")
            end
        end

        if self.comboTimer >= self.comboKickWindup + self.comboKickHold then
            self.comboPhase = 5
            self.comboTimer = 0
        end

    elseif self.comboPhase == 5 then
        if self.comboTimer >= self.comboCooldown then
            self.state = "idle"
            self.comboPhase = 0
            self.comboTimer = 0
        end
    end
end


function Bolo:hasHeroInSlamZone(heroTargets)

    for _,hero in ipairs(heroTargets or {}) do
        if hero and hero.isAlive and hero:isAlive() then
            local dx = ((hero.x or 0) - self.x)*(self.facing or 1)
            local dy = math.abs((hero.y or 0)-self.y)

            if
                dx >= -self.slamRangeLeft
                and dx <= self.slamRangeRight
                and dy <= self.slamRangeY
            then
                return true
            end
        end
    end

    return false
end


function Bolo:startSlam()
    self.state = "slam"
    self.slamPhase = 1
    self.slamAnimTimer = 0
    self.slamHitDone = false
end


function Bolo:spawnSlamParticles()

    local count = 42

    for i=1,count do

        local angle =
            math.rad(
                math.random(125,235)
            )

        -- czesc pikseli idzie bardziej pionowo, zeby fala byla szeroka
        if i % 4 == 0 then
            angle = math.rad(math.random(70,290))
        end

        local speed = math.random(180,420)
        local yellow = (i % 3 ~= 0)

        table.insert(
            self.slamParticles,
            {
                x = self.x - GAME_W * 0.012,
                y = self.y - GAME_H * 0.015,
                vx = math.cos(angle)*speed,
                vy = math.sin(angle)*speed,
                size = math.random(10,28),
                life = 0.42 + math.random()*0.34,
                age = 0,
                r = yellow and 255 or 255,
                g = yellow and 215 or 255,
                b = yellow and 25 or 255
            }
        )
    end
end


function Bolo:spawnPushImpactPixels(hero)

    if not hero then
        return
    end

    ------------------------------------------------
    -- TEN SAM CHARAKTER CO PUSH SASZY:
    -- krotki burst duzych, brazowych pikseli.
    -- Bolo odrzuca HERO w lewo, wiec burst tez leci w lewo.
    ------------------------------------------------
    local colors = {
        {82,52,30},
        {108,69,38},
        {139,91,50},
        {171,116,67},
        {197,143,88}
    }

    local count = math.random(8,12)

    for i=1,count do

        local c =
            colors[
                math.random(
                    1,
                    #colors
                )
            ]

        table.insert(
            self.slamParticles,
            {
                x = (hero.x or self.x) + math.random(-5,5),
                y = (hero.y or self.y) + math.random(-16,16),

                -- Push Bolo idzie w lewo.
                vx = -math.random(55,95),
                vy = math.random(-24,28),

                size = 20 + math.random(-2,2),
                life = 0.22 + math.random()*0.05,
                age = 0,

                r = c[1],
                g = c[2],
                b = c[3]
            }
        )
    end
end


function Bolo:applySlam(heroTargets)

    self:spawnSlamParticles()

    for _,hero in ipairs(heroTargets or {}) do

        if hero and hero.isAlive and hero:isAlive() then

            local dx = ((hero.x or 0) - self.x)*(self.facing or 1)
            local dy = math.abs((hero.y or 0)-self.y)

            if
                dx >= -self.slamRangeLeft
                and dx <= self.slamRangeRight
                and dy <= self.slamRangeY
            then

                self:damageTarget(hero,self.slamDamage,"bolo_slam")

                if hero.isAlive and hero:isAlive() then
                    -- Same short immediate displacement and distance curve as Sasha.
                    local nx=math.min(math.abs((hero.x or 0)-self.x)/math.max(self.attackDistanceX,.001),1)
                    local ny=math.min(math.abs((hero.y or 0)-self.y)/math.max(self.attackDistanceY,.001),1)
                    local distance=self.slamPushMax-(self.slamPushMax-self.slamPushMin)*math.min(1,(nx+ny)*.5)
                    local direction=(hero.x or 0)>=self.x and 1 or -1
                    hero._boloPushRemaining=0
                    hero.x=(hero.x or 0)+distance*direction
                    local minX=hero.minX or (StageLayout and StageLayout.combatLeftX) or GAME_W*.08
                    hero.x=math.max(minX,hero.x)
                    if hero.maxX then hero.x=math.min(hero.maxX,hero.x) end

                    -- Brazowe piksele jak przy pushu Saszy.
                    self:spawnPushImpactPixels(
                        hero
                    )

                    if
                        groundBlood
                        and groundBlood.spawnKnockbackDust
                    then
                        groundBlood:spawnKnockbackDust(
                            hero.x,
                            hero.y,
                            direction,
                            1.00
                        )
                    end
                end
            end
        end
    end
end


function Bolo:updateSlam(dt,heroTargets)

    self.slamAnimTimer = self.slamAnimTimer + dt

    if self.slamPhase == 1 then
        if self.slamAnimTimer >= self.slamPrepTime then
            self.slamPhase = 2
            self.slamAnimTimer = 0
        end

    elseif self.slamPhase == 2 then
        if self.slamAnimTimer >= self.slamPauseTime then
            self.slamPhase = 3
            self.slamAnimTimer = 0
            self.slamHitDone = false
        end

    elseif self.slamPhase == 3 then
        if not self.slamHitDone then
            self.slamHitDone = true
            self:applySlam(heroTargets)
        end

        if self.slamAnimTimer >= self.slamImpactHold then
            self.slamPhase = 4
            self.slamAnimTimer = 0
        end

    elseif self.slamPhase == 4 then
        if self.slamAnimTimer >= self.slamRecovery then
            self.state = "idle"
            self.slamPhase = 0
            self.slamAnimTimer = 0
            self.slamTimer = self.slamCooldown
        end
    end
end


function Bolo:updateHeroPushes(dt,heroTargets)

    for _,hero in ipairs(heroTargets or {}) do
        local remaining = hero and (hero._boloPushRemaining or 0) or 0

        if remaining > 0 and hero.isAlive and hero:isAlive() then
            local step = math.min(remaining,self.slamPushSpeed*dt)
            hero.x = (hero.x or 0) - step
            hero._boloPushRemaining = math.max(0,remaining-step)

            local minX = GAME_W * 0.08
            if StageLayout and StageLayout.izzyX then
                minX = math.max(minX,StageLayout.izzyX + GAME_W * 0.035)
            end
            hero.x = math.max(minX,hero.x)
        end
    end
end


function Bolo:updateParticles(dt)
    for i=#self.slamParticles,1,-1 do
        local p = self.slamParticles[i]
        p.age = p.age + dt
        p.x = p.x + p.vx*dt
        p.y = p.y + p.vy*dt
        p.vx = p.vx * math.exp(-2.4*dt)
        p.vy = p.vy * math.exp(-2.4*dt)

        if p.age >= p.life then
            table.remove(self.slamParticles,i)
        end
    end
end


function Bolo:getNormalSlamCooldown()

    if self.bossPhase == 3 then
        return 5.5
    elseif self.bossPhase == 2 then
        return 7.0
    end

    return 9.0
end


function Bolo:spawnRageBurst(bigBurst)

    local count =
        bigBurst
        and 34
        or 4

    for i=1,count do

        local angle =
            math.random()
            * math.pi
            * 2

        local speed =
            bigBurst
            and math.random(120,300)
            or math.random(45,110)

        local orange =
            math.random() < 0.50

        table.insert(
            self.slamParticles,
            {
                x = self.x + math.random(-18,18),
                y = self.y + math.random(-28,36),
                vx = math.cos(angle) * speed,
                vy = math.sin(angle) * speed + 30,
                size =
                    bigBurst
                    and math.random(12,24)
                    or math.random(8,15),
                life =
                    bigBurst
                    and (0.42 + math.random()*0.30)
                    or (0.25 + math.random()*0.20),
                age = 0,
                r = 255,
                g = orange and 85 or 35,
                b = 15
            }
        )
    end
end


function Bolo:startRage()

    if self.rageActive then
        return
    end

    self.rageActive = true
    self.rageAloneTimer = 0
    self.rageFxTimer = 0

    -- Pierwszy slam po wejsciu w RAGE jest od razu gotowy.
    self.slamTimer = 0
    self.slamCooldown = self.rageSlamCooldown

    self:spawnRageBurst(true)

    if combatText then

        local pool =
            self.rageShoutPool
            or {}

        local shout =
            #pool > 0
            and pool[math.random(1,#pool)]
            or boloText("SKOPIE WAM DUPSKA!","I'LL KICK YOUR ARSES!")

        combatText:add(
            self.x,
            self.y + GAME_H * 0.105,
            shout,
            "boloRageCall"
        )
    end
end


function Bolo:stopRage()

    if not self.rageActive then
        return
    end

    self.rageActive = false
    self.rageAloneTimer = 0
    self.rageFxTimer = 0

    self.slamCooldown =
        self:getNormalSlamCooldown()
end


function Bolo:updateRage(dt)

    if
        not self.introDone
        or self.dead
        or self.removed
    then
        return
    end

    local minions =
        self:getLivingMinions()

    if #minions <= 0 then

        if not self.rageActive then
            self.rageAloneTimer =
                (self.rageAloneTimer or 0)
                + dt

            if
                self.rageAloneTimer
                >= self.rageTriggerDelay
            then
                self:startRage()
            end
        end

    else

        if self.rageActive then
            self:stopRage()
        else
            self.rageAloneTimer = 0
        end
    end

    if self.rageActive then

        self.rageFxTimer =
            (self.rageFxTimer or 0)
            - dt

        if self.rageFxTimer <= 0 then
            self.rageFxTimer = 0.10
            self:spawnRageBurst(false)
        end
    end
end


function Bolo:updateMovement(dt)

    local phase =
        math.max(
            1,
            math.min(
                3,
                tonumber(
                    self.bossPhase
                )
                or 1
            )
        )

    if self._localDefense and self:hasValidTarget() then
        self.state='idle';self:updateIdleAnimation(dt);return
    end
    local frontX =
        self:getMinionFrontX()

    local minX =
        self.tacticalMinX[phase]
        or GAME_W * 0.50

    if self._finalIzzyPursuit then
        minX=(StageLayout and StageLayout.combatLeftX) or GAME_W*.08
    end
    local desiredX

    if self._finalIzzyPursuit and self:hasValidTarget() then
        desiredX=(self.target.x or self.x)+self.attackDistanceX*.72
    elseif frontX then

        ------------------------------------------------
        -- Bolo idzie RAZEM z linia ENEMY.
        -- Jest lekko za najbardziej wysunietym przeciwnikiem.
        ------------------------------------------------
        desiredX =
            frontX
            + (
                self.tacticalBehindFront[phase]
                or 0
            )

        desiredX =
            math.max(
                minX,
                desiredX
            )

        desiredX =
            math.min(
                GAME_W * 0.70,
                desiredX
            )

    else

        if
            self.rageActive
            and self:hasValidTarget()
        then

            ------------------------------------------------
            -- RAGE:
            -- nie daje sie wciskac do naroznika.
            -- Sam wychodzi do HERO i robi miejsce slamem.
            ------------------------------------------------
            desiredX =
                (self.target.x or self.x)
                + self.attackDistanceX * 0.72

            desiredX =
                math.max(
                    GAME_W * 0.24,
                    math.min(
                        GAME_W * 0.70,
                        desiredX
                    )
                )

        else

            ------------------------------------------------
            -- Bez RAGE i bez obstawy:
            -- wycofuje sie i czeka na posilki.
            ------------------------------------------------
            desiredX =
                math.max(
                    minX,
                    self.tacticalRetreatX
                )
        end
    end

    local desiredY =
        self.y

    if self:hasValidTarget() then

        desiredY =
            self.target.y
            or desiredY

    elseif
        StageLayout
        and StageLayout.enemyExitCenterY
    then

        desiredY =
            StageLayout.enemyExitCenterY
    end

    local dx =
        desiredX
        - self.x

    local dy =
        desiredY
        - self.y

    local distance =
        math.sqrt(
            dx*dx
            + dy*dy
        )

    if distance <= 1.0 then

        self.state =
            "idle"

        self:updateIdleAnimation(
            dt
        )

        return
    end

    self.state =
        "walk"

    local speed =
        self.tacticalMoveSpeed
        or self.moveSpeed

    if self.rageActive then
        speed =
            speed
            * self.rageMoveMultiplier
    end

    if phase == 3 then

        speed =
            math.max(
                speed,
                GAME_W * 0.058
            )
    end

    local step =
        speed
        * dt

    self.x =
        self.x
        + dx / distance
        * math.min(
            step,
            distance
        )

    self.y =
        self.y
        + dy / distance
        * math.min(
            step,
            distance
        )

    self.x =
        math.max(
            minX,
            self.x
        )

    self.y =
        StageLayout.clampMoveY(
            self.y
        )

    self:updateWalkAnimation(
        dt
    )
end


function Bolo:isLivingHeroForGas(hero)

    return hero
        and not hero.removed
        and hero.isAlive
        and hero:isAlive()
        and hero.team == "hero"
        and hero.unitType ~= "izzy"
        and hero.summonType ~= "izzy"
end


function Bolo:findBestGasTarget(heroTargets)

    local candidates = {}

    for _,hero in ipairs(self:getCombatHeroes(heroTargets)) do
        if self:isLivingHeroForGas(hero) then
            table.insert(candidates,hero)
        end
    end

    if #candidates == 0 then
        return nil
    end

    local radiusX = GAME_W * 0.115
    local radiusY = GAME_H * 0.145

    local best = nil
    local bestCount = -1
    local bestDistance = nil

    for _,candidate in ipairs(candidates) do

        local count = 0

        for _,other in ipairs(candidates) do
            local dx =
                ((other.x or 0) - (candidate.x or 0))
                / math.max(1,radiusX)

            local dy =
                ((other.y or 0) - (candidate.y or 0))
                / math.max(1,radiusY)

            if dx*dx + dy*dy <= 1.0 then
                count = count + 1
            end
        end

        local dxSelf =
            (candidate.x or 0)
            - (self.x or 0)

        local dySelf =
            (candidate.y or 0)
            - (self.y or 0)

        local d =
            dxSelf*dxSelf
            + dySelf*dySelf

        if
            count > bestCount
            or
            (
                count == bestCount
                and
                (
                    not bestDistance
                    or d < bestDistance
                )
            )
        then
            best = candidate
            bestCount = count
            bestDistance = d
        end
    end

    return best
end


function Bolo:throwGas(heroTargets)

    if not GasGrenade then
        return false
    end

    local target =
        self:findBestGasTarget(
            heroTargets
        )

    if not target then
        return false
    end

    gasGrenades =
        gasGrenades
        or {}

    local grenade =
        GasGrenade(
            self,
            target.x,
            target.y
        )

    grenade.boloBossGas = true
    grenade.gasDuration = 5.0
    grenade.damagePerTick = 4 * self:getHealthRageDamageMultiplier()
    grenade.boloStunDuration = 2.0

    table.insert(
        gasGrenades,
        grenade
    )

    self.gasTimer =
        self.gasCooldown

    return true
end


function Bolo:updateGasAttack(dt,heroTargets)

    self.gasTimer =
        math.max(
            0,
            (self.gasTimer or 0)
            - dt
        )

    if self.gasTimer > 0 then
        return
    end

    if self:throwGas(heroTargets) then
        return
    end

    -- Brak celu: sprobuj ponownie za chwile.
    self.gasTimer = 1.0
end


function Bolo:getRangedDamageSource(hitData)

    if not hitData then
        return nil
    end

    local source =
        hitData.source

    local guard = 0

    while
        source
        and guard < 5
    do
        guard = guard + 1

        local id =
            source.summonType
            or source.unitType
            or source.id

        if
            id == "sebix"
            or id == "ojciec"
            or id == "franco"
        then
            return source
        end

        source =
            source.owner
            or source.actor
            or source.source
    end

    return nil
end


-- BEZPIECZNIK NAPISOW "WEZWANIE POMOCY" (obstawa / posilki):
-- najwyzej jeden taki napis na helpShoutCooldown sekund. Zegar to
-- _rescueClock, wiec pauza go nie przesuwa.
Bolo.helpShoutCooldown = 10
function Bolo:tryHelpShout()
    local now=self._rescueClock or 0
    if self._lastHelpShoutAt and now-self._lastHelpShoutAt<(self.helpShoutCooldown or 10) then
        return false
    end
    self._lastHelpShoutAt=now
    return true
end


-- Sliding damage window: actual HP lost, after ranged reduction/deflection.
function Bolo:updateEmergencyProtection(dt)
    if self.dead or self.removed then self._rescueBarrage=nil;return end
    dt=math.max(0,dt or 0)
    self._rescueClock=(self._rescueClock or 0)+dt
    local now=self._rescueClock
    local hits=self._rescueHits or {}
    self._rescueHits=hits
    local loss=0
    for i=#hits,1,-1 do
        if now-hits[i].time>5 then table.remove(hits,i)
        else loss=loss+hits[i].damage end
    end
    -- Dedicated barrage state uses the existing full, tier-scaled salvo renderer.
    -- It does not replace the arena director's own active manoeuvre.
    if self._rescueBombAt and now>=self._rescueBombAt then
        self._rescueBombAt=nil
        if ArenaDirector and ArenaDirector.updateActive then
            self._rescueBarrage=setmetatable({
                active={kind='barrage',left=30,shots=20,berthas=2,smallBins=3,timer=0},
                report=function()end
            },{__index=ArenaDirector})
        end
    end
    if self._rescueBarrage then
        self._rescueBarrage:updateActive(dt)
        if not self._rescueBarrage.active then self._rescueBarrage=nil end
    end
    if (self._rescueCount or 0)>=3 or now<(self._rescueNextAt or 0)
        or self._rescueBombAt or self._rescueBarrage
        or loss<(self.maxHP or 0)*.10 then return end
    local guards=0
    local radius=GAME_W*.18
    for _,enemy in ipairs(enemies or {}) do
        if enemy~=self and not enemy.removed and enemy.stageEntryComplete~=false
            and enemy.isAlive and enemy:isAlive() then
            local dx=(enemy.x or 0)-(self.x or 0)
            local dy=(enemy.y or 0)-(self.y or 0)
            if dx*dx+dy*dy<=radius*radius then guards=guards+1 end
        end
    end
    if guards>2 or not spawnTestZomoTarcza or not spawnBurningBinNow then return end
    self._rescueCount=(self._rescueCount or 0)+1
    self._rescueNextAt=now+30
    self._rescueBombAt=now+5
    self._rescueHits={}
    local pool=boloText(
        {'TARCZE! DO MNIE!','ZA CO JA WAM PLACE?!',
        'RUSZCIE SIE, MAM KLOPOTY!','OSLONIC SZEFA!','PLAN B! DAWAC SMIETNIKI!'},
        {"SHIELDS! ON ME!","WHAT DO I PAY YOU FOR?!",
        "SHIFT IT! I'M IN TROUBLE!","COVER YOUR BALDY BOSS!","PLAN B! GET THE BINS!"}
    )
    -- Obstawa i tak przybiega; bezpiecznik ogranicza tylko sam napis.
    if self:tryHelpShout() then
        local index=math.random(#pool)
        if index==self._lastRescueShout then index=index%#pool+1 end
        self._lastRescueShout=index
        if combatText then combatText:add(self.x,self.y+GAME_H*.105,pool[index],'boloCall') end
        self.tauntLife=self.tauntDuration or 3.2
    end
    for i=1,7 do
        local unit=spawnTestZomoTarcza(i,'neutral')
        if unit then
            unit._boloHealthRush=true
            unit.stageEntryY=StageLayout.moveMinY+
                (StageLayout.moveMaxY-StageLayout.moveMinY)*(i-.5)/7
            unit.y=unit.stageEntryY
        end
    end
    local tier=math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
    for i=1,2 do
        if spawnBurningBinNow('enemy',({1,1.25,1.5})[tier]) then
            local bin=burningBins[#burningBins]
            if bin then bin.y=StageLayout.moveMinY+
                (StageLayout.moveMaxY-StageLayout.moveMinY)*((i-1+math.random())/2) end
        end
    end
end


function Bolo:takeDamage(amount,hitData)

    if self.dead or self.removed then
        return
    end

    local finalAmount =
        amount
        or 0

    local rangedSource =
        self:getRangedDamageSource(
            hitData
        )

    if rangedSource then

        local hitType =
            hitData
            and hitData.type
            or ""

        ------------------------------------------------
        -- FIZYCZNE POCISKI:
        -- 30% szansy, ze Bolo calkowicie zbije cegle/butelke.
        ------------------------------------------------
        if
            (
                hitType == "brick"
                or hitType == "bottle"
            )
            and
            math.random()
            < self.projectileDeflectChance
        then

            if combatText then
                combatText:add(
                    self.x,
                    self.y + GAME_H * 0.105,
                    boloText("DEFLECT!","DEFLECTED!"),
                    "boloDeflect"
                )
            end

            self:spawnPushImpactPixels(
                self
            )

            return
        end

        ------------------------------------------------
        -- WSZYSTKIE OBRAZENIA OD RANGED HERO:
        -- Franco explosion / AoE rowniez przechodzi tylko w 50%.
        ------------------------------------------------
        finalAmount =
            finalAmount
            * self.rangedDamageMultiplier
    end

    local oldBossHP = self.hp or 0
    Unit.takeDamage(self, finalAmount, hitData)
    local lost=math.max(0,oldBossHP-math.max(0,self.hp or 0))
    if lost>0 and self.introDone and self.stageEntryComplete then
        self._rescueHits=self._rescueHits or {}
        table.insert(self._rescueHits,{time=self._rescueClock or 0,damage=lost})
    end
    if stageHUD and stageHUD.onGateDamaged and (self.hp or 0) < oldBossHP then
        stageHUD:onGateDamaged(oldBossHP, self.hp or 0, self.maxHP)
    end
end


-- Permanent half-health anger is independent of the existing temporary rage.
function Bolo:getHealthRageDamageMultiplier()
    if self._healthRageActive or self:getHealthRatio() <= .50 then
        return 2.2
    end
    return 1
end

function Bolo:updateHealthOrders()
    if self.dead or self.removed or not self:isAlive() then return end
    local ratio=self:getHealthRatio()
    self._healthOrders=self._healthOrders or {}
    self._healthThresholds=self._healthThresholds or {}
    if ratio<=.50 and not self._healthRageActive then
        self._healthRageActive=true
        local lines=boloText(
            {'TERAZ TO JA WAM','POKAZE GDZIE','RAKI ZIMUJA!'},
            {"RIGHT, YOU LOT!","I'LL SHOW YOU","HOW THIS CUE BALL FIGHTS!"}
        )
        for _,line in ipairs(lines) do
            -- boloCall lasts 2.75 s; leave 0.25 s of silence before the next line.
            table.insert(self._healthOrders,{text=line,duration=3.0})
        end
    end
    local rushes={
        {percent=50,zomo=25}, {percent=45,ethan=10},
        {percent=40,zomo=25}, {percent=30,zomo=25},
        {percent=25,zomo=20}, {percent=20,zomo=25},
        {percent=15,zomo=30}, {percent=10,zomo=40},
        {percent=5,zomo=30,ethan=6,london=6}
    }
    for _,rush in ipairs(rushes) do
        if ratio<=rush.percent/100 and not self._healthThresholds[rush.percent] then
            self._healthThresholds[rush.percent]=true
            -- Napis tylko przy pierwszym progu; kolejne posilki wchodza bez tekstu.
            local text=nil
            if not self._healthRushShouted then
                self._healthRushShouted=true
                text=boloText('ZA CO WAM PLACE?',"WHAT AM I PAYING YOU FOR?")
            end
            table.insert(self._healthOrders,{text=text,duration=text and 1.8 or .8,rush=rush})
        end
    end
end

-- WIELKOSC SZTURMU: liczba zywych HERO (bez Izzy) x mnoznik progu HP.
-- Od malego do duzego: 50% -> x0.5 ... 10% -> x1.2, 5% -> x1.5.
-- Min. BOLO_RUSH_MIN jednostek, nigdy wiecej niz oryginalny sklad progu.
-- Sklad mieszany (5%) rozkladany proporcjonalnie.
function Bolo:getRushCounts(rush)
    local living=0
    for _,h in ipairs(heroes or {}) do
        if h and not h.removed and h.isAlive and h:isAlive() and h.unitType~='izzy' then
            living=living+1
        end
    end
    local factors=BOLO_RUSH_FACTORS or {}
    local factor=factors[rush.percent] or 1
    local original=(rush.zomo or 0)+(rush.ethan or 0)+(rush.london or 0)
    local total=math.floor(living*factor+.5)
    total=math.max(math.min(BOLO_RUSH_MIN or 4,original),math.min(original,total))
    local counts,given={},0
    for _,kind in ipairs({'zomo','ethan','london'}) do
        local c=math.floor(total*(rush[kind] or 0)/math.max(1,original))
        counts[kind]=c
        given=given+c
    end
    for _,kind in ipairs({'zomo','ethan','london'}) do
        if given>=total then break end
        if (rush[kind] or 0)>0 then counts[kind]=counts[kind]+1;given=given+1 end
    end
    if packageLog then
        packageLog(string.format("PKG BOLO SZTURM prog %d%%: hero %d x%.1f -> %d (oryginal %d)",
            rush.percent,living,factor,total,original))
    end
    return counts
end

-- A separate stream: it never consumes the tactic bag or waits for its clear quota.
function Bolo:updateHealthZomoRush(dt)
    if self.dead or self.removed or not self:isAlive() then
        self._healthZomoRemaining=0
        self._healthRushQueue={}
        return
    end
    local queue=self._healthRushQueue or {}
    if #queue==0 then return end
    self._healthZomoTimer=(self._healthZomoTimer or 0)-dt
    if self._healthZomoTimer>0 then return end
    local kind=queue[1]
    local spawn=kind=='ethan' and spawnTestEthan
        or (kind=='london' and spawnTestLondon or spawnTestZomo1)
    if not spawn then return end
    local unit=spawn(1,nil)
    if not unit then return end
    -- All threshold reinforcements stay outside normal-wave counters and cap.
    unit._boloHealthRush=true
    if kind~='ethan' and kind~='london' and BOSS_ZOMO and BOSS_ZOMO.enabled then
        -- Szturm przy progu HP wchodzi tyraliera (5 pasow).
        self._hrTyraSlot=(self._hrTyraSlot or 0)+1
        unit._bossTyraliera=true
        unit._tyraGroup='hr'..tostring(self._lastRushAt or 0)
        unit._tyraSlot=self._hrTyraSlot
        unit._tyraCountAll=5
    end
    table.remove(queue,1)
    self._healthZomoRemaining=#queue
    -- Quick singles and occasional small gaps, rather than an evenly spaced column.
    self._healthZomoTimer=math.random()<.22 and (.40+math.random()*.35)
        or (.06+math.random()*.16)
end

function Bolo:updateHealthOrderAnimation(dt)
    local order=self._healthOrder
    if not order then
        if not self._healthOrders or #self._healthOrders==0 then return false end
        if self._bombardmentOrder then return false end
        -- CombatText owns visual sequencing; its queue must never gate gameplay.
        order=table.remove(self._healthOrders,1)
        order.timer=0
        self._healthOrder=order
        if order.text and order.rush and not self:tryHelpShout() then order.text=nil end
        if order.text then
            self.tauntLife=math.max(self.tauntLife or 0,order.duration)
            if combatText then
                combatText:add(self.x,self.y+GAME_H*.105,order.text,'boloCall')
            end
        end
    end
    order.timer=order.timer+dt
    -- Odstep miedzy szturmami: kolejny prog czeka, az minie BOLO_RUSH_SPACING s.
    self._rushClock=(self._rushClock or 0)+dt
    if order.rush and not order.fired and self._lastRushAt
        and self._rushClock-self._lastRushAt < (BOLO_RUSH_SPACING or 15) then
        order.timer=math.min(order.timer,.59)
    end
    -- A: szturm nie wchodzi w 20 s po bombardowaniu Bolo.
    -- B: szturm czeka, az druzyna sie odbuduje (min. 3 zywych hero).
    if order.rush and not order.fired then
        local now=boloBattleClock and boloBattleClock() or 0
        local hold=nil
        -- now < boloLastBombardAt = znacznik z poprzedniej walki (zegar wyzerowany).
        if boloLastBombardAt and now>=boloLastBombardAt
            and now-boloLastBombardAt < (BOLO_RUSH_AFTER_BOMBARD or 20) then
            hold='bombardowanie'
        else
            local living=0
            for _,h in ipairs(heroes or {}) do
                if h and not h.removed and h.isAlive and h:isAlive() and h.unitType~='izzy' then
                    living=living+1
                end
            end
            if living < (BOLO_RUSH_MIN_HEROES or 3) then hold='hero '..living end
        end
        if hold then
            order.timer=math.min(order.timer,.59)
            if order._holdReason~=hold and packageLog then
                packageLog(string.format("PKG BOLO SZTURM prog %d%% czeka: %s",
                    order.rush.percent or 0,hold))
            end
            order._holdReason=hold
        end
    end
    if order.rush and not order.fired and order.timer>=.60 then
        order.fired=true
        self._lastRushAt=self._rushClock
        local batch={}
        local counts=self:getRushCounts(order.rush)
        for _,kind in ipairs({'zomo','ethan','london'}) do
            for i=1,(counts[kind] or 0) do batch[#batch+1]=kind end
        end
        for i=#batch,2,-1 do
            local j=math.random(1,i);batch[i],batch[j]=batch[j],batch[i]
        end
        self._healthRushQueue=self._healthRushQueue or {}
        for _,kind in ipairs(batch) do table.insert(self._healthRushQueue,kind) end
        self._healthZomoRemaining=#self._healthRushQueue
        self._healthZomoTimer=0
    end
    if order.timer>=order.duration then
        self._healthOrder=nil
    end
    return true
end

-- Support announcements run alongside movement, combos, slams and gas.
function Bolo:requestBombardmentOrder(miniIndex)
    if self.dead or self.removed or self._bombardmentOrder then return false end
    self._bombardmentOrder={miniIndex=miniIndex,timer=0,started=false,fired=false}
    return true
end

function Bolo:updateBombardmentOrder(dt)
    local order=self._bombardmentOrder
    if not order then return false end
    if not order.started then
        if preWaveProjectileAssaultState then return false end
        order.started=true
        self.tauntLife=math.max(self.tauntLife or 0,1.8)
        if combatText then
            combatText:add(self.x,self.y+GAME_H*.105,boloText('BOMBARDUJEMY!',"LET 'EM HAVE IT!"),'boloCall')
        end
    end
    order.timer=order.timer+dt
    if order.timer>=.60 and not order.fired then
        if startBoloSupportBombardment and startBoloSupportBombardment(self) then
            order.fired=true
            self._lastBombardmentMini=order.miniIndex
        end
    end
    if order.timer>=1.20 and order.fired then
        self._bombardmentOrder=nil
    end
    return true
end

function Bolo:update(dt,heroTargets)

    if self.removed then return end

    self:updateParticles(dt)
    self:updateHeroPushes(dt,heroTargets)

    if self.dead then
        self:updateDeath(dt)
        return
    end

    if not self.stageEntryComplete then
        return
    end

    if not self.introStarted then
        self:startIntro()
    end

    if not self.introDone then
        self:updateIntro(dt)
        return
    end

    self:updateHealthOrders()
    self:updateHealthZomoRush(dt)
    self:updateBossPhase()
    self:updateReinforcements(dt)
    self:updateBombardmentOrder(dt)
    self:updateHealthOrderAnimation(dt)
    self:updateEmergencyProtection(dt)
    self:updateGasAttack(dt,heroTargets)

    self.target = self:findTarget(heroTargets)
    self:updateRage(dt)
    if not self._healthOrder and not self._bombardmentOrder
        and (not self._healthOrders or #self._healthOrders==0) then
        self:updateTaunts(dt)
    end

    self:updateFacing()

    if self.state == "combo" then
        local attackDt =
            self.rageActive
            and dt * self.rageAttackSpeedMultiplier
            or dt

        self:updateCombo(attackDt)
        return
    end

    if self.state == "slam" then
        local attackDt =
            self.rageActive
            and dt * self.rageAttackSpeedMultiplier
            or dt

        self:updateSlam(attackDt,heroTargets)
        return
    end

    self.slamTimer = math.max(0,(self.slamTimer or 0)-dt)

    if
        self.slamTimer <= 0
        and self:hasHeroInSlamZone(heroTargets)
    then
        self:startSlam()
        return
    end

    if self:hasValidTarget() and self:isTargetInMeleeRange(self.target) then
        self:startCombo()
        return
    end

    self:updateMovement(dt)
end


function Bolo:onDeath(hitData)
    self._healthRushQueue={}
    self._healthOrders={}
    self._healthOrder=nil
    self._healthZomoRemaining=0
    self.state = "dead"

    if onBoloDefeated then
        onBoloDefeated(self)
    end
end


function Bolo:getCurrentImage()

    if self.dead then
        return self.deadFrame
    end

    if self.state == "intro" then
        if self.introTalkOn then
            return self.talkFrame
        end
        return self.idleFrames[self.idleFrame]
    end

    if self.state == "walk" then
        return self.walkFrames[self.walkFrame]
    end

    if self.state == "combo" then
        if self.comboPhase == 2 then
            return self.punchHitFrame
        elseif self.comboPhase == 4 then
            return self.kickFrame
        else
            return self.punchPrepFrame
        end
    end

    if self.state == "slam" then
        if self.slamPhase == 1 or self.slamPhase == 2 then
            return self.slamPrepFrame
        end
        return self.slamHitFrame
    end

    return self.idleFrames[self.idleFrame]
end


function Bolo:drawParticles()

    pushStyle()
    rectMode(CENTER)
    noStroke()

    for _,p in ipairs(self.slamParticles or {}) do
        local progress = math.min(1,p.age/p.life)
        local alpha = 255*(1-progress)

        fill(p.r,p.g,p.b,alpha)
        rect(p.x,p.y,p.size,p.size)
    end

    popStyle()
end


function Bolo:drawIntroCaption()
    if self.state~="intro" or self.introDone or self.dead then return end
    local line=self.introDialogue[self.introDialogueIndex or 1]
    if not line then return end
    -- 50 px nizej niz wczesniej (GAME_H*.60), zeby HUD kart taktyki nie zaslanial.
    local x,y=GAME_W*.5,GAME_H*.60-50
    local pulse=1+.025*math.sin(self.introTimer*5)
    pushStyle();font("VCROSDMono");fontSize(100*pulse);textMode(CENTER)
    local width=textSize(line)
    if width>GAME_W*.9 then fontSize(100*pulse*GAME_W*.9/width) end
    fill(0)
    for _,o in ipairs({{-5,0},{5,0},{0,-5},{0,5}}) do text(line,x+o[1],y+o[2]) end
    fill(245,52,62);text(line,x,y);popStyle()
end

function Bolo:draw()

    if self.removed then return end

    local img = self:getCurrentImage()

    if img then
        pushMatrix()
        pushStyle()

        translate(self.x,self.y)
        scale(
            self.scale*(UNIT_VISUAL_SCALE or 2.20)*self.facing,
            self.scale*(UNIT_VISUAL_SCALE or 2.20)
        )

        if self.rageActive then

            local pulse =
                0.5
                + 0.5
                * math.sin(
                    (ElapsedTime or 0)
                    * 13.0
                )

            tint(
                255,
                150 + 55*pulse,
                120 + 35*pulse,
                self.alpha
            )

        else
            tint(255,self.alpha)
        end

        sprite(img,0,0)

        popStyle()
        popMatrix()
    end

    self:drawParticles()
    self:drawTaunt()
    self:drawIntroCaption()
end
