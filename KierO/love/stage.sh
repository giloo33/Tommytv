#!/bin/bash
# stage.sh | 2026-12-14
# KierO by Tomasz Ortyl
# LOVE PORT | sklada gre LOVE: pliki portu + projekt Codea (Main.lua i obrazy) w project/.
# Uzycie: KierO/love/stage.sh [folder_projektu_codea] <folder_wyjsciowy>
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
if [ $# -ge 2 ]; then SRC="$1"; OUT="$2"; else SRC="$HERE/../codea"; OUT="$1"; fi
rm -rf "$OUT"; mkdir -p "$OUT/project" "$OUT/fonts"
cp "$HERE"/main.lua "$HERE"/conf.lua "$HERE"/codea_modern.lua "$HERE"/bridge.lua "$HERE"/json.lua "$HERE"/splash.lua "$HERE"/license.lua "$HERE"/splash_logo.png "$OUT/"
[ -n "${KIERO_TEST:-}" ] && cp "$HERE"/testdriver.lua "$OUT/"
cp "$HERE"/fonts/*.ttf "$HERE"/fonts/*.otf "$HERE"/fonts/*.txt "$OUT/fonts/"
cp "$SRC"/*.lua "$OUT/project/"
for ext in png jpg; do
  ls "$SRC"/*.$ext >/dev/null 2>&1 && cp "$SRC"/*.$ext "$OUT/project/"
done
# Wersja do stopki w Profilu (z android/gradle.properties).
PROPS="$HERE/../android/gradle.properties"
if [ -f "$PROPS" ]; then
  VN=$(grep '^app.version_name=' "$PROPS" | cut -d= -f2); VC=$(grep '^app.version_code=' "$PROPS" | cut -d= -f2)
  echo "$VN ($VC)" > "$OUT/version.txt"
fi
echo "OK: $OUT"
