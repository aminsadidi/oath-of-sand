package ir.oathofsand;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.PorterDuff;
import android.graphics.PorterDuffXfermode;
import android.graphics.drawable.Icon;
import android.os.Build;
import android.util.Log;
import org.json.JSONArray;
import org.json.JSONObject;

/** Rings before a fight while the game is shut, and hangs the bells up again after the phone was off (Phone.java). */
public final class Bell extends BroadcastReceiver {
	static final String RING = "ir.oathofsand.RING";
	static final int ID = 1;
	private static final String CHANNEL = "fight";
	private static final int GATE = 120;              // seconds after the beginning in which it is still worth running

	@Override public void onReceive(Context c, Intent i) {
		try {
			if (!RING.equals(i.getAction())) { Phone.hang(c); return; }
			JSONArray l = new JSONArray(c.getSharedPreferences(Phone.BOX, Context.MODE_PRIVATE).getString(Phone.LIST, "[]"));
			int n = i.getIntExtra("n", -1);
			if (n < 0 || n >= l.length()) return;
			JSONObject b = l.getJSONObject(n);
			if (b.getLong("at") * 1000 - System.currentTimeMillis() > Phone.NEAR) { Phone.hang(c, n, b.getLong("at")); return; }
			if (Phone.front || !Phone.may(c)) { Log.i(Phone.TAG, "no need to ring"); return; }
			long left = b.getLong("fight") - System.currentTimeMillis() / 1000;
			if (left < -GATE) { Log.i(Phone.TAG, "too late to ring"); return; }
			String text = left < 60 ? "دروازه باز شد! همین حالا بیا." : b.getString("text").replace("%s", persian((left + 30) / 60));
			ring(c, b.getString("head"), text, Math.max(left, 0) + GATE);
		} catch (Exception e) { Log.w(Phone.TAG, "ring", e); }
	}

	private static void ring(Context c, String head, String text, long good) {
		NotificationManager m = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
		Notification.Builder n;
		if (Build.VERSION.SDK_INT >= 26) {
			m.createNotificationChannel(new NotificationChannel(CHANNEL, "یادآور نبرد", NotificationManager.IMPORTANCE_DEFAULT));
			n = new Notification.Builder(c, CHANNEL).setTimeoutAfter(good * 1000);
		} else {
			n = new Notification.Builder(c).setDefaults(Notification.DEFAULT_ALL);
		}
		Intent open = c.getPackageManager().getLaunchIntentForPackage(c.getPackageName());
		n.setSmallIcon(Icon.createWithBitmap(helmet())).setColor(Color.rgb(179, 38, 26)).setContentTitle(head).setContentText(text)
			.setStyle(new Notification.BigTextStyle().bigText(text)).setAutoCancel(true).setCategory(Notification.CATEGORY_REMINDER);
		if (open != null) n.setContentIntent(PendingIntent.getActivity(c, 0, open, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE));
		m.notify(ID, n.build());
		Log.i(Phone.TAG, "rang " + head);
	}

	/** The bar of the phone only takes one colour: a helmet with a crest, drawn here, so the game needs no resource of its own. */
	private static Bitmap helmet() {
		Bitmap b = Bitmap.createBitmap(96, 96, Bitmap.Config.ARGB_8888);
		Canvas k = new Canvas(b);
		Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
		p.setColor(Color.WHITE);
		Path crest = new Path();
		crest.moveTo(14, 44); crest.cubicTo(14, -6, 82, -6, 82, 44); crest.lineTo(70, 44); crest.cubicTo(68, 16, 28, 16, 26, 44); crest.close();
		k.drawPath(crest, p);
		Path head = new Path();
		head.moveTo(24, 92); head.lineTo(24, 50); head.cubicTo(24, 16, 72, 16, 72, 50); head.lineTo(72, 92); head.lineTo(56, 92); head.lineTo(48, 76); head.lineTo(40, 92); head.close();
		p.setXfermode(new PorterDuffXfermode(PorterDuff.Mode.CLEAR)); p.setStyle(Paint.Style.STROKE); p.setStrokeWidth(7);
		k.drawPath(head, p);
		p.setXfermode(null); p.setStyle(Paint.Style.FILL);
		k.drawPath(head, p);
		p.setXfermode(new PorterDuffXfermode(PorterDuff.Mode.CLEAR));
		k.drawRoundRect(31, 48, 45, 57, 4, 4, p); k.drawRoundRect(51, 48, 65, 57, 4, 4, p); k.drawRect(45, 52, 51, 92, p);
		return b;
	}

	private static String persian(long n) {
		StringBuilder s = new StringBuilder();
		for (char d : Long.toString(n).toCharArray()) s.append((char) ('۰' + d - '0'));
		return s.toString();
	}
}
