"""Wolf, bear and lion for the arena: free textured models put on one small skeleton with motions written here -> one light GLB each.
python tools/factory/beasts.py <sources dir> <wolf|bear|lion> <out.glb>     (sources: tools/factory/fetch.sh; authors in docs/THIRD_PARTY.md)
The animals look along -Y in Blender, which is +Z in Godot like the fighters."""
import bpy, sys, os, math
import numpy as np
from mathutils import Vector as V, Matrix, Quaternion as Q
SRC, KIND, OUT = os.path.abspath(sys.argv[1]), sys.argv[2], os.path.abspath(sys.argv[3])
SIZE = {'wolf': 1.12, 'lion': 1.62, 'bear': 1.55}[KIND]                # height in metres
TAIL = {'wolf': 1, 'lion': .35, 'bear': 0}[KIND]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f'{SRC}/{KIND}.glb'); S = bpy.context.scene
arm0 = next((o for o in S.objects if o.type == 'ARMATURE'), None)
if KIND == 'bear': arm0.data.pose_position = 'REST'; S.frame_set(74)
bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get()
SKIP = {'wolf': ('5',), 'bear': ('Knee2L', 'Knee2R', 'KneefrontL', 'FrontKneeR'), 'lion': ()}[KIND]       # whiskers, loose knee plates
parts = [o for o in S.objects if o.type == 'MESH' and not o.name.startswith('Icosph') and not any(o.name == k or (len(k) > 2 and o.name.startswith(k + '_')) for k in SKIP)]
raw = []
for o in parts:
    m = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); m.transform(o.matrix_world); raw.append((o.name, m, {g.index: g.name for g in o.vertex_groups}))
P = np.array([v.co for _, m, _ in raw for v in m.vertices]); lo, hi = P.min(0), P.max(0); K = 1 / (hi[2] - lo[2]); C = V(((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, lo[2]))
if KIND == 'bear': C.x = lo[0] + .0; body = next(m for n, m, _ in raw if n == 'Object_7'); C.x = sum(v.co.x for v in body.vertices) / len(body.vertices)
norm = lambda p: (V(p) - C) * K                                         # height 1, feet on 0, middle of the body on 0
for _, m, _ in raw: m.transform(Matrix.Scale(K, 4) @ Matrix.Translation(-C))
if KIND == 'lion':                   # the sculpt is split along its seams: close them, so no gap opens when it moves
    import bmesh
    for _, m, _ in raw: bm = bmesh.new(); bm.from_mesh(m); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0012); bm.to_mesh(m); bm.free()
def fur(h, w, seed, long=9.):          # soft strands, seamless
    r = np.random.default_rng(seed); f = np.fft.fft2(r.standard_normal((h, w))); y, x = np.fft.fftfreq(h)[:, None] * h, np.fft.fftfreq(w)[None] * w
    n = np.real(np.fft.ifft2(f * np.exp(-(x / (w * .16)) ** 2 - (y * long / (h * .16)) ** 2) * (1 - np.exp(-(x * x + y * y) / 60)))); return np.clip(n / n.std() / 2.6, -1, 1)[..., None]

# ---- joints: name: (parent, head, tail), and who moves which vertex of a model that came with a skin
J, MAP = {}, {}
def spine(hip, mid, chest, neck, head, nose, jaw, chin, t0=None, t1=None, t2=None):
    J.update({'hip': (0, hip, mid), 'spine': ('hip', mid, chest), 'chest': ('spine', chest, neck), 'neck': ('chest', neck, head), 'head': ('neck', head, nose), 'jaw': ('head', jaw, chin)})
    if t0: J.update({'tail1': ('hip', t0, t1), 'tail2': ('tail1', t1, t2)})
def legs(f, h):
    for pre, x, p, pts in (('f', f[0], 'chest', f[1]), ('h', h[0], 'hip', h[1])):
        for side, sx in (('l', x), ('r', -x)):
            for i, part in enumerate(('up', 'low', 'foot')): J[f'{pre}{side}_{part}'] = (p if i == 0 else f'{pre}{side}_{("up", "low")[i-1]}', (sx,) + pts[i], (sx,) + pts[i+1])
