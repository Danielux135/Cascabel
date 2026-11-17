---
name: arte-sprites-ia
description: "Trampas de Cascabel sobre arte generado por IA: prompts de imagen (assets/prompts_*.md, GUIA_ESTILO.md), recorte del fondo magenta (procesar.py), reparación (limpiar.py), paleta, halos, legibilidad a 64 y 18 px, mosaicos de revisión e INVENTARIO_HOJAS.md. Cárgala antes de generar, recortar, limpiar, integrar o juzgar cualquier PNG de assets/, antes de escribir un prompt de imagen y al abrir o cerrar una tanda de arte. Con tiras de fotogramas, carga también animacion-sprites."
---

# Arte y sprites generados por IA

Texto movido LITERAL desde `CLAUDE.md` el 17-nov-2026: cada entrada conserva sus
medidas y las citas de Daniel y Fátima, que es lo que vale. Aquí no se resume.

- **Una trampa nueva de este tema se escribe AQUÍ**, con su medida y su cita, y
  no en `CLAUDE.md`. Si es un invariante nuevo, además lleva su línea allí.
- Donde un texto diga "está en `CLAUDE.md`" o "ver Trampas", ahora es una de
  estas skills: el índice está en `CLAUDE.md`.

Vecinas: `animacion-sprites` (tiras de fotogramas y `anim.py`) y `cascara-texto-dibujo` (marcos de nueve trozos, fuente e iconos de la cáscara).

## Herramientas del repo

Se generan, no se dibujan ni se editan a mano:

| Script | Qué hace |
|---|---|
| `python3 procesar.py hoja.png ...` | recorta una hoja de IA con fondo magenta |
| `python3 limpiar.py assets/` | repara sprites YA recortados de los que no queda hoja |

`limpiar.py` va en simulacro por defecto: imprime qué tocaría y no escribe
nada hasta que se le pasa `--aplicar`. Arregla tres cosas —sal de
cuantización, interior comido y motas sueltas— y lleva su propia lista de
ficheros intocables.

**Las hojas originales de IA viven en `C:\Users\Daniel\Desktop\Sprites`**,
no en el repo. Solo están las del 9 de agosto (mesa, enemigos, jefes,
reliquias, efectos, fondo): de las tandas posteriores —`criaturas_64`,
`mesa_anim`, `bolas`, `bolas_64`, la cáscara— **no hay original**, así que
esos sprites solo se pueden reparar, no rehacer. Guardar la hoja al generar
una tanda nueva no es opcional.

## Cómo se trabaja el arte

- **El trabajo de arte va POR TANDAS**, no todo de una vez: una tanda es un
  grupo de assets que comparte hoja y destino, se recorta, se mira en un
  mosaico y se integra antes de empezar la siguiente. Las tandas pendientes
  están en `ESTADO.md`.

- **Cada tanda de assets se documenta en `assets/INVENTARIO_HOJAS.md` antes
  de cerrar la sesión, siempre, sin que haga falta que Daniel lo pida.** Qué
  hoja es cada cosa, a qué carpeta y nombre fue, y qué se dejó fuera y por
  qué. La primera vez que hubo que mapear 29 hojas sin ese registro se
  perdió media sesión mirando miniaturas para adivinar qué era cada una —
  varias eran redos de cosas que ya estaban integradas, y sin documentarlo
  la próxima sesión habría vuelto a mirarlas una por una. El inventario es
  la memoria entre sesiones que `ESTADO.md` no puede ser, porque
  `ESTADO.md` tiene que quedarse corto y esto no cabe ahí.

## Trampas

### En un prompt con imagen de referencia, GANA EL TEXTO (ago-2026)

Dos hojas quemadas por lo mismo, con una semana de diferencia:

1. El prompt de las criaturas adjuntaba `cr_brasa.png` como *"exact reference"* y
   a la vez ordenaba *"no bell, no circular outline of any kind"*. La referencia
   ERA una campana.
