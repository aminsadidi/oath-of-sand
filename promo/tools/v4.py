"""کدام را می‌فرستی؟ three fighters, three characters, one choice."""
import sys; from kit import *
W,H=1920,1080; D=24.4
VO=[(.25,'d1'),(2.2,'d2'),(7.9,'d3'),(12.6,'d4'),(17.5,'d5'),(21.2,'c5')]
WHO=['briton_fury','syrian_veteran','roman_rookie']; S=[(2.0,7.7),(7.7,12.4),(12.4,17.3)]
TR=[('خون‌خوار',(150,20,14)),('رهبر',(160,104,18)),('ترسو',(40,78,120))]
C=[Cap('یکی را *انتخاب *کن',.25,'d1',210,960,880,1.95,maxw=1600)]
R=dict(cx=520,maxw=900,size=128)
C+=[Cap('این یکی | !محکم‌تر از !همه می‌زند.',2.2,'d2',cy=520,end=7.62,**R)] if 0 else []
def cap(txt,at,ws,cy,end,size=140):
    """words with their own times, on the left half"""
    c=Cap(txt,0,None,size,500,cy,end,maxw=900); T=[at+w[1]-.05 for w in ws]; c.items=[(a,x,y,T[min(i,len(T)-1)]) for i,(a,x,y,_) in enumerate(c.items)]; return c
a,b,c=times('d2'),times('d3'),times('d4')
C+=[cap('این یکی | !محکم‌تر از !همه می‌زند',2.2,a[:6],430,7.6),cap('ولی *تسلیم سرش | نمی‌شود',2.2,a[6:],800,7.6,124),
    cap('این یکی | *رهبر است',7.9,b[:4],430,12.3,160),cap('مرگش تیم را | !می‌شکند',7.9,b[4:],800,12.3,130),
    cap('این یکی | زود !تسلیم می‌شود',12.6,c[:5],430,17.2),cap('ولی *گرفتنش | سخت است',12.6,c[5:],800,17.2,130)]
C+=[Cap('کدام را به !میدان *می‌فرستی؟',17.5,'d5',150,960,905,19.55,maxw=1700)]
hits=[.0,2.0,3.3,7.7,8.6,9.85,12.4,13.55,17.3,19.6]; E0=20.9
@functools.lru_cache(8)
def tag(i): return chip(TR[i][0],70,TR[i][1])
def back_(t,z=1.1,x=0,b=.42): return bright(cv2.resize(blur(paint('places_arena_2',W//2,H//2,(.5+x,.30),z),5),(W,H)),b)
def three(f,t,t0,foc=None):
    for i,(x,h) in enumerate([(1530,860),(390,860),(960,960)]):
        k=t-t0-[.10,.20,.0][i]
        if k<0: continue
        s=sprite('cut/faces_'+WHO[[0,2,1][i]]+'.png',h); f=put(f,s,x+(1-back(k/.4))*(300 if x>960 else -300 if x<960 else 0),H-h/2+30+(1-sm(0,.3,k))*180-6*math.sin(t*1.7+i),1+.015*math.sin(t*2+i),min(1,k*7))
    return f
def frame(t):
    q=quake(t,hits)
    if t<2.0: f=three(back_(t,1.15+.05*t),t,-.35)
    elif t<17.3:
        i=[j for j,(a,b) in enumerate(S) if a<=t<b][0]; a,b=S[i]; u=t-a; k=u/(b-a)
        f=back_(t,1.25+.12*k,.04*(k-.5),.46); col=[(255,70,40),(255,180,70),(90,150,230)][i]
        f=rays(f,1360,420,t,.42*sm(0,.5,u),760) if i==1 else f
        g=np.zeros((H//8,W//8,3),np.float32); cv2.circle(g,(1360//8,520//8),62,tuple(c*.42 for c in col),-1); f=cv2.add(f,cv2.resize(cv2.GaussianBlur(g,(0,0),22),(W,H)).clip(0,255).astype(np.uint8))
        s=sprite('cut/faces_'+WHO[i]+'.png',1160); e=back(u/.42)
        f=put(f,s,1370+(1-e)*620+q[0]+14*(k-.5),H-1160/2+70+q[1]-5*math.sin(t*2),1+.05*k,min(1,u*8))
        w=t-a-.55
        if w>0: f=put(f,tag(i),1370,960,back(w/.3),min(1,w*8),0,-3)
        f=smear(f,170*math.exp(-u*20))
    elif t<19.6:
        u=t-17.3; f=three(back_(t,1.15+.04*u),t,17.3-.1)
        n=int((t-17.6)*7)%3 if 17.6<t<19.2 else 2
        x=[1530,960,390][n]; m=np.full((H//8,W//8),.42,np.float32); cv2.ellipse(m,(x//8,70),(40,80),0,0,360,1.12,-1); m=cv2.resize(cv2.GaussianBlur(m,(0,0),9),(W,H))[...,None]; f=np.clip(f*m,0,255).astype(np.uint8)
    elif t<E0:
        u=t-19.6
        try: f=film('cine_f_five_W',6.6+u*1.6,W,H,(.5,.5),1.05,q)
        except AssertionError: f=paint('events_brothers',W,H,(.5,.5),1.1+.1*u)
    else: return flash(grade(endcard(W,H,t-E0,line='هر گلادیاتور، یک اخلاق. هر اخلاق، یک خطر.'),t,.7,1.05),t,E0,l=.35)
    f=embers(haze(f,t,.2,(220,170,120)),t,80,5); f=grade(f,t); f=rgbsplit(f,sum(12*math.exp(-(t-h)*14) for h in hits if 0<=t-h<.4))
    for h in (17.3,19.6): f=flash(f,t,h,l=.2,p=.75)
    if t<.2: f=flash(f,t,0,l=.2,p=.3)
    for c in C: f=c.draw(f,t)
    return f
if __name__=='__main__':
    a=sys.argv[1]
    if a=='s': render(frame,D,W,H,'v4',only=[.1,1.6,2.1,3.6,7,8.8,11.8,13.6,16.8,18.2,19.3,20.3,23.8])
    else:
        if a=='v': render(frame,D,W,H,'v4')
        ev=[(0,'boom',.9),(.6,'tom',.6),(1.7,'whoosh',.8),(2.0,'boom',.8),(3.3,'taiko',.8),(4.55,'clash_1',.6),(5.6,'taiko',.5),(7.4,'whoosh',.8),(7.7,'taiko',1),(8.6,'shield',.6),(9.85,'boom',.7),(12.1,'whoosh',.8),(12.4,'taiko',1),(13.55,'taiko',.6),(15.3,'whoosh',.5),(16.3,'riser',.8),(17.3,'boom',.9)]
        ev+=[(17.6+i/7,'tom',.22+.03*i) for i in range(12)]+[(19.6,'boom',1),(19.6,'clash_2',.9),(20.1,'clash_3',.8),(20.5,'hit_2',.8),(E0,'boom',1),(E0,'cheer',.5)]
        mix(D,ev,VO,[(0,'battle',2,2+D,.95)],'v4','v4_kodam')
