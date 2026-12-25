package ir.mservices.market;

import android.app.Activity;
import android.graphics.Color;
import android.os.Bundle;
import android.os.Handler;
import android.util.Log;
import android.widget.TextView;

/** The payment window of the shop that stands in for Myket: decides by itself after some seconds. */
public class Window extends Activity {
	@Override public void onCreate(Bundle s) {
		super.onCreate(s);
		final String m = Till.mode(this), sku = getIntent().getStringExtra("sku");
		TextView t = new TextView(this);
		t.setText("FAKE SHOP\n" + sku + "\n" + m); t.setTextSize(30); t.setTextColor(Color.WHITE); t.setBackgroundColor(Color.rgb(0, 90, 60));
		setContentView(t);
		new Handler().postDelayed(() -> {
			if (!m.equals("cancel")) {
				String token = "t" + System.nanoTime();
				Till.book(this).edit().putString(token, "{\"orderId\":\"" + token + "\",\"packageName\":\"" + getIntent().getStringExtra("who") + "\",\"productId\":\"" + sku
					+ "\",\"purchaseTime\":1,\"purchaseState\":0,\"developerPayload\":\"\",\"purchaseToken\":\"" + token + "\"}").commit();
				Log.i("FakeShop", "sold " + sku + " " + token);
			}
			new Handler().postDelayed(() -> { setResult(m.equals("cancel") ? RESULT_CANCELED : RESULT_OK); finish(); }, m.equals("slow") ? 15000 : 500);
		}, 2500);
	}
}
