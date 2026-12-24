"""Plays the installed game on an Android phone through adb, the way the system passes touches to it. phone_play.py <apk> <WxH> <folder>"""
import os, random, re, subprocess, sys, time

PKG = "ir.oathofsand.game"
W, H = map(int, sys.argv[2].split("x"))
OUT = sys.argv[3]
os.makedirs(OUT, exist_ok=True)
random.seed(W)
shots = 0


def adb(*a, t=60):
    return subprocess.run(["adb", *a], capture_output=True, timeout=t).stdout


def sh(c, t=60):
    return adb("shell", c, t=t).decode(errors="replace").strip()


def shot(name):
    global shots
    shots += 1
    open(f"{OUT}/{shots:02d}_{name}.png", "wb").write(adb("exec-out", "screencap", "-p"))


U = W / 720.0            # one unit of the game (width 720); on a wide screen the height decides
if W * 1280 > H * 720:
    U = H / 1280.0


def tap(x, y, wait=1.2):
    sh(f"input tap {int(x)} {int(y)}")
    time.sleep(wait)


def alive():
    return sh(f"pidof {PKG}")


def start():
    t = time.time()
    sh(f"am start -W -n {PKG}/com.godot.game.GodotAppLauncher || am start -W -n {PKG}/com.godot.game.GodotApp")
    if not alive():
        sh(f"monkey -p {PKG} -c android.intent.category.LAUNCHER 1")
    time.sleep(14)
    return time.time() - t


def memory(when):
    m = re.search(r"TOTAL(?: PSS:)?\s+(\d+)", sh(f"dumpsys meminfo {PKG}"))
    print(f"MEM {when}: {int(m.group(1)) // 1024 if m else '?'} MB")


def check(when, pid):
    now = alive()
    print(("ok   " if now and now == pid else "CRASH ") + when, now)
    return now


adb("logcat", "-c")
print(adb("install", "-r", sys.argv[1], t=200).decode().strip())
start()
pid = check("first start", alive())
shot("intro")
tap(W / 2, H - 885 * U)                    # the name; the keyboard comes up
shot("keyboard")
sh("input text Sparta")
time.sleep(1)
shot("typed")
sh("input keyevent 4")
time.sleep(1)
shot("keyboard_gone")
tap(W / 2, H - 92 * U, 4)
shot("home")
memory("home")
for i, n in enumerate(["home", "team", "market", "league", "school"]):
    tap(W - W * (i + 0.5) / 5, H - 60 * U, 2)
    shot(n)
    sh(f"input swipe {W // 2} {int(H * .75)} {W // 2} {int(H * .35)} 350")
    time.sleep(1)
    shot(n + "_scrolled")
pid = check("all pages", pid)
sh("input keyevent 4"); time.sleep(1); shot("back_1")
sh("input keyevent 4"); time.sleep(1); shot("back_2")
tap(W / 2, H / 2 + 43 * U, 3); shot("left")      # "out of the game": it steps aside and is back at once
check("left by its own button", pid)
t = time.time(); start(); pid = check("came back", pid) or alive()
if not alive():
    start(); pid = alive()
tap(W - W * .1, H - 60 * U, 2)
shot("home_again")
tap(W * .6, H - 200 * U, 3)            # to the arena
shot("plan")
memory("plan")
sh("input keyevent 3"); time.sleep(3)      # opened from the store, then from its icon: still one window
sh(f"monkey -p {PKG} -c android.intent.category.LAUNCHER 1"); time.sleep(8)
pid = check("opened again from its icon", pid) or (start() and alive())
for k in range(4):                     # down to the button that starts the fight
    sh(f"input swipe {W // 2} {int(H * .75)} {W // 2} {int(H * .2)} 200")
time.sleep(1); shot("plan_end")
tap(W * .5, H - 130 * U, 5); shot("gate")
time.sleep(5); shot("arena"); time.sleep(6); shot("arena_later")
memory("arena")
pid = check("the first fight", pid) or (start() and alive())
for k in range(3):                     # wild fingers, the home button, a call, the screen off
    r = sh(f"monkey -p {PKG} -s {W + k} --throttle 180 --pct-touch 78 --pct-motion 22 --pct-syskeys 0 --pct-appswitch 0 --pct-anyevent 0 --pct-nav 0 --pct-majornav 0 --pct-trackball 0 --ignore-security-exceptions 450", t=300)
    if "CRASH" in r or "NOT RESPONDING" in r:
        print("MONKEY", r[:1500])
    shot(f"wild_{k}")
    pid = check(f"wild fingers {k}", pid) or (start() and alive())
    memory(f"wild {k}")
    sh("input keyevent 3"); time.sleep(4)
    start()
    pid = check(f"back from the home screen {k}", pid)
    shot(f"returned_{k}")
sh("input keyevent 26"); time.sleep(3); sh("input keyevent 26"); time.sleep(1); sh("wm dismiss-keyguard"); time.sleep(3)
pid = check("screen off and on", pid)
sh(f"am send-trim-memory {PKG} RUNNING_CRITICAL"); time.sleep(2)
pid = check("little memory", pid)
sh(f"am force-stop {PKG}"); time.sleep(2)
start()
pid = check("killed and started again", alive())
shot("after_kill")
memory("end")
g = sh(f"dumpsys gfxinfo {PKG} | head -30")
log = adb("logcat", "-d").decode(errors="replace").splitlines()
bad = [l for l in log if re.search(r"SCRIPT ERROR|Program linking failed|FATAL|ANR in|signal \d+ \(SIG|USER ERROR|USER SCRIPT|lowmemorykiller.*oath", l)]
open(f"{OUT}/log.txt", "w").write("\n".join(l for l in log if "godot" in l.lower() or l in bad))
print("BAD LINES", len(bad))
for l in dict.fromkeys(re.sub(r"^\S+ \S+ +\d+ +\d+ ", "", l) for l in bad):
    print("  ", l[:200])
