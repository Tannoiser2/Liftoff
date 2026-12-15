# Liftoff!

Versione digitale di *Liftoff!* (Fritz Bronner, Task Force Games 1989) in Godot 4.7: la corsa alla Luna dal 1956 al 1975, da 1 a 4 giocatori.
Uso privato nella ludoteca. Per distribuirla ad altri serve il permesso dell'autore, oppure nome e testi propri.

## Le due versioni

- **Classica**: il regolamento del 1989, venti passi per l'allunaggio, tabelle dei guasti avanzate o semplici, soccorsi, ordini del governo, 64 carte Evento.
- **Reborn**: si parte nel 1957 con razzo e satellite già avviati. Con un equipaggio a bordo ogni guasto è una crisi: riparare, proseguire perdendo 8 punti, oppure rientrare. La ricerca vale da 2 a 4 punti a dado. Dopo un disastro si perdono al massimo 12 punti e il tetto della ricerca sale di 2. Astronauti con un mestiere, servizi segreti, missioni con un alleato.

## Scelte di regolamento (Classica)

- Dove il Foglio di Ricerca e Sviluppo e il testo discordano vale il foglio (tute 18 MB, razzo a tre stadi 60%, capsula a tre posti 20% con la sola monoposto). Attracco: massimo 98%.
- Acquisti, ricerca, dichiarazione e missioni si fanno in un solo piano per giocatore, in ordine di budget.
- Lancio dichiarato e non fatto: -3 MB. Missione fallita senza equipaggio: -3 MB, veicolo perduto.
- Se è perduto il modulo lunare muore chi è a bordo, la capsula torna a casa. Il soccorso parte subito o mai (montaggio d'emergenza: 50%, e 5 punti in meno).
- Missione congiunta della carta 64: vale la tecnologia migliore, premi e penalità si dividono. Il costo dell'hardware resta a chi lancia.
- Nessun allunaggio entro il 1975: vince il programma più glorioso (regola della casa).
- Non ci sono: Capitalismo (vendita di tecnologia), incontro orbitale non pianificato, regole introduttive.

## Com'è fatto

- `scripts/dati.gd` numeri, `motore.gd` regole e stato (un dizionario JSON), `volo.gd` passi e tabelle dei guasti, `eventi.gd` carte, `ia.gd` i quattro direttori.
- `scripts/scena_*.gd` scene 3D: lancio, spazio, cabina, Luna, rientro. `razzo.gd` e `rampa.gd` modelli costruiti a codice, `nave.gd` veicoli e tute (modelli della NASA), `regia.gd` telecamera (mouse e tocco).
- `scripts/guasti.gd` il catalogo: ogni esito delle tabelle ha la sua scena e le sue voci. `tests/guasti.gd` controlla che non ne manchi nessuno.
- `scripts/traiettoria.gd` il volo visto dalla mappa, `spazioporto.gd` officine, hangar e rampe dietro al piano dell'anno.
- `scripts/gioco.gd` giro del gioco, menu, rete; `piano.gd` programmi e progetto dei voli; `stile.gd` console.
- Opzioni: quali scene vedere (tutte, anche dei rivali, per partenza) e ritmo (calmo, svelto, avanti a mano). Chi gioca online mette in coda gli stati: nessuna scena viene tagliata.
- Sala proiezioni (menu): ogni scena a richiesta, per le quattro nazioni.
- `web/js/ponte.js` stanza su Firebase (radice `liftoff/rooms`): chi apre la stanza fa girare regole e avversari, gli altri mandano i comandi.

## Prove

```
godot --headless --path . -s tests/compila.gd
godot --headless --path . -s tests/regole.gd
godot --headless --path . -s tests/guasti.gd -- 160
godot --headless --path . -s tests/sim.gd -- 60 [reborn]
godot --headless --path . --fixed-fps 30 res://tests/_auto.tscn -- foto=1 senza_salvataggi [reborn]
tools/costruisci_web.sh && python3 tests/browser.py /tmp
python3 tools/controlla_glifi.py
```

La pubblicazione su GitHub Pages parte a mano (Actions, Pubblica) o con un commit che contiene `[pubblica]`.
Coste dei continenti: Natural Earth (pubblico dominio).

## Modelli 3D

Tute, capsule Mercury, Gemini e Apollo, Soyuz, modulo lunare, Agena, navetta e sonda vengono da [NASA 3D Resources](https://github.com/nasa/NASA-3D-Resources), liberi e senza copyright: crediti NASA. Il gioco non è fatto né approvato dalla NASA.
`tools/modelli_nasa.py` (con `pip install bpy`) li divide in pezzi, li alleggerisce e mette lo scheletro alle tute; `tools/insegne.py` ci dipinge scritte e bandiere delle altre nazioni.
