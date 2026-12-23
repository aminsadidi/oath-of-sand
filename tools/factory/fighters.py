"""Arena fighters: MakeHuman bodies (CC0) + Quaternius motions (CC0) + hair, clothes and armour made here -> one light GLB per body.
python tools/factory/fighters.py <sources dir> <body|gear> <out.glb>     (sources: tools/factory/fetch.sh)"""
import bpy, sys, os, math, importlib, numpy as np
from mathutils import Vector, Matrix, Quaternion
import bmesh
SRC=os.path.abspath(sys.argv[1]); D=SRC+'/makehuman'; ANIM=SRC
BODY={'man':dict(gender=1,muscle=.92,weight=.5,height=.55,proportions=.8,age=.55),'brute':dict(gender=1,muscle=1,weight=.72,height=.68,proportions=.75,age=.6),
      'lean':dict(gender=1,muscle=.78,weight=.36,height=.5,proportions=.8,age=.52),'woman':dict(gender=0,muscle=.85,weight=.45,height=.5,proportions=.75,age=.52)}
MOVES={ # game name: (library, clip, frame step)
 'idle':(1,'Sword_Idle',2),'idle_shield':(2,'Idle_Shield_Loop',2),'idle_free':(1,'Idle_Loop',2),'fists':(1,'Punch_Enter',1),'walk':(1,'Walk_Loop',2),'run':(1,'Jog_Fwd_Loop',2),
 'slash':(1,'Sword_Attack',1),'cut_a':(2,'Sword_Regular_A',1),'cut_b':(2,'Sword_Regular_B',1),'cut_c':(2,'Sword_Regular_C',1),'jab':(1,'Punch_Jab',1),'cross':(1,'Punch_Cross',1),'hook':(2,'Melee_Hook',1),
 'block':(2,'Sword_Block',1),'shield':(2,'Shield_OneShot',1),'shield_break':(2,'Idle_Shield_Break',1),'hit':(1,'Hit_Chest',1),'hit_head':(1,'Hit_Head',1),'knock':(2,'Hit_Knockback',1),
 'die':(1,'Death01',1),'getup':(2,'LayToIdle',2),'roll':(1,'Roll',1),'throw':(2,'OverhandThrow',1),'cheer':(2,'Yes',2),'proud':(2,'Chest_Open',2),'arms':(2,'Idle_FoldArms_Loop',2),'dance':(1,'Dance_Loop',2),'yield':(1,'Fixing_Kneeling',2)}
HS=None
def mpfb():
    global HS
    m='bl_ext.user_default.mpfb'
    try: bpy.ops.preferences.addon_enable(module=m)
    except Exception: pass
    if m not in bpy.context.preferences.addons: bpy.ops.extensions.package_install_files(filepath=SRC+'/mpfb.zip',repo='user_default',enable_on_install=True)
    HS=importlib.import_module(m+'.services.humanservice').HumanService
def names():
    m={'root':'Root','pelvis':'pelvis','Head':'head'}; r={'hips':'pelvis','spine.001':'spine_01','spine.002':'spine_02','spine.003':'spine_03','neck':'neck_01','head':'head'}
    for S,s in(('L','l'),('R','r')):
        r.update({f'shoulder.{S}':f'clavicle_{s}',f'upper_arm.{S}':f'upperarm_{s}',f'forearm.{S}':f'lowerarm_{s}',f'hand.{S}':f'hand_{s}',f'thigh.{S}':f'thigh_{s}',f'shin.{S}':f'calf_{s}',f'foot.{S}':f'foot_{s}',f'toe.{S}':f'ball_{s}'})
        for f in('index','middle','ring','pinky','thumb'):
            for k in(1,2,3): r[(f'thumb.0{k}.{S}' if f=='thumb' else f'f_{f}.0{k}.{S}')]=f'{f}_0{k}_{s}'
    return m,{'DEF-'+k:v for k,v in r.items()}
def child(b):
    if b.startswith('hand_'): return 'middle_01_'+b[-1]
    c={'upperarm':'lowerarm','lowerarm':'hand','thigh':'calf','calf':'foot','foot':'ball'}
    k=b.split('_')[0]
    if k in c: return c[k]+'_'+b[-1]
    if k in('index','middle','ring','pinky','thumb'):
        n=int(b.split('_')[1]); return f'{k}_0{n+1}_{b[-1]}' if n<3 else None
