-- license.lua | 2026-12-14
-- KierO by Tomasz Ortyl
-- LOVE PORT | 14 dni pelnej wersji od pierwszego uruchomienia, potem jednorazowy zakup
-- "full_version" w Google Play (KierOBilling.java). Dane uzytkownika zostaja zawsze.
-- Stan: license.json w katalogu zapisu (first = pierwsze uruchomienie, last = najpozniejsza
-- widziana data, zeby cofniecie zegara nie wydluzalo proby, owned = kupione).
-- Java zapisuje wynik platnosci do billing.txt (owned, status, price, seq).

local json = require("json")
local lg = love.graphics
local lfs = love.filesystem

local L = {}
local TRIAL_DAYS = 14
local FILE = "license.json"
local android = love.system.getOS() == "Android"

local state = { first = nil, last = nil, owned = false }
local billing = { status = "idle", price = "", seq = -1 }
local pollClock = 0
L.visible = false      -- ekran zakupu na wierzchu
L.closable = true      -- w okresie probnym mozna zamknac
L.codeEntry = false    -- wpisywanie kodu dostepu (dla recenzentow Google Play)
local codeError = nil
-- kod dostepu dla recenzentow Google Play (w aplikacji tylko skrot SHA-256)
local REVIEW_CODE_SHA256 = "4bf24228faca7bc7c0f8b05b1dee28867d20815a2fe444c9747f25435e5a94b4"

local function checkCode(text)
    local code = (text or ""):gsub("%s+", ""):upper()
    local hex = love.data.encode("string", "hex", love.data.hash("sha256", code))
    return hex == REVIEW_CODE_SHA256
end

local function save()
    lfs.write(FILE, json.encode(state))
end

local function request(cmd)
    if not android then return false end
    local dir = lfs.getSaveDirectory()
    local ok = pcall(love.system.openURL, "kiero://billing/" .. cmd .. "?dir=" .. dir)
    return ok
end

function L.load()
    local raw = lfs.read(FILE)
    if raw then
        local ok, t = pcall(json.decode, raw)
        if ok and type(t) == "table" then state = t end
    end
    local now = os.time()
    -- test na komputerze: KIERO_TRIAL_USED=15 (tyle dni proby juz minelo)
    local used = tonumber(os.getenv("KIERO_TRIAL_USED") or "")
    if used then state = { first = now - used * 86400, last = now, owned = false } end
    if not state.first then state.first = now end
    state.last = math.max(state.last or now, now)
    save()
    request("init")
end

function L.owned() return state.owned == true end

function L.daysLeft()
    local now = math.max(os.time(), state.last or 0)
    local used = math.floor((now - state.first) / 86400)
    return math.max(0, TRIAL_DAYS - used)
end

function L.expired() return not L.owned() and L.daysLeft() <= 0 end

-- tłumaczenia z Lang.lua (projekt Codea); przed jego wczytaniem po polsku
local function tr(s) return T and T(s) or s end
local function trp(n, one, few, many)
    if TP then return TP(n, one, few, many) end
    return string.format(n == 1 and one or many, n)
end

-- napis na przycisku w Profilu
function L.label()
    local n = L.daysLeft()
    if n <= 0 then return tr("Kup pełną wersję") end
    return trp(n, "Pełna wersja · próba: %d dzień", "Pełna wersja · próba: %d dni", "Pełna wersja · próba: %d dni")
end

-- tekst pod logo na ekranie startowym
function L.splashNote()
    if L.owned() then return nil end
    local n = L.daysLeft()
    if n <= 0 then return tr("Okres próbny minął") end
    return trp(n, "Wersja próbna · został %d dzień", "Wersja próbna · zostały %d dni", "Wersja próbna · zostało %d dni")
end

function L.open()
    L.visible = true
    L.closable = not L.expired()
    request("init")
end

local function poll()
    if not android then return end
    local text = lfs.read("billing.txt")
    if not text then return end
    local seq = tonumber(text:match("seq=(%d+)") or "") or 0
    if seq == billing.seq then return end
    billing.seq = seq
    billing.status = text:match("status=([%w_]+)") or billing.status
    billing.price = text:match("price=([^\n]*)") or billing.price
    billing.lang = text:match("lang=([%a]+)") or billing.lang
    billing.country = text:match("country=([%a]+)") or billing.country
    if text:match("owned=1") and not state.owned then
        state.owned = true
        save()
    end
end

function L.update(dt)
    pollClock = pollClock + (dt or 0)
    if pollClock >= 0.25 then
        pollClock = 0
        poll()
        -- najpozniejsza widziana data (raz na minute)
        local now = os.time()
        if now > (state.last or 0) + 60 then state.last = now save() end
    end
    if state.owned then L.visible = false end
    if L.expired() then L.visible = true L.closable = false end
end

-- Język telefonu (z Javy przez billing.txt); test na komputerze: KIERO_SYS_LANG=de
function L.systemLanguage()
    local env = os.getenv("KIERO_SYS_LANG")
    if env and env ~= "" then return env:lower() end
    if not billing.lang then poll() end
    return billing.lang and billing.lang:lower() or nil
