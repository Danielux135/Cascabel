---
name: publicar-danielux
description: "Cómo se PUBLICA Cascabel en danielux.es, con las órdenes exactas: el juego (danielux.es/Cascabel/, que abre un MENÚ de versiones; el juego directo es ?juego; receta web.yml sobre master) y las pruebas 3D (danielux.es/cascabel-3d/, receta publicar.yml del repo cascabel-3d, que baja la rama prueba-3d; ?mesa=cripta, ?mesa=grande). Lanzar la receta con gh, saber qué commit hay publicado, comprobarlo con comprobar_publicado.mjs, ensayar el menú con probar_menu.mjs, añadir una mesa o una versión al menú, deshacer una publicación, colgar otro juego. Y la redirección que hace valer danielux.es/cascabel con cualquier mayúscula, en la web personal de Daniel (repo Danielux135.github.io; se ensaya con probar_404.mjs). Cárgala cuando pidan subir, publicar, colgar, desplegar o actualizar el juego, la prueba 3D, «todo» o «la web»; cuando pregunten qué hay publicado; antes de tocar web/pagina.html, esa redirección o cualquier otra cosa de la web personal; y antes de lanzar una receta de GitHub Actions de estos repos."
---

# Publicar Cascabel en danielux.es

Escrita el 4-dic-2026, el día que se publicaron las dos páginas y el menú
siguiéndola. **Lo que pone aquí se hizo ese día**, salvo lo marcado «sin probar».

Vecinas: `WEB.md` (todo lo medido; cada rama tiene el suyo), `export-web` (lo
que en un navegador se comporta distinto; solo está en `master`) y `prueba-3d`
(ensayar la web sin exportar, por ANGLE; solo está en la rama `prueba-3d`).

**Esta carpeta vive IGUAL en las dos ramas** (`master` y `prueba-3d`): la skill y
sus tres herramientas (`comprobar_publicado.mjs`, `probar_menu.mjs` y
`probar_404.mjs`). Si cambias una copia, lleva la carpeta entera a la otra y
comprueba que son iguales (está en «Después de publicar»).

**Las órdenes son para la herramienta Bash** (Git Bash), que vuelve a
`C:\dev\tilt-os` en cada orden: por eso van con la ruta entera o con su `cd`
delante. Si alguna se le da a Daniel para su consola (PowerShell 5.1): sin `&&`,
`curl.exe` en vez de `curl` y `Select-String` en vez de `grep`. **Varias pasan de
dos minutos** (la batería de la 3D, el ensayo en frío, `gh run watch`, ÓRBITA):
se lanzan con el tope alto o en segundo plano.

## Lo corto

**El juego y el menú** (rama `master`; el menú es parte de la página del juego):

    git -C C:/dev/tilt-os status --short
    git -C C:/dev/tilt-os fetch origin
    git -C C:/dev/tilt-os rev-parse master origin/master
    "/c/Users/Daniel/Desktop/Godot/Godot_v4.7.1-stable_win64_console.exe" --headless --path C:/dev/tilt-os --import
    "/c/Users/Daniel/Desktop/Godot/Godot_v4.7.1-stable_win64_console.exe" --headless --path C:/dev/tilt-os --script tests/prueba_sim.gd > "$TMP/bateria_master.log" 2>&1; tail -6 "$TMP/bateria_master.log"
    gh workflow run web.yml --repo Danielux135/Cascabel --ref master
    gh run watch <número> --repo Danielux135/Cascabel --exit-status --interval 10
    gh run view <número> --repo Danielux135/Cascabel --json createdAt,headSha,conclusion
    curl -sI https://danielux.es/Cascabel/index.html | grep -i last-modified
    node C:/dev/tilt-os/.claude/skills/publicar-danielux/comprobar_publicado.mjs "https://danielux.es/Cascabel/" --menu
    node C:/dev/tilt-os/.claude/skills/publicar-danielux/comprobar_publicado.mjs "https://danielux.es/Cascabel/?juego" --clic --tras 15

**Las pruebas 3D** (rama `prueba-3d`):

    git -C C:/dev/tilt-os-3d status --short
    git -C C:/dev/tilt-os-3d fetch origin
    git -C C:/dev/tilt-os-3d rev-parse prueba-3d origin/prueba-3d
    cd /c/dev/tilt-os-3d && python -I -B cripta3d/herramientas/godot3d.py importar
    cd /c/dev/tilt-os-3d && python -I -B cripta3d/herramientas/godot3d.py guion tests/prueba_sim.gd --tiempo 400 --lineas 12
    cd /c/dev/tilt-os-3d && python -I -B cripta3d/herramientas/godot3d.py escena res://cripta3d/puerta_web.tscn --fotogramas 500 --lineas 6
    cd /c/dev/tilt-os-3d && python -I -B cripta3d/herramientas/godot3d.py escena res://cripta3d/puerta_web.tscn --fotogramas 500 --lineas 6 -- --mesa=cripta --como-web --piloto
    cd /c/dev/tilt-os-3d && python -I -B cripta3d/herramientas/godot3d.py escena res://cripta3d/puerta_web.tscn --fotogramas 500 --lineas 6 -- --mesa=grande --como-web --piloto
    gh workflow run publicar.yml --repo Danielux135/cascabel-3d -f rama=prueba-3d
    gh run watch <número> --repo Danielux135/cascabel-3d --exit-status --interval 10
    gh run view <número> --repo Danielux135/cascabel-3d --json createdAt,conclusion
    gh run view <número> --repo Danielux135/cascabel-3d --log | grep -F -A1 "git log -1 --format=%H" | grep -oE "[0-9a-f]{40}" | tail -1
    curl -sI https://danielux.es/cascabel-3d/index.pck | grep -i last-modified
    cd /c/dev/tilt-os-3d && node .claude/skills/publicar-danielux/comprobar_publicado.mjs "https://danielux.es/cascabel-3d/?mesa=grande" --hitos --clic
    cd /c/dev/tilt-os-3d && node .claude/skills/publicar-danielux/comprobar_publicado.mjs "https://danielux.es/cascabel-3d/?mesa=cripta" --hitos
    cd /c/dev/tilt-os-3d && node .claude/skills/publicar-danielux/comprobar_publicado.mjs "https://danielux.es/cascabel-3d/" --clic --tras 70

**Las mayúsculas de la dirección** (no se publican con lo de arriba: viven en la
web personal de Daniel, otro repo; esto solo COMPRUEBA que siguen valiendo):

    node C:/dev/tilt-os/.claude/skills/publicar-danielux/probar_404.mjs https://danielux.es/404.html
    node C:/dev/tilt-os/.claude/skills/publicar-danielux/comprobar_publicado.mjs "https://danielux.es/cascabel" --menu
    node C:/dev/tilt-os/.claude/skills/publicar-danielux/comprobar_publicado.mjs "https://danielux.es/CASCABEL" --menu