if KIND == 'lion':
    spine((0, .27, .60), (0, .10, .62), (0, -.10, .62), (0, -.27, .66), (0, -.45, .80), (0, -.63, .74), (0, -.50, .72), (0, -.61, .67), (0, .35, .62), (0, .44, .32), (0, .62, .13))
    legs((.105, [(-.27, .54), (-.215, .37), (-.225, .11), (-.32, .02)]), (.10, [(.24, .55), (.17, .37), (.325, .20), (.24, .03)]))
elif KIND == 'bear':
    spine((0, .52, .66), (0, .25, .70), (0, -.02, .70), (0, -.22, .68), (0, -.47, .66), (0, -.79, .66), (0, -.55, .56), (0, -.70, .47))
    legs((.235, [(-.20, .66), (-.02, .363), (.0, .10), (-.18, .02)]), (.235, [(.55, .60), (.50, .323), (.67, .09), (.47, .02)]))
    for n in arm0.data.bones.keys():
        t_ = n.split('_')[-1]; i = int(t_) if t_.isdigit() else 0; b = n[7:]
        MAP[n] = ('hip' if any(k in b for k in ('Pelvis', 'Spine1', 'Tail', 'oint', 'Platform')) else 'spine' if any(k in b for k in ('Spine2', 'Spine3', 'Spine4')) else 'chest' if any(k in b for k in ('Spine', 'Ribcage')) else 'neck' if any(k in b for k in ('Neck1', 'Neck2', 'Neck3', 'Neck4')) else 'jaw' if 'HeadBone002' in b else 'head' if any(k in b for k in ('Neck5', 'Head')) else 0)
        if not MAP[n]: pre = ('f' if i < 32 else 'h') + ('l' if (16 <= i <= 23 or 35 <= i <= 41) else 'r'); MAP[n] = pre + ('_up' if 'Leg1_' in b else '_low' if 'Leg2_' in b else '_foot')
else:
    # this file keeps its bones a hundred times smaller than the skin
    pb = {b.name: norm((arm0.matrix_world @ b.head) * 100) for b in arm0.pose.bones}; at = lambda k: tuple(next(p for n, p in pb.items() if n.startswith(k)))
    mid = lambda k: (0,) + at(k)[1:]
    spine(mid('Spine_06'), mid('Spine_04'), mid('Spine_02'), mid('Neck'), mid('Head'), mid('JawnUp_end'), mid('JawnDown'), mid('Toungle_05'), mid('Tail_01'), mid('Tail_05'), mid('Tail_10'))
    leg = lambda pre: (abs(at(f'UperArm{pre}_L')[0]), [at(f'{k}{pre}_L')[1:] for k in ('UperArm', 'LowerArm', 'Wrist')] + [at(f'Clawn_02_{pre}_L')[1:]])
    legs(leg('Front'), leg('Back'))
    for n in pb:
        sd = 'l' if pb[n].x > 0 else 'r'; f = 'f' if 'Front' in n else 'h'
        MAP[n] = 'tail1' if any(n.startswith(f'Tail_0{i}') for i in '1234') else 'tail2' if n.startswith('Tail') else 'jaw' if n.startswith(('JawnDown', 'Toungle')) else 'head' if n.startswith(('Head', 'Jawn', 'Ear', 'Eye')) else 'neck' if n.startswith('Neck') else 'hip' if n.startswith(('Root', '_root', 'Spine_06', 'Spine_05', 'ShoulderBack')) else 'spine' if n.startswith(('Spine_04', 'Spine_03')) else 'chest' if n.startswith(('Spine', 'ShoulderFront')) else f + sd + ('_up' if n.startswith('Uper') else '_low' if n.startswith('Lower') else '_foot')
def seg(p, a, b):
    a, b = V(a), V(b); d = b - a
    return (p - a - d * max(0, min(1, (p - a).dot(d) / d.length_squared))).length
