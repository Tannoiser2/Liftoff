#!/usr/bin/env python3
"""Ogni carattere usato nei testi deve esistere nei tre font del gioco (niente quadratini)."""
import glob, os, re, sys
from fontTools.ttLib import TTFont
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); testo = open(R + '/dati/eventi.json', encoding='utf-8').read()
for f in glob.glob(R + '/scripts/*.gd'):
    src = '\n'.join(l for l in open(f, encoding='utf-8').read().splitlines() if not l.strip().startswith('#'))
    testo += ''.join(re.findall(r'"((?:[^"\\]|\\.)*)"', src))
car = {c for c in testo if ord(c) > 31}; ko = 0
for f in ['Michroma-Regular', 'B612-Regular', 'B612-Bold']:
    m = [c for c in sorted(car) if ord(c) not in TTFont(f'{R}/font/{f}.ttf').getBestCmap()]
    print(f, 'mancano ' + ' '.join(m) if m else f'tutti i {len(car)} caratteri presenti'); ko += len(m)
sys.exit(1 if ko else 0)
