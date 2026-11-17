---
name: mesa-geometria
description: "Invariantes y trampas de Cascabel sobre la GEOMETRÍA de la mesa: paredes y rincones donde la bola se acuña, racimo de bumpers, slingshots, las dos plantas, planta alta (isla, túneles, órbita), capas de altura, carriles, umbral y regreso, arena de caza y salvabolas. Cárgala antes de mover, añadir o quitar una pieza en sim/mesa.gd, sim/parametros_mesa.gd, sim/colisionador.gd o sim/plataforma.gd, antes de escribir una prueba que cuente piezas, y antes de decidir nada de la caza (con CAZA.md)."
---

# Mesa: geometría, plantas, capas de altura y caza

Texto movido LITERAL desde `CLAUDE.md` el 17-nov-2026: cada entrada conserva sus
medidas y las citas de Daniel y Fátima, que es lo que vale. Aquí no se resume.

- **Los invariantes son decisiones cerradas.** No se reabren sin que Daniel o
  Fátima lo pidan.
- **Una trampa nueva de este tema se escribe AQUÍ**, con su medida y su cita, y
  no en `CLAUDE.md`. Si es un invariante nuevo, además lleva su línea allí.
- Donde un texto diga "está en `CLAUDE.md`" o "ver Trampas", ahora es una de
  estas skills: el índice está en `CLAUDE.md`.

Vecinas: `mesa-fisica` (bola, palas, rozamiento, rampas y su cuesta), `camara` y `balance-run-medidas`. El diseño de la caza está en `CAZA.md`.

## Invariantes

- **Mesas diseñadas a mano, nunca procedurales.** Lo que varía entre
  partidas son reliquias, enemigos y modificadores, no la geometría. **El
  mapa del run sí se genera**, y no lo contradice: lo que no puede generarse
  es la geometría, porque cada ángulo condiciona todos los rebotes.

- **El racimo tiene DOS bumpers en la cara por la que ENTRA la bola.** No "dos
  arriba": dos en la cara de entrada. La bola tiene que colarse entre dos y
  rebotar contra el tercero; si el tercero es el primero que se encuentra, se la
  devuelve de un manotazo. En esta mesa el racimo está en lo más alto que se
  alcanza, así que la bola entra SUBIENDO y la cara de entrada es la de abajo
  (`bumper_giro`, ago-2026). Estuvo del revés desde el principio con un
  comentario que decía "esto está medido": lo estaba, contra una bola que caía.

- **LA MESA TIENE DOS PLANTAS Y LAS DOS SON MESAS, con sus palas.** La planta
  alta tiene dos palas —con las MISMAS teclas que las de abajo, como un flipper
  superior de verdad— y **una mesa que no se parece a la de abajo**: palas
  CORTAS, sin slingshots, sin outlanes, sin carriles de retorno, sin postes, sin
  giradores y sin targets; con una ISLA elevada, dos TÚNELES, una SUBIDA con
  cuesta y su ÓRBITA por la franja izquierda. **Y las dos plantas llevan el mismo
  suelo**: mientras la de arriba fue un pasillo se dibujaba en hueco oscuro, y
  con palas dentro eso se lee como una mesa flotando en un pozo.

- **UNA REJILLA DE PINES ES UN COMEDOR DE ENERGÍA PASIVO.** La primera versión de
  la planta alta era un campo de pines y Daniel la tumbó jugándola: *"el pachinko
  es literalmente que caiga la bola, y que luego no pase de la primera línea"*.
  La primera fila se lleva la velocidad y el resto es caída, así que no hay tiro,
  hay embudo. **Lo que hace que una zona de pinball se juegue son palas.**

- **LA PLANTA ALTA FUE UNA RÉPLICA Y ESO NO VALÍA.** Su zona de palas estaba
  calcada de la de abajo —se hizo así para heredar tres sesiones de arreglos— y
  Daniel la tumbó mirándola: *"el mapa de arriba no puede ser una réplica, ha de
  sentirse diferente"*. Rehecha en la tanda 0i contra `CAZA.md` §3. **Si algún
  día vuelve a hacer falta una pieza arriba, no se copia de abajo: se decide.**

- **LAS CAPAS DE ALTURA YA NO ESTÁN APAGADAS, y solo las usa la planta alta.**
  Lo restringido son cuatro paredes —la falda de la isla, que solo existe en el
  tablero— y una rampa con cuesta y cambio de altura, la subida a la isla. **La
  planta de abajo sigue entera en `TODAS` las capas y sin cuesta**, y hay dos
  pruebas que lo sujetan: si algo de abajo aparece restringido, el balance medido
  deja de valer sin avisar. El párrafo de abajo sigue valiendo palabra por
  palabra para entender el sistema.

