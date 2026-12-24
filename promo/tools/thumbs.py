"""Covers for YouTube, 1920x1080."""
import posters as q; from kit import *
W,H=1920,1080; R='/home/user/oath-of-sand/promo/pictures/'
def T(f,s,cx,cy,size,mw): return Cap(s,-9,None,size,cx,cy,None,0,mw).draw(f,9)
def save(f,n): cv2.imwrite(R+n+'.jpg',f[...,::-1],[1,92]); return f
a=paint('events_bribe',W,H,(.5,.45),1.08); a=grade(embers(haze(a,2,.15),2,80,3),0,.6); a=save(T(a,'کیسه را | *می‌گیری؟',560,250,210,980),'cover_v2')
b=grade(embers(film('cine_lionface1_W',2.0,W,H,(.42,.40),1.9,lo=1.),2,110,3),0,.6); b=save(T(b,'حالا نوبتِ | !شیر است',640,540,240,1150),'cover_v3')
c=paint('places_arena_2',W,H,(.5,.3),1.2); c=bright(blur(c,8),.5); c=rays(c,960,500,1,.5,1000)
for n,x,h in(('briton_fury',1530,900),('roman_rookie',390,900),('syrian_veteran',960,1000)): c=put(c,sprite('cut/faces_'+n+'.png',h),x,H-h/2+10)
c=grade(embers(haze(c,2),2,90),0,.6); c=save(T(c,'کدام را *می‌فرستی؟',960,930,220,1750),'cover_v4')
d=film('cine_line_W',2.6,W,H,(.5,.62),1.55,lo=1.05); d=grade(embers(d,2,110,3),0,.6); d=save(T(d,'از !مشت تا *فولاد',960,860,230,1700),'cover_v5')
Image.fromarray(np.vstack([np.hstack([a,b]),np.hstack([c,d])])).resize((1600,900),1).save(P+'out/covers.png')
