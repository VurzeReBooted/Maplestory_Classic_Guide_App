package org.vurze.maplefieldatlas;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.graphics.Color;
import android.net.Uri;
import android.os.Bundle;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.TextView;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;

/** Android shell only. Guide content and interaction are emitted by Vurze. */
public final class AtlasActivity extends Activity {
    private static final String ASSET = "Maple-Field-Atlas-R04.html";
    private static final String GUIDE_URL = "https://atlas.invalid/index.html";

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        final String html;
        try (InputStream in = getAssets().open(ASSET);
             ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            byte[] buffer = new byte[8192];
            int count;
            while ((count = in.read(buffer)) != -1) { out.write(buffer, 0, count); }
            html = out.toString("UTF-8");
        } catch (IOException missingAsset) {
            TextView error = new TextView(this);
            error.setText("The offline guide was not found in this build.");
            error.setPadding(32, 32, 32, 32);
            setContentView(error);
            return;
        }

        WebView view = new WebView(this);
        view.setBackgroundColor(Color.rgb(16, 24, 32));
        WebSettings s = view.getSettings();
        s.setJavaScriptEnabled(false);
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        s.setBlockNetworkLoads(true);
        s.setSupportMultipleWindows(false);
        view.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView w, String url) {
                if (url.startsWith(GUIDE_URL + "#")) { return false; }
                Uri u = Uri.parse(url);
                String h = u.getHost();
                boolean approved = "www.nexon.com".equals(h) || "ms-classic.com".equals(h)
                     || "classicmaplewiki.com".equals(h) || "gcmaple.com".equals(h)
                     || "maplelandhub.com".equals(h) || "meowdb.com".equals(h)
                     || "sixpath.wiki".equals(h) || "classicmaple.wiki".equals(h)
                     || "maplescanner.com".equals(h) || "github.com".equals(h)
                     || "metacw.com".equals(h) || "mscwmegaphone.com".equals(h);
                if ("https".equals(u.getScheme()) && approved) {
                    try { startActivity(new Intent(Intent.ACTION_VIEW, u)); }
                    catch (ActivityNotFoundException noBrowser) { /* Offline guide stays open. */ }
                }
                return true;
            }
        });
        setContentView(view);
        view.loadDataWithBaseURL(GUIDE_URL, html, "text/html", "UTF-8", null);
    }
}
