-- PCInput.lua | 2026-12-22
-- Hooligan Numer Jeden by Tomasz Ortyl
-- PC V3 | sterowanie na komputerze (tylko wersja PC / Steam):
--   mysz: LPM = palec, PPM = podglad karty / anuluj przeciaganie / opis karty w KARTACH, najechanie unosi karte, kolko = strzalki list
--   klawisze (zmiana w OPCJE > KLAWISZE): karty 1-7, taktyka Q/W/E, pauza Spacja, talia D, dalej Spacja
--   stale: ESC = pauza / POMIN / WROC, Enter = DALEJ / OK, F11 / Alt+Enter = pelny ekran
--   menu glowne: mniejsze przyciski + WYJSCIE; usuniete numerki na kartach

PCInput = {
    HOVER_LIFT = 34,
    binds = {},
    labels = {},      -- napisy przyciskow z poprzedniej klatki
    labelsNow = {},
}

local PI = PCInput

local NEXT_LABELS = {DALEJ = true, NEXT = true, CONTINUE = true}
local BACK_LABELS = {POMIN = true, SKIP = true, WROC = true, BACK = true, POWROT = true}

-- akcje do zmiany w OPCJE > KLAWISZE (grupa: battle / menu - w obrebie grupy klawisze sie nie powtarzaja)
local ACTIONS = {
    {id = "card1", pl = "KARTA 1", en = "CARD 1", def = "1", g = "battle"},
    {id = "card2", pl = "KARTA 2", en = "CARD 2", def = "2", g = "battle"},
    {id = "card3", pl = "KARTA 3", en = "CARD 3", def = "3", g = "battle"},
    {id = "card4", pl = "KARTA 4", en = "CARD 4", def = "4", g = "battle"},
    {id = "card5", pl = "KARTA 5", en = "CARD 5", def = "5", g = "battle"},
    {id = "card6", pl = "KARTA 6", en = "CARD 6", def = "6", g = "battle"},
    {id = "card7", pl = "KARTA 7", en = "CARD 7", def = "7", g = "battle"},
    {id = "tac1", pl = "TAKTYKA 1", en = "TACTIC 1", def = "q", g = "battle"},
    {id = "tac2", pl = "TAKTYKA 2", en = "TACTIC 2", def = "w", g = "battle"},
    {id = "tac3", pl = "TAKTYKA 3", en = "TACTIC 3", def = "e", g = "battle"},
    {id = "pause", pl = "PAUZA", en = "PAUSE", def = "space", g = "battle"},
    {id = "deck", pl = "TALIA", en = "DECK", def = "d", g = "battle"},
    {id = "next", pl = "DALEJ", en = "NEXT", def = "space", g = "menu"},
}
PCInput.ACTIONS = ACTIONS
local RESERVED = {escape = true, ["return"] = true, kpenter = true, f11 = true}

------------------------------------------------
-- USTAWIENIA (zapis lokalny)
------------------------------------------------
function PI:defaultBinds()
    self.binds = {}
    for _, a in ipairs(ACTIONS) do self.binds[a.id] = a.def end
end

