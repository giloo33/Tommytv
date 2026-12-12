-- conf.lua | 2026-12-12
-- Hooligan Numer Jeden by Tomasz Ortyl
-- LOVE PORT | ustawienia okna i modulow

function love.conf(t)
    t.identity = "HooliganNumberOne"
    t.version = "11.5"
    t.console = false
    t.externalstorage = false
    t.gammacorrect = false
    t.window.title = "Hooligan Number One"
    t.window.width = tonumber(os.getenv("CODEA_W") or "") or 1600
    t.window.height = tonumber(os.getenv("CODEA_H") or "") or 748
    t.window.fullscreen = (love._os == "Android" or love._os == "iOS")
    t.window.resizable = true
    t.window.vsync = 1
    t.window.msaa = 0
    t.window.highdpi = true
    t.window.usedpiscale = false
    t.modules.joystick = false
    t.modules.physics = false
    t.modules.video = false
end
