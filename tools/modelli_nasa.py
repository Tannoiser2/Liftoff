# Prepara i modelli 3D della NASA per il gioco (pip install bpy). Sorgenti: github.com/nasa/NASA-3D-Resources, liberi e senza copyright,
# gia' decompressi (senza Draco) in una cartella. Uso: modelli_nasa.py CARTELLA_GLB
import bpy, sys, os, math
from mathutils import Vector, Matrix
S=sys.argv[1]; O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','modelli')
def apri(b):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f'{S}/{b}.glb')
    ms=[o for o in bpy.data.objects if o.type=='MESH']
    for o in ms: mw=o.matrix_world.copy(); o.parent=None; o.matrix_world=mw
    bpy.ops.object.select_all(action='DESELECT')
    for o in ms: o.select_set(True)
    bpy.context.view_layer.objects.active=ms[0]; bpy.ops.object.make_single_user(object=True,obdata=True); bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    for o in list(bpy.data.objects):
        if o.type!='MESH': bpy.data.objects.remove(o)
    for i in bpy.data.images:
        if max(i.size)>1024: k=1024/max(i.size); i.scale(int(i.size[0]*k),int(i.size[1]*k))
    return ms
def zc(o): q=[v.co for v in o.data.vertices]; return sum((v for v in q),Vector())/max(1,len(q))
def unisci(l,n):
    bpy.ops.object.select_all(action='DESELECT')
    for o in l: o.select_set(True)
    bpy.context.view_layer.objects.active=l[0]
    if len(l)>1: bpy.ops.object.join()
    o=bpy.context.view_layer.objects.active; o.name=n; o.data.name=n; return o
def taglia(o,asse,q,n1,n2):      # divide in due lungo un asse: n1 sotto, n2 sopra
    d=o.copy(); d.data=o.data.copy(); bpy.context.collection.objects.link(d); no=[0,0,0]; no[asse]=1; co=[0,0,0]; co[asse]=q
    for e,sopra,n in((o,False,n1),(d,True,n2)):
        bpy.ops.object.select_all(action='DESELECT'); e.select_set(True); bpy.context.view_layer.objects.active=e; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.mesh.bisect(plane_co=co,plane_no=no,clear_inner=sopra,clear_outer=not sopra,use_fill=False); bpy.ops.object.mode_set(mode='OBJECT'); e.name=n; e.data.name=n
    return o,d
def alleggerisci(o,tri):
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=1e-5*max(o.dimensions)); bpy.ops.object.mode_set(mode='OBJECT')
    n=sum(len(p.vertices)-2 for p in o.data.polygons)
    if n>tri: m=o.modifiers.new('d','DECIMATE'); m.ratio=tri/n; bpy.ops.object.modifier_apply(modifier='d')
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(38))
def trasf(l,m):
    for o in l: o.data.transform(m); o.data.update()
