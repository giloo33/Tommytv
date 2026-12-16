-- testdriver.lua | 2026-12-14
-- KierO by Tomasz Ortyl
-- LOVE PORT | tylko testy na komputerze: KIERO_SCRIPT="tap x y; wait n; shot plik.png; type tekst; quit"
-- (wspolrzedne x y w punktach projektu 390 x 844, licz od lewego dolnego rogu jak w Codea)
local T = {}
local steps, i, waitFrames = {}, 1, 0
for cmd in (os.getenv("KIERO_SCRIPT") or ""):gmatch("[^;]+") do steps[#steps + 1] = cmd:match("^%s*(.-)%s*$") end
local function toScreen(x, y)
    local W, H = CODEA.PW, CODEA.PH
    local s = math.min(W / 390, H / 780)
    local dh = math.min(844, H / s)
    local left, bottom = (W - 390 * s) / 2, (H - dh * s) / 2
    return left + x * s, H - (bottom + y * s)
end
function T.step()
    if waitFrames > 0 then waitFrames = waitFrames - 1 return end
    local cmd = steps[i]
    if not cmd then return end
    i = i + 1
    local op, rest = cmd:match("^(%S+)%s*(.*)$")
    if op == "tap" then
        local x, y = rest:match("([%d%.%-]+)%s+([%d%.%-]+)")
        local sx, sy = toScreen(tonumber(x), tonumber(y))
        love.touchpressed("t", sx, sy) love.touchreleased("t", sx, sy)
        waitFrames = 3
    elseif op == "swipe" then
        -- swipe x y1 y2: przesuniecie palcem w pionie (w krokach)
        local x, y1, y2 = rest:match("([%d%.%-]+)%s+([%d%.%-]+)%s+([%d%.%-]+)")
        x, y1, y2 = tonumber(x), tonumber(y1), tonumber(y2)
        local sx, sy = toScreen(x, y1)
        love.touchpressed("t", sx, sy)
        for k = 1, 6 do
            local mx, my = toScreen(x, y1 + (y2 - y1) * k / 6)
            love.touchmoved("t", mx, my)
        end
        local ex, ey = toScreen(x, y2)
        love.touchreleased("t", ex, ey)
        waitFrames = 3
    elseif op == "hswipe" then
        -- hswipe y x1 x2: przesuniecie palcem w poziomie
        local y, x1, x2 = rest:match("([%d%.%-]+)%s+([%d%.%-]+)%s+([%d%.%-]+)")
        y, x1, x2 = tonumber(y), tonumber(x1), tonumber(x2)
        local sx, sy = toScreen(x1, y)
        love.touchpressed("t", sx, sy)
        for k = 1, 6 do
            local mx, my = toScreen(x1 + (x2 - x1) * k / 6, y)
            love.touchmoved("t", mx, my)
        end
        local ex, ey = toScreen(x2, y)
        love.touchreleased("t", ex, ey)
        waitFrames = 3
    elseif op == "down" or op == "move" or op == "up" then
        -- down/move/up x y: przytrzymanie i przeciaganie palcem (np. przesuwanie kafelkow)
        local x, y = rest:match("([%d%.%-]+)%s+([%d%.%-]+)")
        local sx, sy = toScreen(tonumber(x), tonumber(y))
        if op == "down" then love.touchpressed("t", sx, sy)
        elseif op == "move" then love.touchmoved("t", sx, sy)
        else love.touchreleased("t", sx, sy) end
        waitFrames = 2
    elseif op == "wait" then waitFrames = tonumber(rest) or 10
    elseif op == "shot" then love.graphics.captureScreenshot(rest) waitFrames = 3
    elseif op == "type" then love.textinput(rest)
    elseif op == "key" then love.keypressed(rest)
    elseif op == "quit" then love.event.quit()
    end
end
return T
