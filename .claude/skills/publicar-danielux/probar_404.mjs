#!/usr/bin/env node
// probar_404.mjs — ensaya, SIN NAVEGADOR, el script del 404.html de la web
// personal de Daniel, que es el que hace que danielux.es/CASCABEL, /CasCabel/ o
// /Cascabel-3D/ acaben en la dirección buena. Saca el <script> del fichero TAL
// CUAL, lo ejecuta con un `location` de pega contra una tabla de direcciones y
// mira dos cosas: que cada una redirija adonde debe (o se quede), y que ninguna
// dirección de destino vuelva a redirigir (sin bucles). Y como solo ejecuta ese
// script, mira también que el fichero no pueda redirigir por otro lado: un solo
// <script>, ningún meta refresh, nada dejado para después, y el enlace del
// aviso con target="_top".
//
//   node <esta carpeta>/probar_404.mjs <ruta de un 404.html>     el de un clon, ANTES de subirlo
//   node <esta carpeta>/probar_404.mjs https://danielux.es/404.html   el PUBLICADO
//
// El 404.html no está en este repo: vive en `public/404.html` del repo
// Danielux135/Danielux135.github.io (SKILL.md, «Las mayúsculas de la dirección»).
// Si a su lista BUENAS se le añade un nombre, aquí se añade a NOMBRES y se le
// escriben sus casos en CASOS: mientras las dos listas no digan lo mismo, o el
// nombre nuevo no tenga casos que lleven a él, esto da MAL.
//
// Acaba en 0 si todo cuadra, en 1 si algo no, en 2 si no puede leer el fichero.
// No instala nada: Node 22 o más.
import { readFileSync } from 'node:fs';

// Los primeros tramos buenos, escritos como el repo de cada página. Tiene que
// ser, letra por letra, la lista BUENAS del 404.html.
const NOMBRES = ['Cascabel', 'cascabel-3d'];

const origen = process.argv[2];
if (!origen) {
  console.error('Uso: node probar_404.mjs <ruta de un 404.html | https://danielux.es/404.html>');
  process.exit(2);
}