2. El prompt de `cr_calavera` decía *"a small skull with a flame burning behind
   its eye sockets"*, y `cr_calavera.png` **no tiene fuego por ningún lado** —
   medidos sus colores son todos piedra y hueso, cero rojos. Esa frase es del
   enemigo `calavera_llameante`. Salió una calavera ardiendo, sin manos, con la
   silueta del cráneo cortada por las llamas.

Las nueve descripciones estaban escritas **desde los identificadores**, no
mirando los nueve PNG. Comprobadas una a una: tres describían a otro bicho
(`cr_calavera` sin fuego, `cr_diablillo` que es un gato gris sin cuernos,
`cr_espectro` que es un blob violeta de tres ojos y no un encapuchado) y tres
más se quedaban a medias.

> **La regla: la descripción dice QUÉ SE MUEVE, no QUÉ ES.** Qué es lo dice la
> imagen. Cada adjetivo de aspecto en el texto es una oportunidad de
> contradecirla, y cuando se contradicen gana el texto.

**Y un rasgo que no nombras, el generador lo borra.** Ocho de las nueve
criaturas tienen manos agarradas al borde del arco: son parte de la pose de
asomarse, así que al mandar tirar el arco se quedan agarradas a nada y
desaparecen. Hay que decir a qué se agarran.

### NO SE PUEDE ITERAR UNA GENERACIÓN (ago-2026)

Cuatro hojas de `cr_calavera` en una mañana, y la cuarta salió **peor** que la
tercera. Medido:

| | v3 | v4 |
|---|---|---|
| Línea de suelo | **61 en los ocho** | 60-61: el bicho flota |
| Alto | **43-43, variación cero** | 45-46 |
| Tonos de cuerpo | 7 | **8** |
| Reflejo que parpadea | 85 % | **86 %** |

O sea: **no arregló ninguna de las dos cosas que se le pidieron y rompió dos que
ya estaban perfectas.** No es mala suerte, es cómo funciona: cada hoja nueva es
**una tirada nueva**, no una edición de la anterior. El generador no refina,
vuelve a dibujar de cero. Por eso ajustar el prompt y regenerar no sube una
cuesta: te mueve a otro punto al azar de la misma distribución.

**Lo que sí funciona:** meter TODAS las correcciones conocidas en UN prompt,
generar **varias hojas de golpe con ese mismo prompt**, y elegir la mejor. Un
tirón de cuatro tiradas iguales bate a cuatro tiradas distintas encadenadas.

**Y guardar siempre la mejor hasta la fecha.** La v3 estuvo a punto de perderse
porque la v4 parecía "la siguiente".

### EL GENERADOR NO DIBUJA EN REJILLA: lo que hace de rejilla es la REDUCCIÓN (ago-2026)

*Una tarde entera, diez tandas de `cr_brasa`, y ninguna superó a la tercera. Lo
cazó Daniel mirando: «ni siquiera son píxeles de verdad, miden tamaños
diferentes». Medido después, tenía razón y era peor de lo que parecía.*

Contando los tramos de color constante de cada hoja:

| Hoja | Longitud de los tramos |
|---|---|
| Arte del repo, ampliado ×4 | 4 px 40 %, 8 px 21 %, 12 px 14 % — **todos múltiplos de 4** |
| Cualquier hoja del generador | **1 px: del 67 % al 76 %** |

O sea que **ninguna hoja de IA es pixelart**: son ilustraciones de alta
resolución con aspecto de pixelart, con detalle a nivel de píxel suelto. Las
líneas de prompt tipo *"make the pixel blocks visibly large and perfectly
square"* se ignoran las diez veces, así que no sirve de nada insistir.

**Lo que convierte eso en pixelart es el paso a 64, y por tanto el factor manda
sobre todo lo demás:**

