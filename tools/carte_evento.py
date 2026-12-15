# Le 64 carte Evento: testi tradotti dalle scansioni, con gli stessi valori di budget.
# categoria: R ricerca, S spionaggio, P politica, F fondi, E equipaggio, G guasto
import json,os
Q=os.path.dirname(os.path.abspath(__file__))+'/../dati/eventi.json'
C=[]
def c(tit,cat,img,*varianti):
    for testo,b in varianti: C.append(dict(id=len(C)+1,titolo=tit,categoria=cat,immagine=img,testo=testo,budget=b))
c('Scoperta scientifica','R','scoperta',
 ('Grande progresso nel tuo programma capsule più avanzato. Tira 6 dadi e aggiungi il risultato alla sua sicurezza.',[30,10,5,-1]),
 ('Grande progresso nel tuo programma razzi più avanzato. Tira 6 dadi e aggiungi il risultato alla sua sicurezza, senza superare il massimo di ricerca.',[15,7,-10,-1]),
 ('Grande progresso nella tua capsula o nel tuo modulo lunare più avanzato, a scelta. Tira 6 dadi e aggiungi il risultato alla sua sicurezza, senza superare il massimo di ricerca.',[20,7,-7,-1]),
 ('Progresso scientifico in uno dei tuoi programmi, a scelta. Tira 6 dadi e aggiungi il totale alla sua sicurezza.',[20,10,-5,-20]))
s='La tua spia è tornata con informazioni preziose. Puoi portare la sicurezza di un tuo programma allo stesso livello di quello di un altro paese. Scegli tu paese e programma.'
c('Spionaggio','S','spionaggio',(s,[15,5,-5,-20]),(s,[15,7,1,-3]))
s='Una potenza straniera rubava dati dal tuo programma spaziale. Scegli un altro giocatore e un programma: la sua sicurezza scende al livello della tua.'
c('Controspionaggio','S','controspionaggio',(s,[15,1,1,-1]),(s,[15,7,-5,-15]))
f='Un caso fortunato ti ha fatto scoprire in tempo un difetto {}. Conserva questa carta: annulla {}.'
c('Incidente fortunato','R','fortuna',
 (f.format('nel tuo razzo più avanzato','il prossimo guasto di un razzo'),[30,5,-10,-20]),(f.format('nella tua capsula più avanzata','il prossimo guasto di quel programma'),[20,5,-7,-10]),
 (f.format('nel tuo modulo più avanzato','il prossimo guasto di quel programma'),[30,-2,-3,-5]),(f.format('nel tuo satellite o sonda più avanzati','il prossimo guasto di un satellite o di una sonda'),[20,10,5,-3]))
m='Piccolo problema {}. Paga 10 MB oppure perdi {}% di sicurezza nella sua prossima missione.'
c('Problema minore','G','problema',(m.format('al tuo razzo più avanzato',5),[30,5,1,-3]),(m.format('al tuo satellite più avanzato',10),[25,7,5,-1]),(m.format('alla tua capsula più avanzata',3),[25,-2,-3,-20]),(m.format('al tuo razzo più avanzato',5),[25,3,-5,-5]))
c('Programmi sociali','P','sociali',('Il governo taglia i fondi allo spazio a favore dei programmi sociali. Riduci il tuo budget di 50 MB o del 50%: vale il taglio minore.',None))
c('Ordine del governo','P','ordine',
 ('La massima carica del paese pretende un uomo sulla Luna entro tre anni. Aumenta il budget di 30 MB.',None),
 ('Per ordine dei vertici militari il tuo prossimo lancio deve essere un satellite orbitale. Aumenta il budget di 10 MB.',None),
 ('Per ordine della massima carica del governo il tuo prossimo lancio deve avere un equipaggio. Aumenta il budget di 20 MB.',None),
 ('Il governo vuole un civile nella prossima missione. Aumenta il budget di 30 MB, ma la prossima missione che pianifichi deve usare una capsula a più posti con un astronauta nuovo.',None))
