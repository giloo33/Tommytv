#!/bin/bash
# stage.sh | 2026-12-12
# Hooligan Numer Jeden by Tomasz Ortyl
# LOVE PORT | sklada projekt LOVE: pliki portu + kod i zasoby gry z folderu projektu Codea.
# Uzycie: love/stage.sh <folder_projektu_codea> <folder_wyjsciowy>
set -euo pipefail
SRC="$1"; OUT="$2"
HERE="$(cd "$(dirname "$0")" && pwd)"
rm -rf "$OUT"; mkdir -p "$OUT/project"
cp "$HERE"/main.lua "$HERE"/conf.lua "$HERE"/codea.lua "$OUT/"
# kod i zasoby gry
cp "$SRC"/*.lua "$OUT/project/"
for ext in png jpg wav ttf; do
  ls "$SRC"/*.$ext >/dev/null 2>&1 && cp "$SRC"/*.$ext "$OUT/project/"
done
# kolejnosc plikow z Info.plist
python3 - "$SRC/Info.plist" "$OUT/order.lua" <<'EOF'
import plistlib, sys
order = plistlib.load(open(sys.argv[1], 'rb'))['Buffer Order']
with open(sys.argv[2], 'w') as f:
    f.write('-- order.lua | kolejnosc plikow gry (z Info.plist)\nreturn {\n')
    for n in order:
        f.write('    "%s",\n' % n)
    f.write('}\n')
EOF
echo "OK: $OUT"
