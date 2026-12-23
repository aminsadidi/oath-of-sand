"""Wolf, bear and lion for the arena, all on one small skeleton with motions written here -> one light GLB each.
python tools/factory/beasts.py <sources dir> <wolf|bear|lion> <out.glb>     (sources: tools/factory/fetch.sh, both CC0)
The animals look along -Y in Blender, which is +Z in Godot like the fighters."""
import bpy, sys, os, math, random
from mathutils import Vector as V, Matrix, Quaternion as Q, noise
SRC, KIND, OUT = os.path.abspath(sys.argv[1]), sys.argv[2], os.path.abspath(sys.argv[3])
FILE = {'wolf': 'wolf/dog2.blend', 'lion': 'wolf/dog2.blend', 'bear': 'bear/Bear.blend'}[KIND]
SIZE = {'wolf': .46, 'lion': .66, 'bear': .66}[KIND]
bpy.ops.wm.open_mainfile(filepath=f'{SRC}/{FILE}', use_scripts=False)
S = bpy.context.scene
mesh = next(o for o in S.objects if o.type == 'MESH')
old = {g.index: g.name for g in mesh.vertex_groups}
me = mesh.data
W = [[(old[g.group], g.weight) for g in v.groups if g.group in old] for v in me.vertices]
me.transform(mesh.matrix_world)
if KIND == 'bear': me.transform(Matrix.Translation((0, 0, .229)) @ Matrix.Rotation(math.pi, 4, 'Z'))
mat = me.materials[0]
me.materials.clear()
new = bpy.data.objects.new('beast', me)
for o in list(S.objects): bpy.data.objects.remove(o)
for a in list(bpy.data.actions): bpy.data.actions.remove(a)
S.collection.objects.link(new); mesh = new

# ---- joints: name: (parent, head, tail)
if KIND == 'bear':
    J = {'hip': (0, (0, 1.07, 1.75), (0, .2, 1.8)), 'spine': ('hip', (0, .2, 1.8), (0, -.5, 1.8)), 'chest': ('spine', (0, -.5, 1.8), (0, -1.3, 1.7)), 'neck': ('chest', (0, -1.3, 1.7), (0, -1.75, 1.5)), 'head': ('neck', (0, -1.75, 1.5), (0, -2.4, 1.1))}
    legs = [('f', .6, 'chest', [(-.8, 1.65), (-.72, .97), (-.74, .53), (-1.2, .2)]), ('h', .6, 'hip', [(1.07, 1.45), (.95, .97), (1.13, .5), (.57, .2)])]
else:
    J = {'hip': (0, (0, 1.12, 1.75), (0, .4, 1.92)), 'spine': ('hip', (0, .4, 1.92), (0, -.22, 1.89)), 'chest': ('spine', (0, -.22, 1.89), (0, -.8, 1.91)), 'neck': ('chest', (0, -.8, 1.91), (0, -1.11, 2.45)), 'head': ('neck', (0, -1.11, 2.45), (0, -1.45, 2.26)), 'jaw': ('head', (0, -1.3, 2.36), (0, -1.8, 2.2)),
         'tail1': ('hip', (0, 1.42, 2), (0, 2.67, 1.89)), 'tail2': ('tail1', (0, 2.67, 1.89), (0, 3.8, 1.51))}
    legs = [('f', .27, 'chest', [(-.69, 1.56), (-.49, .94), (-.53, .27), (-.95, .05)]), ('h', .29, 'hip', [(1.12, 1.81), (1.19, 1.09), (1.65, .55), (1.1, .08)])]
for f, x, p, pts in legs:
    for side, sx in (('l', x), ('r', -x)):
        for i, part in enumerate(('up', 'low', 'foot')):
            J[f'{f}{side}_{part}'] = (p if i == 0 else f'{f}{side}_{("up", "low")[i-1]}', (sx,) + pts[i], (sx,) + pts[i+1])

def seg(p, a, b):
    a, b = V(a), V(b); d = b - a
    return (p - a - d * max(0, min(1, (p - a).dot(d) / d.length_squared))).length

