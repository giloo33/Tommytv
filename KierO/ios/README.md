# KierO na iOS (Xcode)

Projekt z eksportu Codea → Xcode (silnik Codea Runtime 4, pakiet `twolivesleft/Runtime`).
Kod aplikacji to te same pliki co na Androidzie: `KierO/codea/*.lua` + grafiki.

## Składanie paczki
`./make_xcode.sh` → `ios/build/KierO-iOS.zip` (folder `KierO-iOS` z `ADriver.xcodeproj`).
Pliki Lua są kopiowane z `KierO/codea`; dane z iPada (`.carbide_store_*.json`) nigdy nie trafiają do paczki.

## Co jest dodane względem czystego eksportu
- `KierOStore.swift` – zakupy App Store (StoreKit 2): `full_version` (kierowca, 14 dni próby)
  i `employer_version` (pracodawca, 7 dni próby; odblokowuje też kierowcę). Lua: `K.iosLicense()`.
- `SceneDelegate.swift` – projekt działa z kopii w Application Support (paczka aplikacji jest tylko
  do odczytu); kod kopiowany przy każdym starcie, dane użytkownika zostają.
- `Info.plist` + `*.lproj/InfoPlist.strings` – opisy zgód (aparat, zdjęcia, kalendarz) w 14 językach,
  `ITSAppUsesNonExemptEncryption = NO`.
- `PrivacyInfo.xcprivacy` – manifest prywatności (bez śledzenia, bez zbierania danych).
- Ustawienia: Bundle ID `com.kreatywnytomekgames.kiero`, nazwa KierO, tylko pion, fioletowy ekran startowy.

W samej Codea na iPadzie klasy `KierOStore` nie ma, więc blokada próby jest wyłączona (jak dotąd).

## Kroki na Macu
1. Rozpakuj `KierO-iOS.zip`, otwórz `ADriver.xcodeproj`. Xcode sam pobierze pakiet Runtime.
2. Target ADriver → Signing & Capabilities: Team, Bundle ID `com.kreatywnytomekgames.kiero`,
   `+ Capability` → In-App Purchase.
3. Uruchom na iPhonie (kabel). Test: dodaj trasę, zamknij aplikację całkiem, otwórz – dane muszą zostać.
4. App Store Connect → Aplikacje → `+` Nowa aplikacja (iOS, język główny polski, ten Bundle ID).
5. Umowy, podatki i bankowość: umowa „Płatne aplikacje” musi być aktywna, inaczej zakupy się nie wczytają.
6. Monetyzacja → Zakupy w aplikacji → `+` Nie podlegające zużyciu (Non-Consumable):
   `full_version` i `employer_version`, ceny jak w Google Play, nazwa + opis, zrzut ekranu zakupu.
7. Xcode: Product → Archive → Distribute App → App Store Connect. Potem TestFlight (zakupy w TestFlight są darmowe).
8. Do recenzji: dołącz oba zakupy do pierwszej wersji. Prywatność: „Dane nie są zbierane”.
