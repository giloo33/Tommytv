// KierOBridgeActivity.java | 2026-12-14
// KierO by Tomasz Ortyl
// ANDROID | most Lua -> Android dla wersji LOVE. Lua zapisuje zlecenie w <dir>/<id>.req
// i wola love.system.openURL("kiero://run?id=..&dir=.."); GameActivity.openURLFromLOVE
// uruchamia te przezroczysta aktywnosc. Ona otwiera aparat / skaner dokumentow Google /
// systemowy wybor zdjec / okno Udostepnij / Kalendarz i zapisuje wynik w <dir>/<id>.res
// (status=ok|cancel|error, file=<nazwa w dir>, message=...). Lua czyta wynik w love.update.
package com.kreatywnytomekgames.kiero;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.ClipData;
import android.content.Intent;
import android.content.IntentSender;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Matrix;
import android.media.ExifInterface;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.provider.CalendarContract;
import android.provider.MediaStore;
import android.util.Log;

import androidx.core.content.FileProvider;

import com.google.mlkit.vision.documentscanner.GmsDocumentScanner;
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions;
import com.google.mlkit.vision.documentscanner.GmsDocumentScanning;
import com.google.mlkit.vision.documentscanner.GmsDocumentScanningResult;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.URLDecoder;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class KierOBridgeActivity extends Activity {
    private static final String TAG = "KierOBridge";
    private static final int REQ_CAMERA = 1, REQ_GALLERY = 2, REQ_SCAN = 3, REQ_CALENDAR = 4, REQ_SHARE = 5, REQ_OPEN = 6;
    // najdluzszy bok zapisanego zdjecia (czytelny CMR, rozsadny rozmiar i tekstura w LOVE)
    private static final int MAX_SIDE = 2048;
    private static final int JPEG_QUALITY = 88;

    private String id;
    private File outDir;
    private File cameraFile;
    private boolean done = false;
    // CMR: zdjecia jak ze skanera (czarno-biale, biale tlo); zapamietane przy odtworzeniu
    private boolean print = false;

    private String authority() {
        return getPackageName() + ".files";
    }

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        if (state != null) {
            // aktywnosc odtworzona po zamknieciu procesu w tle (np. aparat zabral pamiec)
            id = state.getString("id");
            String d = state.getString("dir");
            String c = state.getString("camera");
            print = state.getBoolean("print", false);
            outDir = d != null ? new File(d) : null;
            cameraFile = c != null ? new File(c) : null;
            return;
        }
        try {
            Uri uri = getIntent().getData();
            id = uri.getQueryParameter("id");
            outDir = new File(uri.getQueryParameter("dir"));
            if (id == null || !id.matches("[0-9_]+")) throw new IllegalArgumentException("zly id");
            Map<String, List<String>> req = readRequest(new File(outDir, id + ".req"));
            start(req);
        } catch (Throwable t) {
            Log.e(TAG, "start", t);
            finishWith("error", t.toString(), null);
        }
    }

    @Override
    protected void onSaveInstanceState(Bundle out) {
        super.onSaveInstanceState(out);
        out.putString("id", id);
        if (outDir != null) out.putString("dir", outDir.getAbsolutePath());
        if (cameraFile != null) out.putString("camera", cameraFile.getAbsolutePath());
        out.putBoolean("print", print);
    }

    // ------------------------------------------------------------------
    // ZLECENIE
    // ------------------------------------------------------------------
    private static Map<String, List<String>> readRequest(File f) throws Exception {
        Map<String, List<String>> map = new HashMap<>();
        try (BufferedReader r = new BufferedReader(new InputStreamReader(new java.io.FileInputStream(f), "UTF-8"))) {
            String line;
            while ((line = r.readLine()) != null) {
                int eq = line.indexOf('=');
                if (eq <= 0) continue;
                String k = line.substring(0, eq);
                String v = URLDecoder.decode(line.substring(eq + 1), "UTF-8");
                List<String> list = map.get(k);
                if (list == null) { list = new ArrayList<>(); map.put(k, list); }
                list.add(v);
            }
        }
        return map;
    }

    private static String first(Map<String, List<String>> req, String key, String def) {
        List<String> l = req.get(key);
        return (l == null || l.isEmpty()) ? def : l.get(0);
    }

    private void start(Map<String, List<String>> req) throws Exception {
        String cmd = first(req, "cmd", "");
        switch (cmd) {
            case "capture": {
                String mode = first(req, "mode", "camera");
                print = mode.equals("scan") || mode.equals("galleryscan");
                if (mode.equals("scan")) startScan();
                else if (mode.equals("gallery") || mode.equals("galleryscan")) startGallery();
                else startCamera();
                break;
            }
            case "share":
                startShare(req);
                break;
            case "calendar":
                startCalendar(req);
                break;
            case "openfile": {
                // kopia zapasowa KierO: systemowy wybor pliku
                Intent pick = new Intent(Intent.ACTION_OPEN_DOCUMENT);
                pick.addCategory(Intent.CATEGORY_OPENABLE);
                pick.setType("*/*");
                startActivityForResult(pick, REQ_OPEN);
                break;
            }
            default:
                finishWith("error", "nieznane polecenie " + cmd, null);
        }
    }

    // ------------------------------------------------------------------
    // APARAT
    // ------------------------------------------------------------------
    private void startCamera() {
        File dir = new File(getCacheDir(), "kiero_camera");
        dir.mkdirs();
        cameraFile = new File(dir, id + ".jpg");
        Uri uri = FileProvider.getUriForFile(this, authority(), cameraFile);
        Intent i = new Intent(MediaStore.ACTION_IMAGE_CAPTURE);
        i.putExtra(MediaStore.EXTRA_OUTPUT, uri);
        i.setClipData(ClipData.newRawUri("", uri));
        i.addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION | Intent.FLAG_GRANT_READ_URI_PERMISSION);
        try {
            startActivityForResult(i, REQ_CAMERA);
        } catch (ActivityNotFoundException e) {
            finishWith("error", "Brak aplikacji aparatu.", null);
        }
    }

    // ------------------------------------------------------------------
    // GALERIA (kilka zdjec)
    // ------------------------------------------------------------------
    private void startGallery() {
        Intent i;
        if (Build.VERSION.SDK_INT >= 33) {
            i = new Intent(MediaStore.ACTION_PICK_IMAGES);
            i.setType("image/*");
            i.putExtra(MediaStore.EXTRA_PICK_IMAGES_MAX, Math.min(20, MediaStore.getPickImagesMaxLimit()));
        } else {
            i = new Intent(Intent.ACTION_GET_CONTENT);
            i.setType("image/*");
            i.addCategory(Intent.CATEGORY_OPENABLE);
            i.putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true);
        }
        try {
            startActivityForResult(i, REQ_GALLERY);
        } catch (ActivityNotFoundException e) {
            finishWith("error", "Brak galerii zdjec.", null);
        }
    }

    // ------------------------------------------------------------------
    // SKANER DOKUMENTOW (Google ML Kit, jak VisionKit na iOS)
    // ------------------------------------------------------------------
    private void startScan() {
        GmsDocumentScannerOptions options = new GmsDocumentScannerOptions.Builder()
                .setGalleryImportAllowed(true)
                .setPageLimit(20)
                .setResultFormats(GmsDocumentScannerOptions.RESULT_FORMAT_JPEG)
                .setScannerMode(GmsDocumentScannerOptions.SCANNER_MODE_FULL)
                .build();
        GmsDocumentScanner scanner = GmsDocumentScanning.getClient(options);
        scanner.getStartScanIntent(this)
                .addOnSuccessListener(sender -> {
                    try {
                        startIntentSenderForResult(sender, REQ_SCAN, null, 0, 0, 0);
                    } catch (IntentSender.SendIntentException e) {
                        finishWith("error", e.toString(), null);
                    }
                })
                .addOnFailureListener(e -> finishWith("error", e.toString(), null));
    }

    // ------------------------------------------------------------------
    // UDOSTEPNIJ (WhatsApp, PDF)
    // ------------------------------------------------------------------
    private void startShare(Map<String, List<String>> req) {
        List<String> paths = req.get("file");
        ArrayList<Uri> uris = new ArrayList<>();
        boolean allJpeg = true;
        if (paths != null) {
            for (String p : paths) {
                File f = new File(p);
                if (!f.exists()) continue;
                uris.add(FileProvider.getUriForFile(this, authority(), f));
                String n = f.getName().toLowerCase();
                if (!(n.endsWith(".jpg") || n.endsWith(".jpeg"))) allJpeg = false;
            }
        }
        String mime = first(req, "mime", "*/*");
        if (mime.equals("image/*") && allJpeg && !uris.isEmpty()) mime = "image/jpeg";
        String text = first(req, "text", "");
        String subject = first(req, "subject", "");

        Intent send;
        if (uris.size() > 1) {
            send = new Intent(Intent.ACTION_SEND_MULTIPLE);
            send.putParcelableArrayListExtra(Intent.EXTRA_STREAM, uris);
        } else {
            send = new Intent(Intent.ACTION_SEND);
            if (uris.size() == 1) send.putExtra(Intent.EXTRA_STREAM, uris.get(0));
            else mime = "text/plain";
        }
        send.setType(mime);
        if (!text.isEmpty()) send.putExtra(Intent.EXTRA_TEXT, text);
        if (!subject.isEmpty()) send.putExtra(Intent.EXTRA_SUBJECT, subject);
        if (!uris.isEmpty()) {
            ClipData clip = ClipData.newRawUri("", uris.get(0));
            for (int k = 1; k < uris.size(); k++) clip.addItem(new ClipData.Item(uris.get(k)));
            send.setClipData(clip);
        }
        send.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        Intent chooser = Intent.createChooser(send, null);
        chooser.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        try {
            startActivityForResult(chooser, REQ_SHARE);
        } catch (ActivityNotFoundException e) {
            finishWith("error", "Brak aplikacji do udostepniania.", null);
        }
    }

    // ------------------------------------------------------------------
    // KALENDARZ
    // ------------------------------------------------------------------
    private void startCalendar(Map<String, List<String>> req) {
        long begin = Long.parseLong(first(req, "start", "0"));
        long end = Long.parseLong(first(req, "finish", String.valueOf(begin + 900000L)));
        Intent i = new Intent(Intent.ACTION_INSERT)
                .setData(CalendarContract.Events.CONTENT_URI)
                .putExtra(CalendarContract.Events.TITLE, first(req, "title", ""))
                .putExtra(CalendarContract.Events.DESCRIPTION, first(req, "notes", ""))
                .putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, begin)
                .putExtra(CalendarContract.EXTRA_EVENT_END_TIME, end);
        try {
            startActivityForResult(i, REQ_CALENDAR);
        } catch (ActivityNotFoundException e) {
            finishWith("error", "Brak aplikacji Kalendarz.", null);
        }
    }

    // ------------------------------------------------------------------
    // WYNIKI
    // ------------------------------------------------------------------
    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (id == null || outDir == null) { finish(); return; }
        switch (requestCode) {
            case REQ_CAMERA: {
                if (resultCode == RESULT_OK && cameraFile != null && cameraFile.length() > 0) {
                    List<Uri> l = new ArrayList<>();
                    l.add(Uri.fromFile(cameraFile));
                    processImages(l, cameraFile);
                } else {
                    if (cameraFile != null) cameraFile.delete();
                    finishWith("cancel", null, null);
                }
                break;
            }
            case REQ_GALLERY: {
                List<Uri> l = new ArrayList<>();
                if (resultCode == RESULT_OK && data != null) {
                    ClipData clip = data.getClipData();
                    if (clip != null) {
                        for (int k = 0; k < clip.getItemCount(); k++) {
                            Uri u = clip.getItemAt(k).getUri();
                            if (u != null) l.add(u);
                        }
                    } else if (data.getData() != null) {
                        l.add(data.getData());
                    }
                }
                if (l.isEmpty()) finishWith("cancel", null, null);
                else processImages(l, null);
                break;
            }
            case REQ_SCAN: {
                GmsDocumentScanningResult r = resultCode == RESULT_OK
                        ? GmsDocumentScanningResult.fromActivityResultIntent(data) : null;
                List<Uri> l = new ArrayList<>();
                if (r != null && r.getPages() != null) {
                    for (GmsDocumentScanningResult.Page p : r.getPages()) l.add(p.getImageUri());
                }
                if (l.isEmpty()) finishWith("cancel", null, null);
                else processImages(l, null);
                break;
            }
            case REQ_SHARE:
                finishWith("ok", null, null);
                break;
            case REQ_OPEN: {
                if (resultCode != RESULT_OK || data == null || data.getData() == null) {
                    finishWith("cancel", null, null);
                    break;
                }
                final Uri src = data.getData();
                new Thread(() -> {
                    String name = id + "_open.dat";
                    String err = null;
                    try (InputStream in = getContentResolver().openInputStream(src);
                         OutputStream os = new FileOutputStream(new File(outDir, name))) {
                        byte[] buf = new byte[65536];
                        long total = 0;
                        int n;
                        while ((n = in.read(buf)) > 0) {
                            total += n;
                            if (total > 32L * 1024 * 1024) throw new Exception("plik za duzy");
                            os.write(buf, 0, n);
                        }
                    } catch (Throwable t) {
                        Log.e(TAG, "open", t);
                        err = t.toString();
                    }
                    final String e = err;
                    runOnUiThread(() -> {
                        if (e == null) {
                            List<String> l = new ArrayList<>();
                            l.add(name);
                            finishWith("ok", null, l);
                        } else finishWith("error", e, null);
                    });
                }).start();
                break;
            }
            case REQ_CALENDAR:
                // Aplikacje Kalendarza nie zwracaja wiarygodnie RESULT_OK: powrot = gotowe.
                finishWith("ok", null, null);
                break;
            default:
                finishWith("error", "nieznany wynik", null);
        }
    }

    private void processImages(final List<Uri> uris, final File cleanup) {
        new Thread(() -> {
            List<String> names = new ArrayList<>();
            String error = null;
            for (int k = 0; k < uris.size(); k++) {
                String name = id + "_" + (k + 1) + ".jpg";
                try {
                    saveNormalized(uris.get(k), new File(outDir, name));
                    names.add(name);
                } catch (Throwable t) {
                    Log.e(TAG, "image " + k, t);
                    error = t.toString();
                }
            }
            if (cleanup != null) cleanup.delete();
            final String err = error;
            runOnUiThread(() -> {
                if (!names.isEmpty()) finishWith("ok", null, names);
                else finishWith("error", err != null ? err : "Brak zdjecia.", null);
            });
        }).start();
    }

    // zmniejszenie do MAX_SIDE, obrot wg EXIF, zapis JPEG
    private void saveNormalized(Uri uri, File out) throws Exception {
        BitmapFactory.Options bounds = new BitmapFactory.Options();
        bounds.inJustDecodeBounds = true;
        try (InputStream in = getContentResolver().openInputStream(uri)) {
            BitmapFactory.decodeStream(in, null, bounds);
        }
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) throw new Exception("nie jest obrazem");
        int sample = 1;
        while (Math.max(bounds.outWidth, bounds.outHeight) / (sample * 2) >= MAX_SIDE) sample *= 2;
        BitmapFactory.Options opts = new BitmapFactory.Options();
        opts.inSampleSize = sample;
        Bitmap bmp;
        try (InputStream in = getContentResolver().openInputStream(uri)) {
            bmp = BitmapFactory.decodeStream(in, null, opts);
        }
        if (bmp == null) throw new Exception("blad dekodowania");

        int orientation = ExifInterface.ORIENTATION_NORMAL;
        try (InputStream in = getContentResolver().openInputStream(uri)) {
            orientation = new ExifInterface(in).getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL);
        } catch (Throwable ignored) { }

        Matrix m = new Matrix();
        float scale = Math.min(1f, (float) MAX_SIDE / Math.max(bmp.getWidth(), bmp.getHeight()));
        if (scale < 1f) m.postScale(scale, scale);
        switch (orientation) {
            case ExifInterface.ORIENTATION_ROTATE_90: m.postRotate(90); break;
            case ExifInterface.ORIENTATION_ROTATE_180: m.postRotate(180); break;
            case ExifInterface.ORIENTATION_ROTATE_270: m.postRotate(270); break;
            case ExifInterface.ORIENTATION_FLIP_HORIZONTAL: m.postScale(-1, 1); break;
            case ExifInterface.ORIENTATION_FLIP_VERTICAL: m.postScale(1, -1); break;
            case ExifInterface.ORIENTATION_TRANSPOSE: m.postRotate(90); m.postScale(-1, 1); break;
            case ExifInterface.ORIENTATION_TRANSVERSE: m.postRotate(270); m.postScale(-1, 1); break;
            default: break;
        }
        Bitmap result = m.isIdentity() ? bmp : Bitmap.createBitmap(bmp, 0, 0, bmp.getWidth(), bmp.getHeight(), m, true);
        if (print) {
            Bitmap printed = toPrint(result);
            if (result != bmp) result.recycle();
            result = printed;
        }
        File tmp = new File(out.getPath() + ".tmp");
        try (OutputStream os = new FileOutputStream(tmp)) {
            if (!result.compress(Bitmap.CompressFormat.JPEG, JPEG_QUALITY, os)) throw new Exception("blad zapisu JPEG");
        }
        if (result != bmp) result.recycle();
        bmp.recycle();
        if (!tmp.renameTo(out)) throw new Exception("blad zapisu pliku");
    }

    // Wyglad wydruku: tlo papieru (jasnosc w blokach 8x8, rozmyta) wyrownane do bieli,
    // tekst przyciemniony do czerni. Dziala tez na kolorowych kopiach CMR i z cieniem.
    private static Bitmap toPrint(Bitmap src) {
        int w = src.getWidth(), h = src.getHeight();
        int[] px = new int[w * h];
        src.getPixels(px, 0, w, 0, 0, w, h);
        final int S = 8;
        int sw = (w + S - 1) / S, sh = (h + S - 1) / S;
        int[] bg = new int[sw * sh];
        for (int y = 0; y < h; y++) {
            int row = y * w, brow = (y / S) * sw;
            for (int x = 0; x < w; x++) {
                int c = px[row + x];
                int l = (((c >> 16) & 255) * 299 + ((c >> 8) & 255) * 587 + (c & 255) * 114) / 1000;
                px[row + x] = l;
                int b = brow + x / S;
                if (l > bg[b]) bg[b] = l;
            }
        }
        // rozmycie mapy tla (2 przebiegi, promien 2): usuwa tekst i wyrownuje cienie
        int[] tmp = new int[sw * sh];
        for (int pass = 0; pass < 2; pass++) {
            for (int y = 0; y < sh; y++) for (int x = 0; x < sw; x++) {
                int sum = 0, n = 0;
                for (int dy = -2; dy <= 2; dy++) {
                    int yy = y + dy;
                    if (yy < 0 || yy >= sh) continue;
                    for (int dx = -2; dx <= 2; dx++) {
                        int xx = x + dx;
                        if (xx < 0 || xx >= sw) continue;
                        sum += bg[yy * sw + xx];
                        n++;
                    }
                }
                tmp[y * sw + x] = sum / n;
            }
            int[] t = bg; bg = tmp; tmp = t;
        }
        final int LOW = 115, HIGH = 215;
        for (int y = 0; y < h; y++) {
            float fy = Math.max(0f, Math.min(sh - 1f, (y + 0.5f) / S - 0.5f));
            int y0 = (int) fy, y1 = Math.min(sh - 1, y0 + 1);
            float ty = fy - y0;
            int row = y * w;
            for (int x = 0; x < w; x++) {
                float fx = Math.max(0f, Math.min(sw - 1f, (x + 0.5f) / S - 0.5f));
                int x0 = (int) fx, x1 = Math.min(sw - 1, x0 + 1);
                float tx = fx - x0;
                float top = bg[y0 * sw + x0] * (1 - tx) + bg[y0 * sw + x1] * tx;
                float bot = bg[y1 * sw + x0] * (1 - tx) + bg[y1 * sw + x1] * tx;
                float b = Math.max(40f, top * (1 - ty) + bot * ty);
                int v = (int) (px[row + x] * 255f / b);
                v = (v - LOW) * 255 / (HIGH - LOW);
                if (v < 0) v = 0; else if (v > 255) v = 255;
                px[row + x] = 0xFF000000 | (v << 16) | (v << 8) | v;
            }
        }
        Bitmap out = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888);
        out.setPixels(px, 0, w, 0, 0, w, h);
        return out;
    }

    private static String enc(String s) {
        try { return java.net.URLEncoder.encode(s, "UTF-8").replace("+", "%20"); }
        catch (Exception e) { return ""; }
    }

    private void finishWith(String status, String message, List<String> files) {
        if (done) return;
        done = true;
        try {
            if (outDir != null && id != null) {
                StringBuilder sb = new StringBuilder();
                sb.append("status=").append(status).append('\n');
                if (message != null) sb.append("message=").append(enc(message)).append('\n');
                if (files != null) for (String f : files) sb.append("file=").append(enc(f)).append('\n');
                File tmp = new File(outDir, id + ".res.tmp");
                try (OutputStream os = new FileOutputStream(tmp)) {
                    os.write(sb.toString().getBytes("UTF-8"));
                }
                if (!tmp.renameTo(new File(outDir, id + ".res"))) Log.e(TAG, "rename .res");
            }
        } catch (Throwable t) {
            Log.e(TAG, "result", t);
        }
        finish();
        overridePendingTransition(0, 0);
    }
}
