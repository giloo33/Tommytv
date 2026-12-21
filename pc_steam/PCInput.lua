-- PCInput.lua | 2026-12-21
-- Hooligan Numer Jeden by Tomasz Ortyl
-- PC V2 | sterowanie na komputerze (tylko wersja PC / Steam):
--   mysz: LPM = palec, PPM = podglad karty / anuluj przeciaganie, najechanie unosi karte, kolko = strzalki list
--   walka: 1-7 karty z reki, Q/W/E taktyka, Spacja/ESC pauza, D talia, wymiana kart 1-7 + Enter
--   poza walka: Spacja/Enter = DALEJ, ESC = POMIN / WROC
--   OPCJE: pelny ekran, numery klawiszy na kartach

PCInput = {
    HOVER_LIFT = 34,
    keyHints = true,
    labels = {},      -- napisy przyciskow z poprzedniej klatki
    labelsNow = {},
}

local PI = PCInput

local NEXT_LABELS = {DALEJ = true, NEXT = true, CONTINUE = true}
local BACK_LABELS = {POMIN = true, SKIP = true, WROC = true, BACK = true, POWROT = true}
local TACTIC_KEYS = {q = 1, w = 2, e = 3}
local TACTIC_NAMES = {"Q", "W", "E"}

------------------------------------------------
-- USTAWIENIA (zapis lokalny)
------------------------------------------------
function PI:loadSettings()
    local h = readLocalData and readLocalData("pc_key_hints", "1")
    self.keyHints = (h ~= "0")
    local fs = readLocalData and readLocalData("pc_fullscreen", "1")
    if fs == "0" and love and love.window and love.window.getFullscreen() then
        love.window.setFullscreen(false, "desktop")
        if PC_RESCALE then PC_RESCALE() end
    end
end

function PI:setFullscreen(on)
    if not (love and love.window) then return end
    love.window.setFullscreen(on, "desktop")
    if PC_RESCALE then PC_RESCALE() end
    if saveLocalData then saveLocalData("pc_fullscreen", on and "1" or "0") end
end

function PI:toggleFullscreen()
    self:setFullscreen(not love.window.getFullscreen())
end

------------------------------------------------
-- WSPOLRZEDNE I SZTUCZNE DOTKNIECIA
------------------------------------------------
-- punkt Codea (ekran) -> dotkniecie przez cala gre (touched)
local function tapCodea(cx, cy)
    if not PC_TOUCH then return end
    PC_TOUCH("pckey", cx, cy, BEGAN)
    PC_TOUCH("pckey", cx, cy, ENDED)
end

local function gameToCodea(gx, gy)
    return gx * (GAME_SCALE or 1) + (GAME_VIEW_X or 0), gy * (GAME_SCALE or 1) + (GAME_VIEW_Y or 0)
end

local function tapGame(gx, gy)
    local cx, cy = gameToCodea(gx, gy)
    tapCodea(cx, cy)
end

function PI:mouseGame()
    if not (PC_MOUSE_CODEA and screenToGameXY) then return nil end
    local cx, cy = PC_MOUSE_CODEA()
    return screenToGameXY(cx, cy)
end

