<!-- README.md | 2026-12-14 -->
<!-- KierO by Tomasz Ortyl -->

# KierO – Android (LÖVE 11.5)

Aplikacja z Codea Modern (planer kierowcy) uruchamiana na Androidzie przez LÖVE 11.5.
Ścieżka aplikacji: `com.kreatywnytomekgames.kiero`.

## Foldery
| Folder | Co jest w środku |
|---|---|
| `codea/` | projekt Codea: `Main.lua`, `Lang.lua` + `Lang_all.lua` (wszystkie języki w jednym pliku), `PdfFont.lua`, `Info.plist`, obrazki. Te same pliki działają w Codea (iPad/iPhone) i w LÖVE. |
| `love/` | warstwa LÖVE: `main.lua`, `conf.lua`, `codea_modern.lua` (API Codea Modern), `bridge.lua` (most do Androida), `json.lua`, `fonts/` (TeX Gyre Heros, cyrylica z Liberation Sans, symbole z DejaVu), `stage.sh`. |
| `tools/` | `make_pdf_font.py` – generuje `codea/PdfFont.lua`. |
| `android/` | nakładka na love-android 11.5a: manifest, `KierOBridgeActivity.java`, ikony, `gradle.properties`, `patch_love_android.py`, `build.sh`. |

## Budowanie
```
export ANDROID_HOME=/ścieżka/do/Android/sdk   # z NDK 25.2.9519653 i cmake 3.22.1
KierO/android/build.sh debug     # APK do testów  -> KierO/build/out/
KierO/android/build.sh bundle    # AAB do Google Play (podpis z keystore.properties)
```
`build.sh` pobiera love-android 11.5a do `KierO/build/love-android` (albo do `LOVE_ANDROID_DIR`),
kopiuje nakładkę, poprawia GameActivity i Gradle (`patch_love_android.py`), składa grę
(`love/stage.sh`) w `app/src/embed/assets` i uruchamia Gradle.

Podpis wydania: plik `KierO/android/keystore.properties` (nie trafia do repo):
```
storeFile=/ścieżka/upload-key.jks
storePassword=...
keyAlias=...
keyPassword=...
```

## Co robi warstwa LÖVE
- Rysowanie Codea Modern: `style.*`, `matrix.*`, `rect` z zaokrągleniem, `ellipse`, `sprite`,
  `text` w ramce (zawijanie, `LEFT | TOP`), `textSize`. Tekst w pikselach ekranu, ostry.
- `storage.project` → `storage_project.json` w katalogu zapisu (plus kopia `.bak`).
- `asset.documents` → katalog zapisu `documents/` (np. `documents/KIERO/CMR/...`).
- `keyboard.show/hide/text` → klawiatura Androida (okno przesuwa się nad pole tekstowe).
- `viewer.alert`, `viewer.safeArea`, dotyk (`touched`).
- Lua 5.4 → LuaJIT: `LEFT | TOP` zamieniane przy wczytaniu na `bit.bor(LEFT,TOP)`.
- Po 2 s bez dotyku ok. 10 klatek/s (oszczędza baterię).

## Języki i waluty

- `codea/Lang.lua` – lista 14 języków i 15 walut, funkcje `T()`, `TF()` (z `%d`/`%s`),
  `TD()` (format daty) i `TP()` (odmiana: 1 / 2–4 / 5+). Kluczem tłumaczenia jest polski napis.
- `codea/Lang_<kod>.lua` – tłumaczenia (en, de, fr, es, pt, it, ro, lt, lv, sr, tr, uk, ru).
  Napisy rysowane przez `text()`/`textSize()` tłumaczą się same; PDF, podpisy zdjęć,
  Kalendarz i komunikaty wołają `T()` jawnie. Nowy napis w `Main.lua` = nowy klucz we
  wszystkich plikach `Lang_*.lua`.
- Wybór języka: przy pierwszym uruchomieniu (przed pytaniem kierowca/pracodawca),
  potem Profil → Język. Waluta: Profil → Waluta (domyślna wg języka, bez przeliczania kwot).
  Zapis w `storage.project["kiero-settings"]`.
- PDF ma osadzony font (`codea/PdfFont.lua`, wycinek Liberation Sans, generuje
  `tools/make_pdf_font.py`), więc działa też cyrylica i litery bałtyckie/tureckie.
- Na Androidzie cyrylicę rysuje `love/fonts/Cyr-*.ttf` (Liberation Sans), symbole walut
  ₺ ₽ – `love/fonts/Symbols-*.ttf`.

## Most do Androida (`bridge.lua` + `KierOBridgeActivity.java`)
| W aplikacji | Android |
|---|---|
| Skanuj CMR | skaner dokumentów Google (ML Kit), wiele stron, przycinanie |
| Zrób zdjęcie | systemowy aparat |
| Z galerii | systemowy wybór zdjęć, kilka naraz |
| Wyślij / Wyślij ponownie | okno Udostępnij (WhatsApp itd.): zdjęcia + podpis jako tekst |
| Eksportuj PDF | okno Udostępnij z plikiem PDF |
| Przypomnienie w Kalendarzu | ekran nowego wydarzenia w aplikacji Kalendarz |

Zdjęcia: najdłuższy bok 2048 px, obrót wg EXIF, JPEG 88%.
Bez uprawnień do aparatu i pamięci (używane są systemowe ekrany).

## Testy na komputerze
```
KierO/love/stage.sh /tmp/kiero && love /tmp/kiero
KIERO_TEST_IMAGE=zdjecie.jpg love /tmp/kiero     # "Z galerii"/"Zrób zdjęcie" bierze ten plik
```

## Do sprawdzenia na telefonie
- skaner CMR (wymaga Usług Google Play), aparat, galeria (kilka zdjęć),
- wysyłka do WhatsAppa: kolejność zdjęć i podpis,
- PDF: otwieranie i zapis z okna Udostępnij,
- Kalendarz: znacznik „Wydarzenie w Kalendarzu” ustawia się po powrocie z Kalendarza
  (Android nie mówi, czy wydarzenie zapisano),
- klawiatura przy notatkach i profilu,
- dane po ponownym uruchomieniu (trasy, rozliczenia, notatki, dokumenty).

## Okres próbny i zakup (Android)
- 14 dni pełnej wersji od pierwszego uruchomienia (`love/license.lua`, plik `license.json`).
  Cofnięcie zegara nie wydłuża próby. Ekran startowy pokazuje „Wersja próbna · zostało N dni”,
  w Profilu jest przycisk zakupu.
- Po 14 dniach ekran „Okres próbny minął” zasłania aplikację (dane zostają) – przyciski
  „Kup pełną wersję” i „Przywróć zakup”.
- Jednorazowy zakup w Google Play: produkt w aplikacji o ID **`full_version`**
  (`android/app/src/main/java/.../KierOBilling.java`, na bazie HnoBilling z Hooligan).
  Zakup jest przywracany automatycznie przy każdym starcie (np. po reinstalacji).
- „Mam kod dostępu” na ekranie zakupu: kod dla recenzentów Google Play odblokowuje pełną wersję.
  W aplikacji jest tylko skrót SHA-256 kodu (`REVIEW_CODE_SHA256` w `love/license.lua`); sam kod
  jest tylko w Play Console (Dostęp do aplikacji). Nowy kod = nowy skrót + aktualizacja w konsoli.
- Test na komputerze: `KIERO_TRIAL_USED=15 love /tmp/kiero` (15 dni próby minęło).
