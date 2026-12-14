-- conf.lua | 2026-12-14
-- KierO by Tomasz Ortyl
-- LOVE PORT | ustawienia okna: pion, pasek stanu widoczny (bez trybu pelnoekranowego),
-- piksele ekranu bez skalowania DPI (KierO skaluje interfejs sam).

function love.conf(t)
    t.identity = "KierO"
    t.appendidentity = false
    t.version = "11.5"
    t.console = false
    t.externalstorage = false
    t.gammacorrect = false
    local mobile = (love._os == "Android" or love._os == "iOS")
    t.window.title = "KierO"
    t.window.width = tonumber(os.getenv("KIERO_W") or "") or 430
    t.window.height = tonumber(os.getenv("KIERO_H") or "") or 900
    t.window.fullscreen = false
    t.window.resizable = not mobile
    t.window.vsync = 1
    t.window.msaa = mobile and 0 or 4
    t.window.highdpi = true
    t.window.usedpiscale = false
    t.modules.audio = false
    t.modules.sound = false
    t.modules.joystick = false
    t.modules.physics = false
    t.modules.video = false
end
