"""Interface icons, item pictures and animal portraits: small 3D scenes, studio light, path traced -> tiny WebP files.
python tools/factory/icons.py <out dir> <icons|beasts> [name,name...]     (needs assets/arena/*.glb)"""
import bpy, sys, os, math, io, random
from mathutils import Vector as V, Matrix, Euler
ROOT = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../..')
OUT, WHAT = os.path.abspath(sys.argv[1]), sys.argv[2]
ONLY = set(sys.argv[3].split(',')) if len(sys.argv) > 3 else None
S = None
def fresh(size):
    global S
    bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene
    r = S.render; r.engine = 'CYCLES'; r.resolution_x = r.resolution_y = size; r.film_transparent = True; r.image_settings.file_format = 'PNG'; r.image_settings.color_mode = 'RGBA'
    c = S.cycles; c.samples = 40; c.use_denoising = True; c.max_bounces = 5; c.device = 'CPU'
    S.view_settings.view_transform = 'Standard'; S.view_settings.look = 'None'
    w = bpy.data.worlds.new('w'); S.world = w; w.use_nodes = True; n = w.node_tree
    bg = n.nodes['Background']; g = n.nodes.new('ShaderNodeTexGradient'); m = n.nodes.new('ShaderNodeMapping'); t = n.nodes.new('ShaderNodeTexCoord'); cr = n.nodes.new('ShaderNodeValToRGB')
    m.inputs['Rotation'].default_value = (0, math.radians(90), 0); m.inputs['Location'].default_value = (.5, 0, 0); m.inputs['Scale'].default_value = (.5, .5, .5)
    n.links.new(t.outputs['Generated'], m.inputs[0]); n.links.new(m.outputs[0], g.inputs[0]); n.links.new(g.outputs[0], cr.inputs[0]); n.links.new(cr.outputs[0], bg.inputs[0])
    e = cr.color_ramp.elements; e[0].color = (.10, .05, .03, 1); e[1].color = (1, .86, .66, 1); x = cr.color_ramp.elements.new(.55); x.color = (.30, .20, .14, 1); bg.inputs[1].default_value = .8
    for loc, p, sz, col in (((-3, -4, 5), 420, 2.5, (1, .88, .70)), ((4, 2, 3), 260, 1.5, (1, .62, .32)), ((3, -5, -1), 60, 3, (.55, .65, 1))):
        l = bpy.data.objects.new('l', bpy.data.lights.new('l', 'AREA')); l.data.energy = p; l.data.size = sz; l.data.color = col; l.location = loc; l.rotation_euler = (-V(loc)).to_track_quat('-Z', 'Y').to_euler(); S.collection.objects.link(l)
M = {}
def mat(name, col, metal=0., rough=.5, bump=.0, scale=30, emit=0, coat=0):
    m = bpy.data.materials.new(name); m.use_nodes = True; n = m.node_tree; b = n.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*col, 1); b.inputs['Metallic'].default_value = metal; b.inputs['Roughness'].default_value = rough; b.inputs['Coat Weight'].default_value = coat
    if emit: b.inputs['Emission Color'].default_value = (*col, 1); b.inputs['Emission Strength'].default_value = emit
    if bump:
        t = n.nodes.new('ShaderNodeTexNoise'); t.inputs['Scale'].default_value = scale; t.inputs['Detail'].default_value = 6; k = n.nodes.new('ShaderNodeBump'); k.inputs['Strength'].default_value = bump; k.inputs['Distance'].default_value = .05
        c = n.nodes.new('ShaderNodeTexCoord'); n.links.new(c.outputs['Object'], t.inputs[0]); n.links.new(t.outputs[0], k.inputs['Height']); n.links.new(k.outputs[0], b.inputs['Normal'])
        x = n.nodes.new('ShaderNodeMix'); x.data_type = 'RGBA'; x.inputs[6].default_value = (*[c * .55 for c in col], 1); x.inputs[7].default_value = (*[min(1, c * 1.15) for c in col], 1); n.links.new(t.outputs[0], x.inputs[0]); n.links.new(x.outputs[2], b.inputs['Base Color'])
    return m
def gold(): return mat('gold', (1, .60, .16), 1, .24, .12, 9)
def bronze(): return mat('bronze', (.72, .38, .16), 1, .34, .25, 12)
def steel(): return mat('steel', (.72, .74, .78), 1, .26, .12, 14)
def iron(): return mat('iron', (.20, .19, .19), 1, .48, .4, 16)
def wood(c=(.34, .17, .07)): return mat('wood', c, 0, .55, .5, 14)
def red(): return mat('red', (.52, .025, .02), 0, .42, .15, 20, coat=.5)
def cloth(c=(.55, .03, .025)): return mat('cloth', c, 0, .85, .25, 60)
def stone(c=(.72, .62, .48)): return mat('stone', c, 0, .8, .45, 9)
def dark(): return mat('dark', (.02, .012, .01), 0, .6)
def finish(o, m, bev=0, smooth=True):
    if m: o.data.materials.clear(); o.data.materials.append(m)
    if bev: b = o.modifiers.new('b', 'BEVEL'); b.width = bev; b.segments = 3; b.limit_method = 'ANGLE'
    if smooth and o.type == 'MESH':
        for p in o.data.polygons: p.use_smooth = True
        o.modifiers.new('n', 'WEIGHTED_NORMAL') if bev else None
    return o
