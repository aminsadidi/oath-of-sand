"""کیسه‌ی سناتور: a man in the dark offers gold for a lost fight."""
import sys; from kit import *
W,H=1920,1080; D=21.6
VO=[(.35,'b1'),(4.05,'b2'),(8.1,'b3'),(12.4,'b4'),(17.6,'b5')]
C=[Cap('امروز !بباز. | این کیسه مالِ *توست.',.35,'b1',170,960,800,3.85,maxw=1500),
   Cap('اگر *ببری | !دو !برابرش را پس می‌گیرم.',4.05,'b2',150,960,820,7.85,maxw=1600),
   Cap('هر تصمیمِ تو | یک روز *برمی‌گردد.',12.4,'b4',170,960,560,15.9,maxw=1500)]
hits=[.95,1.95,4.05,5.8,8.1,11.1,12.4,14.1,16.6]
S0,S1,S2,S3,S4,S5=0,3.95,7.95,11.1,12.3,16.6
card=None
def choice(f,t):
    """The two real answers of the event."""
    k=t-8.15; a=min(1,max(0,k*5))
    pick=t>10.35; sh=quake(t,[10.35],10)
    for i,(x,tx,bg,at) in enumerate([(1330,'قبول می‌کنم',(150,24,16),8.2),(590,'کیسه را پس می‌دهم',(40,92,44),9.45)]):
        q=t-at
        if q<0: continue
        hov=1+.045*math.sin(t*9+i*3.1)*(t<10.35)
        f=put(f,_chip(tx,bg),x+sh[0],850+sh[1],back(q/.3)*hov,min(1,q*8)*(1-.0*pick))
    return f
@functools.lru_cache(4)
def _chip(t,bg): return chip(t,84,bg)
def frame(t):
    q=quake(t,hits)
    if t<S1:
        k=t/S1; f=paint('events_bribe',W,H,(.27+.03*k,.50),1.95-.25*sm(0,1,k),(70-140*k+q[0],q[1]),0,.10); f=dark(f,.9*(1-sm(0,.35,t)))
    elif t<S2:
        k=(t-S1)/(S2-S1); u=t-S1; f=paint('events_bribe',W,H,(.72-.03*k,.42),1.55+.45*k,(-50+100*k+q[0],q[1]),0,.10); f=smear(f,150*math.exp(-u*18))
    elif t<S3:
        k=(t-S2)/(S3-S2); u=t-S2; f=paint('events_bribe',W,H,(.5,.45),1.04+.16*k,(60*math.sin(k*2)+q[0],q[1]),0,.14)
        p=.5+.5*math.sin(t*2*math.pi*1.15)**8; f=bright(f,.80+.12*p)
        l,_=word('قبول می‌کنی؟',176,'g'); x=t-8.15
        f=put(f,l,610,190,1+.7*math.exp(-x*14)*math.cos(x*16),min(1,max(0,x*9)))
        f=choice(f,t)
    elif t<S4:
        # quick looks at the price of it
        u=(t-S3)/(S4-S3)*3; i=min(2,int(u)); k=u-i
        f=film('cine_f_night_W',[2.9,5.0,6.9][i]+k*.55,W,H,(.5,.5),1.06+.1*k); f=smear(f,90*math.exp(-k*9)); f=rgbsplit(f,9*math.exp(-k*6))
    elif t<S5:
        k=(t-S4)/(S5-S4); f=paint('events_mourning',W,H,(.5,.50),1.35-.28*sm(0,1,k),(80-160*k+q[0],q[1]),0,.16); f=bright(f,.72)
    else:
        f=grade(endcard(W,H,t-S5,sub='رایگان بازی کن',line='نوبتِ توست، ارباب.'),t,.7,1.05); return flash(f,t,S5,l=.35)
    f=haze(f,t,.22,(210,170,130)); f=embers(f,t,60 if t<S4 else 100,3,.9)
    f=grade(f,t); f=rgbsplit(f,sum(14*math.exp(-(t-h)*14) for h in hits if 0<=t-h<.4))
    for h in (S3,S4): f=flash(f,t,h,l=.18,p=.7)
    for c in C: f=c.draw(f,t)
    return dark(f,sm(S5-.12,S5,t)*.6)
if __name__=='__main__':
    a=sys.argv[1]
    if a=='s': render(frame,D,W,H,'v2',only=[.6,1.9,3,5,7,8.6,9.8,11.3,11.7,12.1,14.5,15.5,17.2,18.6])
    else:
        if a=='v': render(frame,D,W,H,'v2')
        ev=[(0,'braam',.55),(.95,'taiko',.7),(1.95,'pouch',1.),(1.95,'taiko',.5),(3.8,'whoosh',.7),(4.05,'taiko',.7),(5.8,'boom',.7),(7.7,'whoosh',.6),(8.1,'boom',.6)]
        ev+=[(8.1+.87*i,'tom',.45+.05*i) for i in range(4)]+[(9.2,'riser',.8),(11.1,'boom',.9),(11.1,'whoosh',.8),(11.2,'clash_2',.8),(11.6,'hit_3',.8),(12.0,'clash_4',.8),(11.5,'taiko',.9),(11.9,'taiko',1.),(12.3,'boom',.8),(14.1,'taiko',.6),(15.2,'riser',.6),(16.6,'boom',1.),(16.6,'roar' if 0 else 'cheer',.45),(17.45,'taiko',.6)]
        mix(D,ev,VO,[(0,'home',0,12.3,.55),(12.3,'grand',0,D-12.3,.9)],'v2','v2_kise')
