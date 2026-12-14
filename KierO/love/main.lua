-- main.lua | 2026-12-14
-- KierO by Tomasz Ortyl
-- LOVE PORT | uruchamia projekt Codea Modern (project/Main.lua) w LOVE 11.5:
-- warstwa codea_modern.lua + most do Androida bridge.lua.

local C = require("codea_modern")
local B = require("bridge")
local splash = require("splash")
local license = require("license")
LOVE_LICENSE = license
LOVE_BRIDGE = B

local lg = love.graphics

-- Lua 5.4 -> LuaJIT: operator | na stalych (LEFT | TOP) zamieniany na bit.bor
local function translate54(src)
    return (src:gsub("([%u][%w_]*)%s*|%s*([%u][%w_]*)", "bit.bor(%1,%2)"))
end

-- Zakładki projektu Codea (Lang.lua, Lang_*.lua, PdfFont.lua...), na końcu Main.lua.
local function loadProject()
    local names = {}
    for _, name in ipairs(love.filesystem.getDirectoryItems("project")) do
        if name:match("%.lua$") and name ~= "Main.lua" then names[#names + 1] = name end
    end
    table.sort(names)
    names[#names + 1] = "Main.lua"
    for _, name in ipairs(names) do
        local src = assert(love.filesystem.read("project/" .. name), "Brak project/" .. name)
        local chunk = assert(loadstring(translate54(src), "@" .. name))
        chunk()
    end
end

local lastInput = 0
local function poke() lastInput = love.timer.getTime() end

function love.load()
    lg.setDefaultFilter("linear", "linear")
    local pw, ph = lg.getPixelDimensions()
    C.resize(pw, ph)
    C.updateSafeArea()
    love.keyboard.setKeyRepeat(true)
    love.keyboard.setTextInput(false)
    C.loadStore()
    B.init()
    license.load()
    splash.load()
    loadProject()
    if setup then setup() end
    poke()
end

function love.resize()
    local pw, ph = lg.getPixelDimensions()
    C.resize(pw, ph)
    C.updateSafeArea()
    poke()
end

local driver = os.getenv("KIERO_SCRIPT") and require("testdriver")
function love.update(dt)
    splash.update(dt)
    license.update(dt)
    B.update()
    if driver then driver.step() poke() end
end

function love.draw()
    if splash.active and not splash.showApp() then
        splash.draw(C.PW, C.PH)
        return
    end
    C.updateSafeArea()
    C.beginFrame()
    if license.blocking() then
        if keyboard.visible and not license.editing() then keyboard.hide() end
        license.draw(C.PW, C.PH, viewer.safeArea.top, viewer.safeArea.bottom)
    elseif draw then
        draw()
    end
    if splash.active then splash.draw(C.PW, C.PH) end
end

-- DOTYK (na Androidzie dotyk przychodzi tez jako mysz: pomijamy istouch)
local mouseDown = false
local touch = C.touch
C.touch = function(id, x, y, state)
    if splash.active then return end
    if license.blocking() then license.touch(x, y, state) return end
    touch(id, x, y, state)
end
function love.touchpressed(id, x, y) poke() C.touch(tostring(id), x, y, BEGAN) end
function love.touchmoved(id, x, y) poke() C.touch(tostring(id), x, y, MOVING) end
function love.touchreleased(id, x, y) poke() C.touch(tostring(id), x, y, ENDED) end
function love.mousepressed(x, y, b, istouch)
    if istouch or b ~= 1 then return end
    poke() mouseDown = true
    C.touch("mouse", x, y, BEGAN)
end
function love.mousemoved(x, y, dx, dy, istouch)
    if istouch or not mouseDown then return end
    poke() C.touch("mouse", x, y, MOVING)
end
function love.mousereleased(x, y, b, istouch)
    if istouch or b ~= 1 or not mouseDown then return end
    poke() mouseDown = false
    C.touch("mouse", x, y, ENDED)
end
function love.wheelmoved() poke() end

function love.textinput(t) poke() C.textinput(t) end
function love.keypressed(key) poke() C.keypressed(key) end

-- zapis przy wyjsciu do tla / zamknieciu
function love.focus(f) poke() if not f then C.flushIfDirty() end end
function love.visible(v) poke() if not v then C.flushIfDirty() end end
function love.quit() C.flushIfDirty() return false end

-- Petla oszczedzajaca baterie: po 2 s bez dotyku ok. 10 klatek/s.
function love.run()
    if love.load then love.load(love.arg.parseGameArguments(arg), arg) end
    if love.timer then love.timer.step() end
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
        local dt = love.timer and love.timer.step() or 0
        if love.update then love.update(dt) end
        if lg and lg.isActive() then
            lg.origin()
            lg.clear(lg.getBackgroundColor())
            if love.draw then love.draw() end
            lg.present()
        end
        local idle = love.timer.getTime() - lastInput > 2 and not B.busy() and not keyboard.visible
            and not splash.active
        love.timer.sleep(idle and 0.09 or 0.001)
    end
end
