"""Plays the installed game on an Android phone through adb, the way the system passes touches to it.
phone_play.py <apk> <WxH> <folder> [seed] [language] [size of the letters] [dark 0/1] [gestural|threebutton] [story]
Lines that start with CRASH, BLANK or BAD are faults; the saves in <folder>/saves are checked afterwards by tools/save_check.gd."""
import datetime, os, random, re, struct, subprocess, sys, time, zlib

PKG = "ir.oathofsand.game"
W, H = map(int, sys.argv[2].split("x"))
OUT = sys.argv[3]
SEED, LOCALE, FONT, DARK, NAV, STORY = (sys.argv[4:] + ["1", "en-US", "1.0", "0", "gestural", "days"][len(sys.argv) - 4:])[:6]
SEED = int(SEED)
DAYS = {"days": 5, "long": 14, "old": 3, "shop": 0, "keep": 1, "season": 42}.get(STORY, 1)
os.makedirs(OUT + "/saves", exist_ok=True)
random.seed(SEED)
shots = 0
faults = 0
U = min(W / 720.0, H / 1280.0)            # one unit of the game (720 x 1280 at least)


def adb(*a, t=60):
    try:
        return subprocess.run(["adb", *a], capture_output=True, timeout=t).stdout
    except subprocess.TimeoutExpired:
        print("SLOW adb", " ".join(a)[:80])
        return b""


def sh(c, t=60):
    return adb("shell", c, t=t).decode(errors="replace").strip()


def fault(text):
    global faults
    faults += 1
    print(text)


def picture():
    """A screenshot. An old emulator sometimes breaks off in the middle of one: then once more."""
    p = b""
    for _ in range(4):
        p = adb("exec-out", "screencap", "-p")
        if p[-8:-4] == b"IEND":
            break
        time.sleep(2)
    return p if p[-8:-4] == b"IEND" else b""


