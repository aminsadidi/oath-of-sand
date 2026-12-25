package ir.oathofsand;

import android.app.Activity;
import android.app.ActivityOptions;
import android.app.PendingIntent;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.ServiceConnection;
import android.os.Build;
import android.os.Bundle;
import android.os.IBinder;
import android.os.Parcel;
import android.util.Base64;
import android.util.Log;
import java.security.KeyFactory;
import java.security.Signature;
import java.security.spec.X509EncodedKeySpec;
import java.util.ArrayList;
import java.util.concurrent.ConcurrentLinkedQueue;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.json.JSONObject;

/**
 * The payment of Myket, spoken to directly (its service com.android.vending.billing.IInAppBillingService, version 3).
 * The game (src/ui/pay.gd) calls the static methods and collects the answers with take(). What was bought is never taken
 * from the answer of the payment window, only from the list of purchases of the store: so nothing is lost when the game
 * or the phone dies while somebody pays. Only purchases signed with the key of this game are passed on.
 */
public final class Shop {
	private static final String TAG = "OathShop";
	private static final String MARKET = "ir.mservices.market";
	private static final String SERVICE = "com.android.vending.billing.IInAppBillingService";
	private static final int DETAILS = 2, BUY = 3, OWNED = 4, CONSUME = 5, BUY_V2 = 6, CONFIG = 7;       // order in the .aidl of the store
	private static final int API = 3, REQUEST = 7301;
	private static final ExecutorService line = Executors.newSingleThreadExecutor();
	private static final ConcurrentLinkedQueue<String> answers = new ConcurrentLinkedQueue<>();
	private static volatile IBinder store;
	private static ServiceConnection wire;
	private static Context app;

	private Shop() {}

	/** The next answer as JSON, "" when there is none. */
	public static String take() {
		String s = answers.poll();
		return s == null ? "" : s;
	}

	/** Everything that is paid for and not handed over yet: {"what":"owned","data":...} each, then {"what":"listed"}. */
	public static void look(final Activity a, final String key) {
		run(a, "look", () -> {
			String more = null;
			do {
				final String from = more;
				Bundle b = ask(OWNED, p -> { p.writeInt(API); p.writeString(app.getPackageName()); p.writeString("inapp"); p.writeString(from); });
				int code = code(b);
				if (code != 0) { say("no", "look", code); return; }
				ArrayList<String> data = b.getStringArrayList("INAPP_PURCHASE_DATA_LIST"), signs = b.getStringArrayList("INAPP_DATA_SIGNATURE_LIST");
				for (int i = 0; data != null && i < data.size(); i++) {
					if (signs != null && i < signs.size() && signed(key, data.get(i), signs.get(i))) say("owned", data.get(i), 0);
					else Log.w(TAG, "a purchase without the right signature is ignored");
				}
				more = b.getString("INAPP_CONTINUATION_TOKEN");
			} while (more != null && !more.isEmpty());
			say("listed", "", 0);
		});
	}

	/** What the store really asks for each product (names divided by commas): {"what":"price","data":...} each. */
	public static void prices(final Activity a, final String names) {
		run(a, "prices", () -> {
			ArrayList<String> ids = new ArrayList<>(java.util.Arrays.asList(names.split(",")));
			Bundle q = new Bundle();
			q.putStringArrayList("ITEM_ID_LIST", ids);
			Bundle b = ask(DETAILS, p -> { p.writeInt(API); p.writeString(app.getPackageName()); p.writeString("inapp"); p.writeInt(1); q.writeToParcel(p, 0); });
			ArrayList<String> all = b.getStringArrayList("DETAILS_LIST");
			for (int i = 0; all != null && i < all.size(); i++) say("price", all.get(i), 0);
		});
	}

