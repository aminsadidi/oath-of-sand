"""Bronze, gold, enamel and leather frames of the interface, computed from height maps -> one small atlas.
python tools/factory/frames.py [preview.png]      writes assets/ui/kit.webp, assets/ui/kit.json, assets/ui/grain.webp"""
import json, os, sys
import numpy as np
from PIL import Image, ImageFilter
ROOT = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../..'); OUT = ROOT + '/assets/ui'; os.makedirs(OUT, exist_ok=True)
SS = 3                                                          # drawn three times larger, then reduced
R = np.random.default_rng(7)
hexa = lambda s: np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)]) / 255.
GOLD = [(0, '1d0b03'), (.22, '6b3a0e'), (.42, 'b8761f'), (.60, 'eab44c'), (.78, 'ffe7a2'), (1, 'fffbe6')]
BRONZE = [(0, '120804'), (.25, '3d2110'), (.48, '7a4a24'), (.68, 'b27a42'), (.86, 'e6b87c'), (1, 'ffe9c4')]
IRON = [(0, '0d0a09'), (.3, '2c2622'), (.55, '574c43'), (.8, '8d7d6d'), (1, 'd3c4b0')]
SILVER = [(0, '262626'), (.3, '6e6e6e'), (.55, 'a8a8a8'), (.8, 'e4e4e4'), (1, 'ffffff')]
def ramp(t, r):
    x = [a for a, _ in r]; c = np.array([hexa(h) for _, h in r]); return np.dstack([np.interp(t, x, c[:, i]) for i in range(3)])
def noise(h, w, s, o=4):
    """Seamless cloudy noise, 0..1"""
    f = np.fft.fft2(R.standard_normal((h, w))); y, x = np.fft.fftfreq(h)[:, None] * h, np.fft.fftfreq(w)[None] * w; k = np.sqrt(x * x + y * y); a = np.zeros_like(k)
    for i in range(o): q = max(h, w) / s * 2 ** i; a += np.exp(-((k - q) / (q * .5)) ** 2) / 2 ** i / q
    n = np.real(np.fft.ifft2(f * a)); return np.clip((n - n.mean()) / (n.std() * 5) + .5, 0, 1)
def sdf(w, h, r, inset=0., cut=0.):
    """Distance inside a rounded box (positive inside). cut > 0: corners bitten by a circle, like a Roman tablet"""
    y, x = np.mgrid[0:h, 0:w] + .5; px, py = np.abs(x - w / 2) - (w / 2 - inset - r), np.abs(y - h / 2) - (h / 2 - inset - r)
    d = r - (np.hypot(np.maximum(px, 0), np.maximum(py, 0)) + np.minimum(np.maximum(px, py), 0))
    if cut: d = np.minimum(d, np.hypot(np.abs(x - w / 2) - (w / 2 - inset), np.abs(y - h / 2) - (h / 2 - inset)) - cut)
    return d
def shade(H, rmp, amp=1., rough=.10, seed=18):
    """Metal seen from the front, lit from above, with a horizon line in the reflection"""
    H = H + noise(*H.shape, seed * SS, 3) * rough * 14 * SS / 3; gy, gx = np.gradient(H); n = 1 / np.sqrt(1 + (gx * amp) ** 2 + (gy * amp) ** 2); ny, nx = gy * amp * n, gx * amp * n      # > 0 faces the light
    t = .40 + .52 * ny + .12 * nx + .16 * np.exp(-((ny - .30) / .13) ** 2) - .10 * np.exp(-((ny + .12) / .10) ** 2); return ramp(np.clip(t, 0, 1), rmp)
aa = lambda d: np.clip(d / SS * 1.0 + .5, 0, 1)
smooth = lambda d, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((d - a) / (b - a), 0, 1))
def over(base, rgb, a):
    a = np.asarray(a)[..., None]; ba = base[..., 3:]; oa = a + ba * (1 - a); base[..., :3] = np.where(oa > 0, (rgb * a + base[..., :3] * ba * (1 - a)) / np.maximum(oa, 1e-6), 0); base[..., 3:] = oa; return base
