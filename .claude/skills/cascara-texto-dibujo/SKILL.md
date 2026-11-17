---
name: cascara-texto-dibujo
description: "Invariantes y trampas de Cascabel sobre la cáscara (el falso Windows XP), el HUD y lo que se DIBUJA: capas y qué tapa a qué, marcos de nueve trozos, fuente.py y FuenteUI, draw_string (el width recorta), rótulos contra identificadores, tildes y eñes, iconos, regiones de clic, rejilla de píxeles. Cárgala antes de tocar render/nodo_cascara*.gd, nodo_hud.gd, nodo_sistema.gd, nodo_pantalla_mapa.gd, nodo_tele.gd, nueve_trozos.gd, fuente_ui.gd, regiones_clic.gd, assets/ui/ o fuente.py, y antes de escribir cualquier draw_string."
---

# Cáscara, fuente, texto y dibujo

Texto movido LITERAL desde `CLAUDE.md` el 17-nov-2026: cada entrada conserva sus
medidas y las citas de Daniel y Fátima, que es lo que vale. Aquí no se resume.

- **Los invariantes son decisiones cerradas.** No se reabren sin que Daniel o
  Fátima lo pidan.
- **Una trampa nueva de este tema se escribe AQUÍ**, con su medida y su cita, y
  no en `CLAUDE.md`. Si es un invariante nuevo, además lleva su línea allí.
- Donde un texto diga "está en `CLAUDE.md`" o "ver Trampas", ahora es una de
  estas skills: el índice está en `CLAUDE.md`.

La tabla de capas de dibujo está en `CLAUDE.md`. Vecinas: `arte-sprites-ia` (recorte y halo de los assets de `ui/`) y `camara`.

## Invariantes

- **La cáscara va en PIXELART, con marcos de nueve trozos.** Misma rejilla y
  misma paleta que el resto. Se acabó dibujarla por código con degradados y
  biselados en resolución nativa: era más cara y peleaba con el arte.

- **No hay gestor de ventanas.** La cáscara son paneles enmarcados en
  posiciones fijas que PARECEN ventanas. Nada de arrastrar, redimensionar,
  foco, orden de apilado ni minimizar.

- **El HUD no va encima de la mesa.** Vida, enemigo, crítico y daño de bola
  viven en los paneles de la banda derecha, que dibuja la cáscara. La única
  excepción es **el reloj del enemigo, que va dentro de la barra de título de la
  ventana de la mesa**: tiene que verse de reojo sin dejar de mirar la bola, y
  ahí está pegado al campo sin quitarle ni un píxel. Cualquier dato nuevo que
  pida sitio va a un panel, no a una franja sobre el tablero.

- **Los marcos se REPITEN, no se estiran.** Estirar un pixelart lo destruye.
  `render/nueve_trozos.gd` los repite, y por eso los bordes del atlas van sin
  remates ni tornillos en las puntas: un detalle cerca del final de una tira se
  convierte en un patrón que se repite y canta.

- **Escalado por enteros siempre.**

## Capas y dibujo

- **Una capa DETRÁS de la mesa no existe allí donde la mesa dibuja.** La cáscara
  va en la capa −10 y `NodoSuelo` pinta un rectángulo de cabina OPACO sobre los
  400 px de ancho de la mesa, de arriba abajo de la pantalla. O sea que la barra
  de título de la ventana de la mesa —con su "cascabel.exe" y sus tres botones—
  se dibujaba entera y no se veía jamás: de la ventana solo sobrevivían las
  cuatro tiras de 8 px que sobresalen por los lados. La barra de tareas quedaba
  partida por el medio y se salvó de milagro, porque el botón Inicio, la pestaña
  y el reloj caen los tres FUERA de esa columna. **Todo lo que cruce la columna
  de la mesa va en `NodoCascaraFrente` (capa 5), no en `NodoCascara` (−10)**, y
  lo que se queda detrás es solo lo que nunca la pisa: fondo, iconos de las dos
  bandas y paneles de la derecha.

- **Lo que se dibuje pegado al canto de la pantalla queda DETRÁS de la cáscara.**
  La mesa va en la capa 0 y el marco de su ventana en la 5, así que un aviso a
  10 px del borde superior no se ve: lo tapa la barra de título. Es la misma
  trampa que escondía la bola en lo alto de la órbita, y ya ha vuelto una vez
  (las flechas de bola fuera de plano). El margen bueno sale de
  `cam.alto_franja_hud`, que es lo que mide la cáscara de verdad.

- **El orden de dibujo es la ALTURA, y con capas son tres, no dos.** Túneles
  (bajo el tablero), plataformas (terreno elevado) y rampas (vuelan). Con las
  plataformas antes que los túneles, el túnel que pasa por debajo de la isla se
  dibujaba encima de la losa y se leía como un puente: exactamente lo contrario
  de lo que es.

