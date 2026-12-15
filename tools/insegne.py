# Dipinge scritte e bandiere delle altre nazioni sulle texture dei modelli NASA -> tex/ins_NAZ_NOME.jpg
from PIL import Image, ImageDraw, ImageFont
import math, os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
F='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
def band(n,w,h):
    i=Image.new('RGB',(w,h)); d=ImageDraw.Draw(i)
    if n=='urss': i.paste((196,32,24),(0,0,w,h)); d.ellipse((w*.10,h*.14,w*.28,h*.44),fill=(236,190,60)); d.ellipse((w*.15,h*.14,w*.31,h*.38),fill=(196,32,24))
    if n=='europa':
        i.paste((28,62,140),(0,0,w,h))
        for k in range(12): a=k*math.pi/6; x=w/2+math.cos(a)*h*.33; y=h/2+math.sin(a)*h*.33; r=h*.055; d.ellipse((x-r,y-r,x+r,y+r),fill=(244,206,70))
    if n=='asia': i.paste((190,46,30),(0,0,w,h)); d.ellipse((w/2-h*.28,h*.22,w/2+h*.28,h*.78),fill=(240,196,84))
    return i
T={'urss':'CCCP','europa':'EUROPA','asia':'ASIA'}
def scritta(i,n,box,col):
    d=ImageDraw.Draw(i); x0,y0,x1,y1=box; s=y1-y0
    while ImageFont.truetype(F,s).getlength(T[n])>x1-x0: s-=1
    f=ImageFont.truetype(F,s); b=d.textbbox((0,0),T[n],font=f); d.text((x0+(x1-x0-b[2]+b[0])/2-b[0],y0+(y1-y0-b[3]+b[1])/2-b[1]),T[n],font=f,fill=col)
M={'apollo_APOLLO6':(None,[(420,112,620,180,(250,250,250)),(480,180,620,250,(250,250,250))],(475,116,625,176,(20,20,20)),(498,190,102,52)),
 'gemini_TEXTUREU':(None,[(310,600,700,930,None)],(320,640,690,790,(225,225,225)),(428,840,150,78)),
 'lem_TEXTUREA':(None,[(84,510,552,790,(250,250,250))],(100,540,536,760,(15,15,15)),None),
 'lem_TEXTURE_':(None,[],None,(82,546,422,222)),
 'agena_AGENATEX':(None,[(460,210,560,380,(255,255,255))],None,(470,225,78,140)),
 'soyuz_SOVIETFL':(None,[(40,40,360,150,None)],(60,62,344,140,(205,30,20)),(90,182,228,152))}
for n in T:
    for m,(q,canc,sc,b) in M.items():
        if m.startswith('soyuz') and n=='urss': continue
        i=Image.open(f'modelli/{m}.jpg').convert('RGB'); k=i.size[0]/(403 if m.startswith('soyuz') else (1000 if 'apollo' in m else (1024 if 'gem' in m or 'agena' in m else 900)))
        z=lambda v:[int(x*k) for x in v]
        for c in canc: ImageDraw.Draw(i).rectangle(z(c[:4]),fill=c[4] or i.getpixel((5,5)))
        if sc: scritta(i,n,z(sc[:4]),sc[4])
        if b: x,y,w,h=z(b); i.paste(band(n,w,h) if h<w else band(n,h,w).rotate(90,expand=True),(x,y))
        i.save(f'tex/ins_{n}_{m}.jpg',quality=88)

# tuta lunare: via i marchi, al loro posto i colori della nazione
for n in ['usa','urss','europa','asia']:
    i=Image.open('modelli/tuta_luna_z2_Color_s.jpg').convert('RGB')
    fl=band(n,44,30) if n!='usa' else i.crop((30,654,70,700)).resize((44,44))
    if n!='usa': i.paste(band(n,44,32).rotate(80,expand=True).resize((42,48)),(28,653))
    for x,y,r in((70,881,21),(34,899,22)):
        t=Image.new('RGB',(r*2,r*2),(24,34,70)); d=ImageDraw.Draw(t)
        if n=='usa': d.polygon([(r+math.sin(k*math.pi/5)*(r*.8 if k%2==0 else r*.33),r-math.cos(k*math.pi/5)*(r*.8 if k%2==0 else r*.33)) for k in range(10)],fill=(230,230,230))
        else: t.paste(band(n,r*2,r*2),(0,0))
        m=Image.new('L',(r*2,r*2),0); ImageDraw.Draw(m).ellipse((0,0,r*2-1,r*2-1),fill=255); i.paste(t,(x-r,y-r),m)
    i.save(f'tex/ins_{n}_tuta_luna_z2_Color_s.jpg',quality=88)

us=Image.new('RGB',(192,128),(245,245,245)); d=ImageDraw.Draw(us)
for k in range(7): d.rectangle((0,k*20,192,k*20+9),fill=(180,40,40))
d.rectangle((0,0,84,70),fill=(36,52,108))
for r in range(4):
    for c in range(5): d.ellipse((8+c*16-2,10+r*16-2,8+c*16+2,10+r*16+2),fill=(240,240,240))
us.save('tex/band_usa.jpg',quality=90)
for n in T: band(n,192,128).save(f'tex/band_{n}.jpg',quality=90)
