"""تیزر اصلی، عمودی: from a broken school to Rome."""
from kit import *
W,H=1080,1920; D=34.2
O=[0,.55,1.05,1.6]; A1,A2,A3,A4,A5,FI,A6,A7,E0=1.6,4.0,6.6,10.0,14.0,18.9,23.6,25.9,29.6
VO=[(A1+.1,'a1'),(A2+.1,'a2'),(A3+.1,'a3'),(A4+.1,'a4'),(A5+.1,'a5'),(A6+.1,'a6'),(A7+.1,'a7'),(E0+.35,'a8')]
FA=['roman_rookie','nubian_brute','greek_lioness','german_brute','thracian_shadow','briton_fury']
def faces(u,t):
    i=min(5,int(u/.40)); k=u-i*.40; f=bright(blur(paint('places_barracks',W,H,(.5,.5),1.2),9),.42); f=rays(f,540,800,t,.35,900)
    x=(1-back(min(1,k/.22)))*260*(1 if i%2 else -1); return put(f,sprite('cut/faces_'+FA[i]+'.png',1300),540+x,1300,1+.06*k,min(1,.35+k*9))
def scr(n,t,bg,dy=0.,yaw=.0,y=1040,h=1400,hl=None):
    def g(u,tt):
        f=bright(blur(paint(bg,W,H,(.5,.5),1.15+.05*u),8),.5); f=glow(f,540,1000,560,(255,150,60),.30); e=back(min(1,u/.38))
        s=img(n) if isinstance(n,str) else n(u); return phone(f,s,540,y+(1-e)*900,h,yaw+.05*math.sin(u*1.6),.015*math.sin(u*1.3),1,.1+u*.55)
    return g