# ---- who moves which vertex
MAP = {'b_Root': 'hip', 'b_Hip': 'hip', 'b_Spine01': 'hip', 'b_Spine02': 'spine', 'b_Spine03': 'chest', 'b_Neck': 'neck', 'b_Head': 'head', 'b_LeftEye': 'head', 'b_RightEye': 'head', 'b_Jaw': 'jaw', 'b_Tail01': 'tail1', 'b_Tail02': 'tail1', 'b_Tail03': 'tail2', 'b_Tail04': 'tail2'}
for s, k in (('Left', 'l'), ('Right', 'r')):
    MAP.update({f'b_{s}Shoulder': 'chest', f'b_{s}UpperArm': f'f{k}_up', f'b_{s}ForeArm': f'f{k}_low', f'b_{s}Leg01': f'h{k}_up', f'b_{s}Leg02': f'h{k}_low'})
    for i in '123': MAP[f'b_{s}Hand0{i}'] = f'f{k}_foot'; MAP[f'b_{s}Foot0{i}'] = f'h{k}_foot'
weights = []
if KIND == 'bear':
    par = list(range(len(me.vertices)))
    def root(i):
        while par[i] != i: par[i] = par[par[i]]; i = par[i]
        return i
    for e in me.edges: par[root(e.vertices[0])] = root(e.vertices[1])
    low = {}
    for v in me.vertices: r = root(v.index); low[r] = min(low.get(r, 9), v.co.z)
    for v in me.vertices:
        leg = low[root(v.index)] < .3
        if leg:
            pre = ('f' if v.co.y < 0 else 'h') + ('l' if v.co.x > 0 else 'r')
            c = [b for b in J if b.startswith(pre)]
        else: c = ['hip', 'spine', 'chest', 'neck', 'head']
        d = {b: 1 / (seg(v.co, J[b][1], J[b][2]) + .05) ** 5 for b in c}
        t = sum(d.values()); weights.append({b: w / t for b, w in d.items() if w / t > .02})
else:
    for w in W:
        d = {}
        for n, x in w: d[MAP[n]] = d.get(MAP[n], 0) + x
        t = sum(d.values()) or 1; weights.append({b: x / t for b, x in d.items()} or {'hip': 1})

# ---- the lion is the wolf's body with a cat's shape, plus a mane
rnd = random.Random(5)
extra_v, extra_f, extra_c, extra_w = [], [], [], []
def tuft(at, d, length, width, c0, c1, w):
    d = d.normalized(); s = d.cross(V((.31, .2, .9))).normalized(); u = s.cross(d); n = len(extra_v)
    ring = [at + s * width, at + u * width * .6, at - s * width, at - u * width * .6]
    mid = [at + d * length * .55 + (p - at) * .9 for p in ring]
    extra_v.extend(ring + mid + [at + d * length]); extra_c.extend([c0] * 4 + [tuple((a + b) / 2 for a, b in zip(c0, c1))] * 4 + [c1]); extra_w.extend([w] * 9)
    for i in range(4): j = (i + 1) % 4; extra_f.extend([(n+i, n+j, n+4+j, n+4+i), (n+4+i, n+4+j, n+8)])