def near(p, bones, k=5):
    d = {b: 1 / (seg(p, J[b][1], J[b][2]) + .015) ** k for b in bones}; t = sum(d.values()); return {b: w / t for b, w in d.items()}
def soften(m, W, n):                 # neighbours share their weights, so the skin bends instead of folding
    nb = [[] for _ in m.vertices]
    for e in m.edges: a, b = e.vertices; nb[a].append(b); nb[b].append(a)
    names = sorted({b for w in W for b in w}); A = np.array([[w.get(b, 0) for b in names] for w in W])
    for _ in range(n): A = np.array([A[i] * .5 + (A[l].mean(0) * .5 if l else A[i] * .5) for i, l in enumerate(nb)])
    return [{b: x for b, x in zip(names, r) if x > .01} for r in A]

# ---- one atlas for all the skins: part -> cell (x, y, size) in a 1024 picture
BIG, HALF_, Q_ = 512, 512, 256
def picture(mat, slot):
    b = next(n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); s = [b.inputs[slot]]; seen = set()
    while s:
        x = s.pop()
        for l in x.links:
            n = l.from_node
            if n in seen: continue
            seen.add(n)
            if n.type == 'TEX_IMAGE': return n.image
            s += list(n.inputs)
def pixels(im, w, h, normal=False):
    im = im.copy(); im.scale(w, h); a = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(a); return a.reshape(h, w, 4)
CELL = {'wolf': {'0': (0, 0, 1024, 768), '1': (0, 768, 256, 256), '2': (256, 768, 128, 128), '3': (384, 768, 128, 128), '4': (512, 768, 256, 256)}, 'bear': {'*': (0, 0, 1024, 1024)},
        'lion': {'defaultMaterial.007': (0, 0, 512, 512), 'defaultMaterial.003': (512, 0, 512, 512), 'defaultMaterial': (0, 512, 512, 512), 'defaultMaterial.005': (512, 512, 256, 256), 'defaultMaterial.006': (768, 512, 256, 256), 'defaultMaterial.001': (512, 768, 256, 256), 'defaultMaterial.002': (768, 768, 128, 128), 'defaultMaterial.004': (896, 768, 128, 256)}}[KIND]
