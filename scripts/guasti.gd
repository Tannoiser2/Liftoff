class_name Guasti
## Il catalogo degli esiti: ogni riga delle tabelle dei guasti ha la sua scena e le sue voci.
## Riga: [lettera, pezzo del testo, motivo, voce all'inizio, voce alla fine].
## Motivi: c: in cabina, s: nello spazio, t: con la tuta (spazio o Luna), l: lancio, m: Luna, r: rientro e recupero.
## tests/guasti.gd controlla che nessun testo di volo.gd resti senza riga e nessun motivo senza scena.

const LISTA := [
	# --- A, decollo
	["A", "grave problema ai motori", "l:perdita", "Perdita di propellente alla base!", "Lancio annullato, si smonta tutto."],
	["A", "risolto in giornata", "l:fermo", "Conto fermato: una spia sul pannello.", "Problema risolto. Il conto riprende."],
	["A", "si riprova a fine turno", "l:tecnici", "Conto fermato. Salgono i tecnici.", "Si riprova più avanti."],
	["A", "seri danni ai motori", "l:danni", "Scoppi nella camera di combustione!", "Motori danneggiati. Si torna in officina."],
	["A", "Equipaggio fuori, razzo spento", "l:spento", "I motori si spengono appena accesi!", "Equipaggio fuori. Nessuno si avvicini."],
	["A", "colpita la squadra a terra", "l:tardivo", "Motori muti. La squadra va a controllare.", "È esploso mentre lavoravano in rampa."],
	["A", "esplosione, equipaggio perduto", "l:scoppio_fermo", "Mancata accensione... odore di carburante!", "Nessuno è riuscito a uscire."],
	["A", "piccolo incendio in rampa", "l:incendio", "", ""],
	["A", "navetta distrutta, equipaggio fuori", "l:rogo", "Grande incendio! Equipaggio alle funi!", "La navetta è perduta, loro sono salvi."],
	["A", "capsula espulsa.", "l:espulsione", "", ""],
	["A", "esplode prima dell'espulsione", "l:rogo", "Grande incendio! Espulsione, espulsione!", "La torre non ha fatto in tempo."],
	["A", "la capsula si stacca e scende", "l:stacca", "", ""],
	["A", "La capsula cade con il razzo", "l:cade", "Lo stadio non si separa!", "La capsula è rimasta agganciata."],
	["A", "La capsula precipita", "l:precipita", "Lo stadio non si separa! Via la capsula!", "Cade senza controllo."],
	["A", "palla di fuoco in rampa", "l:ricade", "", ""],
	["A", "paracadute bruciati", "l:espulsione", "", ""],
	["A", "espulsione perfetta", "l:espulsione", "", ""],
	["A", "i paracadute non si aprono", "l:espulsione", "", ""],
	["A", "esplosione durante la salita", "l:salita", "", ""],
	["A", "la navetta cade in mare", "l:mare", "Motori spenti! Perdiamo quota!", "La navetta è finita in mare."],
	["A", "autodistruzione", "l:devia", "Va verso la città! Non risponde ai comandi!", "Autodistruzione ordinata."],
	["A", "Atterraggio d'emergenza riuscito", "l:plana", "Motori spenti! Navetta libera, si plana!", "Pista d'emergenza in vista. Ce la fanno!"],
	["A", "Atterraggio d'emergenza fallito", "l:plana_ko", "Motori spenti! Navetta libera, si plana!", "Non arriva alla pista..."],
	["A", "una sola orbita bassa", "l:corto", "Un motore si è spento in anticipo!", "Orbita troppo bassa: un giro e poi a terra."],
	["A", "troppo bassa per gli attracchi", "l:corto", "Un motore si è spento in anticipo!", "Orbita bassa, ma si può proseguire."],
	["A", "esplode con 50 o meno", "l:scoppio_fermo", "Qualcosa non va nella struttura...", "Un errore di progetto: il razzo è esploso in rampa."],
	["A", "Mancata accensione: si riprova", "l:spento", "I motori non partono!", "Si riprova alla fine del turno."],
	["A", "Secondo rinvio", "l:spento", "I motori non partono, di nuovo!", "Missione annullata."],
	["A", "Conto alla rovescia fermato", "l:tecnici", "Fermate il conto!", "Si smonta tutto, nessun danno."],
	["A", "il razzo è pronto", "l:tecnici", "Montaggio d'emergenza, si lavora di notte.", "Il razzo è pronto!"],
	["A", "non si riesce a partire", "l:tecnici", "Montaggio d'emergenza, si lavora di notte.", "Non si riesce a partire."],
	# --- E, accensioni orbitali
	["E", "il motore tace", "s:muto", "Accensione... niente.", "Bloccati fra la Luna e la Terra."],
	["E", "spinta insufficiente", "s:fiacca", "La spinta cala! Non basta!", "Si ricade nell'atmosfera."],
	["E", "veicolo fuori controllo", "s:avvita", "Comincia a girare! Non lo tengo!", "Rientro incontrollato."],
	["E", "i computer correggono", "c:computer", "Il computer dà l'allarme, rotta sbagliata!", "Corretta. Ma la missione finisce qui."],
	["E", "motore spento d'autorità", "s:sterza", "Il motore spinge di traverso!", "Spegnete! Si rientra alla cieca."],
	["E", "l'ugello impazzisce", "s:ugello", "L'ugello è impazzito!", "Il veicolo si è spezzato."],
	["E", "Niente orbita: si rientra", "s:fiacca", "La spinta cala! Non basta!", "Niente orbita, si rientra."],
	# --- F, I, J, accensioni di rotta
	["F", "un incendio divampa a bordo", "c:incendio", "Fuoco! Abbiamo fuoco a bordo!", "Silenzio radio."],
	["F", "accensione in ritardo", "s:tosse", "Niente... riproviamo...", "Partito! In ritardo, ma la spinta è buona."],
	["F", "riparato con mezzi di fortuna", "c:ripara", "Cavi, nastro e un manuale: si ripara così.", "Regge, ma si torna a casa."],
	["F", "il motore non riparte", "s:muto", "Accensione... nessuna risposta.", "Siamo bloccati."],
	["F", "Motori compromessi", "s:tosse", "Il motore vibra forte...", "Regge, ma non ripartirà."],
	["F", "Missione annullata: si torna", "s:fiacca", "La spinta cala!", "Missione annullata, si torna."],
	["F", "Allunaggio annullato, si torna", "s:fiacca", "Frenata troppo corta!", "Niente allunaggio, si torna."],
	["F", "Orbita lunare annullata", "s:fiacca", "Frenata troppo corta!", "Niente orbita lunare, si torna."],
	# --- G, attivita' in volo
	["G", "strumenti in avaria", "c:strumenti", "Gli strumenti impazziscono!", "Entra la riserva. Tutto a posto."],
	["G", "strumenti riparati dall'equipaggio", "c:ripara", "Gli strumenti sono morti. Apro il pannello.", "Ecco, di nuovo in vita."],
	["G", "con l'aiuto del controllo", "c:radio_aiuto", "Strumenti morti. Da terra ci dettano la procedura.", "Riparati, un interruttore alla volta."],
	["G", "nessuna voce da terra", "c:strumenti_morti", "Strumenti persi, radio muta.", "Si rientrerà alla cieca."],
	["G", "guida il controllo a terra", "c:radio_aiuto", "Strumenti persi. Guidateci voi.", "Vi portiamo a casa noi."],
	["G", "strumenti persi, missione", "c:strumenti_morti", "Tutte le lancette a zero!", "Missione annullata."],
	["G", "calo di corrente", "c:corrente", "La luce va e viene...", "Entra la riserva, corrente stabile."],
	["G", "a terra non si fidano", "c:corrente", "Siamo al buio... ecco, è tornata!", "Da terra preferiscono farli rientrare."],
	["G", "corrente ripristinata dall'equipaggio", "c:corrente", "Al buio! Cerco l'interruttore...", "Trovato! La luce è tornata."],
	["G", "blackout totale", "c:buio", "Tutto spento!", "Buio completo."],
	["G", "blackout definitivo", "c:buio", "Tutto spento. Solo le torce.", "Ossigeno per due giorni..."],
	["G", "radio muta", "c:radio", "Controllo, ci sent... ...ontrollo?", "La radio di riserva funziona."],
	["G", "radio riparata", "c:radio_ripara", "Radio muta. Smonto l'apparecchio.", "Vi sentiamo forte e chiaro!"],
	["G", "contatti persi per sempre", "c:radio", "Controllo? C'è qualcuno?", "Nessuna risposta. Missione annullata."],
	["G", "razzetti di manovra, subentra", "s:razzetti", "I razzetti sparano da soli!", "Entra la riserva, nave ferma."],
	["G", "razzetti riparati", "s:razzetti", "I razzetti sparano da soli!", "Valvola chiusa a mano. Nave ferma."],
	["G", "un arco elettrico", "c:arco", "Una scintilla dietro il pannello...", "La cabina era piena di ossigeno."],
	["G", "Riparazione all'esterno: riuscita", "s:fuori", "Esco io a sistemare i razzetti.", "Fatto! La valvola è a posto."],
	["G", "Riparazione all'esterno: fallita", "s:fuori_ko", "Esco io a sistemare i razzetti.", "Non si muove. Rientro."],
	["G", "razzetti persi", "s:razzetti_persi", "I razzetti sparano tutto il gas!", "Esauriti. Al rientro sarà una lotteria."],
	["G", "indicatore del carburante", "c:lancetta", "Il carburante segna zero!", "Un colpetto... era solo la lancetta."],
	["G", "si assesta da sola", "s:cella", "Scintille dalla cella a combustibile!", "Si è assestata da sola."],
	["G", "una cella a combustibile muore", "s:cella_ko", "La cella a combustibile scoppia!", "Poca corrente: missione annullata."],
	["G", "perdita di propellente", "s:propellente", "Vediamo uscire qualcosa nello spazio...", "È il propellente. Missione annullata."],
	["G", "serbatoio surriscaldato", "s:rovente", "Il serbatoio scotta, sta diventando rosso!", "Si raffredda. Missione annullata."],
	["G", "esplode un serbatoio d'ossigeno", "s:serbatoio", "Abbiamo avuto un problema...", "Un fianco della nave è saltato via. Siamo alla deriva."],
	["G", "esplode un serbatoio, fiamme", "s:serbatoio_fuoco", "Uno scoppio! Fiamme in cabina!", "Contatto perduto."],
	["G", "spie dei motori", "c:spie", "Due spie gialle sui motori.", "Appena fuori scala, si va avanti."],
	["G", "capriccio del computer", "c:computer", "Il computer ripete lo stesso errore.", "Non ci si può fidare. Missione annullata."],
	["G", "i motori non si accendono più", "s:muto", "Prova motori... niente.", "Non si accendono più. Siamo bloccati."],
	["G", "i motori esplodono", "s:motori_bum", "Pressione alle stelle nei motori!", "I motori sono esplosi."],
	["G", "filtri dell'aria", "c:polvere", "C'è polvere dappertutto.", "Puliti i filtri, si respira."],
	["G", "filtro improvvisato", "c:filtro", "Troppa anidride carbonica. Serve un filtro quadrato in un buco tondo.", "Funziona! L'aria migliora."],
	["G", "troppa anidride carbonica, missione", "c:co2", "Mal di testa, vista annebbiata...", "Troppa anidride carbonica: si torna."],
	["G", "troppo lontano da casa", "c:vuoto", "Un fischio... perdiamo aria!", "Troppo lontani da casa."],
	["G", "si rientra appena in tempo", "c:fischio", "Un fischio... perdiamo aria!", "Tappata alla meglio. Si rientra subito."],
	["G", "cabina depressurizzata", "c:vuoto", "La pressione crolla! Chiudete le visiere!", "Solo le tute li tengono in vita."],
	["G", "acqua contaminata", "c:malati", "L'acqua è contaminata, stanno male.", "Equipaggio malato: si torna."],
	["G", "sapore orribile", "c:acqua", "Quest'acqua sa di gomma bruciata.", "Orribile, ma si tira avanti."],
	["G", "riciclo dell'acqua rotto", "c:allagata", "Bolle d'acqua dappertutto!", "Riciclo rotto, missione annullata."],
	["G", "raffreddamento riparato", "c:caldo", "Quaranta gradi in cabina!", "Raffreddamento riparato, si respira."],
	["G", "problemi di bordo", "c:caldo", "Il caldo aumenta, i circuiti cedono.", "Missione annullata."],
	["G", "Comunicazioni interrotte", "c:radio", "Controllo, ci sent...", "Da qui in poi sono soli."],
	# --- H, passeggiate
	["H", "tuta riparata al volo", "t:riparata", "La tuta perde da un guanto!", "Nastro adesivo. Passeggiata riuscita!"],
	["H", "problemi alla tuta, passeggiata", "t:annullata", "La tuta si è gonfiata, non piego le braccia.", "Di nuovo a bordo. Passeggiata annullata."],
	["H", "raffreddamento della tuta", "t:vapore", "Non vedo niente, la visiera è appannata!", "Di nuovo a bordo, stremato."],
	["H", "fatica enorme", "t:fatica", "Il cuore a centottanta. Riposati.", "Ce l'ha fatta, passeggiata completata."],
	["H", "riportato dentro da un compagno", "t:compagno", "Non risponde... esco a prenderlo!", "Lo riporta dentro un compagno."],
	["H", "il compagno non lo raggiunge", "t:compagno_ko", "Non risponde... esco a prenderlo!", "Non riesce a raggiungerlo."],
	["H", "rientra da solo a fatica", "t:fatica", "Non ce la faccio più...", "È dentro, per un soffio."],
	["H", "perde i sensi", "t:sviene", "Mi gira la testa...", "Ha perso i sensi là fuori."],
	["H", "la tuta perde aria, passeggiata", "t:perdita", "La tuta perde aria!", "Rientrato. Passeggiata annullata."],
	["H", "grossa perdita, rientra", "t:perdita_forte", "La tuta si è aperta! Dentro, presto!", "Rientra appena in tempo."],
	["H", "grossa perdita, lo salva", "t:compagno_perdita", "La tuta si è aperta!", "Lo afferra un compagno. Salvo!"],
	["H", "perde tutto l'ossigeno", "t:senza_aria", "L'ossigeno scende a vista d'occhio!", "Non risponde più."],
	["H", "incastrato nel portello", "t:portello", "Sono incastrato nel portello!", "Un'ultima spinta... dentro!"],
	["H", "la tuta si strappa", "t:strappo", "Sono incastrato nel portello!", "La tuta si è strappata."],
	["H", "non si apre, passeggiata", "t:chiusa", "La camera stagna non si apre.", "Niente da fare, passeggiata annullata."],
	["H", "camera stagna bloccata", "t:stagna", "La camera stagna è bloccata. Provo da fuori.", "Aperta! Si rientra."],
	["H", "chiuso fuori", "t:fuori", "Il portello non si apre! Fatemi entrare!", "L'ossigeno è finito."],
	["H", "a spallate", "t:spallate", "Il portello non chiude. Spingi!", "Chiuso!"],
	["H", "il portello non si chiude", "t:aperto", "Il portello non si chiude!", "Così non possono rientrare."],
	["H", "Un compagno esce ad aiutare", "t:compagno", "Non risponde... esco a prenderlo!", "Lo riporta dentro un compagno."],
	["H", "Nessuno riesce ad aiutarlo", "t:senza_aria", "L'ossigeno scende!", "Nessuno è riuscito ad aiutarlo."],
	# --- K, L, M, N, Luna
	["K", "accensione buona", "m:esita", "Esita... ecco, parte!", "Si scende."],
	["K", "il motore si spegne", "m:spento", "Il motore si spegne! Risalire!", "Si torna alla capsula."],
	["K", "spinta scarsa", "m:scarsa", "Spinta al settanta per cento...", "L'allunaggio sarà critico."],
	["K", "Discesa interrotta", "m:spento", "Interrompere! Risalire!", "Si torna alla capsula."],
	["L", "un sito adatto", "m:sito", "Qui no, troppi massi. Più avanti...", "Laggiù, una piana libera!"],
	["L", "sito accidentato", "m:massi", "Massi grandi come automobili.", "Si tenta lo stesso."],
	["L", "sito di riserva", "m:massi", "Anche il secondo sito è pieno di crateri.", "Serve una decisione."],
	["L", "nessun sito praticabile", "m:niente_sito", "Solo massi e crateri, ovunque.", "Allunaggio annullato, si risale."],
	["L", "terreno impossibile", "m:cresta", "Una cresta! Su, su!", "Segnale interrotto."],
	["L", "Terreno difficile", "m:massi", "Massi grandi come automobili.", "Si tenta lo stesso."],
	["M", "retrorazzi in avaria", "m:risale", "Retrorazzi in avaria! Interrompere!", "Si risale in orbita."],
	["M", "retrorazzi muti", "m:cade", "I retrorazzi non partono!", "Segnale interrotto."],
	["M", "atterraggio duro", "m:duro", "Troppo veloci! Tenetevi!", "Che botta. Ma tutto funziona."],
	["M", "atterraggio violento", "m:zampa", "Troppo veloci! Tenetevi!", "Una zampa ha ceduto, siamo inclinati."],
	["M", "si schianta al suolo", "m:cade", "Perdiamo il controllo!", "Segnale interrotto."],
	["M", "manovra ripresa", "m:extremis", "Stiamo scivolando di lato!", "Ripresa in extremis. Siamo sulla Luna!"],
	["M", "una radura fra i massi", "m:radura", "Un campo di massi! Passo in manuale.", "Una radura. Contatto!"],
	["M", "modulo danneggiato", "m:zampa", "Il terreno è tutto in pendenza!", "Giù, ma il modulo è danneggiato."],
	["M", "si ribalta sul bordo", "m:ribalta", "Il bordo cede! Ci stiamo inclinando!", "Il modulo si è ribaltato."],
	["N", "errore di programma", "m:programma", "Fermi! Errore nel programma di bordo.", "Corretto. Decollo dalla Luna!"],
	["N", "motore riparato", "m:ripartito", "Niente. Il contatto è saltato, lo sistemo io.", "Funziona! Decollo dalla Luna!"],
	["N", "poca spinta, ma basta", "m:fiacco", "Sale piano... dai... dai...", "Poca spinta, ma basta."],
	["N", "il motore non", "m:bloccati", "Tre, due, uno...", "Il motore non risponde. Siamo bloccati qui."],
	["N", "il modulo esplode", "m:esplode", "Tre, due, uno...", "Segnale interrotto."],
	# --- O, attracchi
	["O", "sono a bordo!", "s:salto", "Non si aggancia. Si passa da fuori!", "Sono a bordo, tutti salvi!"],
	["O", "tutti nella capsula", "s:salto", "Non si aggancia. Si passa da fuori!", "Tutti nella capsula!"],
	["O", "Passeggiata d'emergenza", "s:salto_ko", "Non si aggancia. Si passa da fuori!", "Troppo lontani. Non ci arrivano."],
	["O", "Senza modulo niente allunaggio", "s:manca_duro", "Troppo veloci!", "Attracco fallito: senza modulo niente Luna."],
	["O", "Il modulo non si accende", "s:modulo_muto", "Segnale al modulo... nessuna risposta.", "Il modulo è morto: attracco annullato."],
	["O", "Attracco mancato", "s:manca", "Disallineati! Allontanarsi!", "Attracco mancato."],
	# --- C, rientro
	["C", "scudo termico allentato", "r:scudo_lento", "Pezzi di scudo passano davanti al finestrino!", "Ha tenuto. Ma il colpo si sentirà."],
	["C", "lo scudo cede", "r:scudo", "", ""],
	["C", "fumi tossici", "c:fumo_rientro", "Fumo in cabina! Non respiriamo!", "Le maschere, presto!"],
	["C", "Equipaggio intossicato", "c:fumo_rientro", "Fumo in cabina! Non respiriamo!", "Intossicati, ma vivi."],
	# --- D, ammaraggio
	["D", "portello duro e mal di mare", "r:mosso", "Giù! Ma che mare...", "Portello duro e stomaco in gola, tutto bene."],
	["D", "Una lunga attesa", "r:lontano", "Molto fuori rotta. Nessuno in vista.", "Dopo una lunga attesa, il recupero."],
	["D", "mai ritrovata", "r:disperso", "Contatto radar perduto nella nebbia.", "Li hanno cercati per settimane."],
	["D", "fiamma ossidrica", "r:ossidrica", "Il portello è bloccato!", "Aperto con la fiamma ossidrica."],
	["D", "imbarca acqua", "r:affonda", "La capsula imbarca acqua! Fuori, fuori!", "La capsula è affondata."],
	["D", "affonda subito", "r:affonda_subito", "Il collare non si gonfia!", "È andata giù in pochi secondi."],
	["D", "paracadute attorcigliato", "r:attorcigliato", "Un paracadute si attorciglia!", "Un colpo tremendo. I soccorsi corrono."],
	["D", "squarciata affonda", "r:squarcio", "Un paracadute si attorciglia!", "Lo scafo si è squarciato."],
	["D", "Escono per un soffio", "r:soffio", "Un paracadute si attorciglia!", "Escono per un soffio, feriti."],
	["D", "nessun paracadute", "r:nessuno", "I paracadute non si aprono!", "Nessuna speranza."],
	["D", "Fuori bersaglio", "r:lontano", "Molto fuori bersaglio!", "Contusi, ma a casa."],
	# --- Q, navetta in pista
	["Q", "scoppia una gomma", "r:gomma", "Ruote a terra... è scoppiata una gomma!", "Tenuta in pista. Tutto bene."],
	["Q", "carrello bloccato", "r:fuori_pista", "Il carrello non sterza!", "Fuori pista di poco, nessun danno."],
	["Q", "mezzi di pista", "r:mezzi", "C'è un camion in pista!", "Urto contro i mezzi di pista."],
	["Q", "piccolo incendio al motore", "r:fuocherello", "Fumo da un motore!", "Spento. Tutto bene."],
	["Q", "incendio al motore", "r:incendio", "Il motore brucia!", "Domato, ma i danni sono seri."],
	["Q", "grande incendio", "r:rogo", "La navetta è in fiamme!", "Navetta distrutta."],
	["Q", "atterraggio duro", "r:duro", "Troppo veloce in discesa!", "Il carrello è danneggiato."],
	["Q", "carrello distrutto", "r:pancia", "Il carrello cede!", "Fermi, sulla pancia. La navetta è da buttare."],
	["Q", "si schianta ed esplode", "r:schianto", "Troppo veloce in discesa!", "È esplosa sulla pista."],
	["Q", "freni da riparare", "r:lunga", "I freni fischiano...", "Si ferma in fondo alla pista."],
	["Q", "freni ceduti", "r:oltre", "I freni hanno ceduto!", "Oltre la fine della pista."],
	["Q", "pista di riserva", "r:riserva", "Pista chiusa: si va su quella di riserva.", "Giù, al secondo tentativo."],
	["Q", "turbolenza", "r:turbolenza", "Turbolenza forte in finale!", "Ruote a terra. Che ballo."],
	["Q", "atterraggio con danni", "r:duro", "Vento di traverso!", "Giù, ma con danni."],
	["Q", "navetta distrutta sulla pista", "r:rogo", "Si rompe in due!", "Navetta distrutta."],
	["Q", "non arriva alla pista", "r:corta", "Siamo corti! Non ci arriviamo!", "A terra prima della pista."],
	["Q", "la tempesta", "r:tempesta", "Siamo dentro la tempesta!", "La tempesta li ha abbattuti."],
	["Q", "comandi bloccati", "r:schianto", "Comandi bloccati!", "Schianto sulla pista."],
	["Q", "Fuori bersaglio", "r:fuori_pista", "Siamo lunghi!", "Fuori pista, equipaggio contuso."],
	# --- P, uscita dall'orbita
	["P", "accensione buona", "s:tosse", "Un ritardo di due secondi...", "Buona! Si rientra."],
	["P", "motore spento, bloccati", "s:muto", "Retrorazzi... niente.", "Bloccati in orbita."],
	["P", "spinta scarsa", "s:fiacca_ok", "I retrorazzi spingono piano.", "Si scende, ma lontano dal bersaglio."],
	["P", "orbita in caduta", "s:caduta", "L'orbita decade, stiamo cadendo!", "Rientro incontrollato."],
	["P", "Accensione irregolare", "s:tosse", "I retrorazzi vanno a singhiozzo...", "Si rientra, ma male."],
]
## quando l'equipaggio rimedia (tiro salvezza o riparazione riuscita) il guasto visto cambia di volta in volta
const RIMEDI := {
	"decollo": ["l:fermo"], "attracco": ["s:ripreso"], "attracco2": ["s:ripreso"], "acceso": ["s:modulo_tardi"],
	"orbita": ["s:tosse", "c:spie", "c:computer"], "rotta": ["s:tosse", "c:ripara", "c:spie"], "orbluna": ["s:tosse", "c:computer"], "rottaterra": ["s:tosse", "c:ripara"], "orbterra": ["s:tosse", "c:spie"], "deorb": ["s:tosse", "c:lancetta"],
	"attivita": ["c:strumenti", "c:corrente", "c:radio_ripara", "c:acqua", "c:filtro", "s:cella", "s:razzetti"], "viaggio": ["c:corrente", "c:filtro", "c:radio_ripara", "s:cella", "c:caldo"], "viaggio2": ["c:caldo", "c:polvere", "c:corrente", "s:razzetti"], "attluna": ["c:strumenti", "c:radio", "s:razzetti"], "attterra": ["c:lancetta", "c:strumenti", "c:acqua"],
	"eva": ["t:riparata", "t:fatica", "t:portello"], "passeggiata": ["t:riparata", "t:fatica"], "discesa": ["m:esita"], "foto": ["m:sito"], "allunaggio": ["m:extremis", "m:radura", "m:duro"], "decluna": ["m:programma", "m:ripartito"], "rientro": ["r:scudo_lento"], "recupero": ["r:mosso", "r:ossidrica"],
}
const VOCI_RIMEDIO := {"c:": ["Qualcosa non va qui dentro...", "Risolto! Si va avanti."], "s:": ["Qualcosa non va...", "Risolto! Si va avanti."], "t:": ["Ho un problema qui fuori.", "Risolto, tutto bene."], "m:": ["Attenzione...", "Ripresa! Tutto bene."], "l:": ["Conto fermato: una spia sul pannello.", "Problema risolto. Il conto riprende."], "r:": ["Qualcosa non va...", "Tutto bene, sono a casa."]}
const NAVETTA := {"r:mosso": "r:gomma", "r:ossidrica": "r:lunga"}