c('Corruzione nella ricerca','R','corruzione',('La corruzione ha raggiunto i tuoi laboratori. Quest\'anno sottrai 1 da ogni dado tirato per la ricerca.',[15,-2,-10,-10]))
b=' Aggiungi 1 a ogni dado di ricerca in questo turno.'
c('Slancio alla ricerca','R','slancio',
 ('Hai assunto un grande scienziato da una multinazionale.'+b,[25,3,-3,-5]),('Hai assunto un grande scienziato da una multinazionale.'+b,[25,3,5,-20]),
 ('Le università sfornano una classe di laureati promettenti.'+b,[15,10,1,-3]),('Un premio Nobel lascia la pensione per aiutare la tua corsa allo spazio.'+b,[20,10,1,-20]),
 ('Uno studente si è imbattuto in una grande scoperta.'+b,[20,-2,-7,-5]),('Scienza e matematica ricevono una grande spinta nelle scuole.'+b,[15,3,-5,-15]))
c('Fuga di cervelli','R','fuga',('In poco tempo hai perso diversi ricercatori chiave. Sottrai 2 da ogni dado di ricerca in questo turno.',[30,7,-10,-5]))
p='Una prova a terra finisce male. Togli {}% alla sicurezza {}.'
c('Collaudo fallito','G','collaudo',(p.format(15,'della tua capsula più avanzata'),[20,10,1,-3]),(p.format(15,'del tuo programma razzi più avanzato'),[15,-2,-10,-20]),(p.format(25,'del tuo programma razzi più avanzato'),[20,5,-7,-10]))
c('Evento mediatico','F','media',
 ('Un film in prima serata racconta di marziani attirati dai tuoi razzi. Il clamore allontana gli aspiranti astronauti: per un anno non puoi arruolarne.',[15,5,5,-20]),
 ('Un discorso appassionato del capo dello stato e l\'entusiasmo del pubblico spingono verso la Luna. Aumenta il budget di 30 MB.',None),
 ('Il pubblico vuole la Luna e tutti vogliono volare. Per il resto della partita ogni nuovo astronauta ti costa 1 MB.',[20,3,5,-20]),
 ('Lo spazio è sulla bocca di tutti. Tira due dadi a dieci facce e ricevi altrettanti MB dal pubblico.',[20,5,-5,-10]))
i='Una grande azienda investe nel tuo programma spaziale. Tira un dado a dieci facce e ricevi altrettanti MB.'
c('Investimento privato','F','investimento',(i,[25,10,1,-1]),(i,[25,7,-3,-1]),(i,[20,10,-10,-15]))
c('Sabotaggio','S','sabotaggio',
 ('Una nazione straniera, scelta da te fra gli altri giocatori, ha sabotato la tua capsula più avanzata. Pagale 10 MB oppure perdi 10% di sicurezza della capsula nella prossima missione.',[20,-2,-10,-3]),
 ('Una potenza straniera, scelta da te fra gli altri giocatori, ha sabotato il tuo razzo più avanzato. Pagale 10 MB oppure perdi 20% di sicurezza nel suo prossimo lancio.',[20,10,-3,-5]))
a='Un importante progresso tecnico accelera la produzione. Per tutto quest\'anno compri le unità di hardware a metà prezzo.'
c('Progresso tecnico','R','progresso',(a,[30,3,-7,-10]),(a,[30,3,-7,-20]))
g='Grave battuta d\'arresto {}. Paga subito l\'equivalente di 6 dadi di ricerca di quel programma, oppure perdi {}% di sicurezza nel suo prossimo {}.'
c('Grave battuta d\'arresto','G','arresto',(g.format('nel tuo programma razzi più avanzato',20,'lancio'),[25,1,5,-1]),(g.format('nel tuo programma capsule più avanzato',10,'volo'),[30,1,-5,-15]))
c('Errore di progetto','G','errore',('Un errore di calcolo è sfuggito ai controlli. La tua missione di questo turno ha il 50% di probabilità di esplodere in rampa. Se non hai missioni previste, ignora l\'evento.',[15,7,-10,-10]))
c('Sostegno militare','E','piloti',('Tre dei migliori piloti da caccia passano al programma spaziale. Prendi tre astronauti: iniziano con esperienza 20% invece di 0%.',[15,7,-5,-5]))
c('Corsa agli armamenti','P','armamenti',('Il governo toglie fondi allo spazio per rafforzare l\'esercito. Riduci il tuo budget di 30 MB o del 30%: vale il taglio minore.',None))
c('Defezione','S','defezione',
 ('Il tuo scienziato migliore passa a una potenza straniera. In questo turno sottrai 1 da ogni dado di ricerca; un altro giocatore, scelto da te, aggiunge 1 a ogni suo dado.',[20,3,1,-15]),
 ('Uno scienziato chiave passa a un\'altra nazione. In questo turno sottrai 1 da ogni dado di ricerca; un altro giocatore, scelto da te, aggiunge 1 a ogni suo dado.',[20,5,5,-15]))
