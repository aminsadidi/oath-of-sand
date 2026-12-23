"""Crests of the schools: five shields / banners with a white field (coloured in the game) and golden signs in relief.
node tools/factory/crest_masks.js <mask dir>
python tools/factory/crests.py <out dir> shapes [number]  |  signs <mask dir>"""
import sys, os, glob
_a = sys.argv[:]; HERE = os.path.dirname(os.path.abspath(__file__)); sys.argv = [_a[0], _a[1], 'none', '']
src = open(HERE + '/icons.py').read(); src = src[:src.index("if WHAT == 'icons':")]; __file__ = HERE + '/icons.py'; exec(compile(src, 'icons.py', 'exec'))
from PIL import Image, ImageFilter
N = 256

def ortho(scale=2.3):
    c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); S.collection.objects.link(c); S.camera = c; c.location = (0, -8, 0); c.rotation_euler = (math.radians(90), 0, 0); c.data.type = 'ORTHO'; c.data.ortho_scale = scale
def render():
    S.render.filepath = '/tmp/_crest_%d.png' % os.getpid(); bpy.ops.render.render(write_still=True); return Image.open(S.render.filepath).convert('RGBA')

def bulge(pts, m, high, n=26):                      # a filled outline, domed towards us
    cx = sum(p[0] for p in pts) / len(pts); cz = sum(p[1] for p in pts) / len(pts); k = len(pts)
    vs = [(cx, -high, cz)]; fs = []
    for r in range(1, n + 1):
        t = r / n; y = -high * (1 - t * t)
        vs += [(cx + (x - cx) * t, y, cz + (z - cz) * t) for x, z in pts]
    fs += [(0, 1 + i, 1 + (i + 1) % k) for i in range(k)]
    for r in range(n - 1): fs += [(1 + r * k + i, 1 + (r + 1) * k + i, 1 + (r + 1) * k + (i + 1) % k, 1 + r * k + (i + 1) % k) for i in range(k)]
    return mesh(vs, fs, m, 0, True)
def rim(pts, r, m, y=0):
    c = bpy.data.curves.new('c', 'CURVE'); c.dimensions = '3D'; s = c.splines.new('POLY'); s.points.add(len(pts) - 1); s.use_cyclic_u = True
    for i, (x, z) in enumerate(pts): s.points[i].co = (x, y, z, 1)
    c.bevel_depth = r; c.bevel_resolution = 8; o = bpy.data.objects.new('t', c); S.collection.objects.link(o); c.materials.append(m)
def studs(pts, step, r, m, y):
    for x, z in pts[::step]: ball(r, (x, y, z), m)
def arc(f, a, b, n): return [f(a + (b - a) * i / n) for i in range(n)]

def round_(f, g):
    p = arc(lambda t: (math.cos(t), math.sin(t)), 0, math.tau, 96); bulge(p, f, .3); rim(p, .085, g); rim([(x * .86, z * .86) for x, z in p], .018, g, -.085); studs([(x * .995, z * .995) for x, z in p], 8, .035, g, -.085)
def oval(f, g):
    p = arc(lambda t: (.80 * math.cos(t), 1.02 * math.sin(t)), 0, math.tau, 96); bulge(p, f, .3); rim(p, .075, g); rim([(x * .87, z * .9) for x, z in p], .016, g, -.08)
def scutum(f, g):
    w, h, r = .80, 1.02, .2; p = []
    for sx, sz, a in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)):
        p += [(sx * (w - r) + r * math.cos(math.radians(a + 90 * i / 10)), sz * (h - r) + r * math.sin(math.radians(a + 90 * i / 10))) for i in range(11)]
        q = {(1, 1): ((w - r, h), (-(w - r), h)), (-1, 1): ((-w, h - r), (-w, -(h - r))), (-1, -1): ((-(w - r), -h), (w - r, -h)), (1, -1): ((w, -(h - r)), (w, h - r))}[(sx, sz)]
        p += [(q[0][0] + (q[1][0] - q[0][0]) * i / 12, q[0][1] + (q[1][1] - q[0][1]) * i / 12) for i in range(1, 12)]
    bulge(p, f, .3); rim(p, .075, g)
    for sx in (-1, 1):
        for sz in (-1, 1): ball(.07, (sx * .66, -.09, sz * .88), g, (1, .6, 1))
def heater(f, g):
    R = []
    R += [(-.84 + 1.68 * i / 24, .93 - .10 * math.sin(math.pi * i / 24) ** 2 + .07 * abs(math.cos(math.pi * i / 24)) ** 6) for i in range(25)]
    side = [(.84 * (1 - t ** 2.7) + .0, .93 - 2.0 * t) for t in [i / 30 for i in range(1, 31)]]
    R += side + [(-x, z) for x, z in side[-2::-1]]
    bulge(R, f, .28); rim(R, .078, g); studs(R[2:23:5], 1, .04, g, -.08)
