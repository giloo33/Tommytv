# Android (LÖVE 11.5) – płatności Google Play

- `HnoBilling.java` → `love/src/main/java/org/love2d/android/HnoBilling.java`
- `love/build.gradle` → w `dependencies`: `api 'com.android.billingclient:billing:8.3.0'`
- `GameActivity.openURLFromLOVE` → przed `return openURL(url) == 0;`:

```java
if (url != null && url.startsWith("hno://billing/")) {
    return mSingleton != null && HnoBilling.handleUrl(mSingleton, url);
}
```

Gra (Main.lua, `FullGame`) wysyła `love.system.openURL("hno://billing/init|buy?dir=<katalog zapisu>")`.
Java zapisuje wynik do `billing.txt` w katalogu zapisu: `owned=0/1`, `status=...`, `price=...`, `seq=N`.
Produkt w Google Play Console: jednorazowy, ID `full_game`.

## android/love/
Warstwa LÖVE (main.lua, codea.lua, conf.lua, order.lua) z assets/ buildu Androida. RELEASE: licznik FPS wylaczony (C.showFps=false w main.lua).