	/** Opens the payment window: {"what":"open"} or {"what":"no"}. */
	public static void buy(final Activity a, final String product) {
		run(a, "buy", () -> {
			Bundle c = ask(CONFIG, p -> p.writeInt(API));
			boolean v2 = c != null && c.getBoolean("INTENT_V2_SUPPORT");
			Bundle b = ask(v2 ? BUY_V2 : BUY, p -> { p.writeInt(API); p.writeString(app.getPackageName()); p.writeString(product); p.writeString("inapp"); p.writeString(""); });
			int code = code(b);
			if (code != 0) { say("no", "buy", code); return; }
			final Object window = b.getParcelable("BUY_INTENT");
			a.runOnUiThread(() -> {
				try {
					Bundle may = null;
					if (Build.VERSION.SDK_INT >= 34)          // the window belongs to the store, which is in the back: from Android 14 on we have to vouch for it
						may = ActivityOptions.makeBasic().setPendingIntentBackgroundActivityStartMode(ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED).toBundle();
					if (window instanceof PendingIntent) a.startIntentSenderForResult(((PendingIntent) window).getIntentSender(), REQUEST, new Intent(), 0, 0, 0, may);
					else a.startActivityForResult((Intent) window, REQUEST);
					say("open", product, 0);
				} catch (Exception e) {
					Log.w(TAG, "the payment window did not open", e);
					say("no", "buy", -2);
				}
			});
		});
	}

	/** Tells the store that the goods were handed over; only then they can be bought again. */
	public static void done(final Activity a, final String token) {
		run(a, "done", () -> {
			Parcel in = Parcel.obtain(), out = Parcel.obtain();
			try {
				in.writeInterfaceToken(SERVICE);
				in.writeInt(API); in.writeString(app.getPackageName()); in.writeString(token);
				store.transact(CONSUME, in, out, 0);
				out.readException();
				int code = out.readInt();
				say(code == 0 ? "consumed" : "no", code == 0 ? token : "done", code);
			} finally { in.recycle(); out.recycle(); }
		});
	}

	// ------------------------------------------------------------------ inside

	private interface Work { void go() throws Exception; }
	private interface Fill { void in(Parcel p); }

	private static void run(final Activity a, final String name, final Work w) {
		line.execute(() -> {
			try {
				if (!bound(a)) { say("no", name, -1); return; }
				w.go();
			} catch (Exception e) {
				Log.w(TAG, name, e);
				store = null;
				say("no", name, -2);
			}
		});
	}

	private static boolean bound(Activity a) throws InterruptedException {
		if (store != null && store.isBinderAlive()) return true;
		app = a.getApplicationContext();
		if (wire != null) { try { app.unbindService(wire); } catch (Exception e) { /* it was gone */ } }
		wire = new ServiceConnection() {
			@Override public void onServiceConnected(ComponentName n, IBinder b) { store = b; }
			@Override public void onServiceDisconnected(ComponentName n) { store = null; }
		};
		store = null;
		if (!app.bindService(new Intent(MARKET + ".InAppBillingService.BIND").setPackage(MARKET), wire, Context.BIND_AUTO_CREATE)) return false;
		for (int i = 0; i < 80 && store == null; i++) Thread.sleep(100);
		return store != null;
	}

	private static Bundle ask(int what, Fill f) throws Exception {
		Parcel in = Parcel.obtain(), out = Parcel.obtain();
		try {
			in.writeInterfaceToken(SERVICE);
			f.in(in);
			if (!store.transact(what, in, out, 0)) return null;              // an old store does not know the question
			out.readException();
			Bundle b = out.readInt() != 0 ? Bundle.CREATOR.createFromParcel(out) : null;
			if (b != null) b.setClassLoader(Shop.class.getClassLoader());
			return b;
		} finally { in.recycle(); out.recycle(); }
	}

	private static int code(Bundle b) {
		if (b == null) return 6;
		Object o = b.get("RESPONSE_CODE");
		return o instanceof Number ? ((Number) o).intValue() : 0;             // some stores leave out the zero
	}

	private static boolean signed(String key, String data, String sign) {
		try {
			Signature s = Signature.getInstance("SHA1withRSA");
			s.initVerify(KeyFactory.getInstance("RSA").generatePublic(new X509EncodedKeySpec(Base64.decode(key, Base64.DEFAULT))));
			s.update(data.getBytes("UTF-8"));
			return s.verify(Base64.decode(sign, Base64.DEFAULT));
		} catch (Exception e) {
			Log.w(TAG, "signature", e);
			return false;
		}
	}

	private static void say(String what, String data, int code) {
		try {
			answers.add(new JSONObject().put("what", what).put("data", data).put("code", code).toString());
			Log.i(TAG, what + " " + code + ("price".equals(what) || "open".equals(what) ? " " + data : ""));
		} catch (Exception e) { Log.w(TAG, e); }
	}
}