- **Un comentario que justifica un dibujo caduca cuando cambia lo dibujado.**
  `NodoSuelo` pintaba los 660 px de arriba en hueco oscuro con su razón escrita al
  lado: *"la zona alta es hueco de raíl, no mesa"*. Era verdad cuando arriba solo
  pasaba la órbita, y siguió pintándose igual cuando arriba hubo palas, isla y
  túneles: una mesa flotando en un pozo. **Cuando construyas donde antes no había
  nada, busca quién dibujaba ese "nada"** — el comentario correcto de ayer es la
  avería de hoy, y solo se ve mirando.

- **Rejilla de píxeles.** Nada se mueve, escala ni rota en fracciones de
  píxel: la cámara, la respiración y las rotaciones van en pasos enteros o
  la imagen hierve.

- **Todo efecto tiene que caducar solo.** Un sistema de partículas sin
  caducidad arrastra miles en una partida larga.

## Marcos de nueve trozos

- **`fuente.py` YA NO reproduce los marcos que hay en el repo, así que lanzarlo
  destruye la cáscara.** Medido: al regenerarlo, las nueve piezas de `ventana`,
  `titulo` y `barra` salen con TODOS los píxeles distintos, y `tooltip` sale de
  4×4 en vez de 8×8. Es decir, los marcos del repo los hizo una versión
  anterior del script o se tocaron después. **La fuente sí se puede regenerar**
  —el atlas sale idéntico salvo los glifos que cambies— pero hay que restaurar
  las cinco carpetas de marcos justo después:

      python3 fuente.py
      git checkout -- assets/ui/ventana assets/ui/titulo assets/ui/barra \
          assets/ui/boton assets/ui/tooltip

  Hasta que alguien decida cuál de los dos marcos es el bueno, esto es una
  trampa cargada: la tabla de "Herramientas del repo" invita a lanzarlo.

- **Un atlas de nueve trozos se corta en REJILLA FIJA, no por silueta.**
  `procesar.py` recorta por silueta por defecto, que es lo correcto para un icono
  y lo peor posible para un marco: cada pieza sale con el tamaño de su dibujo, y
  entonces las esquinas no cuadran con los bordes por un par de píxeles. No da
  error, deja el marco descuadrado. Para marcos: `--tira 3 --filas 3`. Hay una
  prueba que comprueba que las cuatro esquinas midan igual.

- **Un marco con agujero es UN marco sin centro, no cuatro marcos pegados.** El
  de la ventana de la mesa se montaba con cuatro nueve-trozos completos
  alrededor del hueco. Un nueve-trozos metido en una caja más estrecha que sus
  dos esquinas NO se encoge: `dibujar` recorta el grosor a la mitad de la caja,
  pero las esquinas se PEGAN a tamaño completo. En una tira de 8 px con
  esquinas de 8, las dos esquinas caen a 4 px una de otra, se solapan, y cada
  una **sobresale 4 px hacia dentro del campo**. Eso era el amasijo de
  tornillos de las cuatro puntas de la mesa, y de paso le comía píxeles al
  tablero por los cuatro lados. Ahora hay `NueveTrozos.dibujar_hueco`. **Regla
  general: un nueve-trozos en una caja menor que 2× su esquina va a salir mal,
  y no da ningún aviso.**

- **Un `relleno` de nueve trozos tiene que ser un tono PLANO.** El del cuadro de
  diálogo era una baldosa con borde propio, así que al repetirse dibujaba una
  rejilla de ladrillos por todo el cuadro. Solo salía cuando el enemigo ataca,
  que es el único momento en que ese marco aparece — y el peor para llenar la
  pantalla de ruido. Era el único marco de la cáscara recortado a mano de una
  hoja de IA; ahora lo genera `fuente.py` como los otros cinco. **El mosaico de
  prueba que ya está en estas trampas lo canta en dos segundos: montarlo para
  los nueve marcos ANTES de mirarlo dentro del juego.**

## La fuente

Se generan, no se dibujan ni se editan a mano:

| Script | Qué hace |
|---|---|
| `python3 fuente.py` | la fuente pixelart y los cinco marcos de nueve trozos — **OJO: los marcos que saca hoy NO son los del repo**, ver Trampas |

- **La fuente del juego es NUESTRA y se genera con `python3 fuente.py`**, igual
  que los sonidos. Rejilla de 5×7 en celda de 6×8, así que **solo se ve nítida a
  8, 16, 24, 32 y 48**: todo el texto pasa por `FuenteUI.tam()` y hay una prueba
  que impide que se cuele un tamaño suelto. Y los marcos de la cáscara salen del
  mismo script, **cuadrados por construcción**: las nueve piezas miden la unidad
  y los cuatro lados son el mismo perfil reflejado.