def mesh(vs, fs, m, bev=0, smooth=False):
    d = bpy.data.meshes.new('m'); d.from_pydata(vs, [], fs); d.validate(); o = bpy.data.objects.new('m', d); S.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.normals_make_consistent(); bpy.ops.object.mode_set(mode='OBJECT')
    return finish(o, m, bev, smooth)
def box(size, at, m, bev=.03, rot=(0, 0, 0)):
    x, y, z = [a / 2 for a in size]; o = mesh([(sx * x, sy * y, sz * z) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)], m, bev, True); o.location = at; o.rotation_euler = rot; return o
def cyl(r, h, at, m, rot=(0, 0, 0), bev=.02, r2=None, n=48):
    bpy.ops.mesh.primitive_cone_add(radius1=r, radius2=r if r2 is None else r2, depth=h, vertices=n, location=at, rotation=rot); return finish(bpy.context.object, m, bev)
def ball(r, at, m, sc=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=at, segments=48, ring_count=24); o = bpy.context.object; o.scale = sc; return finish(o, m)
def ring(R, r, at, m, rot=(0, 0, 0), sc=(1, 1, 1)):
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, location=at, rotation=rot, major_segments=64, minor_segments=16); o = bpy.context.object; o.scale = sc; return finish(o, m)
def lathe(prof, m, n=64, at=(0, 0, 0)):
    vs = [(r * math.cos(math.tau * i / n), r * math.sin(math.tau * i / n), z) for r, z in prof for i in range(n)]
    fs = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(len(prof) - 1) for i in range(n)]
    o = mesh(vs, fs, m, 0, True); o.location = at; return o
def plate(pts, depth, m, bev=.04, at=(0, 0, 0), rot=(0, 0, 0)):       # flat shape in XZ, facing -Y
    n = len(pts); vs = [(x, -depth / 2, z) for x, z in pts] + [(x, depth / 2, z) for x, z in pts]
    o = mesh(vs, [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)], m, bev, False); o.location = at; o.rotation_euler = rot; return o
def tube(pts, r, m, taper=None):
    c = bpy.data.curves.new('c', 'CURVE'); c.dimensions = '3D'; s = c.splines.new('NURBS'); s.points.add(len(pts) - 1); s.use_endpoint_u = True; s.order_u = 4
    for i, p in enumerate(pts): s.points[i].co = (*p, 1); s.points[i].radius = taper(i / (len(pts) - 1)) if taper else 1
    c.bevel_depth = r; c.bevel_resolution = 8; c.resolution_u = 24; c.use_fill_caps = True; o = bpy.data.objects.new('t', c); S.collection.objects.link(o); c.materials.append(m); return o
def spin(objs, rot=(0, 0, 0), at=(0, 0, 0), sc=1):
    p = bpy.data.objects.new('e', None); S.collection.objects.link(p)
    for o in objs: o.parent = p
    p.rotation_euler = [math.radians(a) for a in rot]; p.location = at; p.scale = (sc,) * 3; return p

# ---------------------------------------------------------------- shapes
def coin_at(at, rot, k=1):
    g = gold(); a = [cyl(1, .2, (0, 0, 0), g, bev=.05, n=64), ring(.86, .055, (0, 0, .1), g), plate([(.62 * (1 if i % 2 == 0 else .42) * math.sin(math.pi * i / 5), .62 * (1 if i % 2 == 0 else .42) * math.cos(math.pi * i / 5)) for i in range(10)], .12, g, .025, (0, 0, .1), (math.pi / 2 * -1, 0, 0))]
    for i in range(28): a.append(ball(.035, (.74 * math.cos(math.tau * i / 28), .74 * math.sin(math.tau * i / 28), .1), g))
    return spin(a, rot, at, k)
def coin(): coin_at((-.1, 0, .1), (62, 18, 0), .92)
def coins():
    for i, (x, y, z, a, b) in enumerate([(-.5, .1, -.75, 4, 3), (-.48, .08, -.55, -3, 6), (-.52, .1, -.35, 5, -4), (.62, -.1, -.75, 3, -4), (.6, -.12, -.55, -4, 3), (.05, -.7, -.7, 8, 5)]): coin_at((x, y, z), (a, b, i * 40), .62)
    coin_at((.15, -.35, .25), (66, 22, 10), .66)
