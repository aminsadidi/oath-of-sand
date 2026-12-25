package ir.mservices.market;

import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Binder;
import android.os.Bundle;
import android.os.IBinder;
import android.os.Parcel;
import android.provider.Settings;
import android.util.Base64;
import android.util.Log;
import java.security.KeyFactory;
import java.security.Signature;
import java.security.spec.PKCS8EncodedKeySpec;
import java.util.ArrayList;

/**
 * Stands in for Myket on emulated phones, so that paying can be tried without money. Answers like its billing service.
 * "settings put global fakeshop pay|cancel|slow|wrong|v2" says what the next buyer does.
 */
public class Till extends Service {
	static String mode(Context c) { String m = Settings.Global.getString(c.getContentResolver(), "fakeshop"); return m == null ? "pay" : m; }
	static SharedPreferences book(Context c) { return c.getSharedPreferences("sold", 0); }

	static String sign(String data) throws Exception {
		Signature s = Signature.getInstance("SHA1withRSA");
		s.initSign(KeyFactory.getInstance("RSA").generatePrivate(new PKCS8EncodedKeySpec(Base64.decode(Key.PRIVATE, 0))));
		s.update(data.getBytes("UTF-8"));
		return Base64.encodeToString(s.sign(), Base64.NO_WRAP);
	}

	@Override public IBinder onBind(Intent i) {
		return new Binder() {
			@Override protected boolean onTransact(int what, Parcel in, Parcel out, int flags) {
				if (what < 1 || what > 7) return false;
				in.enforceInterface("com.android.vending.billing.IInAppBillingService");
				in.readInt();
				Bundle b = new Bundle();
				b.putInt("RESPONSE_CODE", 0);
				try {
					if (what == 7) {
						b.putBoolean("INTENT_V2_SUPPORT", mode(Till.this).equals("v2"));
					} else {
						String who = in.readString();
						if (what == 5) {
							String token = in.readString();
							boolean had = book(Till.this).contains(token);
							book(Till.this).edit().remove(token).commit();
							Log.i("FakeShop", "consumed " + token + " " + had);
							out.writeNoException(); out.writeInt(had ? 0 : 8);
							return true;
						}
						String a = in.readString();
						if (what == 1) { out.writeNoException(); out.writeInt(0); return true; }
						if (what == 2) {
							in.readInt();
							ArrayList<String> all = new ArrayList<>();
							for (String id : Bundle.CREATOR.createFromParcel(in).getStringArrayList("ITEM_ID_LIST"))
								all.add("{\"productId\":\"" + id + "\",\"type\":\"inapp\",\"price\":\"۱۲٬۳۴۵ تومان\",\"title\":\"" + id + "\",\"description\":\"\"}");
							b.putStringArrayList("DETAILS_LIST", all);
						} else if (what == 4) {
							ArrayList<String> data = new ArrayList<>(), signs = new ArrayList<>(), ids = new ArrayList<>();
							for (Object o : book(Till.this).getAll().values()) {
								String d = (String) o;
								ids.add(d); data.add(d);
								signs.add(sign(mode(Till.this).equals("wrong") ? d + " " : d));
							}
							b.putStringArrayList("INAPP_PURCHASE_ITEM_LIST", ids);
							b.putStringArrayList("INAPP_PURCHASE_DATA_LIST", data);
							b.putStringArrayList("INAPP_DATA_SIGNATURE_LIST", signs);
						} else {
							Intent w = new Intent(Till.this, Window.class).putExtra("sku", a).putExtra("who", who);
							if (what == 6) b.putParcelable("BUY_INTENT", w);
							else b.putParcelable("BUY_INTENT", PendingIntent.getActivity(Till.this, 1, w, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE));
						}
					}
				} catch (Exception e) { Log.e("FakeShop", "till", e); b.putInt("RESPONSE_CODE", 6); }
				out.writeNoException();
				out.writeInt(1);
				b.writeToParcel(out, 1);
				return true;
			}
		};
	}
}
