"""Pictures from the image agent -> small, clean game files.
Sources: the shared Google Drive folder in $ART_FOLDER (link or id, "anyone with the link") and the folder art-inbox/.
Cuts out the green, shrinks, writes WebP to assets/art/, and lists what is missing or wrong in docs/ART_STATUS.md.
python tools/factory/import_art.py [--force]"""
import csv, html, io, json, os, re, sys, time, urllib.request
import numpy as np
from PIL import Image
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."))
OUT, INDEX, INBOX = ROOT + "/assets/art", ROOT + "/assets/art/index.json", ROOT + "/art-inbox"
# folder: (green screen?, final size, quality)
KIND = {"faces": (False, (256, 256), 80), "items": (True, (320, 320), 88), "places": (False, (720, 1280), 80), "people": (False, (512, 768), 84), "events": (False, (960, 540), 80),
        "ui": (True, (256, 256), 88), "buildings": (True, (320, 320), 88), "emblems": (True, (256, 256), 88), "trophies": (True, (320, 320), 88), "brand": (False, (512, 512), 92)}


def web(url):
    for i in range(4):
        try: return urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"}), timeout=60).read()
        except Exception as e:
            if i == 3: raise RuntimeError(type(e).__name__) from None      # never print the link: logs are public
            time.sleep(3 * (i + 1))


def listing(page):
    """[(id, name, is folder)] of Google's plain folder page."""
    out = []
    for e in re.split(r'class="flip-entry"', page)[1:]:
        t = re.search(r'flip-entry-title">([^<]*)<', e); f = re.search(r'/folders/([\w-]{10,})', e); d = re.search(r'/d/([\w-]{10,})', e) or re.search(r'id="entry-([\w-]{10,})"', e)
        if t and (f or d): out.append(((f or d).group(1), html.unescape(t.group(1)).strip(), bool(f)))
    return out


def drive(folder, path=""):
    for i, name, sub in listing(web(f"https://drive.google.com/embeddedfolderview?id={folder}#list").decode("utf-8", "replace")):
        if sub:
            if name.lower() != "candidates": yield from drive(i, path + name + "/")
        else: yield path + name, "drive:" + i, (lambda i=i: web(f"https://drive.google.com/uc?export=download&id={i}"))


def inbox():
    for d, _, fs in os.walk(INBOX):
        for f in fs:
            p = os.path.join(d, f); yield os.path.relpath(p, INBOX), f"inbox:{os.path.getsize(p)}:{int(os.path.getmtime(p)) if '--force' in sys.argv else 0}", (lambda p=p: open(p, "rb").read())


def ungreen(im):
    a = np.asarray(im.convert("RGB")).astype(np.float32) / 255; h, w = a.shape[:2]
    c = np.stack([a[y, x] for y in (3, h - 4) for x in (3, w - 4)])
    if ((c[:, 1] - np.maximum(c[:, 0], c[:, 2])) > .35).sum() < 3: raise ValueError("background is not green")
    r, g, b = a[..., 0], a[..., 1], a[..., 2]; m = np.maximum(r, b); al = 1 - np.clip((g - m - .06) / .62, 0, 1)
    rgb = np.dstack([r, np.minimum(g, m + .02), b]); k = np.maximum(al, .05)[..., None]; rgb = np.where(al[..., None] < 1, np.clip(rgb / k, 0, 1), rgb)
    o = Image.fromarray((np.dstack([rgb, al]) * 255).astype(np.uint8), "RGBA"); box = o.getchannel("A").point(lambda v: 255 * (v > 20)).getbbox()
    if not box: raise ValueError("empty picture")
    if box[0] <= 1 or box[1] <= 1 or box[2] >= w - 1 or box[3] >= h - 1: print("  note: object touches the edge")
    return o.crop(box)


