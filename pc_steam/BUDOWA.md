# Hooligan Number One – wersja PC (Windows / Steam)

Gra działa na silniku LÖVE 11.5 przez warstwę zgodności z Codea (`codea.lua`).

## Pliki w tym folderze
- `main.lua` – start gry, mysz = dotyk (tylko lewy przycisk), Alt+Enter / F11 = pełny ekran
- `conf.lua` – okno 1600x900, start na pełnym ekranie (desktop), ikona okna `icon.png`
- `codea.lua` – warstwa zgodności Codea → LÖVE
- `order.lua` – kolejność ładowania kart Codea (na końcu PCInput.lua)
- `PCInput.lua` – sterowanie PC (kopiować do `project/`): PPM, kółko, klawisze, numery na kartach, przełączniki w OPCJACH

## Sterowanie PC (V3)
- LPM = palec; PPM = podgląd karty w walce / anulowanie przeciągania / opis karty w KARTACH (przytrzymanie LPM tam wyłączone); najechanie unosi kartę; kółko = strzałki list
- Klawisze do zmiany w OPCJE > KLAWISZE (zapis `pc_keys`): karty 1–7, taktyka Q/W/E, pauza Spacja, talia D, dalej Spacja; zajęty klawisz zamienia się miejscami
- Stałe: ESC = pauza / POMIŃ / WRÓĆ, Enter = DALEJ / OK, F11 / Alt+Enter = pełny ekran
- Menu główne: przyciski niższe (86 px, co 102 px) + WYJŚCIE na dole; PEŁNA WERSJA / podpis pod WYJŚCIE
- OPCJE: PEŁNY EKRAN, KLAWISZE (zapis `pc_fullscreen`)

## Składanie paczki
1. Folder `game/`: main/conf/codea/order.lua + `icon.png` + `project/` (z PCInput.lua) (wszystkie karty .lua i grafiki/dźwięki z projektu Codea, na to nadpisane pliki z `codea_ipad/`).
2. W `project/DeveloperScreen.lua`: `DEMO_FILM_TEST = false`.
3. `cd game && zip -9 -r ../game.love .`
4. LÖVE 11.5 win64 (github.com/love2d/love/releases): `cat love.exe game.love > HooliganNumberOne.exe`
5. Obok exe: SDL2.dll, OpenAL32.dll, love.dll, lua51.dll, mpg123.dll, msvcp120.dll, msvcr120.dll, license.txt.