Cada renglón tiene su porqué y lo que tiene que salir en los apartados de abajo.
**«Sube todo»** son las dos primeras listas; las dos recetas se pueden lanzar a
la par (son repos distintos) y las comprobaciones, de una en una.

**Los renglones de detrás de `gh run watch` dicen si lo que se va a mirar es lo
nuevo**: el commit publicado tiene que ser el de `rev-parse` (en el juego es
`headSha`; en la 3D, lo que saca el `grep`), y el `Last-Modified` que da `curl`,
posterior al `createdAt` de la ejecución (los dos van en hora UTC). Si es
anterior, Pages aún sirve lo viejo: esperar un minuto y repetir, y no pasar a
`comprobar_publicado.mjs` hasta que cuadre.

## El mapa: dos páginas, dos recetas, un menú

| | El juego (y el menú) | Las pruebas 3D |
|---|---|---|
| Dirección | https://danielux.es/Cascabel/ es EL MENÚ; el juego, https://danielux.es/Cascabel/?juego | https://danielux.es/cascabel-3d/ (ÓRBITA), `?mesa=cripta` (CRIPTA), `?mesa=grande` (CRIPTA MAYOR, la mesa grande) |
| Qué se publica | la rama `master` de `Danielux135/Cascabel` | la rama `prueba-3d` de `Danielux135/Cascabel` |
| Carpeta en el equipo de Daniel | `C:\dev\tilt-os` | `C:\dev\tilt-os-3d` (un worktree) |
| Receta | `.github/workflows/web.yml`, «Publicar en la web», en ese mismo repo | `.github/workflows/publicar.yml`, «Publicar la prueba 3D», en el repo **`Danielux135/cascabel-3d`**, que no guarda nada más |
| Preset de exportación | «Web», con la cáscara `web/pagina.html` | «Web 3D» (lleva `custom_features="prueba3d"`, y por eso arranca en `cripta3d/puerta_web.tscn`) |
| Qué comprueba la receta antes de publicar | importa y pasa la batería; con un fallo o un `SCRIPT ERROR` no publica | lo mismo, y arranca ÓRBITA sin ventana 600 fotogramas. **No arranca ni CRIPTA ni la mesa grande** |
| Tarda (4-dic) | 1 min 28 s bajando Godot; 1 min 3 s con Godot ya en caché | 1 min 47 s bajando Godot (la caché es de cada repo) |

- Las dos son GitHub Pages servido por una receta de Actions. Salen bajo
  `danielux.es` porque el sitio de usuario (`Danielux135.github.io`) tiene ese
  dominio y los sitios de proyecto lo heredan con el nombre del repo detrás: la
  ruta de la página ES el nombre del repo.
- **LAS RUTAS DISTINGUEN MAYÚSCULAS, y desde el 4-dic da igual cómo se escriban.**
  Para Pages la buena es `/Cascabel/`, con mayúscula, porque el repo se llama
  así (`/Cascabel` sin barra redirige sola), y `cascabel-3d` va en minúsculas.
  Pero `danielux.es/cascabel`, `/CASCABEL`, `/CasCabel/?juego` o
  `/Cascabel-3D/?mesa=grande` acaban en la buena, con lo que lleven detrás. Lo
  hace una redirección que NO está en estos repos: vive en la web personal de
  Daniel (`Danielux135.github.io`). Está en «Las mayúsculas de la dirección».
- **Las recetas de estas dos páginas solo se lanzan a mano** (`workflow_dispatch`).
  Un push no publica. (En la web personal es AL REVÉS: un push a `main` publica.)
- **Pages no tiene contraseña**, y **el repo `Cascabel` es público**: lo
  publicado lo ve quien tenga el enlace, y el código, cualquiera.
- En los dos repos el entorno `github-pages` solo deja publicar desde `master`.
  La receta del juego se lanza siempre con `--ref master`; la de la 3D corre en
  el `master` de `cascabel-3d` y recibe aparte qué rama de Cascabel baja.

## El menú de versiones

Daniel lo pidió el 4-dic para no tener que saberse cada enlace: **al entrar en
`https://danielux.es/Cascabel/` sale una lista de lo que hay publicado, y se
elige**. Hoy tiene cuatro entradas: el juego y las tres mesas 3D.

- **Es la página del juego.** No hay una página aparte ni se tocó ninguna
  receta: es la *cáscara HTML* del export, `web/pagina.html` (rama `master`), y
  el preset «Web» la usa por `html/custom_html_shell="res://web/pagina.html"`.
  Publicar el menú es publicar el juego (`web.yml`).
- **Sin nada detrás de la dirección sale el menú; con `?juego`, el juego**, igual
  que arrancaba antes. `https://danielux.es/Cascabel/?juego` es el enlace directo
  al juego (el que se le manda a alguien que solo tiene que jugar).
- El menú no arranca el motor ni baja el juego: pide `index.html`, el arrancador
  (`index.js`, 280 KB), el icono y la imagen del telón, y se pinta en 1,3 s. El
  `.wasm` (39,5 MB) y el `.pck` solo se piden con `?juego`.
- Se maneja con flechas e Intro, con el número de la entrada, con el ratón o con
  el dedo. Para volver al menú desde un juego, el botón Atrás del navegador.
- Aspecto: un gestor de arranque en modo texto, con los colores de
  `render/paleta.gd`. Es una propuesta: lo juzgan Daniel y Fátima.

**Añadir, quitar o renombrar una versión es una línea** en la lista
`<ol id="entradas">` de `web/pagina.html`:

    <li><a data-entrada="clave" href="https://danielux.es/ruta/"><b>NOMBRE</b> <span>qué es, en una frase corta</span></a></li>

`data-entrada` es obligatorio (por él encuentran las entradas las dos
herramientas). Las páginas que viven en otro repo llevan la dirección entera; la
del propio juego es `?juego`. **El juego va siempre el PRIMERO** y las versiones
nuevas, debajo: el 1 es el juego, y `probar_menu.mjs` lo arranca con Intro sobre
la primera entrada (con otra cosa arriba, el ensayo falla). Después: ensayarlo,
commit, push y publicar el juego. La página 3D no cambia.

**Ensayarlo antes de publicar** (aquí no se puede exportar: el primer export de
verdad lo hace la receta, ya publicando):

    node C:/dev/tilt-os/.claude/skills/publicar-danielux/probar_menu.mjs --salida <carpeta fuera del repo>