def gem_shape(c=(.02, .30, .85)):
    n = 8; t = [(.62 * math.cos(math.tau * (i + .5) / n), .62 * math.sin(math.tau * (i + .5) / n), .42) for i in range(n)]; g = [(1.0 * math.cos(math.tau * i / n), 1.0 * math.sin(math.tau * i / n), .10) for i in range(n)]
    k = [(.55 * math.cos(math.tau * (i + .5) / n), .55 * math.sin(math.tau * (i + .5) / n), -.42) for i in range(n)]; vs = t + g + k + [(0, 0, -1.0)]
    f = [tuple(range(n))]
    for i in range(n): j = (i + 1) % n; f += [(i, j, n + j), (i, n + i, n + j) if 0 else (i, n + j, n + i), (n + i, n + j, 2 * n + i), (n + j, 2 * n + j, 2 * n + i), (2 * n + i, 2 * n + j, 3 * n)]
    m = mat('gem', c, 0, .03, coat=1); b = m.node_tree.nodes['Principled BSDF']; L = m.node_tree.links
    b.inputs['Emission Strength'].default_value = 1; fr = m.node_tree.nodes.new('ShaderNodeNewGeometry'); sp = m.node_tree.nodes.new('ShaderNodeSeparateXYZ'); cr = m.node_tree.nodes.new('ShaderNodeValToRGB')
    ad = m.node_tree.nodes.new('ShaderNodeVectorMath'); ad.operation = 'DOT_PRODUCT'; ad.inputs[1].default_value = (-.55, -.45, .70); L.new(fr.outputs['Normal'], ad.inputs[0]); L.new(ad.outputs['Value'], cr.inputs[0])
    e = cr.color_ramp.elements; e[0].color = (c[0] * .1, c[1] * .15, c[2] * .28, 1); e[1].color = (min(1, c[0] + .45), min(1, c[1] + .55), 1, 1); x = e.new(.45); x.color = (c[0], c[1] * .8, c[2] * .75, 1); L.new(cr.outputs[0], b.inputs['Emission Color'])
    return mesh(vs, f, m)
def gem(): spin([gem_shape()], (24, -10, 32), (0, 0, .1), 1.05)
def bolt(): plate([(.28, 1.1), (-.62, -.12), (-.08, -.12), (-.34, -1.1), (.66, .26), (.10, .26), (.52, 1.1)], .34, gold(), .06, rot=(0, 0, .35))
def heart():
    p = [(.92 * 16 * math.sin(t) ** 3 / 16, (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)) / 16 + .1) for t in [math.tau * i / 60 for i in range(60)]]
    plate(p, .36, gold(), .06, rot=(0, 0, .3)); r = red(); q = [(-.40, .36), (.40, .36)]; n = 26; vs, fs = [], []       # puffed front: rings of the outline, each higher
    for k in range(n + 1):
        t = k / n; vs += [(x * .84 * (1 - t), -.18 - .34 * math.sqrt(max(0, 1 - (1 - t) ** 2.4)), z * .84 * (1 - t) + .02 + .10 * t) for x, z in p]
    m = len(p); fs = [(k * m + i, k * m + (i + 1) % m, (k + 1) * m + (i + 1) % m, (k + 1) * m + i) for k in range(n) for i in range(m)]; o = mesh(vs, fs, r, 0, True); o.rotation_euler = (0, 0, .3)
def star(): plate([(1.1 * (1 if i % 2 == 0 else .46) * math.sin(math.pi * i / 5), 1.1 * (1 if i % 2 == 0 else .46) * math.cos(math.pi * i / 5)) for i in range(10)], .4, gold(), .10, rot=(0, 0, .3))
def skull():
    b = mat('bone', (.80, .68, .48), 0, .55, .3, 14); d = dark()
    a = [ball(.82, (0, 0, .28), b, (1, 1.1, .95)), ball(.55, (0, -.32, -.28), b, (1.02, .8, .7)), box((.72, .5, .34), (0, -.42, -.72), b, .12), ball(.27, (-.33, -.72, .10), d, (1, .7, .95)), ball(.27, (.33, -.72, .10), d, (1, .7, .95)), plate([(0, .16), (-.12, -.12), (.12, -.12)], .2, d, .02, (0, -.76, -.28))]
    for i in range(5): a.append(box((.02, .1, .3), (-.24 + i * .12, -.65, -.70), d, 0))
    spin(a, (0, 0, 24), (0, 0, .1), 1.05)
def trophy():
    g = gold(); lathe([(0, -1.05), (.52, -1.05), (.52, -.88), (.36, -.82), (.16, -.62), (.12, -.38), (.2, -.28), (.5, -.12), (.70, .25), (.74, .72), (.80, .78), (.76, .82), (.66, .78), (.60, .3), (0, .0)], g)
    for s in (-1, 1): tube([(s * .66, 0, .62), (s * 1.12, 0, .70), (s * 1.16, 0, .22), (s * .80, 0, -.06), (s * .5, 0, -.1)], .065, g)
    cyl(.56, .2, (0, 0, -1.12), red(), bev=.04); plate([(.26 * (1 if i % 2 == 0 else .45) * math.sin(math.pi * i / 5), .26 * (1 if i % 2 == 0 else .45) * math.cos(math.pi * i / 5)) for i in range(10)], .14, g, .02, (0, -.70, .34))
def clock():
    g = bronze(); gl = mat('glass', (.75, .85, .9), 0, .05); gl.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value = .28; sand = mat('sand', (.95, .62, .22), 0, .9, .3, 60)
    lathe([(.52, -.8), (.56, -.5), (.4, -.2), (.07, 0), (.4, .2), (.56, .5), (.52, .8)], gl); lathe([(0, -.78), (.5, -.78), (.48, -.6), (0, -.22)], sand); lathe([(0, .02), (.05, .03), (.34, .2), (.42, .36), (0, .30)], sand)
    for z in (-.88, .88): cyl(.72, .15, (0, 0, z), g, bev=.04)
    for i in range(4): a = math.tau * i / 4 + .5; cyl(.055, 1.7, (.62 * math.cos(a), .62 * math.sin(a), 0), g)
