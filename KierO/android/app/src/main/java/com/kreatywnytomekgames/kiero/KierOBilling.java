// KierOBilling.java | 2026-12-14
// KierO by Tomasz Ortyl
// ANDROID | Google Play Billing: jednorazowy zakup "full_version" (pelna wersja po 14 dniach proby).
// Na bazie KierOBilling (Hooligan). Lua (license.lua) wysyla love.system.openURL("kiero://billing/init|buy|restore?dir=..."),
// GameActivity przekazuje adres tutaj (przez refleksje), wynik trafia do billing.txt w katalogu zapisu.
package com.kreatywnytomekgames.kiero;

import android.app.Activity;
import android.net.Uri;
import android.util.Log;

import com.android.billingclient.api.AcknowledgePurchaseParams;
import com.android.billingclient.api.BillingClient;
import com.android.billingclient.api.BillingClientStateListener;
import com.android.billingclient.api.BillingFlowParams;
import com.android.billingclient.api.BillingResult;
import com.android.billingclient.api.PendingPurchasesParams;
import com.android.billingclient.api.ProductDetails;
import com.android.billingclient.api.Purchase;
import com.android.billingclient.api.PurchasesUpdatedListener;
import com.android.billingclient.api.QueryProductDetailsParams;
import com.android.billingclient.api.QueryPurchasesParams;

import java.io.File;
import java.io.FileOutputStream;
import java.nio.charset.StandardCharsets;
import java.util.Collections;
import java.util.List;

public class KierOBilling implements PurchasesUpdatedListener {
    private static final String TAG = "KierOBilling";
    public static final String PRODUCT_ID = "full_version";

    private static KierOBilling instance;

    private final Activity activity;
    private BillingClient client;
    private ProductDetails product;
    private String saveDir;

    // Stan zapisywany do pliku dla gry.
    private boolean owned = false;
    private String price = "";
    private String status = "idle";   // idle, ready, buying, ok, cancel, pending, error, unavailable
    private int seq = 0;
    private boolean buyWhenReady = false;
    private boolean restoreRequested = false;

    private KierOBilling(Activity activity) {
        this.activity = activity;
    }