Hace con la cáscara lo que Godot al exportar (sustituye sus ocho marcadores,
con los valores de la página ya publicada), la sirve en local con el juego
publicado detrás y la conduce en un Chrome sin ventana: teclado, ratón, número,
Intro arranca el juego, Atrás vuelve, móvil de 390 px, colores forzados (alto
contraste), sin JavaScript y lo que leería un lector de pantalla. Son 35
comprobaciones en unos 35 s (26, y 8 s, con `--sin-juego`, que se salta el
arranque del juego). Tiene que acabar en `RESULTADO  todo pasa`, **y las
capturas se abren** (`1_menu`, `3b_alto_contraste`, `3c_sin_javascript`,
`4_juego_apagado`, `5_juego_encendido`, `7_movil`): que se lea, que nada se
corte y que el juego salga como salía lo dicen ellas.

Nada más mirar los marcadores dice `DISTINTA` si la cáscara del disco no es lo
que hay publicado (lo normal cuando se ensaya un cambio) o `IGUAL` si lo es. **El
4-dic, recién publicado el menú, dio `IGUAL`: la página que sirve Pages es
idéntica, byte a byte, a la que se había ensayado** (14.295 bytes). O sea que lo
que pasa este ensayo es lo que se publica. `--cascara` y `--publicado` cambian
de dónde lee.

Trampas de la cáscara:

- **Godot sustituye los marcadores (`$GODOT_…`) como texto, renglón a renglón,
  estén donde estén.** Ninguno se escribe dentro de un comentario, ni se quita
  ninguno de los ocho. Y escribe cada renglón con su salto detrás, también el
  último: lo publicado tiene un salto final más que la cáscara.
- **La receta no mira que el `index.html` lleve el menú.** Si Godot no puede
  leer la cáscara el export falla («Could not read HTML shell», leído en su
  código, no visto) y no se publica nada; pero el `test -s index.html` de la
  receta pasaría igual con la plantilla cruda o con un marcador sin sustituir.
  Por eso después de publicar se pasa `comprobar_publicado.mjs … --menu`, que
  da 3 si queda un `$GODOT_` en la página. Lo que le falta a la receta, en «Lo
  que NO se puede desde este equipo».
- **`web/pagina.html` no entra en el `.pck`** (4-dic: los mismos 6.779.460
  bytes antes y después). Si algún día entra, se añade `web/*` al
  `exclude_filter`.
- **De «EL JUEGO» para abajo es la plantilla oficial sin tocar** (Godot 4.7.2,
  `misc/dist/html/full-size.html`), salvo dos renglones: el motor solo se crea
  y solo arranca con `?juego`. Si sube la versión de Godot, se compara con la
  plantilla nueva
  (`https://raw.githubusercontent.com/godotengine/godot/<etiqueta>/misc/dist/html/full-size.html`).
- La elegida lleva una clase (`elegida`) además del foco: con el foco a secas
  no se veía ninguna cuando la ventana no lo tenía.
- El 2D no lee nada de la dirección. Si algún día lee parámetros, que no se
  llame `juego`.

## Las mayúsculas de la dirección: la web personal

Daniel, el 4-dic: *"quiero que de igual que lo escribas con mayuscula o
minuscula, que si pones danielux.es/cascabel o Cascabel, entres a un menú"*.
Pages distingue mayúsculas y eso no se puede cambiar, así que se arregla desde
fuera, con **dos ficheros en la web personal de Daniel**: el repo
`Danielux135/Danielux135.github.io` (público, rama `main`), que es su web
PROFESIONAL y no es de este proyecto.

| Fichero, en ese repo | Commit | Qué hace |
|---|---|---|
| `public/cascabel/index.html` | `a418738` | `danielux.es/cascabel/`, en minúsculas, contesta 200 y lleva a `/Cascabel/` (sin la barra final, Pages pone delante un 301 a `/cascabel/`). Calcada de la redirección que esa web ya tenía en `public/demos/index.html`: un `meta refresh`, que vale sin JavaScript, y un `location.replace`, que conserva `?…` y `#…` |
| `public/404.html` | `7fa03e7` | la página de «no encontrado» de la web personal, que no tenía ninguna propia. Si lo único que falla es cómo está escrito el PRIMER tramo (`CASCABEL`, `CasCabel`, `Cascabel-3D`…), redirige a la buena con el resto de la ruta, la consulta y el ancla. Si no, enseña «No encuentro esa página» y un enlace a la portada |

- **Los nombres buenos están en la lista `BUENAS` de `public/404.html`**
  (`['Cascabel', 'cascabel-3d']`), escritos como el repo de cada página. Solo
  redirige si el tramo pedido NO es ya el bueno; por eso no hay bucle cuando lo
  de detrás tampoco existe (`/CASCABEL/nada` → `/Cascabel/nada`, y se queda).
- **Ese 404 solo manda FUERA de los sitios de proyecto** (medido el 4-dic con
  direcciones nunca pedidas, sin caché): `danielux.es/lo-que-sea` y
  `danielux.es/foskia/lo-que-sea` enseñan el nuevo (1.672 bytes);
  `danielux.es/Cascabel/lo-que-sea` y `danielux.es/cascabel-3d/lo-que-sea`
  siguen enseñando el genérico de GitHub (9.379 bytes), que hasta ese día era
  el de todo el dominio.
- **Con las demás mayúsculas la primera respuesta es un 404**, y el salto lo da
  el script de esa página. Dos consecuencias: sin JavaScript no redirige (se ve
  el aviso), y la vista previa de un enlace `danielux.es/CASCABEL` pegado en un
  chat dirá «Página no encontrada» (*sin medir con un chat de verdad*). Con
  `danielux.es/cascabel`, todo en minúsculas, no pasa ninguna de las dos: por
  el camino no hay ningún 404 (un 301 de Pages a `/cascabel/`, y esa da 200).
- `public/cascabel/index.html` lleva `noindex` y un `canonical` a `/Cascabel/`,
  igual que la de `/demos/`: es la costumbre de esa web. Y el enlace del 404
  lleva `target="_top"` porque la portada de esa web abre sus demos en marcos:
  si un marco cayera en el 404, el enlace cargaría la web dentro de sí misma.

**Comprobarlo** (las tres últimas órdenes de «Lo corto»; el 4-dic, las tres con
código 0):

