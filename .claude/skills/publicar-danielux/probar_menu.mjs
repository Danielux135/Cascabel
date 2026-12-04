#!/usr/bin/env node
// probar_menu.mjs — PRUEBA EL MENÚ DE VERSIONES ANTES DE PUBLICARLO, sin exportar.
//
// En el equipo de Daniel no se puede exportar (no hay plantillas de exportación),
// así que el primer export de verdad de un cambio en `web/pagina.html` es el de la
// receta, ya publicando. Esto lo ensaya antes:
//   1. Hace con la cáscara lo que hace Godot al exportar: sustituye sus ocho
//      marcadores renglón a renglón. Los valores los saca de la página YA
//      PUBLICADA, que es una cáscara sustituida por Godot.
//   2. La sirve en local como si fuese danielux.es/Cascabel/, y todo lo demás (el
//      arrancador, el .wasm, el .pck, los iconos) lo pide al sitio publicado y lo
//      pasa tal cual, sin guardar nada: la página nueva con el juego de verdad.
//   3. La conduce en un Chrome sin ventana: teclado, ratón, número, arrancar el
//      juego desde el menú (que tiene que ser su PRIMERA entrada), volver con
//      Atrás, la vista de móvil, colores forzados y sin JavaScript.
// Nada más sustituir dice IGUAL si la página que sale es, byte a byte, la que ya
// está publicada, o DISTINTA si lleva un cambio que aún no lo está.
//
//   node <esta carpeta>/probar_menu.mjs [opciones]
//
//   --cascara <fichero>   la cáscara a probar. Por defecto, `web/pagina.html` del
//                         repo en el que está esta carpeta y, si ahí no hay (la
//                         rama prueba-3d no la tiene: es de master), la de
//                         C:/dev/tilt-os.
//   --publicado <dir>     la página publicada de la que salen los valores y el
//                         juego (https://danielux.es/Cascabel/)
//   --salida <carpeta>    dónde deja las capturas y la página simulada. FUERA del
//                         repo. Por defecto, una carpeta nueva en temporales.
//   --sin-juego           no arranca el juego: solo el menú (26 comprobaciones
//                         en vez de 35)
//
// Escribe PASA o FALLA por comprobación y acaba con 0 solo si pasan todas (2 si
// se la llamó mal o no pudo ni empezar). LAS CAPTURAS HAY QUE ABRIRLAS: que la
// elegida se lea, que nada se corte y que el juego salga como salía lo dicen ellas.
// Como `comprobar_publicado.mjs`: no instala nada (Node 22 o más y el Chrome del
// equipo), usa un perfil de usar y tirar, y de una en una.
import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const USO = 'Uso: node probar_menu.mjs [--cascara web/pagina.html] [--publicado https://danielux.es/Cascabel/] '
  + '[--salida carpeta] [--sin-juego]';
const mal = (porque) => {
  console.error(`${porque}\n${USO}`);
  process.exit(2);
};
const CON_VALOR = ['--cascara', '--publicado', '--salida'];
const valores = {};
let sinJuego = false;
const ARG = process.argv.slice(2);
for (let i = 0; i < ARG.length; i++) {
  if (CON_VALOR.includes(ARG[i])) {
    if (i + 1 >= ARG.length) mal(`A ${ARG[i]} le falta el valor.`);
    valores[ARG[i]] = ARG[++i];
  } else if (ARG[i] === '--sin-juego') {
    sinJuego = true;
  } else {
    mal(`No conozco «${ARG[i]}».`);
  }
}
const AQUI = dirname(fileURLToPath(import.meta.url));
const cascara = valores['--cascara'] ? resolve(valores['--cascara'])
  : [resolve(AQUI, '../../../web/pagina.html'), 'C:/dev/tilt-os/web/pagina.html'].find((r) => existsSync(r));
