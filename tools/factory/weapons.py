"""Weapons, shields and helmets for the arena. Grip at the origin, blade along +Z, cutting edge to -Y. Shields face -Y. Helmets: origin = top of the head, face to -Y."""
import bpy, bmesh, math
from mathutils import Vector
F = None


def blade(name, pts, thick, slot="metal"):
    """pts: [(z, half width back (+Y), half width front (-Y))], diamond section."""
    bm = bmesh.new(); R = []
    for z, b, f in pts:
        m = (b - f) / 2
        R.append([bm.verts.new(c) for c in ((0, b, z), (thick, m, z), (0, -f, z), (-thick, m, z))])
    for a, c in zip(R, R[1:]):
        for k in range(4): bm.faces.new((a[k], a[(k + 1) % 4], c[(k + 1) % 4], c[k]))
    bm.faces.new(R[0]); bm.faces.new(R[-1])
    return F.finish(bm, name, slot, False)


def rod(r0, r1, z0, z1, slot="wood", seg=8, bumps=0.0):
    n = 6 if bumps else 1
    prof = [(0, z0)] + [((r0 + (r1 - r0) * k / n) * (1 + bumps * math.sin(k * 2.4)), z0 + (z1 - z0) * k / n) for k in range(n + 1)] + [(0, z1)]
    return F.lathe("rod", prof, seg, slot)


def box(c, s, slot):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts: v.co = Vector((v.co.x * s[0] + c[0], v.co.y * s[1] + c[1], v.co.z * s[2] + c[2]))
    return F.finish(bm, "box", slot, False)


def hilt(guard=.05):
    return [rod(.014, .014, -.055, .055, "leather"), F.blob("p", (0, 0, -.075), (.022, .022, .022), "trim", 1), box((0, 0, .062), (.03, guard * 2, .022), "trim")]


def spike(at, d, ln, r=.006, slot="metal"):
    o = F.lathe("s", [(r, 0), (0, ln)], 5, slot); q = Vector((0, 0, 1)).rotation_difference(Vector(d))
    for v in o.data.vertices: v.co = q @ v.co + Vector(at)
    return o


def plate(name, w, h, curve, slot, back="wood", r=None, n=12, thick=.016):
    """Curved rectangle (or disc if r) facing -Y."""
    bm = bmesh.new(); g = []
    for j in range(n + 1):
        row = []
        for i in range(n + 1):
            u, v = i / n * 2 - 1, j / n * 2 - 1
            if r: k = max(abs(u), abs(v)); l = math.hypot(u, v) or 1; x, z = u / l * k * r, v / l * k * r; y = -curve * (1 - k * k)
            else: x, z = u * w / 2, v * h / 2; y = curve * (u * u) - curve
            row.append(bm.verts.new((x, y, z)))
        g.append(row)
    for a, b in zip(g, g[1:]):
        for i in range(n): bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    o = F.finish(bm, name, slot); m = o.modifiers.new("s", "SOLIDIFY"); m.thickness = thick; m.offset = 0
    bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier="s"); return o


def ring(r, t, slot, seg=28, y=0.0):
    bm = bmesh.new(); R = []
    for i in range(seg):
        a = i / seg * 2 * math.pi
        R.append([bm.verts.new(((r + math.cos(b) * t) * math.cos(a), y + math.sin(b) * t, (r + math.cos(b) * t) * math.sin(a))) for b in (0, 2.09, 4.19)])
    for i in range(seg):
        a, b = R[i], R[(i + 1) % seg]
        for k in range(3): bm.faces.new((a[k], a[(k + 1) % 3], b[(k + 1) % 3], b[k]))
    return F.finish(bm, "ring", slot)


def helm(cheek=True):
    """Bowl around the head (head half width about .078, depth about .10)."""
    P = [(0, .022), (.045, .016), (.075, -.004), (.093, -.035), (.099, -.075), (.099, -.100)]
    o = [F.lathe("bowl", P, 24, "metal", sx=.93, sy=1.14), F.lathe("neck", [(.099, -.10), (.101, -.15), (.110, -.185), (.135, -.20)], 14, "metal", sx=.93, sy=1.10, arc=(math.radians(8), math.radians(172))),
         F.lathe("band", [(.1005, -.072), (.1045, -.080), (.1005, -.098)], 24, "trim", sx=.93, sy=1.14)]
    if cheek:
        for s in (-1, 1): o.append(F.lathe("cheek", [(.099, -.098), (.100, -.15), (.098, -.19), (.090, -.222)], 5, "metal", sx=.93, sy=1.10, arc=(math.radians(-90 + s * 34), math.radians(-90 + s * 84))))
    return o


def grille():
    o = []
    for s in (-1, 1): o.append(F.lathe("g", [(.103, -.098), (.110, -.15), (.106, -.195), (.092, -.232)], 8, "metal", sx=.93, sy=1.16, arc=(math.radians(-90 + s * 2), math.radians(-90 + s * 88))))
    o.append(F.lathe("bar", [(.112, -.095), (.119, -.15), (.114, -.198), (.095, -.238)], 2, "trim", sx=.93, sy=1.16, arc=(math.radians(-94), math.radians(-86))))
    for s in (-1, 1):
        for i in range(3):
            for j in range(2): o.append(F.blob("hole", (s * (.022 + .023 * i), -.127 + .011 * i, -.122 - .024 * j), (.0085, .006, .0085), "dark", 1))
    return o