end
function L.price() return billing.price or "" end
function L.blocking() return L.visible end
function L.editing() return L.visible and L.codeEntry end

------------------------------------------------------------------------
-- EKRAN ZAKUPU
------------------------------------------------------------------------
local fonts = {}
local function font(kind, px)
    px = math.max(8, math.floor(px + 0.5))
    local key = kind .. px
    if not fonts[key] then
        fonts[key] = lg.newFont(kind == "bold" and "fonts/Heros-Bold.otf" or "fonts/Heros-Regular.otf", px)
        fonts[key]:setFallbacks(lg.newFont(kind == "bold" and "fonts/Symbols-Bold.ttf" or "fonts/Symbols-Regular.ttf", px))
    end
    return fonts[key]
end

local logo
local buttons = {}

local function statusText()
    local s = billing.status
    if not android then return tr("Zakup działa w aplikacji na Androidzie.") end
    if s == "buying" then return tr("Łączenie z Google Play…")
    elseif s == "pending" then return tr("Płatność oczekuje na potwierdzenie.")
    elseif s == "cancel" then return tr("Zakup anulowany.")
    elseif s == "error" then return tr("Nie udało się. Sprawdź internet i spróbuj ponownie.")
    elseif s == "unavailable" then return tr("Google Play jest niedostępne. Spróbuj później.")
    elseif s == "notfound" then return tr("Nie znaleziono zakupu na tym koncie Google.")
    end
    return nil
end

local function wrapCenter(f, text, x, y, w, color)
    lg.setFont(f)
    lg.setColor(color)
    local _, lines = f:getWrap(text, w)
    for i, l in ipairs(lines) do
        lg.print(l, math.floor(x + (w - f:getWidth(l)) / 2 + 0.5), math.floor(y + (i - 1) * f:getHeight() * 1.15 + 0.5))
    end
    return #lines * f:getHeight() * 1.15
end