async function leer() {
  if (!/^https?:\/\//.test(origen)) return readFileSync(origen, 'utf8');
  const r = await fetch(origen, { signal: AbortSignal.timeout(20000) });
  if (!r.ok) throw new Error(`contesta ${r.status}`);
  return r.text();
}

async function probar() {
  let fuente;
  try {
    fuente = await leer();
  } catch (e) {
    console.error(`No puedo leer ${origen}: ${e.message}`);
    return 2;
  }
  const trozo = /<script>([\s\S]*?)<\/script>/.exec(fuente);
  if (!trozo) {
    console.error(`En ${origen} no hay ningún <script>: no es el 404.html que corrige las mayúsculas.`);
    return 2;
  }
  const correr = new Function('location', trozo[1]);
  return repasar(correr, trozo[1], fuente);
}

// [ruta, consulta, ancla, destino esperado o null si se tiene que quedar]
const CASOS = [
  // El menú y el juego, escritos de todas las maneras.
  ['/cascabel', '', '', '/Cascabel/'],
  ['/cascabel/', '', '', '/Cascabel/'],
  ['/CASCABEL', '', '', '/Cascabel/'],
  ['/CASCABEL/', '', '', '/Cascabel/'],
  ['/CasCabel/', '?juego', '#a', '/Cascabel/?juego#a'],
  ['/cAsCaBeL', '?juego', '', '/Cascabel/?juego'],
  ['/cascabel', '?juego', '', '/Cascabel/?juego'],
  ['/CASCABEL/index.html', '', '', '/Cascabel/index.html'],
  ['/CASCABEL/a/b/c.html', '?x=1&y=2', '#z', '/Cascabel/a/b/c.html?x=1&y=2#z'],
  // Solo se corrige el PRIMER tramo: lo de detrás llega con sus mayúsculas, que
  // en una ruta, en una consulta y en un ancla también cuentan.
  ['/CASCABEL/Sub/Index.HTML', '?Mesa=Grande&X=Y', '#Ancla', '/Cascabel/Sub/Index.HTML?Mesa=Grande&X=Y#Ancla'],
  ['/CASCABEL', '', '#Ancla', '/Cascabel/#Ancla'],
  // Y «tal cual» es sin descodificar ni volver a codificar: %23 no es un ancla.
  ['/CASCABEL/a%23b%20c%3Fd', '', '', '/Cascabel/a%23b%20c%3Fd'],
  // Las pruebas 3D.
  ['/CASCABEL-3D', '', '', '/cascabel-3d/'],
  ['/Cascabel-3D/', '?mesa=grande', '', '/cascabel-3d/?mesa=grande'],
  ['/Cascabel-3d/', '?mesa=cripta', '', '/cascabel-3d/?mesa=cripta'],
  ['/Cascabel-3d', '?mesa=cripta', '#x', '/cascabel-3d/?mesa=cripta#x'],
  ['/cascabel-3D/A', '?Q=1', '#B', '/cascabel-3d/A?Q=1#B'],
  // Ya bien escritas: si llegan al 404 es que lo de detrás no existe, y se quedan.
  ['/Cascabel', '', '', null],
  ['/Cascabel/', '', '', null],
  ['/Cascabel/no-existe', '', '', null],
  ['/Cascabel/no-existe/', '?juego', '#a', null],
  ['/cascabel-3d', '', '', null],
  ['/cascabel-3d/', '', '', null],
  ['/cascabel-3d/no-existe', '', '', null],
  // Mal escritas y además con algo detrás que no existe: un salto y se queda.
  ['/CASCABEL/no-existe', '', '', '/Cascabel/no-existe'],
  // Lo que se parece pero no es.
  ['/cascabel3d', '', '', null],
  ['/cascabelx', '', '', null],
  ['/xcascabel', '', '', null],
  ['/casca', '', '', null],
  ['/otra/Cascabel', '', '', null],
  ['/otra/CASCABEL', '', '', null],
  // El resto de la web personal y las rarezas.
  ['/', '', '', null],
  ['', '', '', null],
  ['//CASCABEL', '', '', null],
  ['/CASCABEL//otra.example/x', '', '', '/Cascabel//otra.example/x'],
  ['/%43ascabel', '', '', null],
  ['/foskia/no-existe', '', '', null],
  ['/demos/esto-no', '?a=b', '', null],
  ['/constructor', '', '', null],
  ['/__proto__/x', '', '', null],
];

function repasar(correr, fuente, fichero) {
  let mal = 0;
  // Lo que esta prueba no ejecuta no puede redirigir. Aquí solo se corre el
  // primer <script>, una vez y sin esperar: así que el fichero no puede llevar
  // otro (ni uno viejo comentado delante, que sería el que se probase), ni un
  // meta refresh, ni dejar nada para después.
  const cuantos = (fichero.match(/<script\b/gi) ?? []).length;
  if (cuantos !== 1) {
    mal += 1;
    console.log(`MAL  el fichero tiene ${cuantos} <script>: tiene que tener uno solo, el que se prueba`);
  }
  if (/http-equiv\s*=\s*["']?refresh/i.test(fichero)) {
    mal += 1;
    console.log('MAL  el fichero lleva un meta refresh: mandaría a otra parte TODOS los 404 de la web, y esta prueba no lo ejecuta');
  }
  const luego = /\b(setTimeout|setInterval|requestAnimationFrame|queueMicrotask|addEventListener|Promise|async|await|onload)\b/.exec(fuente);
  if (luego) {
    mal += 1;
    console.log(`MAL  el script deja algo para después (${luego[1]}): esta prueba solo ve lo que hace al cargarse`);
  }
  // El enlace del aviso sale del marco: la portada abre sus demos en marcos, y un
  // 404 dentro de uno cargaría la web dentro de sí misma.
  for (const enlace of fichero.match(/<a\b[^>]*>/gi) ?? []) {
    if (!/target\s*=\s*["']?_top/i.test(enlace)) {
      mal += 1;
      console.log(`MAL  un enlace no lleva target="_top": ${enlace}`);
    }
  }
  // La lista del fichero y la de aquí, la misma: si al 404 le han añadido un
  // nombre y aquí no hay casos para él, pasaría en verde sin haberlo mirado.
  const lista = /BUENAS\s*=\s*\[([^\]]*)\]/.exec(fuente);
  const suyos = lista ? [...lista[1].matchAll(/['"]([^'"]+)['"]/g)].map((m) => m[1]) : null;
  if (!suyos || JSON.stringify(suyos) !== JSON.stringify(NOMBRES)) {
    mal += 1;
    console.log(`MAL  la lista BUENAS del fichero es ${suyos ? JSON.stringify(suyos) : 'ilegible'} y esta prueba conoce ${JSON.stringify(NOMBRES)}: `
      + 'hay que poner NOMBRES igual y escribir los casos del nombre nuevo');
  }
  // Y que cada nombre tenga de verdad sus casos: con el nombre en NOMBRES y la
  // tabla sin tocar, las dos listas cuadran y no se ha probado ni una dirección
  // suya. Hace falta al menos una que redirija a él Y lleve algo detrás (ruta,
  // consulta o ancla): es lo que dice que lo de detrás se conserva.
  for (const n of NOMBRES) {
    const suyas = CASOS.filter(([, , , e]) => e !== null && e.startsWith(`/${n}/`));
    if (suyas.length === 0) {
      mal += 1;
      console.log(`MAL  no hay ningún caso que lleve a /${n}/: escríbelos en CASOS`);
    } else if (!suyas.some(([, , , e]) => e.length > n.length + 2)) {
      mal += 1;
      console.log(`MAL  ningún caso de /${n}/ lleva nada detrás (ruta, consulta o ancla): escríbelo en CASOS`);
    }
  }
  const destinoBueno = new RegExp(`^/(${NOMBRES.map((n) => n.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('|')})(/|$)`);
  for (const [pathname, search, hash, esperado] of CASOS) {
    const location = {
      pathname, search, hash, destino: null, veces: 0,
      replace(u) { this.destino = u; this.veces += 1; },
    };
    let error = null;
    try { correr(location); } catch (e) { error = e; }
    const bien = !error && location.destino === esperado && location.veces === (esperado === null ? 0 : 1)
      // Lo que redirige se queda en el mismo sitio web: una sola barra delante y,
      // detrás, un nombre de los buenos.
      && (esperado === null || destinoBueno.test(location.destino));
    if (!bien) mal += 1;
    console.log(`${bien ? 'OK ' : 'MAL'}  ${pathname}${search}${hash}  ->  ${location.destino ?? '(se queda)'}`
      + (bien ? '' : `   [esperaba ${esperado ?? '(se queda)'}${error ? `; error: ${error.message}` : ''}]`));
  }

  // Segunda vuelta: ninguna dirección a la que se redirige vuelve a redirigir.
  for (const [, , , esperado] of CASOS) {
    if (esperado === null) continue;
    const u = new URL(esperado, 'https://ejemplo.invalid');
    const location = { pathname: u.pathname, search: u.search, hash: u.hash, destino: null, replace(d) { this.destino = d; } };
    try { correr(location); } catch { /* ya se contó arriba */ }
    if (location.destino !== null) {
      mal += 1;
      console.log(`MAL  bucle: ${esperado} vuelve a redirigir a ${location.destino}`);
    }
  }

  console.log(mal === 0 ? `\nOK  ${CASOS.length} direcciones, sin bucles  (${origen})` : `\nMAL  ${mal} fallos  (${origen})`);
  return mal === 0 ? 0 : 1;
}

// Va al final porque necesita la tabla ya escrita. Y se acaba con
// `process.exitCode`, no con `process.exit()`: en Windows, salir de golpe con la
// conexión de `fetch` todavía cerrándose revienta Node («Assertion failed …
// UV_HANDLE_CLOSING») y el código de salida que se ve es basura.
process.exitCode = await probar();