- `probar_404.mjs https://danielux.es/404.html` baja el 404 PUBLICADO y pasa su
  script, sin navegador, por 40 direcciones: adónde manda cada una, que
  conserve lo de detrás tal cual (con sus mayúsculas y sus `%xx`) y que ningún
  destino vuelva a redirigir. Acaba en `OK  40 direcciones, sin bucles`. Con
  la ruta de un fichero en vez de la dirección ensaya el de un clon, ANTES de
  subirlo. Como solo ejecuta ese script, exige además que el fichero no pueda
  redirigir por otro lado: un solo `<script>`, ningún `meta refresh` (mandaría
  al menú TODOS los 404 de la web de Daniel), nada dejado para después
  (`setTimeout` y compañía) y el enlace del aviso con `target="_top"`. El
  4-dic cazó 25 ficheros estropeados a propósito: sin la guarda contra
  bucles, con un nombre de más, perdiendo la consulta o el ancla, pasando a
  minúsculas lo de detrás, descodificando la ruta, mandando a otro dominio,
  comparando con `startsWith`, con un segundo script…
- `comprobar_publicado.mjs "https://danielux.es/cascabel" --menu` abre la
  dirección en Chrome y tiene que acabar en el menú con sus cuatro entradas. El
  renglón **`ACABA EN`** dice adónde ha llegado. Con otras mayúsculas sale
  además **`SALTO`** con la dirección que contestó 404: su página redirigió, y
  ese 404 no cuenta como petición fallida.
- El juego y las mesas se miran igual que con su dirección buena, cambiando
  solo la dirección: `"https://danielux.es/cascabel?juego" --clic --tras 15`,
  `"https://danielux.es/CASCABEL-3D/?mesa=grande" --hitos`.

**Tocar la web personal** (así se hizo el 4-dic). Nada más de esa web se toca
sin preguntar a Daniel, y de esto, solo lo que haya pedido:

    git clone --depth 1 --filter=blob:none --sparse https://github.com/Danielux135/Danielux135.github.io.git <carpeta FUERA de los repos>
    cd <esa carpeta> && git sparse-checkout set public/cascabel
    cd <esa carpeta> && git --no-pager log -1 --format='%an | %s' | cat
    cd <esa carpeta> && git config user.name "$(git log -1 --format=%an)" && git config user.email "$(git log -1 --format=%ae)"
    node C:/dev/tilt-os/.claude/skills/publicar-danielux/probar_404.mjs <esa carpeta>/public/404.html
    cd <esa carpeta> && git add public/404.html public/cascabel/index.html && git commit -F <fichero con el mensaje, FUERA del clon>
    cd <esa carpeta> && git pull --rebase origin main && git --no-pager diff --stat origin/main HEAD | cat
    cd <esa carpeta> && git push origin main
    gh run list --repo Danielux135/Danielux135.github.io --limit 3
    gh run watch <número> --repo Danielux135/Danielux135.github.io --exit-status --interval 10

- **El repo pesa 765 MB; ese clon, 416 KB**: es parcial y disperso, y baja solo
  lo que se abre. Con `sparse-checkout set public/cascabel` quedan en disco esa
  carpeta, los ficheros sueltos de `public/` (el `404.html` entre ellos) y los
  de la raíz. Lo demás se lee sin sacarlo al disco: `git show HEAD:<ruta>` baja
  solo ese fichero (hace falta red; y `export MSYS_NO_PATHCONV=1` delante, o
  Git Bash estropea el argumento).
- **ESE CLON SOLO TIENE EL ÚLTIMO COMMIT, y por eso en él NUNCA `git revert`.**
  Es superficial (`--depth 1`): el commit de la punta no tiene padre, y
  revertirlo es BORRAR LA WEB ENTERA (733 ficheros; medido el 4-dic, sin
  llegar a hacer el commit). Los anteriores ni existen (`bad revision`). Para
  quitar algo se borra el fichero: está en «Deshacer una publicación».
- **La identidad.** Los commits de ese repo son de `Danielux135` con su correo
  `noreply` de GitHub (todos, desde finales de agosto de 2026). La identidad
  global de este equipo NO vale allí. La tercera orden enseña de quién es el
  último commit; si es `Danielux135`, la cuarta copia su identidad, solo para
  ese clon. Mensajes en español y en tercera persona («Añade…»,
  «Actualiza…»), sin ninguna firma.
- **Un push a `main` PUBLICA, sin más** (`deploy.yml`, «Deploy Vite site to
  GitHub Pages»: `npm ci`, `npm run build` y sube `dist/`; lo de `public/` va
  tal cual). El 4-dic tardó 3 min 46 s (ejecución 47350898116) y lo nuevo se
  sirvió nada más acabar. Aquí no hace falta `npm` ni construir nada.
- **NO TOCAR `public/foskia/posts/2*.json`.** Un push que cambie uno de esos
  ficheros dispara `send-newsletter.yml`, LA RECETA DEL BOLETÍN, que está para
  mandar correo a los suscriptores. Por eso va el `diff --stat` contra
  `origin/main` antes del push: solo pueden salir los ficheros de la
  redirección. Y nunca `--force`.
- **Antes del `diff --stat` va `git pull --rebase origin main`**, aunque el
  clon sea de hace un minuto: cada madrugada entra sola una «Edición de
  FoskIA». Con un `fetch` a secas y `main` adelantado, el `diff --stat`
  enseña al revés, como si fueran tuyos y con un `-`, los ficheros que han
  entrado (el post del día: justo el que no puede salir). Con el rebase solo
  salen los tuyos; al día dice «up to date» y no hace nada. Si para con
  `CONFLICT`, `git rebase --abort` y no se sigue: alguien ha tocado ese mismo
  fichero, y se le pregunta a Daniel. Si tu commit lleva `public/404.html`,
  `probar_404.mjs` otra vez después del rebase: se sube lo que deja el rebase,
  no lo que se probó. Y si aun así el push se rechaza, lo mismo otra vez.
  *Ensayado el 4-dic con repos de pega (clon superficial y disperso, push
  rechazado, rebase, push; también con un conflicto), no contra GitHub.*

**Otro nombre** (un juego nuevo en `danielux.es/<repo>/`; *ensayado el 4-dic
con copias y un nombre inventado, sin publicarlo*): su nombre exacto a
`BUENAS`, en `public/404.html`; el mismo nombre a `NOMBRES` y sus casos a
`CASOS`, en `probar_404.mjs`; y si el repo lleva alguna mayúscula, además una
carpeta `public/<el nombre en minúsculas>/index.html` como la de `cascabel`,
para que la forma que se teclea conteste 200 en vez de pasar por el 404. La
prueba da MAL mientras las dos listas no digan lo mismo, y también mientras el
nombre nuevo no tenga un caso que redirija a él con algo detrás.