def two_axis(a1,a2,b1,b2):
    def f(x,y): x=x.normalized(); z=x.cross(y).normalized(); return Matrix((x,z.cross(x),z)).transposed()
    return f(b1,b2)@f(a1,a2).inverted()

def build_body(kind):
    b=dict(BODY[kind]); b.update(cupsize=.3,firmness=.6,race={'african':.33,'asian':.1,'caucasian':.57})
    bm=HS.create_human(mask_helpers=True,detailed_helpers=True,extra_vertex_groups=True,feet_on_ground=True,scale=.1,macro_detail_dict=b)
    rig=HS.add_builtin_rig(bm,'game_engine')
    px='male1591' if kind!='woman' else 'female1605'
    o=HS.add_mhclo_asset(f'{D}/proxymeshes/{px}/{px}.proxy',bm,asset_type='Proxymeshes',subdiv_levels=0,material_type='NONE',set_up_rigging=True,interpolate_weights=True,import_subrig=False,import_weights=False)
    return bm,rig,o

def retarget(rig):
    m2,m1=names(); W=rig.matrix_world.copy(); tb={b.name:W@b.matrix_local for b in rig.data.bones}; par={b.name:(b.parent.name if b.parent else None) for b in rig.data.bones}; order=[]
    def walk(b): order.append(b.name); [walk(c) for c in b.children]
    [walk(b) for b in rig.data.bones if not b.parent]
    for pb in rig.pose.bones: pb.rotation_mode='QUATERNION'
    rig.animation_data_create(); made=[]
    for lib,path in((1,'ual1/Animation Library[Standard]/Godot/AnimationLibrary_Godot_Standard.glb'),(2,'ual2/Universal Animation Library 2 [Standard]/Unreal-Godot/UAL2_Standard.glb')):
        old=set(bpy.data.objects); oa=set(bpy.data.actions); bpy.ops.import_scene.gltf(filepath=f'{ANIM}/{path}'); new=[o for o in bpy.data.objects if o not in old]; src=next(o for o in new if o.type=='ARMATURE')
        mp={b.name:(m1.get(b.name) if lib==1 else m2.get(b.name,b.name)) for b in src.data.bones}; mp={v:k for k,v in mp.items() if v in tb}
        acts={a.name.split('|')[-1]:a for a in bpy.data.actions if a not in oa}; print(lib,len(mp),len(acts),[b for b in tb if b not in mp])
        SW=src.matrix_world.copy(); sr={t:SW@src.data.bones[s].matrix_local for t,s in mp.items()}
        for t in src.animation_data.nla_tracks if src.animation_data else []: t.mute=True
        al={}
        for b in order:
            c=child(b)
            if b.startswith('hand_'):
                s=b[-1]; q=lambda R,n:R[n].translation; e=lambda R:(q(R,'middle_01_'+s)-q(R,b),q(R,'index_01_'+s)-q(R,'pinky_01_'+s)); al[b]=two_axis(*e(tb),*e(sr))
            elif c and c in sr and b in sr: al[b]=(tb[c].translation-tb[b].translation).rotation_difference(sr[c].translation-sr[b].translation).to_matrix()
            elif b.split('_')[0] in('index','middle','ring','pinky','thumb','ball') and par[b] in al: al[b]=al[par[b]]
            else: al[b]=Matrix.Identity(3)
        k=tb['pelvis'].translation.z/sr['pelvis'].translation.z
        for name,(l,clip,step) in MOVES.items():
            if l!=lib: continue
            if clip not in acts: print('NO CLIP',clip); continue
            a=acts[clip]; src.animation_data.action=a
            if hasattr(src.animation_data,'action_slot') and a.slots: src.animation_data.action_slot=a.slots[0]
            f0,f1=[int(round(x)) for x in a.frame_range]; fr=list(range(f0,f1,step))+[f1]; keys={b:[] for b in order}; loc=[]
            for f in fr:
                bpy.context.scene.frame_set(f); pose={}
                for b in order:
                    rest=tb[b]; pr=par[b]; base=(pose[pr]@tb[pr].inverted()@rest) if pr else rest.copy()
                    if b in mp and b!='Root':
                        R=(SW@src.pose.bones[mp[b]].matrix); Dl=R.to_3x3().normalized()@sr[b].to_3x3().normalized().inverted(); rot=Dl@al[b]@rest.to_3x3().normalized(); pos=base.translation
                        if b=='pelvis': pos=rest.translation+(R.translation-sr[b].translation)*k
                        pose[b]=Matrix.LocRotScale(pos,rot.to_quaternion(),None)
                    else: pose[b]=base
                    lb=base.inverted()@pose[b]; q=lb.to_quaternion()
                    if keys[b] and keys[b][-1].dot(q)<0: q.negate()
                    keys[b].append(q)
                    if b=='pelvis': loc.append(lb.translation.copy())
            na=bpy.data.actions.new(name); rig.animation_data.action=na
            for b in order:
                if b=='Root': continue
                pb=rig.pose.bones[b]
                still=max((1-abs(q.dot(keys[b][0])) for q in keys[b]))<2e-6
                for i,f in enumerate(fr if not still else fr[:1]):
                    pb.rotation_quaternion=keys[b][i]; pb.keyframe_insert('rotation_quaternion',frame=f-f0)
                if b=='pelvis':
                    for i,f in enumerate(fr): pb.location=loc[i]; pb.keyframe_insert('location',frame=f-f0)
            na.use_fake_user=True; made.append(na); rig.animation_data.action=None
            tr=rig.animation_data.nla_tracks.new(); tr.name=name; st=tr.strips.new(name,0,na); tr.mute=True
        for o in new: bpy.data.objects.remove(o,do_unlink=True)
        for a in acts.values(): bpy.data.actions.remove(a)
    for pb in rig.pose.bones: pb.rotation_quaternion=(1,0,0,0); pb.location=(0,0,0)
    return made