def blur(a, s): return np.asarray(Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(s))) / 255.
def leather(h, w, a, b): return np.broadcast_to((hexa(a) + hexa(b)) / 2, (h, w, 3)).copy()       # the grain is laid over it in the game (grain.webp)
def new(w, h): return np.zeros((h * SS, w * SS, 4))
def shadow(im, d, s, a=.6, dy=0):
    k = blur(np.pad(aa(d), 0), s * SS) * a; k = np.roll(k, dy * SS, 0); return over(im, np.zeros(3), k)
def torus(d, c, w): x = np.clip((d - c) / w, -1, 1); return np.sqrt(np.maximum(0, 1 - x * x)) * w           # a round bar following the edge
KIT = {}
def out(name, im, m, pad):          # m = 9-patch margin, pad = how far shadow/ornaments reach outside the control. In final pixels (2 per interface point)
    h, w = im.shape[0] // SS, im.shape[1] // SS; al = im[..., 3:]; pm = (im[..., :3] * al).reshape(h, SS, w, SS, 3).mean((1, 3)); a = al.reshape(h, SS, w, SS, 1).mean((1, 3)); KIT[name] = (np.dstack([pm / np.maximum(a, 1e-4), a]), m, pad)
def flat_center(im, m):              # the stretched middle: keep only the average along the stretched direction
    m *= SS; h, w = im.shape[:2]; im[:, m:w - m] = im[:, m:w - m].mean(1, keepdims=True); im[m:h - m, :] = im[m:h - m, :].mean(0, keepdims=True); return im

def panel(name, rmp, a, b, rim=5, glow=None, r=22, size=132, m=60, stitch=True):
    p = 10; W = size * SS; d = sdf(W, W, r * SS, p * SS); im = shadow(new(size, size), d, 5, .75, 3)
    body = leather(W, W, a, b); y = np.linspace(0, 1, W)[:, None]; k = 1.16 - .34 * y - .45 * (1 - smooth(d, rim * SS, (rim + 20) * SS)); body = body * k[..., None]
    if glow: body = body + hexa(glow) * (np.exp(-np.maximum(d - rim * SS, 0) / (9 * SS)) * .34)[..., None]
    over(im, np.clip(body, 0, 1), aa(d)); over(im, shade(torus(d, rim * SS / 2 + SS, rim * SS / 2 + SS), rmp, 1.1), aa(d) * aa((rim + 2) * SS - d)); over(im, np.zeros(3), np.exp(-np.maximum(d - (rim + 2) * SS, 0) / (2.2 * SS)) * (d > (rim + 2) * SS) * .75)
    if stitch: over(im, hexa('000000'), np.exp(-((d - (rim + 9) * SS) / (1.1 * SS)) ** 2) * .5); over(im, hexa('ffdca0'), np.exp(-((d - (rim + 10.4) * SS) / (.7 * SS)) ** 2) * .13)
    out(name, flat_center(im, m), m, p)
def studs(im, w, h, pts, r, rmp):
    y, x = np.mgrid[0:h * SS, 0:w * SS] + .5
    for cx, cy in pts:
        q = np.hypot(x - cx * SS, y - cy * SS); k = r * SS; over(im, np.zeros(3), np.clip(1 - (np.hypot(x - cx * SS, y - (cy + 2.5) * SS) - k * .7) / (k * .8), 0, 1) * .6); over(im, shade(np.sqrt(np.maximum(0, k * k - q * q)) * 1.0, rmp, .8, .03), aa(k - q))