**Lo que se ensayó el 4-dic antes de subirlo**, además de `probar_404.mjs`: las
dos páginas servidas en local por un servidor que imitaba a Pages (distinguía
mayúsculas, añadía la barra con un 301 y devolvía el `404.html` con código 404)
y abiertas en un Chrome sin ventana, 19 direcciones, también sin JavaScript; y
dos lectores en solo lectura, que no encontraron nada grave. Aquellas
herramientas eran de usar y tirar y NO están en el repo. Ya publicado, 18
direcciones más en Chrome: todas las formas de escribirlo acababan en el menú,
y la portada, `/demos/` y `/foskia/` de la web personal seguían como estaban.
Uno de los lectores dijo haberlas abierto además, en local, en un Firefox sin
ventana. No se ha abierto en Safari ni en un móvil de verdad.

## Antes de lanzar nada

1. **Publicar es una decisión de Daniel o de Fátima.** Se hace cuando lo piden.
   Y hay DOS páginas: «el juego», «Cascabel» o «el menú» es la primera; «la
   prueba 3D», «la cripta» o «la mesa grande», la segunda; **«publica», «sube la
   web» o «sube todo» a secas se pregunta** (el 4-dic «sube el juego» resultó
   ser «todo, con la mesa grande»: se preguntó y menos mal).
2. **Se publica lo que hay en GITHUB, no lo que hay en el disco.** Primero
   commit y push (los pide Daniel), y luego se comprueba (las tres primeras
   órdenes de «Lo corto»):
   - `status --short` no puede enseñar ficheros modificados o añadidos: lo que
     se prueba aquí tiene que ser lo que hay en GitHub. Los `??` sueltos de
     `assets/_pruebas/` o `importar_referencia_rgba.py` no cuentan.
   - `rev-parse` tiene que dar dos líneas iguales.
   - Si el hook `rtk` se come la salida de un `git`: `git --no-pager … | cat`.
3. **La batería, en verde aquí antes que allí.** La receta la pasa en Linux con
   Godot 4.7.2 (aquí hay 4.7.1 en Windows) y no publica si falla, pero es un
   minuto y medio perdido. **Antes, importar** (`--import` en `master`,
   `godot3d.py importar` en la 3D): sin eso, una clase o un recurso nuevo no
   existe. Tiene que salir `OK  647/647 pruebas` (o las que haya). En `master`
   son casi setecientos renglones y minuto y medio (88 s el 4-dic: justa para
   el tope de dos minutos de Bash, mejor subirlo). Por eso en «Lo corto» va a
   un fichero FUERA del repo, `"$TMP/bateria_master.log"` —dentro saldría como
   fichero nuevo en `status`—, y se leen sus seis últimos renglones: el `OK` no
   es el último, detrás van cuatro de la salida de Godot. Dos cosas que asustan
   y no son fallos: `ERROR: Parse JSON failed` (una prueba lee un JSON roto a
   propósito) y, al cerrar, `ObjectDB instances were leaked` / `resources still
   in use at exit`.
4. **Solo la 3D: lo que la receta no arranca se arranca aquí**, por la puerta,
   que es por donde entra la web (las tres órdenes de `puerta_web.tscn` de «Lo
   corto»; cada una acaba en `0 con ERROR`). Si el cambio toca lo que se dibuja
   (un material, una luz, una pieza nueva), además el ensayo en frío por ANGLE,
   que es lo único que dice sin exportar cuánto durará el telón y si algo se
   compila a la vista (tarda diez minutos; la carpeta vacía hace de caché de
   sombreadores sin estrenar):

       cd /c/dev/tilt-os-3d && APPDATA="$(cygpath -w <carpeta vacía fuera del repo>)" python -I -B cripta3d/herramientas/godot3d.py escena res://cripta3d/grande/cripta_grande.tscn --rendering-driver opengl3_angle --fotogramas 11000 --tiempo 590 --lineas 600 -- --como-web --calidad=media --medir --tirones --piloto

   Lo que dio el 4-dic y cómo se lee, en la skill `prueba-3d` y en `WEB.md`.
5. **Solo si cambió `web/pagina.html`:** `probar_menu.mjs` (apartado de arriba).
6. **Lo que se publica es lo que el preset exporta.** Los `exclude_filter` dejan
   fuera `assets/_pruebas/*`, `tests/*`, las hojas «ChatGPT» y, en la 3D, la
   música y las sondas *de las carpetas que nombra*: las de subcarpetas
   (`cripta3d/grande/sonda_grande.gd`, `cripta3d/prueba/`, los bancos de
   `cripta3d/criaturas/`) sí viajan. No es un problema de privacidad —el repo es
   público—, es peso. Un fichero que no deba ir se añade al `exclude_filter`.

## Publicar

    gh workflow run web.yml --repo Danielux135/Cascabel --ref master
    gh workflow run publicar.yml --repo Danielux135/cascabel-3d -f rama=prueba-3d

Cada una escribe la dirección de su ejecución, `…/actions/runs/<número>`. Si no
se tiene el número:

    gh run list --repo Danielux135/Cascabel --workflow web.yml --limit 3
    gh run list --repo Danielux135/cascabel-3d --workflow publicar.yml --limit 3

Seguirla (se queda esperando, acaba con la lista de pasos y sale con 0 si publicó):

    gh run watch <número> --repo <repo> --exit-status --interval 10

**Qué commit de Cascabel se ha llevado.** `gh run list` no lo dice en la 3D (su
`master / fe74307` es el commit de la receta, siempre el mismo). Esto vale para
los dos repos y para ejecuciones viejas:

    gh run view <número> --repo <repo> --log | grep -F -A1 "git log -1 --format=%H" | grep -oE "[0-9a-f]{40}" | tail -1

Tiene que ser el de `git -C <carpeta> rev-parse origin/<rama>`. (Para el juego
también vale `gh run view <número> --repo Danielux135/Cascabel --json headSha`.)

Las tres mesas van en el mismo build: no hay forma de publicar una sola.
**Una publicación a la vez por repo:** la segunda espera a la primera, y según
GitHub una tercera lanzada mientras tanto CANCELA a la que esperaba (no se ha
visto aquí). No se lanza dos veces por impaciencia.

## Si la receta acaba en rojo

    gh run view <número> --repo <repo> --log-failed
    gh run view <número> --repo <repo> --json jobs --jq '.jobs[].steps[] | select(.conclusion=="failure") | .name'

La primera enseña la salida del paso que falló; la segunda, cómo se llama (la
primera a veces lo deja en `UNKNOWN STEP`). El único rojo que ha habido (19-oct)
fue de la propia receta: buscaba `OK 647` y la batería escribe `OK  647`, con
dos espacios. Lo que sigue se sabe por cómo están escritas las recetas, no por
haberlo visto fallar:

