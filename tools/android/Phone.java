package ir.oathofsand;

import android.Manifest;
import android.app.Activity;
import android.app.AlarmManager;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.ClipData;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import android.util.Log;
import java.io.File;
import org.json.JSONArray;

/**
 * What the phone does for the game (src/ui/device.gd): hands a file to another app, and rings before a fight (Bell.java).
 * The bells need no permission of their own; each knows the hour of its fight and counts the minutes only when it rings.
 */
public final class Phone {
	static final String TAG = "OathPhone", BOX = "bells", LIST = "list";
	static final long NEAR = 360000, HOUR = 3600000;                   // milliseconds
	private static final int MOST = 4, REQUEST = 7302;
	static volatile boolean front;             // the player is looking at the game: nothing to remind of

	private Phone() {}

	/** Opens the list of apps that take the file. False if there is none. */
	public static boolean send(final Activity a, final String path, final String kind, final String head, final String text) {
		try {
			final Uri u = (Uri) Class.forName("androidx.core.content.FileProvider").getMethod("getUriForFile", Context.class, String.class, File.class)
				.invoke(null, a, a.getPackageName() + ".fileprovider", new File(path));
			final Intent i = new Intent(Intent.ACTION_SEND).setType(kind).putExtra(Intent.EXTRA_STREAM, u).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
			if (!text.isEmpty()) i.putExtra(Intent.EXTRA_TEXT, text);
			i.setClipData(ClipData.newRawUri(null, u));                    // older Androids pass the right to read on only this way
			a.runOnUiThread(() -> {
				try {
					a.startActivity(Intent.createChooser(i, head));
					Log.i(TAG, "sent " + kind);
				} catch (Exception e) { Log.w(TAG, "send", e); }
			});
			return true;
		} catch (Exception e) {
			Log.w(TAG, "send", e);
			return false;
		}
	}

	/** May the game ring? */
	public static boolean may(Context c) {
		return ((NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE)).areNotificationsEnabled();
	}

	/** Asks the player; Android shows its question only twice, after that only the settings of the phone help. */
	public static void ask(final Activity a) {
		if (may(a)) return;
		a.runOnUiThread(() -> {
			try {
				SharedPreferences box = a.getSharedPreferences(BOX, Context.MODE_PRIVATE);
				boolean asked = box.getBoolean("asked", false);
				boolean can = Build.VERSION.SDK_INT >= 33 && a.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED;
				if (can && (!asked || a.shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS))) {
					box.edit().putBoolean("asked", true).apply();
					a.requestPermissions(new String[] {Manifest.permission.POST_NOTIFICATIONS}, REQUEST);
				} else if (Build.VERSION.SDK_INT >= 26) {
					a.startActivity(new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, a.getPackageName()));
				} else {
					a.startActivity(new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", a.getPackageName(), null)));
				}
			} catch (Exception e) { Log.w(TAG, "ask", e); }
		});
	}

	/** The player came (what still hangs in the bar is old) or went. */
	public static void here(Context c, boolean is) {
		front = is;
		if (is) ((NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE)).cancel(Bell.ID);
	}

	/** Instead of all bells before: [{"at","fight","head","text"}], seconds since 1970. "[]" = silence. */
	public static void bells(Context c, String list) {
		c.getSharedPreferences(BOX, Context.MODE_PRIVATE).edit().putString(LIST, list).apply();
		hang(c);
	}

	static void hang(Context c) {
		try {
			JSONArray l = new JSONArray(c.getSharedPreferences(BOX, Context.MODE_PRIVATE).getString(LIST, "[]"));
			AlarmManager m = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
			for (int i = 0; i < MOST; i++) {
				m.cancel(pull(c, i));
				if (i < l.length()) hang(c, i, l.getJSONObject(i).getLong("at"));
			}
			Log.i(TAG, "bells " + l.length());
		} catch (Exception e) { Log.w(TAG, "bells", e); }
	}

	/**
	 * From Android 12 on an alarm without a special permission may come an hour late, or late by three quarters of the time
	 * it was set ahead: after the fight. So the phone is woken early enough to be in time even then, and sets the next,
	 * shorter one, until the hour is near (Bell.java).
	 */
	static void hang(Context c, int i, long at) {
		AlarmManager m = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
		long now = System.currentTimeMillis(), f = at * 1000 - now;
		if (f <= 0) return;
		if (Build.VERSION.SDK_INT < 31) m.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at * 1000, pull(c, i));
		else m.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, now + (f <= NEAR ? f : Math.max(f * 55 / 100, f - HOUR)), pull(c, i));
	}

	private static PendingIntent pull(Context c, int i) {
		return PendingIntent.getBroadcast(c, i, new Intent(c, Bell.class).setAction(Bell.RING).putExtra("n", i), PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
	}
}