c('Visita medica fallita','E','visita',('Un tuo astronauta non supera la visita e per un anno non può volare. Determina a caso chi.',[15,-2,1,-1]))
c('Ritiro dal programma','E','ritiro',('Un tuo astronauta giudica il programma troppo pericoloso e si ritira. Determina a caso chi scartare, poi riduci il budget di 5 MB per la cattiva stampa.',None))
c('Lutto in addestramento','E','lutto',('Il tuo astronauta più esperto muore durante l\'addestramento. Quest\'anno, per i controlli di sicurezza, non puoi lanciare missioni con equipaggio.',[15,1,-7,-1]))
c('Incidente stradale','E','strada',('Un tuo astronauta muore in un incidente d\'auto. Determina a caso chi.',[20,5,-3,-15]))
c('Influenza','E','influenza',('L\'equipaggio titolare del prossimo lancio ha l\'influenza. Serve un equipaggio di riserva al completo, altrimenti il lancio è un fallimento.',[25,7,-10,-25]))
c('Conti in disordine','F','conti',('Un errore contabile fa sparire una montagna di soldi fra le scartoffie. Scarta il 10% dei MB che possiedi in questo momento.',[15,1,-7,-15]))
c('Scoppio ai depositi','G','depositi',('Un\'esplosione distrugge le riserve di propellente. Quest\'anno puoi lanciare una sola missione, qualunque sia il numero delle tue rampe.',[25,10,-10,-25]))
c('Proteste','P','proteste',('Petizioni e cortei contro il programma spaziale: il governo cede. Riduci il tuo budget di 20 MB o del 20%: vale il taglio minore.',None))
c('Tempesta','G','tempesta',('Una violenta tempesta danneggia la rampa principale. Non puoi usarla finché non paghi 15 MB di riparazioni. La seconda e la terza rampa, se le hai, restano attive.',[25,10,-7,-25]))
c('Svolta informatica','R','computer',('I calcolatori rendono più affidabili sonde e satelliti. Aumenta del 5% la sicurezza massima, da ricerca e assoluta, di sonde lunari e satelliti interplanetari.',[15,-2,-7,-15]))
d='Il fornitore principale non consegna. In questo turno non puoi comprare {}.'
c('Ritardo di produzione','G','ritardo',(d.format('capsule né capsule con modulo a quattro posti'),[20,5,-7,-25]),(d.format('razzi'),[20,10,-10,-25]))
c('Programma in affanno','G','affanno',('Togli 10% alla sicurezza della tua capsula più avanzata e 10% a quella del tuo modulo lunare più avanzato.',[15,3,-3,-5]))
c('Svolta diplomatica','P','diplomazia',('La prossima missione che pianifichi deve essere congiunta con un alleato, a tua scelta. Costi e ricompense si dividono a metà. Decidi tu la missione e quale tecnologia usare.',[20,1,-10,-10]))
assert len(C)==64 and len({x['immagine'] for x in C})==33, (len(C),len({x['immagine'] for x in C}))
json.dump(C,open(Q,'w'),ensure_ascii=False,indent=1); print('64 carte, 33 titoli, senza tabella budget:',sum(x['budget'] is None for x in C))