col = np.zeros((1024, 1024, 4), np.float32); nor = np.zeros((1024, 1024, 4), np.float32); nor[:] = (.5, .5, 1, 1); done = set()
KEEP = {'defaultMaterial.003': .5, 'defaultMaterial.004': .22, 'defaultMaterial.002': .16, 'defaultMaterial.005': .22, 'defaultMaterial.006': .3, 'defaultMaterial.007': .6, 'defaultMaterial': .9}
vs, fs, uvs, WT = [], [], [], []
for name, m, groups in raw:
    if KIND == 'lion' and KEEP.get(name, 1) < 1:
        o = bpy.data.objects.new('t', m); S.collection.objects.link(o); q = o.modifiers.new('d', 'DECIMATE'); q.ratio = KEEP[name]; q.use_collapse_triangulate = True; bpy.context.view_layer.update(); m = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    cell = CELL.get(name) or CELL['*']
    if cell not in done:
        done.add(cell); x, y, w, h = cell; mt = m.materials[0]; c = pixels(picture(mt, 'Base Color'), w, h); n = picture(mt, 'Normal')
        if KIND == 'wolf' and name == '0': g = np.clip(c[..., :3], 0, 1); l = g.mean(2, keepdims=True); c[..., :3] = np.clip((g ** 1.55) * np.array([.84, .80, .74]) * (.50 + .30 * (1 - l)), 0, 1)
        if KIND == 'wolf' and name == '2': c[..., :3] *= np.array([.62, .50, .36])
        if KIND == 'wolf' and name == '3': c[..., :3] = c[..., :3].mean(2, keepdims=True) * np.array([1.5, .85, .12])
        if KIND == 'lion' and not name.endswith(('.002', '.004')):
            g = c[..., :3]; l = g.mean(2, keepdims=True); g = l + (g - l) * (.70 if name != 'defaultMaterial' else .8); body = name in ('defaultMaterial.003', 'defaultMaterial.005', 'defaultMaterial.007')
            c[..., :3] = np.clip((g ** 1.12) * (np.array([.90, .84, .74]) if body else np.array([.74, .68, .66])) * (1 + fur(h, w, len(done)) * (.055 if body else .30) * (.4 if name.endswith('7') else 1)), 0, 1)
        if KIND == 'bear': g = c[..., :3].copy(); l = g.mean(2, keepdims=True); warm = np.clip((g[..., :1] - g[..., 2:]) / np.maximum(l, .02) * 2.2 - .25, 0, 1); c[..., :3] = (l * np.array([1.12, .92, .74]) * .72 + g * np.array([.70, .72, .72]) * .28) * warm + g * np.array([.80, .84, .92]) * (1 - warm)
        if 0: c[..., :3] = np.clip(c[..., :3] ** 1.08 * np.array([.86, .84, .84]), 0, 1)
        col[y:y+h, x:x+w] = c
        if n: nor[y:y+h, x:x+w] = pixels(n, w, h)
    W = []
    for v in m.vertices:
        d = {}
        if MAP and groups and len(v.groups):
            for g in v.groups:
                if g.weight > 0: b = MAP[groups[g.group]]; d[b] = d.get(b, 0) + g.weight
        if not d:
            p = v.co; sd = 'l' if p.x > 0 else 'r'
            if KIND == 'bear': d = {'chest': .55, ('fl_up' if p.x > 0 else 'fr_up'): .45} if p.y < 0 else {'hip': .55, ('hl_up' if p.x > 0 else 'hr_up'): .45}
            elif KIND == 'wolf': d = {'head': 1}
            elif name in ('defaultMaterial.007',):
                j = p.z < .684 + max(0, p.y + .575) * .35 and p.y < -.515; d = {'jaw': 1} if j else {'head': 1}
            elif name in ('defaultMaterial.001', 'defaultMaterial.002'): d = {'head': 1}
            elif name == 'defaultMaterial':
                t = max(0, min(1, (p.y + .50) / .20 + max(0, .66 - p.z) * 1.6)); d = {'head': 1 - t, 'neck': t * (1 - max(0, p.y + .24) * 4), 'chest': t * max(0, p.y + .24) * 4}
            elif name in ('defaultMaterial.005', 'defaultMaterial.006'): d = near(p, ('hip', 'tail1', 'tail2') if p.z > .5 else ('tail1', 'tail2'))
            elif name == 'defaultMaterial.004': d = {('f' if p.y < -.05 else 'h') + sd + '_foot': 1}
            else:
                a = near(p, ('hip', 'spine', 'chest', 'neck'), 4); l = near(p, [b for b in J if b[1:2] == sd and b[2:3] == '_' and b[0] == ('f' if p.y < 0 else 'h')], 5); k = max(0, min(1, (.60 - p.z) / .20)); k = k * k * (3 - 2 * k)
                if p.z > .36 and abs(p.y - (-.24 if p.y < 0 else .24)) > .14: k *= .35
                d = {b: x * (1 - k) for b, x in a.items()}
                for b, x in l.items(): d[b] = d.get(b, 0) + x * k
        t = sum(d.values()) or 1; W.append({b: x / t for b, x in d.items()})
    if KIND == 'lion' and name == 'defaultMaterial.003': W = soften(m, W, 14)
    if KIND == 'lion' and name == 'defaultMaterial': W = soften(m, W, 4)
    n0 = len(vs); vs += [v.co.copy() for v in m.vertices]; WT += W; uv = m.uv_layers[0].data; x, y, w, h = cell
    for p in m.polygons:
        if KIND == 'lion' and name == 'defaultMaterial.007':        # the lips part, so the mouth can open
            j = [W[i].get('jaw', 0) > .5 for i in p.vertices]
            if any(j) and not all(j) and sum(m.vertices[i].co.y for i in p.vertices) / len(j) < -.535: continue
        fs.append(tuple(i + n0 for i in p.vertices)); uvs.append([((x + (uv[i].uv.x % 1.0 if not 0 <= uv[i].uv.x <= 1 else uv[i].uv.x) * w) / 1024, (y + (uv[i].uv.y % 1.0 if not 0 <= uv[i].uv.y <= 1 else uv[i].uv.y) * h) / 1024) for i in p.loop_indices])