def eye():
    ball(.72, (0, 0, 0), mat('w', (.92, .86, .78), 0, .15, coat=1)); ball(.40, (0, -.42, 0), mat('i', (.05, .32, .42), 0, .1, coat=1), (1, .82, 1)); ball(.2, (0, -.62, 0), dark(), (1, .7, 1))
    g = bronze(); p = [(1.18 * math.cos(math.pi * i / 16), .0) for i in range(17)]
    for s in (1, -1): tube([(1.16 * math.cos(math.pi * i / 8), -.42 * math.sin(math.pi * i / 8) - .1, s * .62 * math.sin(math.pi * i / 8)) for i in range(9)], .12, g)
def lock():
    box((1.25, .5, 1.0), (0, 0, -.4), bronze(), .10); o = tube([(-.4, 0, -.1), (-.4, 0, .5), (-.36, 0, .95), (0, 0, 1.08), (.36, 0, .95), (.4, 0, .5), (.4, 0, -.1)], .12, steel()); cyl(.17, .12, (0, -.27, -.3), dark(), (math.pi / 2, 0, 0), 0); box((.13, .12, .4), (0, -.27, -.5), dark(), 0)
def plus(): g = gold(); plate([(-.26, 1), (.26, 1), (.26, .26), (1, .26), (1, -.26), (.26, -.26), (.26, -1), (-.26, -1), (-.26, -.26), (-1, -.26), (-1, .26), (-.26, .26)], .4, g, .08, rot=(0, 0, .25))
def hammer(): spin([cyl(.09, 1.9, (0, 0, -.25), wood()), box((1.15, .5, .5), (0, 0, .72), steel(), .08), ring(.12, .05, (0, 0, .44), bronze())], (0, 28, 18))
def shout():
    g = bronze(); tube([(-1.0, 0, -.3), (-.7, 0, -.55), (-.2, 0, -.62), (.3, 0, -.4), (.55, 0, .0), (.62, 0, .5)], .1, g, lambda t: .55 + 1.7 * t); o = lathe([(.24, 0), (.3, .2), (.42, .38), (.62, .5), (.60, .52), (.38, .4), (.22, .1)], g, at=(.62, 0, .42)); ring(.14, .05, (-.98, 0, -.3), gold(), (0, 1.0, 0)); ring(.21, .05, (.36, 0, -.33), gold(), (0, .9, 0))
def flag():
    cyl(.05, 2.3, (0, .06, 0), wood()); cyl(.045, 1.5, (0, .02, .78), bronze(), (0, math.pi / 2, 0)); ball(.11, (0, .06, 1.2), gold())
    vs = []; n = 14
    for i in range(n + 1):
        for j in range(n + 1): x = -.62 + 1.24 * i / n; z = .74 - 1.35 * j / n; vs.append((x, -.02 + .07 * math.sin(i * .95) * j / n, z + (.09 * abs((i % 4) - 2) if j == n else 0)))
    o = mesh(vs, [(i * (n + 1) + j, (i + 1) * (n + 1) + j, (i + 1) * (n + 1) + j + 1, i * (n + 1) + j + 1) for i in range(n) for j in range(n)], cloth(), 0, True); o.modifiers.new('s', 'SOLIDIFY').thickness = .03
    plate([(.36 * (1 if i % 2 == 0 else .46) * math.sin(math.pi * i / 5), .36 * (1 if i % 2 == 0 else .46) * math.cos(math.pi * i / 5)) for i in range(10)], .1, gold(), .02, (0, -.1, .1))
def food():
    lathe([(0, -.62), (.42, -.62), (.46, -.5), (.82, -.15), (.98, .14), (1.0, .2), (.92, .2), (.8, .0), (0, .0)], mat('clay', (.52, .20, .09), 0, .6, .3, 18)); cyl(.88, .1, (0, 0, .06), mat('soup', (.62, .28, .05), 0, .25)); b = mat('bread', (.72, .38, .13), 0, .7, .5, 10)
    ball(.46, (.34, .18, .32), b, (1, .8, .62)); ball(.36, (-.36, .2, .28), b, (1, .8, .7)); [ball(.10, p, mat('g', (.25, .45, .08), 0, .5)) for p in ((-.25, -.4, .12), (0, -.5, .12), (.22, -.38, .12))]
def temple(k=1):
    s = stone(); a = [box((2.1 - i * .18, 1.4 - i * .18, .13), (0, 0, -.95 + i * .13), s, .02) for i in range(3)]
    for i in range(4):
        for y in (-.42, .42): a += [cyl(.115, 1.0, (-.66 + i * .44, y, -.08), s, r2=.095), box((.28, .28, .08), (-.66 + i * .44, y, .44), s, .02)]
    a += [box((1.0, .5, .95), (0, .2, -.1), dark(), 0), box((1.8, 1.2, .16), (0, 0, .56), s, .03), plate([(-1.0, .0), (1.0, .0), (0, .56)], 1.25, mat('roof', (.58, .17, .08), 0, .75, .4, 16), .03, (0, 0, .66)), plate([(-.62, .0), (.62, .0), (0, .33)], .1, gold(), .02, (0, -.64, .74))]
    spin(a, (0, 0, 26), (0, 0, .08), .98)
