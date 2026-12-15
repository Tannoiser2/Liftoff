// Ponte fra il gioco (Godot, versione web) e il resto: stanza su Firebase, QR, memoria del browser.
// Stanza (regola comune della ludoteca): liftoff/rooms/<CODICE> con host, created, status, game (stato della partita,
// scritto solo da chi ha aperto la stanza), seats/<nazione> (uid, name) e acts/<chiave> (s = nazione, k = comando, v = JSON).
// Tutti usano la stessa pagina: chi apre la stanza fa girare regole e avversari, gli altri mandano i comandi.
import { creaRete, nuovoCodice, RADICE } from './rete.js';

const coda = []; const q = new URLSearchParams(location.search);
let rete = null, codice = '', stacca = [], avvio = null, posto = -1, seduto = false;
const base = () => location.href.split('?')[0].split('#')[0].replace(/index\.html$/, '');
const errore = (e) => { console.error(e); coda.push({ e: 'errore', msg: String(e?.message || e) }); };
function pronta() { if (!avvio) { const r = creaRete(); avvio = r.init().then(() => { rete = r; return r; }); avvio.catch(() => { avvio = null; }); } return avvio; }
function molla() { for (const f of stacca) { try { f(); } catch (e) { /* ok */ } } stacca = []; }

window.FR = {
  codice() { return codice; },
  parametri() { return JSON.stringify(Object.fromEntries(q)); },
  preleva() { if (!coda.length) return '[]'; const s = JSON.stringify(coda); coda.length = 0; return s; },
  async apri(miei) {
    try {
      await pronta(); molla(); let c = '';
      for (let i = 0; i < 30 && !c; i++) { const k = nuovoCodice(); if (!(await rete.get(`${RADICE}/${k}/host`))) c = k; }
      await rete.set(`${RADICE}/${c}/host`, rete.uid); await rete.set(`${RADICE}/${c}/created`, Date.now()); await rete.set(`${RADICE}/${c}/status`, 'attesa');
      codice = c; coda.push({ e: 'stanza', codice: c, url: base() + '?s=' + c + (q.get('rete') === 'locale' ? '&rete=locale' : '') });
      for (const k of JSON.parse(miei || '[]')) await rete.set(`${RADICE}/${c}/seats/${k}`, { uid: rete.uid, name: 'ospite' });
      const p = (k, v) => v?.uid !== rete.uid && coda.push({ e: 'posto', i: Number(k), uid: v?.uid || '', nome: v?.name || '' });
      stacca.push(rete.onFigli(`${RADICE}/${c}/seats`, { aggiunto: p, cambiato: p, tolto: (k) => coda.push({ e: 'via', i: Number(k) }) }));
      stacca.push(rete.onFigli(`${RADICE}/${c}/acts`, { aggiunto: (k, v) => { if (v && v.k) coda.push({ e: 'azione', s: Number(v.s), k: v.k, v: v.v || '{}' }); rete.remove(`${RADICE}/${c}/acts/${k}`)?.catch?.(() => {}); } }));
    } catch (e) { errore(e); }
  },
  // prima senza posto (arriva l'elenco delle nazioni), poi con il posto scelto (99 = solo guardare)
  async entra(c, p) {
    try {
      await pronta(); const h = await rete.get(`${RADICE}/${c}/host`);
      if (!h) { coda.push({ e: 'errore', msg: 'la stanza ' + c + ' non esiste' }); return; }
      codice = c; const occ = (await rete.get(`${RADICE}/${c}/seats`)) || {}; const pieni = {}; let mio = -1;
      for (const [k, v] of Object.entries(occ)) { if (!v) continue; if (v.uid === rete.uid) mio = Number(k); else pieni[k] = true; }
      if (p < 0 && mio >= 0) p = mio;             // si rientra nel posto di prima
      if (p < 0) { coda.push({ e: 'posti', occupati: pieni, nazioni: [0, 1, 2, 3] }); return; }
      if (p < 4) await rete.set(`${RADICE}/${c}/seats/${p}`, { uid: rete.uid, name: 'giocatore' });
      posto = p; seduto = p < 4; molla();
      stacca.push(rete.on(`${RADICE}/${c}/game`, (j) => { if (j) coda.push({ e: 'stato', j, posto }); }));
    } catch (e) { errore(e); }
  },
  esci() { if (rete && codice && seduto) rete.remove(`${RADICE}/${codice}/seats/${posto}`).catch(() => {}); molla(); codice = ''; seduto = false; },
  stato(j) { if (rete && codice) rete.set(`${RADICE}/${codice}/game`, j).catch(errore); },
  manda(s, k, v) { if (rete && codice) rete.push(`${RADICE}/${codice}/acts`, { s, k, v }).catch(errore); },
  schermoIntero() {
    const d = document.documentElement;
    try { if (document.fullscreenElement || document.webkitFullscreenElement) (document.exitFullscreen || document.webkitExitFullscreen).call(document); else (d.requestFullscreen || d.webkitRequestFullscreen).call(d); } catch (e) { /* ok */ }
  },
  qr(t) {
    /* global qrcode */
    try { const r = qrcode(0, 'M'); r.addData(t); r.make(); const n = r.getModuleCount(); let s = ''; for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) s += r.isDark(y, x) ? '1' : '0'; return s; } catch (e) { return ''; }
  },
  salva(k, v) { try { if (v) localStorage.setItem(k, v); else localStorage.removeItem(k); } catch (e) { /* ok */ } },
  carica(k) { try { return localStorage.getItem(k) || ''; } catch (e) { return ''; } },
};