- **Una tipografía suave alrededor de píxeles duros parte la pantalla en dos.**
  El apaño de usar una fuente del sistema arreglaba los acentos y rompía otra
  cosa: la cáscara y la mesa dejaban de parecer el mismo programa. Si algo se ve
  "mal" y no sabes por qué, mira si hay material mezclado antes que geometría.

- **Una fuente sin glifos no da error, deja un hueco.** Todo cogía la fuente de
  reserva de Godot, que solo trae ASCII, y el juego llevaba meses sin acentos ni
  eñes sin que saltara nada: "MANTÉN" salía "MANTN". La fuente vive en
  `render/fuente_ui.gd` y hay una prueba que comprueba que sabe escribir en
  castellano. **Nadie coge `ThemeDB.fallback_font` por su cuenta.**

- **Una tilde pegada a la letra no es una tilde: es un techo más grueso.** La
  `ñ` tenía la tilde en la fila 1 y la `n` desde la 2, sin hueco, así que las
  dos manchas se fundían y **la ñ se leía como una n**: "goblin_carroñero"
  salía "goblin_carronero". A 8 px eso solo se ve dentro del juego; en el atlas
  ampliado parece que está. La `Ñ` igual, y encima sin fila libre: hay que
  comprimir la N a cinco filas —conservando la diagonal, que es lo que la hace
  N— para ganar el hueco. Las minúsculas tienen dos filas arriba: **tilde en la
  0 y la 1 EN BLANCO**.

- **Una prueba que comprueba que algo EXISTE no comprueba que esté bien
  dibujado.** "la fuente sabe escribir acentos y eñes" estaba en verde todo el
  tiempo que la ñ fue ilegible, porque solo miraba que el glifo estuviera en el
  atlas. Para arte no hay prueba que valga: se mira.

- **Un `O` mayúsculo comprimido es una `o` minúscula.** Las mayúsculas con tilde
  llevan el cuerpo a cinco filas para que quepa el acento, y con la `Á` cuela
  porque conserva el travesaño. La `O` no tiene ningún rasgo que sobreviva a la
  compresión, así que `Ó` y `ó` se leen igual. **Al comprimir un glifo hay que
  preguntarse qué rasgo lo hace reconocible**, no cuántas filas quedan.

## Texto y rótulos

- **El `width` de `draw_string` RECORTA, y un ancho a ojo es una mentira que
  no da error.** La bandeja del reloj de la barra de tareas se dimensionaba con
  `tam(8) * letras * 0,6`, pero el avance real de la fuente son 6 px sobre una
  celda de 8, o sea 0,75. La caja salía 6 px corta, el `width` cortaba a lo
  ancho y **el reloj llevaba toda la Fase 5 marcando "14:5" sin el último
  dígito**. Nadie lo vio porque la hora cambia y el hueco parece diseño. Los
  anchos se miden con `get_string_size`, no se estiman. **Y no era uno:**
  la etiqueta "Dirección" del mapa tenía 32 px para 54 y llevaba toda la
  fase poniendo "Direc"; la pestaña de la barra de tareas cortaba el título
  de "(no responde)"; y el nombre bajo un icono de reliquia tenía 56 px, o
  sea nueve caracteres, así que **41 de las 45 reliquias salían cortadas**.
  Un `width` fijo con texto que viene de un JSON es siempre una bomba.

- **El `width` de `draw_string` recorta, y el tamaño de letra también es un
  ancho.** Los carteles del centro de la mesa se escribían a 16 px contra los
  400 de ancho: a 16 el avance son 12, o sea 33 caracteres, y "ESPACIO:
  mantener y soltar para lanzar" tiene 38. Salía "…para l". La salida no es
  acortar el texto —una pista que enseña menos vale menos— sino **bajar al
  tamaño que quepa**: `_tam_que_cabe` en `nodo_hud.gd`, que prueba por
  múltiplos de la celda. Todo texto de ancho variable que venga de un JSON
  (nombres de enemigo, de reliquia, de misión) tiene que pasar por ahí.

- **`draw_string` no sabe rotar.** El parámetro que lo parece es la DIRECCIÓN del
  texto (`TextServer.Direction`), no un ángulo, y pasarle un float es un error de
  compilación que tumba el fichero entero. Para texto vertical, una letra por
  llamada hacia abajo: además queda en píxel entero, que girar una fuente de
  rejilla no lo deja.

