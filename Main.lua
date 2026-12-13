-- Main.lua | 2026-12-13
-- Hooligan Numer Jeden by Tomasz Ortyl
-- SAMOUCZEK AUTO | raz u kazdego, kto go nie widzial: po intro (tez po GRAJ) przed wyborem druzyny, znacznik hooligans_tutorial_seen; FILMIKI: przycisk SAMOUCZEK
-- SAMOUCZEK | zaczepy GameTutorial (dt w walce, nakladka, dotyk)
-- DEMO FIX | filmik KONIEC DEMO: warunek z zapisu runu (pole kolumny 2+ zaliczone, demoEndShown), nie gubi sie po walce
-- DEMO GRY | FullGame (zakup full_game przez Google Play), filmik KONIEC DEMO po kolumnie 2, kolumny 3+ tylko w pelnej grze
-- DEMO PODGLAD | przycisk FINAL w FILMIKACH = DEMO, zawsze odblokowany gdy DEMO_FILM_TEST
-- V45 | FREE +3/+5/+8 RESPECT: lecacy napis +N RSP z karty do tablicy
-- LOVE V42 | KONTYNUUJ szary od razu po utracie runu; komunikat STCHORZYLES!; bez ekranu startowego (od razu menu)
-- ANDROID V26 | bez trybu B; przelacznik WARSTWA obok FPS (szukanie ramek); pamiec wynikow ulepszen klas; siatka pikseli bez nowych punktow co klatke; tlo menu z pikseli jednym rysowaniem
-- ANDROID V25 | autotest wylaczony (zadnych zmian ustawien probkowania); TRYB A/B obok FPS: B = klatka gry przez jeden bufor w fizycznej rozdzielczosci, wyswietlany 1:1
-- ANDROID V24 | autotest: osobno wygladzanie i ramka, nazwy pol samplera; licznik na pasku, lamany, chowany dotknieciem FPS; piksele bez przesuwania listy; _G bez funkcji __index; uklad reki raz na klatke
-- ANDROID V23 | autotest ramek na starcie (mipmapy / clamp / pelne UV / odsuniecie, skale 1:1, pomniejszenie, powiekszenie, ulamkowe przesuniecie, obrot) z wynikiem w liczniku; kopie co 16 px tylko dla plam krwi; deszcz wylaczony; piksele spod nog o polowe mniej; piksele piasku i krwi jedna siatka; rewersy kart jako gotowy obrazek
-- ANDROID V22 | kopie obrazkow w rozmiarach co 16 px (test na kreski przy brzegach); HUD walki (RESPECT, CARDS, WAVE, MENU/IZZY/DECK, zycie Izzy) jako gotowe obrazki; licznik funkcji samej logiki (LOGIKA)
-- ANDROID V21 | gotowe karty w rozmiarze ekranowym (skala z pushMatrix/scale), zapas 10, klucz z obrazen/HP na zywo, bez obrazka w czasie pulsowania; szybsze klasy (podklasy bez funkcji wyszukiwania); mapa swiata: kopie obrazkow robione od razu, niegotowa klatka zakryta
-- ANDROID V20 | jedna warstwa stylu (push/pop), ksztalty bez push/pop silnika, napisy bez obrysu, karty jako gotowe obrazki (reka, CARDS, wybor druzyny), LOG mierzony wprost w logice walki, plamy krwi: rozmiar z obrazka, licznik KAR/KREW
-- ANDROID V19 | siatka z przycietymi brzegami na stale (bez linii), lzejszy styl (bez tabel), kolory w jednej warstwie, licznik LOG + 8 funkcji, bez planszy testowej; pauza przy wyjsciu z gry (appWillPause/appDidResume), zabezpieczenie runu: zamkniecie gry w walce = run przerwany
-- ANDROID V14 | gladkie tla kart (zlota 242,184,48), kopie z marginesem dla obrazkow o nierownym rozmiarze (linie), pamiec asset[], ikony kart jako obrazek, licznik LOG/HERO, test czcionki style.atlas
-- ANDROID V13 | tla kart w kratke rysowane raz do obrazka (setki prostokatow mniej), warianty linii: bez obrysu / bez wypelnienia, ruchome probki na planszy
-- ANDROID V12 | test czcionki z pliku (silnik), szybsze napisy/ksztalty/obrazki, licznik czasu przy FPS, nowe warianty linii (bez wygladzania, ostre kopie)
-- ANDROID V11 | plansza wariantow rysowania (linie na brzegach), limit kopii 600, lzejsze sprzatanie pamieci
-- ANDROID V10 | jedna kopia na obrazek + limit i sprzatanie pamieci, napisy tylko stale, bez ladowania wszystkiego, prostokaty bez kopii
-- ANDROID V9 | kopie z marginesem + wybor sposobu kopiowania, ladowanie grafik na ekranie startu, gotowe napisy, licznik FPS
-- SPRITE BAKE | Android: pomniejszane obrazki przepisywane do bufora bez mipmap (silnik psul pomniejszone tekstury)
-- ANDROID DIAG | plansza testowa po starcie (tylko Android), przelacznik kolorow wylaczony
-- ANDROID GAMMA | kolory liczone w GAMMA jak na iPadzie (bylo LINEAR: blade kolory i napisy); testowy napis CS: w rogu
-- SHAPES | Android: rect/ellipse/line rysowane z obrazkow px_white/px_circle/px_ring
-- BITMAP TEXT | Android: text()/textSize() draw VCR letters from vcr_XXXX glyph images (engine ignored font() and rasterized every string); colour from fill() via tint, CENTER/CORNER + textAlign, Polish letters fall back to ASCII
-- ANDROID COMPAT | Codea modern (Android): VCROSDMono -> FSEX302 alias (VCR file bundled under that name), readImage/spriteSize/blendMode without deprecation warnings, music as looping sound() with the previous track always stopped
-- FRANCO EARLY | columns 1-4 Franco counter scales by column (S 3+1 / 4+2 / 5+2, smaller reserve); ZOMO/Bolo unchanged
-- FREE HERO FIX | nextHeroRespectFree reset with arena card upgrades (no 0 RESPECT carry-over to Team Manager / next arena)
-- RUN COPIES | deck physical limits follow battle pool, so a 2nd run copy of a FREE/GOLD card is drawable
-- BONUS SCENE | no auto-play anywhere (openPendingStoryBonus removed); only SCENA FINALOWA in FILMIKI plays it
-- SOUND GATE | sounds under reward / HERO film / arena summary / stage clear / story / defeat screens are not combat SFX (no limit, never rejected)
-- FILM REVEAL | after the arena that completes CALA HISTORIA: achievement screen with a 3-line 120 px ODKRYLES / UKRYTY / FILM. instead of a card (subclass of NewCardUnlockScreen)
-- BOSS REVEAL | achievements earned in the Bolo fight show their card/HERO unlock right after the final arena summary (before main menu), not after the first arena of the next run
-- FILM 13B | creator menu: temporary NOWA SCENA SPECJALNA route removed (SCENA SPECJALNA now plays the new scene)
-- ZOMO TIER 3 | wave 4: m1-m6 +2 ZOMO shields, m7-m10 1 burning bin each (columns 9-12 only)
-- BULL_COVER COL 12 | wave 4: m1 = 8 plain Byk (no auto growth), m8 +1 bin, m9 +2 bins; finale m10 = 10 Byk + 5 fences, 3 bins, 10 Ethan + 5 fences + 12 Byk, 20 Byk + 2 bins then 10 Byk after 2 s
-- S_RUN COL 12 | wave 4: extra walls m5-m9 and bins m6-m9; finale m10 = 10 walls + 20 Pavel, 10 Ethan + 10 Pavel, 8 walls + 10 Pavel + 2 bins
-- BREAK_T COL 12 | wave 4: extra walls/Szczur/London per mini (m1,m4-m9), bins m5-m9; finale m10 = unchanged part 1, 10 Ethan + 3 bins, assault 8 walls + 12 Ethan + 4 Szczur, final assault 30 Ethan + 2 bins
-- FILM 13 | beating Bolo unlocks FILMIK 13 (finale) in the FILMIKI menu
-- COMBAT SFX LIMIT | max 12 combat sounds at once (pain 3, hero voice 2, impact 4, gate/truck/shield/fence 2, deflect 2, explosion 2 above total); projectile deflect moved from UI to combat sounds (+0.10 s cooldown, silenced at STAGE CLEAR); shared 0.12 s cooldown for gate/ZOMO truck/ZOMO shield/fence hits
-- COMBAT SOUND GATE | global sound() gate: from STAGE CLEAR (4.2 s win hold) no new combat sounds (only win sound + Izzy voices), playing combat sounds cut at the moment of STAGE CLEAR; sources kept only while they play (no 40 list), finished ones never stopped; films after the arena unaffected
-- BLOOD FREEZE FIX | PNG blood bursts / hit flash keep animating for heroes queued at the gate or ZOMO truck (Main moves them without hero:update) and during the run behind the gate (ZOMO truck HP log removed)
-- SECOND CHANCE MAP | after restore Izzy stays on the completed arena 6 field (no auto walk to the heart field), heart gone, player picks the path; console log of used TACTICAL at save and restore
-- STAGE CLEAR FIX | after the last wave no new package / Franco counter / intervention (pending warning cancelled), wave bombards and projectiles cleared at gate assault/stage clear; all combat SFX + bin loops stopped under the curtain before the summary
-- SECOND CHANCE FIX | with unlock cards after death the second curtain did not start, run was never restored and the defeat screen came back; now restores immediately under the active curtain
-- SECOND CHANCE REWIND | after GRAJ OD 7. KOLUMNY: TEAM PROGRESS board shows BUILD lost since arena 6 blinking and vanishing, GO -> map
-- SCREEN FLICKER | pixel curtain drawn on every screen (battle, card unlock, developer, card browser); last unlock card -> map (+ELITE reward) behind the curtain; final arena info -> menu with curtain
-- FINAL MINIS | isArenaFinalMiniWavesActive(): last wave, last two minis (e.g. F4 m9-m10) -> StageHUD pulses the wave count
-- READIMAGE | readImageCompat(): image.read in modern (no deprecation warning), readImage on legacy
-- EDGE SEAL | endGameViewport closes all 4 edges of the 16:9 board with a ~3 physical px black strip (thin light line on top/bottom edge in modern/Android)
-- DT LIMIT | DeltaTime capped at 0.1 s per frame (legacy and modern): a frame hitch slows the game briefly instead of skipping timers
-- MODERN COMPAT | legacy->modern layer (codea.legacy export, clip/readImage fallbacks, DeltaTime/ElapsedTime from time.* updated at the start of draw)
-- MODERN FIX | menu screens use clearScreenBlack() instead of background(0): in Codea modern background() no longer covered the game underneath
-- SPARTAN MADNESS | the 8 Spartans also attack twice as fast for 20 s (half the pause between hits)
-- FINAL SCENE | the bonus scene unlocked by all 12 films no longer plays after an arena; it only appears in the FILMIKI menu
-- FRANCO TARGETS | Francos avoid crowds another Franco already aims at (max 1 per crowd, 2 only when nothing else), instead of joining the same target
-- FRANCO SPREAD | ranged group targeting prefers targets near each Franco's own lane
-- SECOND CHANCE | heart on column 7 = run snapshot; defeat from there opens SecondChanceScreen; retry restores the snapshot and walks Izzy to the heart arena
-- NEW GAME FIX | entering team select from the intro (or GRAJ) clears the old saved run, so BACK to menu shows no CONTINUE
-- PARADE FIX | STAGE CLEAR runners: no Izzy copies; drawn in the unit Y-sort (lower on screen covers higher)
-- INTRO SKIP | intro watched to the end is remembered; next starts show GRAJ next to DALEJ (straight to team select)
-- EXIT CONFIRM 2 | pause menu MENU GLOWNE: on the world map saves the run (CONTINUE), in battle abandons it after the confirm
-- EXIT CONFIRM | world map back arrow: after TAK the run is saved and the main menu opens (CONTINUE works); no more jump back to team select
-- ETHAN COL 12 | wave 4: 1 burning bin in m5, m7, m8 and m10, rolling out together with the enemies (0.6-1.2 s after the mini starts)
-- VOICE DIAG 2 | Izzy battle/map voices counted in the playtest voice counters
-- VOICE FIX 3 | in-battle Izzy lines that ended on their own are released without stop() (as in the films)
-- GATE FIX | final gate assault waits until no enemy is alive and no package is warned/active (no package running in during STAGE CLEAR)
-- SPARTAN/MUR FIX 2 | formation heroes strike an enemy in melee contact during the push; push phase ends when the formation arrives, stalls 1.2 s or after 8 s (SPARTAN -> normal fight, buff kept; MUR -> hold line or fight)
-- SPARTAN FIX | pushback shields give way only to a formation hero in melee contact, slowly (3.5%/s), never past the right combat line; the hero stays in contact and targets that shield
-- VOICE FIX 2 | retried story voice source is kept referenced
-- FREE FIGHT | waves come out at once up to 30; above 30 in groups of 30, next group after 15 kills
-- FREE FIGHT | wave n = n enemies, fences from wave 11 (+1 every 5 waves), no combos / strike waves
-- FREE FIGHT | bins every 5 waves (5:1,10:2,15:3...), bombardments from wave 12 every 5 (count +1 every 10 waves)
-- STORY 1-2 | S_RUN tier I scenario 1: wave 1 m1-m6 lighter (2 random, 1+1, 2+2, 2+2+2, m5 3 Pavel+Byk+London, m6 3 Pavel+2 Szczur+Byk+London, cuts F3 m8-m10/F4 m7-m8; walls max 2 in waves 2-4 (3 in F3/m10, F4/m9, F4/m10); F4/m10 cover 3+8 -> 4 Ethan+4 Pavel -> 4 Pavel; first cover only m10: 2+4+1 Ethan+1 London)
-- STORY 1-2 | BREAK_T tier I scenario 1: no fences until F2/m10 (3 fences, 3 Ethan, 2 London), F4 finale 6/6/3+6
-- VOICE FIX | campaign voice retry when no audio channel; stop looping bin sounds before clearing bins
-- PLAYTEST | STATYSTYKI TESTU counters; BATTLE_REPORT and BATTLE_TRACE off
-- STORY 3-4 | arena 3: F4/m9 1 bin; arena 4: F3/m9 1 bin, F4/m8 2 bins, F4/m10 bombardment S
-- BONUS FILM | FILMIKI replay of the final scene
-- BONUS FILM | creator menu preview of the bonus scene
-- FREE FIGHT | no legacy test burning bins on waves 5-10
-- FREE FIGHT | FREE/GOLD cards return to the draw pool when all are used
-- FREE FIGHT | next wave when 10% of the current one is left (wave 1 must be cleared)
-- FREE FIGHT | WOLNA ARENA: own endless wave generator (1,2,3.. enemies, combos from wave 10, +HP/DMG from 11), HUD wave n/99, top 10 by kills
-- BOLO ETHAN WAVES | Bolo Ethan assault runners: reinforcement waves 1-3 = 3, 4-6 = 4, 7+ = pool
-- BOMBARD PLAN | all bombardments: 3/6/9 s, focus fire on the weakest rangers (M 1/4, L 1/3) + spread harass; Bolo x1.0, burning bins 0/1/2
-- BOLO RUSH HOLD | threshold rush waits 20 s after a Bolo bombardment and while fewer than 3 heroes live
-- TEAM DEV | pause menu ROZWOJ EKIPY screen; resume trims card log of an abandoned arena
-- ZOMO WAVE 1 | mini-wave 8 = 3 shields, 2 ZOMO1, 1 Andrzej
-- BOSS ZOMO V1 | finale ZOMO: shields form a cordon in front of Bolo, batons sweep as a skirmish line, Izzy last target, pull heroes off Bolo
-- BOLO PACING | Bolo bombardment S/M/L by phase (phase 1 no R scale, 2 bins), ZOMO corridor first at wave 6-8, never right after a bombardment
-- BOLO RUSH | threshold rushes sized by living heroes, escalating to 10-5%, 15 s spacing
-- BOLO ZOMO | ZOMO corridor not before 5th Bolo reinforcement wave
-- REPORT DAMAGE | battle report lists damage to heroes / Izzy and hero kills by source type
-- BOLO V3 | Bolo reinforcement waves 1-2 unscaled, 3-6 at 25%, then scaling by Bolo HP phase
-- BOLO V2 | minions/rushes scaled by team power ramped by Bolo phase (50/75/100%); Bolo bombardment package-style
-- WAVE BOMBARD PARALLEL | package-style wave bombardments run alongside the wave (no spawn pause)
-- ETHAN TRACE | battle report logs paths of the first 2 Ethan-assault groups
-- PACKAGE LANES | rush Ethans skip gate entry and keep their lane; package fences enter to their own lane
-- PACKAGE PACING V2 | 30 s between any bombardments, wave bombard one size smaller, no package at 20+ enemies, trial B +25%
-- PACKAGE CANCEL FIX | cancelled package resets its timer (no WARN/CANCEL loop)
-- WAVE BOMBARD | scenario 4+4 bombardments replaced by package bombardment; tier 3 extra at F4/m10 half
-- BACKLINE BOMBARD | trigger: 5+ ranged/support and no enemy on our half for 25 s, death -10 s, not frozen by other packages, priority 2
-- PACKAGE RAMP | wave power scaling ramps 25/50/75/100% over waves 1-4, team power frozen per arena
-- PACKAGE BALANCE V3 | waves scaled by real team power (DPS^0.75 / HP^0.5), packages x2.5 HP x1.3 DMG, fence 5 heroes 20 s, trial +25/50% enemies cols 9-12
-- IZZY ARENA START | 8 s start shield, max HP x SUPPORT HP build; Izzy hits use MELEE/RANGED build
-- ENTRY FAN | Ethan rows remember slot for the shared fan lane
-- WAVE PACING | W1 mini 1 max 2 enemies everywhere; W3-W4 minis 1-3 min 75% of mini 4 (x2 cap) in cols 5-12
-- PACKAGE BALANCE V2 | waves scaled by R (cols 5-12), stronger packages, only spawned timer resets, 30 s grace
-- BATTLE REPORT | full battle report printed in console blocks at the end (+ clipboard)
-- PACKAGE LOG | PACKAGE_LOG prints arena, R, timers every 10 s, warn/start/end/cancel, summary
-- PACKAGE SPACING | all timers reset on spawn, frozen during a package, its warning and the 10 s gap (Franco excluded)
-- PACKAGE FINALE | last wave after mini-wave 7: +2 bonus slots (ignore total and per-type caps)
-- PACKAGE STRICT | rush/pushback/fence strict, bombard reset only by ranger count: any break resets instantly, pending cancelled if condition lost
-- PACKAGE PACING | 45 s start grace, 2 s tolerance, first package always S without boosts
-- PACKAGE R FIX | denominator = all BUILD of tiers 1..current (col 5 full tier1 = ~43% = S)
-- PACKAGE R LIVE | R recomputed at each package / enemy bin; X2 counts only when played this arena
-- PACKAGE SYSTEM V1 | adaptive enemy packages for map columns 5-12 (replaces ArenaDirector there)
-- WORLD MAP TEST V1 | PROBY opens procedural route map
-- BOLO BOSS TEST V1 | wave 10 prelude + boss + reinforcement waves
-- OVERKILL + IZZY FREE V1 | BUILD 50%, ALL 100%, IZZY heals
-- TACTICAL V3 | BOMBARDOWANIE / ARMIA / MASAKRA / SMIETNIKI
-- TEAM SELECT CAROUSEL V1 | trial screen + selected tactical cards
-- COMBAT ENTRY GRACE V1 | HERO acquisition delayed 0.25 s after ENEMY activation
-- WAVE ENTRY BIAS V1 | waves 5-8 TOP/BOTTOM, waves 9-10 dual lane
-- TACTICAL PRESETS V2 | push alternates normal attacks with marching
-- TACTICAL PRESETS V1 | new WALL/SPARTAN grid + physical push
-- NORMAL GRID V1 | waiting movement delegated to HeroTacticalPositioning
-- CLEANUP FRONT POSITIONING V1 | no legacy wait line / no hero overlap recovery
-- HERO OVERLAP RECOVERY V1 | one-shot visible walk, no continuous push
-- TEST NO HERO TEAM SEPARATION | enemies separation unchanged
-- SAFE RESTORE | Ethan + good Tactical Wall + Krak smart target; NO global HERO movement experiments
-- IZZY DEFEAT SEQUENCE
-- TEAM SELECT HOLD TOUCH SUPPORT
-- TEAM SELECT CARDS INTEGRATION
-- =========================================================
-- WIRTUALNY OBSZAR GRY 16:9
-- NEW HERO UI + RESPECT HUD / 2026-08-20 00:34
-- VERIFIED MAIN FROM CURRENT PROJECT / 2026-08-20 00:34
-- INFO: INTEGER COST + 2-DIGIT RESPECT + BUTTON SPAWN CHECK
-- Te stale musza istniec zanim Codea wykona definicje globalne ponizej.
-- =========================================================

-- Nakladka zgodnosci Legacy -> Modern
pcall(function() require('codea.legacy'):export() end)

-- ANDROID / MODERN COMPAT: Codea modern (silnik Carbide, eksport Android).
-- Na legacy (iPad, Codea 3) "style" nie jest tabela, wiec nic sie nie zmienia.
IS_MODERN_RUNTIME = type(style) == "table" and type(style.push) == "function"
if IS_MODERN_RUNTIME then
    -- Czcionka VCROSDMono nie istnieje w silniku Android: plik VCR jest
    -- dolaczony w paczce pod nazwa wbudowanej czcionki FSEX302.
    local rawFont = font
    ENGINE_FONT = rawFont
    if rawFont ~= nil then
        local FONT_ALIAS = {VCROSDMono = "FSEX302"}
        font = setmetatable({}, {
            __index = function(_, k) return rawFont[k] end,
            __call = function(_, name, ...)
                if type(name) == "string" then
                    name = FONT_ALIAS[name] or "FSEX302"
                end
                if name == nil then return rawFont() end
                return rawFont(name, ...)
            end
        })
    end
    -- Bez ostrzezen "deprecated" przy kazdym wywolaniu (spowalnialy gre).
    if type(image) == "table" and type(image.read) == "function" then
        readImage = function(...) return image.read(...) end
    end
    local spriteSizeCache = setmetatable({}, {__mode = "k"})
    spriteSize = function(first, ...)
        if first == nil then return 0, 0 end
        local cached = spriteSizeCache[first]
        if cached then return cached[1], cached[2] end
        local img = first
        if type(first) ~= "userdata" or not pcall(function() return first.width end) then
            local ok, r = pcall(image.read, first, ...)
            img = ok and r or nil
        end
        if not img and SPRITE_BAKE_INFO then
            -- v20: zapas - rozmiar z informacji o obrazku (plamy krwi itp.)
            local okI, inf = pcall(SPRITE_BAKE_INFO, first)
            if okI and inf and inf.w then
                pcall(function() spriteSizeCache[first] = {inf.w, inf.h} end)
                return inf.w, inf.h
            end
        end
        if not img then return 0, 0 end
        local w, h = img.width or 0, img.height or 0
        pcall(function() spriteSizeCache[first] = {w, h} end)
        return w, h
    end
    if type(style.blend) == "function" then
        blendMode = function(...) return style.blend(...) end
    end
    -- Tla kart bez kratki (prosciej i czytelniej na malym ekranie).
    ANDROID_PLAIN_CARDS = true
    -- PAMIEC ASSET: asset[nazwa] / asset .. "plik" za kazdym razem tworzy
    -- nowy klucz (i siega do pliku). Zapamietujemy klucz po nazwie.
    ASSET_STATS = {miss = 0}
    local realAsset = asset
    if realAsset ~= nil and type(realAsset) ~= "table" then
        local byKey, byCat = {}, {}
        local proxy
        proxy = setmetatable({}, {
            __index = function(_, k)
                local v = byKey[k]
                if v ~= nil then return v end
                v = realAsset[k]
                if v ~= nil then byKey[k] = v end
                ASSET_STATS.miss = ASSET_STATS.miss + 1
                return v
            end,
            __concat = function(a, b)
                if rawequal(a, proxy) then
                    local v = byCat[b]
                    if v ~= nil then return v end
                    v = realAsset .. b
                    if v ~= nil and type(b) == "string" then byCat[b] = v end
                    ASSET_STATS.miss = ASSET_STATS.miss + 1
                    return v
                end
                return a .. realAsset
            end,
            __tostring = function() return tostring(realAsset) end,
        })
        asset = proxy
        REAL_ASSET = realAsset
    end
end

-- SPRITE BAKE (Android): silnik Android psuje pomniejszone wersje tekstur
-- (mipmapy) - im mocniej obrazek pomniejszony, tym bledszy, az znika.
-- Obrazek przepisujemy do bufora (image + setContext, bez mipmap), z
-- przezroczystym marginesem (bez linii na krawedziach), w razie potrzeby
-- zmniejszajac po 2x. Wariant kopiowania wybierany na planszy testowej.
SPRITE_BAKE_ENABLED = IS_MODERN_RUNTIME and true or false
SPRITE_BAKE_STATS = {baked = 0, failed = 0, queued = 0}
BAKE_VARIANT = 3
BAKE_VARIANT_NAMES = {"1 STARY", "2 MARGINES", "3 MARGINES+1:1", "4 PREMULT", "5 BEZ KOPII"}
BAKE_SCALE_OVERRIDE = nil
-- Sposob rysowania (test linii na brzegach obrazkow), wybierany na planszy.
EDGE_INSET_MODE = 1 -- v23: 1 = pol teksela (jak v19-v22), 0 = pelne UV, 2 = zalezne od pomniejszenia
ALIGN_ALL_COPIES = false -- v23: kopie co 16 px tylko dla poziomu 0 (krew)
EDGE_SCALE_OVERRIDE = nil
EDGE_PX = 2
pcall(function() if type(ContentScaleFactor) == "number" and ContentScaleFactor > 0 then EDGE_PX = ContentScaleFactor end end)
EDGE_APPLY_SAMPLER = nil
EDGE_VARIANT = 3 -- v19: siatka z przycietymi brzegami na stale (bez linii)
EDGE_VARIANT_NAMES = {"1 ZWYKLE", "2 SIATKA", "3 SIATKA ODWR."}
MESH_STATS = {ok = 0, err = nil}

-- KOLORY (Android): silnik koduje kolory z kodu jak liniowe i je rozjasnia
-- (fill 200,28,38 wychodzilo 229,93,107). Odwracamy to przed podaniem
-- koloru silnikowi. Biel, czern i przezroczystosc bez zmian.
TINT_C = nil
-- v19: biezace zabarwienie jako liczby (bez tworzenia obiektu color przy kazdym tint)
TINTV = {on = false, r = 255, g = 255, b = 255, a = 255}
if IS_MODERN_RUNTIME then
    -- v17: gotowa tabela 256 wartosci zamiast liczenia potegi przy kazdym kolorze
    local LUT = {}
    for i = 0, 255 do
        local c = i / 255
        if i == 0 or i == 255 then LUT[i] = i
        else LUT[i] = ((c <= 0.04045) and (c / 12.92) or (((c + 0.055) / 1.055) ^ 2.4)) * 255 end
    end
    local function dec(v)
        local L = LUT[v]
        if L then return L end
        if type(v) ~= "number" then return v end
        local c = v / 255
        if c <= 0 or c >= 1 then return v end
        local l = (c <= 0.04045) and (c / 12.92) or (((c + 0.055) / 1.055) ^ 2.4)
        return l * 255
    end
    local function rgbaOf(o) return o.r, o.g, o.b, o.a end
    local function conv(...)
        local n = select("#", ...)
        local a, b, c, d = ...
        -- v18: krotka droga dla liczb (najczestsze wywolania)
        if n == 3 then
            local x, y, z = LUT[a], LUT[b], LUT[c]
            if x and y and z then return x, y, z end
        elseif n == 4 then
            local x, y, z = LUT[a], LUT[b], LUT[c]
            if x and y and z then return x, y, z, d end
        end
        if n == 1 then
            if type(a) == "number" then return dec(a) end
            local ok, r, g, bb, al = pcall(rgbaOf, a)
            if ok and type(r) == "number" and type(g) == "number" and type(bb) == "number" then
                if type(al) == "number" then return dec(r), dec(g), dec(bb), al end
                return dec(r), dec(g), dec(bb)
            end
            return ...
        elseif n == 2 and type(a) == "number" then return dec(a), b
        elseif n == 3 and type(a) == "number" then return dec(a), dec(b), dec(c)
        elseif n >= 4 and type(a) == "number" then return dec(a), dec(b), dec(c), d end
        return ...
    end
    COLOR_CONV = conv
    COLOR_RAW = {fill = fill}
    for _, name in ipairs({"fill", "stroke", "background"}) do
        local raw = _G[name]
        if type(raw) == "function" then
            _G[name] = function(...)
                if select("#", ...) == 0 then return raw() end
                return raw(conv(...))
            end
        end
    end
    local rawT, rawNT = tint, noTint
    TINT_RAW = rawT
    local T = TINTV
    if type(rawT) == "function" then
        tint = function(...)
            if select("#", ...) == 0 then return rawT() end
            -- silnikowi tyle wartosci, ile podala gra (pusta 4. wartosc dawala blad)
            local a1, a2, a3, a4 = conv(...)
            if type(a1) == "number" then
                if a3 ~= nil then T.r, T.g, T.b, T.a = a1, a2, a3, (a4 or 255)
                elseif a2 ~= nil then T.r, T.g, T.b, T.a = a1, a1, a1, a2
                else T.r, T.g, T.b, T.a = a1, a1, a1, 255 end
                T.on = true
            else
                T.on = false
            end
            if a4 ~= nil then return rawT(a1, a2, a3, a4)
            elseif a3 ~= nil then return rawT(a1, a2, a3)
            elseif a2 ~= nil then return rawT(a1, a2) end
            return rawT(a1)
        end
    end
    if type(rawNT) == "function" then
        noTint = function(...)
            T.on = false
            return rawNT(...)
        end
    end
end
-- v22: rozmiar kopii zaokraglony w gore do wielokrotnosci 16 px (tresc
-- rozciagnieta na cala kopie) - test na kreski przy prawym/dolnym brzegu.
function ALIGN16(n)
    n = math.max(16, math.ceil(n))
    return math.ceil(n / 16) * 16
end
-- Licznik czasu (Android, na czas testow): wywolania i czas w milisekundach.
PROF = {spr = 0, txt = 0, shp = 0, txtT = 0, upd = 0, hero = 0, slow = 0}
if SPRITE_BAKE_ENABLED then
    local engineSprite = sprite
    local rawSetContext, rawBackground = setContext, background
    local rawPushStyle, rawPopStyle, rawResetStyle = pushStyle, popStyle, resetStyle
    local rawPushMatrix, rawPopMatrix, rawResetMatrix = pushMatrix, popMatrix, resetMatrix
    local rawSpriteMode, rawNoTint = spriteMode, noTint
    local rawScale = scale
    local rawFill, rawRect, rawNoStroke, rawRectMode = fill, rect, noStroke, rectMode
    local rawTranslate, rawRotate = translate, rotate
    local byObject = setmetatable({}, {__mode = "k"})
    local byName = {}
    local queue = {}
    local PAD = 2
    local LEVEL_BIAS = 1 -- kopia o poziom ostrzejsza (ekran telefonu ma gesto pikseli)
    -- Limit kopii w pamieci: najdawniej uzywane sa usuwane, potem sprzatanie
    -- pamieci (Lua nie wie, ze bufor zajmuje duzo pamieci grafiki).
    local live, liveCount, frameNo, sinceGC = {}, 0, 0, 0
    local LIVE_MAX = 1500
    -- usuniete kopie trzymane jeszcze kilka klatek (silnik rysuje z
    -- opoznieniem; wczesniejsze zwolnienie dawalo bialy szum)
    local grave, graveFrames = {}, 6
    SPRITE_BAKE_STATS.live = 0

    -- Biezacy spriteMode (potrzebny do przesuniecia o margines).
    local SM = {mode = CENTER}
    BAKE_SM = SM
    local smStack = {}
    spriteMode = function(...)
        if select("#", ...) == 0 then return SM.mode end
        SM.mode = ...
        return rawSpriteMode(...)
    end
    -- v19: stos bez tworzenia tabel (tablice rownolegle, indeks glebokosci)
    local sd, stOn, stR, stG, stB, stA = 0, {}, {}, {}, {}, {}
    local TV = TINTV
    pushStyle = function(...)
        sd = sd + 1
        smStack[sd] = SM.mode
        stOn[sd], stR[sd], stG[sd], stB[sd], stA[sd] = TV.on, TV.r, TV.g, TV.b, TV.a
        return rawPushStyle(...)
    end
    popStyle = function(...)
        if sd > 0 then
            SM.mode = smStack[sd]
            TV.on, TV.r, TV.g, TV.b, TV.a = stOn[sd], stR[sd], stG[sd], stB[sd], stA[sd]
            sd = sd - 1
        end
        return rawPopStyle(...)
    end
    resetStyle = function(...)
        SM.mode = CENTER
        TV.on = false
        if rawResetStyle then return rawResetStyle(...) end
    end

    local function setBlend(name)
        if type(style) ~= "table" or type(style.blend) ~= "function" then return end
        local v = rawget(_G, name)
        if v ~= nil and pcall(style.blend, v) then return end
        pcall(style.blend, string.lower(name))
    end
    BAKE_SET_BLEND = setBlend

    local pointFilter = nil
    pcall(function() pointFilter = image.filter.point end)
    local ePushS, ePopS = rawPushStyle, rawPopStyle
    local sStrokeW, sNoFill = nil, nil
    pcall(function()
        if type(style.push) == "function" and type(style.pop) == "function" then ePushS, ePopS = style.push, style.pop end
        if type(style.strokeWidth) == "function" then sStrokeW = style.strokeWidth end
        if type(style.noFill) == "function" then sNoFill = style.noFill end
    end)
    local noSmoothFn = nil
    pcall(function() if type(style.noSmooth) == "function" then noSmoothFn = style.noSmooth end end)
    local function snap(v, q)
        if v == nil then return nil end
        return math.floor(v / q + 0.5) * q
    end
    -- SIATKA (test linii na brzegach): obrazek rysowany jako mesh, z
    -- brzegami tekstury przycietymi o pol piksela - karta graficzna nie
    -- siega poza obrazek, nawet przy ruchu, odbiciu i przechyleniu.
    -- v17/v19: osobna siatka na kazdy obrazek w klatce (silnik rysuje z
    -- opoznieniem). v19: siatka pamieta ostatnie wartosci - przy tym samym
    -- obrazku, miejscu i kolorze nic nie jest liczone od nowa.
    local meshPool, meshIdx = {}, 0
    function resetMeshPool() meshIdx = 0 end
    local sizeOf = setmetatable({}, {__mode = "k"})
    local function imgWH(o) return o.width, o.height end
    local TVm = TINTV
    local function meshSprite(img, x, y, w, h, flipV)
        if meshIdx >= 3000 then return false end
        local sz = sizeOf[img]
        if not sz then
            local ok, tw, th = pcall(imgWH, img)
            if not ok or type(tw) ~= "number" or tw <= 0 then return false end
            sz = {tw, th}; sizeOf[img] = sz
        end
        local tw, th = sz[1], sz[2]
        if w == nil then w, h = tw, th
        elseif h == nil then h = th * w / tw end
        local x0, y0 = x, y
        if SM.mode == CENTER then x0, y0 = x - w * 0.5, y - h * 0.5 end
        local x1, y1 = x0 + w, y0 + h
        meshIdx = meshIdx + 1
        local e = meshPool[meshIdx]
        if not e then e = {m = mesh()}; meshPool[meshIdx] = e end
        local m = e.m
        if e.img ~= img then m.texture = img; e.img = img end
        -- v23: odsuniecie od brzegu tekstury (w tekselach): 0 = pelne UV,
        -- 0.5 = standard, tryb 2 = zalezne od pomniejszenia (wybiera autotest)
        local ins = 0.5
        local mode = EDGE_INSET_MODE
        if mode == 0 then ins = 0
        elseif mode == 2 then
            local px = math.abs(x1 - x0) * (EDGE_SCALE_OVERRIDE or ((MATRIX_SCALE or 1) * EDGE_PX))
            if px > 0 then
                local r = tw / px
                if r > 1 then ins = math.min(math.ceil(r * 2) / 4, tw * 0.2, th * 0.2) end
            end
        end
        if e.tw ~= tw or e.th ~= th or e.fl ~= flipV or e.ins ~= ins then
            local u0, u1 = ins / tw, 1 - ins / tw
            local v0, v1 = ins / th, 1 - ins / th
            if flipV then v0, v1 = v1, v0 end
            m.texCoords = {vec2(u0, v0), vec2(u1, v0), vec2(u1, v1), vec2(u0, v0), vec2(u1, v1), vec2(u0, v1)}
            e.tw, e.th, e.fl, e.ins = tw, th, flipV, ins
        end
        if e.x0 ~= x0 or e.y0 ~= y0 or e.x1 ~= x1 or e.y1 ~= y1 then
            m.vertices = {vec2(x0, y0), vec2(x1, y0), vec2(x1, y1), vec2(x0, y0), vec2(x1, y1), vec2(x0, y1)}
            e.x0, e.y0, e.x1, e.y1 = x0, y0, x1, y1
        end
        local r, g, b, a = 255, 255, 255, 255
        if TVm.on then r, g, b, a = TVm.r, TVm.g, TVm.b, TVm.a end
        if e.r ~= r or e.g ~= g or e.b ~= b or e.a ~= a then
            local c = color(r, g, b, a)
            m.colors = {c, c, c, c, c, c}
            e.r, e.g, e.b, e.a = r, g, b, a
        end
        m:draw()
        return true
    end
    MESH_SPRITE = meshSprite
    -- Wszystkie obrazki trafiaja na ekran tedy (wariant rysowania).
    local function rawSprite(img, x, y, w, h, ...)
        local ev = EDGE_VARIANT
        if ev == 1 or x == nil or WARSTWA == 3 or WARSTWA == 4 then return engineSprite(img, x, y, w, h, ...) end
        local ok, res = pcall(meshSprite, img, x, y, w, h, ev == 3)
        if ok and res then MESH_STATS.ok = MESH_STATS.ok + 1; return end
        if not ok then MESH_STATS.err = tostring(res):gsub("^.-:%d+: ", ""):sub(1, 40) end
        return engineSprite(img, x, y, w, h, ...)
    end

    local function fWidth(o) return o.width end
    local function fPath(o) return o.path end
    local function fName(o) return o.name end
    local function isImage(src)
        if type(src) ~= "userdata" then return false end
        local ok, w = pcall(fWidth, src)
        return ok and type(w) == "number"
    end
    -- szybka pamiec: ten sam obiekt -> od razu wynik (bez pcall i napisow)
    local fast = setmetatable({}, {__mode = "k"})

    local getInfoSlow
    local function getInfo(src)
        local t = type(src)
        if t == "string" then
            local i = byName[src]
            if i ~= nil then return i end
            return getInfoSlow(src)
        end
        local i = fast[src]
        if i ~= nil then return i end
        i = getInfoSlow(src)
        if t == "userdata" or t == "table" then fast[src] = i end
        return i
    end
    getInfoSlow = function(src)
        PROF.slow = (PROF.slow or 0) + 1
        local img = isImage(src)
        local store, key = byObject, src
        if not img then
            store = byName
            if type(src) == "string" then
                key = src
            else
                local okP, p = pcall(fPath, src)
                if okP and p ~= nil and tostring(p) ~= "" then
                    key = "p:" .. tostring(p)
                else
                    local okN, nm = pcall(fName, src)
                    if okN and nm ~= nil and tostring(nm) ~= "" then
                        key = "n:" .. tostring(nm)
                    else
                        return false -- brak pewnego klucza: nie przepisujemy
                    end
                end
            end
        end
        local i = store[key]
        if i ~= nil then return i end
        i = false
        pcall(function()
            local im = img and src or image.read(src)
            if im and im.width and im.width > 0 then
                local str = tostring(im)
                local mips = not string.find(str, "hasMips = false", 1, true)
                local function pot(n) return n > 0 and math.floor(2 ^ math.floor(math.log(n, 2) + 0.5)) == n end
                i = {img = im, w = im.width, h = im.height, mips = mips, v = {},
                    npot = mips and not (pot(im.width) and pot(im.height))}
            end
        end)
        store[key] = i
        return i
    end
    SPRITE_BAKE_INFO = getInfo

    local function varState(i, var)
        local vs = i.v[var]
        if not vs then
            vs = {levels = {}, pending = {}, cur = nil}
            i.v[var] = vs
        end
        return vs
    end

    -- Kopia zrodla (src: obrazek albo poprzedni poziom z marginesem) do
    -- nowego bufora o tresci dw x dh i marginesie pad.
    local function copyInto(src, srcFullW, srcFullH, srcPad, srcW, srcH, dw, dh, pad, blendName, point, align)
        local rt
        local FW, FH = dw + 2 * pad, dh + 2 * pad
        local AW, AH = FW, FH
        if align or ALIGN_ALL_COPIES then AW, AH = ALIGN16(FW), ALIGN16(FH) end
        if point and pointFilter ~= nil then
            rawPushStyle()
            pcall(style.filter, pointFilter)
            rt = image(AW, AH)
            rawPopStyle()
        else
            rt = image(AW, AH)
        end
        rawSetContext(rt)
        rawBackground(0, 0, 0, 0)
        rawPushMatrix()
        if rawResetMatrix then rawResetMatrix() end
        if AW ~= FW or AH ~= FH then rawScale(AW / FW, AH / FH) end
        rawPushStyle()
        rawSpriteMode(CORNER)
        if rawNoTint then rawNoTint() end
        if blendName then setBlend(blendName) end
        local sx, sy = dw / srcW, dh / srcH
        engineSprite(src, pad - srcPad * sx, pad - srcPad * sy, srcFullW * sx, srcFullH * sy)
        rawPopStyle()
        rawPopMatrix()
        -- v25: w trybie B powrot do bufora klatki, nie na ekran
        if RENDER_B and RENDER_B.active and RENDER_B.buf then rawSetContext(RENDER_B.buf) else rawSetContext() end
        if EDGE_APPLY_SAMPLER then EDGE_APPLY_SAMPLER(rt) end
        return rt
    end
    COPY_INTO = copyInto

    local function evictOld()
        local list = {}
        for lev in pairs(live) do list[#list + 1] = lev end
        table.sort(list, function(x, y) return (x.used or 0) < (y.used or 0) end)
        for k = 1, math.floor(#list / 4) do
            local lev = list[k]
            if (lev.used or 0) >= frameNo - graveFrames then break end
            live[lev] = nil
            liveCount = liveCount - 1
            local vs = lev.i.v[lev.var]
            if vs and vs.levels[lev.L] == lev then vs.levels[lev.L] = nil end
            if vs and vs.cur == lev.L then vs.cur = nil end
            grave[#grave + 1] = {lev.rt, frameNo}
        end
        SPRITE_BAKE_STATS.live = liveCount
    end

    -- Kopia jednego poziomu L (L razy o polowe mniejsza). Kopie posrednie
    -- sa od razu porzucane - w pamieci zostaje tylko jedna.
    local function bake(i, varKey, L)
        local vs = varState(i, varKey)
        local point = varKey >= 100
        local var = varKey % 100
        local pad = (var == 1) and 0 or PAD
        local first = (var == 3) and "DISABLED" or nil
        local next = (var == 3) and "DISABLED" or ((var == 4) and "PREMULTIPLIED" or nil)
        local cur = copyInto(i.img, i.w, i.h, 0, i.w, i.h, i.w, i.h, pad, first, point, L == 0)
        local cw, ch = i.w, i.h
        for _ = 1, L do
            local nw, nh = math.max(1, math.floor(cw / 2)), math.max(1, math.floor(ch / 2))
            if nw == cw and nh == ch then break end
            cur = copyInto(cur, cw + 2 * pad, ch + 2 * pad, pad, cw, ch, nw, nh, pad, next, point)
            cw, ch = nw, nh
            sinceGC = sinceGC + 1
        end
        local lev = {rt = cur, w = cw, h = ch, pad = pad, premult = (var == 4),
            i = i, var = varKey, L = L, used = frameNo}
        vs.levels[L] = lev
        live[lev] = true
        liveCount = liveCount + 1
        SPRITE_BAKE_STATS.live = liveCount
        SPRITE_BAKE_STATS.baked = SPRITE_BAKE_STATS.baked + 1
        if liveCount > LIVE_MAX then evictOld() end
    end

    local function enqueue(i, var, L)
        local vs = varState(i, var)
        if vs.levels[L] or vs.pending[L] then return end
        vs.pending[L] = true
        queue[#queue + 1] = {i, var, L}
        SPRITE_BAKE_STATS.queued = SPRITE_BAKE_STATS.queued + 1
    end

    function spriteBakeQueueSize() return #queue end
    SPRITE_RAW = rawSprite
    SPRITE_ENGINE = engineSprite

    -- Wywolywane na poczatku klatki (bez clip i bez macierzy gry).
    -- limit = liczba zadan, budget = maks. czas w sekundach.
    function processSpriteBakeQueue(limit, budget)
        frameNo = frameNo + 1
        if #grave > 0 then
            local keep = {}
            for _, g in ipairs(grave) do
                if frameNo - g[2] < graveFrames then keep[#keep + 1] = g end
            end
            if #keep < #grave then sinceGC = sinceGC + (#grave - #keep) end
            grave = keep
        end
        if sinceGC >= 60 then
            sinceGC = 0
            collectgarbage("step", 2048)
        end
        local n = 0
        local t0 = os.clock()
        while #queue > 0 and n < (limit or 10) do
            local job = table.remove(queue, 1)
            local i, var, L = job[1], job[2], job[3]
            local ok = pcall(bake, i, var, L)
            if not ok then
                varState(i, var).levels[L] = false
                SPRITE_BAKE_STATS.failed = SPRITE_BAKE_STATS.failed + 1
            end
            varState(i, var).pending[L] = nil
            n = n + 1
            if budget and os.clock() - t0 > budget then break end
        end
    end

    -- Ekran ladowania: przygotuj kopie wszystkich obrazkow z listy.
    function spriteBakePreload(names)
        local count = 0
        for _, name in ipairs(names or {}) do
            local ok, key = pcall(function() return asset[name] end)
            if ok and key then
                local i = getInfo(key)
                if i and i.mips then
                    local L, m = 0, math.min(i.w, i.h)
                    while m >= 32 and L < 4 do m = m / 2; L = L + 1 end
                    enqueue(i, BAKE_VARIANT, L)
                    count = count + 1
                end
            end
        end
        return count
    end

    local function drawLevel(lev, x, y, fw, fh, ...)
        lev.used = frameNo
        local p = lev.pad
        local sx, sy = fw / lev.w, fh / lev.h
        local tw, th = fw + 2 * p * sx, fh + 2 * p * sy
        if SM.mode == CORNER then x, y = x - p * sx, y - p * sy end
        if lev.premult then
            rawPushStyle()
            setBlend("PREMULTIPLIED")
            rawSprite(lev.rt, x, y, tw, th, ...)
            return rawPopStyle()
        end
        return rawSprite(lev.rt, x, y, tw, th, ...)
    end

    sprite = function(src, x, y, w, h, ...)
        PROF.spr = PROF.spr + 1
        if src == nil or not SPRITE_BAKE_ENABLED or BAKE_VARIANT == 5 or x == nil
            or WARSTWA == 2 or WARSTWA == 4 then
            return rawSprite(src, x, y, w, h, ...)
        end
        if SM.mode ~= CENTER and SM.mode ~= CORNER then return rawSprite(src, x, y, w, h, ...) end
        local i = getInfo(src)
        if not i or not i.mips then return rawSprite(src, x, y, w, h, ...) end
        local sc = BAKE_SCALE_OVERRIDE or ((GAME_SCALE and GAME_SCALE > 0) and GAME_SCALE or 1)
        local fw = w or i.w
        local fh = h or (w and i.h * w / i.w) or i.h
        local dw, dh = math.abs(fw * sc), math.abs(fh * sc)
        -- kopia tylko gdy obrazek zmniejszony w obu kierunkach (rozciagniete
        -- prostokaty z px_white rysujemy wprost - bez smug na koncach)
        if dw >= i.w * 0.98 or dh >= i.h * 0.98 then
            -- oryginal ma zepsute mipmapy: na krawedziach karta graficzna
            -- siega po zepsuta mala wersje -> przerywane linie. Rysujemy z
            -- czystej kopii 1:1 (bez mipmap) z przezroczystym marginesem.
            local vs0 = varState(i, BAKE_VARIANT)
            local lev0 = vs0.levels[0]
            if lev0 then return drawLevel(lev0, x, y, fw, fh, ...) end
            if lev0 == nil then enqueue(i, BAKE_VARIANT, 0) end
            return rawSprite(src, x, y, w, h, ...)
        end
        local ratio = math.max(i.w / math.max(dw, 1), i.h / math.max(dh, 1))
        local lv = math.max(0, math.log(ratio, 2) - LEVEL_BIAS)
        local var = BAKE_VARIANT
        local vs = varState(i, var)
        local L = vs.cur
        -- histereza: pulsujace napisy nie przeskakuja miedzy poziomami
        if L == nil or lv < L - 0.3 or lv > L + 1.3 then
            L = math.floor(lv)
            vs.cur = L
        end
        local lev = vs.levels[L]
        if lev then return drawLevel(lev, x, y, fw, fh, ...) end
        if lev == nil then enqueue(i, var, L) end
        -- poziom jeszcze nie gotowy: najblizszy gotowy zamiast oryginalu
        for d = 1, 4 do
            local alt = vs.levels[L - d] or vs.levels[L + d]
            if alt then return drawLevel(alt, x, y, fw, fh, ...) end
        end
        return rawSprite(src, x, y, w, h, ...)
    end
end

-- BITMAP TEXT (Android): silnik Android rysuje text() zawsze czcionka
-- systemu (ignoruje font()) i dla kazdego napisu tworzy nowa bitmape.
-- Tu text()/textSize() rysuja litery VCR z obrazkow vcr_XXXX (kod znaku hex,
-- biale litery 96 px, dolaczone w paczce Android). Kolor = fill() przez tint().
BITMAP_TEXT_ENABLED = IS_MODERN_RUNTIME and true or false
if BITMAP_TEXT_ENABLED then
    local GLYPH_PX, GLYPH_ADV, GLYPH_H = 96, 56.25, 85
    local rawText, rawTextSize = text, textSize
    local rawFontSize, rawTextMode, rawTextAlign = fontSize, textMode, textAlign
    local rawFill, rawPushStyle, rawPopStyle, rawResetStyle = fill, pushStyle, popStyle, resetStyle
    local rawSprite, rawSpriteMode, rawTint = sprite, spriteMode, tint
    local rawSpriteRaw = SPRITE_RAW or sprite
    local engineSprite = SPRITE_ENGINE or sprite
    local rawPushMatrix, rawPopMatrix, rawResetMatrix = pushMatrix, popMatrix, resetMatrix
    RAW_TEXT, RAW_FONTSIZE, RAW_TEXTMODE = rawText, rawFontSize, rawTextMode
    -- styl silnika bez kopii stanu (szybciej); tryb sprite odtwarzany recznie
    local ePush, ePop = pushStyle, popStyle
    pcall(function() if type(style.push) == "function" and type(style.pop) == "function" then ePush, ePop = style.push, style.pop end end)
    STYLE_EPUSH, STYLE_EPOP = ePush, ePop
    local TS = {size = 17, mode = nil, align = nil, fill = {255, 255, 255, 255}, n = 4}
    local stack = {}
    local glyphCache = {}
    local FALLBACK = {
        [0x104]="A",[0x106]="C",[0x118]="E",[0x141]="L",[0x143]="N",[0x15A]="S",[0x179]="Z",[0x17B]="Z",
        [0x105]="a",[0x107]="c",[0x119]="e",[0x142]="l",[0x144]="n",[0x15B]="s",[0x17A]="z",[0x17C]="z",
        [0xD7]="x",[0xB7]=".",[0x201E]='"',[0x2013]="-",[0x2014]="-"
    }
    local function glyph(cp)
        local g = glyphCache[cp]
        if g ~= nil then return g or nil end
        local ok, key = pcall(function() return asset[string.format("vcr_%04x", cp)] end)
        g = ok and key or false
        if not g and FALLBACK[cp] then g = glyph(string.byte(FALLBACK[cp])) or false end
        glyphCache[cp] = g
        return g or nil
    end
    -- Litery z przezroczystym marginesem (obrazek 56x85 ma z prawej i z dolu
    -- smieci silnika -> kreski pod napisami). Robione na poczatku klatek.
    local GP = 2
    local padded = {}
    local padList, padPos = nil, 1
    GLYPH_PAD_STATS = {done = 0, total = 0}
    function processGlyphPadQueue(limit)
        if not padList then
            padList = {}
            for cp = 33, 126 do padList[#padList + 1] = cp end
            padList[#padList + 1] = 0xD3
            padList[#padList + 1] = 0xF3
            GLYPH_PAD_STATS.total = #padList
        end
        local n = 0
        while padPos <= #padList and n < (limit or 20) do
            local cp = padList[padPos]
            padPos = padPos + 1
            n = n + 1
            local g = glyph(cp)
            if g and padded[g] == nil then
                local ok, rt = pcall(function()
                    local im = image.read(g)
                    local gw, gh = im.width, im.height
                    local r = image(gw + 2 * GP, gh + 2 * GP)
                    setContext(r)
                    background(255, 255, 255, 0)
                    rawPushMatrix()
                    if rawResetMatrix then rawResetMatrix() end
                    rawPushStyle()
                    rawSpriteMode(CORNER)
                    rawTint(255, 255, 255, 255)
                    if BAKE_SET_BLEND then BAKE_SET_BLEND("DISABLED") end
                    engineSprite(g, GP, GP, gw, gh)
                    rawPopStyle()
                    rawPopMatrix()
                    setContext()
                    return {rt = r, gw = gw, gh = gh}
                end)
                padded[g] = ok and rt or false
                if ok then GLYPH_PAD_STATS.done = GLYPH_PAD_STATS.done + 1 end
            end
        end
    end
    -- rysuje litere (z kopii z marginesem, jesli gotowa)
    local function drawGlyph(fn, g, x, y, w, h)
        local p = padded[g]
        if p then
            local sx, sy = w / p.gw, h / p.gh
            return fn(p.rt, x - GP * sx, y - GP * sy, w + 2 * GP * sx, h + 2 * GP * sy)
        end
        return fn(g, x, y, w, h)
    end
    local function codepoints(line)
        local list = {}
        local ok = pcall(function()
            for _, c in utf8.codes(line) do list[#list + 1] = c end
        end)
        if not ok then
            list = {}
            for i = 1, #line do list[#list + 1] = string.byte(line, i) end
        end
        return list
    end
    local function layout(str)
        local lines, maxLen = {}, 0
        for line in (str .. "\n"):gmatch("(.-)\n") do
            local cps = codepoints(line)
            lines[#lines + 1] = cps
            if #cps > maxLen then maxLen = #cps end
        end
        return lines, maxLen
    end
    local function metrics()
        local s = (TS.size or 17) / GLYPH_PX
        return GLYPH_ADV * s, GLYPH_H * s
    end

    fontSize = function(...)
        if select("#", ...) == 0 then return TS.size end
        local v = ...
        TS.size = tonumber(v) or TS.size
        return rawFontSize(...)
    end
    textMode = function(...)
        if select("#", ...) == 0 then return TS.mode end
        TS.mode = ...
        return rawTextMode(...)
    end
    textAlign = function(...)
        if select("#", ...) == 0 then return TS.align end
        TS.align = ...
        if rawTextAlign then return rawTextAlign(...) end
    end
    -- v19: kolor wypelnienia/obrysu w stalych tabelach, stos stylu bez
    -- tworzenia tabel (sloty uzywane ponownie) - mniej sprzatania pamieci.
    local FILLT, STROKET = {255, 255, 255, 255}, {255, 255, 255, 255}
    local function defaults()
        TS.size, TS.mode, TS.align, TS.n = 17, nil, nil, 4
        FILLT[1], FILLT[2], FILLT[3], FILLT[4] = 255, 255, 255, 255
        STROKET[1], STROKET[2], STROKET[3], STROKET[4] = 255, 255, 255, 255
        TS.fill, TS.stroke = FILLT, STROKET
        TS.noFill, TS.sn, TS.strokeW = false, 4, 0
        TS.rectMode, TS.ellipseMode = CORNER, CENTER
    end
    defaults()
    STYLE_STROKET = STROKET
    local engFill = COLOR_RAW and COLOR_RAW.fill
    local cv = COLOR_CONV
    fill = function(...)
        local n = select("#", ...)
        if n == 0 then return rawFill() end
        FILLT[1], FILLT[2], FILLT[3], FILLT[4] = ...
        TS.n = n; TS.noFill = false
        if engFill and cv then return engFill(cv(...)) end
        return rawFill(...)
    end
    local depth = 0
    -- v20: jedna warstwa stylu - tryb sprite i zabarwienie zapamietywane tu,
    -- wprost silnik (style.push), bez drugiego opakowania pod spodem.
    local SMb, TVb = BAKE_SM, TINTV
    local sPush, sPop = rawPushStyle, rawPopStyle
    if SMb then sPush, sPop = ePush, ePop end
    pushStyle = function(...)
        depth = depth + 1
        local c = stack[depth]
        if not c then c = {}; stack[depth] = c end
        c.size, c.mode, c.align, c.n, c.noFill = TS.size, TS.mode, TS.align, TS.n, TS.noFill
        c.sn, c.strokeW, c.rectMode, c.ellipseMode = TS.sn, TS.strokeW, TS.rectMode, TS.ellipseMode
        c.f1, c.f2, c.f3, c.f4 = FILLT[1], FILLT[2], FILLT[3], FILLT[4]
        c.s1, c.s2, c.s3, c.s4 = STROKET[1], STROKET[2], STROKET[3], STROKET[4]
        if SMb then c.sm = SMb.mode end
        c.ton, c.tr, c.tg, c.tb, c.ta = TVb.on, TVb.r, TVb.g, TVb.b, TVb.a
        return sPush(...)
    end
    popStyle = function(...)
        local c = stack[depth]
        if depth > 0 and c then
            TS.size, TS.mode, TS.align, TS.n, TS.noFill = c.size, c.mode, c.align, c.n, c.noFill
            TS.sn, TS.strokeW, TS.rectMode, TS.ellipseMode = c.sn, c.strokeW, c.rectMode, c.ellipseMode
            FILLT[1], FILLT[2], FILLT[3], FILLT[4] = c.f1, c.f2, c.f3, c.f4
            STROKET[1], STROKET[2], STROKET[3], STROKET[4] = c.s1, c.s2, c.s3, c.s4
            if SMb then SMb.mode = c.sm or CENTER end
            TVb.on, TVb.r, TVb.g, TVb.b, TVb.a = c.ton, c.tr, c.tg, c.tb, c.ta
            depth = depth - 1
        end
        return sPop(...)
    end
    resetStyle = function(...)
        defaults()
        if rawResetStyle then return rawResetStyle(...) end
    end
    BITMAP_STYLE = TS
    textSize = function(str)
        if str == nil then return 0, 0 end
        local lines, maxLen = layout(tostring(str))
        local cw, ch = metrics()
        return maxLen * cw, #lines * ch
    end

    -- GOTOWE NAPISY: napis, ktory jest na ekranie bez zmian przez kilkanascie
    -- klatek (nazwy, przyciski), skladany raz do jednego bufora w potrzebnym
    -- rozmiarze. Zmieniajace sie liczby rysowane literka po literce.
    local strCache, strCount, strQueue = {}, 0, {}
    local STR_MAX = 300
    local STR_STABLE = 15
    local strFrame, strDirty = 0, false
    TEXT_CACHE_STATS = {count = 0, live = 0}
    local function halveRT(src, W, H)
        local nw, nh = math.max(1, math.floor(W / 2)), math.max(1, math.floor(H / 2))
        local rt = image(nw, nh)
        setContext(rt)
        background(255, 255, 255, 0)
        rawPushMatrix()
        if rawResetMatrix then rawResetMatrix() end
        rawPushStyle()
        rawSpriteMode(CORNER)
        rawTint(255, 255, 255, 255)
        if BAKE_SET_BLEND then BAKE_SET_BLEND("DISABLED") end
        engineSprite(src, 0, 0, nw, nh)
        rawPopStyle()
        rawPopMatrix()
        setContext()
        return rt, nw, nh
    end
    local function composeString(e)
        local lines, maxLen, align = e.lines, e.maxLen, e.align
        local adv, gh = GLYPH_ADV, GLYPH_H
        local W = math.max(1, math.ceil(maxLen * adv)) + 8
        local H = math.max(1, math.ceil(#lines * gh)) + 8
        local rt = image(W, H)
        setContext(rt)
        background(255, 255, 255, 0)
        rawPushMatrix()
        if rawResetMatrix then rawResetMatrix() end
        rawPushStyle()
        rawSpriteMode(CORNER)
        rawTint(255, 255, 255, 255)
        for li, cps in ipairs(lines) do
            local lw = #cps * adv
            local lx = 4
            if align == CENTER then lx = 4 + (maxLen * adv - lw) * 0.5
            elseif RIGHT ~= nil and align == RIGHT then lx = 4 + maxLen * adv - lw end
            local ly = 4 + (#lines - li) * gh
            for _, cp in ipairs(cps) do
                if cp ~= 32 then
                    local g = glyph(cp) or glyph(63)
                    if g then drawGlyph(engineSprite, g, lx, ly, adv, gh) end
                end
                lx = lx + adv
            end
        end
        rawPopStyle()
        rawPopMatrix()
        setContext()
        -- zmniejszenie do potrzebnego rozmiaru (kopie posrednie porzucane)
        local f = 1
        for _ = 1, (e.wantL or 0) do
            if W < 16 or H < 16 then break end
            rt, W, H = halveRT(rt, W, H)
            f = f * 2
        end
        return rt, f
    end
    local function dropOld()
        local list = {}
        for k, e in pairs(strCache) do list[#list + 1] = {k, e.last or 0} end
        table.sort(list, function(a, b) return a[2] < b[2] end)
        for j = 1, math.max(1, math.floor(#list / 3)) do
            local e = strCache[list[j][1]]
            if e and e.rt then TEXT_CACHE_STATS.live = TEXT_CACHE_STATS.live - 1 end
            strCache[list[j][1]] = nil
            strCount = strCount - 1
        end
        strDirty = true
    end
    function processTextBakeQueue(limit)
        strFrame = strFrame + 1
        local n = 0
        while #strQueue > 0 and n < (limit or 6) do
            local key = table.remove(strQueue, 1)
            local e = strCache[key]
            if e and not e.rt and not e.failed then
                local ok, rt, f = pcall(composeString, e)
                if ok and rt then
                    e.rt, e.f = rt, f
                    e.rtW, e.rtH = rt.width, rt.height
                    e.lines = nil
                    TEXT_CACHE_STATS.count = TEXT_CACHE_STATS.count + 1
                    TEXT_CACHE_STATS.live = TEXT_CACHE_STATS.live + 1
                else
                    e.failed = true
                end
            end
            n = n + 1
        end
        if strDirty then
            strDirty = false
            collectgarbage("step", 2048)
        end
    end

    -- CZCIONKA SILNIKA: modul atlas z wbudowana czcionka FSEX302 (plik VCR).
    ENGINE_TEXT = false
    local atlasOk = nil
    function applyEngineText()
        if atlasOk == false then return false end
        local ok = pcall(function()
            if type(style.textRenderer) ~= "function" or style.atlas == nil then error("brak") end
            style.textRenderer(style.atlas)
            if ENGINE_FONT then ENGINE_FONT("FSEX302") end
        end)
        if atlasOk == nil then atlasOk = ok end
        ENGINE_TEXT = ok
        return ok
    end
    local wrappedReset = resetStyle
    resetStyle = function(...)
        local r = wrappedReset(...)
        if ENGINE_TEXT then applyEngineText() end
        return r
    end
    -- v20: silnik Androida obrysowuje napisy biezacym strokeWidth (na iPadzie
    -- napisy bez obrysu) - na czas napisu obrys wylaczany.
    local SW0 = nil
    pcall(function() if type(style.strokeWidth) == "function" then SW0 = style.strokeWidth end end)
    local bitmapTextSize = textSize
    textSize = function(str, ...)
        if ENGINE_TEXT then
            if str == nil then return 0, 0 end
            if type(str) == "string" and str:find("[<>]") then
                str = str:gsub("[<>]", {[">"] = "[", ["<"] = "]"})
            end
            return rawTextSize(str, ...)
        end
        return bitmapTextSize(str)
    end
    text = function(str, x, y, ...)
        if ENGINE_TEXT then
            if str == nil then return end
            PROF.txt = PROF.txt + 1
            -- silnik traktuje "<" jak znacznik i gubi caly napis
            if type(str) == "string" and str:find("[<>]") then
                str = str:gsub("[<>]", {[">"] = "[", ["<"] = "]"})
            end
            local sw = TS.strokeW
            if SW0 and sw and sw > 0 then
                SW0(0)
                rawText(str, x, y, ...)
                SW0(sw)
                return
            end
            return rawText(str, x, y, ...)
        end
        if str == nil then return end
        str = tostring(str)
        if str == "" then return end
        x, y = x or 0, y or 0
        local t0 = os.clock()
        PROF.txt = PROF.txt + 1
        local multi = string.find(str, "\n", 1, true) ~= nil
        local align = multi and TS.align or nil
        local key = multi and (str .. "\1" .. tostring(align)) or str
        local e = strCache[key]
        local cw, ch = metrics()
        if e and e.rt then
            e.last = strFrame
            local boxW, boxH = e.maxLen * cw, e.nLines * ch
            local left, bottom
            if TS.mode == CENTER then left, bottom = x - boxW * 0.5, y - boxH * 0.5
            else left, bottom = x, y end
            local s = (TS.size or 17) / GLYPH_PX
            local f = e.f or 1
            local prevMode = rawSpriteMode()
            ePush()
            rawSpriteMode(CORNER)
            rawTint(table.unpack(TS.fill, 1, TS.n))
            rawSpriteRaw(e.rt, left - 4 * s, bottom - 4 * s, e.rtW * f * s, e.rtH * f * s)
            ePop()
            rawSpriteMode(prevMode)
            PROF.txtT = PROF.txtT + (os.clock() - t0)
            return
        end
        local lines, maxLen = layout(str)
        local boxW, boxH = maxLen * cw, #lines * ch
        local left, top
        if TS.mode == CENTER then
            left, top = x - boxW * 0.5, y + boxH * 0.5
        else
            left, top = x, y + boxH
        end
        if not e then
            if strCount >= STR_MAX then dropOld() end
            e = {seen = 0, last = strFrame}
            strCache[key] = e
            strCount = strCount + 1
        end
        if e.last ~= strFrame then
            e.seen = (e.last == strFrame - 1) and (e.seen + 1) or 1
            e.last = strFrame
        end
        if e.seen >= STR_STABLE and not e.queued and not e.failed then
            e.queued = true
            e.lines, e.maxLen, e.align, e.nLines = lines, maxLen, align, #lines
            local sc = (GAME_SCALE and GAME_SCALE > 0) and GAME_SCALE or 1
            if BAKE_SCALE_OVERRIDE then sc = BAKE_SCALE_OVERRIDE end
            local ratio = 1 / math.max(0.001, ((TS.size or 17) / GLYPH_PX) * sc)
            e.wantL = math.max(0, math.floor(math.log(ratio, 2)) - 1)
            strQueue[#strQueue + 1] = key
        end
        local prevMode = rawSpriteMode()
        ePush()
        rawSpriteMode(CORNER)
        rawTint(table.unpack(TS.fill, 1, TS.n))
        for i, cps in ipairs(lines) do
            local lx = left
            local lw = #cps * cw
            if TS.align == CENTER then lx = left + (boxW - lw) * 0.5
            elseif RIGHT ~= nil and TS.align == RIGHT then lx = left + boxW - lw end
            local ly = top - i * ch
            for _, cp in ipairs(cps) do
                if cp ~= 32 then
                    local g = glyph(cp) or glyph(63)
                    if g then rawSprite(g, lx, ly, cw, ch) end
                end
                lx = lx + cw
            end
        end
        ePop()
        rawSpriteMode(prevMode)
        PROF.txtT = PROF.txtT + (os.clock() - t0)
    end
end

-- ANDROID GAMMA: silnik Android domyslnie liczy kolory w przestrzeni LINEAR
-- (kolory jasnieja, polprzezroczyste i ciemne elementy blakna). iPad liczy w GAMMA.
function forceGammaColorspace()
    if not IS_MODERN_RUNTIME or GAMMA == nil then return end
    local targets = {style, rawget(_G, "graphics"), rawget(_G, "render"),
        rawget(_G, "renderer"), rawget(_G, "viewer"), rawget(_G, "scene"),
        rawget(_G, "context"), rawget(_G, "device")}
    local names = {"style", "graphics", "render", "renderer", "viewer", "scene", "context", "device"}
    local found = nil
    for i = 1, #names do
        local t = targets[i]
        if t ~= nil then
            pcall(function()
                local f = t.colorspace
                if type(f) == "function" then f(GAMMA); found = found or names[i] end
            end)
        end
    end
    pcall(function() if type(colorspace) == "function" then colorspace(GAMMA); found = found or "global" end end)
    GAMMA_TARGET = found or "none"
end

-- ANDROID DIAG: plansza testowa po starcie (tylko Android).
-- Wiersze = sposoby kopiowania obrazkow (BAKE_VARIANT). Dotkniecie wiersza
-- wybiera sposob i uruchamia gre. Kazde pole ma tlo czarno-biale z paskami,
-- zeby bylo widac obwodki i przezroczystosc.
local function diagCols()
    local A = function(n) local ok, k = pcall(function() return asset[n] end) return ok and k or nil end
    return {
        {"NAPIS <OK>", function(x, y, w, h) fill(200, 28, 38); fontSize(24); textMode(CENTER); text("WAVE", x + w * .25, y + h * .15); fill(0); fontSize(14); text("> EN <", x + w * .25, y - h * .2) end},
        {"LOGO", function(x, y, w, h) spriteMode(CENTER); sprite(A("logo_gry_uk"), x, y, w * .9, w * .3) end},
        {"IZZY", function(x, y, w, h) spriteMode(CORNER); sprite(A("izzy_talk_01"), x - h * .45, y - h * .45, h * .9, h * .9) end},
        {"ANGELA ODBITA", function(x, y, w, h) spriteMode(CENTER); pushMatrix(); translate(x, y); scale(-1, 1); sprite(A("anga_walk_01"), 0, 0, h * .9, h * .9); popMatrix() end},
        {"KARTA PRZECHYL.", function(x, y, w, h) spriteMode(CENTER); pushMatrix(); translate(x, y); rotate(7 + math.sin((ElapsedTime or 0) * 1.3) * 4); sprite(A("chudy_pc_card"), 0, 0, h * .8, h * .8); popMatrix() end},
        {"CZERWONY", function(x, y, w, h) rectMode(CENTER); noStroke(); fill(200, 28, 38); rect(x, y, w * .7, h * .6); fill(255); fontSize(12); textMode(CENTER); text("FREE FIGHT", x, y) end},
    }
end

local diagColsList = nil
local diagRowsY = {}

-- TEST CZCIONKI Z PLIKU: proby wlaczenia w silniku czcionki VCR z pliku
-- vcrfont.ttf (zamiast rysowania liter z obrazkow).
local fontTests = nil
local function fontAsset()
    local cands = {}
    pcall(function() cands[#cands + 1] = asset.vcrfont end)
    pcall(function() cands[#cands + 1] = asset["vcrfont.ttf"] end)
    for _, c in ipairs(cands) do if c ~= nil then return c end end
    return nil
end
local function shortErr(e)
    e = tostring(e or "")
    e = e:gsub("^.-:%d+: ", "")
    return e:sub(1, 34)
end
local function buildFontTests()
    local fa = fontAsset()
    local function renderer(v)
        return function()
            if type(style.textRenderer) ~= "function" then error("brak textRenderer") end
            style.textRenderer(v)
        end
    end
    local function setFont(v)
        return function()
            if v == nil then error("brak pliku ttf") end
            local ok = pcall(style.font, v)
            if not ok and ENGINE_FONT then ENGINE_FONT(v) end
        end
    end
    local function atlas()
        return function()
            if type(style.textRenderer) ~= "function" then error("brak textRenderer") end
            local v = style.atlas
            if v == nil then error("brak style.atlas") end
            style.textRenderer(v)
        end
    end
    local function setName(nm)
        return function()
            local ok = pcall(style.font, nm)
            if not ok and ENGINE_FONT then ENGINE_FONT(nm) end
        end
    end
    return {
        {"A SYSTEM", {}},
        {"B ATLAS", {atlas()}},
        {"C ATLAS+FSEX302", {atlas(), setName("FSEX302")}},
        {"D ATLAS+VCROSDMono", {atlas(), setName("VCROSDMono")}},
        {"E ATLAS+PLIK", {atlas(), setFont(fa)}},
    }
end
local function drawFontTests(y0, h)
    fontTests = fontTests or buildFontTests()
    local n = #fontTests
    local cw = WIDTH / n
    for k, t in ipairs(fontTests) do
        local cx = (k - .5) * cw
        local msg = "ok"
        local ePush, ePop = STYLE_EPUSH or pushStyle, STYLE_EPOP or popStyle
        ePush()
        for _, step in ipairs(t[2]) do
            local ok, err = pcall(step)
            if not ok then msg = shortErr(err) end
        end
        if RAW_TEXT then
            pcall(function()
                if RAW_FONTSIZE then RAW_FONTSIZE(26) end
                if RAW_TEXTMODE then RAW_TEXTMODE(CENTER) end
                fill(255, 255, 0)
                RAW_TEXT("WAVE 123 Abc", cx, y0 + h * .55)
            end)
        end
        ePop()
        pushStyle()
        fill(255); fontSize(11); textMode(CENTER)
        text(t[1], cx, y0 + h * .9)
        fill(255, 150, 150)
        text(msg, cx, y0 + h * .15)
        popStyle()
    end
end

function drawAndroidDiag()
    background(60, 60, 60)
    diagColsList = diagColsList or diagCols()
    BAKE_SCALE_OVERRIDE = 1
    local cols, rows = #diagColsList, #EDGE_VARIANT_NAMES
    local top, left, bottom = 62, 110, 70
    local cw, ch = (WIDTH - left) / cols, (HEIGHT - top - bottom) / rows
    local saved = EDGE_VARIANT
    for r = 1, rows do
        local y0 = HEIGHT - top - r * ch
        diagRowsY[r] = {y0, y0 + ch}
        EDGE_VARIANT = r
        pushStyle()
        fill(r == saved and 255 or 200, 255, r == saved and 0 or 200); fontSize(12); textMode(CENTER)
        text(EDGE_VARIANT_NAMES[r] or tostring(r), left * .5, y0 + ch * .5)
        popStyle()
        for c, smp in ipairs(diagColsList) do
            local x0 = left + (c - 1) * cw
            local cx, cy = x0 + cw * .5, y0 + ch * .5
            pushStyle()
            rectMode(CORNER); noStroke()
            fill(0); rect(x0 + 1, y0 + 1, cw * .5 - 1, ch - 2)
            fill(255); rect(x0 + cw * .5, y0 + 1, cw * .5 - 1, ch - 2)
            popStyle()
            pushStyle()
            local mv = math.sin((ElapsedTime or 0) * 0.7 + c) * cw * 0.12
            pcall(smp[2], cx + mv, cy, cw, ch - 4)
            popStyle()
        end
    end
    EDGE_VARIANT = saved
    BAKE_SCALE_OVERRIDE = nil
    pcall(drawFontTests, 0, bottom)
    pushStyle()
    fill(255, 255, 0); fontSize(16); textMode(CENTER)
    text("TEST v19 - DOTKNIJ WIERSZA (bez linii, obraz nieodwrocony)", WIDTH * .5, HEIGHT - 14)
    local st = SPRITE_BAKE_STATS or {}
    fontSize(12)
    local tr = (type(style) == "table") and type(style.textRenderer) or "?"
    text("KOPIE=" .. tostring(st.live) .. " err=" .. tostring(st.failed)
        .. " napisy=" .. tostring(TEXT_CACHE_STATS and TEXT_CACHE_STATS.live or 0)
        .. " litery=" .. tostring(GLYPH_PAD_STATS and GLYPH_PAD_STATS.done) .. "/" .. tostring(GLYPH_PAD_STATS and GLYPH_PAD_STATS.total)
        .. " tla=" .. tostring(CARD_BG_STATS and CARD_BG_STATS.made) .. "/" .. tostring(CARD_BG_STATS and CARD_BG_STATS.failed)
        .. " SIATKA ok=" .. tostring(MESH_STATS.ok) .. " blad=" .. tostring(MESH_STATS.err or "-"), WIDTH * .5, HEIGHT - 32)
    for c, smp in ipairs(diagColsList) do
        text(smp[1], left + (c - .5) * cw, HEIGHT - 50)
    end
    popStyle()
end

-- Licznik klatek + licznik czasu (Android, na czas testow).
-- RYS = ms rysowania klatki w Lua, NAP = ms w napisach, OBR/NAP/KSZ = liczba
-- wywolan na klatke, MB = pamiec Lua.
local fpsAcc, fpsFrames, fpsShown = 0, 0, 0
local profAcc = {draw = 0, spr = 0, txt = 0, shp = 0, txtT = 0, upd = 0, hero = 0, slow = 0, miss = 0}
local profShown = ""
function profAddFrame(drawT)
    profAcc.draw = profAcc.draw + drawT
    profAcc.spr = profAcc.spr + PROF.spr
    profAcc.txt = profAcc.txt + PROF.txt
    profAcc.shp = profAcc.shp + PROF.shp
    profAcc.txtT = profAcc.txtT + PROF.txtT
    profAcc.upd = (profAcc.upd or 0) + (PROF.upd or 0)
    profAcc.hero = (profAcc.hero or 0) + (PROF.hero or 0)
    profAcc.slow = (profAcc.slow or 0) + (PROF.slow or 0)
    profAcc.miss = (profAcc.miss or 0) + (ASSET_STATS and ASSET_STATS.miss or 0)
    PROF.spr, PROF.txt, PROF.shp, PROF.txtT = 0, 0, 0, 0
end
-- GORACE FUNKCJE: co 400 instrukcji Lua sprawdzamy, ktora funkcja pracuje,
-- i doliczamy jej czas od poprzedniego sprawdzenia. Co 2 s: 5 najciezszych.
local hotAcc, hotNames, hotLast, hotOn = {}, {}, 0, false
local hotShown, hotShown2, hotTimer = "", "", 0
-- v22: osobno funkcje z czesci LOGIKI walki (miedzy PROF_T0 a koncem logiki)
local hotLogAcc, hotShown3 = {}, ""
local dbg = rawget(_G, "debug")
local function hotHook()
    local now = os.clock()
    local info = dbg.getinfo(2, "S")
    local k = "?"
    if info then
        local src = tostring(info.short_src or "?"):gsub("^%[string \"", ""):gsub("\"%]$", "")
        k = src:sub(-16) .. ":" .. tostring(info.linedefined or 0)
        if hotNames[k] == nil then
            local ni = dbg.getinfo(2, "n")
            hotNames[k] = (ni and ni.name) or false
        end
    end
    hotAcc[k] = (hotAcc[k] or 0) + (now - hotLast)
    if PROF_T0 then hotLogAcc[k] = (hotLogAcc[k] or 0) + (now - hotLast) end
    hotLast = now
end
function hotStart()
    if not dbg or type(dbg.sethook) ~= "function" then return end
    hotLast = os.clock()
    hotOn = pcall(dbg.sethook, hotHook, "", 400)
end
function hotStop()
    if not hotOn then return end
    pcall(dbg.sethook)
    local now = os.clock()
    hotAcc["(silnik po klatce)"] = (hotAcc["(silnik po klatce)"] or 0) + (now - hotLast)
    hotOn = false
end
local function hotUpdate(dt)
    hotTimer = hotTimer + dt
    if hotTimer < 2 then return end
    hotTimer = 0
    local list, total = {}, 0
    for k, v in pairs(hotAcc) do list[#list + 1] = {k, v}; total = total + v end
    table.sort(list, function(a, b) return a[2] > b[2] end)
    local parts, parts2 = {}, {}
    for j = 1, math.min(8, #list) do
        local k = list[j][1]
        local nm = hotNames[k]
        local tgt = (j <= 4) and parts or parts2
        tgt[#tgt + 1] = (nm and (nm .. " ") or "") .. k .. " " .. math.floor(list[j][2] / math.max(total, 1e-9) * 100 + .5) .. "%"
    end
    hotShown = table.concat(parts, " | ")
    hotShown2 = table.concat(parts2, " | ")
    hotAcc = {}
    local ll, lt = {}, 0
    for k, v in pairs(hotLogAcc) do ll[#ll + 1] = {k, v}; lt = lt + v end
    table.sort(ll, function(a, b) return a[2] > b[2] end)
    local p3 = {}
    for j = 1, math.min(6, #ll) do
        local k = ll[j][1]
        local nm = hotNames[k]
        p3[#p3 + 1] = (nm and (nm .. " ") or "") .. k .. " " .. math.floor(ll[j][2] / math.max(lt, 1e-9) * 100 + .5) .. "%"
    end
    hotShown3 = (#p3 > 0) and ("LOGIKA: " .. table.concat(p3, " | ")) or ""
    hotLogAcc = {}
end

local function drawFpsCounter()
    local dt = DeltaTime or 0
    fpsAcc = fpsAcc + dt
    fpsFrames = fpsFrames + 1
    if fpsAcc >= 0.5 then
        local f = fpsFrames
        fpsShown = math.floor(f / fpsAcc + 0.5)
        local function ms(v) return math.floor((v or 0) / f * 1000 + .5) end
        local function per(v) return math.floor((v or 0) / f + .5) end
        local CF, BS = CARD_FACE_STATS or {}, BLOOD_STATS or {}
        profShown = string.format("RYS %d LOG %d NAP %d ms | OBR %d NAP %d KSZ %d | KAR %d/%d %s%s | HUD %d | KREW %d %dx%d | KOP %s | MB %d%s",
            ms(profAcc.draw), ms(profAcc.upd), ms(profAcc.txtT),
            per(profAcc.spr), per(profAcc.txt), per(profAcc.shp),
            CF.live or 0, CF.made or 0, tostring(CF.test), (CF.failed or 0) > 0 and (" E" .. tostring(CF.failed)) or "",
            HUD_CACHE_STATS and HUD_CACHE_STATS.live or 0,
            BS.n or 0, BS.w or 0, BS.h or 0,
            tostring(SPRITE_BAKE_STATS and SPRITE_BAKE_STATS.live or 0),
            math.floor(collectgarbage("count") / 1024), ENGINE_TEXT and " ATLAS" or " LITERY")
            .. " | PIKS " .. tostring(BS.api or "-")
        profAcc.draw, profAcc.spr, profAcc.txt, profAcc.shp, profAcc.txtT = 0, 0, 0, 0, 0
        profAcc.upd, profAcc.hero, profAcc.slow, profAcc.miss = 0, 0, 0, 0
        fpsAcc, fpsFrames = 0, 0
    end
    pushStyle()
    resetMatrix()
    textMode(CORNER)
    pcall(hotUpdate, dt)
    if COUNTER_HIDDEN then
        fill(0, 0, 0, 170); noStroke(); rectMode(CORNER); rect(0, HEIGHT - 20, 175, 20)
        fill(255, 255, 0); fontSize(14)
        text(string.format("FPS %2d WARSTWA %d", fpsShown, WARSTWA or 1), 4, HEIGHT - 18)
        popStyle()
        return
    end
    -- v24: linie na polprzezroczystym pasku, dlugie linie lamane
    local rows = {}
    local function add(str, r, g, b, size)
        str = tostring(str or "")
        if str == "" then return end
        fontSize(size)
        local cw = textSize("MMMMMMMMMM") / 10
        if not cw or cw <= 0 then cw = size * 0.6 end
        local maxC = math.max(20, math.floor((WIDTH - 10) / cw))
        local parts, line = {}, ""
        for piece0 in (str .. " | "):gmatch("(.-) | ") do
            local piece = piece0
            while #piece > maxC do
                if line ~= "" then parts[#parts + 1] = line; line = "" end
                parts[#parts + 1] = piece:sub(1, maxC); piece = piece:sub(maxC + 1)
            end
            local cand = (line == "") and piece or (line .. " | " .. piece)
            if #cand > maxC then parts[#parts + 1] = line; line = piece else line = cand end
        end
        if line ~= "" then parts[#parts + 1] = line end
        for _, l in ipairs(parts) do rows[#rows + 1] = {l, r, g, b, size} end
    end
    add(string.format("FPS %2d WARSTWA %d  ", fpsShown, WARSTWA or 1) .. profShown, 255, 255, 0, 14)
    add("WARSTWA " .. tostring(WARSTWA or 1) .. ": " .. tostring(WARSTWA_NAMES[WARSTWA or 1] or "?")
        .. "  (dotknij WARSTWA, aby zmienic)", 255, 140, 0, 14)
    add(hotShown, 0, 255, 255, 11)
    add(hotShown2, 0, 255, 255, 11)
    add(hotShown3, 255, 150, 255, 11)
    if IS_MODERN_RUNTIME and gameState ~= "battle" then
        add("RAMKI: autotest wylaczony, sampler bez zmian | wstawka " .. tostring(EDGE_INSET_MODE) .. " | globalne " .. tostring(GLOBAL_INDEX_FIX), 255, 255, 120, 11)
    end
    local y = HEIGHT
    local hts = {}
    for i, rw in ipairs(rows) do hts[i] = (rw[5] >= 14) and 18 or 14; y = y - hts[i] end
    noStroke(); rectMode(CORNER); fill(0, 0, 0, 170)
    rect(0, y - 2, WIDTH, HEIGHT - y + 2)
    y = HEIGHT
    for i, rw in ipairs(rows) do
        y = y - hts[i]
        fill(rw[2], rw[3], rw[4]); fontSize(rw[5])
        text(rw[1], 4, y)
    end
    popStyle()
end

-- AUTOTEST RAMEK (Android, v23): w niewidocznych obrazkach rysujemy znana
-- ramke (kopia plamy krwi jak w v21 + kopia syntetyczna) ta sama funkcja co
-- w grze i liczymy piksele poza obrazkiem. Zmieniamy po jednej rzeczy:
-- pelne UV / pol teksela, mipmapy wylaczone, clamp, odsuniecie zalezne od
-- pomniejszenia. Skale 1:1, pomniejszenie, powiekszenie - kazda wyrownana do
-- pikseli i z przesunieciem ulamkowym, obrot osobno. Gra zmienia sposob
-- rysowania TYLKO gdy baza pokazala ramke, a wariant jest czysty wszedzie.
EDGE_TEST = {status = "czeka", lines = {}}
local function edgeLine(t) EDGE_TEST.lines[#EDGE_TEST.lines + 1] = t end
local function edgeTry(f, ...) local ok, a, b, c, d = pcall(f, ...); if ok then return a, b, c, d end return nil end

-- proba ustawienia samplera obrazka (API zalezne od wersji silnika)
local function samplerSet(img, field, value)
    local before = edgeTry(function() return tostring(img.sampler and img.sampler[field]) end)
    local okA = pcall(function()
        local smp = img.sampler
        smp[field] = value
        img.sampler = smp
    end)
    local after = edgeTry(function() return tostring(img.sampler and img.sampler[field]) end)
    if okA and after ~= nil and after ~= before then return "a" end
    local okB = pcall(function()
        local t = {}
        t[field] = value
        img.sampler = t
    end)
    after = edgeTry(function() return tostring(img.sampler and img.sampler[field]) end)
    if okB and after ~= nil and after ~= before then return "b" end
    return nil
end
local function enumVal(tbl, names)
    for _, n in ipairs(names) do
        local v = edgeTry(function() return tbl[n] end)
        if v ~= nil then return v, n end
    end
    return nil
end

function startEdgeAutotest()
    if not IS_MODERN_RUNTIME or EDGE_TEST.co then return end
    EDGE_TEST.co = coroutine.create(function()
        local Y = coroutine.yield
        -- 1. co silnik udostepnia
        local api = {}
        local smpT = edgeTry(function() return image.sampler end)
        api[#api + 1] = "image.sampler=" .. type(smpT)
        local probeImg = image(8, 8)
        api[#api + 1] = "img.sampler=" .. tostring(edgeTry(function() return tostring(probeImg.sampler) end))
        local mipNone, mipName, clampV, clampName
        local spaces = {}
        for _, n in ipairs({"filter", "wrap", "mip", "address"}) do
            local t = edgeTry(function() return image[n] end)
            if t ~= nil then spaces[n] = t; api[#api + 1] = "image." .. n end
        end
        if type(smpT) == "table" or type(smpT) == "userdata" then spaces.sampler = smpT end
        for _, sp in pairs(spaces) do
            if not mipNone then mipNone, mipName = enumVal(sp, {"none", "off", "disabled", "noMip", "noMipmap", "NONE"}) end
            if not clampV then clampV, clampName = enumVal(sp, {"clamp", "clampToEdge", "clamp_to_edge", "edge", "clampEdge", "CLAMP"}) end
        end
        -- v24: co faktycznie jest w silniku (nazwy pol i wartosci)
        local function keysOf(t)
            local out = {}
            pcall(function() for k in pairs(t) do out[#out + 1] = tostring(k) end end)
            if #out == 0 then
                pcall(function()
                    local mt = getmetatable(t)
                    local ix = mt and mt.__index
                    if type(ix) == "table" then for k in pairs(ix) do out[#out + 1] = tostring(k) end end
                end)
            end
            table.sort(out)
            return (#out > 0) and table.concat(out, ",") or "?"
        end
        for n, t in pairs(spaces) do edgeLine("image." .. n .. ": " .. keysOf(t)) end
        local smp0 = edgeTry(function() return probeImg.sampler end)
        if smp0 ~= nil then
            edgeLine("sampler pola: " .. keysOf(smp0))
            local got = {}
            for _, f in ipairs({"mip", "min", "mag", "u", "v", "w", "filter", "wrap", "minFilter", "magFilter",
                "mipFilter", "mipmap", "mipmaps", "addressU", "addressV", "anisotropy", "maxAnisotropy", "lod"}) do
                local v = edgeTry(function() return smp0[f] end)
                if v ~= nil then got[#got + 1] = f .. "=" .. tostring(v) end
            end
            edgeLine("sampler wartosci: " .. ((#got > 0) and table.concat(got, " ") or "brak"))
        end
        if not mipNone then mipNone, mipName = "none", "'none'" end
        if not clampV then clampV, clampName = "clamp", "'clamp'" end
        local mipHow = samplerSet(probeImg, "mip", mipNone)
        local clampHow = samplerSet(probeImg, "u", clampV)
        if clampHow then samplerSet(probeImg, "v", clampV) end
        api[#api + 1] = "mip:" .. tostring(mipName) .. (mipHow and ("=" .. mipHow) or "=NIE")
        api[#api + 1] = "clamp:" .. tostring(clampName) .. (clampHow and ("=" .. clampHow) or "=NIE")
        EDGE_TEST.api = table.concat(api, " ")
        EDGE_TEST.status = "zrodla"
        Y()

        -- 2. odczyt pikseli
        local probe = image(8, 8)
        setContext(probe); background(255, 255, 255, 255); setContext()
        Y(); Y()
        local function unpackPix(r, g, b, a)
            if type(r) == "userdata" or type(r) == "table" then return r.r, r.g, r.b, r.a end
            return r, g, b, a
        end
        local readers = {
            {"get", function(im, x, y) return unpackPix(im:get(x, y)) end},
            {"getPixel", function(im, x, y) return unpackPix(im:getPixel(x, y)) end},
        }
        local reader, readerName
        for _, rd in ipairs(readers) do
            local ok, r, g, b, a = pcall(rd[2], probe, 4, 4)
            if ok and type(a) == "number" and a > 200 then reader, readerName = rd[2], rd[1]; break end
        end
        if not reader then
            pcall(function() probe:readback() end)
            Y()
            for _, rd in ipairs(readers) do
                local ok, r, g, b, a = pcall(rd[2], probe, 4, 4)
                if ok and type(a) == "number" and a > 200 then reader, readerName = rd[2], "readback+" .. rd[1]; break end
            end
        end
        EDGE_TEST.read = readerName or "BRAK"
        if not reader then EDGE_TEST.status = "BRAK ODCZYTU PIKSELI - bez zmian"; return end

        -- 3. zrodla: syntetyczna kopia (tresc 40x30, margines 6) i kopia
        --    plamy krwi tak jak w v21 (margines 2, bez wyrownania)
        local first = (BAKE_VARIANT == 3) and "DISABLED" or nil
        local content = image(40, 30)
        setContext(content); background(255, 255, 255, 255); setContext()
        Y()
        local sources = {}
        local function makeSources(name, img, w, h, pad)
            local list = {}
            for _, cfg in ipairs({"def", "mip", "clamp"}) do
                local c = COPY_INTO(img, w, h, 0, w, h, w, h, pad, first, false, false)
                local okc = true
                if cfg == "mip" then okc = mipHow and samplerSet(c, "mip", mipNone) ~= nil
                elseif cfg == "clamp" then
                    okc = clampHow and samplerSet(c, "u", clampV) ~= nil
                    if okc then samplerSet(c, "v", clampV) end
                end
                list[cfg] = okc and c or false
            end
            sources[#sources + 1] = {name = name, w = w, h = h, pad = pad, img = list}
        end
        makeSources("SYN", content, 40, 30, 6)
        local mi = edgeTry(function() return tostring(sources[1].img.def) end) or "?"
        EDGE_TEST.api = (EDGE_TEST.api or "") .. " kopia:" .. (mi:match("hasMips = %a+") or "?") .. " " .. (mi:match("numMips = %d+") or "")
        local blood = edgeTry(function() return asset.blood_stain_01 end)
        local binfo = blood and SPRITE_BAKE_INFO and edgeTry(SPRITE_BAKE_INFO, blood)
        if binfo and binfo.img then makeSources("KREW", binfo.img, binfo.w, binfo.h, 2) end
        EDGE_TEST.status = "rysowanie"
        Y(); Y()

        -- 4. sytuacje: skala, przesuniecie ulamkowe, obrot
        local SIT = {
            {"1:1", 1, 0, 0}, {"1:1u", 1, 0.37, 0},
            {"min", 0.45, 0, 0}, {"minu", 0.45, 0.37, 0},
            {"pow", 2.2, 0, 0}, {"powu", 2.2, 0.37, 0},
            {"obr", 1, 0.37, 7},
        }
        local VAR = {
            {"V0 baza", "def", 1}, {"V3 pelneUV", "def", 0},
            {"V1 bez mip", "mip", 1}, {"V4 bez mip+pelneUV", "mip", 0},
            {"V2 clamp", "clamp", 1}, {"V6 odsuniecie~pomn.", "def", 2},
        }
        local CELL = 180
        local results = {}
        local savedMode, savedSM, savedTint = EDGE_INSET_MODE, BAKE_SM and BAKE_SM.mode, TINTV and TINTV.on
        for si, src in ipairs(sources) do
            for vi, v in ipairs(VAR) do
                local img = src.img[v[2]]
                if img then
                    local FW, FH = src.w + 2 * src.pad, src.h + 2 * src.pad
                    local target = image(CELL * #SIT, CELL)
                    local placed = {}
                    setContext(target)
                    background(0, 0, 0, 0)
                    pushMatrix(); resetMatrix(); pushStyle()
                    EDGE_INSET_MODE = v[3]
                    EDGE_SCALE_OVERRIDE = 1
                    if BAKE_SM then BAKE_SM.mode = CORNER end
                    if TINTV then TINTV.on = false end
                    for k, st in ipairs(SIT) do
                        local sc = st[2]
                        if src.name == "KREW" and sc > 2 then sc = math.min(sc, (CELL - 10) / FW) end
                        local w, h = FW * sc, FH * sc
                        local x0 = (k - 1) * CELL + math.floor((CELL - w) * 0.5) + st[3]
                        local y0 = math.floor((CELL - h) * 0.5) + st[3]
                        if st[4] ~= 0 then
                            pushMatrix()
                            translate(x0 + w * 0.5, y0 + h * 0.5)
                            rotate(st[4])
                            MESH_SPRITE(img, -w * 0.5, -h * 0.5, w, h, true)
                            popMatrix()
                        else
                            MESH_SPRITE(img, x0, y0, w, h, true)
                        end
                        placed[k] = {x0 = x0, y0 = y0, w = w, h = h, sc = sc, rot = st[4]}
                    end
                    EDGE_INSET_MODE = savedMode
                    EDGE_SCALE_OVERRIDE = nil
                    if BAKE_SM then BAKE_SM.mode = savedSM end
                    if TINTV then TINTV.on = savedTint end
                    popStyle(); popMatrix()
                    setContext()
                    results[#results + 1] = {src = src, var = v, target = target, placed = placed}
                end
            end
            Y()
        end
        Y(); Y(); Y()
        EDGE_TEST.status = "pomiar"

        -- 5. pomiar: piksel poza obrazkiem (dalej niz 1 px) z alfa > 30 = ramka
        local blurT = 0
        local function measure(r, flip)
            local src = r.src
            local FW, FH = src.w + 2 * src.pad, src.h + 2 * src.pad
            local per, total, cover = {}, 0, 0
            blurT = 0
            local TH = CELL
            for k, pl in ipairs(r.placed) do
                local stray, blur = 0, 0
                local cx, cy = pl.x0 + pl.w * 0.5, pl.y0 + pl.h * 0.5
                local R = math.ceil(math.sqrt(pl.w * pl.w + pl.h * pl.h) * 0.5) + 4
                local ang = -math.rad(pl.rot or 0)
                local ca, sa = math.cos(ang), math.sin(ang)
                local mx = 1.0 / pl.sc
                for px = math.max(1, math.floor(cx - R)), math.min(CELL * #r.placed, math.ceil(cx + R)) do
                    for py = math.max(1, math.floor(cy - R)), math.min(TH, math.ceil(cy + R)) do
                        local dx, dy = (px - 0.5) - cx, (py - 0.5) - cy
                        local lx = (dx * ca - dy * sa) / pl.sc + FW * 0.5
                        local ly = (dx * sa + dy * ca) / pl.sc + FH * 0.5
                        local deep = 3 / pl.sc
                        local core = lx > src.pad + deep and lx < FW - src.pad - deep
                            and ly > src.pad + deep and ly < FH - src.pad - deep
                        -- srodek obrazka pomijamy (tylko jeden rzad do sprawdzenia pokrycia)
                        if not core or math.abs(dy) < 0.6 then
                            local ry = flip and (TH - py + 1) or py
                            local _, _, _, a = reader(r.target, px, ry)
                            if a and a > 30 then
                                local inside = lx >= src.pad - mx and lx <= FW - src.pad + mx
                                    and ly >= src.pad - mx and ly <= FH - src.pad + mx
                                if inside then cover = cover + 1
                                else
                                    -- v24: tuz przy tresci = zwykle wygladzanie,
                                    -- dalej (zewnetrzny brzeg marginesu) = ramka
                                    local ox = math.max(src.pad - lx, lx - (FW - src.pad), 0)
                                    local oy = math.max(src.pad - ly, ly - (FH - src.pad), 0)
                                    if math.max(ox, oy) <= 1.5 + mx then blur = blur + 1 else stray = stray + 1 end
                                end
                            end
                        end
                    end
                end
                per[k] = stray
                total = total + stray
                blurT = (blurT or 0) + blur
                coroutine.yield()
            end
            return total, per, cover, blurT
        end
        if readerName and readerName:find("readback", 1, true) then
            for _, r in ipairs(results) do pcall(function() r.target:readback() end) end
            Y(); Y()
        end
        local summary = {}
        local base = {}
        for ri, r in ipairs(results) do
            local t1, p1, c1, b1 = measure(r, false)
            Y()
            local t2, p2, c2, b2 = measure(r, true)
            local t, p, c, bl = t1, p1, c1, b1
            if c2 > c1 then t, p, c, bl = t2, p2, c2, b2 end
            r.total, r.per, r.cover, r.blur = t, p, c, bl
            local key = r.src.name
            summary[key] = summary[key] or {}
            summary[key][#summary[key] + 1] = r
            if r.var[1] == "V0 baza" then base[key] = r end
            Y()
        end

        -- 6. raport i decyzja
        local reproduced = false
        for name, list in pairs(summary) do
            local parts = {}
            for _, r in ipairs(list) do
                parts[#parts + 1] = r.var[1]:match("^(V%d)") .. "=" .. r.total .. "(wygl." .. tostring(r.blur or 0) .. ")"
            end
            edgeLine(name .. ": " .. table.concat(parts, " "))
            local b = base[name]
            if b then
                local ps = {}
                for k, st in ipairs(SIT) do ps[#ps + 1] = st[1] .. " " .. b.per[k] end
                edgeLine(name .. " V0 ramka (pokrycie " .. b.cover .. "): " .. table.concat(ps, ", "))
                if b.cover > 5 and b.total > 0 then reproduced = true end
            end
        end
        if not reproduced then
            EDGE_TEST.status = "baza NIE odtworzyla ramki - bez zmian"
            return
        end
        local pick
        for _, want in ipairs({"V1 bez mip", "V2 clamp", "V4 bez mip+pelneUV", "V6 odsuniecie~pomn.", "V3 pelneUV"}) do
            local clean = true
            local any = false
            for name, list in pairs(summary) do
                for _, r in ipairs(list) do
                    if r.var[1] == want then
                        any = true
                        if r.total > 0 or r.cover <= 5 then clean = false end
                    end
                end
            end
            if any and clean then pick = want; break end
        end
        if not pick then
            EDGE_TEST.status = "baza ma ramke, zaden wariant nie jest czysty - bez zmian"
            return
        end
        EDGE_TEST.pick = pick
        if pick == "V1 bez mip" or pick == "V4 bez mip+pelneUV" then
            EDGE_APPLY_SAMPLER = function(img) samplerSet(img, "mip", mipNone) end
            if pick == "V4 bez mip+pelneUV" then EDGE_INSET_MODE = 0 end
        elseif pick == "V2 clamp" then
            EDGE_APPLY_SAMPLER = function(img) if samplerSet(img, "u", clampV) then samplerSet(img, "v", clampV) end end
        elseif pick == "V6 odsuniecie~pomn." then
            EDGE_INSET_MODE = 2
        elseif pick == "V3 pelneUV" then
            EDGE_INSET_MODE = 0
        end
        EDGE_TEST.status = "WYBRANO " .. pick
    end)
end
function stepEdgeAutotest()
    local co = EDGE_TEST.co
    if not co or coroutine.status(co) == "dead" then return end
    local ok, err = coroutine.resume(co)
    if not ok then
        EDGE_TEST.status = "BLAD: " .. tostring(err):gsub("^.-:%d+: ", ""):sub(1, 60)
        EDGE_INSET_MODE = 1
        EDGE_SCALE_OVERRIDE = nil
    end
end

function installAndroidDiag()
    if not IS_MODERN_RUNTIME or _G.__androidDiag then return end
    _G.__androidDiag = true
    local active = false -- v19: bez planszy testowej na starcie
    local cardBgInstalled = false
    local profTimersOn = false
    local lastFrameT = nil
    local gameDraw, gameTouched = draw, touched
    draw = function(...)
        local loading = (gameState == "startup_loading")
        if processSpriteBakeQueue then
            if loading then pcall(processSpriteBakeQueue, 400, 0.045)
            else pcall(processSpriteBakeQueue, 6, 0.006) end
        end
        if applyEngineText then pcall(applyEngineText) end
        if not ENGINE_TEXT then
            if processGlyphPadQueue then pcall(processGlyphPadQueue, loading and 100 or 20) end
            if processTextBakeQueue then pcall(processTextBakeQueue, 10) end
        end
        if resetMeshPool then resetMeshPool() end
        if resetMatrixScaleTracker then resetMatrixScaleTracker() end
        ANDROID_FRAME_NO = (ANDROID_FRAME_NO or 0) + 1
        -- v19: dluga przerwa miedzy klatkami = gra byla w tle -> pauza
        local nowT = os.time()
        if lastFrameT and nowT - lastFrameT >= 3 and not loading then
            if appWillPause then pcall(appWillPause) end
            if appDidResume then pcall(appDidResume) end
        end
        lastFrameT = nowT
        -- v17: kwadraty ikon z powrotem (szybkosc FREE/BUILD); tla kart gladkie, bez kopii
        if not cardBgInstalled then
            cardBgInstalled = true
            pcall(installIconCache)
            pcall(installMatrixScaleTracker)
            pcall(installClassFlatten)
            pcall(installCardFaceCache)
            pcall(installHudCache)
            pcall(installGlobalIndexFix)
            pcall(installHandLayoutCache)
            -- v25: autotest wylaczony (bez zmian ustawien probkowania)
            -- v26: tryb B usuniety (ramki byly w obu trybach)
        end

        if not _G.__bloodFix and GroundBlood then pcall(installGroundBloodFix) end
        if not layerSwitchInstalled and (_G.__bloodFix or not GroundBlood) then
            layerSwitchInstalled = true
            pcall(installLayerSwitch)
        end
        if not profTimersOn and not loading then profTimersOn = true; pcall(installProfTimers) end
        if processCardBgQueue then pcall(processCardBgQueue, 2) end
        if processIconQueue then pcall(processIconQueue, 3) end
        if processCardFaceQueue then pcall(processCardFaceQueue, loading and 0 or 2) end
        if processHudQueue then pcall(processHudQueue, loading and 0 or 2) end
        if groundBlood and groundBlood.stains then BLOOD_STATS.n = #groundBlood.stains end
        if ENGINE_TEXT == false and applyEngineText then pcall(applyEngineText) end
        if active then
            local ok = pcall(drawAndroidDiag)
            if not ok then active = false end
            return
        end
        local t0 = os.clock()
        PROF.spr, PROF.txt, PROF.shp, PROF.txtT = 0, 0, 0, 0
        PROF.upd, PROF.hero, PROF.slow = 0, 0, 0
        if ASSET_STATS then ASSET_STATS.miss = 0 end
        hotStart()
        local inB = false
        if renderBBegin then
            local okB, resB = pcall(renderBBegin)
            inB = okB and resB
        end
        gameDraw(...)
        if inB then
            local okE, errE = pcall(renderBEnd)
            if not okE then RENDER_B.err = tostring(errE):gsub("^.-:%d+: ", ""):sub(1, 40); RENDER_MODE = "A" end
        end
        hotStop()
        -- v21: wejscie na mape swiata - brakujace kopie obrazkow robione od
        -- razu (wiekszy budzet), a niegotowa klatka zakryta na czarno,
        -- zamiast pokazywac mape bez ikon i z bladym tlem.
        if gameState ~= mapWarmState then
            mapWarmState = gameState
            if gameState == "world_map_test" then mapWarmFrames = 24 end
        end
        if (mapWarmFrames or 0) > 0 then
            mapWarmFrames = mapWarmFrames - 1
            local q = spriteBakeQueueSize and spriteBakeQueueSize() or 0
            if q > 0 then
                if processSpriteBakeQueue then pcall(processSpriteBakeQueue, 200, 0.06) end
                pcall(function()
                    pushStyle()
                    resetMatrix()
                    noStroke()
                    fill(0, 0, 0, 255)
                    rectMode(CORNER)
                    rect(-10, -10, WIDTH + 20, HEIGHT + 20)
                    popStyle()
                end)
            else
                mapWarmFrames = 0
            end
        end
        profAddFrame(os.clock() - t0)
        pcall(drawFpsCounter)
    end
    touched = function(t, ...)
        if active then
            if t and t.state == ENDED then
                for r, yy in ipairs(diagRowsY) do
                    if t.y >= yy[1] and t.y < yy[2] then EDGE_VARIANT = r end
                end
                active = false
            end
            return
        end
        -- v24: dotkniecie "FPS" w lewym gornym rogu chowa / pokazuje licznik
        if t and t.x and t.y > HEIGHT - 26 and t.x < 175 then
            if t.state == ENDED then
                if t.x < 60 then COUNTER_HIDDEN = not COUNTER_HIDDEN
                else WARSTWA = (WARSTWA or 1) % #WARSTWA_NAMES + 1 end
            end
            return
        end
        if gameTouched then return gameTouched(t, ...) end
    end
end

-- BITMAP SHAPES (Android): silnik Android nie rysuje rect/ellipse/line
-- (widac tylko obrazki). Ksztalty rysujemy z bialych obrazkow px_white /
-- px_circle / px_ring zabarwionych przez tint() kolorem fill/stroke.
if BITMAP_TEXT_ENABLED and BITMAP_STYLE then
    local TS = BITMAP_STYLE
    -- prostokaty/kola rysujemy wprost silnikiem: bez kopii z marginesem
    -- (biala kostka 8x8 rozciagnieta z marginesem dawala rozmyte brzegi)
    local engSprite, wrapSprite, rawSpriteMode, rawTint = SPRITE_ENGINE or sprite, sprite, spriteMode, tint
    local rawPushStyle, rawPopStyle = pushStyle, popStyle
    local rawStroke, rawStrokeWidth, rawNoStroke, rawNoFill = stroke, strokeWidth, noStroke, noFill
    local rawRectMode, rawEllipseMode = rectMode, ellipseMode
    local rawPushMatrix, rawPopMatrix, rawTranslate, rawRotate = pushMatrix, popMatrix, translate, rotate
    local shapeImgs = {}
    local function shapeImg(name)
        local v = shapeImgs[name]
        if v == nil then
            local ok, key = pcall(function() return asset[name] end)
            v = ok and key or false
            shapeImgs[name] = v
        end
        return v or nil
    end
    -- rawPushStyle/rawPopStyle to oryginalne funkcje silnika (bez stosu TS).
    local ePush, ePop = STYLE_EPUSH or rawPushStyle, STYLE_EPOP or rawPopStyle
    local function paint(img, x, y, w, h, args, n, mode)
        if not img or not args then return end
        PROF.shp = PROF.shp + 1
        local prevMode = rawSpriteMode()
        local TVp = TINTV
        local sOn, sR, sG, sB, sA = TVp.on, TVp.r, TVp.g, TVp.b, TVp.a
        -- v20: bez push/pop silnika - zabarwienie i tryb odtwarzane recznie
        local TR = TINT_RAW
        if not TR then ePush() end
        rawSpriteMode(mode or CORNER)
        rawTint(table.unpack(args, 1, n))
        -- v17: prostokaty (px_white) wprost silnikiem, kola przez kopie
        if img == shapeImg("px_white") then engSprite(img, x, y, w, h)
        else wrapSprite(img, x, y, w, h) end
        if TR then
            if sOn then TR(sR, sG, sB, sA) else TR(255, 255, 255, 255) end
        else
            ePop()
        end
        TVp.on, TVp.r, TVp.g, TVp.b, TVp.a = sOn, sR, sG, sB, sA
        rawSpriteMode(prevMode)
    end

    stroke = function(...)
        local n = select("#", ...)
        if n == 0 then return rawStroke and rawStroke() end
        local ST = STYLE_STROKET or TS.stroke
        ST[1], ST[2], ST[3], ST[4] = ...
        TS.stroke = ST; TS.sn = n
        if rawStroke then return rawStroke(...) end
    end
    strokeWidth = function(...)
        if select("#", ...) == 0 then return TS.strokeW end
        TS.strokeW = tonumber((...)) or 0
        if rawStrokeWidth then return rawStrokeWidth(...) end
    end
    noStroke = function(...)
        TS.strokeW = 0
        if rawNoStroke then return rawNoStroke(...) end
    end
    noFill = function(...)
        TS.noFill = true
        if rawNoFill then return rawNoFill(...) end
    end
    rectMode = function(...)
        if select("#", ...) == 0 then return TS.rectMode end
        TS.rectMode = ...
        if rawRectMode then return rawRectMode(...) end
    end
    ellipseMode = function(...)
        if select("#", ...) == 0 then return TS.ellipseMode end
        TS.ellipseMode = ...
        if rawEllipseMode then return rawEllipseMode(...) end
    end

    local function box(mode, x, y, w, h)
        if mode == CENTER then return x - w * 0.5, y - h * 0.5, w, h
        elseif CORNERS ~= nil and mode == CORNERS then return x, y, w - x, h - y
        elseif RADIUS ~= nil and mode == RADIUS then return x - w, y - h, w * 2, h * 2 end
        return x, y, w, h
    end

    rect = function(x, y, w, h)
        if x == nil or y == nil then return end
        w, h = w or 0, h or w or 0
        x, y, w, h = box(TS.rectMode, x, y, w, h)
        if w < 0 then x, w = x + w, -w end
        if h < 0 then y, h = y + h, -h end
        local px = shapeImg("px_white")
        if not TS.noFill then paint(px, x, y, w, h, TS.fill, TS.n) end
        local sw = TS.strokeW or 0
        if sw > 0 then
            sw = math.min(sw, w * 0.5, h * 0.5)
            paint(px, x, y, w, sw, TS.stroke, TS.sn)
            paint(px, x, y + h - sw, w, sw, TS.stroke, TS.sn)
            paint(px, x, y + sw, sw, h - 2 * sw, TS.stroke, TS.sn)
            paint(px, x + w - sw, y + sw, sw, h - 2 * sw, TS.stroke, TS.sn)
        end
    end

    ellipse = function(x, y, w, h)
        if x == nil or y == nil then return end
        w = w or 0; h = h or w
        local mode = TS.ellipseMode or CENTER
        if mode == CENTER then
            -- juz srodek
        elseif RADIUS ~= nil and mode == RADIUS then w, h = w * 2, h * 2
        elseif CORNERS ~= nil and mode == CORNERS then
            x, y, w, h = (x + w) * 0.5, (y + h) * 0.5, math.abs(w - x), math.abs(h - y)
        else x, y = x + w * 0.5, y + h * 0.5 end
        w, h = math.abs(w), math.abs(h)
        local sw = TS.strokeW or 0
        local circle = shapeImg("px_circle")
        if sw > 0 then
            if TS.noFill then
                paint(shapeImg("px_ring"), x, y, w, h, TS.stroke, TS.sn, CENTER)
            else
                paint(circle, x, y, w, h, TS.stroke, TS.sn, CENTER)
                paint(circle, x, y, math.max(0, w - 2 * sw), math.max(0, h - 2 * sw), TS.fill, TS.n, CENTER)
            end
        elseif not TS.noFill then
            paint(circle, x, y, w, h, TS.fill, TS.n, CENTER)
        end
    end

    line = function(x1, y1, x2, y2)
        local sw = TS.strokeW or 0
        if sw <= 0 or x1 == nil or y2 == nil then return end
        local dx, dy = x2 - x1, y2 - y1
        local len = math.sqrt(dx * dx + dy * dy)
        if len <= 0 then return end
        rawPushMatrix()
        rawTranslate(x1, y1)
        rawRotate(math.deg(math.atan(dy, dx)))
        paint(shapeImg("px_white"), 0, -sw * 0.5, len, sw, TS.stroke, TS.sn)
        rawPopMatrix()
    end
end

if clip == nil then
    function clip(x, y, w, h)
        if x then style.clip(x, y, w, h)
        else style.noClip() end
    end
end

if readImage == nil then
    function readImage(...) return image.read(...) end
end

-- Wczytanie obrazka z assetu: w modern image.read (bez ostrzezenia
-- "readImage is deprecated"), na legacy (iPad) stary readImage.
function readImageCompat(...)
    local ok, reader = pcall(function() return image.read end)
    if ok and type(reader) == "function" then
        return reader(...)
    end
    return readImage(...)
end

DeltaTime = 0
ElapsedTime = 0
local function aktualizujCzas()
    -- Na legacy (iPad) "time" nie istnieje: wtedy czas ustawia sam Codea.
    if type(time) == "table" and time.delta then
        DeltaTime = time.delta
        ElapsedTime = time.elapsed
    end
    -- DT LIMIT: przyciecie (ladowanie, GC) nie moze przeskoczyc gry.
    -- Maks 0.1 s na klatke - gra chwile zwalnia zamiast teleportowac jednostki.
    DeltaTime = math.max(0, math.min(DeltaTime or 0, 0.1))
end

-- MODERN FIX: opaque black screen for menus. background(0) alone did not hide
-- the paused game in Codea modern, so an opaque rect is drawn on top as well.
function clearScreenBlack()
    background(0)
    pushStyle()
    rectMode(CORNER)
    noStroke()
    fill(0,0,0,255)
    rect(-24,-24,(GAME_W or 2560)+48,(GAME_H or 1440)+48)
    popStyle()
end

GAME_W = 2560
GAME_H = 1440

-- Wspólny mnożnik TYLKO dla grafiki postaci.
-- Nie zmienia zasięgów, kolizji, prędkości ani self.scale w klasach.
UNIT_VISUAL_SCALE = 2.20
EFFECT_VISUAL_SCALE = 2.00
COMBAT_TEXT_VISUAL_SCALE = 1.00 -- legacy; CombatText uses direct px sizes

-- =========================================================
-- SYSTEM PAKIETOW (kolumny mapy 5-12, zwykle areny)
-- Kolumny 1-4 zostaja na starym ArenaDirector + kontrze Franco.
-- Bolo i ZOMO sa wylaczone. Po ostatniej fali / szturmie bramy brak pakietow.
-- R = rozwoj gracza (BUILD zagrane / BUILD dostepne dla klas druzyny
--     + bonus za kazda kopie ALL DAMAGE X2 zagrana na tej arenie).
--     Liczone na zywo: w chwili wejscia pakietu / spawnu smietnika.
-- =========================================================
PACKAGE_SYSTEM_ENABLED = true
-- PLANSZA BOLO: skalowanie sily druzyny dla posilkow i szturmow wg fazy Bolo.
BOLO_POWER_SCALING = true
BOLO_PHASE_RAMP = {0.50, 0.75, 1.00}
-- KORDON I PACYFIKACJA (tylko plansza Bolo; plansze ZOMO bez zmian):
-- tarcze = kordon przed Bolo, palkarze = tyraliera czyszczaca plansze,
-- Andrzej = gaz na hero atakujacych szefa.
BOSS_ZOMO = {
    enabled = true,
    kordonRadius = 180,      -- odleglosc polkola tarcz od Bolo (px)
    kordonArcDeg = 60,       -- polowa rozpietosci polkola (stopnie)
    interceptX = 260,        -- palkarz lapie hero w tym polu (px)
    interceptY = 145,
    izzyFreeRadius = 640,    -- Izzy jest celem tylko gdy w tym promieniu nie ma innych hero
    pullCount = 3,           -- ilu palkarzy odciaga hero bijacego Bolo
    pullBossRadius = 230,    -- hero blizej Bolo niz to = "atakuje szefa"
    lineSpeedRatio = 0.045,  -- marsz tyraliery (czesc szerokosci planszy / s)
    lineStopRatio = 0.14     -- tyraliera nie maszeruje dalej niz ta linia
}
-- Pierwsze fale posilkow Bolo bez skalowania (czas na rozwiniecie druzyny).
BOLO_UNSCALED_WAVES = 2
-- SZTURMY PRZY PROGACH HP BOLO: wielkosc = zywi HERO x mnoznik progu
-- (od malego do duzego), min. BOLO_RUSH_MIN, max. oryginalny sklad; 15 s odstepu.
BOLO_RUSH_FACTORS = {[50]=0.5,[45]=0.3,[40]=0.6,[30]=0.7,[25]=0.8,[20]=0.9,[15]=1.0,[10]=1.2,[5]=1.5}
BOLO_RUSH_MIN = 4
BOLO_RUSH_SPACING = 15
-- Szturm przy progu HP czeka: min. 20 s po bombardowaniu Bolo
-- oraz dopoki zyje mniej niz 3 hero (bez Izzy).
BOLO_RUSH_AFTER_BOMBARD = 20
BOLO_RUSH_MIN_HEROES = 3
-- Grupa szturmowa Ethanow na planszy Bolo: liczba biegaczy wg numeru fali posilkow.
-- Fale 1-3: 3 Ethany, 4-6: 4 Ethany, od 7: oryginalny sklad puli (8/10/12).
BOLO_ASSAULT_ETHANS = {{upTo=3,count=3},{upTo=6,count=4}}
function boloBattleClock()
    local b = achievementManager and achievementManager.battleState
    return (b and b.elapsed) or 0
end
-- Kolejne fale posilkow z lagodnym skalowaniem (fale 3-6: 25%), dalej wg fazy HP.
BOLO_SOFT_WAVES = 4
BOLO_SOFT_RAMP = 0.25
-- IZZY: tarcza na start kazdej areny (s) i max HP rosnace z BUILD SUPPORT.
IZZY_START_SHIELD = 8
IZZY_BASE_MAX_HP = 300
-- Log pakietow na zywo w konsoli (domyslnie wylaczony: zdarzenia i tak
-- trafiaja do raportu walki wypisywanego w konsoli na koniec areny).
PACKAGE_LOG = false
function packageLog(text)
    if PACKAGE_LOG then print(text) end
    if BattleReport and BattleReport.add then BattleReport:add(text) end
end
PACKAGE_SETTINGS = {
    firstColumn = 5,
    gap = 10,               -- przerwa po zakonczeniu pakietu (s)
    warning = 2,            -- ostrzezenie przed pakietem (s)
    tolerance = 2,          -- spadek warunku krotszy niz 2 s tylko pauzuje licznik
    strictTimers = {rush=true, pushback=true, fence=true}, -- tu kazde zlamanie warunku od razu zeruje
    -- Bombardowanie: zeruje tylko liczba rangerow (smierc / mniej niz 5).
    -- Spadek HP rangerow pod 80% korzysta z tolerancji 2 s.
    startGrace = 30,        -- pierwsze 30 s areny: liczniki stoja, brak pakietow (poza Franco)
    firstPackageMinimal = true, -- pierwszy pakiet zawsze S i bez bonusu HP/DMG
    packageTimeout = 40,    -- pakiet jednostek konczy sie najpozniej po 40 s
    maxTotal = 5,
    -- FINAL: w ostatniej fali areny (normalnie fala 4), po 7. minifali,
    -- dochodza 2 dodatkowe sloty dla pierwszych pakietow, ktore sie odpala.
    -- Ignoruja limit 5 i limit na typ (Franco nadal max 3).
    finaleBonusSlots = 2,
    -- TEMPO FAL:
    -- fala 1, minifala 1: max 2 wrogow na kazdej planszy mapy (wszystkie kolumny),
    -- fale 3-4, minifale 1-3 (kolumny 5-12): min 75% minifali 4, max x2 oryginalu.
    firstMiniMax = 2,
    lateWaveMinRatio = 0.75,
    lateWaveMaxGrowth = 2,
    finaleBonusAfterMini = 7,
    maxPerType = {bombard=2, rush=2, fence=2, pushback=2, franco=3},
    priority = {"franco","bombard","pushback","fence","rush"},
    x2Bonus = 0.10,         -- +10 pkt R za kazda kopie ALL DAMAGE X2 zagrana na tej arenie
    sizeMedium = 0.50,      -- R ponizej = S, od 50% = M
    sizeLarge = 0.75,       -- od 75% = L

    -- Wyzwalacze
    -- BOMBARDOWANIE ZAPLECZA: >=5 RANGED+SUPPORT zywych i zaden wrog na naszej polowie
    -- przez 25 s. Smierc jednostki zaplecza odejmuje 10 s. Licznik nie stoi
    -- w czasie innych pakietow (tylko w czasie wlasnego i przerwy po nim).
    bombardBackline = 5, bombardTime = 25, bombardDeathPenalty = 10,
    rushTime = 30,
    fenceHeroes = 5, fenceTime = 20,
    pushbackHeroes = 7, pushbackTime = 20,
    francoCount = 3,

    -- BOMBARDOWANIE "ODSTRZAL + NEKANIE" (pakiet, fale i Bolo), indeks = rozmiar S/M/L.
    -- Liczy zywych rangerow N na starcie:
    --  * odstrzal: K = N x focusShare (focusRound: floor/round) najslabszych rangerow
    --    dostaje tyle strzalow, ile trzeba na ich aktualne HP (+ Bertha jako dobicie);
    --  * nekanie: pozostali po kolei (nikt 2x przed innymi), harassHits trafien na rangera.
    -- Strzaly rownomiernie w czasie duration (s). Bolo: plonace smietniki boloBins.
    bombardPlan = {
        duration = {3,6,9},
        focusShare = {0,0.25,0.34},
        focusRound = {"floor","floor","round"},
        harassHits = {1,1.5,2},
        minShots = {4,3,4},
        berthas = {1,1,2},
        smallBins = {0,1,2},
        boloBins = {0,1,2},
        boloBinAt = {{},{3},{3,6}}
    },
    -- (stare ilosci - nieuzywane przez nowy plan)
    bombard = {
        {shots=10, berthas=1, smallBins=0},
        {shots=20, berthas=2, smallBins=2},
        {shots=30, berthas=3, smallBins=4}
    },
    rush = {{ethan=4,szczur=2},{ethan=6,szczur=4},{ethan=10,szczur=6}},
    fence = {{fences=1,byk=1,pavel=0},{fences=2,byk=2,pavel=0},{fences=2,byk=4,pavel=4}},
    pushback = {6,8,10},
    franco = {{pavel=3,andrzej=1},{pavel=5,andrzej=2},{pavel=6,andrzej=3}},

    -- Zwykle fale (kolumny 5-12, bez Bolo/ZOMO) wg R: {R, +HP, +DMG}
    -- SKALOWANIE WG REALNEJ SILY DRUZYNY (kolumny 5-12, bez Bolo/ZOMO):
    -- HP wrogow  x (srednie DPS klas druzyny) ^ powerHpExp
    -- DMG wrogow x (srednie HP klas druzyny) ^ powerDmgExp
    -- DPS klasy = mnoznik obrazen x szybkosc ataku x ALL DAMAGE (BUILD + karty areny).
    powerHpExp = 0.75,
    powerDmgExp = 0.5,
    -- Narastanie w trakcie areny: udzial pelnego skalowania w fali 1/2/3/4 (dalej 100%).
    -- Sila druzyny liczona RAZ na start areny (karty zagrane w trakcie nie podbijaja wrogow).
    waveRamp = {0.25, 0.50, 0.75, 1.00},
    -- Jednostki pakietu: NA WIERZCH skalowania fal (pierwszy pakiet bez tego).
    packageHpMult = 2.5,
    packageDmgMult = 1.3,
    -- PROBA: dodatkowi wrogowie w kolumnach 9-12 (fale 2-4): {R od, +%}
    extraEnemies = {{0.50,0.25}},
    -- Odstep miedzy DOWOLNYMI bombardowaniami (fale + pakiet), sekundy.
    bombardSpacing = 30,
    -- Bombardowanie z fal o jeden rozmiar mniejsze niz pakiet (L->M, M->S).
    waveBombardSizeDown = 1,
    -- Nowy pakiet (poza Franco) nie wchodzi, gdy na planszy jest tylu wrogow lub wiecej.
    maxLivingEnemiesForPackage = 20,
    extraEnemiesFromColumn = 9,
    -- Mnoznik obrazen bombardowania / smietnikow wg R: {R, mnoznik}
    damageScale = {{0.30,1.00},{0.50,1.15},{0.70,1.30},{1.00,1.50}},

    -- Obrazenia bazowe wg tieru 1/2/3 (przed mnoznikiem R)
    berthaCenter = {25,30,45},
    berthaArea = {15,20,25},
    bottle = {15,20,30},
    brick = {20,30,40},
    smallBinPrimary = {40,50,60},
    smallBinSplash = {20,30,40},

    -- Smietniki: wrogie = trafienie Berthy, pula = obszar Berthy x2,
    -- zasieg wybuchu x1.5. HERO kopiuje aktualna Berthe Franco.
    binPoolFactor = 2,
    binRadiusScale = 1.5,
    heroBinMinHit = 40      -- dolny prog trafienia HERO smietnika (0 = czysta kopia Berthy)
}

-- =========================================================
-- MAIN - TEST ONLY BYK
--
-- Wszystkie manualne fale spawnuja tylko Byka.
-- =========================================================

------------------------------------------------
-- MAIN
-- TEMPORARY TEST ARENA
-- HERO: Sebix, Alberto, Chudy
-- ENEMY: Pala
------------------------------------------------

combatText = nil
heroVoiceSystem = nil
combatSystem = nil
statusSystem = nil
targetingSystem = nil
screenBlood = nil
groundBlood = nil
rainLayer = nil
stadiumScene = nil
stageHUD = nil
gate = nil
gateAssaultStarted = false
stadiumRushStarted = false
defeatScreen = nil
stageClearScreen = nil
local arenaInfoResultScreen
newCardUnlockScreen = nil
pendingStageClearData = nil
pendingIzzyDefeatHandExit = nil

-- NOWY HUD HERO / RESPECT
respectHUD = nil
heroBattleButtons = {}
battleCardHUD = nil
battleDeckManager = nil
USE_NEW_HERO_UI = true

-- Tymczasowy sklad do czasu podpiecia planszy wyboru.
-- Plansza wyboru pozniej zapisze tutaj 4-6 wybranych HERO.
selectedBattleHeroes = {}
selectedBattleHeroDeck = {}
selectedBattleBlueDeck = {}

-- MENU / EKRAN WYBORU TEAMU
gameState = "main_menu"
mainMenu = nil
storyIntroScreen = nil
teamSelectScreen = nil
cardBrowserScreen = nil
worldMapScreen = nil
developerScreen = nil
developerBossTestActive = false
runPauseMenu = nil
runDeckScreen = nil

-- GLOBAL PIXEL SCREEN TRANSITION
-- Standard przejscia pomiedzy ekranami: losowe czarne piksele -> pelna czern
-- -> zmiana ekranu pod spodem -> losowe odkrywanie.
screenPixelTransition = nil

-- SAVE SYSTEM
saveManager = nil

-- KARTY TAKTYKI
selectedBattleTacticCards = {
    "szajba"
}

heroes = {}
enemies = {}
bricks = {}
bottles = {}
gasGrenades = {}
medkits = {}
burningBins = {}

-- Petla dzwieku toczacego sie smietnika musi zostac zatrzymana, zanim
-- tablica smietnikow zostanie wyczyszczona (koniec areny / reset). Inaczej
-- zapetlony dzwiek zostawal w pamieci i zajmowal kanaly audio.
function stopAllBurningBinSounds()
    for _,bin in ipairs(burningBins or {}) do
        if bin and bin.stopRollingSound then pcall(function() bin:stopRollingSound() end) end
    end
end
burningBinSpawnQueue = {}
flyingBins = {}
preWaveProjectileAssaultState = nil

izzy = nil
enemyIzzyRushTimer = 0
enemyIzzyRushActive = false
enemyIzzyRushEligible = false

local function resetEnemyIzzyRushState()
    enemyIzzyRushTimer = 0
    enemyIzzyRushActive = false
    enemyIzzyRushEligible = false
end


-- BLUE: CEGLANKA / KRWAWY DESZCZ
bloodRainState = nil
artilleryRainState = nil

-- INTERFEJS BOHATEROW W WALCE (przyciski HERO, karty). NIE WYLACZAC -
-- bez tego walka nie ma interfejsu. (Dawniej mylaco nazwane TEST_MODE.)
SHOW_BATTLE_HERO_UI = true

-- LOGI DIAGNOSTYCZNE do konsoli Codea. false = cisza w grze dla graczy,
-- true = komunikaty ARENA START / MIX PLAN / BOLO MINI itd. do testow.
-- Bledy (brak danych fali, nieudany zapis) sa wypisywane zawsze.
DEBUG_LOG = false
function debugLog(...)
    if DEBUG_LOG then print(...) end
end

-- ACTION TIER III: globalny permanentny mnoznik obrazen.
-- Resetowany przy setup() nowej planszy.
allDamagePermanentMultiplier = 1

-- ACTION TIER II / III: permanentny rozwoj klas.
permanentClassUpgrades = permanentClassUpgrades or {}

-- ZLOTE FREE / TA ARENA.
-- Osobny stan od BUILD: zerowany przy kazdej nowej arenie i nigdy
-- nie zapisuje sie jako Class Progress / permanentny rozwoj klasy.
arenaCardUpgrades = arenaCardUpgrades or {
    damageMultiplier = 1,
    hpMultiplier = 1,
    attackSpeedMultiplier = 1,
    supportEffectMultiplier = 1,

    -- Legacy pola zostają dla zgodności, ale +DMG/+HP korzystają już
    -- z sekwencyjnych wartości per klasa poniżej.
    flatDamage = 0,
    flatMaxHP = 0,

    damageFlatByClass = {
        melee=0, ranged=0, tank=0, bleed=0, support=0
    },
    hpFlatByClass = {
        melee=0, ranged=0, tank=0, bleed=0, support=0
    },

    supportEffectFlat = 0,
    bleedDamageFlat = 0,
    overkill = 0
}

local ARENA_UPGRADE_CLASSES = {
    "melee","ranged","tank","bleed","support"
}

local function newArenaClassFlatTable()
    return {
        melee=0,
        ranged=0,
        tank=0,
        bleed=0,
        support=0
    }
end

SEQ_OK = {}
local function ensureArenaSequentialUpgradeTables()
    -- v26 (Android): tabele juz sprawdzone i niezmienione - bez petli
    local acu = arenaCardUpgrades
    local SQ = SEQ_OK
    if IS_MODERN_RUNTIME and acu and acu == SQ.a
        and acu.damageFlatByClass == SQ.d and acu.hpFlatByClass == SQ.h
        and SQ.d and SQ.h then
        return
    end
    arenaCardUpgrades = arenaCardUpgrades or {}

    arenaCardUpgrades.damageFlatByClass =
        arenaCardUpgrades.damageFlatByClass
        or newArenaClassFlatTable()

    arenaCardUpgrades.hpFlatByClass =
        arenaCardUpgrades.hpFlatByClass
        or newArenaClassFlatTable()

    for _,className in ipairs(ARENA_UPGRADE_CLASSES) do
        if arenaCardUpgrades.damageFlatByClass[className] == nil then
            arenaCardUpgrades.damageFlatByClass[className] = 0
        end
        if arenaCardUpgrades.hpFlatByClass[className] == nil then
            arenaCardUpgrades.hpFlatByClass[className] = 0
        end
    end
    SEQ_OK.a = arenaCardUpgrades
    SEQ_OK.d = arenaCardUpgrades.damageFlatByClass
    SEQ_OK.h = arenaCardUpgrades.hpFlatByClass
end

function getArenaSequentialDamageFlat(classOrHero)
    ensureArenaSequentialUpgradeTables()

    local className = classOrHero
    if type(classOrHero) == "table" then
        className = getHeroDevelopmentClass(classOrHero)
    elseif type(classOrHero) == "string"
        and permanentClassUpgrades
        and not permanentClassUpgrades[classOrHero]
    then
        className = getHeroDevelopmentClass(classOrHero)
    end

    return
        className
        and tonumber(arenaCardUpgrades.damageFlatByClass[className])
        or 0
end

function getArenaSequentialHPFlat(classOrHero)
    ensureArenaSequentialUpgradeTables()

    local className = classOrHero
    if type(classOrHero) == "table" then
        className = getHeroDevelopmentClass(classOrHero)
    elseif type(classOrHero) == "string"
        and permanentClassUpgrades
        and not permanentClassUpgrades[classOrHero]
    then
        className = getHeroDevelopmentClass(classOrHero)
    end

    return
        className
        and tonumber(arenaCardUpgrades.hpFlatByClass[className])
        or 0
end

local function addArenaSequentialFlat(kind,amount)
    ensureArenaSequentialUpgradeTables()

    local tableRef =
        kind == "hp"
        and arenaCardUpgrades.hpFlatByClass
        or arenaCardUpgrades.damageFlatByClass

    amount = tonumber(amount) or 0

    for _,className in ipairs(ARENA_UPGRADE_CLASSES) do
        tableRef[className] =
            (tonumber(tableRef[className]) or 0)
            + amount
    end
end

local function multiplyArenaSequentialFlat(kind,className,multiplier)
    ensureArenaSequentialUpgradeTables()

    local tableRef =
        kind == "hp"
        and arenaCardUpgrades.hpFlatByClass
        or arenaCardUpgrades.damageFlatByClass

    multiplier = tonumber(multiplier) or 1

    if className then
        tableRef[className] =
            (tonumber(tableRef[className]) or 0)
            * multiplier
        return
    end

    for _,name in ipairs(ARENA_UPGRADE_CLASSES) do
        tableRef[name] =
            (tonumber(tableRef[name]) or 0)
            * multiplier
    end
end

function resetArenaCardUpgrades()
    -- FREE HERO 0 RESPECT dziala tylko w arenie, w ktorej zagrano karte.
    -- Niezuzyta flaga nie moze przejsc na TEAM MANAGER ani nastepna arene.
    nextHeroRespectFree = false
    arenaCardUpgrades = {
        damageMultiplier = 1,
        hpMultiplier = 1,
        attackSpeedMultiplier = 1,
        supportEffectMultiplier = 1,
        flatDamage = 0,
        flatMaxHP = 0,
        damageFlatByClass = newArenaClassFlatTable(),
        hpFlatByClass = newArenaClassFlatTable(),
        supportEffectFlat = 0,
        bleedDamageFlat = 0,
        overkill = 0
    }
end

function resetPermanentClassUpgrades()
    permanentClassUpgrades = {
        melee   = {flatDamage=0, damageMultiplier=1, maxHP=0, hpMultiplier=1, attackSpeedMultiplier=1, respectCostReduction=0, hitX2Chance=0, overkill=0},
        ranged  = {flatDamage=0, damageMultiplier=1, maxHP=0, hpMultiplier=1, attackSpeedMultiplier=1, respectCostReduction=0, hitX2Chance=0, overkill=0},
        tank    = {flatDamage=0, damageMultiplier=1, maxHP=0, hpMultiplier=1, attackSpeedMultiplier=1, respectCostReduction=0, hitX2Chance=0, overkill=0},
        bleed   = {flatDamage=0, damageMultiplier=1, bleedDamageMultiplier=1, maxHP=0, hpMultiplier=1, attackSpeedMultiplier=1, respectCostReduction=0, hitX2Chance=0, overkill=0},
        support = {maxHP=0, hpMultiplier=1, attackSpeedMultiplier=1, respectCostReduction=0, supportEffectMultiplier=1, powerMultiplier=1, supportX2Chance=0, actionMultiplier=1}
    }
end

function resetRunDevelopment()
    allDamagePermanentMultiplier = 1
    resetPermanentClassUpgrades()
    resetArenaCardUpgrades()
end


------------------------------------------------
-- RUN DEVELOPMENT SAVE
--
-- BUILD = permanentny rozwoj w obrebie RUN-u.
-- GOLD / BLUE "TA ARENA" NIE sa zapisywane.
------------------------------------------------

local function copyRunDevelopmentTable(source)
    local result = {}

    for key,value in pairs(source or {}) do
        if type(value) == "table" then
            result[key] = copyRunDevelopmentTable(value)
        else
            result[key] = value
        end
    end

    return result
end

function exportRunDevelopmentState()
    return {
        version = 1,
        allDamagePermanentMultiplier =
            tonumber(allDamagePermanentMultiplier)
            or 1,
        permanentClassUpgrades =
            copyRunDevelopmentTable(
                permanentClassUpgrades
                or {}
            )
    }
end

function restoreRunDevelopmentState(state)
    if type(state) ~= "table" then
        return false
    end

    resetPermanentClassUpgrades()

    local saved =
        state.permanentClassUpgrades

    if type(saved) == "table" then
        for className,savedClass in pairs(saved) do
            if
                permanentClassUpgrades[className]
                and type(savedClass) == "table"
            then
                for key,value in pairs(savedClass) do
                    permanentClassUpgrades[className][key] =
                        value
                end
            end
        end
    end

    ------------------------------------------------
    -- MIGRACJA BLEED BUILD:
    -- stare save'y moga miec rozwiniety tylko bleedDamageMultiplier.
    -- Od teraz oba pola reprezentuja ten sam BUILD POWER.
    ------------------------------------------------
    if
        permanentClassUpgrades
        and permanentClassUpgrades.bleed
    then
        local bleedUp =
            permanentClassUpgrades.bleed

        local bleedPower =
            math.max(
                tonumber(bleedUp.damageMultiplier) or 1,
                tonumber(bleedUp.bleedDamageMultiplier) or 1
            )

        bleedUp.damageMultiplier =
            bleedPower

        bleedUp.bleedDamageMultiplier =
            bleedPower
    end

    allDamagePermanentMultiplier =
        tonumber(
            state.allDamagePermanentMultiplier
        )
        or 1

    -- CONTINUE zawsze wraca do checkpointu pomiedzy arenami.
    -- Efekty TA ARENA nigdy nie przechodza przez save.
    resetArenaCardUpgrades()

    return true
end


function getHeroDevelopmentClass(heroOrId)
    local id = heroOrId
    if type(heroOrId) == "table" then
        id = heroOrId.summonType or heroOrId.unitType or heroOrId.id
    end

    if id == "chudy" or id == "alberto" or id == "jobless" then
        return "melee"
    elseif id == "sebix" or id == "ojciec" or id == "franco" then
        return "ranged"
    elseif id == "sasha" or id == "szajba" then
        return "tank"
    elseif id == "krakowiak" or id == "wariat" then
        return "bleed"
    elseif id == "maria" or id == "anna" then
        return "support"
    end

    return nil
end

function getPermanentClassUpgrade(classOrHero)
    local className = classOrHero
    if type(classOrHero) == "table" then
        className = getHeroDevelopmentClass(classOrHero)
    elseif type(classOrHero) == "string" and not permanentClassUpgrades[classOrHero] then
        className = getHeroDevelopmentClass(classOrHero)
    end

    local base = className and permanentClassUpgrades[className] or nil
    if not base then return nil end

    -- Zwracamy efektywny snapshot: BUILD * TA ARENA.
    -- Sama tabela permanentClassUpgrades nie jest modyfikowana przez zlote karty.
    local effective = {}
    for key,value in pairs(base) do effective[key] = value end

    local arena = arenaCardUpgrades or {}
    local baseDamageMultiplier =
        base.damageMultiplier
        or 1

    ------------------------------------------------
    -- BLEED: kompatybilnosc ze starymi checkpointami/runami.
    --
    -- W starszym stanie BLEED BUILD zapisywal tylko
    -- bleedDamageMultiplier. Po nowej zasadzie ten sam progres
    -- ma wzmacniac rowniez zwykly direct DAMAGE.
    ------------------------------------------------
    if className == "bleed" then
        baseDamageMultiplier =
            math.max(
                baseDamageMultiplier,
                base.bleedDamageMultiplier or 1
            )
    end

    effective.damageMultiplier =
        baseDamageMultiplier
        * (arena.damageMultiplier or 1)
    effective.hpMultiplier =
        (base.hpMultiplier or 1) * (arena.hpMultiplier or 1)
    effective.attackSpeedMultiplier =
        (base.attackSpeedMultiplier or 1) * (arena.attackSpeedMultiplier or 1)

    -- Płaskie niebieskie +DMG / +HP są liczone sekwencyjnie:
    -- mnożą je tylko karty-mnożniki dobrane PÓŹNIEJ.
    -- Dlatego nie wolno już wkładać ich do wartości przed mnożnikiem.
    effective.flatDamage =
        (base.flatDamage or 0)

    effective.maxHP =
        (base.maxHP or 0)

    effective.arenaFlatDamage =
        getArenaSequentialDamageFlat(className)

    effective.arenaFlatMaxHP =
        getArenaSequentialHPFlat(className)

    if className == "bleed" then
        effective.bleedDamageFlat =
            arena.bleedDamageFlat
            or 0
    end

    if className == "support" then
        effective.supportEffectMultiplier =
            (base.supportEffectMultiplier or 1)
            * (arena.supportEffectMultiplier or 1)
    end

    return effective
end

-- v26 (Android): wynik getPermanentClassUpgrade zapamietany dla klasy.
-- Uzywany ponownie tylko gdy wszystkie dane wejsciowe sa takie same
-- (te same tabele i te same wartosci), wiec karty BUILD / TA ARENA
-- dzialaja od razu. Wynik jest tylko czytany przez gre.
if IS_MODERN_RUNTIME then
    local rawGetPermanentClassUpgrade = getPermanentClassUpgrade
    local memo = {}
    local AF = {"damageMultiplier", "hpMultiplier", "attackSpeedMultiplier",
        "bleedDamageFlat", "supportEffectMultiplier"}
    local function className(classOrHero)
        if type(classOrHero) == "table" then return getHeroDevelopmentClass(classOrHero) end
        if type(classOrHero) == "string" and not (permanentClassUpgrades or {})[classOrHero] then
            return getHeroDevelopmentClass(classOrHero)
        end
        return classOrHero
    end
    function getPermanentClassUpgrade(classOrHero)
        local c = className(classOrHero)
        local pcu = permanentClassUpgrades
        local base = c and pcu and pcu[c] or nil
        if not base then return rawGetPermanentClassUpgrade(classOrHero) end
        local arena = arenaCardUpgrades
        local dft = arena and arena.damageFlatByClass
        local hft = arena and arena.hpFlatByClass
        local e = memo[c]
        if e and e.base == base and e.arena == arena and e.dft == dft and e.hft == hft then
            local same = true
            local snap, cnt = e.snap, 0
            for k, v in pairs(base) do
                cnt = cnt + 1
                if snap[k] ~= v then same = false; break end
            end
            if same and cnt == e.cnt then
                local av = e.av
                if arena then
                    for k = 1, #AF do
                        if arena[AF[k]] ~= av[k] then same = false; break end
                    end
                end
                if same and dft and dft[c] ~= e.dv then same = false end
                if same and hft and hft[c] ~= e.hv then same = false end
                if same then return e.res end
            end
        end
        local res = rawGetPermanentClassUpgrade(classOrHero)
        if not res then return res end
        e = {base = base, arena = arena, dft = dft, hft = hft, res = res,
            snap = {}, cnt = 0, av = {}, dv = dft and dft[c], hv = hft and hft[c]}
        for k, v in pairs(base) do e.snap[k] = v; e.cnt = e.cnt + 1 end
        if arena then for k = 1, #AF do e.av[k] = arena[AF[k]] end end
        memo[c] = e
        return res
    end
end

function getSupportPowerMultiplier()
    local up = getPermanentClassUpgrade and getPermanentClassUpgrade("support") or nil
    if not up then return 1 end
    return (up.supportEffectMultiplier or 1) * (up.powerMultiplier or 1)
end

function getSupportEffectFlatBonus()
    ------------------------------------------------
    -- WSPOLNY SUPPORT EFFECT dla wszystkich bohaterow SUPPORT.
    -- Karta "+5 SUPPORT / TA ARENA" daje 5 punktow efektu.
    --
    -- Interpretacja przez konkretna mechanike:
    -- HEAL      -> +5 HP efektu
    -- DAMAGE    -> +5 punktow procentowych
    -- SPEED     -> +5 punktow procentowych
    -- CONTROL   -> +0.5 s przy +5 (1 pkt = 0.1 s), z lokalnym capem
    --
    -- Kazdy przyszly SUPPORT ma korzystac z tego getter'a,
    -- zamiast miec osobny warunek dla konkretnej karty.
    ------------------------------------------------
    local arena = arenaCardUpgrades or {}
    return tonumber(arena.supportEffectFlat) or 0
end


function getSupportEffectPercentFlatBonus()
    return getSupportEffectFlatBonus() / 100
end


function getSupportEffectControlSecondsBonus()
    return getSupportEffectFlatBonus() * 0.10
end

function getArenaBleedFlatBonus()
    local arena = arenaCardUpgrades or {}
    return tonumber(arena.bleedDamageFlat) or 0
end


function getSupportActionSpeedMultiplier()
    local up = getPermanentClassUpgrade and getPermanentClassUpgrade("support") or nil
    return up and (up.attackSpeedMultiplier or 1) or 1
end

function applyPermanentMaxHPToHero(hero)
    if not hero then return end

    local className =
        getHeroDevelopmentClass
        and getHeroDevelopmentClass(hero)
        or nil

    local up =
        getPermanentClassUpgrade
        and getPermanentClassUpgrade(hero)
        or nil

    if not up or not className then return end

    ------------------------------------------------
    -- HP LICZONE W KOLEJNOŚCI DOBIERANIA KART
    --
    -- baza / trwały BUILD istniejący przed areną
    -- -> mnożniki BUILD/GOLD
    -- -> sekwencyjny offset +10 HP
    --
    -- Jeśli +10 HP pojawiło się PRZED późniejszym X2/X1.5,
    -- jego offset został przemnożony w chwili zagrania mnożnika.
    -- Jeśli pojawiło się PO mnożniku, pozostaje zwykłym +10.
    ------------------------------------------------
    if hero._upgradeBaseMaxHP == nil then
        local current = tonumber(hero.maxHP or hero.hp) or 0
        local oldFlat = tonumber(hero._permanentClassHPApplied) or 0
        local oldMult = tonumber(hero._permanentClassHPMultiplierApplied) or 1

        if oldMult <= 0 then oldMult = 1 end

        hero._upgradeBaseMaxHP =
            math.max(
                0,
                current / oldMult - oldFlat
            )
    end

    local baseHP = tonumber(hero._upgradeBaseMaxHP) or 0

    local permanentFlat =
        permanentClassUpgrades
        and permanentClassUpgrades[className]
        and tonumber(permanentClassUpgrades[className].maxHP)
        or 0

    local multiplier =
        tonumber(up.hpMultiplier)
        or 1

    local sequentialFlat =
        getArenaSequentialHPFlat
        and getArenaSequentialHPFlat(className)
        or 0

    local wantedMaxHP =
        math.ceil(
            (baseHP + permanentFlat)
            * multiplier
            + sequentialFlat
            - 0.000001
        )

    local oldMaxHP =
        tonumber(hero.maxHP or hero.hp)
        or wantedMaxHP

    local delta =
        wantedMaxHP - oldMaxHP

    hero.maxHP = wantedMaxHP

    if hero.hp ~= nil then
        if delta > 0 then
            hero.hp =
                math.min(
                    wantedMaxHP,
                    (tonumber(hero.hp) or 0) + delta
                )
        elseif delta < 0 then
            hero.hp =
                math.min(
                    tonumber(hero.hp) or 0,
                    wantedMaxHP
                )
        end
    end

    hero._permanentClassHPApplied = permanentFlat
    hero._permanentClassHPMultiplierApplied = multiplier
end

function applyPermanentAttackSpeedToHero(hero)
    if not hero or not hero.attackInterval then return end
    local up = getPermanentClassUpgrade(hero)
    if not up then return end
    local wanted = up.attackSpeedMultiplier or 1
    local already = hero._permanentAttackSpeedMultiplierApplied or 1
    if wanted > 0 and math.abs(wanted - already) > 0.000001 then
        hero.attackInterval = hero.attackInterval * already / wanted
        hero._permanentAttackSpeedMultiplierApplied = wanted
        if hero.attackTimer and hero.attackTimer > hero.attackInterval then
            hero.attackTimer = hero.attackInterval
        end
    end
end

function applyPermanentClassStatsToHero(hero)
    applyPermanentMaxHPToHero(hero)
    applyPermanentAttackSpeedToHero(hero)
end

function applyArenaFreeCard(cardId)
    local arena = arenaCardUpgrades
    if not arena then
        resetArenaCardUpgrades()
        arena = arenaCardUpgrades
    end

    if cardId == "free_arena_damage_plus5" then
        addArenaSequentialFlat("damage",5)
    elseif cardId == "free_arena_damage_plus10" then
        addArenaSequentialFlat("damage",10)
    elseif cardId == "free_arena_hp_plus10" then
        addArenaSequentialFlat("hp",10)
    elseif cardId == "free_arena_support_plus5" then
        arena.supportEffectFlat = (arena.supportEffectFlat or 0) + 5
    elseif cardId == "free_arena_bleed_plus5" then
        arena.bleedDamageFlat = (arena.bleedDamageFlat or 0) + 5
    elseif cardId == "free_arena_damage_x15" then
        multiplyArenaSequentialFlat("damage",nil,1.5)
        arena.damageMultiplier = (arena.damageMultiplier or 1) * 1.5
    elseif cardId == "free_arena_hp_x15" then
        multiplyArenaSequentialFlat("hp",nil,1.5)
        arena.hpMultiplier = (arena.hpMultiplier or 1) * 1.5
    elseif cardId == "free_arena_attack_speed_x125" then
        arena.attackSpeedMultiplier = (arena.attackSpeedMultiplier or 1) * 1.25
    elseif cardId == "free_arena_support_x15" then
        arena.supportEffectMultiplier = (arena.supportEffectMultiplier or 1) * 1.5
    elseif cardId == "free_arena_damage_x2" then
        multiplyArenaSequentialFlat("damage",nil,2)
        arena.damageMultiplier = (arena.damageMultiplier or 1) * 2
        -- Licznik dla R systemu pakietow (tylko ta arena).
        arena.damageX2Played = (arena.damageX2Played or 0) + 1
    elseif cardId == "free_arena_hp_x2" then
        multiplyArenaSequentialFlat("hp",nil,2)
        arena.hpMultiplier = (arena.hpMultiplier or 1) * 2
    elseif cardId == "free_arena_overkill_all" then
        arena.overkill = 1.0
    else
        return false
    end

    -- HP / ATTACK SPEED maja zadzialac od razu na juz zyjacych HERO.
    for _,hero in ipairs(heroes or {}) do
        if hero and not hero.removed then
            applyPermanentClassStatsToHero(hero)
        end
    end

    return true
end

function applyPermanentClassCard(cardId)
    if not cardId then return false end

    local className = string.match(cardId, "^(melee)_")
        or string.match(cardId, "^(ranged)_")
        or string.match(cardId, "^(tank)_")
        or string.match(cardId, "^(bleed)_")
        or string.match(cardId, "^(support)_")

    local up = className and permanentClassUpgrades[className] or nil
    if not up then return false end

    local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[cardId] or nil
    if def and def.cardFamily == "BUILD" and def.buildStat and def.buildValue then
        local stat = def.buildStat
        local value = tonumber(def.buildValue) or 1
        if stat == "damageMultiplier" then
            -- Jeśli +5/+10 DAMAGE zostało dobrane wcześniej,
            -- ten NOWY BUILD multiplier ma je przemnożyć.
            multiplyArenaSequentialFlat("damage",className,value)
            up.damageMultiplier = (up.damageMultiplier or 1) * value
        elseif stat == "hpMultiplier" then
            -- Analogicznie dla +10 HP.
            multiplyArenaSequentialFlat("hp",className,value)
            up.hpMultiplier = (up.hpMultiplier or 1) * value
        elseif stat == "attackSpeedMultiplier" then
            up.attackSpeedMultiplier = (up.attackSpeedMultiplier or 1) * value
        elseif stat == "respectCostReduction" then
            up.respectCostReduction = (up.respectCostReduction or 0) + value
        elseif stat == "bleedDamageMultiplier" then
            ------------------------------------------------
            -- BLEED BUILD POWER
            --
            -- Karta nadal wizualnie nazywa sie BLEED DMG,
            -- ale od teraz rozwija jednoczesnie:
            -- 1) zwykly bezposredni DAMAGE Wariata/Krakowiaka,
            -- 2) DAMAGE krwawienia.
            --
            -- Przyklad:
            -- X1.25 -> oba mnozniki X1.25
            -- potem X1.5 -> oba X1.875
            -- potem X2 -> oba X3.75
            ------------------------------------------------
            multiplyArenaSequentialFlat(
                "damage",
                className,
                value
            )

            up.bleedDamageMultiplier =
                (up.bleedDamageMultiplier or 1)
                * value

            up.damageMultiplier =
                (up.damageMultiplier or 1)
                * value
        elseif stat == "supportEffectMultiplier" then
            up.supportEffectMultiplier = (up.supportEffectMultiplier or 1) * value
        elseif stat == "overkillEnabled" then
            up.overkill =
                math.max(
                    up.overkill or 0,
                    0.50
                )
        else
            return false
        end

        for _,hero in ipairs(heroes or {}) do
            if hero and not hero.removed and getHeroDevelopmentClass(hero) == className then
                applyPermanentClassStatsToHero(hero)
            end
        end
        return true
    end

    if string.find(cardId, "_hp_25_perm", 1, true) then
        up.maxHP = (up.maxHP or 0) + 25
    elseif string.find(cardId, "_hp_50_perm", 1, true) then
        up.maxHP = (up.maxHP or 0) + 50
    elseif string.find(cardId, "_dmg_5_perm", 1, true) then
        up.flatDamage = (up.flatDamage or 0) + 5
    elseif string.find(cardId, "_dmg_10_perm", 1, true) then
        up.flatDamage = (up.flatDamage or 0) + 10
    elseif string.find(cardId, "_hit_x2_20p", 1, true) then
        up.hitX2Chance = math.min(1, (up.hitX2Chance or 0) + 0.20)
    elseif string.find(cardId, "_overkill_50p", 1, true) then
        up.overkill = math.min(1, (up.overkill or 0) + 0.50)
    elseif string.find(cardId, "_damage_x125", 1, true) then
        up.damageMultiplier = (up.damageMultiplier or 1) * 1.25
    elseif string.find(cardId, "_dmg_x1_5", 1, true) then
        up.damageMultiplier = (up.damageMultiplier or 1) * 1.5
    elseif string.find(cardId, "_dmg_x2", 1, true) then
        up.damageMultiplier = (up.damageMultiplier or 1) * 2
    elseif string.find(cardId, "_overkill_100p", 1, true) then
        up.overkill = 1
    elseif cardId == "support_effect_x125" then
        up.powerMultiplier = (up.powerMultiplier or 1) * 1.25
    elseif cardId == "support_power_25p_perm" then
        up.powerMultiplier = (up.powerMultiplier or 1) * 1.25
    elseif cardId == "support_power_50p_perm" then
        up.powerMultiplier = (up.powerMultiplier or 1) * 1.50
    elseif cardId == "support_power_75p_perm" then
        up.powerMultiplier = (up.powerMultiplier or 1) * 1.75
    elseif cardId == "support_x2_20p" then
        up.supportX2Chance = math.min(1, (up.supportX2Chance or 0) + 0.20)
    elseif cardId == "support_power_x1_5" then
        up.powerMultiplier = (up.powerMultiplier or 1) * 1.5
    elseif cardId == "support_power_x2" then
        up.powerMultiplier = (up.powerMultiplier or 1) * 2
    elseif cardId == "support_action_x2" then
        up.actionMultiplier = (up.actionMultiplier or 1) * 2
    else
        return false
    end

    -- MAX HP dziala od razu na juz zywych HERO tej klasy.
    if string.find(cardId, "_hp_", 1, true) then
        for _, hero in ipairs(heroes or {}) do
            if hero and not hero.removed and getHeroDevelopmentClass(hero) == className then
                applyPermanentMaxHPToHero(hero)
            end
        end
    end

    return true
end

resetPermanentClassUpgrades()
resetArenaCardUpgrades()

TEST_MAX_SEBIX = math.huge
TEST_MAX_ALBERTO = math.huge
TEST_MAX_CHUDY = math.huge
TEST_MAX_KRAKOWIAK = math.huge
TEST_MAX_WARIAT = math.huge
TEST_MAX_OJCIEC = math.huge
TEST_MAX_MARIA = math.huge
TEST_MAX_ANNA = math.huge
TEST_MAX_FRANCO = math.huge
TEST_MAX_SASHA = math.huge

TEST_MAX_SZAJBA = math.huge
TEST_MAX_JOBLESS = math.huge

------------------------------------------------
-- HERO SUMMON COOLDOWNS
------------------------------------------------

heroCooldownDuration = {
    chudy = 5.0,
    sebix = 10.0,
    alberto = 10.0,
    wariat = 12.0,
    krakowiak = 12.0,
    ojciec = 15.0,
    maria = 25.0,
    anna = 25.0,
    szajba = 25.0,
    sasha = 13.0,
    franco = 25.0,
    jobless = 5.0
}

-- START GRY:
-- każdy HERO zaczyna od pełnego cooldownu,
-- więc nikt nie jest dostępny natychmiast.
-- FREE RESET COOLDOWN: gdy timer > 0, cooldown HERO jest wylaczony.
heroCooldownDisabledTimer = heroCooldownDisabledTimer or 0

heroCooldownRemaining = {
    chudy = 5.0,
    sebix = 10.0,
    alberto = 10.0,
    wariat = 12.0,
    krakowiak = 12.0,
    ojciec = 15.0,
    maria = 25.0,
    anna = 25.0,
    szajba = 25.0,
    sasha = 13.0,
    franco = 25.0,
    jobless = 5.0
}



------------------------------------------------
-- BLUE CARDS - MELEE BRANCH
------------------------------------------------

meleeCardEffects = meleeCardEffects or {
    damage10Power = 1,
    damage20Power = 1,
    damage25Power = 1,
    speed25Power = 1,
    speed50Power = 1,

    -- NOWY PROSTY MELEE
    damage10Timer = 0,
    damage20Timer = 0,
    damage25Timer = 0,
    speed25Timer = 0,
    speed50Timer = 0,

    -- STARE POLA - zostawione przejsciowo dla zgodnosci
    hardFistsTimer = 0,
    streetCrowdTimer = 0,
    knockoutTimer = 0,
    knockoutHitCount = 0
}

local MELEE_HERO_IDS = {
    chudy = true,
    alberto = true,
    jobless = true
}


function isMeleeHeroId(unitType)
    return
        MELEE_HERO_IDS[
            unitType
        ] == true
end


function isMeleeHeroUnit(hero)
    if
        not hero
        or hero.removed
        or hero.dead
        or hero.team ~= "hero"
    then
        return false
    end

    local unitType =
        hero.summonType
        or hero.unitType

    return
        isMeleeHeroId(
            unitType
        )
end


function getLivingMeleeHeroCount()

    local count = 0

    for _, hero in ipairs(heroes or {}) do
        if isMeleeHeroUnit(hero) then
            count =
                count + 1
        end
    end

    return count
end


function updateMeleeCardEffects(dt)

    dt =
        dt
        or DeltaTime
        or 0

    local function tick(name)
        meleeCardEffects[name] =
            math.max(
                0,
                (meleeCardEffects[name] or 0) - dt
            )
    end

    tick("damage10Timer")
    tick("damage20Timer")
    tick("damage25Timer")
    tick("hardFistsTimer")
    tick("knockoutTimer")

    if (meleeCardEffects.knockoutTimer or 0) <= 0 then
        meleeCardEffects.knockoutHitCount = 0
    end

    ------------------------------------------------
    -- ATTACK SPEED MELEE
    -- +25% i +50% moga nakladac sie addytywnie.
    -- Przyspieszamy tylko zegar ataku, nie movement speed.
    ------------------------------------------------
    local speed25WasActive =
        (meleeCardEffects.speed25Timer or 0) > 0

    local speed50WasActive =
        (meleeCardEffects.speed50Timer or 0) > 0

    local crowdWasActive =
        (meleeCardEffects.streetCrowdTimer or 0) > 0

    tick("speed25Timer")
    tick("speed50Timer")
    tick("streetCrowdTimer")

    local extraSpeed = 0

    if speed25WasActive then
        extraSpeed =
            extraSpeed
            + 0.25 * (meleeCardEffects.speed25Power or 1)
    end

    if speed50WasActive then
        extraSpeed =
            extraSpeed
            + 0.50 * (meleeCardEffects.speed50Power or 1)
    end

    -- Stary ULICZNY TLUM zostaje tylko dla zgodnosci starych save/testow.
    if crowdWasActive then
        extraSpeed = extraSpeed + 0.25
    end

    if extraSpeed > 0 then
        for _, hero in ipairs(heroes or {}) do
            if
                isMeleeHeroUnit(hero)
                and hero.attackTimer ~= nil
            then
                hero.attackTimer =
                    hero.attackTimer
                    + dt * extraSpeed
            end
        end
    end
end

------------------------------------------------
-- BLUE CARDS - BLEED BRANCH
------------------------------------------------

bleedCardEffects = bleedCardEffects or {
    damage10Power = 1,
    damage20Power = 1,
    damage25Power = 1,
    speed25Power = 1,
    speed50Power = 1,

    damage10Timer = 0,
    damage20Timer = 0,
    damage25Timer = 0,
    speed25Timer = 0,
    speed50Timer = 0
}

local BLEED_HERO_IDS = {
    krakowiak = true,
    wariat = true,
    ojciec = true
}


function isBleedHeroId(unitType)
    return
        BLEED_HERO_IDS[
            unitType
        ] == true
end


function isBleedHeroUnit(hero)
    if
        not hero
        or hero.removed
        or hero.dead
        or hero.team ~= "hero"
    then
        return false
    end

    local unitType =
        hero.summonType
        or hero.unitType

    return
        isBleedHeroId(
            unitType
        )
end



function updateBleedCardEffects(dt)

    dt =
        dt
        or DeltaTime
        or 0

    local function tick(name)
        bleedCardEffects[name] =
            math.max(
                0,
                (bleedCardEffects[name] or 0) - dt
            )
    end

    tick("damage10Timer")
    tick("damage20Timer")
    tick("damage25Timer")

    local speed25WasActive =
        (bleedCardEffects.speed25Timer or 0) > 0

    local speed50WasActive =
        (bleedCardEffects.speed50Timer or 0) > 0

    tick("speed25Timer")
    tick("speed50Timer")

    local extraSpeed = 0

    if speed25WasActive then
        extraSpeed =
            extraSpeed
            + 0.25 * (bleedCardEffects.speed25Power or 1)
    end

    if speed50WasActive then
        extraSpeed =
            extraSpeed
            + 0.50 * (bleedCardEffects.speed50Power or 1)
    end

    if extraSpeed > 0 then
        for _, hero in ipairs(heroes or {}) do
            if isBleedHeroUnit(hero) then
                local id =
                    hero.summonType
                    or hero.unitType

                -- CRACOV i WARSAW BOY: normalny timer ataku.
                if
                    (id == "krakowiak" or id == "wariat")
                    and hero.attackTimer ~= nil
                then
                    hero.attackTimer =
                        hero.attackTimer
                        + dt * extraSpeed
                end

                -- FATHER: przyspieszamy gotowosc kolejnej serii.
                if
                    id == "ojciec"
                    and hero.seriesCooldownTimer ~= nil
                then
                    hero.seriesCooldownTimer =
                        math.min(
                            hero.seriesCooldown or 999,
                            hero.seriesCooldownTimer
                            + dt * extraSpeed
                        )
                end
            end
        end
    end
end


------------------------------------------------
-- BLUE CARDS - TANK BRANCH
------------------------------------------------

supportCardEffects = supportCardEffects or {
    effect10Power = 1,
    effect25Power = 1,
    speed25Power = 1,
    speed50Power = 1,
    throwX2Power = 1,

    effect10Timer = 0,
    effect25Timer = 0,
    speed25Timer = 0,
    speed50Timer = 0,
    throwX2Timer = 0
}


function isSupportHeroUnit(hero)
    if not hero then return false end
    local id = hero.summonType or hero.unitType
    return id == "maria" or id == "anna"
end


function updateSupportCardEffects(dt)
    dt = dt or DeltaTime or 0
    for _,name in ipairs({
        "effect10Timer",
        "effect25Timer",
        "speed25Timer",
        "speed50Timer",
        "throwX2Timer"
    }) do
        supportCardEffects[name] =
            math.max(0,(supportCardEffects[name] or 0)-dt)
    end
end


tankCardEffects = tankCardEffects or {
    damage10Power = 1,
    damage20Power = 1,
    damage25Power = 1,
    speed25Power = 1,
    speed50Power = 1,

    damage10Timer = 0,
    damage20Timer = 0,
    damage25Timer = 0,
    speed25Timer = 0,
    speed50Timer = 0,
    hardGuardTimer = 0,
    unmovableTimer = 0,
    heavyHitTimer = 0,
    longStunTimer = 0,

    -- SPARTA: ofensywna szarza 2x SASHA + 1x SZAJBA.
    -- Nie jest juz karta czasowa i nie wymaga TANK-ow na arenie.
    spartanTimer = 0,
    spartanActive = false,
    spartanToken = 0,
    spartanShoutTimer = 0,
    spartanShoutStep = 0
}

local TANK_HERO_IDS = {
    sasha = true,
    szajba = true
}

function isTankHeroId(unitType)
    return TANK_HERO_IDS[unitType] == true
end

function isTankHeroUnit(hero)
    if not hero or hero.removed or hero.dead or hero.team ~= "hero" then
        return false
    end
    local unitType = hero.summonType or hero.unitType
    return isTankHeroId(unitType)
end

function getLivingTankHeroCount()
    local count = 0
    for _, hero in ipairs(heroes or {}) do
        if isTankHeroUnit(hero) then
            count = count + 1
        end
    end
    return count
end

local function tankMoveToward(value,target,maxStep)
    if value < target then return math.min(target,value+maxStep) end
    if value > target then return math.max(target,value-maxStep) end
    return value
end

function updateTankCardEffects(dt)
    dt = dt or DeltaTime or 0

    local function tick(name)
        tankCardEffects[name] =
            math.max(0,(tankCardEffects[name] or 0)-dt)
    end

    tick("damage10Timer")
    tick("damage20Timer")
    tick("damage25Timer")

    local speed25 = (tankCardEffects.speed25Timer or 0) > 0
    local speed50 = (tankCardEffects.speed50Timer or 0) > 0
    tick("speed25Timer")
    tick("speed50Timer")

    local extraSpeed = 0
    if speed25 then extraSpeed = extraSpeed + 0.25 end
    if speed50 then extraSpeed = extraSpeed + 0.50 end

    if extraSpeed > 0 then
        for _,hero in ipairs(heroes or {}) do
            if isTankHeroUnit(hero) and hero.attackTimer ~= nil then
                hero.attackTimer = hero.attackTimer + dt*extraSpeed
            end
        end
    end

    tick("hardGuardTimer")
    tick("unmovableTimer")
    tick("heavyHitTimer")
    tick("longStunTimer")

    ------------------------------------------------
    -- TACTICAL OFFENSIVE / SPARTAN - 15 s.
    ------------------------------------------------
    if
        tankCardEffects.spartanActive
        and (tankCardEffects.spartanTimer or 0) > 0
    then
        tankCardEffects.spartanTimer =
            math.max(
                0,
                tankCardEffects.spartanTimer - dt
            )

        if tankCardEffects.spartanTimer <= 0 then
            tankCardEffects.spartanActive = false
            tankCardEffects.spartanTimer = 0
        end
    end

    ------------------------------------------------
    -- SPARTA! SPARTA! SPARTA!
    -- Trzy kolejne okrzyki, kazdy wiekszy.
    ------------------------------------------------
    if tankCardEffects.spartanActive then
        tankCardEffects.spartanShoutTimer =
            (tankCardEffects.spartanShoutTimer or 0) + dt

        local thresholds = {0.00, 0.24, 0.48}
        local styles = {"sparta1","sparta2","sparta3"}
        local step = tankCardEffects.spartanShoutStep or 0

        while
            step < 3
            and (tankCardEffects.spartanShoutTimer or 0) >= thresholds[step + 1]
        do
            step = step + 1
            tankCardEffects.spartanShoutStep = step

            if combatText then
                local sx = GAME_W * 0.50
                local sy = GAME_H * 0.56
                local token = tankCardEffects.spartanToken

                for _,hero in ipairs(heroes or {}) do
                    if
                        hero
                        and hero._spartanChargeToken == token
                        and hero.isAlive
                        and hero:isAlive()
                    then
                        sx = hero.x or sx
                        sy = (hero.y or sy) + GAME_H * 0.10
                        break
                    end
                end

                combatText:add(
                    sx,
                    sy,
                    "SPARTA!",
                    styles[step]
                )
            end
        end
    end
end

------------------------------------------------
-- SPARTAN / MUR: faza pchania nie moze trzymac klina w miejscu.
-- Faza konczyla sie dopiero, gdy WSZYSCY wrogowie byli za linia celu.
-- Wrog poza zasiegiem klina (inny pas, wbiegajacy, przy Izzym, strzelec)
-- trzymal ja do konca 20 s, a bohaterowie stali w slotach bez ciosow.
------------------------------------------------
function findTacticalPushContactEnemy(hero)
    if not hero then return nil end
    local rx = hero.attackDistanceX or GAME_W*0.045
    local ry = hero.attackDistanceY or GAME_H*0.030
    local best,bestD = nil,math.huge
    for _,e in ipairs(enemies or {}) do
        if e and not e.removed and e.isAlive and e:isAlive()
            and e.stageEntryComplete ~= false and not e._carriedByHeroBin then
            local dx = math.abs((e.x or 0)-(hero.x or 0))
            local dy = math.abs((e.y or 0)-(hero.y or 0))
            if dx <= rx and dy <= ry then
                local d = dx+dy*1.5
                if d < bestD then best,bestD = e,d end
            end
        end
    end
    return best
end

function tacticalPushAttackReady(hero)
    local interval = hero.attackInterval
    if hero.getCurrentAttackInterval then
        interval = hero:getCurrentAttackInterval() or interval
    end
    if interval == nil or hero.attackTimer == nil then return true end
    return hero.attackTimer >= interval
end

local tacticalPushWatch = {sumX=nil,stall=0}

function updateTacticalPushWatchdog(dt)
    local htp = HeroTacticalPositioning
    if not htp or not htp.isPushPhase or not htp:isPushPhase() then
        tacticalPushWatch.sumX = nil
        tacticalPushWatch.stall = 0
        return
    end
    local preset = (htp.phase == "offensive_push") and "offensive" or "defensive"
    local sumX,count = 0,0
    for _,h in ipairs(heroes or {}) do
        if htp:isPresetFormationHero(h,preset) then
            sumX = sumX+(h.x or 0)
            count = count+1
        end
    end
    if count <= 0 then return end
    if tacticalPushWatch.sumX and sumX > tacticalPushWatch.sumX+0.5 then
        tacticalPushWatch.stall = 0
    else
        tacticalPushWatch.stall = tacticalPushWatch.stall+(dt or 0)
    end
    tacticalPushWatch.sumX = sumX

    local arrived = htp.arePresetFrontHeroesReady and htp:arePresetFrontHeroesReady(heroes,preset)
    local stalled = tacticalPushWatch.stall >= 1.2 and (htp.specialElapsed or 0) >= 1.5
    local tooLong = (htp.specialElapsed or 0) >= 8
    if not (arrived or stalled or tooLong) then return end

    tacticalPushWatch.sumX = nil
    tacticalPushWatch.stall = 0
    if preset == "offensive" then
        -- To samo co naturalny koniec klina: buff x2 zostaje do konca 20 s.
        htp.phase = "combat"
        htp.currentPreset = "normal"
        htp.specialElapsed = 0
        if tankCardEffects then
            tankCardEffects.spartanActive = false
            tankCardEffects.spartanTimer = 0
        end
        for _,h in ipairs(heroes or {}) do
            if h and h._tacticalSpartanFormation == true then h._tacticalSpartanFormation = nil end
        end
        if htp.clearSpecialAssignments then htp:clearSpecialAssignments(heroes) end
    else
        -- MUR: linia trzyma, jesli nikt nie jest za nia; inaczej zwykla walka
        -- (bez teleportu wrogow zza muru), buff MUR trwa dalej.
        local wallX = htp.getDefensiveWallX and htp:getDefensiveWallX() or GAME_W*0.56
        local behind = false
        for _,e in ipairs(enemies or {}) do
            if e and not e.removed and e.isAlive and e:isAlive()
                and e.stageEntryComplete ~= false and (e.x or GAME_W) < wallX-GAME_W*0.02 then
                behind = true
                break
            end
        end
        htp.phase = behind and "combat" or "defensive_hold"
        if behind and htp.clearSpecialAssignments then htp:clearSpecialAssignments(heroes) end
    end
end

function applyTankFormationAndSpartan(dt)
    dt = dt or DeltaTime or 0

    ------------------------------------------------
    -- NOWE TIMED PRESETS: stary system NIE MOZE ruszac X/Y.
    -- Legacy red SPARTAN pozostaje stary, bo ma spartanTimer == 0.
    ------------------------------------------------
    if
        (tacticalWallTimer or 0) > 0
        or
        (
            tankCardEffects
            and tankCardEffects.spartanActive
            and (tankCardEffects.spartanTimer or 0) > 0
        )
    then
        return
    end

    ------------------------------------------------
    -- TACTICAL WALL / MUR +6 TANK / 15 s
    --
    -- TANK: szybki marsz klinem/V do srodkowej linii, potem
    -- lekko nieregularny MUR. Tylko TANK ma x2 HP i x2 DMG.
    -- MELEE: wysunieci za linie wsparcia cofaja sie walkiem
    -- tylem do srodka, bez bonusow.
    -- RANGED / SUPPORT: pozostaja na swoich pozycjach.
    -- ENEMY: cofaja sie walkiem, patrzac w lewo; fizyczne
    -- wypychanie zaczyna sie dopiero przy kontakcie z TANK-iem.
    ------------------------------------------------
    if (tacticalWallTimer or 0) > 0 then
        local tankX = GAME_W * 0.50
        local meleeX = GAME_W * 0.455
        local yMin = GAME_H * 0.20
        local yMax = GAME_H * 0.58
        local yMid = (yMin + yMax) * 0.5

        local tanks = {}
        local melees = {}

        for _, hero in ipairs(heroes or {}) do
            if hero and not hero.removed and hero.isAlive and hero:isAlive() and hero ~= izzy then
                local id = hero.summonType or hero.unitType
                if isTankHeroId(id) then
                    table.insert(tanks, hero)
                elseif isMeleeHeroId(id) then
                    table.insert(melees, hero)
                end
            end
        end

        local wallToken = tacticalWallToken or 0

        local function ensureWallOffsets(hero, spreadX, spreadY)
            if hero._tacticalWallFormationToken ~= wallToken then
                hero._tacticalWallFormationToken = wallToken
                hero._tacticalWallStartX = hero.x
                hero._tacticalWallOffsetX = (math.random() * 2 - 1) * spreadX
                hero._tacticalWallOffsetY = (math.random() * 2 - 1) * spreadY
            end
        end

        local tankCount = #tanks
        for i, hero in ipairs(tanks) do
            ensureWallOffsets(hero, GAME_W * 0.010, GAME_H * 0.018)

            local rowY = yMid
            if tankCount > 1 then
                rowY = yMin + (i - 1) * (yMax - yMin) / math.max(1, tankCount - 1)
            end

            local startX = hero._tacticalWallStartX or hero.x or tankX
            local travel = math.max(GAME_W * 0.05, tankX - startX)
            local progress = math.max(0, math.min(1, ((hero.x or startX) - startX) / travel))

            local centerIndex = (tankCount + 1) * 0.5
            local fromCenter = math.abs(i - centerIndex) / math.max(1, centerIndex - 1)
            local vOffset = ((1.0 - fromCenter) * GAME_W * 0.020 - fromCenter * GAME_W * 0.010) * (1.0 - progress)

            local targetX = tankX + (hero._tacticalWallOffsetX or 0) * 0.45 + vOffset
            local targetY = rowY + (hero._tacticalWallOffsetY or 0) * 0.55

            local normalSpeed = hero.moveSpeed or hero.defenseMoveSpeed or GAME_W * 0.075
            local step = math.max(normalSpeed * 1.35, GAME_W * 0.105) * dt

            hero.x = tankMoveToward(hero.x or targetX, targetX, step)
            hero.y = tankMoveToward(hero.y or targetY, targetY, step * 0.55)

            local moving = math.abs((hero.x or targetX) - targetX) > GAME_W * 0.003
                or math.abs((hero.y or targetY) - targetY) > GAME_H * 0.005

            hero.facing = 1
            hero.isMoving = moving
            if moving then
                if hero.state == "idle" or hero.state == "combat_hold" then hero.state = "walk" end
            elseif hero.state == "walk" then
                hero.state = "combat_hold"
            end
        end

        local meleeCount = #melees
        for i, hero in ipairs(melees) do
            if (hero.x or meleeX) > meleeX + GAME_W * 0.006 then
                ensureWallOffsets(hero, GAME_W * 0.018, GAME_H * 0.025)

                local rowY = yMid
                if meleeCount > 1 then
                    rowY = yMin + (i - 1) * (yMax - yMin) / math.max(1, meleeCount - 1)
                end

                local targetX = meleeX + (hero._tacticalWallOffsetX or 0)
                local targetY = rowY + (hero._tacticalWallOffsetY or 0)
                local normalSpeed = hero.moveSpeed or hero.defenseMoveSpeed or GAME_W * 0.075
                local step = normalSpeed * 0.78 * dt

                hero.x = tankMoveToward(hero.x or targetX, targetX, step)
                hero.y = tankMoveToward(hero.y or targetY, targetY, step * 0.55)
                hero.facing = 1
                hero.isMoving = true
                if hero.state == "idle" or hero.state == "combat_hold" then hero.state = "walk" end
            end
        end

        local contactX = GAME_W * 0.030
        local contactY = GAME_H * 0.070
        local warningX = GAME_W * 0.115

        for _, enemy in ipairs(enemies or {}) do
            if enemy and not enemy.removed and enemy.stageEntryComplete ~= false and enemy.isAlive and enemy:isAlive() then
                local nearestTank = nil
                local nearestDx = nil

                for _, tank in ipairs(tanks) do
                    if tank and not tank.removed and tank.isAlive and tank:isAlive() then
                        local dx = (enemy.x or 0) - (tank.x or 0)
                        local dy = math.abs((enemy.y or yMid) - (tank.y or yMid))
                        if dx >= -contactX and dy <= contactY and (nearestDx == nil or dx < nearestDx) then
                            nearestTank = tank
                            nearestDx = dx
                        end
                    end
                end

                if nearestTank then
                    local tankStillAdvancing = (nearestTank.x or tankX) < tankX - GAME_W * 0.004
                    local inContact = nearestDx ~= nil and nearestDx <= contactX
                    local enemySpeed = enemy.moveSpeed or GAME_W * 0.075

                    if inContact and tankStillAdvancing then
                        local pushStep = math.max(enemySpeed * 1.05, GAME_W * 0.090) * dt
                        enemy.x = (enemy.x or 0) + pushStep
                        enemy.y = tankMoveToward(enemy.y or yMid, yMid, pushStep * 0.30)
                        enemy.facing = 1
                        enemy.isMoving = true
                        enemy.target = nil
                        if enemy.state == "idle" or enemy.state == "combat_hold" then enemy.state = "walk" end
                    elseif nearestDx ~= nil and nearestDx > contactX and nearestDx <= warningX and tankStillAdvancing then
                        local retreatStep = math.max(enemySpeed * 0.80, GAME_W * 0.060) * dt
                        enemy.x = (enemy.x or 0) + retreatStep
                        enemy.facing = 1
                        enemy.isMoving = true
                        enemy.target = nil
                        if enemy.state == "idle" or enemy.state == "combat_hold" then enemy.state = "walk" end
                    end
                end
            end
        end
    end

    ------------------------------------------------
    -- SPARTA - OFENSYWNA SZARZA
    --
    -- Tylko trzy jednostki przywolane przez te karte sa
    -- "Spartanami". Biegna do prawej linii areny.
    -- Pozostali HERO zachowuja normalne AI i moga ruszyc za nimi.
    -- Wrogowie oddaja teren przed szarza niezaleznie od liczby.
    -- Efekt konczy sie, gdy wszyscy zywi Spartanie dotra do celu.
    ------------------------------------------------
    if tankCardEffects.spartanActive then
        local token = tankCardEffects.spartanToken

        local chargeX =
            (StageLayout and StageLayout.combatRightX and
                (StageLayout.combatRightX - GAME_W * 0.030))
            or GAME_W * 0.79

        local livingSpartans = 0
        local reachedSpartans = 0
        local firstSpartanX = nil

        for _,hero in ipairs(heroes or {}) do
            if
                hero
                and hero._spartanChargeToken == token
                and not hero.removed
                and hero.isAlive
                and hero:isAlive()
            then
                livingSpartans = livingSpartans + 1

                local targetY =
                    math.max(
                        GAME_H * 0.20,
                        math.min(
                            GAME_H * 0.58,
                            hero._spartanChargeY or hero.y or GAME_H * 0.39
                        )
                    )

                if not hero._spartanChargeReached then
                    local normalSpeed =
                        hero.moveSpeed
                        or hero.defenseMoveSpeed
                        or GAME_W * 0.075

                    -- Szarza jest wyraznie szybsza od zwyklego dojscia.
                    local step =
                        math.max(
                            normalSpeed * 1.35,
                            GAME_W * 0.105
                        )
                        * dt

                    hero.x =
                        tankMoveToward(
                            hero.x or chargeX,
                            chargeX,
                            step
                        )

                    hero.y =
                        tankMoveToward(
                            hero.y or targetY,
                            targetY,
                            step * 0.38
                        )

                    hero.isMoving = true

                    if (hero.x or 0) >= chargeX - GAME_W * 0.008 then
                        hero.x = chargeX
                        hero._spartanChargeReached = true
                    end
                end

                if hero._spartanChargeReached then
                    reachedSpartans = reachedSpartans + 1
                end

                firstSpartanX =
                    math.max(
                        firstSpartanX or (hero.x or 0),
                        hero.x or 0
                    )
            end
        end

        ------------------------------------------------
        -- ENEMY cofaja sie przed nacierajaca trojka.
        -- Docelowo zbieraja sie przy swojej prawej linii i czekaja.
        ------------------------------------------------
        local enemyHoldX =
            (StageLayout and StageLayout.combatRightX and
                (StageLayout.combatRightX - GAME_W * 0.012))
            or GAME_W * 0.81

        for _,enemy in ipairs(enemies or {}) do
            if
                enemy
                and not enemy.removed
                and enemy.stageEntryComplete ~= false
                and enemy.isAlive
                and enemy:isAlive()
            then
                if not enemy._spartanOffsetX then
                    enemy._spartanOffsetX =
                        -math.random() * GAME_W * 0.024
                    enemy._spartanOffsetY =
                        (math.random() * 2 - 1) * GAME_H * 0.045
                end

                local targetX =
                    enemyHoldX
                    + (enemy._spartanOffsetX or 0)

                local targetY =
                    math.max(
                        GAME_H * 0.18,
                        math.min(
                            GAME_H * 0.62,
                            (enemy.y or GAME_H * 0.40)
                            + (enemy._spartanOffsetY or 0)
                        )
                    )

                local enemySpeed =
                    enemy.moveSpeed
                    or GAME_W * 0.075

                local retreatStep =
                    math.max(
                        enemySpeed * 1.05,
                        GAME_W * 0.090
                    )
                    * dt

                enemy.x =
                    tankMoveToward(
                        enemy.x or targetX,
                        targetX,
                        retreatStep
                    )

                enemy.y =
                    tankMoveToward(
                        enemy.y or targetY,
                        targetY,
                        retreatStep * 0.50
                    )

                -- Podczas cofania wróg nie powinien wygladac jak
                -- stojacy napastnik.
                enemy.isMoving = true
                enemy.target = nil
            end
        end

        ------------------------------------------------
        -- Koniec szarzy:
        -- wszyscy zywi Spartanie dotarli do prawej strony.
        -- Od tej chwili wraca normalna walka.
        ------------------------------------------------
        if
            livingSpartans <= 0
            or reachedSpartans >= livingSpartans
        then
            tankCardEffects.spartanActive = false

            for _,hero in ipairs(heroes or {}) do
                if hero and hero._spartanChargeToken == token then
                    hero._spartanChargeToken = nil
                    hero._spartanChargeReached = nil
                    hero._spartanChargeY = nil
                end
            end

            for _,enemy in ipairs(enemies or {}) do
                if enemy then
                    enemy._spartanReachedGate = nil
                    enemy._spartanOffsetX = nil
                    enemy._spartanOffsetY = nil
                end
            end
        end
    else
        for _,enemy in ipairs(enemies or {}) do
            if enemy then
                enemy._spartanReachedGate = nil
                enemy._spartanOffsetX = nil
                enemy._spartanOffsetY = nil
            end
        end
    end
end

------------------------------------------------
-- BLUE CARDS - RANGED BRANCH
------------------------------------------------

rangedCardEffects = rangedCardEffects or {
    damage10Power = 1,
    damage20Power = 1,
    damage25Power = 1,
    speed25Power = 1,
    speed50Power = 1,
    doubleShotPower = 1,

    -- NOWY PROSTY RANGED
    damage10Timer = 0,
    damage20Timer = 0,
    damage25Timer = 0,
    speed25Timer = 0,
    speed50Timer = 0,

    -- ACTION
    doubleShotTimer = 0,

    -- STARE POLA zostawione przejsciowo dla zgodnosci
    heavyFireTimer = 0,
    safePositionTimer = 0,
    rainOfFireTimer = 0
}

local RANGED_HERO_IDS = {
    sebix = true,
    ojciec = true,
    franco = true
}


function isRangedHeroId(unitType)
    return
        RANGED_HERO_IDS[
            unitType
        ] == true
end


function isRangedHeroUnit(hero)
    if
        not hero
        or hero.removed
        or hero.dead
        or hero.team ~= "hero"
    then
        return false
    end

    local unitType =
        hero.summonType
        or hero.unitType

    return
        isRangedHeroId(
            unitType
        )
end


function updateRangedCardEffects(dt)

    dt =
        dt
        or DeltaTime
        or 0

    local function tick(name)
        rangedCardEffects[name] =
            math.max(
                0,
                (rangedCardEffects[name] or 0) - dt
            )
    end

    tick("damage10Timer")
    tick("damage20Timer")
    tick("damage25Timer")
    tick("doubleShotTimer")
    tick("safePositionTimer")
    tick("heavyFireTimer")
    tick("rainOfFireTimer")

    ------------------------------------------------
    -- ATTACK SPEED RANGED
    -- +25% i +50% moga dzialac jednoczesnie.
    -- Nie przyspieszamy chodzenia ani animacji ruchu.
    ------------------------------------------------
    local speed25WasActive =
        (rangedCardEffects.speed25Timer or 0) > 0

    local speed50WasActive =
        (rangedCardEffects.speed50Timer or 0) > 0

    tick("speed25Timer")
    tick("speed50Timer")

    local extraSpeed = 0

    if speed25WasActive then
        extraSpeed =
            extraSpeed
            + 0.25 * (rangedCardEffects.speed25Power or 1)
    end

    if speed50WasActive then
        extraSpeed =
            extraSpeed
            + 0.50 * (rangedCardEffects.speed50Power or 1)
    end

    if extraSpeed > 0 then
        for _, hero in ipairs(heroes or {}) do
            if isRangedHeroUnit(hero) then
                local id =
                    hero.summonType
                    or hero.unitType

                -- Sebix i Franco uzywaja attackTimer.
                if
                    (id == "sebix" or id == "franco")
                    and hero.attackTimer ~= nil
                then
                    hero.attackTimer =
                        hero.attackTimer
                        + dt * extraSpeed
                end

                -- Ojciec atakuje seriami; przyspieszamy gotowosc
                -- kolejnej serii, nie movement speed.
                if
                    id == "ojciec"
                    and hero.seriesCooldownTimer ~= nil
                then
                    hero.seriesCooldownTimer =
                        math.min(
                            hero.seriesCooldown or 999,
                            hero.seriesCooldownTimer
                            + dt * extraSpeed
                        )
                end
            end
        end
    end
end

------------------------------------------------
-- RESPECT
------------------------------------------------

respect = 4.0
respectMax = 15.0
respectRegenPerSecond = 1.0 / 3.0

------------------------------------------------
-- COMBAT RESPECT DROP +3
-- Osobny bonus za zabicie ENEMY. Nie jest karta decku,
-- nie trafia do reki/discardu i nie zuzywa FREE +3 RESPECT.
------------------------------------------------
respectDropCooldownRemaining = 10.0 + math.random() * 10.0
respectDropOneCooldownRemaining = 4.0

-- COMBAT COOLDOWN /2 DROP
-- Osobny bonus bojowy, nie jest karta decku.
-- Po przejsciu bonusu nad karta HERO jej aktualny cooldown
-- jest jednorazowo dzielony przez 2 i zaokraglany w dol.
combatCooldownDropCooldown = 10.0
combatCooldownDropCooldownRemaining = combatCooldownDropCooldown

local function resetRespectDropCooldown()
    respectDropCooldownRemaining = 10.0 + math.random() * 10.0
end

local function resetRespectDropOneCooldown()
    respectDropOneCooldownRemaining = 4.0
end

local function resetCombatCooldownDropCooldown()
    combatCooldownDropCooldownRemaining = combatCooldownDropCooldown or 10.0
end

function updateRespectDropCooldown(dt)
    if gameState ~= "battle" then return end
    if stageClearScreen or defeatScreen then return end

    local delta = dt or 0

    respectDropCooldownRemaining =
        math.max(
            0,
            (respectDropCooldownRemaining or 0) - delta
        )

    respectDropOneCooldownRemaining =
        math.max(
            0,
            (respectDropOneCooldownRemaining or 0) - delta
        )

    combatCooldownDropCooldownRemaining =
        math.max(
            0,
            (combatCooldownDropCooldownRemaining or 0) - delta
        )
end

function onEnemyKilledForRespectDrop(enemy)
    if gameState ~= "battle" then return false end
    if stageClearScreen or defeatScreen then return false end
    if not enemy or enemy.team ~= "enemy" then return false end
    if not battleCardHUD or not battleCardHUD.startCombatRespectDrop then return false end

    local x = enemy.x or (GAME_W or 2560) * 0.65
    local y = enemy.y or (GAME_H or 1440) * 0.50

    ------------------------------------------------
    -- COOLDOWN /2
    -- Co 10 sekund walki kolejny kill moze wyrzucic bonus.
    -- Jest niezalezny od RESPECT, wiec nie zabiera dropu +1/+3.
    ------------------------------------------------
    if
        (combatCooldownDropCooldownRemaining or 0) <= 0
        and battleCardHUD.startCombatCooldownDrop
    then
        local started =
            battleCardHUD:startCombatCooldownDrop(
                x + (GAME_W or 2560) * 0.012,
                y + (GAME_H or 1440) * 0.012
) == true

        if started then
            resetCombatCooldownDropCooldown()
            if playGameSound then playGameSound("coin_freers") end
        end
    end

    -- +3 ma pierwszenstwo, gdy oba cooldowny sa gotowe w tej samej chwili.
    -- +1 pozostaje wtedy gotowe i sprobuje przy kolejnym zabitym ENEMY.
    if (respectDropCooldownRemaining or 0) <= 0 then
        local started = battleCardHUD:startCombatRespectDrop(x, y, 3) == true
        if started then
            resetRespectDropCooldown()
            if playGameSound then playGameSound("coin_freers") end
            return true
        end
    end

    if (respectDropOneCooldownRemaining or 0) <= 0 then
        local started = battleCardHUD:startCombatRespectDrop(x, y, 1) == true
        if started then
            resetRespectDropOneCooldown()
            if playGameSound then playGameSound("coin_freers") end
            return true
        end
    end

    return false
end

function collectCombatRespectDrop(amount, sourceX, sourceY)
    amount = math.max(0, tonumber(amount) or 0)
    if amount <= 0 then return 0 end

    local before = respect or 0
    respect = math.min(respectMax or 15, before + amount)
    local gained = math.max(0, respect - before)

    if
        gained > 0
        and respectHUD
        and respectHUD.animateGain
    then
        respectHUD:animateGain(gained, sourceX, sourceY)
    end

    return gained
end

-- FREE: HERO 0 RESPECT.
-- Flaga czeka do zagrania nastepnej zwyklej fizycznej karty HERO.
nextHeroRespectFree = false

-- Koszty HERO nie sa juz duplikowane w Main.
-- Jedynym zrodlem prawdy jest HeroRoster.data[heroId].baseCost.



------------------------------------------------
-- COMBAT COOLDOWN /2
------------------------------------------------
function applyCombatCooldownHalf(unitType)
    if not unitType or not heroCooldownRemaining then
        return false
    end

    local remaining = heroCooldownRemaining[unitType] or 0
    if remaining <= 0 then
        return false
    end

    heroCooldownRemaining[unitType] =
        math.max(0, math.floor(remaining / 2))

    return true
end

function applyCombatCooldownHalfToAll(excludedHeroIds)
    local changed = 0
    excludedHeroIds = excludedHeroIds or {}

    for unitType, remaining in pairs(heroCooldownRemaining or {}) do
        if
            (remaining or 0) > 0
            and excludedHeroIds[unitType] ~= true
        then
            heroCooldownRemaining[unitType] =
                math.max(0, math.floor((remaining or 0) / 2))
            changed = changed + 1
        end
    end

    return changed
end

function updateRespect(dt)

    respect =
        math.min(
            respectMax,
            respect +
            respectRegenPerSecond * dt
        )
end


function getLivingHeroCopies(unitType)

    local count = 0

    for _, hero in ipairs(heroes or {}) do

        if
            hero
            and
            not hero.removed
            and
            not hero.dead
            and
            hero.summonType == unitType
        then

            count = count + 1
        end
    end

    return count
end


function getHeroRespectCost(unitType)

    -- FREE HERO 0 RESPECT nadpisuje koszt wszystkich kart HERO w rece.
    -- Po udanym zagraniu jednej zwyklej karty HERO flaga jest kasowana.
    if nextHeroRespectFree == true then
        return 0
    end

    ------------------------------------------------
    -- JEDNO ZRODLO PRAWDY:
    -- HeroRoster.data[unitType].baseCost
    --
    -- Koszt karty HERO jest staly i nie rosnie wraz
    -- z liczba zywych kopii. Nie uzywamy tutaj
    -- HeroRoster.getRespectCost(), bo ta funkcja
    -- zawiera stara progresje x2.
    ------------------------------------------------

    local info =
        HeroRoster
        and HeroRoster.data
        and HeroRoster.data[unitType]
        or nil

    if not info or info.baseCost == nil then
        -- Nieznany HERO nie moze przypadkiem stac sie darmowy.
        return math.huge
    end

    local cost = info.baseCost
    local className = getHeroDevelopmentClass and getHeroDevelopmentClass(unitType) or nil
    local up = className and getPermanentClassUpgrade and getPermanentClassUpgrade(className) or nil
    local reduction = up and (up.respectCostReduction or 0) or 0
    return math.max(1, cost - reduction)
end


function hasEnoughRespect(unitType)

    return
        respect >=
        getHeroRespectCost(
            unitType
        )
end


function spendRespect(unitType)

    local cost =
        getHeroRespectCost(
            unitType
        )

    if respect < cost then
        return false
    end

    respect =
        respect - cost

    return true
end


function updateHeroCooldowns(dt)

    dt = math.max(0, dt or 0)

    if (heroCooldownDisabledTimer or 0) > 0 then
        heroCooldownDisabledTimer =
            math.max(0,(heroCooldownDisabledTimer or 0) - dt)

        for unitType,_ in pairs(heroCooldownRemaining or {}) do
            heroCooldownRemaining[unitType] = 0
        end
        return
    end

    for unitType, remaining in pairs(
        heroCooldownRemaining
    ) do

        if remaining > 0 then

            heroCooldownRemaining[unitType] =
                math.max(
                    0,
                    remaining - dt
                )
        end
    end
end


function resetAllHeroCardCooldowns()

    for unitType, _ in pairs(
        heroCooldownRemaining
    ) do
        heroCooldownRemaining[unitType] = 0
    end

    return true
end


function isHeroReady(unitType)

    if (heroCooldownDisabledTimer or 0) > 0 then
        return true
    end

    return
        (
            heroCooldownRemaining[unitType]
            or
            0
        )
        <= 0
end


function startHeroCooldown(unitType)

    if (heroCooldownDisabledTimer or 0) > 0 then
        heroCooldownRemaining[unitType] = 0
        return
    end

    heroCooldownRemaining[unitType] =
        heroCooldownDuration[unitType]
        or
        0
end

testSebixButton = {
    unitType = "sebix",
    image = asset.button_sebix,
    x = GAME_W * 0.90,
    y = GAME_H * 0.10,
    scale = 0.60,
    radius = GAME_W * 0.045
}

testAlbertoButton = {
    unitType = "alberto",
    image = asset.button_alberto,
    x = GAME_W * 0.82,
    y = GAME_H * 0.10,
    scale = 0.60,
    radius = GAME_W * 0.045
}

testChudyButton = {
    unitType = "chudy",
    image = asset.button_chudy,
    x = GAME_W * 0.72,
    y = GAME_H * 0.10,
    scale = 0.60,
    radius = GAME_W * 0.045
}

testKrakowiakButton = {
    unitType = "krakowiak",
    image = asset.button_krakowiak,
    x = GAME_W * 0.62,
    y = GAME_H * 0.10,
    scale = 0.60,
    radius = GAME_W * 0.045
}


testWariatButton = {
    unitType = "wariat",
    image = asset.button_wariat,
    x = GAME_W * 0.52,
    y = GAME_H * 0.10,
    scale = 0.60,
    radius = GAME_W * 0.045
}


testOjciecButton = {
    unitType = "ojciec",
    image = asset.button_ojciec,
    x = GAME_W * 0.42,
    y = GAME_H * 0.10,
    scale = 0.60,
    radius = GAME_W * 0.045
}


testMariaButton = {
    unitType = "maria",
    image = asset.button_maria,
    x = GAME_W * 0.32,
    y = GAME_H * 0.10,
    scale = 0.60,
    radius = GAME_W * 0.045
}


testFrancoButton = {
    unitType = "franco",
    image = asset.franco_idle_01,
    x = GAME_W * 0.22,
    y = GAME_H * 0.10,
    scale = 0.60,
    radius = GAME_W * 0.045
}


testSashaButton = {
    unitType = "sasha",
    image = asset.button_sasha,
    x = GAME_W * 0.12,
    y = GAME_H * 0.10,
    scale = 0.60,
    radius = GAME_W * 0.045
}


testSzajbaButton = {
    unitType = "szajba",
    image = asset.button_szajba,
    x = GAME_W * 0.04,
    y = GAME_H * 0.10,
    scale = 0.60,
    radius = GAME_W * 0.045
}

------------------------------------------------
-- NOWY SYSTEM 6 SLOTOW HERO
------------------------------------------------

function spawnHeroFromBattleButton(unitType, deckCard)

    -- Liczymy cala tablice HERO przed kliknieciem. To jest odporniejsze
    -- niz sprawdzanie summonType i daje pewny sygnal, czy spawnTest* faktycznie
    -- dodal nowa jednostke do areny.
    local beforeCount = #(heroes or {})

    if unitType == "sebix" then
        spawnTestSebix()
    elseif unitType == "alberto" then
        spawnTestAlberto()
    elseif unitType == "chudy" then
        spawnTestChudy()
    elseif unitType == "krakowiak" then
        spawnTestKrakowiak()
    elseif unitType == "wariat" then
        spawnTestWariat()
    elseif unitType == "ojciec" then
        spawnTestOjciec()
    elseif unitType == "maria" then
        spawnTestMaria()
    elseif unitType == "anna" then
        spawnTestAnna()
    elseif unitType == "franco" then
        spawnTestFranco()
    elseif unitType == "sasha" then
        spawnTestSasha()
    elseif unitType == "szajba" then
        spawnTestSzajba()
    elseif unitType == "jobless" then
        spawnTestJobless()
    else
        return false
    end

    local afterCount = #(heroes or {})

    local spawned =
        afterCount > beforeCount

    if
        spawned
        and deckCard
        and deckCard.kind == "hero"
    then
        -- Standardowa karta HERO tworzy jedna jednostke.
        -- Zapamietujemy dokladnie, ktora fizyczna karta ja utworzyla.
        local hero =
            heroes[afterCount]

        if hero then
            hero._deckCardUID = deckCard.uid
            hero._deckCardId = deckCard.id
            hero._deckReturnedOnDeath = false
            if applyPermanentClassStatsToHero then
                applyPermanentClassStatsToHero(hero)
            end

            if achievementManager then
                achievementManager:recordHeroSpawned(unitType,hero._deckCardUID)
                achievementManager:evaluateLiveConditions(heroes)
            end
        end
    end

    ------------------------------------------------
    -- PENDING NEXT HERO COMBO
    --
    -- +2 NEXT HERO i X2 NEXT HERO sa uniwersalne:
    -- dzialaja na DOWOLNA nastepna karte HERO.
    --
    -- Kolejnosc jest celowo:
    --     (bazowa liczba + dodatki) * mnoznik
    --
    -- Czyli gdy obie karty czekaja:
    --     (1 + 2) * 2 = 6 HERO
    --
    -- Pierwsza, glowna jednostka juz powstala powyzej,
    -- dlatego tutaj tworzymy tylko brakujace darmowe kopie.
    ------------------------------------------------
    if
        spawned
        and deckCard
        and deckCard.kind == "hero"
        and createBlueHero
    then
        local baseCopies = 1
        local extraCopies =
            math.max(
                0,
                math.floor(
                    deckCard._pendingExtraCopies or 0
                )
            )

        local multiplier =
            deckCard._pendingHeroMultiplier or 1

        local totalCopies =
            math.max(
                1,
                (baseCopies + extraCopies)
                * multiplier
            )

        local freeCopies =
            math.max(
                0,
                totalCopies - 1
            )

        for i = 1, freeCopies do
            createBlueHero(
                unitType
            )
        end
    end

    ------------------------------------------------
    -- IZZY: HERO ENTRY SHOUT
    -- Dokladnie RAZ na zagranie fizycznej karty HERO.
    -- +2 moze stworzyc 3 jednostki, ale Izzy nadal krzyczy raz.
    ------------------------------------------------
    if
        spawned
        and deckCard
        and deckCard.kind == "hero"
        and izzy
        and izzy.heroEntryShout
    then
        izzy:heroEntryShout(
            unitType
        )
    end

    if
        spawned
        and deckCard
        and deckCard.kind == "hero"
        and nextHeroRespectFree == true
    then
        nextHeroRespectFree = false
    end

    return spawned
end



------------------------------------------------
-- TEAM CARD #2: NA WARIATA!
-- Gdy Izzy zostaje sam, karta przywoluje 5 ROZNYCH losowych HERO.
-- To sa darmowe posilki z TEAM card: nie pobieraja Respect i nie
-- uruchamiaja cooldownow zwyklych kart HERO.
------------------------------------------------

------------------------------------------------
-- GLOBAL ENEMY STUN
-- Wspolny stun dla wszystkich klas enemy, takze ranged.
------------------------------------------------

-- TACTICAL STUN jest oknem czasowym calej areny, nie tylko efektem
-- nalozonym jednorazowo na ENEMY obecnych w chwili zagrania karty.
-- Dzieki temu kazdy ENEMY wypuszczony z bramy w ciagu tych 25 s
-- od razu dostaje STUN na pozostaly czas karty. Scheduler fal jest w tym czasie zatrzymany.
tacticalGlobalStunTimer = tacticalGlobalStunTimer or 0

function updateTacticalGlobalStunWindow(dt)
    tacticalGlobalStunTimer = math.max(
        0,
        (tacticalGlobalStunTimer or 0) - (dt or 0)
    )
    tacticalWallTimer = math.max(0,(tacticalWallTimer or 0)-(dt or 0))
    tacticalArtilleryTimer = math.max(0,(tacticalArtilleryTimer or 0)-(dt or 0))
    tacticalBloodStreetTimer = math.max(0,(tacticalBloodStreetTimer or 0)-(dt or 0))
    tacticalNoMercyTimer = math.max(0,(tacticalNoMercyTimer or 0)-(dt or 0))
    tacticalBinAttackTimer = math.max(0,(tacticalBinAttackTimer or 0)-(dt or 0))
end

function isEnemyGloballyStunned(enemy)
    return enemy and (enemy.globalStunTimer or 0) > 0
end


function applyGlobalEnemyStun(enemy, duration)

    if not enemy then
        return false
    end

    duration = math.max(duration or 0, 0)

    enemy.globalStunTimer = math.max(
        enemy.globalStunTimer or 0,
        duration
    )

    enemy.stunned = true
    enemy.stunTimer = math.max(
        enemy.stunTimer or 0,
        duration
    )

    enemy.target = nil
    enemy.isMoving = false
    enemy.vx = 0
    enemy.vy = 0
    enemy.velocityX = 0
    enemy.velocityY = 0

    if enemy.attackTimer then
        enemy.attackTimer = math.max(enemy.attackTimer, 0)
    end

    if enemy.state and enemy.state ~= "dead" then
        enemy.state = "idle"
    end

    return true
end


function updateGlobalEnemyStun(enemy, dt)

    if not enemy then
        return false
    end

    local timer = enemy.globalStunTimer or 0

    if timer <= 0 then
        enemy.globalStunTimer = 0
        return false
    end

    timer = math.max(0, timer - dt)
    enemy.globalStunTimer = timer

    enemy.stunned = timer > 0
    enemy.stunTimer = timer
    enemy.target = nil
    enemy.isMoving = false
    enemy.vx = 0
    enemy.vy = 0
    enemy.velocityX = 0
    enemy.velocityY = 0

    if enemy.state and enemy.state ~= "dead" then
        enemy.state = "idle"
    end

    return timer > 0
end


function drawEnemyGlobalStunIndicator(enemy)
    -- Celowo puste: TACTICAL STUN ma jeden wspolny napis na srodku ekranu.
end


function drawTacticalGlobalStunOverlay()
    local timer = tacticalGlobalStunTimer or 0
    if timer <= 0 then
        return
    end

    -- Pokazujemy jeden duzy impuls raz na sekunde:
    -- STUN 25, STUN 24, ... Bez tekstu nad kazdym ENEMY.
    local second = math.max(1, math.ceil(timer))
    local phase = second - timer

    -- Krotki blysk na poczatku kazdej sekundy.
    local flashDuration = 0.34
    if phase < 0 or phase > flashDuration then
        return
    end

    local p = math.max(0, math.min(1, phase / flashDuration))
    local alpha = 255 * math.sin(math.pi * p)
    local scalePulse = 0.92 + 0.14 * math.sin(math.pi * p)

    pushStyle()
    font("VCROSDMono")
    textMode(CENTER)
    fontSize(220 * scalePulse)

    local x = GAME_W * 0.5
    local y = GAME_H * 0.53
    local label = "STUN " .. tostring(second)

    -- Jak STAGE CLEAR: gruby kontur + kolor glowny.
    local o = 6
    fill(255,255,255,alpha)
    text(label,x-o,y)
    text(label,x+o,y)
    text(label,x,y-o)
    text(label,x,y+o)

    -- Kolor STUN: pomaranczowy.
    fill(255,135,25,alpha)
    text(label,x,y)

    popStyle()
end


------------------------------------------------
-- BLUE CARD: CEGLANKA / KRWAWY DESZCZ
-- 4 sekundy, 6 przedmiotow/s, prawa polowa areny.
-- Cegly i butelki spadaja pionowo z gory.
------------------------------------------------

function getBloodRainTargets()
    local result = {}
    local minX = GAME_W * 0.50

    -- Bombardowanie nie siega za linie wejscia ENEMY.
    -- StageLayout.combatRightX = poczatek normalnej akcji na arenie.
    local maxX =
        (
            StageLayout
            and StageLayout.combatRightX
        )
        or
        GAME_W * 0.80

    for _, enemy in ipairs(enemies or {}) do
        local x =
            enemy
            and (enemy.x or 0)
            or 0

        if
            enemy
            and not enemy.removed
            and enemy.isAlive
            and enemy:isAlive()
            and x >= minX
            and x <= maxX
        then
            table.insert(result, enemy)
        end
    end

    return result
end


function createBloodRainBrick(target)
    if not target then return nil end

    local damage =
        (izzy and izzy.brickDamage)
        or 12

    local impactX = target.x or GAME_W * 0.75
    local impactY = (target.y or GAME_H * 0.25) + GAME_H * 0.045
    local startY = GAME_H + math.random(70, 210)

    local brick = Brick(
        impactX,
        startY,
        target,
        izzy,
        damage
    )

    -- Pionowy spadek. Zamrazamy kolumne celu z chwili zrzutu.
    brick.x = impactX
    brick.y = startY
    brick.startX = impactX
    brick.startY = startY
    brick.targetX = impactX
    brick.targetY = impactY
    brick.timer = 0
    brick.flightTime = 0.48 + math.random() * 0.18
    brick.arcHeight = 0
    brick.rotationSpeed = (math.random(0,1) == 0 and -1 or 1) * (620 + math.random() * 260)

    -- Brick normalnie sledzi target. W deszczu ma leciec pionowo.
    brick.updateTargetPosition = function(self)
        -- celowo puste
    end

    brick.bloodRainProjectile = true

    table.insert(bricks, brick)
    return brick
end


function createBloodRainBottle(target)
    if not target then return nil end

    local damage =
        (izzy and izzy.bottleDamage)
        or 10

    local impactX = target.x or GAME_W * 0.75
    local impactY = (target.y or GAME_H * 0.25) + GAME_H * 0.025
    local startY = GAME_H + math.random(70, 210)

    local bottle = Bottle(
        izzy,
        target,
        damage
    )

    bottle.x = impactX
    bottle.y = startY
    bottle.startX = impactX
    bottle.startY = startY
    bottle.targetX = impactX
    bottle.targetY = impactY
    bottle.flightTimer = 0
    bottle.flightDuration = 0.46 + math.random() * 0.20
    bottle.arcHeight = 0
    bottle.facing = (math.random(0,1) == 0) and -1 or 1
    bottle.rotationSpeed = 760 + math.random() * 320
    bottle.bloodRainProjectile = true

    -- Bottle normalnie sledzi ruchomy cel. Tu zrzut jest pionowy
    -- w kolumnie zapamietanej w chwili spawnu.
    bottle.updateFlight = function(self, dt)
        self.flightTimer = self.flightTimer + dt

        local progress = math.min(
            self.flightTimer / self.flightDuration,
            1
        )

        self.rotation =
            self.rotation
            + self.rotationSpeed * dt * self.facing

        self.x = self.startX
        self.y =
            self.startY
            + (self.targetY - self.startY) * progress

        if progress >= 1 then
            self.x = self.targetX
            self.y = self.targetY
            self:hit()
        end
    end

    table.insert(bottles, bottle)
    return bottle
end


function rebuildBloodRainTargetCycle()
    if not bloodRainState then
        return 0
    end

    bloodRainState.targetCycle = getBloodRainTargets()
    bloodRainState.targetCycleIndex = 1

    return #bloodRainState.targetCycle
end


function getNextBloodRainTarget()
    if not bloodRainState then
        return nil
    end

    local cycle = bloodRainState.targetCycle or {}
    local index = bloodRainState.targetCycleIndex or 1

    -- Po przejsciu calej listy budujemy ja od nowa z aktualnie
    -- zywych przeciwnikow na prawej polowie areny.
    if index > #cycle then
        if rebuildBloodRainTargetCycle() <= 0 then
            return nil
        end

        cycle = bloodRainState.targetCycle
        index = bloodRainState.targetCycleIndex
    end

    -- Jesli ktos zginal pomiedzy kolejnymi zrzutami, pomijamy go.
    local safety = 0
    while safety < 64 do
        safety = safety + 1

        local target = cycle[index]

        if
            target
            and not target.removed
            and target.isAlive
            and target:isAlive()
            and (target.x or 0) >= GAME_W * 0.50
            and
            (
                (target.x or 0)
                <=
                (
                    (
                        StageLayout
                        and StageLayout.combatRightX
                    )
                    or GAME_W * 0.80
                )
            )
        then
            bloodRainState.targetCycleIndex = index + 1
            return target
        end

        index = index + 1

        if index > #cycle then
            if rebuildBloodRainTargetCycle() <= 0 then
                return nil
            end

            cycle = bloodRainState.targetCycle
            index = bloodRainState.targetCycleIndex
        end
    end

    return nil
end


function spawnBloodRainProjectile()
    local target =
        getNextBloodRainTarget()

    if not target then
        return false
    end

    -- Nowa karta NA BUTELKI:
    -- bez cegiel, tylko butelki.
    return
        createBloodRainBottle(
            target
        )
        ~= nil
end


function startBloodRain()
    bloodRainState = {
        timeLeft = 10.0,
        spawnInterval = 1.0 / 5.0,
        spawnTimer = 0,
        spawned = 0,
        maxProjectiles = 50,
        targetCycle = {},
        targetCycleIndex = 1
    }

    rebuildBloodRainTargetCycle()

    return true
end
function updateBloodRain(dt)
    if not bloodRainState then
        return
    end

    bloodRainState.timeLeft =
        math.max(
            0,
            (bloodRainState.timeLeft or 0) - dt
        )

    bloodRainState.spawnTimer =
        (bloodRainState.spawnTimer or 0) - dt

    while
        bloodRainState.spawnTimer <= 0
        and bloodRainState.timeLeft > 0
        and (bloodRainState.spawned or 0) < (bloodRainState.maxProjectiles or 50)
    do
        if spawnBloodRainProjectile() then
            bloodRainState.spawned =
                (bloodRainState.spawned or 0) + 1
        end

        bloodRainState.spawnTimer =
            bloodRainState.spawnTimer
            + (bloodRainState.spawnInterval or (1.0 / 5.0))
    end

    if bloodRainState.timeLeft <= 0 then
        bloodRainState = nil
    end
end


function findArtilleryOwner()
    for _, hero in ipairs(heroes or {}) do
        if hero and not hero.removed and hero.isAlive and hero:isAlive() and hero.unitType == "franco" then
            return hero
        end
    end

    if izzy and not izzy.removed and izzy.isAlive and izzy:isAlive() then
        return izzy
    end

    return {
        x = GAME_W * 0.78,
        y = GAME_H * 1.05
    }
end


function rebuildArtilleryTargetCycle()
    if not artilleryRainState then
        return 0
    end

    artilleryRainState.targetCycle = getBloodRainTargets()
    artilleryRainState.targetCycleIndex = 1

    return #artilleryRainState.targetCycle
end


function getNextArtilleryTarget()
    if not artilleryRainState then
        return nil
    end

    local cycle = artilleryRainState.targetCycle or {}
    local index = artilleryRainState.targetCycleIndex or 1

    if index > #cycle then
        if rebuildArtilleryTargetCycle() <= 0 then
            return nil
        end

        cycle = artilleryRainState.targetCycle
        index = artilleryRainState.targetCycleIndex
    end

    local safety = 0
    while safety < 64 do
        safety = safety + 1

        local target = cycle[index]

        if
            target
            and not target.removed
            and target.isAlive
            and target:isAlive()
            and (target.x or 0) >= GAME_W * 0.50
            and
            (
                (target.x or 0)
                <=
                (
                    (
                        StageLayout
                        and StageLayout.combatRightX
                    )
                    or GAME_W * 0.80
                )
            )
        then
            artilleryRainState.targetCycleIndex = index + 1
            return target
        end

        index = index + 1

        if index > #cycle then
            if rebuildArtilleryTargetCycle() <= 0 then
                return nil
            end

            cycle = artilleryRainState.targetCycle
            index = artilleryRainState.targetCycleIndex
        end
    end

    return nil
end


function createArtilleryBertha(target)
    if not target then return nil end
    if not BigBertha then return nil end

    local damage = 16
    local owner = findArtilleryOwner()

    if owner and owner.aoeDamage then
        damage = owner.aoeDamage
    elseif owner and owner.bottleDamage then
        damage = math.max(16, owner.bottleDamage)
    end

    local scatterX = math.random(-70, 70)
    local artilleryMaxX =
        (
            StageLayout
            and StageLayout.combatRightX
        )
        or GAME_W * 0.80

    local impactX =
        math.max(
            GAME_W * 0.50,
            math.min(
                artilleryMaxX,
                (target.x or GAME_W * 0.75)
                + scatterX
            )
        )
    local impactY = (target.y or GAME_H * 0.25) + GAME_H * 0.020
    local startY = GAME_H + math.random(150, 300)
    local fakeOwner = {
        x = impactX,
        y = startY - GAME_H * 0.045
    }

    local bertha = BigBertha(fakeOwner, impactX, impactY, enemies, damage)
    bertha.x = impactX
    bertha.y = startY
    bertha.startX = impactX
    bertha.startY = startY
    bertha.targetX = impactX
    bertha.targetY = impactY
    bertha.flightTimer = 0
    bertha.flightDuration = 0.58 + math.random() * 0.16
    bertha.arcHeight = 0
    bertha.rotationSpeed = 560 + math.random() * 220
    bertha.owner = owner or fakeOwner
    bertha.artilleryProjectile = true

    ------------------------------------------------
    -- ARTYLERIA BOSS CARD:
    -- 33% szansy na zwykly STUN 1 s dla kazdego ENEMY
    -- trafionego wybuchem. Nie uzywamy globalStunTimer,
    -- wiec nie uruchamiamy starego zoltego stalego "STUN".
    ------------------------------------------------
    local baseExplode =
        bertha.explode

    bertha.explode =
        function(self)
            if self.didDamage then
                return
            end

            local stunnedCandidates = {}

            if
                not self.safeReflection
                and not self.damageHeroes
            then
                for _, enemy in ipairs(self.enemies or {}) do
                    if
                        enemy
                        and enemy.isAlive
                        and enemy:isAlive()
                        and enemy.team == "enemy"
                    then
                        local dx =
                            math.abs(
                                (enemy.x or 0)
                                - (self.x or 0)
                            )

                        local dy =
                            math.abs(
                                (enemy.y or 0)
                                - (self.y or 0)
                            )

                        if
                            dx <= (self.radiusX or 0)
                            and dy <= (self.radiusY or 0)
                        then
                            table.insert(
                                stunnedCandidates,
                                enemy
                            )
                        end
                    end
                end
            end

            baseExplode(
                self
            )

            for _, enemy in ipairs(stunnedCandidates) do
                if
                    enemy
                    and not enemy.removed
                    and enemy.isAlive
                    and enemy:isAlive()
                    and math.random() < 0.33
                then
                    if
                        statusSystem
                        and statusSystem.applyStun
                    then
                        statusSystem:applyStun(
                            enemy,
                            {
                                duration = 1.0
                            },
                            self.owner
                        )
                    else
                        enemy.stunTimer =
                            math.max(
                                enemy.stunTimer or 0,
                                1.0
                            )
                    end
                end
            end
        end

    table.insert(bigBerthas, bertha)
    return bertha
end


function spawnArtilleryProjectile()
    local target = getNextArtilleryTarget()
    if not target then
        return false
    end

    return createArtilleryBertha(target) ~= nil
end


function startArtilleryRain()
    artilleryRainState = {
        timeLeft = 10.0,
        spawnInterval = 1.0 / 4.0,
        spawnTimer = 0,
        spawned = 0,
        maxProjectiles = 40,
        targetCycle = {},
        targetCycleIndex = 1
    }

    rebuildArtilleryTargetCycle()
    return true
end


function updateArtilleryRain(dt)
    if not artilleryRainState then
        return
    end

    artilleryRainState.timeLeft = math.max(0, (artilleryRainState.timeLeft or 0) - dt)
    artilleryRainState.spawnTimer = (artilleryRainState.spawnTimer or 0) - dt

    while artilleryRainState.spawnTimer <= 0
      and artilleryRainState.timeLeft > 0
      and (artilleryRainState.spawned or 0) < (artilleryRainState.maxProjectiles or 40)
    do
        if spawnArtilleryProjectile() then
            artilleryRainState.spawned = (artilleryRainState.spawned or 0) + 1
        end

        artilleryRainState.spawnTimer = artilleryRainState.spawnTimer + (artilleryRainState.spawnInterval or (1.0 / 4.0))
    end

    if artilleryRainState.timeLeft <= 0 then
        artilleryRainState = nil
    end
end


------------------------------------------------
-- BLUE: SMIETNIK OGNIA
------------------------------------------------

-- Aktualne obrazenia Berthy Franco razem z rozwojem RANGED (BUILD,
-- zlote karty areny, +5/+10, ALL DAMAGE). Bez losowego HIT X2.
function getFrancoBerthaDamage()
    local base = 16
    for _, hero in ipairs(heroes or {}) do
        if (hero.unitType == "franco" or hero.summonType == "franco") and hero.aoeDamage then
            base = hero.aoeDamage
            break
        end
    end
    local amount = math.max(20, base) -- BigBertha zawsze zadaje min. 20

    local fx = rangedCardEffects
    if fx then
        if (fx.damage10Timer or 0) > 0 then amount = amount + 10 * (fx.damage10Power or 1) end
        if (fx.damage20Timer or 0) > 0 then amount = amount + 20 * (fx.damage20Power or 1) end
        if (fx.damage25Timer or 0) > 0 or (fx.heavyFireTimer or 0) > 0 then
            amount = amount * (1 + 0.25 * (fx.damage25Power or 1))
        end
    end

    local upgrade = getPermanentClassUpgrade and getPermanentClassUpgrade("ranged")
    if upgrade then
        local flat = permanentClassUpgrades and permanentClassUpgrades.ranged
            and (permanentClassUpgrades.ranged.flatDamage or 0) or 0
        amount = (amount + flat) * (upgrade.damageMultiplier or 1)
    end
    if getArenaSequentialDamageFlat then
        amount = amount + (getArenaSequentialDamageFlat("ranged") or 0)
    end
    amount = amount * (allDamagePermanentMultiplier or 1)
    return math.max(1, math.floor(amount + 0.5))
end

-- Wrogi smietnik: trafienie = centrum Berthy (tier), pula = obszar Berthy x2.
function getEnemyBinDamage()
    local cfg = PACKAGE_SETTINGS
    local tier = math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
    local scale = PackageDirector and PackageDirector.getDamageScale
        and PackageDirector:getDamageScale() or 1
    local hit = math.floor(cfg.berthaCenter[tier] * scale + 0.5)
    local pool = math.floor(cfg.berthaArea[tier] * cfg.binPoolFactor * scale + 0.5)
    return hit, pool
end

function spawnBurningBinNow(side, damageMultiplier)
    if not BurningBin then
        return false
    end

    side = side or "hero"
    local damageScale = math.max(0, tonumber(damageMultiplier) or 1)

    local bin = nil

    if side == "enemy" then
        bin = BurningBin(
            heroes,
            {
                team = "enemy_effect",
                targetTeam = "hero",
                direction = -1,
                mode = "enemy_ram",
                maxCarry = 4,
                carryDamage = math.floor(40 * damageScale + 0.5),
                returnTargets = enemies,
                directDamage = math.floor(30 * damageScale + 0.5),
                aoeDamage = 18
            }
        )
        -- Nowe zasady: tier juz jest w tabeli Berthy, damageMultiplier pomijamy.
        local hit, pool = getEnemyBinDamage()
        bin.carryDamage = hit
        bin.directDamage = hit
        bin.explosionPool = pool
        bin.poolRadiusScale = PACKAGE_SETTINGS.binRadiusScale
    else
        bin = BurningBin(
            enemies,
            {
                team = "hero_effect",
                targetTeam = "enemy",
                direction = 1,

                -- HERO SMIETNIK: taranuje przeciwnikow i jedzie do bramy.
                -- Nie wybucha przy pierwszym kontakcie.
                mode = "hero_ram",
                maxCarry = 4,
                carryDamage = 40,
                gateDamage = 60,
                gateTarget = gate,
                -- Trafienie = aktualna Bertha Franco, pula = x2, zasieg x1.5.
                copyFrancoBertha = true,
                minHit = PACKAGE_SETTINGS.heroBinMinHit,
                poolRadiusScale = PACKAGE_SETTINGS.binRadiusScale
            }
        )
    end

    table.insert(burningBins, bin)
    return true
end


function queueBurningBins(count, delayBetween, side)
    count = math.max(1, math.floor(count or 1))
    delayBetween = delayBetween or 0.45
    side = side or "hero"

    local spawned = false

    for i = 1, count do
        if i == 1 then
            spawned = spawnBurningBinNow(side) or spawned
        else
            table.insert(
                burningBinSpawnQueue,
                {
                    timer = delayBetween * (i - 1),
                    side = side
                }
            )
        end
    end

    return spawned or count > 1
end


-- Kilka osobnych salw SMIETNIKOW przed fala.
-- Kazdy burst ma: count, at (sekundy od startu ostrzezenia), between.
function queueBurningBinBursts(bursts, side)
    side = side or "enemy"

    for _, burst in ipairs(bursts or {}) do
        local count = math.max(0, math.floor(tonumber(burst.count) or 0))
        local at = math.max(0, tonumber(burst.at) or 0)
        local between = math.max(0.05, tonumber(burst.between) or 0.35)

        for i = 1, count do
            local timer = at + between * (i - 1)
            if timer <= 0 then
                spawnBurningBinNow(side)
            else
                table.insert(
                    burningBinSpawnQueue,
                    {
                        timer = timer,
                        side = side
                    }
                )
            end
        end
    end
end


function queueBurningBinsRandom(count, minDelay, maxDelay, side)
    count = math.max(1, math.floor(count or 1))
    minDelay = tonumber(minDelay) or 0.45
    maxDelay = tonumber(maxDelay) or 1.25
    if maxDelay < minDelay then maxDelay = minDelay end
    side = side or "enemy"

    -- Pierwszy smietnik nie wyskakuje w tej samej klatce co spawn grupy.
    -- Kazdy kolejny dostaje losowy dodatkowy odstep, zeby trzy BINS
    -- pojawialy sie podczas aktywnej walki, a nie jako osobna fala.
    local t = minDelay + math.random() * (maxDelay - minDelay)
    for _=1,count do
        table.insert(
            burningBinSpawnQueue,
            {
                timer = t,
                side = side
            }
        )
        t = t + minDelay + math.random() * (maxDelay - minDelay)
    end
end


function updateBurningBinSpawns(dt)
    for i = #burningBinSpawnQueue, 1, -1 do
        local item = burningBinSpawnQueue[i]
        item.timer = (item.timer or 0) - dt

        if item.timer <= 0 then
            spawnBurningBinNow(item.side or "hero")
            table.remove(burningBinSpawnQueue, i)
        end
    end
end


function updateBurningBins(dt)
    updateBurningBinSpawns(dt)

    for _, bin in ipairs(burningBins or {}) do
        if bin and not bin.removed then
            bin:update(dt)
        end
    end
end


------------------------------------------------
-- BLUE CARDS - TEST MODE
------------------------------------------------

function createBlueHero(heroId)

    local hero = nil

    -- BLUE cards omijaja zwykly koszt RESPECT, cooldown HERO
    -- i standardowy limit kopii. Sama BLUE card placi juz 5 RESPECT.
    if heroId == "sebix" then
        hero = Sebix()

    elseif heroId == "alberto" then
        hero = Alberto()

    elseif heroId == "chudy" then
        hero = Chudy()

    elseif heroId == "krakowiak" then
        hero = Krakowiak()

    elseif heroId == "wariat" then
        hero = Wariat()

    elseif heroId == "ojciec" then
        hero = Ojciec()

    elseif heroId == "maria" then
        hero = Maria()

    elseif heroId == "anna" then
        hero = Anna()

    elseif heroId == "franco" then
        hero = Franco()

    elseif heroId == "sasha" then
        hero = Sasha()

    elseif heroId == "szajba" then
        hero = Szajba()

    elseif heroId == "jobless" then
        hero = Jobless()
    end

    if not hero then
        return nil
    end

    hero.y =
        GAME_H
        *
        (
            0.20
            +
            math.random() * 0.17
        )

    hero.summonType =
        heroId

    -- Sasha korzysta z naturalnej pozycji obronnej.
    if heroId == "sasha" then
        hero.defenseY =
            hero.y
    end

    -- BLUE summon nie jest powiazany z normalna karta HERO,
    -- wiec nie trafia do HERO DEAD/discard po smierci.
    hero._deckCardUID = nil
    hero._deckCardId = nil
    hero._deckReturnedOnDeath = nil

    if applyPermanentClassStatsToHero then
        applyPermanentClassStatsToHero(hero)
    end

    table.insert(
        heroes,
        hero
    )

    signalHeroReinforcement(
        hero
    )

    if achievementManager then
        achievementManager:recordHeroSpawned(heroId,nil)
        achievementManager:evaluateLiveConditions(heroes)
    end

    return hero
end


function spawnBlueHeroCopies(heroId,copies)

    copies =
        math.max(
            1,
            math.floor(
                copies or 1
            )
        )

    local spawned = 0

    for i = 1, copies do

        local hero =
            createBlueHero(
                heroId
            )

        if hero then
            spawned =
                spawned + 1
        end
    end

    return spawned == copies
end


function spawnRandomRunHeroCopies(count)

    local amount =
        math.max(
            0,
            math.floor(
                tonumber(count)
                or 0
            )
        )

    if amount <= 0 then
        return false
    end

    local pool = {}

    ------------------------------------------------
    -- Losujemy tylko z HERO wybranych do aktualnego runu.
    ------------------------------------------------
    if
        selectedBattleHeroDeck
        and
        #selectedBattleHeroDeck > 0
    then
        for _,id in ipairs(selectedBattleHeroDeck) do
            table.insert(pool,id)
        end
    elseif
        selectedBattleHeroes
        and
        #selectedBattleHeroes > 0
    then
        for _,id in ipairs(selectedBattleHeroes) do
            table.insert(pool,id)
        end
    end

    if #pool <= 0 then
        return false
    end

    local spawned = 0

    for i=1,amount do
        local heroId =
            pool[
                math.random(
                    1,
                    #pool
                )
            ]

        if createBlueHero(heroId) then
            spawned = spawned + 1
        end
    end

    return spawned > 0
end


function resetLivingHeroHP()

    local hasLivingHero = false
    local changed = false

    for _,hero in ipairs(heroes or {}) do
        if
            hero
            and hero.unitType ~= "izzy"
            and not hero.removed
            and hero.isAlive
            and hero:isAlive()
            and hero.maxHP
        then
            hasLivingHero = true

            local beforeHP = math.max(0,tonumber(hero.hp) or 0)
            local maxHP = math.max(beforeHP,tonumber(hero.maxHP) or beforeHP)
            hero.hp = maxHP

            local gained = math.max(0,maxHP-beforeHP)
            if gained > 0 then
                changed = true
                if combatText then
                    combatText:add(
                        hero.x or 0,
                        (hero.y or 0) + GAME_H*0.075,
                        "+" .. tostring(math.floor(gained+0.5)) .. " HP",
                        "healBurst"
                    )
                end
            end
        end
    end

    -- Karta jest legalna, gdy na arenie istnieje przynajmniej jeden zywy HERO.
    -- Pozwala to normalnie zuzyc RESET HP nawet jesli wszyscy akurat maja full HP.
    return hasLivingHero
end


function activateBlueCard(cardId, sourceX, sourceY, pendingExtraCopies, effectPowerMultiplier, effectTimerMultiplier)
    effectPowerMultiplier = effectPowerMultiplier or 1
    effectTimerMultiplier = effectTimerMultiplier or 1

    local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[cardId] or nil
    if not def then return false end

    if
        cardId == "free_izzy_hp_50"
        or cardId == "free_izzy_hp_100"
    then
        if izzy and izzy.isAlive and izzy:isAlive() then

            local healAmount =
                cardId == "free_izzy_hp_100"
                and 100
                or 50

            local beforeHP =
                izzy.hp or 0

            local maxHP =
                izzy.maxHP
                or beforeHP

            izzy.hp =
                math.min(
                    maxHP,
                    beforeHP + healAmount
                )

            local gained =
                math.max(
                    0,
                    (izzy.hp or 0) - beforeHP
                )

            if
                gained > 0
                and stageHUD
                and stageHUD.animateIzzyHealGain
            then
                stageHUD:animateIzzyHealGain(
                    gained,
                    sourceX or GAME_W * 0.50,
                    sourceY or GAME_H * 0.16,
                    "+"
                    ..
                    tostring(
                        math.floor(
                            gained + 0.5
                        )
                    )
                    ..
                    " HP"
                )
            end

            return true
        end

        return false
    end

    -- NOWE FREE SMIETNIKI: jedna kopia karty na arene.
    if cardId == "free_bin_x1" then
        return queueBurningBins(1, 0.45)
    end

    if cardId == "free_bin_x2" then
        -- Pierwszy od razu, drugi dokladnie po 2 sekundach.
        return queueBurningBins(2, 2.0)
    end

    -- V45: FREE +3/+5/+8 RESPECT - napis "+N RSP" leci z karty do tablicy.
    local freeRespectGain = ({free_respect_3=3, free_respect_5=5, free_respect_8=8})[cardId]
    if freeRespectGain then
        local before = respect or 0
        respect = math.min(respectMax or 15, before + freeRespectGain)
        local gained = math.max(0, respect - before)
        if gained > 0 and respectHUD and respectHUD.animateCardGain then
            respectHUD:animateCardGain(gained, sourceX, sourceY)
        end
        return true
    end

    if cardId == "free_cooldown_reset" then
        heroCooldownDisabledTimer =
            10.0 * math.max(1,tonumber(effectTimerMultiplier) or 1)
        resetAllHeroCardCooldowns()
        return true
    end

    if cardId == "free_quick_street" then
        return spawnRandomRunHeroCopies(1)
    end

    if cardId == "free_plus_hero_2" then
        return spawnRandomRunHeroCopies(2)
    end

    if cardId == "free_plus_hero_3" then
        return spawnRandomRunHeroCopies(3)
    end

    if cardId == "free_reset_hero_hp" then
        return resetLivingHeroHP()
    end

    if cardId == "free_next_hero_zero" then
        nextHeroRespectFree = true
        return true
    end

    if
        cardId == "free_arena_damage_plus5"
        or cardId == "free_arena_damage_plus10"
        or cardId == "free_arena_hp_plus10"
        or cardId == "free_arena_support_plus5"
        or cardId == "free_arena_bleed_plus5"
        or cardId == "free_arena_damage_x15"
        or cardId == "free_arena_hp_x15"
        or cardId == "free_arena_attack_speed_x125"
        or cardId == "free_arena_support_x15"
        or cardId == "free_arena_damage_x2"
        or cardId == "free_arena_hp_x2"
        or cardId == "free_arena_overkill_all"
    then
        return applyArenaFreeCard(cardId) == true
    end

    if def.permanent == true and applyPermanentClassCard then
        local permanentApplied = applyPermanentClassCard(cardId)
        if permanentApplied then
            return true
        end
    end

    return false
end


------------------------------------------------
-- TACTICAL | ZATWIERDZONE KARTY 1-3
-- SPARTAN +8 MELEE / GO HERO +10 HERO / STUN 15 S sa OK.
-- Nie zmieniac ich mechaniki przy kolejnych turach bez osobnej decyzji.
------------------------------------------------

-- Druga trojka testowa: MUR / ARTYLERIA / KRWAWICA.
tacticalWallTimer = tacticalWallTimer or 0
tacticalArtilleryTimer = tacticalArtilleryTimer or 0
tacticalBloodStreetTimer = tacticalBloodStreetTimer or 0
tacticalNoMercyTimer = tacticalNoMercyTimer or 0
tacticalBinAttackTimer = tacticalBinAttackTimer or 0

------------------------------------------------
-- TACTICAL TEST | 3 KARTY NAD REKA
------------------------------------------------
local function getSelectedHeroIdPool(filterClass)
    local result = {}
    local deck = selectedBattleHeroDeck or {}

    for _,entry in ipairs(deck) do
        local id = entry
        if type(entry) == "table" then
            id = entry.id or entry.heroId or entry.unitType or entry.summonType
        end
        if type(id) == "string" then
            if not filterClass or getHeroDevelopmentClass(id) == filterClass then
                table.insert(result,id)
            end
        end
    end

    return result
end

local function spawnRandomHeroesFromPool(pool,count,collect)
    if not pool or #pool == 0 then return false, {} end
    local spawned = 0
    local spawnedHeroes = {}
    for _=1,(count or 1) do
        local id = pool[math.random(1,#pool)]
        local hero = createBlueHero(id)
        if hero then
            spawned = spawned + 1
            if collect then
                table.insert(spawnedHeroes, hero)
            end
        end
    end
    return spawned > 0, spawnedHeroes
end

local function applyTimedHeroDoubleStats(
    hero,
    timerField,
    baseHpField,
    duration
)

    if not hero then
        return
    end

    hero[timerField] =
        math.max(
            hero[timerField] or 0,
            duration or 15.0
        )

    if
        hero.maxHP
        and hero.hp
        and not hero[baseHpField]
    then
        hero[baseHpField] =
            hero.maxHP

        hero.maxHP =
            hero.maxHP * 2

        hero.hp =
            hero.hp * 2
    end
end


local function armAllLivingHeroesForPreset(
    timerField,
    baseHpField,
    duration,
    wallMode
)

    for _, hero in ipairs(heroes or {}) do

        if
            hero
            and hero.isAlive
            and hero:isAlive()
        then
            applyTimedHeroDoubleStats(
                hero,
                timerField,
                baseHpField,
                duration
            )

            if
                wallMode
                and getHeroDevelopmentClass(hero) == "tank"
            then
                hero._tacticalWallOverkill = true
                hero._disableGrabDuringWall = true
            end
        end
    end
end


local function getHeroTacticalCanonicalMaxHP(hero)
    if not hero or not hero.maxHP then return nil end

    local values = {
        hero.maxHP,
        hero._tacticalStackBaseMaxHP
    }

    local result = nil
    for _,value in ipairs(values) do
        if type(value) == "number" and value > 0 then
            result = result and math.min(result,value) or value
        end
    end

    return result or hero.maxHP
end


local function refreshHeroStackingTacticalHP(hero)
    if not hero or not hero.maxHP then return end

    local activeCount = 0

    if (hero._tacticalSpartanBuffTimer or 0) > 0 then activeCount = activeCount + 1 end
    if (hero._tacticalWallBuffTimer or 0) > 0 then activeCount = activeCount + 1 end
    if (hero._tacticalBloodBuffTimer or 0) > 0 then activeCount = activeCount + 1 end
    if (hero._tacticalEveryoneOutTimer or 0) > 0 then activeCount = activeCount + 1 end
    if (hero._tacticalNoMercyTimer or 0) > 0 then activeCount = activeCount + 1 end

    if activeCount <= 0 then
        if hero._tacticalStackBaseMaxHP then
            local base = hero._tacticalStackBaseMaxHP
            hero.maxHP = base
            if hero.hp then hero.hp = math.min(hero.hp,base) end
            hero._tacticalStackBaseMaxHP = nil
        end
        return
    end

    if not hero._tacticalStackBaseMaxHP then
        hero._tacticalStackBaseMaxHP =
            getHeroTacticalCanonicalMaxHP(hero) or hero.maxHP
    end

    local desiredMax =
        hero._tacticalStackBaseMaxHP * (2 ^ activeCount)

    local oldMax = hero.maxHP

    if oldMax and oldMax > 0 and desiredMax ~= oldMax then
        local ratio = hero.hp and (hero.hp / oldMax) or 1
        hero.maxHP = desiredMax
        if hero.hp then
            hero.hp =
                math.max(
                    0,
                    math.min(
                        desiredMax,
                        desiredMax * ratio
                    )
                )
        end
    end
end


local function applyStackingTacticalBuff(hero,timerField,duration)
    if not hero or not hero.maxHP then return end

    if not hero._tacticalStackBaseMaxHP then
        hero._tacticalStackBaseMaxHP =
            getHeroTacticalCanonicalMaxHP(hero) or hero.maxHP
    end

    hero[timerField] =
        math.max(
            hero[timerField] or 0,
            duration or 0
        )

    refreshHeroStackingTacticalHP(hero)
end


local function applyNoMercyToLivingHeroes(duration)
    duration = duration or 60.0

    for _,hero in ipairs(heroes or {}) do
        if
            hero
            and hero.unitType ~= "izzy"
            and hero.isAlive
            and hero:isAlive()
        then
            applyStackingTacticalBuff(
                hero,
                "_tacticalNoMercyTimer",
                duration
            )
        end
    end
end


-- ARMIA: kopiuje kazdego zywego HERO (bez Izziego), ale w turach -
-- naraz najwyzej TACTICAL_ARMY_BATCH klonow. Za kazdego poleglego klona
-- wchodzi kolejny z kolejki, az do pelnej kopii druzyny.
TACTICAL_ARMY_BATCH = 12
tacticalArmyQueue = tacticalArmyQueue or {}
tacticalArmyActive = tacticalArmyActive or {}

local function spawnNextTacticalArmyClone()
    while #tacticalArmyQueue > 0 do
        local id = table.remove(tacticalArmyQueue,1)
        local clone = createBlueHero(id)
        if clone then
            table.insert(tacticalArmyActive,clone)
            return true
        end
    end
    return false
end

function updateTacticalArmyQueue()
    for i=#tacticalArmyActive,1,-1 do
        local h = tacticalArmyActive[i]
        if not h or h.removed or h.dead or (h.isAlive and not h:isAlive()) then
            table.remove(tacticalArmyActive,i)
        end
    end
    while #tacticalArmyActive < TACTICAL_ARMY_BATCH and #tacticalArmyQueue > 0 do
        if not spawnNextTacticalArmyClone() then break end
    end
end

local function cloneAllLivingHeroesOnArena()
    local snapshot = {}

    for _,hero in ipairs(heroes or {}) do
        if
            hero
            and hero.unitType ~= "izzy"
            and hero.isAlive
            and hero:isAlive()
        then
            local id = hero.summonType or hero.unitType

            if type(id) == "string" and id ~= "" then
                table.insert(snapshot,id)
            end
        end
    end

    if #snapshot <= 0 then return false end

    -- Kolejna ARMIA w trakcie poprzedniej dopisuje sie na koniec kolejki.
    for _,id in ipairs(snapshot) do
        table.insert(tacticalArmyQueue,id)
    end
    updateTacticalArmyQueue()

    return #tacticalArmyActive > 0
end


local function queueTacticalBinAttack()
    -- Dwa smietniki od razu na aktualnej arenie.
    queueBurningBins(2,0.35,"hero")

    -- Dodatkowe 3 fizyczne BIN x2 trafiaja TYMCZASOWO do puli
    -- losowanej razem z HERO. Nie podlegaja pacingowi BUILD/FREE/GOLD,
    -- sa widoczne w liczniku DECK i znikaja po zagraniu / koncu areny.
    local injected = 0
    if battleDeckManager and battleDeckManager.addTemporaryHeroPoolCopies then
        injected = battleDeckManager:addTemporaryHeroPoolCopies("free_bin_x2",3)
    elseif battleDeckManager and battleDeckManager.addTemporaryActionCopies then
        -- Awaryjna kompatybilnosc ze starszym DeckManagerem.
        injected = battleDeckManager:addTemporaryActionCopies("free_bin_x2",3)
    end

    return true
end


-- =========================================================
-- TACTICAL BOMBARDMENT | odwrocone enemy PRE_BOMBARDMENT
-- Ta sama gestosc zrzutow, ok. x1.5 czasu (x1.5 liczby pociskow),
-- damage x2 wzgledem enemy bombardmentu. Cele losowe wsrod wszystkich
-- zywych ENEMY, rowniez tych w trakcie wejscia.
-- =========================================================
tacticalBombardmentState = tacticalBombardmentState or nil

local function getRandomTacticalBombardmentEnemy()
    local pool = {}
    for _,enemy in ipairs(enemies or {}) do
        if enemy and not enemy.removed and enemy.isAlive and enemy:isAlive() then
            table.insert(pool,enemy)
        end
    end
    if #pool <= 0 then return nil end
    return pool[math.random(1,#pool)]
end

local function makeHeroBombardmentOwner(y)
    return {x=-GAME_W*0.055,y=y or GAME_H*0.72,team="hero",unitType="tactical_bombardment"}
end

local function spawnTacticalBombardmentBrick()
    local target=getRandomTacticalBombardmentEnemy(); if not target or not Brick then return false end
    local tier=math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
    local damage=({30,50,70})[tier]
    local sy=GAME_H*(0.64+math.random()*0.18); local owner=makeHeroBombardmentOwner(sy)
    local p=Brick(-math.random(90,180),sy,target,owner,damage)
    p.rotationSpeed=(math.random(0,1)==0 and -1 or 1)*(420+math.random()*220)
    p.tacticalBombardmentProjectile=true; table.insert(bricks,p); return true
end

local function spawnTacticalBombardmentBottle()
    local target=getRandomTacticalBombardmentEnemy(); if not target or not Bottle then return false end
    local tier=math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
    local damage=({20,26,30})[tier]
    local sy=GAME_H*(0.64+math.random()*0.18); local owner=makeHeroBombardmentOwner(sy)
    local p=Bottle(owner,target,damage,{})
    p.x=-GAME_W*0.055; p.y=sy; p.startX=p.x; p.startY=sy
    p.rotationSpeed=520+math.random()*240; p.tacticalBombardmentProjectile=true
    table.insert(bottles,p); return true
end

local function spawnTacticalBombardmentBertha()
    local target=getRandomTacticalBombardmentEnemy(); if not target or not BigBertha then return false end
    local sy=GAME_H*(0.68+math.random()*0.16); local owner=makeHeroBombardmentOwner(sy)
    local p=BigBertha(owner,target.x or GAME_W*0.65,(target.y or GAME_H*0.3)+GAME_H*0.02,enemies,40)
    p.rotationSpeed=520; p.tacticalBombardmentProjectile=true; table.insert(bigBerthas,p); return true
end

local function spawnTacticalBombardmentSmallBin()
    local target=getRandomTacticalBombardmentEnemy(); if not target or not SmallBinProjectile then return false end
    local p=SmallBinProjectile(target,enemies)
    p.owner={team="hero",unitType="tactical_bombardment_bin"}
    p.heroes=enemies; p.primaryDamage=60; p.splashDamage=40
    p.startX=-GAME_W*0.045; p.x=p.startX
    p.startY=GAME_H*(0.72+math.random()*0.12); p.y=p.startY
    p.targetX=target.x or GAME_W*0.65; p.targetY=target.y or GAME_H*0.3
    p.isLivingHero=function(self,u) return u and not u.removed and u.isAlive and u:isAlive() and u.team=="enemy" end
    table.insert(flyingBins,p); return true
end

local function startTacticalBombardment()
    local q={}
    for _=1,15 do table.insert(q,"brick") end
    for _=1,15 do table.insert(q,"bottle") end
    for i=#q,2,-1 do local j=math.random(1,i); q[i],q[j]=q[j],q[i] end
    tacticalBombardmentState={phase="mixed",timer=0.10,mixedQueue=q,berthaLeft=3,binLeft=5,rate=3}
    return true
end

function updateTacticalBombardment(dt)
    local st=tacticalBombardmentState; if not st then return false end
    st.timer=(st.timer or 0)-(dt or 0); if st.timer>0 then return true end
    if st.phase=="mixed" then
        local k=table.remove(st.mixedQueue,1)
        if k=="brick" then spawnTacticalBombardmentBrick() else spawnTacticalBombardmentBottle() end
        if #st.mixedQueue>0 then st.timer=1.0/(st.rate or 3) else st.phase="bertha"; st.timer=0.55 end
        return true
    elseif st.phase=="bertha" then
        if st.berthaLeft>0 then spawnTacticalBombardmentBertha(); st.berthaLeft=st.berthaLeft-1; st.timer=(st.berthaLeft>0) and 0.78 or 0.75
        else st.phase="bin"; st.timer=0 end
        return true
    elseif st.phase=="bin" then
        if st.binLeft>0 then spawnTacticalBombardmentSmallBin(); st.binLeft=st.binLeft-1; st.timer=(st.binLeft>0) and 0.82 or 0.6
        else tacticalBombardmentState=nil end
        return true
    end
    tacticalBombardmentState=nil; return false
end


local function armTacticalSpartan(spawnedHeroes)
    if not spawnedHeroes or #spawnedHeroes==0 then return false end
    if (tacticalWallTimer or 0)>0 then return false end

    tankCardEffects.spartanToken=(tankCardEffects.spartanToken or 0)+1
    tankCardEffects.spartanActive=true
    tankCardEffects.spartanTimer=20.0
    tankCardEffects.spartanShoutTimer=0
    tankCardEffects.spartanShoutStep=0

    -- Tylko osmiu MELEE przywolanych przez karte tworzy klin i dostaje x2/x2.
    -- FENCE oraz BULL_COVER nie sa juz kasowane: klin ma je fizycznie spychac.
    for _,hero in ipairs(spawnedHeroes) do
        hero._tacticalSpartanFormation=true
        applyStackingTacticalBuff(hero,"_tacticalSpartanBuffTimer",20.0)
    end
    return true
end


local function armTacticalWall(spawnedHeroes,duration)
    duration=duration or 20.0
    if tankCardEffects and tankCardEffects.spartanActive and (tankCardEffects.spartanTimer or 0)>0 then return false end

    tacticalWallTimer=math.max(tacticalWallTimer or 0,duration)
    tacticalWallToken=(tacticalWallToken or 0)+1

    -- Tylko 6 Sasha + 2 Szajba przywolane ta karta tworza MUR i dostaja x2/x2.
    for _,hero in ipairs(spawnedHeroes or {}) do
        hero._tacticalWallFormation=true
        applyStackingTacticalBuff(hero,"_tacticalWallBuffTimer",duration)
        hero._tacticalWallOverkill=true
        hero._disableGrabDuringWall=true
    end
    return #(spawnedHeroes or {})>0
end


local function armTacticalBloodStreet(spawned,duration)
    duration = duration or 20.0
    tacticalBloodStreetTimer = math.max(tacticalBloodStreetTimer or 0,duration)
    for _,hero in ipairs(spawned or {}) do
        applyStackingTacticalBuff(hero,"_tacticalBloodBuffTimer",duration)
        hero._tacticalBloodStreet = true
    end
    return #spawned > 0
end

tacticalDelayedHeroSpawns = tacticalDelayedHeroSpawns or {}

local function queueTacticalArtilleryFranco()
    tacticalArtilleryTimer = math.max(tacticalArtilleryTimer or 0,10.0)
    tacticalDelayedHeroSpawns = tacticalDelayedHeroSpawns or {}
    for i=1,5 do
        table.insert(tacticalDelayedHeroSpawns,{
            timer=math.max(0,(i-1)*0.12 + (math.random()*0.06-0.03)),
            kind="artillery_franco"
        })
    end
    return true
end

function updateTacticalDelayedHeroSpawns(dt)
    for i=#(tacticalDelayedHeroSpawns or {}),1,-1 do
        local e=tacticalDelayedHeroSpawns[i]
        e.timer=(e.timer or 0)-(dt or 0)
        if e.timer<=0 then
            if e.kind=="artillery_franco" then
                local h=createBlueHero("franco")
                if h then
                    h._tacticalArtilleryTimer=math.max(0,tacticalArtilleryTimer or 0)
                    if h.attackTimer~=nil then h.attackTimer=h.attackTimer-math.random()*0.10 end
                end
            end
            table.remove(tacticalDelayedHeroSpawns,i)
        end
    end
end

function activateTopTacticalCard(cardId)
    if cardId == "tactical_wall" then
        if tankCardEffects and tankCardEffects.spartanActive and (tankCardEffects.spartanTimer or 0)>0 then
            return false
        end
        local spawned={}
        for _=1,6 do local h=createBlueHero("sasha"); if h then table.insert(spawned,h) end end
        for _=1,2 do local h=createBlueHero("szajba"); if h then table.insert(spawned,h) end end
        return armTacticalWall(spawned,20.0)
    end

    if cardId == "tactical_artillery" then
        return queueTacticalArtilleryFranco()
    end

    if cardId == "tactical_bloody_street" then
        local spawned={}
        for _=1,6 do local h=createBlueHero("krakowiak"); if h then table.insert(spawned,h) end end
        return armTacticalBloodStreet(spawned,20.0)
    end

    if cardId == "tactical_spartan" then
        if (tacticalWallTimer or 0)>0 then return false end
        local pool=getSelectedHeroIdPool("melee")
        if #pool==0 then pool={"chudy","alberto","jobless"} end
        local ok,spawned=spawnRandomHeroesFromPool(pool,8,true)
        if not ok then return false end
        return armTacticalSpartan(spawned)
    end

    if cardId == "tactical_everyone_out" then
        local pool=getSelectedHeroIdPool(nil)
        if #pool==0 and HeroRoster and HeroRoster.order then pool=HeroRoster.order end
        local ok,spawned=spawnRandomHeroesFromPool(pool,10,true)
        if not ok then return false end
        for _,hero in ipairs(spawned or {}) do
            applyStackingTacticalBuff(hero,"_tacticalEveryoneOutTimer",15.0)
        end
        return true
    end

    if cardId == "tactical_stun" then
        tacticalGlobalStunTimer=math.max(tacticalGlobalStunTimer or 0,25.0)
        for _,enemy in ipairs(enemies or {}) do
            if enemy and not enemy.removed and enemy.isAlive and enemy:isAlive() then
                applyGlobalEnemyStun(enemy,tacticalGlobalStunTimer)
            end
        end
        return true
    end

    if cardId == "tactical_bombardment" then
        return startTacticalBombardment()
    end

    if cardId == "tactical_army" then
        return cloneAllLivingHeroesOnArena()
    end

    if cardId == "tactical_no_mercy" then
        tacticalNoMercyTimer=math.max(tacticalNoMercyTimer or 0,60.0)
        applyNoMercyToLivingHeroes(60.0)
        return true
    end

    if cardId == "tactical_bin_attack" then
        return queueTacticalBinAttack()
    end

    return false
end


function setupBattleHeroButtons()

    ------------------------------------------------
    -- Kazda nowa arena zaczyna bez poprzednich FREE "TA ARENA".
    -- Karty same wracaja, bo DeckManager buduje pule od nowa.
    ------------------------------------------------
    resetArenaCardUpgrades()

    -- Nazwa funkcji zostaje dla kompatybilnosci Main,
    -- ale od teraz buduje prawdziwy deck i dynamiczna reke.
    heroBattleButtons = {}

    local heroDeck = selectedBattleHeroDeck or {}

    if achievementManager then
        achievementManager:beginBattle(heroDeck)
    end

    -- Stare czerwone TEAM cards sa wycofane z aktywnej talii.
    -- TACTICAL sa osobnym zasobem nad reka i zachowujemy wybor 0-3 kart.
    local teamCardIds = {}
    local tacticCardIds = selectedBattleTacticCards or selectedBattleBlueDeck or {}

    -- Jedna wspolna pula losowania ma teraz HERO + BUILD + FREE.
    -- Wewnetrznie BUILD/FREE siedza w fizycznej puli jednorazowej,
    -- ale nie maja osobnego slotu ani gwarancji wejscia na reke.
    local blueCardIds = {}

    -- BUILD tier wynika z kolumny mapy: 1-4 / 5-8 / 9-12.
    -- BUILD zdobyty wczesniej w tym runie nie moze juz wrocic do losowania.
    local currentBuildTier = math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
    local achievementRunState =
        saveManager
        and saveManager.getAchievementRunState
        and saveManager:getAchievementRunState()
        or {buildCardsPlayed={}}
    local acquiredBuildCards = achievementRunState.buildCardsPlayed or {}
    if FreeFight and FreeFight.active then acquiredBuildCards = {} end

    if developerBossTestActive == true then
        acquiredBuildCards = {}
        for id,def in pairs(
            BlueCardTestData
            and BlueCardTestData.cards
            or {}
        ) do
            if def and def.cardFamily == "BUILD" then
                acquiredBuildCards[id] = true
            end
        end
    end

    local buildWeightInfo =
        BlueCardTestData
        and BlueCardTestData.getBuildClassWeights
        and BlueCardTestData.getBuildClassWeights(heroDeck)
        or {raw={}}

    local actionCardIds =
        BlueCardTestData
        and BlueCardTestData.getUnlockedActionPool
        and BlueCardTestData.getUnlockedActionPool(
            currentBuildTier,
            heroDeck,
            acquiredBuildCards,
            ((FreeFight and FreeFight.active) and {})
                or (worldMapScreen and worldMapScreen.getRunBonusCards and worldMapScreen:getRunBonusCards())
                or ((saveManager and saveManager:getRun() and saveManager:getRun().runBonusCards) or {})
        )
        or {}

    if developerBossTestActive then
        for _,cardId in ipairs({'free_arena_damage_x15','free_arena_damage_x2'}) do
            local found=false
            for _,id in ipairs(actionCardIds) do if id==cardId then found=true;break end end
            if not found then actionCardIds[#actionCardIds+1]=cardId end
        end
    end

    -- Zachowujemy wynik do przyszlego Class XP / ekranow miedzy planszami.
    -- Na obecnym etapie sluzy juz do wazenia losowania BUILD w tej arenie.
    battleBuildClassWeightInfo = buildWeightInfo

    -- RUN COPIES | limity musza dzialac juz przy pierwszej rece (init).
    RUN_ACTION_LIMITS_PENDING = {}
    for _,id in ipairs(actionCardIds or {}) do
        RUN_ACTION_LIMITS_PENDING[id] = (RUN_ACTION_LIMITS_PENDING[id] or 0) + 1
    end
    if DeckManager and DeckManager.getActionPhysicalLimit and not DeckManager._runCopiesPatched then
        local originalLimit = DeckManager.getActionPhysicalLimit
        DeckManager.getActionPhysicalLimit = function(self,cardId)
            if not self.actionPhysicalLimits and RUN_ACTION_LIMITS_PENDING then
                self.actionPhysicalLimits = RUN_ACTION_LIMITS_PENDING
            end
            return originalLimit(self,cardId)
        end
        DeckManager._runCopiesPatched = true
    end

    battleDeckManager =
        DeckManager(
            heroDeck,
            teamCardIds,
            blueCardIds,
            actionCardIds,
            buildWeightInfo.raw
        )

    -- RUN COPIES | limit fizycznych kopii = liczba kopii w puli tej walki.
    -- Bez tego DeckManager bral limit z definicji karty (1), wiec druga
    -- kopia ze SKARBU/ELITE (np. drugie ZLOTE DAMAGE X1.5) byla po cichu
    -- odrzucana przy dobieraniu i nigdy nie trafiala do reki.
    if battleDeckManager then
        local limits = {}
        for _,id in ipairs(actionCardIds or {}) do
            limits[id] = (limits[id] or 0) + 1
        end
        battleDeckManager.actionPhysicalLimits = limits
    end
    RUN_ACTION_LIMITS_PENDING = nil

    -- TIER II / III: osmy slot reki jest teraz zasada systemowa,
    -- a nie efektem karty FREE. Tier I = 7 kart / 1 kanal SPECIAL.
    -- Tier II+ = 8 kart / 2 niezalezne kanaly SPECIAL.
    if
        currentBuildTier >= 2
        and battleDeckManager
        and battleDeckManager.setHandSize
    then
        battleDeckManager:setHandSize(8)
        battleDeckManager:fillHand()
    end

    battleCardHUD =
        BattleCardHUD(
            battleDeckManager,
            respectHUD,
            spawnHeroFromBattleButton,
            function(cardId, dryRun)
                local def = BlueCardTestData.cards[cardId]
                if not def or def.cardFamily ~= "TACTICAL" then return false end
                if dryRun == true then return true end
                return activateTopTacticalCard(cardId)
            end,
            function(cardId, sourceX, sourceY, pendingExtraCopies)
                return
                    activateBlueCard(
                        cardId,
                        sourceX,
                        sourceY,
                        pendingExtraCopies
                    )
            end
        )

    ------------------------------------------------
    -- 3 TACTICAL wybrane na ekranie TEAM SELECT.
    ------------------------------------------------
    if
        battleCardHUD
        and battleCardHUD.setTacticalCards
    then
        battleCardHUD:setTacticalCards(
            tacticCardIds
            or {}
        )
    end
end


function updateBattleHeroUI(dt)

    updateMeleeCardEffects(
        dt
    )

    updateBleedCardEffects(
        dt
    )

    -- RANGED: timery efektow musza byc odliczane razem z battle UI.
    -- W poprzedniej wersji funkcja istniala, ale nie byla wywolywana,
    -- dlatego efekt zostawal aktywny po zniknieciu karty z PENDING.
    updateRangedCardEffects(
        dt
    )

    if heroVoiceSystem then
        heroVoiceSystem:update(
            dt,
            heroes,
            enemies
        )
    end

    if respectHUD then
        respectHUD:update(dt)
    end

    -- HeroButton-y sa teraz adapterami konkretnych kart w BattleCardHUD.
    if battleCardHUD then
        battleCardHUD:update(dt)
    end
end


function drawBattleHeroUI()

    if respectHUD then
        respectHUD:draw()
    end

    if battleCardHUD then
        battleCardHUD:draw()
    end
end

-- =========================================================
-- LEVEL 1-1 "PIERWSZE STARCIE"
--
-- 10 fal. Pierwsze uczą typów przeciwników,
-- późniejsze zaczynają się lekko nakładać.
-- =========================================================

------------------------------------------------
-- MAP TEST ENCOUNTERS
-- Tymczasowe fale do testowania flow MAPA -> WALKA -> MAPA.
-- Balans i docelowe TIER I/II/III ustalimy pozniej.
------------------------------------------------
TEST_FIGHT_WAVES = {
    -- FALA 1: 2 Pala + 2 Pavel. Gdy zostaje maks. 1 z pierwszej grupy,
    -- wchodzi 1 Ethan + 3 London.
    {
        groups = {
            { pala = 2, pavel = 2, _waitForClear = true, _advanceLiving = 1, _clearDelay = 0.25 },
            { ethan = 1, london = 3 }
        },
        spawnInterval = 0.34,
        nextDelay = 1.15,
        groupDelay = 0.70,
        overlapLiving = 0,
        groupWaitForClear = true,
        groupAdvanceLiving = 1,
        groupClearDelay = 0.25
    },

    -- FALA 2: 4 London + 3 Pala -> po przetrzebieniu 1 Byk + 2 Ethan.
    {
        groups = {
            { london = 4, pala = 3, _waitForClear = true, _advanceLiving = 1, _clearDelay = 0.30 },
            { byk = 1, ethan = 2 }
        },
        spawnInterval = 0.34,
        groupDelay = 0.80,
        nextDelay = 1.10,
        overlapLiving = 0,
        groupWaitForClear = true,
groupAdvanceLiving = 1,
        groupClearDelay = 0.30
    },

    -- FALA 3: SHIELD_RANGED S1, a zaraz po uruchomieniu formacji BULL_COVER S1.
    {
        groups = {
            { _tactic = "SHIELD_RANGED", strength = 1, _chainImmediate = true, _chainDelay = 0.70 },
            { _tactic = "BULL_COVER", strength = 1 }
        },
        spawnInterval = 0.08,
        groupDelay = 0.65,
        nextDelay = 1.05,
        overlapLiving = 0,
        groupWaitForClear = false,
        groupAdvanceLiving = 1,
        groupClearDelay = 0.30
    },

    -- FALA 4: SHIELD_RANGED S2, po rozbiciu formacji 15 losowych ENEMY.
    {
        groups = {
            { _tactic = "SHIELD_RANGED", strength = 2 },
            { _random = 15 }
        },
        randomEnemyKinds = {"pala","szczur","ethan","london","pavel","byk"},
        spawnInterval = 0.07,
        groupDelay = 0.70,
        nextDelay = 1.00,
        overlapLiving = 0,
        groupWaitForClear = false,
        groupAdvanceLiving = 1,
        groupClearDelay = 0.30
    }
}

TEST_ELITE_WAVES = {
    -- ELITE 1: delikatny start + 1 losowy ENEMY.
    {
        groups = {
            { pala = 2, szczur = 2 }
        },
        eliteExtraRandomPerGroup = 1,
        randomEnemyKinds = {"pala","szczur","ethan","london","pavel","byk"},
        spawnInterval = 0.54,
        groupDelay = 1.15,
        nextDelay = 1.20,
        overlapLiving = 0,
        groupWaitForClear = true,
        groupAdvanceLiving = 1,
        groupClearDelay = 0.35
    },

    -- ELITE 2: rozgrzewka pozostaje bez zmian.
    {
        groups = {
            { pala = 6 },
            { byk = 1 },
            { szczur = 6, byk = 1 }
        },
        spawnInterval = 0.49,
        groupDelay = 1.30,
        nextDelay = 1.15,
        overlapLiving = 0,
        groupWaitForClear = true,
        groupAdvanceLiving = 1,
        groupClearDelay = 0.35
    },

    -- ELITE 3:
    -- 6 Pala + 6 Szczur -> po przetrzebieniu 3 Byk ->
    -- 6 tarczownikow -> 0.5 s pozniej 6 Pavel + 3 London + 3 Ethan razem.
    {
        groups = {
            { pala = 6, szczur = 6, _waitForClear = true, _advanceLiving = 1, _clearDelay = 0.35 },
            { byk = 3, _waitForClear = false, _delay = 1.20 },
            { fence = 6, _waitForClear = false, _delay = 0.50 },
            { fencePavel = 6, london = 3, ethan = 3 }
        },
        spawnInterval = 0.08,
        groupDelay = 0.75,
        nextDelay = 1.10,
        overlapLiving = 0,
        groupWaitForClear = false,
        groupAdvanceLiving = 1,
        groupClearDelay = 0.35
    },

    -- ELITE 4:
    -- 3 jezdzace smietniki -> trzy grupy po 5 losowych ->
    -- 3 tarczownikow -> 0.5 s -> 6 Pavel + 5 losowych.
    {
        groups = {
            { _random = 5, _waitForClear = false, _delay = 0.90 },
            { _random = 5, _waitForClear = false, _delay = 0.90 },
            { _random = 5, _waitForClear = false, _delay = 0.90 },
            { fence = 3, _waitForClear = false, _delay = 0.50 },
            { fencePavel = 6, _random = 5 }
        },
        randomEnemyKinds = {"pala","szczur","ethan","london","pavel","byk"},
        preBurningBins = 3,
        preBurningBinLead = 1.55,
        spawnInterval = 0.09,
        groupDelay = 0.90,
        nextDelay = 1.00,
        overlapLiving = 0,
        groupWaitForClear = false,
        groupAdvanceLiving = 1,
        groupClearDelay = 0.35
    },

    -- ELITE 5: ciezka fala.
    -- 6 tarczownikow -> 0.5 s -> 10 Pavel.
    -- Gdy front zostanie rozbity: 10 Byk.
    -- Gdy Byki wejda w walke: 5 Ethan + 5 London + 5 Szczur + 5 Pala.
    -- 2 s po wejsciu tej masy: jeszcze 6 Pavel z tylu.
    {
        groups = {
            { fence = 6, _waitForClear = false, _delay = 0.50 },
            { fencePavel = 10, _waitForClear = true, _advanceLiving = 1, _clearDelay = 0.35 },
            { byk = 10, _waitForClear = false, _delay = 1.35 },
            { ethan = 5, london = 5, szczur = 5, pala = 5, _waitForClear = false, _delay = 2.00 },
            { fencePavel = 6 }
        },
        spawnInterval = 0.08,
        groupDelay = 0.75,
        nextDelay = 1.00,
        overlapLiving = 0,
        groupWaitForClear = false,
        groupAdvanceLiving = 1,
        groupClearDelay = 0.35
    },

    -- ELITE 6: pelne bombardowanie -> 2 jezdzace smietniki ->
    -- 8 tarczownikow -> 0.5 s -> 10 Pavel -> 30 losowych ->
    -- po przetrzebieniu pierwszej masy jeszcze 30 losowych.
    {
        groups = {
            { fence = 8, _waitForClear = false, _delay = 0.50 },
            { fencePavel = 10, _waitForClear = false, _delay = 1.00 },
            { _random = 30, _waitForClear = true, _advanceLiving = 6, _clearDelay = 0.25 },
            { _random = 30 }
        },
        randomEnemyKinds = {"pala","szczur","ethan","london","pavel","byk"},
        preProjectileAssault = {
            bricks = 10,
            bottles = 10,
            berthas = 2,
            bins = 3,
            rate = 3,
            postBurningBins = 2,
            postBurningBinLead = 1.55
        },
        spawnInterval = 0.02,
        groupDelay = 0.75,
        nextDelay = 1.10,
        overlapLiving = 0,
        groupWaitForClear = false,
        groupAdvanceLiving = 1,
        groupClearDelay = 0.35
    }
}

TEST_BOSS_WAVES = {
    TEST_FIGHT_WAVES[1], TEST_FIGHT_WAVES[2],

    -- BOSS 3: wersja FIGHT 3 + dwa stare smietniki przed fala.
    {
        groups = {
            { ethan = 3 },
            { pala = 3 },
            { szczur = 3 },
            { szczur = 6 },
            { ethan = 2, pala = 2, szczur = 2, byk = 3 }
        },
        preBurningBins = 2,
        preBurningBinLead = 1.10,
        spawnInterval = 0.48,
        groupDelay = 1.35,
        nextDelay = 1.20,
        overlapLiving = 0,
        groupWaitForClear = true,
        groupAdvanceLiving = 1,
        groupClearDelay = 0.35
    },

    -- BOSS 4: dwa smietniki przed standardowa mieszanka.
    {
        groups = {
            { london = 3, ethan = 3 },
            { szczur = 3, pala = 3 },
            { london = 2, ethan = 2, pala = 2, szczur = 2 }
        },
        preBurningBins = 2,
        preBurningBinLead = 1.10,
        spawnInterval = 0.46,
        groupDelay = 1.35,
        nextDelay = 1.10,
        overlapLiving = 0,
        groupWaitForClear = true,
        groupAdvanceLiving = 1,
        groupClearDelay = 0.35
    },

    -- BOSS 5: bombardowanie -> 20 losowych ENEMY.
    { randomGroups={20}, randomEnemyKinds={"pala","szczur","ethan","london","pavel","byk"}, burstAll=true, preProjectileAssault=true, spawnInterval=0.03, nextDelay=1.0, overlapLiving=0 },

    -- BOSS 6: dwa stare smietniki -> 25 losowych ENEMY naraz.
    { randomGroups={25}, randomEnemyKinds={"pala","szczur","ethan","london","pavel","byk"}, burstAll=true, preBurningBins=2, preBurningBinLead=1.05, spawnInterval=0.02, nextDelay=0.95, overlapLiving=0 },

    -- BOSS 7: bez bombardowania. 6 tarczownikow + 10 Pavel -> 30 losowych.
    { fenceAssault={carriers=6,pavels=10}, randomGroups={30}, randomEnemyKinds={"pala","szczur","ethan","london","pavel","byk"}, burstAll=true, spawnInterval=0.02, nextDelay=0.90, overlapLiving=0 },

    -- BOSS 8: drugi raz 6 tarczownikow + 10 Pavel -> 30 losowych.
    { fenceAssault={carriers=6,pavels=10}, randomGroups={30}, randomEnemyKinds={"pala","szczur","ethan","london","pavel","byk"}, burstAll=true, spawnInterval=0.02, nextDelay=0.90, overlapLiving=0 },

    -- BOSS 9: zostaje mocne bombardowanie -> 30 losowych.
    { randomGroups={30}, randomEnemyKinds={"pala","szczur","ethan","london","pavel","byk"}, burstAll=true, preProjectileAssault=true, spawnInterval=0.02, nextDelay=0.85, overlapLiving=0 },

    -- BOSS 10: bombardowanie -> 40 losowych -> Bolo.
    -- Bolo na wejściu dostaje dodatkowy mur 6 tarczownikow,
    -- a jego kolejne posilki maja po 20 ENEMY.
    { bossEncounter=true, randomGroups={40}, randomEnemyKinds={"pala","szczur","ethan","london","pavel","byk"}, burstAll=true, preProjectileAssault=true, boloOpeningFence=6, spawnInterval=0.02, nextDelay=1.50, overlapLiving=0 }
}

-- Domyslnie stary test poziomu zostaje ponizej. Przy wejsciu z mapy
-- LEVEL_1_WAVES jest tymczasowo przelaczane na jedna z powyzszych pul.

-- =========================================================
-- DEVELOPER TEST ZOMO: 4 pelne fale x 10 minifal.
-- Dane odseparowane od STANDARD / BOLO. Formacja KORYTARZ
-- od fali II, tam gdzie sa tarcze + ZOMO1.
-- =========================================================
function buildDeveloperZomoWaterTestWaves()
    local function mini(shields, runners, andrzejs, useCorridor)
        return {
            zomo_tarcza = shields or 0,
            zomo1 = runners or 0,
            zomo_andrzej = andrzejs or 0,
            _zomoCorridor = useCorridor == true,
            -- Przy 1 ENEMY najpierw musi on zginac; dla wiekszych grup
            -- strict scheduler przechodzi po wybiciu ok. 75% minifali.
            _clearRatio = ((shields or 0)+(runners or 0)+(andrzejs or 0) <= 1)
                and 1.00 or 0.75,
            _clearDelay = 0.45
        }
    end

    local groups = {
        -- FALA 1: lagodny start; 1 ZOMO, potem po 2 bez tarcz.
        {
            mini(0,1,0),
            mini(0,2,0),
            mini(0,2,0),
            mini(2,2,0),
            mini(2,2,0),
            mini(2,3,1),
            mini(3,3,1),
            mini(3,2,1), -- bylo 6 tarcz + 3 Andrzejow bez ZOMO1 (za duzy skok)
            mini(4,4,1),
            mini(5,5,1)
        },
        -- FALA 2: stopniowy rozwoj, pierwsze wykorzystanie KORYTARZA.
        {
            mini(2,2,0),
            mini(2,2,1),
            mini(2,3,0,true),
            mini(3,3,0,true),
            mini(3,3,2,true),
            mini(4,4,1,true),
            mini(5,4,1,true),
            mini(5,5,2,true),
            mini(6,6,2,true),
            mini(7,8,3,true)
        },
        -- FALA 3: mocniejszy klin i wiecej Andrzejow.
        {
            mini(2,4,1),
            mini(3,5,1,true),
            mini(4,5,2,true),
            mini(4,6,2,true),
            mini(5,6,2,true),
            mini(8,7,3,true),
            mini(5,6,4,true),
            mini(7,7,3,true),
            mini(7,7,3,true),
            mini(7,7,4,true)
        },
        -- FALA 4: finalny napor formacji ZOMO.
        {
            mini(3,5,1,true),
            mini(4,5,2,true),
            mini(4,6,2,true),
            mini(5,7,2,true),
            mini(5,7,3,true),
            mini(5,7,2,true),
            mini(12,10,6,true),
            mini(12,10,6,true),
            mini(12,12,8,true),
            mini(15,15,12,true)
        }
    }

    local waves = {}
    for index, waveGroups in ipairs(groups) do
        waves[#waves+1] = {
            strictMiniWaves = true,
            requireOwnWaveClear = true,
            groups = waveGroups,
            spawnInterval = (index >= 3) and 0.15 or 0.22,
            nextDelay = 2.5,
            overlapLiving = 0
        }
    end
    return waves
end

DEV_ZOMO_TEST_WAVES = buildDeveloperZomoWaterTestWaves()

-- =========================================================
-- DEVELOPER TEST: BOLO / FINAL BOSS
-- Bez normalnego 40-ENEMY preludium.
-- =========================================================
DEV_BOLO_TEST_WAVES = {
    {
        bossEncounter = true,
        enemies = {},
        boloOpeningFence = 0,
        spawnInterval = 0.02,
        nextDelay = 0.35,
        overlapLiving = 0
    }
}


LEVEL_1_WAVES = {
    ------------------------------------------------
    -- TEST LONDON / ENEMY TYPES
    -- Fale 1-4: pojedyncze typy ENEMY w grupach.
    -- Fale 5-10: rosnacy miks.
    ------------------------------------------------

    -- WAVE 1: ETHAN = 10, grupy 2 / 4 / 4
    {
        enemies = { ethan = 10 },
        spawnInterval = 0.52,
        groupBreaks = {2, 6},

        -- Pierwsza fala jest szkoleniowa:
        -- 2 -> czekamy az zgina -> 4 -> czekamy az zgina -> 4.
        -- Nadal jest to jedna fala.
        groupWaitForClear = true,
        groupClearDelay = 0.75,

        nextDelay = 2.0,
        overlapLiving = 0
    },

    -- WAVE 2: PAVEL = 12, grupy 4 / 4 / 4
    {
        enemies = { pavel = 12 },
        spawnInterval = 0.52,
        groupBreaks = {4, 8},
        groupWaitForClear = true,
        groupClearDelay = 0.90,
        nextDelay = 2.0,
        overlapLiving = 0
    },

    -- WAVE 3: SZCZUR = 15, grupy 5 / 5 / 5
    {
        enemies = { szczur = 15 },
        spawnInterval = 0.50,
        groupBreaks = {5, 10},
        groupWaitForClear = true,
        groupClearDelay = 0.90,
        nextDelay = 2.0,
        overlapLiving = 0
    },

    -- WAVE 4: LONDON = 12, grupy 4 / 4 / 4
    {
        enemies = { london = 12 },
        spawnInterval = 0.48,
        groupBreaks = {4, 8},
        groupWaitForClear = true,
        groupClearDelay = 0.90,
        nextDelay = 1.9,
        overlapLiving = 0
    },

    -- WAVE 5: wejscie GORA
    {
        entryBias = "top",
        enemies = {
            pala = 1,
            byk = 1,
            ethan = 3,
            pavel = 3,
            szczur = 3,
            london = 3
        },
        spawnInterval = 0.78,
        nextDelay = 1.8,
        overlapLiving = 2
    },

    -- WAVE 6: wejscie DOLEM
    {
        entryBias = "bottom",
        enemies = {
            pala = 3,
            byk = 3,
            ethan = 3,
            pavel = 3,
            szczur = 3,
            london = 3
        },
        spawnInterval = 0.74,
        nextDelay = 1.7,
        overlapLiving = 2
    },

    -- WAVE 7: mocniejszy nacisk GORA
    {
        entryBias = "top",
        enemies = {
            pala = 4,
            byk = 3,
            ethan = 4,
            pavel = 4,
            szczur = 4,
            london = 4
        },
        spawnInterval = 0.70,
        nextDelay = 1.6,
        overlapLiving = 3
    },

    -- WAVE 8: mocniejszy nacisk DOLEM
    {
        entryBias = "bottom",
        enemies = {
            pala = 5,
            byk = 3,
            ethan = 5,
            pavel = 5,
            szczur = 5,
            london = 5
        },
        spawnInterval = 0.66,
        nextDelay = 1.5,
        overlapLiving = 3
    },

    -- WAVE 9: PODWOJNE WEJSCIE TOP + BOTTOM jednoczesnie
    {
        dualLaneEntry = true,
        enemies = {
            pala = 6,
            byk = 4,
            ethan = 6,
            pavel = 6,
            szczur = 6,
            london = 6
        },
        spawnInterval = 0.62,
        nextDelay = 1.3,
        overlapLiving = 4
    },

    -- WAVE 10: BOSS TEST
    -- Najpierw bardzo duza podwojna fala TOP + BOTTOM.
    -- Po jej wybiciu wychodzi BOLO. Podczas walki boss wzywa
    -- kolejne mieszane grupy po 10 ENEMY.
    {
        bossEncounter = true,
        dualLaneEntry = true,
        enemies = {
            pala = 12,
            ethan = 12,
            szczur = 10,
            pavel = 10,
            london = 12,
            byk = 8
        },
        spawnInterval = 0.42,
        nextDelay = 1.6,
        overlapLiving = 0
    }
}

levelWaveIndex = 0
levelWaveSpawnQueue = {}
levelWaveSpawnTimer = 0
levelWaveWaitTimer = 2.0
levelWaveSpawning = false
enemyFenceWaveAssaultState = nil

------------------------------------------------
-- BOLO BOSS TEST
------------------------------------------------
boloBossSpawned = false
boloBossDefeated = false
boloLastBombardAt = nil
boloBossRef = nil
boloReinforcementQueue = {}
boloReinforcementTimer = 0
boloReinforcementSerial = 0

-- Awaryjna oslona Bolo po duzym burst damage:
-- osobna kolejka, nie blokuje zwyklego reinforcementu.
boloEmergencyQueue = {}
boloEmergencyTimer = 0
boloEmergencySerial = 0
boloEmergencyActiveId = nil

-- Pauza wewnatrz jednej fali pomiedzy grupami.
-- Uzywane np. w WAVE 1: 2 / 4 / 4.
levelWaveGroupWaiting = false
levelWaveGroupClearTimer = 0
levelWaveGroupTrackedToken = nil
levelWaveGroupTrackedThreshold = nil
levelWaveCurrentGroupToken = nil
levelWaveCurrentGroupSpawnIndex = 0
-- Numer minifali (grupy z tabeli fali), ktora wlasnie wchodzi (tryb zwykly).
levelWaveCurrentSourceGroup = 0

-- Prosty scheduler 10 minifal dla nowych scenariuszy BREAKTHROUGH.
-- Celowo omija legacy groupBreaks/groupStartConfigs.
levelWaveStrictMiniGroups = nil
levelWaveStrictMiniIndex = 0
levelWaveStrictMiniQueue = nil
levelWaveStrictMiniToken = nil
levelWaveStrictMiniSpawnIndex = 0
levelWaveStrictMiniSpawnTimer = 0
levelWaveStrictMiniWaiting = false
levelWaveStrictMiniClearTimer = 0

levelComplete = false


local function appendWaveCounts(queue,counts)
    counts = counts or {}
    local work = {
        pala = counts.pala or 0,
        szczur = counts.szczur or 0,
        ethan = counts.ethan or 0,
        pavel = counts.pavel or 0,
        london = counts.london or 0,
        byk = counts.byk or 0,
        zomo1 = counts.zomo1 or 0,
        zomo_tarcza = counts.zomo_tarcza or counts.zomoTarcza or 0,
        zomo_andrzej = counts.zomo_andrzej or counts.zomoAndrzej or counts.andrzej or 0,
        fence = counts.fence or 0,
        fence_pavel = counts.fencePavel or counts.fence_pavel or 0,
        bull_byk = counts.bullByk or counts.bull_byk or 0,
        bull_fence = counts.bullFence or counts.bull_fence or 0,
        bull_ethan = counts.bullEthan or counts.bull_ethan or 0,
        bull_london = counts.bullLondon or counts.bull_london or 0,
        bull_pala = counts.bullPala or counts.bull_pala or 0,
        bull_szczur = counts.bullSzczur or counts.bull_szczur or 0,
        bull_pavel = counts.bullPavel or counts.bull_pavel or 0
    }

    -- BULL_COVER:
    -- front tworza RAZEM Byki + Fence. Byk jest dodawany jako pierwszy,
    -- bo istniejaca logika BullTactic traktuje go jako kotwice formacji.
    -- Dopiero po calym froncie wychodzi piechota / wsparcie.
    --
    -- To zastepuje poprzednia probe "wszystkie Fence najpierw",
    -- ktora mogla uruchomic CLEAN bez kotwicy Bull i zatrzymac wejscie M5.
    if tonumber(activeMapBattleTier)==3 then
        while work.bull_fence>0 do
            queue[#queue+1]="bull_fence"
            work.bull_fence=work.bull_fence-1
        end
        while work.bull_byk>0 do
            queue[#queue+1]="bull_byk"
            work.bull_byk=work.bull_byk-1
        end
    end
    while work.bull_byk > 0 or work.bull_fence > 0 do
        if work.bull_byk > 0 then
            table.insert(queue,"bull_byk")
            work.bull_byk = work.bull_byk - 1
        end
        if work.bull_fence > 0 then
            table.insert(queue,"bull_fence")
            work.bull_fence = work.bull_fence - 1
        end
    end

    local order = {
        "bull_ethan","bull_pala","bull_szczur","bull_london","bull_pavel",
        "fence","zomo_tarcza","zomo_andrzej","zomo1",
        "ethan","pala","szczur","london","fence_pavel","pavel","byk"
    }

    local remaining = true
    while remaining do
        remaining = false
        for _,kind in ipairs(order) do
            if work[kind] > 0 then
                table.insert(queue,kind)
                work[kind] = work[kind] - 1
                remaining = true
            end
        end
    end
end

local function randomWaveEnemy(kinds)
    kinds = kinds or {"pala","szczur","ethan","london"}
    return kinds[math.random(1,#kinds)]
end

local function copyCounts(dst, src)
    for k,v in pairs(src or {}) do
        if type(v) == "number" and string.sub(k,1,1) ~= "_" then
            dst[k] = (dst[k] or 0) + v
        end
    end
end

local function expandEnemyTacticGroup(tacticGroup)
    if type(tacticGroup) ~= "table" or not tacticGroup._tactic then
        return { tacticGroup }
    end

    local cfg = getEnemyTacticConfig and getEnemyTacticConfig(tacticGroup._tactic, tacticGroup.strength, tacticGroup._countScale)
    if not cfg then
        print("ENEMY TACTIC DATA MISSING: " .. tostring(tacticGroup._tactic) .. " S" .. tostring(tacticGroup.strength))
        return {}
    end

    local phases = {}
    local tactic = tacticGroup._tactic

    if tactic == "SHIELD_RANGED" then
        table.insert(phases, { fence = cfg.fence or 0, _waitForClear = false, _delay = 0.45 })
        local support = { fencePavel = cfg.pavel or 0, _waitForClear = true, _advanceLiving = 1, _clearDelay = 0.30 }
        copyCounts(support, cfg.escort)
        table.insert(phases, support)
        if (cfg.randomAfter or 0) > 0 then
            table.insert(phases, { _random = cfg.randomAfter })
        end

    elseif tactic == "BULL_COVER" then
        -- BULL_COVER V2: tylko te specjalne kindy sa czescia klina.
        -- Zwykle "byk" / "fence" poza ta taktyka zachowuja stare AI.
        table.insert(phases, {
            bullByk = cfg.byk or 0,
            _waitForClear = false,
            _delay = tonumber(cfg.bullFenceDelay) or 0.25
        })
        if (cfg.fence or 0) > 0 then
            table.insert(phases, {
                bullFence = cfg.fence,
                _waitForClear = false,
                _delay = 0.18
            })
        end
        local infantry = {
            bullPala = cfg.pala or 0,
            bullEthan = cfg.escort and cfg.escort.ethan or 0,
            bullLondon = cfg.escort and cfg.escort.london or 0,
            bullSzczur = cfg.escort and cfg.escort.szczur or 0,
            _waitForClear = false,
            _delay = 0.24
        }
        table.insert(phases, infantry)
        table.insert(phases, {
            bullPavel = cfg.pavel or 0,
            _waitForClear = true,
            _advanceLiving = 1,
            _clearDelay = 0.18
        })

    elseif tactic == "BREAKTHROUGH" then
        if (cfg.fence or 0) > 0 then
            table.insert(phases, { fence = cfg.fence, _waitForClear = false, _delay = 0.25 })
        end
        if (cfg.byk or 0) > 0 then
            table.insert(phases, { byk = cfg.byk, _waitForClear = false, _delay = 0.35 })
        end
        local assault = {
            ethan = cfg.ethan or 0,
            london = cfg.london or 0,
            pavel = cfg.pavel or 0,
            pala = cfg.weakPala or 0,
            szczur = cfg.weakSzczur or 0,
            _waitForClear = true,
            _advanceLiving = 1,
            _clearDelay = 0.30
        }
        table.insert(phases, assault)
        if (cfg.londonSurge or 0) > 0 then
            table.insert(phases, { london = cfg.londonSurge })
        end
    end

    if #phases > 0 then
        -- BINS sa eventem W TRAKCIE fali. Marker przypinamy do startu
        -- pierwszej fazy danej taktyki, nigdy do pre-wave eventu.
        if (tonumber(tacticGroup._burningBins) or 0) > 0 then
            phases[1]._burningBins = math.floor(tonumber(tacticGroup._burningBins) or 0)
        end

        local last = phases[#phases]
        if tacticGroup._chainImmediate == true then
            last._waitForClear = false
            last._delay = tonumber(tacticGroup._chainDelay) or 0.70
        elseif tacticGroup._waitForClear ~= nil then
            last._waitForClear = tacticGroup._waitForClear
            last._delay = tacticGroup._delay or last._delay
            last._advanceLiving = tacticGroup._advanceLiving or last._advanceLiving
            last._clearDelay = tacticGroup._clearDelay or last._clearDelay
        end
    end

    return phases
end

function buildWaveQueue(wave)
    local queue = {}

    -- Nowy format: jawne grupy wejsc. Przy okazji wyliczamy miejsca,
    -- w ktorych silnik ma zrobic krotka przerwe przed kolejna grupa.
    if wave.groups or wave.randomGroups then
        wave.groupBreaks = {}
        wave.groupBreakConfigs = {}
        wave.groupStartConfigs = {}
        local cumulative = 0
        local groupCount = 0
        local currentGroupStart = 1
        local currentSourceGroup = 0

        local function finishGroup(groupConfig)
            groupCount = groupCount + 1
            cumulative = #queue

            if type(groupConfig) == "table" and cumulative >= currentGroupStart then
                wave.groupStartConfigs[currentGroupStart] = {
                    endIndex = cumulative,
                    sourceGroup = currentSourceGroup,
                    burst = groupConfig._burst == true,
                    burningBins = math.max(0, math.floor(tonumber(groupConfig._burningBins) or 0)),
                    burningBinsRandom = groupConfig._burningBinsRandom == true,
                    burningBinsMinDelay = tonumber(groupConfig._burningBinsMinDelay),
                    burningBinsMaxDelay = tonumber(groupConfig._burningBinsMaxDelay)
                }
            end

            table.insert(wave.groupBreaks,cumulative)
            if type(groupConfig) == "table" then
                wave.groupBreakConfigs[cumulative] = {
                    waitForClear = groupConfig._waitForClear,
                    delay = groupConfig._delay,
                    advanceLiving = groupConfig._advanceLiving,
                    clearDelay = groupConfig._clearDelay,
                    clearRatio = tonumber(groupConfig._clearRatio),
                    maxWait = tonumber(groupConfig._maxWait),
                    groupStart = currentGroupStart,
                    groupSize = math.max(0, cumulative - currentGroupStart + 1)
                }
            end
            currentGroupStart = cumulative + 1
        end

        for sourceIndex,sourceGroup in ipairs(wave.groups or {}) do
            currentSourceGroup = sourceIndex
            local expandedGroups = expandEnemyTacticGroup(sourceGroup)
            for _,group in ipairs(expandedGroups) do
                appendWaveCounts(queue,group)

                local groupRandom = math.max(0,math.floor(tonumber(group._random) or 0))
                for _=1,groupRandom do
                    table.insert(queue,randomWaveEnemy(wave.randomEnemyKinds))
                end

                local extra = math.max(0,math.floor(tonumber(wave.eliteExtraRandomPerGroup) or 0))
                for _=1,extra do
                    table.insert(queue,randomWaveEnemy(wave.randomEnemyKinds))
                end

                finishGroup(group)
            end
        end

        for _,amount in ipairs(wave.randomGroups or {}) do
            amount = math.max(0,math.floor(tonumber(amount) or 0))
            for _=1,amount do
                table.insert(queue,randomWaveEnemy(wave.randomEnemyKinds))
            end
            finishGroup()
        end

        for _,amount in ipairs(wave.postRandomGroups or {}) do
            amount = math.max(0,math.floor(tonumber(amount) or 0))
            for _=1,amount do
                table.insert(queue,randomWaveEnemy(wave.postRandomEnemyKinds))
            end
            finishGroup()
        end

        -- Ostatni break nie jest potrzebny, bo po nim nie ma juz kolejnej grupy.
        if #wave.groupBreaks > 0 then
            table.remove(wave.groupBreaks,#wave.groupBreaks)
        end

        -- Jawne grupy w testowych encounterach przechodza dalej dopiero
        -- po zbiciu poprzedniej paczki do ustalonego progu (domyslnie 0).
        if wave.groupWaitForClear == nil then
            wave.groupWaitForClear = true
        end
        return queue
    end

    -- Legacy format dla starych testow/bossa.
    appendWaveCounts(queue,wave.enemies or {})
    return queue
end


-- =========================================================
-- PRE-WAVE PROJECTILE ASSAULT | FIGHT 4 / ELITE 6 / BOSS 5,7,8,9,10
-- 10 BRICK + 10 BOTTLE @ 3/s -> 2 BIG BERTHA -> 3 SMALL BIN.
-- Pociski celuja w HERO od srodka planszy w lewo; cegly/butelki/Berthy
-- preferuja tylna linie RANGED/SUPPORT.
-- =========================================================
local function getLivingPreWaveHeroTargets(preferBackline)
    local all = {}
    local preferred = {}
    local centerX = GAME_W * 0.50

    for _,hero in ipairs(heroes or {}) do
        if hero
        and not hero.removed
        and hero.isAlive
        and hero:isAlive()
        and hero.team == "hero"
        and (hero.x or 0) <= centerX
        then
            table.insert(all,hero)

            if hero.unitType ~= "izzy" then
                local className = getHeroDevelopmentClass and getHeroDevelopmentClass(hero) or nil
                if className == "ranged" or className == "support" then
                    table.insert(preferred,hero)
                end
            end
        end
    end

    if #all <= 0 then
        for _,hero in ipairs(heroes or {}) do
            if hero and not hero.removed and hero.isAlive and hero:isAlive() and hero.team == "hero" then
                table.insert(all,hero)
            end
        end
    end

    if preferBackline and #preferred > 0 and math.random() < 0.78 then
        return preferred[math.random(1,#preferred)]
    end

    if #all > 0 then
        return all[math.random(1,#all)]
    end

    return nil
end

local function makeEnemyBarrageOwner(y)
    return {
        x = GAME_W + GAME_W * 0.055,
        y = y or GAME_H * 0.72,
        team = "enemy",
        unitType = "prewave_barrage"
    }
end

local function spawnEnemyPreWaveBrick()
    local target = getLivingPreWaveHeroTargets(true)
    if not target or not Brick then return false end

    local tier = math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
    local damageByTier = {15,25,35}
    local startX = GAME_W + math.random(90,180)
    local startY = GAME_H * (0.64 + math.random()*0.18)

    local brick = Brick(startX,startY,target,makeEnemyBarrageOwner(startY),damageByTier[tier])
    brick.rotationSpeed = (math.random(0,1)==0 and -1 or 1) * (420 + math.random()*220)
    brick.preWaveEnemyProjectile = true
    table.insert(bricks,brick)
    return true
end

local function spawnEnemyPreWaveBottle()
    local target = getLivingPreWaveHeroTargets(true)
    if not target or not Bottle then return false end

    local tier = math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
    local damageByTier = {10,13,15}
    local startY = GAME_H * (0.64 + math.random()*0.18)
    local owner = makeEnemyBarrageOwner(startY)

    local bottle = Bottle(owner,target,damageByTier[tier],{})
    bottle.rotationSpeed = 520 + math.random()*240
    bottle.preWaveEnemyProjectile = true
    table.insert(bottles,bottle)
    return true
end

local function spawnEnemyPreWaveBertha()
    local target = getLivingPreWaveHeroTargets(true)
    if not target or not BigBertha then return false end

    local startY = GAME_H * (0.68 + math.random()*0.16)
    local owner = makeEnemyBarrageOwner(startY)
    local impactX = target.x or GAME_W*0.42
    local impactY = (target.y or GAME_H*0.28) + GAME_H*0.02

    local bertha = BigBertha(owner,impactX,impactY,{},16)
    bertha.damageHeroes = true
    bertha.reflectedHeroes = heroes
    bertha.enemyPreWaveProjectile = true
    bertha.rotationSpeed = 520
    table.insert(bigBerthas,bertha)
    return true
end

local function spawnEnemyPreWaveSmallBin()
    local target = getLivingPreWaveHeroTargets(false)
    if not target or not SmallBinProjectile then return false end

    local bin = SmallBinProjectile(target,heroes)
    table.insert(flyingBins,bin)
    return true
end

local function shuffledMixedPreWaveQueue(bricksCount,bottlesCount)
    local queue = {}
    local bricks = math.max(0,math.floor(tonumber(bricksCount) or 10))
    local bottles = math.max(0,math.floor(tonumber(bottlesCount) or 10))
    for _=1,bricks do table.insert(queue,"brick") end
    for _=1,bottles do table.insert(queue,"bottle") end

    for i=#queue,2,-1 do
        local j=math.random(1,i)
        queue[i],queue[j]=queue[j],queue[i]
    end
    return queue
end

function startPreWaveProjectileAssault(config)
    config = type(config)=="table" and config or {}
    -- Bombardowanie z fal w wersji pakietowej (rozmiar S/M/L wg R, obrazenia pakietu).
    if config.packageStyle and PackageDirector and PackageDirector.makeWaveBombard then
        -- Leci ROWNOLEGLE: nie blokuje wypuszczania kolejnych minifal.
        PackageDirector.waveBombards = PackageDirector.waveBombards or {}
        table.insert(PackageDirector.waveBombards,
            PackageDirector:makeWaveBombard(config.label,config.forceSize,config.forceScale))
        return
    end
    preWaveProjectileAssaultState = {
        phase = "mixed",
        timer = 0.10,
        mixedQueue = shuffledMixedPreWaveQueue(config.bricks,config.bottles),
        berthaLeft = math.max(0,math.floor(tonumber(config.berthas) or 2)),
        binLeft = math.max(0,math.floor(tonumber(config.bins) or 3)),
        projectileRate = math.max(0.25,tonumber(config.rate) or 3),
        postBurningBins = math.max(0,math.floor(tonumber(config.postBurningBins) or 0)),
        postBurningBinLead = math.max(0.1,tonumber(config.postBurningBinLead) or 1.55)
    }
    if #preWaveProjectileAssaultState.mixedQueue <= 0 then
        preWaveProjectileAssaultState.phase = "bertha"
        preWaveProjectileAssaultState.timer = 0.10
    end
end

function updatePreWaveProjectileAssault(dt)
    local state = preWaveProjectileAssaultState
    if not state then return false end

    if state.packageBombard then
        local a = state.packageBombard
        PackageDirector:updateBombard(a,dt)
        if (a.left or 0) <= 0 then
            PackageDirector.waveBombardActive = false
            PackageDirector.lastBombardAt = PackageDirector.clock or 0
            preWaveProjectileAssaultState = nil
            return false
        end
        return true
    end

    state.timer = (state.timer or 0) - dt
    if state.timer > 0 then return true end

    if state.phase == "mixed" then
        local kind = table.remove(state.mixedQueue,1)
        if kind == "brick" then
            spawnEnemyPreWaveBrick()
        elseif kind == "bottle" then
            spawnEnemyPreWaveBottle()
        end

        if #state.mixedQueue > 0 then
            state.timer = 1.0/(state.projectileRate or 3)
        else
            state.phase = "bertha"
            state.timer = 0.55
        end
        return true
    end

    if state.phase == "bertha" then
        if state.berthaLeft > 0 then
            spawnEnemyPreWaveBertha()
            state.berthaLeft = state.berthaLeft - 1
            state.timer = (state.berthaLeft > 0) and 0.78 or 0.75
        else
            state.phase = "bin"
            state.timer = 0
        end
        return true
    end

    if state.phase == "bin" then
        if state.binLeft > 0 then
            spawnEnemyPreWaveSmallBin()
            state.binLeft = state.binLeft - 1
            state.timer = (state.binLeft > 0) and 0.82 or 1.45
        else
            if (state.postBurningBins or 0) > 0 then
                queueBurningBins(state.postBurningBins, 0.45, "enemy")
                state.postBurningBins = 0
                state.phase = "post_burning_bins"
                state.timer = state.postBurningBinLead or 1.55
            else
                state.phase = "finish"
                state.timer = 0
            end
        end
        return true
    end

    if state.phase == "post_burning_bins" then
        state.phase = "finish"
        state.timer = 0
        return true
    end

    preWaveProjectileAssaultState = nil
    return false
end

-- =========================================================
-- ENEMY FENCE ASSAULT
-- 4/6 nosicieli Fence_Cover -> 3 s -> Pavel z butelkami.
-- =========================================================
local function spawnFenceCarrierForWave(kind,index,count)
    local enemy=nil
    if kind=="ethan" then
        enemy=spawnTestEthan(index,"neutral")
    else
        enemy=spawnTestSzczur(index,"neutral")
    end
    if enemy and attachEnemyFence then
        attachEnemyFence(enemy,index,count)
    end
    return enemy
end

local function spawnFenceSupportPavel(index)
    local pavel=spawnTestPavel(index,"neutral",{throwBottle=true})
    if pavel then
        pavel._throwBottleInsteadOfBrick=true
        local tier=math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
        pavel._fenceSupportBottleDamage=({10,13,15})[tier]
        -- Pavel ma zostac rzucajacym zapleczem zamiast od razu pchac sie w melee.
        pavel.throwTimer=pavel.throwInterval or pavel.throwTimer
    end
    return pavel
end

function startEnemyFenceWaveAssault(config)
    config=config or {}
    local carriers=math.max(0,math.floor(tonumber(config.carriers) or 0))
    local pavels=math.max(0,math.floor(tonumber(config.pavels) or 0))
    if carriers<=0 then
        enemyFenceWaveAssaultState=nil
        return false
    end
    enemyFenceWaveAssaultState={
        phase="carriers",
        timer=0.05,
        carriersLeft=carriers,
        carrierCount=carriers,
        carrierSpawned=0,
        carrierRefs={},
        pavelsLeft=pavels,
        pavelCount=pavels
    }
    return true
end

function updateEnemyFenceWaveAssault(dt)
    local state=enemyFenceWaveAssaultState
    if not state then return false end

    state.timer=(state.timer or 0)-dt
    if state.timer>0 then return true end

    if state.phase=="carriers" then
        if state.carriersLeft>0 then
            state.carrierSpawned=state.carrierSpawned+1
            local kind=(state.carrierSpawned%2==1) and "ethan" or "szczur"
            local carrier=spawnFenceCarrierForWave(kind,state.carrierSpawned,state.carrierCount)
            if carrier then table.insert(state.carrierRefs,carrier) end
            state.carriersLeft=state.carriersLeft-1
            state.timer=(state.carriersLeft>0) and 0.16 or 0.10
        else
            state.phase="wait_carriers_entry"
            state.timer=0
        end
        return true
    end

    if state.phase=="wait_carriers_entry" then
        local allInside=true
        for _,carrier in ipairs(state.carrierRefs or {}) do
            if carrier and not carrier.removed and carrier.stageEntryComplete==false then
                allInside=false
                break
            end
        end
        if allInside then
            state.phase="support_delay"
            state.timer=3.0
        else
            state.timer=0.05
        end
        return true
    end

    if state.phase=="support_delay" then
        state.phase="pavels"
        state.timer=0
        return true
    end

    if state.phase=="pavels" then
        if state.pavelsLeft>0 then
            local index=state.pavelCount-state.pavelsLeft+1
            spawnFenceSupportPavel(index)
            state.pavelsLeft=state.pavelsLeft-1
            state.timer=(state.pavelsLeft>0) and 0.28 or 0.65
        else
            state.phase="finish"
            state.timer=0
        end
        return true
    end

    enemyFenceWaveAssaultState=nil
    return false
end


------------------------------------------------
-- ARENA PRESSURE V1 | 2026-10-06
--
-- Nie skaluje HP ani DAMAGE enemy.
-- Reaguje tylko na realna dominacje gracza podczas walki.
--
-- V1 do testow:
--  * mierzy czas czyszczenia minifal,
--  * straty HERO,
--  * utrate HP Izziego,
--  * pozycje frontu HERO,
--  * podnosi/obniza PRESSURE dopiero po serii wynikow,
--  * PRESSURE zmienia tylko prog odpalenia nastepnej minifali.
--
-- Reinforcementy i dodatkowe przyspieszanie spawnu NIE sa jeszcze wlaczone.
------------------------------------------------

arenaPressure = arenaPressure or {
    level = 0,
    minLevel = 0,
    maxLevel = 5,
    goodStreak = 0,
    badStreak = 0,
    miniStartedAt = 0,
    heroDeathsAtStart = 0,
    izzyHPAtStart = 0,
    miniStartHeroFrontX = 0
}

local activeMapBattleColumn = 1

local PRESSURE_CLEAR_RATIO = {
    [0] = 0.75,
    [1] = 0.72,
    [2] = 0.68,
    [3] = 0.65,
    [4] = 0.60,
    [5] = 0.55
}

local function getArenaPressureBounds()
    local col = activeMapBattleColumn

    if col <= 4 then
        return 0,2
    elseif col <= 6 then
        return 0,3
    elseif col <= 8 then
        return 1,3
    elseif col <= 10 then
        return 1,4
    elseif col == 11 then
        return 2,4
    end
    return 2,5
end

local function getArenaHeroDeaths()
    if achievementManager and achievementManager.battleState then
        return math.max(0,math.floor(tonumber(achievementManager.battleState.heroDeaths) or 0))
    end
    if AchievementManager and AchievementManager.battleState then
        return math.max(0,math.floor(tonumber(AchievementManager.battleState.heroDeaths) or 0))
    end
    return 0
end

local function getArenaHeroFrontX()
    local front = nil
    for _,hero in ipairs(heroes or {}) do
        if hero
        and not hero.removed
        and hero.dead ~= true
        and hero.team == "hero"
        and (not hero.isAlive or hero:isAlive())
        then
            local x = tonumber(hero.x) or 0
            front = math.max(front or x,x)
        end
    end
    return front or 0
end

local function resetArenaPressure()
    local minLevel,maxLevel = getArenaPressureBounds()
    arenaPressure.level = minLevel
    arenaPressure.minLevel = minLevel
    arenaPressure.maxLevel = maxLevel
    arenaPressure.goodStreak = 0
    arenaPressure.badStreak = 0
    arenaPressure.miniStartedAt = ElapsedTime or 0
    arenaPressure.heroDeathsAtStart = getArenaHeroDeaths()
    arenaPressure.izzyHPAtStart = (izzy and tonumber(izzy.hp)) or 0
    arenaPressure.miniStartHeroFrontX = getArenaHeroFrontX()

    debugLog(
        "PRESSURE RESET: "
        .. tostring(arenaPressure.level)
        .. "/5 | min=" .. tostring(minLevel)
        .. " max=" .. tostring(maxLevel)
    )
end

local function pressureRatioForGroup(group)
    local baseRatio = math.max(0,math.min(1,tonumber(group and group.clearRatio) or 0.75))
    local level = math.max(0,math.min(5,math.floor(tonumber(arenaPressure.level) or 0)))
    local pressureRatio = PRESSURE_CLEAR_RATIO[level] or 0.75

    -- Nigdy nie robimy minifali latwiejszej niz jej recznie ustawiona wartosc.
    -- PRESSURE moze tylko przyspieszyc wejscie kolejnej grupy.
    return math.min(baseRatio,pressureRatio)
end

local function pressureOnMiniStart(group)
    arenaPressure.miniStartedAt = ElapsedTime or 0
    arenaPressure.heroDeathsAtStart = getArenaHeroDeaths()
    arenaPressure.izzyHPAtStart = (izzy and tonumber(izzy.hp)) or 0
    arenaPressure.miniStartHeroFrontX = getArenaHeroFrontX()
    arenaPressure.miniSize = #(group and group.kinds or {})
end

local function pressureEvaluateMini(group)
    local now = ElapsedTime or 0
    local elapsed = math.max(0,now-(tonumber(arenaPressure.miniStartedAt) or now))
    local size = math.max(1,#(group and group.kinds or {}))

    -- Oczekiwany czas rosnie z wielkoscia grupy, ale nie liniowo.
    -- To jest tylko wskaznik dominacji, nie limit czasu.
    local expected = 4.0 + size * 0.55

    local deathsNow = getArenaHeroDeaths()
    local heroDeaths = math.max(0,deathsNow-(tonumber(arenaPressure.heroDeathsAtStart) or deathsNow))

    local izzyStart = tonumber(arenaPressure.izzyHPAtStart) or 0
    local izzyNow = (izzy and tonumber(izzy.hp)) or izzyStart
    local izzyLoss = math.max(0,izzyStart-izzyNow)

    local frontX = getArenaHeroFrontX()
    local frontRatio = (GAME_W and GAME_W > 0) and (frontX/GAME_W) or 0.5

    local fast = elapsed <= expected * 0.78
    local verySlow = elapsed >= expected * 1.55
    local strongFront = frontRatio >= 0.57
    local weakFront = frontRatio <= 0.40
    local izzyHurt = izzyLoss >= 10

    local result = "NEUTRAL"

    if heroDeaths > 0 or izzyHurt or verySlow or weakFront then
        arenaPressure.badStreak = (arenaPressure.badStreak or 0) + 1
        arenaPressure.goodStreak = 0
        result = "BAD"

        if arenaPressure.badStreak >= 2 then
            local old = arenaPressure.level or 0
            arenaPressure.level = math.max(arenaPressure.minLevel or 0,old-1)
            arenaPressure.badStreak = 0
        end

    elseif fast and strongFront and heroDeaths == 0 and izzyLoss <= 0 then
        arenaPressure.goodStreak = (arenaPressure.goodStreak or 0) + 1
        arenaPressure.badStreak = 0
        result = "GOOD"

        if arenaPressure.goodStreak >= 2 then
            local old = arenaPressure.level or 0
            arenaPressure.level = math.min(arenaPressure.maxLevel or 5,old+1)
            arenaPressure.goodStreak = 0
        end
    else
        -- Neutralna minifala powoli wygasza serie, ale nie zmienia levelu.
        arenaPressure.goodStreak = math.max(0,(arenaPressure.goodStreak or 0)-1)
        arenaPressure.badStreak = math.max(0,(arenaPressure.badStreak or 0)-1)
    end

    debugLog(
        "PRESSURE MINI: W" .. tostring(levelWaveIndex or 0)
        .. " M" .. tostring(levelWaveStrictMiniIndex or 0)
        .. " | " .. result
        .. " | t=" .. string.format("%.1f",elapsed)
        .. "/" .. string.format("%.1f",expected)
        .. " | deaths=" .. tostring(heroDeaths)
        .. " | izzy-" .. tostring(math.floor(izzyLoss+0.5))
        .. " | front=" .. tostring(math.floor(frontRatio*100+0.5)) .. "%"
        .. " | P=" .. tostring(arenaPressure.level or 0)
    )
end


local function buildStrictMiniWaveGroups(wave)
    local result = {}

    local function makeRuntimeGroup(group, isChained)
        local kinds = {}
        appendWaveCounts(kinds,group)
        local pavelCover = group._pavelCover == true
            or activeNormalFightScenarioFamily == 'S_RUN'
        local pavelCoverFenceCount = 0
        if pavelCover then
            local pavels,others,ordered={},{},{}
            for _,kind in ipairs(kinds) do
                if kind=='fence' then pavelCoverFenceCount=pavelCoverFenceCount+1
                elseif kind=='pavel' or kind=='fence_pavel' then pavels[#pavels+1]=kind
                else others[#others+1]=kind end
            end
            if pavelCoverFenceCount>0 and #pavels>0 then
                local index=1
                -- Continuous packets, not delayed waves: shield + its two Pavels.
                local protectedCount=math.min(#pavels,pavelCoverFenceCount*2)
                for fenceIndex=1,pavelCoverFenceCount do
                    ordered[#ordered+1]='fence'
                    local assigned=math.floor(protectedCount*fenceIndex/pavelCoverFenceCount)
                        -math.floor(protectedCount*(fenceIndex-1)/pavelCoverFenceCount)
                    for _=1,assigned do
                        if pavels[index] then ordered[#ordered+1]=pavels[index];index=index+1 end
                    end
                end
                while pavels[index] do ordered[#ordered+1]=pavels[index];index=index+1 end
                for _,kind in ipairs(others) do ordered[#ordered+1]=kind end
                kinds=ordered
            else pavelCover=false end
        end
        local ethanAssault=group._ethanAssault == true
        if ethanAssault then
            local ordered={}
            for _,wanted in ipairs({'fence','ethan'}) do
                for _,kind in ipairs(kinds) do
                    if kind==wanted then ordered[#ordered+1]=kind end
                end
            end
            for _,kind in ipairs(kinds) do
                if kind~='fence' and kind~='ethan' then ordered[#ordered+1]=kind end
            end
            kinds=ordered
        end
        -- CLEAN is a coordinated column, NOT the alternating generic spawn order.
        -- Shields enter first, then ZOMO1, and Andrzej takes the rear.
        if group._zomoCorridor == true then
            local ordered = {}
            for _,wanted in ipairs({"zomo_tarcza","zomo1","zomo_andrzej"}) do
                for _,kind in ipairs(kinds) do
                    if kind == wanted then ordered[#ordered+1] = kind end
                end
            end
            for _,kind in ipairs(kinds) do
                if kind ~= "zomo_tarcza" and kind ~= "zomo1"
                    and kind ~= "zomo_andrzej" then
                    ordered[#ordered+1] = kind
                end
            end
            kinds = ordered
        end

        local randomCount =
            math.max(
                0,
                math.floor(
                    tonumber(group._random)
                    or 0
                )
            )

        for _=1,randomCount do
            table.insert(
                kinds,
                randomWaveEnemy(
                    wave.randomEnemyKinds
                )
            )
        end

        return {
            kinds = kinds,
            ethanAssault = ethanAssault,
            pavelCover = pavelCover,
            pavelCoverFenceCount = pavelCoverFenceCount,
            bullCleanV2SharedFormation = group._bullCleanV2SharedFormation == true,
            bullCleanV2ExpectedFences = group._bullCleanV2ExpectedFences,
            bullCleanV2ExpectedBulls = group._bullCleanV2ExpectedBulls,
            clearRatio = tonumber(group._clearRatio) or 0.75,
            clearDelay = tonumber(group._clearDelay) or 0.12,

            burningBins =
                math.max(
                    0,
                    math.floor(
                        tonumber(group._burningBins)
                        or 0
                    )
                ),

            burningBinsRandom =
                group._burningBinsRandom == true,

            burningBinsMinDelay =
                tonumber(group._burningBinsMinDelay),

            burningBinsMaxDelay =
                tonumber(group._burningBinsMaxDelay),

            burningBinsLead =
                tonumber(group._burningBinsLead),

            burningBinsBetween =
                tonumber(group._burningBinsBetween),

            afterBombardment =
                type(group._afterBombardment) == "table"
                and group._afterBombardment
                or nil,

            afterBombardmentTriggered = false,

            -- Bombardowanie w srodku minifali (po wybiciu polowy jej skladu).
            midBombardment =
                type(group._midBombardment) == "table"
                and group._midBombardment
                or nil,
            midBombardmentTriggered = false,

            zomoCorridor =
                group._zomoCorridor == true,

            -- Grupa dopisana po glownym skladzie tej samej minifali.
            -- Scheduler traktuje ja jak dalsza czesc sekwencji, ale dla
            -- gracza nadal jest to ta sama zaplanowana minifala.
            chainedAfterMini =
                isChained == true
        }
    end

    for _,group in ipairs(wave.groups or {}) do
        local formationOwnerIndex = #result+1

        table.insert(
            result,
            makeRuntimeGroup(
                group,
                false
            )
        )

        if group._bullCleanV2SharedFormation then
            result[#result].bullCleanV2FormationIndex=formationOwnerIndex
        end

        ------------------------------------------------
        -- DODATKOWE GRUPY PO MINIFALI
        --
        -- Przyklad:
        -- glowna grupa -> BOMBARDOWANIE -> 4 Fence + 2 Ethan.
        --
        -- updatePreWaveProjectileAssault() blokuje scheduler do czasu
        -- zakonczenia bombardowania, wiec grupa dopisana tutaj startuje
        -- dopiero PO nim.
        ------------------------------------------------
        if type(group._afterEnemyGroups) == "table" then
            for _,afterGroup in ipairs(group._afterEnemyGroups) do
                if type(afterGroup) == "table" then
                    table.insert(
                        result,
                        makeRuntimeGroup(
                            afterGroup,
                            true
                        )
                    )
                    if afterGroup._bullCleanV2SharedFormation then
                        result[#result].bullCleanV2FormationIndex=formationOwnerIndex
                    end
                end
            end
        end
    end

    -- Own membership survives overlapping minis and removal of dead units.
    -- Chained Bull Clean v2 parts belong to the same arriving formation.
    local cleanupGroups = {}
    for index,group in ipairs(result) do
        local owner = group.bullCleanV2SharedFormation
            and group.bullCleanV2FormationIndex or index
        local cleanup = cleanupGroups[owner]
        if not cleanup then
            cleanup = { members={}, pendingGroups=0, expectedEscorts=0 }
            cleanupGroups[owner] = cleanup
        end
        group.fenceCleanupGroup = cleanup
        cleanup.pendingGroups = cleanup.pendingGroups + 1
        for _,kind in ipairs(group.kinds or {}) do
            if kind ~= "fence" and kind ~= "bull_fence"
                and kind ~= "zomo_tarcza" then
                cleanup.expectedEscorts = cleanup.expectedEscorts + 1
            end
        end
    end
    return result
end

local function resetStrictMiniWaveState(wave)
    if (levelWaveIndex or 0) <= 1 then
        resetArenaPressure()
    end
    levelWaveStrictMiniGroups = buildStrictMiniWaveGroups(wave)
    levelWaveStrictMiniIndex = 1
    levelWaveStrictMiniQueue = nil
    levelWaveStrictMiniToken = nil
    levelWaveStrictMiniSpawnIndex = 0
    levelWaveStrictMiniSpawnTimer = 0
    levelWaveStrictMiniWaiting = false
    levelWaveStrictMiniClearTimer = 0
end

local function startStrictMiniGroup(wave)
    local groups = levelWaveStrictMiniGroups or {}
    local group = groups[levelWaveStrictMiniIndex]
    if not group then return false end

    levelWaveStrictMiniQueue = {}
    for _,kind in ipairs(group.kinds or {}) do
        table.insert(levelWaveStrictMiniQueue,kind)
    end

    levelWaveStrictMiniToken =
        tostring(levelWaveIndex or 0)
        .. ':mini:' .. tostring(levelWaveStrictMiniIndex)
    levelWaveStrictMiniSpawnIndex = 0
    levelWaveStrictMiniSpawnTimer = 0
    levelWaveStrictMiniWaiting = false
    levelWaveStrictMiniClearTimer = group.clearDelay or 0.12

    pressureOnMiniStart(group)

    debugLog(
        "MINI START: W" .. tostring(levelWaveIndex or 0)
        .. " M" .. tostring(levelWaveStrictMiniIndex or 0)
        .. " | ENEMY " .. tostring(#(group.kinds or {}))
        .. " | T" .. tostring(activeMapBattleTier or "?")
        .. " | " .. tostring(activeMapBattleFamily or activeEnemyTacticFamily or "?")
        .. " | P" .. tostring(arenaPressure.level or 0)
        .. " | ratio=" .. string.format("%.2f",pressureRatioForGroup(group))
    )

    if (group.burningBins or 0) > 0 then
        if group.burningBinsLead then
            queueBurningBinBursts({{
                count = group.burningBins,
                at = group.burningBinsLead,
                between = group.burningBinsBetween or 0.08
            }}, 'enemy')
        elseif group.burningBinsRandom then
            queueBurningBinsRandom(
                group.burningBins,
                group.burningBinsMinDelay or 0.45,
                group.burningBinsMaxDelay or 1.25,
                'enemy'
            )
        else
            queueBurningBins(group.burningBins,0.45,'enemy')
        end
    end

    return true
end

-- Zwykli Itani wychodza malymi rzedami; kolejki formacji taktycznych
-- nadal korzystaja z wlasnego ustawienia i tempa.
local function ethanEntryRowSize(queue,limit)
    local count = 0
    for i = 1, math.min(4,limit or #queue) do
        if queue[i] ~= "ethan" then break end
        count = count + 1
    end
    if count < 4 then return math.max(1,count) end
    if (not limit or limit >= 5) and queue[5] == "ethan" then
        return math.random(2,3)
    end
    return 2
end

local function positionEthanEntryRowMember(enemy,slot,count,spacing,spawnX)
    local offset = (slot - (count + 1) * 0.5) * spacing
    enemy._ethanEntryOffsetY = offset
    enemy._ethanRowSlot = slot -- 1. w rzedzie losuje pas wachlarza (StageLayout)
    enemy.stageEntryY = StageLayout.clampMoveY(StageLayout.enemyExitCenterY + offset)
    enemy.y = enemy.stageEntryY
    enemy.x = spawnX + (slot - 1) * GAME_W * 0.003
end

local function nextEthanEntryDelay(interval)
    return math.max(interval or 0, math.random(18,34) * 0.01)
end

local function updateStrictMiniWaveScheduler(dt,wave)
    local groups = levelWaveStrictMiniGroups or {}
    if #groups <= 0 then return false end

    if not levelWaveStrictMiniQueue and not levelWaveStrictMiniWaiting then
        if not startStrictMiniGroup(wave) then return false end
    end

    if levelWaveStrictMiniWaiting then
        local isLast = levelWaveStrictMiniIndex >= #groups
        local livingNow
        local threshold

        local midGroup = groups[levelWaveStrictMiniIndex]
        if midGroup and midGroup.midBombardment and not midGroup.midBombardmentTriggered then
            local size = #(midGroup.kinds or {})
            if countLivingEnemiesInWaveGroup(levelWaveStrictMiniToken) <= math.floor(size*0.5) then
                midGroup.midBombardmentTriggered = true
                startPreWaveProjectileAssault(midGroup.midBombardment)
                return true
            end
        end

        if isLast then
            -- Koniec pelnej fali: wszystko, co wyszlo w tej fali, musi zginac.
            livingNow = countLivingEnemiesInFullWave(levelWaveIndex)
            threshold = 0
        else
            local group = groups[levelWaveStrictMiniIndex]
            livingNow = countLivingEnemiesInWaveGroup(levelWaveStrictMiniToken)
            local size = #(group.kinds or {})
            local ratio = pressureRatioForGroup(group)
            -- Zaokraglenie zgodne z ustaleniem: 2 enemy -> po smierci 1 moze wejsc kolejna.
            threshold = math.ceil(size * (1 - ratio) - 0.0001)
        end

        if livingNow <= threshold then
            levelWaveStrictMiniClearTimer = (levelWaveStrictMiniClearTimer or 0) - dt
            if levelWaveStrictMiniClearTimer <= 0 then
                if isLast then
                    levelWaveSpawning = false
                    levelWaveWaitTimer = wave.nextDelay or 2.0
                    levelWaveStrictMiniQueue = nil
                    levelWaveStrictMiniWaiting = false
                    return true
                else
                    local group = groups[levelWaveStrictMiniIndex]
                    if group and group.afterBombardment and not group.afterBombardmentTriggered then
                        group.afterBombardmentTriggered = true
                        startPreWaveProjectileAssault(group.afterBombardment)
                        levelWaveStrictMiniClearTimer = 0
                        return true
                    end

                    pressureEvaluateMini(group)

                    debugLog(
                        "MINI CLEAR: W" .. tostring(levelWaveIndex or 0)
                        .. " M" .. tostring(levelWaveStrictMiniIndex or 0)
                        .. " | living=" .. tostring(livingNow)
                        .. " threshold=" .. tostring(threshold)
                    )
                    levelWaveStrictMiniIndex = levelWaveStrictMiniIndex + 1
                    levelWaveStrictMiniQueue = nil
                    levelWaveStrictMiniWaiting = false
                    startStrictMiniGroup(wave)
                end
            end
        else
            levelWaveStrictMiniClearTimer = isLast and (wave.nextDelay or 2.0) or ((groups[levelWaveStrictMiniIndex] and groups[levelWaveStrictMiniIndex].clearDelay) or 0.12)
        end
        return true
    end

    levelWaveStrictMiniSpawnTimer = (levelWaveStrictMiniSpawnTimer or 0) - dt
    if levelWaveStrictMiniSpawnTimer > 0 then return true end

    if levelWaveStrictMiniQueue and #levelWaveStrictMiniQueue > 0 then
        local strictGroup = groups[levelWaveStrictMiniIndex]
        local rowSize = 1
        if not (strictGroup and (strictGroup.ethanAssault or strictGroup.zomoCorridor)) then
            rowSize = ethanEntryRowSize(levelWaveStrictMiniQueue)
        end
        local spacing = rowSize > 1 and math.random(28,34) or 0
        local nextIndex = levelWaveStrictMiniSpawnIndex or 0
        local rowX = GAME_W * (1.07 + nextIndex * 0.006)
        for slot = 1,rowSize do
            local kind = table.remove(levelWaveStrictMiniQueue,1)
            levelWaveStrictMiniSpawnIndex = (levelWaveStrictMiniSpawnIndex or 0) + 1
            local idx = levelWaveStrictMiniSpawnIndex
            local beforeEnemyCount = #enemies
            spawnLevelEnemy(kind,idx,wave.entryBias)

            if string.sub(tostring(kind),1,5) == "bull_" then
                debugLog(
                    "BULL SPAWN: W" .. tostring(levelWaveIndex or 0)
                    .. " M" .. tostring(levelWaveStrictMiniIndex or 0)
                    .. " | " .. tostring(kind)
                    .. " | added=" .. tostring(#enemies - beforeEnemyCount)
                )
            end

            local spawnX = GAME_W + GAME_W * (0.07 + (idx - 1) * 0.006)
            for enemyIndex=beforeEnemyCount+1,#enemies do
                local enemy = enemies[enemyIndex]
                if enemy then
                    if rowSize > 1 then
                        positionEthanEntryRowMember(enemy,slot,rowSize,spacing,rowX)
                    else
                        enemy.x = spawnX
                    end
                    enemy._waveGroupToken = levelWaveStrictMiniToken

                    if strictGroup and strictGroup.fenceCleanupGroup then
                        local cleanup = strictGroup.fenceCleanupGroup
                        enemy._fenceCleanupGroup = cleanup
                        cleanup.members[#cleanup.members+1] = {
                            unit=enemy,
                            carrier=enemy._fenceActive == true
                                or enemy.unitType == "zomo_tarcza"
                        }
                    end
                    if strictGroup and strictGroup.ethanAssault
                        and EnemyFence and EnemyFence.registerEthanAssault then
                        EnemyFence.registerEthanAssault(enemy,strictGroup,kind)
                    end
                    if strictGroup and strictGroup.pavelCover
                        and EnemyFence and EnemyFence.registerPavelCover then
                        EnemyFence.registerPavelCover(enemy,strictGroup,kind)
                    end
                    if tonumber(activeMapBattleTier)==3 and enemy._bullCoverMode
                        and BullTactic and BullTactic.registerCleanV2 then
                        local fenceCount,bullCount=0,0
                        for _,k in ipairs(strictGroup and strictGroup.kinds or {}) do
                            if k=="bull_fence" then fenceCount=fenceCount+1 end
                            if k=="bull_byk" then bullCount=bullCount+1 end
                        end
                        if strictGroup and strictGroup.bullCleanV2SharedFormation then
                            enemy._bullCoverGroup = tostring(levelWaveIndex or 0)
                                .. ':mini:' .. tostring(strictGroup.bullCleanV2FormationIndex)
                            fenceCount=strictGroup.bullCleanV2ExpectedFences or fenceCount
                            bullCount=strictGroup.bullCleanV2ExpectedBulls or bullCount
                        end
                        BullTactic.registerCleanV2(enemy,fenceCount,bullCount)
                    end
                    if strictGroup and kind == "zomo_tarcza" then
                        -- Zwykla grupa tarczownikow: rozklada sie w naturalna linie.
                        -- 1 sztuka celuje w srodek/linie HERO, kilka sztuk rozchodzi sie
                        -- symetrycznie gora/dol zamiast nakladac sie jeden na drugiego.
                        local shieldCount = 0
                        for _,groupKind in ipairs(strictGroup.kinds or {}) do
                            if groupKind == "zomo_tarcza" then
                                shieldCount = shieldCount + 1
                            end
                        end

                        local shieldSlot = 1
                        for _,other in ipairs(enemies or {}) do
                            if other ~= enemy
                            and other._waveGroupToken == levelWaveStrictMiniToken
                            and other.unitType == "zomo_tarcza"
                            then
                                shieldSlot = shieldSlot + 1
                            end
                        end

                        enemy._zomoFormationSlot = shieldSlot
                        enemy._zomoFormationCount = math.max(1,shieldCount)
                    end

                    if strictGroup and strictGroup.zomoCorridor == true then
                        enemy._zomoCorridorToken = levelWaveStrictMiniToken
                        enemy._zomoCorridorExpectedShields = 0
                        enemy._zomoCorridorExpectedRunners = 0
                        enemy._zomoCorridorExpectedSupports = 0
                        for _,groupKind in ipairs(strictGroup.kinds or {}) do
                            if groupKind == "zomo_tarcza" then
                                enemy._zomoCorridorExpectedShields = enemy._zomoCorridorExpectedShields + 1
                            elseif groupKind == "zomo1" then
                                enemy._zomoCorridorExpectedRunners = enemy._zomoCorridorExpectedRunners + 1
                            elseif groupKind == "zomo_andrzej" then
                                enemy._zomoCorridorExpectedSupports = enemy._zomoCorridorExpectedSupports + 1
                            end
                        end

                        if kind == "zomo_tarcza" then
                            enemy._zomoCorridorRole = "shield"

                            local slot = 1
                            for _,other in ipairs(enemies or {}) do
                                if other ~= enemy
                                and other._zomoCorridorToken == levelWaveStrictMiniToken
                                and other._zomoCorridorRole == "shield" then
                                    slot = slot + 1
                                end
                            end

                            enemy._zomoCorridorSlot = slot
                            enemy._zomoCorridorPhase = "forming"
                        elseif kind == "zomo1" then
                            enemy._zomoCorridorRole = "runner"
                            enemy._zomoCorridorHold = true

                            local slot = 1
                            for _,other in ipairs(enemies or {}) do
                                if other ~= enemy
                                and other._zomoCorridorToken == levelWaveStrictMiniToken
                                and other._zomoCorridorRole == "runner" then
                                    slot = slot + 1
                                end
                            end

                            local runnerCount = 0
                            for _,groupKind in ipairs(strictGroup.kinds or {}) do
                                if groupKind == "zomo1" then
                                    runnerCount = runnerCount + 1
                                end
                            end

                            enemy._zomoCorridorSlot = slot
                            enemy._zomoCorridorCount = math.max(1,runnerCount)
                        elseif kind == "zomo_andrzej" then
                            enemy._zomoCorridorRole = "support"
                            local slot = 1
                            for _,other in ipairs(enemies or {}) do
                                if other ~= enemy
                                and other._zomoCorridorToken == levelWaveStrictMiniToken
                                and other._zomoCorridorRole == "support" then
                                    slot = slot + 1
                                end
                            end
                            enemy._zomoCorridorSlot = slot
                        end
                    end
                end
            end

        end

        local interval = wave.spawnInterval or 0.02
        if rowSize > 1 and levelWaveStrictMiniQueue[1] == "ethan" then
            interval = nextEthanEntryDelay(interval)
        end
        levelWaveStrictMiniSpawnTimer = interval
    end

    if levelWaveStrictMiniQueue and #levelWaveStrictMiniQueue == 0 then
        levelWaveStrictMiniQueue = nil
        levelWaveStrictMiniWaiting = true
        local group = groups[levelWaveStrictMiniIndex]
        if group and group.fenceCleanupGroup and not group.fenceCleanupSpawnComplete then
            group.fenceCleanupSpawnComplete = true
            local cleanup = group.fenceCleanupGroup
            cleanup.pendingGroups = math.max(0,cleanup.pendingGroups-1)
        end
        levelWaveStrictMiniClearTimer = (group and group.clearDelay) or 0.12
    end

    return true
end


------------------------------------------------
-- ZOMO CORRIDOR TEST TACTIC
------------------------------------------------

zomoCorridorStates = zomoCorridorStates or {}

local function livingZomoCorridorUnits(token,role)
    local out = {}
    for _,enemy in ipairs(enemies or {}) do
        if enemy
        and enemy._zomoCorridorToken == token
        and enemy._zomoCorridorRole == role
        and not enemy.removed
        and (not enemy.isAlive or enemy:isAlive())
        then
            table.insert(out,enemy)
        end
    end
    return out
end

local function countLivingZomoRangedHeroes()
    local n = 0

    for _,hero in ipairs(heroes or {}) do
        if hero
        and hero ~= izzy
        and hero.unitType ~= "izzy"
        and not hero.removed
        and hero.isAlive
        and hero:isAlive()
        then
            local class = getHeroDevelopmentClass and getHeroDevelopmentClass(hero) or nil
            if class == "ranged" then
                n = n + 1
            end
        end
    end

    return n
end

local function countLivingZomoFrontlineHeroes()
    local n = 0

    for _,hero in ipairs(heroes or {}) do
        if hero
        and hero ~= izzy
        and hero.unitType ~= "izzy"
        and not hero.removed
        and hero.isAlive
        and hero:isAlive()
        then
            local class = getHeroDevelopmentClass and getHeroDevelopmentClass(hero) or nil
            if class == "melee" or class == "tank" or class == "bleed" then
                n = n + 1
            end
        end
    end

    return n
end

local function getLivingZomoBacklineCenterY(defaultY)
    local sum,count = 0,0

    for _,hero in ipairs(heroes or {}) do
        if hero
        and not hero.removed
        and hero.isAlive
        and hero:isAlive()
        then
            local class = getHeroDevelopmentClass and getHeroDevelopmentClass(hero) or nil
            if hero == izzy or hero.unitType == "izzy" or class == "ranged" then
                sum = sum + (hero.y or defaultY or GAME_H*0.50)
                count = count + 1
            end
        end
    end

    if izzy
    and not izzy.removed
    and izzy.isAlive
    and izzy:isAlive()
    then
        local alreadyInHeroes = false
        for _,hero in ipairs(heroes or {}) do
            if hero == izzy then alreadyInHeroes = true break end
        end
        if not alreadyInHeroes then
            sum = sum + (izzy.y or defaultY or GAME_H*0.50)
            count = count + 1
        end
    end

    if count > 0 then return sum/count end
    return defaultY or GAME_H*0.50
end

-- CLEAN ESCORT: live shield wall is the moving boundary for the rear ranks.
-- Larger X = further BEHIND the wall (enemies march from right to left).
local function getCleanEscortFloor(enemy)
    if not enemy or not enemy._zomoCorridorToken
        or enemy._zomoCorridorReleased == true then return nil end
    local role=enemy._zomoCorridorRole
    if role ~= "runner" and role ~= "support" then return nil end
    local state=zomoCorridorStates and zomoCorridorStates[enemy._zomoCorridorToken]
    if state and (state.phase == "rush" or state.phase == "advance"
        or state.phase == "closing" or state.phase == "hold") then return nil end
    local front=nil
    for _,shield in ipairs(enemies or {}) do
        if shield._zomoCorridorToken == enemy._zomoCorridorToken
            and shield._zomoCorridorRole == "shield"
            and not shield.removed and shield.isAlive and shield:isAlive() then
            -- The rearmost live shield sets the safe boundary: none of the
            -- support column can overtake even a shield still joining the line.
            front=math.max(front or -math.huge,shield.x or GAME_W)
        end
    end
    if not front then return nil end -- complete loss of shield cover => release
    local gap=(role == "runner") and GAME_W*0.050 or GAME_W*0.135
    return front+gap
end

function updateZomoCorridorTactics(dt)
    local tokens = {}

    for _,enemy in ipairs(enemies or {}) do
        if enemy and enemy._zomoCorridorToken and not enemy.removed then
            tokens[enemy._zomoCorridorToken] = true
        end
    end

    for token,_ in pairs(tokens) do
        local state = zomoCorridorStates[token]
        if not state then
            state = {
                phase = "forming",
                timer = 0
            }
            zomoCorridorStates[token] = state
        end

        local shields = livingZomoCorridorUnits(token,"shield")
        local runners = livingZomoCorridorUnits(token,"runner")

        local minY = StageLayout and StageLayout.moveMinY or GAME_H*0.16
        local maxY = StageLayout and StageLayout.moveMaxY or GAME_H*0.84
        local midY = (minY+maxY)*0.5
        local spanY = math.max(1,maxY-minY)
        local lineX = GAME_W*0.48
        local supports = livingZomoCorridorUnits(token,"support")
        -- The formation cannot open while this minifala is still spawning.
        -- Counts of LIVING units alone are not enough (some may already have died).
        local spawnComplete = (levelWaveStrictMiniToken ~= token)
            or (levelWaveStrictMiniToken == token
                and levelWaveStrictMiniWaiting == true)

        for _,unit in ipairs(shields) do
            if unit._boloTacticGroup and not unit._boloTacticGroup.fenceCleanupSpawnComplete then spawnComplete=false end
        end

        -- During approach, the entire protected column follows the current
        -- shield wall, rather than running to a fixed point in mid-field.
        local escortWallX=lineX
        for _,shield in ipairs(shields) do
            escortWallX=math.max(escortWallX,shield.x or lineX)
        end

        -- FORMING: tarczownicy ustawiaja zwarty mur na srodku.
        if state.phase == "forming" then
            local readyCount = 0
            local allEntered = #shields > 0

            local shieldCountForLine = math.max(1,#shields)
            for _,shield in ipairs(shields) do
                local slot = math.max(1,math.min(shieldCountForLine,shield._zomoCorridorSlot or 1))
                local t = (shieldCountForLine <= 1) and 0.5 or ((slot-1)/(shieldCountForLine-1))
                shield._zomoCorridorTargetX = lineX
                shield._zomoCorridorTargetY = midY + (t-0.5)*spanY*0.30
                shield._zomoCorridorPhase = "forming"

                if shield.stageEntryComplete == false then
                    allEntered = false
                end

                -- Nie wymagamy juz idealnego trafienia wszystkich 8 jednostek
                -- co do piksela. Wystarczy, ze mur realnie stoi na pozycji.
                local xReady = math.abs((shield.x or lineX)-lineX) <= GAME_W*0.024
                local yReady = math.abs((shield.y or midY)-shield._zomoCorridorTargetY) <= GAME_H*0.050
                if xReady and yReady then
                    readyCount = readyCount + 1
                end
            end

            -- ZOMO1 czekaja za zwartym murem.
            for _,runner in ipairs(runners) do
                local count = math.max(1,runner._zomoCorridorCount or #runners)
                local slot = math.max(1,runner._zomoCorridorSlot or 1)
                local firstRowCount = math.ceil(count/2)

                local row = (slot <= firstRowCount) and 1 or 2
                local rowSlot = (row == 1) and slot or (slot-firstRowCount)
                local rowCount = (row == 1) and firstRowCount or math.max(1,count-firstRowCount)
                local centered = rowSlot - (rowCount+1)*0.5

                runner._zomoCorridorHold = true
                runner._zomoCorridorWaitX = escortWallX + GAME_W*(0.090 + (row-1)*0.028)
                runner._zomoCorridorWaitY = midY + centered*GAME_H*0.030
            end

            -- Andrzej stays BEHIND ZOMO1 and the shield wall, but can
            -- throw gas and heal from that protected support position.
            local supportsReady = true
            local supportCount = math.max(1,#supports)
            for _,support in ipairs(supports) do
                local slot = support._zomoCorridorSlot or 1
                local centered = slot - (supportCount+1)*0.5
                support._zomoCorridorSupportX = escortWallX + GAME_W*0.205
                support._zomoCorridorSupportY = midY + centered*GAME_H*0.045
                support._zomoCorridorSupportActive = true
                if support.stageEntryComplete == false
                    or math.abs((support.x or 0)-support._zomoCorridorSupportX) > GAME_W*0.055 then
                    supportsReady = false
                end
            end
            local runnersReady = true
            for _,runner in ipairs(runners) do
                if runner.stageEntryComplete == false
                    or runner._zomoCorridorParked ~= true then
                    runnersReady = false
                end
            end
            local fullGroupEntered = spawnComplete

            -- Specjalne otwarcie formacji dziala od 4 zywych tarczownikow.
            -- Gdy mur raz jest ustawiony, "uzbrajamy" taktyke. Drobne ruchy,
            -- kontakt z HERO albo pojedynczy piksel odchylenia nie zeruja juz
            -- odliczania. To usuwa zawieszanie sie fazy FORMING.
            local requiredReady = math.max(4,math.ceil(#shields * 0.75))

            if #shields >= 4 and fullGroupEntered and allEntered
               and runnersReady and supportsReady
               and readyCount >= requiredReady then
                state.formationArmed = true
            end

            if #shields < 4 then
                state.formationArmed = false
                state.timer = 0
                -- Fallback: when the shield wall is destroyed before forming,
                -- do not trap surviving runners/supports behind a non-existent wall.
                if spawnComplete or #shields == 0 then
                    state.phase = "rush"
                    for _,support in ipairs(supports) do
                        support._zomoCorridorSupportActive = false
                    end
                    for _,runner in ipairs(runners) do
                        runner._zomoCorridorHold = false
                        runner._zomoCorridorReleased = true
                        runner._zomoCorridorRush = true
                        runner._zomoCorridorParked = false
                        local count = math.max(1,runner._zomoCorridorCount or #runners)
                        local centered = (runner._zomoCorridorSlot or 1)-(count+1)*0.5
                        runner._zomoCorridorRushX = lineX - GAME_W*0.060
                        runner._zomoCorridorRushY = midY + centered*GAME_H*0.009
                    end
                end
            elseif state.formationArmed == true then
                state.timer = (state.timer or 0) + dt
                if state.timer >= 2.00 then
                    state.phase = "opening"
                    state.timer = 0
                    state.formationArmed = nil
                end
            end

        -- OPENING: trzech w dol, trzech w gore, srodek robi sie pusty.
        elseif state.phase == "opening" then
            local allOpen = #shields > 0
            local shieldCountOpen = math.max(1,#shields)
            local lowerCount = math.floor(shieldCountOpen/2)
            local upperCount = shieldCountOpen - lowerCount

            for _,shield in ipairs(shields) do
                local slot = math.max(1,math.min(shieldCountOpen,shield._zomoCorridorSlot or 1))
                local targetNorm

                if slot <= lowerCount then
                    -- Delikatne zejscie jednej polowy w dol.
                    local denom = math.max(1,lowerCount-1)
                    targetNorm = 0.34 + ((slot-1)/denom)*0.10
                else
                    -- Delikatne wejscie drugiej polowy w gore.
                    local upperSlot = slot-lowerCount
                    local denom = math.max(1,upperCount-1)
                    targetNorm = 0.56 + ((upperSlot-1)/denom)*0.10
                end

                shield._zomoCorridorTargetX = lineX
                shield._zomoCorridorTargetY = minY + spanY*targetNorm
                shield._zomoCorridorPhase = "opening"

                if math.abs((shield.y or 0)-shield._zomoCorridorTargetY) > GAME_H*0.018 then
                    allOpen = false
                end
            end

            for _,runner in ipairs(runners) do
                local count = math.max(1,runner._zomoCorridorCount or #runners)
                local slot = math.max(1,runner._zomoCorridorSlot or 1)
                local firstRowCount = math.ceil(count/2)

                local row = (slot <= firstRowCount) and 1 or 2
                local rowSlot = (row == 1) and slot or (slot-firstRowCount)
                local rowCount = (row == 1) and firstRowCount or math.max(1,count-firstRowCount)
                local centered = rowSlot - (rowCount+1)*0.5

                runner._zomoCorridorHold = true
                runner._zomoCorridorWaitX = lineX + GAME_W*(0.090 + (row-1)*0.028)
                runner._zomoCorridorWaitY = midY + centered*GAME_H*0.030
            end

            -- Po rozpoczeciu otwierania nie czekamy juz na idealne ustawienie
            -- kazdej tarczy co do piksela. Luka fizycznie powstaje szybko, wiec
            -- po stalej chwili ZOMO1 dostaja rozkaz szarzy.
            state.timer = (state.timer or 0) + dt

            if state.timer >= 0.70 then
                state.phase = "rush"
                state.timer = 0

                for _,support in ipairs(supports) do
                    support._zomoCorridorSupportActive = false
                end
                for _,runner in ipairs(runners) do
                    runner._zomoCorridorHold = false
                    runner._zomoCorridorReleased = true
                    runner._zomoCorridorRush = true
                    runner._zomoCorridorParked = false

                    -- Najpierw MUSI przebiec przez srodek wyrwy.
                    -- Dopiero po przekroczeniu muru wraca zwykly targeting.
                    local count = math.max(1,runner._zomoCorridorCount or #runners)
                    local slot = math.max(1,runner._zomoCorridorSlot or 1)
                    local centered = slot - (count+1)*0.5
                    runner._zomoCorridorRushX = lineX - GAME_W*0.060
                    runner._zomoCorridorRushY = midY + centered*GAME_H*0.009
                end
            end

        -- RUSH: tarcze trzymaja otwarty korytarz, ZOMO1 wbiegaja do walki.
        elseif state.phase == "rush" then
            -- FAILSAFE: podczas calej fazy RUSH zaden ZOMO1 nie moze zostac
            -- z flaga HOLD po starej fazie parkowania. Wymuszamy szarze co klatke.
            for _,runner in ipairs(runners) do
                runner._zomoCorridorHold = false
                runner._zomoCorridorReleased = true
                -- An engaged runner has already contacted a HERO or completed
                -- its sprint. Do not restart RUSH and cancel the first attack.
                if runner._zomoCorridorChargeEngaged ~= true then
                    runner._zomoCorridorRush = true
                end
                runner._zomoCorridorParked = false

                if runner._zomoCorridorRushX == nil and runner._zomoCorridorChargeEngaged ~= true then
                    local count = math.max(1,runner._zomoCorridorCount or #runners)
                    local slot = math.max(1,runner._zomoCorridorSlot or 1)
                    local centered = slot - (count+1)*0.5
                    runner._zomoCorridorRushX = lineX - GAME_W*0.060
                    runner._zomoCorridorRushY = midY + centered*GAME_H*0.009
                end
            end

            local shieldCountOpen = math.max(1,#shields)
            local lowerCount = math.floor(shieldCountOpen/2)
            local upperCount = shieldCountOpen - lowerCount

            for _,shield in ipairs(shields) do
                local slot = math.max(1,math.min(shieldCountOpen,shield._zomoCorridorSlot or 1))
                local targetNorm

                if slot <= lowerCount then
                    local denom = math.max(1,lowerCount-1)
                    targetNorm = 0.34 + ((slot-1)/denom)*0.10
                else
                    local upperSlot = slot-lowerCount
                    local denom = math.max(1,upperCount-1)
                    targetNorm = 0.56 + ((upperSlot-1)/denom)*0.10
                end

                shield._zomoCorridorTargetX = lineX
                shield._zomoCorridorTargetY = minY + spanY*targetNorm
                shield._zomoCorridorPhase = "open"
            end

            -- Mur pozostaje otwarty podczas szarzy, ale jak w systemie FENCE:
            -- gdy gracz nie ma juz zadnego MELEE / TANK / BLEED, tarczownicy
            -- nie stoja biernie. Cala linia rusza dalej na RANGED + IZZY.
            -- Nie trzeba czekac na smierc wszystkich ZOMO1.
            local frontlineAlive = countLivingZomoFrontlineHeroes()
            if #runners == 0 or frontlineAlive <= 0 then
                state.phase = "advance"
                state.advanceX = lineX
                state.timer = 0
            end

        -- ADVANCE: po wybiciu szarzy tarczownicy sami przesuwaja front.
        elseif state.phase == "advance" then
            -- Jak FENCE: po utracie frontu gracza cala linia zdobywa teren.
            -- Nie polujemy pojedynczo na RANGED, bo rozbiloby to mur. Zamiast
            -- tego tarczownicy maszeruja razem i kontaktowo bija/pushuja kazdego
            -- RANGED oraz IZZY'EGO, ktory znajdzie sie na drodze.
            local slowAdvance = GAME_W * 0.018 * dt
            local izzyX =
                (izzy and izzy.x)
                or (StageLayout and StageLayout.combatLeftX)
                or GAME_W*0.10
            local finalX = izzyX + GAME_W*0.055

            state.advanceX =
                math.max(
                    finalX,
                    (state.advanceX or lineX) - slowAdvance
                )

            local targetCenterY = getLivingZomoBacklineCenterY(midY)
            local shieldCountAdvance = math.max(1,#shields)

            for _,shield in ipairs(shields) do
                local slot =
                    math.max(
                        1,
                        math.min(
                            shieldCountAdvance,
                            shield._zomoCorridorSlot or 1
                        )
                    )

                local t =
                    (shieldCountAdvance <= 1)
                    and 0.5
                    or ((slot-1)/(shieldCountAdvance-1))

                shield._zomoCorridorTargetX = state.advanceX
                shield._zomoCorridorTargetY =
                    math.max(
                        minY,
                        math.min(
                            maxY,
                            targetCenterY + (t-0.5)*spanY*0.30
                        )
                    )
                shield._zomoCorridorForceIzzy = true
                shield._zomoCorridorPhase = "advance"
            end

        -- CLOSING: zachowane dla innych przyszlych wariantow.
        elseif state.phase == "closing" then
            local allClosed = #shields > 0
            local shieldCountForLine = math.max(1,#shields)
            for _,shield in ipairs(shields) do
                local slot = math.max(1,math.min(shieldCountForLine,shield._zomoCorridorSlot or 1))
                local t = (shieldCountForLine <= 1) and 0.5 or ((slot-1)/(shieldCountForLine-1))
                shield._zomoCorridorTargetX = lineX
                shield._zomoCorridorTargetY = midY + (t-0.5)*spanY*0.30
                shield._zomoCorridorPhase = "closing"

                if math.abs((shield.y or 0)-shield._zomoCorridorTargetY) > GAME_H*0.018 then
                    allClosed = false
                end
            end

            if allClosed then
                state.phase = "hold"
            end

        elseif state.phase == "hold" then
            local shieldCountForLine = math.max(1,#shields)
            for _,shield in ipairs(shields) do
                local slot = math.max(1,math.min(shieldCountForLine,shield._zomoCorridorSlot or 1))
                local t = (shieldCountForLine <= 1) and 0.5 or ((slot-1)/(shieldCountForLine-1))
                shield._zomoCorridorTargetX = lineX
                shield._zomoCorridorTargetY = midY + (t-0.5)*spanY*0.30
                shield._zomoCorridorPhase = "hold"
            end
        end
    end
end

local function strictMiniEnemyIsReallyAlive(enemy)
    if not enemy or enemy.removed then return false end
    if enemy.dead == true then return false end

    local hp = tonumber(enemy.hp)
    if hp ~= nil and hp <= 0 then return false end

    if type(enemy.isAlive) == "function" then
        local ok,alive = pcall(enemy.isAlive,enemy)
        if ok then return alive == true end
    end

    -- Tylko jako ostatni fallback traktujemy obiekt jako zywy.
    return true
end

function countLivingEnemiesInWaveGroup(token)
    if not token then return 0 end
    local n = 0
    for _,enemy in ipairs(enemies or {}) do
        if
            enemy
            and enemy._waveGroupToken == token
            and strictMiniEnemyIsReallyAlive(enemy)
        then
            n = n + 1
        end
    end
    return n
end

function countLivingEnemiesInFullWave(waveIndex)
    local prefix = tostring(waveIndex or 0) .. ":"
    local n = 0
    for _,enemy in ipairs(enemies or {}) do
        local token = enemy and enemy._waveGroupToken or nil
        if
            enemy
            and type(token) == "string"
            and string.sub(token,1,#prefix) == prefix
            and strictMiniEnemyIsReallyAlive(enemy)
        then
            n = n + 1
        end
    end
    return n
end


-- KONCOWKA ARENY: ostatnia fala i jej dwie ostatnie minifale (np. F4 m9-m10).
-- StageHUD pulsuje wtedy liczba fal (04), zeby gracz wiedzial, ze to finisz.
function isArenaFinalMiniWavesActive()
    if FreeFight and FreeFight.active then return false end
    if gateAssaultStarted == true then return false end
    local waves = type(LEVEL_1_WAVES) == "table" and #LEVEL_1_WAVES or 0
    if waves <= 0 or (levelWaveIndex or 0) ~= waves then return false end
    local wave = LEVEL_1_WAVES[waves]
    local groups = wave and wave.groups and #wave.groups or 0
    if groups < 2 then return true end
    local mini
    if wave.strictMiniWaves == true then
        mini = tonumber(levelWaveStrictMiniIndex) or 0
    else
        mini = tonumber(levelWaveCurrentSourceGroup) or 0
    end
    return mini >= groups - 1
end

-- Zwykle fale skonczone: ostatnia fala w pelni wypuszczona (strict: wybita).
-- Od tej chwili zaden pakiet / kontra Franco / interwencja nie moze juz wejsc,
-- bo gra czeka tylko na otwarcie bramy i STAGE CLEAR.
function areRegularWavesFinished()
    if FreeFight and FreeFight.active then return false end
    if gateAssaultStarted or stadiumRushStarted or pendingStageClearData or stageClearScreen then
        return true
    end
    local waves = type(LEVEL_1_WAVES) == "table" and #LEVEL_1_WAVES or 0
    return waves > 0 and (levelWaveIndex or 0) >= waves and not levelWaveSpawning
end

function startLevelWave(index)

    local wave =
        LEVEL_1_WAVES[index]

    if not wave then
        return
    end

    levelWaveIndex = index

    -- ACTION TIER:
    -- fale 1-3 = Tier I
    -- fale 4-6 = Tier II
    -- fale 7+  = Tier II + Tier III
    -- ACTION pool przebudowujemy TYLKO przy faktycznej zmianie tieru.
    -- Nie przy kazdej fali, bo to moglo ponownie wydawac fizyczne
    -- kopie kart globalnych, np. ODDAJ 3 KARTY.
    -- TEST NOWEGO WSPOLNEGO DECKU:
    -- przez cala plansze pozostaje aktywny Tier I ustawiony przy starcie.
    -- Nie przebudowujemy puli na fali 4/7, zeby spokojnie przetestowac
    -- wszystkie 15 BUILD Tier I oraz trzy FREE RESPECT.

    if wave.strictMiniWaves == true then
        levelWaveSpawnQueue = {}
        resetStrictMiniWaveState(wave)
    else
        levelWaveSpawnQueue =
            buildWaveQueue(
                wave
            )
        levelWaveStrictMiniGroups = nil
    end

    levelWaveSpawnTimer = 0
    levelWaveSpawnedCount = 0
    levelWaveSpawning = true
    levelWaveGroupWaiting = false
    levelWaveGroupClearTimer = 0
    levelWaveGroupAdvanceLivingOverride = nil
    levelWaveGroupClearDelayOverride = nil
    levelWaveGroupTrackedToken = nil
    levelWaveGroupTrackedThreshold = nil
    levelWaveGroupWaitElapsed = 0
    levelWaveGroupMaxWait = nil
    levelWaveCurrentGroupToken = nil
    levelWaveCurrentGroupSpawnIndex = 0
    levelWaveCurrentSourceGroup = 0
    levelWaveTriggeredGroupStarts = {}

    if index == 10 then
        boloBossSpawned = false
        boloBossDefeated = false
        boloLastBombardAt = nil
        boloBossRef = nil
        boloReinforcementQueue = {}
        boloReinforcementTimer = 0
        boloReinforcementSerial = 0
        boloEmergencyQueue = {}
        boloEmergencyTimer = 0
        boloEmergencySerial = 0
        boloEmergencyActiveId = nil
    end

    signalEnemyWaveIncoming()

    if wave.preProjectileAssault then
        startPreWaveProjectileAssault(wave.preProjectileAssault)
    end

    if wave.fenceAssault then
        startEnemyFenceWaveAssault(wave.fenceAssault)
    end

    -- Jawne ostrzezenie smietnikami przed specjalna fala.
    if wave.preBurningBinBursts then
        queueBurningBinBursts(wave.preBurningBinBursts, "enemy")
        levelWaveSpawnTimer = math.max(levelWaveSpawnTimer or 0, tonumber(wave.preBurningBinLead) or 1.0)
    elseif (tonumber(wave.preBurningBins) or 0) > 0 then
        queueBurningBins(math.floor(wave.preBurningBins), 0.45, "enemy")
        levelWaveSpawnTimer = math.max(levelWaveSpawnTimer or 0, tonumber(wave.preBurningBinLead) or 1.0)
    end

    ------------------------------------------------
    -- ENEMY BURNING BIN - TESTOWY PROGRES
    -- WAVE 5: 1
    -- WAVE 6: 1
    -- WAVE 7: 3
    -- WAVE 8: 2
    -- WAVE 9: 3
    -- WAVE 10: 4
    ------------------------------------------------
    local legacyBinWaves =
        LEVEL_1_WAVES ~= TEST_FIGHT_WAVES
        and LEVEL_1_WAVES ~= TEST_ELITE_WAVES
        and LEVEL_1_WAVES ~= TEST_BOSS_WAVES
        -- WOLNA ARENA ma wlasny generator fal - bez starych smietnikow testowych.
        and not (FreeFight and FreeFight.active)

    if legacyBinWaves and (index == 5 or index == 6) then
        queueBurningBins(1, 0.45, "enemy")
    elseif legacyBinWaves and index == 7 then
        queueBurningBins(3, 0.45, "enemy")
    elseif legacyBinWaves and index == 8 then
        queueBurningBins(2, 0.45, "enemy")
    elseif legacyBinWaves and index == 9 then
        queueBurningBins(3, 0.45, "enemy")
    elseif legacyBinWaves and index == 10 then
        queueBurningBins(4, 0.45, "enemy")
    end
end


-- Skalowanie zwyklych ENEMY wedlug aktualnego tieru mapy.
-- HP: TIER I x1.00 / TIER II x1.25 / TIER III x1.75.
-- DAMAGE jest ustawiany recznie per ENEMY/per atak, aby wzrost trudnosci
-- byl wyrazny i nie zalezal od jednego globalnego mnoznika.
local ENEMY_TIER_DAMAGE = {
    -- Nowa progresja obrazen 2026-10-06.
    -- T1 pozostaje baza.
    -- T2/T3 rosna wedlug roli jednostki, a nie jednym wspolnym mnoznikiem.
    pala = {
        damage = {12,24,40}
    },
    szczur = {
        damage = {6,13,21}
    },
    ethan = {
        punchDamage = {10,25,40},
        kickDamage = {20,35,55},
        -- Butelka na razie bez zmiany: nie byla czescia tej korekty balansu.
        bottleDamage = {10,12,18}
    },
    london = {
        damage = {15,24,38},
        bleedDamage = {3,6,10}
    },
    pavel = {
        brickDamage = {15,28,45},
        meleeDamage = {6,14,22}
    },
    byk = {
        damage = {35,65,110}
    }
}

function applyEnemyTierScaling(enemy)
    if not enemy or enemy.isBoss == true then
        return enemy
    end

    local tier = math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
    local hpMult = 1.0

    if tier == 2 then
        hpMult = 1.25
    elseif tier == 3 then
        hpMult = 1.75
    end

    -- Zachowujemy czyste HP z konstruktora i zawsze liczymy od bazy.
    enemy._tierBaseStats = enemy._tierBaseStats or {}
    local base = enemy._tierBaseStats

    if base.maxHP == nil and enemy.maxHP ~= nil then
        base.maxHP = tonumber(enemy.maxHP) or 1
    end

    if base.maxHP then
        enemy.maxHP = math.max(1, math.floor(base.maxHP * hpMult + 0.5))
        enemy.hp = enemy.maxHP
    end

    -- Dokladne wartosci obrazen dla aktualnych typow ENEMY.
    local unitType = tostring(enemy.unitType or "")
    local damageDef = ENEMY_TIER_DAMAGE[unitType]
    if damageDef then
        for field,values in pairs(damageDef) do
            if enemy[field] ~= nil and values[tier] ~= nil then
                enemy[field] = values[tier]
            end
        end
    end

    enemy._tierScalingApplied = true
    enemy._tierScalingTier = tier
    enemy._tierHpMultiplier = hpMult

    -- SYSTEM PAKIETOW: kolumny 5-12 skaluja zwykle fale wg rozwoju gracza R.
    enemy._waveRScaled = nil
    if PackageDirector and PackageDirector.applyWaveBoost then
        PackageDirector:applyWaveBoost(enemy)
    end

    return enemy
end


function applyWaveEntryBiasToEnemy(
    enemy,
    entryBias
)

    if not enemy then
        return
    end

    entryBias =
        entryBias
        or "neutral"

    enemy.entryBias =
        entryBias

    enemy._entryBiasActive =
        entryBias == "top"
        or entryBias == "bottom"
end


function spawnLevelEnemy(
    kind,
    index,
    entryBias
)

    if kind == "pala" then

        spawnTestPala(
            index,
            entryBias
        )

    elseif kind == "szczur" then

        spawnTestSzczur(
            index,
            entryBias
        )

    elseif kind == "pavel" then

        spawnTestPavel(
            index,
            entryBias
        )

    elseif kind == "byk" then

        spawnTestByk(
            index,
            entryBias
        )

    elseif kind == "ethan" then

        spawnTestEthan(
            index,
            entryBias
        )

    elseif kind == "london" then

        spawnTestLondon(
            index,
            entryBias
        )

    elseif kind == "zomo1" then

        spawnTestZomo1(
            index,
            entryBias
        )

    elseif kind == "zomo_tarcza" then

        spawnTestZomoTarcza(
            index,
            entryBias
        )

    elseif kind == "zomo_andrzej" then

        spawnTestPanAndrzej(
            index,
            entryBias
        )

    elseif kind == "fence" then

        local fenceKind = (index % 2 == 0) and "ethan" or "szczur"
        local enemy = spawnFenceCarrierForWave(fenceKind,index,3)
        if enemy then
            applyWaveEntryBiasToEnemy(enemy,entryBias)
        end

    elseif kind == "fence_pavel" then

        local pavel = spawnFenceSupportPavel(index)
        if pavel then
            applyWaveEntryBiasToEnemy(pavel,entryBias)
        end

    elseif kind == "bull_byk" then

        local byk = spawnTestByk(index,entryBias)
        if byk then
            byk._bullCoverMode = true
            byk._bullCoverRole = "bull"
            byk._bullCoverGroup = (levelWaveStrictMiniToken or tostring(levelWaveIndex or 0))
            byk._bullCoverSlot = index
        end

    elseif kind == "bull_fence" then

        local fenceKind = (index % 2 == 0) and "ethan" or "szczur"
        local enemy = spawnFenceCarrierForWave(fenceKind,index,3)
        if enemy then
            applyWaveEntryBiasToEnemy(enemy,entryBias)
            enemy._bullCoverMode = true
            enemy._bullCoverRole = "fence"
            enemy._bullCoverSpawnMaxX = math.max(enemy.x or GAME_W*1.08,GAME_W*1.08)
            enemy._bullCoverGroup = (levelWaveStrictMiniToken or tostring(levelWaveIndex or 0))
            enemy._bullCoverSlot = index
        end

    elseif kind == "bull_ethan" or kind == "bull_london" or kind == "bull_pala" or kind == "bull_szczur" then

        local baseKind = string.gsub(kind,"^bull_","")
        local before = #enemies
        spawnLevelEnemy(baseKind,index,entryBias)
        for i=before+1,#enemies do
            local enemy = enemies[i]
            if enemy then
                enemy._bullCoverMode = true
                enemy._bullCoverRole = "infantry"
                enemy._bullCoverSpawnMaxX = math.max(enemy.x or GAME_W*1.08,GAME_W*1.08)
                enemy._bullCoverGroup = (levelWaveStrictMiniToken or tostring(levelWaveIndex or 0))
                enemy._bullCoverSlot = index
            end
        end

    elseif kind == "bull_pavel" then

        local pavel = spawnTestPavel(index,entryBias)
        if pavel then
            pavel._bullCoverMode = true
            pavel._bullCoverRole = "pavel"
            pavel._bullCoverSpawnMaxX = math.max(pavel.x or GAME_W*1.08,GAME_W*1.08)
            pavel._bullCoverGroup = (levelWaveStrictMiniToken or tostring(levelWaveIndex or 0))
            pavel._bullCoverSlot = index
        end

    elseif kind == "bolo" then

        spawnTestBolo()
    end
end


function spawnTestBolo()

    if boloBossSpawned then
        return boloBossRef
    end

    if not Bolo then
        return nil
    end

    local boss = Bolo()

    boloBossSpawned = true
    boloBossDefeated = false
    boloLastBombardAt = nil
    boloBossRef = boss

    table.insert(enemies,boss)

    local currentWave = LEVEL_1_WAVES and LEVEL_1_WAVES[levelWaveIndex or 0] or nil
    local openingFence = currentWave and math.floor(tonumber(currentWave.boloOpeningFence) or 0) or 0
    if openingFence > 0 and startEnemyFenceWaveAssault then
        startEnemyFenceWaveAssault({carriers=openingFence,pavels=0})
    end

    if queueBoloReinforcementWave then queueBoloReinforcementWave(1,true) end
    return boss
end


function onBoloDefeated(boss)
    if boss and boss.unitType == "bolo" then
        boloBossDefeated = true
        -- UKONCZ GRE: tylko prawdziwy final z mapy (nie test TWORCY).
        if activeMapBattleNodeType == "boss" and not developerBossTestActive
            and achievementManager and achievementManager.add then
            achievementManager:add("game_completed",1)
        end
        -- STATYSTYKI TESTU: final = wygrana arena + wygrany run, koniec liczenia.
        if activeMapBattleNodeType == "boss" and not developerBossTestActive and PlaytestStats then
            PlaytestStats:add("arenasWon")
            PlaytestStats:add("runsWon")
            PlaytestStats:finish()
        end
        finalBossStorySnapshot = {
            boloX = boss.x,
            boloY = boss.y,
            iziY = izzy and izzy.y or nil
        }
        -- Bolo is the final objective: treat his death as the destroyed gate.
        -- Keep the standard stage-clear sequence, regardless of living minions.
        if gate then
            gate.hp = 0
            gate.dead = true
            gate.destroyed = true
            gate.vulnerable = false
        end
        gateAssaultStarted = true
        stadiumRushStarted = true
        if stadiumScene then stadiumScene:setGateOpen(true) end
        -- Cancel all unlaunched special support, including HP-threshold rushes.
        boss._healthOrders={};boss._healthOrder=nil;boss._healthRushQueue={}
        boss._healthZomoRemaining=0
        stopAllBurningBinSounds()
        bricks={};bottles={};bigBerthas={};gasGrenades={};flyingBins={};burningBins={}
        if combatText then combatText.items={};combatText.bossSpeechQueue={} end
        -- Po smierci BOLO nie wychodza juz kolejne elementy fal.
        boloReinforcementQueue = {}
        boloEmergencyQueue = {}
        preWaveProjectileAssaultState=nil
        if PackageDirector then PackageDirector.waveBombards={} PackageDirector.waveBombardActive=false end
        boss._bombardmentOrder=nil
        for i=#(burningBinSpawnQueue or {}),1,-1 do
            if burningBinSpawnQueue[i]._boloSupport then table.remove(burningBinSpawnQueue,i) end
        end
        -- Nie wpuszczamy jednostek oczekujacych jeszcze na wejscie.
        if pendingEnemyEntries then pendingEnemyEntries = {} end
    end
end


function getBoloActiveReinforcementAlive()

    if not boloActiveReinforcementId then
        return 0
    end

    local alive = 0

    for _,enemy in ipairs(enemies or {}) do
        if
            enemy
            and not enemy.removed
            and enemy._boloReinforcementId == boloActiveReinforcementId
            and enemy.isAlive
            and enemy:isAlive()
        then
            alive = alive + 1
        end
    end

    return alive
end


-- One reinforcement system for both the map finale and developer test.
local BOLO_MINION_CAP=36
local BOLO_REINFORCEMENT_POOLS={
 [1]={
  {fence=4,pavel=8,london=2,szczur=2,_pavelCover=true},
  {bullFence=4,bullByk=4,bullLondon=4,bullSzczur=2,bullEthan=2},
  {fence=4,ethan=8,london=2,szczur=2,_ethanAssault=true},
  {zomo_tarcza=4,zomo1=6,zomo_andrzej=1,_zomoCorridor=true}
 },
 [2]={
  {fence=5,pavel=10,london=3,szczur=2,_pavelCover=true},
  {bullFence=5,bullByk=5,bullLondon=4,bullSzczur=3,bullEthan=2},
  {fence=5,ethan=10,london=3,szczur=2,_ethanAssault=true},
  {zomo_tarcza=5,zomo1=7,zomo_andrzej=1,_zomoCorridor=true}
 },
 [3]={
  {fence=6,pavel=12,london=3,szczur=3,_pavelCover=true},
  {bullFence=6,bullByk=6,bullLondon=4,bullSzczur=4,bullEthan=3},
  {fence=6,ethan=12,london=3,szczur=3,_ethanAssault=true},
  {zomo_tarcza=6,zomo1=8,zomo_andrzej=2,_zomoCorridor=true}
 }
}

function isBoloReinforcementClearedEnough()
    if #(boloReinforcementQueue or {})>0 then return false end
    if not boloActiveReinforcementId or (boloActiveReinforcementTotal or 0)<=0 then return true end
    return getBoloActiveReinforcementAlive()<=math.floor(boloActiveReinforcementTotal*.15+.0001)
end

local function nextBoloTactic(boss,phase)
    boss._reinforcementBags=boss._reinforcementBags or {}
    local bag=boss._reinforcementBags[phase]
    if not bag or #bag==0 then
        bag={1,2,3,4}
        for i=#bag,2,-1 do local j=math.random(1,i);bag[i],bag[j]=bag[j],bag[i] end
        -- Only the encounter opening is fixed; keep the other three shuffled.
        if phase==1 and boss._lastReinforcementTactic==nil then
            for i,tactic in ipairs(bag) do
                if tactic==2 then bag[1],bag[i]=bag[i],bag[1];break end
            end
        end
        if bag[1]==boss._lastReinforcementTactic then bag[1],bag[2]=bag[2],bag[1] end
        boss._reinforcementBags[phase]=bag
    elseif bag[1]==boss._lastReinforcementTactic and #bag>1 then
        bag[1],bag[2]=bag[2],bag[1]
    end
    -- KORYTARZ ZOMO (4): pierwszy raz losowo w fali 6-8, nigdy w fali tuz po
    -- bombardowaniu Bolo (5, 9, 13...). Dalej normalnie z worka.
    local nextMini=(boloBossReinforcementSerial or 0)+1
    boss._zomoWave=boss._zomoWave or math.random(6,8)
    local function zomoAllowed(n)
        return n>=boss._zomoWave and not (n>1 and (n-1)%4==0)
    end
    local tactic=nil
    if nextMini==boss._zomoWave and zomoAllowed(nextMini) then
        for i,t in ipairs(bag) do if t==4 then tactic=table.remove(bag,i);break end end
    end
    tactic=tactic or table.remove(bag,1)
    if tactic==4 and not zomoAllowed(nextMini) then
        table.insert(bag,4)
        local options={}
        for _,t in ipairs({1,2,3}) do
            if t~=boss._lastReinforcementTactic then options[#options+1]=t end
        end
        tactic=options[math.random(#options)]
        for i=#bag,1,-1 do if bag[i]==tactic then table.remove(bag,i);break end end
    end
    boss._lastReinforcementTactic=tactic
    return tactic
end

function startBoloSupportBombardment(boss)
    if not boss or boss~=boloBossRef or boloBossDefeated or not boss:isAlive()
        or preWaveProjectileAssaultState then return false end
    -- Bombardowanie Bolo rosnie z faza: 1 = S (bez mnoznika R), 2 = M, 3 = L.
    local phase=math.max(1,math.min(3,boss.bossPhase or 1))
    boloLastBombardAt=boloBattleClock()
    startPreWaveProjectileAssault({packageStyle=true,label="BOLO faza "..phase,
        forceSize=phase,forceScale=1})
    -- Plonace smietniki: faza 1 brak, faza 2 jeden (3 s), faza 3 dwa (3 s i 6 s), pojedynczo.
    local before=#burningBinSpawnQueue
    local bursts={}
    local plan=PACKAGE_SETTINGS.bombardPlan
    for _,at in ipairs(plan and plan.boloBinAt[phase] or {}) do
        bursts[#bursts+1]={count=1,at=at,between=.35}
    end
    queueBurningBinBursts(bursts,'enemy')
    for i=before+1,#burningBinSpawnQueue do burningBinSpawnQueue[i]._boloSupport=true end
    return true
end

function queueBoloReinforcementWave(phase,force)
    local boss=boloBossRef
    if boloBossDefeated or not boss or not boss.isAlive or not boss:isAlive()
        or not isBoloReinforcementClearedEnough() then return false end
    phase=math.max(1,math.min(3,math.floor(tonumber(phase) or 1)))
    local living=0
    for _,unit in ipairs(enemies or {}) do
        -- HP-threshold ZOMO are an independent rush, not part of the normal-wave cap.
        if unit~=boss and not unit._boloHealthRush and not unit.removed
            and unit.isAlive and unit:isAlive() then living=living+1 end
    end
    -- Reserve enough slots before consuming a shuffled choice.
    local largest=phase==1 and 16 or (phase==2 and 20 or 24)
    if living+#(boloReinforcementQueue or {})+largest>BOLO_MINION_CAP then return false end
    -- Before minis 5, 9, 13...: one visible order, then the old pre-wave barrage.
    -- Neither HP changes nor repeated scheduler requests can duplicate it.
    local nextMini=(boloBossReinforcementSerial or 0)+1
    if boss._bombardmentOrder then return false end
    if nextMini>1 and (nextMini-1)%4==0 and boss._lastBombardmentMini~=nextMini then
        if preWaveProjectileAssaultState or not boss.introDone or not boss.requestBombardmentOrder then return false end
        boss:requestBombardmentOrder(nextMini)
        return false
    end
    local tactic=nextBoloTactic(boss,phase)
    local source=BOLO_REINFORCEMENT_POOLS[phase][tactic]
    if source._ethanAssault then
        local waveNo=(boloBossReinforcementSerial or 0)+1
        for _,rule in ipairs(BOLO_ASSAULT_ETHANS or {}) do
            if waveNo<=rule.upTo then
                local copy={}
                for k,v in pairs(source) do copy[k]=v end
                copy.ethan=math.min(source.ethan or 0,rule.count)
                source=copy
                if packageLog then
                    packageLog(string.format("PKG BOLO szturm Ethanow fala %d: %d biegaczy (pula %d)",
                        waveNo,copy.ethan,BOLO_REINFORCEMENT_POOLS[phase][tactic].ethan or 0))
                end
                break
            end
        end
    end
    local runtime=buildStrictMiniWaveGroups({groups={source}})[1]
    boloBossReinforcementSerial=(boloBossReinforcementSerial or 0)+1
    boloActiveReinforcementId=boloBossReinforcementSerial
    boloActiveReinforcementTotal=#runtime.kinds
    boloActiveReinforcementSpawned=0
    runtime.boloToken='bolo:mini:'..boloActiveReinforcementId
    runtime._expectedBullFences=source.bullFence or 0
    runtime._expectedBulls=source.bullByk or 0
    runtime.boloTactic=tactic
    runtime.boloPhase=phase
    local firstBias=boloActiveReinforcementId%2==0 and 'bottom' or 'top'
    for i,kind in ipairs(runtime.kinds) do
        boloReinforcementQueue[#boloReinforcementQueue+1]={
            kind=kind,slot=i,group=runtime,
            bias=i%2==1 and firstBias or (firstBias=='top' and 'bottom' or 'top'),
            reinforcementId=boloActiveReinforcementId
        }
    end
    boloReinforcementTimer=0
    if signalEnemyWaveIncoming then signalEnemyWaveIncoming() end
    debugLog('BOLO MINI: phase '..phase..' tactic '..tactic..' count '..boloActiveReinforcementTotal)
    return true
end

function getBoloEmergencyAlive()

    if not boloEmergencyActiveId then
        return 0
    end

    local alive = 0

    for _,enemy in ipairs(enemies or {}) do
        if
            enemy
            and not enemy.removed
            and enemy._boloEmergencyId == boloEmergencyActiveId
            and enemy.isAlive
            and enemy:isAlive()
        then
            alive = alive + 1
        end
    end

    return alive
end


function queueBoloEmergencyProtectionWave(phase)
    -- Compatibility hook: no second independent army can bypass the minifala cap.
    return false
end

function updateBoloEmergencyQueue(dt)

    if #boloEmergencyQueue <= 0 then
        return
    end

    boloEmergencyTimer =
        (boloEmergencyTimer or 0)
        - dt

    if boloEmergencyTimer > 0 then
        return
    end

    local entry =
        table.remove(
            boloEmergencyQueue,
            1
        )

    if entry then

        local beforeCount =
            #(enemies or {})

        spawnLevelEnemy(
            entry.kind,
            #boloEmergencyQueue + 1,
            entry.bias
        )

        local afterCount =
            #(enemies or {})

        if afterCount > beforeCount then
            for i=beforeCount+1,afterCount do
                local enemy =
                    enemies[i]

                if enemy then
                    enemy._boloEmergencyId =
                        entry.emergencyId
                        or boloEmergencyActiveId
                end
            end
        end
    end

    -- Awaryjna oslona wychodzi szybko, jak kontratak.
    boloEmergencyTimer = 0.12
end


function updateBoloReinforcementQueue(dt)
    if boloBossDefeated or #(boloReinforcementQueue or {})==0 then return end
    boloReinforcementTimer=(boloReinforcementTimer or 0)-dt
    if boloReinforcementTimer>0 then return end
    local entry=table.remove(boloReinforcementQueue,1)
    local group=entry.group
    local before=#enemies
    spawnLevelEnemy(entry.kind,entry.slot,entry.bias)
    for index=before+1,#enemies do
        local unit=enemies[index]
        unit._boloReinforcementId=entry.reinforcementId
        unit._waveGroupToken=group.boloToken
        unit._boloTacticGroup=group
        local cleanup=group.fenceCleanupGroup
        unit._fenceCleanupGroup=cleanup
        cleanup.members[#cleanup.members+1]={unit=unit,carrier=unit._fenceActive==true or unit.unitType=='zomo_tarcza'}
        if group.pavelCover and EnemyFence and EnemyFence.registerPavelCover then
            EnemyFence.registerPavelCover(unit,group,entry.kind)
        end
        if group.ethanAssault and EnemyFence and EnemyFence.registerEthanAssault then
            EnemyFence.registerEthanAssault(unit,group,entry.kind)
        end
        if unit._bullCoverMode then
            unit._bullCoverGroup=group.boloToken
            if BullTactic and BullTactic.registerCleanV2 then
                BullTactic.registerCleanV2(unit,group._expectedBullFences or 0,group._expectedBulls or 0)
            end
        end
        if group.zomoCorridor and BOSS_ZOMO and BOSS_ZOMO.enabled then
            -- Finał: zamiast korytarza kordon (tarcze) i tyraliera (palkarze).
            group._tyraCount=group._tyraCount or 0
            if entry.kind=='zomo_tarcza' then
                unit._bossKordon=true
            elseif entry.kind=='zomo1' then
                local runners=0
                for _,kind in ipairs(group.kinds or {}) do if kind=='zomo1' then runners=runners+1 end end
                group._tyraCount=group._tyraCount+1
                unit._bossTyraliera=true
                unit._tyraGroup=group.boloToken
                unit._tyraSlot=group._tyraCount
                unit._tyraCountAll=runners
            elseif entry.kind=='zomo_andrzej' then
                unit._bossKordonSupport=true
                unit._kordonSide=(math.random()<0.5) and -1 or 1
            end
        elseif group.zomoCorridor then
            unit._zomoCorridorToken=group.boloToken
            local shields,runners,supports=0,0,0
            for _,kind in ipairs(group.kinds) do
                if kind=='zomo_tarcza' then shields=shields+1
                elseif kind=='zomo1' then runners=runners+1
                elseif kind=='zomo_andrzej' then supports=supports+1 end
            end
            unit._zomoCorridorExpectedShields=shields
            unit._zomoCorridorExpectedRunners=runners
            unit._zomoCorridorExpectedSupports=supports
            local role=entry.kind=='zomo_tarcza' and 'shield' or (entry.kind=='zomo1' and 'runner' or 'support')
            unit._zomoCorridorRole=role
            group._zomoRoleCounts=group._zomoRoleCounts or {}
            group._zomoRoleCounts[role]=(group._zomoRoleCounts[role] or 0)+1
            unit._zomoCorridorSlot=group._zomoRoleCounts[role]
            if role=='shield' then unit._zomoFormationSlot=unit._zomoCorridorSlot;unit._zomoFormationCount=shields
            elseif role=='runner' then unit._zomoCorridorCount=runners;unit._zomoCorridorHold=true end
        end
    end
    boloActiveReinforcementSpawned=(boloActiveReinforcementSpawned or 0)+(#enemies-before)
    if #boloReinforcementQueue==0 then
        group.fenceCleanupGroup.pendingGroups=0
        group.fenceCleanupSpawnComplete=true
    end
    boloReinforcementTimer=.06
end

function countLivingEnemies()

    local count = 0

    for _, enemy in ipairs(enemies) do

        if
            enemy
            and
            enemy:isAlive()
        then

            count = count + 1
        end
    end

    return count
end


local function countLivingBoloMinions()
    local count = 0
    for _,enemy in ipairs(enemies or {}) do
        if enemy and enemy.isAlive and enemy:isAlive() and enemy.unitType ~= "bolo" then
            count = count + 1
        end
    end
    return count
end

-- Brama otwiera sie dopiero, gdy na arenie nie ma ZADNEGO zywego wroga
-- i nie trwa pakiet (ostrzezenie / aktywny). Wczesniej liczono tylko wrogow
-- ostatniej fali, wiec pakiet mogl wbiec w trakcie szturmu bramy i
-- STAGE CLEAR (zaliczal sie bez walki). Bezpiecznik: po 20 s brama i tak sie otwiera.
local gateQuietWait = 0
function isArenaQuietForGateAssault(dt)
    local busy = countLivingEnemies() > 0
    if PackageDirector and (PackageDirector.pending or PackageDirector.active) then busy = true end
    if not busy then gateQuietWait = 0;return true end
    gateQuietWait = gateQuietWait+(dt or 0)
    -- Zablokowany/poza ekranem wrog nie moze na zawsze wstrzymac konca areny.
    if gateQuietWait >= 20 then
        gateQuietWait = 0
        if PackageDirector then PackageDirector.pending = nil end
        return true
    end
    return false
end

function updateTestWaves(dt)
    -- BLOKADA SPAWNU po pokonaniu BOLO, rowniez w rozpoczetym schedulerze.
    if boloBossDefeated and boloBossRef then return end

    -- Developerski test samej armatki: zadnych fal i zadnego Gate Assault.
    -- Nie ustawiamy gateAssaultStarted=true, bo BattleCardHUD
    -- blokuje wtedy wystawianie nowych HERO z reki.
    if developerZomoWaterOnlyTest == true and activeArenaKind == "ZOMO" then
        return
    end

    -- TACTICAL STUN zatrzymuje caly scheduler fal/minifal i bombardowania pre-wave.
    -- Enemy juz obecni (rowniez w trakcie wejscia) sa obslugiwani przez global stun.
    if (tacticalGlobalStunTimer or 0) > 0 then
        return
    end

    updateBoloEmergencyQueue(dt)
    updateBoloReinforcementQueue(dt)

    if updatePreWaveProjectileAssault(dt) then
        return
    end

    if updateEnemyFenceWaveAssault(dt) then
        return
    end

    if levelComplete or gateAssaultStarted then
        return
    end

    ------------------------------------------------
    -- START PIERWSZEJ FALI
    ------------------------------------------------

    if levelWaveIndex == 0 then

        levelWaveWaitTimer =
            levelWaveWaitTimer - dt

        if levelWaveWaitTimer <= 0 then

            startLevelWave(1)
        end

        return
    end


    local wave =
        LEVEL_1_WAVES[
            levelWaveIndex
        ]

    -- Nowe BREAKTHROUGH korzysta z osobnego, prostego schedulera minifal.
    -- Nie przechodzi przez legacy groupBreaks/groupStartConfigs.
    if wave and wave.strictMiniWaves == true and levelWaveSpawning then
        updateStrictMiniWaveScheduler(dt,wave)
        return
    end

    ------------------------------------------------
    -- SPAWN W RAMACH FALI
    ------------------------------------------------

    if levelWaveSpawning then

        ------------------------------------------------
        -- CZEKAJ NA WYBICIE POPRZEDNIEJ GRUPY
        ------------------------------------------------
        if levelWaveGroupWaiting then
            local livingNow

            if levelWaveGroupTrackedToken then
                livingNow = countLivingEnemiesInWaveGroup(levelWaveGroupTrackedToken)
            else
                livingNow = countLivingEnemies()
            end

            local advanceLiving =
                math.max(0, math.floor(tonumber(
                    levelWaveGroupTrackedThreshold ~= nil
                    and levelWaveGroupTrackedThreshold
                    or (levelWaveGroupAdvanceLivingOverride ~= nil and levelWaveGroupAdvanceLivingOverride or wave.groupAdvanceLiving)
                ) or 0))

            -- Bezpiecznik MINI-FALI: 75% jest glownym triggerem, ale jedna
            -- grupa nie moze zablokowac kolejnej przez 8-10 sekund.
            -- Liczymy czas od chwili, gdy cala mini-fala zostala wypuszczona.
            levelWaveGroupWaitElapsed = (levelWaveGroupWaitElapsed or 0) + dt
            local maxWaitReached =
                levelWaveGroupMaxWait ~= nil
                and levelWaveGroupWaitElapsed >= levelWaveGroupMaxWait

            if livingNow <= advanceLiving then
                levelWaveGroupClearTimer =
                    (levelWaveGroupClearTimer or 0) - dt

                if levelWaveGroupClearTimer <= 0 then
                    levelWaveGroupWaiting = false
                    levelWaveSpawnTimer = 0
                    levelWaveGroupAdvanceLivingOverride = nil
                    levelWaveGroupClearDelayOverride = nil
                    levelWaveGroupTrackedToken = nil
                    levelWaveGroupTrackedThreshold = nil
                    levelWaveGroupWaitElapsed = 0
                    levelWaveGroupMaxWait = nil
                end
            elseif maxWaitReached then
                -- Timeout nie konczy pelnej fali; tylko wpuszcza kolejna MINI-FALE.
                -- Niedobitki poprzedniej grupy dalej normalnie walcza.
                levelWaveGroupWaiting = false
                levelWaveSpawnTimer = 0
                levelWaveGroupAdvanceLivingOverride = nil
                levelWaveGroupClearDelayOverride = nil
                levelWaveGroupTrackedToken = nil
                levelWaveGroupTrackedThreshold = nil
                levelWaveGroupWaitElapsed = 0
                levelWaveGroupMaxWait = nil
            else
                -- Odliczanie przerwy zaczyna sie dopiero po zejsciu do progu grupy.
                levelWaveGroupClearTimer =
                    levelWaveGroupClearDelayOverride or wave.groupClearDelay or 0.75
            end

            return
        end

        levelWaveSpawnTimer =
            levelWaveSpawnTimer - dt

        if
            levelWaveSpawnTimer <= 0
            and #levelWaveSpawnQueue > 0
        then

            local spawnedThisTick = 0
            local ethanRowSize = 1

            -- Eventy przypisane do startu konkretnej grupy.
            -- BurningBin jest uruchamiany dopiero po rozpoczeciu aktywnej fali,
            -- dzieki czemu Sasha moze go odbic w ENEMY.
            local nextSpawnNumber = (levelWaveSpawnedCount or 0) + 1
            local startCfg = wave.groupStartConfigs and wave.groupStartConfigs[nextSpawnNumber] or nil
            if startCfg and not levelWaveTriggeredGroupStarts[nextSpawnNumber] then
                levelWaveTriggeredGroupStarts[nextSpawnNumber] = true
                levelWaveCurrentGroupToken =
                    tostring(levelWaveIndex or 0)
                    .. ":" ..
                    tostring(nextSpawnNumber)
                levelWaveCurrentGroupSpawnIndex = 0
                if (startCfg.sourceGroup or 0) > 0 then
                    levelWaveCurrentSourceGroup = startCfg.sourceGroup
                end

                if (startCfg.burningBins or 0) > 0 then
                    if startCfg.burningBinsRandom == true then
                        queueBurningBinsRandom(
                            startCfg.burningBins,
                            startCfg.burningBinsMinDelay or 0.45,
                            startCfg.burningBinsMaxDelay or 1.25,
                            "enemy"
                        )
                    else
                        queueBurningBins(startCfg.burningBins, 0.45, "enemy")
                    end
                end
            end

            -- Kazda mini-fala startuje przy tej samej bramie.
            -- Lokalny indeks rozciaga tylko aktualna grupe bardzo delikatnie
            -- (ok. 0.6% szerokosci planszy na kolejna jednostke), zamiast
            -- odsuwac spawn na podstawie calej pozostalej kolejki fali.
            local function compactCurrentMiniWaveSpawn(beforeEnemyCount)
                levelWaveCurrentGroupSpawnIndex =
                    (levelWaveCurrentGroupSpawnIndex or 0) + 1

                local localIndex = levelWaveCurrentGroupSpawnIndex
                local spawnX =
                    GAME_W
                    + GAME_W
                    * (
                        0.07
                        + (localIndex - 1) * 0.006
                    )

                for enemyIndex = beforeEnemyCount + 1, #enemies do
                    local enemy = enemies[enemyIndex]
                    if enemy then
                        enemy.x = spawnX
                    end
                end

                return localIndex
            end

            ------------------------------------------------
            -- Grupa z _burst=true wychodzi praktycznie naraz.
            ------------------------------------------------
            if startCfg and startCfg.burst == true then
                local groupSize = math.max(0, (startCfg.endIndex or nextSpawnNumber) - nextSpawnNumber + 1)
                for _ = 1, groupSize do
                    if #levelWaveSpawnQueue <= 0 then break end
                    local kind = table.remove(levelWaveSpawnQueue,1)
                    local spawnIndex = (levelWaveCurrentGroupSpawnIndex or 0) + 1
                    local bias = (spawnedThisTick % 2 == 0) and "top" or "bottom"
                    local beforeEnemyCount = #enemies
                    spawnLevelEnemy(kind,spawnIndex,bias)
                    compactCurrentMiniWaveSpawn(beforeEnemyCount)
                    for enemyIndex = beforeEnemyCount + 1, #enemies do
                        if enemies[enemyIndex] then
                            enemies[enemyIndex]._waveGroupToken = levelWaveCurrentGroupToken
                        end
                    end
                    spawnedThisTick = spawnedThisTick + 1
                end

            ------------------------------------------------
            -- WAVE 9/10:
            -- dwie podfale wychodza NARAZ.
            -- Pierwszy ENEMY dostaje TOP, drugi BOTTOM.
            ------------------------------------------------
            elseif wave.burstAll == true then

                while #levelWaveSpawnQueue > 0 do
                    local kind = table.remove(levelWaveSpawnQueue,1)
                    local spawnIndex = (levelWaveCurrentGroupSpawnIndex or 0) + 1
                    local bias = (spawnedThisTick % 2 == 0) and "top" or "bottom"
                    local beforeEnemyCount = #enemies
                    spawnLevelEnemy(kind,spawnIndex,bias)
                    compactCurrentMiniWaveSpawn(beforeEnemyCount)
                    for enemyIndex = beforeEnemyCount + 1, #enemies do
                        if enemies[enemyIndex] then
                            enemies[enemyIndex]._waveGroupToken = levelWaveCurrentGroupToken
                        end
                    end
                    spawnedThisTick = spawnedThisTick + 1
                end

            elseif wave.dualLaneEntry == true then

                local laneOrder = {
                    "top",
                    "bottom"
                }

                for laneIndex = 1, 2 do

                    if #levelWaveSpawnQueue > 0 then

                        local kind =
                            table.remove(
                                levelWaveSpawnQueue,
                                1
                            )

                        local spawnIndex =
                            (levelWaveCurrentGroupSpawnIndex or 0) + 1

                        local beforeEnemyCount = #enemies
                        spawnLevelEnemy(
                            kind,
                            spawnIndex,
                            laneOrder[laneIndex]
                        )
                        compactCurrentMiniWaveSpawn(beforeEnemyCount)
                        for enemyIndex = beforeEnemyCount + 1, #enemies do
                            if enemies[enemyIndex] then
                                enemies[enemyIndex]._waveGroupToken = levelWaveCurrentGroupToken
                            end
                        end

                        spawnedThisTick =
                            spawnedThisTick + 1
                    end
                end

            else
                if levelWaveSpawnQueue[1] == "ethan" then
                    local remaining = #levelWaveSpawnQueue
                    for _,breakAfter in ipairs(wave.groupBreaks or {}) do
                        if breakAfter >= nextSpawnNumber then
                            remaining = math.min(remaining,breakAfter - nextSpawnNumber + 1)
                        end
                    end
                    ethanRowSize = ethanEntryRowSize(levelWaveSpawnQueue,remaining)
                end

                local spacing = ethanRowSize > 1 and math.random(28,34) or 0
                local startIndex = levelWaveCurrentGroupSpawnIndex or 0
                local rowX = GAME_W * (1.07 + startIndex * 0.006)
                for slot = 1,ethanRowSize do
                    local kind = table.remove(levelWaveSpawnQueue,1)
                    local beforeEnemyCount = #enemies
                    spawnLevelEnemy(kind,startIndex + slot,wave.entryBias)
                    compactCurrentMiniWaveSpawn(beforeEnemyCount)
                    for enemyIndex = beforeEnemyCount + 1, #enemies do
                        local enemy = enemies[enemyIndex]
                        if enemy then
                            enemy._waveGroupToken = levelWaveCurrentGroupToken
                            if ethanRowSize > 1 then
                                positionEthanEntryRowMember(enemy,slot,ethanRowSize,spacing,rowX)
                            end
                        end
                    end
                end
                spawnedThisTick = ethanRowSize
            end


            levelWaveSpawnedCount =
                (levelWaveSpawnedCount or 0)
                +
                spawnedThisTick


            local groupBreakReached = false
            local groupBreakConfig = nil

            for _, breakAfter in ipairs(wave.groupBreaks or {}) do

                if
                    levelWaveSpawnedCount >= breakAfter
                    and
                    (
                        levelWaveSpawnedCount
                        -
                        spawnedThisTick
                    )
<
                    breakAfter
                then
                    groupBreakReached = true
                    groupBreakConfig = wave.groupBreakConfigs and wave.groupBreakConfigs[breakAfter] or nil
                    break
                end
            end

            local waitForClear = wave.groupWaitForClear == true
            if groupBreakConfig and groupBreakConfig.waitForClear ~= nil then
                waitForClear = groupBreakConfig.waitForClear == true
            end

            if
                groupBreakReached
                and waitForClear
                and #levelWaveSpawnQueue > 0
            then
                levelWaveGroupWaiting = true
                levelWaveGroupAdvanceLivingOverride = groupBreakConfig and groupBreakConfig.advanceLiving or nil
                levelWaveGroupClearDelayOverride = groupBreakConfig and groupBreakConfig.clearDelay or nil
                levelWaveGroupTrackedToken = nil
                levelWaveGroupTrackedThreshold = nil
                levelWaveGroupWaitElapsed = 0
                levelWaveGroupMaxWait = nil

                local clearRatio = groupBreakConfig and tonumber(groupBreakConfig.clearRatio) or nil
                if clearRatio then
                    clearRatio = math.max(0, math.min(1, clearRatio))
                    local groupStart = math.floor(tonumber(groupBreakConfig.groupStart) or 0)
                    local groupSize = math.max(0, math.floor(tonumber(groupBreakConfig.groupSize) or 0))
                    if groupStart > 0 and groupSize > 0 then
                        levelWaveGroupTrackedToken =
                            tostring(levelWaveIndex or 0)
                            .. ":" ..
                            tostring(groupStart)
                        levelWaveGroupTrackedThreshold =
                            math.max(0, math.floor(groupSize * (1 - clearRatio) + 0.0001))

                        -- Dla minifal 75% CLEAR nie ma automatycznego timeoutu.
                        -- Kolejna grupa rusza po rzeczywistym przerzedzeniu tej konkretnej grupy.
                        -- Timeout moze byc uzyty tylko jawnie przez _maxWait w danych.
                        levelWaveGroupMaxWait =
                            tonumber(groupBreakConfig.maxWait)
                    end
                end

                levelWaveGroupClearTimer =
                    levelWaveGroupClearDelayOverride or wave.groupClearDelay or 0.75

                levelWaveSpawnTimer = 0

            else
                local breakDelay = groupBreakConfig and tonumber(groupBreakConfig.delay) or nil
                levelWaveSpawnTimer =
                    groupBreakReached
                    and
                    (breakDelay or wave.groupDelay or wave.spawnInterval)
                    or
                    wave.spawnInterval
                if not groupBreakReached and ethanRowSize > 1 and levelWaveSpawnQueue[1] == "ethan" then
                    levelWaveSpawnTimer = nextEthanEntryDelay(levelWaveSpawnTimer)
                end
            end
        end

        if
            #levelWaveSpawnQueue == 0
            and not levelWaveGroupWaiting
        then
            levelWaveSpawning = false
            levelWaveWaitTimer =
                wave.nextDelay
        end

        return
    end


    ------------------------------------------------
    -- KONIEC FALI / LEKKIE NAKŁADANIE
    ------------------------------------------------

    local living

    if wave.requireOwnWaveClear == true then
        -- Dla nowych 10-minifalowych fal koniec pelnej fali zalezy tylko
        -- od ENEMY, ktorzy faktycznie wyszli w TEJ fali.
        -- Stary/stuck/off-screen obiekt z poprzedniej fali nie moze blokowac progresji.
        living = countLivingEnemiesInFullWave(levelWaveIndex)
    else
        living = countLivingEnemies()
    end

    ------------------------------------------------
    -- BOSS ENCOUNTER
    ------------------------------------------------
    if wave.bossEncounter == true then

        -- Prelude wybity -> chwila ciszy -> wejscie Bolo.
        if not boloBossSpawned then

            if living <= 0 then
                levelWaveWaitTimer = levelWaveWaitTimer - dt

                if levelWaveWaitTimer <= 0 then
                    spawnTestBolo()
                    levelWaveWaitTimer = 999
                end
            end

            return
        end

        -- Unified shuffled reinforcement pool; every request respects the
        -- 85% own-group threshold, completed spawn and global cap.
        if not boloBossDefeated and boloBossRef and boloBossRef.isAlive and boloBossRef:isAlive() then
            local introDone = boloBossRef.introDone ~= false
            if introDone and #boloReinforcementQueue == 0 and countLivingBoloMinions() <= 0 then
                queueBoloReinforcementWave(boloBossRef.bossPhase or 1,true)
            end
            return
        end

        -- Legacy cleanup fallback; onBoloDefeated already ends the final arena.
        if boloBossDefeated then

            local reinforcementBusy =
                #boloReinforcementQueue > 0

            if living <= 0 and not reinforcementBusy then
                gateAssaultStarted = true

                if gate and gate.setVulnerable then
                    gate:setVulnerable(true)
                end
            end
        end

        return
    end


    local canAdvance =
        living <=
        (
            wave.overlapLiving
            or
            0
        )

    if canAdvance then

        levelWaveWaitTimer =
            levelWaveWaitTimer - dt

        if levelWaveWaitTimer <= 0 then

            local nextIndex =
                levelWaveIndex + 1

            -- WOLNA ARENA: po ostatniej fali rundy dokladamy kolejna runde.
            if FreeFight and FreeFight.active and nextIndex > #LEVEL_1_WAVES then
                FreeFight:onRoundComplete()
                FreeFight:appendRound()
                -- Bez dodatkowej przerwy: kolejna fala wchodzi od razu.
            end

            if nextIndex <= #LEVEL_1_WAVES then

                startLevelWave(
                    nextIndex
                )

            elseif living == 0 and isArenaQuietForGateAssault(dt) then

                -- Po ostatniej fali ZOMO woz pozostaje celem, ale
                -- nie blokujemy reki HERO przez gateAssaultStarted.
                if activeArenaKind ~= "ZOMO" then
                    gateAssaultStarted = true
                end

                if gate and gate.setVulnerable then
                    gate:setVulnerable(true)
                end
            end
        end
    end
end



------------------------------------------------
-- RUN MENU / PODGLAD DECKU
------------------------------------------------

local function countList(list)
    local out={}
    for _,id in ipairs(list or {}) do out[id]=(out[id] or 0)+1 end
    return out
end

function getCurrentRunTierForPreview()
    if gameState=="battle" then
        return math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
    end
    if worldMapScreen and worldMapScreen.nodeById then
        local node=worldMapScreen.nodeById[worldMapScreen.currentNodeId or ""]
        local col=node and tonumber(node.column) or 1
        return math.max(1,math.min(3,math.ceil(col/4)))
    end
    return 1
end

function buildRunDeckPreviewData()
    local run=saveManager and saveManager:getRun() or nil
    if FreeFight and FreeFight.active then run=nil end
    local heroDeck=(run and run.heroDeck) or selectedBattleHeroDeck or {}
    local tactical=(run and run.tacticalCards) or selectedBattleTacticCards or {}
    local bonus=(run and run.runBonusCards) or {}
    local usedTactical=(run and run.usedTacticalCards) or {}

    local heroCounts=countList(heroDeck)
    local tacticalCounts=countList(tactical)
    local bonusCounts=countList(bonus)
    local counts={}
    local disabledIds={}
    for id,n in pairs(heroCounts) do counts[id]=n end

    -- Log kart jest zrodlem prawdy dla stanu LIVE.
    -- BUILD zuzywa sie na caly run; FREE/GOLD zuzywaja kopie tylko na biezacej arenie.
    local buildUsed={}
    local arenaUsed={}
    local cardLog=run and run.cardLog or nil
    local currentArenaIndex=cardLog and tonumber(cardLog.arenaIndex) or 0
    if cardLog and cardLog.entries then
        for _,entry in ipairs(cardLog.entries) do
            local id=entry and entry.cardId
            local cat=entry and entry.category
            if id and cat=="BUILD" then
                buildUsed[id]=(buildUsed[id] or 0)+1
            elseif
                id
                and (cat=="FREE" or cat=="GOLD")
                and gameState=="battle"
                and tonumber(entry.arena)==currentArenaIndex
            then
                arenaUsed[id]=(arenaUsed[id] or 0)+1
            end
        end
    end

    local heroIds={}
    local seen={}
    for _,id in ipairs(heroDeck) do
        if not seen[id] then seen[id]=true; heroIds[#heroIds+1]=id end
    end

    local buildIds={}
    local buildSeen={}
    local raw=(BlueCardTestData and BlueCardTestData.getBuildClassWeights and BlueCardTestData.getBuildClassWeights(heroDeck).raw) or {}
    local function addBuild(id)
        if buildSeen[id] then return end
        local def=BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[id] or nil
        local cls=def and string.lower(def.buildClass or "") or ""
        if def and def.cardFamily=="BUILD" and (tonumber(raw[cls]) or 0)>0 then
            buildSeen[id]=true
            buildIds[#buildIds+1]=id
            local remaining=(buildUsed[id] or 0)>0 and 0 or 1
            counts[id]=remaining
            if remaining<=0 then disabledIds[id]=true end
        end
    end
    if BlueCardTestData then
        for _,id in ipairs(BlueCardTestData.buildGalleryIds or {}) do addBuild(id) end
        if #buildIds==0 then
            for _,list in ipairs({BlueCardTestData.tier1Ids or {},BlueCardTestData.tier2Ids or {},BlueCardTestData.tier3Ids or {}}) do
                for _,id in ipairs(list) do addBuild(id) end
            end
        end
    end

    local tacticalIds={}
    for _,id in ipairs(tactical) do
        if not usedTactical[id] then
            tacticalIds[#tacticalIds+1]=id
            counts[id]=tacticalCounts[id] or 1
        end
    end

    local freeIds={}
    local freeSeen={}

    -- LIVE bonusy TACTICAL wpiete do puli losowanej razem z HERO.
    -- Liczymy kopie w draw pile oraz juz dobrane na reke.
    local function getLiveHeroBonusCopies(id)
        if
            battleDeckManager
            and battleDeckManager.getHeroBonusCardCount
        then
            return battleDeckManager:getHeroBonusCardCount(id)
        end
        return 0
    end

    local function addFree(id)
        if not id or freeSeen[id] then return end
        local def=BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[id] or nil
        if not def or def.cardFamily=="BUILD" then return end

        local base=(achievementManager and achievementManager:isCardUnlocked(id)) and 1 or 0
        local liveTacticalBonus=getLiveHeroBonusCopies(id)
        local total=base+(bonusCounts[id] or 0)+liveTacticalBonus
        if total<=0 then return end

        freeSeen[id]=true
        freeIds[#freeIds+1]=id
        local remaining=math.max(0,total-(arenaUsed[id] or 0))
        counts[id]=remaining
        if remaining<=0 then disabledIds[id]=true end
    end

    if BlueCardTestData then
        for _,id in ipairs(BlueCardTestData.freeGalleryIds or {}) do addFree(id) end
    end
    -- Bonus z TREASURE/ELITE moze byc permanentnie zablokowany,
    -- ale nadal musi pojawic sie w podgladzie tego runu.
    for _,id in ipairs(bonus) do addFree(id) end

    return {
        currentTier=getCurrentRunTierForPreview(),
        counts=counts,
        disabledIds=disabledIds,
        heroIds=heroIds,
        buildIds=buildIds,
        tacticalIds=tacticalIds,
        freeIds=freeIds
    }
end

function getCurrentArenaBuildSummaryIds()
    local run=saveManager and saveManager:getRun() or nil
    local log=run and run.cardLog or nil
    local result={}
    if not log or not log.entries then return result end

    local arenaIndex=tonumber(log.arenaIndex) or 0
    for _,entry in ipairs(log.entries) do
        if
            entry
            and entry.category=="BUILD"
            and tonumber(entry.arena)==arenaIndex
            and entry.cardId
        then
            result[#result+1]=entry.cardId
        end
    end
    return result
end

function ensureRunPauseMenu()
    if runPauseMenu then return runPauseMenu end
    runPauseMenu=RunPauseMenu(
        function() runPauseMenu:close() end,
        function()
            runDeckScreen=RunDeckScreen(function() runDeckScreen=nil end,buildRunDeckPreviewData())
        end,
        function()
            runDeckScreen=nil
            runPauseMenu:close()
            -- WOLNA ARENA: wyjscie konczy walke z zapisem wyniku, run zostaje.
            if FreeFight and FreeFight.active then
                FreeFight:finish("quit")
                return
            end
            -- Z MAPY: run zostaje zapisany (KONTYNUUJ), jak strzalka wstecz.
            if gameState == "world_map_test" and worldMapScreen and saveManager and saveManager:hasActiveRun() then
                if worldMapScreen.exportRunState then
                    saveCurrentRunFromMap(worldMapScreen:exportRunState())
                end
                if stopIzzyVoice then stopIzzyVoice() end
                openMainMenu()
                return
            end
            if PlaytestStats and saveManager and saveManager:hasActiveRun() then PlaytestStats:add("runsQuit") end
            resetBattleRunForTeamSelect()
            resetRunDevelopment()
            if saveManager then saveManager:clearRun() end
            openMainMenu()
        end
    )
    return runPauseMenu
end

-- ROZWOJ EKIPY (menu pauzy): ekran jak po zaliczeniu areny.
-- W walce pokazuje tez BUILD zagrane na tej arenie (jako nowe).
function buildTeamDevelopmentScreen(onClose)
    if not StageClearScreen then return nil end
    local ids = (gameState == "battle") and getCurrentArenaBuildSummaryIds() or {}
    local ff = FreeFight and FreeFight.active
    if ff then
        ids = {}
        local b = achievementManager and achievementManager.battleState
        for id in pairs(b and b.pendingBuildCards or {}) do ids[#ids+1] = id end
    end
    local screen = StageClearScreen(heroes,izzy,onClose,ids,{teamDevelopment=true,freeFight=ff})
    if screen.beginPostParade then screen:beginPostParade() end
    return screen
end

function openRunPauseMenu()
    local ff = FreeFight and FreeFight.active and gameState == "battle"
    if not ff and (not saveManager or not saveManager:hasActiveRun()) then return false end
    ensureRunPauseMenu():open()
    return true
end

function isRunOverlayActive()
    return runDeckScreen~=nil or (runPauseMenu and runPauseMenu:isActive())
end

------------------------------------------------
-- WORLD MAP -> BATTLE TEST FLOW
------------------------------------------------
activeMapBattleNodeId = nil
activeMapBattleNodeType = nil
activeMapBattleTier = 1
activeNormalFightScenarioFamily = nil
lastNormalFightScenarioFamily = nil



local function copySimpleList(list)
    local out = {}
    for i,v in ipairs(list or {}) do out[i] = v end
    return out
end


------------------------------------------------
-- WORLD MAP -> TEAM MANAGER PRZED ARENA
--
-- Pierwsza arena w runie korzysta z teamu startowego.
-- Od drugiej areny kazdy FIGHT / ELITE / BOSS najpierw
-- otwiera aktualny TEAM MANAGER z limitem 6 wymian.
-- TEAM node na mapie nadal korzysta z TeamManagerScreen
-- bez opcji, czyli ma pelna wymiane calego decku.
------------------------------------------------

pendingWorldMapBattleNode = nil

function openPreBattleTeamManager(node)
    if
        not node
        or
        (
            node.type ~= "fight"
            and node.type ~= "elite"
            and node.type ~= "boss"
        )
    then
        return false
    end

    if not TeamManagerScreen then
        return startWorldMapBattle(node)
    end

    pendingWorldMapBattleNode = node

    local function actuallyOpenManager()

        if not worldMapScreen then
            pendingWorldMapBattleNode = nil
            return startWorldMapBattle(node)
        end

        local currentDeck =
            copySimpleList(
                selectedBattleHeroDeck
                or {}
            )

        worldMapScreen.teamManagerScreen =
            TeamManagerScreen(
                currentDeck,

                function(newDeck,uniqueHeroes,changesUsed)

                    selectedBattleHeroDeck =
                        copySimpleList(
                            newDeck
                            or currentDeck
                        )

                    selectedBattleHeroes =
                        uniqueHeroes
                        or getUniqueHeroIds(
                            selectedBattleHeroDeck
                        )

                    ------------------------------------------------
                    -- TACTICAL zostaja bez zmian.
                    ------------------------------------------------

                    -- Zapisz nowy sklad jeszcze przed startem walki,
                    -- zeby CONTINUE po wyjsciu zachowal aktualny team.
                    local mapState =
                        worldMapScreen
                        and worldMapScreen.exportRunState
                        and worldMapScreen:exportRunState()
                        or nil

                    if mapState then
                        saveCurrentRunFromMap(mapState)
                    end

                    local target =
                        pendingWorldMapBattleNode
                        or node

                    pendingWorldMapBattleNode = nil

                    ------------------------------------------------
                    -- TEAM MANAGER -> czarne piksele -> ARENA.
                    -- Dalej startWorldMapBattle odpala normalny
                    -- cytat / countdown / setup areny z istniejacego flow.
                    ------------------------------------------------
                    startScreenPixelTransition(
                        function()

                            if worldMapScreen then
                                worldMapScreen.teamManagerScreen = nil
                            end

                            startWorldMapBattle(
                                target
                            )
                        end,
                        {
                            coverDuration = 0.62,
                            holdDuration = 0.48,
                            revealDuration = 0.68
                        }
                    )
                end,

                function()
                    ------------------------------------------------
                    -- W tym flow nie trzeba nic zmieniac:
                    -- anulowanie wraca na mape i nie startuje areny.
                    ------------------------------------------------
                    pendingWorldMapBattleNode = nil

                    if worldMapScreen then
                        worldMapScreen.teamManagerScreen = nil
                    end
                end,

                {
                    maxChanges = 6,
                    fullExchange = false
                }
            )
    end

    ------------------------------------------------
    -- MAPA -> czarne piksele -> TEAM MANAGER.
    ------------------------------------------------
    if isScreenPixelTransitionActive() then
        actuallyOpenManager()
    else
        startScreenPixelTransition(
            actuallyOpenManager,
            {
                coverDuration = 0.62,
                holdDuration = 0.42,
                revealDuration = 0.68
            }
        )
    end

    return true
end


function prepareWorldMapBattle(node)
    if
        not node
        or
        (
            node.type ~= "fight"
            and node.type ~= "elite"
            and node.type ~= "boss"
        )
    then
        return false
    end

    ------------------------------------------------
    -- PIERWSZA ARENA:
    -- bez managera, team wybrany na poczatku runu.
    ------------------------------------------------
    local column =
        tonumber(node.column)
        or 1

    -- Po kolumnie 13 gracz ma juz pelny TEAM MANAGER.
    -- Przed finalowym BOSSEM nie pokazujemy kolejnego mini-managera.
    if node.type == "boss" and node.id == "boss" then
        if isScreenPixelTransitionActive() then
            return startWorldMapBattle(node)
        end
        startScreenPixelTransition(function()
            startWorldMapBattle(node)
        end, {
            coverDuration = 0.62,
            holdDuration = 0.48,
            revealDuration = 0.68
        })
        return true
    end

    if column <= 1 then

        if isScreenPixelTransitionActive() then
            return startWorldMapBattle(node)
        end

        startScreenPixelTransition(
            function()
                startWorldMapBattle(node)
            end,
            {
                coverDuration = 0.62,
                holdDuration = 0.48,
                revealDuration = 0.68
            }
        )

        return true
    end

    ------------------------------------------------
    -- DRUGA I KOLEJNE ARENY:
    -- max 6 realnych wymian przed kazda walka.
    ------------------------------------------------
    return openPreBattleTeamManager(node)
end


local function getMapScenarioNumber(column)
    local c = math.max(1, math.floor(tonumber(column) or 1))
    local withinTier = ((c - 1) % 4) + 1
    return (withinTier >= 3) and 2 or 1
end

local function printArenaScenarioInfo(node, family)
    local column = math.max(1, math.floor(tonumber(node and node.column) or 1))
    local tier = math.max(1, math.min(3, math.ceil(column / 4)))
    local scenario = getMapScenarioNumber(column)
    local familyName = tostring(family or (node and node.scenarioFamily) or (node and node.type) or 'UNKNOWN')
    local waveCount = (type(LEVEL_1_WAVES) == 'table') and #LEVEL_1_WAVES or 0

    debugLog('ARENA START: T' .. tostring(tier)
        .. ' | ' .. familyName
        .. ' | S' .. tostring(scenario)
        .. ' | COL ' .. tostring(column)
        .. ' | WAVES ' .. tostring(waveCount))
end

function startWorldMapBattle(node)
    if
        not node
        or (node.type ~= "fight" and node.type ~= "elite" and node.type ~= "boss")
    then
        return false
    end

    local heroDeck = copySimpleList(selectedBattleHeroDeck)
    local tacticDeck = copySimpleList(selectedBattleTacticCards)
    if #tacticDeck == 0 then
        tacticDeck = copySimpleList(selectedBattleBlueDeck)
    end

    -- Czysta arena, ale bez kasowania wyboru gracza i bez konczenia RUN-u.
    local requestedArenaKind =
        (node.arenaKind == "ZOMO" or node.scenarioFamily == "ZOMO_TEST")
        and "ZOMO" or "STANDARD"
    resetBattleRunForTeamSelect(requestedArenaKind)

    selectedBattleHeroDeck = heroDeck
    selectedBattleHeroes = getUniqueHeroIds(heroDeck)
    selectedBattleTacticCards = tacticDeck
    selectedBattleBlueDeck = tacticDeck

    activeMapBattleColumn = math.max(1, math.min(12, math.floor(tonumber(node.column) or 1)))
    activeMapBattleNodeId = node.id
    activeMapBattleNodeType = node.zomoIntercept and "zomo_intercept"
        or (node.worldMapZomo and "zomo" or node.type)
    activeMapBattleTier = math.max(1,math.min(3,math.ceil((tonumber(node.column) or 1)/4)))

    if saveManager and saveManager.beginCardLogArena then
        saveManager:beginCardLogArena(node.type,activeMapBattleTier)
    end

    if requestedArenaKind == "ZOMO" then
        -- Osobny rodzaj areny ma pierwszenstwo nad FIGHT/ELITE/BOSS.
        activeNormalFightScenarioFamily = "ZOMO_TEST"
        DEV_ZOMO_TEST_WAVES = buildDeveloperZomoWaterTestWaves()
        LEVEL_1_WAVES = DEV_ZOMO_TEST_WAVES
    elseif node.type == "boss" then
        -- World Map BOSS = ta sama jednoetapowa arena, ktora przetestowalismy
        -- w menu TWORCA, ale z aktualnym deckiem i rozwojem prawdziwego runu.
        -- NIE ustawiamy developerBossTestActive i NIE wywolujemy MAX BUILD.
        developerBossTestActive = false
        LEVEL_1_WAVES = DEV_BOLO_TEST_WAVES
    elseif node.type == "elite" then
        -- ELITE: F1-F4 = dynamiczny MIX tego samego tieru/scenariusza, F5-F6 = stale fale ELITE.
        local eliteWaves, elitePlan = nil, nil
        if buildEliteScenario then
            eliteWaves, elitePlan = buildEliteScenario(activeMapBattleTier, node.column)
        end
        LEVEL_1_WAVES = eliteWaves or TEST_ELITE_WAVES
        debugLog("ELITE SCENARIO: T" .. tostring(activeMapBattleTier))
        if elitePlan then
            debugLog("ELITE MIX PLAN: F1=" .. tostring(elitePlan[1])
                .. " F2=" .. tostring(elitePlan[2])
                .. " F3=" .. tostring(elitePlan[3])
                .. " F4=" .. tostring(elitePlan[4])
                .. " F5=ELITE_FIXED F6=ELITE_FIXED")
        end
    else
        -- Zwykly FIGHT: rodzina jest wylosowana juz podczas generowania
        -- WORLD MAP. Ikona na mapie odpowiada wiec realnej planszy.
        local family = node.scenarioFamily

        if not family then
            local families = getNormalFightScenarioFamilies and getNormalFightScenarioFamilies() or {"MIX"}
            local choices = {}
            for _,candidate in ipairs(families) do
                if candidate ~= lastNormalFightScenarioFamily or #families <= 1 then
                    table.insert(choices,candidate)
                end
            end
            if #choices <= 0 then choices = families end
            family = choices[math.random(1,#choices)]
        end

        lastNormalFightScenarioFamily = family
        activeNormalFightScenarioFamily = family
        activeNormalFightMixPlan = nil

        if family == "MIX" and buildMixedNormalFightScenario then
            local mixedWaves, mixPlan = buildMixedNormalFightScenario(activeMapBattleTier, node.column)
            LEVEL_1_WAVES = mixedWaves or TEST_FIGHT_WAVES
            activeNormalFightMixPlan = mixPlan
            if mixPlan then
                debugLog("MIX PLAN: F1=" .. tostring(mixPlan[1])
                    .. " F2=" .. tostring(mixPlan[2])
                    .. " F3=" .. tostring(mixPlan[3])
                    .. " F4=" .. tostring(mixPlan[4]))
            end
        else
            LEVEL_1_WAVES = getNormalFightScenario and getNormalFightScenario(activeMapBattleTier,family,node.column) or TEST_FIGHT_WAVES
        end

        -- BREAKTHROUGH: pierwsza mini-fala ma wejsc szybko po starcie areny.
        -- Sam dobieg od bramy i tak daje graczowi chwile na pierwsza karte.
        if family == "BREAK_T" then
            levelWaveWaitTimer = 0.50
        end

        debugLog("NORMAL FIGHT SCENARIO: T" .. tostring(activeMapBattleTier) .. " " .. tostring(family))
    end

    -- Czytelna diagnostyka kazdej planszy: Tier + rodzina + scenariusz + kolumna + liczba fal.
    -- Przyklad: ARENA START: T2 | BULL_COVER | S1 | COL 5 | WAVES 4
    printArenaScenarioInfo(node, activeNormalFightScenarioFamily or node.scenarioFamily or node.type)

    -- Bezpiecznik: arena walki nie moze wystartowac bez prawidlowej tabeli fal.
    -- Zamiast przypadkowego STAGE CLEAR dostaniemy jednoznaczny komunikat w konsoli.
    if type(LEVEL_1_WAVES) ~= "table" or #LEVEL_1_WAVES <= 0 then
        print("ARENA ERROR: brak fal dla T" .. tostring(activeMapBattleTier)
            .. " | " .. tostring(activeNormalFightScenarioFamily or node.scenarioFamily or node.type)
            .. " | S" .. tostring(getMapScenarioNumber(node.column))
            .. " | COL " .. tostring(node.column))
        return false
    end

    LEVEL_1_WAVES = adjustArenaWavePacing(LEVEL_1_WAVES)

    setupBattleHeroButtons()

    gameState = "battle"

    return true
end

local function saveCompletedArenaCheckpoint()
    if not worldMapScreen or not saveManager or not saveManager:hasActiveRun() then return false end
    local previousMapState=worldMapScreen:exportRunState()
    local completed
    if activeMapBattleNodeType=="zomo_intercept" and worldMapScreen.completeZomoIntercept then
        completed=worldMapScreen:completeZomoIntercept(true)
    else
        completed=worldMapScreen:completeBattleNode(activeMapBattleNodeId,true)
    end
    if not completed then return false end

    local buildState=achievementManager and achievementManager.buildCheckpointState
        and achievementManager:buildCheckpointState()
    if not saveCurrentRunFromMap(worldMapScreen:exportRunState(),buildState) then
        worldMapScreen:applyRunState(previousMapState)
        return false
    end
    if buildState then achievementManager:confirmBuildCheckpoint(buildState) end
    return true
end

function finishWorldMapBattleAndReturn()
    if not activeMapBattleNodeId then
        return false
    end
    if PlaytestStats and activeMapBattleNodeType ~= "boss" then PlaytestStats:add("arenasWon") end

    local finishedNodeType = activeMapBattleNodeType
    local hadArenaGoldReward = arenaGoldRewardGranted == true
    -- Bezpiecznik przed mapa/save: po zwyciestwie nie moze
    -- pozostac zaden bonus GOLD / BLUE "TA ARENA".
    resetArenaCardUpgrades()

    local heroDeck = copySimpleList(selectedBattleHeroDeck)
    local tacticDeck = copySimpleList(selectedBattleTacticCards)
    if #tacticDeck == 0 then
        tacticDeck = copySimpleList(selectedBattleBlueDeck)
    end

    activeMapBattleNodeId = nil
    activeMapBattleNodeType = nil
    activeMapBattleTier = 1

    resetBattleRunForTeamSelect()
    selectedBattleHeroDeck = heroDeck
    selectedBattleHeroes = getUniqueHeroIds(heroDeck)
    selectedBattleTacticCards = tacticDeck
    selectedBattleBlueDeck = tacticDeck

    if finishedNodeType == "boss" then
        if saveManager then saveManager:clearRun() end
        resetRunDevelopment()
        openMainMenu()
        return true
    end

    local run = saveManager and saveManager:getRun() or nil
    openWorldMapTestFromMenu(run)

    -- ELITE reward appears after the result and any achievement reveal.
    -- Use the newly reconstructed live map, not the old battle map instance.
    -- Its GO callback adds the selected GOLD to runBonusCards and saves the run.
    if not hadArenaGoldReward and (finishedNodeType == "elite" or finishedNodeType == "zomo")
        and worldMapScreen
        and worldMapScreen.openEliteReward
    then
        worldMapScreen:openEliteReward()
    end

    return true
end


------------------------------------------------
-- MENU GLOWNE / TEAM SELECT
------------------------------------------------

function applyDeveloperUnlockMode()

    if not HeroRoster then
        return
    end

    local unlockAll =
        saveManager
        and
        saveManager:isDeveloperUnlockAll()

    if unlockAll then

        if HeroRoster.unlockAll then
            HeroRoster.unlockAll()
        end

    else

        if HeroRoster.resetUnlocks then
            HeroRoster.resetUnlocks()
        end

        if achievementManager then
            for _,id in ipairs(HeroRoster.order or {}) do
                if achievementManager:isHeroUnlocked(id) then
                    HeroRoster.unlock(id)
                else
                    HeroRoster.lock(id)
                end
            end
        end
    end
end


function getUniqueHeroIds(deck)

    local result = {}
    local seen = {}

    for _,id in ipairs(
        deck
        or {}
    ) do

        if not seen[id] then

            seen[id] = true

            table.insert(
                result,
                id
            )
        end
    end

    return result
end


function saveCurrentRunFromMap(mapState,achievementRun)

    if
        not saveManager
        or not saveManager:hasActiveRun()
    then
        return false
    end

    ------------------------------------------------
    -- CHECKPOINT zapisuje tylko staly rozwoj BUILD.
    -- GOLD / BLUE "TA ARENA" nigdy nie sa czescia save'a.
    ------------------------------------------------
    if type(mapState) == "table" then
        mapState.runDevelopment =
            exportRunDevelopmentState
            and exportRunDevelopmentState()
            or nil
        -- Log kart z checkpointu: przy wznowieniu odcinamy karty
        -- z przerwanej areny (rozwoj wraca do stanu sprzed areny).
        local run = saveManager:getRun()
        local log = run and run.cardLog or nil
        if log then
            mapState.cardLogCheckpoint = {
                entries = #(log.entries or {}),
                arenaIndex = tonumber(log.arenaIndex) or 0
            }
        end
    end

    return
        saveManager:updateRun(
            selectedBattleHeroDeck
            or {},
            selectedBattleTacticCards
            or {},
            mapState,
            achievementRun
        )
end


local function buildGlobalTransitionPixels()
    local pixels = {}
    local cell = 64
    local overscan = 12
    local cols = math.ceil((GAME_W + overscan * 2) / cell) + 1
    local rows = math.ceil((GAME_H + overscan * 2) / cell) + 1

    for cy = 0, rows do
        for cx = 0, cols do
            pixels[#pixels + 1] = {
                x = -overscan + cx * cell + math.random(-18, 18),
                y = -overscan + cy * cell + math.random(-18, 18),
                size = cell + math.random(2, 24),
                coverOrder = math.random(),
                revealOrder = math.random()
            }
        end
    end

    return pixels
end

function isScreenPixelTransitionActive()
    return screenPixelTransition ~= nil
end

function startScreenPixelTransition(switchCallback, options)
    if screenPixelTransition then return false end

    options = options or {}

    local startCovered = options.startCovered == true

    screenPixelTransition = {
        phase = startCovered and "hold" or "cover",
        timer = 0,
        coverDuration = tonumber(options.coverDuration) or 0.68,
        holdDuration = tonumber(options.holdDuration) or 0.75,
        revealDuration = tonumber(options.revealDuration) or 0.68,
        skipReveal = options.skipReveal == true,
        pixels = buildGlobalTransitionPixels(),
        switchCallback = switchCallback,
        switched = false
    }

    -- Wejscie z ARENA INTRO startuje juz na czarnym ekranie.
    -- Nie pokazujemy wtedy ani jednej klatki WORLD MAP pod faza cover:
    -- od razu ladujemy arene pod pelna czernia, potem tylko reveal.
    if startCovered then
        screenPixelTransition.switched = true
        local cb = screenPixelTransition.switchCallback
        screenPixelTransition.switchCallback = nil
        if cb then cb() end
    end

    return true
end

local function updateScreenPixelTransition(dt)
    local tr = screenPixelTransition
    if not tr then return end

    dt = math.max(0, dt or 0)
    tr.timer = (tr.timer or 0) + dt

    if tr.phase == "cover" then
        if tr.timer >= tr.coverDuration then
            tr.phase = "hold"
            tr.timer = 0

            if not tr.switched then
                tr.switched = true
                local cb = tr.switchCallback
                tr.switchCallback = nil
                if cb then cb() end
            end
        end
    elseif tr.phase == "hold" then
        if tr.timer >= tr.holdDuration then
            if tr.skipReveal then
                screenPixelTransition = nil
            else
                tr.phase = "reveal"
                tr.timer = 0
            end
        end
    elseif tr.phase == "reveal" then
        if tr.timer >= tr.revealDuration then
            screenPixelTransition = nil
        end
    end
end

local function drawScreenPixelTransition()
    local tr = screenPixelTransition
    if not tr then return end

    local threshold = 1
    local fullBlack = false

    if tr.phase == "cover" then
        local p = math.max(0, math.min(1, (tr.timer or 0) / tr.coverDuration))
        threshold = p * p * (3 - 2 * p)
    elseif tr.phase == "hold" then
        threshold = 1
        fullBlack = true
    elseif tr.phase == "reveal" then
        local p = math.max(0, math.min(1, (tr.timer or 0) / tr.revealDuration))
        local eased = p * p * (3 - 2 * p)
        threshold = 1 - eased
    end

    pushStyle()
    rectMode(CENTER)
    noStroke()
    fill(0, 0, 0, 255)

    local pixels = tr.pixels or {}
    for _, px in ipairs(pixels) do
        local order = (tr.phase == "reveal") and px.revealOrder or px.coverOrder
        if order <= threshold then
            rect(px.x, px.y, px.size, px.size)
        end
    end

    -- Pelna czern z overscanem usuwa 1-3 px szczeliny na krawedziach viewportu
    -- wynikajace z fractional scale / zaokraglen fizycznego ekranu.
    if fullBlack or (tr.phase == "cover" and threshold > 0.90) then
        local alpha = 255
        if not fullBlack then
            alpha = 255 * math.max(0, math.min(1, (threshold - 0.90) / 0.10))
        end
        rectMode(CORNER)
        fill(0, 0, 0, alpha)
        rect(-8, -8, GAME_W + 16, GAME_H + 16)
    end

    popStyle()
end

local function openCampaignScene(id,onFinished,musicOverride)
    local screen
    screen=CampaignFilms.create(id,function()
        local function advance()
            if storyIntroScreen~=screen then return end
            storyIntroScreen=nil
            onFinished()
        end
        if not startScreenPixelTransition(advance) then advance() end
    end)
    if not screen then return false end
    if musicOverride then
        screen.musicId = musicOverride
    elseif type(id) == "number" and id >= 7 and id <= 12 then
        screen.musicId = "storytheme_07_12"
    else
        screen.musicId = "storytheme_01_06"
    end
    if id == 13 then
        screen.logoMusicId = "storytheme_07_12"
    end
    storyIntroScreen=screen
    gameState="story_intro"
    return true
end

local CAMPAIGN_INTRO_SCENES={"opening",7,8,"8B","storyTeaser"}

-- INTRO SKIP: zapamietane pelne obejrzenie intro (wszystkie sceny).
local INTRO_WATCHED_KEY = "hooligans_intro_watched"
local function isStoryIntroWatched()
    local ok,v = pcall(readLocalData,INTRO_WATCHED_KEY)
    return ok and v == true
end

-- SAMOUCZEK: sam raz u kazdego, kto go jeszcze nie widzial (po intro, przed wyborem druzyny).
TUTORIAL_SEEN_KEY = "hooligans_tutorial_seen"
function isTutorialSeen()
    local ok,v = pcall(readLocalData,TUTORIAL_SEEN_KEY)
    return ok and v == true
end
function resetTutorialSeen()
    if saveLocalData then pcall(saveLocalData,TUTORIAL_SEEN_KEY,nil) end
end

function openStoryIntro()
    local scenes=CAMPAIGN_INTRO_SCENES
    local index=0
    -- Drugi i kazdy kolejny start: obok DALEJ pojawia sie GRAJ.
    if CutsceneSkip then CutsceneSkip.playShortcut = isStoryIntroWatched() end
    local function advance()
        index=index+1
        if not openCampaignScene(scenes[index],advance,"storytheme_01_06") then
            -- Koniec intro: od teraz mozna je pomijac.
            if index > #scenes and saveLocalData then pcall(saveLocalData,INTRO_WATCHED_KEY,true) end
            if CutsceneSkip then CutsceneSkip.playShortcut = false end
            openTeamSelectForNewGame()
        end
    end
    advance()
end

-- NOWA GRA: wejscie do wyboru druzyny po intro zamyka stary run.
-- Powrot z wyboru druzyny do menu nie moze juz pokazac KONTYNUUJ
-- ze stara druzyna - menu oferuje tylko start nowej gry.
function openTeamSelectForNewGame()
    if saveManager and saveManager.hasActiveRun and saveManager:hasActiveRun() then
        if PlaytestStats then PlaytestStats:add("runsQuit") end
        saveManager:clearRun()
    end
    -- Samouczek sam raz u kazdego, kto go jeszcze nie widzial (tez po GRAJ w intro).
    if GameTutorial and not isTutorialSeen() then
        if stopIzzyVoice then stopIzzyVoice() end
        if GameTutorial:start(function()
            if saveLocalData then pcall(saveLocalData,TUTORIAL_SEEN_KEY,true) end
            openTeamSelectFromMenu()
        end) then return end
    end
    openTeamSelectFromMenu()
end

-- GRAJ w trakcie intro: zatrzymujemy biezaca scene i od razu wybor skladu.
function skipStoryIntroToTeamSelect()
    local screen = storyIntroScreen
    if not screen then return end
    if CutsceneSkip then CutsceneSkip.playShortcut = false end
    for _,stop in ipairs({"stopVoice","stopNarration"}) do
        if screen[stop] then pcall(screen[stop],screen) end
    end
    if screen.voiceSource then pcall(function() screen.voiceSource:stop() end) end
    screen.closed = true
    storyIntroScreen = nil
    if stopIzzyVoice then stopIzzyVoice() end
    local function go() openTeamSelectForNewGame() end
    if not startScreenPixelTransition(go) then go() end
end

------------------------------------------------
-- PELNA GRA (Google Play): demo = kolumny 1-2 mapy, zakup "full_game"
------------------------------------------------
FullGame = {
    LOCAL_KEY = "hooligans_full_game",
    owned = false,
    status = "idle",
    price = "",
    seq = 0,
    pollClock = 0
}

function FullGame.isAndroid()
    return love ~= nil and love.system ~= nil and love.system.getOS ~= nil
        and love.system.getOS() == "Android"
end

-- Poza Androidem (iPad/Codea, komputer) gra jest zawsze pelna.
function FullGame.isOwned()
    if not FullGame.isAndroid() then return true end
    return FullGame.owned == true
end

function FullGame.request(cmd)
    if not FullGame.isAndroid() then return false end
    local dir = love.filesystem.getSaveDirectory() or ""
    dir = dir:gsub("[^%w%-%._~/]", function(c) return string.format("%%%02X", string.byte(c)) end)
    local ok = pcall(love.system.openURL, "hno://billing/" .. cmd .. "?dir=" .. dir)
    return ok
end

function FullGame.init()
    local ok, v = pcall(readLocalData, FullGame.LOCAL_KEY)
    FullGame.owned = ok and v == true
    FullGame.request("init")
end

-- Czyta billing.txt zapisany przez modul platnosci (Java).
function FullGame.poll()
    if not FullGame.isAndroid() then return end
    local ok, text = pcall(love.filesystem.read, "billing.txt")
    if not ok or type(text) ~= "string" then return end
    local seq = tonumber(text:match("seq=(%d+)")) or 0
    if seq == FullGame.seq then return end
    FullGame.seq = seq
    FullGame.status = text:match("status=([%w_]+)") or FullGame.status
    FullGame.price = text:match("price=([^\n]*)") or FullGame.price
    if text:match("owned=1") and not FullGame.owned then
        FullGame.owned = true
        if saveLocalData then pcall(saveLocalData, FullGame.LOCAL_KEY, true) end
    end
end

function FullGame.update(dt)
    FullGame.pollClock = FullGame.pollClock + (dt or 0)
    if FullGame.pollClock >= .25 then
        FullGame.pollClock = 0
        FullGame.poll()
    end
end

function FullGame.canBuy() return FullGame.isAndroid() end

-- Zwraca numer stanu sprzed zakupu: film czeka na nowszy wynik.
function FullGame.buy()
    FullGame.poll()
    local before = FullGame.seq
    FullGame.request("buy")
    return before
end

-- Cena z Google w formie do naszej czcionki (bez polskich liter i twardych spacji).
function FullGame.displayPrice()
    local p = FullGame.price or ""
    if p == "" then return nil end
    local map = {["\194\160"]=" ",["\226\128\175"]=" ",["\197\130"]="L",["\197\129"]="L",["\226\130\172"]="EUR",["\194\163"]="GBP"}
    for k, v in pairs(map) do p = p:gsub(k, v) end
    p = p:gsub("[\128-\255]", "")
    return p:upper()
end

-- Filmik KONIEC DEMO albo sam ekran zakupu (endOnly).
-- from: "map" (po kolumnie 2 lub zablokowane pole) albo "menu" (PELNA WERSJA).
function openDemoEndFilm(endOnly, from)
    if not DemoEndFilm then return false end
    if stopIzzyVoice then stopIzzyVoice() end
    local screen
    screen = DemoEndFilm(function(purchased)
        local function advance()
            if storyIntroScreen ~= screen then return end
            storyIntroScreen = nil
            if from == "menu" then
                openMainMenu()
            elseif purchased and worldMapScreen then
                gameState = "world_map_test"
            else
                -- MENU: run zapisany (KONTYNUUJ), kolumna 3 dalej zablokowana.
                if worldMapScreen and worldMapScreen.exportRunState then
                    saveCurrentRunFromMap(worldMapScreen:exportRunState())
                end
                openMainMenu()
            end
        end
        if not startScreenPixelTransition(advance) then advance() end
    end, {endOnly = endOnly})
    screen.musicId = "menutheme"
    storyIntroScreen = screen
    gameState = "story_intro"
    return true
end

-- Wywolywane przez mape przy probie wejscia na pole z kolumny 3+.
function demoBlocksColumn(column)
    if FullGame.isOwned() or (tonumber(column) or 0) < 3 then return false end
    local map = worldMapScreen
    local fullFilm = map and not map.demoEndShown
    if fullFilm then
        map.demoEndShown = true
        map.demoColumn2Done = nil
        if map.exportRunState then saveCurrentRunFromMap(map:exportRunState()) end
    end
    openDemoEndFilm(not fullFilm, "map")
    return true
end

-- Wywolywane z menu glownego (przycisk PELNA WERSJA).
function openFullGameOffer()
    return openDemoEndFilm(true, "menu")
end

-- Po zaliczeniu pola w kolumnie 2 (i wszystkich jego ekranach) - filmik.
function checkDemoEndTrigger()
    local map = worldMapScreen
    if not map or map.demoEndShown then return end
    if FullGame.isOwned() then map.demoColumn2Done = nil return end
    -- Warunek z zapisu runu: Izzy stoi na zaliczonym polu z kolumny 2+.
    -- (Sam znacznik demoColumn2Done ginal, bo po walce mapa jest odtwarzana z zapisu.)
    local cur = map.nodeById and map.nodeById[map.currentNodeId]
    local col = cur and tonumber(cur.column) or 0
    if not map.demoColumn2Done and not (col >= 2 and map.completed and map.completed[map.currentNodeId]) then return end
    if map.travel or map.pendingAutoTravel or map.zomoTravel or map.nodeIntroScreen
        or map.healScreen or map.teamManagerScreen or map.treasureScreen or map.exitConfirm then return end
    if newCardUnlockScreen or runDeckScreen or isRunOverlayActive() then return end
    if isScreenPixelTransitionActive and isScreenPixelTransitionActive() then return end
    map.demoColumn2Done = nil
    map.demoEndShown = true
    if map.exportRunState then saveCurrentRunFromMap(map:exportRunState()) end
    openDemoEndFilm(false, "map")
end

local function openMenuFilm(id)
    local function returnToFilms() gameState="main_menu" end
    -- SCENA SPECJALNA nie gra sama: tylko przycisk SCENA FINALOWA (bonusReplay).
    if id=="bonus" then return false end
    -- SAMOUCZEK z FILMIKOW: zawsze dostepny, po nim powrot do listy.
    if id=="tutorial" then
        if not GameTutorial then return false end
        stopIzzyVoice()
        return GameTutorial:start(returnToFilms)
    end
    -- SCENA FINALOWA z listy FILMIKI: ponowne obejrzenie po zdobyciu nagrody.
    if id=="bonusReplay" then
        if not achievementManager or not achievementManager:isCompleted("story_all_films") then return false end
        stopIzzyVoice()
        return openCampaignScene("bonus",function()
            if achievementManager:hasPendingStoryBonus() then achievementManager:markStoryBonusRevealed() end
            returnToFilms()
        end)
    end
    if not achievementManager or not achievementManager:isStoryFilmUnlocked(id) then return false end
    stopIzzyVoice()
    return openCampaignScene(id,returnToFilms)
end


local function openGameCredits(onFinished)
    local credits=IzzyTalkPreview(function()
        izzyTalkScreen=nil
        onFinished()
    end,5,{isGameCutscene=true})
    credits.creditsActive=true
    credits.creditsTime=0
    izzyTalkScreen=credits
    gameState="izzy_talk"
end

function openMainMenu()

    developerBossTestActive = false

    gameState =
        "main_menu"

    mainMenu =
        MainMenu(
            function()
                startScreenPixelTransition(
                    function()
                        openStoryIntro()
                    end
                )
            end,

            function()
                continueSavedRun()
            end,

            function()
                openCardBrowserFromMenu()
            end,

            function()
                openDeveloperMenu()
            end,

            saveManager
            and
            saveManager:hasActiveRun(),
            openMenuFilm,
            function()
                openGameCredits(openMainMenu)
            end,
            function()
                openFreeFightMenu()
            end
        )
end


function startDeveloperZomoTest()

    -- Ta sama pelna pula HERO co w TEST BOLO; tylko typ areny jest ZOMO.
    local heroDeck = {
        "chudy","chudy",
        "jobless","jobless",
        "alberto","alberto",
        "sebix","sebix",
        "ojciec","ojciec",
        "franco","franco",
        "sasha","sasha",
        "szajba","szajba",
        "wariat","wariat",
        "krakowiak","krakowiak",
        "maria","maria",
        "anna","anna"
    }

    resetBattleRunForTeamSelect("ZOMO")
    developerBossTestActive = false
    developerZomoWaterOnlyTest = false -- ODLACZONY TEST SAMEJ ARMATKI

    activeMapBattleNodeId = nil
    activeMapBattleNodeType = "developer_zomo_test"
    activeMapBattleTier = 3
    activeNormalFightScenarioFamily = "ZOMO_TEST"

    selectedBattleHeroDeck = heroDeck
    selectedBattleHeroes = getUniqueHeroIds(heroDeck)
    selectedBattleTacticCards = {
        "tactical_stun",
        "tactical_bombardment",
        "tactical_no_mercy"
    }
    selectedBattleBlueDeck = {}

    -- Zawsze swieze cztery fale. Nie zmieniamy fal normalnej gry.
    DEV_ZOMO_TEST_WAVES = buildDeveloperZomoWaterTestWaves()
    LEVEL_1_WAVES = DEV_ZOMO_TEST_WAVES
    gateAssaultStarted = false
    if gate then gate:setVulnerable(false) end

    local appliedBuildCount = applyDeveloperMaxBuild()

    -- Tymczasowo odblokowujemy komplet HERO na potrzeby przyciskow.
    -- Nie zapisujemy stalego unlock-all w save gracza.
    local oldDeveloperUnlockAll = false
    if saveManager and saveManager.isDeveloperUnlockAll then
        oldDeveloperUnlockAll = saveManager:isDeveloperUnlockAll() == true
    end
    if saveManager and saveManager.setDeveloperUnlockAll then
        saveManager:setDeveloperUnlockAll(true)
    end
    if applyDeveloperUnlockMode then applyDeveloperUnlockMode() end
    setupBattleHeroButtons()
    if saveManager and saveManager.setDeveloperUnlockAll then
        saveManager:setDeveloperUnlockAll(oldDeveloperUnlockAll)
    end
    if applyDeveloperUnlockMode then applyDeveloperUnlockMode() end

    levelWaveWaitTimer = 8.0 -- Same opening grace in the ZOMO preview.
    gameState = "battle"
    debugLog("DEV ZOMO: 4 WAVES x 10 MINI | FULL HERO 24 | MAX BUILD = "
        .. tostring(appliedBuildCount) .. " | POLICE TRUCK")
    return true
end

function applyDeveloperMaxBuild()

    resetRunDevelopment()

    local buildIds = {}

    for id,def in pairs(
        BlueCardTestData
        and BlueCardTestData.cards
        or {}
    ) do
        if def and def.cardFamily == "BUILD" and def.buildStat then
            table.insert(
                buildIds,
                {
                    id = id,
                    tier = tonumber(def.tier) or 1
                }
            )
        end
    end

    table.sort(
        buildIds,
        function(a,b)
            if a.tier ~= b.tier then
                return a.tier < b.tier
            end
            return tostring(a.id) < tostring(b.id)
        end
    )

    local applied = 0

    for _,entry in ipairs(buildIds) do
        if applyPermanentClassCard(entry.id) then
            applied = applied + 1
        end
    end

    return applied
end


function startDeveloperBoloTest()

    local heroDeck = {
        "chudy","chudy",
        "jobless","jobless",
        "alberto","alberto",

        "sebix","sebix",
        "ojciec","ojciec",
        "franco","franco",

        "sasha","sasha",
        "szajba","szajba",

        "wariat","wariat",
        "krakowiak","krakowiak",

        "maria","maria",
        "anna","anna"
    }

    resetBattleRunForTeamSelect()

    developerBossTestActive = true

    selectedBattleHeroDeck = heroDeck
    selectedBattleHeroes = getUniqueHeroIds(heroDeck)

    selectedBattleTacticCards = {
        "tactical_stun",
        "tactical_bombardment",
        "tactical_no_mercy"
    }

    selectedBattleBlueDeck = {}

    activeMapBattleNodeId = nil
    activeMapBattleNodeType = "developer_bolo_test"
    activeMapBattleTier = 3
    activeNormalFightScenarioFamily = "BOLO_TEST"

    LEVEL_1_WAVES = DEV_BOLO_TEST_WAVES

    local appliedBuildCount =
        applyDeveloperMaxBuild()

    local oldDeveloperUnlockAll = false

    if saveManager and saveManager.isDeveloperUnlockAll then
        oldDeveloperUnlockAll =
            saveManager:isDeveloperUnlockAll() == true
    end

    if saveManager and saveManager.setDeveloperUnlockAll then
        saveManager:setDeveloperUnlockAll(true)
    end

    if applyDeveloperUnlockMode then
        applyDeveloperUnlockMode()
    end

    setupBattleHeroButtons()

    if saveManager and saveManager.setDeveloperUnlockAll then
        saveManager:setDeveloperUnlockAll(oldDeveloperUnlockAll)
    end

    if applyDeveloperUnlockMode then
        applyDeveloperUnlockMode()
    end

    levelWaveWaitTimer = 0.30
    gameState = "battle"

    debugLog(
        "DEV BOLO TEST: FULL ROSTER 24 | MAX BUILD = "
        .. tostring(appliedBuildCount)
        .. " | BOLO: 3 HP PHASES / 4 SHUFFLED TACTICS / 85% CLEAR"
    )

    return true
end


local function openDeveloperCampaignPreview(finaleOnly)
    local function returnToDeveloper()
        gameState="developer_menu"
    end
    -- Scena specjalna (nagroda za 12 filmikow) - podglad bez achievementu.
    if finaleOnly=="bonus" then
        openCampaignScene("bonus",returnToDeveloper)
        return
    end
    if finaleOnly then
        openCampaignScene(13,returnToDeveloper)
        return
    end

    local index=0
    local function advance()
        index=index+1
        if index<=#CAMPAIGN_INTRO_SCENES then
            openCampaignScene(CAMPAIGN_INTRO_SCENES[index],advance,"storytheme_01_06")
        elseif index<=#CAMPAIGN_INTRO_SCENES+12 then
            openCampaignScene(index-#CAMPAIGN_INTRO_SCENES,advance)
        else
            returnToDeveloper()
        end
    end
    advance()
end

function openDeveloperMenu()

    gameState =
"developer_menu"

    developerScreen =
        DeveloperScreen(
            saveManager,
            function()
                openMainMenu()
            end,
            function()
                startScreenPixelTransition(
                    function()
                        startDeveloperZomoTest()
                    end,
                    {
                        coverDuration = 0.50,
                        holdDuration = 0.25,
                        revealDuration = 0.55
                    }
                )
            end,

            function()
                startScreenPixelTransition(
                    function()
                        startDeveloperBoloTest()
                    end,
                    {
                        coverDuration = 0.50,
                        holdDuration = 0.25,
                        revealDuration = 0.55
                    }
                )
            end,
            openDeveloperCampaignPreview
        )
end


function continueSavedRun()

    if
        not saveManager
        or not saveManager:hasActiveRun()
    then
        return false
    end

    local run =
        saveManager:getRun()

    if not run then
        return false
    end

    selectedBattleHeroDeck =
        run.heroDeck
        or {}

    selectedBattleHeroes =
        getUniqueHeroIds(
            selectedBattleHeroDeck
        )

    selectedBattleTacticCards =
        run.tacticalCards
        or {}

    selectedBattleBlueDeck =
        selectedBattleTacticCards

    ------------------------------------------------
    -- CONTINUE:
    -- permanentne BUILD-y wracaja z ostatniego checkpointu.
    -- GOLD / BLUE "TA ARENA" zawsze sa wyzerowane.
    ------------------------------------------------
    local savedDevelopment =
        run.mapState
        and run.mapState.runDevelopment
        or nil

    local logCheckpoint = run.mapState and run.mapState.cardLogCheckpoint or nil
    if type(logCheckpoint) == "table" and run.cardLog and run.cardLog.entries then
        local keep = math.max(0,math.floor(tonumber(logCheckpoint.entries) or 0))
        for i = #run.cardLog.entries,keep+1,-1 do
            table.remove(run.cardLog.entries,i)
        end
        run.cardLog.arenaIndex = tonumber(logCheckpoint.arenaIndex) or run.cardLog.arenaIndex
    end

    if savedDevelopment and restoreRunDevelopmentState then
        restoreRunDevelopmentState(
            savedDevelopment
        )
    else
        -- A legacy save without a development checkpoint cannot retain RAM upgrades.
        resetRunDevelopment()
    end

    setupBattleHeroButtons()

    openWorldMapTestFromMenu(
        run
    )

    return true
end


function openWorldMapTestFromMenu(runState)

    gameState =
        "world_map_test"

    local savedMapState =
        runState
        and
        runState.mapState
        or nil

    worldMapScreen =
        WorldMapScreen(
            function()
                -- BACK z mapy (po potwierdzeniu TAK): zapis runu i menu glowne.
                -- Run zostaje aktywny, wiec w menu dziala KONTYNUUJ.
                if worldMapScreen and worldMapScreen.exportRunState then
                    saveCurrentRunFromMap(worldMapScreen:exportRunState())
                end
                if stopIzzyVoice then stopIzzyVoice() end
                openMainMenu()
            end,

            function(node)
                prepareWorldMapBattle(node)
            end,

            function(mapState)
                saveCurrentRunFromMap(
                    mapState
                )
            end,

            savedMapState,

            function(node)
                prepareWorldMapBattle(node)
            end,

            function()
                openRunPauseMenu()
            end
        )

    ------------------------------------------------
    -- Pierwszy stabilny zapis nowo wygenerowanej mapy.
    ------------------------------------------------
    if
        worldMapScreen
        and
        worldMapScreen.exportRunState
        and
        saveManager
        and
        saveManager:hasActiveRun()
    then

        saveCurrentRunFromMap(
            worldMapScreen:exportRunState()
        )
    end
end


function openProceduralCardTestFromMenu()

    gameState =
        "procedural_card_test"

    proceduralCardTestScreen =
        ProceduralCardTestScreen(
            function()
                openMainMenu()
            end
        )
end


function openCardBrowserFromMenu()

    gameState =
        "card_browser"

    cardBrowserScreen =
        CardBrowserScreen(
            function()
                openMainMenu()
            end
        )
end


function openTeamSelectFromMenu()

    gameState =
        "team_select"

    teamSelectScreen =
        (
            TeamSelectCarouselScreen
            and
            TeamSelectCarouselScreen(
                function(heroDeck,uniqueHeroes,tacticalDeck)

                    selectedBattleHeroDeck =
                        heroDeck
                        or {}

                    selectedBattleHeroes =
                        uniqueHeroes
                        or {}

                    selectedBattleBlueDeck =
                        tacticalDeck
                        or {}

                    selectedBattleTacticCards =
                        tacticalDeck
                        or {}

                    ------------------------------------------------
                    -- OST zapisuje STARTOWY wybor.
                    ------------------------------------------------
                    if saveManager then

                        saveManager:saveLastTeam(
                            selectedBattleHeroDeck,
                            selectedBattleTacticCards
                        )

                        -- Nowy RUN zawsze zaczyna rozwoj HERO/BUILD od zera.
                        resetRunDevelopment()

                        if PlaytestStats then PlaytestStats:add("runsStarted") end
                        saveManager:startNewRun(
                            selectedBattleHeroDeck,
                            selectedBattleTacticCards
                        )
                    end

                    setupBattleHeroButtons()


                    startScreenPixelTransition(
                        function()
                            openWorldMapTestFromMenu()
                        end
                    )
                end,

                function()
                    openMainMenu()
                end,

                function()

                    if saveManager then
                        return
                            saveManager:getLastTeam()
                    end

                    return nil
                end
            )
        )
        or
        TeamSelectScreen(
            function(heroDeck,uniqueHeroes,tacticalDeck)

                selectedBattleHeroDeck =
                    heroDeck
                    or {}

                selectedBattleHeroes =
                    uniqueHeroes
                    or {}

                selectedBattleBlueDeck =
                    tacticalDeck
                    or {}

                selectedBattleTacticCards =
                    tacticalDeck
                    or {}

                if saveManager then

                    saveManager:saveLastTeam(
                        selectedBattleHeroDeck,
                        selectedBattleTacticCards
                    )

                    -- Nowy RUN zawsze zaczyna rozwoj HERO/BUILD od zera.
                    resetRunDevelopment()

                    if PlaytestStats then PlaytestStats:add("runsStarted") end
                    saveManager:startNewRun(
                        selectedBattleHeroDeck,
                        selectedBattleTacticCards
                    )
                end

                setupBattleHeroButtons()


                startScreenPixelTransition(
                    function()
                        openWorldMapTestFromMenu()
                    end
                )
            end,

            function()
                openMainMenu()
            end
        )
    -- Only the initial full team-selection screen, never the pre-battle manager.
    GameTeamSelectionVoice = {screen=teamSelectScreen,pending=true}

end


function updateFinalBossVictoryExit(dt)
    local snap=finalBossStorySnapshot or {}
    local positions=getFinalBossDialoguePositions(snap.boloX,snap.boloY)
    local gateY=StageLayout.enemyExitCenterY
    local turnX=StageLayout.enemyEntrySpreadStartX or GAME_W*.89
    local exitX=GAME_W+GAME_W*.16
    local busy=false
    local function walk(unit,x,y,speed)
        unit.target=nil;unit.isMoving=true;unit.state='walk'
        local dx=x-(unit.x or x);local dy=y-(unit.y or y)
        local distance=math.sqrt(dx*dx+dy*dy)
        local step=math.min(distance,speed*dt)
        if distance>0 then unit.x=unit.x+dx/distance*step;unit.y=unit.y+dy/distance*step end
        unit.facing=dx>=0 and 1 or -1
        if unit.updateWalkAnimation then unit:updateWalkAnimation(dt) end
        return distance<=speed*dt+1
    end
    local elapsed=(pendingStageClearData.totalDuration or 4.2)-(pendingStageClearData.timer or 0)
    local function leave(unit,speed)
        -- First merge into the gate lane, then pass through the opening.
        if not unit._finalGateLaneReached then
            if walk(unit,turnX,gateY,speed) then unit._finalGateLaneReached=true end
        elseif walk(unit,exitX,gateY,speed) then unit.removed=true end
    end
    for _,enemy in ipairs(enemies or {}) do
        if enemy and not enemy.removed and enemy.unitType~='bolo'
            and enemy.isAlive and enemy:isAlive() then
            if enemy.stageEntryComplete==false then enemy.removed=true
            else busy=true;leave(enemy,GAME_W*.32) end
        end
    end
    for _,hero in ipairs(heroes or {}) do
        if hero and hero~=izzy and hero.unitType~='izzy' and not hero.removed
            and hero.isAlive and hero:isAlive() then
            busy=true
            if elapsed>=.60 then leave(hero,GAME_W*.28) end
        end
    end
    if izzy and not izzy.removed then
        if walk(izzy,positions.iziX,positions.iziY,GAME_W*.16) then
            izzy.state='idle';izzy.isMoving=false
            izzy.facing=(snap.boloX or GAME_W*.6)>=izzy.x and 1 or -1
            if izzy.updateIdleAnimation then izzy:updateIdleAnimation(dt) end
            snap.iziX=izzy.x;snap.iziY=izzy.y
        else busy=true end
    end
    if stadiumScene then stadiumScene:setGateOpen(true) end
    if rainLayer and rainLayer.update then rainLayer:update(dt) end
    return not busy
end

local function openArenaInfoResult(data,onContinue,transition)
    local function advance()
        arenaInfoResultScreen = nil
        onContinue()
    end
    arenaInfoResultScreen = ArenaInfoScreen(data and data.arenaInfo,function()
        if not transition or not startScreenPixelTransition(advance,
            {holdDuration=.18,revealDuration=.68}) then advance() end
    end)
end

function openFinalBossStoryFromArena(data)
    local previewOnly = developerBossTestActive == true
        or activeMapBattleNodeType == "developer_bolo_test"
    pendingStageClearData=nil
    stageClearScreen=nil
    -- FILMIK 13 (pokonanie Bolo) trafia do menu FILMIKI.
    if not previewOnly and achievementManager and AchievementData.finalFilmId then
        achievementManager:unlockStoryFilm(AchievementData.finalFilmId)
    end

    local function openCredits()
        openGameCredits(function()
            openArenaInfoResult(data,function()
                if not previewOnly and saveManager then saveManager:clearRun() end
                local function toMenu()
                    resetRunDevelopment()
                    resetBattleRunForTeamSelect()
                    openMainMenu()
                end
                -- Achievementy zdobyte w walce z Bolo: karta/HERO pokazane od razu,
                -- a nie dopiero po pierwszej arenie nastepnego runu.
                if previewOnly then toMenu();return end
                gameState="battle"
                openArenaUnlockReveals(toMenu)
            end,true)
        end)
    end
    if not openCampaignScene(13,openCredits) then openCredits() end
    return true
end


------------------------------------------------
-- STAGE CLEAR
------------------------------------------------

-- NAGRODA FILM (achievement CALA HISTORIA): ta sama plansza co karta/HERO,
-- ale zamiast karty duzy napis na 3 linie (120 px): ODKRYLES / UKRYTY / FILM.
-- Podklasa budowana przy pierwszym uzyciu (NewCardUnlockScreen jest w innej zakladce).
local FilmUnlockScreenClass
local function createFilmUnlockScreen(reward,onContinue)
    if not NewCardUnlockScreen then return nil end
    if not FilmUnlockScreenClass then
        local C = class(NewCardUnlockScreen)
        function C:init(r,cb)
            NewCardUnlockScreen.init(self,r,cb)
            self.rewardType = "FILM"
            self.reverseDuration = 0.90
        end
        function C:getTitle()
            return self:isPL() and "SCENA SPECJALNA" or "BONUS SCENE"
        end
        function C:getAddedText()
            return self:isPL() and "FILM CZEKA W MENU FILMIKI" or "WATCH IT IN THE FILMS MENU"
        end
        function C:drawFilmText(alpha,scaleX,scaleY,angle,xOff,yOff)
            local lines = self:isPL() and {"ODKRYLES","UKRYTY","FILM."}
                or {"YOU FOUND","A HIDDEN","FILM."}
            pushStyle(); pushMatrix()
            translate(self.cardX+(xOff or 0),self.cardY+(yOff or 0))
            rotate(angle or 0)
            scale(scaleX or 1,scaleY or 1)
            font(self.fontName); textMode(CENTER); fontSize(120)
            local step = 150
            for i,line in ipairs(lines) do
                local y = (2-i)*step
                fill(0,0,0,alpha or 255)
                for _,o in ipairs({{-4,0},{4,0},{0,-4},{0,4}}) do text(line,o[1],y+o[2]) end
                fill(255,215,25,alpha or 255)
                text(line,0,y)
            end
            popMatrix(); popStyle()
        end
        function C:drawReverse(alpha,scaleX,scaleY,angle,xOff,yOff)
            self:drawFilmText(alpha,scaleX,scaleY,angle,xOff,yOff)
        end
        function C:drawFace(alpha,scaleX,scaleY,angle,xOff,yOff)
            self:drawFilmText(alpha,scaleX,scaleY,angle,xOff,yOff)
        end
        FilmUnlockScreenClass = C
    end
    return FilmUnlockScreenClass(reward,onContinue)
end

-- Presentation occurs AFTER the result screen's button, on win AND defeat.
-- GO acknowledges exactly one reward, then advances to the next.
function openArenaUnlockReveals(onFinished)
    local rewards = achievementManager
        and achievementManager.getPendingUnlockRewards
        and achievementManager:getPendingUnlockRewards()
        or {}
    local index = 0
    local function advance()
        index = index + 1
        local reward = rewards[index]
        if not reward then
            -- Po ostatniej karcie: zmiana ekranu (mapa + ewentualna nagroda ELITE)
            -- dzieje sie pod pelna czernia kurtyny, bez migniecia mapy.
            if newCardUnlockScreen and startScreenPixelTransition(function()
                newCardUnlockScreen = nil
                if onFinished then onFinished() end
            end,{holdDuration=.18,revealDuration=.68}) then
                return
            end
            newCardUnlockScreen = nil
            if onFinished then onFinished() end
            return
        end
        local function continueReward()
            if achievementManager and achievementManager.markUnlockRewardRevealed then
                achievementManager:markUnlockRewardRevealed(reward)
            end
            advance()
        end
        if reward.rewardType=="FILM" then
            newCardUnlockScreen=createFilmUnlockScreen(reward,continueReward)
            if not newCardUnlockScreen then continueReward() end
        elseif reward.rewardType=="HERO" and HeroUnlockFilm and HeroUnlockFilm.find(reward.rewardId) then
            newCardUnlockScreen=HeroUnlockFilm(reward.rewardId,continueReward)
        elseif NewCardUnlockScreen then
            newCardUnlockScreen=NewCardUnlockScreen(reward,continueReward)
        else
            newCardUnlockScreen=nil
            if onFinished then onFinished() end
        end
    end
    advance()
end

-- Use the original map node. RANDOM can create a fight, but it stays RANDOM
-- for story progress. A patrol interception also leaves its map node unresolved.
local function openArenaStoryResult(data)
    local map=worldMapScreen
    local node=map and map.nodeById and map.nodeById[activeMapBattleNodeId]
    local column=node and tonumber(node.column)
    if not column or column<1 or column>AchievementData.storyFilmCount
        or (node.type~="fight" and node.type~="elite" and node.type~="zomo")
        or activeMapBattleNodeType=="zomo_intercept" then
        openArenaVictoryResult(data)
        return
    end

    local function openRewards()
        gameState="battle"
        openArenaVictoryResult(data)
    end
    pendingStageClearData=nil
    stopAllCombatSfx()
    if achievementManager then achievementManager:unlockStoryFilm(column) end
    stopIzzyVoice()
    -- SCENA FINALOWA (po 12 filmikach) nie gra w trakcie runu:
    -- odblokowuje sie po cichu i czeka w menu FILMIKI.
    local opened=openCampaignScene(column,openRewards)
    if not opened then openRewards() end
end

-- Shared live victory presentation. The arena result is frozen at STAGE CLEAR.
function openArenaVictoryResult(data)
    pendingStageClearData = nil
    stopAllCombatSfx()
    -- ZOMO/ELITE award GOLD before opening the results.
    if not data.finalBoss and not data.goldRewardHandled
        and (activeMapBattleNodeType=="zomo" or activeMapBattleNodeType=="elite") then
        data.goldRewardHandled=true
        local delivered=false
        stageClearScreen=TreasureRewardScreen(function(rewardId)
            if delivered then return end
            delivered=true
            if rewardId and worldMapScreen then
                worldMapScreen.runBonusCards=worldMapScreen.runBonusCards or {}
                table.insert(worldMapScreen.runBonusCards,rewardId)
            end
            -- The completed checkpoint and reward are saved together by the
            -- existing finishWorldMapBattleAndReturn after all result screens.
            arenaGoldRewardGranted=true
            startScreenPixelTransition(function()
                openArenaVictoryResult(data)
            end,{holdDuration=.18,revealDuration=.68})
        end,"ELITE_GOLD")
        return
    end
    local function openExistingResult()
        stageClearScreen = nil
        if data.finalBoss then
            openFinalBossStoryFromArena(data)
            return
        end
        stageClearScreen = StageClearScreen(heroes,izzy,function()
            openCardsAfterStageClear()
        end,data.buildCardIds or {},data.battleInfo or {})
        if stageClearScreen.beginPostParade then
            stageClearScreen:beginPostParade()
        end
    end
    stageClearScreen = nil
    openArenaInfoResult(data,openExistingResult,true)
end

function openCardsAfterStageClear()
    stageClearScreen = nil
    -- BOSS konczy run: po podsumowaniu przechodzi do sceny finalowej.
    if activeMapBattleNodeType == "boss" then
        return openFinalBossStoryFromArena()
    end
    if activeMapBattleNodeType == "developer_bolo_test" then
        resetBattleRunForTeamSelect()
        openTeamSelectFromMenu()
        return true
    end
    if activeMapBattleNodeId and not saveCompletedArenaCheckpoint() then
        print("ARENA CHECKPOINT: zapis nieudany; CONTINUE wroci do poprzedniego pola")
    end
    openArenaUnlockReveals(function()
        if activeMapBattleNodeId then
            finishWorldMapBattleAndReturn()
            return
        end
        resetBattleRunForTeamSelect()
        openTeamSelectFromMenu()
    end)
end



local function buildVictoryTransitionRunners()
    local source={}
    local seen={}
    for _,h in ipairs(heroes or {}) do
        -- Izzy jest jeden: nigdy nie robimy jego kopii w paradzie.
        if h and h~=izzy and h.unitType~="izzy" and not h.removed and h.isAlive and h:isAlive() and h.walkFrames and #h.walkFrames>0 then
            local key=h.unitType or h.summonType or tostring(h)
            if not seen[key] then
                seen[key]=true
                source[#source+1]=h
            end
        end
    end

    local out={}
    if #source==0 then return out end
    local rows={GAME_H*0.31,GAME_H*0.37,GAME_H*0.43}
    local count=math.max(8,math.min(14,#source*2))
    for i=1,count do
        local u=source[((i-1)%#source)+1]
        local row=((i-1)%#rows)+1
        out[#out+1]={
            frames=u.walkFrames,
            frame=math.random(1,#u.walkFrames),
            frameTimer=0,
            frameTime=u.walkFrameTime or 0.10,
            x=-GAME_W*(0.10+0.105*(i-1))-math.random(0,70),
            y=rows[row]+math.random(-10,10),
            speed=GAME_W*(0.27+0.025*row+0.01*(i%3)),
            scale=(u.scale or 1.5)*(UNIT_VISUAL_SCALE or 2.2)*0.90,
            row=row,
            team="hero",
            isVictoryRunner=true,
            draw=drawVictoryRunner
        }
    end
    return out
end

-- Biegacz rysowany w zwyklej kolejnosci Y (nizej na ekranie = z przodu).
function drawVictoryRunner(r,alpha)
    local img=r.frames and r.frames[r.frame]
    if not img then return end
    pushMatrix();pushStyle()
    if alpha and alpha<255 then tint(255,255,255,alpha) end
    translate(r.x,r.y)
    scale(r.scale,r.scale)
    sprite(img,0,0)
    popStyle();popMatrix()
end

local function updateVictoryTransitionRunners(dt)
    if not pendingStageClearData then return end
    for _,r in ipairs(pendingStageClearData.runners or {}) do
        r.x=r.x+r.speed*dt
        r.frameTimer=r.frameTimer+dt
        while r.frameTimer>=r.frameTime do
            r.frameTimer=r.frameTimer-r.frameTime
            r.frame=(r.frame%#r.frames)+1
        end
        if r.x>GAME_W+180 then
            r.x=-180-math.random(0,260)
        end
    end
end

local function buildVictoryBlackPixels()
    local pixels={}
    local cell=64
    local cols=math.ceil(GAME_W/cell)+1
    local rows=math.ceil(GAME_H/cell)+1
    for cy=0,rows do
        for cx=0,cols do
            pixels[#pixels+1]={
                x=cx*cell+math.random(-18,18),
                y=cy*cell+math.random(-18,18),
                size=cell+math.random(-8,20),
                order=math.random()
            }
        end
    end
    return pixels
end

function startStageClearIfNeeded()

    if
        gameState ~= "battle"
        or stageClearScreen
        or pendingStageClearData
        or defeatScreen
        or not stadiumRushStarted
        or not gate
        or not gate.destroyed
        or not izzy
        or izzy.dead
        or izzy.removed
    then
        return false
    end

    ------------------------------------------------
    -- STAGE CLEAR SAFETY GUARD
    -- Normalna / ELITE arena moze przejsc do STAGE CLEAR dopiero, gdy
    -- scheduler faktycznie doszedl do ostatniej pelnej fali i uruchomil
    -- faze ataku na brame. Chroni to przed zaliczeniem nowej planszy
    -- przez pozostalosci stanu z poprzedniej areny.
    ------------------------------------------------
    local isBossClear =
        activeMapBattleNodeType == "boss"
        or activeMapBattleNodeType == "developer_bolo_test"

    local isZomoClear = activeArenaKind == "ZOMO"

    if not isBossClear and not isZomoClear then
        local expectedWaves = (type(LEVEL_1_WAVES) == "table") and #LEVEL_1_WAVES or 0
        local reachedFinalWave =
            expectedWaves > 0
            and (tonumber(levelWaveIndex) or 0) >= expectedWaves

        if not gateAssaultStarted or not reachedFinalWave then
            return false
        end
    end

    -- Finalowy BOSS nie przyznaje automatycznego achievementu za ukonczenie
    -- ani nie pokazuje dodatkowego ekranu odkrytej nagrody.
    if achievementManager and activeMapBattleNodeType ~= "boss"
        and activeMapBattleNodeType ~= "developer_bolo_test" then
        achievementManager:recordBattleCompleted(heroes)
    end

    ------------------------------------------------
    -- WYGRANA ARENY
    -- Najpierw ucinamy wszystkie dzwieki walki, ktore jeszcze graja,
    -- potem jeden dzwiek wygranej dokladnie w chwili wejscia w STAGE CLEAR.
    ------------------------------------------------
    stopAllCombatSfx()
    playGameSound("winsound_01")

    ------------------------------------------------
    -- IZZY: VICTORY SHOUT
    -- Raz, w chwili rozpoczecia STAGE CLEAR.
    ------------------------------------------------
    if
        izzy
        and izzy.victoryShout
    then
        izzy:victoryShout()
    end

    local battleState = achievementManager and achievementManager.battleState or {}

    ------------------------------------------------
    -- VICTORY HEAL - WIDOCZNY JESZCZE NA EKRANIE WALKI
    -- NORMAL AREA: +50 HP IZZY
    -- ELITE AREA:  +100 HP IZZY
    ------------------------------------------------
    local victoryHealRequested = (activeMapBattleNodeType == "elite" or activeMapBattleNodeType == "zomo") and 100 or 50
    local victoryHealApplied = 0
    if izzy and izzy.isAlive and izzy:isAlive() then
        local beforeHP = tonumber(izzy.hp) or 0
        local maxHP = tonumber(izzy.maxHP) or beforeHP
        izzy.hp = math.min(maxHP, beforeHP + victoryHealRequested)
        victoryHealApplied = math.max(0, (tonumber(izzy.hp) or beforeHP) - beforeHP)

        -- Ten efekt jest rysowany przez HUD na samej planszy, więc gracz
        -- widzi jednocześnie komunikat oraz wzrost paska HP Izziego.
        if victoryHealApplied > 0 and stageHUD and stageHUD.animateIzzyHealGain then
            stageHUD:animateIzzyHealGain(
                victoryHealApplied,
                izzy.x or GAME_W * 0.50,
                (izzy.y or GAME_H * 0.30) + GAME_H * 0.06,
                "+" .. tostring(math.floor(victoryHealApplied + 0.5)) .. " HP IZZY"
            )
        end
    end

    local battleInfo = {
        tier = activeMapBattleTier,
        nodeType = activeMapBattleNodeType,
        enemyKills = battleState and battleState.enemyKills or 0,
        heroDeaths = battleState and battleState.heroDeaths or 0
    }

    -- Najpierw zostajemy jeszcze na planszy walki: STAGE CLEAR + heal + shout.
    -- Dopiero po krótkim holdzie przechodzimy do czarnego fade/parady.
    local completedArenaBuildIds =
        getCurrentArenaBuildSummaryIds()

    local isFinalBossClear=(activeMapBattleNodeType=="boss"
        or activeMapBattleNodeType=="developer_bolo_test")
    -- Bolo ustawia HP bramy na zero skryptem. Na reszcie aren
    -- utracone HP celu (bramy albo wozu) to obrazenia zadane przez gracza.
    local totalDamage = battleState.totalDamage or 0
    if not isFinalBossClear then
        totalDamage = totalDamage + math.max(0,(gate.maxHP or 0)-(gate.hp or 0))
    end
    local heroSummary = achievementManager and achievementManager.getBattleHeroSummary
        and achievementManager:getBattleHeroSummary() or {heroes={},winner=nil}
    local killLeader
    for _,row in ipairs(heroSummary.heroes) do
        if row.kills > 0 and (not killLeader or row.kills > killLeader.kills
            or (row.kills == killLeader.kills and row.damage > killLeader.damage)) then
            killLeader = row
        end
    end
    pendingStageClearData = {
        timer = 4.2,
        totalDuration = 4.2,
        battleInfo = battleInfo,
        heroSummary = heroSummary,
        arenaInfo = {
            heroSpawns = battleState.heroSpawns,
            heroDeaths = battleInfo.heroDeaths,
            enemyKills = battleInfo.enemyKills,
            killLeader = killLeader,
            totalDamage = totalDamage,
            elapsed = battleState.elapsed,
            buildPlays = battleState.buildPlays,
            -- Od 7. kolumny (serduszko polozone): czy DRUGA SZANSA uzyta.
            secondChanceUsed = getArenaSecondChanceUsedFlag()
        },
        buildCardIds = completedArenaBuildIds,
        runners = isFinalBossClear and {} or buildVictoryTransitionRunners(),
        blackPixels = isFinalBossClear and {} or buildVictoryBlackPixels(),
        finalBoss = isFinalBossClear
    }
    updateGameMusicForState()

    if ArenaDirector then ArenaDirector:finishReport("victory") end
    if PackageDirector then PackageDirector:finish() end
    if BattleReport then BattleReport:finish("WYGRANA") end

    -- Koniec walki: pociski w locie i bombardowania nie moga juz trafiac
    -- (dawaly odglosy walki w trakcie zejscia do podsumowania).
    bricks = {}
    bottles = {}
    bigBerthas = {}
    gasGrenades = {}
    if PackageDirector then PackageDirector.waveBombards = {};PackageDirector.waveBombardActive = false end

    ------------------------------------------------
    -- KONIEC ARENY = RESET GOLD / BLUE "TA ARENA".
    --
    -- Podczas walki DECK pokazuje:
    -- BUILD + aktualne bonusy tej areny.
    --
    -- Od STAGE CLEAR dalej DECK / TEAM MANAGER / przeglad kart
    -- maja pokazywac juz tylko permanentne BUILD-y.
    ------------------------------------------------
    resetArenaCardUpgrades()

    -- Reka znika od prawej do lewej od razu po zakonczeniu planszy.
    -- Jednoczesnie BattleCardHUD blokuje dalsze zagrywanie kart.
    if battleCardHUD and battleCardHUD.startStageEndExit then
        battleCardHUD:startStageEndExit()
    end

    return true
end


------------------------------------------------
-- IZZY DEFEAT / POWROT DO TEAM SELECT
------------------------------------------------

-- Jawny rodzaj areny. Bez parametru reset ZAWSZE wybiera klasyczna brame.
activeArenaKind = "STANDARD"

function resetBattleRunForTeamSelect(requestedArenaKind)
    activeMapBattleColumn = 1

    activeArenaKind = requestedArenaKind == "ZOMO" and "ZOMO" or "STANDARD"
    GameArenaOpeningVoice = {remaining=2.0,pending=true}
    arenaGoldRewardGranted = false
    developerZomoWaterOnlyTest = false
    -- Reset metadanych poprzedniej planszy: nie przenosimy ZOMO do innej walki.
    activeNormalFightScenarioFamily = nil

    combatText = CombatText()
    heroVoiceSystem = HeroVoiceSystem(combatText)
    statusSystem = StatusSystem(combatText)
    combatSystem = CombatSystem(combatText)
    targetingSystem = TargetingSystem()

    screenBlood = ScreenBlood()
    groundBlood = GroundBlood()
    rainLayer = RainLayer and RainLayer() or nil
    stadiumScene = StadiumScene()
    stageHUD = StageHUD()
    gate = Gate()
    respectHUD = RespectHUD()

    defeatScreen = nil
    stageClearScreen = nil
    newCardUnlockScreen = nil
    pendingIzzyDefeatHandExit = nil

    -- KRYTYCZNY RESET VICTORY FLOW:
    -- stary pending STAGE CLEAR nie moze przejsc na nastepna plansze.
    pendingStageClearData = nil



    gateAssaultStarted = false
    stadiumRushStarted = false

    levelWaveIndex = 0
    levelWaveSpawnQueue = {}
    levelWaveSpawnTimer = 0
    -- ZOMO opening: 8 s to deploy HERO and attack the truck before infantry.
    -- Later waves and the water cannon retain their normal timing.
    levelWaveWaitTimer = activeArenaKind == "ZOMO" and 8.0 or 2.0
    levelWaveSpawning = false
    levelWaveStrictMiniGroups = nil
    levelWaveStrictMiniIndex = 0
    levelWaveStrictMiniQueue = nil
    levelWaveStrictMiniWaiting = false
    tacticalGlobalStunTimer = 0
    tacticalWallTimer = 0
    tacticalArtilleryTimer = 0
    tacticalBloodStreetTimer = 0
    tacticalBombardmentState = nil
    tacticalDelayedHeroSpawns = {}
    tacticalArmyQueue = {}
    tacticalArmyActive = {}
    tacticalNoMercyTimer = 0
    tacticalBinAttackTimer = 0
    levelWaveGroupWaiting = false
    levelWaveGroupClearTimer = 0
    levelWaveGroupWaitElapsed = 0
    levelWaveGroupMaxWait = nil
    boloBossSpawned = false
    boloBossDefeated = false
    boloLastBombardAt = nil
    boloBossRef = nil
    if activeMapBattleNodeType ~= "boss" then
        finalBossStorySnapshot = nil
    end
    boloReinforcementQueue = {}
    boloReinforcementTimer = 0
    boloReinforcementSerial = 0
    boloEmergencyQueue = {}
    boloEmergencyTimer = 0
    boloEmergencySerial = 0
    boloEmergencyActiveId = nil
    levelComplete = false

    respect = 4.0
    respectMax = 15.0
    resetRespectDropCooldown()
    resetRespectDropOneCooldown()
    resetCombatCooldownDropCooldown()

    heroCooldownRemaining = {}
    heroCooldownDisabledTimer = 0

    for unitType, duration in pairs(heroCooldownDuration or {}) do
        heroCooldownRemaining[unitType] = duration
    end

    heroes = {}
    enemies = {}
    bricks = {}
    bottles = {}
    gasGrenades = {}
    ZOMO_ANDRZEJ_THROW_STATE = nil -- nowa arena = nowa wspolna sekwencja Andrzejow
    -- Tokeny strict minifal sa uzywane ponownie miedzy testami/arenami,
    -- dlatego stan KORYTARZA musi zaczynac sie od zera.
    zomoCorridorStates = {}
    medkits = {}
    for _, oldBin in ipairs(burningBins or {}) do
        if oldBin.stopRollingSound then oldBin:stopRollingSound() end
        if oldBin.releaseCarriedSurvivors then oldBin:releaseCarriedSurvivors() end
    end
    stopAllBurningBinSounds()
    burningBins = {}
    burningBinSpawnQueue = {}
    flyingBins = {}
    preWaveProjectileAssaultState = nil
    enemyFenceWaveAssaultState = nil
    if resetEnemyFenceSystem then resetEnemyFenceSystem() end
    if resetBullTacticSystem then resetBullTacticSystem() end
    resetEnemyIzzyRushState()
    bloodRainState = nil
    artilleryRainState = nil
    bigBerthas = {}

    izzy = Izzy()
    table.insert(heroes, izzy)

    heroBattleButtons = {}
    battleCardHUD = nil
    battleDeckManager = nil
    selectedBattleHeroDeck = {}
    selectedBattleBlueDeck = {}
end


function openMainMenuAfterDefeat()
    if PlaytestStats then PlaytestStats:add("runsLost") end

    ------------------------------------------------
    -- Prawdziwa przegrana konczy RUN.
    -- META + OST zostaja.
    ------------------------------------------------
    if saveManager then
        saveManager:clearRun()
    end

    resetRunDevelopment()
    resetBattleRunForTeamSelect()
    openMainMenu()
end


function openTeamSelectAfterDefeat()
    if PlaytestStats then PlaytestStats:add("runsLost") end

    ------------------------------------------------
    -- Prawdziwa przegrana konczy RUN.
    -- META + OST zostaja.
    ------------------------------------------------
    if saveManager then
        saveManager:clearRun()
    end

    -- Przegrana konczy RUN: rozwoj klas nie moze przejsc do nowej gry.
    resetRunDevelopment()

    resetBattleRunForTeamSelect()

    openTeamSelectFromMenu()
end


function startIzzyDefeatIfNeeded()

    if
        gameState ~= "battle"
        or
        defeatScreen
        or
        newCardUnlockScreen
        or
        not izzy
        or
        not izzy.dead
    then
        return
    end

    ------------------------------------------------
    -- IZZY DEAD -> NAJPIERW CHOWAMY REKE
    --
    -- Nie przechodzimy od razu do czarnego DefeatScreen.
    -- Przez krotki moment zostajemy na zamrozonej arenie,
    -- blokujemy karty i spuszczamy je od prawej do lewej.
    -- BattleCardHUD animuje ten efekt na realnym DeltaTime,
    -- nawet gdy swiat ma dt=0.
    ------------------------------------------------

    if not pendingIzzyDefeatHandExit then
        if ArenaDirector then ArenaDirector:finishReport("defeat") end
        if PackageDirector then PackageDirector:finish() end
        if BattleReport then BattleReport:finish("PORAZKA") end

        if battleCardHUD and battleCardHUD.startStageEndExit then
            battleCardHUD:startStageEndExit()
        end

        pendingIzzyDefeatHandExit = {
            timer = 0.72,
            duration = 0.72
        }

        return
    end

    local realDt = math.max(0, DeltaTime or 0)
    pendingIzzyDefeatHandExit.timer =
        math.max(
            0,
            (pendingIzzyDefeatHandExit.timer or 0) - realDt
        )

    if (pendingIzzyDefeatHandExit.timer or 0) > 0 then
        return
    end

    pendingIzzyDefeatHandExit = nil

    -- WOLNA ARENA: zamiast konca runu - wynik i ranking.
    if FreeFight and FreeFight.active then
        FreeFight:finish("defeat")
        return
    end

    local function normalDefeat()
        return DefeatScreen(
            izzy,
            function()
                defeatScreen = nil
                openArenaUnlockReveals(function()
                    openMainMenuAfterDefeat()
                end)
            end
        )
    end

    -- DRUGA SZANSA: serduszko lezy na 7. kolumnie -> Izzy wstaje.
    if SecondChanceScreen and isSecondChanceAvailable() then
        defeatScreen = SecondChanceScreen(
            izzy,
            function()
                useSecondChance()
            end,
            function()
                -- KONIEC RUNU: Izzy pada z powrotem, zwykly ekran smierci
                -- (od razu po zblizeniu, bez ponownego wygaszania areny).
                local screen = normalDefeat()
                screen.timer = screen.moveStart + screen.moveDuration
                defeatScreen = screen
            end
        )
        return
    end

    defeatScreen = normalDefeat()
end

------------------------------------------------
-- DRUGA SZANSA (serduszko na 7. kolumnie)
------------------------------------------------

-- Izzy zostawil serduszko na polu 7. kolumny: aktualny zapis runu
-- to dokladnie stan po 6. arenie. Kopiujemy go jako DRUGA SZANSE.
function onWorldMapExtraLifePlaced(nodeId)
    if not saveManager or not saveManager:hasActiveRun() or not saveManager.saveSecondChance then return end
    if FreeFight and FreeFight.active then return end
    local copy = saveManager:copy(saveManager.run)
    copy.mapState = copy.mapState or {}
    print("SECOND CHANCE: zapis po 6. arenie, zuzyte TACTICAL: "..describeUsedTactical(copy))
    copy.mapState.extraLifeNodeId = nodeId
    copy.mapState.extraLifeUsed = false
    if not saveManager:saveSecondChance(copy) then
        print("SECOND CHANCE: zapis kopii nieudany")
    end
end

-- Lista zuzytych TACTICAL do konsoli (diagnostyka drugiej szansy).
function describeUsedTactical(run)
    local ids = {}
    for id,used in pairs(run and run.usedTacticalCards or {}) do
        if used then ids[#ids+1] = tostring(id) end
    end
    table.sort(ids)
    return #ids > 0 and table.concat(ids,", ") or "brak"
end

-- nil przed 7. kolumna (linia w INFO ARENY sie nie pokazuje), potem true/false.
function getArenaSecondChanceUsedFlag()
    if not worldMapScreen or not worldMapScreen.extraLifeNodeId then return nil end
    return worldMapScreen.extraLifeUsed == true
end

function isSecondChanceAvailable()
    if FreeFight and FreeFight.active then return false end
    if developerBossTestActive then return false end
    if not activeMapBattleNodeId then return false end
    return saveManager and saveManager.hasSecondChance and saveManager:hasSecondChance() == true
end

-- Liczba roznych BUILD na klase z logu runu (do ostatniego checkpointu),
-- tak samo jak liczy je plansza ROZWOJ EKIPY.
local function countRunBuildByClass(run)
    local counts, seen = {}, {}
    local log = run and run.cardLog
    local entries = log and log.entries or {}
    local keep = #entries
    local cp = run and run.mapState and run.mapState.cardLogCheckpoint
    if type(cp) == "table" and tonumber(cp.entries) then
        keep = math.min(keep, math.max(0, math.floor(tonumber(cp.entries))))
    end
    for i = 1, keep do
        local e = entries[i]
        if e and e.category == "BUILD" and e.cardId and not seen[e.cardId] then
            local def = BlueCardTestData and BlueCardTestData.cards and BlueCardTestData.cards[e.cardId]
            local cls = def and string.upper(tostring(def.buildClass or "")) or ""
            if cls ~= "" then
                seen[e.cardId] = true
                counts[cls] = (counts[cls] or 0) + 1
            end
        end
    end
    return counts
end

-- GRAJ OD 7. KOLUMNY: przywracamy run po 6. arenie, serduszko jest zuzyte.
-- Najpierw plansza ROZWOJ EKIPY: BUILD zdobyte po 6. arenie migaja i znikaja,
-- po GO mapa: Izzy stoi na zaliczonej 6. arenie i gracz sam wybiera droge.
function useSecondChance()
    local rewindFrom = countRunBuildByClass(saveManager and saveManager.run)
    local snapshot = saveManager and saveManager.takeSecondChance and saveManager:takeSecondChance()
    if not snapshot then
        defeatScreen = nil
        openArenaUnlockReveals(function() openMainMenuAfterDefeat() end)
        return
    end
    if PlaytestStats then PlaytestStats:add("secondChances") end
    snapshot.active = true
    snapshot.mapState = snapshot.mapState or {}
    snapshot.mapState.extraLifeUsed = true
    print("SECOND CHANCE: przywracam stan po 6. arenie, zuzyte TACTICAL: "..describeUsedTactical(snapshot))
    saveManager.run = snapshot
    saveManager:saveRun()

    defeatScreen = nil
    openArenaUnlockReveals(function()
        local function restoreRun()
            resetBattleRunForTeamSelect()
            continueSavedRun()
            -- Izzy stoi na zaliczonej 6. arenie, serduszko znika,
            -- gracz sam wybiera dalsza droge (rozgalezienie).
            -- Plansza cofniecia rozwoju nad mapa (mapa czeka zamrozona pod spodem).
            if StageClearScreen then
                local screen
                screen = StageClearScreen(heroes,izzy,function()
                    local function close()
                        if newCardUnlockScreen == screen then newCardUnlockScreen = nil end
                    end
                    if not startScreenPixelTransition(close,{holdDuration=.18,revealDuration=.68}) then close() end
                end,{},{teamDevelopment=true,rewindFrom=rewindFrom})
                if screen.beginPostParade then screen:beginPostParade() end
                newCardUnlockScreen = screen
            end
        end
        -- Po kartach odblokowan kurtyna juz trwa (jestesmy pod czernia):
        -- wtedy przywracamy run od razu, zamiast czekac na druga kurtyne,
        -- ktora by sie nie uruchomila (Izzy zostawal martwy na arenie).
        if not startScreenPixelTransition(restoreRun) then restoreRun() end
    end)
end


------------------------------------------------
-- SETUP
------------------------------------------------

------------------------------------------------
-- VIEWPORT EDGE SEAL (MODERN / ANDROID)
-- Przy ulamkowej skali ekranu obrazek tla potrafi zostawic 1-2 px
-- jasnej linii na gornej/dolnej (lub bocznej) krawedzi planszy 16:9.
-- Przed zamknieciem viewportu domykamy wszystkie 4 krawedzie
-- czarnym paskiem ok. 3 fizycznych pikseli - zlewa sie z czarnymi
-- pasami ekranu, a ucina prześwit.
------------------------------------------------
function drawViewportEdgeSeal()
    local scaleV = (GAME_SCALE and GAME_SCALE > 0) and GAME_SCALE or 1
    local t = 3 / scaleV
    local W, H = GAME_W or 2560, GAME_H or 1440
    pushStyle()
    rectMode(CORNER)
    noStroke()
    fill(0, 0, 0, 255)
    rect(-60, -60, W + 120, 60 + t)      -- dol
    rect(-60, H - t, W + 120, 60 + t)    -- gora
    rect(-60, -60, 60 + t, H + 120)      -- lewa
    rect(W - t, -60, 60 + t, H + 120)    -- prawa
    popStyle()
end

function installViewportEdgeSeal()
    if _viewportEdgeSealInstalled or type(endGameViewport) ~= "function" then return end
    _viewportEdgeSealInstalled = true
    local originalEnd = endGameViewport
    endGameViewport = function(...)
        drawViewportEdgeSeal()
        return originalEnd(...)
    end
end

-- TLA KART (Android): tlo karty w kratke to ok. 150 prostokatow na karte w
-- kazdej klatce. Na Androidzie rysujemy je raz do obrazka i potem wklejamy.
CARD_BG_STATS = {made = 0, failed = 0}
function installCardBgCache()
    if not IS_MODERN_RUNTIME or type(BattleCardHUD) ~= "table" then return end
    local cache, pending, jobs = {}, {}, {}
    local function keyOf(name, self, a)
        local k = name .. "|" .. tostring(self.CARD_W) .. "x" .. tostring(self.CARD_H)
        if type(a) == "userdata" or type(a) == "table" then
            local ok, r = pcall(function() return a.r .. "," .. a.g .. "," .. a.b .. "," .. a.a end)
            k = k .. "|" .. (ok and r or tostring(a))
        else
            k = k .. "|" .. tostring(a)
        end
        if name == "drawLockedCardBack" then
            k = k .. "|" .. tostring(Localization and Localization.currentLanguage)
        end
        return k
    end
    local function render(job)
        local self, orig, a = job.self, job.orig, job.a
        local W, H = math.floor(self.CARD_W or 260), math.floor(self.CARD_H or 372)
        local rt = image(W, H)
        local prevOv = BAKE_SCALE_OVERRIDE
        setContext(rt)
        background(0, 0, 0, 0)
        pushMatrix()
        resetMatrix()
        pushStyle()
        BAKE_SCALE_OVERRIDE = 1
        local ok, err = pcall(orig, self, a)
        BAKE_SCALE_OVERRIDE = prevOv
        popStyle()
        popMatrix()
        setContext()
        if not ok then error(err) end
        return rt, W, H
    end
    function processCardBgQueue(limit)
        local n = 0
        while #jobs > 0 and n < (limit or 2) do
            local job = table.remove(jobs, 1)
            local ok, rt, W, H = pcall(render, job)
            if ok and rt then
                cache[job.key] = {rt = rt, w = W, h = H}
                CARD_BG_STATS.made = CARD_BG_STATS.made + 1
            else
                cache[job.key] = false
                CARD_BG_STATS.failed = CARD_BG_STATS.failed + 1
            end
            pending[job.key] = nil
            n = n + 1
        end
    end
    local names = {"drawProceduralHeroBackground", "drawTacticalProceduralBackground", "drawBuildProceduralBackground",
        "drawFreeProceduralBackground", "drawArenaRareBackground", "drawLockedCardBack"}
    for _, name in ipairs(names) do
        local orig = BattleCardHUD[name]
        if type(orig) == "function" then
            BattleCardHUD[name] = function(self, a, ...)
                local key = keyOf(name, self, a)
                local e = cache[key]
                if e then
                    pushStyle()
                    spriteMode(CORNER)
                    tint(255, 255, 255, 255)
                    local draw = SPRITE_RAW or sprite
                    draw(e.rt, 0, 0, self.CARD_W or e.w, self.CARD_H or e.h)
                    popStyle()
                    return
                end
                if e == nil and not pending[key] then
                    pending[key] = true
                    jobs[#jobs + 1] = {key = key, self = self, orig = orig, a = a}
                end
                return orig(self, a, ...)
            end
        end
    end
    pcall(installIconCache)
end

-- IKONY KART (DMG, serce, zegar, BUILD...) rysowane z setek kwadracikow:
-- rysujemy raz do obrazka, potem wklejamy.
ICON_STATS = {made = 0, failed = 0}
function installIconCache()
    if type(BattleCardHUD) ~= "table" then return end
    local cache, pending, jobs = {}, {}, {}
    local function argKey(v)
        if type(v) == "userdata" or type(v) == "table" then
            local ok, r = pcall(function() return v.r .. "," .. v.g .. "," .. v.b .. "," .. v.a end)
            if ok then return r end
        end
        return tostring(v)
    end
    -- nazwa, pozycja cx w argumentach, pozycja skali
    local specs = {
        {"drawArenaDmgIcon", 1, 3}, {"drawArenaTimerIcon", 1, 3}, {"drawArenaSupportIcon", 1, 3},
        {"drawArenaHeartIcon", 1, 3}, {"drawFreeLetterIcon", 2, 5}, {"drawFreeBinIcon", 1, 3},
        {"drawFreeCardIcon", 1, 3}, {"drawBuildBleedIcon", 1, 3}, {"drawBuildRespectIcon", 1, 3},
        {"drawBuildOverkillIcon", 1, 3},
    }
    function processIconQueue(limit)
        local n = 0
        while #jobs > 0 and n < (limit or 3) do
            local job = table.remove(jobs, 1)
            local ok, rt = pcall(function()
                local B = job.B
                local AB = ALIGN_ALL_COPIES and ALIGN16(B) or B
                local rt = image(AB, AB)
                local args = {}
                for k = 1, job.n do args[k] = job.args[k] end
                args[job.ci], args[job.ci + 1] = B * 0.5, B * 0.5
                local prevOv = BAKE_SCALE_OVERRIDE
                setContext(rt)
                background(0, 0, 0, 0)
                pushMatrix()
                resetMatrix()
                pushStyle()
                if AB ~= B then scale(AB / B, AB / B) end
                BAKE_SCALE_OVERRIDE = 1
                local ok2, err = pcall(job.orig, job.self, table.unpack(args, 1, job.n))
                BAKE_SCALE_OVERRIDE = prevOv
                popStyle()
                popMatrix()
                setContext()
                if not ok2 then error(err) end
                return rt
            end)
            if ok and rt then
                if EDGE_APPLY_SAMPLER then EDGE_APPLY_SAMPLER(rt) end
                cache[job.key] = {rt = rt, B = job.B}
                ICON_STATS.made = ICON_STATS.made + 1
            else
                cache[job.key] = false
                ICON_STATS.failed = ICON_STATS.failed + 1
            end
            pending[job.key] = nil
            n = n + 1
        end
    end
    for _, sp in ipairs(specs) do
        local name, ci, si = sp[1], sp[2], sp[3]
        local orig = BattleCardHUD[name]
        if type(orig) == "function" then
            BattleCardHUD[name] = function(self, ...)
                local n = select("#", ...)
                local args = {...}
                local cx, cy = args[ci], args[ci + 1]
                if type(cx) ~= "number" or type(cy) ~= "number" then return orig(self, ...) end
                local parts = {name}
                for k = 1, math.max(n, si) do
                    if k ~= ci and k ~= ci + 1 then parts[#parts + 1] = argKey(args[k]) end
                end
                local key = table.concat(parts, "|")
                local e = cache[key]
                if e then
                    pushStyle()
                    spriteMode(CORNER)
                    tint(255, 255, 255, 255)
                    local draw = SPRITE_RAW or sprite
                    draw(e.rt, cx - e.B * 0.5, cy - e.B * 0.5, e.B, e.B)
                    popStyle()
                    return
                end
                if e == nil and not pending[key] then
                    pending[key] = true
                    local s = tonumber(args[si]) or 1
                    jobs[#jobs + 1] = {key = key, self = self, orig = orig, args = args,
                        n = math.max(n, si), ci = ci, B = math.max(16, math.ceil(300 * s))}
                end
                return orig(self, ...)
            end
        end
    end
end

-- SKALA RYSOWANIA (Android, v21): gra sledzi biezaca skale z pushMatrix /
-- popMatrix / resetMatrix / scale, zeby gotowe karty powstawaly w takim
-- rozmiarze, w jakim karta jest na ekranie (bez zmniejszania = bez
-- schodkow i kresek na brzegach).
MATRIX_SCALE = 1
local MST_STACK, MST_N = {}, 0
function resetMatrixScaleTracker() MATRIX_SCALE = 1; MST_N = 0 end
function installMatrixScaleTracker()
    if not IS_MODERN_RUNTIME or _G.__matrixScaleTracker then return end
    _G.__matrixScaleTracker = true
    local rPush, rPop, rReset, rScale = pushMatrix, popMatrix, resetMatrix, scale
    pushMatrix = function(...)
        MST_N = MST_N + 1
        MST_STACK[MST_N] = MATRIX_SCALE
        return rPush(...)
    end
    popMatrix = function(...)
        if MST_N > 0 then
            MATRIX_SCALE = MST_STACK[MST_N]
            MST_N = MST_N - 1
        end
        return rPop(...)
    end
    resetMatrix = function(...)
        MATRIX_SCALE = 1
        return rReset(...)
    end
    scale = function(...)
        local x, y = ...
        if type(x) == "number" then
            local s = x
            if type(y) == "number" then s = math.sqrt(math.abs(x * y)) end
            MATRIX_SCALE = MATRIX_SCALE * math.abs(s)
        end
        return rScale(...)
    end
end

-- KARTY JAKO GOTOWE OBRAZKI (Android, v20/v21): twarz karty (tlo, postac,
-- liczby, napisy, ikony) rysowana raz do obrazka i potem wklejana jednym
-- rysowaniem. Klucz: karta + koszt RESPECT + jezyk + statystyki HERO
-- na zywo (po wzmocnieniach) + rozmiar na ekranie.
-- v21: obrazek w rozmiarze ekranowym (2 tekstele na punkt ekranu),
-- zapas wokol karty 10 zamiast 24, w czasie pulsowania liczb karta
-- rysowana normalnie (bez obrazka). Przygaszenie, odliczanie i blokada
-- rysuje gra nad obrazkiem, jak dotad.
CARD_FACE_STATS = {made = 0, failed = 0, live = 0, hit = 0, on = true, err = nil, test = "-"}
function installCardFaceCache()
    if not IS_MODERN_RUNTIME or type(BattleCardHUD) ~= "table" or _G.__cardFaceCache then return end
    _G.__cardFaceCache = true
    local W0, H0 = BattleCardHUD.CARD_W or 260, BattleCardHUD.CARD_H or 372
    local PADC = 10
    local MAX, REFRESH = 90, 240
    local cache, pending, jobs, grave, lastOf = {}, {}, {}, {}, {}
    local count, frame, tested = 0, 0, false
    local log2 = math.log(2)
    local function lang() return (Localization and Localization.currentLanguage) or "PL" end
    -- rozmiar obrazka: tekstele na jednostke karty, schodkami co ok. 26%
    local function bucket()
        local k = (MATRIX_SCALE or 1) * 2
        if k ~= k or k <= 0 then k = 1 end
        k = math.max(0.12, math.min(1.0, k))
        local e = math.ceil(math.log(k) / log2 * 3) / 3
        return math.min(1.0, 2 ^ e)
    end
    local function pulsing(self, heroId)
        local a = self.heroHPPulseTimers and self.heroHPPulseTimers[heroId]
        local b = self.heroDamagePulseTimers and self.heroDamagePulseTimers[heroId]
        return (a and a > 0) or (b and b > 0)
    end
    local function heroKey(self, heroId)
        local h = HeroCardTestData and HeroCardTestData.getHero and HeroCardTestData.getHero(heroId)
        if not h then return nil end
        if pulsing(self, h.id or heroId) then return nil end
        local cost = getHeroRespectCost and getHeroRespectCost(heroId) or h.respect
        local dmg, hp = h.damage, h.maxHP
        if self.getLiveHeroTotalDamageDisplay then dmg = self:getLiveHeroTotalDamageDisplay(h) end
        if self.getLiveHeroMaxHPDisplay then hp = self:getLiveHeroMaxHPDisplay(h) end
        return "H|" .. tostring(heroId) .. "|" .. tostring(cost) .. "|" .. lang() .. "|" .. tostring(dmg)
            .. "|" .. tostring(h.damageText) .. "|" .. tostring(hp) .. "|" .. tostring(h.health)
            .. "|" .. tostring(h.displayName)
    end
    local function blueKey(self, cardId)
        if type(cardId) == "table" then cardId = cardId.id end
        if cardId == nil then return nil end
        return "B|" .. tostring(cardId) .. "|" .. lang()
    end
    local function textTest()
        -- czy napis silnika trafia do obrazka (tylko informacja w liczniku)
        local ok, res = pcall(function()
            local t = image(64, 32)
            setContext(t)
            background(0, 0, 0, 0)
            pushStyle()
            fill(255, 255, 255, 255); fontSize(26); textMode(CENTER)
            text("88", 32, 16)
            popStyle()
            setContext()
            for xx = 6, 58, 4 do
                for yy = 4, 28, 3 do
                    local _, _, _, a = t:get(xx, yy)
                    if a and a > 0 then return "ok" end
                end
            end
            return "pusty"
        end)
        CARD_FACE_STATS.test = ok and res or "?"
    end
    function processCardFaceQueue(limit)
        frame = frame + 1
        if not tested then tested = true; textTest() end
        local n = 0
        while #jobs > 0 and n < (limit or 2) do
            local job = table.remove(jobs, 1)
            pending[job.key] = nil
            -- w czasie pulsowania nie zapisujemy (puls trafilby do obrazka)
            if job.hero and pulsing(job.self, job.id) then
                n = n + 1
            else
                local kb = job.kb
                local Wp = math.max(8, math.ceil((W0 + 2 * PADC) * kb))
                local Hp = math.max(8, math.ceil((H0 + 2 * PADC) * kb))
                if ALIGN_ALL_COPIES then Wp, Hp = ALIGN16(Wp), ALIGN16(Hp) end
                local prevOv = BAKE_SCALE_OVERRIDE
                local ok, rt = pcall(function()
                    local rt = image(Wp, Hp)
                    setContext(rt)
                    background(0, 0, 0, 0)
                    pushMatrix()
                    resetMatrix()
                    pushStyle()
                    scale(Wp / (W0 + 2 * PADC), Hp / (H0 + 2 * PADC))
                    translate(PADC, PADC)
                    BAKE_SCALE_OVERRIDE = kb
                    CARD_FACE_RENDERING = true
                    local ok2, err = pcall(job.orig, job.self, job.id, table.unpack(job.args, 1, job.n))
                    CARD_FACE_RENDERING = false
                    BAKE_SCALE_OVERRIDE = prevOv
                    popStyle()
                    popMatrix()
                    setContext()
                    if not ok2 then error(err) end
                    return rt
                end)
                CARD_FACE_RENDERING = false
                BAKE_SCALE_OVERRIDE = prevOv
                if ok and rt then
                    if EDGE_APPLY_SAMPLER then EDGE_APPLY_SAMPLER(rt) end
                    local old = cache[job.key]
                    if old and old.rt then grave[#grave + 1] = {rt = old.rt, f = frame}
                    else count = count + 1 end
                    local e = {rt = rt, made = frame, last = frame}
                    cache[job.key] = e
                    lastOf[job.base] = e
                    CARD_FACE_STATS.made = CARD_FACE_STATS.made + 1
                else
                    if not (cache[job.key] and cache[job.key].rt) then cache[job.key] = false end
                    CARD_FACE_STATS.failed = CARD_FACE_STATS.failed + 1
                    CARD_FACE_STATS.err = tostring(rt):gsub("^.-:%d+: ", ""):sub(1, 40)
                end
                n = n + 1
            end
        end
        -- limit: najdawniej uzywane karty usuwane (zwolnienie po kilku klatkach)
        if count > MAX then
            local list = {}
            for k, e in pairs(cache) do if e and e.rt then list[#list + 1] = {k, e.last} end end
            table.sort(list, function(a, b) return a[2] < b[2] end)
            for j = 1, math.min(#list, count - MAX + 10) do
                local k = list[j][1]
                local e = cache[k]
                grave[#grave + 1] = {rt = e.rt, f = frame}
                for b, le in pairs(lastOf) do if le == e then lastOf[b] = nil end end
                cache[k] = nil
                count = count - 1
            end
        end
        local keep = {}
        for _, g in ipairs(grave) do if frame - g.f < 8 then keep[#keep + 1] = g end end
        grave = keep
        CARD_FACE_STATS.live = count
    end
    local function drawEntry(e)
        local pm = spriteMode()
        spriteMode(CORNER)
        local draw = SPRITE_RAW or sprite
        draw(e.rt, -PADC, -PADC, W0 + 2 * PADC, H0 + 2 * PADC)
        spriteMode(pm)
        CARD_FACE_STATS.hit = CARD_FACE_STATS.hit + 1
    end
    local function wrap(name, keyFn, isHero)
        local orig = BattleCardHUD[name]
        if type(orig) ~= "function" then return end
        BattleCardHUD[name] = function(self, id, ...)
            if not CARD_FACE_STATS.on or CARD_FACE_RENDERING then return orig(self, id, ...) end
            local okK, base = pcall(keyFn, self, id)
            if not okK or not base then return orig(self, id, ...) end
            local kb = bucket()
            local key = base .. "|" .. kb
            local e = cache[key]
            if e and e.rt then
                e.last = frame
                if frame - e.made > REFRESH and not pending[key] then
                    pending[key] = true
                    jobs[#jobs + 1] = {key = key, base = base, kb = kb, hero = isHero, self = self,
                        orig = orig, id = id, args = {...}, n = select("#", ...)}
                end
                return drawEntry(e)
            end
            if e == nil and not pending[key] then
                pending[key] = true
                jobs[#jobs + 1] = {key = key, base = base, kb = kb, hero = isHero, self = self,
                    orig = orig, id = id, args = {...}, n = select("#", ...)}
            end
            -- inny rozmiar tej samej karty juz gotowy: na chwile zamiast oryginalu
            local alt = lastOf[base]
            if alt and alt.rt then
                alt.last = frame
                return drawEntry(alt)
            end
            return orig(self, id, ...)
        end
    end
    wrap("drawHeroCardFace", heroKey, true)
    wrap("drawBlueCardFace", blueKey, false)
    -- v23: rewers karty (prostokat i napisy) tez jako gotowy obrazek
    wrap("drawLockedCardBack", function(self, showLogo)
        return "LB|" .. tostring(showLogo ~= false) .. "|" .. lang()
    end, false)
end

-- HUD WALKI JAKO GOTOWE OBRAZKI (Android, v22): tablice RESPECT / CARDS /
-- WAVE, pola MENU / IZZY / DECK i pasek zycia Izzy rysowane raz do obrazka.
-- Nowy obrazek powstaje, gdy zmieni sie liczba, zycie albo jezyk. W czasie
-- pulsowania liczb / zycia rysowany jest oryginal, wiec puls jest widoczny.
HUD_CACHE_STATS = {live = 0, made = 0, hit = 0}
HUD_RENDERING = false
function installHudCache()
    if not IS_MODERN_RUNTIME or _G.__hudCache then return end
    if type(StageHUD) ~= "table" and type(RespectHUD) ~= "table" then return end
    _G.__hudCache = true
    local cache, pending, jobs, grave = {}, {}, {}, {}
    local count, frame = 0, 0
    local MAX, REFRESH, M = 40, 600, 6
    local log2 = math.log(2)
    local function lang() return (Localization and Localization.currentLanguage) or "PL" end
    local function bucket()
        local k = MATRIX_SCALE or 1
        if k ~= k or k <= 0 then k = 1 end
        k = math.max(0.12, math.min(1.0, k))
        local e = math.ceil(math.log(k) / log2 * 3) / 3
        return math.min(1.0, 2 ^ e)
    end
    local function drawEntry(e)
        pushStyle()
        spriteMode(CORNER)
        noTint()
        local draw = SPRITE_RAW or sprite
        draw(e.rt, e.x, e.y, e.w, e.h)
        popStyle()
        HUD_CACHE_STATS.hit = HUD_CACHE_STATS.hit + 1
    end
    function processHudQueue(limit)
        frame = frame + 1
        local n = 0
        while #jobs > 0 and n < (limit or 2) do
            local job = table.remove(jobs, 1)
            pending[job.key] = nil
            n = n + 1
            -- stan mogl sie zmienic od zgloszenia: klucz liczony jeszcze raz
            local okK, base = pcall(job.keyFn, job.self, table.unpack(job.args, 1, job.n))
            if okK and base and base .. "|" .. job.kb == job.key then
                local x0, y0, w, h = job.x, job.y, job.w, job.h
                local AW, AH = math.max(8, math.ceil(w * job.kb)), math.max(8, math.ceil(h * job.kb))
                if ALIGN_ALL_COPIES then AW, AH = ALIGN16(AW), ALIGN16(AH) end
                local prevOv = BAKE_SCALE_OVERRIDE
                local ok, rt = pcall(function()
                    local rt = image(AW, AH)
                    setContext(rt)
                    background(0, 0, 0, 0)
                    pushMatrix()
                    resetMatrix()
                    pushStyle()
                    scale(AW / w, AH / h)
                    translate(-x0, -y0)
                    BAKE_SCALE_OVERRIDE = job.kb
                    HUD_RENDERING = true
                    local ok2, err = pcall(job.render, job.self, table.unpack(job.args, 1, job.n))
                    HUD_RENDERING = false
                    BAKE_SCALE_OVERRIDE = prevOv
                    popStyle()
                    popMatrix()
                    setContext()
                    if not ok2 then error(err) end
                    return rt
                end)
                HUD_RENDERING = false
                BAKE_SCALE_OVERRIDE = prevOv
                if ok and rt then
                    local old = cache[job.key]
                    if old and old.rt then grave[#grave + 1] = {rt = old.rt, f = frame}
                    else count = count + 1 end
                    cache[job.key] = {rt = rt, x = x0, y = y0, w = w, h = h, made = frame, last = frame}
                    HUD_CACHE_STATS.made = HUD_CACHE_STATS.made + 1
                else
                    cache[job.key] = false
                end
            end
        end
        if count > MAX then
            local list = {}
            for k, e in pairs(cache) do if e and e.rt then list[#list + 1] = {k, e.last} end end
            table.sort(list, function(a, b) return a[2] < b[2] end)
            for j = 1, math.min(#list, count - MAX + 10) do
                local k = list[j][1]
                grave[#grave + 1] = {rt = cache[k].rt, f = frame}
                cache[k] = nil
                count = count - 1
            end
        end
        local keep = {}
        for _, g in ipairs(grave) do if frame - g.f < 8 then keep[#keep + 1] = g end end
        grave = keep
        HUD_CACHE_STATS.live = count
    end
    -- keyFn(self, ...) -> klucz albo nil (nil = rysuj na zywo)
    -- rectFn(self, ...) -> x, y, w, h obszaru w ukladzie gry
    -- after(self, ...) -> rysowane na zywo po obrazku (np. lecace liczby)
    local function wrap(T, name, keyFn, rectFn, render, after)
        if type(T) ~= "table" then return end
        local orig = T[name]
        if type(orig) ~= "function" then return end
        render = render or orig
        T[name] = function(self, ...)
            if HUD_RENDERING or not HUD_CACHE_STATS.on then return orig(self, ...) end
            local okK, base = pcall(keyFn, self, ...)
            if not okK or not base then return orig(self, ...) end
            local kb = bucket()
            local key = base .. "|" .. kb
            local e = cache[key]
            if e and e.rt then
                e.last = frame
                drawEntry(e)
                if after then after(self, ...) end
                return
            end
            if e == nil and not pending[key] then
                local okR, x, y, w, h = pcall(rectFn, self, ...)
                if okR and x and w and w > 0 and h > 0 then
                    pending[key] = true
                    jobs[#jobs + 1] = {key = key, kb = kb, self = self, keyFn = keyFn, render = render,
                        args = {...}, n = select("#", ...), x = x - M, y = y - M, w = w + 2 * M, h = h + 2 * M}
                end
            end
            return orig(self, ...)
        end
    end
    local function yTop(hTop) return (GAME_H or 1440) - hTop end
    local function box(left, right, topH, bottomH)
        local y0 = yTop(math.max(topH, bottomH))
        local y1 = yTop(math.min(topH, bottomH))
        return math.min(left, right), y0, math.abs(right - left), y1 - y0
    end
    if type(StageHUD) == "table" then
        wrap(StageHUD, "drawIzzyLabels",
            function(self) return "IL|" .. lang() end,
            function(self)
                local x0 = math.min(self.menuLeft, self.izzyLabelLeft)
                local x1 = math.max(self.menuRight, self.izzyLabelRight)
                return box(x0, x1, math.min(self.menuTopH, self.izzyLabelTopH),
                    math.max(self.menuBottomH, self.izzyLabelBottomH))
            end)
        wrap(StageHUD, "drawDeckLabel",
            function(self) return "DL" end,
            function(self) return box(self.deckLabelLeft, self.deckLabelRight, self.deckLabelTopH, self.deckLabelBottomH) end)
        wrap(StageHUD, "drawIzzyLife",
            function(self, izzyUnit)
                if (self.izzyLifePulseTimer or 0) > 0 then return nil end
                return "LIFE|" .. tostring(self:getIzzyLivingSegments(izzyUnit))
            end,
            function(self)
                local totalW = self.izzyLifeCount * self.izzyLifeW + (self.izzyLifeCount - 1) * self.izzyLifeGap
                local cy = yTop((self.izzyLifeTopH + self.izzyLifeBottomH) * 0.5)
                return self.izzyLifeFirstLeft - 4, cy - self.izzyLifeH * 0.5 - 4, totalW + 8, self.izzyLifeH + 8
            end)
        local function boardRect(self, cx, ch)
            return cx - self.universalBoardW * 0.5, yTop(ch) - self.universalBoardH * 0.5,
                self.universalBoardW, self.universalBoardH
        end
        wrap(StageHUD, "drawUniversalBoard",
            function(self, cx, ch, title) return "UB|" .. tostring(cx) .. "|" .. tostring(ch) .. "|" .. tostring(title) end,
            boardRect)
        wrap(StageHUD, "drawCardsBoard",
            function(self, dm)
                if (self.cardsUsedPulseTimer or 0) > 0 then return nil end
                local d, u = 0, 0
                if dm then d = dm:getHeroDrawPileCount(); u = dm:getHeroDiscardCount() end
                return "CB|" .. tostring(d) .. "|" .. tostring(u) .. "|" .. lang()
            end,
            function(self) return boardRect(self, self.cardsBoardCenterX, self.universalBoardCenterH) end)
        -- procent bramy: rozmiar napisu liczony raz dla danego tekstu
        local origPct = StageHUD.getPercentFontSize
        if type(origPct) == "function" then
            local memo = {}
            StageHUD.getPercentFontSize = function(self, t)
                local k = tostring(t)
                local v = memo[k]
                if not v then v = origPct(self, t); memo[k] = v end
                return v
            end
        end
    end
    if type(RespectHUD) == "table" and type(RespectHUD.draw) == "function" then
        RespectHUD.__hudOrigDraw = RespectHUD.draw
        local noop = function() end
        local function flying(self)
            self:drawFlyingCosts()
            self:drawFlyingGains()
            self:drawFlyingMaxBonuses()
        end
        wrap(RespectHUD, "draw",
            function(self)
                if (self.numberPulse or 0) > 0 or (self.maxNumberPulse or 0) > 0 then return nil end
                return "RS|" .. tostring(math.floor((respect or 0) + 0.001)) .. "|"
                    .. tostring(math.floor((respectMax or 0) + 0.001)) .. "|" .. lang()
            end,
            function(self)
                return self.boardLeft, (GAME_H or 1440) - self.boardBottomH, self.boardW, self.boardH
            end,
            function(self)
                -- do obrazka bez lecacych liczb
                local a, b, c = rawget(self, "drawFlyingCosts"), rawget(self, "drawFlyingGains"), rawget(self, "drawFlyingMaxBonuses")
                self.drawFlyingCosts, self.drawFlyingGains, self.drawFlyingMaxBonuses = noop, noop, noop
                local ok, err = pcall(RespectHUD.__hudOrigDraw, self)
                self.drawFlyingCosts, self.drawFlyingGains, self.drawFlyingMaxBonuses = a, b, c
                if not ok then error(err) end
            end,
            flying)
    end
    HUD_CACHE_STATS.on = true
end

-- SZYBSZE KLASY (Android, v21): w silniku Androida kazda podklasa (np.
-- postacie dziedziczace po Unit) szuka brakujacego pola przez funkcje Lua
-- (middleclass). Kazda podklasa dostaje wszystkie metody rodzica u siebie
-- i zwykla tabele zamiast funkcji - wynik ten sam, odczyt szybszy.
CLASS_FLAT_STATS = {n = 0}
function installClassFlatten()
    if not IS_MODERN_RUNTIME or _G.__classFlat then return end
    _G.__classFlat = true
    local seen = {}
    local function flat(c)
        if type(c) ~= "table" or seen[c] then return end
        seen[c] = true
        local dict = rawget(c, "__instanceDict")
        if type(dict) ~= "table" then return end
        if type(rawget(dict, "__index")) == "function" then
            local sup = rawget(c, "super")
            local guard = 0
            while type(sup) == "table" and guard < 20 do
                local sd = rawget(sup, "__instanceDict")
                if type(sd) == "table" then
                    for k, v in pairs(sd) do
                        if k ~= "__index" and rawget(dict, k) == nil then rawset(dict, k, v) end
                    end
                end
                sup = rawget(sup, "super")
                guard = guard + 1
            end
            rawset(dict, "__index", dict)
            CLASS_FLAT_STATS.n = CLASS_FLAT_STATS.n + 1
        end
        local subs = rawget(c, "subclasses")
        if type(subs) == "table" then
            for sc in pairs(subs) do flat(sc) end
        end
    end
    -- najpierw rodzice (wtedy podklasa kopiuje juz splaszczonego rodzica)
    local list = {}
    for _, v in pairs(_G) do
        if type(v) == "table" and type(rawget(v, "__instanceDict")) == "table" then list[#list + 1] = v end
    end
    local function depth(c)
        local d, s = 0, rawget(c, "super")
        while type(s) == "table" and d < 20 do d = d + 1; s = rawget(s, "super") end
        return d
    end
    table.sort(list, function(a, b) return depth(a) < depth(b) end)
    for _, c in ipairs(list) do flat(c) end
end

-- PLAMY KRWI (Android, v20): rozmiar plamy z informacji o obrazku, gdy
-- spriteSize nie poda rozmiaru (inaczej plama ma 0x0 i jej nie widac).
-- Skala bez zmian: PNG x EFFECT_VISUAL_SCALE (2.0) jak w oryginale.
BLOOD_STATS = {n = 0, w = 0, h = 0}
function installGroundBloodFix()
    if not IS_MODERN_RUNTIME or type(GroundBlood) ~= "table" or _G.__bloodFix then return end
    _G.__bloodFix = true
    local orig = GroundBlood.getRenderedSize
    GroundBlood.getRenderedSize = function(self, img)
        local w, h = 0, 0
        if orig then w, h = orig(self, img) end
        if (not w or w <= 0) and img and SPRITE_BAKE_INFO then
            local ok, inf = pcall(SPRITE_BAKE_INFO, img)
            if ok and inf and inf.w then
                local sc = self.visualScale or 2.00
                w, h = inf.w * sc, inf.h * sc
            end
        end
        BLOOD_STATS.w, BLOOD_STATS.h = math.floor(w or 0), math.floor(h or 0)
        return w or 0, h or 0
    end
    -- v23: deszcz wylaczony na Androidzie (dodatek, kosztowal ok. 105 linii na klatke)
    if type(RainLayer) == "table" then
        RainLayer.update = function() end
        RainLayer.draw = function() end
    end
    -- v24: zgasle piksele usuwane jednym przejsciem (bez przesuwania listy
    -- przy kazdym usunieciu). Ruch i znikanie dokladnie jak w oryginale.
    local origDustUpd = GroundBlood.updateDustParticles
    if type(origDustUpd) == "function" then
        local sin, max = math.sin, math.max
        GroundBlood.updateDustParticles = function(self, dt)
            local list = self.dustParticles
            if not list then return end
            local j, n = 0, #list
            for i = 1, n do
                local p = list[i]
                p.life = (p.life or 0) + dt
                if p.life < (p.maxLife or .5) then
                    p.vy = (p.vy or 0) + (p.gravity or 0) * dt
                    p.x = (p.x or 0) + (p.vx or 0) * dt
                    local q = p.life / max(.001, p.maxLife or .5)
                    if p.kind == "ambient" then
                        p.y = (p.y or 0) + (p.vy or 0) * dt + sin((p.life or 0) * 2.1 + (p.x or 0) * 0.006) * 2.2 * dt
                        local fadeIn = math.min(1, q / 0.18)
                        local fadeOut = math.min(1, (1 - q) / 0.30)
                        p.drawAlpha = (p.alpha or 45) * max(0, math.min(fadeIn, fadeOut))
                    else
                        p.y = (p.y or 0) + (p.vy or 0) * dt
                        p.drawAlpha = (p.alpha or 120) * max(0, 1 - q)
                    end
                    j = j + 1
                    list[j] = p
                end
            end
            for i = n, j + 1, -1 do list[i] = nil end
        end
    end
    -- v23: piksele spod nog - o polowe mniej
    local origFoot = GroundBlood.spawnFootDust
    if type(origFoot) == "function" then
        local flip = false
        GroundBlood.spawnFootDust = function(self, ...)
            self.maxDustParticles = 70
            flip = not flip
            if flip then return origFoot(self, ...) end
        end
    end
    -- v23: piksele (piasek, krew) rysowane jedna siatka zamiast kazdy osobno.
    -- Ten sam wyglad: kwadraty wysrodkowane, pozycje zaokraglone, te same
    -- kolory (przez te sama korekte co zabarwienie obrazkow).
    local conv = COLOR_CONV or function(r, g, b) return r, g, b end
    local white
    local pool = {}
    local function whiteTex()
        if white == nil then
            white = false
            pcall(function()
                local t = image(4, 4)
                setContext(t); background(255, 255, 255, 255); setContext()
                white = t
            end)
        end
        return white or nil
    end
    -- v26: siatka pikseli bez nowych punktow co klatke. Najpierw prostokaty
    -- siatki (addRect/setRect/setRectColor) - obiekty zostaja w siatce;
    -- gdy silnik ich nie ma: stare tablice punktow uzywane ponownie.
    local uvC
    local RECT_API = nil  -- nil = nieznane, true/false po pierwszej probie
    local function drawRects(e, list, rectOf)
        local m = e.m
        if not e.rectInit then
            e.rectInit = true; e.nr = 0
            pcall(function() m.vertices = {} end)
        end
        local n = 0
        for _, p in ipairs(list) do
            local x, y, w, h, r, g, b, a = rectOf(p)
            if w and w > 0 and h > 0 and a > 0 then
                n = n + 1
                local cr, cg, cb = conv(r, g, b)
                if n > e.nr then
                    m:addRect(x, y, w, h)
                    m:setRectTex(n, 0.375, 0.375, 0.25, 0.25)
                    e.nr = n
                else
                    m:setRect(n, x, y, w, h)
                end
                m:setRectColor(n, cr, cg, cb, a)
            end
        end
        -- nadmiarowe prostokaty z poprzednich klatek: zerowy rozmiar
        local used = e.used or 0
        for k = n + 1, used do m:setRect(k, -9999, -9999, 0, 0) end
        e.used = n
        if n > 0 then m:draw() end
        return n
    end
    local function drawArrays(e, list, rectOf)
        uvC = uvC or vec2(0.5, 0.5)
        local V, C, T = e.V, e.C, e.T
        if not V then V, C, T = {}, {}, {}; e.V, e.C, e.T = V, C, T end
        local cc = e.cc or {}; e.cc = cc
        local n = 0
        for _, p in ipairs(list) do
            local x, y, w, h, r, g, b, a = rectOf(p)
            if w and w > 0 and h > 0 and a > 0 then
                local x0, y0 = x - w * 0.5, y - h * 0.5
                local x1, y1 = x0 + w, y0 + h
                local key = r * 16777216 + g * 65536 + b * 256 + a
                local c = cc[key]
                if not c then
                    local cr, cg, cb = conv(r, g, b)
                    c = color(cr, cg, cb, a); cc[key] = c
                    e.ccn = (e.ccn or 0) + 1
                    if e.ccn > 512 then e.cc = {}; e.ccn = 0; cc = e.cc end
                end
                local a0, a1, a2, a3 = vec2(x0, y0), vec2(x1, y0), vec2(x1, y1), vec2(x0, y1)
                V[n + 1], V[n + 2], V[n + 3], V[n + 4], V[n + 5], V[n + 6] = a0, a1, a2, a0, a2, a3
                for k = 1, 6 do C[n + k] = c; T[n + k] = uvC end
                n = n + 6
            end
        end
        for k = n + 1, (e.alen or 0) do V[k], C[k], T[k] = nil, nil, nil end
        e.alen = n
        if n == 0 then return 0 end
        local m = e.m
        m.vertices = V
        m.texCoords = T
        m.colors = C
        m:draw()
        return n / 6
    end
    local function batchDraw(key, list, rectOf)
        local tex = whiteTex()
        if not tex then return false end
        local fno = ANDROID_FRAME_NO or 0
        local slot = pool[key]
        if not slot then slot = {frame = -1, i = 0, list = {}}; pool[key] = slot end
        if slot.frame ~= fno then slot.frame = fno; slot.i = 0 end
        slot.i = slot.i + 1
        local e = slot.list[slot.i]
        if not e then e = {m = mesh()}; e.m.texture = tex; slot.list[slot.i] = e end
        local n
        if RECT_API ~= false then
            local ok, res = pcall(drawRects, e, list, rectOf)
            if ok then
                RECT_API = true; n = res
                BLOOD_STATS.api = "prostokaty"
            else
                RECT_API = false
                BLOOD_STATS.api = "tablice (" .. tostring(res):gsub("^.-:%d+: ", ""):sub(1, 24) .. ")"
                -- swieza siatka dla tablic
                e = {m = mesh()}; e.m.texture = tex; slot.list[slot.i] = e
            end
        end
        if RECT_API == false then n = drawArrays(e, list, rectOf) end
        BLOOD_STATS.bat = (BLOOD_STATS.bat or 0) + (n or 0)
        return true
    end
    PIXEL_BATCH = batchDraw
    local EVS = function() return EFFECT_VISUAL_SCALE or 2 end
    local floor = math.floor
    local origDust = GroundBlood.drawDustParticles
    if type(origDust) == "function" then
        local function dustRect(p)
            local s
            if p.kind == "ambient" then s = (p.size or 2) * EVS() * 0.75
            else s = (p.size or 3) * EVS() * 1.50 end
            return floor((p.x or 0) + .5), floor((p.y or 0) + .5), s, s,
                p.r or 176, p.g or 139, p.b or 79, floor(p.drawAlpha or p.alpha or 100)
        end
        GroundBlood.drawDustParticles = function(self)
            if not self.dustParticles or #self.dustParticles == 0 then return end
            local ok, done = pcall(batchDraw, "dust", self.dustParticles, dustRect)
            if ok and done then return end
            return origDust(self)
        end
    end
    local origPart = GroundBlood.drawParticles
    if type(origPart) == "function" then
        local function partRect(p)
            local lifeRatio = math.min(1, (p.life or 0) / math.max(0.001, p.maxLife or 1))
            local sh = p.shrink and (1.0 - lifeRatio * 0.42) or 1.0
            local w, h
            if p.kind == "bleedStreak" then
                w, h = (p.widthPx or 40) * sh, (p.heightPx or 8) * sh
            else
                if p.sizePx then w = p.sizePx * sh else w = (p.size or 3) * EVS() * 1.50 * sh end
                h = w
            end
            return floor(p.x + 0.5), floor(p.y + 0.5), w, h,
                p.r or 150, p.g or 8, p.b or 8, p.alpha or 255
        end
        GroundBlood.drawParticles = function(self)
            if not self.particles or #self.particles == 0 then return end
            local ok, done = pcall(batchDraw, "part", self.particles, partRect)
            if ok and done then return end
            return origPart(self)
        end
    end
end

-- v26 (Android): PRZELACZNIK WARSTW - szukanie zrodla ramek. Dotkniecie
-- "WARSTWA" obok FPS przelacza: 1 wszystko, 2 bez kopii, 3 bez siatki,
-- 4 bez kopii i siatki, 5 bez plotow, 6 bez krwi i pikseli, 7 bez kart i HUD.
WARSTWA = 1
WARSTWA_NAMES = {
    "wszystko widoczne",
    "obrazki bez kopii (oryginal przez siatke)",
    "obrazki bez siatki (sprite silnika, z kopiami)",
    "bez kopii i bez siatki (czysty sprite silnika)",
    "bez plotow wrogow",
    "bez krwi i pikseli",
    "bez kart w rece i HUD",
}
function installLayerSwitch()
    if not IS_MODERN_RUNTIME then return end
    local function hideIf(n, f)
        if type(f) ~= "function" then return f end
        return function(...)
            if WARSTWA == n then return end
            return f(...)
        end
    end
    drawEnemyFenceOverlay = hideIf(5, drawEnemyFenceOverlay)
    drawEnemyFenceDrops = hideIf(5, drawEnemyFenceDrops)
    if GroundBlood then
        for _, nm in ipairs({"draw", "drawEffects", "drawParticles", "drawDustParticles"}) do
            if type(GroundBlood[nm]) == "function" then GroundBlood[nm] = hideIf(6, GroundBlood[nm]) end
        end
    end
    drawBattleHeroUI = hideIf(7, drawBattleHeroUI)
    -- v26: tlo z ciemnych pikseli (menu, CARDS, TEAM MANAGER) jednym
    -- rysowaniem siatki zamiast 250 prostokatow. Ten sam ruch i kolory.
    if MainMenu and type(MainMenu.drawBackgroundPixels) == "function" and PIXEL_BATCH then
        local orig = MainMenu.drawBackgroundPixels
        local floor, sin = math.floor, math.sin
        local t = 0
        local function bgRect(p)
            local size = p.size or 20
            local margin = size * 1.5
            local spanX = GAME_W + margin * 2
            local spanY = GAME_H + margin * 2
            local x = ((p.x + (p.vx or 0) * t + margin) % spanX) - margin
            local y = ((p.y + (p.vy or 0) * t + margin) % spanY) - margin
            local pulse = 0.82 + 0.18 * sin(t * 0.45 + (p.phase or 0))
            local shade = floor((p.shade or 16) * pulse + 0.5)
            return x, y, size, size, shade, shade, shade, p.alpha or 120
        end
        MainMenu.drawBackgroundPixels = function(self)
            local list = self and self.backgroundPixels
            if not list or #list == 0 then return end
            t = ElapsedTime or 0
            local ok, done = pcall(PIXEL_BATCH, "menuBg", list, bgRect)
            if ok and done then return end
            return orig(self)
        end
    end
end

-- v25 (Android): TRYB B - cala klatka gry rysowana najpierw do jednego
-- bufora w fizycznej rozdzielczosci ekranu (bufor tworzony raz), potem
-- wyswietlana 1:1 jednym rysowaniem. Przelaczanie: "TRYB A/B" obok FPS.
RENDER_MODE = "A"
RENDER_B = {k = 1, active = false}
function installRenderModeB()
    if not IS_MODERN_RUNTIME or _G.__renderB then return end
    _G.__renderB = true
    local RB = RENDER_B
    local k = 2
    pcall(function() if type(ContentScaleFactor) == "number" and ContentScaleFactor > 0 then k = ContentScaleFactor end end)
    RB.k = k
    local pSC, pRM, pSc, pPush, pPop = setContext, resetMatrix, scale, pushMatrix, popMatrix
    local eng = SPRITE_ENGINE or sprite
    -- powrot "na ekran" w czasie trybu B = powrot do bufora
    setContext = function(img, ...)
        if RB.active then
            if img == nil then RB.cur = RB.buf; return pSC(RB.buf) end
            RB.cur = img
        end
        return pSC(img, ...)
    end
    -- resetMatrix w buforze przywraca skale ekranu (punkty -> piksele)
    resetMatrix = function(...)
        local r = pRM(...)
        if RB.active and RB.cur == RB.buf then pSc(RB.k, RB.k); MATRIX_SCALE = 1 end
        return r
    end
    function renderBBegin()
        if RENDER_MODE ~= "B" then return false end
        local W, H = math.floor(WIDTH * RB.k + 0.5), math.floor(HEIGHT * RB.k + 0.5)
        if not RB.buf or RB.w ~= W or RB.h ~= H then
            local ok, img = pcall(image, W, H)
            if not ok or not img then RB.err = "bufor"; RENDER_MODE = "A"; return false end
            RB.buf, RB.w, RB.h = img, W, H
        end
        RB.active = true
        RB.cur = RB.buf
        pSC(RB.buf)
        background(0, 0, 0, 255)
        pPush()
        pRM()
        pSc(RB.k, RB.k)
        MATRIX_SCALE = 1
        return true
    end
    function renderBEnd()
        if not RB.active then return end
        RB.active = false
        pPop()
        pSC()
        pPush()
        pRM()
        MATRIX_SCALE = 1
        pushStyle()
        spriteMode(CORNER)
        noTint()
        eng(RB.buf, 0, 0, WIDTH, HEIGHT)
        popStyle()
        pPop()
    end
end

-- v24 (Android): silnik Codea ustawia _G funkcje __index (tylko dla kamery,
-- z ktorej gra nie korzysta). Kazde odczytanie nieistniejacej zmiennej
-- globalnej wolalo te funkcje. Bez niej wynik jest ten sam (nil), tylko szybciej.
GLOBAL_INDEX_FIX = "?"
function installGlobalIndexFix()
    if not IS_MODERN_RUNTIME then return end
    local mt = getmetatable(_G)
    if not mt then GLOBAL_INDEX_FIX = "brak"; return end
    local ix = rawget(mt, "__index")
    if type(ix) ~= "function" then GLOBAL_INDEX_FIX = "inny"; return end
    local src = ""
    pcall(function() src = debug.getinfo(ix, "S").source or "" end)
    if not src:find("legacy", 1, true) then GLOBAL_INDEX_FIX = "obcy"; return end
    if rawget(mt, "__newindex") ~= nil or rawget(mt, "__call") ~= nil then GLOBAL_INDEX_FIX = "inne pola"; return end
    mt.__index = nil
    GLOBAL_INDEX_FIX = "ok"
end

-- v24 (Android): uklad kart w rece (ktore sloty sa zajete) liczony raz na
-- klatke zamiast dla kazdej karty osobno.
function installHandLayoutCache()
    if not IS_MODERN_RUNTIME or type(BattleCardHUD) ~= "table" or _G.__handLayoutCache then return end
    local orig = BattleCardHUD.getOccupiedHandLayout
    if type(orig) ~= "function" then return end
    _G.__handLayoutCache = true
    BattleCardHUD.getOccupiedHandLayout = function(self, handOverride)
        local cur = self.deckManager and self.deckManager.getHand and self.deckManager:getHand()
        if handOverride ~= nil and handOverride ~= cur then return orig(self, handOverride) end
        local f = ANDROID_FRAME_NO or 0
        local c = rawget(self, "__occCache")
        if c and c.f == f and c.h == cur and c.n == self:getHandSize() then
            -- kopia: wywolujacy dostaje swiezy stol jak w oryginale
            local out = {}
            for i = 1, #c.v do out[i] = c.v[i] end
            return out
        end
        local v = orig(self, handOverride)
        local keep = {}
        for i = 1, #v do keep[i] = v[i] end
        rawset(self, "__occCache", {f = f, h = cur, n = self:getHandSize(), v = keep})
        return v
    end
end

-- LICZNIK: czas logiki (wszystkie :update) i rysowania kart HERO.
function installProfTimers()
    local clock = os.clock
    local depthU, depthH = 0, 0
    -- v19: bez table.pack (zero tabel na wywolanie)
    local function finishU(t0, ok, ...)
        PROF.upd = PROF.upd + (clock() - t0)
        depthU = 0
        if not ok then error((...), 0) end
        return ...
    end
    local function wrapUpd(t, k)
        local f = rawget(t, k)
        if type(f) ~= "function" then return end
        rawset(t, k, function(...)
            if depthU > 0 then return f(...) end
            depthU = 1
            local t0 = clock()
            return finishU(t0, pcall(f, ...))
        end)
    end
    local function finishH(t0, ok, ...)
        PROF.hero = PROF.hero + (clock() - t0)
        depthH = 0
        if not ok then error((...), 0) end
        return ...
    end
    if type(BattleCardHUD) == "table" then
        for k, f in pairs(BattleCardHUD) do
            if type(k) == "string" and type(f) == "function" and k:match("^draw%u%a*HeroCard$") then
                BattleCardHUD[k] = function(...)
                    if depthH > 0 then return f(...) end
                    depthH = 1
                    local t0 = clock()
                    return finishH(t0, pcall(f, ...))
                end
            end
        end
    end
end


-- WYJSCIE Z GRY (Android, v19): wywolywane z HooliganActivity (onPause /
-- onResume) albo po dlugiej przerwie miedzy klatkami. Cisza, pauza walki,
-- zapis runu na mapie.
APP_PAUSED = false
function appWillPause()
    if APP_PAUSED then return end
    APP_PAUSED = true
    pcall(function()
        if GameAudio and GameAudio.musicInst then GameAudio.musicInst.volume = 0 end
    end)
    if stopIzzyVoice then pcall(stopIzzyVoice) end
    if gameState == "battle" and not stageClearScreen and not defeatScreen
        and not (runPauseMenu and runPauseMenu.isActive and runPauseMenu:isActive()) then
        pcall(openRunPauseMenu)
    end
    if gameState == "world_map_test" and worldMapScreen and worldMapScreen.exportRunState
        and saveManager and saveManager:hasActiveRun() then
        pcall(function() saveCurrentRunFromMap(worldMapScreen:exportRunState()) end)
    end
end
function appDidResume()
    APP_PAUSED = false
    if modernMusicApplyVolume then pcall(modernMusicApplyVolume) end
end

-- ZABEZPIECZENIE RUNU (v19, wariant A): w trakcie walki run ma znacznik
-- "walka trwa". Zamkniecie gry w walce = jak MENU GLOWNE w walce: run
-- przerwany. Znacznik znika po wygranej / przegranej / wyjsciu z walki.
RUN_GUARD = {checked = false, notice = 0}
local function runGuardBattleActive(sm)
    return gameState == "battle" and not stageClearScreen and not defeatScreen
        and not (FreeFight and FreeFight.active) and sm:hasActiveRun()
end
function runGuardTick()
    local sm = saveManager
    if not sm or gameState == "startup_loading" then return end
    local RG = RUN_GUARD
    if not RG.checked then
        RG.checked = true
        if sm:hasActiveRun() and sm.run and sm.run.battleInProgress then
            if PlaytestStats and PlaytestStats.add then pcall(PlaytestStats.add, PlaytestStats, "runsQuit") end
            if resetRunDevelopment then pcall(resetRunDevelopment) end
            sm:clearRun()
            if mainMenu then mainMenu.hasContinue = false end
            RG.notice = 6
        end
        return
    end
    if not sm.run then return end
    local active = runGuardBattleActive(sm)
    if active and not sm.run.battleInProgress then
        sm.run.battleInProgress = true
        sm:saveRun()
    elseif not active and sm.run.battleInProgress then
        sm.run.battleInProgress = nil
        if sm:hasActiveRun() then sm:saveRun() end
    end
end
function runGuardDrawNotice()
    local RG = RUN_GUARD
    if (RG.notice or 0) <= 0 then return end
    RG.notice = RG.notice - (DeltaTime or 0)
    local en = Localization and Localization.currentLanguage == "EN"
    pushStyle()
    resetMatrix()
    local W, H = WIDTH, HEIGHT
    noStroke(); rectMode(CENTER); fill(0, 0, 0, 220)
    rect(W * .5, H * .93, W, H * .1)
    font("VCROSDMono"); textMode(CENTER); fontSize(math.max(14, H * .035))
    fill(235, 40, 40)
    text(en and "BOTTLED IT! YOU LEGGED IT - RUN OVER" or "STCHORZYLES! UCIEKLES - KONIEC RUNU", W * .5, H * .93)
    popStyle()
end
function installRunGuard()
    if _G.__runGuard then return end
    _G.__runGuard = true
    local inner = draw
    draw = function(...)
        inner(...)
        pcall(runGuardTick)
        pcall(runGuardDrawNotice)
    end
end

function setup()
    installAndroidDiag()
    installRunGuard()
    Localization:load()
    updateGameViewport()
    -- Wszystkie zakladki sa juz wczytane: owijamy endGameViewport.
    installViewportEdgeSeal()
    -- Bramka dzwiekow walki (STAGE CLEAR = cisza walki).
    installCombatSoundGate()

    ------------------------------------------------
    -- EKRAN LADOWANIA PRZY STARCIE
    -- Najpierw rysujemy ekran z workiem (StartupLoadingScreen), a ciezki
    -- start gry wykonuje sie w kolejnych klatkach, po jednym kroku.
    -- Ekran trwa do konca ladowania, ale co najmniej 1.5 s.
    ------------------------------------------------
    local steps={
        -- reset rozwoju
        function()
            allDamagePermanentMultiplier = 1
            resetPermanentClassUpgrades()
            resetArenaCardUpgrades()

        end,
        -- zapis + achievementy
        function()
            ------------------------------------------------
            -- SAVE MANAGER
            ------------------------------------------------
            saveManager =
                SaveManager()

            achievementManager =
                AchievementManager
                and AchievementManager(saveManager)
                or nil

            ------------------------------------------------
            -- TWORCA moze nadpisac blokady do testow.
            -- Achievementy pozostana osobnym realnym stanem META.
            ------------------------------------------------
            applyDeveloperUnlockMode()
        end,
        -- systemy walki
        function()
            combatText = CombatText()
            heroVoiceSystem = HeroVoiceSystem(combatText)
            statusSystem = StatusSystem(combatText)
            combatSystem = CombatSystem(combatText)
            targetingSystem = TargetingSystem()
        end,
        -- krew + deszcz
        function()
            screenBlood = ScreenBlood()
            groundBlood = GroundBlood()
            rainLayer = RainLayer and RainLayer() or nil
        end,
        -- stadion
        function()
            stadiumScene = StadiumScene()
        end,
        -- HUD + brama
        function()
            stageHUD = StageHUD()
            gate = Gate()
            respectHUD = RespectHUD()
        end,
        -- stan areny
        function()
            gateAssaultStarted = false
            stadiumRushStarted = false
            defeatScreen = nil
            stageClearScreen = nil
            newCardUnlockScreen = nil
            pendingIzzyDefeatHandExit = nil
            resetRespectDropCooldown()
            resetRespectDropOneCooldown()
            resetCombatCooldownDropCooldown()

            heroes = {}
            enemies = {}
            bricks = {}
            bottles = {}
            gasGrenades = {}
            ZOMO_ANDRZEJ_THROW_STATE = nil -- nowa arena = nowa wspolna sekwencja Andrzejow
            -- Tokeny strict minifal sa uzywane ponownie miedzy testami/arenami,
            -- dlatego stan KORYTARZA musi zaczynac sie od zera.
            zomoCorridorStates = {}
            medkits = {}
            for _, oldBin in ipairs(burningBins or {}) do
                if oldBin.stopRollingSound then oldBin:stopRollingSound() end
                if oldBin.releaseCarriedSurvivors then oldBin:releaseCarriedSurvivors() end
        end
        stopAllBurningBinSounds()
        burningBins = {}
        burningBinSpawnQueue = {}
        flyingBins = {}
        preWaveProjectileAssaultState = nil
        enemyFenceWaveAssaultState = nil
        if resetEnemyFenceSystem then resetEnemyFenceSystem() end
        if resetBullTacticSystem then resetBullTacticSystem() end
        resetEnemyIzzyRushState()
        bloodRainState = nil
        artilleryRainState = nil
        bigBerthas = {}
        end,
        -- Izzy
        function()
            izzy = Izzy()

            table.insert(
                heroes,
                izzy
            )
        end
    }

    -- V42: bez ekranu startowego - kroki od razu, potem menu glowne.
    if StartupLoadingScreen and SHOW_STARTUP_SCREEN then
        gameState = "startup_loading"
        startupLoader = StartupLoadingScreen(steps,function()
            startupLoader = nil
            openMainMenu()
        end)
    else
        for _,step in ipairs(steps) do step() end
        openMainMenu()
    end
    -- PELNA GRA: stan zakupu z pamieci + polaczenie z Google Play.
    FullGame.init()
end


------------------------------------------------
-- HERO COUNT
------------------------------------------------

function countHeroType(unitType)

    local count = 0

    for _, hero in ipairs(heroes) do

        if
            hero
            and
            not hero.removed
            and
            hero.unitType == unitType
        then

            count = count + 1
        end
    end

    return count
end


------------------------------------------------
-- REINFORCEMENT SIGNAL
--
-- Wywoływane OD RAZU przy kliknięciu summon.
-- Enemy wiedzą o nadejściu nowego HERO zanim ten
-- fizycznie pojawi się w polu walki.
------------------------------------------------

function signalHeroReinforcement(hero)

    ------------------------------------------------
    -- NOWY SYSTEM:
    -- bez globalnego cofania / wachlarza Pał.
    -- Rozdział celów przeliczy się w następnej klatce.
    ------------------------------------------------

    return
end



------------------------------------------------
-- SPAWN SEBIX
------------------------------------------------

function spawnTestSebix()

    if
        not isHeroReady("sebix")
        or
        not hasEnoughRespect("sebix")
    then
        return
    end

    if countHeroType("sebix") >= TEST_MAX_SEBIX then
        return
    end

    local sebix = Sebix()

    sebix.y =
        GAME_H *
        (
            0.20 +
            math.random() * 0.17
        )

    sebix.summonType = "sebix"

    table.insert(
        heroes,
        sebix
    )

    ------------------------------------------------
    -- POSIŁKI:
    -- Pały reagują już w chwili kliknięcia Sebixa.
    ------------------------------------------------

    signalHeroReinforcement(
        sebix
    )

    if not spendRespect("sebix") then
        return
    end

    startHeroCooldown("sebix")
end


------------------------------------------------
-- SPAWN ALBERTO
------------------------------------------------

function spawnTestAlberto()

    if
        not isHeroReady("alberto")
        or
        not hasEnoughRespect("alberto")
    then
        return
    end

    if countHeroType("alberto") >= TEST_MAX_ALBERTO then
        return
    end

    local alberto = Alberto()

    alberto.y =
        GAME_H *
        (
            0.20 +
            math.random() * 0.17
        )

    alberto.summonType = "alberto"

    table.insert(
        heroes,
        alberto
    )

    ------------------------------------------------
    -- POSIŁKI:
    -- Pały reagują już w chwili kliknięcia Alberto.
    ------------------------------------------------

    signalHeroReinforcement(
        alberto
    )

    if not spendRespect("alberto") then
        return
    end

    startHeroCooldown("alberto")
end


------------------------------------------------
-- SPAWN CHUDY
------------------------------------------------

function spawnTestChudy()

    if
        not isHeroReady("chudy")
        or
        not hasEnoughRespect("chudy")
    then
        return
    end

    if countHeroType("chudy") >= TEST_MAX_CHUDY then
        return
    end

    local chudy = Chudy()

    chudy.y =
        GAME_H *
        (
            0.20 +
            math.random() * 0.17
        )

    chudy.summonType = "chudy"

    table.insert(
        heroes,
        chudy
    )

    ------------------------------------------------
    -- POSIŁKI:
    -- enemy reagują już w chwili kliknięcia Chudego.
    ------------------------------------------------

    signalHeroReinforcement(
        chudy
    )

    if not spendRespect("chudy") then
        return
    end

    startHeroCooldown("chudy")
end


------------------------------------------------
-- TEAM CARD #7: DRUGA ZMIANA
-- 5 darmowych Krakowiakow; bez zwyklego limitu, Respect
-- i bez cooldownu karty HERO.
------------------------------------------------


------------------------------------------------
-- SPAWN KRAKOWIAK
------------------------------------------------

function spawnTestKrakowiak()

    if
        not isHeroReady("krakowiak")
        or
        not hasEnoughRespect("krakowiak")
    then
        return
    end

    if
        countHeroType("krakowiak") >=
        TEST_MAX_KRAKOWIAK
    then
        return
    end

    local krakowiak =
        Krakowiak()

    krakowiak.y =
        GAME_H *
        (
            0.20 +
            math.random() * 0.17
        )

    krakowiak.summonType = "krakowiak"

    table.insert(
        heroes,
        krakowiak
    )

    signalHeroReinforcement(
        krakowiak
    )

    if not spendRespect("krakowiak") then
        return
    end

    startHeroCooldown("krakowiak")
end


------------------------------------------------
-- SPAWN WARIAT
------------------------------------------------

function spawnTestWariat()

    if
        not isHeroReady("wariat")
        or
        not hasEnoughRespect("wariat")
    then
        return
    end

    if
        countHeroType("wariat") >=
        TEST_MAX_WARIAT
    then
        return
    end

    local wariat =
        Wariat()

    wariat.y =
        GAME_H *
        (
            0.20 +
            math.random() * 0.17
        )

    wariat.summonType = "wariat"

    table.insert(
        heroes,
        wariat
    )

    signalHeroReinforcement(
        wariat
    )

    if not spendRespect("wariat") then
        return
    end

    startHeroCooldown("wariat")
end



------------------------------------------------
-- SPAWN OJCIEC
------------------------------------------------

function spawnTestOjciec()

    if
        not isHeroReady("ojciec")
        or
        not hasEnoughRespect("ojciec")
    then
        return
    end

    if
        countHeroType("ojciec") >=
        TEST_MAX_OJCIEC
    then
        return
    end

    local ojciec =
        Ojciec()

    ojciec.y =
        GAME_H *
        (
            0.20 +
            math.random() * 0.17
        )

    ojciec.summonType = "ojciec"

    table.insert(
        heroes,
        ojciec
    )

    signalHeroReinforcement(
        ojciec
    )

    if not spendRespect("ojciec") then
        return
    end

    startHeroCooldown("ojciec")
end



------------------------------------------------
-- SPAWN MARIA
------------------------------------------------

function spawnTestMaria()

    if
        not isHeroReady("maria")
        or
        not hasEnoughRespect("maria")
    then
        return
    end

    if
        countHeroType("maria") >=
        TEST_MAX_MARIA
    then
        return
    end

    local maria =
        Maria()

    maria.y =
        GAME_H *
        (
            0.20 +
            math.random() * 0.17
        )

    maria.summonType = "maria"

    table.insert(
        heroes,
        maria
    )

    signalHeroReinforcement(
        maria
    )

    if not spendRespect("maria") then
        return
    end

    startHeroCooldown("maria")
end




------------------------------------------------
-- SPAWN ANNA
------------------------------------------------

function spawnTestAnna()

    if
        not isHeroReady("anna")
        or
        not hasEnoughRespect("anna")
    then
        return
    end

    if
        countHeroType("anna") >=
        TEST_MAX_ANNA
    then
        return
    end

    local anna =
        Anna()

    anna.y =
        GAME_H *
        (
            0.20 +
            math.random() * 0.17
        )

    anna.summonType =
        "anna"

    table.insert(
        heroes,
        anna
    )

    signalHeroReinforcement(
        anna
    )

    if not spendRespect("anna") then
        return
    end

    startHeroCooldown(
        "anna"
    )
end



------------------------------------------------
-- SPAWN FRANCO
------------------------------------------------

function spawnTestFranco()

    if
        not isHeroReady("franco")
        or
        not hasEnoughRespect("franco")
    then
        return
    end

    if
        countHeroType("franco") >=
        TEST_MAX_FRANCO
    then
        return
    end

    local franco =
        Franco()

    franco.y =
        GAME_H *
        (
            0.20 +
            math.random() * 0.17
        )

    franco.summonType = "franco"

    table.insert(
        heroes,
        franco
    )

    signalHeroReinforcement(
        franco
    )

    if not spendRespect("franco") then
        return
    end

    startHeroCooldown("franco")
end


------------------------------------------------
-- SPAWN SASHA
------------------------------------------------

function spawnTestSasha()

    if
        not isHeroReady("sasha")
        or
        not hasEnoughRespect("sasha")
    then
        return
    end

    if
        countHeroType("sasha") >=
        TEST_MAX_SASHA
    then
        return
    end

    local sasha =
        Sasha()

    sasha.y =
        GAME_H *
        (
            0.20 +
            math.random() * 0.17
        )

    -- po losowym Y zapisujemy naturalną pozycję obronną
    sasha.defenseY =
        sasha.y

    sasha.summonType = "sasha"

    table.insert(
        heroes,
        sasha
    )

    signalHeroReinforcement(
        sasha
    )

    if not spendRespect("sasha") then
        return
    end

    startHeroCooldown("sasha")
end


------------------------------------------------
-- SPAWN SZAJBA
------------------------------------------------

function spawnTestSzajba()

    if
        not isHeroReady("szajba")
        or
        not hasEnoughRespect("szajba")
    then
        return
    end

    if
        countHeroType("szajba") >=
        TEST_MAX_SZAJBA
    then

        return
    end

    local szajba =
        Szajba()

    szajba.y =
        GAME_H *
        (
            0.20 +
            math.random() * 0.17
        )

    szajba.summonType = "szajba"

    table.insert(
        heroes,
        szajba
    )

    signalHeroReinforcement(
        szajba
    )

    if not spendRespect("szajba") then
        return
    end

    startHeroCooldown("szajba")
end


------------------------------------------------
-- SPAWN JOBLESS (HERO TEST)
------------------------------------------------

function spawnTestJobless()

    if
        not isHeroReady("jobless")
        or
        not hasEnoughRespect("jobless")
    then
        return
    end

    if countHeroType("jobless") >= TEST_MAX_JOBLESS then
        return
    end

    local jobless = Jobless()

    jobless.y =
        GAME_H *
        (
            0.20 +
            math.random() * 0.17
        )

    jobless.summonType = "jobless"

    table.insert(heroes, jobless)

    signalHeroReinforcement(jobless)

    if not spendRespect("jobless") then
        return
    end

    startHeroCooldown("jobless")
end


------------------------------------------------
-- NOWA FALA ENEMY NADCHODZI
------------------------------------------------

function signalEnemyWaveIncoming()

    local responders = {}

    for _, hero in ipairs(heroes or {}) do
        if hero
            and not hero.removed
            and hero:isAlive()
            and hero.onEnemyWaveIncoming
        then
            local canReact = true

            if hero.canReactToEnemyWaveIncoming then
                canReact = hero:canReactToEnemyWaveIncoming()
            end

            if canReact then
                table.insert(responders, hero)
            end
        end
    end

    table.sort(
        responders,
        function(a, b)
            return a.y > b.y
        end
    )

    local count = #responders

    for index, hero in ipairs(responders) do
        hero:onEnemyWaveIncoming(index, count)
    end
end


------------------------------------------------
-- SPAWN PALA
------------------------------------------------

function spawnTestPala(
    index,
    entryBias
)

    local pala = Pala()

    pala.x =
        GAME_W +
        GAME_W *
        (
            0.07 +
            (index - 1) * 0.025
        )

    pala.stageEntryComplete = false
    pala.stageEntryY = StageLayout.enemyExitCenterY
    pala.y = pala.stageEntryY

    applyWaveEntryBiasToEnemy(
        pala,
        entryBias
    )

    applyEnemyTierScaling(pala)

    table.insert(
        enemies,
        pala
    )
end


------------------------------------------------
-- SPAWN SZCZUR
------------------------------------------------

function spawnTestSzczur(
    index,
    entryBias
)

    local szczur =
        Szczur()

    szczur.x =
        GAME_W +
        GAME_W *
        (
            0.07 +
            (index - 1) * 0.025
        )

    szczur.stageEntryComplete = false
    szczur.stageEntryY = StageLayout.enemyExitCenterY
    szczur.y = szczur.stageEntryY

    applyWaveEntryBiasToEnemy(
        szczur,
        entryBias
    )

    applyEnemyTierScaling(szczur)

    table.insert(
        enemies,
        szczur
    )

    return szczur
end


------------------------------------------------
-- SPAWN PAVEL
------------------------------------------------

function spawnTestPavel(
    index,
    entryBias,
    options
)

    local pavel =
        Pavel()

    pavel.x =
        GAME_W +
        GAME_W *
        (
            0.07 +
            (index - 1) * 0.025
        )

    pavel.stageEntryComplete = false
    pavel.stageEntryY = StageLayout.enemyExitCenterY
    pavel.y = pavel.stageEntryY

    applyWaveEntryBiasToEnemy(
        pavel,
        entryBias
    )

    applyEnemyTierScaling(pavel)

    if options and options.throwBottle then
        pavel._throwBottleInsteadOfBrick = true
    end

    table.insert(
        enemies,
        pavel
    )

    return pavel
end


------------------------------------------------
-- SPAWN BYK
------------------------------------------------

function spawnTestByk(
    index,
    entryBias
)

    local byk =
        Byk()

    byk.x =
        GAME_W +
        GAME_W *
        (
            0.07 +
            (index - 1) * 0.025
        )

    byk.stageEntryComplete = false
    byk.stageEntryY = StageLayout.enemyExitCenterY
    byk.y = byk.stageEntryY

    applyWaveEntryBiasToEnemy(
        byk,
        entryBias
    )

    applyEnemyTierScaling(byk)

    table.insert(
        enemies,
        byk
    )

    return byk
end


------------------------------------------------
-- SPAWN ETHAN (ENEMY)
------------------------------------------------

function spawnTestEthan(
    index,
    entryBias
)

    local ethan =
        Ethan()

    ethan.x =
        GAME_W +
        GAME_W *
        (
            0.07 +
            (index - 1) * 0.025
        )

    ethan.stageEntryComplete = false
    ethan.stageEntryY = StageLayout.enemyExitCenterY
    ethan.y = ethan.stageEntryY

    applyWaveEntryBiasToEnemy(
        ethan,
        entryBias
    )

    applyEnemyTierScaling(ethan)

    table.insert(
        enemies,
        ethan
    )

    return ethan
end


------------------------------------------------
-- SPAWN ZOMO 1
------------------------------------------------

function spawnTestZomo1(
    index,
    entryBias
)

    local zomo =
        Zomo1()

    zomo.x =
        GAME_W +
        GAME_W *
        (
            0.07 +
            (index - 1) * 0.025
        )

    zomo.stageEntryComplete = false
    zomo.stageEntryY = StageLayout.enemyExitCenterY
    zomo.y = zomo.stageEntryY

    applyWaveEntryBiasToEnemy(
        zomo,
        entryBias
    )

    applyEnemyTierScaling(zomo)

    table.insert(
        enemies,
        zomo
    )

    return zomo
end


------------------------------------------------
-- SPAWN ZOMO TARCZA
------------------------------------------------

function spawnTestZomoTarcza(
    index,
    entryBias
)

    local zomo =
        ZomoTarcza()

    zomo.x =
        GAME_W +
        GAME_W *
        (
            0.07 +
            (index - 1) * 0.018
        )

    zomo.stageEntryComplete = false

    -- Gdy pozniej wypuscimy szostke naraz, rozkladamy ja od razu
    -- na szesc pozycji Y. To jest baza pod klin/korytarz ZOMO.
    local minY = StageLayout.moveMinY
    local maxY = StageLayout.moveMaxY
    local slot = ((index - 1) % 6) + 1
    local t = (slot - 1) / 5
    zomo.stageEntryY = minY + (maxY - minY) * t
    zomo.y = zomo.stageEntryY
    zomo._zomoShieldSlotIndex = slot

    applyWaveEntryBiasToEnemy(
        zomo,
        entryBias
    )

    -- ZOMO TARCZA ma wlasne stale statystyki testowe.
    -- Nie skalujemy go teraz tierem, zeby test 350 HP byl czytelny.

    table.insert(
        enemies,
        zomo
    )

    return zomo
end


------------------------------------------------
-- SPAWN ZOMO ANDRZEJ
------------------------------------------------

function spawnTestPanAndrzej(
    index,
    entryBias
)

    local andrzej =
        PanAndrzej()

    andrzej.x =
        GAME_W +
        GAME_W *
        (
            0.07 +
            (index - 1) * 0.020
        )

    andrzej.stageEntryComplete = false
    andrzej.stageEntryY = StageLayout.randomEnemyExitY()
    andrzej.y = andrzej.stageEntryY

    applyWaveEntryBiasToEnemy(
        andrzej,
        entryBias
    )

    -- Testowe statystyki Andrzeja sa stale: 80 HP / 2 x 45 DMG.
    -- Skala wizualna 1.50 jest taka sama jak u HERO i pozostalych ZOMO.

    table.insert(
        enemies,
        andrzej
    )

    return andrzej
end


------------------------------------------------
-- SPAWN LONDON
------------------------------------------------

function spawnTestLondon(
    index,
    entryBias
)

    local london =
        London()

    london.x =
        GAME_W +
        GAME_W *
        (
            0.07 +
            (index - 1) * 0.025
        )

    london.stageEntryComplete = false
    london.stageEntryY = StageLayout.enemyExitCenterY
    london.y = london.stageEntryY

    applyWaveEntryBiasToEnemy(
        london,
        entryBias
    )

    applyEnemyTierScaling(london)

    table.insert(
        enemies,
        london
    )
end


------------------------------------------------
-- SAME TEAM SEPARATION
--
-- Wspólne dla HERO i ENEMY.
-- Jednostki mogą walczyć przy tym samym X,
-- ale nie powinny stać dokładnie jedna na drugiej.
------------------------------------------------

TEAM_SEPARATION_X_NEAR =
    GAME_W * 0.055

TEAM_SEPARATION_MIN_Y =
    GAME_H * 0.035

TEAM_SEPARATION_SPEED =
    GAME_H * 0.10


function clampUnitY(unit)

    if not unit then
        return
    end

    if
        unit.minY
        and
        unit.y < unit.minY
    then

        unit.y =
            unit.minY
    end

    if
        unit.maxY
        and
        unit.y > unit.maxY
    then

        unit.y =
            unit.maxY
    end
end





function applyTeamSeparation(units, dt)

    for i = 1, #units - 1 do

        local a =
            units[i]

        if
            a
            and
            a:isAlive()
            and
            a.stageEntryComplete ~= false
        then

            for j = i + 1, #units do

                local b =
                    units[j]

                if
                    b
                    and
                    b:isAlive()
                    and
                    b.stageEntryComplete ~= false
                    and
                    a.team == b.team
                then

                    local dx =
                        math.abs(
                            a.x -
                            b.x
                        )

                    local dy =
                        a.y -
                        b.y

                    local absY =
                        math.abs(dy)

                    if
                        dx <
                        TEAM_SEPARATION_X_NEAR
                        and
                        absY <
                        TEAM_SEPARATION_MIN_Y
                    then

                        ------------------------------------------------
                        -- Jeśli są idealnie na sobie,
                        -- rozdziel je deterministycznie.
                        ------------------------------------------------

                        local direction = 1

                        if absY > 0.001 then

                            direction =
                                dy > 0
                                and 1
                                or -1

                        else

                            direction =
                                i < j
                                and 1
                                or -1
                        end

                        local missing =
                            TEAM_SEPARATION_MIN_Y -
                            absY

                        local push =
                            math.min(
                                missing * 0.5,
                                TEAM_SEPARATION_SPEED * dt
                            )

                        local controlledA=EnemyFence and EnemyFence.isPavelCoverPositionControlled
                            and EnemyFence.isPavelCoverPositionControlled(a)
                            or (EnemyFence and EnemyFence.isEthanAssaultHeld and EnemyFence.isEthanAssaultHeld(a))
                        local controlledB=EnemyFence and EnemyFence.isPavelCoverPositionControlled
                            and EnemyFence.isPavelCoverPositionControlled(b)
                            or (EnemyFence and EnemyFence.isEthanAssaultHeld and EnemyFence.isEthanAssaultHeld(b))
                        -- S_RUN owns the compact shield/Pavel slots. Move only
                        -- ordinary neighbours; never undo the formation here.
                        if not controlledA then
                            a.y=a.y+direction*push*(controlledB and 2 or 1)
                        end
                        if not controlledB then
                            b.y=b.y-direction*push*(controlledA and 2 or 1)
                        end

                        clampUnitY(a)
                        clampUnitY(b)
                    end
                end
            end
        end
    end
end


------------------------------------------------
-- TARGET RESERVATIONS
--
-- Każda żywa jednostka "rezerwuje" swój aktualny cel.
-- TargetingSystem wykorzystuje tę liczbę, żeby kilka
-- jednostek nie rzucało się bez potrzeby na ten sam cel.
------------------------------------------------

function prepareTargetReservations()

    ------------------------------------------------
    -- RESET
    ------------------------------------------------

    for _, hero in ipairs(heroes or {}) do

        if hero then
            hero._targetReservations = 0
        end
    end

    for _, enemy in ipairs(enemies or {}) do

        if enemy then
            enemy._targetReservations = 0
        end
    end

    if gate then
        gate._targetReservations = 0
    end


    ------------------------------------------------
    -- JUŻ ISTNIEJĄCE CELE HERO
    ------------------------------------------------

    for _, hero in ipairs(heroes or {}) do

        if
            hero
            and
            hero.isAlive
            and
            hero:isAlive()
            and
            hero.target
            and
            hero.target.isAlive
            and
            hero.target:isAlive()
        then

            hero.target._targetReservations =
                (hero.target._targetReservations or 0)
                + 1
        end
    end


    ------------------------------------------------
    -- JUŻ ISTNIEJĄCE CELE ENEMY
    ------------------------------------------------

    for _, enemy in ipairs(enemies or {}) do

        if
            enemy
            and
            enemy.isAlive
            and
            enemy:isAlive()
            and
            enemy.target
            and
            enemy.target.isAlive
            and
enemy.target:isAlive()
        then

            enemy.target._targetReservations =
                (enemy.target._targetReservations or 0)
                + 1
        end
    end
end


------------------------------------------------
-- ENEMY MELEE ENGAGEMENT LIMIT
--
-- Maksymalnie 3 Pały aktywnie ścigają / atakują
-- jednego HERO. Nadmiar wraca do roli DEFEND.
------------------------------------------------

function prepareEnemyMeleeEngagements()

    ------------------------------------------------
    -- WSPÓLNY SYSTEM MELEE ENEMY: PAŁA + SZCZUR + BYK
    --
    -- Najważniejsza zasada:
    -- enemy najpierw szuka HERO z najmniejszą liczbą
    -- przypisanych przeciwników.
    --
    -- Dzięki temu Szczur nie może przebiec przez 10 HERO
    -- tylko dlatego, że widzi Franco po lewej.
    --
    -- Pała, Szczur i Byk mają IDENTYCZNY sposób wyboru celu.
    ------------------------------------------------

    local targets =
        getEnemyHeroTargets()


    local function isManagedMeleeEnemy(enemy)

        return
            enemy
            and
            enemy.isAlive
            and
            enemy:isAlive()
            and
            (
                enemy.unitType == "pala"
                or
                enemy.unitType == "szczur"
                or
                enemy.unitType == "byk"
            )
    end


    local function isAllowedTarget(hero)

        if
            not hero
            or
            not hero.isAlive
            or
            not hero:isAlive()
        then

            return false
        end

        for _, allowed in ipairs(targets) do

            if allowed == hero then
                return true
            end
        end

        return false
    end




    ------------------------------------------------
    -- BRAK CELÓW
    ------------------------------------------------

    if #targets == 0 then

        for _, enemy in ipairs(enemies or {}) do

            if isManagedMeleeEnemy(enemy) then

                enemy.target = nil
                enemy.role = "idle"
                enemy.canMeleeAttack = false
                enemy.queueIndex = nil
            end
        end

        return
    end


    ------------------------------------------------
    -- RESET WSPÓLNYCH GRUP / OBCIĄŻENIA
    ------------------------------------------------

    for _, hero in ipairs(targets) do

        hero._enemyMeleeAssigned = 0
        hero._enemyMeleeGroup = {}
    end


    ------------------------------------------------
    -- LISTA ŻYWYCH PAŁ, SZCZURÓW I BYKÓW.
    --
    -- Locked attack zachowujemy jako pierwszy,
    -- żeby rozpoczęty cios nie zmieniał celu w pół animacji.
    ------------------------------------------------

    local managed = {}

    for _, enemy in ipairs(enemies or {}) do

        if isManagedMeleeEnemy(enemy) then

            table.insert(
                managed,
                enemy
            )
        end
    end


    table.sort(
        managed,
        function(a, b)

            if
                a.attackSlotLocked
                ~= b.attackSlotLocked
            then

                return
                    a.attackSlotLocked == true
            end

            ------------------------------------------------
            -- Drobna stabilizacja:
            -- jednostka z poprawnym istniejącym targetem
            -- jest rozpatrywana wcześniej.
            ------------------------------------------------

            local aHas =
                isAllowedTarget(a.target)

            local bHas =
                isAllowedTarget(b.target)

            if aHas ~= bHas then
                return aHas
            end

            return false
        end
    )


    ------------------------------------------------
    -- PRZYDZIAŁ CELÓW
    ------------------------------------------------

    for _, enemy in ipairs(managed) do

        local best = nil
        local bestLoad = math.huge
        local bestDistance = math.huge


        ------------------------------------------------
        -- Jeśli enemy już wykonuje atak i cel żyje,
        -- nie przełączamy go w połowie animacji.
        ------------------------------------------------

        if
            enemy.attackSlotLocked
            and
            isAllowedTarget(enemy.target)
        then

            best =
                enemy.target

        else

            for _, hero in ipairs(targets) do

                local load =
                    hero._enemyMeleeAssigned
                    or 0

                local dx =
                    hero.x -
                    enemy.x

                local dy =
                    hero.y -
                    enemy.y

                local distance =
                    dx * dx +
                    dy * dy


                ------------------------------------------------
                -- KOLEJNOŚĆ DECYZJI:
                --
                -- 1. najmniejsze obciążenie HERO
                -- 2. dystans
                --
                -- Pała i Szczur używają dokładnie tej samej
                -- logiki wyboru celu.
                ------------------------------------------------

                if
                    not best
                    or
                    load < bestLoad
                    or
                    (
                        load == bestLoad
                        and
                        distance < bestDistance
                    )
                then

                    best =
                        hero

                    bestLoad =
                        load

                    bestDistance =
                        distance
                end
            end
        end


        if best then

            enemy.target =
                best

            enemy.role =
                "engage"

            best._enemyMeleeAssigned =
                (
                    best._enemyMeleeAssigned
                    or 0
                ) + 1

            table.insert(
                best._enemyMeleeGroup,
                enemy
            )
        end
    end


    ------------------------------------------------
    -- LAST STAND IZZY
    --
    -- Jeśli został tylko Izzy, wszystkie Pały, Szczury i Byki
    -- mogą wejść do walki i dostają rozproszone sloty.
    ------------------------------------------------

    local izzyLastStand =
        #targets == 1
        and
        targets[1]
        and
        targets[1].unitType == "izzy"


    if izzyLastStand then

        local group =
            targets[1]._enemyMeleeGroup
            or {}

        local slotPattern = {
            {  0.034,  0.000 },
            {  0.025,  0.040 },
            {  0.025, -0.040 },
            {  0.065,  0.020 },
            {  0.065, -0.020 },
            {  0.060,  0.065 },
            {  0.060, -0.065 },
            { -0.018,  0.055 },
            { -0.018, -0.055 },
            { -0.050,  0.010 },
            { -0.050, -0.030 },
            {  0.010,  0.085 },
            {  0.010, -0.085 }
        }


        for index, enemy in ipairs(group) do

            enemy.canMeleeAttack = true
            enemy.queueIndex = nil

            local patternIndex =
                (
                    (index - 1)
                    %
                    #slotPattern
                ) + 1

            local ring =
                math.floor(
                    (index - 1)
                    /
                    #slotPattern
                )

            local slot =
                slotPattern[
                    patternIndex
                ]

            enemy.lastStandSlotActive = true

            ------------------------------------------------
            -- LAST STAND CONTACT DISTANCE
            --
            -- Przyblizamy wszystkie sloty enemy do Izziego.
            -- Zachowujemy ich rozklad gora/dol i kolejne ringi,
            -- ale dystans X jest teraz 35% mniejszy.
            ------------------------------------------------

            local lastStandXDistanceScale =
                0.65

            enemy.lastStandSlotOffsetX =
                GAME_W *
                (
                    slot[1] *
                    lastStandXDistanceScale
                    +
                    ring * 0.020
                )

            enemy.lastStandSlotOffsetY =
                GAME_H *
                slot[2]

            ------------------------------------------------
            -- LAST STAND ATTACK FIX
            --
            -- Slot sluzy tylko do ustawienia enemy wokol IZZY.
            -- Nie wymagamy juz idealnego wejscia w punkt slotu,
            -- bo przy kilku jednostkach separacja / praca nog
            -- powodowala, ze prawie nie rozpoczynaly ataku.
            --
            -- Sam cios nadal wymaga REALNEGO bliskiego dystansu
            -- do IZZY, wiec nie bedzie bicia "z powietrza".
            ------------------------------------------------

            enemy.lastStandSlotToleranceX =
                GAME_W * 0.10

            enemy.lastStandSlotToleranceY =
                GAME_H * 0.10

            enemy.lastStandAttackDistanceX =
                GAME_W * 0.052

            enemy.lastStandAttackDistanceY =
                GAME_H * 0.072
        end

        return
    end


    ------------------------------------------------
    -- POZA LAST STAND
    ------------------------------------------------

    for _, enemy in ipairs(managed) do

        enemy.lastStandSlotActive =
            false
    end


    ------------------------------------------------
    -- WSPÓLNY LIMIT 3 AKTYWNYCH MELEE NA HERO.
    --
    -- Pała + Szczur + Byk liczą się razem.
    ------------------------------------------------

    for _, hero in ipairs(targets) do

        local group =
            hero._enemyMeleeGroup
            or {}


        table.sort(
            group,
            function(a, b)

                if
                    a.attackSlotLocked
                    ~= b.attackSlotLocked
                then

                    return
                        a.attackSlotLocked == true
                end


                local adx =
                    hero.x - a.x

                local ady =
                    hero.y - a.y

                local bdx =
                    hero.x - b.x

                local bdy =
                    hero.y - b.y


                return
                    adx * adx +
                    ady * ady
                    <
                    bdx * bdx +
                    bdy * bdy
            end
        )


        local activeCount = 0


        ------------------------------------------------
        -- Najpierw rozpoczęte ataki.
        ------------------------------------------------

        for _, enemy in ipairs(group) do

            if
                enemy.attackSlotLocked
                and
                activeCount < 3
            then

                enemy.canMeleeAttack = true
                enemy.queueIndex = nil

                activeCount =
                    activeCount + 1
            end
        end


        ------------------------------------------------
        -- Potem uzupełniamy do 3.
        ------------------------------------------------

        local queueIndex = 0

        for _, enemy in ipairs(group) do

            if not enemy.attackSlotLocked then

                if activeCount < 3 then

                    enemy.canMeleeAttack = true
                    enemy.queueIndex = nil

                    activeCount =
                        activeCount + 1

                else

                    queueIndex =
                        queueIndex + 1

                    enemy.canMeleeAttack = false
                    enemy.queueIndex =
                        queueIndex
                end
            end
        end
    end
end


------------------------------------------------
-- ENEMY DOSTĘPNI JAKO CELE HERO
-- Enemy wybiegający jeszcze z furtki nie sa normalnym targetem.
-- Po przekroczeniu combatRightX maja dodatkowo 0.25 s ENTRY GRACE:
-- ich AI juz dziala, ale HERO nie moze jeszcze wybrac ich jako nowego celu.
------------------------------------------------

function getHeroEnemyTargets()

    local activeEnemies = {}

    for _, enemy in ipairs(enemies or {}) do

        if
            enemy
            and
            not enemy.removed
            and
            enemy.isAlive
            and
            enemy:isAlive()
            and
            enemy.stageEntryComplete ~= false
            and
            (enemy.combatEntryGrace or 0) <= 0
        then

            -- TACTICAL STUN zamraza ENEMY i scheduler, ale nie zmienia
            -- normalnych zasad targetowania HERO. Przeciwnik dopiero
            -- wchodzacy przez brame nie staje sie przedwczesnie celem RANGED.
            table.insert(activeEnemies, enemy)
        end
    end

    -- Brama jest celem dopiero po wybiciu ostatniej fali.
    if
        #activeEnemies == 0
        and gate
        and gate:isAlive()
        and (gateAssaultStarted or (gate.isDeveloperZomoTruck and gate.vehicleArrived))
        and (not gate.isDeveloperZomoTruck or not gate:hasLivingZomo())
    then
        gate:setVulnerable(true)
        return { gate }
    end

    if gate and gate.isDeveloperZomoTruck then gate:setVulnerable(false) end
    return activeEnemies
end


------------------------------------------------
-- STADIUM RUSH PO ZNISZCZENIU BRAMY
------------------------------------------------

-- Krew z PNG (blood_01-04) i blysk trafienia animuja sie tylko w zwyklym
-- update HERO. Gdy Main steruje HERO sam (kolejka do bramy / wozu ZOMO,
-- bieg za brame), dogrywamy je tutaj, inaczej klatka krwi zostawala
-- zamrozona na twarzy HERO. Klasy maja updateEffects (ktore samo
-- odpala krew) albo tylko updateBloodBursts.
function tickHeroBloodFx(hero, dt)
    if not hero or (dt or 0) <= 0 then return end
    if hero.updateEffects then
        pcall(hero.updateEffects, hero, dt)
    elseif hero.updateBloodBursts then
        pcall(hero.updateBloodBursts, hero, dt)
    end
end

function updateHeroStadiumRush(hero, dt)
    if not hero or hero.removed or not hero.isAlive or not hero:isAlive() then
        return
    end

    hero.target = nil
    hero.stadiumRush = true
    hero.facing = 1
    hero.isMoving = true
    hero.state = "walk"

    local targetY = StageLayout.enemyExitCenterY
    local dy = targetY - (hero.y or targetY)
    local yStep = GAME_H * 0.22 * dt
    if math.abs(dy) <= yStep then
        hero.y = targetY
    else
        hero.y = hero.y + (dy > 0 and yStep or -yStep)
    end

    local speed = hero.moveSpeed or (GAME_W * 0.10)
    hero.x = (hero.x or 0) + speed * dt

    if hero.updateWalkAnimation then
        hero:updateWalkAnimation(dt)
    end

    -- W biegu za brame krew musi sie dograc do konca.
    tickHeroBloodFx(hero, dt)

    if hero.x > GAME_W + GAME_W * 0.08 then
        hero.stadiumExited = true
    end
end

function updateStadiumRush(dt)
    stadiumRushStarted = true
    local waiting = 0

    for _, hero in ipairs(heroes or {}) do
        if hero and not hero.removed and hero.isAlive and hero:isAlive() then
            if not hero.stadiumExited then
                waiting = waiting + 1
                updateHeroStadiumRush(hero, dt)
            end
        end
    end

    if waiting == 0 then
        levelComplete = true
    end
end


------------------------------------------------
-- GATE ASSAULT FORMATION
--
-- Duza grupa HERO nie probuje juz wejsc w jeden punkt bramy.
-- 6 pierwszych HERO dostaje osobne sloty ataku na osi Y.
-- Pozostali czekaja w rzedach za nimi i przejmuja wolne miejsca.
------------------------------------------------

GATE_ASSAULT_ACTIVE_SLOTS = 6
GATE_ASSAULT_ROW_X_GAP = GAME_W * 0.060
GATE_ASSAULT_QUEUE_Y_MARGIN = GAME_H * 0.010


function isGateAssaultActiveNow()

    if
        (not gateAssaultStarted and not (gate and gate.isDeveloperZomoTruck and gate.vehicleArrived))
        or
        not gate
        or
        not gate.isAlive
        or
        not gate:isAlive()
    then
        return false
    end

    if gate.isDeveloperZomoTruck and gate.hasLivingZomo then
        -- ZOMO: atak na woz w KAZDEJ pustej chwili, takze miedzy minifalami.
        -- Liczymy rowniez jednostki w trakcie wchodzenia na arene.
        return gate.vehicleArrived == true and not gate:hasLivingZomo()
    end

    for _, enemy in ipairs(enemies or {}) do
        if
            enemy
            and
            not enemy.removed
            and
            enemy.isAlive
            and
            enemy:isAlive()
            and
            enemy.stageEntryComplete ~= false
        then
            return false
        end
    end

    return true
end


function isGateAssaultRangedHero(hero)

    if not hero then
        return false
    end

    local kind =
        hero.summonType
        or
        hero.unitType

    return
        kind == "sebix"
        or
        kind == "ojciec"
        or
        kind == "franco"
end


function isGateAssaultMeleeHero(hero)

    if
        not hero
        or
        hero == izzy
        or
        hero.unitType == "izzy"
        or
        hero.summonType == "izzy"
    then
        return false
    end

    return
        not isGateAssaultRangedHero(
            hero
        )
end


function getLivingGateAssaultHeroes()

    local list = {}

    for _, hero in ipairs(heroes or {}) do
        if
            hero
            and
            not hero.removed
            and
            hero.isAlive
            and
            hero:isAlive()
            and
            isGateAssaultMeleeHero(hero)
        then
            table.insert(list, hero)
        end
    end

    -- Najblizsi bramy dostaja pierwszenstwo w pierwszym rzedzie.
    table.sort(
        list,
        function(a, b)
            return
                (a.x or 0)
                >
                (b.x or 0)
        end
    )

    return list
end


function getGateAssaultSlotY(slotIndex)

    local bottom =
        gate.hitBottom
        or
        (gate.y - GAME_H * 0.07)

    local top =
        gate.hitTop
        or
        (gate.y + GAME_H * 0.07)

    local margin =
        GATE_ASSAULT_QUEUE_Y_MARGIN

    bottom = bottom + margin
    top = top - margin

    if GATE_ASSAULT_ACTIVE_SLOTS <= 1 then
        return (bottom + top) * 0.5
    end

    local p =
        (slotIndex - 1)
        /
        (GATE_ASSAULT_ACTIVE_SLOTS - 1)

    return
        bottom
        +
        (top - bottom)
        *
        p
end


function getOrCreateGateAttackProxy(hero)

    if hero._gateAttackProxy then
        return hero._gateAttackProxy
    end

    local proxy = {
        unitType = "gate",
        team = "enemy",
        isStructure = true,
        isBoss = true,
        boss = true,
        canBeDragged = false,
        removed = false,
        dead = false
    }

    function proxy:isAlive()
        return
            gate
            and
            gate.isAlive
            and
            gate:isAlive()
    end

    function proxy:takeDamage(amount, hitData)
        if
            not gate
            or
            not gate.takeDamage
        then
            return 0
        end

        return
            gate:takeDamage(
                amount,
                hitData
            )
    end

    function proxy:heal(amount)
        return 0
    end

    hero._gateAttackProxy = proxy

    return proxy
end


function prepareGateAttackProxy(hero, slotIndex)

    local proxy =
        getOrCreateGateAttackProxy(hero)

    local targetData =
        gate
        and gate.getAssaultTargetData
        and gate:getAssaultTargetData(hero, slotIndex)
        or nil

    proxy.x =
        (targetData and targetData.x)
        or gate.hitLeft
        or gate.x

    proxy.y =
        (targetData and targetData.y)
        or getGateAssaultSlotY(
            slotIndex
        )

    proxy.centerX =
        (targetData and targetData.centerX)
        or gate.centerX
        or gate.x

    proxy.centerY =
        (targetData and targetData.centerY)
        or proxy.y

    proxy.hitLeft =
        (targetData and targetData.hitLeft)
        or gate.hitLeft
        or gate.x

    proxy.hitRight =
        (targetData and targetData.hitRight)
        or gate.hitRight
        or proxy.hitLeft

    proxy.hitBottom =
        (targetData and targetData.hitBottom)
        or gate.hitBottom
        or proxy.y

    proxy.hitTop =
        (targetData and targetData.hitTop)
        or gate.hitTop
        or proxy.y

    proxy.hp =
        gate.hp

    proxy.maxHP =
        gate.maxHP

    proxy.dead =
        not gate:isAlive()

    proxy.removed =
        gate.removed == true

    return proxy
end


function moveHeroToGateQueue(hero, queueIndex, dt)

    -- Po 6 HERO na rzad.
    local zeroIndex =
        queueIndex - 1

    local row =
        math.floor(
            zeroIndex
            /
            GATE_ASSAULT_ACTIVE_SLOTS
        )
        +
        1

    local lane =
        (zeroIndex
        %
        GATE_ASSAULT_ACTIVE_SLOTS)
        +
        1

    local targetData =
        gate
        and gate.getAssaultTargetData
        and gate:getAssaultTargetData(hero, lane)
        or nil

    local baseX =
        (targetData and targetData.queueX)
        or (gate.hitLeft or gate.x)

    local targetX =
        baseX
        -
        GATE_ASSAULT_ROW_X_GAP
        *
        row

    local targetY =
        (targetData and targetData.queueY)
        or getGateAssaultSlotY(
            lane
        )


    local dx =
        targetX
        -
        (hero.x or targetX)

    local dy =
        targetY
        -
        (hero.y or targetY)

    local speed =
        hero.moveSpeed
        or
        (GAME_W * 0.10)

    local xStep =
        speed
        *
        dt

    local yStep =
        GAME_H
        *
        0.16
        *
        dt

    if math.abs(dx) <= xStep then
        hero.x = targetX
    else
        hero.x =
            hero.x
            +
            (dx > 0 and xStep or -xStep)
    end

    if math.abs(dy) <= yStep then
        hero.y = targetY
    else
        hero.y =
            hero.y
            +
            (dy > 0 and yStep or -yStep)
    end

    hero.target = nil
    hero.facing = 1

    local arrived =
        math.abs(
            hero.x - targetX
        )
        <
        GAME_W * 0.006
        and
        math.abs(
            hero.y - targetY
        )
        <
        GAME_H * 0.010

    if arrived then
        hero.isMoving = false

        if hero.state ~= "dead" then
            hero.state = "combat_hold"
        end
    else
        hero.isMoving = true

        if hero.state ~= "dead" then
            hero.state = "walk"
        end

        if hero.updateWalkAnimation then
            hero:updateWalkAnimation(dt)
        end
    end

    clampUnitY(hero)
end


function buildGateAssaultAssignments()

    local assignments = {}
    local living =
        getLivingGateAssaultHeroes()

    for index, hero in ipairs(living) do

        if
            index
            <=
            GATE_ASSAULT_ACTIVE_SLOTS
        then
            assignments[hero] = {
                active = true,
                slot = index
            }
        else
            assignments[hero] = {
                active = false,
                queueIndex =
                    index
-
                    GATE_ASSAULT_ACTIVE_SLOTS
            }
        end
    end

    return assignments
end


------------------------------------------------
-- GLOBAL STUN: TRYB NATARCIA HERO
------------------------------------------------

function isGlobalEnemyStunActiveNow()
    -- Przy TACTICAL STUN tryb trwa pelne 15 sekund nawet wtedy,
    -- gdy aktualna grupa zostala wybita i kolejni ENEMY dopiero wychodza.
    if (tacticalGlobalStunTimer or 0) > 0 then
        return true
    end

    for _, enemy in ipairs(enemies or {}) do
        if
            enemy
            and not enemy.removed
            and enemy.isAlive
            and enemy:isAlive()
            and isEnemyGloballyStunned
            and isEnemyGloballyStunned(enemy)
        then
            return true
        end
    end

    return false
end


------------------------------------------------
-- TACTICAL SPARTAN: CZASOWE X2 HP / X2 DMG
------------------------------------------------
local updateTacticalSecondWaveBuff

local function updateTacticalSpartanBuff(hero,dt)
    if updateTacticalSecondWaveBuff then
        updateTacticalSecondWaveBuff(hero,dt)
    end
    local timer = hero and (hero._tacticalSpartanBuffTimer or 0) or 0
    if timer <= 0 then return end

    -- SPARTAN MADNESS: x2 szybkosc ciosow przez 20 s - licznik przerwy
    -- miedzy ciosami rosnie dwa razy szybciej (przerwa o polowe krotsza).
    if hero.attackTimer ~= nil and hero.attackInterval and hero.dead ~= true then
        hero.attackTimer = math.min(hero.attackInterval, hero.attackTimer + dt)
    end

    timer = math.max(0, timer - dt)
    hero._tacticalSpartanBuffTimer = timer

    -- HP po wygasnieciu przywraca wspolny system (refreshHeroStackingTacticalHP).
    if timer <= 0 then
        hero._tacticalSpartanFormation = nil
    end
end

updateTacticalSecondWaveBuff = function(hero,dt)
    if not hero then return end
    local function tick(field,clearFields)
        local t = hero[field] or 0
        if t <= 0 then return end
        t = math.max(0,t-dt)
        hero[field] = t
        if t <= 0 then
            for _,f in ipairs(clearFields or {}) do hero[f]=nil end
        end
    end
    tick("_tacticalWallBuffTimer",{"_tacticalWallOverkill","_disableGrabDuringWall","_tacticalWallFormation"})
    tick("_tacticalBloodBuffTimer",{"_tacticalBloodStreet"})
    tick("_tacticalEveryoneOutTimer",{})

    if (hero._tacticalArtilleryTimer or 0) > 0 then
        hero._tacticalArtilleryTimer =
            math.max(
                0,
                (hero._tacticalArtilleryTimer or 0) - dt
            )
    end


    if (hero._tacticalNoMercyTimer or 0) > 0 then
        hero._tacticalNoMercyTimer =
            math.max(
                0,
                (hero._tacticalNoMercyTimer or 0) - dt
            )
    end

    refreshHeroStackingTacticalHP(hero)
end

local function moveTowardX(value,target,step)
    if value < target then return math.min(value + step,target) end
    if value > target then return math.max(value - step,target) end
    return value
end

------------------------------------------------
-- UPDATE HEROES
------------------------------------------------

-- One hierarchy for both BLEED heroes, evaluated before every class update.
-- In particular, a living old target must not hide an Ethan breach.
local function getBleedRoleTargets(hero, candidates, team)
    local function alive(unit)
        return unit and not unit.removed and unit.dead ~= true
            and unit.isAlive and unit:isAlive()
    end
    local function isFence(unit)
        return (unit._fenceActive == true and (unit._fenceHP or 0)>0)
            or unit.unitType == "fence" or unit.unitType == "zomo_tarcza"
    end
    local function isIzzy(unit)
        return unit and (unit == izzy or unit.unitType == "izzy"
            or unit.summonType == "izzy")
    end
    local pools={{},{},{},{},{},{},{}}
    for _,enemy in ipairs(candidates or {}) do
        if alive(enemy) and enemy.stageEntryComplete ~= false
            and (enemy.combatEntryGrace or 0)<=0 then
            local kind=enemy.summonType or enemy.unitType
            local tier
            if alive(izzy) and isIzzy(enemy.target) then
                tier=1
            elseif not isFence(enemy) then
                local breached=false
                if kind == "ethan" and (enemy.pushMode or enemy.breakthroughMode) then
                    -- Compare against the local MELEE/TANK front, rather than
                    -- an infiltrating BLEED already running behind the Fence.
                    local frontX
                    for _,ally in ipairs(team or {}) do
                        if alive(ally) and not ally._carriedByHeroBin
                            and math.abs((ally.y or 0)-(enemy.y or 0))<=GAME_H*0.14 then
                            local class=getHeroDevelopmentClass(ally)
                            if class == "melee" or class == "tank" then
                                frontX=math.max(frontX or 0,ally.x or 0)
                            end
                        end
                    end
                    local crossed=(enemy.x or GAME_W)<GAME_W*0.50
                        or (frontX and (enemy.x or GAME_W)<frontX-GAME_W*0.025)
                    if crossed or alive(enemy.bleedInterceptTarget) then
                        enemy._bleedBrokeHeroLine=true
                    end
                    breached=enemy._bleedBrokeHeroLine == true
                end
                if breached then tier=2
                elseif kind == "pavel" then tier=3
                elseif kind == "london" then tier=4
                elseif kind == "ethan" then tier=5
                else tier=6 end
            else
                -- Last remaining targets: BLEED can attack the shield carrier.
                tier=7
            end
            if tier then pools[tier][#pools[tier]+1]=enemy end
        end
    end
    for rank,pool in ipairs(pools) do
        if #pool>0 then return pool,rank end
    end
    return {},nil
end

local function applyBleedRoleTarget(hero, pool, rank)
    hero._bleedRolePriority=rank
    -- Finish the animation against its original target, then reconsider on
    -- the next frame. Never redirect an already-started damage event.
    if hero.state == "attack" then return end
    local chosen
    for _,enemy in ipairs(pool) do
        if enemy == hero.target then chosen=enemy;break end
    end
    if not chosen then
        local distance=math.huge
        for _,enemy in ipairs(pool) do
            local dx=(enemy.x or 0)-(hero.x or 0)
            local dy=(enemy.y or 0)-(hero.y or 0)
            local d=dx*dx+dy*dy
            if d<distance then chosen=enemy;distance=d end
        end
    end
    hero.target=chosen
    hero._bleedBreakthroughActive=chosen ~= nil
    if chosen and hero.updateFacing then hero:updateFacing() end
end

-- RANGED GROUP TARGETING: shared slots, independent attack clocks.
local function rangedAlive(unit)
    return unit and not unit.removed and unit.isAlive and unit:isAlive()
end

local function rangedVisible(enemy)
    return rangedAlive(enemy) and enemy.stageEntryComplete ~= false
        and (enemy.combatEntryGrace or 0) <= 0
        and not (enemy.isHiddenFromRanged and enemy:isHiddenFromRanged())
end

local function rangedInRange(hero, enemy)
    local dx=math.abs(enemy.x-hero.x)
    local dy=math.abs(enemy.y-hero.y)
    -- Sebix's existing brick check has no minimum/Y restriction.
    if hero.unitType == "sebix" then return dx <= hero.maxRange end
    return dx >= (hero.minRange or 0) and dx <= hero.maxRange
        and dy <= (hero.rangeY or GAME_H)
end

local function rangedRank(hero, enemy, immediate)
    if rangedAlive(izzy) then
        local dx=math.abs(enemy.x-izzy.x)
        local dy=math.abs(enemy.y-izzy.y)
        local committed=(enemy.target==izzy or enemy.attackTarget==izzy or enemy.meleeTarget==izzy)
            and dx<=GAME_W*0.17 and dy<=GAME_H*0.16
        if committed or (dx<=GAME_W*0.065 and dy<=GAME_H*0.085) then return 1 end
    end
    if enemy==immediate then return 2 end
    if (activeArenaKind=="ZOMO" or (boloBossSpawned and not boloBossDefeated)) and enemy.unitType=="zomo_andrzej" then return 3 end
    if enemy.unitType=="pavel" then return 4 end
    if (enemy._fenceActive and (enemy._fenceHP or 0)>0)
        or enemy.unitType=="fence" or enemy.unitType=="zomo_tarcza" then return 5 end
    return 6
end

function prepareRangedGroupTargets(team, candidates)
    local visible, members, loads={}, {}, {}
    for _,enemy in ipairs(candidates or {}) do
        if rangedVisible(enemy) then visible[#visible+1]=enemy end
    end
    for _,hero in ipairs(team or {}) do
        hero._rangedGroupManaged=nil
        if rangedAlive(hero) and not hero._carriedByHeroBin
            and getHeroDevelopmentClass(hero)=="ranged" then
            members[#members+1]=hero
            hero._rangedGroupManaged=true
        end
    end
    -- FRANCO TARGET SPREAD: gdzie juz celuja Franco (jeden wybuch = jeden tlum).
    local francoAims={}
    local function francoAimsNear(hero,enemy)
        local n=0
        local rx=hero.aoeRadiusX or GAME_W*.075
        local ry=hero.aoeRadiusY or GAME_H*.055
        for _,aim in ipairs(francoAims) do
            if math.abs((aim.x or 0)-(enemy.x or 0))<=rx and math.abs((aim.y or 0)-(enemy.y or 0))<=ry then
                n=n+1
            end
        end
        return n
    end
    -- Started animations retain their target, even if range changes.
    local locked={}
    for _,hero in ipairs(members) do
        if hero.state=="pick" or hero.state=="throw" or hero.state=="melee" or hero.state=="attack" then
            local target
            if hero.state=="melee" then target=hero.meleeTarget or hero.target
            elseif hero.state=="throw" then target=hero.throwTarget or hero.target
            else target=hero.target end
            if rangedAlive(target) then
                locked[hero]=true
                hero._rangedGroupTarget=target
                loads[target]=(loads[target] or 0)+1
                if hero.unitType=="franco" then francoAims[#francoAims+1]=target end
            end
        end
    end
    for _,hero in ipairs(members) do
        if not locked[hero] then
            local immediate
            if hero.findImmediateThreat then immediate=hero:findImmediateThreat(visible)
            elseif hero.findMeleeThreat then immediate=hero:findMeleeThreat(visible) end
            local pools={{},{},{},{},{},{}}
            for _,enemy in ipairs(visible) do
                local rank=rangedRank(hero,enemy,immediate)
                if rangedInRange(hero,enemy) or rank<=2 then
                    pools[rank][#pools[rank]+1]=enemy
                end
            end
            local isFranco=hero.unitType=="franco"
            local francoMaxNear
            local function choose(pool, capped)
                local best,bestScore
                for _,enemy in ipairs(pool) do
                    local load=loads[enemy] or 0
                    -- FRANCO: najwyzej 1 Franco na tlum, 2 dopiero gdy brak innych.
                    local near=isFranco and francoAimsNear(hero,enemy) or 0
                    if (not capped or load<3) and not (capped and near>=(francoMaxNear or 2)) then
                        local dx,dy=enemy.x-hero.x,enemy.y-hero.y
                        local score=dx*dx+dy*dy
                        if isFranco then
                            -- Bertha ma wybuch obszarowy: zamiast dolaczac do grupy,
                            -- Franco unika tlumu, w ktory juz celuje inny Franco.
                            if near>0 then score=score+20*near*GAME_W*GAME_W
                            elseif enemy==hero._rangedGroupTarget then score=score-100*GAME_W*GAME_W end
                        -- Keep a valid assignment; otherwise fill an existing group.
                        elseif enemy==hero._rangedGroupTarget then score=score-100*GAME_W*GAME_W
                        elseif load>0 then score=score-10*GAME_W*GAME_W end
                        if isFranco and hero.countCluster then
                            score=score-hero:countCluster(enemy,pool)*GAME_W*GAME_W
                            -- FRANCO SPREAD: przy rownej grupie wybiera cel blizej swojego pasa.
                            if hero.formationY then
                                local laneDy=enemy.y-hero.formationY
                                score=score+laneDy*laneDy*4
                            end
                        end
                        if not best or score<bestScore then best,bestScore=enemy,score end
                    end
                end
                return best
            end
            local chosen
            if isFranco then
                -- 1) wolny tlum w zasiegu, 2) wolny tlum, do ktorego trzeba podejsc,
                -- 3) dopiero wtedy drugi Franco na ten sam tlum.
                francoMaxNear=1
                for rank,pool in ipairs(pools) do
                    chosen=choose(pool,rank>2)
                    if chosen then break end
                end
                if not chosen and not pools[1][1] and not pools[2][1] then
                    chosen=choose(visible,true)
                end
                francoMaxNear=2
            end
            if not chosen then
                for rank,pool in ipairs(pools) do
                    chosen=choose(pool,rank>2)
                    if chosen then break end
                end
            end
            -- Franco: drugi na tlum, do ktorego trzeba podejsc, zanim trzeci gdziekolwiek.
            if not chosen and isFranco and not pools[1][1] and not pools[2][1] then
                chosen=choose(visible,true)
            end
            francoMaxNear=nil
            -- All reachable slots occupied: allow overflow rather than idle.
            if not chosen then
                for _,pool in ipairs(pools) do
                    chosen=choose(pool,false)
                    if chosen then break end
                end
            end
            -- With nothing reachable, retain normal approach AI. Remote Pavels
            -- cannot displace any reachable lower-priority target above.
            if not chosen then chosen=choose(visible,false) end
            hero._rangedGroupTarget=chosen
            hero.target=chosen
            if chosen then
                loads[chosen]=(loads[chosen] or 0)+1
                if isFranco then francoAims[#francoAims+1]=chosen end
            end
        end
    end
    return visible
end
-- END RANGED GROUP TARGETING

-- IZZY DEFENSE ALARM: local emergency overrides ordinary breach quotas.
local function getIzzyDefenseEnemies(candidates)
    local pool={}
    if not rangedAlive(izzy) then return pool end
    for _,enemy in ipairs(candidates or {}) do
        local allowed=rangedAlive(enemy) and not enemy._carriedByHeroBin
            and not enemy.isDragged and enemy.stageEntryComplete~=false
        local alarm=false
        if allowed then
            local dx=math.abs(enemy.x-izzy.x)
            local dy=math.abs(enemy.y-izzy.y)
            local attacking=enemy.target==izzy or enemy.attackTarget==izzy or enemy.meleeTarget==izzy
            alarm=(attacking and dx<=GAME_W*.18 and dy<=GAME_H*.18)
                or (dx<=GAME_W*.085 and dy<=GAME_H*.10)
                or (enemy._izzyDefenseAlarm and dx<=GAME_W*.22 and dy<=GAME_H*.20)
        end
        if enemy then enemy._izzyDefenseAlarm=alarm or nil end
        if alarm then pool[#pool+1]=enemy end
    end
    return pool
end

local function applyIzzyDefenseTarget(hero,pool,loads)
    local cls=getHeroDevelopmentClass(hero)
    local managed=cls=='melee' or cls=='tank' or cls=='bleed' or cls=='ranged'
    local old=hero._izzyDefenseTarget
    hero._izzyDefenseTarget=nil
    if not managed or not rangedAlive(hero) or hero._carriedByHeroBin
        or hero.isDragged then return false end
    local locked=hero.state=='attack' or hero.state=='throw' or hero.state=='pick'
        or hero.state=='melee'
    if #pool==0 then
        if old and hero.target==old and not locked then hero.target=nil end
        return false
    end
    local chosen
    for _,enemy in ipairs(pool) do if enemy==old then chosen=enemy;break end end
    if not chosen then
        local bestLoad,bestDistance
        for _,enemy in ipairs(pool) do
            local load=loads[enemy] or 0
            local dx,dy=enemy.x-hero.x,enemy.y-hero.y
            local d=dx*dx+dy*dy
            if not chosen or load<bestLoad or (load==bestLoad and d<bestDistance) then
                chosen,bestLoad,bestDistance=enemy,load,d
            end
        end
    end
    hero._izzyDefenseTarget=chosen
    loads[chosen]=(loads[chosen] or 0)+1
    if not locked then
        hero.target=chosen
        if cls=='ranged' then hero._rangedGroupTarget=chosen end
        -- A fresh summon may defend before reaching its usual staging column.
        -- Finish the offscreen entrance; never teleport it to combat.
        if hero.state=='enter' and hero.x>=((StageLayout and StageLayout.combatLeftX) or 0)
            and math.abs(chosen.x-hero.x)<=GAME_W*.12
            and math.abs(chosen.y-hero.y)<=GAME_H*.13 then
            hero.state='combat'
            hero.isMoving=false
        end
    end
    return true
end
-- END IZZY DEFENSE ALARM

function updateHeroes(dt)

    if gate and gate.destroyed then
        updateStadiumRush(dt)
        return
    end

    local heroEnemyTargets =
        getHeroEnemyTargets()

    local rangedGroupVisible = prepareRangedGroupTargets(heroes, heroEnemyTargets)
    local izzyDefenseEnemies=getIzzyDefenseEnemies(heroEnemyTargets)
    local izzyDefenseLoads={}

    -- TACTICAL STUN dotyczy tylko ENEMY + schedulera.
    -- HERO, a szczegolnie RANGED, zachowuja normalne AI, zasieg i pozycje.
    -- Nie wolno im wchodzic do srodka grupy ani wracac sztucznie do IZZY.
    local globalStunOffense = false

    local gateAssaultActive =
        isGateAssaultActiveNow()

    local gateAssignments =
        gateAssaultActive
        and
        buildGateAssaultAssignments()
        or
        nil

    ------------------------------------------------
    -- PRZEBICIE FRONTU: OGRANICZENIE POSCIGU.
    --
    -- Gdy pojedynczy ENEMY przedrze sie na lewa polowe planszy,
    -- nie wolno mu sciagnac za soba calej grupy MELEE / TANK / BLEED.
    --
    -- Jesli zyje choc jeden RANGED, do jednego przebitego ENEMY
    -- wysylamy maksymalnie 1 frontowego HERO. RANGED nadal moze
    -- pomagac z dystansu.
    -- Jesli nie ma zadnego RANGED, wysylamy maksymalnie 2 frontowych HERO.
    --
    -- Pozostali frontowi HERO ignoruja przebitego ENEMY i dalej
    -- walcza z przeciwnikami pozostajacymi na froncie.
    ------------------------------------------------
    local breachLineX = GAME_W * 0.50
    local breachedEnemies = {}
    local breachedEnemySet = {}
    local hasUnbreachedEnemy=false

    for _, enemy in ipairs(heroEnemyTargets or {}) do
        if
            enemy
            and enemy.isAlive
            and enemy:isAlive()
            and enemy.stageEntryComplete ~= false
            and (enemy.x or GAME_W) < breachLineX
            -- Shield walls are frontline, regardless of their arena X.
            and not ((enemy._fenceActive and (enemy._fenceHP or 0)>0)
                or enemy.unitType=='fence' or enemy.unitType=='zomo_tarcza')
        then
            table.insert(breachedEnemies, enemy)
            breachedEnemySet[enemy] = true
        end
    end

    for _,enemy in ipairs(heroEnemyTargets or {}) do
        if enemy and enemy.isAlive and enemy:isAlive() and not enemy.removed
            and enemy.stageEntryComplete~=false and not breachedEnemySet[enemy] then
            hasUnbreachedEnemy=true
            break
        end
    end

    local hasLivingRanged = false
    for _, candidate in ipairs(heroes or {}) do
        if
            candidate
            and not candidate.removed
            and candidate.dead ~= true
            and candidate.state ~= "dead"
            and getHeroDevelopmentClass(candidate) == "ranged"
        then
            hasLivingRanged = true
            break
        end
    end

    local maxFrontRespondersPerBreach = hasLivingRanged and 1 or 2
    local breachAssignments = {}
    local breachLoad = {}
    for _, enemy in ipairs(breachedEnemies) do
        breachLoad[enemy] = 0
    end

    local function isBreachResponder(hero)
        if
            not hero
            or hero.removed
            or hero.dead == true
            or hero.state == "dead"
            or hero.unitType == "izzy"
            or hero.summonType == "izzy"
        then
            return false
        end

        local className = getHeroDevelopmentClass(hero)
        return
            className == "melee"
            or className == "tank"
            or className == "bleed"
    end

    -- Najpierw zachowujemy poprzednie poprawne przydzialy, zeby
    -- responder nie zmienial sie co klatke podczas biegu.
    for _, hero in ipairs(heroes or {}) do
        local oldTarget = hero and hero._breachResponseTarget or nil
        if
            isBreachResponder(hero)
            and oldTarget
            and breachedEnemySet[oldTarget]
            and (breachLoad[oldTarget] or 0) < maxFrontRespondersPerBreach
        then
            breachAssignments[hero] = oldTarget
            breachLoad[oldTarget] = (breachLoad[oldTarget] or 0) + 1
        elseif hero then
            hero._breachResponseTarget = nil
        end
    end

    -- BLEED responds first to an Ethan BREAKER; other breaches retain
    -- the existing MELEE -> BLEED -> TANK order.
    for _, enemy in ipairs(breachedEnemies) do
        while (breachLoad[enemy] or 0) < maxFrontRespondersPerBreach do
            local bestHero = nil
            local bestPriority = math.huge
            local bestDistance = math.huge

            for _, hero in ipairs(heroes or {}) do
                if isBreachResponder(hero) and not breachAssignments[hero] then
                    local className = getHeroDevelopmentClass(hero)
                    local ethanBreaker = (enemy.unitType == "ethan" or enemy.summonType == "ethan")
                        and (enemy.pushMode or enemy.breakthroughMode)
                    local priority =
                        ethanBreaker and className == "bleed" and 0
                        or className == "melee" and 1
                        or className == "bleed" and 2
                        or 3

                    local dx = (hero.x or 0) - (enemy.x or 0)
                    local dy = (hero.y or 0) - (enemy.y or 0)
                    local distance = dx * dx + dy * dy

                    if
                        not bestHero
                        or priority < bestPriority
                        or (priority == bestPriority and distance < bestDistance)
                    then
                        bestHero = hero
                        bestPriority = priority
                        bestDistance = distance
                    end
                end
            end

            if not bestHero then
                break
            end

            breachAssignments[bestHero] = enemy
            bestHero._breachResponseTarget = enemy
            breachLoad[enemy] = (breachLoad[enemy] or 0) + 1
        end
    end

    -- KRWAWICA: brak limitu Krakowiakow na jednego ENEMY.
    -- Smart targeting rozdziela cele miekko, ale cala zgraja moze skupic sie na jednym celu.

    for _, hero in ipairs(heroes) do

        if
            hero
            and
            not hero.removed
            and not hero._carriedByHeroBin
        then

            ------------------------------------------------
            -- SPECJALNY SZTURM BRAMY
            ------------------------------------------------
            local gateAssignment =
                gateAssignments
                and
                gateAssignments[hero]
                or
                nil

            if
                gateAssaultActive
                and
                gateAssignment
                and
                not gateAssignment.active
            then

                moveHeroToGateQueue(
                    hero,
                    gateAssignment.queueIndex,
                    dt
                )
                -- HERO w kolejce nie przechodzi przez swoje update():
                -- krew / blysk trafienia musza sie dograc.
                tickHeroBloodFx(hero, dt)

            else

            ------------------------------------------------
            -- OBRONA:
            -- melee dostaje tylko enemy, ktore weszly w strefe;
            -- long range dostaje pelna liste i moze normalnie
            -- atakowac zza plecow melee.
            ------------------------------------------------

            local targetsForHero =
                heroEnemyTargets

            if
                gateAssaultActive
                and
                (
                    hero == izzy
                    or
                    hero.unitType == "izzy"
                    or
                    hero.summonType == "izzy"
                )
            then
                targetsForHero = {}
            end

            if
                gateAssaultActive
                and
                gateAssignment
                and
                gateAssignment.active
            then

                local proxy =
                    prepareGateAttackProxy(
                        hero,
                        gateAssignment.slot
                    )

                targetsForHero = {
                    proxy
                }
            end

            if not gateAssaultActive and not globalStunOffense then
                targetsForHero = heroEnemyTargets
            end

            -- Lua ignoruje nadmiarowe argumenty:
            -- Sebix:update(dt, enemies, bricks)
            -- Alberto:update(dt, enemies)

            local izzyGateHoldX = nil

            if
                gateAssaultActive
                and
                (
                    hero == izzy
                    or
                    hero.unitType == "izzy"
                    or
                    hero.summonType == "izzy"
                )
            then
                izzyGateHoldX =
                    hero.x
            end

            ------------------------------------------------
            -- TACTICAL STUN: RANGED ma wtedy pelny zasieg planszy.
            -- Zmieniamy parametry tylko na czas pojedynczego update(),
            -- wiec po zakonczeniu STUN wracaja dokladnie stare wartosci.
            ------------------------------------------------
            local stunRangeRestore = nil
            local preUpdateHeroClass = getHeroDevelopmentClass(hero)

            -- CLEANUP po starej wersji TACTICAL STUN:
            -- stary kod zapisywal RANGED origin i po wygasnieciu wymuszal
            -- marsz/facing w lewo. Nowa wersja nie steruje pozycja HERO.
            if hero._stunReleaseOriginX ~= nil then
                hero._stunReleaseOriginX = nil
                if hero.state == "walk" and not hero.target then
                    hero.state = "idle"
                    hero.isMoving = false
                end
            end

            ------------------------------------------------
            -- CLASS ROLES V1
            -- TANK: ANCHOR przeciw pushowi Byka.
            -- RANGED: przy aktywnym Fence poluje na backline.
            -- BLEED: infiltruje Fence i wybiera nosicieli / backline.
            ------------------------------------------------
            if preUpdateHeroClass == "tank" then
                hero.pushResistance = 0.35
            end

            local activeFencePresent = false
            local activeBullCoverPresent = false
            for _,enemyCandidate in ipairs(heroEnemyTargets or {}) do
                if enemyCandidate and enemyCandidate.isAlive and enemyCandidate:isAlive() then
                    if
                        enemyCandidate._fenceActive == true
                        and (enemyCandidate._fenceHP or 0) > 0
                    then
                        activeFencePresent = true
                    end

                    if
                        BullTactic
                        and BullTactic.isFormationActiveForEnemy
                        and BullTactic.isFormationActiveForEnemy(enemyCandidate)
                    then
                        activeBullCoverPresent = true
                    end
                end
            end

            local function classPriorityTargets(sourceTargets, priorities)
                for _,wantedType in ipairs(priorities or {}) do
                    local picked = {}
                    for _,candidate in ipairs(sourceTargets or {}) do
                        if
                            candidate
                            and candidate.isAlive
                            and candidate:isAlive()
                            and (candidate.unitType == wantedType or candidate.summonType == wantedType)
                        then
                            table.insert(picked,candidate)
                        end
                    end
                    if #picked > 0 then return picked end
                end
                return nil
            end

            if preUpdateHeroClass == "ranged" then
                -- Keep the full visible pool for self-defense and physical AoE.
                -- The group assignment controls the actual primary throw target.
                targetsForHero = rangedGroupVisible
            end
            ------------------------------------------------
            -- TACTICAL STUN: TYLKO RANGED moze bic ENEMY za brama.
            -- MELEE / TANK / BLEED czyszcza przeciwnikow, ktorzy faktycznie
            -- weszli juz na arene. Gdy takich celow nie ma, wracaja powoli
            -- na linie oczekiwania zamiast dreptac przy granicy zasiegu.
            ------------------------------------------------
            local stunFrontWait = false

            if globalStunOffense and preUpdateHeroClass ~= "ranged" then
                local enteredTargets = {}
                for _, target in ipairs(heroEnemyTargets or {}) do
                    if target and target.stageEntryComplete ~= false then
                        table.insert(enteredTargets,target)
                    end
                end
                targetsForHero = enteredTargets

                local isFrontClass =
                    preUpdateHeroClass == "melee"
                    or preUpdateHeroClass == "tank"
                    or preUpdateHeroClass == "bleed"

                stunFrontWait = isFrontClass and #enteredTargets == 0
            end

            if globalStunOffense and preUpdateHeroClass == "ranged" then
                stunRangeRestore = {
                    minRange = hero.minRange,
                    maxRange = hero.maxRange,
                    rangeY = hero.rangeY,
                    seriesTargetRangeX = hero.seriesTargetRangeX,
                    seriesTargetRangeY = hero.seriesTargetRangeY
                }

                hero.minRange = 0
                hero.maxRange = GAME_W * 2.0

                if hero.rangeY ~= nil then
                    hero.rangeY = GAME_H * 2.0
                end
                if hero.seriesTargetRangeX ~= nil then
                    hero.seriesTargetRangeX = GAME_W * 2.0
                end
                if hero.seriesTargetRangeY ~= nil then
                    hero.seriesTargetRangeY = GAME_H * 2.0
                end
            end

            ------------------------------------------------
            -- PRZEBICIE FRONTU: przydzial 1:1 / 2:1.
            --
            -- RANGED pozostaje bez zmian i moze pomagac z dystansu.
            -- Dla MELEE / TANK / BLEED wybrany responder dostaje
            -- przebitego ENEMY jako priorytet. Pozostali nie widza
            -- przebitych ENEMY jako celow, wiec nie odwracaja sie wszyscy.
            ------------------------------------------------
            local breachHoldPosition = false
            local frontClassForBreach =
                preUpdateHeroClass == "melee"
                or preUpdateHeroClass == "tank"
                or preUpdateHeroClass == "bleed"

            if frontClassForBreach and #breachedEnemies > 0 and hasUnbreachedEnemy then
                local assignedBreach = breachAssignments[hero]

                if assignedBreach then
                    targetsForHero = { assignedBreach }
                    hero._breachResponseTarget = assignedBreach
                else
                    local filteredTargets = {}
                    for _, target in ipairs(targetsForHero or {}) do
                        if not breachedEnemySet[target] then
                            table.insert(filteredTargets, target)
                        end
                    end
                    targetsForHero = filteredTargets

                    if hero.target and breachedEnemySet[hero.target] then
                        hero.target = nil
                    end

                    -- Jesli jedynymi przeciwnikami sa ci, ktorzy sie przebili,
                    -- pozostali frontowi HERO maja pilnowac swojej pozycji,
                    -- a nie wracac do IZZY ani dolaczac do poscigu.
                    breachHoldPosition = #filteredTargets == 0
                end
            elseif hero then
                hero._breachResponseTarget = nil
            end

            -- BLEED has its own defensive role. Apply it AFTER the generic
            -- breach/fence filters, which otherwise hide the priority Ethan
            -- or freeze the hero assigned to a different front responder.
            if preUpdateHeroClass == "bleed" and not gateAssaultActive then
                local pool,rank=getBleedRoleTargets(hero,heroEnemyTargets,heroes)
                targetsForHero=pool
                breachHoldPosition=false
                if rank ~= 2 then hero._breachResponseTarget=nil end
                applyBleedRoleTarget(hero,pool,rank)
            end

            local defendingIzzy=false
            if not gateAssaultActive then
                defendingIzzy=applyIzzyDefenseTarget(hero,izzyDefenseEnemies,izzyDefenseLoads)
                if defendingIzzy then
                    targetsForHero=izzyDefenseEnemies
                    breachHoldPosition=false
                    hero._breachResponseTarget=hero._izzyDefenseTarget
                end
            end

            ------------------------------------------------
            -- HERO przywolani podczas aktywnego presetu dostaja
            -- pozostala czesc x2 HP / x2 DMG.
            ------------------------------------------------

            if (tacticalNoMercyTimer or 0) > 0 then
                applyStackingTacticalBuff(
                    hero,
                    "_tacticalNoMercyTimer",
                    tacticalNoMercyTimer
                )
            end

            ------------------------------------------------
            -- PUSH ma pierwszenstwo nad nowym targetem.
            -- Trwajacy ATTACK moze dokonczyc aktualny cios.
            ------------------------------------------------
            if
                HeroTacticalPositioning
                and not defendingIzzy
                and
                HeroTacticalPositioning:shouldForcePresetPositioning(hero)
                and hero.state ~= "attack"
            then

                local mayStrikeDuringPush =
                    HeroTacticalPositioning:
                        isHeroAttackReadyDuringPush(
                            hero
                        )

                if not mayStrikeDuringPush then
                    -- Wrog w zwarciu i gotowy cios: bijemy go w trakcie pchania.
                    -- Wczesniej target byl kasowany w kazdej klatce, wiec klin
                    -- nigdy nie mogl zlapac celu i stal bez ciosu.
                    local contact = findTacticalPushContactEnemy(hero)
                    if contact and tacticalPushAttackReady(hero) then
                        hero.target = contact
                        targetsForHero = {contact}
                    else
                        -- Cooldown / brak kontaktu:
                        -- kontynuujemy marsz i fizyczny push.
                        hero.target = nil
                        targetsForHero = {}
                    end
                end
                -- Jesli atak jest gotowy i target jest w zwarciu,
                -- NIE kasujemy targetu. Klasa wykonuje normalny cios.
            end

            ------------------------------------------------
            -- Tymczasowy MOVE SPEED bez zmiany tempa klatek WALK.
            ------------------------------------------------
            local tacticalOriginalMoveSpeed =
                hero.moveSpeed

            if
                HeroTacticalPositioning
                and tacticalOriginalMoveSpeed
            then
                hero.moveSpeed =
                    HeroTacticalPositioning:getTemporaryMoveSpeed(hero)
                    or tacticalOriginalMoveSpeed
            end

            hero:update(
                dt,
                targetsForHero,
                bricks,
                bottles,
                medkits,
                heroes,
                bigBerthas
            )

            if tacticalOriginalMoveSpeed then
                hero.moveSpeed =
                    tacticalOriginalMoveSpeed
            end

            if stunRangeRestore then
                hero.minRange = stunRangeRestore.minRange
                hero.maxRange = stunRangeRestore.maxRange
                hero.rangeY = stunRangeRestore.rangeY
                hero.seriesTargetRangeX = stunRangeRestore.seriesTargetRangeX
                hero.seriesTargetRangeY = stunRangeRestore.seriesTargetRangeY
            end

            ------------------------------------------------
            -- Jezeli HERO nie zostal wybrany do poscigu i nie ma innych
            -- przeciwnikow na froncie, zachowuje pozycje sprzed update().
            -- To blokuje stare no-target AI, ktore potrafilo sciagac go
            -- w lewo za uciekajacym ENEMY / w strone IZZY.
            ------------------------------------------------
            if
                breachHoldPosition
                and hero
                and not hero.removed
                and hero.dead ~= true
                and hero.state ~= "dead"
            then
                hero.x = tacticPreviousX or hero.x
                hero.target = nil
                hero.isMoving = false
                if hero.state == "walk" or hero.state == "idle" then
                    hero.state = "combat_hold"
                end
            end

            updateTacticalSpartanBuff(hero,dt)

            ------------------------------------------------
            -- BLOKADA WYMUSZONEGO RUCHU DLA MARTWYCH HERO.
            -- hero:update() moze w tej samej klatce ustawic stan DEAD.
            -- Od tego momentu zadna logika HUD/taktyczna/formacyjna nie moze
            -- juz zmieniac X zwlok. Klatka death zostaje dokladnie tam,
            -- gdzie HERO zginal, i tylko normalnie znika.
            ------------------------------------------------
            local heroCanUseForcedMovement =
                hero
                and not hero.removed
                and hero.dead ~= true
                and hero.state ~= "dead"

            ------------------------------------------------
            -- STUN TACTICAL: zachowanie formacji.
            -- RANGED wychodzi do polowy planszy i ma pelny zasieg.
            -- MELEE / TANK / BLEED NIE wchodza za brame. Jesli nie maja
            -- juz celu na arenie, spokojnie wracaja do X=50% i tam STOJA.
            ------------------------------------------------
            local heroClass = getHeroDevelopmentClass(hero)
            if heroCanUseForcedMovement and globalStunOffense then
                if heroClass == "ranged" then
                    if not hero._stunReleaseOriginX then
                        hero._stunReleaseOriginX = hero.x
                    end

                    local releaseX = GAME_W * 0.50
                    local speed = math.max(hero.moveSpeed or 0, GAME_W * 0.080)
                    if (hero.x or 0) < releaseX then
                        local oldX = hero.x or releaseX
                        hero.x = moveTowardX(oldX, releaseX, speed * dt)
                        if math.abs(hero.x - oldX) > 0.01 then
                            hero.facing = 1
                            hero.isMoving = true
                            if hero.state ~= "dead" then hero.state = "walk" end
                            if hero.updateWalkAnimation then hero:updateWalkAnimation(dt) end
                        end
                    end
                else
                    -- Stary release zapisywal origin takze MELEE i po STUN-ie
                    -- potrafil trzymac je w sztucznym stanie powrotu.
                    hero._stunReleaseOriginX = nil
                end

                if stunFrontWait then
                    local waitX = GAME_W * 0.50
                    local oldX = tacticPreviousX or hero.x or waitX
                    local speed = math.max(
                        (hero.moveSpeed or 0) * 0.55,
                        GAME_W * 0.035
                    )
                    local newX = moveTowardX(oldX,waitX,speed * dt)

                    hero.x = newX
                    hero.target = nil
                    hero.facing = 1

                    if math.abs(newX - oldX) > 0.01 then
                        -- Gdy wraca z prawej strony, facing pozostaje w prawo,
                        -- wiec wizualnie truchta do tylu zamiast jechac na lyzwach.
                        hero.isMoving = true
                        if hero.state ~= "dead" then hero.state = "walk" end
                        if hero.updateWalkAnimation then hero:updateWalkAnimation(dt) end
                    else
                        hero.x = waitX
                        hero.isMoving = false
                        if hero.state == "walk" or hero.state == "idle" then
                            hero.state = "combat_hold"
                        end
                    end
                end
            elseif heroCanUseForcedMovement and hero._stunReleaseOriginX then
                -- Po STUN formacja wraca plynnie i Z ANIMACJA CHODZENIA.
                local returnX = hero._stunReleaseOriginX
                local speed = math.max(hero.moveSpeed or 0, GAME_W * 0.060)
                local oldX = hero.x or returnX
                hero.x = moveTowardX(oldX, returnX, speed * dt)

                if math.abs(hero.x - oldX) > 0.01 then
                    hero.facing = (returnX >= oldX) and 1 or -1
                    hero.isMoving = true
                    if hero.state ~= "dead" then hero.state = "walk" end
                    if hero.updateWalkAnimation then hero:updateWalkAnimation(dt) end
                end

                if math.abs((hero.x or returnX) - returnX) <= 1 then
                    hero.x = returnX
                    hero._stunReleaseOriginX = nil
                end
            end

            if heroCanUseForcedMovement and izzyGateHoldX then
                hero.x = izzyGateHoldX
                hero.target = nil
                hero.isMoving = false

                if hero.state == "walk" then
                    hero.state = "idle"
                end
            end

            end -- active gate attacker / normal hero
        end
    end
end


------------------------------------------------
-- DECK HERO DEATH RECYCLING
--
-- Karta HERO trafia do stosu zuzytych dopiero w chwili
-- smierci jednostki, ktora zostala z niej przywolana.
------------------------------------------------

function updateDeckHeroDeaths()

    if not battleDeckManager then
        return
    end

    for _, hero in ipairs(heroes or {}) do

        if
            hero
            and
            hero._deckCardUID
            and
            hero._deckReturnedOnDeath ~= true
        then

            local alive = true

            if hero.dead == true then
                alive = false

            elseif hero.isAlive then
                alive = hero:isAlive()
            end

            if not alive then

                hero._deckReturnedOnDeath =
                    true

                local heroId =
                    battleDeckManager:beginHeroDeathRecycle(
                        hero._deckCardUID
                    )

                if heroId then

                    local function commitDeadHeroCard()
                        if battleDeckManager then
                            battleDeckManager:commitHeroDeath(
                                heroId
                            )
                        end
                    end

                    if
                        stageHUD
                        and
                        stageHUD.animateHeroDeadToDeck
                    then

                        stageHUD:animateHeroDeadToDeck(
                            hero.x,
                            hero.y + GAME_H * 0.080,
                            commitDeadHeroCard
                        )

                    else

                        -- Bez HUD nie blokujemy mechaniki decku.
                        commitDeadHeroCard()
                    end
                end
            end
        end
end
end


------------------------------------------------
-- UPDATE ENEMIES
------------------------------------------------

------------------------------------------------
-- WALL BLOCK HOOK DLA LONDONA
------------------------------------------------
function isLondonBlockedByWall(enemy)

    return
        HeroTacticalPositioning
        and
        HeroTacticalPositioning:isEnemyBlockedByDefensiveWall(
            enemy
        )
        == true
end


function getEnemyHeroTargets()

    local ordinaryHeroes = {}

    for _, hero in ipairs(heroes or {}) do

        if
            hero
            and
            hero.unitType ~= "izzy"
            and
            hero.isAlive
            and
            hero:isAlive()
        then

            table.insert(
                ordinaryHeroes,
                hero
            )
        end
    end

    ------------------------------------------------
    -- IZZY TARGET SAFETY
    --
    -- 3+ zwyklych HERO:
    -- enemy musza najpierw walczyc z druzyna.
    -- IZZY nie jest jeszcze legalnym celem.
    --
    -- 0-2 zwyklych HERO:
    -- IZZY dolacza do puli legalnych targetow.
    -- Nie dostaje automatycznie priorytetu; AI nadal
    -- wybiera cel wedlug swoich normalnych zasad.
    ------------------------------------------------
    if #ordinaryHeroes > 2 then
        return ordinaryHeroes
    end

    local targets = {}

    for _, hero in ipairs(ordinaryHeroes) do
        table.insert(
            targets,
            hero
        )
    end

    if
        izzy
        and
        izzy.isAlive
        and
        izzy:isAlive()
    then
        table.insert(
            targets,
            izzy
        )
    end

    return targets
end


-- BULL_COVER / FENCE WALL
-- Enemy wchodza z prawej i ida w lewo.
-- Fence ma byc pierwsza linia; Byki i pozostala eskorta nie moga
-- wyprzedzic zywego muru Fence z tej samej minifali.
-- A wall whose entire original escort died has no formation left to protect.
-- Release only after every scheduled part has finished spawning. Unrelated
-- later minis cannot keep an old wall active; former carriers are not escorts.
local function releaseOrphanedEnemyFences()
    if not EnemyFence or not EnemyFence.isActive or not EnemyFence.breakShield then return end
    local seen = {}
    for _,enemy in ipairs(enemies or {}) do
        local group = enemy._fenceCleanupGroup
        if group and not seen[group] and not group.released
            and group.pendingGroups == 0 and group.expectedEscorts > 0 then
            seen[group] = true
            local escortAlive = false
            for _,member in ipairs(group.members) do
                local unit = member.unit
                if not member.carrier and unit and not unit.removed and not unit.dead
                    and unit.isAlive and unit:isAlive() then
                    escortAlive = true
                    break
                end
            end
            if not escortAlive then
                group.released = true
                for _,member in ipairs(group.members) do
                    local unit = member.unit
                    if member.carrier and unit and not unit.removed and not unit.dead
                        and unit.isAlive and unit:isAlive() then
                        if EnemyFence.isActive(unit) then
                            EnemyFence.breakShield(unit,"escort_lost")
                        end
                        -- Remove Bull formation constraints as well as the shield.
                        -- Leave Ethan's carrier marker intact: a former carrier
                        -- must never be mistaken for a waiting assault runner.
                        unit._bullCoverMode = nil
                        unit._bullCoverGroup = nil
                        unit._bullCoverRole = nil
                        unit._bullCoverHoldMinX = nil
                        unit._bullCleanV2 = nil
                        unit._bullCleanV2Hold = nil
                        unit._bullCleanV2TargetY = nil
                        unit._pavelCoverFence = nil
                        unit._zomoEscortMinX = nil
                    end
                end
            end
        end
    end
end

function updateEnemies(dt)

    -- BOLO VICTORY ROUT: po smierci bossa zadne ENEMY nie walczy ani nie wbiega.
    -- Ruch jest rysowany przez zwykle draw() jednostek przez 4.2 s przejscia.
    if boloBossDefeated and (pendingStageClearData or stageClearScreen) then
        for _, enemy in ipairs(enemies or {}) do
            if enemy and not enemy.removed and enemy.unitType ~= "bolo"
                and (not enemy.isAlive or enemy:isAlive()) then
                enemy._boloEscapeSpeed = enemy._boloEscapeSpeed
                    or (GAME_W * (0.29 + math.random() * 0.055))
                enemy.facing = 1
                enemy.state = "walk"
                enemy.x = (enemy.x or 0) + enemy._boloEscapeSpeed * dt
                enemy.y = math.max(GAME_H * 0.12, math.min(GAME_H * 0.90,
                    (enemy.y or GAME_H * 0.5) + (enemy._boloEscapeLane or 0) * dt))
                enemy._boloEscapeLane = enemy._boloEscapeLane
                    or (math.random(-24,24))
                if enemy.updateWalkAnimation then enemy:updateWalkAnimation(dt) end
                if enemy.x > GAME_W + GAME_W * 0.16 then enemy.removed = true end
            end
        end
        return
    end

    releaseOrphanedEnemyFences()
    if updateEnemyFenceSystem then updateEnemyFenceSystem(dt) end

    local ordinaryHeroCount = 0
    for _,hero in ipairs(heroes or {}) do
        if hero and not hero.removed and hero.unitType ~= "izzy" and hero.isAlive and hero:isAlive() then
            ordinaryHeroCount = ordinaryHeroCount + 1
        end
    end

    if ordinaryHeroCount > 0 then
        enemyIzzyRushEligible = true
        enemyIzzyRushTimer = 0
        enemyIzzyRushActive = false
    elseif enemyIzzyRushEligible == true then
        enemyIzzyRushTimer = math.min(999, (enemyIzzyRushTimer or 0) + dt)
        if enemyIzzyRushActive ~= true and enemyIzzyRushTimer >= 3.0 then
            enemyIzzyRushActive = true
            if EnemyFence and EnemyFence.breakAll then
                EnemyFence.breakAll("izzy_rush")
            elseif breakAllEnemyFences then
                breakAllEnemyFences("izzy_rush")
            end
        end
    end

    updateZomoCorridorTactics(dt)

    local heroTargets = getEnemyHeroTargets()

    for _, enemy in ipairs(enemies) do
        if enemy and not enemy.removed then

            ------------------------------------------------
            -- COMBAT ENTRY GRACE
            ------------------------------------------------
            if (enemy.combatEntryGrace or 0) > 0 then
                enemy.combatEntryGrace =
                    math.max(
                        0,
                        enemy.combatEntryGrace - dt
                    )
            end

            -- ENEMY, ktory pojawil sie juz PO zagraniu TACTICAL STUN,
            -- dziedziczy pozostaly czas okna natychmiast po spawnie.
            if
                (tacticalGlobalStunTimer or 0) > 0
                and enemy.isAlive
                and enemy:isAlive()
                and (enemy.globalStunTimer or 0) <= 0
            then
                applyGlobalEnemyStun(
                    enemy,
                    tacticalGlobalStunTimer
                )
            end

            if enemy._carriedByHeroBin then
                enemy.target = nil
                enemy.isMoving = false
                if enemy.updateEffects then enemy:updateEffects(dt) end
            elseif updateGlobalEnemyStun(enemy, dt) then
                -- Globalny stun zatrzymuje AI, ruch i ataki, ale NIE moze
                -- zamrazac efektow wizualnych jednostki. Krew / push / inne
                -- efekty musza dalej dostawac dt i normalnie znikac.
                if enemy.updateEffects then
                    enemy:updateEffects(dt)
                elseif enemy.updateBloodBursts then
                    enemy:updateBloodBursts(dt)
                end
            elseif BullTactic and BullTactic.updateCleanV2Unit
                and BullTactic.updateCleanV2Unit(enemy,dt) then
                -- Waiting bulls follow the shield wall; normal attack AI is paused.
            else
                -- Active from the FIRST frame of entry, not only after
                -- StageLayout has marked the unit as combat-ready.
                enemy._zomoEscortMinX = getCleanEscortFloor(enemy)
                local entryActive = false
                if enemy.stageEntryComplete == false
                    and StageLayout and StageLayout.updateEnemyEntry then
                    local covered=EnemyFence and EnemyFence.getPavelCoverAnchor
                        and EnemyFence.getPavelCoverAnchor(enemy)
                    local assaultHeld=EnemyFence and EnemyFence.isEthanAssaultHeld
                        and EnemyFence.isEthanAssaultHeld(enemy)
                    if not covered and not assaultHeld then entryActive = StageLayout.updateEnemyEntry(enemy, dt) end
                end

                if not entryActive then
                    local fenceHandled =
                        updateEnemyFenceCarrier
                        and updateEnemyFenceCarrier(enemy,dt,heroTargets)
                        or false

                    if not fenceHandled then
                        enemy:update(dt, heroTargets, bricks, bottles, bigBerthas)
                    end
                elseif enemy.updateEffects then
                    -- Tak samo podczas kontrolowanego wejscia na arene:
                    -- nie zamrazamy juz aktywnych efektow trafienia.
                    enemy:updateEffects(dt)
                elseif enemy.updateBloodBursts then
                    enemy:updateBloodBursts(dt)
                end
                -- Secondary safeguard: AI / avoidance cannot move an escorted
                -- runner or support ahead of the moving shield wall.
                local escortFloor=getCleanEscortFloor(enemy)
                if escortFloor then enemy.x=math.max(enemy.x or escortFloor,escortFloor) end
                if enemy._bullCoverMode and BullTactic and BullTactic.getEscortFloor then
                    local bullFloor = BullTactic.getEscortFloor(enemy,enemies)
                    enemy._bullCoverHoldMinX = bullFloor
                    if bullFloor then enemy.x=math.max(enemy.x or bullFloor,bullFloor) end
                end

            end
        end
    end

end


------------------------------------------------
-- STAGE 16:9 - OGRANICZENIA ARENY
------------------------------------------------

function applyStageArenaBounds()

    local livingEnemyCount = 0
    for _, enemy in ipairs(enemies or {}) do
        if enemy and enemy.isAlive and enemy:isAlive() then
            livingEnemyCount = livingEnemyCount + 1
        end
    end

    for _, hero in ipairs(heroes or {}) do
        if hero and not hero.removed then
            hero.y = StageLayout.clampMoveY(hero.y)
            local gateAssaultOpen =
                gateAssaultStarted == true
                or (gate and gate.destroyed == true)
                or (gate and gate.isDeveloperZomoTruck and gate.vehicleArrived and not gate:hasLivingZomo())

            if hero.unitType ~= "izzy" and not gateAssaultOpen then
                local heroClass = getHeroDevelopmentClass(hero)
                local stunRelease = isGlobalEnemyStunActiveNow()
                local maxHeroX = StageLayout.combatRightX

                if stunRelease and heroClass == "ranged" then
                    maxHeroX = math.max(maxHeroX, GAME_W * 0.50)
                end

                -- Podczas powrotu po STUN nie teleportujemy jednostki
                -- na linie; updater wyzej cofa ja plynnie.
                if not hero._stunReleaseOriginX and hero.x > maxHeroX then
                    hero.x = maxHeroX
                end
            end
        end
    end

    for _, enemy in ipairs(enemies or {}) do
        if enemy and not enemy.removed and enemy.stageEntryComplete ~= false then
            enemy.y = StageLayout.clampMoveY(enemy.y)
            local gateMaxX = StageLayout.enemyGateMaxX(enemy.y)
            if enemy.x > gateMaxX then enemy.x = gateMaxX end
        end
    end
end


function updateStadiumGateVisualState()

    if not stadiumScene then
        return
    end

    local shouldOpen =
        (gate and gate.destroyed == true)
        or levelWaveSpawning == true

    if not shouldOpen then

        for _, enemy in ipairs(enemies or {}) do

            if
                enemy
                and
                not enemy.removed
                and
                enemy.stageEntryComplete == false
            then

                shouldOpen = true
                break
            end
        end
    end

    stadiumScene:setGateOpen(
        shouldOpen
    )
end


------------------------------------------------
-- UPDATE BRICKS
------------------------------------------------

function updateBricks(dt)

    for _, brick in ipairs(bricks) do

        if
            brick
            and
            not brick.removed
        then

            brick:update(dt)
        end
    end
end


------------------------------------------------
-- UPDATE BOTTLES
------------------------------------------------

function updateBottles(dt)

    for _, bottle in ipairs(bottles or {}) do

        if bottle and not bottle.removed then
            bottle:update(dt)
        end
    end
end


------------------------------------------------
-- UPDATE GAS GRENADES
------------------------------------------------

function updateGasGrenades(dt)
    for _, grenade in ipairs(gasGrenades or {}) do
        if grenade and not grenade.removed then
            grenade:update(dt,heroes)
        end
    end
end


------------------------------------------------
-- UPDATE MEDKITS
------------------------------------------------

function updateMedkits(dt)

    for _, medkit in ipairs(medkits or {}) do

        if medkit and not medkit.removed then

            medkit:update(
                dt,
                heroes
            )
        end
    end
end


------------------------------------------------
-- UPDATE BIG BERTHA
------------------------------------------------

function updateBigBerthas(dt)

    for _, projectile in ipairs(bigBerthas or {}) do

        if projectile
        and not projectile.removed then


            projectile:update(dt)
        end
    end
end



------------------------------------------------
-- UPDATE SMALL FLYING BINS
------------------------------------------------
function updateFlyingBins(dt)
    for _,projectile in ipairs(flyingBins or {}) do
        if projectile and not projectile.removed then
            projectile:update(dt)
        end
    end
end

------------------------------------------------
-- CLEANUP
------------------------------------------------

function cleanupRemoved()

    for i = #heroes, 1, -1 do

        if
            heroes[i]
            and
            heroes[i].removed
        then

            table.remove(
                heroes,
                i
            )
        end
    end

    for i = #enemies, 1, -1 do

        if
            enemies[i]
            and
            enemies[i].removed
        then

            table.remove(
                enemies,
                i
            )
        end
    end

    for i = #bricks, 1, -1 do

        if
            bricks[i]
            and
            bricks[i].removed
        then

            table.remove(
                bricks,
                i
            )
        end
    end

    for i = #bottles, 1, -1 do

        if
            bottles[i]
            and
            bottles[i].removed
        then

            table.remove(
                bottles,
                i
            )
        end
    end

    for i = #gasGrenades, 1, -1 do
        if
            gasGrenades[i]
            and
            gasGrenades[i].removed
        then
            table.remove(gasGrenades,i)
        end
    end

    for i = #medkits, 1, -1 do

        if
            medkits[i]
            and
            medkits[i].removed
        then

            table.remove(
                medkits,
                i
            )
        end
    end


    for i = #bigBerthas, 1, -1 do

        if
            bigBerthas[i]
            and
            bigBerthas[i].removed
        then

            table.remove(
                bigBerthas,
                i
            )
        end
    end

    for i = #flyingBins, 1, -1 do
        if flyingBins[i] and flyingBins[i].removed then
            table.remove(flyingBins, i)
        end
    end

    for i = #burningBins, 1, -1 do
        if burningBins[i] and burningBins[i].removed then
            table.remove(burningBins, i)
        end
    end

end


------------------------------------------------
-- Y SORT
------------------------------------------------

function buildUnitDrawList()

    local list = {}

    for _, hero in ipairs(heroes) do

        if
            hero
            and
            not hero.removed
        then

            table.insert(
                list,
                hero
            )
        end
    end

    for _, enemy in ipairs(enemies) do

        if
            enemy
            and
            not enemy.removed
        then

            table.insert(
                list,
                enemy
            )
        end
    end

    for _, bin in ipairs(burningBins or {}) do
        if bin and not bin.removed then
            table.insert(list, bin)
        end
    end

    -- Parada STAGE CLEAR: biegacze w tym samym sortowaniu co jednostki.
    if pendingStageClearData and not pendingStageClearData.finalBoss then
        for _, r in ipairs(pendingStageClearData.runners or {}) do
            table.insert(list, r)
        end
    end

    -- wyższe Y najpierw,
    -- niższe Y później

    table.sort(
        list,

        function(a, b)

            return
                a.y >
                b.y
        end
    )

    return list
end


------------------------------------------------
-- HERO BUTTON
------------------------------------------------

function drawHeroButton(button)

    if not button.image then
        return
    end

    local remaining =
        heroCooldownRemaining[
            button.unitType
        ]
        or
        0

    local ready =
        remaining <= 0

    local cost =
        getHeroRespectCost(
            button.unitType
        )

    local enoughRespect =
        respect >= cost

    pushMatrix()
    pushStyle()

    translate(
        button.x,
        button.y
    )

    scale(
        button.scale
    )

    if
        not ready
        or
        not enoughRespect
    then

        tint(
            130,
            130,
            130,
            145
        )
    end

    sprite(
        button.image,
        0,
        0
    )

    popStyle()
    popMatrix()


    ------------------------------------------------
    -- COOLDOWN
    ------------------------------------------------

    if not ready then

        pushStyle()

        fill(
            255,
            255,
            255,
            240
        )

        font(
            "VCROSDMono"
        )

        fontSize(18)
        textMode(CENTER)

        text(
            tostring(
                math.ceil(
                    remaining
                )
            ),
            button.x,
            button.y
        )

        popStyle()
    end


    ------------------------------------------------
    -- KOSZT RESPECT POD PRZYCISKIEM
    ------------------------------------------------

    pushStyle()

    if enoughRespect then
        fill(
            255,
            255,
            255,
            230
        )
    else
        fill(
            180,
            180,
            180,
            190
        )
    end

    font(
        "VCROSDMono"
    )

    fontSize(13)
    textMode(CENTER)

    text(
        "R" .. tostring(cost),
        button.x,
        button.y - GAME_H * 0.045
    )

    popStyle()
end


------------------------------------------------
-- TEST UI
------------------------------------------------

function drawWaveButton(button)

    pushStyle()

    rectMode(CENTER)

    fill(
        20,
        20,
        20,
        180
    )

    stroke(
        255,
        255,
        255,
        180
    )

    strokeWidth(1)

    rect(
        button.x,
        button.y,
        button.w,
        button.h
    )

    fill(255)

    font(
        "VCROSDMono"
    )

    fontSize(18)

    textMode(CENTER)

    text(
        tostring(
            button.count
        ),
        button.x,
        button.y
    )

    popStyle()
end


function isTouchInsideWaveButton(
    touch,
    button
)

    return
        touch.x >=
        button.x -
        button.w * 0.5
        and
        touch.x <=
        button.x +
        button.w * 0.5
        and
        touch.y >=
        button.y -
        button.h * 0.5
        and
        touch.y <=
        button.y +
        button.h * 0.5
end


function drawBattleUI()

    if USE_NEW_HERO_UI then
        drawBattleHeroUI()
        return
    end

    ------------------------------------------------
    -- HERO BUTTONS
    ------------------------------------------------

    drawHeroButton(
        testSebixButton
    )

    drawHeroButton(
        testAlbertoButton
    )

    drawHeroButton(
        testChudyButton
    )

    drawHeroButton(
        testKrakowiakButton
    )


    drawHeroButton(
        testWariatButton
    )


    drawHeroButton(
        testOjciecButton
    )


    drawHeroButton(
        testMariaButton
    )

    drawHeroButton(
        testFrancoButton
    )


    drawHeroButton(
        testSashaButton
    )


    drawHeroButton(
        testSzajbaButton
    )


    ------------------------------------------------
    -- RESPECT INFO
    ------------------------------------------------

    pushStyle()

    fill(
        255,
        255,
        255,
        240
    )

    font(
        "VCROSDMono"
    )

    fontSize(17)
    textMode(CENTER)

    text(
        "RESPECT: "
        ..
        tostring(
            math.floor(
                respect + 0.001
            )
        )
        ..
        "/"
        ..
        tostring(
            math.floor(
                respectMax
            )
        ),
        GAME_W * 0.50,
        GAME_H * 0.825
    )

    popStyle()




end



------------------------------------------------
-- CENTRAL GAME AUDIO V2
-- Muzyka + SFX walki + glosnosc / mute.
-- Wszystkie assety sa mapowane statycznie, bez asset[id].
------------------------------------------------

GameAudio = GameAudio or {}

local function gameAudioNow()
    return ElapsedTime or 0
end

local function gameAudioClamp(v,minV,maxV)
    if v < minV then return minV end
    if v > maxV then return maxV end
    return v
end

if GameAudio.initialized ~= true then
    GameAudio.initialized = true
    GameAudio.enabled = true
    GameAudio.musicVolume = 0.55
    GameAudio.sfxVolume = 0.80
    GameAudio.currentMusic = nil
    GameAudio.lastGlobalHero = -999
    GameAudio.lastPain = -999
    GameAudio.nextFightKickAt = -999
    GameAudio.fightKickBurstLeft = 0
    GameAudio.lastGlass = -999
    GameAudio.lastBrick = -999
    GameAudio.lastBat = -999
    GameAudio.batSource = nil
    GameAudio.batStopAt = -999
    GameAudio.lastPush = -999
    GameAudio.lastHard = -999
    GameAudio.lastIndex = {}

    if readLocalData then
        local savedEnabled = readLocalData("hooligans_audio_enabled")
        local savedMusicVolume = readLocalData("hooligans_music_volume")
        local savedSfxVolume = readLocalData("hooligans_sfx_volume")
        local legacyVolume = readLocalData("hooligans_audio_volume")
        if savedEnabled ~= nil then
            GameAudio.enabled = savedEnabled == true or savedEnabled == 1
        end
        if type(savedMusicVolume) == "number" then
            GameAudio.musicVolume = gameAudioClamp(savedMusicVolume,0,1)
        elseif type(legacyVolume) == "number" then
            GameAudio.musicVolume = gameAudioClamp(legacyVolume,0,1)
        end
        if type(savedSfxVolume) == "number" then
            GameAudio.sfxVolume = gameAudioClamp(savedSfxVolume,0,1)
        elseif type(legacyVolume) == "number" then
            GameAudio.sfxVolume = gameAudioClamp(legacyVolume,0,1)
        end
    end
end

function isGameAudioEnabled()
    return GameAudio.enabled ~= false
end

function getGameMusicVolume()
    return GameAudio.musicVolume or 0.55
end

local BATTLE_MUSIC_FADE_SECONDS = 5

local function gameAudioPlaybackMusicVolume()
    local volume = getGameMusicVolume()
    if gameState == "story_intro" and storyIntroScreen and storyIntroScreen.musicScale then
        volume = volume * storyIntroScreen.musicScale
    end
    if GameAudio.currentMusic == "gametheme" and GameAudio.battleMusicStartedAt then
        local elapsed = gameAudioNow() - GameAudio.battleMusicStartedAt
        return volume * gameAudioClamp(elapsed / BATTLE_MUSIC_FADE_SECONDS,0,1)
    end
    return volume
end

function getGameSfxVolume()
    return GameAudio.sfxVolume or 0.80
end

-- Zgodnosc ze starszym kodem: stara funkcja zwraca glosnosc efektow.
function getGameAudioVolume()
    return getGameSfxVolume()
end

-- Recorded Izzy voice: one shared channel, no captions.
GameIzzyVoice = {lastIndex={}}
GameBoloVoice = {boss=nil,remaining=nil}
GameWorldMapEntryVoice = {screen=nil,visible=false,pending=false}

function isBoloBattleVoiceAllowed()
    local boss=boloBossRef
    return isIzzyBattleVoiceAllowed() and boss and boss.introDone==true and not boss.dead and not boss.removed
        and (boss.hp or 0)>0 and not boloBossDefeated
        and (activeMapBattleNodeType=="boss" or activeMapBattleNodeType=="developer_bolo_test"
            or developerBossTestActive)
end

function updateBoloBattleVoice(dt)
    local v=GameBoloVoice
    local boss=boloBossRef
    if gameState~="battle" or not boss or boss.dead or boss.removed
        or (boss.hp or 0)<=0 or boloBossDefeated then
        v.boss=nil;v.remaining=nil
        return
    end
    if not boss.introDone then v.boss=nil;v.remaining=nil;return end
    if v.boss~=boss then
        v.boss=boss;v.remaining=10+math.random()*4
    end
    -- Pause, overlays and pixel transitions suspend the countdown.
    if not isBoloBattleVoiceAllowed() or not isGameAudioEnabled() or getGameSfxVolume()<=0 then return end
    v.remaining=math.max(0,v.remaining-math.max(0,dt or 0))
    if v.remaining<=0 and playIzzyVoice("bolo",false) then
        v.remaining=10+math.random()*4
        -- Napis do wlasnie odtworzonego okrzyku (ten sam numer co plik wave).
        if boss.showVoiceCaption then
            boss:showVoiceCaption(GameIzzyVoice.lastIndex.bolo)
        end
    end
end

function stopIzzyVoice()
    local v = GameIzzyVoice
    if v.source then pcall(function() v.source:stop() end) end
    v.source=nil
    v.untilTime=0
    v.context=nil
end

function isIzzyBattleVoiceAllowed()
    return gameState == "battle" and izzy and izzy:isAlive()
        and not defeatScreen and not pendingIzzyDefeatHandExit
        and not stageClearScreen and not pendingStageClearData
        and not (isRunOverlayActive and isRunOverlayActive())
        and not (isScreenPixelTransitionActive and isScreenPixelTransitionActive())
end

function isIzzyDeathVoiceAllowed()
    return defeatScreen~=nil or (gameState=="developer_menu" and developerScreen
        and developerScreen.mode=="DEFEAT_TEST" and developerScreen.testDefeatScreen~=nil)
end

function updateIzzyVoice()
    local v=GameIzzyVoice
    if not v.context then return end
    local valid=true
    if v.context=="bolo_intro" then
        valid=isIzzyBattleVoiceAllowed() and boloBossRef and not boloBossRef.dead
            and (boloBossRef.hp or 0)>0 and not boloBossRef.introDone
    elseif v.context=="bolo" then valid=isBoloBattleVoiceAllowed()
    elseif v.context=="battle" or v.context=="arena_opening" then valid=isIzzyBattleVoiceAllowed()
    elseif v.context=="team_intro" then
        valid=gameState=="team_select" and GameTeamSelectionVoice
            and GameTeamSelectionVoice.screen==teamSelectScreen
    elseif v.context=="map_entry" then valid=isWorldMapEntryVisible()
    elseif v.context=="map" then valid=gameState=="world_map_test"
    elseif v.context=="clear" then valid=gameState=="battle" and not defeatScreen
    elseif v.context=="death" then valid=isIzzyDeathVoiceAllowed() end
    if not valid or not isGameAudioEnabled() or getGameSfxVolume()<=0 then
        stopIzzyVoice()
    elseif gameAudioNow() >= (v.untilTime or 0) then
        -- Kwestia wybrzmiala sama: nie wolamy stop() na zrodle, ktorego kanal
        -- mogl juz dostac inny dzwiek; trzymamy tylko referencje (bez GC stop).
        if v.source and holdVoiceSource then holdVoiceSource(v.source) end
        v.source=nil
        v.untilTime=0
        v.context=nil
    elseif v.source then
        pcall(function() v.source.volume=getGameSfxVolume() end)
    end
end

local mapEntryVoiceUK = {
    {"Easy_Mapa_Swiata_01_UK",2.586122449},
    {"Easy_Mapa_Swiata_02_UK",4.127346939},
    {"Easy_Mapa_Swiata_03_UK",4.127346939},
    {"Easy_Mapa_Swiata_04_UK",3.787755102},
    {"Easy_Mapa_Swiata_05_UK",3.004081633},
}

local mapReadyVoiceUK = {
    {"Easy_Mapa_Ready_01_UK",1.724081633},
    {"Easy_Mapa_Ready_02_UK",1.410612245},
    {"Easy_Mapa_Ready_03_UK",1.306122449},
}

local battleVoiceUK = {
    arena_opening = {
        {"Easy_Start_Areny_01_UK",3.474285714},
        {"Easy_Start_Areny_02_UK",4.362448980},
        {"Easy_Start_Areny_03_UK",3.631020408},
    },
    battle = {
        {"Easy_Okrzyki_Walka_01_UK",3.004081633},
        {"Easy_Okrzyki_Walka_02_UK",2.507755102},
        {"Easy_Okrzyki_Walka_03_UK",2.115918367},
        {"Easy_Okrzyki_Walka_04_UK",1.724081633},
        {"Easy_Okrzyki_Walka_05_UK",2.351020408},
        {"Easy_Okrzyki_Walka_06_UK",2.690612245},
        {"Easy_Okrzyki_Walka_07_UK",2.586122449},
        {"Easy_Okrzyki_Walka_08_UK",2.351020408},
        {"Easy_Okrzyki_Walka_09_UK",3.160816327},
        {"Easy_Okrzyki_Walka_10_UK",3.004081633},
    },
    hero = {
        {"Easy_Zagranie_Boh_01_UK",1.071020408},
        {"Easy_Zagranie_Boh_02_UK",1.149387755},
        {"Easy_Zagranie_Boh_03_UK",1.306122449},
        {"Easy_Zagranie_Boh_04_UK",1.149387755},
        {"Easy_Zagranie_Boh_05_UK",1.645714286},
    },
    -- BOLO (walka 13 / boss).
    -- Dlugosc intro musi byc taka sama jak Bolo.introDuration (EN) w Bolo.lua.
    bolo_intro = {
        {"Bolo_Intro_UK",6.0},
    },
    bolo = {
        {"Bolo_Walka_01_UK",2.03},
        {"Bolo_Walka_02_UK",2.03},
        {"Bolo_Walka_03_UK",2.03},
        {"Bolo_Walka_04_UK",2.03},
        {"Bolo_Walka_05_UK",2.03},
        {"Bolo_Walka_06_UK",2.03},
    },
}

local function izzyRecordedAsset(pool,index)
    if Localization and Localization.currentLanguage=="EN" then
        if pool=="clear" then
            return asset.Easy_Stage_Clear_UK,3.631020408
        end
        if pool=="team_intro" then
            return asset.Easy_Wybor_Druzyny_UK,22.439183673
        end
        local clips = pool=="map_entry" and mapEntryVoiceUK or pool=="map" and mapReadyVoiceUK or battleVoiceUK[pool]
        if clips then
            local clip=clips[index]
            local found,a=false,nil
            if clip then found,a=pcall(function() return asset[clip[1]] end) end
            if found and a then return a,clip[2] end
            -- Brak nagrania UK Bolo: tymczasowo gra wersja PL.
            if pool~="bolo" and pool~="bolo_intro" then return nil end
        end
    end
    if pool=="map_entry" and index==1 then return asset.izzy_wejscie_mapa_01,2.690612245 end
    if pool=="map_entry" and index==2 then return asset.izzy_wejscie_mapa_02,4.127346939 end
    if pool=="map_entry" and index==3 then return asset.izzy_wejscie_mapa_03,4.048979592 end
    if pool=="map_entry" and index==4 then return asset.izzy_wejscie_mapa_04,2.847346939 end
    if pool=="map_entry" and index==5 then return asset.izzy_wejscie_mapa_05,3.004081633 end
    if pool=="team_intro" then return asset.izzy_wybor_druzyny,21.237551020 end
    if pool=="arena_opening" and index==1 then return asset.izzy_start_areny_01,5.067755102 end
    if pool=="arena_opening" and index==2 then return asset.izzy_start_areny_02,4.519183673 end
    if pool=="arena_opening" and index==3 then return asset.izzy_start_areny_03,3.866122449 end
    if pool=="bolo_intro" then return asset.bolo_intro,6.112653061224489 end
    if pool=="bolo" and index==1 then return asset.bolo_walka_01,1.724081633 end
    if pool=="bolo" and index==2 then return asset.bolo_walka_02,1.959183673 end
    if pool=="bolo" and index==3 then return asset.bolo_walka_03,3.082448980 end
    if pool=="bolo" and index==4 then return asset.bolo_walka_04,0.914285714 end
    if pool=="bolo" and index==5 then return asset.bolo_walka_05,2.194285714 end
    if pool=="bolo" and index==6 then return asset.bolo_walka_06,2.194285714 end
    if pool=="battle" and index==1 then return asset.okrzyki_walka_01,2.507755 end
    if pool=="battle" and index==2 then return asset.okrzyki_walka_02,1.802449 end
    if pool=="battle" and index==3 then return asset.okrzyki_walka_03,1.880816 end
    if pool=="battle" and index==4 then return asset.okrzyki_walka_04,2.272653 end
    if pool=="battle" and index==5 then return asset.okrzyki_walka_05,2.429388 end
    if pool=="battle" and index==6 then return asset.okrzyki_walka_06,3.317551 end
    if pool=="battle" and index==7 then return asset.okrzyki_walka_07,2.690612 end
    if pool=="battle" and index==8 then return asset.okrzyki_walka_08,2.586122 end
    if pool=="battle" and index==9 then return asset.okrzyki_walka_09,2.194286 end
    if pool=="battle" and index==10 then return asset.okrzyki_walka_10,2.586122 end
    if pool=="hero" and index==1 then return asset.zagranie_boh_01,1.07102 end
    if pool=="hero" and index==2 then return asset.zagranie_boh_02,1.227755 end
    if pool=="hero" and index==3 then return asset.zagranie_boh_03,0.992653061 end
    if pool=="hero" and index==4 then return asset.zagranie_boh_04,1.149388 end
    if pool=="hero" and index==5 then return asset.zagranie_boh_05,1.149388 end
    if pool=="map" and index==1 then return asset.izzy_mapa_ready_01,1.567347 end
    if pool=="map" and index==2 then return asset.izzy_mapa_ready_02,1.645714 end
    if pool=="map" and index==3 then return asset.izzy_mapa_ready_03,2.115918 end
    if pool=="clear" and index==1 then return asset.dzwiek_clear,3.160816 end
    if pool=="death" and index==1 then
        local key,duration=DefeatScreen.getDeathVoice()
        return asset[key],duration
    end
end

function playIzzyVoice(pool,priority)
    updateIzzyVoice()
    if not isGameAudioEnabled() or getGameSfxVolume()<=0 or not sound then return false end
    if (pool=="battle" or pool=="hero" or pool=="arena_opening")
        and not isIzzyBattleVoiceAllowed() then return false end
    if (pool=="battle" or pool=="hero") and GameArenaOpeningVoice
        and GameArenaOpeningVoice.pending then return false end
    if pool=="team_intro" and gameState~="team_select" then return false end
    if pool=="map_entry" and not isWorldMapEntryVisible() then return false end
    if pool=="map" and gameState~="world_map_test" then return false end
    if pool=="death" and not isIzzyDeathVoiceAllowed() then return false end
    if pool=="bolo" and not isBoloBattleVoiceAllowed() then return false end
    if pool=="bolo_intro" and (not isIzzyBattleVoiceAllowed() or not boloBossRef
        or not boloBossRef.stageEntryComplete or boloBossRef.introDone or boloBossRef.dead) then return false end
    if (pool=="battle" or pool=="hero") and boloBossRef and not boloBossRef.introDone then return false end
    local counts={battle=10,hero=5,map=3,map_entry=5,clear=1,death=1,bolo=6,bolo_intro=1,arena_opening=3,team_intro=1}
    local count=counts[pool]
    if not count then return false end
    local v=GameIzzyVoice
    if v.context and not priority then return false end
    local index=math.random(1,count)
    if count>1 and index==v.lastIndex[pool] then
        index=math.random(1,count-1)
        if index>=v.lastIndex[pool] then index=index+1 end
    end
    local ok,a,duration=pcall(izzyRecordedAsset,pool,index)
    if not ok or not a then return false end
    if priority then stopIzzyVoice() end
    local played,source=playAllowedSound(sound,a,getGameSfxVolume(),1,0,false)
    if voiceDiagNote then voiceDiagNote(tostring(pool).."_"..tostring(index),played and source~=nil) end
    if not played then return false end
    if v.source and holdVoiceSource then holdVoiceSource(v.source) end
    v.source=source
    if source then pcall(function() source.looping=false end) end
    v.lastIndex[pool]=index
    v.untilTime=gameAudioNow()+duration+0.15
    v.context=({hero="battle"})[pool] or pool
    return true
end

-- One recording per map appearance, including returns from node overlays.
-- Pause and pixel transitions only defer playback; they do not create new entries.
function isWorldMapEntryVisible()
    local map=worldMapScreen
    return gameState=="world_map_test" and map~=nil
        and not map.nodeIntroScreen and not map.treasureScreen
        and not map.teamManagerScreen and not map.healScreen
        and not map.zomoAwaitingReward and not newCardUnlockScreen
end

function updateWorldMapEntryVoice(resetOnly)
    local entry=GameWorldMapEntryVoice
    if gameState~="world_map_test" or not worldMapScreen then
        entry.screen=nil;entry.visible=false;entry.pending=false
        return
    end
    if resetOnly then return end
    if isRunOverlayActive and isRunOverlayActive() then return end
    local visible=isWorldMapEntryVisible()
    if entry.screen~=worldMapScreen then
        entry.screen=worldMapScreen;entry.visible=false;entry.pending=false
    end
    if visible and not entry.visible then entry.pending=true end
    entry.visible=visible
    if not visible then entry.pending=false;return end
    if not entry.pending or isScreenPixelTransitionActive()
        or worldMapScreen.travel or worldMapScreen.zomoTravel then return end
    -- Muting consumes this appearance, so unmuting never queues stale dialogue.
    if not isGameAudioEnabled() or getGameSfxVolume()<=0 then entry.pending=false;return end
    if GameIzzyVoice.context then return end
    playIzzyVoice("map_entry",false)
    entry.pending=false
end

-- Two seconds of active, visible arena time; one spoken opening, no captions.
function updateArenaOpeningVoice(dt)
    local opening=GameArenaOpeningVoice
    if not opening or not opening.pending or gameState~="battle" then return end
    if defeatScreen or pendingIzzyDefeatHandExit or stageClearScreen or pendingStageClearData
        or (izzy and not izzy:isAlive()) then
        opening.pending=false
        return
    end
    if not isIzzyBattleVoiceAllowed() then return end
    opening.remaining=math.max(0,opening.remaining-math.max(0,dt or 0))
    if opening.remaining>0 then return end
    -- Muted audio does not leave a stale speech queued for later in the battle.
    if not isGameAudioEnabled() or getGameSfxVolume()<=0 then
        opening.pending=false;return
    end
    -- Respect a boss introduction or another priority recording already playing.
    if GameIzzyVoice.context then return end
    playIzzyVoice("arena_opening",false)
    opening.pending=false
end

-- The initial selection alone owns this speech; the mini-manager never queues it.
function updateInitialTeamVoice()
    local intro=GameTeamSelectionVoice
    if not intro or not intro.pending then return end
    if gameState~="team_select" or teamSelectScreen~=intro.screen then
        intro.pending=false;return
    end
    if isScreenPixelTransitionActive() or (isRunOverlayActive and isRunOverlayActive()) then return end
    if not isGameAudioEnabled() or getGameSfxVolume()<=0 then intro.pending=false;return end
    if GameIzzyVoice.context then return end
    playIzzyVoice("team_intro",false)
    intro.pending=false
end

function setGameAudioEnabled(enabled)
    GameAudio.enabled = enabled == true
    if saveLocalData then saveLocalData("hooligans_audio_enabled",GameAudio.enabled) end
    if music then pcall(function() music.muted = not GameAudio.enabled end) end
    if modernMusicApplyVolume then modernMusicApplyVolume() end
    return GameAudio.enabled
end

function setGameMusicVolume(volume)
    GameAudio.musicVolume = gameAudioClamp(tonumber(volume) or 0.55,0,1)
    if saveLocalData then saveLocalData("hooligans_music_volume",GameAudio.musicVolume) end
    if music then pcall(function() music.volume = gameAudioPlaybackMusicVolume() end) end
    if modernMusicApplyVolume then modernMusicApplyVolume() end
    return GameAudio.musicVolume
end

function setGameSfxVolume(volume)
    GameAudio.sfxVolume = gameAudioClamp(tonumber(volume) or 0.80,0,1)
    if saveLocalData then saveLocalData("hooligans_sfx_volume",GameAudio.sfxVolume) end
    return GameAudio.sfxVolume
end

-- Zgodnosc ze starszym kodem.
function setGameAudioVolume(volume)
    return setGameSfxVolume(volume)
end


local function gameAudioAliveCombatants()
    local count = 0

    if heroes then
        for _,u in ipairs(heroes) do
            if u and not u.dead and (u.hp == nil or u.hp > 0) then
                count = count + 1
            end
        end
    end

    if enemies then
        for _,u in ipairs(enemies) do
            if u and not u.dead and (u.hp == nil or u.hp > 0) then
                count = count + 1
            end
        end
    end

    return count
end

local function gameAudioRandomDifferent(key,minIndex,maxIndex)
    local previous = GameAudio.lastIndex[key]
    local value = math.random(minIndex,maxIndex)
    if maxIndex > minIndex and value == previous then
        value = value + 1
        if value > maxIndex then value = minIndex end
    end
    GameAudio.lastIndex[key] = value
    return value
end

------------------------------------------------
-- DZWIEKI WALKI / STAGE CLEAR
-- Kazdy dzwiek walki (rowniez z plikow HERO, ktore wolaja sound() wprost)
-- przechodzi przez bramke na globalnym sound():
--   * w walce zapamietujemy zrodlo TYLKO na czas grania (potem je puszczamy),
--   * od wejscia w STAGE CLEAR (4.2 s wygranej) nowe dzwieki walki nie graja;
--     przechodza tylko dzwiek wygranej (UI) i glosy Izziego,
--   * w chwili STAGE CLEAR ucinamy tylko te dzwieki walki, ktore jeszcze graja.
-- Filmik po arenie to inny gameState: jego dzwieki (takze bojki) graja normalnie.
------------------------------------------------
GameAudio = GameAudio or {}
GameAudio.combatSources = {}
GameAudio.allowSound = 0
-- LIMIT DZWIEKOW WALKI (iOS i Android):
-- total = ile dzwiekow walki moze grac naraz; ponizej limity na kategorie.
-- Muzyka, glosy Izziego i UI nie wliczaja sie do limitu.
-- Wybuch moze przekroczyc total (ale ma wlasny limit 2).
COMBAT_SFX_LIMITS = {
    total = 12,
    pain = 3,       -- jeki obrazen
    voice = 2,      -- okrzyki HERO przy ataku
    impact = 4,     -- piesci, kopniecia, butelki, cegly, kij, odepchniecie, smietnik
    barrier = 2,    -- brama, woz ZOMO, tarcze ZOMO, plot
    deflect = 2,    -- odbicie pocisku
    explosion = 2   -- Big Bertha, wybuch smietnika
}
-- Gdy Codea nie poda dlugosci pliku: szacunek dlugosci na kategorie (s).
local COMBAT_SFX_FALLBACK_DURATION = {
    pain = 1.3, voice = 1.2, impact = 0.8, barrier = 0.8,
    deflect = 0.7, explosion = 1.8, other = 1.2
}

function isCombatSfxSilenced()
    return gameState == "battle" and pendingStageClearData ~= nil
end

local function pruneCombatSources(now)
    local list = GameAudio.combatSources
    for i = #list,1,-1 do
        if now >= (list[i].endAt or 0) then table.remove(list,i) end
    end
end

local function trackCombatSource(source,category)
    local now = gameAudioNow and gameAudioNow() or 0
    pruneCombatSources(now)
    local okD,duration = pcall(function() return source.duration end)
    duration = okD and tonumber(duration) or nil
    if not duration or duration <= 0 then
        duration = COMBAT_SFX_FALLBACK_DURATION[category] or COMBAT_SFX_FALLBACK_DURATION.other
    end
    local list = GameAudio.combatSources
    list[#list+1] = {source=source,endAt=now+duration+0.05,category=category}
end

-- Czy jest jeszcze miejsce na dzwiek walki tej kategorii.
local function combatSfxHasRoom(category)
    local now = gameAudioNow and gameAudioNow() or 0
    pruneCombatSources(now)
    local total,same = 0,0
    for _,e in ipairs(GameAudio.combatSources) do
        total = total+1
        if e.category == category then same = same+1 end
    end
    local limits = COMBAT_SFX_LIMITS
    if category ~= "explosion" and total >= (limits.total or 12) then return false end
    local cap = limits[category]
    if cap and same >= cap then return false end
    return true
end

-- Dzwiek dozwolony takze w ciszy STAGE CLEAR (UI wygranej, glos Izziego).
function playAllowedSound(fn,...)
    GameAudio.allowSound = (GameAudio.allowSound or 0)+1
    local result = {pcall(fn,...)}
    GameAudio.allowSound = math.max(0,(GameAudio.allowSound or 1)-1)
    return table.unpack(result)
end

function installCombatSoundGate()
    if COMBAT_SOUND_GATE_INSTALLED or not sound then return end
    COMBAT_SOUND_GATE_INSTALLED = true
    local rawSound = sound
    GameAudio.rawSound = rawSound
    sound = function(...)
        local allowed = (GameAudio.allowSound or 0) > 0
        -- Kategoria ustawiana przez funkcje gameAudio*; sound() wolany wprost = "other".
        local category = GameAudio.nextCategory or "other"
        GameAudio.nextCategory = nil
        if not allowed and isCombatSfxSilenced() then return nil end
        -- Ekrany nad walka (nagrody, filmik HERO, podsumowanie, smierc Izzy)
        -- to nie dzwieki walki: nie licza sie do limitu i nie sa odrzucane.
        local overlay = newCardUnlockScreen or arenaInfoResultScreen
            or stageClearScreen or storyIntroScreen or defeatScreen
        local combat = not allowed and gameState == "battle" and not overlay
        if combat and not combatSfxHasRoom(category) then return nil end
        local a,b,c = rawSound(...)
        if a ~= nil and combat and (type(a) == "userdata" or type(a) == "table") then
            trackCombatSource(a,category)
        end
        return a,b,c
    end
end

-- Ucina dzwieki walki, ktore JESZCZE graja. Zakonczonych nie ruszamy:
-- ich kanal mogl juz dostac inny dzwiek (np. wygrana / glos Izziego).
function stopAllCombatSfx()
    local now = gameAudioNow and gameAudioNow() or 0
    for _,e in ipairs(GameAudio.combatSources or {}) do
        if now < (e.endAt or 0) then
            pcall(function() e.source.looping = false;e.source:stop() end)
        end
    end
    GameAudio.combatSources = {}
    if GameAudio.batSource then
        if now < (GameAudio.batStopAt or -999) then
            pcall(function() GameAudio.batSource.looping = false;GameAudio.batSource:stop() end)
        end
        GameAudio.batSource = nil
        GameAudio.batStopAt = -999
    end
    stopAllBurningBinSounds()
end

local function gameAudioSafeSound(soundAsset,volume,isUi,category)
    if not soundAsset or not sound then GameAudio.nextCategory = nil;return false end
    if category then GameAudio.nextCategory = category end

    -- Wszystkie SFX sa one-shot. Jawnie wymuszamy brak petli,
    -- zeby zaden WAV nie mogl zostac potraktowany jako zapetlony.
    local ok,source
    if isUi then
        ok,source = playAllowedSound(sound,soundAsset,volume,1.0,0.0,false)
    else
        ok,source = pcall(
            sound,
            soundAsset,
            volume,
            1.0,   -- pitch
            0.0,   -- pan
            false  -- loop
        )
    end

    GameAudio.nextCategory = nil
    -- Brak zrodla = limit dzwiekow walki pelny (albo cisza STAGE CLEAR).
    if not ok or source == nil then
        return false
    end

    -- Dodatkowe zabezpieczenie dla soundsource zwracanego przez Codea.
    if source then
        pcall(function()
            source.looping = false
        end)
    end

    return true
end

local uiSoundFiles = {
    winsound_01 = "GAMEVideo-8-bit_retro_video_ga-Elevenlabs.wav",
    ui_back_scroll_sound = "FOLYMisc-A_realistic_close-up-Elevenlabs.wav",
    levelchs_01 = "BELLMisc-The_sound_of_a_class-Elevenlabs.wav",
    menu_click = "GAMEVideo-###_Standard_Cute_st-Elevenlabs.wav",
    buildcardin_01 = "GAMEVideo-XP_awarded_in_the_pr-Elevenlabs.wav",
    heroin_01 = "WHSH-throw_object_woosh_s-Elevenlabs.wav",
    coin_freers = "Gold_Coin_win_in_gam_#1-1795729719130.wav",
    hand_card_fly_in = "Coin_win_#1-1795729610516.wav",
    card_play_01 = "playing_card_#1-1795728516485.wav",
    card_play_02 = "playing_card_#2-1795728474019.wav",
    card_play_04 = "playing_card_#3-1795728474020.wav",
}

-- Odbicie pocisku = dzwiek WALKI (limit + cisza STAGE CLEAR), z wlasna przerwa.
local DEFLECT_SOUND_FILE = "SPRTField-Wooden_baseball_bat_-Elevenlabs.wav"
local DEFLECT_SOUND_COOLDOWN = 0.10

function playGameSound(id)
    if not sound or not asset or not id or not isGameAudioEnabled() then return false end
    local v = getGameSfxVolume()

    if id == "projectile_deflect" then
        local now = gameAudioNow()
        if now - (GameAudio.lastDeflect or -999) < DEFLECT_SOUND_COOLDOWN then return false end
        local resolved, clip = pcall(function() return asset .. DEFLECT_SOUND_FILE end)
        local ok = resolved and gameAudioSafeSound(clip,v,false,"deflect")
        if ok then GameAudio.lastDeflect = now end
        return ok
    end

    -- Jeki obrazen / okrzyki Izziego z tej listy: kategoria limitu.

    local uiSoundFile = uiSoundFiles[id]
    if uiSoundFile then
        local resolved, clip = pcall(function() return asset .. uiSoundFile end)
        return resolved and gameAudioSafeSound(clip,v,true)
    end

    if id == "izzyms_01" then return gameAudioSafeSound(asset.izzyms_01,v,false,"voice")
    elseif id == "izzyms_02" then return gameAudioSafeSound(asset.izzyms_02,v,false,"voice")
    elseif id == "izzyms_03" then return gameAudioSafeSound(asset.izzyms_03,v,false,"voice")
    elseif id == "izzyms_04" then return gameAudioSafeSound(asset.izzyms_04,v,false,"voice")
    elseif id == "painfm_01" then return gameAudioSafeSound(asset.painfm_01,v,false,"pain")
    elseif id == "painfm_02" then return gameAudioSafeSound(asset.painfm_02,v,false,"pain")
    elseif id == "painfm_03" then return gameAudioSafeSound(asset.painfm_03,v,false,"pain")
    elseif id == "painlm_01" then return gameAudioSafeSound(asset.painlm_01,v,false,"pain")
    elseif id == "painlm_02" then return gameAudioSafeSound(asset.painlm_02,v,false,"pain")
    elseif id == "painlm_03" then return gameAudioSafeSound(asset.painlm_03,v,false,"pain")
    elseif id == "painlm_04" then return gameAudioSafeSound(asset.painlm_04,v,false,"pain")
    elseif id == "painlm_05" then return gameAudioSafeSound(asset.painlm_05,v,false,"pain")
    elseif id == "painlm_06" then return gameAudioSafeSound(asset.painlm_06,v,false,"pain")
    elseif id == "painlm_07" then return gameAudioSafeSound(asset.painlm_07,v,false,"pain")
    elseif id == "painlm_08" then return gameAudioSafeSound(asset.painlm_08,v,false,"pain")
    elseif id == "painlm_09" then return gameAudioSafeSound(asset.painlm_09,v,false,"pain")
    elseif id == "painlm_10" then return gameAudioSafeSound(asset.painlm_10,v,false,"pain")
    elseif id == "painlm_11" then return gameAudioSafeSound(asset.painlm_11,v,false,"pain")
    elseif id == "painlm_12" then return gameAudioSafeSound(asset.painlm_12,v,false,"pain")
    elseif id == "painlm_13" then return gameAudioSafeSound(asset.painlm_13,v,false,"pain")
    elseif id == "painlm_14" then return gameAudioSafeSound(asset.painlm_14,v,false,"pain")
    elseif id == "painlm_15" then return gameAudioSafeSound(asset.painlm_15,v,false,"pain")
    elseif id == "painlm_16" then return gameAudioSafeSound(asset.painlm_16,v,false,"pain")
    elseif id == "painlm_17" then return gameAudioSafeSound(asset.painlm_17,v,false,"pain")
    elseif id == "painlm_18" then return gameAudioSafeSound(asset.painlm_18,v,false,"pain")
    elseif id == "painlm_19" then return gameAudioSafeSound(asset.painlm_19,v,false,"pain")
    elseif id == "painlm_20" then return gameAudioSafeSound(asset.painlm_20,v,false,"pain")
    elseif id == "painlm_21" then return gameAudioSafeSound(asset.painlm_21,v,false,"pain")
    elseif id == "painlm_22" then return gameAudioSafeSound(asset.painlm_22,v,false,"pain")
    elseif id == "painlm_23" then return gameAudioSafeSound(asset.painlm_23,v,false,"pain")
    elseif id == "painlm_24" then return gameAudioSafeSound(asset.painlm_24,v,false,"pain")
    elseif id == "painlm_25" then return gameAudioSafeSound(asset.painlm_25,v,false,"pain")
    elseif id == "painlm_26" then return gameAudioSafeSound(asset.painlm_26,v,false,"pain")
    elseif id == "painlm_27" then return gameAudioSafeSound(asset.painlm_27,v,false,"pain")
    elseif id == "painlm_28" then return gameAudioSafeSound(asset.painlm_28,v,false,"pain")
    elseif id == "painlm_29" then return gameAudioSafeSound(asset.painlm_29,v,false,"pain")
    elseif id == "painlm_30" then return gameAudioSafeSound(asset.painlm_30,v,false,"pain")
    elseif id == "painlm_31" then return gameAudioSafeSound(asset.painlm_31,v,false,"pain")
    elseif id == "painlm_32" then return gameAudioSafeSound(asset.painlm_32,v,false,"pain")
    elseif id == "painlm_33" then return gameAudioSafeSound(asset.painlm_33,v,false,"pain")
    elseif id == "painlm_34" then return gameAudioSafeSound(asset.painlm_34,v,false,"pain")
    elseif id == "painlm_35" then return gameAudioSafeSound(asset.painlm_35,v,false,"pain")
    elseif id == "painlm_36" then return gameAudioSafeSound(asset.painlm_36,v,false,"pain")
    elseif id == "painlm_37" then return gameAudioSafeSound(asset.painlm_37,v,false,"pain")
    end
    return false
end

local solidImpactFiles = {
    "SPRTField-Massive_metallic_bas-Elevenlabs.wav",
    "GAMEArcd-A_punchy_1.3-second_-Elevenlabs.wav",
    "SPRTField-Huge_baseball_bat_cr-Elevenlabs.wav",
    "SPRTMisc-Bat_concrete_strike.-Elevenlabs.wav",
}

function gameAudioSolidImpact()
    if not sound or not asset or not isGameAudioEnabled() then return false end
    local index = math.random(1,#solidImpactFiles)
    local resolved, soundAsset = pcall(function()
        return asset .. solidImpactFiles[index]
    end)
    return resolved and gameAudioSafeSound(soundAsset,getGameSfxVolume(),false,"impact")
end

local barrierImpactFiles = {
    "FOLYProp-A_heavy_cast_iron_fr-Elevenlabs.wav",
    "METLImpt-Single_heavy_iron_ha-Elevenlabs.wav",
    "WEAPSwrd-The_sharp,_metallic_-Elevenlabs 2.wav",
    "WEAPSwrd-The_sharp,_metallic_-Elevenlabs.wav",
}

-- Brama, woz ZOMO, tarcze ZOMO i plot: wspolna przerwa (tarcze nie mialy zadnej).
local BARRIER_SOUND_COOLDOWN = 0.12

function playRandomGateHitSound()
    if not sound or not asset or not isGameAudioEnabled() then return false end
    local now = gameAudioNow()
    if now - (GameAudio.lastBarrier or -999) < BARRIER_SOUND_COOLDOWN then return false end
    local index = math.random(1,#barrierImpactFiles)
    local resolved, soundAsset = pcall(function()
        return asset .. barrierImpactFiles[index]
    end)
    local ok = resolved and gameAudioSafeSound(soundAsset,getGameSfxVolume(),false,"barrier")
    if ok then GameAudio.lastBarrier = now end
    return ok
end

function gameAudioMenuClick()
    return playGameSound("menu_click")
end

local heroAttackVoiceFiles = {
    maria = {
        "Woman_hit_with_a_sha_#1-1795720378942.wav",
        "Woman_hit_with_a_sha_#3-1795720378944.wav",
        "Woman_hit_with_a_sha_#2-1795720307785.wav",
    },
    sasha = {
        "Powerful_man's_short_#2-1795720682618.wav",
        "Powerful_man's_short_#2-1795720660140.wav",
        "Powerful_man's_short_#4-1795720660142.wav",
    },
}

function gameAudioHeroHit(hero)
    if not hero or hero.team ~= "hero" then return false end
    local id = tostring(hero.summonType or hero.unitType or ""):lower()
    local files = heroAttackVoiceFiles[id]
    if not files then return false end
    local now = gameAudioNow()
    if now - (GameAudio.lastGlobalHero or -999) < 0.34 then return false end
    if now - (hero._lastHeroSoundTime or -999) < 0.55 then return false end
    if hero._heroSoundPlayedOnce == true and math.random() >= 0.25 then return false end
    if not sound or not asset or not isGameAudioEnabled() then return false end
    local index = math.random(1,#files)
    local resolved, soundAsset = pcall(function()
        return asset .. files[index]
    end)
    local ok = resolved and gameAudioSafeSound(soundAsset,getGameSfxVolume(),false,"voice")
    if ok then
        GameAudio.lastGlobalHero = now
        hero._lastHeroSoundTime = now
        hero._heroSoundPlayedOnce = true
    end
    return ok
end

function gameAudioPain(target)
    if not target or target.isStructure then return false end
    if target.team ~= "hero" and target.team ~= "enemy" then return false end

    local now = gameAudioNow()
    local combatants = gameAudioAliveCombatants()

    -- Pain ma byc wyraznie slyszalny w malej walce, ale nie tworzyc
    -- choru krzykow przy kilkudziesieciu jednostkach.
    local cooldown
    local chance

    if combatants <= 8 then
        cooldown = 0.20
        chance = 0.60
    elseif combatants <= 16 then
        cooldown = 0.28
        chance = 0.42
    elseif combatants <= 28 then
        cooldown = 0.36
        chance = 0.28
    else
        cooldown = 0.46
        chance = 0.18
    end

    if now - (GameAudio.lastPain or -999) < cooldown then return false end
    if math.random() >= chance then return false end

    local id = tostring(target.summonType or target.unitType or target.id or ""):lower()
    local female = id == "maria" or id == "anna"
    local n,ok

    if female then
        n = gameAudioRandomDifferent("painfm",1,3)
        ok = playGameSound(string.format("painfm_%02d",n))
    else
        n = gameAudioRandomDifferent("painlm",1,37)
        ok = playGameSound(string.format("painlm_%02d",n))
    end

    if ok then GameAudio.lastPain = now end
    return ok
end

local fightImpactFiles = {
    "Sharp_boxing_punch_i_#1-1795718726115.wav",
    "Sharp_boxing_punch_i_#2-1795718726115.wav",
    "Sharp_karate_punch_i_#1-1795718676899.wav",
    "Fight_punching_bag_h_#4-1795718578980.wav",
    "Fight_karate_punch_i_#1-1795718481417.wav",
    "Fight_karate_slap_#3-1795718449385.wav",
    "Fight_karate_slap_#1-1795718449383.wav",
    "Fight_karate_kick_#4-1795718418098.wav",
    "Fight_karate_kick_#2-1795718418097.wav",
    "Fight_karate_kick_#1-1795718418097.wav",
    "Fight_fist_punch_#2-1795718393044.wav",
    "Fight_fist_punch_#1-1795718364145.wav",
}

function gameAudioFightKick(hitData)
    local source = hitData and hitData.source
    local sourceId = tostring(source and (source.summonType or source.unitType) or ""):lower()
    if sourceId == "sasha" then return false end
    local now = gameAudioNow()
    if now < (GameAudio.nextFightKickAt or -999) then return false end
    if not sound or not asset or not isGameAudioEnabled() then return false end
    local n = gameAudioRandomDifferent("fightImpact",1,#fightImpactFiles)
    local resolved, soundAsset = pcall(function()
        return asset .. fightImpactFiles[n]
    end)
    local ok = resolved and gameAudioSafeSound(soundAsset,getGameSfxVolume(),false,"impact")
    if not ok then return false end
    if (GameAudio.fightKickBurstLeft or 0) > 0 then
        GameAudio.fightKickBurstLeft = GameAudio.fightKickBurstLeft - 1
        GameAudio.nextFightKickAt = now + 0.09 + math.random()*0.12
    else
        local roll = math.random()
        if roll < 0.22 then
            GameAudio.fightKickBurstLeft = 2
            GameAudio.nextFightKickAt = now + 0.09 + math.random()*0.10
        elseif roll < 0.52 then
            GameAudio.fightKickBurstLeft = 1
            GameAudio.nextFightKickAt = now + 0.10 + math.random()*0.13
        else
            GameAudio.fightKickBurstLeft = 0
            GameAudio.nextFightKickAt = now + 0.32 + math.random()*0.58
        end
    end
    return true
end

local bottleImpactFiles = {
    "Broken_glass_bottle__#4-1795719826188.wav",
    "Broken_glass_bottle_#1-1795719773656.wav",
    "Broken_glass_#1-1795719741166.wav",
}

local brickImpactFiles = {
    "Punchy_brick_impact__#2-1795718796841.wav",
    "Punchy_brick_impact__#3-1795718796841.wav",
}

function gameAudioProjectileImpact(kind)
    local now = gameAudioNow()
    local combatants = gameAudioAliveCombatants()

    -- Przy malej walce kazdy widoczny brick / glass powinien miec dzwiek.
    -- Dopiero przy duzym tloku zaczynamy przerzedzac sample.
    local cooldown
    local chance

    if combatants <= 8 then
        cooldown = 0.035
        chance = 1.00
    elseif combatants <= 16 then
        cooldown = 0.07
        chance = 0.90
    elseif combatants <= 28 then
        cooldown = 0.11
        chance = 0.72
    else
        cooldown = 0.16
        chance = 0.52
    end

    if kind == "bottle" then
        if now - (GameAudio.lastGlass or -999) < cooldown then return false end
        if math.random() > chance then return false end

        if not sound or not asset or not isGameAudioEnabled() then return false end
        local n = gameAudioRandomDifferent("glass",1,#bottleImpactFiles)
        local resolved, soundAsset = pcall(function()
            return asset .. bottleImpactFiles[n]
        end)
        local ok = resolved and gameAudioSafeSound(soundAsset,getGameSfxVolume(),false,"impact")
        if ok then GameAudio.lastGlass = now end
        return ok

    elseif kind == "brick" then
        if now - (GameAudio.lastBrick or -999) < cooldown then return false end
        if math.random() > chance then return false end

        if not sound or not asset or not isGameAudioEnabled() then return false end
        local n = gameAudioRandomDifferent("brick",1,#brickImpactFiles)
        local resolved, soundAsset = pcall(function()
            return asset .. brickImpactFiles[n]
        end)
        local ok = resolved and gameAudioSafeSound(soundAsset,getGameSfxVolume(),false,"impact")
        if ok then GameAudio.lastBrick = now end
        return ok
    end

    return false
end

function gameAudioBatHit()
    local now = gameAudioNow()
    if now - (GameAudio.lastBat or -999) < 0.20 then return false end
    if not sound or not asset or not isGameAudioEnabled() then return false end

    -- Jesli poprzedni dzwiek kija z jakiegos powodu nadal zyje,
    -- zatrzymujemy go przed uruchomieniem kolejnego.
    if GameAudio.batSource then
        pcall(function()
            GameAudio.batSource.looping = false
            GameAudio.batSource:stop()
        end)
        GameAudio.batSource = nil
    end

    local n = gameAudioRandomDifferent("bat",1,#solidImpactFiles)
    local resolved, batAsset = pcall(function()
        return asset .. solidImpactFiles[n]
    end)
    if not resolved or not batAsset then return false end

    GameAudio.nextCategory = "impact"
    local ok,source = pcall(
        sound,
        batAsset,
        getGameSfxVolume(),
        1.0,
        0.0,
        false
    )

    GameAudio.nextCategory = nil
    if not ok or source == nil then return false end

    if source then
        pcall(function()
            source.looping = false
        end)
        GameAudio.batSource = source

        -- Fightbat to krotki impact. Twardy watchdog zabezpiecza
        -- przed przypadkowym zapetleniem WAV/Codea.
        GameAudio.batStopAt = now + 2.00
    end

    GameAudio.lastBat = now
    return true
end


function updateGameAudioSfxWatchdog()
    local now = gameAudioNow()

    if
        GameAudio.batSource
        and now >= (GameAudio.batStopAt or -999)
    then
        pcall(function()
            GameAudio.batSource.looping = false
            GameAudio.batSource:stop()
        end)

        GameAudio.batSource = nil
        GameAudio.batStopAt = -999
    end
end

function gameAudioPush()
    local now = gameAudioNow()
    if now - (GameAudio.lastPush or -999) < 0.16 then return false end
    if not sound or not asset or not isGameAudioEnabled() then return false end
    local resolved, soundAsset = pcall(function()
        return asset .. "Leg_kick_impact_on_a_#3-1795720809656.wav"
    end)
    local ok = resolved and gameAudioSafeSound(soundAsset,getGameSfxVolume(),false,"impact")
    if ok then GameAudio.lastPush = now end
    return ok
end

local combatExplosionFiles = {
    "Explosion_#2-1795720943093.wav",
    "Explosion_#3-1795720943094.wav",
    "Explosion_with_spark_#3-1795720988974.wav",
}

function playCombatExplosionSound()
    if not sound or not asset or not isGameAudioEnabled() then return false end
    local available = {}
    for _,file in ipairs(combatExplosionFiles) do
        local resolved, clip = pcall(function() return asset .. file end)
        if resolved and clip then available[#available+1] = clip end
    end
    if #available == 0 then return false end
    return gameAudioSafeSound(available[math.random(1,#available)],getGameSfxVolume(),false,"explosion")
end

local binImpactFiles = {
    "Hit_by_car_#3-1795721116426.wav",
    "Hit_by_car_#4-1795721116427.wav",
}

function gameAudioHardHit()
    local now = gameAudioNow()
    if now - (GameAudio.lastHard or -999) < 0.08 then return false end
    if not sound or not asset or not isGameAudioEnabled() then return false end
    local n = gameAudioRandomDifferent("hard",1,#binImpactFiles)
    local resolved, clip = pcall(function() return asset .. binImpactFiles[n] end)
    local ok = resolved and gameAudioSafeSound(clip,getGameSfxVolume(),false,"impact")
    if ok then GameAudio.lastHard = now end
    return ok
end

function gameAudioCombatImpact(target,hitData,actualDamage)
    hitData = hitData or {}
    local kind = hitData.type or ""
    local directDamage = (actualDamage or 0) > 0
        and kind ~= "bleed" and kind ~= "status" and kind ~= "overkill"
    if directDamage and target and target.unitType == "zomo_tarcza" then
        playRandomGateHitSound()
    elseif kind == "bottle" or kind == "brick" then
        gameAudioProjectileImpact(kind)
    elseif kind == "melee" or kind == "bolo_punch" or kind == "bolo_punch_splash" or kind == "bolo_kick" or kind == "bolo_kick_splash" then
        if not hitData.hasWeaponImpactSound then gameAudioFightKick(hitData) end
    end
    if directDamage then
        gameAudioPain(target)
    end
end

local function gameAudioDesiredMusic()
    if newCardUnlockScreen then return "cardstheme" end
    if defeatScreen then return "deadtheme" end
    if pendingStageClearData or stageClearScreen or arenaInfoResultScreen then return "cardstheme" end
    if gameState == "battle" then return "gametheme" end

    if gameState == "story_intro" then
        if storyIntroScreen and storyIntroScreen.shot == "logo" then
            return storyIntroScreen.logoMusicId or "menutheme"
        end
        return (storyIntroScreen and storyIntroScreen.musicId) or "storytheme_01_06"
    end
    if gameState == "izzy_talk" then
        if izzyTalkScreen and izzyTalkScreen.creditsActive then return "menutheme" end
        return "storytheme_01_06"
    end

    -- ACHIEVEMENTY i KARTY z menu glownego graja dalej muzyke menu
    -- (tak jak TWORCA i CREDITS).
    if gameState == "developer_menu" and developerScreen then
        local mode = developerScreen.mode
        local preview = developerScreen.storyPreview
        if mode == "DEFEAT_TEST" then return "deadtheme" end
        if mode == "STATUS" or mode == "STAGE_TEST"
            or mode == "REWARD_TEST"
            or (mode == "STORY_TEST" and preview and preview.isHeroUnlockFilm) then
            return "cardstheme"
        end
        if developerScreen.izzyTalkPreview or mode == "STORY_TEST" then
            return "storytheme_01_06"
        end
    end
    if gameState == "team_select" or gameState == "world_map_test" then
        return "cardstheme"
    end
    return "menutheme"
end

-- MODERN MUSIC: w Codea modern (Android) nie ma legacy music(). Muzyka gra
-- jako zapetlony sound(); poprzedni utwor jest zawsze zatrzymywany.
function modernMusicApplyVolume()
    local inst = GameAudio.musicInst
    if not inst then return end
    local v = (not APP_PAUSED and isGameAudioEnabled()) and gameAudioPlaybackMusicVolume() or 0
    pcall(function() inst.volume = v end)
end

local function modernMusicStop()
    if GameAudio.musicInst then
        local inst = GameAudio.musicInst
        pcall(function() inst.loop = false end)
        pcall(function() inst:stop() end)
    end
    GameAudio.musicInst = nil
end

local function playGameMusicModern(id,musicAsset,v)
    modernMusicStop()
    local play = GameAudio.rawSound or sound
    if not play then return false end
    local ok,inst = pcall(play,musicAsset,v,1.0,0.0,true)
    if not ok or inst == nil then return false end
    GameAudio.musicInst = inst
    pcall(function() inst.loop = true end)
    pcall(function() inst.volume = isGameAudioEnabled() and v or 0 end)
    return true
end

function playGameMusic(id)
    if not asset or not id then return false end
    if not IS_MODERN_RUNTIME and not music then return false end

    if GameAudio.currentMusic == id then
        if IS_MODERN_RUNTIME then
            modernMusicApplyVolume()
            return true
        end
        music.volume = gameAudioPlaybackMusicVolume()
        music.muted = not isGameAudioEnabled()
        return true
    end

    local musicAsset = nil
    if id == "menutheme" then musicAsset = asset.menutheme
    elseif id == "gametheme" then musicAsset = asset.gametheme
    elseif id == "cardstheme" then musicAsset = asset.cardstheme
    elseif id == "deadtheme" then musicAsset = asset.deadtheme
    elseif id == "storytheme_01_06" then musicAsset = asset.storytheme_01_06
    elseif id == "storytheme_07_12" then musicAsset = asset.storytheme_07_12
    else return false end

    -- Brak pojedynczego pliku muzycznego nie moze zatrzymac gry.
    if not musicAsset then return false end

    local v = id == "gametheme" and 0 or getGameMusicVolume()
    if IS_MODERN_RUNTIME then
        if not playGameMusicModern(id,musicAsset,v) then return false end
        GameAudio.currentMusic = id
        GameAudio.battleMusicStartedAt = id == "gametheme" and gameAudioNow() or nil
        return true
    end
    local ok = pcall(music,musicAsset,true,v)
    if not ok then return false end

    GameAudio.currentMusic = id
    GameAudio.battleMusicStartedAt = id == "gametheme" and gameAudioNow() or nil
    music.muted = not isGameAudioEnabled()
    music.volume = v
    return true
end

function updateGameMusicForState()
    local desired = gameAudioDesiredMusic()
    if desired then playGameMusic(desired) end
end

------------------------------------------------
-- DRAW
------------------------------------------------

local francoCounter

-- BEZPIECZNIK NA FRANCO: od tylu zywych Franco na arenie wchodzi kontra
-- (5 Pavel + 2 Pan Andrzej z gazem). Bylo 4.
FRANCO_COUNTER_THRESHOLD = 3

-- FRANCO EARLY | kolumny 1-4 nie licza sily druzyny, wiec sklad kontry
-- rosnie z kolumna mapy (slaba druzyna na starcie runu).
-- first = pierwsza kontra, reserve = powtarzana rezerwa (plot+Pavel).
FRANCO_COUNTER_BY_COLUMN = {
    [1] = {pavel=3, andrzej=1, reserve=2, reserveAndrzej=false},
    [2] = {pavel=3, andrzej=1, reserve=2, reserveAndrzej=false},
    [3] = {pavel=4, andrzej=2, reserve=3, reserveAndrzej=false},
    [4] = {pavel=5, andrzej=2, reserve=3, reserveAndrzej=true}
}
local FRANCO_COUNTER_DEFAULT = {pavel=5, andrzej=2, reserve=3, reserveAndrzej=true}

local function getFrancoCounterSetup()
    if activeMapBattleNodeType == "boss" or activeArenaKind == "ZOMO"
        or activeMapBattleNodeType == "zomo" or activeMapBattleNodeType == "zomo_intercept" then
        return FRANCO_COUNTER_DEFAULT
    end
    return FRANCO_COUNTER_BY_COLUMN[tonumber(activeMapBattleColumn) or 0] or FRANCO_COUNTER_DEFAULT
end

local function countFrancoForCounter()
    local count = 0
    for _, hero in ipairs(heroes or {}) do
        if (hero.unitType == "franco" or hero.summonType == "franco")
            and strictMiniEnemyIsReallyAlive(hero) then
            count = count + 1
            if count >= FRANCO_COUNTER_THRESHOLD then break end
        end
    end
    return count
end

local function trackFrancoCounterUnit(counter,unit)
    unit._waveGroupToken = tostring(levelWaveIndex or 0) .. ":franco_counter"
    counter.units[#counter.units+1] = unit
end

local function spawnFrancoCounterPavel(counter,index)
    local pavel = spawnTestPavel(index,"neutral")
    pavel._francoCounter = true
    trackFrancoCounterUnit(counter,pavel)
    return pavel
end

local function spawnFrancoCounterAndrzej(counter,index,slot)
    local andrzej = spawnTestPanAndrzej(index,"neutral")
    andrzej._francoCounterGasSlot = slot
    andrzej._francoCounterGasDelay = 1.25 + (slot-1)*1.5
    trackFrancoCounterUnit(counter,andrzej)
end

local function spawnFrancoCounterReserve(counter)
    local setup = getFrancoCounterSetup()
    local n = setup.reserve or 3
    counter.phase = "active"
    counter.units = {}
    counter.andrzejDelay = setup.reserveAndrzej and 2 or nil

    local cover = {pavelCoverFenceCount=n}
    local rowX = GAME_W * 1.07
    for i = 1,n do
        local carrier = spawnFenceCarrierForWave("ethan",i,n)
        positionEthanEntryRowMember(carrier,i,n,32,rowX)
        EnemyFence.registerPavelCover(carrier,cover,"fence")
        trackFrancoCounterUnit(counter,carrier)

        local pavel = spawnFrancoCounterPavel(counter,i)
        pavel.x = carrier.x + EnemyFence.PAVEL_COVER_GAP
        pavel.y = carrier.y
        EnemyFence.registerPavelCover(pavel,cover,"pavel")
    end
    signalEnemyWaveIncoming()
end

local function updateFrancoCounter(dt)
    -- WOLNA ARENA: bez kontry na Franco (czyste fale).
    if FreeFight and FreeFight.active then return end
    if not francoCounter or francoCounter.arena ~= enemies then
        francoCounter = {arena=enemies,phase="waiting"}
    end
    local counter = francoCounter
    -- Kolumny 5-12: kontra Franco jest pakietem PackageDirector.
    if PackageDirector and PackageDirector:isPackageArena() then return end
    if dt <= 0 or gameState ~= "battle"
        or defeatScreen or pendingIzzyDefeatHandExit or pendingStageClearData
        or stageClearScreen or boloBossDefeated or levelComplete
        or gateAssaultStarted or stadiumRushStarted
        or not gate or gate.destroyed then
        return
    end

    if counter.phase == "waiting" then
        -- Po ostatniej fali kontra Franco juz nie startuje.
        if areRegularWavesFinished() or countFrancoForCounter() < FRANCO_COUNTER_THRESHOLD then
            counter.delay = nil
            return
        end
        if not counter.delay then
            counter.delay = 2
            signalEnemyWaveIncoming()
            return
        end
        counter.delay = counter.delay - dt
        if counter.delay > 0 then return end

        counter.phase = "active"
        counter.units = {}
        local setup = getFrancoCounterSetup()
        for i = 1,setup.pavel do spawnFrancoCounterPavel(counter,i) end
        for i = 1,setup.andrzej do spawnFrancoCounterAndrzej(counter,i+2,i) end
        return
    end

    if counter.phase == "cooldown" then
        counter.delay = math.max(0,counter.delay-dt)
        if counter.delay == 0 and not areRegularWavesFinished()
            and countFrancoForCounter() >= FRANCO_COUNTER_THRESHOLD then
            spawnFrancoCounterReserve(counter)
        end
        return
    end

    if counter.andrzejDelay then
        counter.andrzejDelay = counter.andrzejDelay - dt
        if counter.andrzejDelay > 0 then return end
        counter.andrzejDelay = nil
        spawnFrancoCounterAndrzej(counter,3,1)
        return
    end

    for _,unit in ipairs(counter.units) do
        if strictMiniEnemyIsReallyAlive(unit) then return end
    end

    counter.phase = "cooldown"
    counter.delay = 5
    counter.units = nil
end

function draw()
    aktualizujCzas()

    local dt =
        DeltaTime

    if achievementManager and achievementManager.update then
        achievementManager:update(dt or 0)
    end
    if PlaytestStats then PlaytestStats:tick(dt or 0) end
    FullGame.update(dt or 0)

    -- Cały fizyczny ekran jest czarny.
    -- Viewport 16:9 jest centrowany na urządzeniu.
    background(0, 0, 0, 255)

    updateGameViewport()

    -- EKRAN LADOWANIA PRZY STARCIE: do konca ladowania nic innego nie dziala.
    if startupLoader then
        beginGameViewport()
        startupLoader:update(dt or 0)
        if startupLoader then startupLoader:draw() end
        endGameViewport()
        return
    end

    updateScreenPixelTransition(dt)

    -- Zmieniamy utwor tylko wtedy, gdy zmienia sie kontekst.
    -- TEAM SELECT -> WORLD MAP zachowuje cardstheme bez restartu.
    if gameState~="story_intro" then updateGameMusicForState() end

    -- Bezpiecznik SFX dziala w kazdym stanie gry, rowniez przed
    -- wczesnymi returnami z menu/mapy.
    updateGameAudioSfxWatchdog()
    updateIzzyVoice()
    updateWorldMapEntryVoice(true)
    updateInitialTeamVoice()
    updateArenaOpeningVoice(dt)
    updateBoloBattleVoice(dt)

    if arenaInfoResultScreen then
        beginGameViewport()
        arenaInfoResultScreen:draw()
        drawScreenPixelTransition()
        endGameViewport()
        return
    end

    if newCardUnlockScreen then
        beginGameViewport()
        newCardUnlockScreen:update(dt or 0)
        newCardUnlockScreen:draw()
        drawScreenPixelTransition()
        endGameViewport()
        return
    end

    ------------------------------------------------
    -- MENU GLOWNE / OPCJE
    ------------------------------------------------

    if gameState == "free_fight" then
        beginGameViewport()
        if freeFightScreen then freeFightScreen:draw() end
        drawScreenPixelTransition()
        endGameViewport()
        return
    end

    if gameState == "main_menu" then

        beginGameViewport()

        if mainMenu then
            mainMenu:draw()
        end

        drawScreenPixelTransition()
        endGameViewport()

        return
    end


    if gameState == "izzy_talk" then
        beginGameViewport()
        local talk=izzyTalkScreen
        if talk then
            if not isScreenPixelTransitionActive() then talk:update(dt) end
            if izzyTalkScreen==talk then talk:draw() end
        end
        drawScreenPixelTransition()
        endGameViewport()
        return
    end

    if gameState == "story_intro" then
        beginGameViewport()
        local intro=storyIntroScreen
        if intro and not isScreenPixelTransitionActive() then
            intro:update(dt)
            -- Kwestia filmiku nie wystartowala (brak wolnego kanalu audio):
            -- ponawiamy co 0.15 s przez max. 1.2 s.
            local r=intro.voiceRetry
            if r then
                r.left=r.left-(dt or 0);r.wait=(r.wait or 0)-(dt or 0)
                if r.left<=0 then
                    intro.voiceRetry=nil
                elseif r.wait<=0 then
                    r.wait=.15
                    local ok,source=pcall(function() return sound(r.clip,getGameSfxVolume and getGameSfxVolume() or 1) end)
                    if ok and source then
                        intro.voiceSource=source
                        if holdVoiceSource then holdVoiceSource(source) end
                        intro.missingVoice=nil
                        intro.voiceRetry=nil
                    end
                end
            end
        end
        -- Resolve music after update so the ending theme starts with the first logo frame.
        updateGameMusicForState()
        if intro and storyIntroScreen==intro then intro:draw() end
        drawScreenPixelTransition()
        endGameViewport()
        return
    end



    ------------------------------------------------
    -- TWORCA
    ------------------------------------------------

    if gameState == "developer_menu" then

        beginGameViewport()

        if developerScreen then
            developerScreen:draw()
        end

        drawScreenPixelTransition()
        endGameViewport()

        return
    end


    ------------------------------------------------
    -- WORLD MAP TEST
    ------------------------------------------------

    if gameState == "world_map_test" then

        beginGameViewport()

        if worldMapScreen then

            if not isRunOverlayActive() then
                worldMapScreen:update(dt)
            end

            worldMapScreen:draw()
            updateWorldMapEntryVoice()
            checkDemoEndTrigger()
        end

        if runPauseMenu and runPauseMenu:isActive() then runPauseMenu:draw() end
        if runDeckScreen then runDeckScreen:draw() end

        drawScreenPixelTransition()
        endGameViewport()

        return
    end


    ------------------------------------------------
    -- PROCEDURAL CARD TEST
    ------------------------------------------------

    if gameState == "procedural_card_test" then

        beginGameViewport()

        if proceduralCardTestScreen then
            proceduralCardTestScreen:draw()
        end

        drawScreenPixelTransition()
        endGameViewport()

        return
    end


    ------------------------------------------------
    -- CARD BROWSER
    ------------------------------------------------

    if gameState == "card_browser" then

        beginGameViewport()

        if cardBrowserScreen then
            cardBrowserScreen:draw()
        end

        drawScreenPixelTransition()
        endGameViewport()

        return
    end


    ------------------------------------------------
    -- TEAM SELECT
    ------------------------------------------------

    if gameState == "team_select" then

        beginGameViewport()

        if teamSelectScreen then

            teamSelectScreen:update(
                dt
            )

            teamSelectScreen:draw()
        end

        drawScreenPixelTransition()
        endGameViewport()

        return
    end

    if isRunOverlayActive() then
        dt = 0
    end

    -- Przy wejsciu do walki arena jest juz zaladowana pod czarnymi pikselami,
    -- ale logika walki pozostaje zatrzymana do konca reveal. Dzieki temu
    -- pierwsza fala / AI / timery startuja dopiero po pelnym odslonieciu planszy.
    if gameState == "battle" and isScreenPixelTransitionActive() then
        dt = 0
    end

    ------------------------------------------------
    -- STAGE CLEAR / IZZY DEFEAT
    ------------------------------------------------

    if stageClearScreen then

        stageClearScreen:update(dt)
        dt = 0

    else

        startIzzyDefeatIfNeeded()

        -- Podczas krotkiego zjazdu reki po smierci IZZY
        -- zatrzymujemy swiat, ale BattleCardHUD nadal animuje sie
        -- na realnym DeltaTime.
        if pendingIzzyDefeatHandExit then
            dt = 0
        end

        if defeatScreen then

            defeatScreen:update(dt)

            dt =
                dt *
                defeatScreen:getWorldTimeScale()
        end
    end

    if pendingStageClearData then
        local transitionDt = DeltaTime or dt or 0
        pendingStageClearData.timer = math.max(0,(pendingStageClearData.timer or 0)-transitionDt)
        updateVictoryTransitionRunners(transitionDt)
        if pendingStageClearData.finalBoss then
            local ready=updateFinalBossVictoryExit(transitionDt)
            if pendingStageClearData.timer<=0 and ready and not pendingStageClearData.transitionStarted then
                local data = pendingStageClearData
                data.transitionStarted=startScreenPixelTransition(function()
                    openFinalBossStoryFromArena(data)
                end,{holdDuration=.18,revealDuration=.68,skipReveal=false})
            end
            if pendingStageClearData then drawBattleArenaFrame() end
            return
        end
        if pendingStageClearData.timer <= 0 and not pendingStageClearData.transitionStarted then
            local data = pendingStageClearData
            data.transitionStarted = startScreenPixelTransition(function()
                openArenaStoryResult(data)
            end,{holdDuration=.18,revealDuration=.68,skipReveal=false})
        end
    end

    if
        gameState == "battle"
        and battleCardHUD
        and battleCardHUD.isDiscardModalActive
        and battleCardHUD:isDiscardModalActive()
    then
        dt = 0
    end

    -- SAMOUCZEK: gra stoi (dt = 0), samouczek liczy wlasny czas.
    if gameState == "battle" and GameTutorial and GameTutorial.active then
        dt = GameTutorial:battleDt(dt or 0)
    end

    if gameState == "battle" and not pendingStageClearData and not stageClearScreen
        and not defeatScreen and not pendingIzzyDefeatHandExit
        and achievementManager and achievementManager.battleState then
        local b = achievementManager.battleState
        b.elapsed = (b.elapsed or 0) + (dt or 0)
        if PlaytestStats and not (FreeFight and FreeFight.active) then PlaytestStats:add("battleTime",dt or 0,true) end
    end

    -- Licznik LOG (Android): czas logiki walki w tej klatce.
    PROF_T0 = os.clock()

    -- Timer TACTICAL STUN odliczamy raz na klatke, niezaleznie od liczby ENEMY.
    updateTacticalGlobalStunWindow(dt)
    updateTacticalBombardment(dt)
    updateTacticalDelayedHeroSpawns(dt)
    updateTacticalArmyQueue()

    updateFrancoCounter(dt or 0)
    if ArenaDirector then ArenaDirector:update(dt) end
    -- Raport najpierw: zaklada nowy raport, zanim PackageDirector cos do niego dopisze.
    if BattleReport then BattleReport:update(dt) end
    if IzzyArenaStart then IzzyArenaStart:update(dt) end
    if PackageDirector then PackageDirector:update(dt) end
    if FreeFight and FreeFight.active then FreeFight:update(dt) end
    updateTestWaves(dt)

    updateHeroCooldowns(dt)
    updateRespect(dt)
    updateRespectDropCooldown(dt)
    updateBattleHeroUI(dt)

    ------------------------------------------------
    -- Najpierw zapisujemy obciążenie aktualnych celów.
    -- Nowe wybory w tej klatce będą już rozkładane.
    ------------------------------------------------

    prepareTargetReservations()
    prepareEnemyMeleeEngagements()

    updateTankCardEffects(dt)
    updateSupportCardEffects(dt)

    ------------------------------------------------
    -- NORMAL GRID: tylko MELEE / BLEED / TANK.
    ------------------------------------------------
    if HeroTacticalPositioning then
        HeroTacticalPositioning:update(
            dt,
            heroes,
            enemies
        )
        updateTacticalPushWatchdog(dt)

        HeroTacticalPositioning:beforeHeroesUpdate(
            heroes
        )
    end

    -- Po zniszczeniu bramy końcówka pozostaje w pełni żywa: HERO, particle,
    -- combat text i pozostałe efekty nadal dostają normalne dt.
    updateHeroes(dt)

    -- BULL_COVER / ANTY-KLIN: po normalnym AI HERO delikatnie kierujemy
    -- aktywne MELEE w szczeliny klina i aktywujemy ich tymczasowe bonusy.
    if BullTactic and BullTactic.updateHeroes then
        BullTactic.updateHeroes(dt,heroes)
    end

    local stageClearStartedNow =
        startStageClearIfNeeded()

    if stageClearStartedNow then
        -- Nie zerujemy dt. STAGE CLEAR jest tylko nakładką na żywą końcówkę
        -- areny; particle, floating text, shouty i animacje mają dokończyć się płynnie.
    end

    if BullTactic and BullTactic.beforeEnemiesUpdate then
        BullTactic.beforeEnemiesUpdate(dt,heroes,enemies)
    end

    updateEnemies(dt)

    if BullTactic and BullTactic.afterEnemiesUpdate then
        BullTactic.afterEnemiesUpdate(dt,heroes,enemies)
    end

    ------------------------------------------------
    -- Fizyczny push po normalnym update ENEMY.
    ------------------------------------------------
    if HeroTacticalPositioning then
        HeroTacticalPositioning:afterEnemiesUpdate(
            dt,
            heroes,
            enemies
        )
    end

    -- Enemy mogli w tej klatce zabic HERO.
    updateDeckHeroDeaths()

    ------------------------------------------------
    -- ROZPYCHANIE ENEMY TEJ SAMEJ DRUZYNY
    -- HERO positioning bedzie obslugiwany przez nowy system gridu.
    ------------------------------------------------
    applyTeamSeparation(
        enemies,
        dt
    )

    applyTankFormationAndSpartan(dt)

    applyStageArenaBounds()
    if ArenaDirector then ArenaDirector:applyMarch(dt) end
    if PackageDirector then PackageDirector:applyMarch(dt) end
    if BossZomo then BossZomo:update(dt) end

    if EnemyFence and EnemyFence.syncPavelCoverPositions then
        EnemyFence.syncPavelCoverPositions()
    end

    if EnemyFence and EnemyFence.syncEthanAssaultPositions then
        EnemyFence.syncEthanAssaultPositions()
    end

    -- GATE HIT FX: lekki shake grafiki po każdym trafieniu.
    if gate and gate.update then
        gate:update(dt)
    end

    updateStadiumGateVisualState()

    updateBloodRain(dt)
    updateArtilleryRain(dt)
    updateBurningBins(dt)
    updateBricks(dt)
    updateBottles(dt)
    updateGasGrenades(dt)
    updateMedkits(dt)
    updateBigBerthas(dt)
    updateFlyingBins(dt)

    if combatText then

        combatText:update(dt)
    end

    if screenBlood then

        screenBlood:update(dt)
    end

    if groundBlood then

        groundBlood:update(dt, heroes, enemies)
    end

    if rainLayer then
        rainLayer:update(dt)
    end


    cleanupRemoved()

    if PROF and PROF_T0 then PROF.upd = (PROF.upd or 0) + (os.clock() - PROF_T0); PROF_T0 = nil end

    ------------------------------------------------
    -- RENDER STAŁEGO ŚWIATA 2560 x 1440
    ------------------------------------------------

    drawBattleArenaFrame()
end

-- Shared render pass, including the live final-boss victory exit.
function drawBattleArenaFrame()
    beginGameViewport()

    if stadiumScene then
        stadiumScene:drawBackground()
    end

    ------------------------------------------------
    -- PIXEL RAIN
    -- warstwa miedzy tlem planszy a zawodnikami
    ------------------------------------------------

    if rainLayer then
        rainLayer:draw()
    end

    ------------------------------------------------
    -- PLAMY KRWI NA ZIEMI
    -- rysowane pod postaciami i pociskami
    ------------------------------------------------

    if groundBlood then
        groundBlood:draw()
    end

    if drawEnemyFenceDrops then
        drawEnemyFenceDrops()
    end

    local drawList =
        buildUnitDrawList()

    for _, unit in ipairs(drawList) do

        if stageClearScreen then

            if
                unit.team ~= "hero"
                and
                unit.unitType ~= "izzy"
            then
                unit:draw()
            end

        elseif
            not defeatScreen
            or
            unit ~= izzy
        then

            unit:draw()

        end

        if unit.team ~= "hero" and drawEnemyFenceOverlay then
            drawEnemyFenceOverlay(unit)
        end

        if unit.team ~= "hero" and drawEnemyGlobalStunIndicator then
            drawEnemyGlobalStunIndicator(unit)
        end
    end

    for _, brick in ipairs(bricks) do

        if
            brick
            and
            not brick.removed
        then

            brick:draw()
        end
    end


    for _, bottle in ipairs(bottles) do

        if
            bottle
            and
            not bottle.removed
        then

            bottle:draw()
        end
    end

    for _, medkit in ipairs(medkits) do

        if
            medkit
            and
            not medkit.removed
        then

            medkit:draw()
        end
    end



    -- Granaty gazowe rysujemy po jednostkach i zwyklych projectile,
    -- bo aktywna chmura ma zaslaniac fragment areny.
    for _, grenade in ipairs(gasGrenades or {}) do
        if grenade and not grenade.removed then
            grenade:draw()
        end
    end


    for _, projectile in ipairs(
        bigBerthas or {}
    ) do

        if
            projectile
            and
            not projectile.removed
        then

            projectile:draw()
        end
    end

    for _, projectile in ipairs(flyingBins or {}) do
        if projectile and not projectile.removed then
            projectile:draw()
        end
    end

    ------------------------------------------------
    -- PIXEL FX
    -- krew / kurz / szklo / cegly / bombardowanie
    -- rysowane nad walka, ale pod HUD-em
    ------------------------------------------------

    if groundBlood and groundBlood.drawEffects then
        groundBlood:drawEffects()
    end

    ------------------------------------------------
    -- FOREGROUND STADIONU
    -- słupek + przednia część otwartej furtki
    ------------------------------------------------

    if stadiumScene then
        stadiumScene:drawForeground()
    end

    if combatText then

        combatText:draw()
    end

    -- TACTICAL STUN: centralny, pomaranczowy countdown migajacy raz na sekunde.
    if drawTacticalGlobalStunOverlay then
        drawTacticalGlobalStunOverlay()
    end

    if SHOW_BATTLE_HERO_UI then
        drawBattleUI()
    end

    ------------------------------------------------
    -- HUD ETAPU: GATE + WAVE
    ------------------------------------------------

    local hud = ensureStageHUD and ensureStageHUD() or stageHUD

    if hud then
        hud:draw(
            gate,
            levelWaveIndex,
            (FreeFight and FreeFight.active) and (FREE_FIGHT.hudMax or 99) or #LEVEL_1_WAVES,
            battleDeckManager
        )
    end

    -- TACTICAL maja byc nad panelami StageHUD, a nie pod nimi.
    if battleCardHUD and battleCardHUD.drawTacticalTopSlots then
        battleCardHUD:drawTacticalTopSlots()
    end

    -- +3 RESPECT z killa ma byc ponad trzema kartami TACTICAL.
    if battleCardHUD and battleCardHUD.drawCombatRespectDropTopLayer then
        battleCardHUD:drawCombatRespectDropTopLayer()
    end

    -- "TEJ KARTY NIE ZAGRASZ TERAZ!" nad kartami TACTICAL.
    if battleCardHUD and battleCardHUD.drawTacticalRejectCaption then
        battleCardHUD:drawTacticalRejectCaption()
    end

    -- "ZA MALO RESPEKTU!" odlatujace do tarczy respektu.
    if battleCardHUD and battleCardHUD.drawNotEnoughRespectCaption then
        battleCardHUD:drawNotEnoughRespectCaption()
    end

    ------------------------------------------------
    -- ODDAJ 3 KARTY: FINALNY PASS MODALA
    -- Rysujemy dopiero PO StageHUD, wiec duze karty,
    -- czarny naglowek i OK sa zawsze nad DECK/RESPEKT/FALA.
    ------------------------------------------------
    if
        battleCardHUD
        and battleCardHUD.drawDiscardModalTopLayer
        and battleCardHUD.isDiscardModalActive
        and battleCardHUD:isDiscardModalActive()
    then
        battleCardHUD:drawDiscardModalTopLayer()
    end

    ------------------------------------------------
    -- STARY TacticCardHUD NIE JEST JUZ RYSOWANY.
    -- TEAM jest slotem 7 w BattleCardHUD.
    ------------------------------------------------

    ------------------------------------------------
    -- KREW NA EKRANIE / OCHLAPANIE KAMERY
    -- RYSOWANE NA SAMYM KOŃCU, NAD CAŁĄ SCENĄ
    ------------------------------------------------

    if screenBlood then

        screenBlood:draw()
    end

    if pendingStageClearData then
        drawPendingStageClearOverlay()
    end

    ------------------------------------------------
    -- FULLSCREEN OVERLAY EDGE SEAL
    --
    -- Defeat / StageClear sa rysowane po calej arenie jako nakladki.
    -- Przy fractional viewport scale na iPadzie potrafil zostac 1-3 px
    -- poprzedniej planszy przy gornej / dolnej krawedzi.
    -- Czarny overscan wychodzi poza logiczne 2560x1440 i domyka
    -- fizyczne krawedzie bez wzgledu na zaokraglenie skali.
    ------------------------------------------------
    local function drawFullscreenOverlayEdgeSeal()
        pushStyle()
        rectMode(CORNER)
        noStroke()
        fill(0,0,0,255)
        rect(-24,-24,GAME_W+48,GAME_H+48)
        popStyle()
    end

    if defeatScreen then
        drawFullscreenOverlayEdgeSeal()
        defeatScreen:draw()
    end

    if stageClearScreen then
        drawFullscreenOverlayEdgeSeal()
        stageClearScreen:draw()
    end

    if GameTutorial and GameTutorial.active then GameTutorial:draw() end
    if runPauseMenu and runPauseMenu:isActive() then runPauseMenu:draw() end
    if runDeckScreen then runDeckScreen:draw() end

    -- Kurtyna pikselowa zawsze na wierzchu areny (wejscie na arene,
    -- wyjscie po zwyciestwie, finał Bolo) - bez prześwitów.
    drawScreenPixelTransition()

    endGameViewport()
end
function drawPendingStageClearOverlay()
    if not pendingStageClearData then return end

    local total=pendingStageClearData.totalDuration or 4.2
    local remain=pendingStageClearData.timer or 0
    local elapsed=math.max(0,total-remain)

    -- Od ok. 1.55 s czarne piksele zaczynaja zabierac stadion.
    -- Po ok. 3.25 s mamy juz pelne czarne tlo, ale HERO nadal biegna.
    local fadeP=0
    local eased=0
    if not pendingStageClearData.finalBoss then
        fadeP=math.max(0,math.min(1,(elapsed-1.55)/1.70))
        eased=fadeP*fadeP*(3-2*fadeP)
    end

    if eased>0 then
        pushStyle()
        rectMode(CENTER)
        noStroke()
        local pixels=pendingStageClearData.blackPixels or {}
        local threshold=eased
        for _,p in ipairs(pixels) do
            if p.order<=threshold then
                fill(0,0,0,255)
                rect(p.x,p.y,p.size,p.size)
            end
        end
        -- koncowka domyka mikroszczeliny miedzy pikselami
        if fadeP>0.88 then
            fill(0,0,0,255*math.min(1,(fadeP-0.88)/0.12))
            rectMode(CORNER)
            rect(-8,-8,GAME_W+16,GAME_H+16)
            rectMode(CENTER)
        end
        popStyle()
    end

    -- Na stadionie biegacze sa rysowani w liscie jednostek (sortowanie Y),
    -- wiec zaslaniaja i sa zaslaniani jak zwykle postacie. Gdy czern
    -- zabiera stadion, ta sama parada stopniowo pojawia sie nad czernia.
    if eased>0 then
        local runners=pendingStageClearData.runners or {}
        local sorted={}
        for i,r in ipairs(runners) do sorted[i]=r end
        table.sort(sorted,function(a,b) return a.y>b.y end)
        local alpha=255*eased*eased
        for _,r in ipairs(sorted) do drawVictoryRunner(r,alpha) end
    end

    -- STAGE CLEAR pozostaje nad calym przejsciem i dopiero pod koniec znika.
    local titleFade=1
    if elapsed>3.55 then titleFade=math.max(0,1-(elapsed-3.55)/0.55) end
    if titleFade>0 then
        pushStyle()
        font("VCROSDMono")
        textMode(CENTER)
        local tm=ElapsedTime or 0
        local pulse=0.965+0.065*(0.5+0.5*math.sin(tm*5.0))
        fontSize(220*pulse)
        local x=GAME_W*0.5
        local y=GAME_H*0.5
        local a=255*titleFade
        fill(255,255,255,a)
        local o=6
        text("STAGE CLEAR",x-o,y)
        text("STAGE CLEAR",x+o,y)
        text("STAGE CLEAR",x,y-o)
        text("STAGE CLEAR",x,y+o)
        fill(255,235,35,a)
        text("STAGE CLEAR",x,y)
        popStyle()
    end
end

------------------------------------------------
-- BUTTON HIT
------------------------------------------------

function isTouchInsideButton(
    touch,
    button
)

    local dx =
        touch.x -
        button.x

    local dy =
        touch.y -
        button.y

    return
        dx * dx +
        dy * dy
        <=
        button.radius *
        button.radius
end


------------------------------------------------
-- TOUCH
------------------------------------------------

function touched(touch)

    -- Ekran ladowania przy starcie nie reaguje na dotyk.
    if startupLoader then return end

    -- SAMOUCZEK przejmuje dotyk (DALEJ / POMIN); lapka gra sztucznym dotykiem.
    if GameTutorial and GameTutorial.active and GameTutorial:touched(touch) then return end

    -- Podczas globalnego przejscia ekranowego blokujemy wszystkie dotkniecia,
    -- aby pod czarnymi pikselami nie wykonac podwojnego klikniecia.
    if isScreenPixelTransitionActive() then
        return
    end

    if arenaInfoResultScreen then
        if touch.state == BEGAN and isInsideGameViewportScreen(touch.x,touch.y) then
            arenaInfoResultScreen:touched(gameTouch(touch))
        end
        return
    end

    if gameState == "free_fight" then
        if touch.state == BEGAN and not isInsideGameViewportScreen(touch.x,touch.y) then return end
        local t = gameTouch(touch)
        if newCardUnlockScreen then newCardUnlockScreen:touched(t);return end
        if freeFightScreen then freeFightScreen:touched(t) end
        return
    end

    ------------------------------------------------
    -- MENU GLOWNE
    ------------------------------------------------

    if gameState == "main_menu" then

        if
            touch.state == BEGAN
            and
            not isInsideGameViewportScreen(
                touch.x,
                touch.y
            )
        then
            return
        end

        touch =
            gameTouch(
                touch
            )

        if mainMenu then
            mainMenu:touched(
                touch
            )
        end

        return
    end

    if gameState == "izzy_talk" then
        if touch.state==BEGAN and not isInsideGameViewportScreen(touch.x,touch.y) then return end
        touch=gameTouch(touch)
        if izzyTalkScreen then izzyTalkScreen:touched(touch) end
        return
    end

    if gameState == "story_intro" then
        if touch.state == BEGAN and not isInsideGameViewportScreen(touch.x,touch.y) then return end
        touch = gameTouch(touch)
        if storyIntroScreen and not isScreenPixelTransitionActive() then
            if CutsceneSkip and CutsceneSkip.hitPlay and CutsceneSkip:hitPlay(touch) then
                if gameAudioMenuClick then gameAudioMenuClick() end
                skipStoryIntroToTeamSelect()
                return
            end
            storyIntroScreen:touched(touch)
        end
        return
    end



    ------------------------------------------------
    -- TWORCA
    ------------------------------------------------

    if gameState == "developer_menu" then

        if
            touch.state == BEGAN
            and
            not isInsideGameViewportScreen(
                touch.x,
                touch.y
            )
        then
            return
        end

        touch =
            gameTouch(
                touch
            )

        if developerScreen then
            developerScreen:touched(
                touch
            )
        end

        return
    end

    ------------------------------------------------
    -- WORLD MAP TEST
    ------------------------------------------------

    if gameState == "world_map_test" then

        if
            touch.state == BEGAN
            and
            not isInsideGameViewportScreen(
                touch.x,
                touch.y
            )
        then
            return
        end

        touch = gameTouch(touch)

        -- Nakladka nad mapa (np. cofniecie ROZWOJU EKIPY przy drugiej szansie).
        if newCardUnlockScreen then newCardUnlockScreen:touched(touch); return end
        if runDeckScreen then runDeckScreen:touched(touch); return end
        if runPauseMenu and runPauseMenu:isActive() then runPauseMenu:touched(touch); return end

        if worldMapScreen then
            worldMapScreen:touched(touch)
        end

        return
    end


    ------------------------------------------------
    -- PROCEDURAL CARD TEST
    ------------------------------------------------

    if gameState == "procedural_card_test" then

        if
            touch.state == BEGAN
            and
            not isInsideGameViewportScreen(
                touch.x,
                touch.y
            )
        then
            return
        end

        touch = gameTouch(touch)

        if proceduralCardTestScreen then
            proceduralCardTestScreen:touched(touch)
        end

        return
    end


    ------------------------------------------------
    -- CARD BROWSER
    ------------------------------------------------

    if gameState == "card_browser" then

        if
            touch.state == BEGAN
            and
            not isInsideGameViewportScreen(
                touch.x,
                touch.y
            )
        then
            return
        end

        touch = gameTouch(touch)

        if cardBrowserScreen then
            cardBrowserScreen:touched(touch)
        end

        return
    end


    ------------------------------------------------
    -- TEAM SELECT potrzebuje BEGAN / MOVING / ENDED
    -- do rozroznienia TAP i PRZYTRZYMANIA.
    ------------------------------------------------

    if gameState == "team_select" then

        if
            touch.state == BEGAN
            and
            not isInsideGameViewportScreen(
                touch.x,
                touch.y
            )
        then
            return
        end

        touch =
            gameTouch(
                touch
            )

        if teamSelectScreen then
            teamSelectScreen:touched(
                touch
            )
        end

        return
    end

    if
        touch.state == BEGAN
        and
        not isInsideGameViewportScreen(
            touch.x,
            touch.y
        )
    then
        return
    end

    if
        touch.state == BEGAN
        or
        touch.state == MOVING
        or
        touch.state == ENDED
    then

        touch =
            gameTouch(
                touch
            )
    end

    if newCardUnlockScreen then
        newCardUnlockScreen:touched(touch)
        return
    end

    if gameState == "battle" then
        if runDeckScreen then runDeckScreen:touched(touch); return end
        if runPauseMenu and runPauseMenu:isActive() then runPauseMenu:touched(touch); return end

        if touch.state == BEGAN then
            local hud=ensureStageHUD and ensureStageHUD() or stageHUD
            if hud and hud.menuLeft and hud.menuRight and hud.menuTopH and hud.menuBottomH then
                local topY=GAME_H-hud.menuTopH
                local bottomY=GAME_H-hud.menuBottomH
                if touch.x>=hud.menuLeft and touch.x<=hud.menuRight and touch.y>=bottomY and touch.y<=topY then
                    if openRunPauseMenu() then gameAudioMenuClick() end
                    return
                end
            end
        end
    end

    ------------------------------------------------
    -- NOWY HUD KART - 6 HERO + 1 TEAM / TAP + HOLD
    ------------------------------------------------

    if
        gameState == "battle"
        and
        battleCardHUD
        and
        not defeatScreen
        and
        not stageClearScreen
    then

        local consumed =
            battleCardHUD:touched(
                touch
            )

        if consumed then
            return
        end
    end

    if touch.state ~= BEGAN then
        return
    end

    ------------------------------------------------
    -- STAGE CLEAR / DEFEAT SCREEN
    ------------------------------------------------

    if stageClearScreen then

        stageClearScreen:touched(
            touch
        )

        return
    end

    if defeatScreen then

        defeatScreen:touched(
            touch
        )

        return
    end

    ------------------------------------------------
    -- BattleCardHUD obsluguje karty wyzej.
    ------------------------------------------------

    if USE_NEW_HERO_UI then
        return
    end


    if
        isTouchInsideButton(
            touch,
            testSebixButton
        )
    then

        spawnTestSebix()

        return
    end

    if
        isTouchInsideButton(
            touch,
            testAlbertoButton
        )
    then

        spawnTestAlberto()

        return
    end

    if
        isTouchInsideButton(
            touch,
            testChudyButton
        )
    then

        spawnTestChudy()

        return
    end

    if
        isTouchInsideButton(
            touch,
            testKrakowiakButton
        )
    then

        spawnTestKrakowiak()

        return
    end


    if
        isTouchInsideButton(
            touch,
            testWariatButton
        )
    then

        spawnTestWariat()

        return
    end


    if
        isTouchInsideButton(
            touch,
            testOjciecButton
        )
    then

        spawnTestOjciec()

        return
    end


    if
        isTouchInsideButton(
            touch,
            testMariaButton
        )
    then

        spawnTestMaria()

        return
    end


    if
        isTouchInsideButton(
            touch,
            testFrancoButton
        )
    then

        spawnTestFranco()

        return
    end


    if
        isTouchInsideButton(
            touch,
            testSashaButton
        )
    then

        spawnTestSasha()

        return
    end


    if
        isTouchInsideButton(
            touch,
            testSzajbaButton
        )
    then

        spawnTestSzajba()

        return
    end
end

-- ADAPTIVE ARENA DIRECTOR (trial). Ordinary arenas only; never edits wave data.
ArenaDirector = { enabled = true }
-- Raporty dyrektora trafialy do telemetrii balansu (usunietej); zostaje pusta funkcja.
function ArenaDirector:report(event,kind,reason)
end
function ArenaDirector:finishReport(reason)
    if self.active then self:report("DIRECTOR_END",self.active.kind,reason) end
    if self.pending then self:report("DIRECTOR_CANCEL",self.pending.kind,reason) end
    self.active=nil;self.pending=nil
end
function ArenaDirector:reset()
    self.arena = enemies
    self.clock, self.dominance, self.cooldown = 0, 0, 0
    self.wave, self.used, self.count = nil, {}, 0
    self.observed, self.samples, self.heroHP = {}, {}, {}
    self.active, self.pending = nil, nil
    self.damagePressure = 0
    self.rightHeld,self.rangerSafe,self.clusterHeld=0,0,0
    self.replacements={};self.previousCount=0
end
function ArenaDirector:eligible()
    local wave = LEVEL_1_WAVES and LEVEL_1_WAVES[levelWaveIndex or 1]
    if FreeFight and FreeFight.active then return false end
    -- Kolumny 5-12 obsluguje PackageDirector.
    if PackageDirector and PackageDirector:isPackageArena() then return false end
    return self.enabled and gameState == "battle" and activeArenaKind ~= "ZOMO"
        and activeNormalFightScenarioFamily ~= "ZOMO_TEST"
        and activeMapBattleNodeType ~= "boss" and not developerBossTestActive
        and not boloBossRef and not (wave and wave.bossEncounter)
        and not levelComplete and not gateAssaultStarted and not stadiumRushStarted
        and not pendingStageClearData and not stageClearScreen
        and not areRegularWavesFinished()
end
local function directorAlive(u)
    return u and not u.removed and u.isAlive and u:isAlive()
end
-- Observe lethal damage at its source, so intervention deaths do not reset
-- the ordinary-enemy ranger survival timer.
function ArenaDirector:watchDamage()
    local cs=combatSystem
    if not cs or cs._directorObserved or not cs.damage then return end
    local original=cs.damage
    cs.damage=function(system,target,info,...)
        local wasAlive=directorAlive(target)
        local result=original(system,target,info,...)
        if wasAlive and not directorAlive(target) and target.team=="hero"
            and getHeroDevelopmentClass and getHeroDevelopmentClass(target)=="ranged" then
            local source=type(info)=="table" and info.source
            if not (source and source._directorUnit) then
                ArenaDirector.rangerSafe=0
            end
        end
        return result
    end
    cs._directorObserved=true
end
function ArenaDirector:measure(dt)
    local n,hp,maxHP,front,ranged,rhp,rmax,damage=0,0,0,0,0,0,0,0
    local current,rs={},{}
    for _,h in ipairs(heroes or {}) do
        if directorAlive(h) and h.unitType~="izzy" then
            n=n+1;hp=hp+math.max(0,h.hp or 0);maxHP=maxHP+math.max(1,h.maxHP or h.hp or 1)
            if (h.x or 0)>=GAME_W*2/3 then front=front+1 end
            if getHeroDevelopmentClass and getHeroDevelopmentClass(h)=="ranged" then
                ranged=ranged+1;rhp=rhp+(h.hp or 0);rmax=rmax+(h.maxHP or h.hp or 1);rs[#rs+1]=h
            end
            if self.heroHP[h] then damage=damage+math.max(0,self.heroHP[h]-(h.hp or 0)) end
            current[h]=h.hp or 0
        end
    end
    local lost=0
    for h,oldHP in pairs(self.heroHP) do
        if not current[h] then damage=damage+math.max(0,oldHP);lost=lost+1 end
    end
    if lost>0 then self.replacements[#self.replacements+1]={at=self.clock,n=self.previousCount or n} end
    self.heroHP=current;self.previousCount=n
    self.damagePressure=(self.damagePressure or 0)*math.exp(-dt/8)+damage
    for _,e in ipairs(enemies or {}) do
        if not e._directorUnit and directorAlive(e) then
            self.observed[e]=self.observed[e] or {at=self.clock}
            self.observed[e].x=e.x
        end
    end
    for e,record in pairs(self.observed) do
        if not directorAlive(e) then
            self.samples[#self.samples+1]={at=self.clock,x=record.x or 0}
            self.observed[e]=nil
        end
    end
    local kills,right=0,0
    for i=#self.samples,1,-1 do
        local r=self.samples[i]
        if self.clock-r.at>15 then table.remove(self.samples,i)
        else kills=kills+1;if r.x>=GAME_W*2/3 then right=right+1 end end
    end
    local restored=0
    for i=#self.replacements,1,-1 do
        local r=self.replacements[i]
        if not r.restored and self.clock-r.at<=5 and n>=r.n then r.restored=true end
        if self.clock-r.at>30 then table.remove(self.replacements,i)
        elseif r.restored then restored=restored+1 end
    end
    local safe=self.damagePressure<math.max(1,maxHP*.08)
    local rightEnemy=false
    for _,e in ipairs(enemies or {}) do
        if directorAlive(e) and not e._directorUnit and (e.x or 0)<GAME_W*2/3 then rightEnemy=true;break end
    end
    local locked=front>=4 and not rightEnemy
    self.rightHeld=locked and self.rightHeld+dt or 0
    self.rangerSafe=(ranged>=6 and rmax>0 and rhp/rmax>=.8) and self.rangerSafe+dt or 0
    local clustered=false
    for _,anchor in ipairs(rs) do
        local near=0
        for _,h in ipairs(rs) do
            if math.abs(h.x-anchor.x)<=GAME_W*.12 and math.abs(h.y-anchor.y)<=GAME_H*.15 then near=near+1 end
        end
        if near>=5 then clustered=true;break end
    end
    self.clusterHeld=(clustered and rmax>0 and rhp/rmax>=.8 and safe) and self.clusterHeld+dt or 0
    local triggers={}
    if self.rangerSafe>=45 then triggers[#triggers+1]={id="safe_rangers",kinds={"rush","barrage"}} end
    if self.rightHeld>=15 then triggers[#triggers+1]={id="right_third",kinds={"wall"}} end
    if kills>=10 and right>kills/2 and safe then triggers[#triggers+1]={id="entry_grinder",kinds={"wall","rush"}} end
    if restored>=3 then triggers[#triggers+1]={id="rapid_replacements",kinds={"bins"}} end
    if self.clusterHeld>=15 then triggers[#triggers+1]={id="clustered_backline",kinds={"barrage"}} end
    local izzySafe=not izzy or (directorAlive(izzy) and (izzy.hp or 0)>=.5*(izzy.maxHP or 300))
    return {strong=n>=20 and maxHP>0 and hp/maxHP>=.72 and safe and izzySafe,triggers=triggers}
end
function ArenaDirector:spawnManoeuvre(kind)
    local units={}
    if kind=="wall" or kind=="rush" then
        local count=kind=="wall" and 5 or 12
        for i=1,count do
            local u
            if kind=="wall" then u=spawnTestZomoTarcza(i,"neutral")
            elseif i<=6 then u=spawnTestEthan(i,"neutral")
            else u=spawnTestSzczur(i-6,"neutral") end
            u._directorUnit=true
            u._directorMarch={kind=kind,left=kind=="wall" and 12 or 5,
                x=GAME_W*1.015+(kind=="rush" and math.floor((i-1)/6)*GAME_W*.035 or 0)}
            local slot=kind=="wall" and i or ((i-1)%6+1)
            local slots=kind=="wall" and 5 or 6
            u.y=StageLayout.moveMinY+(StageLayout.moveMaxY-StageLayout.moveMinY)*(slot-.5)/slots
            u._directorMarch.y=u.y
            u.stageEntryY=u.y
            u.stageEntryComplete=true -- bez skoku na Y bramy w pierwszej klatce
            units[#units+1]=u
        end
        self.active={units=units,kind=kind,left=30}
    elseif kind=="barrage" then
        self.active={kind=kind,left=30,shots=20,berthas=2,smallBins=3,timer=0}
    elseif kind=="bins" then
        self.active={kind=kind,left=30,bins={},pairsLeft=2,pairTimer=0,
            damageScale=({1,1.25,1.5})[math.max(1,math.min(3,activeMapBattleTier or 1))]}
        self:spawnBinPair(self.active)
    end
    debugLog("DIRECTOR: "..kind.." wave "..tostring(levelWaveIndex))
    self:report("DIRECTOR_START",kind,self.lastTrigger or "spawned")
end
function ArenaDirector:spawnBinPair(a)
    for i=1,2 do
        if spawnBurningBinNow("enemy",a.damageScale) then
            local b=burningBins[#burningBins]
            b._directorUnit=true
            if b.owner then b.owner._directorUnit=true end
            b.y=StageLayout.moveMinY+(StageLayout.moveMaxY-StageLayout.moveMinY)*((i-1+math.random())/2)
            a.bins[#a.bins+1]=b
        end
    end
    a.pairsLeft=a.pairsLeft-1;a.pairTimer=2
end
function ArenaDirector:updateActive(dt)
    local a=self.active
    if not a then return end
    a.left=a.left-dt
    if a.kind=="bins" and a.pairsLeft>0 then
        a.pairTimer=a.pairTimer-dt
        if a.pairTimer<=0 then self:spawnBinPair(a) end
    end
    if a.kind=="barrage" then
        a.timer=a.timer-dt
        if a.timer<=0 then
            -- Full bombardment, independent of the scenario's own salvo:
            -- 10 bricks + 10 bottles, then 2 Berthas and 3 small bins.
            local targets={}
            for _,h in ipairs(heroes or {}) do
                if directorAlive(h) and getHeroDevelopmentClass
                    and getHeroDevelopmentClass(h)=="ranged" then targets[#targets+1]=h end
            end
            local target=#targets>0 and targets[math.random(#targets)]
                or getLivingPreWaveHeroTargets(true)
            if a.shots>0 then
                if target then
                    local tier=math.max(1,math.min(3,activeMapBattleTier or 1))
                    local y=GAME_H*(.64+math.random()*.18)
                    local owner=makeEnemyBarrageOwner(y)
                    owner._directorUnit=true
                    if a.shots%2==0 and Brick then
                        table.insert(bricks,Brick(owner.x,y,target,owner,({15,25,35})[tier]))
                    elseif Bottle then table.insert(bottles,Bottle(owner,target,({10,13,15})[tier],{})) end
                end
                a.shots=a.shots-1;a.timer=a.shots>0 and 1/3 or .55
            elseif a.berthas>0 then
                if target and BigBertha then
                    local owner=makeEnemyBarrageOwner(GAME_H*(.68+math.random()*.16))
                    owner._directorUnit=true
                    local bertha=BigBertha(owner,target.x,(target.y or GAME_H*.28)+GAME_H*.02,{},({16,20,24})[math.max(1,math.min(3,activeMapBattleTier or 1))])
                    bertha.damageHeroes=true;bertha.reflectedHeroes=heroes
                    bertha.enemyPreWaveProjectile=true;bertha.rotationSpeed=520
                    table.insert(bigBerthas,bertha)
                end
                a.berthas=a.berthas-1;a.timer=a.berthas>0 and .78 or .75
            elseif a.smallBins>0 then
                if target and SmallBinProjectile then
                    local bin=SmallBinProjectile(target,heroes)
                    bin.owner._directorUnit=true
                    local scale=({1,1.25,1.5})[math.max(1,math.min(3,activeMapBattleTier or 1))]
                    bin.primaryDamage=math.floor(30*scale+.5)
                    bin.splashDamage=math.floor(20*scale+.5)
                    table.insert(flyingBins,bin)
                end
                a.smallBins=a.smallBins-1;a.timer=a.smallBins>0 and .82 or 1.45
            else a.left=0 end
        end
    end
    local alive=false
    for _,u in ipairs(a.units or {}) do if directorAlive(u) then alive=true end end
    for _,b in ipairs(a.bins or {}) do if not b.removed and not b.dead then alive=true end end
    if a.left<=0 or (a.units and not alive) or (a.bins and a.pairsLeft==0 and not alive) then
        self:report("DIRECTOR_END",a.kind,a.left<=0 and "duration_complete" or "cleared")
        self.active=nil;self.cooldown=20;self.dominance=0
    end
end
function ArenaDirector:update(dt)
    if self.arena~=enemies then self:reset() end
    if not self:eligible() then
        if self.active or self.pending then self:finishReport("arena_ineligible") end
        self.pending=nil;self.dominance=0
        return
    end
    if dt<=0 or (tacticalGlobalStunTimer or 0)>0 then return end
    self:watchDamage()
    self.clock=self.clock+dt
    if self.wave~=levelWaveIndex then self.wave=levelWaveIndex;self.used={};self.count=0 end
    self:updateActive(dt)
    self.cooldown=math.max(0,self.cooldown-dt)
    local m=self:measure(dt)
    if self.active then return end
    if self.pending then
        if not m.strong then
            self:report("DIRECTOR_CANCEL",self.pending.kind,"advantage_lost")
            self.pending=nil;self.dominance=0;return
        end
        self.pending.left=self.pending.left-dt
        if self.pending.left<=0 then
            local kind=self.pending.kind;self.lastTrigger=self.pending.trigger;self.pending=nil
            self.used[kind]=true;self.count=self.count+1
            self:spawnManoeuvre(kind)
        end
        return
    end
    if self.cooldown>0 or self.count>=2 or not m.strong then return end
    local choices={}
    for _,trigger in ipairs(m.triggers) do
        for _,kind in ipairs(trigger.kinds) do
            if not self.used[kind] then choices[#choices+1]={kind=kind,trigger=trigger.id} end
        end
    end
    if #choices>0 then
        local choice=choices[math.random(#choices)]
        self.pending={kind=choice.kind,left=2,trigger=choice.trigger}
        self:report("DIRECTOR_WARNING",choice.kind,choice.trigger)
        if signalEnemyWaveIncoming then signalEnemyWaveIncoming() end
    end
end
-- Called after normal positioning: temporary breakthrough cannot be cancelled
-- by Sasha's numerical advantage, but neither attack grants invulnerability.
function ArenaDirector:applyMarch(dt)
    if not self:eligible() or dt<=0 then return end
    for _,u in ipairs(enemies or {}) do
        local m=u._directorMarch
        if m and directorAlive(u) and not u._carriedByHeroBin
            and (u.globalStunTimer or 0)<=0 then
            m.left=m.left-dt
            local speed=GAME_W*(m.kind=="wall" and .065 or .15)
            m.x=math.max(GAME_W/3,m.x-speed*dt)
            u.x=m.x;u.stageEntryComplete=true
            u.y=m.y -- rush tez trzyma swoj pas (bylo tylko dla muru)
            if m.kind=="wall" then
                for _,h in ipairs(heroes or {}) do
                    if directorAlive(h) and not h._carriedByEnemyBin
                        and math.abs((h.y or 0)-u.y)<(StageLayout.moveMaxY-StageLayout.moveMinY)/5
                        and (h.x or 0)>u.x-GAME_W*.035 and (h.x or 0)<u.x+GAME_W*.055 then
                        h.x=u.x-GAME_W*.035
                    end
                end
            end
            if m.left<=0 or m.x<=GAME_W/3 then u._directorMarch=nil end
        end
    end
end

-- =========================================================
-- TEMPO FAL (dane fal planszy z mapy, kopia - oryginalne tabele bez zmian)
-- =========================================================
local function copyWaveTable(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k,v in pairs(t) do out[k] = copyWaveTable(v) end
    return out
end

-- Zwykli wrogowie liczeni w minifali (klucze formacji / struktury pomijamy).
local WAVE_COUNT_KEYS = {"pala","szczur","ethan","london","pavel","byk","fence","fencePavel",
    "bullFence","bullByk","bullEthan","bullLondon","bullPavel","bullSzczur","bullPala","_random"}
local WAVE_ESCORT_KEYS = {"london","ethan","szczur","pavel","pala",
    "bullLondon","bullEthan","bullSzczur","bullPavel","bullPala"}

local function countWaveGroup(g)
    local n = 0
    for _,k in ipairs(WAVE_COUNT_KEYS) do n = n+(tonumber(g[k]) or 0) end
    for _,extra in ipairs(g._afterEnemyGroups or {}) do n = n+countWaveGroup(extra) end
    return n
end

-- Dokladamy wrogow proporcjonalnie do typow eskorty juz obecnych w minifali.
local function growWaveGroup(g,extra)
    local keys,total = {},0
    for _,k in ipairs(WAVE_ESCORT_KEYS) do
        local v = tonumber(g[k]) or 0
        if v > 0 then keys[#keys+1] = k;total = total+v end
    end
    if #keys == 0 then
        g._random = (tonumber(g._random) or 0)+extra
        return
    end
    local added = 0
    for _,k in ipairs(keys) do
        local share = math.floor(extra*(tonumber(g[k]) or 0)/total)
        g[k] = g[k]+share
        added = added+share
    end
    local i = 1
    while added < extra do
        g[keys[i]] = g[keys[i]]+1
        added = added+1
        i = i % #keys+1
    end
end

-- Fala 1 / minifala 1: zostawiamy max N losowo wybranych wrogow.
local function capWaveGroup(g,maxN)
    local pool = {}
    for _,k in ipairs(WAVE_COUNT_KEYS) do
        for _=1,math.floor(tonumber(g[k]) or 0) do pool[#pool+1] = k end
    end
    if #pool <= maxN then return end
    for _,k in ipairs(WAVE_COUNT_KEYS) do if g[k] then g[k] = 0 end end
    for _=1,maxN do
        local k = table.remove(pool,math.random(#pool))
        g[k] = (g[k] or 0)+1
    end
end

function adjustArenaWavePacing(waves)
    if type(waves) ~= "table" then return waves end
    local cfg = PACKAGE_SETTINGS
    waves = copyWaveTable(waves)

    local first = waves[1] and waves[1].groups and waves[1].groups[1]
    if type(first) == "table" then capWaveGroup(first,cfg.firstMiniMax or 2) end

    -- Male bombardowania z fal (4 cegly + 4 butelki) -> bombardowanie pakietowe
    -- w tym samym miejscu. Duze bombardowania elity zostaja bez zmian.
    for wi,w in ipairs(waves) do
        for mi,g in ipairs(w.groups or {}) do
            local b = type(g) == "table" and g._afterBombardment
            if type(b) == "table" and (tonumber(b.bricks) or 0)+(tonumber(b.bottles) or 0) <= 8 then
                g._afterBombardment = {packageStyle=true,label="F"..wi.."/m"..mi}
            end
        end
    end

    local normal = activeArenaKind ~= "ZOMO" and activeMapBattleNodeType ~= "boss"
        and activeMapBattleNodeType ~= "zomo" and activeMapBattleNodeType ~= "zomo_intercept"
    -- PROBA B: wiecej wrogow w kolumnach 9-12 (fale 2-4) wg R.
    if normal and (activeMapBattleColumn or 1) >= (cfg.extraEnemiesFromColumn or 9)
        and PACKAGE_SYSTEM_ENABLED and PackageDirector and PackageDirector.computeR then
        local r = PackageDirector:computeR()
        local extra = 0
        for _,row in ipairs(cfg.extraEnemies or {}) do
            if r >= row[1] then extra = row[2];break end
        end
        if extra > 0 then
            for wi = 2,#waves do
                for _,g in ipairs(waves[wi].groups or {}) do
                    if type(g) == "table" then
                        local n = countWaveGroup(g)
                        local add = math.ceil(n*extra)
                        if n > 0 and add > 0 then growWaveGroup(g,add) end
                    end
                end
            end
        end
    end

    -- SZTURM ETHANOW (BREAK_T), TIER I SCENARIUSZ 1 (kolumny 1-2): lagodniejszy start.
    -- Fala 1 i fala 2 m1-m9 bez scian (zwykle grupy Ethan/London/Szczur),
    -- pierwszy szturm za scianami dopiero F2/m10: 3 sciany + 3 Ethan + 2 London.
    -- Final F4/m10: 6 Ethan -> 6 Ethan -> szturm 3 sciany + 6 Ethan (bylo 10/10/5+10).
    if normal and activeNormalFightScenarioFamily == "BREAK_T"
        and (tonumber(activeMapBattleColumn) or 1) <= 2 then
        for wi = 1,2 do
            local groups = waves[wi] and waves[wi].groups or {}
            for mi,g in ipairs(groups) do
                if type(g) == "table" and not (wi == 2 and mi == #groups) then
                    g.fence = nil
                    g._ethanAssault = nil
                end
            end
        end
        local g2 = waves[2] and waves[2].groups and waves[2].groups[#waves[2].groups]
        if type(g2) == "table" then
            for _,k in ipairs({"ethan","london","szczur","pavel","pala","byk","fence"}) do g2[k] = nil end
            g2.fence,g2.ethan,g2.london,g2._ethanAssault = 3,3,2,true
        end
        local g4 = waves[4] and waves[4].groups and waves[4].groups[10]
        if type(g4) == "table" and g4.ethan then
            g4.ethan = math.min(g4.ethan,6)
            for _,after in ipairs(g4._afterEnemyGroups or {}) do
                if after.ethan then after.ethan = math.min(after.ethan,6) end
                if after.fence then after.fence = math.min(after.fence,3) end
            end
        end
    end

    -- PAVEL ZA SCIANA (S_RUN), TIER I SCENARIUSZ 1 (kolumny 1-2): lagodniejsza fala 1 (m1-m6).
    if normal and activeNormalFightScenarioFamily == "S_RUN"
        and (tonumber(activeMapBattleColumn) or 1) <= 2 then
        local plan = {
            {_random=2},
            {ethan=1,pavel=1},
            {ethan=2,pavel=2},
            {ethan=2,szczur=2,pavel=2},
            {pavel=3,byk=1,london=1},
            {pavel=3,szczur=2,byk=1,london=1},
            nil,nil,nil,
            {fence=2,pavel=4,ethan=1,london=1,_pavelCover=true}
        }
        local groups = waves[1] and waves[1].groups or {}
        for mi = 1,10 do
            local new = plan[mi]
            local g = new and groups[mi]
            if type(g) == "table" then
                for _,k in ipairs({"pala","szczur","ethan","london","pavel","byk","fence","_random","_pavelCover","_ethanAssault"}) do
                    g[k] = nil
                end
                for k,v in pairs(new) do g[k] = v end
            end
        end
        -- Final F4/m10: oslona 4 sciany + 8 Pavel -> 4 Ethan + 4 Pavel -> 4 Pavel
        -- (bylo 10 Pavel -> 10 Pavel -> oslona 5 scian + 10 Pavel).
        local g4 = waves[4] and waves[4].groups and waves[4].groups[10]
        if type(g4) == "table" then
            for _,k in ipairs({"pala","szczur","ethan","london","pavel","byk","fence","_random","_pavelCover","_ethanAssault"}) do
                g4[k] = nil
            end
            g4.fence,g4.pavel,g4._pavelCover = 4,8,true
            g4._afterEnemyGroups = {{ethan=4,pavel=4},{pavel=4}}
        end
        -- Sciany w falach 2-4: maks. 2, wyjatki 3 sciany: F3/m10, F4/m9, F4/m10.
        local wallCap3 = {["3:10"]=true,["4:9"]=true,["4:10"]=true}
        for wi = 2,4 do
            for mi,g in ipairs(waves[wi] and waves[wi].groups or {}) do
                if type(g) == "table" and g.fence then
                    g.fence = math.min(g.fence,wallCap3[wi..":"..mi] and 3 or 2)
                end
            end
        end
        -- Odjecia w skladach (F3 m8-m10, F4 m7-m8).
        local cuts = {
            {3,8,{szczur=1}},
            {3,9,{szczur=1,london=1}},
            {3,10,{szczur=1,london=1,pavel=1}},
            {4,7,{szczur=3}},
            {4,8,{szczur=1,london=1}}
        }
        for _,c in ipairs(cuts) do
            local g = waves[c[1]] and waves[c[1]].groups and waves[c[1]].groups[c[2]]
            if type(g) == "table" then
                for k,n in pairs(c[3]) do
                    if g[k] then
                        g[k] = g[k]-n
                        if g[k] <= 0 then g[k] = nil end
                    end
                end
            end
        end
    end

    -- ARENY 3-4 (rozgrzewka z zapowiedzia): smietniki i pierwsze bombardowanie.
    -- Arena 3: F4/m9 = 1 smietnik. Arena 4: F3/m9 = 1, F4/m8 = 2, F4/m10 = bombardowanie S.
    if normal then
        local col = tonumber(activeMapBattleColumn) or 1
        local function addBins(wi,mi,count)
            local g = waves[wi] and waves[wi].groups and waves[wi].groups[mi]
            if type(g) == "table" then g._burningBins = (tonumber(g._burningBins) or 0)+count end
        end
        if col == 3 then
            addBins(4,9,1)
        elseif col == 4 then
            addBins(3,9,1)
            addBins(4,8,2)
            local g = waves[4] and waves[4].groups and waves[4].groups[10]
            if type(g) == "table" and not g._midBombardment then
                g._midBombardment = {packageStyle=true,label="A4 F4/m10",forceSize=1,forceScale=1}
            end
        end
    end

    -- ETHAN (BREAK_T), KOLUMNA 12 (finalowa zwykla arena), FALA 4.
    -- Dodatki NA WIERZCH istniejacego skladu (sciany: nosiciel na przemian S/E).
    -- Smietnik wyjezdza RAZEM z wrogami, gdy juz wbiegaja (losowe opoznienie
    -- od startu minifali), a nie jako osobna fala.
    -- Final m10: 1) bez zmian, 2) 10 Ethan + 3 smietniki,
    -- 3) szturm 8 scian + 12 Ethan + 4 Szczur, 4) ostateczny szturm 30 Ethan + 2 smietniki.
    if normal and activeNormalFightScenarioFamily == "BREAK_T"
        and (tonumber(activeMapBattleColumn) or 1) == 12 then
        local function setBins(g,count)
            g._burningBins = count
            g._burningBinsRandom = true
            g._burningBinsMinDelay = 0.60
            g._burningBinsMaxDelay = 1.20
            g._burningBinsLead = nil
            g._burningBinsBetween = nil
        end
        -- {minifala, dodatki, smietniki w minifali po zmianie}
        local plan = {
            {1, {fence=1}},
            {4, {fence=1,szczur=1}},
            {5, {fence=1,london=1,ethan=1}, 1},
            {6, {fence=1,szczur=3}, 1},
            {7, {fence=1,szczur=1,london=3}, 2},
            {8, {fence=2,szczur=2,london=2}, 2},
            {9, {fence=2,szczur=2,london=2}, 1},
            {10, {}, 1}
        }
        local groups = waves[4] and waves[4].groups or {}
        for _,row in ipairs(plan) do
            local g = groups[row[1]]
            if type(g) == "table" then
                for k,n in pairs(row[2]) do g[k] = (tonumber(g[k]) or 0)+n end
                -- Sciana prowadzi: Ethan/reszta wchodza za nia.
                if (tonumber(g.fence) or 0) > 0 then g._ethanAssault = true end
                if row[3] then setBins(g,row[3]) end
            end
        end
        local final = groups[10]
        if type(final) == "table" then
            local part2 = {ethan=10}
            setBins(part2,3)
            local part3 = {fence=8,ethan=12,szczur=4,_ethanAssault=true}
            local part4 = {ethan=30}
            setBins(part4,2)
            final._afterEnemyGroups = {part2,part3,part4}
        end
    end

    -- PAVEL ZA SCIANA (S_RUN), KOLUMNA 12 (finalowa zwykla arena), FALA 4.
    -- Dodatki NA WIERZCH istniejacego skladu: sciany (osloniete Pavele, nosiciel
    -- na przemian S/E) i smietniki wyjezdzajace razem z wrogami.
    -- Final m10 (podmieniony w calosci): 1) 10 scian + 20 Pavel,
    -- 2) 10 Ethan + 10 Pavel, 3) 8 scian + 10 Pavel + 2 smietniki.
    if normal and activeNormalFightScenarioFamily == "S_RUN"
        and (tonumber(activeMapBattleColumn) or 1) == 12 then
        local function setBins(g,count)
            g._burningBins = count
            g._burningBinsRandom = true
            g._burningBinsMinDelay = 0.60
            g._burningBinsMaxDelay = 1.20
            g._burningBinsLead = nil
            g._burningBinsBetween = nil
        end
        local plan = {
            {5, 1},
            {6, 1, 1},
            {7, 2, 1},
            {8, 3, 1},
            {9, 3, 2}
        }
        local groups = waves[4] and waves[4].groups or {}
        for _,row in ipairs(plan) do
            local g = groups[row[1]]
            if type(g) == "table" then
                g.fence = (tonumber(g.fence) or 0)+row[2]
                g._pavelCover = true
                if row[3] then setBins(g,row[3]) end
            end
        end
        local final = groups[10]
        if type(final) == "table" then
            for _,k in ipairs({"pala","szczur","ethan","london","pavel","byk","fence","_random","_ethanAssault"}) do
                final[k] = nil
            end
            final.fence,final.pavel,final._pavelCover = 10,20,true
            local part3 = {fence=8,pavel=10,_pavelCover=true}
            setBins(part3,2)
            final._afterEnemyGroups = {{ethan=10,pavel=10},part3}
        end
    end

    -- BYKI (BULL_COVER), KOLUMNA 12 (finalowa zwykla arena), FALA 4.
    -- m1: 8 zwyklych Bykow (bez automatycznego podbijania liczebnosci),
    -- m8 +1 smietnik, m9 +2 smietniki.
    -- Final m10 (podmieniony w calosci):
    --   1) 10 Bykow + 5 plotow,
    --   2) 3 smietniki (2.5 s samych smietnikow),
    --   3) 10 Ethan + 5 plotow + 12 Bykow,
    --   4) 20 Bykow + 2 smietniki, po chwili (2 s) kolejne 10 Bykow.
    if normal and activeNormalFightScenarioFamily == "BULL_COVER"
        and (tonumber(activeMapBattleColumn) or 1) == 12 then
        local function setBins(g,count)
            g._burningBins = count
            g._burningBinsRandom = true
            g._burningBinsMinDelay = 0.60
            g._burningBinsMaxDelay = 1.20
            g._burningBinsLead = nil
            g._burningBinsBetween = nil
        end
        local function clearCounts(g)
            for _,k in ipairs(WAVE_COUNT_KEYS) do g[k] = nil end
            g._burningBins = nil
            g._afterEnemyGroups = nil
        end
        local groups = waves[4] and waves[4].groups or {}
        local m1 = groups[1]
        if type(m1) == "table" then
            clearCounts(m1)
            m1.byk = 8
            m1._noLateGrowth = true
        end
        if type(groups[8]) == "table" then setBins(groups[8],(tonumber(groups[8]._burningBins) or 0)+1) end
        if type(groups[9]) == "table" then setBins(groups[9],(tonumber(groups[9]._burningBins) or 0)+2) end
        local final = groups[10]
        if type(final) == "table" then
            clearCounts(final)
            final.bullByk,final.bullFence = 10,5
            local binsOnly = {_clearDelay=2.5}
            setBins(binsOnly,3)
            local assault = {bullEthan=10,bullFence=5,bullByk=12}
            local stampede = {bullByk=20,_clearRatio=0,_clearDelay=2.0}
            setBins(stampede,2)
            final._afterEnemyGroups = {binsOnly,assault,stampede,{bullByk=10}}
        end
    end

    -- ZOMO, TIER 3 (kolumny 9-12), FALA 4: m1-m6 +2 tarcze ZOMO,
    -- m7-m10 po 1 smietniku (wyjezdza razem z wrogami, losowe opoznienie).
    if activeArenaKind == "ZOMO" and (tonumber(activeMapBattleTier) or 1) >= 3 then
        local groups = waves[4] and waves[4].groups or {}
        for mi = 1,6 do
            local g = groups[mi]
            if type(g) == "table" then
                g.zomo_tarcza = (tonumber(g.zomo_tarcza) or 0)+2
            end
        end
        for mi = 7,10 do
            local g = groups[mi]
            if type(g) == "table" then
                g._burningBins = (tonumber(g._burningBins) or 0)+1
                g._burningBinsRandom = true
                g._burningBinsMinDelay = 0.60
                g._burningBinsMaxDelay = 1.20
            end
        end
    end

    -- TIER 3: dodatkowe bombardowanie pakietowe w srodku F4 / m10.
    if normal and (tonumber(activeMapBattleTier) or 1) >= 3 then
        local g = waves[4] and waves[4].groups and waves[4].groups[10]
        if type(g) == "table" then g._midBombardment = {packageStyle=true,label="F4/m10 srodek"} end
    end

    if normal and (activeMapBattleColumn or 1) >= (cfg.firstColumn or 5) then
        for _,wi in ipairs({3,4}) do
            local groups = waves[wi] and waves[wi].groups
            local ref = groups and groups[4]
            if type(ref) == "table" then
                local minimum = math.ceil(countWaveGroup(ref)*(cfg.lateWaveMinRatio or 0.75))
                for mi = 1,3 do
                    local g = groups[mi]
                    if type(g) == "table" and not g._noLateGrowth then
                        local n = countWaveGroup(g)
                        local target = math.min(minimum,n*(cfg.lateWaveMaxGrowth or 2))
                        if target > n then growWaveGroup(g,target-n) end
                    end
                end
            end
        end
    end
    return waves
end

-- =========================================================
-- SYSTEM PAKIETOW (kolumny 5-12). Ustawienia: PACKAGE_SETTINGS na gorze.
-- Jeden pakiet naraz, 2 s ostrzezenia, 10 s przerwy po zakonczeniu.
-- Priorytet: Franco > Odepchniecie > Plot+Byki > Ethan > Bombardowanie.
-- =========================================================
PackageDirector = {}

function PackageDirector:isPackageArena()
    return PACKAGE_SYSTEM_ENABLED == true
        and (activeMapBattleColumn or 1) >= (PACKAGE_SETTINGS.firstColumn or 5)
        and gameState == "battle"
        and activeArenaKind ~= "ZOMO"
        and activeNormalFightScenarioFamily ~= "ZOMO_TEST"
        and activeMapBattleNodeType ~= "boss"
        and activeMapBattleNodeType ~= "zomo"
        and activeMapBattleNodeType ~= "zomo_intercept"
        and not developerBossTestActive
        and not boloBossRef
end

function PackageDirector:canSpawn()
    local wave = LEVEL_1_WAVES and LEVEL_1_WAVES[levelWaveIndex or 1]
    -- WOLNA ARENA: zadnych pakietow (wzmacnianie fal zostaje).
    if FreeFight and FreeFight.active then return false end
    return self:isPackageArena()
        and not (wave and wave.bossEncounter)
        and not levelComplete and not gateAssaultStarted and not stadiumRushStarted
        and not pendingStageClearData and not stageClearScreen and not defeatScreen
        and gate and not gate.destroyed
end

function PackageDirector:alive(u)
    return u and not u.removed and u.isAlive and u:isAlive()
end

local function packageLerp(points,r)
    if r <= points[1][1] then return points[1] end
    for i = 2,#points do
        local a,b = points[i-1],points[i]
        if r <= b[1] then
            local t = (r-a[1])/(b[1]-a[1])
            local out = {r}
            for k = 2,#a do out[k] = a[k]+(b[k]-a[k])*t end
            return out
        end
    end
    return points[#points]
end

function PackageDirector:computeR()
    local cfg = PACKAGE_SETTINGS
    local classes = {}
    for _,id in ipairs(selectedBattleHeroDeck or {}) do
        local c = getHeroDevelopmentClass and getHeroDevelopmentClass(id)
        if c then classes[c] = true end
    end

    local tier = math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
    local cards = BlueCardTestData and BlueCardTestData.cards or {}
    local available = 0
    for t = 1,tier do
        local n = 0
        for _,id in ipairs((BlueCardTestData and BlueCardTestData["tier"..t.."Ids"]) or {}) do
            local def = cards[id]
            if def and classes[string.lower(def.buildClass or "")] then n = n+1 end
        end
        -- Mianownik = wszystkie BUILD tierow 1..biezacy (pelny biezacy tier).
        -- Start tieru 2 z pelnym tierem 1 to ok. 40% -> S, a nie L.
        available = available+n
    end

    local played = 0
    local runState = saveManager and saveManager.getAchievementRunState
        and saveManager:getAchievementRunState() or nil
    if FreeFight and FreeFight.active then
        -- WOLNA ARENA: BUILD zagrane w tej walce (bez runu).
        local b = achievementManager and achievementManager.battleState
        runState = {buildCardsPlayed = b and b.pendingBuildCards or {}}
    end
    for id,flag in pairs(runState and runState.buildCardsPlayed or {}) do
        local def = cards[id]
        if flag == true and def and def.cardFamily == "BUILD" then played = played+1 end
    end

    -- ALL DAMAGE X2: tylko kopie zagrane na biezacej arenie.
    local copies = arenaCardUpgrades and tonumber(arenaCardUpgrades.damageX2Played) or 0

    local r = (available > 0 and played/available or 0)+copies*(cfg.x2Bonus or 0)
    return r,played,available,copies
end

-- Srednie mnozniki klas obecnych w druzynie (BUILD x karty tej areny).
function PackageDirector:computeTeamPower()
    local classes = {}
    for _,id in ipairs(selectedBattleHeroDeck or {}) do
        local c = getHeroDevelopmentClass and getHeroDevelopmentClass(id)
        if c then classes[c] = true end
    end
    local dpsSum,dpsN,hpSum,hpN = 0,0,0,0
    for c in pairs(classes) do
        local up = getPermanentClassUpgrade and getPermanentClassUpgrade(c) or {}
        local hpM = tonumber(up.hpMultiplier) or 1
        hpSum,hpN = hpSum+hpM,hpN+1
        if c ~= "support" then
            local dmg = tonumber(up.damageMultiplier) or 1
            local spd = tonumber(up.attackSpeedMultiplier) or 1
            dpsSum,dpsN = dpsSum+dmg*spd,dpsN+1
        end
    end
    local dps = dpsN > 0 and dpsSum/dpsN or 1
    dps = dps*(allDamagePermanentMultiplier or 1)
    local hp = hpN > 0 and hpSum/hpN or 1
    return dps,hp
end

function PackageDirector:reset()
    local cfg = PACKAGE_SETTINGS
    self.arena = enemies
    self.active,self.pending = nil,nil
    self.gapLeft = 0
    self.used,self.total = {},0
    self.bonusLeft,self.bonusGranted = 0,false
    self.timers = {}
    for _,name in ipairs(cfg.priority) do self.timers[name] = {value=0,dip=0} end
    self.rangers = {}
    self.r,self.size,self.hpBoost,self.dmgBoost,self.damageScale = 0,1,0,0,1
    self.fullWaveHp,self.fullWaveDmg = 1,1
    self.lastRampWave = nil
    self.lastLoggedR = nil
    self.rLogged = false
    self.lastBombardAt,self.waveBombardActive = nil,false
    self.waveBombards = {}
    self.clock = 0
end

-- R liczone na zywo (BUILD zagrane w trakcie areny i X2 tez sie licza).
function PackageDirector:ensureR()
    local cfg = PACKAGE_SETTINGS
    if self.arena ~= enemies then self:reset() end
    if not self:isPackageArena() then return end
    do
        local r,played,available,copies = self:computeR()
        local changed = self.lastLoggedR == nil or math.abs(r-self.lastLoggedR) > 0.0001
        self.lastLoggedR = r
        self.r = r
        self.size = r >= cfg.sizeLarge and 3 or (r >= cfg.sizeMedium and 2 or 1)
        self.hpBoost,self.dmgBoost = (cfg.packageHpMult or 1)-1,(cfg.packageDmgMult or 1)-1
        -- Sila druzyny: raz na arene (pierwsze wywolanie w tej arenie).
        if self.powerArena ~= enemies then
            self.powerArena = enemies
            self.teamDps,self.teamHp = self:computeTeamPower()
        end
        local dps,hp = self.teamDps or 1,self.teamHp or 1
        local waveHp = math.max(1,dps^(cfg.powerHpExp or 0.75))
        local waveDmg = math.max(1,hp^(cfg.powerDmgExp or 0.5))
        self.fullWaveHp,self.fullWaveDmg = waveHp,waveDmg
        self.damageScale = packageLerp(cfg.damageScale,r)[2]
        local key = string.format("%.3f|%.3f|%.3f",r,waveHp,waveDmg)
        if changed or key ~= self.lastPowerKey then packageLog(string.format("PKG R=%.0f%% (BUILD %d/%d, X2 %d) size=%s | sila druzyny DPS x%.2f HP x%.2f -> fale (pelne, fala 4) HP x%.2f DMG x%.2f | pakiet dodatkowo HP x%.2f DMG x%.2f | bomb x%.2f",
            r*100,played,available,copies,({"S","M","L"})[self.size],dps,hp,waveHp,waveDmg,
            cfg.packageHpMult or 1,cfg.packageDmgMult or 1,self.damageScale)) end
        self.lastPowerKey = key
    end
end

-- Mnoznik obrazen bombardowania / wrogich smietnikow (1.0 poza kolumnami 5-12).
function PackageDirector:getDamageScale()
    if not self:isPackageArena() then return 1 end
    self:ensureR()
    return self.damageScale or 1
end

function PackageDirector:finish()
    if self.timers and self:isPackageArena() then
        local parts = {}
        for _,name in ipairs(PACKAGE_SETTINGS.priority) do
            parts[#parts+1] = name.." "..tostring(self.used[name] or 0)
        end
        packageLog(string.format("PKG KONIEC t=%.0fs pakiety %d (+%d final): %s",
            self.clock or 0,self.total or 0,
            self.bonusGranted and ((PACKAGE_SETTINGS.finaleBonusSlots or 2)-(self.bonusLeft or 0)) or 0,
            table.concat(parts,", ")))
    end
    self.active,self.pending = nil,nil
end

function PackageDirector:tick(name,condition,dt)
    local t = self.timers[name]
    -- W trakcie pakietu, ostrzezenia i przerwy po nim liczniki stoja.
    -- Bombardowanie stoi tylko w czasie WLASNEGO pakietu / ostrzezenia / przerwy.
    if self.frozen then
        if name ~= "bombard" then return end
        local own = (self.active and self.active.kind == "bombard")
            or (self.pending and self.pending.kind == "bombard")
            or ((self.gapLeft or 0) > 0 and self.lastKind == "bombard")
        if own then return end
    end
    if condition then
        t.value = t.value+dt
        t.dip = 0
    elseif PACKAGE_SETTINGS.strictTimers and PACKAGE_SETTINGS.strictTimers[name] then
        t.value,t.dip = 0,0
    else
        t.dip = t.dip+dt
        if t.dip > (PACKAGE_SETTINGS.tolerance or 3) then t.value = 0 end
    end
end

function PackageDirector:measure(dt)
    local cfg = PACKAGE_SETTINGS
    self.frozen = self.active ~= nil or self.pending ~= nil or (self.gapLeft or 0) > 0
    local front,backline,francos = 0,0,0
    local current = {}
    local deaths = 0
    for _,h in ipairs(heroes or {}) do
        if self:alive(h) and h.unitType ~= "izzy" then
            if (h.x or 0) >= GAME_W*2/3 then front = front+1 end
            local c = getHeroDevelopmentClass and getHeroDevelopmentClass(h)
            if c == "ranged" or c == "support" then
                backline = backline+1
                current[h] = true
            end
            if h.unitType == "franco" or h.summonType == "franco" then francos = francos+1 end
        end
    end
    for h in pairs(self.rangers) do
        if not current[h] and not self:alive(h) then deaths = deaths+1 end
    end
    self.rangers = current

    -- Czy jakikolwiek wrog stoi na naszej polowie (zaplecze zagrozone).
    local enemyOnOurHalf = false
    for _,e in ipairs(enemies or {}) do
        if self:alive(e) and (e.x or GAME_W) < GAME_W*0.5 then enemyOnOurHalf = true;break end
    end

    -- BOMBARDOWANIE ZAPLECZA.
    self.holds = self.holds or {}
    local backlineSafe = backline >= cfg.bombardBackline and not enemyOnOurHalf
    self:tick("bombard",backlineSafe,dt)
    if deaths > 0 then
        local t = self.timers.bombard
        t.value = math.max(0,t.value-(cfg.bombardDeathPenalty or 10)*deaths)
    end
    self.holds.bombard = backlineSafe

    -- ETHAN: zaden przeciwnik nie dochodzi do polowy planszy.
    local anyEnemy,crossed = false,false
    for _,e in ipairs(enemies or {}) do
        if not e._packageUnit and self:alive(e) then
            anyEnemy = true
            if (e.x or GAME_W) < GAME_W*0.5 then crossed = true;break end
        end
    end
    if anyEnemy then self:tick("rush",not crossed,dt) end
    self.holds.rush = not crossed

    -- PLOT + BYKI / ODEPCHNIECIE: HERO w trzeciej tercji przeciwnika.
    self:tick("fence",front >= cfg.fenceHeroes,dt)
    self.holds.fence = front >= cfg.fenceHeroes
    self:tick("pushback",front >= cfg.pushbackHeroes and (self.used.fence or 0) > 0,dt)
    self.holds.pushback = front >= cfg.pushbackHeroes

    self.timers.franco.value = francos >= cfg.francoCount and 1 or 0

    local need = {bombard=cfg.bombardTime,rush=cfg.rushTime,fence=cfg.fenceTime,
        pushback=cfg.pushbackTime,franco=1}
    local grace = (self.clock or 0) < (cfg.startGrace or 0)
    for _,name in ipairs(cfg.priority) do
        if grace and name ~= "franco" then
            -- Okres ochronny: liczniki nie nabijaja czasu.
            self.timers[name].value,self.timers[name].dip = 0,0
        elseif self.timers[name].value >= need[name] and self:slotFor(name)
            and (name ~= "bombard" or self:bombardSpacingOk()) then
            return name
        end
    end
    return nil
end

-- Bombardowanie pakietu: nie w trakcie bombardowania z fal i min. odstep od ostatniego.
function PackageDirector:bombardSpacingOk()
    if self.waveBombardActive then return false end
    if not self.lastBombardAt then return true end
    return (self.clock or 0)-self.lastBombardAt >= (PACKAGE_SETTINGS.bombardSpacing or 30)
end

-- "normal" = zwykly slot (limit 5 + limit na typ), "bonus" = slot finalowy.
function PackageDirector:slotFor(name)
    local cfg = PACKAGE_SETTINGS
    if (self.used[name] or 0) < (cfg.maxPerType[name] or 2)
        and (self.total or 0) < (cfg.maxTotal or 5) then
        return "normal"
    end
    if (self.bonusLeft or 0) > 0 and name ~= "franco" then return "bonus" end
    return nil
end

function PackageDirector:updateFinaleBonus()
    if self.bonusGranted then return end
    local waves = type(LEVEL_1_WAVES) == "table" and #LEVEL_1_WAVES or 0
    if waves > 0 and levelWaveIndex == waves
        and (levelWaveStrictMiniIndex or 0) > (PACKAGE_SETTINGS.finaleBonusAfterMini or 7) then
        self.bonusGranted = true
        self.bonusLeft = PACKAGE_SETTINGS.finaleBonusSlots or 2
        packageLog("PKG t="..string.format("%.0f",self.clock or 0).."s FINAL +"..tostring(self.bonusLeft).." slots")
    end
end

-- Mnozy HP i pola obrazen jednostki (pola z ENEMY_TIER_DAMAGE + typowe).
function PackageDirector:scaleUnit(u,hpB,dmgB)
    if hpB > 0 and u.maxHP then
        u.maxHP = math.max(1,math.floor(u.maxHP*(1+hpB)+0.5))
        u.hp = u.maxHP
    end
    if dmgB > 0 then
        local def = ENEMY_TIER_DAMAGE[tostring(u.unitType or "")] or {}
        local fields = {}
        for field in pairs(def) do fields[#fields+1] = field end
        for _,field in ipairs({"damage","attackDamage","meleeDamage"}) do
            if not def[field] then fields[#fields+1] = field end
        end
        for _,field in ipairs(fields) do
            if type(u[field]) == "number" then
                u[field] = math.floor(u[field]*(1+dmgB)+0.5)
            end
        end
    end
end

-- Bonus fal dla biezacej fali: 1 + (pelny-1) x waveRamp[fala].
function PackageDirector:currentWaveBoost()
    local ramp = PACKAGE_SETTINGS.waveRamp or {}
    local waveNo = tonumber(levelWaveIndex) or 1
    if FreeFight and FreeFight.active then waveNo = waveNo-(FreeFight.roundStart or 1)+1 end
    local w = ramp[math.max(1,waveNo)] or 1
    local hpB = ((self.fullWaveHp or 1)-1)*w
    local dmgB = ((self.fullWaveDmg or 1)-1)*w
    if self.lastRampWave ~= levelWaveIndex then
        self.lastRampWave = levelWaveIndex
        packageLog(string.format("PKG fala %s: wrogowie HP x%.2f DMG x%.2f (%.0f%% pelnego)",
            tostring(levelWaveIndex),1+hpB,1+dmgB,w*100))
    end
    return hpB,dmgB
end

-- Zwykle fale: wywolywane z applyEnemyTierScaling (kolumny 5-12).
function PackageDirector:applyWaveBoost(u)
    if not u or u.isBoss == true or not self:isPackageArena() then return end
    self:ensureR()
    local hpB,dmgB = self:currentWaveBoost()
    self:scaleUnit(u,hpB,dmgB)
    u._waveRScaled = true
end

function PackageDirector:boost(u)
    if not u then return u end
    u._packageUnit = true
    u._directorUnit = true
    -- Tarcze ZOMO / Andrzej nie przechodza przez skalowanie tieru:
    -- dostaja tu takze bonus zwyklych fal.
    if not u._waveRScaled then
        local hpB,dmgB = self:currentWaveBoost()
        self:scaleUnit(u,hpB,dmgB)
        u._waveRScaled = true
    end
    self:scaleUnit(u,self.spawnHp or self.hpBoost or 0,self.spawnDmg or self.dmgBoost or 0)
    return u
end

function PackageDirector:laneY(slot,slots)
    return StageLayout.moveMinY+(StageLayout.moveMaxY-StageLayout.moveMinY)*(slot-0.5)/slots
end

function PackageDirector:spawn(kind)
    local cfg = PACKAGE_SETTINGS
    self:ensureR()
    local size = self.size or 1
    -- Pierwszy pakiet na arenie: zawsze S, bez bonusu HP/DMG i mnoznika obrazen.
    local firstMinimal = cfg.firstPackageMinimal and (self.total or 0) == 0
    -- Bonus pakietu zamrozony na czas spawnu (R moze sie przeliczyc
    -- przy kazdym spawnie jednostki przez applyWaveBoost).
    self.spawnHp,self.spawnDmg = self.hpBoost or 0,self.dmgBoost or 0
    local bombScale = self.damageScale or 1
    if firstMinimal then
        size = 1
        self.spawnHp,self.spawnDmg,bombScale = 0,0,1
    end
    local units = {}
    local function add(u)
        if u then units[#units+1] = self:boost(u) end
        return u
    end

    if kind == "bombard" then
        local s = cfg.bombard[size]
        self.active = {kind=kind,shots=s.shots,berthas=s.berthas,smallBins=s.smallBins,timer=0,left=60,
            scale=bombScale,size=size}
    elseif kind == "rush" then
        local s = cfg.rush[size]
        local count = s.ethan+s.szczur
        for i = 1,count do
            local u = add(i <= s.ethan and spawnTestEthan(i,"neutral") or spawnTestSzczur(i-s.ethan,"neutral"))
            if u then
                local slot = (i-1)%6+1
                u.y = self:laneY(slot,6)
                u.stageEntryY = u.y
                -- Marsz omija wejscie przez brame: bez tego pierwsza klatka wejscia
                -- ustawiala wszystkim Y bramy i biegli jedna linia.
                u.stageEntryComplete = true
                u._fanLaneY = u.y
                u._packageMarch = {kind="rush",left=5,y=u.y,
                    x=GAME_W*1.015+math.floor((i-1)/6)*GAME_W*0.035}
            end
        end
    elseif kind == "fence" then
        local s = cfg.fence[size]
        local carriers = s.fences*4
        for i = 1,carriers do
            local u = add((i%2 == 1) and spawnTestEthan(i,"neutral") or spawnTestSzczur(i,"neutral"))
            if u then
                u.y = self:laneY(i,carriers)
                u.stageEntryY = u.y
                u._packageLaneY = u.y
                if attachEnemyFence then attachEnemyFence(u,i,carriers) end
            end
        end
        for i = 1,s.byk do
            local u = add(spawnTestByk(i,"neutral"))
            if u then u.x = u.x+GAME_W*0.05 end
        end
        for i = 1,s.pavel do add(spawnFenceSupportPavel(i)) end
    elseif kind == "pushback" then
        local count = cfg.pushback[size]
        for i = 1,count do
            local u = add(spawnTestZomoTarcza(i,"neutral"))
            if u then
                local slots = math.ceil(count/2)
                local row = math.floor((i-1)/slots)
                u.y = self:laneY((i-1)%slots+1,slots)
                u.stageEntryY = u.y
                u._packageMarch = {kind="hold",left=25,y=u.y,
                    x=GAME_W*1.015+row*GAME_W*0.04,holdX=GAME_W*0.5+row*GAME_W*0.04}
            end
        end
    elseif kind == "franco" then
        local s = cfg.franco[size]
        for i = 1,s.pavel do
            local u = add(spawnTestPavel(i,"neutral"))
            if u then u._francoCounter = true end
        end
        for i = 1,s.andrzej do add(spawnTestPanAndrzej(i+2,"neutral")) end
    end

    if kind ~= "bombard" then
        self.active = {kind=kind,units=units,left=PACKAGE_SETTINGS.packageTimeout or 40}
    end
    self.lastKind = kind
    local slot = self:slotFor(kind) or "normal"
    self.used[kind] = (self.used[kind] or 0)+1
    if slot == "bonus" then
        self.bonusLeft = self.bonusLeft-1
    else
        self.total = self.total+1
    end
    -- Zeruje sie tylko licznik pakietu, ktory wszedl. Pozostale stoja
    -- w trakcie pakietu i przerwy, ale nie traca postepu.
    if self.timers[kind] then self.timers[kind].value,self.timers[kind].dip = 0,0 end
    packageLog("PKG START "..kind.." size "..({"S","M","L"})[size]..(firstMinimal and " (first)" or "")
        .." t="..string.format("%.0f",self.clock or 0).."s wave "..tostring(levelWaveIndex))
end

-- Bombardowanie z fal: ten sam sklad i obrazenia co pakiet (rozmiar wg R).
-- Nie liczy sie do limitow pakietow i nie blokuje ich kolejki.
function PackageDirector:makeWaveBombard(label,forceSize,forceScale)
    self:ensureR()
    local cfg = PACKAGE_SETTINGS
    local baseSize,scale = self.size or 1,self.damageScale or 1
    local packageArena = self:isPackageArena()
    if not packageArena then
        -- Plansza Bolo: rozmiar i mnoznik obrazen wg R liczone tutaj.
        local r = self:computeR()
        baseSize = r >= cfg.sizeLarge and 3 or (r >= cfg.sizeMedium and 2 or 1)
        scale = packageLerp(cfg.damageScale,r)[2]
    end
    local size = math.max(1,baseSize-(cfg.waveBombardSizeDown or 0))
    if forceSize then size = math.max(1,math.min(3,forceSize)) end
    if forceScale then scale = forceScale end
    local s = cfg.bombard[size]
    -- Odstep od poprzedniego bombardowania (tylko w systemie pakietow).
    local wait = 0
    if not packageArena then
        wait = 0
    elseif self.active and self.active.kind == "bombard" then
        wait = 15
    elseif self.lastBombardAt then
        wait = math.max(0,math.min(15,(cfg.bombardSpacing or 30)-((self.clock or 0)-self.lastBombardAt)))
    end
    self.waveBombardActive = true
    packageLog("PKG t="..string.format("%.0f",self.clock or 0).."s FALA bombardowanie "
        ..tostring(label or "").." size "..({"S","M","L"})[size]
        ..(wait > 0 and string.format(" (czeka %.0fs na odstep)",wait) or ""))
    return {kind="bombard",shots=s.shots,berthas=s.berthas,smallBins=s.smallBins,
        timer=wait,left=60,scale=scale,wave=true,size=size}
end

-- PLANSZA BOLO: posilki i szturmy dostaja skalowanie sily druzyny,
-- narastajace z faza Bolo (1: 50%, 2: 75%, 3: 100%). Sam Bolo bez zmian.
function PackageDirector:updateBoloBoost()
    local boss = boloBossRef
    if not BOLO_POWER_SCALING or gameState ~= "battle" or not boss or boloBossDefeated then return end
    if self.boloPowerArena ~= enemies then
        self.boloPowerArena = enemies
        local dps,hp = self:computeTeamPower()
        local cfg = PACKAGE_SETTINGS
        self.boloFullHp = math.max(1,dps^(cfg.powerHpExp or 0.75))
        self.boloFullDmg = math.max(1,hp^(cfg.powerDmgExp or 0.5))
        packageLog(string.format("PKG BOLO: sila druzyny DPS x%.2f HP x%.2f -> posilki (faza 3) HP x%.2f DMG x%.2f",
            dps,hp,self.boloFullHp,self.boloFullDmg))
    end
    local ramp = BOLO_PHASE_RAMP[boss.bossPhase or 1] or 1
    local hpB = (self.boloFullHp-1)*ramp
    local dmgB = (self.boloFullDmg-1)*ramp
    for _,u in ipairs(enemies or {}) do
        if not u._waveRScaled and u ~= boss and not u.isBoss and self:alive(u) then
            -- Fale posilkow 1-2: oryginalne statystyki (tylko tier).
            local id = tonumber(u._boloReinforcementId)
            local unscaled = BOLO_UNSCALED_WAVES or 0
            if id and id <= unscaled then
                u._waveRScaled = true
            elseif id and id <= unscaled+(BOLO_SOFT_WAVES or 0) and ramp > (BOLO_SOFT_RAMP or 0) then
                -- Fale 3-6: 25% (chyba ze faza HP Bolo daje juz mniej - nigdy).
                local soft = BOLO_SOFT_RAMP or 0.25
                self:scaleUnit(u,(self.boloFullHp-1)*soft,(self.boloFullDmg-1)*soft)
                u._waveRScaled = true
            else
                self:scaleUnit(u,hpB,dmgB)
                u._waveRScaled = true
            end
        end
    end
end

-- Rownolegle bombardowania z fal (nie blokuja harmonogramu fal).
function PackageDirector:updateWaveBombards(dt)
    local list = self.waveBombards
    if list and #list > 0 and (gateAssaultStarted or stadiumRushStarted or pendingStageClearData
        or stageClearScreen or levelComplete or (gate and gate.destroyed)) then
        self.waveBombards = {}
        self.waveBombardActive = false
        return
    end
    if not list or #list == 0 or dt <= 0 then return end
    if (tacticalGlobalStunTimer or 0) > 0 then return end
    for i = #list,1,-1 do
        local a = list[i]
        self:updateBombard(a,dt)
        if (a.left or 0) <= 0 then
            table.remove(list,i)
            self.lastBombardAt = self.clock or 0
        end
    end
    self.waveBombardActive = #list > 0
end

-- Cele bombardowania: rangerzy, bez nich support, bez nich dowolny hero (bez Izzy).
function PackageDirector:bombardTargets()
    local function collect(cls)
        local t = {}
        for _,h in ipairs(heroes or {}) do
            if self:alive(h) and h.unitType ~= "izzy"
                and (cls == nil or (getHeroDevelopmentClass and getHeroDevelopmentClass(h) == cls)) then
                t[#t+1] = h
            end
        end
        return t
    end
    local t = collect("ranged")
    if #t == 0 then t = collect("support") end
    if #t == 0 then t = collect(nil) end
    return t
end

-- Plan "odstrzal + nekanie" ukladany w chwili pierwszego strzalu.
function PackageDirector:buildBombardPlan(a)
    local cfg = PACKAGE_SETTINGS
    local plan = cfg.bombardPlan
    local size = math.max(1,math.min(3,a.size or 1))
    local tier = math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
    local scale = a.scale or 1
    local avgShot = math.max(1,(cfg.brick[tier]+cfg.bottle[tier])*0.5*scale)
    local targets = self:bombardTargets()
    local n = #targets
    local k = n*(plan.focusShare[size] or 0)
    k = (plan.focusRound[size] == "round") and math.floor(k+0.5) or math.floor(k)
    k = math.max(0,math.min(n,k))
    table.sort(targets,function(x,y) return (x.hp or 0) < (y.hp or 0) end)
    local items = {}
    local focusShots = 0
    a.focus = {}
    for i = 1,k do
        local t = targets[i]
        a.focus[t] = true
        local need = math.max(1,math.ceil((t.hp or t.maxHP or 100)/avgShot))
        for _ = 1,need do items[#items+1] = {kind="shot",focus=t} end
        focusShots = focusShots+need
    end
    local harass = math.ceil(math.max(0,n-k)*(plan.harassHits[size] or 1))
    local shots = math.max(plan.minShots[size] or 0,focusShots+harass)
    for _ = 1,shots-focusShots do items[#items+1] = {kind="shot"} end
    -- Przeplot: odstrzal i nekanie na zmiane (zamiast serii w jednego).
    local mixed,fi,hi = {},{},{}
    for _,it in ipairs(items) do if it.focus then fi[#fi+1] = it else hi[#hi+1] = it end end
    local total = #fi+#hi
    local fUsed,hUsed = 0,0
    for i = 1,total do
        local wantF = #fi > 0 and (fUsed/#fi <= hUsed/math.max(1,#hi) or hUsed >= #hi)
        if wantF and fUsed < #fi then fUsed = fUsed+1;mixed[#mixed+1] = fi[fUsed]
        else hUsed = hUsed+1;mixed[#mixed+1] = hi[hUsed] end
    end
    -- Male smietniki w drugiej polowie, Berthy na koncu (dobicie celu odstrzalu).
    local sb = plan.smallBins[size] or 0
    for j = 1,sb do
        local pos = math.floor(#mixed*(0.5+0.4*j/(sb+1)))+1
        table.insert(mixed,math.min(#mixed+1,pos),{kind="smallBin"})
    end
    local focusList = {}
    for i = 1,k do focusList[#focusList+1] = targets[i] end
    local bc = plan.berthas[size] or 0
    for j = 1,bc do
        local it = {kind="bertha",focus=focusList[((j-1)%math.max(1,#focusList))+1]}
        if bc > 1 and j < bc then
            table.insert(mixed,math.floor(#mixed*0.5)+1,it)
        else
            mixed[#mixed+1] = it
        end
    end
    a.plan = mixed
    a.planIndex = 0
    a.hits = {}
    a.step = (plan.duration[size] or 6)/math.max(1,#mixed)
    a.timer = 0
    packageLog(string.format("PKG BOMBARD plan %s: rangerow %d, odstrzal %d (%d strzalow), nekanie %d strzalow, razem %d pociskow w %ds",
        ({"S","M","L"})[size],n,k,focusShots,shots-focusShots,#mixed,plan.duration[size] or 6))
end

function PackageDirector:updateBombard(a,dt)
    local cfg = PACKAGE_SETTINGS
    if a.size and cfg.bombardPlan then
        a.timer = a.timer-dt
        if a.timer > 0 then return end
        if not a.plan then self:buildBombardPlan(a) end
        a.planIndex = a.planIndex+1
        local it = a.plan[a.planIndex]
        if not it then a.left = 0;return end
        local tier = math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
        local scale = a.scale or 1
        local function dmg(v) return math.max(1,math.floor(v*scale+0.5)) end
        -- Cel: odstrzal (gdy zywy), inaczej nekanie - najmniej trafiony, bez celow odstrzalu.
        local target = (it.focus and self:alive(it.focus)) and it.focus or nil
        if not target then
            local list = self:bombardTargets()
            local best,bestHits
            for _,h in ipairs(list) do
                if not (a.focus and a.focus[h]) or #list <= 1 then
                    local hh = a.hits[h] or 0
                    if not best or hh < bestHits then best,bestHits = h,hh end
                end
            end
            target = best or list[1]
        end
        if target then
            a.hits[target] = (a.hits[target] or 0)+1
            if it.kind == "shot" then
                local y = GAME_H*(0.64+math.random()*0.18)
                local owner = makeEnemyBarrageOwner(y)
                owner._directorUnit = true
                a.shotCount = (a.shotCount or 0)+1
                if a.shotCount%2 == 0 and Brick then
                    table.insert(bricks,Brick(owner.x,y,target,owner,dmg(cfg.brick[tier])))
                elseif Bottle then
                    table.insert(bottles,Bottle(owner,target,dmg(cfg.bottle[tier]),{}))
                end
            elseif it.kind == "bertha" and BigBertha then
                local owner = makeEnemyBarrageOwner(GAME_H*(0.68+math.random()*0.16))
                owner._directorUnit = true
                local bertha = BigBertha(owner,target.x,(target.y or GAME_H*0.28)+GAME_H*0.02,{},
                    dmg(cfg.berthaCenter[tier]))
                bertha.areaDamage = dmg(cfg.berthaArea[tier])
                bertha.damageHeroes = true
                bertha.reflectedHeroes = heroes
                bertha.enemyPreWaveProjectile = true
                bertha.rotationSpeed = 520
                table.insert(bigBerthas,bertha)
            elseif it.kind == "smallBin" and SmallBinProjectile then
                local bin = SmallBinProjectile(target,heroes)
                if bin.owner then bin.owner._directorUnit = true end
                bin.primaryDamage = dmg(cfg.smallBinPrimary[tier])
                bin.splashDamage = dmg(cfg.smallBinSplash[tier])
                table.insert(flyingBins,bin)
            end
        end
        a.timer = a.step or 0.33
        if a.planIndex >= #a.plan then a.left = 0 end
        return
    end
    a.timer = a.timer-dt
    if a.timer > 0 then return end
    local tier = math.max(1,math.min(3,tonumber(activeMapBattleTier) or 1))
    local scale = a.scale or 1
    local function dmg(v) return math.max(1,math.floor(v*scale+0.5)) end

    local targets = {}
    for _,h in ipairs(heroes or {}) do
        if self:alive(h) and getHeroDevelopmentClass and getHeroDevelopmentClass(h) == "ranged" then
            targets[#targets+1] = h
        end
    end
    if #targets == 0 then
        for _,h in ipairs(heroes or {}) do
            if self:alive(h) and getHeroDevelopmentClass and getHeroDevelopmentClass(h) == "support" then
                targets[#targets+1] = h
            end
        end
    end
    if #targets == 0 then
        for _,h in ipairs(heroes or {}) do
            if self:alive(h) and h.unitType ~= "izzy" then targets[#targets+1] = h end
        end
    end
    local target = #targets > 0 and targets[math.random(#targets)] or nil

    if a.shots > 0 then
        if target then
            local y = GAME_H*(0.64+math.random()*0.18)
            local owner = makeEnemyBarrageOwner(y)
            owner._directorUnit = true
            if a.shots%2 == 0 and Brick then
                table.insert(bricks,Brick(owner.x,y,target,owner,dmg(cfg.brick[tier])))
            elseif Bottle then
                table.insert(bottles,Bottle(owner,target,dmg(cfg.bottle[tier]),{}))
            end
        end
        a.shots = a.shots-1
        a.timer = a.shots > 0 and 1/3 or 0.55
    elseif a.berthas > 0 then
        if target and BigBertha then
            local owner = makeEnemyBarrageOwner(GAME_H*(0.68+math.random()*0.16))
            owner._directorUnit = true
            local bertha = BigBertha(owner,target.x,(target.y or GAME_H*0.28)+GAME_H*0.02,{},
                dmg(cfg.berthaCenter[tier]))
            bertha.areaDamage = dmg(cfg.berthaArea[tier])
            bertha.damageHeroes = true
            bertha.reflectedHeroes = heroes
            bertha.enemyPreWaveProjectile = true
            bertha.rotationSpeed = 520
            table.insert(bigBerthas,bertha)
        end
        a.berthas = a.berthas-1
        a.timer = a.berthas > 0 and 0.78 or 0.75
    elseif a.smallBins > 0 then
        if target and SmallBinProjectile then
            local bin = SmallBinProjectile(target,heroes)
            if bin.owner then bin.owner._directorUnit = true end
            bin.primaryDamage = dmg(cfg.smallBinPrimary[tier])
            bin.splashDamage = dmg(cfg.smallBinSplash[tier])
            table.insert(flyingBins,bin)
        end
        a.smallBins = a.smallBins-1
        a.timer = a.smallBins > 0 and 0.82 or 1.45
    else
        a.left = 0
    end
end

function PackageDirector:updateActive(dt)
    local a = self.active
    if not a then return end
    a.left = a.left-dt
    if a.kind == "bombard" then self:updateBombard(a,dt) end
    local alive = a.kind == "bombard"
    for _,u in ipairs(a.units or {}) do
        if self:alive(u) then alive = true;break end
    end
    if a.left <= 0 or not alive then
        for _,u in ipairs(a.units or {}) do u._packageMarch = nil end
        if a.kind == "bombard" then self.lastBombardAt = self.clock or 0 end
        packageLog("PKG t="..string.format("%.0f",self.clock or 0).."s END "..a.kind
            ..(a.left <= 0 and " (koniec czasu)" or " (wybity)"))
        self.active = nil
        self.gapLeft = PACKAGE_SETTINGS.gap or 10
    end
end

function PackageDirector:update(dt)
    if self.arena ~= enemies then self:reset() end
    self:updateWaveBombards(dt or 0)
    self:updateBoloBoost()
    if not self.rLogged and gameState == "battle" and not self:isPackageArena() then
        self.rLogged = true
        packageLog("PKG OFF col "..tostring(activeMapBattleColumn).." node "..tostring(activeMapBattleNodeType)
            .." kind "..tostring(activeArenaKind))
    end
    if not self.rLogged and self:isPackageArena() then
        self.rLogged = true
        packageLog("PKG ARENA col "..tostring(activeMapBattleColumn).." tier "..tostring(activeMapBattleTier)
            .." waves "..tostring(type(LEVEL_1_WAVES)=="table" and #LEVEL_1_WAVES or 0))
        self:ensureR()
    end
    if not self:canSpawn() then
        self.pending = nil
        return
    end
    if dt <= 0 or (tacticalGlobalStunTimer or 0) > 0 then return end

    self.clock = (self.clock or 0)+dt
    -- Co 10 s stan licznikow: ile sekund maja nabite wyzwalacze.
    self.logTimer = (self.logTimer or 0)+dt
    if self.logTimer >= 10 and self.timers then
        self.logTimer = 0
        local t = self.timers
        if PACKAGE_LOG then print(string.format("PKG t=%.0fs W%s/%s bomb %.0f/%d rush %.0f/%d fence %.0f/%d push %.0f/%d | uzyte %d+%d%s",
            self.clock,tostring(levelWaveIndex),tostring(levelWaveStrictMiniIndex or "-"),
            t.bombard.value,PACKAGE_SETTINGS.bombardTime,t.rush.value,PACKAGE_SETTINGS.rushTime,
            t.fence.value,PACKAGE_SETTINGS.fenceTime,t.pushback.value,PACKAGE_SETTINGS.pushbackTime,
            self.total or 0,self.bonusGranted and ((PACKAGE_SETTINGS.finaleBonusSlots or 2)-(self.bonusLeft or 0)) or 0,
            self.active and (" | aktywny "..self.active.kind) or ((self.gapLeft or 0) > 0 and " | przerwa" or ""))) end
    end
    self:updateFinaleBonus()
    self:updateActive(dt)
    local ready = self:measure(dt)
    if self.active then return end

    if self.pending and areRegularWavesFinished() then
        -- Fale juz sie skonczyly: ostrzezony pakiet przepada (brama ma sie otworzyc).
        packageLog("PKG t="..string.format("%.0f",self.clock or 0).."s CANCEL "..tostring(self.pending.kind).." (koniec fal)")
        self.pending = nil
        return
    end

    if self.pending then
        -- Jesli warunek zlamal sie w trakcie ostrzezenia, pakiet odpada (Franco zawsze wchodzi).
        local k = self.pending.kind
        if (PACKAGE_SETTINGS.strictTimers[k] or k == "bombard") and self.holds and self.holds[k] == false then
            packageLog("PKG t="..string.format("%.0f",self.clock or 0).."s CANCEL "..k.." (warunek zlamany w ostrzezeniu)")
            -- Odwolany pakiet musi od nowa wypracowac czas (inaczej WARN/CANCEL
            -- powtarzal sie co klatke i za kazdym razem szarpal reakcja HERO).
            if self.timers[k] then self.timers[k].value,self.timers[k].dip = 0,0 end
            self.pending = nil
            return
        end
        self.pending.left = self.pending.left-dt
        if self.pending.left <= 0 then
            local kind = self.pending.kind
            self.pending = nil
            self:spawn(kind)
        end
        return
    end

    self.gapLeft = math.max(0,(self.gapLeft or 0)-dt)
    if self.gapLeft > 0 or not ready then return end
    -- Po ostatniej fali zadnych nowych pakietow.
    if areRegularWavesFinished() then return end
    -- Gesta minifala: pakiet (poza Franco) czeka, az sie przerzedzi.
    if ready ~= "franco" then
        local living = 0
        for _,e in ipairs(enemies or {}) do
            if self:alive(e) then living = living+1 end
        end
        if living >= (PACKAGE_SETTINGS.maxLivingEnemiesForPackage or 20) then return end
    end
    self.pending = {kind=ready,left=PACKAGE_SETTINGS.warning or 2}
    packageLog("PKG t="..string.format("%.0f",self.clock).."s WARN "..ready)
    if signalEnemyWaveIncoming then signalEnemyWaveIncoming() end
end

-- Po normalnym pozycjonowaniu: rush przebija sie do 1/3 planszy,
-- tarcze odepchniecia trzymaja srodek i ustepuja formacji SPARTAN / MUR.
function PackageDirector:applyMarch(dt)
    if dt <= 0 or not self:isPackageArena() or not self.timers then return end
    local laneH = (StageLayout.moveMaxY-StageLayout.moveMinY)/5
    for _,u in ipairs(enemies or {}) do
        local m = u._packageMarch
        if m and self:alive(u) and not u._carriedByHeroBin and (u.globalStunTimer or 0) <= 0 then
            m.left = m.left-dt
            u.stageEntryComplete = true
            if m.kind == "rush" then
                m.x = math.max(GAME_W/3,m.x-GAME_W*0.15*dt)
                u.x = m.x
                u.y = m.y
                if m.left <= 0 or m.x <= GAME_W/3 then u._packageMarch = nil end
            else
                -- SPARTAN / MUR: tarcza ustepuje tylko bohaterowi formacji,
                -- ktory stoi z nia w zwarciu (zasieg ciosu MELEE), i to powoli.
                -- Wczesniej tarcza odskakiwala przed kazdym bohaterem z szerokiego
                -- pasa, wiec klin pchal ja przez pol areny i nie mogl trafic.
                local pushBandY = GAME_H*0.045
                local pusher = nil
                for _,h in ipairs(heroes or {}) do
                    if self:alive(h)
                        and (h._tacticalSpartanFormation == true or h._tacticalWallFormation == true)
                        and math.abs((h.y or 0)-m.y) < pushBandY
                        and (h.x or 0) > m.x-GAME_W*0.045
                        and (h.x or 0) < m.x+GAME_W*0.055 then
                        pusher = h
                        break
                    end
                end
                if pusher then
                    local maxX = (StageLayout and StageLayout.combatRightX) or GAME_W*0.85
                    m.x = math.min(maxX,math.max(m.x,u.x or m.x)+GAME_W*0.035*dt)
                    -- Bohaterowie formacji zostaja w kontakcie i bija te tarcze.
                    for _,h in ipairs(heroes or {}) do
                        if self:alive(h)
                            and (h._tacticalSpartanFormation == true or h._tacticalWallFormation == true)
                            and math.abs((h.y or 0)-m.y) < pushBandY
                            and (h.x or 0) > m.x-GAME_W*0.035
                            and (h.x or 0) < m.x+GAME_W*0.055 then
                            h.x = m.x-GAME_W*0.035
                            local t = h.target
                            local tIn = t and self:alive(t)
                                and math.abs((t.x or 0)-(h.x or 0)) <= (h.attackDistanceX or GAME_W*0.045)
                                and math.abs((t.y or 0)-(h.y or 0)) <= (h.attackDistanceY or GAME_H*0.03)
                            if not tIn then h.target = u end
                        end
                    end
                else
                    m.x = math.max(m.holdX,m.x-GAME_W*0.065*dt)
                    for _,h in ipairs(heroes or {}) do
                        if self:alive(h) and not h._carriedByEnemyBin
                            and math.abs((h.y or 0)-m.y) < laneH
                            and (h.x or 0) > m.x-GAME_W*0.035 and (h.x or 0) < m.x+GAME_W*0.055 then
                            h.x = m.x-GAME_W*0.035
                        end
                    end
                end
                u.x,u.y = m.x,m.y
                if m.left <= 0 then u._packageMarch = nil end
            end
        end
    end
end

-- =========================================================
-- RAPORT WALKI (BATTLE_REPORT) - tylko do testow balansu.
-- Zbiera przebieg walki; na koniec (wygrana / porazka) wypisuje
-- raport w konsoli w blokach po 30 linii i kopiuje go do schowka.
-- Przed publikacja ustawic BATTLE_REPORT = false.
-- =========================================================
BATTLE_REPORT = false
-- Slad szturmu Ethanow za plotami w raporcie (diagnostyka). Przed publikacja false.
BATTLE_TRACE = false
BattleReport = {}

function BattleReport:add(line)
    if not BATTLE_REPORT or not self.lines then return end
    self.lines[#self.lines+1] = line
end

function BattleReport:fmt(v)
    return string.format("%.2f",tonumber(v) or 0)
end

function BattleReport:start()
    self.arena = enemies
    self.lines = {}
    self.clock = 0
    self.snapTimer = 0
    self.seenEnemies = setmetatable({},{__mode="k"})
    self.seenHeroes = setmetatable({},{__mode="k"})
    self.deployed = {}
    self.lostByType = {}
    self.wave = nil
    self.waveStats = {}
    self.crossings = 0
    self.wasCrossed = false
    self.peakEnemies = 0
    self.done = false
    self.traceGroups = {}
    self.traceCount = 0
    self.dmgBy,self.izzyDmgBy,self.killsBy = {},{},{}

    local date = os and os.date and os.date("%Y-%m-%d %H:%M") or "?"
    self:add("=== HOOLIGAN BATTLE REPORT "..date.." ===")
    self:add(string.format("ARENA col %s tier %s node %s kind %s family %s waves %d",
        tostring(activeMapBattleColumn),tostring(activeMapBattleTier),tostring(activeMapBattleNodeType),
        tostring(activeArenaKind),tostring(activeNormalFightScenarioFamily),
        type(LEVEL_1_WAVES)=="table" and #LEVEL_1_WAVES or 0))
    self:add("TEAM "..table.concat(selectedBattleHeroDeck or {},","))

    if PackageDirector and PackageDirector.computeR then
        local r,played,available,copies = PackageDirector:computeR()
        self:add(string.format("R %.0f%% (BUILD %d/%d, X2 zagrane %d) packages %s",
            r*100,played,available,copies,PackageDirector:isPackageArena() and "ON" or "OFF"))
    end
    for _,c in ipairs({"melee","bleed","ranged","tank","support"}) do
        local up = permanentClassUpgrades and permanentClassUpgrades[c]
        if up then
            local parts = {}
            for k,v in pairs(up) do
                if type(v) == "number" then parts[#parts+1] = k.."="..self:fmt(v) end
            end
            table.sort(parts)
            self:add("CLASS "..c.." "..table.concat(parts," "))
        end
    end
    self:add("SNAP = czas | fala/minifala | hero zywi(w tercji wroga) | rangerzy(HP%) | HP druzyny | Izzy | wrogowie(na naszej polowie) | liczniki pakietow b/r/f/p")
end

function BattleReport:isAlive(u)
    return u and not u.removed and u.isAlive and u:isAlive()
end

function BattleReport:update(dt)
    if not BATTLE_REPORT or gameState ~= "battle" then return end
    if self.arena ~= enemies then self:start() end
    if self.done or (dt or 0) <= 0 then return end
    self.clock = self.clock+dt

    -- Fale.
    if self.wave ~= levelWaveIndex then
        self.wave = levelWaveIndex
        self.waveStats[self.wave] = self.waveStats[self.wave] or {start=self.clock,spawned=0,killed=0,heroLost=0}
        self:add(string.format("t=%.0fs FALA %s START",self.clock,tostring(self.wave)))
    end
    local ws = self.waveStats[self.wave]

    -- Wrogowie: nowo widziani i polegli.
    local alive,onOurHalf = 0,0
    for _,e in ipairs(enemies or {}) do
        local rec = self.seenEnemies[e]
        if not rec then
            rec = {alive=true,package=e._packageUnit == true}
            self.seenEnemies[e] = rec
            if ws then ws.spawned = ws.spawned+1 end
        end
        if self:isAlive(e) then
            alive = alive+1
            if (e.x or GAME_W) < GAME_W*0.5 then onOurHalf = onOurHalf+1 end
        elseif rec.alive then
            rec.alive = false
            if ws then ws.killed = ws.killed+1 end
        end
    end
    self.peakEnemies = math.max(self.peakEnemies,alive)
    local crossed = onOurHalf > 0
    if crossed and not self.wasCrossed then self.crossings = self.crossings+1 end
    self.wasCrossed = crossed

    -- Hero: wystawieni i polegli wg typu.
    local hAlive,front,rangers,rhp,rmax,hp,maxHP = 0,0,0,0,0,0,0
    for _,h in ipairs(heroes or {}) do
        local id = tostring(h.summonType or h.unitType or "?")
        if id ~= "izzy" then
            local rec = self.seenHeroes[h]
            if not rec then
                rec = {alive=true,id=id}
                self.seenHeroes[h] = rec
                self.deployed[id] = (self.deployed[id] or 0)+1
            end
            if self:isAlive(h) then
                hAlive = hAlive+1
                hp = hp+math.max(0,h.hp or 0)
                maxHP = maxHP+math.max(1,h.maxHP or 1)
                if (h.x or 0) >= GAME_W*2/3 then front = front+1 end
                if getHeroDevelopmentClass and getHeroDevelopmentClass(h) == "ranged" then
                    rangers = rangers+1
                    rhp = rhp+math.max(0,h.hp or 0)
                    rmax = rmax+math.max(1,h.maxHP or 1)
                end
            elseif rec.alive then
                rec.alive = false
                self.lostByType[id] = (self.lostByType[id] or 0)+1
                if ws then ws.heroLost = ws.heroLost+1 end
            end
        end
    end

    self:traceAssault(dt)
    self:watchDamage()

    self.snapTimer = self.snapTimer+dt
    if self.snapTimer >= 10 then
        self.snapTimer = 0
        local izzyHP = izzy and izzy.hp and string.format("%.0f",izzy.hp) or "-"
        local pkg = ""
        if boloBossRef and not boloBossDefeated and boloBossRef.maxHP then
            local b = boloBossRef
            local rushLeft = b._healthRushQueue and #b._healthRushQueue or 0
            pkg = string.format(" | BOLO %.0f%% faza %s fala %s%s",(b.hp or 0)/math.max(1,b.maxHP)*100,
                tostring(b.bossPhase or 1),tostring(boloBossReinforcementSerial or 0),
                rushLeft > 0 and (" szturm w kolejce "..rushLeft) or "")
        end
        local pd = PackageDirector
        if pd and pd.timers and pd.isPackageArena and pd:isPackageArena() then
            local t = pd.timers
            pkg = string.format(" | pkg b%.0f r%.0f f%.0f p%.0f",
                t.bombard.value,t.rush.value,t.fence.value,t.pushback.value)
                ..(pd.active and (" A:"..pd.active.kind) or ((pd.gapLeft or 0) > 0 and " gap" or ""))
        end
        self:add(string.format("SNAP %.0fs W%s/%s hero %d(%d) rang %d(%.0f%%) hp %.0f%% izzy %s wrog %d(%d)%s",
            self.clock,tostring(levelWaveIndex),tostring(levelWaveStrictMiniIndex or "-"),
            hAlive,front,rangers,rmax > 0 and rhp/rmax*100 or 0,maxHP > 0 and hp/maxHP*100 or 0,
            izzyHP,alive,onOurHalf,pkg))
    end
end

function BattleReport:finish(reason)
    if not BATTLE_REPORT or not self.lines or self.done then return end
    self.done = true
    self:add(string.format("=== KONIEC %s t=%.0fs ===",tostring(reason),self.clock or 0))
    local waves = {}
    for w in pairs(self.waveStats) do waves[#waves+1] = w end
    table.sort(waves)
    for i,w in ipairs(waves) do
        local s = self.waveStats[w]
        local nextStart = waves[i+1] and self.waveStats[waves[i+1]].start or self.clock
        self:add(string.format("FALA %s czas %.0fs wrogow %d zabitych %d hero stracono %d",
            tostring(w),nextStart-s.start,s.spawned,s.killed,s.heroLost))
    end
    local dep,lost = {},{}
    for id,n in pairs(self.deployed) do dep[#dep+1] = id.." "..n end
    for id,n in pairs(self.lostByType) do lost[#lost+1] = id.." "..n end
    table.sort(dep);table.sort(lost)
    self:add("WYSTAWIENI "..table.concat(dep,", "))
    self:add("STRACENI "..table.concat(lost,", "))
    self:add(string.format("szczyt wrogow naraz %d | wejscia wroga na nasza polowe %d",self.peakEnemies,self.crossings))
    local function top(t,label)
        local list = {}
        for k,v in pairs(t or {}) do list[#list+1] = {k=k,v=v} end
        table.sort(list,function(a,b) return a.v > b.v end)
        local parts = {}
        for i = 1,math.min(8,#list) do parts[#parts+1] = list[i].k.." "..math.floor(list[i].v+0.5) end
        self:add(label..table.concat(parts,", "))
    end
    top(self.dmgBy,"OBRAZENIA W HERO wg zrodla: ")
    top(self.izzyDmgBy,"OBRAZENIA W IZZY wg zrodla: ")
    top(self.killsBy,"ZABOJSTWA HERO wg zrodla: ")

    -- Wypis w konsoli: bloki po 30 linii (przytrzymaj wpis w konsoli -> Kopiuj).
    local text = table.concat(self.lines,"\n")
    if pasteboard and pasteboard.copy then pcall(pasteboard.copy,text) end
    local total = math.ceil(#self.lines/30)
    for part = 1,total do
        local chunk = {}
        for i = (part-1)*30+1,math.min(#self.lines,part*30) do chunk[#chunk+1] = self.lines[i] end
        print("RAPORT "..part.."/"..total.."\n"..table.concat(chunk,"\n"))
    end
    print("RAPORT GOTOWY: skopiuj wszystkie bloki RAPORT 1-"..total.." (jest tez w schowku)")
end

-- =========================================================
-- IZZY NA START ARENY
-- * max HP = 300 x mnoznik HP klasy SUPPORT (BUILD + karty areny), pelne HP
-- * tarcza: przez IZZY_START_SHIELD s Izzy nie traci HP (czas na rozstawienie)
-- Cios/kopniak = BUILD MELEE, cegla/butelka = BUILD RANGED (CombatSystem),
-- apteczka = BUILD SUPPORT (Izzy:getMedkitHealPerSecond).
-- =========================================================
IzzyArenaStart = {}

function IzzyArenaStart:update(dt)
    if gameState ~= "battle" or not izzy then return end
    if self.arena ~= enemies or self.izzy ~= izzy then
        self.arena,self.izzy = enemies,izzy
        local up = getPermanentClassUpgrade and getPermanentClassUpgrade("support")
        local mult = up and tonumber(up.hpMultiplier) or 1
        izzy.maxHP = math.max(1,math.floor((IZZY_BASE_MAX_HP or 300)*mult+0.5))
        izzy.hp = izzy.maxHP
        izzy.startShieldTimer = IZZY_START_SHIELD or 8
        if combatText and izzy.x then
            combatText:add(izzy.x,(izzy.y or 0)+GAME_H*0.09,"SHIELD","stun")
        end
        if BattleReport and BattleReport.add then
            BattleReport:add(string.format("IZZY max HP %d (support HP x%.2f), tarcza %ds",
                izzy.maxHP,mult,IZZY_START_SHIELD or 8))
        end
    end
    if (izzy.startShieldTimer or 0) > 0 and (dt or 0) > 0 then
        izzy.startShieldTimer = math.max(0,izzy.startShieldTimer-dt)
    end
end

-- =========================================================
-- SLAD SZTURMU ETHANOW ZA PLOTAMI (diagnostyka do raportu walki)
-- Pierwsze 2 grupy szturmu na arenie, max 6 biegaczy + ich plot(y),
-- probka co 0.3 s przez 16 s od pojawienia sie grupy.
-- Format: t | E1 x,y STAN[aN] ... | F1 x,y ...
-- STAN: W=wejscie przez brame, H=trzymany za plotem (aN = plot nr N),
-- R=zwolniony (AI), D=martwy. Plot: W=wejscie, A=na arenie, B=rozbity.
-- =========================================================
function BattleReport:traceAssault(dt)
    if not BATTLE_TRACE then return end
    for _,e in ipairs(enemies or {}) do
        local g = e._ethanAssaultGroup
        if g and not self.traceGroups[g] and self.traceCount < 2 then
            self.traceCount = self.traceCount+1
            self.traceGroups[g] = {id=self.traceCount,start=self.clock,timer=0,runners={},fences={},released=false}
            self:add(string.format("TRACE G%d start t=%.1fs fala %s/%s tarcz %s",
                self.traceCount,self.clock,tostring(levelWaveIndex),tostring(levelWaveStrictMiniIndex),
                tostring(g.ethanAssaultExpectedFences)))
        end
    end
    for g,tr in pairs(self.traceGroups) do
        if self.clock-tr.start <= 16 then
            for _,u in ipairs(g.ethanAssaultRunners or {}) do
                if #tr.runners < 6 and not tr.runners[u] then
                    tr.runners[#tr.runners+1] = u
                    tr.runners[u] = #tr.runners
                end
            end
            for _,f in ipairs(g.ethanAssaultFences or {}) do
                if not tr.fences[f] then
                    tr.fences[#tr.fences+1] = f
                    tr.fences[f] = #tr.fences
                end
            end
            if g.ethanAssaultReleased and not tr.released then
                tr.released = true
                self:add(string.format("TRACE G%d ZWOLNIONY t=%.1fs powod %s",tr.id,self.clock,
                    tostring(g.ethanAssaultReleaseReason)))
            end
            tr.timer = tr.timer+dt
            if tr.timer >= 0.3 then
                tr.timer = 0
                local parts = {string.format("G%d %.1f",tr.id,self.clock-tr.start)}
                for i,u in ipairs(tr.runners) do
                    local st
                    if not self:isAlive(u) then st = "D"
                    elseif u.stageEntryComplete == false and not (EnemyFence.isEthanAssaultHeld and EnemyFence.isEthanAssaultHeld(u)) then st = "W"
                    elseif EnemyFence.isEthanAssaultHeld and EnemyFence.isEthanAssaultHeld(u) then
                        st = "H"..(u._ethanAssaultAnchor and tr.fences[u._ethanAssaultAnchor] and ("a"..tr.fences[u._ethanAssaultAnchor]) or "a-")
                    else st = "R" end
                    parts[#parts+1] = string.format("E%d %.0f,%.0f %s",i,u.x or 0,u.y or 0,st)
                end
                for i,f in ipairs(tr.fences) do
                    local st = not self:isAlive(f) and "D"
                        or (not (EnemyFence.isActive and EnemyFence.isActive(f)) and "B")
                        or (f.stageEntryComplete == false and "W" or "A")
                    parts[#parts+1] = string.format("F%d %.0f,%.0f %s",i,f.x or 0,f.y or 0,st)
                end
                self:add(table.concat(parts," | "))
            end
        end
    end
end

-- Kto zadaje obrazenia HERO / Izzy i kto zabija HERO (diagnostyka raportu).
local function reportSourceType(hitData)
    local src = type(hitData) == "table" and hitData.source or nil
    for _=1,4 do
        if not src then break end
        local id = src.unitType or src.summonType
        if id and id ~= "prewave_barrage" then
            return tostring(id)..((type(hitData) == "table" and hitData.type == "gas") and "(gaz)" or "")
        end
        if id == "prewave_barrage" then return "bombardowanie" end
        src = src.owner
    end
    local t = type(hitData) == "table" and hitData.type or nil
    return t and ("?"..tostring(t)) or "?"
end

function BattleReport:watchDamage()
    local cs = combatSystem
    if not cs or cs._reportWatched or not cs.damage then return end
    local original = cs.damage
    cs.damage = function(system,target,hitData,...)
        local before = target and target.hp or 0
        local wasAlive = target and not target.dead and (target.hp or 0) > 0
        local result = original(system,target,hitData,...)
        if BATTLE_REPORT and target and target.team == "hero" and BattleReport.dmgBy then
            local lost = math.max(0,before-(target.hp or 0))
            if lost > 0 then
                local key = reportSourceType(hitData)
                local isIzzy = target == izzy or target.unitType == "izzy"
                local bucket = isIzzy and BattleReport.izzyDmgBy or BattleReport.dmgBy
                bucket[key] = (bucket[key] or 0)+lost
                if wasAlive and not isIzzy and ((target.hp or 0) <= 0 or target.dead) then
                    BattleReport.killsBy[key] = (BattleReport.killsBy[key] or 0)+1
                end
            end
        end
        return result
    end
    cs._reportWatched = true
end

-- =========================================================
-- KORDON I PACYFIKACJA (ZOMO na planszy Bolo)
-- =========================================================
BossZomo = {groups = {}, kordonSerial = 0}

function BossZomo:active()
    return BOSS_ZOMO and BOSS_ZOMO.enabled and gameState == "battle"
        and boloBossRef and not boloBossDefeated and activeArenaKind ~= "ZOMO"
        and boloBossRef.isAlive and boloBossRef:isAlive()
end

local function bzAlive(u)
    return u and not u.removed and u.isAlive and u:isAlive()
end

local function bzIsIzzy(h)
    return h == izzy or (h and h.unitType == "izzy")
end

-- Cel palkarza tyraliery. handled=false -> zwykly wybor celu (Zomo1).
function BossZomo:pickTarget(unit,candidates)
    if not self:active() then return nil,false end
    local cfg = BOSS_ZOMO
    -- 1. Odciaganie hero od Bolo.
    if unit._pullTarget then
        if bzAlive(unit._pullTarget) then return unit._pullTarget,true end
        unit._pullTarget = nil
    end
    -- 2. Przechwycenie: hero w polu (obecny cel trzymamy w polu x1.5).
    local best,bestD
    local nearOther = false
    local free2 = cfg.izzyFreeRadius*cfg.izzyFreeRadius
    for _,h in ipairs(candidates or {}) do
        if bzAlive(h) and not bzIsIzzy(h) then
            local dx,dy = (h.x or 0)-(unit.x or 0),(h.y or 0)-(unit.y or 0)
            local k = (h == unit.target) and 1.5 or 1
            if math.abs(dx) <= cfg.interceptX*k and math.abs(dy) <= cfg.interceptY*k then
                local d = dx*dx+dy*dy
                if not best or d < bestD then best,bestD = h,d end
            end
            if dx*dx+dy*dy <= free2 then nearOther = true end
        end
    end
    if best then return best,true end
    -- 3. Plansza "oczyszczona" w okolicy: zwykly cel (moze byc Izzy).
    if not nearOther then return nil,false end
    -- 4. Inaczej brak celu: tyraliera maszeruje dalej.
    return nil,true
end

function BossZomo:update(dt)
    if (dt or 0) <= 0 or not self:active() then return end
    local cfg = BOSS_ZOMO
    local boss = boloBossRef
    if self.boss ~= boss then self.boss = boss; self.groups = {}; self.kordonSerial = 0 end
    local minY,maxY = StageLayout.moveMinY,StageLayout.moveMaxY

    -- KORDON: tarcze w polkolu przed Bolo (od strony hero, czyli z lewej).
    local shields = {}
    for _,e in ipairs(enemies or {}) do
        if e._bossKordon and bzAlive(e) and e.stageEntryComplete ~= false then
            if not e._kordonId then
                self.kordonSerial = self.kordonSerial+1
                e._kordonId = self.kordonSerial
            end
            shields[#shields+1] = e
        end
    end
    table.sort(shields,function(a,b) return a._kordonId < b._kordonId end)
    local n = #shields
    local arc = math.rad(cfg.kordonArcDeg or 60)
    for i,u in ipairs(shields) do
        local a = (n == 1) and 0 or (-arc+2*arc*(i-1)/(n-1))
        local tx = (boss.x or 0)-cfg.kordonRadius*math.cos(a)
        local ty = StageLayout.clampMoveY((boss.y or 0)+cfg.kordonRadius*math.sin(a))
        -- Formacja SPARTAN / MUR przepycha kordon (tarcza ustepuje w prawo).
        for _,h in ipairs(heroes or {}) do
            if bzAlive(h) and (h._tacticalSpartanFormation or h._tacticalWallFormation)
                and math.abs((h.y or 0)-(u.y or 0)) < GAME_H*0.06
                and (h.x or 0) > (u.x or 0)-GAME_W*0.04 then
                tx = math.max(tx,(h.x or 0)+GAME_W*0.035)
            end
        end
        -- Tarcza sama idzie do punktu (ruch, push i obrazenia kontaktowe jak dotad).
        u._zomoCorridorTargetX = math.min(tx,StageLayout.combatRightX)
        u._zomoCorridorTargetY = ty
    end

    -- ODCIAGANIE: hero bijacy Bolo dostaje do pullCount palkarzy.
    local r2 = cfg.pullBossRadius*cfg.pullBossRadius
    local attackers = {}
    for _,h in ipairs(heroes or {}) do
        if bzAlive(h) and not bzIsIzzy(h) then
            local dx,dy = (h.x or 0)-(boss.x or 0),(h.y or 0)-(boss.y or 0)
            if dx*dx+dy*dy <= r2 then attackers[#attackers+1] = h end
        end
    end
    local pullers = {}
    for _,e in ipairs(enemies or {}) do
        if e._bossTyraliera and bzAlive(e) then
            if e._pullTarget and (not bzAlive(e._pullTarget)) then e._pullTarget = nil end
            if e._pullTarget then
                local dx,dy = (e._pullTarget.x or 0)-(boss.x or 0),(e._pullTarget.y or 0)-(boss.y or 0)
                if dx*dx+dy*dy > r2*2.25 then e._pullTarget = nil end
            end
            if e._pullTarget then pullers[e._pullTarget] = (pullers[e._pullTarget] or 0)+1 end
        end
    end
    for _,h in ipairs(attackers) do
        local need = cfg.pullCount-(pullers[h] or 0)
        while need > 0 do
            local best,bestD
            for _,e in ipairs(enemies or {}) do
                if e._bossTyraliera and bzAlive(e) and not e._pullTarget and e.stageEntryComplete ~= false then
                    local dx,dy = (e.x or 0)-(h.x or 0),(e.y or 0)-(h.y or 0)
                    local d = dx*dx+dy*dy
                    if not best or d < bestD then best,bestD = e,d end
                end
            end
            if not best then break end
            best._pullTarget = h
            best.target = h
            need = need-1
        end
    end

    -- TYRALIERA: palkarze bez celu maszeruja linia, cala linia zwalnia gdy czesc walczy.
    local groupsSeen = {}
    for _,e in ipairs(enemies or {}) do
        if e._bossTyraliera and bzAlive(e) and e.stageEntryComplete ~= false then
            local key = e._tyraGroup or "solo"
            local g = self.groups[key]
            if not g then
                g = {lineX=math.min(StageLayout.combatRightX,e.x or StageLayout.combatRightX)}
                self.groups[key] = g
            end
            if not groupsSeen[g] then groupsSeen[g] = {total=0,engaged=0} end
            local st = groupsSeen[g]
            st.total = st.total+1
            local engaged = bzAlive(e.target)
            if engaged then
                st.engaged = st.engaged+1
            else
                e.target = nil
                local count = math.max(1,e._tyraCountAll or 1)
                local slot = ((e._tyraSlot or 1)-1)%count+1
                local laneY = minY+(maxY-minY)*(slot-0.5)/count
                local dx,dy = g.lineX-(e.x or g.lineX),laneY-(e.y or laneY)
                local d = math.sqrt(dx*dx+dy*dy)
                if d > 2 then
                    local m = math.min((e.moveSpeed or GAME_W*0.1)*0.6*dt,d)
                    e.x = e.x+dx/d*m
                    e.y = StageLayout.clampMoveY(e.y+dy/d*m)
                    e.isMoving = true
                    e.facing = dx < 0 and -1 or 1
                    if e.updateWalkAnimation then e:updateWalkAnimation(dt) end
                end
            end
        end
    end
    for g,st in pairs(groupsSeen) do
        local free = st.total > 0 and (1-st.engaged/st.total) or 1
        g.lineX = math.max(GAME_W*(cfg.lineStopRatio or 0.14),
            g.lineX-GAME_W*(cfg.lineSpeedRatio or 0.045)*free*dt)
    end
end


-- =========================================================
-- WOLNA ARENA / FREE FIGHT
-- Nagroda za ukonczenie gry (achievement "UKONCZ GRE").
-- Walka bez konca: rundy (pelne scenariusze kolumn 1..12) dokladane
-- na biezaco, kazda trudniejsza; od rundy 13 rosnie liczba wrogow
-- oraz ich HP/DMG. Koniec = smierc Izzy. Ranking: 10 najlepszych
-- walk wg zabitych wrogow (save META, niezalezny od runu).
-- =========================================================
FREE_FIGHT = {
    -- Fala n = n wrogow (1, 2, 3 ... 10, 11, 12 ...).
    startCounts = {},
    perWave = 1,
    strikeEvery = 0,         -- bez fal uderzeniowych
    strikeMult = 1,
    -- Sciany (fence) w skladzie od fali 11: 11-15 po 1, 16-20 po 2, 21-25 po 3 ...
    fenceFrom = 11,
    fenceStep = 5,
    -- Fala wychodzi NARAZ do 30 wrogow. Powyzej: grupy po 30, kolejna grupa
    -- wchodzi po wybiciu 15 z poprzedniej (np. 45 = 30, potem 15).
    miniSize = 30,
    maxMinis = 20,
    nextGroupRatio = 0.50,   -- 15 z 30 wybitych -> kolejna grupa
    burstInterval = 0.04,    -- odstep miedzy wrogami w grupie (praktycznie naraz)
    -- Od ktorej fali wchodza kolejne rodzaje wrogow / kombinacje.
    unlock = {london=3, ethan=5, pavel=7, wall=10, byk=12, assault=13, zomo1=16, zomo=20},
    comboBase = 0.15,        -- szansa na kombinacje zamiast zwyklej minifali (od fali 10)
    comboPerWave = 0.02,
    comboMax = 0,            -- kombinacje wylaczone (0 = brak)
    -- Smietniki: co 5 fal, fala 5 = 1, 10 = 2, 15 = 3, 20 = 4 ... (maks. binMax).
    binEvery = 5,
    binMax = 8,
    -- Bombardowanie: fala 12, potem co 5 (17, 22, 27 ...).
    -- Liczba: 1 na falach 12 i 17, 2 na 22 i 27, 3 na 32 i 37 ... (maks. bombardMax).
    -- Rozmiar: S do fali 29, M od 30, L od 50.
    bombardFrom = 12,
    bombardEvery = 5,
    bombardMax = 3,
    statFrom = 11,           -- od tej fali wrogowie mocniejsi:
    hpPerWave = 0.05,        -- +5% HP na fale
    dmgPerWave = 0.03,       -- +3% DMG na fale
    tier2From = 15,          -- tier wrogow (obrazenia bazowe) i 8 kart w rece
    tier3From = 30,
    nextWaveRatio = 0.10,    -- kolejna fala wchodzi, gdy z biezacej zostanie 10% (fala 1: do konca)
    nextDelay = 0.3,         -- sekundy po spelnieniu warunku
    hudMax = 99,
    topCount = 10
}

FreeFight = {active = false}
freeFightScreen = nil

function FreeFight:isUnlocked()
    if not achievementManager then return false end
    if achievementManager.isDeveloperUnlockAll and achievementManager:isDeveloperUnlockAll() then return true end
    return achievementManager:isCompleted("game_completed")
end

function FreeFight:getScores()
    if not saveManager then return {} end
    if not saveManager.meta then saveManager:loadMeta() end
    local meta = saveManager.meta
    meta.freeFight = type(meta.freeFight) == "table" and meta.freeFight or {}
    meta.freeFight.top = type(meta.freeFight.top) == "table" and meta.freeFight.top or {}
    return meta.freeFight.top
end

-- Zwraca miejsce w tabeli (1..10) albo nil.
function FreeFight:recordScore(entry)
    local top = self:getScores()
    top[#top+1] = entry
    table.sort(top,function(a,b)
        if (a.kills or 0) ~= (b.kills or 0) then return (a.kills or 0) > (b.kills or 0) end
        return (a.damage or 0) > (b.damage or 0)
    end)
    while #top > (FREE_FIGHT.topCount or 10) do table.remove(top) end
    local rank
    for i,e in ipairs(top) do if e == entry then rank = i;break end end
    if saveManager then saveManager:saveMeta() end
    return rank
end

function openFreeFightMenu(mode)
    FreeFight.active = false
    gameState = "free_fight"
    freeFightScreen = FreeFightScreen(mode or "menu")
end

function FreeFight:openTeamSelect()
    gameState = "team_select"
    local function confirm(heroDeck,uniqueHeroes,tacticalDeck)
        selectedBattleHeroDeck = heroDeck or {}
        selectedBattleHeroes = uniqueHeroes or {}
        selectedBattleBlueDeck = tacticalDeck or {}
        selectedBattleTacticCards = tacticalDeck or {}
        if saveManager then saveManager:saveLastTeam(selectedBattleHeroDeck,selectedBattleTacticCards) end
        startScreenPixelTransition(function() FreeFight:start() end)
    end
    local function back() openFreeFightMenu() end
    teamSelectScreen = TeamSelectCarouselScreen
        and TeamSelectCarouselScreen(confirm,back,function()
            return saveManager and saveManager:getLastTeam() or nil
        end)
        or TeamSelectScreen(confirm,back)
end

function FreeFight:start()
    local heroDeck = copySimpleList(selectedBattleHeroDeck)
    local tacticDeck = copySimpleList(selectedBattleTacticCards)
    -- Rozwoj od zera (run fabularny jest odtwarzany z zapisu przy KONTYNUUJ).
    resetRunDevelopment()
    resetBattleRunForTeamSelect("STANDARD")
    selectedBattleHeroDeck = heroDeck
    selectedBattleHeroes = getUniqueHeroIds(heroDeck)
    selectedBattleTacticCards = tacticDeck
    selectedBattleBlueDeck = tacticDeck

    self.active = true
    self.usedTactical = {}
    -- Pula BUILD: najpierw caly tier I, po wyczerpaniu II, potem III.
    self.buildStage = 1
    self.round = 0
    self.roundStart = 1
    self.lastFamily = nil
    self.result = nil
    activeMapBattleNodeId = "free_fight"
    activeMapBattleNodeType = "fight"
    activeMapBattleColumn = 1
    activeMapBattleTier = 1
    developerBossTestActive = false
    LEVEL_1_WAVES = {}
    self:appendRound()
    setupBattleHeroButtons()
    gameState = "battle"
end

function FreeFight:statScale()
    local n = (self.round or 0)-(FREE_FIGHT.statFrom or 11)+1
    if n <= 0 then return 1,1 end
    return 1+n*(FREE_FIGHT.hpPerWave or 0.05),1+n*(FREE_FIGHT.dmgPerWave or 0.03)
end

-- Ile scian (fence) w fali n: od fali 11 po 1, co 5 fal o jedna wiecej.
function FreeFight:fenceCount(n)
    local from = FREE_FIGHT.fenceFrom or 11
    if n < from then return 0 end
    return math.floor((n-from)/(FREE_FIGHT.fenceStep or 5))+1
end

-- Ilu wrogow w fali n.
function FreeFight:waveCount(n)
    local cfg = FREE_FIGHT
    local start = cfg.startCounts or {}
    local count = start[n] or ((start[#start] or 0)+math.floor((n-#start)*(cfg.perWave or 1)+0.5))
    if (cfg.strikeEvery or 0) > 0 and n%cfg.strikeEvery == 0 then
        count = math.floor(count*(cfg.strikeMult or 1.4)+0.5)
    end
    return math.max(1,count)
end

local function ffPick(list)
    local total = 0
    for _,e in ipairs(list) do total = total+e[2] end
    local r = math.random()*total
    for _,e in ipairs(list) do
        r = r-e[2]
        if r <= 0 then return e[1] end
    end
    return list[#list][1]
end

-- Zwykla minifala: losowy sklad z odblokowanych rodzajow (silniejsi czesciej z czasem).
function FreeFight:basicMini(n,size)
    local u = FREE_FIGHT.unlock
    local pool = {{"pala",3},{"szczur",3}}
    if n >= u.london then pool[#pool+1] = {"london",2} end
    if n >= u.ethan then pool[#pool+1] = {"ethan",1+math.min(3,(n-u.ethan)*0.15)} end
    if n >= u.pavel then pool[#pool+1] = {"pavel",1+math.min(2,(n-u.pavel)*0.10)} end
    if n >= u.byk then pool[#pool+1] = {"byk",0.5+math.min(1.5,(n-u.byk)*0.06)} end
    if n >= u.zomo1 then pool[#pool+1] = {"zomo1",0.5+math.min(1.5,(n-u.zomo1)*0.06)} end
    local g = {}
    for _ = 1,size do
        local kind = ffPick(pool)
        g[kind] = (g[kind] or 0)+1
    end
    return g
end

-- Kombinacja (taktyka) o wielkosci zblizonej do size.
function FreeFight:comboMini(n,size)
    local u = FREE_FIGHT.unlock
    local options = {}
    if n >= u.wall then options[#options+1] = "wall" end
    if n >= u.assault then options[#options+1] = "assault" end
    if n >= u.zomo then options[#options+1] = "zomo" end
    if #options == 0 then return nil end
    local kind = options[math.random(1,#options)]
    if kind == "wall" then
        -- Sciana z Pavlami za nia.
        local f = math.max(1,math.min(6,math.floor(size/3)))
        return {fence=f,pavel=math.max(1,size-f),_pavelCover=true},"SCIANA"
    elseif kind == "assault" then
        -- Szturm Ethanow za scianami.
        local f = math.max(1,math.min(5,math.floor(size/4)))
        local l = math.floor(size*0.15)
        return {fence=f,ethan=math.max(2,size-f-l),london=l,_ethanAssault=true},"SZTURM"
    else
        local t = math.max(1,math.floor(size*0.35))
        local a = n >= (u.zomo+4) and math.max(1,math.floor(size*0.12)) or 0
        return {zomo_tarcza=t,zomo1=math.max(1,size-t-a),zomo_andrzej=a},"ZOMO"
    end
end

-- Dokleja do LEVEL_1_WAVES kolejna fale (n = numer fali w calej walce).
function FreeFight:appendRound()
    self.round = (self.round or 0)+1
    local n = self.round
    local cfg = FREE_FIGHT
    activeMapBattleColumn = 1
    local tier = n >= (cfg.tier3From or 30) and 3 or (n >= (cfg.tier2From or 15) and 2 or 1)
    activeMapBattleTier = tier
    activeNormalFightScenarioFamily = nil

    local total = self:waveCount(n)
    local minis = math.max(1,math.min(cfg.maxMinis or 10,math.ceil(total/(cfg.miniSize or 6))))
    local comboChance = 0
    if (cfg.comboMax or 0) > 0 and n >= (cfg.unlock.wall or 10) then
        comboChance = math.min(cfg.comboMax or 0.6,(cfg.comboBase or 0.15)+(n-cfg.unlock.wall)*(cfg.comboPerWave or 0.02))
    end
    local groups,combos = {},{}
    local left = total
    for i = 1,minis do
        -- Pelne grupy po miniSize (30), ostatnia = reszta.
        local share = math.max(1,math.min(left,cfg.miniSize or 30))
        left = left-share
        local g,label
        if share >= 3 and math.random() < comboChance then g,label = self:comboMini(n,share) end
        if not g then
            -- Sciany idą w pierwszej minifali (z przodu), wliczone w liczbe wrogow.
            local fences = (i == 1) and self:fenceCount(n) or 0
            g = self:basicMini(n,math.max(0,share-fences))
            if fences > 0 then g.fence = fences end
        else
            combos[#combos+1] = label
        end
        g._waitForClear = true
        g._clearRatio = cfg.nextGroupRatio or 0.50
        g._clearDelay = 0.12
        groups[#groups+1] = g
        if left <= 0 then break end
    end
    -- Bombardowania: od fali 12 co 5 fal, liczba rosnie co 10 fal.
    local bombard,bombardCount = nil,0
    local bFrom,bEvery = cfg.bombardFrom or 12,cfg.bombardEvery or 5
    if n >= bFrom and (n-bFrom)%bEvery == 0 then
        bombard = n >= 50 and 3 or (n >= 30 and 2 or 1)
        bombardCount = math.min(cfg.bombardMax or 3,1+math.floor((n-bFrom)/(bEvery*2)))
        -- Rozlozone na rozne minifale (start, srodek, koncowka fali).
        local slots = {1,math.max(1,math.ceil(#groups/2)),#groups}
        for k = 1,bombardCount do
            local g = groups[slots[k] or #groups]
            if g._afterBombardment then g = groups[math.min(#groups,(slots[k] or 1)+1)] end
            if not g._afterBombardment then
                g._afterBombardment = {packageStyle=true,label="FALA "..n.." #"..k,forceSize=bombard,forceScale=1}
            end
        end
    end
    -- Smietniki: fala 5 = 1, 10 = 2, 15 = 3, 20 = 4 ...
    local bins = 0
    if (cfg.binEvery or 5) > 0 and n%(cfg.binEvery or 5) == 0 then
        bins = math.min(cfg.binMax or 8,math.floor(n/(cfg.binEvery or 5)))
    end
    LEVEL_1_WAVES[#LEVEL_1_WAVES+1] = {
        groups = groups,
        strictMiniWaves = true,
        -- Nastepna fala, gdy z tej zostanie 10% wrogow (fala 1 musi zginac).
        overlapLiving = n > 1 and math.floor(total*(cfg.nextWaveRatio or 0.10)) or 0,
        spawnInterval = cfg.burstInterval or 0.04,
        groupWaitForClear = true,
        groupClearDelay = 0.12,
        groupAdvanceLiving = 0,
        requireOwnWaveClear = true,
        groupDelay = 0.4,
        nextDelay = cfg.nextDelay or 0.3,
        preBurningBins = bins > 0 and bins or nil,
        preBurningBinLead = 1.0
    }
    self.roundStart = #LEVEL_1_WAVES

    if tier >= 2 and battleDeckManager and battleDeckManager.setHandSize and (battleDeckManager.handSize or 7) < 8 then
        battleDeckManager:setHandSize(8)
        battleDeckManager:fillHand()
    end
    if n > 1 and n%10 == 0 and combatText then
        local en = Localization and Localization.currentLanguage == "EN"
        combatText:add(GAME_W*0.5,GAME_H*0.62,(en and "WAVE " or "FALA ")..n.."!","boloCall")
    end
    if packageLog then
        local hp,dmg = self:statScale()
        packageLog(string.format("FREE FIGHT fala %d: %d wrogow (scian %d), %d minifal%s%s, tier %d, HP x%.2f DMG x%.2f",
            n,total,self:fenceCount(n),#groups,#combos > 0 and (", kombinacje: "..table.concat(combos,"/")) or "",
            (bombard and (", bombardowanie "..bombardCount.."x"..({"S","M","L"})[bombard]) or "")
            ..(bins > 0 and (", smietniki "..bins) or ""),tier,hp,dmg))
    end
end

function FreeFight:onRoundComplete()
    -- Achievementy za ukonczona arene liczone po kazdej rundzie.
    if achievementManager and achievementManager.evaluateBattleCompletion then
        achievementManager:evaluateBattleCompletion(heroes)
        if achievementManager.save then achievementManager:save() end
    end
end

-- Gdy w puli nie zostal zaden BUILD z biezacego etapu, dokladamy kolejny tier.
function FreeFight:updateBuildStage()
    local dm = battleDeckManager
    if not dm or (self.buildStage or 1) >= 3 or not BlueCardTestData then return end
    local cards = BlueCardTestData.cards or {}
    for _,id in ipairs(dm.actionDrawPile or {}) do
        local def = cards[id]
        if def and def.cardFamily == "BUILD" then return end
    end
    self.buildStage = (self.buildStage or 1)+1
    local pool = BlueCardTestData.getUnlockedActionPool(activeMapBattleTier,selectedBattleHeroDeck,{},{})
    if dm.syncActionPool then dm:syncActionPool(pool) end
    if packageLog then packageLog("FREE FIGHT: BUILD tier "..self.buildStage.." w puli losowania") end
    if combatText then
        local en = Localization and Localization.currentLanguage == "EN"
        combatText:add(GAME_W*0.5,GAME_H*0.55,(en and "BUILD TIER " or "BUILD TIER ")..self.buildStage,"boloCall")
    end
end

-- Gdy w puli nie ma juz zadnej karty FREE / ZLOTEJ (nie-BUILD),
-- wszystkie wracaja do losowania z pelna liczba kopii. BUILD nie wracaja.
function FreeFight:updateActionRecycle()
    local dm = battleDeckManager
    if not dm or not BlueCardTestData then return end
    local cards = BlueCardTestData.cards or {}
    local function isBuild(id) local d = cards[id];return d and d.cardFamily == "BUILD" end
    for _,id in ipairs(dm.actionDrawPile or {}) do
        if not isBuild(id) then return end
    end
    local pool = BlueCardTestData.getUnlockedActionPool(activeMapBattleTier,selectedBattleHeroDeck,{},{})
    local any = false
    for _,id in ipairs(pool) do if not isBuild(id) then any = true;break end end
    if not any then return end
    -- Karty nie-BUILD na rece zostaja policzone jako wydane.
    local held = {}
    for _,card in pairs(dm.hand or {}) do
        if card and card.id and not isBuild(card.id) then held[card.id] = (held[card.id] or 0)+1 end
    end
    -- Wszystkie kopie siedza na rece - nie ma czego tasowac.
    local poolCount,heldCount = 0,0
    for _,id in ipairs(pool) do if not isBuild(id) then poolCount = poolCount+1 end end
    for _,c in pairs(held) do heldCount = heldCount+c end
    if poolCount <= heldCount then return end
    for id in pairs(dm.actionConsumedCounts or {}) do
        if not isBuild(id) then dm.actionConsumedCounts[id] = nil end
    end
    for id in pairs(dm.actionIssuedCounts or {}) do
        if not isBuild(id) then dm.actionIssuedCounts[id] = held[id] or 0 end
    end
    if dm.syncActionPool then dm:syncActionPool(pool) end
    self.actionRecycles = (self.actionRecycles or 0)+1
    if packageLog then packageLog("FREE FIGHT: karty FREE/ZLOTE wracaja do puli (#"..self.actionRecycles..")") end
    if combatText then
        local en = Localization and Localization.currentLanguage == "EN"
        combatText:add(GAME_W*0.5,GAME_H*0.50,en and "CARDS RESHUFFLED" or "KARTY WRACAJA","boloCall")
    end
end

function FreeFight:update(dt)
    self:updateBuildStage()
    self:updateActionRecycle()
    local hp,dmg = self:statScale()
    if (hp <= 1 and dmg <= 1) or not PackageDirector then return end
    for _,u in ipairs(enemies or {}) do
        if not u._ffScaled and u.isAlive and u:isAlive() and not u.isBoss then
            u._ffScaled = true
            PackageDirector:scaleUnit(u,hp-1,dmg-1)
        end
    end
end

function FreeFight:finish(reason)
    if not self.active then return end
    local b = achievementManager and achievementManager.battleState or {}
    local entry = {
        date = os and os.date and os.date("%Y-%m-%d") or "-",
        kills = b.enemyKills or 0,
        damage = math.floor(b.totalDamage or 0),
        heroesLost = b.heroDeaths or 0,
        time = math.floor(b.elapsed or 0),
        wave = self.round or 0
    }
    if BattleReport and BattleReport.finish and reason == "quit" then BattleReport:finish("WYJSCIE") end
    if achievementManager and achievementManager.save then achievementManager:save() end
    local rank = self:recordScore(entry)
    self.active = false
    resetRunDevelopment()
    resetBattleRunForTeamSelect()
    activeMapBattleNodeId = nil
    activeMapBattleNodeType = nil
    activeMapBattleTier = 1
    gameState = "free_fight"
    freeFightScreen = FreeFightScreen("summary",entry,rank)
end

-- ---------------------------------------------------------
-- EKRAN: menu WOLNEJ ARENY, wyniki, podsumowanie walki
-- ---------------------------------------------------------
FreeFightScreen = class()

function FreeFightScreen:init(mode,entry,rank)
    self.mode = mode or "menu"
    self.entry = entry
    self.rank = rank
    self.fontName = "VCROSDMono"
    self.fight = {x=GAME_W*.5,y=GAME_H*.52,w=720,h=110}
    self.scores = {x=GAME_W*.5,y=GAME_H*.38,w=720,h=110}
    self.back = {x=GAME_W*.5,y=GAME_H*.12,w=620,h=110}
end

function FreeFightScreen:en() return Localization and Localization.currentLanguage == "EN" end

function FreeFightScreen:fmt(n)
    if achievementManager and achievementManager.formatNumber then return achievementManager:formatNumber(n or 0) end
    return tostring(n or 0)
end

function FreeFightScreen:time(sec)
    sec = math.floor(tonumber(sec) or 0)
    return string.format("%d:%02d",math.floor(sec/60),sec%60)
end

function FreeFightScreen:button(b,label)
    rectMode(CENTER);noStroke();fill(255);rect(b.x,b.y,b.w,b.h)
    fill(0);fontSize(60);textMode(CENTER);text(label,b.x,b.y)
end

function FreeFightScreen:inside(t,b)
    return t.x >= b.x-b.w*.5 and t.x <= b.x+b.w*.5 and t.y >= b.y-b.h*.5 and t.y <= b.y+b.h*.5
end

function FreeFightScreen:draw()
    clearScreenBlack()
    if drawMainMenuPixelBackground then drawMainMenuPixelBackground(self) end
    local en = self:en()
    pushStyle()
    font(self.fontName);textMode(CENTER)
    if self.mode == "summary" then
        local e = self.entry or {}
        fill(235,40,40);fontSize(110)
        text(en and "FIGHT OVER" or "KONIEC WALKI",GAME_W*.5,GAME_H*.86)
        fill(255);fontSize(84)
        text((en and "ENEMIES KILLED: " or "ZABICI WROGOWIE: ")..self:fmt(e.kills),GAME_W*.5,GAME_H*.70)
        fontSize(52)
        local lines = {
            (en and "DAMAGE DEALT: " or "ZADANE OBRAZENIA: ")..self:fmt(e.damage),
            (en and "WAVE: " or "FALA: ")..tostring(e.wave or 0),
            (en and "HEROES LOST: " or "STRACENI HERO: ")..tostring(e.heroesLost or 0),
            (en and "TIME: " or "CZAS: ")..self:time(e.time)
        }
        for i,l in ipairs(lines) do text(l,GAME_W*.5,GAME_H*(.58-(i-1)*.07)) end
        if self.rank then
            fill(255,220,40);fontSize(64)
            text((self.rank == 1 and (en and "NEW RECORD!" or "NOWY REKORD!")
                or ((en and "TOP 10 - PLACE #" or "TOP 10 - MIEJSCE #")..self.rank)),GAME_W*.5,GAME_H*.27)
        end
        self:button(self.back,en and "CONTINUE" or "DALEJ")
    elseif self.mode == "scores" then
        fill(235,40,40);fontSize(100)
        text(en and "BEST FIGHTS" or "NAJLEPSZE WALKI",GAME_W*.5,GAME_H*.88)
        local cols = {GAME_W*.12,GAME_W*.27,GAME_W*.46,GAME_W*.65,GAME_W*.79,GAME_W*.91}
        local head = en and {"#","DATE","KILLS","DAMAGE","WAVE","TIME"}
            or {"#","DATA","ZABICI","OBRAZENIA","FALA","CZAS"}
        fill(255,220,40);fontSize(40)
        for i,h in ipairs(head) do text(h,cols[i],GAME_H*.77) end
        local top = FreeFight:getScores()
        fill(255);fontSize(42)
        if #top == 0 then
            text(en and "NO FIGHTS YET" or "BRAK WALK",GAME_W*.5,GAME_H*.55)
        end
        for i,e in ipairs(top) do
            local y = GAME_H*(.71-(i-1)*.052)
            local row = {tostring(i),tostring(e.date or "-"),self:fmt(e.kills),self:fmt(e.damage),
                tostring(e.wave or 0),self:time(e.time)}
            for c,v in ipairs(row) do text(v,cols[c],y) end
        end
        self:button(self.back,en and "BACK" or "POWROT")
    else
        fill(235,40,40);fontSize(120)
        text(en and "FREE FIGHT" or "WOLNA ARENA",GAME_W*.5,GAME_H*.84)
        fill(255);fontSize(44)
        text(en and "ENDLESS FIGHT - EVERY WAVE IS HARDER" or "WALKA BEZ KONCA - KAZDA FALA TRUDNIEJSZA",
            GAME_W*.5,GAME_H*.73)
        local top = FreeFight:getScores()
        if top[1] then
            fill(255,220,40);fontSize(48)
            text((en and "RECORD: " or "REKORD: ")..self:fmt(top[1].kills)..(en and " KILLS" or " ZABITYCH"),
                GAME_W*.5,GAME_H*.65)
        end
        self:button(self.fight,en and "FIGHT" or "WALCZ")
        self:button(self.scores,en and "SCORES" or "WYNIKI")
        self:button(self.back,en and "BACK" or "POWROT")
    end
    popStyle()
end

function FreeFightScreen:touched(t)
    if not t or t.state ~= BEGAN then return end
    local function click() if gameAudioMenuClick then gameAudioMenuClick() end end
    if self.mode == "summary" then
        if self:inside(t,self.back) then
            click()
            openArenaUnlockReveals(function() openFreeFightMenu() end)
        end
    elseif self.mode == "scores" then
        if self:inside(t,self.back) then click();self.mode = "menu" end
    else
        if self:inside(t,self.fight) then
            click()
            FreeFight:openTeamSelect()
        elseif self:inside(t,self.scores) then
            click();self.mode = "scores"
        elseif self:inside(t,self.back) then
            click();openMainMenu()
        end
    end
end

-- =========================================================
-- STATYSTYKI TESTU (menu TWORCA): ile zajmuje ukonczenie gry.
-- Liczy od pierwszego uruchomienia tej wersji (albo od RESETU w menu)
-- do pokonania Bolo w finale - wtedy liczenie staje. Zapis w META.
-- =========================================================
PlaytestStats = {saveTimer = 0}

function PlaytestStats:get()
    if not saveManager then return {} end
    if not saveManager.meta then saveManager:loadMeta() end
    local d = saveManager.meta.playtest
    if type(d) ~= "table" then
        d = {}
        saveManager.meta.playtest = d
    end
    for _,k in ipairs({"time","battleTime","runsStarted","runsWon","runsLost","runsQuit",
        "secondChances","arenasWon","enemiesKilled","heroesLost"}) do
        d[k] = tonumber(d[k]) or 0
    end
    if not d.startDate then d.startDate = os and os.date and os.date("%Y-%m-%d %H:%M") or "-" end
    return d
end

function PlaytestStats:add(key,amount,quiet)
    local d = self:get()
    if d.finished then return end
    d[key] = (tonumber(d[key]) or 0)+(amount or 1)
    if not quiet and saveManager then saveManager:saveMeta() end
end

-- Czas gry: kazda klatka z wlaczona aplikacja; zapis co 15 s.
function PlaytestStats:tick(dt)
    if not saveManager then return end
    local d = self:get()
    if d.finished then return end
    d.time = d.time+math.max(0,math.min(dt or 0,.25))
    self.saveTimer = (self.saveTimer or 0)+(dt or 0)
    if self.saveTimer >= 15 then
        self.saveTimer = 0
        saveManager:saveMeta()
    end
end

function PlaytestStats:finish()
    local d = self:get()
    if d.finished then return end
    d.finished = true
    d.finishDate = os and os.date and os.date("%Y-%m-%d %H:%M") or "-"
    if saveManager then saveManager:saveMeta() end
end

function PlaytestStats:reset()
    if not saveManager then return end
    if not saveManager.meta then saveManager:loadMeta() end
    saveManager.meta.playtest = nil
    self:get()
    saveManager:saveMeta()
end

