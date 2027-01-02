#!/bin/bash
# make_xcode.sh [katalog_wyjściowy] – składa projekt Xcode KierO dla iOS:
# szkielet z KierO/ios + pliki Codea z KierO/codea (te same co w Androidzie).
# Wynik: <katalog>/KierO-iOS/ (otwórz ADriver.xcodeproj na Macu) i KierO-iOS.zip.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${1:-$HERE/build}"
DST="$OUT/KierO-iOS"
rm -rf "$DST" "$OUT/KierO-iOS.zip"
mkdir -p "$DST"
cp -R "$HERE/ADriver.xcodeproj" "$HERE/ADriver" "$HERE/Assets" "$DST/"
rm -f "$DST/Assets/.gitkeep"
P="$DST/ADriver.codea"
mkdir -p "$P/Dependencies"
# kod i grafiki projektu Codea; bez .carbide_store_* (dane z iPada nie mogą trafić do aplikacji)
cp "$HERE/../codea/"*.lua "$HERE/../codea/"*.png "$HERE/../codea/Info.plist" "$P/"
cd "$OUT" && zip -qr KierO-iOS.zip KierO-iOS
echo "OK: $DST"
ls "$P"