def glow(f,x,y,r,c,p=.5):
    g=np.zeros((H//8,W//8,3),np.float32); cv2.circle(g,(x//8,y//8),r//8,tuple(v*p for v in c),-1); return cv2.add(f,cv2.resize(cv2.GaussianBlur(g,(0,0),r/20),(W,H)).clip(0,255).astype(np.uint8))
home=scr('sh_tour2/1_home5.png',0,'places_ludus_1'); team=scr('sh_tour2/e_team.png',0,'places_barracks',yaw=.12); shop=scr('sh_tour2/c_market.png',0,'places_market',yaw=-.12); tac=scr('sh_tour2/2_tactics5.png',0,'places_arena_3')
SC=[(0,lambda u,t:film('cine_lion1_P',.9+u*1.2,W,H,(.22,.42),1.55+.4*u),'punch'),(O[1],lambda u,t:film('cine_f_lion_P',5.0+u*1.6,W,H,(.5,.5),1.08),'punch'),(O[2],lambda u,t:film('cine_f_five_P',4.3+u*1.6,W,H,(.5,.5),1.08),'punch'),
 (A1,lambda u,t:bright(paint('places_ludus_1',W,H,(.5,.5),1.28-.05*u,(50-40*u,0),0,.10),.62),'dip'),
 (A2,faces,'whip'),(A3,lambda u,t:film('cine_crane_P',.7+u*.95,W,H,(.5,.5),1.),'dip'),
 (A4,lambda u,t:film('cine_f_poor_P',3.8+u*1.2,W,H,(.5,.5),1.05),'whip'),(A4+1.85,home,'up'),
 (A5,team,'up'),(A5+1.95,shop,'up'),(A5+3.4,tac,'up'),
 (FI,lambda u,t:film('hud_5_P',5.6+u,W,H),'punch'),(FI+1.75,lambda u,t:film('cine_f_five_P',6.4+u*1.5,W,H,(.5,.5),1.05),'punch'),(FI+2.6,lambda u,t:film('hud_lions_P',7.6+u,W,H),'punch'),(FI+3.8,lambda u,t:film('cine_f_lion_P',7+u*1.3,W,H,(.5,.5),1.05),'punch'),
 (A6,lambda u,t:paint('events_freedom',W,H,(.36+.02*u,.5),1.02+.05*u,(60-60*u,0),0,.10),'dip'),(A7,lambda u,t:bright(paint('events_mourning',W,H,(.5,.5),1.25-.06*u,(0,20*u),0,.14),.85),'dip'),(E0,lambda u,t:endcard(W,H,u,'places_arena_2'),'card')]
CP=[Cap('یک مدرسه‌ی | !ورشکسته',A1+.1,'a1',200,540,960,A2-.05),Cap('شش تازه‌کارِ | !دستِ !خالی',A2+.1,'a2',175,540,1560,A3-.05),Cap('و یک رؤیا... | *کولوسئومِ *رُم',A3+.1,'a3',185,540,560,A4-.05)]
def cp(txt,at,ws,cy,end,size):
    c=Cap(txt,0,None,size,540,cy,end); T=[at+w[1]-.05 for w in ws]; c.items=[(a,x,y,T[min(i,len(T)-1)]) for i,(a,x,y,_) in enumerate(c.items)]; return c
a4,a5=times('a4'),times('a5')
CP+=[cp('تو جنگجو !نیستی',A4+.1,a4[:3],1500,A4+1.8,180),cp('تو *اربابِ این مدرسه‌ای',A4+.1,a4[3:],180,A5-.05,150),cp('کی *بجنگد',A5+.1,a5[2:4],180,A5+1.9,190),cp('با چه *سلاحی',A5+.1,a5[4:7],180,A5+3.35,190),cp('با چه *نقشه‌ای',A5+.1,a5[8:],180,FI-.05,190),
 Cap('بعضی‌ها *آزاد می‌شوند',A6+.1,'a6',170,540,1560,A7-.05),Cap('بعضی‌ها روی !شن | می‌مانند',A7+.1,'a7',170,540,1500,E0-.05)]
hits=[0,O[1],O[2],A1+1.1,A2,A3+1.8,A4+.9,A5+.0,A5+1.95,A5+3.4,FI,FI+1.75,FI+2.6,FI+3.8,A7+2.0]
fr=Edit(W,H,SC,CP,hits,[O[1],O[2],FI,FI+1.75,FI+2.6,FI+3.8],E0,70)
ev=[(0,'braam',.7),(0,'lion',.9),(0,'boom',.8),(O[1],'taiko',1),(O[1],'clash_1',.8),(O[2],'taiko',1),(O[2],'clash_3',.8),(A1,'boom',.7),(A2-.3,'whoosh',.8)]
ev+=[(A2+.4*i,'tom',.45) for i in range(6)]+[(A3-.8,'riser',.5),(A3+1.8,'boom',.9),(A3+1.8,'cheer',.4),(A4-.25,'whoosh',.7),(A4+.9,'taiko',.8),(A4+1.7,'whoosh',.6),(A5-.2,'whoosh',.7),(A5,'taiko',.8),(A5+1.8,'whoosh',.6),(A5+1.95,'coins',.6),(A5+1.95,'taiko',.8),(A5+3.25,'whoosh',.6),(A5+3.4,'taiko',.8),(FI-1.4,'riser',.9),(FI,'boom',1),(FI,'cheer',.5)]
ev+=[(FI+.4+i*.55,s,.75) for i,s in enumerate(['clash_1','hit_2','shield','clash_2','hit_1','clash_4','hit_3'])]+[(FI+x,'taiko',.9) for x in (.0,.9,1.75,2.2,2.6,3.2,3.8,4.2)]+[(FI+3.8,'lion',.7),(A6,'boom',.6),(A7+2.0,'taiko',.8),(E0-1.3,'riser',.7),(E0,'boom',1),(E0,'cheer',.5),(E0+.85,'taiko',.6)]
if __name__=='__main__': go(fr,D,W,H,'v1',[.2,.8,1.4,3.4,4.5,5.8,8,9.6,11.4,13.5,15.6,16.8,18.6,20,21,22,23.2,25,28.6,32],ev,VO,[(0,'home',0,FI-.0,.75),(FI,'battle',14,14+A6-FI+.3,1.1),(A6,'grand',0,D-A6,1.)],'v1_teaser_amoodi')