def crest(h, slot, front=-.075, back=.13):
    bm = bmesh.new(); R = []
    for k in range(13):
        a = k / 12; y = front + (back - front) * a; z = .018 - 5.2 * (y - .01) ** 2; hh = h * (.72 + .28 * math.sin(a * math.pi)); R.append([bm.verts.new(c) for c in ((-.012, y, z), (-.017, y + .02 * a, z + hh), (.017, y + .02 * a, z + hh), (.012, y, z))])
    for a, b in zip(R, R[1:]):
        for k in range(4): bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
    bm.faces.new(R[0]); bm.faces.new(R[-1]); return F.finish(bm, "crest", slot)


def build(factory):
    global F; F = factory; M = F.merge
    M("gladius", hilt() + [blade("b", [(.07, .028, .028), (.20, .024, .024), (.42, .027, .027), (.50, .020, .020), (.58, .001, .001)], .007)])
    M("spatha", hilt(.055) + [blade("b", [(.07, .025, .025), (.66, .021, .021), (.76, .001, .001)], .007)])
    M("sica", hilt() + [blade("b", [(.07, .020, .024), (.22, .022, .026), (.32, -.004, .056), (.42, -.050, .094), (.50, -.110, .112)], .007)])
    M("pugio", hilt(.042) + [blade("b", [(.07, .026, .026), (.16, .019, .019), (.24, .029, .029), (.36, .001, .001)], .007)])
    M("hasta", [rod(.014, .012, -.75, .82), blade("b", [(.80, .008, .008), (.86, .034, .034), (1.06, .001, .001)], .009), rod(.017, .014, .74, .82, "trim")])
    tr = [rod(.015, .014, -.70, .72), box((0, 0, .73), (.03, .20, .03), "metal")]
    for y in (-.085, 0, .085): tr += [blade("b", [(.73, .010 - 0, .010), (.92, .009, .009), (.93, .022, .022), (1.0, .001, .001)], .007)]; [setattr(v, "co", v.co + Vector((0, y, .03 if y == 0 else 0))) for v in tr[-1].data.vertices]
    M("trident", tr)
    M("axe", [rod(.017, .015, -.20, .46), blade("b", [(.28, .012, .09), (.30, .02, .15), (.37, .022, .165), (.44, .02, .15), (.46, .012, .09)], .013), rod(.02, .02, .33, .41, "trim")])
    mc = [rod(.016, .015, -.12, .40), F.blob("h", (0, 0, .44), (.045, .045, .05), "metal", 1), rod(.02, .02, -.14, -.12, "trim")]
    for i in range(6): a = i * math.pi / 3; mc.append(spike((math.cos(a) * .035, math.sin(a) * .035, .44), (math.cos(a), math.sin(a), 0), .045, .02))
    M("mace", mc)
    M("stick", [rod(.017, .021, -.30, .62, "wood", 7, .10)])
    M("cudgel", [rod(.018, .036, -.10, .40, "wood", 8, .10), F.blob("k", (0, 0, .45), (.060, .055, .080), "wood", 1), rod(.021, .021, -.07, .05, "linen")])
    M("stone_hammer", [rod(.018, .018, -.14, .44, "wood", 7, .08), F.blob("k", (0, -.02, .40), (.055, .095, .055), "stone", 1), rod(.026, .026, .33, .47, "linen")])
    nc = [rod(.018, .042, -.10, .50, "wood", 9, .06), rod(.046, .046, .30, .33, "metal"), rod(.021, .021, -.07, .05, "linen")]
    for i in range(14): a = i * 2.4; nc.append(spike((math.cos(a) * .034, math.sin(a) * .034, .27 + .016 * i), (math.cos(a), math.sin(a), .25), .05, .0065))
    M("nail_club", nc)
    M("scutum", [plate("s", .62, .98, .11, "face"), F.blob("b", (0, -.115, 0), (.085, .045, .085), "trim", 2), box((0, -.012, .49), (.60, .03, .024), "trim"), box((0, -.012, -.49), (.60, .03, .024), "trim"), box((.312, 0, 0), (.022, .035, 1.0), "trim"), box((-.312, 0, 0), (.022, .035, 1.0), "trim"), box((0, -.112, 0), (.035, .014, .86), "trim")])
    M("parma", [plate("s", 0, 0, .07, "face", r=.29, n=14), F.blob("b", (0, -.068, 0), (.075, .045, .075), "trim", 2), ring(.29, .016, "trim")])
    bd = [box((-.17 + .115 * i, .004 * (-1) ** i, .02 * (-1) ** i), (.108, .022, .62 + .04 * (i % 2)), "wood") for i in range(4)]
    M("board", bd + [box((0, -.018, .17), (.46, .018, .055), "wood"), box((0, -.018, -.18), (.46, .018, .055), "wood")])
    net = [F.blob("n", (0, .0, -.16), (.075, .06, .19), "net", 2), F.blob("n", (0, 0, .03), (.05, .045, .05), "net", 1)]
    for i in range(7): a = i * .9; net.append(F.blob("w", (math.cos(a) * .07, math.sin(a) * .06, -.32 - .012 * (i % 3)), (.013, .013, .016), "metal", 1))
    M("net", net)
    M("helmet_open", helm())
    brim = F.lathe("brim", [(.099, -.080), (.140, -.092), (.172, -.112), (.168, -.117), (.099, -.092)], 28, "metal", sx=.95, sy=1.10)
    M("helmet_murmillo", helm(False) + grille() + [brim, crest(.085, "crest")])
    vis = F.lathe("vis", [(.099, -.080), (.145, -.098), (.142, -.103), (.099, -.092)], 14, "metal", sx=.93, sy=1.14, arc=(math.radians(-172), math.radians(-8)))
    M("helmet_thraex", helm(False) + grille() + [vis, crest(.055, "trim", -.06, .11), F.blob("g", (0, -.085, .075), (.014, .035, .022), "trim", 1), spike((0, -.112, .078), (0, -.75, -.65), .035, .012, "trim")])
