-- main.lua | 2026-12-21
-- PC V2 | sterowanie PC: PPM, kolko, klawisze -> PCInput.lua; napisy przyciskow -> C.onText
-- PC V1 | Windows/Steam: bez licznika FPS, tylko lewy przycisk myszy, Alt+Enter / F11 = pelny ekran
-- Hooligan Numer Jeden by Tomasz Ortyl
-- LOVE PORT | start gry: pliki Codea w kolejnosci z Info.plist, setup(), draw(), dotyk, pauza
-- LOVE V31 | limit 60 klatek (ekrany 90/120 Hz przyspieszaly logike liczona na klatke), wiekszy licznik FPS

io.stdout:setvbuf("no")
local C = require("codea")
local lg = love.graphics

-- kolejnosc plikow jak w Codea (Info.plist "Buffer Order")
local ORDER = require("order")

local started, setupDone = false, false
local t0
local TEST = {}   -- automatyczne testy (zrzuty) tylko na komputerze
TRACE = os.getenv("CODEA_TRACE") ~= nil

-- w testach na komputerze blad konczy gre (zamiast niebieskiego ekranu)
if os.getenv("CODEA_TEST") then
    function love.errorhandler(msg)
        print("BLAD KRYTYCZNY: " .. tostring(msg) .. "\n" .. debug.traceback())
        return nil
    end
end

local function guard(f, ...)
    local ok, err = xpcall(f, debug.traceback, ...)
    if not ok then C.reportError(err) end
    return ok
end

local function computeScale()
    local pw, ph = lg.getPixelDimensions()
    local s
    if love.system.getOS() == "Android" or love.system.getOS() == "iOS" then
        s = love.window.getDPIScale()
    else
        s = tonumber(os.getenv("CODEA_SCALE") or "") or 2
    end
    if not s or s <= 0 then s = 1 end
    C.resize(pw, ph, s)
end

-- PC: pomocnicze funkcje dla PCInput.lua (karta gry)
PC_RESCALE = function() computeScale() end
PC_TOUCH = function(id, cx, cy, state) C.touch(id, cx * C.S, C.PH - cy * C.S, state) end
PC_MOUSE_CODEA = function() local x, y = love.mouse.getPosition(); return x / C.S, (C.PH - y) / C.S end
C.onText = function(s, x, y) if PCInput then PCInput:onText(s, x, y) end end

function love.load(args)
    love.filesystem.setIdentity(os.getenv("CODEA_SIM") and "HooliganSim" or "HooliganNumberOne")
    computeScale()
    C.indexAssets()
    C.loadData()
    C.showFps = os.getenv("CODEA_TEST") ~= nil  -- licznik FPS tylko w testach
    if not love.audio or not pcall(function() love.audio.setVolume(1) end) then C.audioOK = false end
    for _, a in ipairs(args or {}) do
        local k, v = a:match("^%-%-(%w+)=(.*)$")
        if k then TEST[k] = v end
    end
    t0 = love.timer.getTime()
    ElapsedTime, DeltaTime = 0, 1 / 60
    if SIM then
        local noop = function() end
        for _, n in ipairs({"background","rect","ellipse","line","point","sprite","text","clip","noClip"}) do _G[n] = noop end
        local sc = setContext
        setContext = function() end
        local m0 = mesh
        mesh = function(...) local m = m0(...); rawset(m, "draw", noop); return m end
    end
    for _, name in ipairs(ORDER) do
        local path = C.dir .. "/" .. name
        if TRACE then print("load", name) end
        local chunk, err = love.filesystem.load(path)
        if not chunk then C.reportError(err)
        else guard(chunk) end
    end
    started = true
end

local frames = 0
SIM = os.getenv("CODEA_SIM") ~= nil
SIM_TIME = 0
function love.update(dt)
    if SIM then
        DeltaTime = 1 / 60
        SIM_TIME = SIM_TIME + DeltaTime
        ElapsedTime = SIM_TIME
        return
    end
    DeltaTime = math.min(dt, 0.1)
    ElapsedTime = love.timer.getTime() - t0
end

