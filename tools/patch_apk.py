"""patch_apk.py <in.apk> <out.apk> [patch.dex]: what the export of Godot leaves wrong on real phones.

1. Godot asks for android:launchMode="singleInstancePerTask", which Androids before 12 do not know: opened from the store
   and then from its icon, the game started a second time over itself and fell. "singleTask" is known to all of them.
2. A change of the system that the manifest does not name (another SIM card, another theme or way of navigation) makes
   Android build the window anew, and Godot ends the game. The game says that it bears every change.
3. The classes of patch.dex come before those of the engine (tools/android).
4. Androids from 11 on hide other apps: the game says that it wants to see Myket, or it could not pay there.
5. The bell before a fight (tools/android/Bell.java) has to be named, or Android would not wake it.
The signature is lost: zipalign and apksigner come afterwards."""
import re, struct, sys, zipfile

LAUNCH_MODE = 0x0101001D
PER_TASK, SINGLE_TASK = 4, 2
CONFIG_CHANGES = 0x0101001F
EVERY_CHANGE = 0xD0007FFF
NAME = 0x01010003
EXPORTED = 0x01010010
MARKET = "ir.mservices.market"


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


def more_words(x: bytes, at: int, words: list[str]) -> tuple[bytes, int]:
    """The table of strings at <at> with <words> added behind the others; and how many there were before."""
    _, head, size, count, styles, flags, start, _ = struct.unpack_from("<HHIIIIII", x, at)
    assert styles == 0
    offsets = list(struct.unpack_from(f"<{count}I", x, at + head))
    body = bytearray(x[at + start:at + size])
    for w in words:
        offsets.append(len(body))
        if flags & 0x100:
            body += bytes([len(w), len(w)]) + w.encode() + b"\0"
        else:
            body += struct.pack("<H", len(w)) + w.encode("utf-16-le") + b"\0\0"
    body += b"\0" * (-len(body) % 4)
    start = head + 4 * len(offsets)
    return struct.pack("<HHIIIIII", 1, head, start + len(body), len(offsets), 0, flags & ~1, start, 0) + x[at + 28:at + head] + struct.pack(f"<{len(offsets)}I", *offsets) + bytes(body), count


def insert(x: bytes, before: bool, tree: list) -> bytes:
    """Puts elements in front of <application> or as the first ones inside it. An element is (tag, {attribute: value}, [elements])."""
    words = []
    def gather(e):
        words.extend([e[0], *[v for v in e[1].values() if isinstance(v, str)]])
        for c in e[2]:
            gather(c)
    for e in tree:
        gather(e)
    words = list(dict.fromkeys(words))
    pool, n = more_words(x, 8, words)
    word = {w: n + i for i, w in enumerate(words)}
    old = struct.unpack_from("<I", x, 12)[0]
    rest, at, names, uri = x[8 + old:], 0, [], 0
    while at < len(rest):
        kind, head, size = struct.unpack_from("<HHI", rest, at)
        if kind == 0x0180:
            names = list(struct.unpack_from(f"<{(size - head) // 4}I", rest, at + head))
        elif kind == 0x0100:
            uri = struct.unpack_from("<I", rest, at + 20)[0]
        elif kind == 0x0102 and _word(pool, struct.unpack_from("<I", rest, at + 20)[0]) == "application":
            at += 0 if before else size
            break
        at += size
    none = 0xFFFFFFFF
    def binary(e):
        tag, attr = word[e[0]], b""
        for a, v in sorted(e[1].items()):                    # Android looks them up in the order of their numbers
            raw, kind, v = (word[v], 3, word[v]) if isinstance(v, str) else (none, 0x12, none if v else 0)
            attr += struct.pack("<IIIHBBI", uri, names.index(a), raw, 8, 0, kind, v)
        return struct.pack("<HHIIIIIHHHHHH", 0x0102, 16, 36 + len(attr), 1, none, none, tag, 20, 20, len(attr) // 20, 0, 0, 0) + attr \
            + b"".join(map(binary, e[2])) + struct.pack("<HHIIIII", 0x0103, 16, 24, 1, none, none, tag)
    rest = rest[:at] + b"".join(map(binary, tree)) + rest[at:]
    return struct.pack("<HHI", 3, 8, 8 + len(pool) + len(rest)) + pool + rest


QUERIES = [("queries", {}, [("package", {NAME: MARKET}, [])])]
BELL = [("receiver", {NAME: "ir.oathofsand.Bell", EXPORTED: False}, [("intent-filter", {}, [("action", {NAME: "android.intent.action.BOOT_COMPLETED"}, [])])])]


def _word(pool: bytes, i: int) -> str:
    _, head, _, _, _, flags, start, _ = struct.unpack_from("<HHIIIIII", pool, 0)
    a = start + struct.unpack_from("<I", pool, head + 4 * i)[0]
    if flags & 0x100:
        a += 2 if pool[a] & 0x80 else 1
        n = pool[a]
        return "" if n & 0x80 else pool[a + 1:a + 1 + n].decode()
    n = struct.unpack_from("<H", pool, a)[0]
    return pool[a + 2:a + 2 + 2 * n].decode("utf-16-le", "replace")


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
            d = insert(insert(d, True, QUERIES), False, BELL)
        dex = re.fullmatch(r"classes(\d*)\.dex", i.filename)
        if dex and len(sys.argv) > 3:                        # classes.dex -> classes2.dex -> classes3.dex
            i.filename = f"classes{int(dex.group(1) or 1) + 1}.dex"
        new.writestr(i, d, i.compress_type)
print("windows with one launch, with every change:", changed % 100, changed // 100)
sys.exit(0 if changed == 101 else 1)