| Formato | Celda | Factor a 64 | Resultado |
|---|---|---|---|
| Tira de 8 en una hoja de 2172 | 272 px | **×4** | bloques limpios |
| Un fotograma por imagen de 1254 | 1254 px | **×20** | promedia 400 px por bloque: papilla |

**El parámetro de pixelart es el TAMAÑO DE CELDA, no el del bicho.** Una tira de
ocho lo deja en ×4 sin pedírselo; un fotograma suelto lo dispara a ×20 y no hay
prompt que lo salve. Y ojo con la trampa dentro de la trampa: pedir *"dibújalo
grande, que llene la celda"* arregla el contorno roto **y destruye la rejilla**
— se hizo por escrito en la tanda 0k y costó dos tandas enteras.

**Y probado y descartado como parche:** reducir por MODA (el color que manda en
cada bloque) en vez de promediando. Da bordes más duros y mete sal dentro del
cuerpo. La reducción no es el sitio donde arreglar esto.

**El corolario, y es de Daniel viendo los dos bucles a la vez:** *"el de la
izquierda es más complejo, pero se ve peor que el de la derecha, que es más
sencillo pero pulido"*. **A 64 px la complejidad no es riqueza, es ruido.** Entre
una hoja con más detalle y una con menos tonos y la silueta cuajada, gana la
segunda siempre.

*Y la nota que ahorra la tarde entera: si una tanda no supera a lo que ya está en
el repo, no entra. Diez tandas después, `cr_calavera` sigue siendo la de hace
meses — que gana porque pasó por `--pulir 3`, el paso que su propia ayuda
recomienda para bichos de superficie plana y que esta vez me salté.*

### El suelo de legibilidad a 64 px, y no se negocia (ago-2026)

La segunda hoja de `cr_calavera` tenía el personaje bien —sin fuego, con manos,
silueta cerrada— y **no valía**. Lo cazó Fátima: *«píxeles fuera de zona, dedos
bug, mucho cambio de píxeles en la luz»*. Los tres, medidos:

| Síntoma | Medido | Causa |
|---|---|---|
| La luz parpadea | **87 % del reflejo**: 172 px se encienden alguna vez, 23 en los ocho | **8 tonos de hueso** donde la guía pide 3 |
| Píxeles sueltos por el borde | 116 px parpadeando en **22 manchas** | el contorno se redibuja cada fotograma |
| Dedos ilegibles | la banda es **UN bloque** con 2 separaciones | ~10 dedos en 49 px = **4,9 px por dedo** |

**El tercero no es un fallo de dibujo, es un límite del tamaño**, y por eso
importa más que los otros dos: no se arregla insistiendo, se arregla pidiendo
menos cosas más grandes.

Los tres números que van en cualquier prompt de celda 64:

- **Nada por debajo de 3 px de ancho se lee.** Un dedo de 2 px con hueco de 1 es
  una banda gris.
- **Máximo 3 tonos por superficie.** Ya está en el bloque A de `GUIA_ESTILO.md`;
  cada tono de más es una frontera más que puede temblar entre fotogramas.
- **Un reflejo especular es una FORMA FIJA**, no una zona que se redibuja.

**Y probado y descartado como parche:** congelar el cráneo con
`anim.py --congelar-arriba 38`. Funciona —el cambio por fotograma baja de 333 a
207 px— pero entonces lo único que se mueve son los dedos, o sea que le da todo
el protagonismo a lo peor dibujado. **Post-procesar no salva una hoja mala**, y
conviene recordarlo antes de escribir más código de salvamento.

### Mira los sprites sobre GRIS, no sobre el fondo del juego

Perdí un rato dando por perdida una versión pulida porque "había perdido el
contorno". Lo tenía —luminancia 19,5, más oscuro que el original— pero el fondo
de la previsualización era casi negro y un contorno negro sobre negro no existe.
**El mosaico de revisión va sobre un gris medio** (`7A6B52` sirve), que es donde
se ve a la vez la silueta y las luces.