    // Wywolywane z GameActivity.openURLFromLOVE dla adresow kiero://billing/...
    public static boolean handleUrl(final Activity activity, String url) {
        if (url == null || !url.startsWith("kiero://billing/")) return false;
        final Uri uri = Uri.parse(url);
        final String cmd = uri.getLastPathSegment();
        final String dir = uri.getQueryParameter("dir");
        activity.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                if (instance == null) instance = new KierOBilling(activity);
                if (dir != null && dir.length() > 0) instance.saveDir = dir;
                if ("init".equals(cmd)) {
                    instance.write();
                    instance.connect();
                } else if ("buy".equals(cmd)) {
                    instance.buy();
                } else if ("restore".equals(cmd)) {
                    instance.connectAndRefresh();
                }
            }
        });
        return true;
    }

    private void connect() {
        if (client != null && client.isReady()) {
            refreshPurchases();
            return;
        }
        if (client == null) {
            client = BillingClient.newBuilder(activity)
                .setListener(this)
                .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
                .enableAutoServiceReconnection()
                .build();
        }
        client.startConnection(new BillingClientStateListener() {
            @Override
            public void onBillingSetupFinished(BillingResult result) {
                if (result.getResponseCode() == BillingClient.BillingResponseCode.OK) {
                    if ("idle".equals(status) || "unavailable".equals(status)) status = "ready";
                    queryProduct();
                    refreshPurchases();
                } else {
                    Log.w(TAG, "setup failed: " + result.getDebugMessage());
                    status = "unavailable";
                    buyWhenReady = false;
                    restoreRequested = false;
                    write();
                }
            }

            @Override
            public void onBillingServiceDisconnected() {
                Log.w(TAG, "service disconnected");
            }
        });
    }

    private void connectAndRefresh() {
        restoreRequested = true;
        connect();
    }

    private void queryProduct() {
        QueryProductDetailsParams params = QueryProductDetailsParams.newBuilder()
            .setProductList(Collections.singletonList(
                QueryProductDetailsParams.Product.newBuilder()
                    .setProductId(PRODUCT_ID)
                    .setProductType(BillingClient.ProductType.INAPP)
                    .build()))
            .build();
        client.queryProductDetailsAsync(params, (result, details) -> {
            List<ProductDetails> list = details != null ? details.getProductDetailsList() : null;
            if (result.getResponseCode() == BillingClient.BillingResponseCode.OK && list != null && !list.isEmpty()) {
                product = list.get(0);
                ProductDetails.OneTimePurchaseOfferDetails offer = product.getOneTimePurchaseOfferDetails();
                if (offer != null) price = offer.getFormattedPrice();
            } else {
                Log.w(TAG, "product not found: " + result.getDebugMessage());
            }
            write();
            if (buyWhenReady) {
                buyWhenReady = false;
                activity.runOnUiThread(this::launchFlow);
            }
        });
    }

    private void refreshPurchases() {
        client.queryPurchasesAsync(
            QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.INAPP).build(),
            (result, purchases) -> {
                if (result.getResponseCode() == BillingClient.BillingResponseCode.OK) {
                    boolean found = false;
                    for (Purchase p : purchases) {
                        if (p.getProducts().contains(PRODUCT_ID)
                            && p.getPurchaseState() == Purchase.PurchaseState.PURCHASED) {
                            found = true;
                            acknowledge(p);
                        }
                    }
                    // Zakup raz potwierdzony nie jest cofany przez chwilowy brak danych.
                    if (found) owned = true;
                    if (restoreRequested) {
                        restoreRequested = false;
                        status = owned ? "ok" : "notfound";
                    }
                } else if (restoreRequested) {
                    restoreRequested = false;
                    status = "error";
                }
                write();
            });
    }

    private void buy() {
        if (owned) {
            status = "ok";
            write();
            return;
        }
        status = "buying";
        write();
        if (client == null || !client.isReady() || product == null) {
            buyWhenReady = true;
            connect();
            return;
        }
        launchFlow();
    }

    private void launchFlow() {
        if (product == null) {
            status = "error";
            write();
            return;
        }
        BillingFlowParams params = BillingFlowParams.newBuilder()
            .setProductDetailsParamsList(Collections.singletonList(
                BillingFlowParams.ProductDetailsParams.newBuilder()
                    .setProductDetails(product)
                    .build()))
            .build();
        BillingResult result = client.launchBillingFlow(activity, params);
        int code = result.getResponseCode();
        if (code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED) {
            owned = true;
            status = "ok";
            write();
        } else if (code != BillingClient.BillingResponseCode.OK) {
            Log.w(TAG, "launch failed: " + result.getDebugMessage());
            status = "error";
            write();
        }
    }

    @Override
    public void onPurchasesUpdated(BillingResult result, List<Purchase> purchases) {
        int code = result.getResponseCode();
        if (code == BillingClient.BillingResponseCode.OK && purchases != null) {
            for (Purchase p : purchases) {
                if (!p.getProducts().contains(PRODUCT_ID)) continue;
                if (p.getPurchaseState() == Purchase.PurchaseState.PURCHASED) {
                    owned = true;
                    status = "ok";
                    acknowledge(p);
                } else if (p.getPurchaseState() == Purchase.PurchaseState.PENDING) {
                    status = "pending";
                }
            }
        } else if (code == BillingClient.BillingResponseCode.USER_CANCELED) {
            status = "cancel";
        } else if (code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED) {
            owned = true;
            status = "ok";
            refreshPurchases();
        } else {
            Log.w(TAG, "purchase failed: " + result.getDebugMessage());
            status = "error";
        }
        write();
    }

    private void acknowledge(Purchase p) {
        if (p.isAcknowledged()) return;
        AcknowledgePurchaseParams params = AcknowledgePurchaseParams.newBuilder()
            .setPurchaseToken(p.getPurchaseToken())
            .build();
        client.acknowledgePurchase(params, r -> {
            if (r.getResponseCode() != BillingClient.BillingResponseCode.OK) {
                Log.w(TAG, "acknowledge failed: " + r.getDebugMessage());
            }
        });
    }

    // billing.txt: proste linie klucz=wartosc, czytane przez gre.
    private synchronized void write() {
        if (saveDir == null) return;
        seq++;
        String text = "owned=" + (owned ? "1" : "0") + "\n"
            + "status=" + status + "\n"
            + "price=" + (price == null ? "" : price) + "\n"
            + "seq=" + seq + "\n"
            // KierO: jezyk i kraj telefonu (pierwszy start: jezyk aplikacji = jezyk telefonu)
            + "lang=" + java.util.Locale.getDefault().getLanguage() + "\n"
            + "country=" + java.util.Locale.getDefault().getCountry() + "\n";
        try {
            File dir = new File(saveDir);
            if (!dir.exists()) dir.mkdirs();
            File tmp = new File(dir, "billing.tmp");
            FileOutputStream out = new FileOutputStream(tmp);
            out.write(text.getBytes(StandardCharsets.UTF_8));
            out.close();
            File target = new File(dir, "billing.txt");
            if (!tmp.renameTo(target)) {
                FileOutputStream o2 = new FileOutputStream(target);
                o2.write(text.getBytes(StandardCharsets.UTF_8));
                o2.close();
                tmp.delete();
            }
        } catch (Exception e) {
            Log.w(TAG, "write failed", e);
        }
    }
}
