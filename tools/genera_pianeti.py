# Genera Terra, nuvole, Luna, Marte, Venere e il suolo lunare. Coste: Natural Earth (pubblico dominio).
# uso: genera_pianeti.py ne_lowres.shp
import numpy as np, cv2, sys, os, shapefile
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','tex'); rng=np.random.default_rng(11)
def rumore(w,h,base,ott,seme=0):     # rumore periodico in x
    g=np.random.default_rng(seme); o=np.zeros((h,w),np.float32); a=1;t=0
    for k in range(ott):
        n=base*2**k
        if n>w//2: break
        q=g.random((max(2,n//2)+1,n),np.float32); q=np.hstack([q[:,-2:],q,q[:,:2]])
        z=cv2.resize(q,(int(w*(n+4)/n),h),interpolation=cv2.INTER_CUBIC); s=int(w*2/n); o+=a*z[:,s:s+w]; t+=a; a*=.55
    o/=t; return np.clip((o-o.min())/(o.max()-o.min()),0,1)
def sal(a,n,q=86): cv2.imwrite(f'{R}/{n}',(np.clip(a,0,1)[...,::-1]*255).astype(np.uint8) if a.ndim==3 else (np.clip(a,0,1)*255).astype(np.uint8),[cv2.IMWRITE_JPEG_QUALITY,q])
W,H=2048,1024
terra=np.zeros((H*2,W*2),np.uint8)
for s in shapefile.Reader(sys.argv[1]).shapes():
    p=np.array(s.points); pr=list(s.parts)+[len(p)]
    for a,b in zip(pr[:-1],pr[1:]):
        q=p[a:b]; xy=np.stack([(q[:,0]+180)/360*W*2,(90-q[:,1])/180*H*2],1).astype(np.int32); cv2.fillPoly(terra,[xy],255)
terra=cv2.resize(cv2.GaussianBlur(terra,(0,0),1.5),(W,H),interpolation=cv2.INTER_AREA).astype(np.float32)/255
n1=rumore(W,H,8,8,1); n2=rumore(W,H,24,6,2)
terra=np.clip((terra+(n2-.5)*.35-.35)*6,0,1)
lat=np.abs(np.linspace(90,-90,H))[:,None]*np.ones((1,W)); l=lat+(n1-.5)*26
def c(*x): return np.array(x,np.float32)/255
verde,bosco,sab,tund,neve=c(62,86,44),c(36,62,34),c(176,146,96),c(104,104,78),c(232,236,240)
col=np.where((l<12)[...,None],bosco,verde)
d=np.clip(1-np.abs(l-24)/9,0,1)[...,None]*np.clip((n1-.35)*4,0,1)[...,None]; col=col*(1-d)+sab*d
t=np.clip((l-50)/12,0,1)[...,None]; col=col*(1-t)+tund*t
b=np.clip((n2-.45)*2.5,0,1)[...,None]*.5; col=col*(1-b)+c(120,106,78)*b
v=np.clip((l-66)/6,0,1)[...,None]; col=col*(1-v)+neve*v
fondo=cv2.GaussianBlur(terra,(0,0),14)[...,None]; mare=c(14,38,78)*(1-fondo)+c(34,86,116)*fondo
ban=np.clip((l-74)/5,0,1)[...,None]; mare=mare*(1-ban)+neve*ban
sal(mare*(1-terra[...,None])+col*terra[...,None],'terra.jpg')
# nuvole: rumore stirato e ritorto
yy,xx=np.mgrid[0:H,0:W].astype(np.float32); a=rumore(W,H,10,8,5); b=rumore(W,H,6,5,6); k=rumore(W,H,5,4,7)
n=cv2.remap(np.hstack([a,a,a]),xx+W+(b-.5)*260,np.clip(yy+(k-.5)*200,0,H-1),cv2.INTER_LINEAR)
fa=.5+.5*np.cos(np.radians(lat*6)); n=np.clip((n-.50+.10*fa)*3.4,0,1)**1.3; sal(cv2.resize(n,(1024,512),interpolation=cv2.INTER_AREA),'terra_nuvole.jpg',80)
def crateri(w,h,num,rm,rM,sfera=True,seme=3,pot=2.2):
    g=np.random.default_rng(seme); z=np.zeros((h,w),np.float32); al=np.zeros((h,w),np.float32)
    for i in range(num):
        r=rm*(1-g.random())**(-1/pot); r=min(r,rM); cy=g.random()*h; cx=g.random()*w; sx=1/max(.15,np.sin(np.pi*cy/h)) if sfera else 1
        R0=r*(6 if i%97==0 else 2.2); y0,y1=int(cy-R0),int(cy+R0)+1; x0,x1=int(cx-R0*sx),int(cx+R0*sx)+1
        ys=np.arange(y0,y1); xs=np.arange(x0,x1); Y=ys if not sfera else np.clip(ys,0,h-1); d=np.sqrt(((xs-cx)/sx)[None]**2+((ys-cy))[:,None]**2)/r
        f=np.where(d<1,(d**2-1)*.75+.25,.25*np.exp(-(d-1)*3.2))*r; f[d>2.1]=0
        ix=np.ix_(Y%h,xs%w); z[ix]=z[ix]*np.where(d<1,.35,1)+f
        if R0>r*3: al[ix]+=np.exp(-d*.7)*np.clip(.6+.5*np.sin(np.arctan2(ys[:,None]-cy,(xs[None]-cx)/sx)*13+i),0,1)*.35
        if r>rM*.4 and not i%3: z[ix]+=np.exp(-(d*5)**2)*r*.35
    return z,al
def rilievo(z,k): gy,gx=np.gradient(z); return gx*k,gy*k
W2,H2=2048,1024
z,al=crateri(W2,H2,9000,2.2,60); mari=np.clip((rumore(W2,H2,5,5,21)-.52)*5,0,1)*np.clip(1.25-np.abs(np.linspace(-1,1,H2))[:,None]*1.2,0,1); z2=cv2.GaussianBlur(z,(0,0),.8)*(1-.75*mari)
gx,gy=rilievo(z2,.55); base=.50-.20*mari+(rumore(W2,H2,32,6,22)-.5)*.16+al*(1-.5*mari)
omb=np.clip(1+(gx*.5+gy*.35),.45,1.5); g=np.clip(base*omb,0,1); sal(np.stack([g*1.02,g,g*.96],-1),'luna_mappa.jpg',84)
# suolo lunare ripetibile + quote
N=1024; z,al=crateri(N,N,1600,2.0,46,False,31,2.0); rr=np.random.default_rng(4); fin=cv2.resize(rr.random((N//2,N//2),np.float32),(N,N))
gx,gy=rilievo(cv2.GaussianBlur(z,(0,0),.7),.5); g=np.clip((.46+(fin-.5)*.10+(rumore(N,N,8,6,9)-.5)*.14)*np.clip(1+gx*.55+gy*.2,.4,1.5),0,1); sal(np.stack([g*1.02,g,g*.95],-1),'suolo_luna.jpg',84)
m=rumore(1024,512,7,7,40); m2=rumore(1024,512,18,6,41); la=np.abs(np.linspace(-1,1,512))[:,None]
k=np.clip((m-.35)*2.2,0,1)[...,None]; mar=c(176,92,52)*(1-k)+c(104,56,40)*k; mar=mar*(.82+.36*m2[...,None]); po=np.clip((la+(m2-.5)*.12-.88)*14,0,1)[...,None]; sal(mar*(1-po)+c(236,232,226)*po,'marte.jpg')
yy,xx=np.mgrid[0:512,0:1024].astype(np.float32); v=cv2.remap(np.hstack([m,m,m]),xx*.5+1024+(m2-.5)*120+np.abs(yy-256)*.8,np.clip(yy*1.0+(m2-.5)*40,0,511),cv2.INTER_LINEAR); v=cv2.GaussianBlur(v,(0,0),3)[...,None]
sal(c(226,196,140)*v*.55+c(206,170,112)*(1-v*.55),'venere.jpg')
