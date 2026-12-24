"""one_window.py <in.apk> <out.apk>: the game may have only one window on every Android.

Godot asks for android:launchMode="singleInstancePerTask", which Androids before 12 do not know: opened from the store
and then from its icon, the game started a second time over itself and fell. "singleTask" is known to all of them.
The signature is lost: zipalign and apksigner come afterwards."""
import struct, sys, zipfile

LAUNCH_MODE = 0x0101001D
PER_TASK, SINGLE_TASK = 4, 2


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
                if name < len(ids) and ids[name] == LAUNCH_MODE and struct.unpack_from("<I", data, a + 16)[0] == PER_TASK:
                    struct.pack_into("<I", data, a + 16, SINGLE_TASK)
                    n += 1
        at += size
    return bytes(data), n


with zipfile.ZipFile(sys.argv[1]) as old, zipfile.ZipFile(sys.argv[2], "w") as new:
    changed = 0
    for i in old.infolist():
        if i.filename.startswith("META-INF/") and i.filename.rsplit(".", 1)[-1] in ("SF", "RSA", "EC", "DSA", "MF"):
            continue
        d = old.read(i)
        if i.filename == "AndroidManifest.xml":
            d, changed = patch(d)
        new.writestr(i, d, i.compress_type)
print("windows changed:", changed)
sys.exit(0 if changed == 1 else 1)
