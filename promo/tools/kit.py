"""Editing kit: pictures with depth, embers, words that land with the voice, phone frame, sound mix."""
import cv2, numpy as np, json, os, subprocess, functools, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
P='/tmp/claude-0/s/592251466028/scratchpad/promo/'; G='/home/user/oath-of-sand/assets/'
cv2.setNumThreads(1); FPS=30
F={'t':G+'fonts/lalezar/Lalezar-Regular.ttf','b':G+'fonts/vazirmatn/Vazirmatn-Black.ttf','m':G+'fonts/vazirmatn/Vazirmatn-Bold.ttf'}
def font(k,s): return ImageFont.truetype(F[k],int(s))
def sm(a,b,x):
    x=min(1,max(0,(x-a)/(b-a))) if b!=a else float(x>=a); return x*x*(3-2*x)
def lerp(a,b,k): return a+(b-a)*k
def back(x): x=min(1,max(0,x)); c=2.2; return 1+(c+1)*(x-1)**3+c*(x-1)**2
@functools.lru_cache(40)
def img(n):
    p=P+n if os.path.exists(P+n) else P+'orig/'+n+'.png'
    return np.asarray(Image.open(p).convert('RGB'))
@functools.lru_cache(40)
def dep(n):
    p=P+f'dep/{n}.png'; h,w=img(n).shape[:2]
    if not os.path.exists(p): return np.full((h//4,w//4),.5,np.float32)
    d=np.asarray(Image.open(p)).astype(np.float32)/65535
    d=cv2.resize(d,(w//4,h//4)); k=max(3,w//110)|1; d=cv2.dilate(d,np.ones((k,k))); return cv2.GaussianBlur(d,(0,0),w/4/34)
def paint(n,W,H,c=(.5,.5),z=1.,sh=(0,0),roll=0.,dz=0.):
    """One moment of a painting: centre, zoom, camera shift in pixels, dolly by depth."""
    s=img(n); d=dep(n); h,w=s.shape[:2]; k=min(w/W,h/H)/z; q=4
    X,Y=np.meshgrid(np.arange(0,W+q,q,np.float32)-W/2,np.arange(0,H+q,q,np.float32)-H/2)
    cr,sr=math.cos(roll),math.sin(roll); a=(X*cr-Y*sr)*k; b=(X*sr+Y*cr)*k
    hw,hh=W/2*k,H/2*k; cx=min(max(c[0]*w,hw),w-hw); cy=min(max(c[1]*h,hh),h-hh)
    mx=a+cx; my=b+cy
    for _ in range(2):
        D=cv2.remap(d,(mx/4).astype(np.float32),(my/4).astype(np.float32),1,borderMode=cv2.BORDER_REPLICATE)-.45
        g=1-D*dz; mx=a*g+cx-D*sh[0]*k; my=b*g+cy-D*sh[1]*k
    mx=cv2.resize(mx.astype(np.float32),None,fx=q,fy=q,interpolation=1)[:H,:W]; my=cv2.resize(my.astype(np.float32),None,fx=q,fy=q,interpolation=1)[:H,:W]
    return cv2.remap(s,mx,my,cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT)
class Clip:
    def __init__(s,n): s.c=cv2.VideoCapture(P+'film/'+n+'.mp4'); s.n=int(s.c.get(7)); s.i=-1; s.f=None; assert s.n>0,n
    def at(s,t):
        i=min(s.n-1,max(0,int(round(t*30))))
        if i!=s.i:
            if i<s.i or i>s.i+20: s.c.set(1,i); s.i=i-1
            while s.i<i:
                s.c.grab(); s.i+=1
            s.f=cv2.cvtColor(s.c.retrieve()[1],cv2.COLOR_BGR2RGB)
        return s.f
@functools.lru_cache(30)
def clip(n): return Clip(n)
def fit(f,W,H,c=(.5,.5),z=1.,sh=(0,0)):
    h,w=f.shape[:2]; k=min(w/W,h/H)/z; hw,hh=W/2*k,H/2*k
    cx=min(max(c[0]*w+sh[0]*k,hw),w-hw); cy=min(max(c[1]*h+sh[1]*k,hh),h-hh)
    return cv2.warpAffine(f,np.float32([[k,0,cx-hw],[0,k,cy-hh]]),(W,H),flags=cv2.INTER_LINEAR|cv2.WARP_INVERSE_MAP,borderMode=cv2.BORDER_REFLECT)
def bright(f,g,add=0): return cv2.convertScaleAbs(f,alpha=g,beta=add)
def blur(f,s):
    h,w=f.shape[:2]; k=max(1,int(s/3)); m=cv2.resize(f,(w//k,h//k),interpolation=3); return cv2.resize(cv2.GaussianBlur(m,(0,0),max(.5,s/k)),(w,h))
def smear(f,dx,dy=0):
    n=int(max(abs(dx),abs(dy)))
    if n<3: return f
    K=np.zeros((n|1,n|1),np.float32); m=n//2; cv2.line(K,(int(m-dx/2),int(m-dy/2)),(int(m+dx/2),int(m+dy/2)),1); K/=K.sum(); return cv2.filter2D(f,-1,K)
_e={}
def embers(f,t,n=70,seed=1,power=1.,tint=(255,150,50)):
    H,W=f.shape[:2]; h,w=H//2,W//2; k=(seed,n)
    if k not in _e: _e[k]=np.random.RandomState(seed).rand(n,7)
    L=np.zeros((h,w,3),np.uint8)
    for a in _e[k]:
        life=(a[0]+t*(.10+.22*a[1]))%1; y=h*(1.08-1.2*life); x=w*(a[2]+.05*math.sin(t*(1+2*a[3])+a[4]*6)+.10*life*(a[5]-.4)); x=x%w
        r=1+3.4*a[6]**3; v=math.sin(math.pi*life)**.5*(.55+.45*math.sin(t*9*a[3]+a[4]*9))*power
        cv2.circle(L,(int(x*8),int(y*8)),int(r*8),tuple(int(max(0,c*v)) for c in tint),-1,cv2.LINE_AA,3)
    g=cv2.GaussianBlur(L,(0,0),1.); g=cv2.add(g,cv2.convertScaleAbs(cv2.GaussianBlur(L,(0,0),7),alpha=2.2)); return cv2.add(f,cv2.resize(g,(W,H)))
@functools.lru_cache(2)
def smoke():
    r=np.random.RandomState(4); a=np.zeros((512,1024),np.float32)
    for o in range(1,7):
        n=r.rand(2**o,2**(o+1)).astype(np.float32); n=np.concatenate([n,n[:,:1]],1); a+=cv2.resize(n,(1024,512),interpolation=2)/2**(o*.8)
    a=(a-a.min())/(a.max()-a.min()); return np.clip((a-.42)*2.3,0,1)
def haze(f,t,power=.25,tint=(255,205,150)):
    H,W=f.shape[:2]; s=smoke(); h,w=H//6,W//6
    x=(np.arange(w)*1.2+t*26).astype(int)%1024; y=np.linspace(60,430,h).astype(int); a=s[y][:,x]*np.linspace(.15,1,h)[:,None]*power
    a=cv2.resize(a.astype(np.float32),(W,H))[...,None]; return (f*(1-a)+np.float32(tint)*a*.8).astype(np.uint8)
@functools.lru_cache(8)
def vig(W,H,p):
    X,Y=np.meshgrid(np.linspace(-1,1,W),np.linspace(-1,1,H)); r=np.sqrt(X*X*.8+Y*Y*.8); return (1-p*np.clip(r-.45,0,1)**1.5)[...,None].astype(np.float32)
_lut=None
def grade(f,t,vp=.72,sat=1.08,grain=5):
    global _lut
    if _lut is None:
        x=np.arange(256)/255; c=np.clip(x+.10*np.sin((x-.5)*2*np.pi)*.5+.0,0,1)
        _lut=np.stack([np.clip(c*1.03,0,1),np.clip(c*.995,0,1),np.clip(c*.93+.030*(1-x)**2,0,1)],-1); _lut=(_lut*255).astype(np.uint8)[None]
    H,W=f.shape[:2]; s=cv2.resize(f,(W//4,H//4),interpolation=3); s=cv2.GaussianBlur(cv2.subtract(s,(165,165,165,0)),(0,0),9)
    f=cv2.add(f,cv2.convertScaleAbs(cv2.resize(s,(W,H)),alpha=.6)); f=cv2.LUT(f,_lut)
    o=f.astype(np.float32); v=vig(W,H,vp); o*=v; o[...,1:2]*=.90+.10*v; o[...,2:3]*=.94+.06*v
    if sat!=1: m=o.mean(2,keepdims=True); o=m+(o-m)*sat
    if grain:
        r=np.random.RandomState(int(t*30)&63); g=r.randn(H//2,W//2).astype(np.float32); o+=cv2.resize(g,(W,H))[...,None]*grain*.7
    return np.clip(o,0,255).astype(np.uint8)
def rgbsplit(f,k):
    k=int(k)
    if k<1: return f
    o=f.copy(); o[:,k:,0]=f[:,:-k,0]; o[:,:-k,2]=f[:,k:,2]; return o
# ---------------------------------------------------------------- words
GOLD=[(255,246,205),(255,205,92),(214,128,28),(255,214,120)]; RED=[(255,190,160),(255,84,48),(170,16,14),(255,110,70)]; WHITE=[(255,255,255),(246,238,224),(214,198,172),(255,255,255)]
@functools.lru_cache(400)
def word(t,size,pal='w',fk='t'):
    f=font(fk,size); b=f.getbbox(t,direction='rtl',language='fa'); p=int(size*.42); w,h=b[2]-b[0]+2*p,int(size*1.55)+2*p; st=max(3,int(size*.075))
    base=int(p+size*1.02); xy=(p-b[0],base)
    m=Image.new('L',(w,h)); ImageDraw.Draw(m).text(xy,t,255,f,anchor='ls',direction='rtl',language='fa')
    o=Image.new('L',(w,h)); ImageDraw.Draw(o).text(xy,t,255,f,anchor='ls',direction='rtl',language='fa',stroke_width=st)
    P4={'g':GOLD,'r':RED,'w':WHITE}[pal]; y=np.linspace(0,1,h)[:,None]; a0,a1=(base-size*.72)/h,(base+size*.25)/h; u=np.clip((y-a0)/(a1-a0),0,1)
    col=np.stack([np.interp(u[:,0],[0,.45,.62,1],[c[i] for c in P4]) for i in range(3)],-1)[:,None].repeat(w,1)
    A=np.asarray(m,np.float32)/255; O=np.asarray(o,np.float32)/255; sh=cv2.GaussianBlur(np.roll(O,int(size*.05),0),(0,0),size*.10)
    # a lit upper edge
    e=np.clip(A-np.roll(A,max(1,int(size*.022)),0),0,1)[...,None]; col=col*(1-e)+255*e
    al=np.maximum(O,sh*.75); rgb=col*A[...,None]+np.array([26,10,4])*(1-A[...,None])
    return np.dstack([rgb,al*255]).astype(np.float32),p
def put(f,s,cx,cy,sc=1.,a=1.,bl=0,ang=0):
    if a<=.01 or sc<=.02: return f
    h,w=s.shape[:2]
    if sc!=1 or ang:
        M=cv2.getRotationMatrix2D((w/2,h/2),ang,sc); W2,H2=int(w*sc)+4+int(abs(ang)*6),int(h*sc)+4+int(abs(ang)*w/50); M[0,2]+=W2/2-w/2; M[1,2]+=H2/2-h/2
        s=cv2.warpAffine(s,M,(W2,H2),flags=3 if sc<.6 else 1); h,w=s.shape[:2]
    if bl>1: s=cv2.GaussianBlur(s,(0,0),bl)
    x,y=int(cx-w/2),int(cy-h/2); H,W=f.shape[:2]; x0,y0,x1,y1=max(0,x),max(0,y),min(W,x+w),min(H,y+h)
    if x1<=x0 or y1<=y0: return f
    q=s[y0-y:y1-y,x0-x:x1-x]; al=q[...,3:]/255*a; r=f[y0:y1,x0:x1]; f[y0:y1,x0:x1]=(r*(1-al)+q[...,:3]*al).astype(np.uint8); return f
def times(i): return json.load(open(P+f'vo/{i}.w'))
class Cap:
    """Words land one by one with the voice. '*' gold, '!' red, '|' new line."""
    def __init__(s,text,at,vo=None,size=120,cx=540,cy=1400,end=None,every=.22,maxw=960,lead=1.12,fk='t'):
        T=text.split(); w=[x for x in T if x!='|']; s.L=[[]]; s.end=end
        ts=[a[1] for a in times(vo)] if vo else [i*every for i in range(len(w))]
        if len(ts)!=len(w): ts=list(np.interp(np.linspace(0,1,len(w)),np.linspace(0,1,len(ts)),ts))
        k=0
        for x in T:
            if x=='|': s.L.append([]); continue
            pal='g' if x[0]=='*' else 'r' if x[0]=='!' else 'w'; b=x.lstrip('*!'); s.L[-1].append((b,pal,at+ts[k]-.05)); k+=1
        s.big=[]
        for l in s.L:
            sz=size
            while True:
                S=[word(b,int(sz),p,fk) for b,p,_ in l]; g=sz*.22; tw=sum(a.shape[1]-2*pd for a,pd in S)+g*(len(S)-1)
                if tw<=maxw: break
                sz*=.94
            x=cx+tw/2; row=[]
            for (a,pd),(b,p,t) in zip(S,l):
                ww=a.shape[1]-2*pd; row.append((a,x-ww/2,t)); x-=ww+g
            s.big.append((row,sz))
        tot=sum(z*lead for _,z in s.big); y=cy-tot/2; s.items=[]
        for row,z in s.big:
            s.items+=[(a,x,y+z*lead/2,t) for a,x,t in row]; y+=z*lead
    def draw(s,f,t):
        o=1.
        if s.end is not None: o=1-sm(s.end-.16,s.end,t)
        for a,x,y,ti in s.items:
            k=t-ti
            if k<0 or o<=0: continue
            sc=1+.75*math.exp(-k*17)*math.cos(k*20)+.0*k; f=put(f,a,x,y-(1-o)*30,sc,min(1,k*14)*o,max(0,(5-k*60)))
        return f
def quake(t,hits,amp=22):
    x=y=0
    for h in hits:
        k=t-h
        if 0<=k<.6: e=amp*math.exp(-k*8); x+=e*math.sin(k*71+h); y+=e*math.cos(k*83+h*2)
    return x,y
def flash(f,t,h,c=(255,236,200),l=.22,p=.9):
    k=t-h
    if k<0 or k>l: return f
    a=p*(1-k/l)**2; return cv2.addWeighted(f,1-a,np.full_like(f,c),a,0)
def dark(f,a): return f if a<=0 else bright(f,max(0,1-a))
# ---------------------------------------------------------------- phone
@functools.lru_cache(3)
def bezel(w,h,r=70,b=20):
    q=2; o=Image.new('L',((w+2*b)*q,(h+2*b)*q)); ImageDraw.Draw(o).rounded_rectangle((0,0,o.width-1,o.height-1),(r+b)*q,255); o=o.resize((w+2*b,h+2*b),1)
    i=Image.new('L',(w*q,h*q)); ImageDraw.Draw(i).rounded_rectangle((0,0,w*q-1,h*q-1),r*q,255); i=i.resize((w,h),1)
    return np.asarray(o,np.float32)/255,np.asarray(i,np.float32)[...,None]/255
def phone(f,scr,cx,cy,h,yaw=0.,roll=0.,a=1.,shine=None):
    """The game on a phone standing in the room."""
    sw,shh=760,int(760*scr.shape[0]/scr.shape[1]); b=20; O,I=bezel(sw,shh,64,b); s=bright(cv2.resize(scr,(sw,shh),interpolation=3),1.14)
    B=np.zeros((shh+2*b,sw+2*b,4),np.float32); e=np.minimum(1,cv2.GaussianBlur(1-O,(0,0),4)*3)[...,None]; B[...,:3]=np.float32([22,19,18])*(1-e)+np.float32([190,160,110])*e; B[...,3]=O*255
    R=B[b:-b,b:-b]; R[...,:3]=R[...,:3]*(1-I)+s*I
    if shine is not None:
        X=np.arange(sw)[None,:]+np.arange(shh)[:,None]*.45; g=np.exp(-((X-shine*(sw*2.6)+300)/90)**2)*46; R[...,:3]+=g[...,None]*I
    bh,bw=B.shape[:2]; k=h/bh; hw,hh=bw*k/2,h/2; pts=[]
    for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1)):
        x,y,zz=sx*hw*math.cos(yaw),sy*hh,sx*hw*math.sin(yaw); p=1/(1+zz/(h*1.7)); x*=p; y*=p; pts.append((cx+x*math.cos(roll)-y*math.sin(roll),cy+x*math.sin(roll)+y*math.cos(roll)))
    H,W=f.shape[:2]; M=cv2.getPerspectiveTransform(np.float32([(0,0),(bw,0),(bw,bh),(0,bh)]),np.float32(pts)); w=cv2.warpPerspective(B,M,(W,H),flags=cv2.INTER_AREA if k<.7 else 1)
    al=w[...,3]/255*a; sd=cv2.resize(cv2.GaussianBlur(cv2.resize(np.roll(al,int(h*.02),0),(W//8,H//8)),(0,0),h/110),(W,H))[...,None]*.7
    o=f*(1-sd); al=al[...,None]; return np.clip(o*(1-al)+w[...,:3]*al,0,255).astype(np.uint8)
@functools.lru_cache(40)
def sprite(n,h,rim=1):
    im=Image.open(P+n).convert('RGBA'); im=im.resize((int(im.width*h/im.height),int(h)),1); o=np.asarray(im,np.float32).copy(); A=o[...,3]/255
    if rim:
        e=np.clip(A-cv2.GaussianBlur(np.roll(np.roll(A,6,1),8,0),(0,0),7),0,1)[...,None]*2.2; o[...,:3]=np.clip(o[...,:3]*1.12+e*np.float32([255,190,110])*.6,0,255)
    return o
def chip(t,size=52,bg=(120,14,10),fg=(255,236,200),fk='b'):
    f=font(fk,size); b=f.getbbox(t,direction='rtl'); w,h=b[2]-b[0]+int(size*1.5),int(size*2.0); q=Image.new('RGBA',(w+40,h+40)); d=ImageDraw.Draw(q)
    s=Image.new('L',q.size); ImageDraw.Draw(s).rounded_rectangle((20,26,w+20,h+26),h//4,170); q.putalpha(s.filter(ImageFilter.GaussianBlur(8)))
    g=Image.new('RGBA',q.size); d=ImageDraw.Draw(g); d.rounded_rectangle((20,20,w+20,h+20),h//4,(222,164,72,255)); d.rounded_rectangle((24,24,w+16,h+16),h//4-3,tuple(int(c*.45) for c in bg)+(255,)); d.rounded_rectangle((27,27,w+13,h//2+22),h//4-5,bg+(255,))
    d.text((20+w/2,20+h/2),t,fg,f,anchor='mm',direction='rtl'); return np.asarray(Image.alpha_composite(q,g),np.float32)
@functools.lru_cache(6)
def icon(s):
    im=Image.fromarray(img('brand_icon')).resize((s,s),1).convert('RGBA'); m=Image.new('L',(s*2,s*2)); ImageDraw.Draw(m).rounded_rectangle((0,0,2*s-1,2*s-1),int(s*.44),255); im.putalpha(m.resize((s,s),1))
    o=Image.new('RGBA',(s+120,s+120)); g=Image.new('L',o.size); ImageDraw.Draw(g).rounded_rectangle((60,70,s+60,s+70),int(s*.22),200); o.putalpha(g.filter(ImageFilter.GaussianBlur(22))); o.alpha_composite(im,(60,60)); d=ImageDraw.Draw(o); d.rounded_rectangle((60,60,s+59,s+59),int(s*.22),outline=(240,190,96,255),width=5)
    return np.asarray(o,np.float32)
def rays(f,cx,cy,t,power=.5,R=900):
    H,W=f.shape[:2]; X,Y=np.meshgrid(np.arange(0,W,4,np.float32)-cx,np.arange(0,H,4,np.float32)-cy); r=np.sqrt(X*X+Y*Y); a=np.arctan2(Y,X)
    v=(.5+.5*np.sin(a*9+t*.5))*(.5+.5*np.sin(a*14-t*.8)); g=(v*.9+.35)*np.exp(-(r/R)**1.4*2.2)*(1-.85*np.exp(-r/130))*power
    return np.clip(f+cv2.resize(g.astype(np.float32),(W,H))[...,None]*np.float32([255,176,80]),0,255).astype(np.uint8)
def endcard(W,H,t,bg='places_arena_5',sub='رایگان بازی کن',line='مدرسه‌ات را بساز. رُم منتظر است.'):
    """t from the start of the card."""
    f=blur(paint(bg,W,H,(.5,.12),1.25+.03*t,(0,0)),7); f=bright(f,.42); tall=H>W
    f=embers(haze(f,t,.2),t,110,9); cx=W/2; 
    if tall: iy,ty,by,s,ts=H*.32,H*.52,H*.72,430,250
    else: iy,ty,by,s,ts=H*.25,H*.545,H*.86,320,215
    f=rays(f,cx,iy,t,.62*sm(0,.4,t),H*.55)
    f=put(f,icon(s),cx,iy,back(t/.45),min(1,t*6),0)
    w1,_=word('سوگند شن',ts,'g'); k=t-.28
    if k>0: f=put(f,w1,cx,ty,1+.5*math.exp(-k*12)*math.cos(k*14),min(1,k*9),max(0,6-k*40))
    k=t-.6
    if k>0:
        l,_=word(line,58 if tall else 54,'w','m'); f=put(f,l,cx,ty+ts*(.82 if tall else .80),1,min(1,k*4))
    k=t-.85
    if k>0:
        b=chip(sub,78 if tall else 70,(206,96,14),(255,250,236)); p=1+.035*math.sin(t*5.5); f=put(f,b,cx,by,back(k/.35)*p,min(1,k*8))
    return f
# ---------------------------------------------------------------- render and sound
def render(frame,dur,W,H,name,proc=4,only=None):
    n=int(round(dur*FPS)); from multiprocessing import Process
    if only is not None:
        L=[Image.fromarray(frame(t)) for t in only]; k=.36 if W>H else .30; L=[i.resize((int(W*k),int(H*k)),1) for i in L]; c=max(1,min(len(L),2400//L[0].width)); o=Image.new('RGB',(c*(L[0].width+6),((len(L)+c-1)//c)*(L[0].height+6)))
        for i,x in enumerate(L): o.paste(x,(i%c*(x.width+6),i//c*(x.height+6)))
        o.save(P+f'out/{name}_sheet.png'); return
    def go(a,b,i):
        p=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-c:v','libx264','-preset','veryfast','-crf','10','-pix_fmt','yuv420p',P+f'out/{name}_{i}.mp4'],stdin=subprocess.PIPE)
        for j in range(a,b): p.stdin.write(frame(j/FPS).tobytes())
        p.stdin.close(); p.wait()
    e=[n*i//proc for i in range(proc+1)]; Q=[Process(target=go,args=(e[i],e[i+1],i)) for i in range(proc)]; [q.start() for q in Q]; [q.join() for q in Q]
    open(P+f'out/{name}.txt','w').write(''.join(f"file '{name}_{i}.mp4'\n" for i in range(proc)))
def wav(p,sr=48000):
    o=subprocess.run(['ffmpeg','-loglevel','error','-i',p,'-f','f32le','-ac','2','-ar',str(sr),'-'],capture_output=True).stdout; return np.frombuffer(o,np.float32).reshape(-1,2).copy()
def path(n):
    n={'shield':'shield_1'}.get(n,n)
    for q in (P+f'vo/{n}_brian.mp3',P+f'vo/{n}_callum.mp3',P+f'fx/{n}.mp3',P+f'fx/{n}.wav',G+f'audio/sfx/{n}.ogg',G+f'audio/sfx/{n}.wav',G+f'audio/music/{n}.ogg'):
        if os.path.exists(q): return q
    raise SystemExit('no sound '+n)
SR=48000
def taiko(v=1.,f0=62,l=1.1,seed=0):
    t=np.arange(int(SR*l))/SR; r=np.random.RandomState(seed); ph=2*np.pi*(f0*t+(f0*1.6)*(1-np.exp(-t*22))/22); b=np.sin(ph)*np.exp(-t*4.6)+.45*np.sin(ph*1.52)*np.exp(-t*9)
    n=r.randn(len(t)); n=np.convolve(n,np.ones(9)/9,'same')*np.exp(-t*55)*1.6; x=np.tanh((b+n)*1.5)*.8*v; return np.stack([x,np.roll(x,90)],-1).astype(np.float32)
def boom(v=1.):
    t=np.arange(int(SR*2.6))/SR; x=np.sin(2*np.pi*(38*t+30*(1-np.exp(-t*9))/9))*np.exp(-t*1.9)*np.minimum(1,t*400); r=np.random.RandomState(3).randn(len(t)); r=np.convolve(r,np.ones(60)/60,'same')*np.exp(-t*3)*2.2; x=np.tanh((x+r)*1.6)*.85*v; return np.stack([x,x],-1).astype(np.float32)
def whoosh(l=.5,v=.5,seed=1):
    n=int(SR*l); t=np.linspace(0,1,n); r=np.random.RandomState(seed).randn(n,2); k=16; r=np.stack([np.convolve(r[:,i],np.ones(k)/k,'same') for i in (0,1)],-1); e=np.sin(np.pi*t**1.6)**3; pan=np.stack([1-t*.7,.3+t*.7],-1); return (r*e[:,None]*pan*v*2.2).astype(np.float32)
def mix(dur,ev,vo,music,name,mp='',maxrate='6500k'):
    """ev: (time, sound, volume); vo: (time, id); music: (time, name, from, to, volume)."""
    n=int(dur*SR); M=np.zeros((n,2),np.float32); X=M.copy(); V=M.copy()
    def add(B,a,t,v=1.):
        i=int(t*SR)
        if i<0: a=a[-i:]; i=0
        a=a[:n-i]; B[i:i+len(a)]+=a*v
    for t,m,a,b,v in music:
        w=wav(path(m))[int(a*SR):int(b*SR)]; k=int(.05*SR); w[:k]*=np.linspace(0,1,k)[:,None]; k=min(len(w),int(.35*SR)); w[-k:]*=np.linspace(1,0,k)[:,None]; rms=np.sqrt((w**2).mean())+1e-6; add(M,w*(.20/rms),t,v)
    for t,s,v in ev:
        if s=='taiko': a=taiko(1,60)
        elif s=='tom': a=taiko(1,92,.6,2)
        elif s=='boom': a=boom()
        elif s=='whoosh': a=whoosh()
        else: a=wav(path(s)); a=a/(np.abs(a).max()+1e-6)*.7
        add(X,a,t,v*.78)
    for t,i in vo:
        a=wav(path(i)); a/=np.abs(a).max()+1e-6; a=np.tanh(a*2.1)*.80
        r=np.random.RandomState(8); d=np.exp(-np.arange(int(.7*SR))/SR*7.5); ir=r.randn(len(d))*d; ir/=np.sqrt((ir**2).sum()); N=len(a)+len(ir); w=np.fft.irfft(np.fft.rfft(a.mean(1),N)*np.fft.rfft(ir,N),N); w=np.stack([w,np.roll(w,500)],-1)
        o=np.zeros((N,2),np.float32); o[:len(a)]=a; add(V,o+w.astype(np.float32)*.10,t)
    e=np.abs(V).max(1); k=int(.03*SR); m=len(e)//k; q=e[:m*k].reshape(m,k).max(1); 
    for i in range(1,m): q[i]=max(q[i],q[i-1]*.90)
    q=np.clip(q/.25,0,1); q=np.interp(np.arange(n),np.arange(m)*k,np.convolve(q,np.ones(5)/5,'same')); duck=(1-.62*q)[:,None]
    o=M*duck+X*(1-.35*q)[:,None]+V; o[-int(.4*SR):]*=np.linspace(1,0,int(.4*SR))[:,None]; o=np.tanh(o*1.1)
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','f32le','-ac','2','-ar',str(SR),'-i','-','-af','loudnorm=I=-14:TP=-1.2:LRA=9','-ar','48000',P+f'out/{name}.wav'],input=o.astype(np.float32).tobytes())
    if os.path.exists(P+f'out/{name}.txt') and mp:
        subprocess.run(['ffmpeg','-y','-loglevel','error','-f','concat','-i',P+f'out/{name}.txt','-i',P+f'out/{name}.wav','-c:v','libx264','-preset','medium','-crf','20','-maxrate',maxrate,'-bufsize','13M','-pix_fmt','yuv420p','-profile:v','high','-g','60','-c:a','aac','-b:a','192k','-movflags','+faststart','-shortest',P+f'out/{mp}.mp4'])
def film(n,t,W,H,c=(.5,.5),z=1.,sh=(0,0),lo=None):
    if not os.path.exists(P+'film/'+n+'.mp4'):
        print('missing',n); n='cine_lion1_'+n[-1]; t=1+t%2
    lo=lo or 1.08 if n[:3]=='hud' else lo or (.97 if '_f_' in n and 'poor' not in n else .90); return bright(fit(clip(n).at(t),W,H,c,z,sh),lo,-5)
@functools.lru_cache(30)
def item(n,h):
    im=Image.open(G+'art/items/'+n+'.webp').convert('RGBA'); im=im.crop(im.getbbox()); k=h/max(im.size); im=im.resize((int(im.width*k),int(im.height*k)),1); o=Image.new('RGBA',(im.width+80,im.height+80)); o.paste(im,(40,40)); a=np.asarray(o,np.float32).copy()
    A=a[...,3]; s=cv2.GaussianBlur(np.roll(A,14,0),(0,0),14)*.7; al=np.maximum(A,s); a[...,:3]*=(A/np.maximum(al,1))[...,None]; a[...,3]=al; return a
class Edit:
    """Scenes one after another: (start, picture(u,t), way in). Hits shake, split colours and flash."""
    def __init__(s,W,H,scenes,caps,hits,flashes,end,embern=70,hz=.18): s.__dict__.update(W=W,H=H,S=scenes,C=caps,hits=hits,fl=flashes,end=end,n=embern,hz=hz)
    def __call__(s,t):
        i=max(j for j,x in enumerate(s.S) if x[0]<=t+1e-6); a,fn,way=s.S[i]; u=t-a; W,H=s.W,s.H
        f=np.ascontiguousarray(fn(u,t))
        if way=='card': return flash(grade(f,t,.7,1.05),t,a,l=.35)
        if way=='whip': f=smear(f,190*math.exp(-u*20))
        if way=='up': f=smear(f,0,190*math.exp(-u*20))
        if way=='punch' and u<.3: k=1+.16*math.exp(-u*16); f=fit(f,W,H,(.5,.5),k)
        if way=='dip': f=dark(f,1-sm(0,.4,u))
        x,y=quake(t,s.hits,16)
        if abs(x)+abs(y)>.6: f=fit(f,W,H,(.5,.5),1.03,(x,y))
        f=embers(haze(f,t,s.hz,(220,175,130)),t,s.n,3,.9); f=grade(f,t)
        f=rgbsplit(f,sum(13*math.exp(-(t-h)*14) for h in s.hits if 0<=t-h<.4))
        for h in s.fl: f=flash(f,t,h,l=.18,p=.65)
        for c in s.C: f=c.draw(f,t)
        nx=s.S[i+1][0] if i+1<len(s.S) else 1e9
        return dark(f,sm(s.end-.1,s.end,t)*.5) if nx==s.end else f
def go(fr,D,W,H,name,only,ev,vo,mus,mp):
    import sys; a=sys.argv[1]
    if a=='s': return render(fr,D,W,H,name,only=only)
    if a=='v': render(fr,D,W,H,name)
    mix(D,ev,vo,mus,name,mp)