def arena():
    s = stone((.78, .62, .42)); d = dark(); a = [lathe([(.72, -.35), (1.12, -.62), (1.12, -.08), (1.06, -.04), (1.06, .42), (1.0, .46), (1.0, .72), (.92, .72), (.60, -.3)], s), cyl(.72, .06, (0, 0, -.42), mat('snd', (.85, .55, .25), 0, .9, .4, 30))]
    for lv, (z, R, n) in enumerate(((-.36, 1.12, 20), (.16, 1.06, 20))):
        for i in range(n): t = math.tau * i / n; a.append(box((.2, .06, .3), (R * math.sin(t), -R * math.cos(t), z), d, .03, (0, 0, t)))
    for i in range(10): t = math.tau * i / 10; a += [cyl(.015, .4, (.96 * math.sin(t), -.96 * math.cos(t), .9), d), plate([(0, 0), (.22, -.07), (0, -.16)], .02, cloth(), 0, (.96 * math.sin(t), -.96 * math.cos(t), 1.08))]
    spin(a, (24, 0, 0), (0, 0, -.05), .95)
def shop():
    w = wood((.42, .22, .09)); a = [box((1.7, .8, .55), (0, 0, -.65), w, .04)] + [cyl(.055, 1.7, (x, y, -.05), w) for x in (-.8, .8) for y in (-.36, .36)]; r, c = cloth(), cloth((.86, .74, .52))
    for i in range(6):
        x = -.92 + i * .307; a.append(box((.309, 1.15, .05), (x + .155, -.08, .82), r if i % 2 == 0 else c, .0, (.42, 0, 0))); a.append(cyl(.153, .05, (x + .155, -.61, .59), r if i % 2 == 0 else c, (math.pi / 2, 0, 0), 0))
    a += [lathe([(0, -.36), (.12, -.36), (.24, -.05), (.2, .12), (.08, .2), (.12, .28)], mat('cl', (.60, .24, .10), 0, .6, .3, 18), at=(-.45, -.1, .0)), ball(.15, (.1, -.2, -.24), gold()), ball(.15, (.38, -.12, -.24), red()), ball(.15, (.6, -.22, -.24), gold())]
    spin(a, (0, 0, 22), (0, 0, .02), 1.0)
def news():
    p = mat('paper', (.86, .68, .42), 0, .8, .25, 12); g = gold(); a = [box((1.15, .05, 1.4), (0, 0, 0), p, 0)]
    for z in (-.78, .78): a += [cyl(.17, 1.3, (0, 0, z), p, (0, math.pi / 2, 0)), cyl(.075, 1.75, (0, 0, z), wood(), (0, math.pi / 2, 0)), ball(.12, (-.9, 0, z), g), ball(.12, (.9, 0, z), g)]
    for i in range(5): a.append(box((.82 if i < 4 else .5, .02, .06), (0 if i < 4 else .16, -.035, .42 - i * .2), mat('ink', (.16, .07, .03), 0, .8), 0))
    spin(a, (0, 10, 22))
def target():
    a = [cyl(1.0 - i * .24, .16 + i * .05, (0, -i * .02, 0), (red() if i % 2 == 0 else mat('w', (.86, .76, .58), 0, .6, .2)), (math.pi / 2, 0, 0)) for i in range(4)]; a += [cyl(.035, 1.3, (.32, -.55, .32), wood(), (math.radians(60), 0, math.radians(35)))]; spin(a, (0, 0, 24))
def anvil():
    m = iron(); a = [plate([(-.5, -.9), (.5, -.9), (.42, -.66), (.2, -.45), (.2, -.1), (.55, .1), (.8, .1), (.8, .5), (-.62, .5), (-1.15, .34), (-.6, .06), (-.2, -.1), (-.2, -.45), (-.42, -.66)], .62, m, .05), box((.9, .3, .08), (.05, 0, .58), mat('hot', (1, .28, .03), 0, .5, emit=4), .02)]; spin(a, (0, 0, 28), (0, 0, .05))
def laurel():
    g = gold(); lf = [(0, 0), (.09, .13), (.10, .28), (0, .46), (-.10, .28), (-.09, .13)]
    for s in (-1, 1):
        for i in range(11):
            t = math.radians(-78 + i * 14.5); x, z = s * .82 * math.cos(t), .82 * math.sin(t)
            for q in (-.5, .55): plate(lf, .05, g, .015, (x, -.05 * i % .1, z), (0, s * (-(t - 0) + q), 0) if s == 1 else (0, (t + q), 0))
    plate([(-.2, .12), (.2, .12), (.3, -.2), (.1, -.1), (0, -.24), (-.1, -.1), (-.3, -.2)], .12, red(), .03, (0, -.05, -.86))
def mask():
    g = gold(); d = dark(); a = [ball(1.0, (0, 0, .05), g, (.84, .5, 1.05))]
    a += [ball(.2, (s * .32, -.42, .3), d, (1.1, .5, .62)) for s in (-1, 1)] + [tube([(s * .56, -.40, .52), (s * .34, -.5, .66), (s * .12, -.5, .52)], .06, g) for s in (-1, 1)] + [ball(.13, (0, -.52, .04), g, (.8, .8, 1.5))]
    n = 12; vs = [(.5 * math.cos(math.pi + math.pi * i / n), -.47 + .10 * abs(math.cos(math.pi * i / n)) , -.22 + .5 * math.sin(math.pi + math.pi * i / n)) for i in range(n + 1)]; o = mesh(vs, [tuple(range(n + 1))], d); o.modifiers.new('s', 'SOLIDIFY').thickness = .16
    a += [o, tube(vs, .055, g), tube([vs[0], (0, -.5, -.2), vs[-1]], .055, g)]; a += [tube([(s * .8, 0, .3), (s * 1.1, 0, -.1), (s * .95, 0, -.8), (s * 1.1, 0, -1.1)], .05, red()) for s in (-1, 1)]; spin(a, (0, 0, 20), (0, 0, .02), .98)