local function drawErrors()
    if #C.errors == 0 then return end
    lg.origin(); lg.setCanvas(); lg.setScissor()
    lg.setBlendMode("alpha")
    lg.setColor(0, 0, 0, 0.8)
    lg.rectangle("fill", 0, 0, C.PW, math.min(C.PH, 40 + 22 * #C.errors * 6))
    lg.setColor(1, 0.3, 0.3, 1)
    lg.setFont(C.getFont("Helvetica", 18))
    lg.printf(table.concat(C.errors, "\n\n"):sub(1, 3000), 10, 10, C.PW - 20)
    C.dirty = true
end

function love.draw()
    if not started then return end
    C.beginFrame()
    if not setupDone then
        setupDone = true
        if setup then guard(setup) end
    end
    if PCInput then guard(PCInput.frame, PCInput, DeltaTime) end
    local tD = love.timer.getTime()
    if draw then guard(draw) end
    tD = love.timer.getTime() - tD
    C.prof = C.prof or {n = 0, t = 0}
    C.prof.n, C.prof.t = C.prof.n + 1, C.prof.t + tD
    if C.showFps then
        lg.origin(); lg.setCanvas(); lg.setScissor(); lg.setBlendMode("alpha")
        local fs = math.floor(22 * (ContentScaleFactor or 2))
        lg.setColor(0, 0, 0, 0.6); lg.rectangle("fill", 0, 0, fs * 12, fs + 8)
        lg.setColor(1, 1, 0, 1); lg.setFont(C.getFont("VCROSDMono", fs))
        lg.print(string.format("FPS %d  GRA %.1f ms", love.timer.getFPS(), (C.lastMs or 0)), 6, 4)
        C.dirty = true
    end
    if C.prof.n >= 60 then C.lastMs = C.prof.t / C.prof.n * 1000; C.prof.n, C.prof.t = 0, 0 end
    lg.setCanvas(); lg.setScissor(); lg.origin()
    C.dirty = true
    drawErrors()
    C.flushData()
    frames = frames + 1
    if TEST.shots then TEST.step(frames) end
end

function love.resize(w, h) computeScale() end

-- dotyk (telefon) i mysz (komputer)
function love.touchpressed(id, x, y) C.touch(id, x, y, BEGAN) end
function love.touchmoved(id, x, y) C.touch(id, x, y, MOVING) end
function love.touchreleased(id, x, y) C.touch(id, x, y, ENDED) end
local mouseDown = false
PC_MOUSE_DOWN = function() return mouseDown end
PC_MOUSE_RELEASE_SILENT = function() mouseDown = false end
function love.mousepressed(x, y, b, istouch)
    if istouch then return end
    if b == 2 then if PCInput then guard(PCInput.rightDown, PCInput) end; return end
    if b ~= 1 then return end
    mouseDown = true; C.touch("mouse", x, y, BEGAN)
end
function love.mousemoved(x, y, dx, dy, istouch) if istouch or not mouseDown then return end; C.touch("mouse", x, y, MOVING) end
function love.mousereleased(x, y, b, istouch)
    if istouch then return end
    if b == 2 then if PCInput then guard(PCInput.rightUp, PCInput) end; return end
    if b ~= 1 or not mouseDown then return end
    mouseDown = false; C.touch("mouse", x, y, ENDED)
end
function love.wheelmoved(x, y) if PCInput and y ~= 0 then guard(PCInput.wheel, PCInput, y) end end

-- pauza: minimalizacja / powrot (jak appDidPause w wersji Android)
function love.focus(f)
    if not f then
        C.flushData(true)
        if appWillPause then guard(appWillPause) end
    else
        if appDidResume then guard(appDidResume) end
    end
end
function love.visible(v)
    C.pauseAudio(not v)
    if not v then C.flushData(true) end
end
function love.quit() C.flushData(true); return false end

-- PC: Alt+Enter lub F11 = pelny ekran / okno
function love.keypressed(key, scancode, isrepeat)
    local alt = love.keyboard.isDown("lalt") or love.keyboard.isDown("ralt")
    if key == "f11" or ((key == "return" or key == "kpenter") and alt) then
        if PCInput then guard(PCInput.toggleFullscreen, PCInput)
        else love.window.setFullscreen(not love.window.getFullscreen(), "desktop"); computeScale() end
        return
    end
    if isrepeat or not setupDone then return end
    if PCInput then guard(PCInput.key, PCInput, key) end
end

------------------------------------------------------------------------
-- TESTY NA KOMPUTERZE: --shots=plik_scenariusza (zrzuty + dotkniecia)
------------------------------------------------------------------------
function TEST.step(f)
    if not TEST.plan then
        TEST.plan = {}
        for line in love.filesystem.lines(TEST.shots) do
            local fr, cmd, a1, a2 = line:match("^(%d+)%s+(%w+)%s*(%S*)%s*(%S*)")
            if fr then TEST.plan[#TEST.plan + 1] = {tonumber(fr), cmd, a1, a2} end
        end
        TEST.i = 1
    end
    while TEST.plan[TEST.i] and TEST.plan[TEST.i][1] <= f do
        local p = TEST.plan[TEST.i]
        TEST.i = TEST.i + 1
        if p[2] == "shot" then
            lg.captureScreenshot(function(img) img:encode("png", p[3] .. ".png") end)
        elseif p[2] == "tap" then
            local x, y = tonumber(p[3]) * C.S, C.PH - tonumber(p[4]) * C.S
            C.touch("t", x, y, BEGAN); C.touch("t", x, y, ENDED)
        elseif p[2] == "down" or p[2] == "move" or p[2] == "up" then
            local x, y = tonumber(p[3]) * C.S, C.PH - tonumber(p[4]) * C.S
            C.touch("d", x, y, p[2] == "down" and BEGAN or (p[2] == "move" and MOVING or ENDED))
        elseif p[2] == "fps" then
            print(string.format("FPS %d frame %d gra %.1f ms/klatke", love.timer.getFPS(), f, C.lastMs or 0))
        elseif p[2] == "lua" then
            local code = p[3]:gsub("_", " ")
            guard(load(code))
        elseif p[2] == "quit" then
            love.event.quit()
        end
    end
end

-- Codea dziala zawsze w max 60 klatkach na sekunde, a czesc logiki gry liczy
-- sie "na klatke". Ekrany 90/120 Hz przyspieszalyby gre, wiec ograniczamy do 60.
local FRAME = 1 / 60
function love.run()
    if love.load then love.load(love.arg.parseGameArguments(arg), arg) end
    if love.timer then love.timer.step() end
    local nextTime = love.timer.getTime()
    return function()
        if love.event then
            love.event.pump()
            for name, a, b, c, d, e, f in love.event.poll() do
                if name == "quit" then
                    if not love.quit or not love.quit() then return a or 0 end
                end
                love.handlers[name](a, b, c, d, e, f)
            end
        end
        local dt = love.timer.step()
        if love.update then love.update(dt) end
        if love.graphics and love.graphics.isActive() then
            love.graphics.origin()
            love.graphics.clear(love.graphics.getBackgroundColor())
            if love.draw then love.draw() end
            if not SIM then love.graphics.present() end
        end
        if SIM then return end
        nextTime = nextTime + FRAME
        local now = love.timer.getTime()
        if nextTime <= now then
            nextTime = now
        else
            love.timer.sleep(nextTime - now)
        end
    end
end