if KIND == 'lion':                   # inside of the mouth and four fangs; small flat colours live in a free corner of the atlas
    col[1024-64:1024, 768:800] = (.16, .02, .02, 1); col[1024-64:1024, 800:832] = (.88, .80, .62, 1); col[1024-64:1024, 832:864] = (.50, .12, .12, 1)
    RED, BONE, TONGUE = (784/1024, 990/1024), (816/1024, 990/1024), (848/1024, 990/1024)
    def add(pts, faces, uv, w): n = len(vs); vs.extend(V(p) for p in pts); WT.extend([w] * len(pts)); fs.extend(tuple(i + n for i in f) for f in faces); uvs.extend([[uv] * len(f) for f in faces])
    def blob(c, r, uv, w, n=8):
        pts = [(c[0] + r[0] * math.sin(math.pi * i / 5) * math.cos(math.tau * j / n), c[1] + r[1] * math.sin(math.pi * i / 5) * math.sin(math.tau * j / n), c[2] + r[2] * math.cos(math.pi * i / 5)) for i in range(1, 5) for j in range(n)]
        add(pts, [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(3) for j in range(n)] + [tuple(range(n))[::-1], tuple(range(3 * n, 4 * n))], uv, w)
    blob((0, -.545, .70), (.040, .050, .022), RED, {'head': 1}); blob((0, -.550, .668), (.036, .045, .012), RED, {'jaw': 1}); blob((0, -.556, .676), (.020, .042, .008), TONGUE, {'jaw': 1})
    for sx in (-1, 1):
        for y_, z_, l, w in ((-.600, .690, -.030, 'head'), (-.594, .672, .022, 'jaw')): add([(sx * .022 + .006 * math.cos(math.tau * i / 5), y_ + .006 * math.sin(math.tau * i / 5), z_) for i in range(5)] + [(sx * .021, y_ + .004, z_ + l)], [(i, (i + 1) % 5, 5) for i in range(5)], BONE, {w: 1})
me = bpy.data.meshes.new('beast'); me.from_pydata(vs, [], fs); ul = me.uv_layers.new(name='UVMap')
for p, u in zip(me.polygons, uvs):
    p.use_smooth = True
    for i, c in zip(p.loop_indices, u): ul.data[i].uv = c
for o in list(S.objects): bpy.data.objects.remove(o)
for a in list(bpy.data.actions): bpy.data.actions.remove(a)
mesh = bpy.data.objects.new('beast', me); S.collection.objects.link(mesh)
for i, w in enumerate(WT):
    for b, x in sorted(w.items(), key=lambda q: -q[1])[:4]: (mesh.vertex_groups.get(b) or mesh.vertex_groups.new(name=b)).add([i], x, 'REPLACE')
bpy.context.view_layer.objects.active = mesh
if KIND == 'lion': wn = mesh.modifiers.new('w', 'WELD'); wn.merge_threshold = .0004; bpy.ops.object.modifier_apply(modifier='w'); me = mesh.data
m = bpy.data.materials.new('fur'); m.use_nodes = True; nt = m.node_tree; bs = nt.nodes['Principled BSDF']; bs.inputs['Roughness'].default_value = .86
for a, key, cs in ((col, 'Base Color', 'sRGB'), (nor, 'Normal', 'Non-Color')):
    im = bpy.data.images.new(f'{KIND}_{"skin" if key != "Normal" else "bumps"}', 1024, 1024, alpha=True); im.colorspace_settings.name = cs; im.pixels.foreach_set(a.ravel()); im.update()
    if key == 'Normal': im.scale(512, 512)
    im.pack(); t = nt.nodes.new('ShaderNodeTexImage'); t.image = im
    if key == 'Normal': nm = nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(t.outputs[0], nm.inputs['Color']); nt.links.new(nm.outputs[0], bs.inputs[key])
    else:
        nt.links.new(t.outputs[0], bs.inputs[key])
        if KIND == 'bear': nt.links.new(t.outputs[1], bs.inputs['Alpha'])