def chest():
    w = wood(); g = gold(); a = [box((1.7, 1.0, .75), (0, 0, -.5), w, .05)]; n = 12; pr = [(.5 * math.cos(math.pi * i / n), .42 * math.sin(math.pi * i / n)) for i in range(n + 1)]
    o = plate(pr, 1.7, w, .03, (0, -.02, -.1), (0, 0, math.pi / 2)); a.append(o)
    for x in (-.62, .62): a += [box((.16, 1.06, .78), (x, 0, -.5), g, .02), plate([(p[0] * 1.06, p[1] * 1.08) for p in pr], .16, g, .02, (x, -.02, -.1), (0, 0, math.pi / 2))]
    a += [box((.34, .1, .4), (0, -.54, -.18), g, .04), cyl(.06, .1, (0, -.6, -.16), dark(), (math.pi / 2, 0, 0), 0)]; spin(a, (0, 0, 28), (0, 0, .15), 1.0)
def moon():
    p = [(math.cos(t), math.sin(t)) for t in [math.radians(60 + 240 * i / 30) for i in range(31)]] + [(.42 + .76 * math.cos(t), .02 + .82 * math.sin(t)) for t in [math.radians(284 - 208 * i / 24) for i in range(25)]]
    plate(p, .34, gold(), .06, (0, 0, 0), (0, .15, .3)); plate([(.26 * (1 if i % 2 == 0 else .42) * math.sin(math.pi * i / 5), .26 * (1 if i % 2 == 0 else .42) * math.cos(math.pi * i / 5)) for i in range(10)], .2, gold(), .03, (.62, -.1, .35))
def bed():
    w = wood(); a = [box((1.0, 2.0, .18), (0, 0, -.35), w, .04), box((.92, 1.85, .22), (0, 0, -.16), cloth((.75, .64, .45)), .08), box((.96, 1.1, .26), (0, -.4, -.12), cloth(), .08), box((.7, .42, .22), (0, .66, .05), cloth((.9, .8, .62)), .10), box((1.1, .14, 1.1), (0, 1.0, .0), w, .05), box((1.1, .14, .6), (0, -1.0, -.25), w, .05)]; spin(a, (0, 0, -38), (0, 0, .05), .9)
def medicine():
    m = stone((.62, .50, .38)); lathe([(0, -.8), (.5, -.8), (.5, -.68), (.34, -.55), (.62, -.2), (.76, .22), (.66, .24), (.5, -.1), (0, -.3)], m); spin([cyl(.09, 1.3, (0, 0, .3), wood(), r2=.13), ball(.15, (0, 0, .95), wood())], (0, 28, 0), (.1, 0, 0)); g = mat('leaf', (.13, .42, .07), 0, .5, .2, 20)
    lf = [(0, 0), (.13, .16), (.12, .38), (0, .6), (-.12, .38), (-.13, .16)]; [plate(lf, .04, g, .01, (x, -.1, .1), (0, r, 0)) for x, r in ((-.3, -.5), (-.42, -1.0), (-.12, -.1))]
def dummy():                       # the training post of the yard
    w = wood((.45, .25, .11)); st = mat('straw', (.72, .48, .18), 0, .85, .8, 40); a = [cyl(.10, 2.2, (0, 0, -.1), w), cyl(.36, .85, (0, 0, .12), st, r2=.42), ball(.27, (0, 0, .86), st), box((1.9, .13, .13), (0, -.02, .38), w, .03), cyl(.5, .14, (0, 0, -1.12), w)]
    a += [ring(.385, .035, (0, 0, z), wood((.2, .09, .04)), sc=(1, 1, 1)) for z in (-.1, .38)] + [cyl(.4, .09, (.62, -.18, .2), red(), (math.pi / 2, 0, 0)), ring(.4, .05, (.62, -.2, .2), gold(), (math.pi / 2, 0, 0)), ball(.11, (.62, -.24, .2), gold())]; spin(a, (0, 0, 16), (0, 0, .05), .95)
def fist():
    k = mat('skin', (.62, .33, .19), 0, .5, .15, 14); b = mat('lea', (.30, .12, .05), 0, .55, .4, 20); a = [box((.95, .62, .8), (0, 0, .15), k, .22)] + [ball(.165, (-.33 + i * .22, -.34, .38 - .02 * abs(i - 1.5)), k, (1, 1.1, 1.5)) for i in range(4)] + [tube([(.5, -.1, -.05), (.42, -.42, .05), (.08, -.46, .02)], .13, k), cyl(.34, .75, (0, 0, -.62), k, r2=.4)] + [ring(.40, .07, (0, 0, -.32 - i * .15), b, sc=(1, .92, 1)) for i in range(4)] + [ring(.46, .06, (0, -.02, .12), b, (.2, 0, 0), (1.12, .82, 1))]; spin(a, (0, 0, 26), (0, 0, .15))

