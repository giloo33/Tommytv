#!/bin/bash
# build.sh | 2026-12-14
# KierO by Tomasz Ortyl
# ANDROID | buduje KierO na Androida (LOVE 11.5, love-android 11.5a).
# Uzycie:  KierO/android/build.sh [debug|release|bundle]
#   debug   -> APK do testow (instalacja z pliku), domyslnie
#   release -> APK wydania (podpis z keystore.properties, jesli jest)
#   bundle  -> AAB do Google Play (podpis z keystore.properties)
# Wymaga: ANDROID_HOME (SDK z NDK 25.2.9519653 i cmake), JDK 17+, git, python3.
# keystore.properties (obok tego pliku, NIE do repo): storeFile=/sciezka/klucz.jks,
#   storePassword=..., keyAlias=..., keyPassword=...
set -euo pipefail
MODE="${1:-debug}"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
LA="${LOVE_ANDROID_DIR:-$ROOT/build/love-android}"
: "${ANDROID_HOME:?Ustaw ANDROID_HOME (Android SDK)}"

if [ ! -d "$LA/.git" ]; then
  git clone --branch 11.5a --depth 1 --recurse-submodules --shallow-submodules \
    https://github.com/love2d/love-android "$LA"
fi

# nakladka: manifest, Java, zasoby, ustawienia
cp -R "$HERE/app/." "$LA/app/"
cp "$HERE/gradle.properties" "$LA/gradle.properties"
[ -f "$HERE/keystore.properties" ] && cp "$HERE/keystore.properties" "$LA/keystore.properties"
python3 "$HERE/patch_love_android.py" "$LA"
echo "sdk.dir=$ANDROID_HOME" > "$LA/local.properties"

# gra: warstwa LOVE + projekt Codea
"$ROOT/love/stage.sh" "$ROOT/codea" "$LA/app/src/embed/assets"

cd "$LA"
case "$MODE" in
  debug)   ./gradlew --no-daemon assembleEmbedNoRecordDebug;  OUT=app/build/outputs/apk/embedNoRecord/debug ;;
  release) ./gradlew --no-daemon assembleEmbedNoRecordRelease; OUT=app/build/outputs/apk/embedNoRecord/release ;;
  bundle)  ./gradlew --no-daemon bundleEmbedNoRecordRelease;  OUT=app/build/outputs/bundle/embedNoRecordRelease ;;
  *) echo "Nieznany tryb: $MODE"; exit 1 ;;
esac
mkdir -p "$ROOT/build/out"
cp "$OUT"/*.apk "$OUT"/*.aab "$ROOT/build/out/" 2>/dev/null || true
ls -la "$ROOT/build/out"