def banner(f, g):
    nx, nz = 60, 60; vs = []; fs = []
    low = lambda u: -.80 - .16 * (1 - abs(2 * ((u * 3) % 1) - 1))
    fold = lambda u, v: -.055 * math.sin(u * 17 + .6 + v * 1.1) * (.25 + v) - .03 * math.sin(u * 7 + 2 * v)
    for k in range(nz + 1):
        for i in range(nx + 1):
            u, v = i / nx, k / nz; vs.append((-.80 + 1.6 * u, fold(u, v), .80 + (low(u) - .80) * v))
    fs = [(k * (nx + 1) + i, k * (nx + 1) + i + 1, (k + 1) * (nx + 1) + i + 1, (k + 1) * (nx + 1) + i) for k in range(nz) for i in range(nx)]
    mesh(vs, fs, f, 0, True)
    tube([(-.80 + 1.6 * i / 60, fold(i / 60, 1) - .03, low(i / 60)) for i in range(61)], .038, g)
    for s in (-1, 1): tube([(s * .80, fold((1 + s) / 2, k / 12) - .02, .80 + (low(0) - .80) * k / 12) for k in range(13)], .028, g); ball(.095, (s * .97, 0, .84), g)
    cyl(.055, 1.9, (0, 0, .84), g, (0, math.radians(90), 0))
    for x in (-.6, -.2, .2, .6): ring(.085, .022, (x, 0, .84), g, (0, math.radians(90), 0))
SHAPES = [round_, scutum, heater, oval, banner]

def shapes():
    for i, f in enumerate(SHAPES):
        if len(_a) > 3 and int(_a[3]) != i: continue
        two = []
        for mask in (0, 1):
            fresh(384); S.cycles.samples = 8 if mask else 40; S.view_settings.exposure = 0 if mask else .7
            if mask:
                S.world.node_tree.nodes['Background'].inputs[1].default_value = 0
                for o in [o for o in S.objects if o.type == 'LIGHT']: bpy.data.objects.remove(o)
                f(mat('w', (1, 1, 1), 0, 1, 0, 9, 1), mat('b', (0, 0, 0), 0, 1))
            else: f(mat('field', (.66, .66, .66), 0, .42 if i < 4 else .8, .02 if i < 4 else .12, 5 if i < 4 else 60, coat=.35 if i < 4 else 0), gold())
            ortho(); two.append(render().resize((N, N), Image.LANCZOS))
        a = two[0].getchannel('A'); o = Image.new('RGBA', (N * 2, N)); o.paste(two[0], (0, 0))
        o.paste(Image.merge('RGBA', [two[1].getchannel('R')] * 3 + [Image.new('L', (N, N), 255)]), (N, 0))
        p = f'{OUT}/shape_{i}.webp'; o.save(p, 'WEBP', quality=88, method=6, alpha_quality=95); print('OUT', p, os.path.getsize(p), flush=True)

def signs():                        # flat drawings (masks by crest_masks.js) blown up like chased gold leaf
    import numpy as np
    def smooth(a, r):
        k = np.exp(-np.arange(-int(3 * r), int(3 * r) + 1) ** 2 / (2 * r * r)); k /= k.sum(); f = lambda x: np.convolve(x, k, 'same'); return np.apply_along_axis(f, 0, np.apply_along_axis(f, 1, a))
    for i, f in enumerate(sorted(glob.glob(_a[3] + '/*.png'))):
        m = Image.open(f).convert('RGBA').getchannel('A'); b = m.getbbox(); m = m.crop(b); k = 440 / max(m.size); m = m.resize((round(m.width * k), round(m.height * k)), Image.LANCZOS); o = Image.new('L', (480, 480)); o.paste(m, ((480 - m.width) // 2, (480 - m.height) // 2)); a = np.asarray(o, 'float32') / 255
        h = sum(w * np.sqrt(np.clip(smooth(a, r) * 2 - 1, 0, 1)) * r for r, w in ((4, 1.5), (9, 1.1), (18, .8), (34, .5)))
        h = smooth(h, 1.6); gy, gx = np.gradient(h); n = np.stack([-gx * .75, -gy * .75, np.ones_like(h)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
        L = np.array([-.48, -.68, .56]); L /= np.linalg.norm(L); d = np.clip((n * L).sum(-1), -1, 1); hv = L + np.array([0, 0, 1]); hv /= np.linalg.norm(hv); sp = np.clip((n * hv).sum(-1), 0, 1)
        t = np.clip(.40 + .52 * d + np.linspace(.10, -.12, 480)[:, None], 0, 1); stops = [(0, (52, 20, 4)), (.28, (120, 62, 12)), (.52, (198, 128, 34)), (.74, (243, 190, 78)), (.92, (255, 230, 150)), (1, (255, 248, 214))]
        c = np.stack([np.interp(t, [s[0] for s in stops], [s[1][q] for s in stops]) for q in range(3)], -1); c += (sp ** 26)[..., None] * np.array([110, 100, 75]); c += np.clip(n[..., 1] - .45, 0, 1)[..., None] * np.array([90, 45, 10])
        edge = np.clip(smooth(a, 1.4) * 2 - 1, 0, 1) ** .5; c *= (.45 + .55 * edge)[..., None]
        im = Image.fromarray(np.dstack([np.clip(c, 0, 255), a * 255]).astype('uint8'), 'RGBA').resize((160, 160), Image.LANCZOS)
        p = f'{OUT}/sign_{i}.webp'; im.save(p, 'WEBP', quality=86, method=6, alpha_quality=92)
os.makedirs(OUT, exist_ok=True)
if _a[2] == 'shapes': shapes()
else: signs()