static func famiglia(l: String) -> String: return "F" if l in ["F", "I", "J"] else l

static func trova(lett: String, testo: String) -> Array:
	var f := famiglia(lett)
	for r in LISTA: if r[0] == f and r[1] in testo: return r
	return []

## il guasto da mostrare per l'esito u: {m, a, b} oppure vuoto se il passo e' filato liscio
static func di(u: Dictionary, x: Dictionary, caso := 0) -> Dictionary:
	if u.has("motivo"): return {"m": u.motivo, "a": u.get("voce_a", ""), "b": u.get("voce_b", "")}
	var lett: String = "A" if u.passo == "decollo" else str(u.get("lett", "")); var righe: Array = u.get("righe", [])
	if righe.any(func(r): return "richiama l'equipaggio" in r):      # Reborn: il direttore di volo ha detto basta
		return {"m": {"eva": "t:annullata", "passeggiata": "t:annullata", "discesa": "m:spento", "foto": "m:niente_sito", "allunaggio": "m:risale"}.get(u.passo, "c:richiamo"), "a": "Qui il controllo: basta così, tornate a casa.", "b": "Peccato... ricevuto, si rientra."}
	if lett == "Q" and not x.get("caps", "") == "f": lett = "D"
	for k in range(righe.size() - 1, -1, -1):
		var r := trova(lett, righe[k])
		if r.size() and not (u.get("ok", false) and u.get("risolto", false)): return {"m": r[2], "a": r[3], "b": r[4]}
	if u.get("ok", false) and int(u.get("grav", 0)) > 0 and RIMEDI.has(u.passo):
		var l: Array = RIMEDI[u.passo]; var q: String = l[absi(caso) % l.size()]
		if x.get("caps", "") == "f" and u.passo == "recupero": q = NAVETTA.get(q, q)
		if not x.has("caps") or not x.get("umana", true): return {}
		return {"m": q, "a": VOCI_RIMEDIO[q.left(2)][0], "b": VOCI_RIMEDIO[q.left(2)][1]}
	return {}
