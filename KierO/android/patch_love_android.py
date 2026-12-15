#!/usr/bin/env python3
# patch_love_android.py | 2026-12-14
# KierO by Tomasz Ortyl
# ANDROID | poprawki w love-android 11.5a (mozna uruchamiac wielokrotnie):
#  - nowsze Gradle/AGP (JDK 21), compileSdk/targetSdk 36, minSdk 24,
#  - ML Kit Document Scanner, podpis wydania z keystore.properties,
#  - GameActivity: kiero:// -> KierOBridgeActivity, wciecia paskow systemowych (Android 15+).
import re, sys, pathlib

LA = pathlib.Path(sys.argv[1])

def edit(rel, fn):
    p = LA / rel
    s = p.read_text(encoding="utf-8")
    t = fn(s)
    if t != s:
        p.write_text(t, encoding="utf-8")
        print("patched", rel)

# Gradle + AGP
edit("gradle/wrapper/gradle-wrapper.properties",
     lambda s: re.sub(r"gradle-[0-9.]+-bin\.zip", "gradle-8.13-bin.zip", s))
edit("build.gradle",
     lambda s: re.sub(r"com\.android\.tools\.build:gradle:[0-9.]+", "com.android.tools.build:gradle:8.11.1", s))

def sdk(s):
    s = re.sub(r"compileSdk \d+", "compileSdk 36", s)
    s = re.sub(r"targetSdk \d+", "targetSdk 36", s)
    return s
edit("love/build.gradle", sdk)

def app(s):
    s = sdk(s)
    s = re.sub(r"minSdk \d+", "minSdk 24", s)
    if "billingclient" not in s:
        s = s.replace("    api project(':love')",
                      "    api project(':love')\n"
                      "    // KierO: zakup pelnej wersji\n"
                      "    implementation 'com.android.billingclient:billing:8.3.0'")
    if "mlkit-document-scanner" not in s:
        s = s.replace("    api project(':love')",
                      "    api project(':love')\n"
                      "    // KierO: skaner dokumentow (CMR)\n"
                      "    implementation 'com.google.android.gms:play-services-mlkit-document-scanner:16.0.0'")
    if "KIERO_SIGNING" not in s:
        s = s.replace("    buildTypes {\n        release {",
                      "    // KIERO_SIGNING: podpis wydania z pliku keystore.properties (obok build.sh)\n"
                      "    def ksFile = rootProject.file('keystore.properties')\n"
                      "    if (ksFile.exists()) {\n"
                      "        def ks = new Properties()\n"
                      "        ksFile.withInputStream { ks.load(it) }\n"
                      "        signingConfigs {\n"
                      "            release {\n"
                      "                storeFile file(ks['storeFile'])\n"
                      "                storePassword ks['storePassword']\n"
                      "                keyAlias ks['keyAlias']\n"
                      "                keyPassword ks['keyPassword']\n"
                      "            }\n"
                      "        }\n"
                      "    }\n"
                      "    buildTypes {\n        release {\n"
                      "            if (ksFile.exists()) signingConfig signingConfigs.release", 1)
    return s
edit("app/build.gradle", app)

# release (minify): klasa platnosci wolana przez refleksje musi zostac
def proguard(s):
    if "KierOBilling" in s:
        return s
    return s.rstrip("\n") + "\n\n# KierO: platnosci wolane przez refleksje z GameActivity\n-keep class com.kreatywnytomekgames.kiero.KierOBilling { public static boolean handleUrl(android.app.Activity, java.lang.String); }\n"
edit("app/proguard-rules.pro", proguard)

# Biblioteka silnika NIE moze byc minifikowana osobno: R8 w module "love"
# zmienial nazwy i usuwal konstruktor GameActivity (crash "has no zero argument
# constructor" w wersji z Google Play). Calosc zmniejsza R8 aplikacji z regulami keep.
edit("love/build.gradle",
     lambda s: s.replace("        release {\n            minifyEnabled true", "        release {\n            minifyEnabled false"))

