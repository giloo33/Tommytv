// HooliganActivity.java | 2026-12-11
// Hooligan Numer Jeden by Tomasz Ortyl
// ANDROID V19 | wyjscie z gry: cisza, pauza walki, zapis runu na mapie; silnik zatrzymany w tle.
// Plik do paczki Android: app/src/main/java/com/kreatywnytomekgames/hooligannumberone/
// (w AndroidManifest.xml activity android:name = ta klasa zamiast CarbideActivity).
package com.kreatywnytomekgames.hooligannumberone;

import com.twolivesleft.codea.CarbideActivity;

public class HooliganActivity extends CarbideActivity {
    private boolean wasPaused = false;

    @Override
    protected void onPause() {
        try { nativeExecLua("if appWillPause then pcall(appWillPause) end"); } catch (Throwable t) { }
        super.onPause();
        try { nativePause(); } catch (Throwable t) { }
        wasPaused = true;
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (wasPaused) {
            wasPaused = false;
            try { nativeResume(); } catch (Throwable t) { }
            try { nativeExecLua("if appDidResume then pcall(appDidResume) end"); } catch (Throwable t) { }
        }
    }
}