# ---------------------------------------------------------------- things worn on the skin
def mat(name):
    return bpy.data.materials.get(name) or bpy.data.materials.new(name)
class Skin:
    """The body mesh with, for every vertex, its strongest bone. Shells are cut from it, so they bend with it."""
    def __init__(s,body,rig):
        s.body,s.rig=body,rig; d=body.data; g={x.index:x.name for x in body.vertex_groups}; co=np.array([v.co for v in d.vertices]); s.top=co[:,2].max()
        head=co[co[:,2]>s.top-.22]; s.y0,s.y1=head[:,1].min(),head[:,1].max()
        s.b={b.name:(rig.matrix_world@b.matrix_local) for b in rig.data.bones}
    def p(s,bone): return s.b[bone].translation
    def shell(s,name,keep,off,slot,smooth=0,levels=1,noise=0.,thick=0):
        o=s.body.copy(); o.data=s.body.data.copy(); o.name=o.data.name=name; bpy.context.collection.objects.link(o)
        for m in list(o.modifiers):
            if m.type!='ARMATURE': o.modifiers.remove(m)
        names_={x.index:x.name for x in o.vertex_groups}; bm=bmesh.new(); bm.from_mesh(o.data)
        if levels: 
            near=[e for e in bm.edges]; bmesh.ops.subdivide_edges(bm,edges=near,cuts=1,use_grid_fill=True)
        dl=bm.verts.layers.deform.verify(); bm.faces.ensure_lookup_table()
        def bone(f):
            t={}
            for v in f.verts:
                for k,w in v[dl].items(): t[names_[k]]=t.get(names_[k],0)+w
            return max(t,key=t.get) if t else ''
        bmesh.ops.delete(bm,geom=[f for f in bm.faces if not keep(f.calc_center_median(),bone(f))],context='FACES')
        for _ in range(smooth): bmesh.ops.smooth_vert(bm,verts=bm.verts[:],factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
        bm.normal_update()
        for v in bm.verts:
            q=v.co; n=noise*(math.sin(q.x*170+q.z*90)+math.sin(q.y*150-q.z*120)) if noise else 0; v.co=q+v.normal*((off(q) if callable(off) else off)+n)
        bm.to_mesh(o.data); bm.free(); o.data.materials.clear(); o.data.materials.append(mat(slot))
        for f in o.data.polygons: f.use_smooth=True; f.material_index=0
        if thick:
            m=o.modifiers.new('t','SOLIDIFY'); m.thickness=thick; m.offset=1; bpy.context.view_layer.objects.active=o; bpy.ops.object.modifier_move_to_index(modifier='t',index=0); bpy.ops.object.modifier_apply(modifier='t')
        return o
    def bind(s,o,weights):
        """weights(co) -> {bone: w}"""
        for v in o.data.vertices:
            for k,w in weights(v.co).items(): (o.vertex_groups.get(k) or o.vertex_groups.new(name=k)).add([v.index],w,'REPLACE')
        o.parent=s.rig; m=o.modifiers.new('Armature','ARMATURE'); m.object=s.rig; return o
def lathe(name,prof,seg,slot,sx=1,sy=1,arc=(0,2*math.pi),axis='z',close=False):
    """prof: [(radius, height)]"""
    bm=bmesh.new(); full=abs(arc[1]-arc[0])>6.28; n=seg if full else seg+1; R=[]
    for r,h in prof: R.append([bm.verts.new((math.cos(arc[0]+(arc[1]-arc[0])*k/seg)*r*sx,math.sin(arc[0]+(arc[1]-arc[0])*k/seg)*r*sy,h)) for k in range(n)])
    for a,b in zip(R,R[1:]):
        for k in range(seg): j=(k+1)%n; bm.faces.new((a[k],a[j],b[j],b[k]))
    return finish(bm,name,slot)
def finish(bm,name,slot,smooth=True):
    bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=1e-5); bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); me=bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(mat(slot))
    for f in me.polygons: f.use_smooth=smooth
    o=bpy.data.objects.new(name,me); bpy.context.collection.objects.link(o); return o