if (!cascara || !existsSync(cascara)) {
  mal('No encuentro la cáscara. Está en la rama master (web/pagina.html): dime dónde con --cascara.');
}
let publicado;
try {
  publicado = new URL(valores['--publicado'] ?? 'https://danielux.es/Cascabel/');
} catch {
  mal('--publicado quiere una dirección entera, como https://danielux.es/Cascabel/');
}
if (!publicado.pathname.endsWith('/')) publicado.pathname += '/';
const sello = new Date().toISOString().replace(/[-:]/g, '').slice(0, 15);
const salida = resolve(valores['--salida'] ?? join(tmpdir(), `cascabel-menu-${sello}`));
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
let fallos = 0;
const comprobar = (que, vale, visto = '') => {
  if (!vale) fallos++;
  console.log(`${vale ? 'PASA ' : 'FALLA'}  ${que}${visto === '' ? '' : `  [${visto}]`}`);
};

// ---- 1. Lo que hace Godot al exportar (EditorExportPlatformWeb::_replace_strings):
// renglón a renglón, cada marcador por su valor, EN ESTE ORDEN, que es el de su
// tabla: SPLASH va detrás de SPLASH_COLOR y SPLASH_CLASSES, o se comería su principio.
let sirviendo;
try {
  sirviendo = await (await fetch(publicado, { signal: AbortSignal.timeout(30000) })).text();
} catch (e) {
  console.error(`No puedo leer ${publicado.href}: ${e.message}`);
  process.exit(2);
}
sirviendo = sirviendo.replace(/\r\n/g, '\n');
const sacar = (patron, que) => {
  const m = sirviendo.match(patron);
  if (!m) {
    console.error(`No encuentro ${que} en ${publicado.href}: ¿ha cambiado la página publicada?`);
    process.exit(2);
  }
  return m[1];
};
const MARCADORES = [
  ['$GODOT_URL', sacar(/<script src="([^"]+)"><\/script>/, 'el arrancador')],
  ['$GODOT_PROJECT_NAME', sacar(/<title>([\s\S]*?)<\/title>/, 'el título')],
  ['$GODOT_HEAD_INCLUDE', sacar(/<\/style>\n\t\t([\s\S]*?)\n\t<\/head>/, 'lo que Godot añade al head')],
  ['$GODOT_CONFIG', sacar(/const GODOT_CONFIG = (.*?);\n/, 'la configuración')],
  ['$GODOT_SPLASH_COLOR', sacar(/#status \{\n\tbackground-color: (.*?);/, 'el color del telón')],
  ['$GODOT_SPLASH_CLASSES', sacar(/<img id="status-splash" class="([^"]*)"/, 'las clases del telón')],
  ['$GODOT_SPLASH', sacar(/<img id="status-splash" class="[^"]*" src="([^"]*)"/, 'la imagen del telón')],
  ['$GODOT_THREADS_ENABLED', sacar(/const GODOT_THREADS_ENABLED = (.*?);\n/, 'los hilos')],
];
const fuente = readFileSync(cascara, 'utf8').replace(/\r\n/g, '\n');
// Godot escribe cada renglón con su salto detrás, también el último: por eso lo
// publicado acaba con un salto de más que la cáscara (comprobado el 4-dic, 14.295
// bytes publicados contra los 14.294 que salían aquí uniendo con saltos).
const pagina = fuente.split('\n').map((renglon) => {
  let r = renglon;
  for (const [marcador, valor] of MARCADORES) r = r.split(marcador).join(valor);
  return `${r}\n`;
}).join('');
mkdirSync(salida, { recursive: true });
writeFileSync(join(salida, 'index.html'), pagina);
console.log(`CÁSCARA    ${cascara}`);
console.log(`VALORES    de ${publicado.href}`);
const faltan = MARCADORES.map(([m]) => m).filter((m) => !fuente.includes(m));
comprobar('la cáscara tiene los ocho marcadores de Godot', faltan.length === 0, faltan.join(', '));
const sobran = [...new Set(pagina.match(/\$GODOT_[A-Z_]+/g) ?? [])];
comprobar('no queda ningún marcador sin sustituir', sobran.length === 0, sobran.join(', '));
const igual = pagina === sirviendo;
console.log(igual ? 'IGUAL      la página simulada es idéntica a la publicada, byte a byte: no hay nada nuevo que publicar en ella'
  : 'DISTINTA   la página simulada no es la publicada: lo que se prueba aquí es lo que se va a publicar');

// ---- 2. El servidor local: la página simulada, y lo demás, del sitio publicado.
const RUTA = publicado.pathname;
const pedidas = [];
const servidor = createServer(async (pide, da) => {
  const ruta = pide.url.split('?')[0];
  pedidas.push(`${pide.method} ${pide.url}`);
  try {
    if (ruta === RUTA || ruta === `${RUTA}index.html`) {
      const cuerpo = Buffer.from(pagina, 'utf8');
      // Las mismas cabeceras de caché que Pages: con «no-store» el navegador podría no
      // guardar la página para el botón Atrás, y aquí se prueba como va a estar.
      da.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8', 'Content-Length': cuerpo.length, 'Cache-Control': 'max-age=600' });
      da.end(pide.method === 'HEAD' ? undefined : cuerpo);
      return;
    }
    const r = await fetch(publicado.origin + pide.url, { method: pide.method === 'HEAD' ? 'HEAD' : 'GET' });
    const cabeceras = {};
    for (const c of ['content-type', 'last-modified']) {
      if (r.headers.get(c)) cabeceras[c] = r.headers.get(c);
    }
    da.writeHead(r.status, cabeceras);
    if (pide.method !== 'HEAD' && r.body) {
      for await (const trozo of r.body) da.write(trozo);
    }
    da.end();
  } catch {
    if (!da.headersSent) da.writeHead(502);
    da.end();
  }
});
await new Promise((si) => servidor.listen(0, '127.0.0.1', si));
const url = `http://127.0.0.1:${servidor.address().port}${RUTA}`;
console.log(`SIRVIENDO  ${url}`);

// ---- 3. El Chrome sin ventana.
const perfil = mkdtempSync(join(tmpdir(), 'cascabel-menu-perfil-'));
const chrome = spawn(CHROME, ['--headless=new', '--remote-debugging-port=0', `--user-data-dir=${perfil}`,
  '--window-size=1366,768', '--ignore-gpu-blocklist', '--enable-gpu', '--mute-audio', '--no-first-run',
  '--no-default-browser-check', 'about:blank'], { stdio: 'ignore' });
let navegador = null;
const recoger = () => {
  try { servidor.close(); } catch { /* ya cerrado */ }
  try { chrome.kill(); } catch { /* ya no está */ }
  try { rmSync(perfil, { recursive: true, force: true, maxRetries: 10, retryDelay: 400 }); } catch { /* se queda en temporales */ }
};
for (const senal of ['SIGINT', 'SIGTERM', 'SIGHUP']) {
  process.on(senal, () => { recoger(); process.exit(130); });
}

try {
  let puerto = null;
  for (let i = 0; i < 80 && !puerto; i++) {
    await dormir(250);
    try {
      const [p, ruta] = readFileSync(join(perfil, 'DevToolsActivePort'), 'utf8').split(/\r?\n/);
      if (Number(p) > 0) {
        puerto = Number(p);
        navegador = `ws://127.0.0.1:${puerto}${(ruta ?? '').trim()}`;
      }
    } catch { /* todavía no lo ha escrito */ }
  }
  if (!puerto) throw new Error('Chrome no ha abierto su puerto de depuración en 20 s');
  let objetivo = null;
  for (let i = 0; i < 40 && !objetivo; i++) {
    try {
      const lista = await (await fetch(`http://127.0.0.1:${puerto}/json/list`, { signal: AbortSignal.timeout(3000) })).json();
      objetivo = lista.find((t) => t.type === 'page');
    } catch { /* todavía no contesta */ }
    if (!objetivo) await dormir(250);
  }
  if (!objetivo) throw new Error('Chrome no enseña ninguna pestaña');
  const ws = new WebSocket(objetivo.webSocketDebuggerUrl);
  await new Promise((si, no) => {
    ws.addEventListener('open', si, { once: true });
    ws.addEventListener('error', () => no(new Error('no conecta con Chrome')), { once: true });
  });
  let n = 0;
  const pendientes = new Map();
  const consola = [];
  const errores = [];
  ws.addEventListener('message', (m) => {
    const d = JSON.parse(m.data);
    if (d.id) {
      const p = pendientes.get(d.id);
      if (!p) return;
      pendientes.delete(d.id);
      if (d.error) p.no(new Error(d.error.message));
      else p.si(d.result);
    } else if (d.method === 'Runtime.consoleAPICalled') {
      const texto = d.params.args.map((a) => a.value ?? a.description ?? '').join(' ');
      consola.push(texto);
      if (d.params.type === 'error') errores.push(texto);
    } else if (d.method === 'Runtime.exceptionThrown') {
      const e = d.params.exceptionDetails;
      errores.push(`EXCEPCIÓN: ${e.exception?.description ?? e.text}`);
    }
  });
  // Todo lo que se le pide a Chrome lleva tope: con la página compilando, no contesta.
  const enviar = (method, params = {}, tope = 30000) => {
    const id = ++n;
    ws.send(JSON.stringify({ id, method, params }));
    return Promise.race([
      new Promise((si, no) => pendientes.set(id, { si, no })),
      dormir(tope).then(() => { throw new Error(`Chrome no contesta a ${method} en ${tope / 1000} s`); }),
    ]);
  };
  const js = async (expresion) => {
    const r = await enviar('Runtime.evaluate', { expression: expresion, returnByValue: true, awaitPromise: true });
    if (r.exceptionDetails) throw new Error(`en la página: ${r.exceptionDetails.exception?.description ?? r.exceptionDetails.text}`);
    return r.result.value;
  };
  const foto = async (nombre) => {
    const r = await enviar('Page.captureScreenshot', { format: 'png' });
    writeFileSync(join(salida, `${nombre}.png`), Buffer.from(r.data, 'base64'));
  };
  const TECLAS = {
    ArrowDown: { key: 'ArrowDown', code: 'ArrowDown', windowsVirtualKeyCode: 40 },
    ArrowUp: { key: 'ArrowUp', code: 'ArrowUp', windowsVirtualKeyCode: 38 },
    Home: { key: 'Home', code: 'Home', windowsVirtualKeyCode: 36 },
    End: { key: 'End', code: 'End', windowsVirtualKeyCode: 35 },
    Enter: { key: 'Enter', code: 'Enter', windowsVirtualKeyCode: 13, text: '\r' },
  };
  for (let d = 1; d <= 9; d++) {
    TECLAS[d] = { key: String(d), code: `Digit${d}`, windowsVirtualKeyCode: 48 + d, text: String(d) };
  }
  const tecla = async (nombre) => {
    const t = TECLAS[nombre];
    await enviar('Input.dispatchKeyEvent', { type: t.text ? 'keyDown' : 'rawKeyDown', ...t });
    await enviar('Input.dispatchKeyEvent', { type: 'keyUp', key: t.key, code: t.code, windowsVirtualKeyCode: t.windowsVirtualKeyCode });
    await dormir(150);
  };
  // Las entradas que SE VEN elegidas: las que tienen el fondo distinto del de la página.
  const ELEGIDA = `(() => { const fondo = getComputedStyle(document.getElementById('menu')).backgroundColor;
    return Array.from(document.querySelectorAll('#entradas a')).filter((a) => {
      const f = getComputedStyle(a).backgroundColor; return f !== fondo && f !== 'rgba(0, 0, 0, 0)'; })
      .map((a) => a.dataset.entrada).join(','); })()`;
  const ir = async (destino) => {
    await enviar('Page.navigate', { url: destino });
    for (let i = 0; i < 100; i++) {
      await dormir(200);
      try {
        if (await js('document.readyState') === 'complete') return;
      } catch { /* cambiando de página */ }
    }
  };

  await enviar('Page.enable');
  await enviar('Runtime.enable');

  // -- El menú, con la ventana SIN foco (una pestaña abierta detrás de otra).
  await ir(url);
  const entradas = JSON.parse(await js(`JSON.stringify(Array.from(document.querySelectorAll('#entradas a')).map((a) => ({
    clave: a.dataset.entrada || '', nombre: (a.querySelector('b') || a).textContent.trim(), destino: a.href })))`));
  const N = entradas.length;
  comprobar('el menú tiene entradas, y cada una su data-entrada', N >= 1 && entradas.every((e) => e.clave !== ''), `${N} entradas`);
  entradas.forEach((e, i) => console.log(`           ${i + 1}. ${e.nombre}  →  ${e.destino.replace(url, publicado.href)}`));
  if (N === 0) throw new Error('sin entradas no hay nada que probar');
  const clave = (i) => entradas[((i % N) + N) % N].clave;
  comprobar('sin foco en la ventana, la primera entrada se ve elegida igualmente', await js(ELEGIDA) === clave(0), await js(ELEGIDA));

  // -- Con foco, que es lo normal.
  await enviar('Emulation.setFocusEmulationEnabled', { enabled: true });
  await ir(url);
  comprobar('al cargar, la elegida es la primera, y solo ella', await js(ELEGIDA) === clave(0), await js(ELEGIDA));
  const ancho = JSON.parse(await js('JSON.stringify([document.documentElement.scrollWidth, innerWidth])'));
  comprobar('no sobra página a lo ancho', ancho[0] <= ancho[1], ancho.join('/'));
  comprobar('el lienzo del juego y su telón no se ven en el menú',
    await js("getComputedStyle(document.getElementById('canvas')).display + getComputedStyle(document.getElementById('status')).display") === 'nonenone');
  comprobar('con el menú delante no se ha pedido ni el .wasm ni el .pck', !pedidas.some((p) => /\.(wasm|pck)(\?|$)/.test(p)));
  comprobar('el menú deja ampliar con los dedos (el juego no)',
    !(await js("document.querySelector('meta[name=viewport]').content")).includes('user-scalable=no'));
  // Lo que oye un lector de pantalla: el nombre de cada enlace empieza por el de la entrada.
  await enviar('Accessibility.enable');
  const arbol = await enviar('Accessibility.getFullAXTree');
  const leidos = arbol.nodes.filter((nodo) => nodo.role?.value === 'link' && !nodo.ignored).map((nodo) => nodo.name?.value ?? '');
  comprobar('un lector de pantalla lee cada entrada por su nombre', leidos.length === N && leidos.every((l, i) => l.startsWith(entradas[i].nombre)), leidos.join(' | ').slice(0, 200));
  await enviar('Accessibility.disable');
  await foto('1_menu');

  await tecla('ArrowDown');
  comprobar('Abajo: la elegida pasa a ser la segunda, y solo ella', await js(ELEGIDA) === clave(1), await js(ELEGIDA));
  await foto('2_abajo');
  await tecla('Home');
  await tecla('ArrowUp');
  comprobar('Arriba desde la primera: da la vuelta a la última', await js(ELEGIDA) === clave(N - 1), await js(ELEGIDA));
  await tecla('ArrowDown');
  comprobar('Abajo desde la última: da la vuelta a la primera', await js(ELEGIDA) === clave(0), await js(ELEGIDA));
  await tecla('End');
  comprobar('Fin: la última', await js(ELEGIDA) === clave(N - 1), await js(ELEGIDA));
  await tecla('Home');
  comprobar('Inicio: la primera', await js(ELEGIDA) === clave(0), await js(ELEGIDA));
  if (N < 9) {
    await tecla(N + 1);
    comprobar(`un número sin entrada (${N + 1}) no hace nada`, await js('location.href') === url && await js(ELEGIDA) === clave(0));
  }

  // El ratón encima de una entrada la elige; y con el ratón quieto ahí, el teclado
  // sigue mandando: no quedan dos en negativo.
  if (N >= 2) {
    const cual = Math.min(2, N - 1);
    const caja = JSON.parse(await js(`JSON.stringify(document.querySelectorAll('#entradas a')[${cual}].getBoundingClientRect())`));
    const punto = { x: Math.round(caja.x + caja.width / 2), y: Math.round(caja.y + caja.height / 2) };
    await enviar('Input.dispatchMouseEvent', { type: 'mouseMoved', x: punto.x - 5, y: punto.y, pointerType: 'mouse' });
    await enviar('Input.dispatchMouseEvent', { type: 'mouseMoved', ...punto, pointerType: 'mouse' });
    await dormir(200);
    comprobar(`el ratón encima de la entrada ${cual + 1} la elige`, await js(ELEGIDA) === clave(cual), await js(ELEGIDA));
    await tecla('ArrowDown');
    comprobar('con el ratón quieto ahí, Abajo elige la siguiente y solo ella', await js(ELEGIDA) === clave(cual + 1), await js(ELEGIDA));
    await foto('3_raton_y_teclado');

    // El número de la última entrada lleva a su página, y al volver con Atrás la
    // elegida es ESA, no la que lo era antes de pulsar.
    await tecla('Home');
    await tecla(N);
    let donde = '';
    for (let i = 0; i < 50 && donde !== entradas[N - 1].destino; i++) {
      await dormir(200);
      try { donde = await js('location.href'); } catch { donde = ''; }
    }
    comprobar(`pulsar el ${N} lleva a la última entrada`, donde === entradas[N - 1].destino, donde);
    await js('history.back()').catch(() => {});
    for (let i = 0; i < 50 && donde !== url; i++) {
      await dormir(200);
      try { donde = await js('location.href'); } catch { donde = ''; }
    }
    await dormir(500);
    comprobar('y al volver con Atrás la elegida es la que se abrió', donde === url && await js(ELEGIDA) === clave(N - 1), `${donde} · ${donde === url ? await js(ELEGIDA) : ''}`);
    await ir('about:blank');
    await ir(url);
  }

  // Con los colores forzados de Windows (alto contraste) el fondo no cuenta: la
  // elegida tiene que llevar contorno, y solo ella.
  await enviar('Emulation.setEmulatedMedia', { features: [{ name: 'forced-colors', value: 'active' }] });
  await dormir(300);
  const contornos = JSON.parse(await js("JSON.stringify(Array.from(document.querySelectorAll('#entradas a')).map((a) => getComputedStyle(a).outlineStyle))"));
  comprobar('con colores forzados (alto contraste), la elegida lleva contorno y las demás no',
    contornos[0] !== 'none' && contornos.slice(1).every((c) => c === 'none'), contornos.join(','));
  await foto('3b_alto_contraste');
  await enviar('Emulation.setEmulatedMedia', { features: [] });

  // Sin JavaScript el menú se sigue viendo y sus enlaces valen; lo dice, y no
  // explica un teclado que ahí no hace nada.
  await enviar('Emulation.setScriptExecutionDisabled', { value: true });
  await ir(url);
  const sinJs = JSON.parse(await js(`JSON.stringify({
    enlaces: document.querySelectorAll('#entradas a').length,
    aviso: !!document.querySelector('#menu noscript') && document.querySelector('#menu noscript').getClientRects().length > 0,
    teclado: Array.from(document.querySelectorAll('.teclado')).every((e) => getComputedStyle(e).display === 'none'),
    arriba: Math.round(document.getElementById('menu').getBoundingClientRect().top) })`));
  comprobar('sin JavaScript: el menú se ve desde arriba, con su aviso, sus enlaces y sin la ayuda del teclado',
    sinJs.enlaces === N && sinJs.aviso && sinJs.teclado && sinJs.arriba === 0, JSON.stringify(sinJs));
  await foto('3c_sin_javascript');
  await enviar('Emulation.setScriptExecutionDisabled', { value: false });
  await ir(url);

  // -- Intro arranca el juego, que se ve como se veía; Atrás vuelve al menú.
  if (!sinJuego) {
    consola.length = 0;
    errores.length = 0;
    await tecla('Enter');
    let motor = null;
    const t0 = Date.now();
    while (Date.now() - t0 < 120000 && motor === null) {
      await dormir(500);
      if (consola.some((c) => c.includes('Godot Engine v'))) motor = (Date.now() - t0) / 1000;
    }
    comprobar('Intro en la primera entrada: se va a «?juego»', new URL(await js('location.href')).search === '?juego', await js('location.href'));
    comprobar('y el motor arranca', motor !== null, motor === null ? 'no arranca en 120 s' : `${motor.toFixed(1)} s`);
    await dormir(3000);
    comprobar('con el juego, el menú no se ve y el lienzo sí',
      await js("getComputedStyle(document.getElementById('menu')).display + '/' + getComputedStyle(document.getElementById('canvas')).display") === 'none/block');
    comprobar('el telón de carga se ha quitado', await js("document.getElementById('status') === null"));
    comprobar('el juego sigue sin dejar ampliar con los dedos, como la plantilla',
      (await js("document.querySelector('meta[name=viewport]').content")).includes('user-scalable=no'));
    const lienzo = JSON.parse(await js("JSON.stringify([document.getElementById('canvas').clientWidth, document.getElementById('canvas').clientHeight, innerWidth, innerHeight])"));
    comprobar('el lienzo ocupa la ventana entera', lienzo[0] === lienzo[2] && lienzo[1] === lienzo[3], lienzo.join('/'));
    await foto('4_juego_apagado');
    const centro = { x: Math.round(lienzo[2] / 2), y: Math.round(lienzo[3] / 2), button: 'left', clickCount: 1 };
    await enviar('Input.dispatchMouseEvent', { type: 'mousePressed', ...centro });
    await enviar('Input.dispatchMouseEvent', { type: 'mouseReleased', ...centro });
    await dormir(12000);
    await foto('5_juego_encendido');
    comprobar('ningún error en la consola con el juego', errores.length === 0, errores.join(' | ').slice(0, 300));
    await js('history.back()').catch(() => {});
    await dormir(2500);
    comprobar('Atrás: vuelve al menú', await js('location.href') === url && await js("getComputedStyle(document.getElementById('menu')).display") !== 'none', await js('location.href'));
    comprobar('y vuelve con UNA entrada elegida', (await js(ELEGIDA)).split(',').filter(Boolean).length === 1, await js(ELEGIDA));
    await foto('6_de_vuelta');
  }

  // -- En un móvil: sin desplazamiento a lo ancho, sin la ayuda del teclado, y con sitio para el dedo.
  errores.length = 0;
  await enviar('Emulation.setDeviceMetricsOverride', { width: 390, height: 844, deviceScaleFactor: 2, mobile: true });
  await enviar('Emulation.setTouchEmulationEnabled', { enabled: true });
  await ir(url);
  const movil = JSON.parse(await js('JSON.stringify([document.documentElement.scrollWidth, innerWidth])'));
  comprobar('en un móvil (390 px) no hay desplazamiento a lo ancho', movil[0] <= movil[1], movil.join('/'));
  comprobar('en un móvil no se explica el teclado',
    await js("Array.from(document.querySelectorAll('.teclado')).every((e) => getComputedStyle(e).display === 'none')"));
  const dedo = JSON.parse(await js("JSON.stringify(Array.from(document.querySelectorAll('#entradas a')).map((a) => Math.round(a.getBoundingClientRect().height)))"));
  comprobar('cada entrada tiene sitio para el dedo (44 px o más)', dedo.every((h) => h >= 44), dedo.join(','));
  await foto('7_movil');
  comprobar('ningún error en la consola con el menú en el móvil', errores.length === 0, errores.join(' | ').slice(0, 300));
  ws.close();
} catch (e) {
  fallos++;
  console.error(`FALLO      ${e.message}`);
} finally {
  // Cerrar Chrome por las buenas (suelta el perfil) y, si no, por las malas.
  try {
    if (navegador) {
      const cierre = new WebSocket(navegador);
      await Promise.race([new Promise((si) => cierre.addEventListener('open', si, { once: true })), dormir(3000)]);
      cierre.send(JSON.stringify({ id: 1, method: 'Browser.close' }));
    }
  } catch { /* ya estaba cerrado */ }
  await dormir(800);
  recoger();
}
console.log(`CAPTURAS   ${salida}`);
console.log(fallos === 0 ? 'RESULTADO  todo pasa (código 0). Abre las capturas' : `RESULTADO  ${fallos} FALLAN (código 1)`);
process.exit(fallos === 0 ? 0 : 1);
