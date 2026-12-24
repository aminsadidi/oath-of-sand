"""از مشت تا فولاد."""
from kit import *
W,H=1920,1080; D=24.4
A,B,C,T4,F,E0=0,3.5,7.4,9.9,15.4,19.6
VO=[(.25,'e1'),(B+.1,'e2'),(C+.1,'e3'),(T4+.1,'e4'),(E0+.3,'e5')]
def show(n,at,x,ang=0):
    def g(f,u):
        k=u-at
        if k<0: return f
        f=put(f,item(n,620),x,540+8*math.sin(u*2),(1+.9*math.exp(-k*13)*math.cos(k*12))*(1+.03*k),min(1,k*9),max(0,8-k*60),ang+2*math.sin(u)); return f
    return g
def things(u,t):
    f=bright(blur(paint('places_smithy',W,H,(.5,.6),1.2+.03*u),7),.48); f=rays(f,960,520,t,.4,900); f=show('cudgel',.75,1390,-12)(f,u); return show('helmet_open_t1',2.0,540,6)(f,u)
def tac(u,t):
    f=bright(blur(paint('places_arena_3',W,H,(.5,.4),1.2),8),.48); s=img('sh_tour2/2_tactics5.png'); return phone(f,s,1400,540+(1-back(min(1,u/.4)))*800,1030+16*u,-.24+.03*math.sin(u*1.4),.02,1,.05+u*.24)
SC=[(0,lambda u,t:film('cine_f_poor_W',3.5+u*1.25,W,H,(.5,.5),1.05),'punch'),(B,things,'whip'),(C,lambda u,t:bright(film('cine_line_W',.6+u*.4,W,H,(.5,.60),1.5),.35+.65*sm(1.15,1.3,u)),'dip'),(T4,tac,'whip'),
 (F,lambda u,t:film('cine_f_five_W',4.3+u*1.6,W,H,(.5,.5),1.05),'punch'),(F+1.0,lambda u,t:film('cine_f_fiveb_W',2.7+u*1.4,W,H,(.5,.5),1.05),'punch'),(F+2.1,lambda u,t:film('cine_f_night_W',4+u*1.3,W,H,(.5,.5),1.05),'punch'),(F+3.2,lambda u,t:film('cine_f_five_W',7.2+u*1.1,W,H,(.5,.5),1.1),'punch'),(E0,lambda u,t:endcard(W,H,u,'places_arena_4',line='از گودالِ خاکی تا کولوسئوم'),'card')]
CP=[Cap('اولش هیچ نداری. | فقط !مشت.',.25,'e1',170,960,810,B-.05,maxw=1500),Cap('بعد یک چوب. یک کلاهِ !زنگ‌زده.',B+.1,'e2',130,960,960,C-.05,maxw=1700),Cap('و بعد... *فولاد.',C+.1,'e3',230,960,850,T4-.05,maxw=1500),Cap('*پنج *نقشه‌ی نبرد. | هر کدام | یکی دیگر را | !می‌شکند.',T4+.1,'e4',150,620,540,F-.05,maxw=1050)]
hits=[0,2.5,B+.75,B+2.0,C+1.25,T4,F,F+1,F+2.1,F+3.2]; fr=Edit(W,H,SC,CP,hits,[C+1.25,F,F+1,F+2.1,F+3.2],E0,80)
ev=[(0,'boom',.8),(.9,'hit_1',.7),(1.7,'hit_2',.7),(2.5,'taiko',.8),(2.6,'hit_3',.7),(B-.2,'whoosh',.8),(B+.75,'taiko',.9),(B+2,'taiko',.9),(B+2,'shield',.5),(C-.1,'riser',.7),(C+1.25,'boom',1.1),(C+1.25,'braam',.6),(C+1.25,'clash_2',.7),(C+1.4,'cheer',.5),(T4-.2,'whoosh',.8),(T4,'taiko',.8)]+[(T4+1.7+i*.55,'tom',.35+.04*i) for i in range(6)]+[(F-1.5,'riser',.9),(F,'boom',1)]+[(F+x,'taiko',.95) for x in (0,.5,1,1.55,2.1,2.65,3.2,3.6,3.9)]+[(F+.3+i*.5,s,.75) for i,s in enumerate(['clash_1','hit_2','clash_3','shield','hit_4','clash_4','clash_2'])]+[(F+3.2,'cheer',.4),(E0,'boom',1),(E0,'cheer',.45)]
if __name__=='__main__': go(fr,D,W,H,'v5',[.1,1.5,3,4.6,6.5,8.2,9.2,11,14.6,15.6,16.8,18,19.2,23],ev,VO,[(0,'home',20,20+C+1.2,.7),(C+1.25,'battle',14,14+D-C-1.25,1.05)],'v5_ta_foolad')
