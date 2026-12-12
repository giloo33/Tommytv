<!-- PLAN_DEMO.md | 2026-12-12 -->
<!-- Hooligan Numer Jeden by Tomasz Ortyl -->

# Plan: darmowe demo + zakup pełnej gry (Android, potem iPad)

Status: **zaakceptowany kierunek, jeszcze nie wdrażany.**

## Model
- Jedna aplikacja w Google Play, **darmowa**.
- Demo = **areny 1 i 2**; potem jednorazowy zakup w aplikacji „Pełna gra” (14,99 zł / 3,99 USD).
- **Postęp zostaje** – po zakupie gra toczy się dalej bez reinstalacji.

## Zawartość demo
| Element | W demo |
|---|---|
| Intro fabularne | pełne |
| Mapa świata | cała widoczna, pola za areną 2 z kłódką |
| Areny | 1 i 2 (pełne) |
| Wybór drużyny, ulepszenia, karty po arenach | tak |
| Filmiki | odblokowane na arenach 1–2 |
| CARDS | cała galeria (odkryte + rewersy) |
| Osiągnięcia | widoczne wszystkie, zdobywalne te z demo |
| Wolna Arena | zablokowana (jak teraz) |
| Opcje / języki | pełne |
| Przegrana w demo | bez limitu prób, jak w pełnej grze |

## Kiedy pokazać zakup
1. Po wygraniu areny 2 – ekran końca demo („Ekipa dopiero się rozkręca…”, przyciski: ODBLOKUJ PEŁNĄ GRĘ / WRÓĆ DO MENU).
2. Dotknięcie zablokowanego pola na mapie – ten sam ekran.
3. Przycisk **PEŁNA WERSJA** w menu (znika po zakupie).
Nigdy w trakcie walki ani przy starcie gry.

## Technika (Android)
- Google Play Billing w silniku LÖVE (moduł Java + most do Lua), produkt jednorazowy.
- Automatyczne przywracanie zakupu przy starcie (reinstalacja / nowy telefon).
- Zakup zapamiętany lokalnie → gra działa offline.
- Test zakupu: tester licencji w konsoli (zakup bez pobierania pieniędzy).

## Konsola Play
- Cena aplikacji → **bezpłatna** (uwaga: z darmowej nie da się wrócić na płatną).
- Produkt w aplikacji „Pełna gra” 14,99 zł.
- Ankieta treści: zakupy cyfrowe = tak; opis sklepu: „darmowe demo, pełna gra w aplikacji”.

## Do ustalenia później
- Tekst ekranu końca demo (PL/EN).
- iPad: osobny mechanizm (Apple), po Androidzie.
