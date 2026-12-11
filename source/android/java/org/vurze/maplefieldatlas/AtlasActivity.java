package org.vurze.maplefieldatlas;

import android.app.Activity;
import android.graphics.Color;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.KeyEvent;
import android.view.inputmethod.EditorInfo;
import android.widget.EditText;
import android.widget.LinearLayout;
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
    private static final String ASSET = "Maple-Field-Atlas-R13.html";
    private static final String GUIDE_URL = "file:///android_asset/Maple-Field-Atlas-R13.html";

    private static final class OfflineClient extends WebViewClient {
        @Override public boolean shouldOverrideUrlLoading(WebView view, String url) {
            return url == null || !url.startsWith(GUIDE_URL + "#");
        }
    }

    private static final class PageFind implements TextWatcher, TextView.OnEditorActionListener {
        private final WebView view;
        PageFind(WebView view) { this.view = view; }
        @Override public void beforeTextChanged(CharSequence s, int start, int count, int after) {}
        @Override public void afterTextChanged(Editable text) {}
        @Override public void onTextChanged(CharSequence text, int start, int before, int count) {
            if (text.length() == 0) view.clearMatches();
            else view.findAllAsync(text.toString());
        }
        @Override public boolean onEditorAction(TextView field, int action, KeyEvent event) {
            if (action == EditorInfo.IME_ACTION_NEXT ||
                (event != null && event.getKeyCode() == KeyEvent.KEYCODE_ENTER &&
                 event.getAction() == KeyEvent.ACTION_DOWN)) {
                view.findNext(true);
                return true;
            }
            return false;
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
        EditText find = new EditText(this);
        find.setSingleLine(true);
        find.setHint("Find in this tab");
        find.setImeOptions(EditorInfo.IME_ACTION_NEXT);
        PageFind search = new PageFind(view);
        find.addTextChangedListener(search);
        find.setOnEditorActionListener(search);
        LinearLayout layout = new LinearLayout(this);
        layout.setOrientation(LinearLayout.VERTICAL);
        layout.setFocusableInTouchMode(true);
        layout.addView(find, new LinearLayout.LayoutParams(-1, -2));
        layout.addView(view, new LinearLayout.LayoutParams(-1, 0, 1));
        setContentView(layout);
        layout.requestFocus();
        view.loadDataWithBaseURL(GUIDE_URL, html, "text/html", "UTF-8", null);
    }
}