function L.draw(W, H, safeTop, safeBottom)
    if not L.visible then return end
    lg.push("all")
    lg.origin()
    -- tlo jak w aplikacji
    local n = 80
    for i = 0, n - 1 do
        local k = i / (n - 1)
        lg.setColor((117 + 46 * k) / 255, (54 + 5 * k) / 255, (211 + 8 * k) / 255, 1)
        lg.rectangle("fill", 0, H - (i + 1) * H / n, W, H / n + 1)
    end
    local u = math.min(W / 390, H / 780) -- jednostka jak w KierO
    local cx, cw = 18 * u + (W - 390 * u) / 2, 354 * u
    buttons = {}

    if not logo then
        logo = lg.newImage("splash_logo.png", { mipmaps = true })
        logo:setMipmapFilter("linear")
    end
    local lw = cw * 0.62
    local sc = lw / logo:getWidth()
    local y = (safeTop or 0) + H * 0.16
    lg.setColor(1, 1, 1, 1)
    lg.draw(logo, (W - lw) / 2, y, 0, sc, sc)
    y = y + logo:getHeight() * sc + 44 * u

    local expired = L.expired()
    local title = tr(expired and "Okres próbny minął" or "Pełna wersja KierO")
    y = y + wrapCenter(font("bold", 24 * u), title, cx, y, cw, { 1, 1, 1, 1 }) + 14 * u
    local body
    if expired then
        body = tr("Twoje trasy, rozliczenia, notatki i dokumenty są bezpiecznie zapisane.") .. " "
            .. tr("Kup pełną wersję, aby dalej korzystać z KierO.")
    else
        local d = L.daysLeft()
        body = trp(d, "Masz jeszcze %d dzień pełnej wersji za darmo.", "Masz jeszcze %d dni pełnej wersji za darmo.", "Masz jeszcze %d dni pełnej wersji za darmo.")
            .. " " .. tr("Jednorazowy zakup – bez abonamentu, na zawsze.")
    end
    y = y + wrapCenter(font("regular", 15 * u), body, cx + 8 * u, y, cw - 16 * u, { 0.92, 0.9, 1, 0.92 }) + 34 * u

    if L.codeEntry then
        -- pole kodu dostepu (wysoko, nad klawiatura)
        f = nil
        local ih = 52 * u
        lg.setColor(24 / 255, 33 / 255, 50 / 255, 1)
        lg.rectangle("fill", cx, y, cw, ih, 12 * u, 12 * u, 24)
        local fi = font("bold", 18 * u)
        lg.setFont(fi)
        local typed = keyboard.text or ""
        local shown = typed ~= "" and typed or tr("Wpisz kod")
        lg.setColor(1, 1, 1, typed ~= "" and 1 or 0.45)
        lg.print(shown .. (typed ~= "" and "|" or ""), math.floor(cx + 16 * u), math.floor(y + (ih - fi:getHeight()) / 2 + 0.5))
        buttons[#buttons + 1] = { x = cx, y = y, w = cw, h = ih, action = function() keyboard.show() end }
        y = y + ih + 12 * u
        local half = (cw - 10 * u) / 2
        local bh2 = 48 * u
        local fb = font("bold", 15 * u)
        lg.setFont(fb)
        lg.setColor(24 / 255, 33 / 255, 50 / 255, 0.55)
        lg.rectangle("fill", cx, y, half, bh2, 12 * u, 12 * u, 24)
        lg.setColor(21 / 255, 142 / 255, 242 / 255, 1)
        lg.rectangle("fill", cx + half + 10 * u, y, half, bh2, 12 * u, 12 * u, 24)
        lg.setColor(1, 1, 1, 1)
        local ty = math.floor(y + (bh2 - fb:getHeight()) / 2 + 0.5)
        lg.print(tr("Anuluj"), math.floor(cx + (half - fb:getWidth(tr("Anuluj"))) / 2), ty)
        lg.print("OK", math.floor(cx + half + 10 * u + (half - fb:getWidth("OK")) / 2), ty)
        buttons[#buttons + 1] = { x = cx, y = y, w = half, h = bh2, action = function()
            L.codeEntry = false codeError = nil keyboard.hide()
        end }
        buttons[#buttons + 1] = { x = cx + half + 10 * u, y = y, w = half, h = bh2, action = function()
            if checkCode(keyboard.text) then
                state.owned = true
                save()
                L.codeEntry = false codeError = nil
                keyboard.hide()
                L.visible = false
            else
                codeError = tr("Nieprawidłowy kod.")
            end
        end }
        y = y + bh2 + 14 * u
        if codeError then wrapCenter(font("regular", 13 * u), codeError, cx, y, cw, { 1, 0.85, 0.85, 1 }) end
        lg.pop()
        return
    end

    -- przycisk Kup
    local bh = 54 * u
    local price = billing.price ~= "" and (" · " .. billing.price) or ""
    lg.setColor(21 / 255, 142 / 255, 242 / 255, 1)
    lg.rectangle("fill", cx, y, cw, bh, 12 * u, 12 * u, 24)
    local f = font("bold", 17 * u)
    lg.setFont(f)
    lg.setColor(1, 1, 1, 1)
    local t = tr("Kup pełną wersję") .. price
    lg.print(t, math.floor(cx + (cw - f:getWidth(t)) / 2 + 0.5), math.floor(y + (bh - f:getHeight()) / 2 + 0.5))
    buttons[#buttons + 1] = { x = cx, y = y, w = cw, h = bh, action = function()
        billing.status = "buying"
        if not request("buy") then billing.status = "error" end
    end }
    y = y + bh + 12 * u

    -- przywroc zakup
    local rh = 44 * u
    lg.setColor(24 / 255, 33 / 255, 50 / 255, 0.55)
    lg.rectangle("fill", cx, y, cw, rh, 12 * u, 12 * u, 24)
    f = font("bold", 14 * u)
    lg.setFont(f)
    lg.setColor(1, 1, 1, 0.9)
    t = tr("Przywróć zakup")
    lg.print(t, math.floor(cx + (cw - f:getWidth(t)) / 2 + 0.5), math.floor(y + (rh - f:getHeight()) / 2 + 0.5))
    buttons[#buttons + 1] = { x = cx, y = y, w = cw, h = rh, action = function()
        billing.status = "buying"
        if not request("restore") then billing.status = "error" end
    end }
    y = y + rh + 18 * u

    local st = statusText()
    if st then y = y + wrapCenter(font("regular", 13 * u), st, cx, y, cw, { 1, 1, 1, 0.8 }) + 10 * u end

    -- kod dostepu (np. dla recenzentow Google Play)
    f = font("regular", 14 * u)
    lg.setFont(f)
    lg.setColor(1, 1, 1, 0.75)
    t = tr("Mam kod dostępu")
    local tw = f:getWidth(t)
    lg.print(t, math.floor((W - tw) / 2 + 0.5), math.floor(y + 0.5))
    lg.rectangle("fill", math.floor((W - tw) / 2 + 0.5), math.floor(y + f:getHeight() + 1), tw, math.max(1, u))
    buttons[#buttons + 1] = { x = cx, y = y - 10 * u, w = cw, h = f:getHeight() + 20 * u, action = function()
        L.codeEntry = true
        codeError = nil
        keyboard.text = ""
        keyboard.show()
    end }

    -- zamknij (tylko w okresie probnym)
    if L.closable and not expired then
        local zh = 44 * u
        local zy = H - (safeBottom or 0) - zh - 24 * u
        f = font("bold", 15 * u)
        lg.setFont(f)
        lg.setColor(1, 1, 1, 0.85)
        t = tr("Nie teraz")
        lg.print(t, math.floor((W - f:getWidth(t)) / 2 + 0.5), math.floor(zy + (zh - f:getHeight()) / 2 + 0.5))
        buttons[#buttons + 1] = { x = cx, y = zy, w = cw, h = zh, action = function() L.visible = false end }
    end
    lg.pop()
end

-- dotyk w pikselach ekranu (lewy gorny rog)
function L.touch(x, y, state)
    if state ~= ENDED then return end
    for _, b in ipairs(buttons) do
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
            b.action()
            return
        end
    end
end

return L