def blob(name,loc,r,slot,sub=2):
    bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=sub,radius=1)
    for v in bm.verts: v.co=Vector((v.co.x*r[0]+loc[0],v.co.y*r[1]+loc[1],v.co.z*r[2]+loc[2]))
    return finish(bm,name,slot)
def merge(name,objs):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0]; bpy.ops.object.join(); objs[0].name=objs[0].data.name=name; return objs[0]

def dress(body,rig,kind):
    s=Skin(body,rig); top,y0,y1=s.top,s.y0,s.y1; L=y1-y0; t=lambda c:(c.y-y0)/L; hd=lambda c:{'head':1.}; w=kind=='woman'
    ip=lambda x,xs,ys:float(np.interp(x,xs,ys)); line=lambda c:top-ip(t(c),[0,.12,.30,.44,.56,.70,1],[.045,.050,.066,.105,.110,.165,.185])
    ear=lambda c:abs(c.x)>.078 and .40<t(c)<.64 and c.z<top-.095
    scalp=lambda c,b:c.z>line(c) and not ear(c) and c.z>top-.22
    s.shell('hair_shaved',scalp,.0025,'hair')
    s.shell('hair_short',scalp,lambda c:.010+.006*max(0,1-(top-c.z)/.06),'hair',1,noise=.0012)
    s.shell('hair_curls',scalp,lambda c:.021,'hair',1,noise=.0055)
    s.shell('hair_receding',lambda c,b:scalp(c,b) and not(t(c)<.42 and abs(c.x)<.055+.1*max(0,t(c)-.2)) ,.009,'hair',1,noise=.001)
    s.shell('hair_crest',lambda c,b:scalp(c,b) and abs(c.x)<.021,lambda c:.045*max(.25,1-abs(c.x)/.026),'hair')
    base=lambda n,off=.012:s.shell(n,scalp,off,'hair',1,noise=.001)
    neck=s.p('neck_01'); cy=(y0+y1)/2+.012
    def hang(n,drop,a0,a1,flare):
        prof=[(1.02,top-.075),(1.09,top-.13),(1.10,top-.19),(1.05+flare*.5,top-.19-drop*.5),(.94+flare,top-.19-drop),(.86+flare,top-.20-drop)]
        o=lathe(n,prof,18,'hair',sx=.083,sy=L/2*.98,arc=(a0,a1))
        for v in o.data.vertices: v.co.y+=cy; v.co.x*=1+.03*math.sin(v.co.z*90+v.co.y*70); v.co+=Vector((0,.006*math.sin(v.co.x*160),0))
        return s.bind(o,lambda c:(lambda k:{'head':1-k,'spine_03':k} if k>0 else {'head':1.})(max(0,min(.6,(top-.22-c.z)/.14))))
    A=math.radians
    o=base('hair_long'); merge('hair_long',[o,hang('h1',.13,A(-22),A(202),.12)])
    o=base('hair_bob'); merge('hair_bob',[o,hang('h2',.03,A(-25),A(205),.06)])
    o=base('hair_topknot',.008); k=s.bind(blob('k',(0,y1-.045,top+.012),(.030,.034,.034),'hair'),hd); merge('hair_topknot',[o,k])
    def braid(x,y,n,bx=0):
        r=[]
        for i in range(n): r.append(s.bind(blob('b',(x+bx*i+.004*(-1)**i,y+.010*min(i,2),top-.15-i*.027),(.019-.0012*i,.017-.001*i,.020),'hair',1),lambda c,i=i:{'head':1-.12*min(i,6),'spine_03':.12*min(i,6)} if i else {'head':1.}))
        return r
    o=base('hair_braid',.009); merge('hair_braid',[o]+braid(0,y1+.004,9))
    o=base('hair_braids',.009); merge('hair_braids',[o]+braid(.082,cy+.0,8)+braid(-.082,cy+.0,8))
    if not w:
        jaw=lambda c:c.z<top-ip(t(c),[0,.10,.20,.34,.46,.52],[.178,.180,.172,.148,.112,.10]) and t(c)<.50 and c.z>top-.262 and not ear(c)
        lips=lambda c:abs(c.x)<.026 and top-.193<c.z<top-.170 and t(c)<.16
        mus=lambda c:abs(c.x)<.036 and top-.176<c.z<top-.160 and t(c)<.16
        full=lambda c,b:(jaw(c) and not lips(c)) or mus(c)
        s.shell('beard_stubble',full,.0012,'hair'); s.shell('beard_short',full,.007,'hair',1,noise=.001)
        low=lambda c:max(0,(top-.19-c.z)/.05)
        s.shell('beard_full',full,lambda c:.010+.012*min(1.2,low(c)),'hair',1,noise=.002)
        o=s.shell('beard_long',full,lambda c:.011+.012*min(1.2,low(c)),'hair',1,noise=.002); c0=Vector((0,y0+.042,top-.285)); merge('beard_long',[o,s.bind(blob('g',c0,(.040,.026,.075),'hair'),hd)])
        s.shell('beard_moustache',lambda c,b:mus(c) or (.024<abs(c.x)<.036 and top-.205<c.z<top-.17 and t(c)<.2),.008,'hair',1)
        s.shell('beard_goatee',lambda c,b:mus(c) or (jaw(c) and abs(c.x)<.026 and not lips(c)),lambda c:.008+.010*min(1.2,low(c)),'hair',1)
    # clothes
    hip=s.p('pelvis').z; knee=s.p('calf_l').z; ank=s.p('foot_l').z; thigh=s.p('thigh_l').z; TOR=('pelvis','spine_01','spine_02','spine_03'); LEG=('thigh_l','thigh_r'); nz=neck.z
    s.shell('loin',lambda c,b:b in TOR+LEG and thigh-.23<c.z<hip+.085,.012,'cloth',1)
    s.shell('belt',lambda c,b:b in TOR+LEG and hip+.045<c.z<hip+.105,.020,'leather',1)
    wa=[v.co for v in body.data.vertices if abs(v.co.z-(hip+.05))<.03 and abs(v.co.x)<.25]; rx=max(abs(c.x) for c in wa)+.016; yy=[c.y for c in wa]; ym=(min(yy)+max(yy))/2; ry=(max(yy)-min(yy))/2+.016
    def skirt(n,ln,slot,fl):
        prof=[(1,hip+.07),(1.05,hip),(1.12,hip-ln*.4),(1.12+fl*.6,hip-ln*.75),(1.12+fl,hip-ln),(1.09+fl,hip-ln)]; o=lathe(n,prof,28,slot,sx=rx,sy=ry)
        for v in o.data.vertices:
            a=math.atan2(v.co.y/ry,v.co.x/rx); k=max(0,min(1,(hip-v.co.z)/ln)); f=1+.045*k*math.sin(a*11); v.co.x*=f; v.co.y=v.co.y*f+ym
        def W(c):
            k=max(0,min(1,(hip+.03-c.z)/(ln*.8)))**.7*.95; l=max(0,min(1,.5+c.x/(rx*1.1))); return {'pelvis':1-k,'thigh_l':k*l,'thigh_r':k*(1-l)}
        return s.bind(o,W)
    skirt('skirt',.27,'cloth',.16); skirt('skirt_long',.38,'cloth',.20)
    sh=s.p('upperarm_l').x
    s.shell('tunic',lambda c,b:(b in TOR+('clavicle_l','clavicle_r','upperarm_l','upperarm_r')) and c.z>hip-.02 and abs(c.x)<sh+.055 and not(c.z>nz-.035 and math.hypot(c.x,(c.y-neck.y)*.9)<.105) and not(c.y<neck.y-.02 and c.z>nz-.12+abs(c.x)*1.0),.013,'cloth',2)
    s.shell('strap',lambda c,b:b in TOR+('clavicle_l','clavicle_r') and c.z>hip+.08 and abs((c.z-(nz-.21))-c.x*1.05)<.032,.010,'leather',1,thick=.004)
    cu=lambda c,b:(b in TOR+('clavicle_l','clavicle_r')) and c.z>hip+.085 and abs(c.x)<sh-.012 and not(c.z>nz-.045 and math.hypot(c.x,(c.y-neck.y)*.9)<.10) and not(c.y<neck.y-.02 and c.z>nz-.085+abs(c.x)*.7)
    s.shell('cuirass',cu,.021,'metal',2,thick=.006); s.shell('cuirass_trim',lambda c,b:cu(c,b) and (c.z<hip+.115),.030,'trim',1)
    s.shell('trousers',lambda c,b:b in TOR+LEG+('calf_l','calf_r') and knee-.03<c.z<hip+.08,.012,'cloth',1)
    fa=(s.p('lowerarm_l'),s.p('hand_l')); ua=(s.p('upperarm_l'),s.p('lowerarm_l'))
    def along(c,ab): a,b=ab; q=Vector((abs(c.x),c.y,c.z)); return (q-a).dot(b-a)/(b-a).length_squared
    s.shell('bracer',lambda c,b:b in('lowerarm_l','lowerarm_r','hand_l','hand_r') and .42<along(c,fa)<.93,.009,'leather',1,thick=.003)
    s.shell('gloves',lambda c,b:(b.startswith('hand') or b.split('_')[0] in('index','middle','ring','pinky','thumb') and '_01_' in b or b.startswith('lowerarm') and along(c,fa)>.90),.005,'leather')
    s.shell('wraps',lambda c,b:(b.startswith('hand') or '_01_' in b and b.split('_')[0]!='thumb' or b.startswith('lowerarm') and along(c,fa)>.72),.004,'linen',0,noise=.0008)
    ma=s.shell('manica',lambda c,b:c.x<0 and b in('upperarm_r','lowerarm_r','hand_r') and (along(c,ua)>.12) and along(c,fa)<.94,lambda c:.012+.006*(.5+.5*math.sin((along(c,ua) if along(c,ua)<1 else 1+along(c,fa))*44)),'metal',0,levels=1)
    sf=(s.p('calf_l'),s.p('foot_l'))
    s.shell('greaves',lambda c,b:b in('calf_l','calf_r','thigh_l','thigh_r') and -.06<along(c,sf)<.86 and c.y<s.p('calf_l').y+.022,.014,'metal',1,thick=.004)
    s.shell('sandals',lambda c,b:(b in('foot_l','foot_r','ball_l','ball_r') and (c.z<.045 or t_strap(c,ank))) or (b in('calf_l','calf_r') and ank<c.z<ank+.16 and math.sin(c.z*170)>.2),.006,'leather')
    # where things are held
    def sock(n,bone,M):
        o=bpy.data.objects.new(n,None); bpy.context.collection.objects.link(o); o.parent=rig; o.parent_type='BONE'; o.parent_bone=bone; bpy.context.view_layer.update(); o.matrix_world=M
    for q in('l','r'):
        h=s.p('hand_'+q); f=(s.p('middle_01_'+q)-h); up=(s.p('index_01_'+q)-s.p('pinky_01_'+q)).normalized(); fw=(f-f.dot(up)*up).normalized(); n=up.cross(fw); back=n if n.dot(Vector((1 if q=='l' else -1,0,1)))>0 else -n
        c=h+f*.92-back*.026; X=up.cross(-(-fw))      # blade = +Z, edge = -Y (forward of the knuckles)
        M=Matrix((up.cross(fw)*-1 if False else (-fw).cross(up),-fw,up)).transposed(); sock('hold_'+q,'hand_'+q,Matrix.Translation(c)@M.to_4x4())
        if q=='l':
            el=s.p('lowerarm_l'); c2=el.lerp(h,.80)+back*.050; M2=Matrix(((-back).cross(up),-back*-1*-1,up)).transposed(); Y=-back; X2=Y.cross(up); M2=Matrix((X2,Y,up)).transposed(); sock('shield_l','lowerarm_l',Matrix.Translation(c2)@M2.to_4x4())
    sock('helmet','head',Matrix.Translation((0,cy-.004,top)))
