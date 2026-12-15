# Impagina le carte (63x88 mm) con Chrome: carte/*.jpg per il gioco.
import json,os,sys
from playwright.sync_api import sync_playwright
R=os.path.abspath(os.path.dirname(os.path.abspath(__file__))+'/..')
CAT={'R':('Ricerca','#1f6467'),'S':('Spionaggio','#2c3439'),'P':('Politica','#a84a1b'),'F':('Fondi','#9a6c14'),'E':('Equipaggio','#37587c'),'G':('Guasto','#962a1b')}
ICO={'R':'<path d="M9 3h6M10 3v6l-5 10a1.6 1.6 0 0 0 1.5 2.3h11A1.6 1.6 0 0 0 19 19L14 9V3M7.6 15h8.8"/>','S':'<path d="M2 12s4-6.5 10-6.5S22 12 22 12s-4 6.5-10 6.5S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
'P':'<path d="M3 9.5 12 4l9 5.5zM5.5 10v8M10 10v8M14 10v8M18.500 10v8M3 20.500h18"/>','F':'<ellipse cx="12" cy="6.5" rx="7.5" ry="3"/><path d="M4.500 6.500v5.500c0 1.700 3.400 3 7.500 3s7.500-1.300 7.500-3V6.500M4.500 12v5.500c0 1.700 3.400 3 7.500 3s7.500-1.300 7.500-3V12"/>',
'E':'<path d="M5 20v-8a7 7 0 0 1 14 0v8zM8 11.500h8v4H8z"/>','G':'<path d="M12 3 22 20.500H2zM12 9.500v5M12 17.200v.6"/>'}
# punto da tenere in vista quando l'illustrazione orizzontale viene ritagliata (percentuale da sinistra)
FUOCO={'spionaggio':70,'slancio':88,'ordine':48,'sabotaggio':62,'sociali':45,'corruzione':72,'arresto':60,'collaudo':50,'fuga':60,'progresso':12,'scoperta':22,'controspionaggio':55,'errore':38,'media':42,'investimento':55}
CSS='''@font-face{font-family:Mi;src:url(file://%s/font/Michroma-Regular.ttf)}@font-face{font-family:B;src:url(file://%s/font/B612-Regular.ttf)}@font-face{font-family:B;font-weight:700;src:url(file://%s/font/B612-Bold.ttf)}
*{box-sizing:border-box;margin:0}body{width:756px;height:1056px;background:#14181a;font-family:B}
.c{width:756px;height:1056px;padding:26px;display:flex;flex-direction:column;background:#14181a;border-radius:36px}
.a{position:relative;flex:1;min-height:0;background-size:cover;background-position:center 30%%;border-radius:18px 18px 0 0}
.t{position:absolute;left:0;top:26px;display:flex;align-items:center;gap:12px;background:var(--k);color:#fff4e0;font:700 26px B;padding:10px 24px 10px 20px;border-radius:0 8px 8px 0}
.t svg{width:36px;height:36px;fill:none;stroke:#fff4e0;stroke-width:1.9;stroke-linecap:round;stroke-linejoin:round}
h1{font:400 40px/1.15 Mi;color:#fff4e0;background:var(--k);padding:18px 30px 20px;white-space:nowrap}
p{background:#f0e9d2;color:#20261f;font-size:30px;line-height:1.36;padding:24px 30px 26px}p.s{font-size:27px}
.f p{border-radius:0 0 18px 18px}
.b{display:grid;grid-template-columns:repeat(4,1fr);background:#14181a;gap:5px;padding-top:5px}
.b div{background:#d9d0b2;text-align:center;padding:9px 0 12px;color:#20261f}.b div:first-child{border-radius:0 0 0 18px}.b div:last-child{border-radius:0 0 18px 0}
.b i{display:block;font:400 22px B;color:#4d5349}.b b{font:400 35px Mi}.n b{color:#962a1b}.u b{color:#1d5b3a}''' % (R,R,R)
def carta(x):
    k=x['categoria']; b=x['budget']
    r=''.join(f'<div class="{"n" if v<0 else "u"}"><i>{e}</i><b>{"-" if v<0 else "+"}{abs(v)}</b></div>' for e,v in zip(['0-50','51-100','101-150','oltre 150'],b)) if b else ''
    return f'''<meta charset=utf-8><style>{CSS}</style><div class="c {'' if b else 'f'}" style="--k:{CAT[k][1]}"><div class=a style="background-image:url(file://{R}/tools/img_carte/{x['immagine']}.jpg);background-position-x:{FUOCO.get(x['immagine'],50)}%"><div class=t><svg viewBox="0 0 24 24">{ICO[k]}</svg>{CAT[k][0]}</div></div>
<h1>{x['titolo']}</h1><p class="{'s' if len(x['testo'])>165 else ''}">{x['testo']}</p>{f'<div class=b>{r}</div>' if b else ''}</div><script>const h=document.querySelector('h1');let s=40;while(h.scrollWidth>h.clientWidth)h.style.fontSize=--s+'px'</script>'''
if __name__=='__main__':
    D=json.load(open(R+'/dati/eventi.json')); solo=[int(v) for v in sys.argv[1:]]
    with sync_playwright() as p:
        b=p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--no-sandbox','--allow-file-access-from-files']); g=b.new_page(viewport={'width':756,'height':1056})
        g.goto('file://'+R+'/tools/vuoto.html')
        for x in D:
            if solo and x['id'] not in solo: continue
            open(R+'/tools/vuoto.html','w').write(carta(x)); g.goto('file://'+R+'/tools/vuoto.html'); g.evaluate('document.fonts.ready')
            o=g.evaluate("[document.querySelector('.c').scrollHeight,document.querySelector('.a').clientHeight]")
            if o[0]>1056 or o[1]<330: print('STRETTA',x['id'],x['titolo'],o)
            g.screenshot(path=f"{R}/carte/{x['id']:02d}.jpg",type='jpeg',quality=86)
        b.close()
    os.remove(R+'/tools/vuoto.html')