### Lo que se dibuje ENCIMA de la bola no se ve: mide 18 px (ago-2026)

Lo destapó Fátima preguntando si en la ranura de los cascabeles cabía un peek. No
cabe —la ranura es de **48 × 6 px** sobre celda de 64— pero el motivo de fondo es
peor y vale para cualquier cosa que se plantee dibujar sobre la bola:

| Dato | Dónde | Valor |
|---|---|---|
| Radio de la bola | `sim/parametros_mesa.gd:12` | `radio_bola = 9.0` → **18 px** |
| Sprite y escala | `render/vista_mesa.gd:1340` | `bola.png` de 24, escala 0,9 |
| La ranura, a tamaño de mesa | factor 0,28 | **13,5 × 1,7 px** |

**A 18 px de una bola solo se lee el color y el patrón.** Se probó perforando la
ranura y componiendo ojos de colores debajo: a 8× queda bien y a tamaño real no
existe. Por eso `DISEÑO.md` §4 dejó de pedir dos capas en la mesa.

**La regla: antes de diseñar algo que se dibuja sobre la bola, escálalo a 18 px y
míralo.** No a 4×, ni a 8×: a 18. Es la misma disciplina que el mosaico antes de
integrar, aplicada al tamaño en vez de al contenido.

### Una palabra del inventario no describe el asset (ago-2026)

`INVENTARIO_HOJAS.md` apuntó la hoja de las nueve criaturas como **"criaturas
peek 3×3"**. Alguien leyó "peek" como *"dibujada sola, asomándose"* y lo escribió
en `prompts_animacion.md` §4: *"se generaron así, y por eso sirven como
referencia exacta"*. **Peek quiere decir asomándose POR ALGO, y ese algo está
pintado**: las nueve llevan un arco de piedra con su interior oscuro, y varias
tienen zarpas agarradas al borde.

Medido: **337 px (13,6 %) son idénticos en los nueve sprites y dibujan el anillo
exterior**, y borrarlos **no cambia la caja de tinta** (59×48 antes y después),
porque cada hoja sombreó su arco distinto. O sea que **no se quita con máscara y
`limpiar.py` no lo arregla: hay que regenerar**.

Lo que se llevaba por delante, y ninguna de las tres daba error:

- El prompt de §4 adjuntaba una de esas PNG como *"exact reference"* y a la vez
  ordenaba *"no bell, no circular outline of any kind around it"*. **La
  referencia contradecía a la orden**, y eso se paga con la hoja piloto.
- La combinatoria de 81 de `PROPÓSITO.md` §3: el arco es piedra gris, así que
  sobre `casc_hueso`, `casc_vidrio` o `casc_runas` sale un arco gris pegado a una
  campana que no lo es.
- *"La cáscara rueda, la criatura no"* (`DISEÑO.md` §4): al girar la cáscara, el
  arco pintado en la criatura se queda quieto y la costura se parte.

**La regla: antes de usar un asset como referencia de una tanda nueva, MÍRALO —
las nueve juntas y ampliadas—, no leas lo que el inventario dice que es.** Es la
misma familia que "un identificador no es un rótulo" y que "medir por la cara que
no es": la etiqueta era correcta y la lectura no. Y el mosaico de las nueve a 5×
lo canta en dos segundos, mientras que un PNG suelto en un visor no enseña que
todas comparten arco.

## Más trampas, una por viñeta

- **Recortar una hoja de IA con fondo magenta no es solo cortar la caja.** Al
  trocear las hojas de `assets/prompts_cascara.md` en sus nueve piezas, el
  primer recorte solo delimitó el contenido (bounding box) y no volvió
  transparente el magenta que quedaba dentro y alrededor. El PNG resultante
  se veía bien en un visor porque el magenta cuadraba con el fondo de la
  hoja, pero dentro del juego salía como motas rosas en las esquinas del
  marco y detrás de los iconos con forma no cuadrada. **Cualquier recorte de
  una hoja `#FF00FF` tiene que reescribir el canal alfa** (poner a 0 todo
  píxel cercano al magenta), no solo recortar el rectángulo que lo contiene.

