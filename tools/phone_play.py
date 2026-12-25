"""Plays the installed game on an Android phone through adb, the way the system passes touches to it.
phone_play.py <apk> <WxH> <folder> [seed] [language] [size of the letters] [dark 0/1] [gestural|threebutton] [story]
Lines that start with CRASH, BLANK or BAD are faults; the saves in <folder>/saves are checked afterwards by tools/save_check.gd."""
import datetime, os, random, re, struct, subprocess, sys, time, zlib

PKG = "ir.oathofsand.game"
W, H = map(int, sys.argv[2].split("x"))
OUT = sys.argv[3]
SEED, LOCALE, FONT, DARK, NAV, STORY = (sys.argv[4:] + ["1", "en-US", "1.0", "0", "gestural", "days"][len(sys.argv) - 4:])[:6]
SEED = int(SEED)
DAYS = {"days": 5, "long": 14, "old": 3, "shop": 0}.get(STORY, 1)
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
    p = adb("exec-out", "screencap", "-p")
    open(f"{OUT}/{shots:02d}_{name}.png", "wb").write(p)
    if full and "turn" not in name and "size" not in name and loading(p):      # (a small window has nothing below either)
        # an emulator without a graphics card needs long for its first picture
        t = time.time()
        while loading(p) and time.time() - t < 60:
            time.sleep(3)
            p = adb("exec-out", "screencap", "-p")
        print(f"SLOW start before {name}: {time.time() - t:.0f} s more")
        open(f"{OUT}/{shots:02d}_{name}_started.png", "wb").write(p)
        if loading(p):
            fault(f"BAD still loading at {name}")
    n = shades(p)
    if full and n < 12:                    # slow, or really black?
        time.sleep(8)
        p = adb("exec-out", "screencap", "-p")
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


def start(wait=14):
    sh(f"am start -W -n {PKG}/com.godot.game.GodotAppLauncher || am start -W -n {PKG}/com.godot.game.GodotApp", t=120)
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
        tap(134 * U, 61 * U, 2.5)          # the diamonds at the top, then the daily share (it can be bought again and again)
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
        sh("input keyevent 4"); time.sleep(1.5)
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
    tap(134 * U, 61 * U, 2.5); tap(297 * U, 716 * U, 6); sh(f"kill -9 $(pidof {PKG})"); time.sleep(16)
    expect(3, 2, "killed while paying")
    pid = start(20); expect(3, 3, "opened again"); shot("came_later")
    sh("settings put global fakeshop wrong")
    tap(134 * U, 61 * U, 2.5); tap(297 * U, 716 * U, 14); expect(4, 3, "a forged signature"); shot("forged")
    sh(f"settings put global fakeshop pay; am force-stop {PKG}"); pid = start(20); expect(4, 4, "the right one after all")
    for _ in range(2):                     # nothing comes twice
        sh(f"am force-stop {PKG}"); pid = start(16)
    expect(4, 4, "two more starts"); keep("shop")
    adb("uninstall", "ir.mservices.market"); time.sleep(3)
    tap(134 * U, 61 * U, 2.5); tap(297 * U, 716 * U, 1.5); shot("no_market"); time.sleep(8)
    sh("input keyevent 4"); time.sleep(1); pid = check("no Myket on the phone", pid)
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
    wild(d, 330)
    pid = check(f"day {d} wild fingers", pid)
    last = memory(f"day {d}")
    keep(f"day_{d}")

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
            p = adb("exec-out", "screencap", "-p")
            if shades(p) < 12:
                dark += 1
                open(f"{OUT}/flip_{k}.png", "wb").write(p)
                time.sleep(12)
                p = adb("exec-out", "screencap", "-p")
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
mine = [l for l in log if "godot" in l.lower() or PKG in l or "GLThread" in l or "EglHelper" in l or "ProcessPhoenix" in l or "OathShop" in l or "FakeShop" in l or "phoenix" in l]
bad = [l for l in mine if re.search(r"SCRIPT ERROR|Lambda capture|Program linking failed|FATAL|ANR in " + PKG + r"|signal \d+ \(SIG|USER ERROR|Out of memory|E godot +: +ERROR", l) and "shader_file_header" not in l and "variant_size" not in l]      # half a shader in the cache: it is made again
bad += [l for l in log if "F DEBUG" in l and "libgodot" in l and l not in bad][:6]
open(f"{OUT}/fell.txt", "w").write("\n".join(l for l in log if "F DEBUG" in l))
open(f"{OUT}/log.txt", "w").write("\n".join(mine[-6000:]))
open(f"{OUT}/bad.txt", "w").write("\n".join(l for i, l in enumerate(mine) if any(b in bad for b in mine[max(0, i - 6):i + 1])))
for l, n in {re.sub(r"^\S+ \S+ +\d+ +\d+ ", "", l): 1 for l in bad}.items():
    fault("BAD " + l[:220])
print("FAULTS", faults)