def t_strap(c,ank): return c.z<ank+.03 and math.sin(c.y*150)>.1

# ---------------------------------------------------------------- surface: where cloth, leather and hair patterns lie, and soft shade in the hollows
def lay(o,head=None):
    """UV in metres: a box around the thing; hair runs down from the crown."""
    me=o.data; uv=me.uv_layers.active or me.uv_layers.new(name='UVMap'); hair=me.materials[0] and me.materials[0].name=='hair'
    for p in me.polygons:
        n=p.normal; ax=max(range(3),key=lambda i:abs(n[i])); u0=None
        for l in p.loop_indices:
            c=me.vertices[me.loops[l].vertex_index].co
            if hair and head:
                u=math.atan2(c.x,c.y-head.y)/(2*math.pi); u0=u if u0 is None else u0
                if u-u0>.5: u-=1
                elif u0-u>.5: u+=1
                uv.data[l].uv=(u,head.z-c.z)
            else: uv.data[l].uv=((c.y,c.z) if ax==0 else (c.x,c.z) if ax==1 else (c.x,c.y))
def shade(objs,reach=.22,rays=40):
    """Ambient shade per vertex, each thing alone, kept in the vertex colours."""
    from mathutils.bvhtree import BVHTree
    rnd=np.random.default_rng(4); d=rnd.normal(size=(rays,3)); d/=np.linalg.norm(d,axis=1)[:,None]; d=[Vector(x) for x in d]
    for o in objs:
        me=o.data; bm=bmesh.new(); bm.from_mesh(me); bm.normal_update(); tree=BVHTree.FromBMesh(bm); col=me.color_attributes.new('Col','FLOAT_COLOR','POINT'); me.color_attributes.active_color=col; me.color_attributes.render_color_index=0
        for v in bm.verts:
            hit=0.; al=0.; at=v.co+v.normal*.004
            for q in d:
                k=q.dot(v.normal)
                if k<0: q=-q; k=-k
                al+=k; r=tree.ray_cast(at,q,reach)
                if r[0] is not None: hit+=k*(1-r[3]/reach)
            a=1-min(1,(2.1 if o.name=='body' else 1.25)*hit/max(al,1e-6)); a=a**1.35 if o.name=='body' else a; col.data[v.index].color=(a,a,a,1)
        bm.free()