me.materials.append(m)

# ---- skeleton
arm = bpy.data.armatures.new('rig'); rig = bpy.data.objects.new('rig', arm); S.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode='EDIT')
for n, (p, a, b) in J.items():
    e = arm.edit_bones.new(n); e.head = V(a) * SIZE; e.tail = V(b) * SIZE
    if (e.tail - e.head).length < .01: e.tail = e.head + V((0, -.05, 0))
    if p: e.parent = arm.edit_bones[p]
bpy.ops.object.mode_set(mode='OBJECT')
me.transform(Matrix.Scale(SIZE, 4))
mesh.parent = rig; mesh.modifiers.new('a', 'ARMATURE').object = rig

# ---- motions. Angles in degrees round X: + turns noses down and legs backwards. 'hip' also takes y/z shifts in metres, roll and yaw.
def s(t, p=0): return math.sin(math.tau * (t + p))
def up(t, p=0): return max(0, s(t, p))
def bump(t, a, b, c):          # 0 before a, 1 at b, 0 after c, smooth
    x = (t - a) / (b - a) if t < b else (c - t) / (c - b)
    x = max(0, min(1, x)); return x * x * (3 - 2 * x)
def ramp(t, a, b): x = max(0, min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x)
H = J['hip'][1][2] * SIZE; HALF = {'wolf': .15, 'lion': .22, 'bear': .42}[KIND]; JAW = {'wolf': 0, 'lion': 0, 'bear': -30}[KIND]
def gait(t, ph, amp, bend, lean=0):
    d = {}
    for l, p in ph.items():
        d[l + '_up'] = amp * s(t, p) + lean; lift = up(t, p + .28)
        d[l + '_low'] = lift * bend if l[0] == 'f' else lift * bend * .7; d[l + '_foot'] = lift * bend * .8 if l[0] == 'f' else -lift * bend * .5
    return d
def idle(t): return {'chest': 1.2 * s(t), 'neck': 5 + 3 * s(t, .2), 'head': 3 * s(t, .4), 'tail1': 18, 'tail2': 6 * s(t), 'tail_yaw': 14 * s(t, .1), 'z': .006 * s(t), 'jaw': 4 + 3 * s(t * 3)}
def walk(t): return {**gait(t, {'fl': 0, 'hr': .1, 'fr': .5, 'hl': .6}, 22, 48), 'neck': 6 + 3 * s(t * 2), 'z': .012 * s(t * 2), 'yaw': 3 * s(t), 'tail1': 14, 'tail_yaw': 10 * s(t)}
def run(t): return {**gait(t, {'fl': 0, 'fr': .1, 'hl': .52, 'hr': .6}, 42, 78), 'hip': 7 * s(t, .2), 'spine': 9 * s(t, .55), 'chest': -7 * s(t, .3), 'neck': 16 + 6 * s(t), 'z': .07 * s(t, .3), 'tail1': -12 + 8 * s(t), 'jaw': 14}
def bite(t):
    a, b = bump(t, 0, .24, .42), bump(t, .24, .45, .95)
    return {'y': .13 * a - .55 * b, 'z': -.09 * a + .12 * b, 'hip': 6 * a - 10 * b, 'neck': -14 * a + 28 * b, 'head': -14 * a + 4 * b, 'jaw': 38 * bump(t, .1, .36, .52), 'fl_up': -20 * a - 48 * b, 'fr_up': -14 * a - 36 * b, 'fl_low': 24 * b, 'fr_low': 30 * b, 'hl_up': -8 * a + 38 * b, 'hr_up': -8 * a + 44 * b, 'tail1': -20 * b}
