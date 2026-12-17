-- splash.lua | 2026-12-14
-- KierO by Tomasz Ortyl
-- LOVE PORT | ekran startowy: tlo jak w aplikacji, logo KIERO na srodku, pod nim
-- delikatny napis "by Kreatywny Tomek"; potem przenikanie do aplikacji.
-- Logo: splash_logo.png (bialy znak na przezroczystym tle; wieksza wersja = ostrzejsza).

local lg = love.graphics
local S = {}

local FADE_IN, HOLD, FADE_OUT = 0.6, 1.4, 0.6
local logo, font, fontPx
local t = 0
S.active = true

local function smooth(x)
    x = math.max(0, math.min(1, x))
    return x * x * (3 - 2 * x)
end

function S.load()
    -- Bezpiecznie: niektore telefony nie obsluguja mipmap/formatow – wtedy prostsze ladowanie albo brak logo.
    local ok, img = pcall(lg.newImage, "splash_logo.png", { mipmaps = true })
    if ok then
        logo = img
        pcall(logo.setMipmapFilter, logo, "linear")
    else
        ok, img = pcall(lg.newImage, "splash_logo.png")
        logo = ok and img or nil
    end
    if logo then logo:setFilter("linear", "linear") end
end

function S.update(dt)
    if not S.active then return end
    t = t + math.min(dt, 1 / 20)
    if t >= FADE_IN + HOLD + FADE_OUT then S.active = false end
end

-- true = aplikacja ma juz byc rysowana pod spodem (przenikanie)
function S.showApp()
    return t >= FADE_IN + HOLD
end

local function background(W, H, alpha)
    -- ten sam gradient co tlo KierO (dol 117,54,211 -> gora 163,59,219)
    local n = 80
    for i = 0, n - 1 do
        local k = i / (n - 1)
        lg.setColor((117 + 46 * k) / 255, (54 + 5 * k) / 255, (211 + 8 * k) / 255, alpha)
        lg.rectangle("fill", 0, H - (i + 1) * H / n, W, H / n + 1)
    end
end

function S.draw(W, H)
    local out = 1 - smooth((t - FADE_IN - HOLD) / FADE_OUT)
    if out <= 0 then return end
    lg.push("all")
    lg.origin()
    -- tlo znika razem z logo, odslaniajac aplikacje
    background(W, H, out)

    -- logo: 70% szerokosci ekranu, srodek ekranu
    local lw = math.min(W * 0.70, H * 0.9)
    local sc = logo and lw / logo:getWidth() or 1
    local lh = logo and logo:getHeight() * sc or H * 0.08
    local ease = smooth(t / FADE_IN)
    local a = ease * out
    local lift = (1 - ease) * H * 0.012
    local lx, ly = (W - lw) / 2, (H - lh) / 2 - H * 0.02 + lift
    lg.setColor(1, 1, 1, a)
    if logo then lg.draw(logo, lx, ly, 0, sc, sc) end

    -- podpis pod logo
    local px = math.max(12, math.floor(W * 0.040 + 0.5))
    if fontPx ~= px then
        font = lg.newFont("fonts/Heros-Regular.otf", px)
        fontPx = px
    end
    lg.setFont(font)
    local text = "by Kreatywny Tomek"
    local ta = smooth((t - FADE_IN * 0.5) / FADE_IN) * out * 0.62
    lg.setColor(1, 1, 1, ta)
    local ty = math.floor(ly + lh + H * 0.03 + 0.5)
    lg.print(text, math.floor((W - font:getWidth(text)) / 2 + 0.5), ty)
    -- okres probny (LOVE_LICENSE z license.lua)
    local note = LOVE_LICENSE and LOVE_LICENSE.splashNote()
    if note then
        lg.setColor(1, 1, 1, ta * 0.85)
        lg.print(note, math.floor((W - font:getWidth(note)) / 2 + 0.5), math.floor(ty + font:getHeight() * 1.6))
    end
    lg.pop()
end

return S