- **«Batería»** (en la receta de la 3D, «Batería del juego») en rojo: una
  prueba falla en Linux con 4.7.2, o hubo un `SCRIPT ERROR` (que no sube el
  contador y por eso se busca aparte).
- **«Exportar el build web»** en rojo: si dice que no encuentra la plantilla o
  la cáscara, mirar que `web/pagina.html` está en el commit y que
  `html/custom_html_shell` apunta a él. Con la receta en rojo NO se publica
  nada: sigue servida la página anterior.
- **«La escena 3D arranca»** en rojo: un error de script en ÓRBITA o en lo que
  ella carga. CRIPTA y la mesa grande no pasan por ahí.
- **`deploy` en rojo con `build` en verde**: lo primero que se mira es si se
  lanzó desde una rama que no es `master`.
- El aviso «Node.js 20 is deprecated» del final es un aviso (4-dic): las
  acciones de la receta son viejas y GitHub las corre con Node 24.

## Comprobar lo publicado

**Pages sirve lo anterior hasta diez minutos** (`Cache-Control: max-age=600`), y
un navegador que ya había entrado enseña la versión vieja: parece que no se ha
publicado. Por eso no se comprueba con el navegador de siempre.

1. **Qué se está sirviendo**, sin navegador:

       curl -sI https://danielux.es/Cascabel/index.pck
       curl -sI https://danielux.es/cascabel-3d/index.pck
       gh run view <número> --repo <repo> --json createdAt,updatedAt

   El `Last-Modified` tiene que ser posterior al ARRANQUE de la ejecución
   (`createdAt`). **No a su final**: Pages lo sella dentro del paso `deploy`,
   antes de que la receta acabe, y varía unos segundos de un fichero a otro y de
   un servidor a otro (el mismo `index.pck` dio 11:42:39 y 11:43:01). Si es de
   una publicación anterior, se está sirviendo lo viejo: esperar y repetir.
2. **Abrirla de verdad**, con `comprobar_publicado.mjs`: un Chrome sin ventana y
   con perfil nuevo, que ve lo que vería quien entra por primera vez. Las
   órdenes, al final de cada lista de «Lo corto». De una en una, y con el equipo
   libre si se quieren tiempos.

   | Opción | Para qué |
   |---|---|
   | `--menu` | la dirección es el menú: lista las entradas, pide el destino de cada una y saca `1_menu`. El motor NO tiene que arrancar. Va sola: con `--hitos` o `--clic` da 2 |
   | `--hitos` | CRIPTA y la mesa grande: espera a que se abra el telón (`window.__hitos.juego`) |
   | nada | el juego (`?juego`) y ÓRBITA, que no apuntan ese hito: da por arrancada la página cuando el motor escribe su versión |
   | `--clic` y `--tras <s>` | un clic en el centro y otra captura a los `<s>` segundos (8). En el juego enciende la máquina; en la 3D da teclado |
   | `--mira <s>` | sigue mirando `<s>` segundos antes de la lectura final. Con `&medir=1&tirones=1` en la dirección, es el rato en que se apuntan tirones |
   | `--espera <s>` | tope para que arranque (240) |
   | `--salida <carpeta>` | dónde van las capturas. Opcional: si no, una carpeta nueva en temporales, que dice al acabar. Nunca dentro del repo |
   | `--ventana <AxB>` | tamaño de la ventana (1366x768) |

   **Acaba con 0** si arrancó sin errores; **3** si arrancó pero hubo errores de
   consola, peticiones fallidas, un enlace roto en el menú o un marcador
   `$GODOT_` sin sustituir (están escritos encima: se leen); **1** si no arrancó
   en lo que dice `--espera` (deja la captura `0_no_arranca`) o si la propia
   herramienta no pudo abrir Chrome o la página (escribe `FALLO` y no hay
   captura); y **2** si se la llamó mal. La dirección va entre comillas.
   **Cuando algo no arranca, espera el tope ENTERO** —cuatro minutos, si no se
   le pasa `--espera`— antes de decirlo: no está colgada.

   **Si la dirección redirige, lo dice**: debajo de `PÁGINA` sale `ACABA EN` con
   la dirección a la que ha llegado, y todo lo demás se mira allí. Si por el
   camino la pestaña recibió un 404 y fue la página de ese 404 la que
   redirigió, sale además `SALTO` con esa dirección, y ese 404 no cuenta como
   petición fallida (es como se corrigen las mayúsculas: «Las mayúsculas de la
   dirección»; vale también con `http://` delante). El 404 de la dirección en
   la que se QUEDA sí cuenta: `/CASCABEL/nada` salta a `/Cascabel/nada`, que no
   existe, y acaba en 1 con ese 404 en `PETICIONES`.
3. **ABRIR las capturas**, que para eso están. Lo que tiene que verse:
   - *El menú* (`1_menu`): el título, las entradas con la primera en negativo y
     las tres líneas de ayuda. Ninguna barra de carga ni logo de Godot.
   - *El juego:* arranca APAGADO, «Pulsa una tecla para encender»
     (`2_arrancado`); el clic lo enciende y sale el arranque o el mapa con sus
     enemigos (`3_tras_el_clic`).
   - *CRIPTA y la mesa grande:* el telón con el nombre de la mesa y «PREPARANDO
     LA … · n / 41» (`1_telon`); luego la mesa jugando sola con «HAZ CLIC O
     PULSA UNA TECLA PARA JUGAR»; tras el clic desaparece «PILOTO».
   - *ÓRBITA:* la mesa de cristal, tras un parón largo que es suyo y se sabe.
     Su `2_arrancado` puede faltar (se queda compilando más de lo que la
     herramienta espera una foto, 30 s): la que vale es la del clic.
4. **Jugarla y OÍRLA es cosa de Daniel y Fátima.** Esta herramienta no oye, y
   Chrome sin ventana no es el navegador de nadie: dice que arranca, no que guste.

Lo que dio el 4-dic, con el equipo de Daniel casi libre (GTX 1060), en frío.
Donde hay dos números son dos pasadas del mismo día, con dos horas entre ellas:

| Página | Motor | Telón | Se juega a los | Errores de consola |
|---|---|---|---|---|
| el menú | no arranca, como toca | no tiene | se pinta a los 1,3 s; sus cuatro destinos contestan | ninguno |
| el juego (`?juego`) | 3,4 s y 2,8 s | no tiene | arranca apagado; el clic lo enciende y sale el mapa | ninguno |
| `?mesa=grande` | 3,3 y 3,4 s | 35,1 y 33,8 s | 46,5 y 44,4 s | ninguno |
| `?mesa=cripta` | 3,2 y 4,2 s | 34,7 y 33,8 s | 45,7 y 45,2 s | ninguno |
| ÓRBITA | 6,4 y 4,0 s | no tiene | no lo apunta; a los 70 s del clic ya se jugaba | ninguno |