def salva(n):
    for m in bpy.data.materials:
        if m.node_tree:
            for k in m.node_tree.nodes:
                if k.type=='BSDF_PRINCIPLED':
                    k.inputs['Roughness'].default_value=max(.45,k.inputs['Roughness'].default_value) if not k.inputs['Roughness'].is_linked else .6
                    if not k.inputs['Metallic'].is_linked: k.inputs['Metallic'].default_value=min(.35,k.inputs['Metallic'].default_value)
    f=f'{O}/{n}.glb'; bpy.ops.export_scene.gltf(filepath=f,export_format='GLB',export_animations=False,export_image_format='JPEG',export_jpeg_quality=84,export_skins=True)
    print('FATTO',n,os.path.getsize(f)//1000,'KB',{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.data.objects if o.type=='MESH'})
T=Matrix.Translation; K=Matrix.Scale; Rx=lambda a:Matrix.Rotation(a,4,'X'); Ry=lambda a:Matrix.Rotation(a,4,'Y')
# --- modulo lunare: stadio di discesa e di risalita
ms=apri('Apollo_Lunar_Module')
for m in bpy.data.materials:      # la pellicola dorata e' ambra, non giallo limone
    if m.node_tree:
        for k in m.node_tree.nodes:
            if k.type=='BSDF_PRINCIPLED':
                c=k.inputs['Base Color'].default_value
                if c[0]>.3 and c[1]>.25 and c[2]<c[1]*.5 and not k.inputs['Base Color'].is_linked: k.inputs['Base Color'].default_value=(.50,.27,.055,1); k.inputs['Metallic'].default_value=.35; k.inputs['Roughness'].default_value=.45
giu=[o for o in ms if zc(o).z<2.33]; su=[o for o in ms if not o in giu]; a=unisci(giu,'giu'); b=unisci(su,'su')
alleggerisci(a,11000); alleggerisci(b,12000); trasf([a,b],K(1.3,4)@T((0,0,-2.05))); salva('lem')
# --- capsula a un posto (Friendship 7)
ms=apri('Atlas_6_Friendship_7'); ms=[o for o in ms if not(len(o.data.polygons)==760 and o.dimensions.z<.12)] or ms
for o in list(bpy.data.objects):
    if not o in ms: bpy.data.objects.remove(o)
o=unisci(ms,'x'); a,b=taglia(o,2,2.72,'servizio','capsula'); alleggerisci(a,3000); alleggerisci(b,7000); trasf([a,b],K(.315,4)@T((.085,.655,-2.75))); salva('mercury')
# --- capsula a due posti (Gemini)
o=unisci(apri('Gemini'),'x'); a,b=taglia(o,2,6.35,'servizio','capsula'); alleggerisci(a,7000); alleggerisci(b,8000); trasf([a,b],K(.40,4)@T((-.06,0,-6.35))); salva('gemini')
# --- Apollo e Soyuz, separati
def asse(seg,cx,cy,cz,s): return K(s,4)@Ry(seg*math.pi/2)@T((-cx,-cy,-cz))
o=unisci(apri('Apollo_Soyuz'),'x'); a,r=taglia(o,0,-3.42,'servizio','r'); b,r=taglia(r,0,-.50,'capsula','r'); bpy.data.objects.remove(r); alleggerisci(a,9000); alleggerisci(b,5000); trasf([a,b],asse(-1,-3.42,.03,.23,.69)); salva('apollo')
o=unisci(apri('Apollo_Soyuz'),'x'); r,o=taglia(o,0,1.95,'r','x'); bpy.data.objects.remove(r); a,b=taglia(o,0,3.95,'orbitale','x2'); c,d=taglia(b,0,6.15,'capsula','servizio')
for e in(a,c,d): alleggerisci(e,5000)
trasf([a,c,d],asse(1,6.15,.035,.24,1.0)); salva('soyuz')
# --- bersaglio d'attracco (Agena), sonda planetaria, navetta
o=unisci(apri('Agena_Target_Vehicle'),'corpo'); alleggerisci(o,9000); trasf([o],T((0,0,1.25))@K(.27,4)@Rx(-math.pi/2)@T((-.0,14.08,-2.62))); salva('agena')
o=unisci(apri('Mars_Global_Surveyor'),'corpo'); alleggerisci(o,6000); trasf([o],K(.75,4)@Matrix.Rotation(math.pi/2,4,'Z')); salva('orbiter')
o=unisci(apri('Space_Shuttle_B'),'corpo'); c=zc(o); lo=min(v.co.z for v in o.data.vertices); hi=max(v.co.z for v in o.data.vertices); cx=(min(v.co.x for v in o.data.vertices)+max(v.co.x for v in o.data.vertices))/2; print('navetta y',min(v.co.y for v in o.data.vertices),max(v.co.y for v in o.data.vertices),c)
alleggerisci(o,2476); trasf([o],K(7.2/(hi-lo),4)@Rx(math.pi)@T((-cx,-c.y,-(lo+hi)/2))); 
def tinta(n,c):
    m=bpy.data.materials.new(n); m.use_nodes=True; m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=c; m.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.8; o.data.materials.append(m); return len(o.data.materials)-1
bi,ne,gr=tinta('bianco',(.62,.63,.64,1)),tinta('piastrelle',(.025,.026,.03,1)),tinta('ugelli',(.12,.12,.13,1))
for p in o.data.polygons:      # piastrelle scure sotto, sul muso e sui bordi d'attacco (dopo la rotazione il ventre guarda -Z o +Z)
    c=p.center; p.material_index=gr if c.z<-3.05 and abs(c.x)<.9 and p.normal.z<-.2 else (ne if p.normal.y>.35 or c.z>3.25 else bi)
salva('navetta')
# --- tute con scheletro
def tuta(src,n,tri,m0,g):
    o=unisci(apri(src),'tuta'); trasf([o],m0)
    if n=='tuta_cabina':        # via la maglia azzurra nascosta sotto la tuta, nomi utili per il colore di ogni nazione
        import bmesh
        for k,m in enumerate(o.data.materials):
            c=[q for q in m.node_tree.nodes if q.type=='BSDF_PRINCIPLED'][0].inputs['Base Color'].default_value
            if c[2]>c[0]*2:
                bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.material_index==k and abs(f.calc_center_median().x)<.31 and f.calc_center_median().z<1.62],context='FACES'); bm.to_mesh(o.data); bm.free()
            if c[0]>c[2]*4 and c[1]>.15: m.name='guscio%d'%k
    alleggerisci(o,tri); ar=bpy.data.armatures.new('ossa'); A=bpy.data.objects.new('ossa',ar); bpy.context.collection.objects.link(A); bpy.ops.object.select_all(action='DESELECT'); A.select_set(True); bpy.context.view_layer.objects.active=A; bpy.ops.object.mode_set(mode='EDIT')
    B=[('spina',None,(0,0,g['anca'][1]),(0,0,g['spalla'][2]+.02),.19),('testa','spina',(0,0,g['spalla'][2]+.10),(0,0,g['alto']),.15)]
    for s,k in((1,'S'),(-1,'D')):
        f=lambda p:(p[0]*s,p[1],p[2]); ax=(g['anca'][0]*s,g['anca'][2],g['anca'][1]); kx=(g['gin'][0]*s,g['gin'][2],g['gin'][1])
        B+=[('braccio'+k,'spina',f(g['spalla']),f(g['gomito']),.075),('avambraccio'+k,'braccio'+k,f(g['gomito']),f(g['mano']),.06),('coscia'+k,'spina',ax,kx,.11),('tibia'+k,'coscia'+k,kx,(kx[0],kx[1],.03),.10)]
    for nm,pa,h,t,r in B:
        e=ar.edit_bones.new(nm); e.head=h; e.tail=t
        if pa: e.parent=ar.edit_bones[pa]
    bpy.ops.object.mode_set(mode='OBJECT')
    vg={b[0]:o.vertex_groups.new(name=b[0]) for b in B}
    import collections; pa_=list(range(len(o.data.vertices)))
    def rad(i):
        while pa_[i]!=i: pa_[i]=pa_[pa_[i]]; i=pa_[i]
        return i
    for e in o.data.edges: pa_[rad(e.vertices[0])]=rad(e.vertices[1])
    iso=collections.defaultdict(list)
    for v in o.data.vertices: iso[rad(v.index)].append(v.co)
    largo={k:(min(c.x for c in l),max(c.x for c in l)) for k,l in iso.items()}      # i pezzi a cavallo del centro sono busto: non seguono le braccia
    print(n,'isole',len(iso),sorted(((len(l),round(largo[k][0],2),round(largo[k][1],2),round(min(c.z for c in l),2),round(max(c.z for c in l),2)) for k,l in iso.items()),reverse=True)[:9])
    for v in o.data.vertices:
        lg=largo[rad(v.index)]; busto=lg[0]<-.05 and lg[1]>.05 and 'tr' in g
        w=[]
        for nm,pa,h,t,r in B:
            h=Vector(h); t=Vector(t); d=t-h; k=max(0,min(1,(v.co-h).dot(d)/d.dot(d))); q=(v.co-h-d*k); q=Vector((q.x,q.y*.75,q.z)).length
            lato=nm[-1]; 
            if lato=='S' and v.co.x<-.02 and nm!='testa' or lato=='D' and v.co.x>.02: continue
            if nm.startswith(('coscia','tibia')) and v.co.z>g['anca'][1]+.14: continue
            if nm in('spina','testa') and v.co.z<g['anca'][1]-.12: continue
            if nm.startswith(('braccio','avamb')) and 'tr' in g:
                if 'isole' in g:
                    if busto and not(nm.startswith('braccio') and abs(v.co.x)>.235 and v.co.z>1.25): continue
                    if lg[0]<-.05 and lg[1]>.05 and not busto or v.co.z<.98 and v.co.y>-.2: continue
                elif abs(v.co.x)<g['tr'] and v.co.z<g['spalla'][2]-.08: continue
            w.append((1/max(.006,q-r*.55)**3.2,nm))
        w.sort(reverse=True); w=w[:4]; tt=sum(x[0] for x in w)
        for x,nm in w:
            if x/tt>.02: vg[nm].add([v.index],x/tt,'REPLACE')
    if 'tr' in g:
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.mode_set(mode='WEIGHT_PAINT'); bpy.ops.object.vertex_group_smooth(group_select_mode='ALL',factor=.5,repeat=8); bpy.ops.object.vertex_group_limit_total(limit=4); bpy.ops.object.vertex_group_normalize_all(lock_active=False); bpy.ops.object.mode_set(mode='OBJECT')
    o.parent=A; mo=o.modifiers.new('a','ARMATURE'); mo.object=A; salva(n)
tuta('Astronaut','tuta_spazio',6400,K(1.95/74.26,4)@T((0,0,37.13)),dict(alto=1.93,anca=(.16,.80,0),gin=(.18,.45,-.04),spalla=(.27,-.02,1.37),gomito=(.55,-.10,1.36),mano=(.86,-.22,1.30)))
tuta('Z2_Spacesuit','tuta_luna',13000,T((0,.08,0)),dict(tr=.225,isole=1,alto=1.9,anca=(.14,.86,0),gin=(.15,.47,.03),spalla=(.25,.02,1.44),gomito=(.33,-.10,1.20),mano=(.32,-.46,1.08)))
tuta('Advanced_Crew_Escape_Suit','tuta_cabina',12000,Matrix.Rotation(math.pi,4,'Z')@T((1.12,4.74,0)),dict(tr=.20,alto=1.95,anca=(.13,.94,0),gin=(.14,.52,0),spalla=(.20,0,1.46),gomito=(.37,.02,1.22),mano=(.36,-.05,.98)))