def swipe(t, k='fr', o='fl'):
    r = bump(t, 0, .38, 1); hit = ramp(t, .38, .56) * (1 - ramp(t, .7, 1)); w = bump(t, .05, .36, .56)
    return {'y': -.18 * r, 'hip': -40 * r, 'hl_up': 34 * r, 'hr_up': 34 * r, 'hl_low': 6 * r, 'hr_low': 6 * r, 'spine': -6 * r, 'neck': 26 * r, 'jaw': 34 * r, k + '_up': -74 * w + 8 * hit, k + '_low': 52 * w, k + '_foot': -30 * w, o + '_up': -16 * r, o + '_low': 46 * r, 'yaw': 16 * w - 20 * hit}
def roar(t): r = bump(t, 0, .4, 1); return {'neck': -24 * r, 'head': -20 * r + 3 * r * s(t * 6), 'jaw': 42 * r, 'chest': -7 * r, 'fl_up': -8 * r, 'fr_up': -8 * r, 'yaw': 2 * r * s(t * 5)}
def hit(t): r = bump(t, 0, .25, 1); return {'y': .16 * r, 'z': -.07 * r, 'hip': -4 * r, 'neck': 26 * r, 'yaw': 16 * r, 'fl_up': -24 * r, 'fr_up': -12 * r, 'fl_low': 26 * r, 'hl_up': -14 * r, 'hr_up': -20 * r}
def die(t):
    f, g = ramp(t, .1, .55), bump(t, .5, .62, .8)
    return {'roll': 88 * f, 'z': -(H - HALF) * ramp(t, .15, .58) + .05 * g, 'neck': 20 * f + 10 * g, 'head': 10 * f, 'jaw': 20 * f, 'fl_up': -26 * f, 'fr_up': -8 * f, 'fl_low': 40 * f, 'fr_low': 22 * f, 'hl_up': 18 * f, 'hr_up': -6 * f, 'hl_low': 10 * f, 'tail1': 10 * f}
CLIPS = {'idle': (idle, 48), 'walk': (walk, 26), 'run': (run, 14), 'bite': (bite, 20), 'swipe': (swipe, 24), 'roar': (roar, 34), 'hit': (hit, 14), 'die': (die, 30)}
rig.animation_data_create()
for name, (fn, n) in CLIPS.items():
    act = bpy.data.actions.new(name); act.use_fake_user = True; rig.animation_data.action = act
    for f in range(0, n + 1, 2):
        d = fn(f / n); d['jaw'] = d.get('jaw', 0) * (.62 if KIND == 'lion' else 1) + JAW
        if KIND == 'wolf' and name in ('idle', 'walk'): d['neck'] = d.get('neck', 0) + 9; d['head'] = d.get('head', 0) - 7
        if KIND == 'lion': d['neck'] = d.get('neck', 0) - 13; d['head'] = d.get('head', 0) + 4
        for k in ('tail1', 'tail2', 'tail_yaw'): d[k] = d.get(k, 0) * TAIL
        for b in rig.pose.bones:
            R = b.bone.matrix_local.to_3x3(); q = Q((1, 0, 0), math.radians(d.get(b.name, 0)))
            if b.name == 'hip': q = Q((0, 1, 0), math.radians(d.get('roll', 0))) @ Q((0, 0, 1), math.radians(d.get('yaw', 0))) @ q
            if b.name in ('tail1', 'tail2'): q = Q((0, 0, 1), math.radians(d.get('tail_yaw', 0))) @ q
            b.rotation_mode = 'QUATERNION'; b.rotation_quaternion = (R.inverted() @ q.to_matrix() @ R).to_quaternion(); b.keyframe_insert('rotation_quaternion', frame=f)
            if b.name == 'hip': b.location = R.inverted() @ V((0, d.get('y', 0), d.get('z', 0))); b.keyframe_insert('location', frame=f)
S.render.fps = 24
if len(sys.argv) > 4:         # check pictures
    exec(open(sys.argv[4]).read())
bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS', export_force_sampling=False, export_yup=True, export_image_format='WEBP', export_image_quality=84)
print('OUT', KIND, len(me.vertices), 'verts', os.path.getsize(OUT) // 1024, 'KB')
