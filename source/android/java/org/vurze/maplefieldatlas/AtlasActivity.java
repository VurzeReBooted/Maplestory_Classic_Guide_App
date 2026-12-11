package org.vurze.maplefieldatlas;

import android.app.Activity;
import android.graphics.Color;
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
    private static final String ASSET = "Maple-Field-Atlas-R06.html";
    private static final String GUIDE_URL = "https://atlas.invalid/index.html";

    private static final class OfflineClient extends WebViewClient {
        @Override public boolean shouldOverrideUrlLoading(WebView view, String url) {
            return url == null || !url.startsWith(GUIDE_URL + "#");
        }
    }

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
        view.setWebViewClient(new OfflineClient());
        setContentView(view);
        view.loadDataWithBaseURL(GUIDE_URL, html, "text/html", "UTF-8", null);
    }
}