- **Un identificador no es un rótulo.** La rareza, el tiro de una misión y el
  eje de una reliquia se guardaban en una sola tabla que servía a la vez para
  leer el JSON y para PINTAR. Como la clave del JSON va sin tilde, la tele
  llevaba desde la Fase 4 escribiendo **"COMUN", "CANON" y "ORBITA"**, y el
  tooltip "GOLPE UNICO". Ahora hay dos tablas: `NOMBRE_*` es la clave —no se
  toca, rompería los datos— y `ROTULO_*` es lo que se lee. **Si una cadena se
  dibuja, no puede ser la misma que se parsea.**
  **Y ha vuelto a pasar dos veces en la tanda del sistema operativo**, así que
  no basta con saberlo: la ventana del registro se titulaba `log_arranque.log`
  —la clave del JSON— en vez de `arranque.log`, y la papelera escribía
  `goblin_carroniero.exe`, sin tilde porque las claves van sin tilde por fuerza,
  al lado de un mapa que pone `goblin_carroñero.dll`. **Cada vez que una clave
  llegue a un `draw_string`, hay que probarlo**: hay dos pruebas para estos dos.

- **Un rótulo indexado por PREMIO miente en cuanto hay dos recorridos que pagan
  igual.** Los carteles de las bocas salían de un diccionario `premio → texto`, y
  eso funcionó mientras cada premio tenía un solo recorrido. La subida a la isla
  de la planta alta paga `DANO_FUERTE` igual que el cañón, así que su boca decía
  **"CANON DANO x2"** a media mesa del cañón de verdad. No da error, la batería
  no lo ve y en el código se lee perfectamente razonable. **Lo que se dibuja se
  indexa por NOMBRE**; el premio dice lo que paga, que es otra pregunta.

## Iconos y clics

- **Un icono se dibuja a un tamaño que DIVIDA al del PNG.** En la carpeta
  `RECUPERADO` los iconos van a 16, así que la fuente tiene que ser 32 (÷2) o 64
  (÷4). `assets/bolas/` mide 24 y ahí no vale: 24→16 es ×0,66 y el sprite
  hierve. Por eso las cáscaras se leen de `bolas_64/` aunque la mesa use
  `bolas/`.

- **Un icono de escritorio decorativo va a la izquierda, no a la derecha.**
  En un escritorio de verdad los iconos se apilan donde hay sitio arriba a
  la izquierda; la banda derecha se deja vacía a propósito. Metimos los
  iconos nuevos a la derecha porque ahí es donde sobraba hueco en el layout,
  y quedó mal a la primera. Si hacen falta dos grupos en la misma banda (las
  reliquias, que si importan, y los decorativos, que no), que cuelguen desde
  extremos opuestos —reliquias desde arriba, decorativos desde abajo— en vez
  de repartir el escritorio en dos mitades que no es como se ve uno de
  verdad.

- **Lo que se dibuja en una capa TAPADA sigue siendo pulsable.** La barra de
  tareas va en la capa 5 y el mapa (20) y TILT (40) se dibujan maximizados
  encima. En cuanto el botón Inicio hizo algo, pulsar donde el mapa no enseña
  nada abría el menú: **un clic que responde donde no hay nada dibujado**. No da
  error y no se ve en una captura, porque en la captura no hay nada raro. La
  regla: **toda región pulsable tiene que preguntar si lo que la dibuja se está
  viendo**, no solo si existe (`NodoSistema.disponible()`). Es la misma familia
  que el resto de esta lista: algo que responde donde no se ve.

- **Las regiones de clic se calculan AL PREGUNTAR, no al dibujar.** La tentación
  es que cada nodo apunte sus rectángulos dentro de `_draw` y que el ratón lea
  esa lista. Godot procesa el input ANTES del dibujo, así que el primer clic de
  cada fotograma contesta con la disposición del fotograma ANTERIOR: con menús
  que se abren y se cierran, eso es un clic que cae en un botón que ya no está.
  `RegionesClic` guarda funciones, no listas, y las llama al preguntar.

## HUD y números

- **Un denominador escrito a mano miente igual que un dato mal.** El HUD dividía
  la vida por `p.vida_jugador` —la vida DE PARTIDA— en vez de por la máxima de
  verdad, así que con una reliquia que subiera el techo salía "215/180" y la
  barra se pasaba de largo. La curación estaba bien topada: lo que estaba mal
  era contra qué se comparaba. **Cuando un número tenga tope, enséñalo siempre
  contra la función que calcula el tope, nunca contra el parámetro.**

- **Un número que no se ve no informa, aunque esté.** El daño salía en 9 px,
  igual para un bumper de 6 que para un cañón de 300. El número estaba y no
  decía nada. Ahora el tamaño sale de lo gordo que es el golpe COMPARADO CON EL
  RESTO DE LA PARTIDA, no de un umbral fijo: con reliquias de daño, un umbral
  escrito a mano se queda viejo a los tres combates.