Y los caminos de error, probados contra lo publicado (con `--espera 15`, para
no esperar los cuatro minutos): una opción que no existe da 2 al momento; una
dirección donde el motor no arranca (el menú, sin `--menu`) da 1 con su
`0_no_arranca`; y `--menu` sobre `?juego` da 1, «EL MENÚ NO APARECE».

Si un telón pasa mucho de eso, antes de alarmarse se mira si el equipo está
libre: con un juego abierto o un Godot corriendo, los tiempos suben un 20–50 %.

## Después de publicar

1. **Apuntarla** en la tabla «Publicaciones» del final (fecha, página, commit,
   número de ejecución) y, si cambia algo de lo que se dice, en `WEB.md`.
2. **Llevar esta carpeta a la otra rama** y comprobar que son iguales:

       cp /c/dev/tilt-os-3d/.claude/skills/publicar-danielux/* /c/dev/tilt-os/.claude/skills/publicar-danielux/
       diff -r /c/dev/tilt-os-3d/.claude/skills/publicar-danielux /c/dev/tilt-os/.claude/skills/publicar-danielux && echo iguales

   (o al revés). Cada rama necesita su commit, que pide Daniel, en español y
   sin ninguna firma.
3. **Decirle a Daniel:** las direcciones, el commit y el número de ejecución;
   que Pages puede enseñar lo viejo hasta diez minutos (Ctrl+F5); lo que se ha
   comprobado y lo que NO (el tacto, el sonido, otros navegadores, un móvil de
   verdad); y pedirles a los dos que lo jueguen.

## Los mandos de la dirección (página 3D)

Se juntan con `&`: `?mesa=grande&calidad=alta`.

- `mesa=cripta` · `mesa=grande` · nada o cualquier otra cosa: ÓRBITA.
- `calidad=alta|media|baja`: la fuerza (si no, arranca en MEDIA y un vigilante
  la sube o la baja). `auto=1`: juega sola. Valen en las tres mesas.
- `medir=1`: en las tres deja un renglón por segundo en `window.__medida`. En
  CRIPTA y la mesa grande, además, llena `window.__carga_pasos` (lo que tardó
  cada material; `window.__carga`, el resumen, se escribe siempre) y apunta en
  `window.__tirones` cada fotograma de más de 60 ms. `tirones=1` solo añade a
  cada tirón qué estaba «recién a la vista»: **sin `medir=1` no apunta nada.**
- Solo CRIPTA y la mesa grande: `carga=0` (sin telón), `relleno=0` (sin las dos
  luces de relleno), `ssao=`. Son para medir.
- `window.__hitos` (milisegundos desde que se pidió la página): «puerta» lo
  apuntan las tres; «escena», «montada», «carga» y «juego», solo las mesas que
  heredan de `cripta_3d.gd`.

## Añadir otra mesa a la página 3D

Es lo que se hizo el 4-dic con `?mesa=grande`, y no hubo que tocar ni la receta
ni los presets:

1. `cripta3d/puerta_web.gd`: una línea en `MESAS` (clave → escena) **y otra en
   `ROTULOS`** con la misma clave y las letras separadas (`"T O R R E"`): la
   puerta dibuja `ROTULOS[clave]`, y sin ella revienta. Y la dirección nueva en
   la cabecera.
2. Si la escena hereda de `cripta_3d.gd`: `_titulo_mesa()` devuelve el nombre
   que sale en el telón, y `marcador.sello_pie`, **puesto después de
   `super._ready()`**, es la línea pequeña del sello (así lo hace
   `cripta3d/grande/cripta_grande.gd`). Sin eso la mesa nueva diría «CRIPTA» y
   nadie sabría cuál le ha llegado. El telón recoge solo los materiales del
   mundo: no hay que apuntarla en ningún otro sitio.
3. **Una mesa que NO herede de `cripta_3d.gd` no tiene telón ni hito «juego»**:
   publicada se comprueba sin `--hitos`, como ÓRBITA.
4. Mirar que su carpeta no cae en un `exclude_filter` de «Web 3D», y que lo que
   guarde en disco no se ofrece en web (la prueba de manos no va por eso).
5. `godot3d.py importar`, la batería, y la puerta con la mesa nueva:

       cd /c/dev/tilt-os-3d && python -I -B cripta3d/herramientas/godot3d.py escena res://cripta3d/puerta_web.tscn --fotogramas 500 --lineas 6 -- --mesa=<clave> --como-web --piloto

   Y el ensayo en frío por ANGLE con su escena.
6. Publicar la 3D y comprobarla publicada (`"…/cascabel-3d/?mesa=<clave>" --hitos --clic`).
7. **Ponerla en el menú** (una línea en `web/pagina.html`, rama `master`) y
   publicar el juego.
8. Apuntarla: `WEB.md`, el `LEEME.md` de su carpeta, `cripta3d/LEEME.md`, y en
   esta skill la fila «Dirección» del mapa, «Lo corto», «Los mandos» y la tabla
   de publicaciones.

## Deshacer una publicación

- **El juego o el menú** (*sin probar*: nunca ha hecho falta): no hay botón. Se
  vuelve a dejar `master` como estaba (un `git revert` en el repo Cascabel,
  que es un clon completo, con su push; NUNCA en el clon de la web personal) y
  se publica otra vez. La receta no puede publicar otra rama ni una etiqueta: el
  entorno solo admite `master`. Para quitar solo el menú y dejar el juego en la
  dirección de siempre, bastaría volver a `html/custom_html_shell=""` en
  `export_presets.cfg` (así estuvo publicado hasta el 4-dic).
- **La página 3D:** se publica otra vez el commit bueno, sin tocar la rama
  (*sin probar*: `rama` acaba en un `actions/checkout@v4`, que admite rama,
  etiqueta o SHA de 40 caracteres):

      gh workflow run publicar.yml --repo Danielux135/cascabel-3d -f rama=<SHA entero>

- **Quitar la página 3D del todo:** borrar el repo `cascabel-3d`. Lo decide Daniel.
- **La redirección de las mayúsculas:** se BORRAN sus ficheros en un clon de la
  web personal y se sube. Primero las cuatro primeras órdenes de la lista
  «Tocar la web personal», en «Las mayúsculas de la dirección» (clon e
  identidad), y después:

      cd <esa carpeta> && git rm public/404.html
      cd <esa carpeta> && git rm -r public/cascabel
      cd <esa carpeta> && git commit -F <fichero con el mensaje, FUERA del clon>
      cd <esa carpeta> && git pull --rebase origin main && git --no-pager diff --stat origin/main HEAD | cat
      cd <esa carpeta> && git push origin main

  La primera quita el 404 propio —vuelve el genérico de GitHub y dejan de
  valer `CASCABEL`, `CasCabel` y compañía—; la segunda, `/cascabel/`. Vale
  hacer solo una. En el `diff --stat` solo pueden salir esos ficheros, y como
  borrados; el push publica solo. *Ensayado el 4-dic en un clon de usar y
  tirar, todo menos el push:* el commit quitaba esos dos ficheros y ninguno
  más (de 733 a 731). **NUNCA con `git revert`:** ese clon es superficial y
  revertir su único commit es borrar la web entera (está en «Tocar la web
  personal»).

## Lo que NO se puede desde este equipo, y otras trampas

- **No se puede exportar en local**: no están las plantillas web
  (`%APPDATA%\Godot\export_templates` estaba vacío el 4-dic). Bajarlas son
  1,2 GB y se pregunta antes. No hacen falta para publicar: exporta la receta.
- **`gh` y `git` pueden lanzar recetas pero no cambiarlas**: la sesión tiene
  `repo`, `gist` y `read:org`, sin `workflow` (`gh auth status`), y GitHub
  rechaza el push de cualquier fichero de `.github/workflows/`. Cambiar una
  receta —por ejemplo, que la de la 3D arranque también CRIPTA— lo hace Daniel
  en la web de GitHub, o dando ese permiso (`gh auth refresh -h github.com -s
  workflow`, que le abre el navegador para aprobarlo). Por eso el menú se hizo
  con la cáscara del export y no con un paso nuevo en la receta.
- **Dos renglones que le faltan a `web.yml`, pendientes de que Daniel los suba**
  (4-dic). En el paso «Exportar el build web», detrás de los tres `test -s`:

      if grep -q '\$GODOT_' "$salida/index.html"; then echo "Quedan marcadores sin sustituir"; exit 1; fi
      grep -q 'id="entradas"' "$salida/index.html"

  Con ellos la receta se pone en rojo, sin publicar, si a la página le queda un
  marcador sin sustituir o si no lleva el menú. El primero va con `if` a
  propósito: ese paso lleva `set -e`, y un `! grep -q …` a secas NO lo corta
  (comprobado en Bash: sigue como si nada).
- **La receta usa Godot 4.7.2 y aquí hay 4.7.1.** Hasta hoy no ha dado ninguna
  diferencia. Si sube la versión del proyecto, `GODOT_RELEASE` y
  `GODOT_TEMPLATES` se cambian en LAS DOS recetas, y se repasa la cáscara.
- **El `.wasm` son 39,5 MB** (10 MB comprimido) y es el mismo motor en las dos
  páginas. Lo que cambia de una publicación a otra es el `.pck`.
- **Las herramientas de medir que cita `WEB.md` de noviembre (`cdp.mjs`,
  `medir_publicado.sh`) no están en el repo**: vivían en una carpeta temporal.
  La que hay es `comprobar_publicado.mjs`.
- **Si corre a la vez que un Godot, o con un juego abierto, los tiempos salen
  inflados un 20–50 %.** Sirve igual para saber SI arranca, no CUÁNTO tarda.
- **Con el panel del navegador de Claude oculto la pestaña va a 1 fotograma por
  segundo** y las capturas no salen: sirve para leer, no para medir.

## Colgar OTRO juego en danielux.es

*Sin probar desde cero:* es lo que se hizo el 19-oct para `Cascabel` y el 13-nov
para `cascabel-3d`, contado por `WEB.md`. Crear un repo y encender Pages son
cambios en la cuenta de Daniel: **se le pregunta antes.**

1. **La dirección es el nombre del repo**, con sus mayúsculas:
   `danielux.es/<nombre>/`. Mejor en minúsculas, que es como se teclea. Para
   que valga con cualquier mayúscula, su nombre va a la lista del `404.html` de
   la web personal («Las mayúsculas de la dirección», «Otro nombre»).
2. **Dos formas**, las dos en uso:
   - *El repo del juego lleva su receta* (`Cascabel` + `web.yml`): la más
     simple. El repo tiene que ser público, o la cuenta de pago.
   - *Un repo aparte que solo guarda la receta* y baja el código de otro repo o
     de otra rama (`cascabel-3d` + `publicar.yml`). Hace falta cuando el repo
     del juego ya tiene su página —hay una por repo— o cuando se quiere
     publicar una rama que no es la principal.
3. **Pages en modo «GitHub Actions»** (Settings → Pages → Source), y el entorno
   `github-pages` solo publica desde la rama por defecto.
4. **La receta:** copiar `web.yml` (o `publicar.yml`) y cambiar el repo y la
   rama que baja, el nombre del preset, la escena que arranca de prueba y, si
   toca, la versión de Godot. Subirla tropieza con la trampa de arriba: este
   `git` no puede subir ficheros de receta sin el permiso `workflow`.
5. **El export, sin hilos** (`variant/thread_support=false`): Pages no puede
   mandar las cabeceras que piden los hilos.
6. **Ponerlo en el menú**: una línea en `web/pagina.html` y publicar el juego.
7. Comprobarlo con `comprobar_publicado.mjs` y apuntarlo aquí.

## Publicaciones

| Fecha | Página | Commit | Ejecución | Qué |
|---|---|---|---|---|
| 19-oct-2026 | juego | `8cf13cb` | 39244090721 | primera publicación (la anterior, 39243810592, acabó en rojo) |
| 13-nov-2026 | 3D | `e3c74b4` | 43448521987 | ÓRBITA; la segunda de dos esa tarde |
| 22-nov-2026 | 3D | `fc1c910` | 44969069657 | CRIPTA (`?mesa=cripta`); la última de tres la noche del 21 |
| 4-dic-2026 | juego | `cf608fc` | 47323283131 | sin cambios de juego desde octubre: solo documentos |
| 4-dic-2026 | 3D | `e71ce47` | 47327389725 | la mesa grande (`?mesa=grande`) |
| 4-dic-2026 | juego | `1412141` | 47338254719 | el menú de versiones; el juego pasa a `?juego` |
| 4-dic-2026 | web personal (otro repo: `Danielux135.github.io`) | `7fa03e7` | 47350898116 | `/cascabel/` y el 404 que corrige las mayúsculas: la dirección vale escrita de cualquier manera |