if KIND == 'lion':
    for v, w in zip(me.vertices, weights):
        c = v.co; tail = w.get('tail1', 0) + w.get('tail2', 0)
        if tail > .02:
            z = 2.0 - max(0, c.y - 1.42) * .28; k = 1 - .68 * min(1, tail)
            c.x *= k; c.z = z + (c.z - z) * k - max(0, c.y - 2.6) * .25
            c.y = 1.42 + (c.y - 1.42) * .86
        hd = w.get('head', 0) + w.get('jaw', 0)
        if hd > .3:
            if c.z > 2.60: c.z = 2.60 + (c.z - 2.60) * .10; c.x *= .8
            if c.y < -1.4: c.x *= 1.55; c.y = -1.4 + (c.y + 1.4) * .82; c.z = 2.38 + (c.z - 2.38) * 1.2
            c.x *= 1.12
        else: c.x *= 1.2
        for pre in ('fl', 'fr', 'hl', 'hr'):
            k = sum(x for b, x in w.items() if b.startswith(pre))
            if k > .3: ax = J[pre + '_up'][1][0] * 1.2; c.x = ax + (c.x - ax) * (1 + .35 * k)
    # loose hair of the wolf goes: every separate shell of the head except the skull itself, eyes and teeth
    par = list(range(len(me.vertices)))
    def root(i):
        while par[i] != i: par[i] = par[par[i]]; i = par[i]
        return i
    for e in me.edges: par[root(e.vertices[0])] = root(e.vertices[1])
    comp = {}
    for v in me.vertices: comp.setdefault(root(v.index), []).append(v.index)
    main = max(comp.values(), key=len)
    for k, l in comp.items():
        q = [me.vertices[i].co for i in l]; lo = [min(a[i] for a in q) for i in range(3)]; hi = [max(a[i] for a in q) for i in range(3)]
        print('PART', len(l), [round(x, 2) for x in lo + hi])
    drop = {i for l in comp.values() if l is not main and max(me.vertices[i].co.y for i in l) > -1.42 for i in l}
    for sx in (1, -1):         # round ears
        at = V((.25 * sx, -1.30, 2.62))
        for k in range(7):
            a = math.pi * (k / 6); tuft(at + V((math.cos(a) * .05, .02, 0)), V((math.cos(a) * .7, .1, .35 + math.sin(a))), .17, .06, (.42, .25, .11), (.30, .17, .08), {'head': 1})
    for ring in range(9):
        t = ring / 8; o = V((0, -1.24 + t * .62, 2.5 - t * .62)); r = .30 + .22 * math.sin(t * 2.4 + .4); n = 17
        for i in range(n):
            a = math.tau * (i + rnd.random() * .6) / n; out = V((math.cos(a), .3 * math.sin(a), math.sin(a)))
            at = o + V((out.x * r * .85, out.z * r * .55, out.z * r * 1.15)); down = max(0, -out.z)
            d = out * .75 + V((0, .85, -.35 - .5 * down)); g = rnd.random()
            c0 = (.10 + .05 * g, .05 + .02 * g, .02); c1 = (.34 + .1 * g, .19 + .06 * g, .07)
            tuft(at, d, .34 + .16 * down + rnd.random() * .12, .10, c0, c1, {'head': 1 - t, 'neck': t} if t < .5 else {'neck': 1.5 - t, 'chest': t - .5})
    for i in range(14):
        a = math.tau * i / 14; e = V((0, 3.38, 1.02)); tuft(e + V((math.cos(a), 0, math.sin(a))) * .05, V((math.cos(a) * .4, 1, math.sin(a) * .4 - .4)), .34, .06, (.09, .05, .025), (.13, .07, .03), {'tail2': 1})

# ---- colour in the vertices (the wolf keeps its painted texture)
def tone(c, w):
    n = noise.noise(c * 5) * .5 + noise.noise(c * 17) * .3
    if KIND == 'bear':
        k = V((.17, .10, .058)) * (1 + .5 * n); h = w.get('head', 0)
        if c.y < -2.08: k = k.lerp(V((.30, .19, .11)), min(1, (-2.08 - c.y) * 5))
        if c.y < -2.40: k = V((.015, .012, .012))
        if c.z < .55: k *= .6
        if c.y < -1.86 and c.y > -2.06 and abs(c.x) > .1 and 1.62 < c.z < 1.72 and h > .3: k = V((.01, .01, .01))
        return k
    k = V((.40, .27, .145)) * (1 + .28 * n)
    if c.z < 1.35 and abs(c.x) < .2: k = k.lerp(V((.62, .46, .28)), .6)
    h = w.get('head', 0) + w.get('jaw', 0)
    if h > .5 and c.y < -1.62: k = k.lerp(V((.62, .48, .33)), .7)
    if h > .5 and c.y < -1.80 and c.z > 2.33: k = V((.05, .03, .03))
    if c.z < .12: k *= .7
    return k