def shades(png, top=0.125):
    """How many different grey levels a screenshot has below <top>: a dead or empty screen has almost none."""
    if png[:8] != b"\x89PNG\r\n\x1a\n":
        return 0
    at, data, w, h, kind = 8, b"", 0, 0, 6
    while at < len(png):
        n, tag = struct.unpack(">I4s", png[at:at + 8])
        if tag == b"IHDR":
            w, h, _, kind = struct.unpack(">IIBB", png[at + 8:at + 18])
        elif tag == b"IDAT":
            data += png[at + 8:at + 8 + n]
        at += n + 12
    raw = zlib.decompress(data)
    row = w * (4 if kind == 6 else 3) + 1
    return len({raw[y * row + 1 + x] for y in range(int(h * top), h, max(1, h // 60)) for x in range(0, row - 1, max(1, row // 90))})


def loading(png):
    """The picture of the start (assets/art/brand/splash.png): something in the middle, nothing below."""
    return shades(png) >= 12 and shades(png, 0.78) < 4


def shot(name, full=True):
    global shots
    shots += 1
    p = picture()
    open(f"{OUT}/{shots:02d}_{name}.png", "wb").write(p)
    if full and "turn" not in name and "size" not in name and loading(p):      # (a small window has nothing below either)
        # an emulator without a graphics card needs long for its first picture
        t = time.time()
        while loading(p) and time.time() - t < 60:
            time.sleep(3)
            p = picture()
        print(f"SLOW start before {name}: {time.time() - t:.0f} s more")
        open(f"{OUT}/{shots:02d}_{name}_started.png", "wb").write(p)
        if loading(p):
            fault(f"BAD still loading at {name}")
    n = shades(p)
    if full and n < 12:                    # slow, or really black?
        time.sleep(8)
        p = picture()
        open(f"{OUT}/{shots:02d}_{name}_later.png", "wb").write(p)
        if shades(p) < 12:
            fault(f"BLANK {name}: {n} shades")
        else:
            print("SLOW picture", name)
    if full and not front():
        fault(f"AWAY {name}: another app is in front")
        start(5)


def tap(x, y, wait=1.2):
    sh(f"input tap {int(x)} {int(y)}")
    time.sleep(wait)


def alive():
    for _ in range(4):                     # a busy phone sometimes answers with nothing
        p = sh(f"pidof {PKG}").split(" ")[0]
        if p:
            return p
        time.sleep(2)
    return ""


def front():
    """Is the game what the player sees?"""
    return any(PKG in l for l in sh("dumpsys window | grep -E 'mCurrentFocus|mFocusedApp'").splitlines())


launched = 0                               # milliseconds until the window stood


def start(wait=14):
    global launched
    r = sh(f"am start -W -n {PKG}/com.godot.game.GodotAppLauncher || am start -W -n {PKG}/com.godot.game.GodotApp", t=120)
    launched = int((re.findall(r"TotalTime: (\d+)", r) or [0])[0])
    if not alive():
        sh(f"monkey -p {PKG} -c android.intent.category.LAUNCHER 1")
    time.sleep(wait)
    return alive()


def memory(when):
    m = re.search(r"TOTAL(?: PSS:)?\s+(\d+)", sh(f"dumpsys meminfo {PKG}"))
    mb = int(m.group(1)) // 1024 if m else 0
    print(f"MEM {when}: {mb} MB")
    return mb


anew = 0


def reopened():
    """How often the log says that the game opened itself again."""
    return sh("logcat -d -s ProcessPhoenix:W").count("the game opens again")


def check(when, pid):
    now = alive()
    if now and now == pid:
        print("ok   " + when)
        return now
    if pid and re.search(rf"\(pid {pid}\) has died: (prev|cch|cac|cem|svc|bak|home|prcp)", sh("logcat -d -s ActivityManager:I")):
        print(f"ok   {when} (the phone needed its memory while the game was in the back)")
        return start()
    global anew
    n = reopened()
    if n > anew and not (now and front()):
        time.sleep(8)
        now = alive()
    if now and n > anew and front():                   # a new one since the last time; an old one excuses nothing
        anew = n
        print(f"ok   {when} (the window was built anew, the game opened again by itself)")
        return now
    fault(f"CRASH {when} ({pid} -> {now})")
    return start()


def keep(name):
    r = b""
    for _ in range(4):
        r = adb("pull", f"/data/data/{PKG}/files/save.dat", f"{OUT}/saves/{name}.dat")
        if os.path.exists(f"{OUT}/saves/{name}.dat"):
            return
        time.sleep(2)
    fault("BAD no save after " + name + ": " + r.decode(errors="replace").strip()[:120] + " | " + sh(f"whoami; ls -l /data/data/{PKG}/files | head").replace("\n", "; ")[:300])


def wild(k, many):
    r = sh(f"monkey -p {PKG} -s {SEED * 100 + k} --throttle 160 --pct-touch 76 --pct-motion 24 --pct-syskeys 0 --pct-appswitch 0 --pct-anyevent 0 --pct-nav 0 --pct-majornav 0 --pct-trackball 0 --ignore-security-exceptions {many}", t=400)
    if "CRASH" in r or "NOT RESPONDING: " + PKG in r:
        print("MONKEY", r[:1200])


def clock(day, hour, minute):
    """The date of the phone; hours are those of Tehran."""
    t = datetime.datetime(2027, 1, 10) + datetime.timedelta(days=day, hours=hour, minutes=minute) - datetime.timedelta(hours=3, minutes=30)
    sh(f"date -u {t.strftime('%m%d%H%M%Y.%S')}")


# ------------------------------------------------------------------ the phone as people have it
adb("root"); time.sleep(3); adb("wait-for-device", t=120)
for c in ["settings put global auto_time 0", "settings put global hide_error_dialogs 1", "settings put secure immersive_mode_confirmations confirmed", f"settings put system font_scale {FONT}",
          "setprop persist.sys.timezone Asia/Tehran", f"cmd uimode night {'yes' if DARK == '1' else 'no'}", f"cmd overlay enable com.android.internal.systemui.navbar.{NAV}"]:
    sh(c)
time.sleep(5)
SDK = int(sh("getprop ro.build.version.sdk") or 0)
if LOCALE != "en-US":                       # the language needs a new start of the system
    sh(f"setprop persist.sys.locale {LOCALE}; setprop ctl.restart zygote")
    time.sleep(25)
    for _ in range(60):
        if sh("getprop init.svc.bootanim") != "running" and "package:" in sh("pm path android"):
            break
        time.sleep(3)
    time.sleep(8)
clock(0, 12, 0)
adb("logcat", "-G", "8M")
adb("logcat", "-c")
FIRST = "old.apk" if STORY == "old" else sys.argv[1]      # "old": the version people already have, updated later
print(adb("install", "-r", FIRST, t=300).decode().strip())

# ------------------------------------------------------------------ the first minutes
pid = start(20)
if not pid:
    fault("CRASH first start")
    pid = start()
shot("intro")
tap(W / 2, H - 885 * U)                    # the name; the keyboard comes up
shot("keyboard")
NAME = random.choice(["100%d", "'%d%d%'", "a<b>[b]{0}", "WWWWWWWWWWWWWWWWWWWWWWWW", "\\\"\\\"%", "--"]) if STORY == "names" else "Sparta"
for again in range(3):                      # letters sent while the keyboard is still coming get lost, a person waits for it
    for _ in range(10):
        if "mInputShown=true" in sh("dumpsys input_method"):
            break
        time.sleep(1)
    time.sleep(1)
    adb("shell", "input", "text", "'" + NAME.replace("'", "") + "'"); time.sleep(2)
    if "mInputShown=true" in sh("dumpsys input_method"):      # without a keyboard "back" would leave the game
        sh("input keyevent 4"); time.sleep(1)
    shot("keyboard_gone")
    tap(W / 2, H - 92 * U, 6)
    if "save.dat" in sh(f"ls /data/data/{PKG}/files"):
        break
    print("SLOW the name did not arrive, once more")
    tap(W / 2, H - 885 * U, 2)
else:
    fault("BAD no school after three names")
shot("home")
first = memory("home")
if STORY == "shop":                        # paying at the stand-in for Myket: every purchase arrives exactly once, whatever happens
    print(adb("install", "-r", "fake.apk", t=120).decode().strip())
    def book():
        t = sh("logcat -d -s FakeShop:I")
        return t.count("sold "), len(re.findall(r"consumed \S+ true", t))
    def purchase(mode, wait=14):
        sh(f"settings put global fakeshop {mode}")
        tap(134 * U, 61 * U, 5)          # the diamonds at the top, then the daily share (it can be bought again and again)
        shot("shop_" + mode)
        tap(297 * U, 716 * U, 0.2)        # (the button stands a line lower once the share runs)
        seen = False
        for _ in range(20):
            seen = seen or "ir.mservices.market" in sh("dumpsys window | grep -E 'mCurrentFocus|mFocusedApp'")
            if seen:
                break
            time.sleep(0.3)
        shot("window_" + mode, False)
        if not seen:
            fault(f"BAD the payment window did not open ({mode})")
        time.sleep(wait)
        shot("after_" + mode)
        sh("input keyevent 4"); time.sleep(5)
    def expect(sold, taken, when):
        now = book()
        for _ in range(10):
            if now == (sold, taken):
                break
            time.sleep(2); now = book()
        print(f"{'ok  ' if now == (sold, taken) else 'BAD '} shop {when}: sold {now[0]}, handed over {now[1]}")
        if now != (sold, taken):
            fault(f"BAD expected {sold}, {taken}")
    sh(f"am force-stop {PKG}"); pid = start(20); shot("before")
    purchase("pay"); expect(1, 1, "paid")
    purchase("cancel"); expect(1, 1, "changed his mind")
    purchase("v2"); expect(2, 2, "paid, new kind of window")
    pid = check("three visits to the shop", pid)
    sh("settings put global fakeshop slow")     # paid, and the game is killed before the player is back
    tap(134 * U, 61 * U, 5); tap(297 * U, 716 * U, 6); sh(f"kill -9 $(pidof {PKG})"); time.sleep(16)
    expect(3, 2, "killed while paying")
    pid = start(20); expect(3, 3, "opened again"); shot("came_later")
    sh("settings put global fakeshop wrong")
    tap(134 * U, 61 * U, 5); tap(297 * U, 716 * U, 14); expect(4, 3, "a forged signature"); shot("forged")
    sh(f"settings put global fakeshop pay; am force-stop {PKG}"); pid = start(20); expect(4, 4, "the right one after all")
    for _ in range(2):                     # nothing comes twice
        sh(f"am force-stop {PKG}"); pid = start(16)
    expect(4, 4, "two more starts"); keep("shop")
    adb("uninstall", "ir.mservices.market"); time.sleep(3)
    tap(134 * U, 61 * U, 5); tap(297 * U, 716 * U, 1.5); shot("no_market"); time.sleep(8)
    sh("input keyevent 4"); time.sleep(1); pid = check("no Myket on the phone", pid)
def look_for(*words, tries=6):
    """The middle of something in a window of the phone itself (the game has no such names)."""
    for _ in range(tries):
        sh("uiautomator dump /sdcard/w.xml")
        t = sh("cat /sdcard/w.xml")
        for w in words:
            for n in re.findall(r"<node [^>]*>", t):
                b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n)
                if b and re.search(w if w.startswith("text=") else rf'(text|resource-id|content-desc)="[^"]*{w}', n):
                    x0, y0, x1, y1 = map(int, b.groups())
                    return (x0 + x1) / 2, (y0 + y1) / 2
        time.sleep(1.5)
    return None


def window():
    return " ".join(sh("dumpsys window | grep -E 'mCurrentFocus|mFocusedApp'").split())


def school(name):                          # each under its own name: an old copy must not pass for the new one
    keep(name)
    f = f"{OUT}/saves/{name}.dat"
    return open(f, "rb").read() if os.path.exists(f) else b""


if STORY == "keep":                        # places from tools/keep_shot.gd, 720 x 1280
    cog = (42 * U, 61 * U)
    sh("rm -f /sdcard/Download/*.sand")
    tap(*cog, 3); shot("settings")
    tap(143 * U, 621 * U, 4); shot("bell_on", False)      # the reminder; from Android 13 on the phone asks
    yes = look_for("permission_allow_button", tries=3) if SDK >= 33 else None
    if SDK >= 33 and not yes:
        fault("BAD the phone did not ask for the reminder")
    if yes:
        tap(*yes, 3)
    if "android.settings" in window():
        fault("BAD the settings of the phone opened instead of the question"); sh("input keyevent 4"); time.sleep(2)
    shot("bell_allowed")
    sh("input keyevent 4"); time.sleep(2)
    # a file to keep
    tap(*cog, 3); tap(360 * U, 723 * U, 3); shot("backup")
    tap(360 * U, 826 * U, 6); shot("picker", False)
    if SDK <= 25:   # it opens on "Recent", where nothing can be written: the menu, then the downloads
        if "mInputShown=true" in sh("dumpsys input_method"): sh("input keyevent 4"); time.sleep(2)      # the keyboard hides the button
        m = look_for("Show roots", tries=3)
        if m: tap(*m, 3)
        d = look_for('text="Downloads"', tries=3)
        if d: tap(*d, 4)
        tap(690 * U, 640 * U, 2)           # the menu stays open until somebody touches beside it
        shot("picker_downloads", False)
    ok = look_for("android:id/button1", 'SAVE"', 'Save"')
    if not ok:
        fault("BAD no window to save a file: " + window())
    for _ in range(3):                     # the first touch may only close the menu at the side
        if not ok or front():
            break
        tap(*ok, 5)
        ok = None if front() else look_for("android:id/button1", 'SAVE"', 'Save"', tries=2)
    shot("saved")
    files = sh("find /sdcard/ -name '*.sand' -size +2k 2>/dev/null").split()
    print("files", files, sh("ls -l /sdcard/Download"))
    if not files:
        fault("BAD the backup was not written")
    else:
        adb("pull", files[0], OUT + "/school.sand")
    # to another app
    tap(*cog, 3); tap(360 * U, 723 * U, 3); tap(360 * U, 738 * U, 6); shot("chooser", False)
    print("chooser:", window())
    if not re.search("Chooser|Resolver|intentresolver", window()):
        fault("BAD no list of apps to send to")
    sh("input keyevent 4"); time.sleep(3)
    if not front():
        sh("input keyevent 4"); time.sleep(3)
    pid = check("after sending", pid); sh("input keyevent 4"); time.sleep(2)
    # an older day may not come back over a newer one
    tap(*cog, 3); tap(360 * U, 723 * U, 3); tap(360 * U, 914 * U, 3); shot("ask_back"); sh("input keyevent 4"); time.sleep(1); sh("input keyevent 4"); time.sleep(2)
    before = school("before")
    # a new phone: nothing of the game is left but the file
    sh(f"am force-stop {PKG}; pm clear {PKG}"); time.sleep(2)
    pid = start(20); shot("new_phone")
    tap(94 * U, H - 61 * U, 6); shot("open_file", False)
    FILE = 'text="oath-of-sand'
    f = look_for(FILE, tries=3)
    if not f:                              # the list shows another place first: the menu, then the downloads
        m = look_for("Show roots", tries=2)
        if m:
            tap(*m, 3)
            d = look_for('Downloads"', tries=2)
            if d: tap(*d, 4)
            if SDK <= 25: tap(690 * U, 640 * U, 2)
        shot("open_file_2", False); f = look_for(FILE, tries=3)
    if not f:
        fault("BAD the file is not in the list: " + window())
    else:
        for k in range(4):
            if k % 2: sh(f"input swipe {int(f[0])} {int(f[1])} {int(f[0])} {int(f[1])} 90"); time.sleep(8)
            else: tap(*f, 8)
            if k and not front():
                print("PICKER", f, window()[:200]); open(f"{OUT}/picker_{k}.xml", "w").write(sh("cat /sdcard/w.xml")); open(f"{OUT}/picker_log.txt", "w").write("\n".join(sh("logcat -d").splitlines()[-1500:]))
            f = None if front() else look_for(FILE, tries=2)
            if not f:
                break
        if not front():                    # the keys choose a file where the finger does not
            for key in ("61", "61", "61", "61", "20", "66"):
                sh(f"input keyevent {key}"); time.sleep(1)
            time.sleep(6); print("PICKER by the keys:", bool(front())); shot("picker_keys", False)
        if not front():                    # the same list opened without the game: does a touch choose there?
            sh("am force-stop com.android.documentsui; am force-stop com.google.android.documentsui"); time.sleep(3)
            sh("am start -a android.intent.action.OPEN_DOCUMENT -c android.intent.category.OPENABLE -t '*/*'"); time.sleep(8)
            c = look_for(FILE, tries=3)
            if c: tap(*c, 8)
            print("PICKER without the game: file", c, "still open after the touch:", "documentsui" in window()); shot("picker_alone", False)
        if not front():                    # some lists only mark the file with the first touch
            o = look_for('text="(OPEN|Open|SELECT|Select)"', tries=2)
            if o: tap(*o, 8)
        shot("came_back")
        after = school("after")
        same = b"Sparta" in after and len(after) > 9000 and abs(len(after) - len(before)) < 4000
        print(f"{'ok  ' if same else 'BAD '} the school on the new phone: {len(before)} bytes before, {len(after)} after")
        if not same:
            fault("BAD the school did not come back")
        pid = check("the school came back", pid)
    # the reminder: the phone lies there with the game shut
    tap(*cog, 3); tap(143 * U, 621 * U, 4); yes = look_for("permission_allow_button", tries=3) if SDK >= 33 else None
    if yes: tap(*yes, 3)
    sh("input keyevent 4"); time.sleep(1)
    clock(1, 8, 0); time.sleep(4); shot("next_morning")
    sh("input keyevent 4"); time.sleep(3)
    sh("input keyevent 3"); time.sleep(4)
    def rang():
        return sh("logcat -d -s OathPhone:I").count("rang ")
    def list_():
        return [int(x) for x in re.findall(r"&quot;at&quot;:([\d.]+?)(?:\.0)?[,}]", sh(f"cat /data/data/{PKG}/shared_prefs/bells.xml"))]
    bells = list_()
    print("bells", [time.strftime("%m-%d %H:%M", time.gmtime(b + 12600)) for b in bells], "now", sh("date"))
    if not bells:
        fault("BAD no bell is hanging: " + sh(f"cat /data/data/{PKG}/shared_prefs/bells.xml")[:300])
    for n, at in enumerate(bells[:2]):
        if n == 0:
            sh(f"am kill {PKG}"); time.sleep(1); print("in memory:", sh(f"pidof {PKG}") or "no")
        else:                              # the phone was off in between: all alarms are gone, the game hangs them up again
            sh(f"kill -9 $(pidof {PKG})"); time.sleep(1); sh(f"am broadcast -a android.intent.action.BOOT_COMPLETED -p {PKG}"); time.sleep(3)
        old, t0 = rang(), time.time()
        t = time.gmtime(at - 25)
        sh(f"date -u {time.strftime('%m%d%H%M%Y.%S', t)}")
        while rang() == old and time.time() - t0 < 420:
            time.sleep(5)
        note = sh(f"dumpsys notification --noredact | grep -A60 'pkg={PKG}' | grep -E 'android.title|android.text' | head -4")
        print(f"bell {n}: after {time.time() - t0:.0f} s,", note)
        if rang() == old or "android.text" not in note:
            fault(f"BAD bell {n} did not ring")
        sh("cmd statusbar expand-notifications"); time.sleep(2); shot(f"bell_{n}", False)
        if n == 1:                         # a touch opens the game
            b = look_for("نبرد", tries=2)
            if b:
                tap(*b, 14)
                if not front(): fault("BAD the reminder did not open the game")
            else:
                print("NOTE the reminder was not found in the bar"); sh("cmd statusbar collapse")
        sh("cmd statusbar collapse"); time.sleep(1)
    pid = start(12); shot("after_bells")
    if PKG in sh("dumpsys notification --noredact | grep 'NotificationRecord'"):
        fault("BAD the reminder still hangs there")
    sh(f"am force-stop {PKG}; pm clear {PKG}"); clock(0, 12, 0)      # the rest of the story starts from the beginning
    pid = start(20); tap(W / 2, H - 885 * U, 4); adb("shell", "input", "text", "Sparta"); time.sleep(2)
    if "mInputShown=true" in sh("dumpsys input_method"): sh("input keyevent 4"); time.sleep(1)
    tap(W / 2, H - 92 * U, 6)
    # the first fight; if it is won, the card of the hero is drawn on this phone and handed to another app
    tap(429 * U, 1078 * U, 3)
    for k in range(4):
        sh(f"input swipe {W // 2} {int(H * .75)} {W // 2} {int(H * .2)} 200")
    time.sleep(1); tap(W * .5, H - 130 * U, 12)
    for k in range(20):                    # "to the end" and "go on" between the rounds, while the save says that the fight is on
        if b"\x04\0\0\0live" not in school(f"fight_{k}"):
            break
        tap(85 * U, 1168 * U, 5); shot(f"fight_{k}"); tap(520 * U, 1193 * U, 6)
    time.sleep(12); shot("result")
    for k in range(5):
        sh(f"input swipe {W // 2} {int(H * .7)} {W // 2} {int(H * .3)} 200")
    time.sleep(2); shot("result_end"); tap(360 * U, 1051 * U, 4); shot("card"); tap(360 * U, 1048 * U, 6); shot("card_sent", False)
    if "sent image/jpeg" in sh("logcat -d -s OathPhone:I"):
        adb("pull", f"/data/data/{PKG}/files/hero.jpg", OUT + "/hero.jpg")
        print("CARD sent:", re.search("Chooser|Resolver|intentresolver", window()) is not None, os.path.getsize(OUT + "/hero.jpg") if os.path.exists(OUT + "/hero.jpg") else "no file")
    else:
        print("NOTE no card: the fight was lost or still going on")
    for k in range(4):
        sh("input keyevent 4"); time.sleep(1.5)
        if not front(): start(4)
    pid = check("the card of the hero", pid)
for i, n in enumerate(["home", "team", "market", "league", "school"]):
    tap(W - W * (i + 0.5) / 5, H - 60 * U, 2)
    sh(f"input swipe {W // 2} {int(H * .75)} {W // 2} {int(H * .35)} 350"); time.sleep(1)
    shot(n)
pid = check("all pages", pid)
sh("input keyevent 4"); time.sleep(1); sh("input keyevent 4"); time.sleep(1); shot("back_2")
tap(W / 2, H / 2 + 43 * U, 3)              # "out of the game": it steps aside and is back at once
start(6); pid = check("left by its own button and back", pid)
tap(W - W * .1, H - 60 * U, 2)
tap(W * .6, H - 200 * U, 3)                # to the arena
shot("plan")
sh("input keyevent 3"); time.sleep(3)      # opened from the store, then from its icon: still one window
sh(f"monkey -p {PKG} -c android.intent.category.LAUNCHER 1"); time.sleep(8)
pid = check("opened again from its icon", pid)
for k in range(4):                         # down to the button that starts the fight
    sh(f"input swipe {W // 2} {int(H * .75)} {W // 2} {int(H * .2)} 200")
time.sleep(1)
tap(W * .5, H - 130 * U, 5); time.sleep(6); shot("arena")
pid = check("the first fight", pid)
adb("emu", "gsm", "call", "5551234"); time.sleep(6); shot("call", False)      # the phone rings in the middle of it
adb("emu", "gsm", "cancel", "5551234"); time.sleep(4)
start(4); pid = check("a call in the fight", pid)
wild(0, 350)
pid = check("wild fingers 0", pid)
keep("day_0")

# ------------------------------------------------------------------ day after day
mbs, kbs, starts = [], [], []
for d in range(1, DAYS + 1):
    way = d % 3
    if way == 0:                           # killed by the system over night
        sh(f"am force-stop {PKG}")
    else:                                  # it only slept
        sh("input keyevent 3"); time.sleep(3)
    clock(d if d < DAYS else d + 6, [19, 9, 22][way], 1)          # at the hour of the fight, in the morning, too late; at last a week away
    now = start(12)
    if way == 0: pid = now
    pid = check(f"day {d} begins", pid)
    shot(f"day_{d}")
    wild(d, 90 if STORY == "season" else 330)
    pid = check(f"day {d} wild fingers", pid)
    last = memory(f"day {d}")
    keep(f"day_{d}")
    mbs.append(last); kbs.append(os.path.getsize(f"{OUT}/saves/day_{d}.dat") // 1024 if os.path.exists(f"{OUT}/saves/day_{d}.dat") else 0)
    if way == 0:
        starts.append(launched)

if STORY == "season":
    print("SEASON memory", *mbs); print("SEASON save KB", *kbs); print("SEASON start ms", *starts)
    third = max(1, len(mbs) // 3)
    if sum(mbs[-third:]) > 1.5 * sum(mbs[:third]):
        fault("BAD memory grows with the weeks")
    if sorted(starts)[len(starts) // 2] > 0 and sum(starts[-4:]) > 2.5 * sum(starts[:4]):
        fault("BAD the game opens more and more slowly")

# ------------------------------------------------------------------ the story of this phone
def poke(n):
    for _ in range(n):
        tap(random.random() * W, random.random() * H, random.random() * 0.4)


if STORY == "killer":                      # it dies without a word, at any moment, again and again
    for k in range(14):
        poke(random.randint(1, 14))
        sh(f"kill -9 {alive()}"); time.sleep(1)
        pid = start(random.choice([3, 6, 9]))
        check(f"killed {k}", pid)
        keep(f"killed_{k}")
    shot("after_the_kills")
elif STORY == "full":                      # nothing can be written any more
    sh("dd if=/dev/zero of=/data/local/tmp/fill bs=4m; dd if=/dev/zero of=/data/local/tmp/fill2 bs=4k; df /data", t=400)
    print("free", sh("df /data | tail -1"))
    poke(60); pid = check("a full phone", pid)
    sh(f"kill -9 {pid}"); pid = start(10); pid = check("a full phone, opened again", pid)
    shot("full"); poke(20)
    sh("rm /data/local/tmp/fill /data/local/tmp/fill2"); time.sleep(1)
    poke(20); sh("input keyevent 3"); time.sleep(3); pid = start(5); pid = check("room again", pid); keep("room_again")
elif STORY == "turn":                      # turned, folded, two apps at once
    for k, (w, h) in enumerate([(H, W), (W, H // 2), (W, int(H * .62)), (H // 2, H), (W, W), (W, H)]):
        sh(f"wm size {w}x{h}"); time.sleep(4)
        shot(f"turn_{k}_{w}x{h}")
        wild(40 + k, 60)
        pid = check(f"screen {w}x{h}", alive() if SDK == 24 else pid)
    sh("settings put system accelerometer_rotation 0; settings put system user_rotation 1"); time.sleep(4); shot("lying")
    pid = check("lying on its side", pid); sh("settings put system user_rotation 0"); time.sleep(3)
elif STORY == "poor":                      # saving power, no net, nothing kept, another country
    sh("settings put global always_finish_activities 1; svc wifi disable; svc data disable; dumpsys battery unplug; dumpsys battery set level 4; settings put global low_power 1")
    sh("for a in window_animation_scale transition_animation_scale animator_duration_scale; do settings put global $a 0; done")
    for k, z in enumerate(["Asia/Tehran", "America/Los_Angeles", "Pacific/Auckland", "Asia/Kabul"]):
        sh(f"setprop persist.sys.timezone {z}; am broadcast -a android.intent.action.TIMEZONE_CHANGED")
        sh("cmd statusbar expand-notifications"); time.sleep(1); sh("cmd statusbar collapse"); time.sleep(1)
        sh("input keyevent 187"); time.sleep(2)              # the list of open apps
        sh("input keyevent 3"); time.sleep(2)
        pid = start(9); shot(f"zone_{k}"); wild(60 + k, 80)
        pid = check("in " + z, pid); keep(f"zone_{k}")
    sh("settings put global always_finish_activities 0; dumpsys battery reset; settings put global low_power 0")

elif STORY == "window":                    # Android builds the window anew, in front and in the back; nobody opens the game but itself
    def rebuild(k):                    # a layer over the pictures of the system comes or goes: every open app gets a new window
        for o in ["display.cutout.emulation.corner", "display.cutout.emulation.double"]:
            sh(f"cmd overlay {['enable', 'disable'][k % 2]} com.android.internal.{o}")
        sh(f"cmd uimode night {['yes', 'no'][k % 2]}")
    k = 0
    before = reopened()
    print("layers:", len(re.findall("cutout", sh("cmd overlay list"))))
    for wait in [0.3, 0.8, 1.5, 3, 5]:     # while it is still starting, as on the first start after the installation
        sh(f"am force-stop {PKG}"); time.sleep(31)
        n = reopened()
        sh(f"am start -n {PKG}/com.godot.game.GodotAppLauncher"); time.sleep(wait)
        rebuild(k); k += 1; time.sleep(22)
        print(f"rebuilt after {wait} s: opened again {reopened() - n} times")
        anew = reopened()
        if not (alive() and front()):
            fault(f"CRASH gone after a new window {wait} s after the start")
            start()
        shot(f"new_window_{wait}")
    for j in range(5):                     # in the middle of the game
        time.sleep(31); poke(6)
        old, n = alive(), reopened()
        rebuild(k); k += 1; time.sleep(20)
        print(f"rebuilt in the game: {old} -> {alive()}, opened again {reopened() - n} times")
        anew = reopened()
        if not (alive() and front()):
            fault("CRASH gone after a new window in the game")
            start()
        shot(f"new_window_game_{j}"); keep(f"new_window_{j}")
    for j in range(4):                     # in the back: it must not jump in front of what the player does
        time.sleep(31); sh("input keyevent 3"); time.sleep(4)
        rebuild(k); k += 1; time.sleep(8)
        if front():
            fault("BAD the game jumped to the front")
        start(14); shot(f"new_window_back_{j}"); anew = reopened()
    pid = alive()
    print("NEW WINDOWS survived in front:", reopened() - before, "of 10; built anew at all:", sh("logcat -d -s GodotActivity:V").count("Destroying"))
elif STORY == "flip":                      # left and opened again quickly, many times: is the picture always back?
    dark = 0
    for k in range(30):
        sh("input keyevent 3"); time.sleep(random.choice([0.1, 0.3, 0.6, 1.0, 1.6]))
        sh(f"am start -n {PKG}/com.godot.game.GodotAppLauncher"); time.sleep(random.choice([0.1, 0.4, 1, 2]))
        if k % 3 == 2:
            time.sleep(6)
            p = picture()
            if shades(p) < 12:
                dark += 1
                open(f"{OUT}/flip_{k}.png", "wb").write(p)
                time.sleep(12)
                p = picture()
                open(f"{OUT}/flip_{k}_later.png", "wb").write(p)
                if shades(p) < 12:
                    fault(f"BLANK flip {k}: dark for 18 s")
    print("DARK after a quick return:", dark, "of 10")
    pid = check("thirty quick returns", pid)

# ------------------------------------------------------------------ what else happens to a phone
for k in range(8):                         # away and back again without a rest: the surface comes and goes
    sh("input keyevent 3"); time.sleep(random.choice([0.2, 0.6, 1.2, 2.5]))
    sh(f"am start -n {PKG}/com.godot.game.GodotAppLauncher"); time.sleep(random.choice([0.4, 1, 2, 4]))
time.sleep(5); shot("came_and_went")
pid = check("came and went eight times", pid)
other = "threebutton" if NAV == "gestural" else "gestural"      # the player changes the phone while the game is open
for c in [f"cmd uimode night {'no' if DARK == '1' else 'yes'}", f"cmd overlay enable com.android.internal.systemui.navbar.{other}", "settings put system font_scale 1.15", "wm density " + str(int(int(re.findall(r"\d+", sh("wm density"))[-1]) * 1.1))]:
    sh(c); time.sleep(3)
shot("other_settings")
pid = check("the settings of the phone changed", pid)
clock(2, 12, 0); start(4)                  # the date jumps back
wild(20, 60)
pid = check("the clock went back", pid)
sh("input keyevent 26"); time.sleep(3); sh("input keyevent 26"); time.sleep(1); sh("wm dismiss-keyguard"); time.sleep(3)
start(3); pid = check("screen off and on", pid)
sh(f"wm size {W}x{int(H * .8)}"); time.sleep(4); shot("other_size"); sh(f"wm size {W}x{H}"); time.sleep(3)      # folded, or two apps at once
pid = check("another size of the window", alive() if SDK == 24 else pid)
sh(f"am send-trim-memory {PKG} RUNNING_CRITICAL"); time.sleep(2)
pid = check("little memory", pid)
start(3); sh("input keyevent 187"); time.sleep(3)      # thrown out of the list of open apps: it has to stay closed
sh(f"input swipe {W // 2} {int(H * .55)} {W // 2} {int(H * .05)} 120"); time.sleep(6)
if front() and alive() != pid:
    fault("BAD the game came back after it was thrown away")
print(adb("install", "-r", sys.argv[1], t=300).decode().strip(), "(update over the old one)")
time.sleep(4)
if sh("whoami") != "root":                 # the phone itself fell and started anew; what was being installed is half written
    adb("wait-for-device", t=200)
    for _ in range(40):
        if sh("getprop sys.boot_completed") == "1":
            break
        time.sleep(3)
    print("NOTE the phone itself started anew:", sh("getprop sys.boot.reason; getprop ro.boot.bootreason").replace("\n", " "))
    adb("root"); time.sleep(4); adb("wait-for-device", t=120)
    print(adb("install", "-r", sys.argv[1], t=300).decode().strip(), "(update, once more)")
pid = start(16)
pid = check("after an update", pid)
if STORY == "old":                         # the school of the old version goes on in the new one
    keep("updated")
    clock(DAYS + 8, 9, 0); start(12); wild(70, 250); pid = check("the old school in the new version", pid)
shot("after_update")
keep("end")
last = memory("end")
if last > max(450, first * 3):
    fault(f"BAD memory grew from {first} to {last} MB")

log = adb("logcat", "-d", t=120).decode(errors="replace").splitlines()
mine = [l for l in log if "godot" in l.lower() or PKG in l or "GLThread" in l or "EglHelper" in l or "ProcessPhoenix" in l or "OathShop" in l or "FakeShop" in l or "OathPhone" in l or "phoenix" in l]
bad = [l for l in mine if re.search(r"SCRIPT ERROR|Lambda capture|Program linking failed|FATAL|ANR in " + PKG + r"|signal \d+ \(SIG|USER ERROR|Out of memory|E godot +: +ERROR", l) and "shader_file_header" not in l and "variant_size" not in l]      # half a shader in the cache: it is made again
bad += [l for l in log if "F DEBUG" in l and "libgodot" in l and l not in bad][:6]
open(f"{OUT}/fell.txt", "w").write("\n".join(l for l in log if "F DEBUG" in l))
open(f"{OUT}/log.txt", "w").write("\n".join(mine[-6000:]))
open(f"{OUT}/bad.txt", "w").write("\n".join(l for i, l in enumerate(mine) if any(b in bad for b in mine[max(0, i - 6):i + 1])))
for l, n in {re.sub(r"^\S+ \S+ +\d+ +\d+ ", "", l): 1 for l in bad}.items():
    fault("BAD " + l[:220])
print("FAULTS", faults)