- **Recortar el fondo por DISTANCIA RGB borra a los muñecos violetas.**
  `procesar.py` medía la distancia euclídea al magenta y cortaba a 95. Un
  violeta saturado del dibujo —(156,5,197), la llama de la calavera, el
  cuerpo del espectro— cae a 88 de ese magenta: por debajo del umbral, así
  que se borraba como si fuera fondo. No da error y no se ve en un visor:
  deja al bicho comido por dentro. El espectro perdió el 22 % del cuerpo.
  **El fondo se detecta por TONO, no por distancia**: es magenta puro
  (S≈0,95) y un violeta de dibujo baja de saturación o se va 25-30° de tono,
  que es lo que los separa. Y el magenta del generador no siempre es el
  mismo —hemos visto (243,16,233) y (224,12,223)—, así que se lee del borde
  de la hoja en vez de darlo por constante.

- **Un hueco dentro de un sprite no significa que falte nada.** Al reparar
  lo ya recortado, la tentación es cerrar la silueta y rellenar todo lo
  transparente que quede dentro: eso tapa los radios del girador, los
  barrotes de la reja y la grieta del suelo, que son huecos a propósito.
  `limpiar.py` solo rellena donde el borde del hueco sea violeta de verdad
  (tono 255-330 con saturación y con luz), que es la firma del fallo de
  arriba. **Un arreglo automático de arte se mira antes de aplicarlo**: el
  del espectro salía peor que el original —le tapaba un ojo—, así que está
  en la lista de excepciones esperando su hoja.

- **La cuantización a paleta deja sal.** Píxeles sueltos a los que les toca
  un color que no tiene nada que ver con sus vecinos: motas verdes en una
  armadura marrón. Es del script, no del generador. `limpiar.py` los caza
  midiendo en Lab contra los 8 vecinos.

- **El halo de magenta de un recorte SOLO se ve dentro de Godot.** Los nueve
  iconos de escritorio, los tres cursores, los botones de la barra de título y
  el botón de Inicio tenían un fleco de píxeles magenta pegado al contorno —de
  (181,0,178) puro hasta mezclas oscurísimas— y en un visor no se distinguía
  del fondo. Lanzando el juego y ampliando la banda de iconos canta a la
  primera. **La causa de fondo: `ui/iconos` y `ui/cursor` NUNCA pasaron por
  `procesar.py`** —el 100 % de sus píxeles está fuera de la paleta de 33—, así
  que ningún paso de recorte les tocó el alfa. Si un asset de IA está fuera de
  paleta, es que no se proceso: mirar antes el halo que el color.

- **Fuera de paleta no siempre es un fallo.** Todo `ui/` está al 100 % fuera de
  los 33 colores y eso es a propósito en casi todo: los marcos de nueve trozos,
  la barra, el botón, el título, el tooltip, el diálogo y la barra de progreso
  los genera `fuente.py` con los grises de Windows, que son la identidad de la
  cáscara. Lo que sí era fallo es el arte de IA de esa misma carpeta. **El
  criterio no es la paleta, es quién generó el asset.**

- **Un mosaico de prueba antes de integrar ahorra una vuelta.** Para las
  hojas de nueve trozos generadas por IA, montar un mosaico 6×6 en memoria
  (repetir cada borde, poner las cuatro esquinas) y mirarlo ANTES de copiar
  nada al repo cazó un fallo real: una hoja tenía las nueve celdas separadas
  por huecos de magenta en vez de pegadas, así que dividir la imagen en
  tercios iguales cortaba mitad celda y mitad hueco. Sin el mosaico eso solo
  se ve dentro de Godot, tarde.