nv = len(me.vertices)
if KIND != 'wolf':
    cols = [tone(v.co, w) for v, w in zip(me.vertices, weights)] + [V(c) for c in extra_c]
    vs = [v.co.copy() for v in me.vertices] + extra_v; fs = [tuple(p.vertices) for p in me.polygons if not (KIND == 'lion' and drop & set(p.vertices))] + [tuple(i + nv for i in f) for f in extra_f]
    m2 = bpy.data.meshes.new('beast'); m2.from_pydata(vs, [], fs); m2.validate(); me = m2; mesh.data = me; weights += extra_w
    ca = me.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT')
    for i, c in enumerate(cols): ca.data[i].color = (*[max(0, x) for x in c], 1)
    if KIND == 'bear':
        sub = mesh.modifiers.new('s', 'SUBSURF'); sub.levels = 1
        bpy.context.view_layer.objects.active = mesh
        for i, w in enumerate(weights):
            for b, x in w.items(): (mesh.vertex_groups.get(b) or mesh.vertex_groups.new(name=b)).add([i], x, 'REPLACE')
        bpy.ops.object.modifier_apply(modifier='s'); me = mesh.data
        for v in me.vertices: v.co += v.normal * (noise.noise(v.co * 9) * .022)
        ca = me.color_attributes[0]; g = {x.index: x.name for x in mesh.vertex_groups}
        for i, v in enumerate(me.vertices): ca.data[i].color = (*[max(0, x) for x in tone(v.co, {g[q.group]: q.weight for q in v.groups})], 1)
if KIND != 'bear':
    mesh.vertex_groups.clear()
    for i, w in enumerate(weights):
        for b, x in w.items(): (mesh.vertex_groups.get(b) or mesh.vertex_groups.new(name=b)).add([i], x, 'REPLACE')
for p in me.polygons: p.use_smooth = True
m = bpy.data.materials.new('fur'); m.use_nodes = True; bs = m.node_tree.nodes['Principled BSDF']; bs.inputs['Roughness'].default_value = .9
if KIND == 'wolf':
    for f, inp in (('dog2Color.png', 'Base Color'), ('dog2Normal.png', 'Normal')):
        im = bpy.data.images.load(f'{SRC}/wolf/{f}'); im.scale(512, 512); im.pack()
        t = m.node_tree.nodes.new('ShaderNodeTexImage'); t.image = im
        if inp == 'Normal': im.colorspace_settings.name = 'Non-Color'; nm = m.node_tree.nodes.new('ShaderNodeNormalMap'); m.node_tree.links.new(t.outputs[0], nm.inputs['Color']); m.node_tree.links.new(nm.outputs[0], bs.inputs[inp])
        else: m.node_tree.links.new(t.outputs[0], bs.inputs[inp])
else:
    a = m.node_tree.nodes.new('ShaderNodeVertexColor'); a.layer_name = 'Color'; m.node_tree.links.new(a.outputs[0], bs.inputs['Base Color'])
me.materials.append(m)

# ---- skeleton
arm = bpy.data.armatures.new('rig'); rig = bpy.data.objects.new('rig', arm); S.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig; bpy.ops.object.mode_set(mode='EDIT')
for n, (p, a, b) in J.items():
    e = arm.edit_bones.new(n); e.head = V(a) * SIZE; e.tail = V(b) * SIZE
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
H = J['hip'][1][2] * SIZE; HALF = {'wolf': .17, 'lion': .26, 'bear': .42}[KIND]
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
        d = fn(f / n)
        for b in rig.pose.bones:
            R = b.bone.matrix_local.to_3x3(); q = Q((1, 0, 0), math.radians(d.get(b.name, 0)))
            if b.name == 'hip': q = Q((0, 1, 0), math.radians(d.get('roll', 0))) @ Q((0, 0, 1), math.radians(d.get('yaw', 0))) @ q
            if b.name in ('tail1', 'tail2'): q = Q((0, 0, 1), math.radians(d.get('tail_yaw', 0))) @ q
            b.rotation_mode = 'QUATERNION'; b.rotation_quaternion = (R.inverted() @ q.to_matrix() @ R).to_quaternion(); b.keyframe_insert('rotation_quaternion', frame=f)
            if b.name == 'hip': b.location = R.inverted() @ V((0, d.get('y', 0), d.get('z', 0))); b.keyframe_insert('location', frame=f)
S.render.fps = 24
if len(sys.argv) > 4:         # check pictures
    exec(open(sys.argv[4]).read())
bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS', export_force_sampling=False, export_yup=True, export_image_format='WEBP', export_image_quality=82, export_vertex_color='MATERIAL')
print('OUT', KIND, len(me.vertices), 'verts', os.path.getsize(OUT) // 1024, 'KB')