- **LA MESA TIENE CAPAS DE ALTURA, Y ENTRARON APAGADAS.** `Bola.capa` dice a qué
  altura va cada bola y `Colisionador.capas` en qué alturas existe cada cosa; una
  plataforma es una región con borde y salirse de él es caerse; un túnel es el
  mismo spline con `subterranea`; y una rampa puede tener cuesta
  (`velocidad_escape`). **Todo eso viene por defecto en "todas las capas" y con
  la cuesta a 0, que es lo único que deja la mesa medida exactamente como
  estaba** — y está comprobado al decimal en `tests/medir_capas.gd`. Cuando algo
  se restrinja a una capa, se restringe a mano y se vuelve a medir. Una máscara
  puesta sin querer no da ningún error: deja a la bola atravesando una pared.

- **Caerse de una plataforma y caerse de una rampa son EL MISMO evento**
  (`Mesa.bola_cayo`). En la mano se sienten igual, y separarlos obligaría a la
  vista, al sonido y al combate a enterarse dos veces de lo mismo. Avisa aunque
  la capa no cambie: una rampa abierta que empieza y acaba en el tablero no mueve
  ningún número y sigue siendo un evento que tiene que sonar.

- **El ALTO de la mesa no es invariante; el ANCHO sí.** Los 400 px de ancho
  sostienen el hueco entre palas y toda la física medida. Los 1300 de alto se
  suben si las capas lo piden — lo dijo Daniel: *"si ha de aumentarse la altura
  máxima del pinball, se aumenta"*.

- **Las dos franjas de 20 px de fuera de las bandas son CARRIL, no margen.** Una
  bola mide 18. Ahí van el umbral (sube por la derecha) y el regreso (baja por la
  izquierda), como los habitrails de una máquina real. Un recorrido que cruza el
  campo por dentro se dibuja encima del racimo y de los targets y no se entiende.

- **Todo lo que se cuente sobre `bumpers`, `bancos`, `giradores` o `rampas`
  cuenta LAS DOS PLANTAS, y desde la tanda 0i no reparten igual**: los 6 bumpers
  son 3 abajo y 3 arriba, las 9 rampas son 3 abajo, 4 arriba y 2 que las unen, y
  los 2 bancos y los 2 giradores son TODOS de abajo. Una prueba que cuente sin
  decir de qué planta habla mide otra cosa.** Media batería contaba "3 bumpers" y "2 bancos" y se
  puso en rojo con la mesa perfecta: los huecos del racimo salían "entre 24 y
  521", y el 521 era la distancia de un racimo al otro. Cualquier prueba de
  geometría tiene que decir de qué planta habla.

- **Y LAS DOS PLANTAS no se comunican por gravedad.** Encima del arco
  está la arena de caza (`DISEÑO.md` §5 y §7): su propio techo, sus paredes y su
  propio suelo, con 12 px de nada entre el fondo de su embudo y el arco de abajo.
  Se sube por el **umbral** y se baja por el **regreso**, y las dos son curvas.
  Los dos números que lo cierran: la bola sube 643 px por sus medios —desde las
  palas, hasta y=557— así que a la arena no llega sola; y una caída libre desde
  ahí arriba llega a las palas a **1500 px/s, o sea 67 ms**, cuando el cañón ya
  se tuvo que ablandar porque 900 px/s era incazable. Abrir el arco y dejar caer
  la bola es regalar ese tiro en cada visita.

- **LA CAZA ES UN BONUS, Y UN BONUS NO SE PIERDE.** Decisión de Daniel
  jugándola (ago-2026): *"esta fase debería sentirse como un bonus, algo
  especial, no algo tan fácil de perder"*. **Drenar en la planta alta no te
  echa**: la mesa vuelve a servir la bola por donde entró (`caza_salvabolas`) y
  lo único que acaba la caza es el tiempo. El precio de estar ahí arriba es el
  que siempre fue —el reloj del enemigo, que no para—, y ese no se toca: lo que
  se quitó fue un SEGUNDO castigo encima del primero. Lo que sí se sigue
  pudiendo perder es la criatura al bajar, que es donde vive la tensión.

- **El regreso NO TIENE BOCA, y el umbral no traga con multibola.** Lo primero
  porque una boca en el suelo del piso de arriba haría que la caza durase lo que
  tarda la bola en encontrarla, no lo que dice `caza_tiempo`: al acabarse el
  tiempo, la arena METE la bola en el regreso. Lo segundo porque la cámara sigue
  a la bola más baja, así que con una bola arriba y otra abajo la caza pasaría
  entera fuera de plano.

- **Los enemigos normales viven fuera del campo de juego.**

## Trampas

### Una pared que muere EN el eje de la pala es una trampa para la bola (ago-2026)

Al construir la planta alta, las dos paredes lisas se hicieron acabar
**exactamente en el eje de su pala**, y con buena intención: acabar *cerca* deja
un rincón del tamaño de la bola entre la pared y la cápsula del eje, y acabar
*en* el eje parecía cerrarlo del todo. Cierra el hueco y abre otro peor.

