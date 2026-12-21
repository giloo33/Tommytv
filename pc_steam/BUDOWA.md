# Hooligan Number One – wersja PC (Windows / Steam)

Gra działa na silniku LÖVE 11.5 przez warstwę zgodności z Codea (`codea.lua`).

## Pliki w tym folderze
- `main.lua` – start gry, mysz = dotyk (tylko lewy przycisk), Alt+Enter / F11 = pełny ekran
- `conf.lua` – okno 1600x900, start na pełnym ekranie (desktop), ikona okna `icon.png`
- `codea.lua` – warstwa zgodności Codea → LÖVE
- `order.lua` – kolejność ładowania kart Codea

## Składanie paczki (PC V1)
1. Folder `game/`: powyższe pliki + `icon.png` + `project/` (wszystkie karty .lua i grafiki/dźwięki z projektu Codea, na to nadpisane pliki z `codea_ipad/`).
2. W `project/DeveloperScreen.lua`: `DEMO_FILM_TEST = false`.
3. `cd game && zip -9 -r ../game.love .`
4. LÖVE 11.5 win64 (github.com/love2d/love/releases): `cat love.exe game.love > HooliganNumberOne.exe`
5. Obok exe: SDL2.dll, OpenAL32.dll, love.dll, lua51.dll, mpg123.dll, msvcp120.dll, msvcr120.dll, license.txt.
