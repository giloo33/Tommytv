<!-- PLAN_DEMO.md | 2026-12-12 -->
<!-- Hooligan Numer Jeden by Tomasz Ortyl -->

# Plan: darmowe demo + zakup pełnej gry (Android, potem iPad)

Status: **zaakceptowany kierunek, jeszcze nie wdrażany.**

## Model
- Jedna aplikacja w Google Play, **darmowa**.
- Demo = **kolumny 1 i 2 mapy** (dowolne pola: walka, skarb, zdarzenie, leczenie, ELITE, ZOMO, TEAM); potem jednorazowy zakup w aplikacji „Pełna gra” – **6,99 USD** (PL ok. 27,99–29,99 zł; ewentualna promocja startowa do decyzji).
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

## Filmik „Koniec demo” (nagrania: Tomek, PL + EN)
| # | Obraz | PL | EN |
|---|---|---|---|
| 1 | twarz Izzy'ego | Spodobało się? | Liked it? |
| 2 | Izzy z ekipą | Chcesz grać do końca? | Wanna play till the end? |
| 3 | Izzy sam | Wykup grę… będę miał na kreatynę. | Buy the full game… I need cash for creatine. |
| 4 | bieg przez mapę | Przejdź całą drogę aż do finałowej walki! | Go all the way to the final fight! |
| 5 | karty BUILD | Rozwijaj ekipę kartami BUILD! | Level up your crew with BUILD cards! |
| 6 | karty z achievementów | Odkrywaj nowe karty w achievementach! | Unlock new cards through achievements! |
| 7 | 13 filmików | Odkryj 13 filmików fabularnych! | Discover all 13 story scenes! |
| 8 | Bolo vs Izzy | Walcz o honor Izziego! | Fight for Izzy's honor! |
| 9 | logo + ODBLOKUJ PEŁNĄ GRĘ / MENU | – | – |

Filmik raz po ukończeniu kolumny 2 (też w menu FILMIKI); później tylko krótki ekran zakupu.

## Kiedy pokazać zakup
1. Po wygraniu areny 2 – ekran końca demo („Ekipa dopiero się rozkręca…”, przyciski: ODBLOKUJ PEŁNĄ GRĘ / WRÓĆ DO MENU).
2. Dotknięcie zablokowanego pola na mapie – ten sam ekran.
3. Przycisk **PEŁNA WERSJA** w menu głównym **od początku** – w miejscu napisu „AUTOR: KREATYWNY TOMEK”; po zakupie przycisk znika, a podpis wraca.
Nigdy w trakcie walki ani przy starcie gry.

## Technika (Android)
- Google Play Billing w silniku LÖVE (moduł Java + most do Lua), produkt jednorazowy.
- Automatyczne przywracanie zakupu przy starcie (reinstalacja / nowy telefon).
- Zakup zapamiętany lokalnie → gra działa offline.
- Test zakupu: tester licencji w konsoli (zakup bez pobierania pieniędzy).

## Konsola Play
- Cena aplikacji → **bezpłatna** (uwaga: z darmowej nie da się wrócić na płatną).
- Produkt w aplikacji „Pełna gra” 6,99 USD.
- Ankieta treści: zakupy cyfrowe = tak; opis sklepu: „darmowe demo, pełna gra w aplikacji”.

## Do ustalenia później
- Tekst ekranu końca demo (PL/EN).
- iPad: osobny mechanizm (Apple), po Androidzie.
