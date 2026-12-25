"""The picture shown while the engine starts (assets/art/brand/splash.png). Its lower part stays plain: tools/phone_play.py knows it by that."""
import pathlib
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
R=str(pathlib.Path(__file__).resolve().parents[2])+'/assets/'; BG=(23,15,13); W,H=720,1280
im=Image.new('RGB',(W,H),BG); yy,xx=np.mgrid[0:H,0:W]
g=(np.clip(1-((xx-360)/350.)**2-((yy-520)/480.)**2,0,1)**2.4)[...,None]
im=Image.fromarray(np.clip(np.array(im)+g*np.array([92,44,14]),0,255).astype('uint8'))
ic=Image.open(R+'art/brand/icon.png').convert('RGB').resize((300,300),1); m=Image.new('L',(1200,1200),0); ImageDraw.Draw(m).rounded_rectangle((0,0,1199,1199),250,fill=255); m=m.resize((300,300),1)
im.paste(ic,(210,350),m)
def text(s,font,size,y,c1,c2,glow):
    f=ImageFont.truetype(R+'fonts/'+font,size,layout_engine=ImageFont.Layout.RAQM); a=Image.new('L',(W,H),0)
    ImageDraw.Draw(a).text((360,y),s,font=f,fill=255,anchor='mm',direction='rtl',language='fa')
    if glow: im.paste((0,0,0),(0,6),a.filter(ImageFilter.GaussianBlur(5)))
    b=a.getbbox(); t=np.clip((yy-b[1])/(b[3]-b[1]),0,1)[...,None]
    im.paste(Image.fromarray((np.array(c1)*(1-t)+np.array(c2)*t).astype('uint8')),(0,0),a)
text('سوگند شن','lalezar/Lalezar-Regular.ttf',150,745,(255,226,140),(214,122,30),1)
text('دروازه‌ها باز می‌شوند...','vazirmatn/Vazirmatn-Medium.ttf',30,870,(211,183,142),(211,183,142),0)
a=np.array(im); e=[a[0].max(0),a[-1].max(0),a[:,0].max(0),a[:,-1].max(0)]; print('edges',e)
im.quantize(160,dither=1).save(R+'art/brand/splash.png',optimize=True)
im.save('p1.png')
