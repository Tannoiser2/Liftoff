# Genera texture e suoni di Liftoff (nessun materiale di terzi).
import numpy as np, os, wave
from PIL import Image, ImageDraw, ImageFont, ImageFilter
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); rng=np.random.default_rng(7)
def fbm(n,ott=6,base=4,tile=True):
    out=np.zeros((n,n),np.float32); amp=1;tot=0
    for o in range(ott):
        k=base*2**o
        if k>n: break
        g=rng.random((k,k),np.float32)
        im=np.tile(g,(3,3)); im=Image.fromarray(im).resize((3*n,3*n),Image.BICUBIC)
        out+=amp*np.asarray(im)[n:2*n,n:2*n]; tot+=amp; amp*=.5
    out/=tot; return np.clip((out-out.min())/(out.max()-out.min()),0,1)
def salva(a,nome,q=88):
    im=a if isinstance(a,Image.Image) else Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8))
    im.save(f'{R}/tex/{nome}',quality=q)
rumore=fbm(512); salva(rumore,'rumore.png')
# --- sbuffi di fumo: atlante 2x2, luce cotta dall'alto a sinistra ---
def sbuffo(n=256):
    yy,xx=np.mgrid[0:n,0:n].astype(np.float32)/n*2-1
    h=np.zeros((n,n),np.float32)
    for i in range(60):
        a=rng.random()*6.283; d=.58*rng.random()**.7; r=.1+.26*rng.random()
        z=r*r-((xx-np.cos(a)*d)**2+(yy-np.sin(a)*d)**2)
        h=np.maximum(h,np.sqrt(np.maximum(z,0))+.12*rng.random()*(z>0))
    f=fbm(n,6,6); f2=fbm(n,7,14); h=h+((f-.5)*.2+(f2-.5)*.12)*(h>0)
    hs=np.asarray(Image.fromarray((np.clip(h,0,1)*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(2.6))).astype(np.float32)/255
    gy,gx=np.gradient(hs); nrm=np.sqrt((gx*70)**2+(gy*70)**2+1)
    nrm=np.sqrt((gx*42)**2+(gy*42)**2+1); lum=(gx*42*.55+gy*42*.75+.62)/nrm
    lum=np.clip(.34+.62*lum,0.1,1)
    rr=np.sqrt(xx**2+yy**2); m=np.asarray(Image.fromarray((np.clip(h*4,0,1)*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(11))).astype(np.float32)/255
    alfa=np.clip(m*1.35-.18-(f2-.5)*.5,0,1)**1.25*np.clip((1-rr)*3,0,1)
    return lum,alfa
A=np.zeros((512,512,4),np.float32)
for i in range(4):
    l,a=sbuffo(); y,x=divmod(i,2); A[y*256:y*256+256,x*256:x*256+256,:3]=l[...,None]; A[y*256:y*256+256,x*256:x*256+256,3]=a
salva(A,'sbuffi.png')
# --- fusoliere: u attorno, v lungo l'asse (alto immagine = alto stadio) ---
NAZ={
 'usa':dict(base=(226,226,220),sec=(28,30,33),acc=(168,38,40),t='UNITED STATES',tc=(30,30,32)),
 'urss':dict(base=(148,156,142),sec=(96,106,94),acc=(176,44,34),t='CCCP',tc=(170,36,30)),
 'europa':dict(base=(222,224,224),sec=(28,62,128),acc=(214,168,44),t='EUROPA',tc=(28,62,128)),
 'asia':dict(base=(228,222,208),sec=(164,36,30),acc=(206,158,52),t='ASIA',tc=(164,36,30))}
W,H=1024,1024
def fusoliera(n,st):
    c=NAZ[n]; im=Image.new('RGB',(W,H),c['base']); d=ImageDraw.Draw(im)
    q=W//4
    if n=='usa':
        if st==1:
            for i in range(4):
                if i%2==0: d.rectangle([i*q,H*.74,i*q+q-1,H*.93],fill=c['sec'])
                else: d.rectangle([i*q,H*.04,i*q+q-1,H*.2],fill=c['sec'])
            d.rectangle([0,H*.93,W,H],fill=c['sec'])
        else:
            for i in range(0,4,2): d.rectangle([i*q,H*.0,i*q+q-1,H*.22],fill=c['sec'])
            d.rectangle([0,H*.9,W,H*.96],fill=c['sec'])
    elif n=='urss':
        d.rectangle([0,0,W,H*.1],fill=(188,104,48)); d.rectangle([0,H*.86,W,H],fill=c['sec'])
        d.rectangle([0,H*.42,W,H*.45],fill=c['sec'])
    elif n=='europa':
        d.rectangle([0,0,W,H*.16],fill=c['sec']); d.rectangle([0,H*.16,W,H*.19],fill=c['acc'])
        d.rectangle([0,H*.86,W,H],fill=c['sec'])
    else:
        d.rectangle([0,H*.04,W,H*.17],fill=c['sec']); d.rectangle([0,H*.17,W,H*.195],fill=c['acc'])
        d.rectangle([0,H*.8,W,H*.92],fill=c['sec']); d.rectangle([0,H*.78,W,H*.8],fill=c['acc'])
    # scritta verticale, ripetuta su due lati
    if st<3:
        f=ImageFont.truetype(f'{R}/font/Michroma-Regular.ttf',74 if n=='usa' else 92); t=c['t']
        bb=d.textbbox((0,0),t,font=f); tw,th=bb[2]-bb[0]+20,bb[3]-bb[1]+24
        ti=Image.new('L',(tw,th),0); ImageDraw.Draw(ti).text((10-bb[0],12-bb[1]),t,font=f,fill=255)
        # compensa il rapporto circonferenza/altezza: la fusoliera e' molto piu' alta che larga
        ti=ti.resize((int(tw*.62),int(th*1.15))).rotate(90,expand=True)
        for u in (.125,.625):
            im.paste(c['tc'],(int(u*W-ti.width/2+(q if n=='usa' else 0))%W,int(H*.5-ti.height/2)),ti)
    a=np.asarray(im).astype(np.float32)/255
    # pannelli, rivetti, colature
    dk=np.ones((H,W),np.float32)
    for y in range(0,H,73): dk[y:y+2]*=.72; dk[y+2:y+3]*=1.08
    for x in range(0,W,128): dk[:,x:x+2]*=.82
    for y in range(8,H,73):
        for x in range(6,W,16): dk[y:y+2,x:x+2]*=.78
    r=np.roll(np.tile(rumore,(2,2)),st*91,1)
    col=np.asarray(Image.fromarray(r[:32]).resize((W,H),Image.BICUBIC)) # striature verticali
    dk*=.9+.1*r; dk*=.93+.1*col
    a*=dk[...,None]
    s=np.linspace(0,1,H)[:,None]**8*.5*(.5+r); a*=(1-s*(st==1))[...,None]
    salva(a,f'fus_{n}_{st}.jpg')
for n in NAZ:
    for st in (1,2,3): fusoliera(n,st)
# capsula: lamiera ondulata scura con oblo'
def capsula():
    a=np.ones((512,1024,3),np.float32)*np.array([.23,.24,.25]); x=np.arange(1024)
    a*=(.86+.2*np.sin(x/1024*6.283*64))[None,:,None]
    for y in range(0,512,102): a[y:y+3]*=.6
    a*=(.8+.35*np.tile(rumore,(1,2)))[...,None]
    im=Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8)); d=ImageDraw.Draw(im)
    for i in range(4):
        cx=128+i*256; d.polygon([(cx-30,250),(cx+30,250),(cx+42,330),(cx-42,330)],fill=(120,118,108)); d.polygon([(cx-21,259),(cx+21,259),(cx+31,321),(cx-31,321)],fill=(16,24,34)); d.line([(cx-12,268),(cx+4,312)],fill=(96,120,140),width=5)
    for i in range(2):
        cx=256+i*512; d.rectangle([cx-56,170,cx+56,400],outline=(70,70,70),width=5)
    salva(im,'capsula.jpg')