def hand(m, turn, size, deep, art='thumb-up'):     # ready-made drawing: game-icons.net, Delapouite, CC BY 3.0; raised out of the metal
    was = set(bpy.data.objects); bpy.ops.preferences.addon_enable(module='io_curve_svg'); bpy.ops.import_curve.svg(filepath=f'{ROOT}/tools/factory/ready/{art}.svg')
    new = [o for o in bpy.data.objects if o not in was and o.type == 'CURVE']; pts = [o.matrix_world @ p.co for o in new for sp in o.data.splines for p in sp.bezier_points]
    lo = V((min(p.x for p in pts), min(p.y for p in pts), 0)); hi = V((max(p.x for p in pts), max(p.y for p in pts), 0)); mid = (lo + hi) / 2; k = size / max((hi - lo).x, (hi - lo).y)
    for o in new:
        for c in list(o.users_collection): c.objects.unlink(o)
        S.collection.objects.link(o); w = o.matrix_world.copy(); u = k * w.to_scale().x
        o.data.materials.clear(); o.data.materials.append(m); o.data.extrude = deep / u; o.data.bevel_depth = .035 / u; o.data.bevel_resolution = 5; o.data.offset = -.02 / u; o.data.resolution_u = 24
        o.matrix_world = Matrix.Rotation(turn, 4, 'Y') @ Matrix.Translation((0, -.14, 0)) @ Matrix.Rotation(math.pi / 2, 4, 'X') @ Matrix.Scale(k, 4) @ Matrix.Translation(-mid) @ w
def fate(up):                      # the two faces of the coin of fate
    m = gold() if up else iron(); f = mat('field', (.30, .06, .02), .6, .5, .5, 14) if up else mat('field', (.10, .015, .012), .5, .55, .6, 14); h = mat('hand', (1, .66, .20), .7, .36, .1, 9, .22) if up else mat('blood', (.62, .05, .03), .85, .32, .2, 12)
    q = (math.pi / 2, 0, 0); cyl(1.12, .22, (0, 0, 0), m, q, bev=.05, n=96); cyl(.93, .05, (0, -.105, 0), f, q, n=96); ring(1.04, .06, (0, -.10, 0), m, q); ring(.90, .025, (0, -.13, 0), m, q)
    for i in range(36): a = 2 * math.pi * i / 36; ball(.028, (.97 * math.cos(a), -.13, .97 * math.sin(a)), m)
    hand(h, 0 if up else math.pi, 1.28, .05)

def token(art, col, size=1.22):     # drawings by Lorc and Delapouite (game-icons.net, CC BY 3.0) raised on an enamelled coin
    def make():
        m = gold(); f = mat('field', col, .55, .42, .4, 14); h = mat('hand', (1, .72, .28), .75, .33, .1, 9, .22); q = (math.pi / 2, 0, 0)
        cyl(1.12, .22, (0, 0, 0), m, q, bev=.05, n=96); cyl(.95, .05, (0, -.105, 0), f, q, n=96); ring(1.04, .06, (0, -.10, 0), m, q); ring(.92, .02, (0, -.13, 0), m, q); hand(h, 0, size, .05, 'coin/' + art)
    return make
TOKENS = dict(t_rush=token('sprint', (.42, .03, .015)), t_wall=token('roman-shield', (.02, .10, .34)), t_counter=token('shield-reflect', (.20, .04, .34)), t_around=token('encirclement', (.02, .22, .07)), t_wear=token('hourglass', (.30, .13, .015)),
    vial=token('potion-ball', (.01, .24, .26)), scroll=token('scroll-unfurled', (.16, .07, .03), 1.12), books=token('abacus', (.05, .06, .09), 1.12))

def beast(kind):
    bpy.ops.import_scene.gltf(filepath=f'{ROOT}/assets/arena/{kind}.glb'); r = next(o for o in S.objects if o.type == 'ARMATURE'); r.animation_data_clear() if 0 else None
    act = next(a for a in bpy.data.actions if a.name.startswith('roar' if kind != 'bear' else 'idle')); r.animation_data_create(); r.animation_data.action = act
    if getattr(act, 'slots', None): r.animation_data.action_slot = act.slots[0]
    f = act.frame_range; S.frame_set(int(f[0] + (f[1] - f[0]) * (.18 if kind != 'bear' else .2)))
    for m in bpy.data.materials:
        if m.node_tree and kind != 'wolf':
            b = m.node_tree.nodes.get('Principled BSDF') or next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
            if not b.inputs['Base Color'].links: a = m.node_tree.nodes.new('ShaderNodeVertexColor'); m.node_tree.links.new(a.outputs[0], b.inputs['Base Color'])
    h = r.matrix_world @ r.pose.bones['head'].head; t = r.matrix_world @ r.pose.bones['head'].tail; return (h + t) / 2
def camera(at=(1.6, -6.2, 1.9), to=(0, 0, 0), lens=78):
    c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); S.collection.objects.link(c); S.camera = c; c.location = at; c.rotation_euler = (V(to) - V(at)).to_track_quat('-Z', 'Y').to_euler(); c.data.lens = lens
