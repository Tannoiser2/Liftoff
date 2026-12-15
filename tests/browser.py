#!/usr/bin/env python3
"""Prova nel browser: due schede, una apre la stanza e l'altra entra (rete=locale). Serve playwright e build/web pronta.
Uso: python3 tests/browser.py [cartella scatti]"""
import http.server, threading, functools, sys, os, time
from playwright.sync_api import sync_playwright
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'build', 'web'); out = sys.argv[1] if len(sys.argv) > 1 else '/tmp'
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
srv = http.server.ThreadingHTTPServer(('127.0.0.1', 8123), functools.partial(H, directory=D)); threading.Thread(target=srv.serve_forever, daemon=True).start()
U = 'http://127.0.0.1:8123/?rete=locale&auto'
with sync_playwright() as p:
    b = p.chromium.launch(executable_path='/usr/bin/google-chrome', args=['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--no-sandbox', '--disable-background-timer-throttling', '--disable-renderer-backgrounding'])
    c = b.new_context(viewport={'width': 1280, 'height': 800}); err = []
    def apri(u):
        q = c.new_page(); q.on('console', lambda m: err.append(m.text) if m.type == 'error' else None); q.on('pageerror', lambda e: err.append(str(e))); q.goto(u); q.wait_for_selector('#avvio', state='detached', timeout=120000); time.sleep(6); return q
    def tocca(q, x, y, s=3): q.bring_to_front(); q.mouse.move(x, y); q.mouse.down(); time.sleep(.15); q.mouse.up(); time.sleep(s)
    a = apri(U); a.screenshot(path=f'{out}/w1.png')
    tocca(a, 240, 380); a.screenshot(path=f'{out}/w2.png')
    tocca(a, 358, 382); tocca(a, 960, 690, 5); a.screenshot(path=f'{out}/w3.png'); k = a.evaluate('FR.codice()'); print('stanza', k)
    g = apri(U + '&s=' + k); g.screenshot(path=f'{out}/w4.png'); tocca(g, 640, 382, 4); g.screenshot(path=f'{out}/w5.png')
    a.bring_to_front(); time.sleep(3); a.screenshot(path=f'{out}/w6.png'); 
    import json; json.dump(err, open(f'{out}/werr.json', 'w')); print('errori', err[:8])
    if len(sys.argv) > 2:
        exec(open(sys.argv[2]).read())
    b.close()