function PI:saveBinds()
    local parts = {}
    for _, a in ipairs(ACTIONS) do parts[#parts + 1] = a.id .. "=" .. (self.binds[a.id] or a.def) end
    if saveLocalData then saveLocalData("pc_keys", table.concat(parts, ";")) end
end

function PI:loadSettings()
    self:defaultBinds()
    local saved = readLocalData and readLocalData("pc_keys", nil)
    if type(saved) == "string" then
        for id, k in saved:gmatch("([%w_]+)=([^;]+)") do
            if self.binds[id] then self.binds[id] = k end
        end
    end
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

-- klawisz -> akcja (w danej grupie)
function PI:actionFor(key, group)
    for _, a in ipairs(ACTIONS) do
        if a.g == group and self.binds[a.id] == key then return a.id end
    end
    return nil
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
    if gameState == "card_browser" and cardBrowserScreen then
        self:browserInfo(cardBrowserScreen)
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

------------------------------------------------
-- KARTY (przeglad): PPM = opis karty (zamiast przytrzymania LPM)
------------------------------------------------
local BROWSER_POPUPS = {"heroInfoPopup", "freeInfoPopup", "buildInfoPopup", "tacticalInfoPopup", "lockedHeroInfoPopup"}

local function browserPopup(scr)
    for _, k in ipairs(BROWSER_POPUPS) do
        local p = scr[k]
        if p and p:isVisible() then return p end
    end
    return nil
end

function PI:browserInfo(scr)
    local open = browserPopup(scr)
    if open then open:close(); return end
    local gx, gy = self:mouseGame()
    if not gx then return end
    local card
    if scr.category == "hero" then
        card = scr.getVisibleHeroCardAt and scr:getVisibleHeroCardAt(gx, gy)
    else
        card = scr.getVisibleCollectionCardAt and scr:getVisibleCollectionCardAt(gx, gy)
    end
    if not card then return end
    scr.holdCandidate = card
    scr.holdStartTime = -1e9
    scr.holdTriggered = false
    self.allowHold = true
    scr:updateHeroHold()
    self.allowHold = false
    scr.holdCandidate = nil
    scr.holdTriggered = false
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
    -- OPCJE > KLAWISZE: czekamy na nowy klawisz
    if self.capture then
        if key ~= "escape" and not RESERVED[key] then self:assign(self.capture, key) end
        self.capture = nil
        return
    end
    if blocked() then return end
    local isEnter = (key == "return" or key == "kpenter")
    local isNext = isEnter or self.binds.next == key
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
        local act = self:actionFor(key, "battle")
        -- talia / pauza
        if runDeckScreen then
            if isEsc or isEnter or act == "deck" or act == "pause" then
                if not tapLabel(BACK_LABELS) then runDeckScreen = nil end
            end
            return
        end
        if runPauseMenu and runPauseMenu:isActive() then
            if isEsc or act == "pause" then runPauseMenu:close() end
            return
        end
        local h = hud()
        if h and h.discardModalActive then
            local n = act and tonumber(act:match("^card(%d)$"))
            if n then self:discardPick(n)
            elseif isEnter then h:beginDiscardConfirmation() end
            return
        end
        if isEsc or act == "pause" then
            if openRunPauseMenu and openRunPauseMenu() and gameAudioMenuClick then gameAudioMenuClick() end
            return
        end
        if act == "deck" then
            if RunDeckScreen and buildRunDeckPreviewData then
                runDeckScreen = RunDeckScreen(function() runDeckScreen = nil end, buildRunDeckPreviewData())
            end
            return
        end
        if inBattleHand() and act then
            local n = tonumber(act:match("^card(%d)$") or "")
            if n then self:playHand(n); return end
            local t = tonumber(act:match("^tac(%d)$") or "")
            if t then self:playTactic(t); return end
        end
        return
    end

    -- KARTY: ESC zamyka opis karty
    if gameState == "card_browser" and cardBrowserScreen and isEsc then
        local p = browserPopup(cardBrowserScreen)
        if p then p:close(); return end
    end

    -- MENU: ekran klawiszy
    if gameState == "main_menu" and mainMenu and mainMenu.screen == "pc_keys" then
        if isEsc then mainMenu.screen = "options" end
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
-- NAZWY KLAWISZY
------------------------------------------------
local KEY_NAMES_PL = {space = "SPACJA", tab = "TAB", backspace = "BACKSPACE", lshift = "L.SHIFT", rshift = "P.SHIFT",
    lctrl = "L.CTRL", rctrl = "P.CTRL", lalt = "L.ALT", ralt = "P.ALT", up = "STRZALKA G", down = "STRZALKA D",
    left = "STRZALKA L", right = "STRZALKA P", capslock = "CAPS LOCK", delete = "DELETE", insert = "INSERT",
    home = "HOME", ["end"] = "END", pageup = "PAGE UP", pagedown = "PAGE DOWN"}
local KEY_NAMES_EN = {space = "SPACE", lshift = "L.SHIFT", rshift = "R.SHIFT", lctrl = "L.CTRL", rctrl = "R.CTRL",
    lalt = "L.ALT", ralt = "R.ALT", up = "ARROW UP", down = "ARROW DOWN", left = "ARROW LEFT", right = "ARROW RIGHT",
    capslock = "CAPS LOCK", pageup = "PAGE UP", pagedown = "PAGE DOWN"}

function PI:keyName(k)
    if not k then return "-" end
    local en = Localization and Localization.currentLanguage == "EN"
    local n = (en and KEY_NAMES_EN[k]) or KEY_NAMES_PL[k]
    if n then return n end
    if k:match("^kp") then return "NUM " .. k:sub(3):upper() end
    return k:upper()
end

-- nowy klawisz dla akcji; jesli zajety w tej samej grupie - zamiana
function PI:assign(id, key)
    local group
    for _, a in ipairs(ACTIONS) do if a.id == id then group = a.g end end
    local old = self.binds[id]
    for _, a in ipairs(ACTIONS) do
        if a.id ~= id and a.g == group and self.binds[a.id] == key then self.binds[a.id] = old end
    end
    self.binds[id] = key
    self:saveBinds()
    if gameAudioMenuClick then gameAudioMenuClick() end
end

------------------------------------------------
-- OPCJE: PELNY EKRAN + KLAWISZE
------------------------------------------------
local function inside(b, x, y)
    return math.abs(x - b.x) <= b.w * 0.5 and math.abs(y - b.y) <= b.h * 0.5
end

function PI:optionButtons()
    if not self.fsButton then
        self.fsButton = {x = GAME_W * 0.82, y = GAME_H * 0.55, w = 640, h = 100}
        self.keysButton = {x = GAME_W * 0.82, y = GAME_H * 0.40, w = 640, h = 100}
    end
end

function PI:drawOptions(menu)
    self:optionButtons()
    local en = Localization and Localization.currentLanguage == "EN"
    local fs = love.window.getFullscreen()
    local fsLabel = en and ("FULLSCREEN: " .. (fs and "ON" or "OFF")) or ("PELNY EKRAN: " .. (fs and "TAK" or "NIE"))
    menu:drawButton(self.fsButton, fsLabel, true)
    menu:drawButton(self.keysButton, en and "CONTROLS" or "KLAWISZE", true)
end

function PI:touchOptions(menu, touch)
    if touch.state ~= BEGAN then return false end
    self:optionButtons()
    if inside(self.fsButton, touch.x, touch.y) then
        self:toggleFullscreen()
        if gameAudioMenuClick then gameAudioMenuClick() end
        return true
    end
    if inside(self.keysButton, touch.x, touch.y) then
        menu.screen = "pc_keys"
        self.capture = nil
        if gameAudioMenuClick then gameAudioMenuClick() end
        return true
    end
    return false
end

------------------------------------------------
-- EKRAN KLAWISZE (OPCJE > KLAWISZE)
------------------------------------------------
function PI:keyRows()
    if self.rows then return self.rows end
    local rows = {}
    for i, a in ipairs(ACTIONS) do
        local col = (i <= 7) and 0 or 1
        local r = (i <= 7) and (i - 1) or (i - 8)
        rows[#rows + 1] = {a = a, b = {x = GAME_W * (col == 0 and 0.29 or 0.71), y = 1150 - r * 118, w = 920, h = 96}}
    end
    self.rows = rows
    self.defaultsButton = {x = GAME_W * 0.35, y = 150, w = 640, h = 100}
    self.keysBack = {x = GAME_W * 0.65, y = 150, w = 640, h = 100}
    return rows
end

function PI:drawKeys(menu)
    local en = Localization and Localization.currentLanguage == "EN"
    pushStyle()
    font(menu.fontName or "VCROSDMono"); textMode(CENTER); fill(255)
    fontSize(80)
    text(en and "CONTROLS" or "KLAWISZE", GAME_W * 0.5, 1310)
    popStyle()
    local blink = math.floor((ElapsedTime or 0) * 3) % 2 == 0
    for _, row in ipairs(self:keyRows()) do
        local a = row.a
        local name = en and a.en or a.pl
        local k = (self.capture == a.id) and (blink and "?" or " ") or self:keyName(self.binds[a.id])
        menu:drawButton(row.b, name .. ": " .. k, self.capture == nil or self.capture == a.id)
    end
    pushStyle()
    font(menu.fontName or "VCROSDMono"); textMode(CENTER); fontSize(36)
    if self.capture then
        fill(255, 220, 40)
        text(en and "PRESS A KEY  (ESC = CANCEL)" or "NACISNIJ KLAWISZ  (ESC = ANULUJ)", GAME_W * 0.5, 280)
    else
        fill(200)
        text(en and "CLICK AN ACTION TO CHANGE ITS KEY.  ESC = PAUSE / BACK,  ENTER = OK"
            or "KLIKNIJ AKCJE, ABY ZMIENIC KLAWISZ.  ESC = PAUZA / WROC,  ENTER = OK", GAME_W * 0.5, 280)
    end
    popStyle()
    menu:drawButton(self.defaultsButton, en and "DEFAULTS" or "DOMYSLNE", true)
    menu:drawButton(self.keysBack, en and "BACK" or "WROC", true)
end

function PI:touchKeys(menu, touch)
    if touch.state ~= BEGAN then return true end
    self:keyRows()
    if self.capture then self.capture = nil; return true end
    for _, row in ipairs(self.rows) do
        if inside(row.b, touch.x, touch.y) then
            self.capture = row.a.id
            if gameAudioMenuClick then gameAudioMenuClick() end
            return true
        end
    end
    if inside(self.defaultsButton, touch.x, touch.y) then
        self:defaultBinds(); self:saveBinds()
        if gameAudioMenuClick then gameAudioMenuClick() end
    elseif inside(self.keysBack, touch.x, touch.y) then
        menu.screen = "options"
        if gameAudioMenuClick then gameAudioMenuClick() end
    end
    return true
end

------------------------------------------------
-- MENU GLOWNE: mniejsze przyciski + WYJSCIE
------------------------------------------------
local MENU_TOP, MENU_STEP, MENU_H = 1192, 102, 86

function PI:layoutMainMenu(m)
    if not m.startButton then return end
    m.exitButton = {x = m.menuX, y = 0, w = 720, h = MENU_H, floatPhase = 3.4}
    local list = {m.startButton, m.continueButton, m.cardsButton, m.filmsButton, m.creatorButton,
        m.optionsButton, m.achievementsButton, m.creditsButton, m.freeFightButton, m.exitButton}
    for i, b in ipairs(list) do
        b.h = MENU_H
        b.y = MENU_TOP - (i - 1) * MENU_STEP
    end
end

------------------------------------------------
-- PODPIECIE
------------------------------------------------------------------------------------------------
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

    -- KARTY: przytrzymanie LPM nie otwiera opisu (robi to PPM)
    local origHold = CardBrowserScreen.updateHeroHold
    CardBrowserScreen.updateHeroHold = function(scr, ...)
        if not PI.allowHold then return end
        return origHold(scr, ...)
    end

    -- MENU GLOWNE: uklad + WYJSCIE
    local origInit = MainMenu.init
    MainMenu.init = function(menu, ...)
        origInit(menu, ...)
        PI:layoutMainMenu(menu)
    end

    MainMenu.fullGameButtonRect = function(menu)
        local b = menu.exitButton or menu.freeFightButton
        local h = b.h * 0.78
        return {x = b.x, y = b.y - b.h * 0.5 - 28 - h * 0.5, w = b.w, h = h}
    end

    local origCredit = MainMenu.drawAuthorCredit
    MainMenu.drawAuthorCredit = function(menu, ...)
        local ff = menu.freeFightButton
        if menu.exitButton then menu.freeFightButton = menu.exitButton end
        local ok, err = pcall(origCredit, menu, ...)
        menu.freeFightButton = ff
        if not ok then error(err, 0) end
    end

    -- podpowiedz WOLNEJ ARENY pod przyciskiem WYJSCIE (zeby go nie zaslaniala)
    local origFree = MainMenu.drawFreeFightButton
    MainMenu.drawFreeFightButton = function(menu, ...)
        local hint = menu.freeFightHint or 0
        menu.freeFightHint = 0
        origFree(menu, ...)
        menu.freeFightHint = hint
        if hint > 0 and menu.exitButton then
            menu.freeFightHint = hint - (DeltaTime or 0)
            local b = menu.exitButton
            local en = Localization.currentLanguage == "EN"
            pushStyle(); font(menu.fontName); textMode(CENTER); fill(255, 220, 40); fontSize(30)
            text(en and "DEFEAT BOLO IN THE STORY TO UNLOCK" or "POKONAJ BOLO W FABULE, ABY ODBLOKOWAC", b.x, b.y - b.h * 0.5 - 26)
            popStyle()
        end
    end

    local origMain = MainMenu.drawMain
    MainMenu.drawMain = function(menu, ...)
        origMain(menu, ...)
        if menu.exitButton and not menu.achievementView then
            menu:drawButton(menu.exitButton, Localization.currentLanguage == "EN" and "EXIT" or "WYJSCIE", true)
        end
    end

    local origMenuDraw = MainMenu.draw
    MainMenu.draw = function(menu, ...)
        if menu.screen == "pc_keys" then
            clearScreenBlack()
            menu:drawBackgroundPixels()
            PI:drawKeys(menu)
            return
        end
        return origMenuDraw(menu, ...)
    end

    local origOpt = MainMenu.drawOptions
    MainMenu.drawOptions = function(menu, ...)
        local r = origOpt(menu, ...)
        PI:drawOptions(menu)
        return r
    end

    local origTouched = MainMenu.touched
    MainMenu.touched = function(menu, touch, ...)
        if menu.screen == "pc_keys" then return PI:touchKeys(menu, touch) end
        if menu.screen == "options" and PI:touchOptions(menu, touch) then return true end
        if menu.screen == "main" and not menu.achievementView and menu.exitButton and touch.state == BEGAN
            and inside(menu.exitButton, touch.x, touch.y) then
            if gameAudioMenuClick then gameAudioMenuClick() end
            love.event.quit()
            return true
        end
        return origTouched(menu, touch, ...)
    end

    self:loadSettings()
end

PI:install()
