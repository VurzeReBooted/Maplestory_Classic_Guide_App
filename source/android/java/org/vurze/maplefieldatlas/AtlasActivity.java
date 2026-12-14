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

/** Android shell only. Guide content and interaction are emitted by Vurze. */
public final class AtlasActivity extends Activity {
    private static final String GUIDE_URL = "file:///android_asset/Maple-Field-Atlas-R18.html";

    private static final class OfflineClient extends WebViewClient {
        @Override public boolean shouldOverrideUrlLoading(WebView view, String url) {
            return !GUIDE_URL.equals(url) && (url == null || !url.startsWith(GUIDE_URL + "#"));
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
        WebView view = new WebView(this);
        view.setBackgroundColor(Color.rgb(16, 24, 32));
        WebSettings s = view.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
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
        // Let WebView stream the packaged guide without copying the full
        // illustrated page through a byte array, a Java String and JNI.
        view.loadUrl(GUIDE_URL);
    }
}
