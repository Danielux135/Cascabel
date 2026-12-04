#!/usr/bin/env node
// comprobar_publicado.mjs — MIRA una página publicada de Cascabel sin fiarse de
// la caché: la abre en un Chrome SIN VENTANA y con PERFIL NUEVO (ve lo último
// que sirve Pages, como un visitante que entra por primera vez), espera a que
// arranque, saca capturas y dice lo que ha visto.
//
//   node <esta carpeta>/comprobar_publicado.mjs "<dirección>" [opciones]
//
//   --menu             la dirección es EL MENÚ de versiones (danielux.es/Cascabel/
//                      a secas): espera a que estén sus entradas, las escribe con
//                      el destino de cada una, pide cada destino para ver que no
//                      esté roto y saca una captura. Aquí el motor NO tiene que
//                      arrancar: si arranca, es un error.
//   --hitos            página 3D (CRIPTA y la mesa grande): espera a
//                      `window.__hitos.juego`, que es cuando se abre el telón y se
//                      juega. Sin --menu ni --hitos (el juego con `?juego` y
//                      ÓRBITA, que no lo apuntan) da por arrancada la página cuando
//                      el motor escribe su versión en la consola.
//   --clic             después de arrancar, un clic en el centro y otra captura.
//                      En el juego 2D enciende la máquina; en la 3D da teclado.
//   --tras <s>         segundos entre el clic y su captura (8)
//   --mira <s>         segundos que sigue mirando antes de la lectura final (0).
//                      Con `&medir=1&tirones=1` en la dirección, es el rato en el
//                      que se apuntan tirones.
//   --espera <s>       tope para que arranque (240: en frío y con el equipo
//                      ocupado, una mesa 3D ha llegado a tardar 72 s)
//   --salida <carpeta> dónde deja las capturas. FUERA del repo. Por defecto, una
//                      carpeta nueva en la de temporales del sistema (la dice al
//                      acabar, en CAPTURAS).
//   --ventana <AxB>    tamaño de la ventana (1366x768)
//
// SI LA DIRECCIÓN REDIRIGE (danielux.es/cascabel o /CASCABEL, que acaban en
// /Cascabel/), lo dice en el renglón ACABA EN, y todo lo demás se mira en la
// página a la que llega. Cuando por el camino la pestaña recibe un 404 y es la
// página de ese 404 la que redirige —así corrige las mayúsculas el 404.html de
// la web personal—, sale además el renglón SALTO con esa dirección, y ese 404
// no cuenta como petición fallida. El 404 de la dirección en la que se QUEDA sí.
//
// CÓMO ACABA: 0 si arrancó sin errores; 3 si arrancó pero hubo errores de
// consola, peticiones fallidas o un enlace roto en el menú (están escritos
// arriba: se leen); 1 si no arrancó; 2 si se la llamó mal.
// SIN --hitos NI --menu, «ARRANCÓ» ES SOLO QUE EL MOTOR ESCRIBIÓ SU VERSIÓN. Que
// la escena se vea y se juegue lo dicen las capturas: hay que abrirlas.
//
// No instala nada: Node 22 o más (trae WebSocket y fetch) y el Chrome del equipo
// (otra ruta, en CHROME_EXE). No toca el perfil de nadie: crea uno de usar y
// tirar y lo borra al acabar. El puerto de depuración lo elige Chrome: con uno
// fijo, si quedaba otro Chrome escuchando ahí (una pasada cortada a medias),
// contestaba ÉL, con su caché, y se medía otra página.
//
// DOS AVISOS, que ya costaron una vuelta (WEB.md):
//   · Si corre a la vez que un Godot (o con un juego abierto), los tiempos salen
//     inflados un 20-50 %. Sirve igual para saber SI arranca, no CUÁNTO tarda.
//     Y de una en una: dos a la vez se quitan la gráfica.
//   · Mientras la página compila sombreadores el hilo principal está parado y
//     Chrome no contesta: por eso aquí todo lo que se espera lleva tope.
import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';