def convert(raw, key):
    kind = key.split("/")[0]; green, size, q = KIND[kind]; im = Image.open(io.BytesIO(raw)); im.load()
    if int((re.search(r"^faces/.*_(\d+)$", key) or [0, 0])[1]) > 5: size, q = (224, 224), 74      # the crowd: thousands of them, 4 KB each
    elif kind == "faces" and not re.search(r"_\d$|_legend|_queen|/beast_", key): size = (512, 512)      # the first eighty stay sharp, the many later ones small
    if min(im.size) < min(size): raise ValueError(f"too small: {im.size[0]}x{im.size[1]}")
    if green:
        o = ungreen(im); m = size[0] - 12; k = min(m / o.width, m / o.height); o = o.resize((max(1, round(o.width * k)), max(1, round(o.height * k))), Image.LANCZOS)
        im = Image.new("RGBA", size); im.paste(o, ((size[0] - o.width) // 2, (size[1] - o.height) // 2))
    else:
        im = im.convert("RGB"); k = max(size[0] / im.width, size[1] / im.height); n = (round(im.width * k), round(im.height * k)); im = im.resize(n, Image.LANCZOS)
        x, y = (n[0] - size[0]) // 2, (n[1] - size[1]) // 2; im = im.crop((x, y, x + size[0], y + size[1]))
    dst = f"{OUT}/{key}.webp"; os.makedirs(os.path.dirname(dst), exist_ok=True); im.save(dst, quality=q, method=6)
    if key == "brand/icon": im.save(f"{OUT}/{key}.png")


def mark(im):
    """A picture in 256 signs: the same picture under two names has (almost) the same ones."""
    a = np.asarray(im.convert("L").resize((17, 16), Image.LANCZOS)).astype(int); return a[:, 1:] > a[:, :-1]


def main():
    start = time.time(); marks = {}; late = 0
    wanted = {r["file"][6:-4]: int(r["phase"]) for r in csv.DictReader(open(ROOT + "/docs/art-prompts.csv", encoding="utf-8"))}
    wanted.update({"faces/" + r["file"].split("/")[-1][:-4]: 8 for r in csv.DictReader(open(ROOT + "/docs/art-faces.csv", encoding="utf-8"))})
    wanted.update({"items/helmet_murmillo_t4": 0, "items/sica_t1": 0})
    seen = json.load(open(INDEX)) if os.path.exists(INDEX) else {}; bad = {}; new = 0; src = list(inbox()); link = os.environ.get("ART_FOLDER", "").strip()
    if link:
        m = re.search(r"/folders/([\w-]+)", link); found = list(drive(m.group(1) if m else link)); print(len(found), "files in Drive"); src += found
        if not found: bad["Drive"] = "folder is empty or not shared with the link"
    for path, tag, read in src:
        name = re.sub(r"\.(png|webp|jpe?g)$", "", path.replace("\\", "/"), flags=re.I)
        if name == path or re.search(r"(^|/)_?(candidates|rejected)/", path): continue
        key = next((k for k in wanted if name == k or name.endswith("/" + k)), None) or next((k for k in wanted if k.split("/")[1] == name.split("/")[-1]), None)
        if not key: bad[path] = "unknown name"; continue
        if seen.get(key) == tag and os.path.exists(f"{OUT}/{key}.webp") and "--force" not in sys.argv: continue
        if time.time() - start > 1500: late += 1; continue      # the rest comes with the next run, three hours later
        try:
            raw = read()
            if key.startswith("faces/"):
                if not marks: marks.update({k: mark(Image.open(f"{OUT}/{k}.webp")) for k in seen if k.startswith("faces/") and os.path.exists(f"{OUT}/{k}.webp")})
                m = mark(Image.open(io.BytesIO(raw))); twin = next((k for k, o in marks.items() if k != key and (m != o).sum() < 14), None)
                if twin: raise ValueError(f"the same picture as {twin}")
                marks[key] = m
            convert(raw, key); seen[key] = tag; new += 1; print("ok ", key)
        except Exception as e: bad[key] = str(e); print("BAD", key, e)
    if new: json.dump(dict(sorted(seen.items())), open(INDEX, "w"), indent=0)
    have = [k for k in wanted if k in seen]; t = [f"# وضعیت تصویرها\n\nآماده در بازی: **{len(have)} از {len(wanted)}**\n"]
    if bad: t.append("## باید دوباره ساخته شود\n\n" + "\n".join(f"- `{k}`: {v}" for k, v in sorted(bad.items())) + "\n")
    t.append("## هنوز نرسیده\n")
    for ph in sorted(set(wanted.values())):
        l = [k for k in wanted if wanted[k] == ph and k not in seen and k not in bad]
        if l: t.append(f"- مرحله‌ی {ph} ({len(l)}): " + ", ".join(f"`{k}`" for k in l[:80]) + (" ..." if len(l) > 80 else ""))
    open(ROOT + "/docs/ART_STATUS.md", "w", encoding="utf-8").write("\n".join(t) + "\n")
    if os.environ.get("GITHUB_STEP_SUMMARY"): open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8").write("\n".join(t[:2]) + "\n")
    if late: print(late, "wait for the next run")
    print(f"new {new}, bad {len(bad)}, ready {len(have)}/{len(wanted)}")


if __name__ == "__main__": main()
