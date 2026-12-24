"""Plays the installed game on an Android phone through adb, the way the system passes touches to it.
phone_play.py <apk> <WxH> <folder> [seed] [language] [size of the letters] [dark 0/1] [gestural|threebutton]
Lines that start with CRASH, BLANK or BAD are faults; the saves in <folder>/saves are checked afterwards by tools/save_check.gd."""
import datetime, os, random, re, struct, subprocess, sys, time, zlib

PKG = "ir.oathofsand.game"
W, H = map(int, sys.argv[2].split("x"))
OUT = sys.argv[3]
SEED, LOCALE, FONT, DARK, NAV = (sys.argv[4:] + ["1", "en-US", "1.0", "0", "gestural"][len(sys.argv) - 4:])[:5]
SEED = int(SEED)
DAYS = 5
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


def shades(png):
    """How many different grey levels a screenshot has: a dead or empty screen has almost none."""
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
    return len({raw[y * row + 1 + x] for y in range(h // 8, h, max(1, h // 60)) for x in range(0, row - 1, max(1, row // 90))})


def shot(name, full=True):
    global shots
    shots += 1
    p = adb("exec-out", "screencap", "-p")
    open(f"{OUT}/{shots:02d}_{name}.png", "wb").write(p)
    n = shades(p)
    if full and n < 12:
        fault(f"BLANK {name}: {n} shades")


def tap(x, y, wait=1.2):
    sh(f"input tap {int(x)} {int(y)}")
    time.sleep(wait)


def alive():
    return sh(f"pidof {PKG}").split(" ")[0]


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


def check(when, pid):
    now = alive()
    if now and now == pid:
        print("ok   " + when)
        return now
    fault(f"CRASH {when} ({pid} -> {now})")
    return start()


def keep(name):
    adb("pull", f"/data/data/{PKG}/files/save.dat", f"{OUT}/saves/{name}.dat")
    if not os.path.exists(f"{OUT}/saves/{name}.dat"):
        fault("BAD no save after " + name)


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
print(adb("install", "-r", sys.argv[1], t=300).decode().strip())

# ------------------------------------------------------------------ the first minutes
pid = start(20)
if not pid:
    fault("CRASH first start")
    pid = start()
shot("intro")
tap(W / 2, H - 885 * U)                    # the name; the keyboard comes up
shot("keyboard")
sh("input text Sparta"); time.sleep(1)
sh("input keyevent 4"); time.sleep(1)
shot("keyboard_gone")
tap(W / 2, H - 92 * U, 4)
shot("home")
first = memory("home")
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

# ------------------------------------------------------------------ what else happens to a phone
clock(2, 12, 0); start(4)                  # the date jumps back
wild(20, 60)
pid = check("the clock went back", pid)
sh("input keyevent 26"); time.sleep(3); sh("input keyevent 26"); time.sleep(1); sh("wm dismiss-keyguard"); time.sleep(3)
start(3); pid = check("screen off and on", pid)
sh(f"wm size {W}x{int(H * .8)}"); time.sleep(4); shot("other_size"); sh(f"wm size {W}x{H}"); time.sleep(3)      # folded, or two apps at once
pid = check("another size of the window", alive() if "24" == sh("getprop ro.build.version.sdk") else pid)
sh(f"am send-trim-memory {PKG} RUNNING_CRITICAL"); time.sleep(2)
pid = check("little memory", pid)
print(adb("install", "-r", sys.argv[1], t=300).decode().strip(), "(update over the old one)")
pid = start(16)
pid = check("after an update", pid)
shot("after_update")
keep("end")
last = memory("end")
if last > max(450, first * 3):
    fault(f"BAD memory grew from {first} to {last} MB")

log = adb("logcat", "-d", t=120).decode(errors="replace").splitlines()
mine = [l for l in log if "godot" in l.lower() or PKG in l]
bad = [l for l in mine if re.search(r"SCRIPT ERROR|Program linking failed|FATAL|ANR in " + PKG + r"|signal \d+ \(SIG|USER ERROR|Out of memory|E godot +: +ERROR", l)]
bad += [l for l in log if "F DEBUG" in l and ("signal" in l or "libgodot" in l) and l not in bad]
open(f"{OUT}/log.txt", "w").write("\n".join(mine[-6000:]))
open(f"{OUT}/bad.txt", "w").write("\n".join(l for i, l in enumerate(mine) if any(b in bad for b in mine[max(0, i - 6):i + 1])))
for l, n in {re.sub(r"^\S+ \S+ +\d+ +\d+ ", "", l): 1 for l in bad}.items():
    fault("BAD " + l[:220])
print("FAULTS", faults)