capsula()
# paracadute a spicchi
a=np.zeros((256,1024,3),np.float32)
for i in range(16): a[:,i*64:i*64+64]=(.86,.83,.76) if i%2 else (.82,.33,.12)
a[:,::64]*=.6; a*=(.85+.15*np.tile(rumore[:256],(1,2)))[...,None]; salva(a,'paracadute.jpg')
# --- piazzale 400x400 m ---
n=2048; g=np.tile(fbm(1024,7,8),(2,2)); g2=np.tile(fbm(1024,8,32),(2,2))
er=np.array([.33,.36,.22])+(g[...,None]-.5)*np.array([.22,.18,.12])+(g2[...,None]-.5)*.14
im=Image.fromarray((np.clip(er,0,1)*255).astype(np.uint8)); m=Image.new('L',(n,n),0); d=ImageDraw.Draw(m)
S=n/400; C=n/2
def ret(x0,z0,x1,z1,v): d.rectangle([C+x0*S,C+z0*S,C+x1*S,C+z1*S],fill=v)
d.polygon([(C+x*S,C+z*S) for x,z in [(-62,-40),(-40,-62),(40,-62),(62,-40),(62,40),(40,62),(-40,62),(-62,40)]],fill=255)
ret(-9,60,9,200,235); ret(-200,-6,-60,6,225); ret(-140,-60,-128,4,215); ret(60,-5,130,5,215); ret(112,-30,150,30,240)
ma=np.asarray(m.filter(ImageFilter.GaussianBlur(1))).astype(np.float32)/255
cem=np.array([.50,.49,.46])*(.78+.3*g[...,None])*(.9+.2*g2[...,None])
out=np.asarray(im)/255*(1-ma[...,None])+cem*ma[...,None]
yy,xx=np.mgrid[0:n,0:n]; px=(xx-C)/S; pz=(yy-C)/S
giunti=((np.abs(px)%10<.16)|(np.abs(pz)%10<.16)); out[giunti&(ma>.9)]*=.72
rr=np.sqrt(px**2+pz**2); br=np.clip(1-(rr+ (g-.5)*26)/30,0,1)**.8; out*=(1-.45*br)[...,None]
gi=((np.abs(rr-44)<.45)); out[gi]=out[gi]*.4+np.array([.72,.55,.16])*.6
salva(out,'piazzale.jpg',90)
# --- nuvole per il cielo ---
c=fbm(1024,8,3); salva(np.clip((c-.45)*2.4,0,1),'nuvole.jpg')
# luna
yy,xx=np.mgrid[0:256,0:256]/128-1; r=np.sqrt(xx**2+yy**2); t=fbm(256,6,4)
L=np.clip(.62+.5*(t-.5)-.25*(fbm(256,3,3)>.6),0,1)*np.clip(1.05-.35*r**3,0,1)
salva(np.dstack([L,L*.98,L*.92,np.clip((1-r)*60,0,1)]),'luna.png')
# --- suoni ---
F=22050
def wav(nome,x):
    x=np.clip(x/max(1e-6,np.abs(x).max())*.85,-1,1)
    with wave.open(f'{R}/suoni/{nome}.wav','wb') as w: w.setnchannels(1);w.setsampwidth(2);w.setframerate(F);w.writeframes((x*32767).astype('<i2').tobytes())