def sheet():
    s, p, m = 224, 14, 100; W = s * SS; d = sdf(W, W, 10 * SS, p * SS, 26 * SS); im = shadow(new(s, s), d, 7, .85, 4)
    body = leather(W, W, '21130b', '382316') * (.62 + .48 * smooth(d, 12 * SS, 60 * SS))[..., None]; over(im, np.clip(body, 0, 1), aa(d))
    over(im, shade(torus(d, 6 * SS, 6 * SS), GOLD, 1.0, .06), aa(d) * aa(12 * SS - d)); over(im, hexa('0c0502'), aa(d - 12 * SS) * aa(17 * SS - d) * .9); over(im, shade(torus(d, 18.5 * SS, 2.2 * SS), BRONZE, 1.4, .04), aa(d - 16.3 * SS) * aa(20.7 * SS - d)); over(im, np.zeros(3), np.exp(-np.maximum(d - 21 * SS, 0) / (5 * SS)) * (d > 21 * SS) * .6)
    c = p + 13; pts = [(c, c), (s - c, c), (c, s - c), (s - c, s - c)]; studs(im, s, s, pts, 13, BRONZE); studs(im, s, s, pts, 8.5, GOLD); out('sheet', flat_center(im, m), m, p)
def button(name, body, rmp, dark, down=False):
    w, h, p, m = 140, 124, 10, 52; r = 20; d = sdf(w * SS, h * SS, r * SS, p * SS); im = shadow(new(w, h), d, 5, .85, 5 if not down else 1); lip = 0 if down else 8
    over(im, hexa(dark) * .55, aa(d)); D = np.roll(d, -lip * SS // 2, 0); up = np.minimum(D, d); up = np.minimum(up, (np.arange(h * SS)[::-1][:, None] - (p + lip) * SS)); d2 = np.minimum(d, sdf(w * SS, h * SS, r * SS, p * SS)); y = np.clip((np.arange(h * SS)[:, None] / SS - p) / (h - 2 * p - lip), 0, 1)
    top = np.zeros((h * SS, w * SS)); q = sdf(w * SS, (h - 2 * p - lip) * SS, (r - 1) * SS, 0)[:, p * SS:(w - p) * SS]; q = sdf((w - 2 * p) * SS, (h - 2 * p - lip) * SS, r * SS, 0); top = np.full((h * SS, w * SS), -9. * SS); o = (p + (3 if down else 0)) * SS; top[o:o + q.shape[0], p * SS:(w - p) * SS] = q
    over(im, shade(torus(top, 3 * SS, 3.4 * SS), rmp, 1.0, .04), aa(top)); inn = top - 6 * SS; g = [hexa(c) for c in body]; t = y[..., None]; col = np.where(t < .5, g[0] * (1 - t * 2) + g[1] * t * 2, g[1] * (2 - 2 * t) + g[2] * (2 * t - 1)); col = np.broadcast_to(col, (h * SS, w * SS, 3))
    col = col * (.62 + .38 * smooth(inn, 0, 7 * SS))[..., None]; col = col * (.72 if down else 1); over(im, np.clip(col, 0, 1), aa(inn)); over(im, np.ones(3), aa(inn - 1.5 * SS) * np.exp(-((y - .10) / .05) ** 2) * (.05 if down else .42) * aa(top - 11 * SS)); out(name, flat_center(im, m), m, p)
def tile(name, rmp, a='0d0704', b='1d120b', r=18, rim=4, size=108, m=48):       # sunk slot; the rim is grey so it can take the colour of the rarity
    p = 4; W = size * SS; d = sdf(W, W, r * SS, p * SS); im = new(size, size); body = leather(W, W, a, b); y = np.linspace(0, 1, W)[:, None]; body = body * (.65 + .75 * y)[..., None]; over(im, np.clip(body, 0, 1), aa(d)); over(im, np.zeros(3), np.exp(-np.maximum(d - rim * SS, 0) / (6 * SS)) * .7 * aa(d)); out(name + '_in', flat_center(im, m), m, p)
    im = new(size, size); over(im, shade(torus(d, (rim / 2 + 1) * SS, (rim / 2 + 1) * SS), rmp, 1.1, .05), aa(d) * aa((rim + 2) * SS - d)); out(name + '_rim', flat_center(im, m), m, p)
def pill(name, rmp, a, b, h=56, r=26, rim=3):
    p = 4; w = 84; m = 27 if h < 60 else 34; d = sdf(w * SS, h * SS, min(r, h / 2 - p) * SS, p * SS); im = new(w, h); y = np.linspace(0, 1, h * SS)[:, None]; body = np.broadcast_to((hexa(a) * (1 - y[..., None]) + hexa(b) * y[..., None]), (h * SS, w * SS, 3)); over(im, body, aa(d)); over(im, np.zeros(3), np.exp(-np.maximum(d, 0) / (5 * SS)) * .55 * aa(d))
    if rmp: over(im, shade(torus(d, (rim / 2 + 1) * SS, (rim / 2 + 1) * SS), rmp, 1.1, .05), aa(d) * aa((rim + 2) * SS - d))
    out(name, im, m, p)
def fill():
    w, h = 40, 24; d = sdf(w * SS, h * SS, 11 * SS, SS); im = new(w, h); y = np.linspace(0, 1, h * SS)[:, None]; v = np.interp(y, [0, .18, .42, .55, 1], [.75, 1.25, 1.0, .78, .55]); over(im, np.clip(np.broadcast_to(v[..., None], (h * SS, w * SS, 3)) * .8, 0, 1), aa(d)); out('fill', im, 12, 0)
def strip():                        # nav bar and top bar: leather with a bronze edge on top
    w, h = 96, 96; im = new(w, h); y = np.arange(h * SS)[:, None] / SS; body = leather(h * SS, w * SS, '1a0e07', '2c1a0f') * np.interp(y, [0, 12, 40, 96], [.5, 1.25, .95, .6])[..., None]; over(im, np.clip(body, 0, 1), np.broadcast_to(aa((y - 8) * SS), (h * SS, w * SS)))
    d = np.broadcast_to((y - 4) * SS, (h * SS, w * SS)); over(im, np.zeros(3), np.broadcast_to(np.exp(-np.maximum(y - 13, 0) / 5) * (y > 13) * .7, (h * SS, w * SS))); over(im, shade(torus(d, 5 * SS, 5 * SS), GOLD, .9, .04), aa(d) * aa(10 * SS - d)); im[:, :] = im.mean(1, keepdims=True); out('strip', im, 30, 0)
def frame():                        # around portraits: see-through middle
    s, p, m = 132, 6, 44; d = sdf(s * SS, s * SS, 16 * SS, p * SS); im = shadow(new(s, s), d, 3, .8, 2); im[..., 3] *= 1 - aa(d - 5 * SS); over(im, np.zeros(3), np.exp(-np.maximum(d - 8 * SS, 0) / (7 * SS)) * aa(d - 5 * SS) * .75)
    over(im, shade(torus(d, 5 * SS, 5 * SS), SILVER, 1.0, .05), aa(d) * aa(10 * SS - d)); c = p + 7; studs(im, s, s, [(c, c), (s - c, c), (c, s - c), (s - c, s - c)], 7, SILVER); im = flat_center(im, m); out('frame', im, m, p)
def medal():                        # round plate behind numbers and round buttons (not stretched)
    s = 128; y, x = np.mgrid[0:s * SS, 0:s * SS] + .5; q = np.hypot(x - s * SS / 2, y - s * SS / 2); d = 56 * SS - q; im = shadow(new(s, s), d, 5, .8, 4); b = leather(s * SS, s * SS, '1c1009', '3a2415') * (1.25 - .7 * (y / s / SS))[..., None]; over(im, np.clip(b, 0, 1), aa(d)); over(im, np.zeros(3), np.exp(-np.maximum(d - 10 * SS, 0) / (6 * SS)) * .6 * aa(d)); over(im, shade(torus(d, 5 * SS, 5 * SS), GOLD, 1.0, .05), aa(d) * aa(10 * SS - d)); out('medal', im, 8, 0)
def ribbon():                       # red cloth band with gold edges, for headings
    w, h = 200, 84; im = new(w, h); y, x = np.mgrid[0:h * SS, 0:w * SS] / SS; e = np.minimum(x, w - x); body = (y > 10) & (y < 70); tail = 26 - np.abs(y - 40) * .55; d = np.minimum(np.minimum(y - 10, 70 - y), e - np.clip(24 - np.abs(y - 40) * .8, 0, 99)) * SS; im = shadow(im, d, 4, .7, 4); f = np.full((h * SS, w * SS), .55); c = (hexa('5a0d08') * (1 - f[..., None]) + hexa('9d1c12') * f[..., None]) * (1.2 - .5 * (y / 80))[..., None]; over(im, np.clip(c, 0, 1), aa(d)); g = np.minimum(y - 10, 70 - y) * SS; over(im, shade(torus(g, 6 * SS, 2.4 * SS), GOLD, 1.1, .04), aa(d) * aa(g - 3.6 * SS) * aa(8.4 * SS - g)); m = 64; q = m * SS; im[:, q:-q] = im[:, q:-q].mean(1, keepdims=True); out('ribbon', im, 40, 0); KIT['ribbon'] = (KIT['ribbon'][0], (64, 40), 0)

panel('panel', BRONZE, '1f130c', '35221699'[:6]); panel('panel_gold', GOLD, '3a2109', '5a3813', 6, 'ffb347'); panel('panel_red', BRONZE, '340c08', '54160e', 5, 'ff5030'); panel('panel_dim', IRON, '17100c', '241913', 4, stitch=False)
sheet(); button('gold', ('ffdd7d', 'eeaa35', 'b9701a'), GOLD, '6b3a0e'); button('gold_down', ('eeaa35', 'd99428', 'a9651a'), GOLD, '6b3a0e', True); button('dark', ('6b4a31', '4b3120', '301e13'), BRONZE, '1b0f08'); button('dark_down', ('4b3120', '3d2719', '2a1a10'), BRONZE, '1b0f08', True); button('red', ('d8422c', 'ab2114', '6e0f09'), GOLD, '3a0603'); button('red_down', ('ab2114', '8d1a10', '5e0d08'), GOLD, '3a0603', True); button('off', ('3a332d', '2d2722', '221d19'), IRON, '0f0c0a', True)
tile('tile', SILVER); pill('chip', None, '120a06', '2a1b12'); pill('chip_gold', GOLD, '3a2109', '6b4315'); pill('trough', IRON, '050302', '140c08', 36, 14, 2); fill(); strip(); frame(); medal(); ribbon()
# pack the atlas (simple shelves)
items = sorted(KIT.items(), key=lambda k: -k[1][0].shape[0]); W = 1024; x = y = row = 0; at = {}
for n, (a, m, p) in items:
    h, w = a.shape[:2]
    if x + w + 2 > W: x, y, row = 0, y + row + 2, 0
    at[n] = (x, y, w, h); x += w + 2; row = max(row, h)
H = y + row; atlas = np.zeros((H, W, 4))
for n, (a, m, p) in items: X, Y, w, h = at[n]; atlas[Y:Y + h, X:X + w] = a
im = Image.fromarray((np.clip(atlas, 0, 1) * 255 + .5).astype(np.uint8), 'RGBA'); im.save(OUT + '/kit.webp', quality=92, method=6, alpha_quality=100)
json.dump({n: {'at': at[n], 'm': list(m) if isinstance(m, tuple) else [m, m], 'pad': p} for n, (a, m, p) in KIT.items()}, open(OUT + '/kit.json', 'w'))
n = noise(128, 128, 5, 4); g = noise(128, 128, 40, 3); v = np.clip((n - .5) * 2.2 + (g - .5) * 1.2, -1, 1); Image.fromarray(np.dstack([np.where(v > 0, 255, 0)] * 3 + [np.abs(v) * 90]).astype(np.uint8), 'RGBA').save(OUT + '/grain.webp', quality=80, alpha_quality=70)
if len(sys.argv) > 1: b = Image.new('RGBA', im.size, (70, 46, 30, 255)); b.alpha_composite(im); b.save(sys.argv[1])
print('kit', im.size, {f: os.path.getsize(OUT + '/' + f) for f in os.listdir(OUT) if f.endswith('webp')})