-- zapamietujemy napisy przyciskow rysowane w tej klatce
function PI:onText(str, cx, cy)
    local s = tostring(str):upper():gsub("^%s+", ""):gsub("%s+$", "")
    if NEXT_LABELS[s] or BACK_LABELS[s] then
        self.labelsNow[#self.labelsNow + 1] = {s = s, x = cx, y = cy}
    end
end

local function findLabel(set)
    local list = PI.labels
    for i = #list, 1, -1 do
        if set[list[i].s] then return list[i] end
    end
    return nil
end

------------------------------------------------
-- STAN GRY
------------------------------------------------
local function blocked()
    if startupLoader then return true end
    if isScreenPixelTransitionActive and isScreenPixelTransitionActive() then return true end
    return false
end

local function inBattleHand()
    if gameState ~= "battle" or not battleCardHUD then return false end
    if GameTutorial and GameTutorial.active then return false end
    if runDeckScreen or (runPauseMenu and runPauseMenu:isActive()) then return false end
    if stageClearScreen or defeatScreen or newCardUnlockScreen then return false end
    if gateAssaultStarted == true then return false end
    return true
end

local function hud() return battleCardHUD end

------------------------------------------------
-- WALKA: ZAGRANIE KARTY Z REKI (jak przeciagniecie w gore)
------------------------------------------------
function PI:playHand(slot)
    local h = hud()
    if not h or h.handTransition or h.touchSlot or h.dragActive then return end
    if slot > (h:getHandSize() or 0) then return end
    local card = h.deckManager and h.deckManager:getHandCard(slot)
    if not card then return end
    local x, y = h:getCardVisualPose(slot)
    if not x then return end
    h.preview = nil
    h.touchSlot = slot
    h.touchTimer = 0
    h.touchHoldActive = false
    h.touchStartX, h.touchStartY = x, y
    h.touchCardUID = card.uid
    h.dragActive = false
    h.dragSlot = slot
    h.dragX, h.dragY = x, y
    local lift = (h.playReleaseLift or 135) + 90
    h:touched({id = "pckey", x = x, y = y + lift, state = MOVING})
    h:touched({id = "pckey", x = x, y = y + lift, state = ENDED})
end

function PI:playTactic(i)
    local h = hud()
    local slot = h and h.tacticalSlots and h.tacticalSlots[i]
    if not slot or slot.used or not slot.id then return end
    if h._tacticalTouchIndex then return end
    local cx, cy = h:getTacticalVisualTransform(slot, i)
    if not cx then return end
    local dropY = cy - 320
    h:touched({id = "pckey", x = cx, y = cy, state = BEGAN})
    h:touched({id = "pckey", x = cx, y = dropY, state = MOVING})
    h:touched({id = "pckey", x = cx, y = dropY, state = ENDED})
end

-- okno ODDAJ KARTY: klawisz = karta do wyboru
function PI:discardPick(slot)
    local h = hud()
    if not h or not h.discardModalActive or h.discardModalPhase == "confirming"
        or h.discardModalPhase == "resume_delay" then return end
    if slot > (h:getHandSize() or 0) or not h.deckManager:getHandCard(slot) then return end
    if #(h.discardSelected or {}) >= (h.discardModalMax or 3) then
        h:startCardShake(slot)
        return
    end
    local x = h:getCardVisualPose(slot) or h:getSlotX(slot)
    h:addHandCardToDiscardSelection(slot, x, GAME_H * 0.56)
end

------------------------------------------------
-- PRAWY PRZYCISK: podglad karty / anulowanie przeciagania
------------------------------------------------
function PI:cancelDrag()
    local h = hud()
    if not h then return false end
    if h._tacticalTouchIndex then
        local slot = h.tacticalSlots and h.tacticalSlots[h._tacticalTouchIndex]
        if slot and slot.dragX then
            slot.returnFromX, slot.returnFromY = slot.dragX, slot.dragY
            slot.returnAt = ElapsedTime or 0
            slot.dragX, slot.dragY = nil, nil
        end
        h._tacticalTouchIndex = nil
        h._tacticalDragActive = false
        return true
    end
    if h.touchSlot then
        local slot = h.touchSlot
        if h.dragActive then
            local fromY = h.getDragVisualPose and h:getDragVisualPose(h.dragY, h:getFanY(slot)) or h.dragY
            h.dragReturn = {slot = slot, fromX = h.dragX, fromY = fromY, timer = 0,
                duration = h.dragReturnDuration or 0.18}
        end
        h:clearTouch()
        return true
    end
    return false
end

function PI:rightDown()
    if blocked() then return end
    -- w trakcie przeciagania LPM: anuluj
    if PC_MOUSE_DOWN and PC_MOUSE_DOWN() then
        if gameState == "battle" and self:cancelDrag() then
            if PC_MOUSE_RELEASE_SILENT then PC_MOUSE_RELEASE_SILENT() end
        end
        return
    end
    if not inBattleHand() then return end
    local h = hud()
    if h.discardModalActive then return end
    local gx, gy = self:mouseGame()
    if not gx then return end
    local slot = h:getSlotAtTouch(gx, gy)
    if slot then
        h.preview = {slot = slot, phase = "rising", progress = 0, timer = 0}
        self.rightPreview = true
    elseif h.preview then
        h.preview.phase = "returning"
    end
end

function PI:rightUp()
    local h = hud()
    if self.rightPreview and h and h.preview then
        h.preview.phase = "linger"
        h.preview.progress = 1
        h.preview.timer = 0
    end
    self.rightPreview = false
end

------------------------------------------------
-- KOLKO: strzalki list (karty, wybor ekipy)
------------------------------------------------
local function currentScreen()
    if gameState == "card_browser" then return cardBrowserScreen end
    if gameState == "team_select" then return teamSelectScreen end
    if gameState == "world_map_test" then return worldMapScreen end
    if gameState == "developer_menu" then return developerScreen end
    return nil
end

function PI:wheel(dy)
    if blocked() or dy == 0 then return end
    local scr = (gameState == "battle" and runDeckScreen) or currentScreen()
    if not scr then return end
    local gx, gy = self:mouseGame()
    gy = gy or GAME_H * 0.5
    local best, bestD
    for _, pair in ipairs({{"heroLeftArrow", "heroRightArrow"}, {"tacLeftArrow", "tacRightArrow"},
        {"leftArrow", "rightArrow"}}) do
        local l, r = scr[pair[1]], scr[pair[2]]
        if type(l) == "table" and type(r) == "table" and l.x and l.y then
            local d = math.abs((l.y or 0) - gy)
            if not bestD or d < bestD then best, bestD = {l, r}, d end
        end
    end
    if not best then return end
    local b = (dy > 0) and best[1] or best[2]
    tapGame(b.x, b.y)
end

------------------------------------------------
-- KLAWIATURA
------------------------------------------------
local function tapLabel(set)
    local l = findLabel(set)
    if l then tapCodea(l.x, l.y); return true end
    return false
end

local function backFallback()
    local scr = currentScreen()
    local b = scr and (scr.backButton or scr.back)
    if type(b) == "table" and b.x and b.y then
        tapGame(b.x, b.y)
        return true
    end
    return false
end

function PI:key(key)
    if blocked() then return end
    local isNext = (key == "space" or key == "return" or key == "kpenter")
    local isEsc = (key == "escape")

    -- SAMOUCZEK
    if GameTutorial and GameTutorial.active then
        local gt = GameTutorial
        if gt.skipAsk then
            if isNext then tapGame(1080, 560) elseif isEsc then tapGame(1480, 560) end
        elseif isEsc then
            tapGame(gt.SKIP_BOX.x, gt.SKIP_BOX.y)
        elseif isNext and gt.nextVisible then
            tapGame(gt.NEXT_BOX.x, gt.NEXT_BOX.y)
        end
        return
    end

    if gameState == "battle" and not stageClearScreen and not defeatScreen and not newCardUnlockScreen then
        -- talia / pauza
        if runDeckScreen then
            if isEsc or isNext or key == "d" then
                if not tapLabel(BACK_LABELS) then runDeckScreen = nil end
            end
            return
        end
        if runPauseMenu and runPauseMenu:isActive() then
            if isEsc or key == "space" then runPauseMenu:close() end
            return
        end
        local h = hud()
        if h and h.discardModalActive then
            local n = tonumber(key)
            if n and n >= 1 and n <= 7 then self:discardPick(n)
            elseif isNext then h:beginDiscardConfirmation() end
            return
        end
        if isEsc or key == "space" then
            if openRunPauseMenu and openRunPauseMenu() and gameAudioMenuClick then gameAudioMenuClick() end
            return
        end
        if key == "d" then
            if RunDeckScreen and buildRunDeckPreviewData then
                runDeckScreen = RunDeckScreen(function() runDeckScreen = nil end, buildRunDeckPreviewData())
            end
            return
        end
        if inBattleHand() then
            local n = tonumber(key)
            if n and n >= 1 and n <= 7 then self:playHand(n); return end
            if TACTIC_KEYS[key] then self:playTactic(TACTIC_KEYS[key]); return end
        end
        return
    end

    -- POZA WALKA (i ekrany konca areny)
    if isNext then
        -- w glownym menu Enter/Spacja nie klika KONTYNUUJ przez przypadek
        if gameState == "main_menu" and mainMenu and mainMenu.screen == "main" then return end
        tapLabel(NEXT_LABELS)
        return
    end
    if isEsc then
        if not tapLabel(BACK_LABELS) then backFallback() end
    end
end

------------------------------------------------
-- CO KLATKE: najechanie myszka unosi karte
------------------------------------------------
function PI:frame(dt)
    self.labels, self.labelsNow = self.labelsNow, {}
    local h = hud()
    if not h or gameState ~= "battle" or not h.deckManager then return end
    local hovered = nil
    if inBattleHand() and not h.touchSlot and not h.dragActive and not h.discardModalActive
        and not (PC_MOUSE_DOWN and PC_MOUSE_DOWN()) and (not h.preview or h.preview.phase == "returning") then
        local gx, gy = self:mouseGame()
        if gx then hovered = h:getSlotAtTouch(gx, gy) end
    end
    self.hoveredSlot = hovered
    local k = math.min(1, (dt or 0.016) * 14)
    for i = 1, (h:getHandSize() or 0) do
        local card = h.deckManager:getHandCard(i)
        if card then
            local v = h:getHandVisual(card, i)
            local target = (i == hovered) and self.HOVER_LIFT or 0
            v._pcLift = (v._pcLift or 0) + (target - (v._pcLift or 0)) * k
        end
    end
end

------------------------------------------------
-- NUMERY KLAWISZY NA KARTACH
------------------------------------------------
local function badge(label, x, y, a)
    pushMatrix()
    translate(x, y)
    rotate(a or 0)
    rectMode(CENTER)
    noStroke()
    fill(0, 0, 0, 215)
    rect(0, 0, 56, 56)
    fill(255, 255, 255, 255)
    font("VCROSDMono")
    fontSize(44)
    textMode(CENTER)
    text(label, 0, 2)
    popMatrix()
end

function PI:drawHints()
    if not self.keyHints then return end
    local h = hud()
    if not h or gameState ~= "battle" or not inBattleHand() or not h.deckManager then return end
    -- podglad karty: numerki nie zaslaniaja powiekszonej karty
    if h.preview and h.preview.phase ~= "returning" then return end
    pushStyle()
    local W, H = h.CARD_W or 260, h.CARD_H or 372
    for i = 1, math.min(7, h:getHandSize() or 0) do
        local dragging = (h.dragActive and h.dragSlot == i)
        if h.deckManager:getHandCard(i) and not dragging then
            local x, y, a = h:getCardVisualPose(i)
            if x then
                local r = math.rad(a or 0)
                local ox, oy = -W * 0.5 + 30, H * 0.5 + 34
                badge(tostring(i), x + ox * math.cos(r) - oy * math.sin(r),
                    y + ox * math.sin(r) + oy * math.cos(r), a)
            end
        end
    end
    for i, slot in ipairs(h.tacticalSlots or {}) do
        if i <= 3 and slot and not slot.used and slot.id and not slot.dragX then
            local cx, cy, ang, sc = h:getTacticalVisualTransform(slot, i)
            if cx then
                sc = sc or ((h.tacticalCardW or 198.2) / W)
                badge(TACTIC_NAMES[i], cx - W * sc * 0.5 + 6, cy - H * sc * 0.5 - 30, 0)
            end
        end
    end
    popStyle()
end

------------------------------------------------
-- OPCJE: dwa przelaczniki PC
------------------------------------------------
function PI:optionButtons()
    if not self.fsButton then
        self.fsButton = {x = GAME_W * 0.82, y = GAME_H * 0.55, w = 640, h = 100}
        self.hintButton = {x = GAME_W * 0.82, y = GAME_H * 0.40, w = 640, h = 100}
    end
end

local function inside(b, x, y)
    return math.abs(x - b.x) <= b.w * 0.5 and math.abs(y - b.y) <= b.h * 0.5
end

function PI:drawOptions(menu)
    self:optionButtons()
    local en = Localization and Localization.currentLanguage == "EN"
    local fs = love.window.getFullscreen()
    local fsLabel = en and ("FULLSCREEN: " .. (fs and "ON" or "OFF")) or ("PELNY EKRAN: " .. (fs and "TAK" or "NIE"))
    local hLabel = en and ("KEY HINTS: " .. (self.keyHints and "ON" or "OFF"))
        or ("NUMERY KART: " .. (self.keyHints and "TAK" or "NIE"))
    menu:drawButton(self.fsButton, fsLabel, true)
    menu:drawButton(self.hintButton, hLabel, true)
end

function PI:touchOptions(touch)
    if touch.state ~= BEGAN then return false end
    self:optionButtons()
    if inside(self.fsButton, touch.x, touch.y) then
        self:toggleFullscreen()
        if gameAudioMenuClick then gameAudioMenuClick() end
        return true
    end
    if inside(self.hintButton, touch.x, touch.y) then
        self.keyHints = not self.keyHints
        if saveLocalData then saveLocalData("pc_key_hints", self.keyHints and "1" or "0") end
        if gameAudioMenuClick then gameAudioMenuClick() end
        return true
    end
    return false
end

------------------------------------------------
-- PODPIECIE
------------------------------------------------
function PI:install()
    if self.installed then return end
    self.installed = true

    local origIdle = BattleCardHUD.getIdlePoseOffset
    BattleCardHUD.getIdlePoseOffset = function(h, visual, ...)
        local ox, oy, oa = origIdle(h, visual, ...)
        if visual and visual._pcLift and not h.stageEndExit then oy = (oy or 0) + visual._pcLift end
        return ox, oy, oa
    end

    local origDraw = BattleCardHUD.draw
    BattleCardHUD.draw = function(h, ...)
        local r1, r2 = origDraw(h, ...)
        if h == battleCardHUD then PI:drawHints() end
        return r1, r2
    end

    local origOpt = MainMenu.drawOptions
    MainMenu.drawOptions = function(menu, ...)
        local r = origOpt(menu, ...)
        PI:drawOptions(menu)
        return r
    end

    local origTouched = MainMenu.touched
    MainMenu.touched = function(menu, touch, ...)
        if menu.screen == "options" and PI:touchOptions(touch) then return true end
        return origTouched(menu, touch, ...)
    end

    self:loadSettings()
end

PI:install()