if __name__=='__main__':
    for o in list(bpy.data.objects): bpy.data.objects.remove(o,do_unlink=True)
    kind,out=sys.argv[2:4]; os.makedirs(os.path.dirname(os.path.abspath(out)),exist_ok=True); bpy.context.scene.render.fps=30
    if kind=='gear':
        sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import weapons; weapons.build(sys.modules[__name__]); anim={}
    else:
        mpfb(); bm,rig,body=build_body(kind); body.name=body.data.name='body'
        for f in body.data.polygons: f.use_smooth=True
        body.data.materials.clear(); body.data.materials.append(mat('skin')); dress(body,rig,kind); retarget(rig); bpy.data.objects.remove(bm,do_unlink=True)
        for o in list(bpy.data.objects):
            if o.type=='MESH' and o.name=='body':
                e=[lathe('eye',[(0.0,-.0125),(.0088,-.0088),(.0125,0),(.0088,.0088),(0.0,.0125)],10,'eye') for _ in range(0)]
        anim=dict(export_animation_mode='NLA_TRACKS',export_optimize_animation_size=True)
    worn=[o for o in bpy.data.objects if o.type=='MESH']
    hz=next((o for o in worn if o.name=='body'),None); hz=max((v.co for v in hz.data.vertices),key=lambda c:c.z).copy() if hz else None
    for o in worn:
        if o.name!='body': lay(o,hz)
    shade(worn)
    print('tris',{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.data.objects if o.type=='MESH'})
    bpy.ops.export_scene.gltf(filepath=out,export_format='GLB',export_image_format='NONE',export_morph=False,export_yup=True,export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_animations=bool(anim),**anim)
    print('OUT',out,os.path.getsize(out)//1024,'KB')
