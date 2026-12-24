"""Tall pictures for the shop page."""
import sys; from kit import *
W,H=1080,1920; O=P+'out/poster/'; os.makedirs(O,exist_ok=True)
def still(n,t): return clip(n).at(t).copy()
def head(f,lines,y,size=150,maxw=980):
    """title lines: each a list of (word, colour)"""
    for l in lines:
        sz=size
        while True:
            S=[word(b,int(sz),p) for b,p in l]; g=sz*.2; tw=sum(a.shape[1]-2*pd for a,pd in S)+g*(len(S)-1)
            if tw<=maxw: break
            sz*=.95
        x=W/2+tw/2
        for a,pd in S: ww=a.shape[1]-2*pd; f=put(f,a,x-ww/2,y); x-=ww+g
        y+=sz*1.12
    return f,y
def shade(f,top=.0,bot=.0,hh=620):
    y=np.arange(H,dtype=np.float32)[:,None,None]; a=1-top*np.clip(1-y/hh,0,1)**.8-bot*np.clip(1-(H-y)/hh,0,1)**.8; return np.clip(f*a,0,255).astype(np.uint8)
def T(s): return [[(w.lstrip('*!'),'g' if w[0]=='*' else 'r' if w[0]=='!' else 'w') for w in l.split()] for l in s.split('|')]
def fin(f,n,t=3.,vp=.7): Image.fromarray(f).save(O+n+'.png',optimize=True); return f
def small(f,t,y,size=58): a,_=word(t,size,'w','m'); return put(f,a,W/2,y)
def glow(f,x,y,r,c,p=.5):
    g=np.zeros((H//8,W//8,3),np.float32); cv2.circle(g,(x//8,y//8),r//8,tuple(v*p for v in c),-1); return cv2.add(f,cv2.resize(cv2.GaussianBlur(g,(0,0),r/20),(W,H)).clip(0,255).astype(np.uint8))
def logo(f,y,s=210):
    a,_=word('سوگند شن',s,'g'); return put(f,a,W/2,y)
def p1():
    f=paint('places_arena_1',W,H,(.5,.35),1.25); f=bright(blur(f,5),.62); f=rays(f,W//2,760,1.,.55,1100); f=glow(f,540,760,420,(255,140,50),.45)
    for n,x,h,y in(('greek_lioness',215,900,1130),('nubian_brute',870,960,1110),('briton_fury',540,1330,1170)): f=put(f,sprite('cut/faces_'+n+'.png',h),x,y)
    f=shade(f,.55,.93,900); f=grade(embers(haze(f,2,.22),2,120,3),0,.75); f,_=head(f,T('اربابِ *گلادیاتورها شو'),190,170); f=logo(f,1610,250); return small(f,'مدرسه‌ات را بساز. رُم منتظر است.',1790,62)
def p2(n='hud_5_P',t=6.8):
    s=still(n,t); f=bright(blur(fit(s,W,H,(.5,.5),1.6),14),.55); f=shade(f,.5,.3); f=grade(embers(f,1,70),0,.8)
    f,_=head(f,T('نبردِ !زنده|تا *۵ *به *۵'),140,165); return phone(f,s,540,1150,1420,.0,0,1,.55)
def p3():
    f=paint('events_bribe',W,H,(.47,.5),1.0); f=shade(f,.55,.85,760); f=grade(embers(haze(f,2,.2),2,70,3),0,.85); f,_=head(f,T('«امروز !بباز.|این کیسه مالِ *توست.»'),170,150)
    f=put(f,chip('قبول می‌کنم',84,(150,24,16)),W/2,1500); f=put(f,chip('کیسه را پس می‌دهم',84,(40,92,44)),W/2,1700); return f
def p4():
    f=still('cine_lion1_P',2.2); f=shade(f,.55,.6,700); f=grade(embers(f,2,110,3),0,.8); f,_=head(f,T('نوبتِ !شیر است'),190,220); f,_=head(f,T('بس است؟|یا *ادامه *می‌دهی؟'),1560,130); return f
def p5():
    f=bright(blur(paint('places_arena_2',W,H,(.5,.3),1.2),8),.5); f=grade(embers(haze(f,2),2,70),0,.75); f,_=head(f,T('هر گلادیاتور|یک *اخلاق. یک !خطر.'),150,140)
    for i,(n,t,c,g,x) in enumerate((('briton_fury','خون‌خوار',(150,20,14),(255,70,40),300),('syrian_veteran','رهبر',(160,104,18),(255,180,70),780),('roman_rookie','ترسو',(40,78,120),(90,150,230),300))):
        y0=430+i*490; b=np.zeros((470,1000,3),np.float32); X=np.linspace(0,1,1000)[None,:,None]; X=X if x>500 else 1-X; b+=np.float32([26,16,12])*(1-X)+np.float32(g)*.42*X
        s=sprite('cut/faces_'+n+'.png',640); q=b.copy(); sx=int(x-40-s.shape[1]/2); q=put(q.clip(0,255).astype(np.uint8),s,sx+s.shape[1]/2,330)
        M=Image.new('L',(1000,470)); ImageDraw.Draw(M).rounded_rectangle((0,0,999,469),38,255); a=np.asarray(M,np.float32)[...,None]/255
        f[y0:y0+470,40:1040]=(f[y0:y0+470,40:1040]*(1-a)+q*a).astype(np.uint8); cv2.rectangle; im=Image.fromarray(f); ImageDraw.Draw(im).rounded_rectangle((40,y0,1039,y0+469),38,outline=(214,160,76),width=5); f=np.asarray(im).copy()
        tx=1080-x-10; f=put(f,chip(t,72,c),tx,y0+115)
        for k,l in enumerate((('محکم‌تر می‌زند','ولی تسلیم سرش نمی‌شود'),('کنارش همه قوی‌ترند','مرگش تیم را می‌شکند'),('زود تسلیم می‌شود','ولی گرفتنش سخت است'))[i]): a,_=word(l,47,'w','m'); f=put(f,a,tx,y0+245+k*82)
    return f
def ph(title,scr,bg,who=None,x=290,c=(.5,.5),z=1.1,size=150):
    f=bright(blur(paint(bg,W,H,c,z),6),.6); f=glow(f,540,1100,520,(255,150,60),.35); f=grade(embers(haze(f,2),2,90),0,.8); f,_=head(f,T(title),150,size); f=phone(f,img(scr),540 if not who else 690,1160,1400,0 if not who else -.28,0 if not who else .02,1,.6)
    if who:
        q=sprite('cut/people_'+who+'.png',1050).copy(); q[:,-90:,3]*=np.linspace(1,0,90)[None]; f=shade(put(f,q,x,1440),0,.35,300)
    return f
def p6(): return ph('هر روز|یک *جنسِ *تازه','sh_tour2/c_market.png','places_market','merchant')
def p7(): return ph('از گودالِ خاکی|تا *کولوسئوم','sh_tour2/k_cup.png','places_arena_4',None)
def p11():
    f=bright(blur(paint('places_barracks',W,H,(.5,.5),1.1),6),.6); f=glow(f,540,1000,560,(255,150,60),.35); f=grade(embers(haze(f,2),2,90),0,.8); f,_=head(f,T('تیمت را|با *دست *خودت بچین'),150,150)
    f=phone(f,img('sh_tour2/c_market.png'),770,1120,1180,-.38,.05,1,.3); return phone(f,img('sh_tour2/e_team.png'),370,1210,1300,.22,-.03,1,.6)
def p8():
    f=paint('events_freedom',W,H,(.42,.5),1.); f=shade(f,.6,.85,760); f=grade(embers(haze(f,2,.18),2,90,3),0,.8); f,_=head(f,T('*آزادش می‌کنی؟'),190,200); f,_=head(f,T('یا یک نبردِ !دیگر؟'),1600,150); return small(f,'قولِ آزادی، واقعی است.',1780,60)
def p9():
    f=paint('events_mourning',W,H,(.5,.5),1.); f=shade(f,.55,.9,800); f=grade(embers(haze(f,2,.2),2,120,3),0,.85); f,_=head(f,T('بعضی‌ها|روی !شن می‌مانند'),180,160); f=logo(f,1640,250); return small(f,'مدیریتِ مدرسه‌ی گلادیاتورها',1820,56)
def p10():
    f=img('brand_icon'); f=np.asarray(Image.fromarray(f).resize((1500,1500),1)); b=bright(blur(cv2.resize(f,(W,H)),30),.5); m=np.zeros((H,W),np.float32); cv2.ellipse(m,(540,820),(470,640),0,0,360,1,-1); m=cv2.GaussianBlur(m,(0,0),70)[...,None]
    c=b.copy(); c[70:1570]=f[:,210:1290]; f=(b*(1-m)+c*m).astype(np.uint8); f=shade(f,.3,.9,800); f=grade(embers(f,2,150,3),0,.7); f=logo(f,1560,250); f=small(f,'فرمان بده. ببر. یا آزادشان کن.',1770,66); return f
A={1:(p1,'01_ارباب'),2:(p2,'02_نبرد_زنده'),3:(p3,'03_کیسه'),4:(p4,'04_شیر'),5:(p5,'05_اخلاق'),6:(p6,'06_بازار'),7:(p7,'07_جام'),8:(p8,'08_آزادی'),9:(p9,'09_پوستر_سوگواری'),11:(p11,'11_تیم'),10:(p10,'10_پوستر_کلاه‌خود')}
if __name__=='__main__':
    L=[int(x) for x in sys.argv[1:]] or list(A); I=[]
    for i in L: I.append(Image.fromarray(fin(A[i][0](),A[i][1])).resize((486,864),1))
    c=min(5,len(I)); o=Image.new('RGB',(c*492,(len(I)+c-1)//c*870))
    for i,x in enumerate(I): o.paste(x,(i%c*492,i//c*870))
    o.save(P+'out/posters_sheet.png')