def filtra(x,lo,hi):
    X=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/F);X*=1/(1+(f/hi)**4)*(f/(f+lo)); return np.fft.irfft(X,len(x))
N=F*4; b=filtra(rng.normal(size=N),18,170); cr=filtra(rng.normal(size=N),300,1500)*np.clip(filtra(rng.normal(size=N),1,25)*1,0,None)
b/=b.std(); cr/=cr.std(); wav('motori',b+.45*cr)                      # FFT periodica: si ripete senza stacco
N=F*5; t=np.arange(N)/F; e=filtra(rng.normal(size=N),15,130); e/=e.std(); s=filtra(rng.normal(size=N),200,3000); s/=s.std()
wav('esplosione',np.tanh(e*1.7*np.exp(-t*.95)+s*1.5*np.exp(-t*5))*np.minimum(1,t*400))
t=np.arange(int(F*.16))/F; wav('bip',np.sin(6.283*1050*t)*np.minimum(1,np.minimum(t*300,(.16-t)*60)))
t=np.arange(int(F*1.6))/F; wav('allarme',np.sign(np.sin(6.283*np.where(t%.8<.4,620,470)*t))*.5*np.minimum(1,(1.6-t)*20))
N=F*3; v=filtra(rng.normal(size=N),900,4200); wav('vapore',v)
N=int(F*1.2); t=np.arange(N)/F; wav('strappo',filtra(rng.normal(size=N),150,1800)*np.exp(-((t-.25)/.16)**2))
