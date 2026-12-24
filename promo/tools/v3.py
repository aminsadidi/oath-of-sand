"""نوبتِ شیر."""
from kit import *
W,H=1920,1080; D=22.6
A,B,C,L,G1,F2,E0=0,2.7,5.4,9.2,12.8,16.6,18.9
VO=[(.25,'c1'),(B+.15,'c2'),(C+.35,'c3b'),(G1+.3,'c4'),(E0+.4,'c5')]
def gate(u,t):
    f=film('cine_crane_W',.75,W,H,(.5,.42),3.6+.9*sm(0,1.6,u)); return bright(f,.42)
def roar(u,t): return film('cine_lionface1_W',.75+u*.9,W,H,(.52,.42),1.75+.35*u)
def ask(u,t):
    s=clip('hud_lions_P').at(13.1+u); f=bright(blur(film('cine_f_lion_W',9,W,H),10),.6); f=phone(f,s,1330,540+(1-back(min(1,u/.4)))*800,1010,-.22+.04*math.sin(u*2),.02,1,.1+u*.4); return f
SC=[(0,lambda u,t:film('cine_f_wolf_W',3.4+u*1.7,W,H,(.5,.5),1.05),'punch'),(B,lambda u,t:film('cine_f_bear_W',8.0+u*1.5,W,H,(.5,.5),1.05),'whip'),(C,gate,'dip'),(C+1.65,roar,'punch'),
 (L,lambda u,t:film('cine_lion1_W',1+u*.9,W,H,(.55,.45),1.25),'punch'),(L+1.0,lambda u,t:film('cine_f_lion_W',4.4+u*1.5,W,H,(.5,.5),1.05),'punch'),(L+2.4,lambda u,t:film('cine_f_lionb_W',2.2+u*1.3,W,H,(.5,.5),1.05),'punch'),
 (G1,ask,'whip'),(F2,lambda u,t:film('cine_f_lion_W',8+u*1.6,W,H,(.5,.5),1.05),'punch'),(F2+1.2,lambda u,t:film('cine_f_lionb_W',9.2+u*1.6,W,H,(.5,.5),1.05),'punch'),(E0,lambda u,t:endcard(W,H,u,'places_arena_1',line='گرگ، خرس، شیر. تا کجا ادامه می‌دهی؟'),'card')]
CP=[Cap('گرگ‌ها؟ | *آسان *بود',.25,'c1',190,960,800,B-.05,maxw=1500),Cap('خرس؟ | به !سختی',B+.15,'c2',190,960,800,C-.05,maxw=1500),Cap('و حالا... | نوبتِ !شیر است',C+.35,'c3b',200,960,800,L-.05,maxw=1600),Cap('بس است؟ | یا *ادامه می‌دهی؟',G1+.3,'c4',170,560,540,F2-.05,maxw=980)]
hits=[0,B,C+1.65,L,L+1,L+2.4,G1,F2,F2+1.2]; fr=Edit(W,H,SC,CP,hits,[L,L+1,L+2.4,F2,F2+1.2],E0,80)
ev=[(0,'wolf',.8),(0,'boom',.8),(.9,'hit_1',.6),(1.6,'clash_1',.6),(B-.2,'whoosh',.8),(B,'bear',.9),(B,'taiko',.9),(B+1.4,'shield',.6),(C,'gate',.9),(C+.2,'riser',.8),(C+1.6,'lion',1.1),(C+1.65,'boom',1),(C+1.65,'braam',.5),(L,'cheer',.5)]+[(L+x,'taiko',.95) for x in (0,.5,1,1.5,1.9,2.4,2.9,3.2)]+[(L+1.2,'clash_2',.8),(L+1.8,'hit_3',.8),(L+2.5,'lion',.6),(L+3,'clash_4',.7),(G1-.2,'whoosh',.8),(G1+.1,'horn',.35)]+[(G1+.6+i*.6,'tom',.4+.06*i) for i in range(5)]+[(F2-1.4,'riser',.9),(F2,'boom',1),(F2+.4,'clash_1',.8),(F2+1.2,'taiko',1),(F2+1.2,'lion',.7),(F2+1.8,'hit_4',.8),(E0,'boom',1),(E0,'cheer',.5)]
if __name__=='__main__': go(fr,D,W,H,'v3',[.1,1.2,2.4,3.6,5,6.8,7.4,8.8,9.5,10.6,12,13.2,15.8,17,18.4,21],ev,VO,[(0,'beasts',0,L,.8),(L,'battle',14,14+D-L,1.05)],'v3_nobate_shir')