def shoot(path, size, q, crop=True):
    from PIL import Image, ImageFilter
    S.render.filepath = '/tmp/_icon_%d.png' % os.getpid(); bpy.ops.render.render(write_still=True); im = Image.open(S.render.filepath).convert('RGBA')
    if crop:
        b = im.getchannel('A').point(lambda v: 255 * (v > 10)).getbbox(); im = im.crop(b); k = (size - 6) / max(im.size); im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)
        o = Image.new('RGBA', (size, size)); at = ((size - im.width) // 2, (size - im.height) // 2); a = Image.new('L', (size, size)); a.paste(im.getchannel('A'), at)
        sh = Image.merge('RGBA', [Image.new('L', (size, size), 0)] * 3 + [a.filter(ImageFilter.GaussianBlur(size / 64)).point(lambda v: int(v * .75))]); o.alpha_composite(sh, (0, max(1, size // 90))); o.alpha_composite(im, at); im = o
    else:                            # on the dark warm ground of the painted portraits
        w, h = im.size; g = Image.radial_gradient('L').resize((w, h)); d = Image.composite(Image.new('RGB', (w, h), (22, 15, 11)), Image.new('RGB', (w, h), (84, 58, 38)), g.point(lambda v: min(255, int(v * 1.5)))).convert('RGBA'); d.alpha_composite(im); im = d.convert('RGB')
    os.makedirs(os.path.dirname(path), exist_ok=True); im.save(path, 'WEBP', quality=q, method=6, alpha_quality=90); print('OUT', os.path.basename(path), os.path.getsize(path), flush=True)

def sun():
    g = gold(); ball(.62, (0, 0, 0), mat('hot', (1, .42, .04), .3, .3, .1, 9, .25), (1, .6, 1))
    for i in range(10): a = math.pi * 2 * i / 10; k = 1.12 if i % 2 == 0 else .98; plate([(.13 * math.cos(a) + .72 * math.sin(a), -.13 * math.sin(a) + .72 * math.cos(a)), (-.13 * math.cos(a) + .72 * math.sin(a), .13 * math.sin(a) + .72 * math.cos(a)), (k * math.sin(a), k * math.cos(a))], .16, g, .03)
def cloud(c, z=.32): return [ball(r, at, c) for r, at in ((.50, (-.05, 0, z + .22)), (.40, (-.55, 0, z)), (.40, (.52, .02, z + .02)), (.34, (.2, -.25, z - .06)), (.34, (-.25, -.25, z - .08)))]
def rain():
    cloud(mat('cloud', (.42, .47, .56), 0, .8)); w = mat('drop', (.05, .35, .95), .1, .15, 0, 9, .15, coat=1)
    for x, z in ((-.55, -.45), (-.12, -.72), (.30, -.42), (.62, -.78)): cyl(.10, .34, (x, -.1, z), w, r2=.012)
def dust():
    c = mat('dust', (.78, .50, .22), 0, .85)
    for k, (z, r, n) in enumerate(((.72, .82, 26), (.28, .60, 22), (-.12, .40, 18), (-.50, .24, 14), (-.85, .11, 10))): tube([(r * math.cos(t) + .12 * math.sin(k * 1.7), r * .55 * math.sin(t), z + .06 * t / 6.3) for t in [6.0 * i / n for i in range(n + 1)]], .13 - .012 * k, c)
def water():
    l = mat('skin', (.36, .15, .05), 0, .55, .45, 14); r = mat('rope', (.75, .55, .28), 0, .8, .4, 40)
    lathe([(0, -.95), (.38, -.92), (.66, -.62), (.72, -.25), (.56, .14), (.28, .42), (.19, .60), (.24, .74), (0, .74)], l); ring(.22, .06, (0, 0, .52), r); cyl(.15, .24, (0, 0, .84), wood())
    tube([(.62 * math.cos(t) + .12, -.1, .05 + .85 * math.sin(t)) for t in [math.radians(-10 + 115 * i / 16) for i in range(17)]], .05, r)
    w = mat('drop', (.05, .35, .95), .1, .15, 0, 9, .15, coat=1); ball(.2, (-.62, -.5, -.62), w); cyl(.18, .34, (-.62, -.5, -.38), w, r2=.01)
ICONS = dict(water=water, sun=sun, rain=rain, dust=dust, coin=coin, coins=coins, gem=gem, bolt=bolt, heart=heart, star=star, skull=skull, trophy=trophy, clock=clock, eye=eye, lock=lock, plus=plus, hammer=hammer, shout=shout, flag=flag, food=food, home=temple, league=arena, shop=shop, news=news, target=target, anvil=anvil, laurel=laurel, smile=mask, chest=chest, moon=moon, bed=bed, medicine=medicine, fist=fist, dummy=dummy, mercy=lambda: fate(True), death=lambda: fate(False))
ICONS.update(TOKENS)
if WHAT == 'icons':
    for n in ICONS:
        if ONLY and n not in ONLY: continue
        fresh(200)
        ICONS[n]()
        camera((.0, -6.6, .25)) if (n in ('mercy', 'death') or n in TOKENS) else camera(); shoot(f'{OUT}/{n}.webp', 256 if n in ('mercy', 'death') else 160 if n in TOKENS else 128, 86)
else:
    for n in ('wolf', 'bear', 'lion'):
        if ONLY and n not in ONLY: continue
        fresh(256); h = beast(n); k = {'wolf': 1, 'bear': 1.5, 'lion': 1.55}[n]; camera(h + V((1.0, -2.6, .35)) * k, h + V((0, .05, -.03)) * k, {'wolf': 150, 'bear': 150, 'lion': 165}[n])
        S.world.node_tree.nodes['Background'].inputs[1].default_value = 1.1; shoot(f'{OUT}/beast_{n}.webp', 256, 82, False)