GA = "love/src/main/java/org/love2d/android/GameActivity.java"
def game_activity(s):
    if "kiero://" not in s:
        s = s.replace(
            '        Log.d("GameActivity", "opening url = " + url);\n',
            '        Log.d("GameActivity", "opening url = " + url);\n'
            '        // KierO: polecenia dla Androida (aparat, skaner, galeria, udostepnianie, kalendarz)\n'
            '        if (url != null && url.startsWith("kiero://") && mSingleton != null) {\n'
            '            try {\n'
            '                Intent intent = new Intent();\n'
            '                intent.setClassName(mSingleton.getPackageName(), "com.kreatywnytomekgames.kiero.KierOBridgeActivity");\n'
            '                intent.setData(Uri.parse(url));\n'
            '                mSingleton.startActivity(intent);\n'
            '                return true;\n'
            '            } catch (Exception e) {\n'
            '                Log.e("GameActivity", "kiero bridge", e);\n'
            '                return false;\n'
            '            }\n'
            '        }\n')
    if "kiero://billing/" not in s:
        s = s.replace(
            '        // KierO: polecenia dla Androida (aparat, skaner, galeria, udostepnianie, kalendarz)\n',
            '        // KierO: platnosci (KierOBilling w module app, wolany przez refleksje)\n'
            '        if (url != null && url.startsWith("kiero://billing/") && mSingleton != null) {\n'
            '            try {\n'
            '                Class<?> c = Class.forName("com.kreatywnytomekgames.kiero.KierOBilling");\n'
            '                Object r = c.getMethod("handleUrl", android.app.Activity.class, String.class).invoke(null, mSingleton, url);\n'
            '                return Boolean.TRUE.equals(r);\n'
            '            } catch (Exception e) {\n'
            '                Log.e("GameActivity", "kiero billing", e);\n'
            '                return false;\n'
            '            }\n'
            '        }\n'
            '        // KierO: polecenia dla Androida (aparat, skaner, galeria, udostepnianie, kalendarz)\n', 1)
    if "KIERO_INSETS" not in s:
        s = s.replace(
            "        if (android.os.Build.VERSION.SDK_INT >= 28) {\n"
            "            getWindow().getAttributes().layoutInDisplayCutoutMode",
            "        // KIERO_INSETS: na Androidzie 15+ (edge-to-edge) obraz gry omija paski systemowe\n"
            "        if (android.os.Build.VERSION.SDK_INT >= 30) {\n"
            "            View content = findViewById(android.R.id.content);\n"
            "            if (content != null) {\n"
            "                content.setOnApplyWindowInsetsListener((v, insets) -> {\n"
            "                    android.graphics.Insets bars = insets.getInsets(WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout());\n"
            "                    v.setPadding(bars.left, bars.top, bars.right, bars.bottom);\n"
            "                    return insets;\n"
            "                });\n"
            "            }\n"
            "        }\n\n"
            "        if (android.os.Build.VERSION.SDK_INT >= 28) {\n"
            "            getWindow().getAttributes().layoutInDisplayCutoutMode", 1)
    if "KIERO_PORTRAIT" not in s:
        s = s.replace(
            "    @Keep\n    public static boolean openURLFromLOVE(String url) {",
            "    // KIERO_PORTRAIT: zawsze pion (SDL chcialby SENSOR_PORTRAIT, czyli tez do gory nogami)\n"
            "    @Override\n"
            "    public void setOrientationBis(int w, int h, boolean resizable, String hint) {\n"
            "        setRequestedOrientation(android.content.pm.ActivityInfo.SCREEN_ORIENTATION_PORTRAIT);\n"
            "    }\n\n"
            "    @Keep\n    public static boolean openURLFromLOVE(String url) {", 1)
    return s
edit(GA, game_activity)

# kontrola
ga = (LA / GA).read_text(encoding="utf-8")
assert "kiero://billing/" in ga and "kiero://" in ga and "KIERO_INSETS" in ga and "KIERO_PORTRAIT" in ga, "GameActivity nie zostal poprawiony"
ab = (LA / "app/build.gradle").read_text(encoding="utf-8")
assert "billingclient" in ab and "mlkit-document-scanner" in ab and "KIERO_SIGNING" in ab, "app/build.gradle nie zostal poprawiony"
print("OK")
