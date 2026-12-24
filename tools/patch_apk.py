"""patch_apk.py <in.apk> <out.apk> [patch.dex]: what the export of Godot leaves wrong on real phones.

1. Godot asks for android:launchMode="singleInstancePerTask", which Androids before 12 do not know: opened from the store
   and then from its icon, the game started a second time over itself and fell. "singleTask" is known to all of them.
2. A change of the system that the manifest does not name (another SIM card, another theme or way of navigation) makes
   Android build the window anew, and Godot ends the game. The game says that it bears every change.
3. The classes of patch.dex come before those of the engine (tools/android).
The signature is lost: zipalign and apksigner come afterwards."""
import re, struct, sys, zipfile

LAUNCH_MODE = 0x0101001D
PER_TASK, SINGLE_TASK = 4, 2
CONFIG_CHANGES = 0x0101001F
EVERY_CHANGE = 0xD0007FFF


def patch(x: bytes) -> tuple[bytes, int]:
    data, ids, at, n = bytearray(x), [], 8, 0
    while at < len(data):
        kind, head, size = struct.unpack_from("<HHI", data, at)
        if kind == 0x0180:                                   # resource ids of the attribute names
            ids = struct.unpack_from(f"<{(size - head) // 4}I", data, at + head)
        elif kind == 0x0102:                                 # start of an element
            start, step, count = struct.unpack_from("<HHH", data, at + 16 + 8)
            for i in range(count):
                a = at + 16 + start + i * step
                name = struct.unpack_from("<I", data, a + 4)[0]
                name = ids[name] if name < len(ids) else 0
                value = struct.unpack_from("<I", data, a + 16)[0]
                if name == LAUNCH_MODE and value == PER_TASK:
                    struct.pack_into("<I", data, a + 16, SINGLE_TASK)
                    n += 1
                elif name == CONFIG_CHANGES:
                    struct.pack_into("<I", data, a + 16, value | EVERY_CHANGE)
                    n += 100
        at += size
    return bytes(data), n


with zipfile.ZipFile(sys.argv[1]) as old, zipfile.ZipFile(sys.argv[2], "w") as new:
    changed = 0
    if len(sys.argv) > 3:
        new.write(sys.argv[3], "classes.dex", zipfile.ZIP_DEFLATED)
    for i in old.infolist():
        if i.filename.startswith("META-INF/") and i.filename.rsplit(".", 1)[-1] in ("SF", "RSA", "EC", "DSA", "MF"):
            continue
        d = old.read(i)
        if i.filename == "AndroidManifest.xml":
            d, changed = patch(d)
        dex = re.fullmatch(r"classes(\d*)\.dex", i.filename)
        if dex and len(sys.argv) > 3:                        # classes.dex -> classes2.dex -> classes3.dex
            i.filename = f"classes{int(dex.group(1) or 1) + 1}.dex"
        new.writestr(i, d, i.compress_type)
print("windows with one launch, with every change:", changed % 100, changed // 100)
sys.exit(0 if changed == 101 else 1)