const USO = 'Uso: node comprobar_publicado.mjs "<dirección>" [--menu | --hitos] [--clic] [--tras 8] [--mira 0] '
  + '[--espera 240] [--salida carpeta] [--ventana 1366x768]';
const mal = (porque) => {
  console.error(`${porque}\n${USO}`);
  process.exit(2);
};

const CON_VALOR = ['--tras', '--mira', '--espera', '--salida', '--ventana'];
const SUELTAS = ['--menu', '--hitos', '--clic'];
const valores = {};
const sueltas = new Set();
let url = null;
const ARG = process.argv.slice(2);
for (let i = 0; i < ARG.length; i++) {
  const a = ARG[i];
  if (CON_VALOR.includes(a)) {
    if (i + 1 >= ARG.length) mal(`A ${a} le falta el valor.`);
    valores[a] = ARG[++i];
  } else if (SUELTAS.includes(a)) {
    sueltas.add(a);
  } else if (a.startsWith('--')) {
    mal(`No conozco la opción ${a}.`);
  } else if (url === null) {
    url = a;
  } else {
    mal(`Sobra «${a}»: la dirección va una sola vez, y entre comillas si lleva ? o &.`);
  }
}
if (url === null) mal('Falta la dirección.');
if (!/^https?:\/\//.test(url)) mal(`«${url}» no es una dirección: tiene que empezar por http:// o https://.`);
const segundos = (nombre, porDefecto) => {
  const v = Number(valores[nombre] ?? porDefecto);
  if (!Number.isFinite(v) || v < 0) mal(`${nombre} quiere un número de segundos.`);
  return v;
};
const conMenu = sueltas.has('--menu');
const conHitos = sueltas.has('--hitos');
const conClic = sueltas.has('--clic');
if (conMenu && (conHitos || conClic)) mal('--menu va solo: en el menú no hay telón que esperar ni clic que dar.');
const tras = segundos('--tras', 8);
const mira = segundos('--mira', 0);
const espera = segundos('--espera', 240);
const [ancho, alto] = (valores['--ventana'] ?? '1366x768').split('x').map(Number);
if (!(ancho > 0) || !(alto > 0)) mal('--ventana quiere un tamaño como 1366x768.');
const sello = new Date().toISOString().replace(/[-:]/g, '').slice(0, 15);
const salida = resolve(valores['--salida'] ?? join(tmpdir(), `cascabel-publicado-${sello}`));

const CHROME = process.env.CHROME_EXE || [
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Google/Chrome/Application/chrome.exe',
  `${process.env.LOCALAPPDATA ?? ''}/Google/Chrome/Application/chrome.exe`,
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  '/usr/bin/google-chrome',
  '/usr/bin/chromium',
  '/usr/bin/chromium-browser',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
].find((ruta) => ruta && existsSync(ruta));
if (!CHROME) mal('No encuentro Chrome. Dime dónde está con la variable CHROME_EXE.');

const dormir = (ms) => new Promise((si) => setTimeout(si, ms));
// Una promesa con tope: si no llega a tiempo (o falla), `undefined`. La página
// parada compilando no contesta, y esperarla sin tope cuelga la herramienta.
const conTope = (promesa, ms) => Promise.race([promesa.catch(() => undefined), dormir(ms)]);
// Lo que TIENE que contestar para poder seguir: si no llega a tiempo, se acaba
// diciendo qué fue.
const obligado = (promesa, ms, que) => Promise.race([
  promesa,
  dormir(ms).then(() => { throw new Error(`Chrome no contesta a ${que} en ${ms / 1000} s`); }),
]);

// Lo mínimo del protocolo de depuración de Chrome: órdenes con respuesta y sucesos.
class Cdp {
  constructor(ws) {
    this.ws = ws;
    this.n = 0;
    this.pendientes = new Map();
    this.oyentes = new Map();
    ws.addEventListener('message', (m) => {
      const d = JSON.parse(m.data);
      if (d.id) {
        const p = this.pendientes.get(d.id);
        if (!p) return;
        this.pendientes.delete(d.id);
        if (d.error) p.no(new Error(d.error.message));
        else p.si(d.result);
      } else {
        for (const f of this.oyentes.get(d.method) ?? []) f(d.params);
      }
    });
  }

  static async abrir(direccion, tope = 10000) {
    const ws = new WebSocket(direccion);
    await new Promise((si, no) => {
      const reloj = setTimeout(() => no(new Error(`no conecta con Chrome en ${tope / 1000} s`)), tope);
      ws.addEventListener('open', () => { clearTimeout(reloj); si(); }, { once: true });
      ws.addEventListener('error', () => { clearTimeout(reloj); no(new Error('no conecta con Chrome')); }, { once: true });
    });
    return new Cdp(ws);
  }

  enviar(method, params = {}) {
    const id = ++this.n;
    this.ws.send(JSON.stringify({ id, method, params }));
    return new Promise((si, no) => this.pendientes.set(id, { si, no }));
  }

  al(method, f) {
    if (!this.oyentes.has(method)) this.oyentes.set(method, []);
    this.oyentes.get(method).push(f);
  }
}

mkdirSync(salida, { recursive: true });
const perfil = mkdtempSync(join(tmpdir(), 'cascabel-perfil-'));
let falloChrome = null;
const chrome = spawn(CHROME, [
  '--headless=new', '--remote-debugging-port=0', `--user-data-dir=${perfil}`,
  `--window-size=${ancho},${alto}`, '--ignore-gpu-blocklist', '--enable-gpu', '--mute-audio',
  '--no-first-run', '--no-default-browser-check', 'about:blank',
], { stdio: 'ignore' });
chrome.on('error', (e) => { falloChrome = e; });
const recoger = () => {
  try { chrome.kill(); } catch { /* ya no está */ }
  try { rmSync(perfil, { recursive: true, force: true, maxRetries: 10, retryDelay: 400 }); } catch { /* se queda en temporales */ }
};
// Cortada con Ctrl+C no puede dejar un Chrome sin ventana vivo ni su perfil.
for (const senal of ['SIGINT', 'SIGTERM', 'SIGHUP']) {
  process.on(senal, () => { recoger(); process.exit(130); });
}

let codigo = 1;
let puerta = null;
try {
  // Chrome deja escrito en su perfil el puerto que ha cogido y la dirección del
  // navegador entero (que es por donde se le cierra al acabar).
  for (let i = 0; i < 80 && !puerta; i++) {
    if (falloChrome) throw new Error(`Chrome no arranca: ${falloChrome.message}`);
    await dormir(250);
    try {
      const [puerto, ruta] = readFileSync(join(perfil, 'DevToolsActivePort'), 'utf8').split(/\r?\n/);
      if (Number(puerto) > 0 && ruta) {
        puerta = { puerto: Number(puerto), navegador: `ws://127.0.0.1:${Number(puerto)}${ruta.trim()}` };
      }
    } catch { /* todavía no lo ha escrito */ }
  }
  if (!puerta) throw new Error('Chrome no ha abierto su puerto de depuración en 20 s');
  let objetivo = null;
  for (let i = 0; i < 40 && !objetivo; i++) {
    try {
      const lista = await (await fetch(`http://127.0.0.1:${puerta.puerto}/json/list`,
        { signal: AbortSignal.timeout(3000) })).json();
      objetivo = lista.find((t) => t.type === 'page');
    } catch { /* todavía no contesta */ }
    if (!objetivo) await dormir(250);
  }
  if (!objetivo) throw new Error('Chrome no enseña ninguna pestaña');
  const cdp = await Cdp.abrir(objetivo.webSocketDebuggerUrl);

  const t0 = Date.now();
  const seg = () => (Date.now() - t0) / 1000;
  const consola = [];
  const errores = [];
  const fallidas = [];
  const servido = new Map();
  const pedidas = new Map();
  // Los 404 que ha contestado LA PESTAÑA (no un marco de dentro ni un fichero):
  // si después se va a otra dirección, ese 404 era un salto y no un fallo.
  const docs404 = [];
  let principal = null;
  // Y adónde ha ido navegando, por si al final la página no contesta cuando se
  // le pregunta dónde está (una mesa 3D compilando tiene el hilo parado).
  let navegada = null;
  cdp.al('Page.frameNavigated', (p) => {
    if (p.frame.id === principal) navegada = p.frame.url + (p.frame.urlFragment ?? '');
  });
  cdp.al('Runtime.consoleAPICalled', (p) => {
    const texto = p.args.map((a) => a.value ?? a.description ?? '').join(' ');
    consola.push({ t: seg(), texto });
    if (p.type === 'error') errores.push(`${seg().toFixed(1)} s  ${texto}`);
  });
  cdp.al('Runtime.exceptionThrown', (p) => {
    const d = p.exceptionDetails;
    errores.push(`${seg().toFixed(1)} s  EXCEPCIÓN: ${d.exception?.description ?? d.text}`);
  });
  cdp.al('Network.requestWillBeSent', (p) => pedidas.set(p.requestId, p.request.url));
  cdp.al('Network.responseReceived', (p) => {
    const r = p.response;
    const nombre = r.url.split('?')[0].split('/').pop() || 'index.html';
    const cab = Object.fromEntries(Object.entries(r.headers).map(([k, v]) => [k.toLowerCase(), v]));
    // Con `content-encoding`, lo que dice `content-length` es lo que viaja, no lo que pesa.
    servido.set(nombre, {
      estado: r.status, fecha: cab['last-modified'] ?? '?', bytes: cab['content-length'] ?? '?',
      como: cab['content-encoding'] ? ` (${cab['content-encoding']})` : '',
    });
    if (r.status >= 400) fallidas.push(`${r.status}  ${r.url}`);
    if (r.status === 404 && p.type === 'Document' && p.frameId === principal) docs404.push(r.url);
  });
  cdp.al('Network.loadingFailed', (p) => {
    if (!p.canceled) fallidas.push(`${p.errorText}  ${pedidas.get(p.requestId) ?? p.requestId}`);
  });
  await obligado(cdp.enviar('Page.enable'), 10000, 'Page.enable');
  await obligado(cdp.enviar('Runtime.enable'), 10000, 'Runtime.enable');
  await obligado(cdp.enviar('Network.enable'), 10000, 'Network.enable');
  principal = (await obligado(cdp.enviar('Page.getFrameTree'), 10000, 'Page.getFrameTree')).frameTree.frame.id;

  const capturas = [];
  const foto = async (nombre) => {
    const r = await conTope(cdp.enviar('Page.captureScreenshot', { format: 'png' }), 30000);
    if (!r) return;
    const ruta = join(salida, `${nombre}.png`);
    writeFileSync(ruta, Buffer.from(r.data, 'base64'));
    capturas.push(ruta);
  };
  // Lo que la página deja apuntado: los hitos (todas, por la puerta), y en CRIPTA y
  // la mesa grande la carga y, con `medir=1`, los tirones y el renglón por segundo.
  // Y las entradas del menú, si es el menú: cada una lleva `data-entrada`.
  const LEER = 'JSON.stringify({hitos: window.__hitos || null, tirones: window.__tirones || null, '
    + 'carga: window.__carga || null, medida: window.__medida || null, '
    + 'pintado: (performance.getEntriesByName("first-contentful-paint")[0] || {}).startTime || null, '
    + 'marcadores: Array.from(new Set(document.documentElement.outerHTML.match(/\\$GODOT_[A-Z_]+/g) || [])), '
    + 'menu: Array.from(document.querySelectorAll("[data-entrada]")).map((e) => ({'
    + 'clave: e.dataset.entrada, texto: (e.querySelector("b") || e).textContent.trim(), '
    + 'destino: e.href || "", a_la_vista: e.getClientRects().length > 0}))})';
  let estado = { hitos: null, tirones: null, carga: null, medida: null, menu: [] };
  let preguntando = false;
  const preguntar = () => {
    if (preguntando) return;
    preguntando = true;
    cdp.enviar('Runtime.evaluate', { expression: LEER, returnByValue: true })
      .then((r) => { estado = JSON.parse(r.result.value); })
      .catch(() => {})
      .finally(() => { preguntando = false; });
  };

  const ida = await obligado(cdp.enviar('Page.navigate', { url }), 30000, 'Page.navigate');
  if (ida?.errorText) throw new Error(`no se puede abrir ${url}: ${ida.errorText}`);
  let motor = null;
  let listo = null;
  let fotoTelon = null;
  let telonLlego = null;
  while (seg() < espera && listo === null) {
    await dormir(1000);
    if (motor === null) {
      const linea = consola.find((c) => c.texto.includes('Godot Engine v'));
      if (linea) motor = linea.t;
    }
    preguntar();
    const h = estado.hitos;
    if (conMenu) {
      if ((estado.menu ?? []).some((e) => e.a_la_vista)) listo = seg();
    } else if (conHitos) {
      // Una foto del telón, sin esperarla: con la página compilando tarda lo suyo.
      if (h?.carga && !h?.juego && !fotoTelon) {
        fotoTelon = foto('1_telon').then(() => { telonLlego = seg(); });
      }
      if (h?.juego) listo = seg();
    } else if (motor !== null) {
      listo = seg();
    }
  }
  if (fotoTelon) await fotoTelon;

  if (listo !== null && conMenu) {
    await dormir(500);
    await foto('1_menu');
    if (mira > 0) await dormir(mira * 1000);
  } else if (listo !== null) {
    await dormir(3000);
    await foto('2_arrancado');
    if (conClic) {
      const punto = { x: Math.round(ancho / 2), y: Math.round(alto / 2), button: 'left', clickCount: 1 };
      await conTope(cdp.enviar('Input.dispatchMouseEvent', { type: 'mousePressed', ...punto }), 5000);
      await conTope(cdp.enviar('Input.dispatchMouseEvent', { type: 'mouseReleased', ...punto }), 5000);
      await dormir(tras * 1000);
      await foto('3_tras_el_clic');
    }
    if (mira > 0) await dormir(mira * 1000);
  } else {
    // Cuando no arranca es cuando más falta hace verla: el error del motor, el
    // telón atascado o la página en negro.
    await foto('0_no_arranca');
  }
  // Fotogramas por segundo durante cinco segundos (sin ventana Chrome no tiene
  // tope de 60: se ve cuánto margen hay).
  let fps = null;
  if (listo !== null && !conMenu) {
    const r = await conTope(cdp.enviar('Runtime.evaluate', {
      expression: 'new Promise((si) => { let n = 0; const t = performance.now(); '
        + 'const f = () => { n++; if (performance.now() - t < 5000) requestAnimationFrame(f); '
        + 'else si(n / 5); }; requestAnimationFrame(f); })',
      awaitPromise: true, returnByValue: true,
    }), 15000);
    fps = r?.result?.value ?? null;
  }
  const ultimo = await conTope(cdp.enviar('Runtime.evaluate', { expression: LEER, returnByValue: true }), 5000);
  try { estado = JSON.parse(ultimo.result.value); } catch { /* se queda el anterior */ }

  // Adónde ha llegado la pestaña. Si no es lo que se pidió, ha habido una
  // redirección (danielux.es/cascabel → /Cascabel/) y se dice. Y si por el camino
  // la pestaña recibió un 404 y la página de ese 404 la llevó a otra parte, ese
  // 404 es EL SALTO —así corrige las mayúsculas el 404.html de la web personal—,
  // no una petición rota. Se mira por dónde ha pasado la pestaña y no por lo que
  // se pidió: con `http://` o con otro 3xx delante, el 404 es de otra dirección.
  // El 404 de la dirección en la que se QUEDA no es un salto: ese sigue contando.
  const pedida = new URL(url).href;
  const llegada = await conTope(cdp.enviar('Runtime.evaluate', { expression: 'location.href', returnByValue: true }), 5000);
  const acaba = llegada?.result?.value ?? navegada;
  const saltos = [];
  if (acaba && acaba !== pedida) {
    const final = acaba.split('#')[0];
    for (const u of docs404) {
      if (u === final) continue;
      const i = fallidas.indexOf(`404  ${u}`);
      if (i >= 0) {
        fallidas.splice(i, 1);
        saltos.push(u);
      }
    }
  }

  // Un marcador de Godot sin sustituir en la página es un export mal hecho (una
  // cáscara propia con un marcador mal escrito): se vería tal cual.
  if ((estado.marcadores ?? []).length > 0) {
    errores.push(`la página lleva marcadores de Godot sin sustituir: ${estado.marcadores.join(', ')}`);
  }

  // El menú: que cada entrada lleve a algo que contesta. Se pide desde aquí, no
  // desde la página, para no salir de ella.
  const entradas = [];
  if (conMenu && listo !== null) {
    if (motor === null && consola.some((c) => c.texto.includes('Godot Engine v'))) motor = seg();
    if (motor !== null) errores.push('el motor ha arrancado con el menú delante: solo tiene que pedirse al elegir el juego');
    for (const e of estado.menu ?? []) {
      let responde = 'sin destino';
      if (/^https?:/.test(e.destino)) {
        try {
          const r = await fetch(e.destino, { method: 'HEAD', redirect: 'follow', signal: AbortSignal.timeout(15000) });
          responde = String(r.status);
        } catch (err) {
          responde = `no contesta (${err.name})`;
        }
      }
      entradas.push({ ...e, responde });
      if (responde !== '200') errores.push(`la entrada «${e.texto}» lleva a ${e.destino || 'ningún sitio'}, que da ${responde}`);
      if (!e.a_la_vista) errores.push(`la entrada «${e.texto}» está en la página pero no se ve`);
    }
  }

  const s = (ms) => `${(ms / 1000).toFixed(1)} s`;
  const h = estado.hitos;
  console.log(`PÁGINA     ${url}`);
  if (acaba && acaba !== pedida) {
    console.log(`ACABA EN   ${acaba}`);
    for (const u of saltos) console.log(`SALTO      ${u} contesta 404 y su página redirige: es el salto, no un fallo`);
  }
  for (const nombre of ['index.html', 'index.js', 'index.wasm', 'index.pck']) {
    const f = servido.get(nombre);
    if (f) console.log(`SERVIDO    ${nombre.padEnd(11)} ${String(f.estado).padEnd(4)} ${String(f.bytes).padStart(9)} bytes${f.como}   publicado: ${f.fecha}`);
  }
  if (conMenu) {
    // El dato es el de la página (cuándo pintó); el reloj de aquí pregunta una vez por segundo.
    console.log(listo === null ? `MENÚ       NO APARECE en ${espera} s`
      : `MENÚ       ${entradas.length} entradas${estado.pintado ? `; la página se pinta a los ${s(estado.pintado)}` : ''}`);
    entradas.forEach((e, i) => console.log(`           ${i + 1}. ${e.texto}  →  ${e.destino || '(sin destino)'}  (${e.responde})`));
    console.log(motor === null ? 'MOTOR      sin arrancar, como toca: en el menú no se pide'
      : 'MOTOR      HA ARRANCADO con el menú delante');
  } else {
    console.log(motor === null ? `MOTOR      NO ARRANCA en ${espera} s`
      : `MOTOR      arranca a los ${motor.toFixed(1)} s`);
  }
  for (const c of consola.filter((x) => /Godot Engine v|OpenGL API/.test(x.texto))) {
    console.log(`           ${c.texto.trim().split('\n')[0].slice(0, 230)}`);
  }
  if (h) {
    console.log(`HITOS      ${Object.entries(h).sort((a, b) => a[1] - b[1]).map(([k, v]) => `${k} ${s(v)}`).join(' · ')}`);
    if (h.carga && h.juego) console.log(`           el telón dura ${s(h.juego - h.carga)}`);
  }
  if (conHitos) {
    // El dato bueno es el de la página (`__hitos.juego`); el reloj de aquí pregunta
    // una vez por segundo y la página parada tarda en contestar.
    if (h?.juego) console.log(`JUEGO      se juega a los ${s(h.juego)} de pedir la página`);
    else console.log(`JUEGO      NO SE LLEGA A JUGAR en ${espera} s`);
  }
  if (estado.carga) console.log(`CARGA      ${String(estado.carga).replace(/^carga:\s*/, '')}`);
  if (estado.medida) console.log(`MEDIDA     ${String(estado.medida).slice(0, 260)}`);
  if (estado.tirones) {
    console.log(`TIRONES    ${estado.tirones.length}`);
    for (const t of estado.tirones.slice(0, 30)) console.log(`           ${String(t).slice(0, 260)}`);
  }
  if (fps !== null) console.log(`FPS        ${fps.toFixed(1)} (cinco segundos, sin tope de 60)`);
  console.log(`ERRORES    ${errores.length === 0 ? (conMenu ? 'ninguno: ni en la consola ni en los enlaces' : 'ninguno en la consola') : errores.length}`);
  for (const e of errores.slice(0, 20)) console.log(`           ${e.slice(0, 300)}`);
  console.log(`PETICIONES ${fallidas.length === 0 ? 'ninguna fallida' : `${fallidas.length} fallidas`}`);
  for (const f of fallidas.slice(0, 20)) console.log(`           ${f.slice(0, 300)}`);
  if (telonLlego !== null && h?.juego && telonLlego * 1000 > h.juego + 1000) {
    console.log('AVISO      la captura 1_telon llegó con el telón ya abierto: puede ser ya la mesa');
  }
  console.log(`CAPTURAS   ${capturas.length === 0 ? 'ninguna' : ''}`);
  for (const c of capturas) console.log(`           ${c}`);
  if (listo === null) {
    codigo = 1;
    console.log(conMenu ? 'RESULTADO  EL MENÚ NO APARECE (código 1)' : 'RESULTADO  NO ARRANCÓ (código 1)');
  } else if (errores.length > 0 || fallidas.length > 0) {
    codigo = 3;
    console.log(conMenu ? 'RESULTADO  el menú aparece, PERO con errores: están arriba (código 3)'
      : 'RESULTADO  arrancó, PERO con errores de consola o peticiones fallidas: están arriba (código 3)');
  } else if (conMenu) {
    codigo = 0;
    console.log('RESULTADO  el menú aparece y todas sus entradas llevan a una página que contesta (código 0). '
      + 'Que cada una ARRANQUE se mira con su dirección; cómo se ve, en la captura');
  } else {
    codigo = 0;
    console.log(`RESULTADO  arrancó sin errores (código 0)${conHitos ? '' : '. Sin --hitos eso es solo el motor: abre las capturas'}`);
  }
} catch (e) {
  console.error(`FALLO      ${e.message}`);
} finally {
  // Cerrar Chrome por las buenas (suelta el perfil) y, si no, por las malas.
  try {
    if (puerta) {
      const navegador = await Cdp.abrir(puerta.navegador, 3000);
      await conTope(navegador.enviar('Browser.close'), 3000);
    }
  } catch { /* ya estaba cerrado */ }
  await dormir(800);
  recoger();
}
process.exit(codigo);