La bola que baja rodando por la pendiente llega al final y se encuentra la
cápsula del eje como un **bordillo que no puede subir**. Se para ahí, y el sitio
es estable: la pared la empuja hacia el campo, el eje hacia arriba, y entre las
dos aguantan a la gravedad.

Medido con una sonda de usar y tirar, 60 cazas: **33 bolas muertas y 29 de ellas
en el mismo píxel**. El ball search las despertaba a los 2 s, así que **no daba
ningún error y no era un cuelgue**: eran dos segundos de mesa parada en cada
visita. Y tapaba otra cosa más gorda — con la bola muriéndose en la esquina, los
cuatro recorridos de la planta alta registraban **cero entradas**; después del
arreglo, 105, 57, 36 y 26.

Lo que lo arregla: **subir el codo del muro el radio del eje y cuatro más**, de
forma que el muro del desagüe pase POR ENCIMA del eje. Entonces la bola no puede
tocar nunca la cápsula —queda a 24 px cuando necesita 17— y lo primero que se
encuentra al final de la pendiente es la paleta, que es donde tiene que caer.
Cuesta el 7 % del largo de la pala.

**La regla, y vale para cualquier rincón nuevo: no basta con preguntarse si la
bola CABE, hay que preguntarse si se queda.** Un hueco donde no cabe está bien;
uno donde cabe justo y no puede salir por arriba es una silla. Y la forma de
saberlo no es mirar la geometría: es soltar sesenta bolas y **apuntar en qué
píxel se paran** — con el mapa de dónde mueren, la causa salta a la vista; con el
número de bolas muertas a secas, no.

### Dar por bueno el techo que hay (ago-2026)

El campo de pines de la tanda 0f se montó debajo del arco porque el arco era el
límite de la mesa. Lo era en el código y no en el diseño: `DISEÑO.md` llevaba
desde el principio un tiro llamado "umbral alto" que abre un modo de caza en la
zona alta, y una frase que lo decía entero — *"y le da sentido a la zona alta,
que hasta ahora era un pasillo"*. Lo cazó Daniel leyendo el resultado.

La regla: **antes de optimizar dentro de un límite, comprueba si el límite es
una decisión de diseño o una consecuencia de no haber construido nada ahí.** Un
techo que nadie escribió en `DISEÑO.md` ni en `PLAN.md` no es un invariante, es
una obra pendiente.

### Medir por la cara que no es (ago-2026)

El racimo de bumpers llevaba desde el principio puesto de espaldas, y lo tapaba
una medida buena: "con uno en la cara de entrada 1,4 golpes, con dos 3,7". El
número era correcto. La bola con la que se sacó, no: se dejaba caer desde
arriba, y a esta mesa no le llega nada de arriba. Medido por la cara buena, el
racimo daba **1,0 golpes por entrada** en vez de 3,7.

Es la misma avería que la tabla de balance medida contra el jugador equivocado,
y se caza igual: **antes de fiarse de una medida, mirar de dónde viene la bola
con la que se hizo.** Si la prueba escoge ella misma la dirección del impacto,
la prueba está eligiendo el resultado.

## Más trampas, una por viñeta

- **Cada rincón nuevo de la mesa es un sitio donde la bola se acuña.**
  Prueba cada zona nueva contra atascos y no toques el ball search.

- **Quedarse encerrada rebotando NO es un atasco, y el ball search no la
  saca.** En un atasco la bola se para; encerrada va a toda velocidad en un
  palmo de mesa, así que el ball search nunca salta y el jugador mira sin
  poder hacer nada. Pasa allí donde algo que EMPUJA quede casi paralelo a una
  pared: el slingshot empujaba también por su espalda y el pasillo del outlane
  se convertía en una trampa de 4 segundos. **Cualquier cosa con `empuje`
  tiene cara** (`Colisionador.cara`): por detrás rebota, pero no patea.

- **Que la bola drene no significa que el juego funcione.** La órbita soltaba
  la bola pegada a la banda izquierda y se iba por el outlane sin acercarse a
  una pala: la apertura de TODAS las bolas era perderla sin jugar, y la
  batería entera pasaba, porque medía que la bola no se sale, no se atasca y
  acaba drenando. Drenaba de maravilla. **Toda salida de recorrido tiene que
  probarse contra "¿llega a una pala?", no contra "¿acaba drenando?".**

- **Un cambio de recompensa puede romper la mesa sin romper la física.** El
  cañón devolvía la bola al racimo de bumpers y alimentaba un bucle que
  mataba al enemigo sin que las palas participaran nunca. Cuando cambies
  dónde sale un recorrido, mira qué bucle acabas de crear. **El criterio no
  es que haya bucle, es quién lo mantiene:** uno que exige control del
  jugador en cada vuelta es bueno —es el eje de build "golpe único"—; uno
  que se sostiene solo está roto.

- **Los colisionadores y el arte deben ser la misma medida.** Cuando la
  forma sea un parámetro que aún se está ajustando, dibújala por código en
  vez de usar un sprite.
