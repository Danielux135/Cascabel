# RUMBO: hacia dónde puede ir Cascabel en 3D

Documento de rumbo del 3 de diciembre de 2026. **Es una propuesta, no una
decisión.** Lo que os toca decidir y probar está en el apartado 8.

«Tú» es Daniel; «vosotros», Daniel y Fátima. Cada afirmación lleva de dónde
sale: **[M]** medido sobre la mesa de CRIPTA con pilotos automáticos, **[H]**
lo que hay hoy en el código, **[C]** una cuenta hecha sobre lo medido, **[O]**
diseño u opinión sin medir, **[F]** un informe de fuera (el mercado, Peglin,
las patentes).

**Cinco palabras para leer esto.** Un **raíl** es un camino que se lleva la
bola y la deja en otro sitio. **Drenar** es perder la bola. Los **pilotos**
son cuatro programas que juegan solos, no personas: «quien no apunta», «quien
apunta regular», «quien apunta fino» y «quien pega al azar» son ellos. Una
**tanda** es un encargo de trabajo de principio a fin: construir una pieza, o
criticarla. Una **puerta** es la condición escrita para seguir o parar al
acabar un paso.

Y tres cosas de las cifras. La **mediana** es el caso de en medio: la mitad
queda por encima y la mitad por debajo. **p10** y **p90** dejan fuera la
décima parte más baja y la más alta. Los **puntos** de alba son noches de cada
cien.

## 0. En una pantalla

**De dónde se parte.** CRIPTA es la mesa de pinball en 3D que ya existe en la
rama `prueba-3d`: una cripta con su campana, tres criaturas que se cazan y una
bola que es un cascabel. Se juega bien y no tiene juego encima: ni noche, ni
mejoras, ni razón para volver. El sistema operativo falso, el pixelart y la
historia del 2D no encajan con ella. Este documento propone qué poner en su
sitio.

**La propuesta, en seis frases.**

1. **Veinte segundos.** Todo lo que golpea el cascabel suma al REPIQUE. Entrar
   en los raíles carga la CAMPANA; llena, se arma; el siguiente raíl que
   completes la toca, y el repique entero baja a la vela.
2. **Una noche.** La VELA es reloj y es vida: arde sola, drenar le arranca un
   trozo y la campana la alimenta. Cada HORA cuesta más que la anterior. Si
   cumples cuatro, ves el alba, y sigues hasta que se apague. La noche típica
   sale de 9 a 15 minutos, algo por debajo de los 10-20 que dijiste, y todas
   se acaban.
3. **Los dones.** Al cumplir cada hora eliges uno de tres, a tiros y sin menú:
   son reglas que se ven y se oyen, no porcentajes. Llevas cuatro como mucho.
   Las builds se disparan. Como techo, los tres mejores dones puestos desde el
   primer minuto multiplican por 2,7 lo que gana quien no apunta y por 4,5 lo
   de quien apunta fino.
4. **Las criaturas.** La BRASA, la CALAVERA y el ESPECTRO se capturan y viven
   dentro del cascabel hasta que acaba la noche. Cada una tiene su tiro, que le
   da de comer, y un truco que cambia lo que la bola puede hacer: partirse en
   dos, que una mano la recoja de la calle, pasar bajo el desagüe por un túnel
   que se ve. Medido: se ven mucho y pesan poco. La build la hacen los dones.
5. **Entre noches.** La cripta despierta: piezas dormidas que se abren en mitad
   de una noche y traen su misión, una rama por criatura que crece usándola, un
   libro de misiones que son las llaves de los dones, y velas que se encienden
   para siempre con la cera que ganas.
6. **Primero que enganche.** Nueve pasos con puerta y dos pruebas con gente. El
   primero casi no construye nada: jugáis vosotros con telemetría. Antes de la
   capa de entre noches, tres personas de fuera; si ninguna pide otra noche, se
   para ahí.

**Lo que manda sobre todo lo demás** [M]:

- La campana de hoy **se toca sola**: la toca el mismo raíl que la arma, medio
  segundo después, el 100 % de las veces.
- **Quien pega al azar gana lo mismo que quien apunta regular.** La mesa da
  mucho sin pedir nada. Es lo que hundió el 2D, con otro traje.
- La bola dura **10 segundos** de mediana, y más de la mitad se van por el
  centro.
- **Se puede apuntar, pero parando la bola.** Y al único piloto que la para no
  le alarga la bola y le da entre un 26 y un 42 % menos (con poca muestra;
  2.3).

**Lo que preguntasteis, en una línea.**

- **Túneles**: sí, uno, y hay una forma concreta que queda bien. Entra en el
  paso 6 (4.1, con imágenes).
- **Alturas más altas**: de momento, solo el coro. Lo alto va pegado a un
  muro, y la pasarela espera a tener un tiro que la pida (4.2).
- **Más monstruos**: se puede, por código. Antes tienen que servir para algo
  los tres que hay (3.5).
- **La mesa que evoluciona, empezar sin monstruo y la rama** (Fátima): están
  en 3.5, 3.6 y 3.7.

**Las malas noticias, juntas.**

- **La primera puerta está en el filo.** Con pilotos, aporrear saca el 98 % de
  lo que saca apuntar regular, y el 63 % de lo que saca apuntar fino (6).
- **Manda la suerte de la bola.** De lo que cambia una noche a otra, más de la
  mitad es por dónde cae: el alba no mide la mano (3.3).
- **Las primeras noches son secas** para quien no apunta: su primer alba llega
  hacia la séptima noche (3.3 y 3.6).
- **Parar la bola, que es lo que hace quien sabe, hoy da menos** (2.3).
- **Las criaturas pesan poco** en lo que se gana (3.5).
- **Lo que hay que abrir dura unas cuatro horas** (3.6).
- **A mitad del libro hay un bache**: los dones que se abren ahí le acortan la
  noche a quien no apunta (3.4).
- **La trampa de la cera no se cierra del todo**: cortar la noche da hasta un
  17 % más por minuto (3.6).

**Cómo leerlo.** Si solo vais a leer una parte: el 3 (el juego), el 6 (el
plan) y el 8 (lo que os toca). El 2 es por qué se propone esto y no otra cosa.
El 4 son los túneles y las alturas, con imágenes sacadas del juego. El 5 dice
dónde ha acabado cada idea, las vuestras y las nuevas. El 7, qué decisiones
del 2D se reabren. El 10, lo que puede salir mal.

**Lo que os toca ahora** (8.1): siete confirmaciones y once decisiones que se
contestan hablando, y jugar el paso 0. Lo demás se decide jugando, paso a paso.

**Lo que cuesta** (6) [C]: de 15 a 19 tandas de trabajo hasta enseñárselo a
tres personas, y de 26 a 35 la primera entrega completa. Es entre la mitad y
siete décimas de las tandas que costó CRIPTA (en líneas, entre algo menos de
un cuarto y dos quintos). El calendario lo marcan vuestras pruebas, no las
tandas.

**Lo que dura** (3.6) [M y C]: lo que hay que abrir en esa primera entrega da
para unas cuatro horas de juego contando las ramas, que van por cuenta, y tres
sin ellas. Eso no es lo que se juega un juego: los roguelikes de bola que
funcionan se juegan de 7 a 15 horas de mediana, y los pinballs de palas, de 3
a 5 [F]. Es el tamaño, no las reglas: una mesa, tres criaturas y trece dones.

**Lo que no se sabe.** Todo lo medido son pilotos automáticos, no personas.
Nadie ha jugado CRIPTA con las manos y con la telemetría delante. El mayor
riesgo es que, con manos, aporrear siga ganando lo mismo que apuntar: si pasa,
ningún sistema de encima lo arregla, y por eso es lo primero que se comprueba.

## La mesa y sus nombres

Todo lo que viene habla de la mesa de CRIPTA por los nombres de sus piezas. Un
**raíl** es un camino que se lleva la bola y la deja en otro sitio. Hay cuatro
que pagan: GALERÍA, TOBOGÁN, CORO y CATACUMBA.

![La mesa de CRIPTA vista desde arriba, con sus dieciséis piezas numeradas](../cascabel-rumbo/pagina/img/mesa.jpg)

La toma está sacada del juego, desde arriba. La campana cuelga sobre el fondo de
la mesa y aquí no se ve.

| N.º | Pieza | Qué es |
|---|---|---|
| 1 | **GALERÍA** | Raíl. Entra por la izquierda, a ras de suelo, rodea el fondo y suelta la bola arriba, sobre los braseros |
| 2 | **TOBOGÁN** | Raíl. Sube, da la vuelta y baja por fuera de la banda izquierda hasta la pala izquierda |
| 3 | **CORO** | Raíl. La rampa que sube a la tribuna de madera, que es la planta alta |
| 4 | **CATACUMBA**, la entrada | Raíl. Un túnel: entra por la derecha… |
| 5 | **CATACUMBA**, la salida | …y sale encima de la pala izquierda |
| 6 | **SARCÓFAGO** | Al fondo del coro. Se traga la bola y la escupe: es el tiro que más vale |
| 7 | La pala del coro | La tercera pala, corta, en la planta alta |
| 8 | **ESCALERA** | Baja del coro a la pala derecha |
| 9 | Braseros | Los tres búmperes |
| 10 | Lápidas | Tres dianas que se tumban. Tapan los braseros por debajo |
| 11 | Escudos | Otras tres dianas, en la banda derecha |
| 12 | **CAMPANARIO** | El carril del saque: sube la bola por la derecha y la suelta arriba. No es uno de los cuatro raíles que pagan |
| 13 | Calle de fuera | El pasillo pegado a la banda. Por ahí la bola se pierde. Hay una a cada lado |
| 14 | Carril de dentro | El pasillo que deja la bola en la pala. Uno a cada lado |
| 15 | Desagüe | El hueco entre las dos palas. Por ahí se pierde más de la mitad de las bolas |
| 16 | Torno | Un molinete en la boca del CORO. Hay otro en la de la GALERÍA |

Dos palabras más que salen mucho. **Drenar** es perder la bola, por el desagüe o
por una calle de fuera. **Acunar** es parar la bola en la pala levantada para
apuntar con calma. Y dos sitios que no llevan número: el **racimo** son los
tres braseros juntos, y la **rosa de los vientos** es el mosaico redondo del
centro del suelo.

## 1. Cómo se ha hecho esto

1. **Trece informes**, cada uno con un revisor escéptico detrás. Tres de dentro
   (qué hay en CRIPTA, qué se lleva del 2D, cuánto cuesta construir) y diez de
   fuera (Peglin por dentro, mercado, por qué engancha lo que engancha, criaturas
   que se capturan, 45 mecanismos de pinball, reglas, túneles, monstruos con IA,
   plataforma, premisa).
2. **Cinco propuestas enteras** de juego (A1 a A5) y **cuatro jueces**, cada uno
   con una lente: ¿engancha?, ¿se construye?, ¿funciona con palas?, ¿es lo pedido?
3. **La mesa medida.** Cuatro pilotos automáticos, 50 minutos simulados cada uno,
   sobre la mesa de CRIPTA tal como está. Como la campana no empuja la bola,
   cualquier regla de puntos, de campana o de vela se puede repetir exacta sobre
   esos registros, sin volver a lanzar el juego.
4. **Tres borradores y tres verificaciones.** Al primero lo tumbaron siete
   verificadores. Al segundo lo revisaron ocho, con siete lentes (abogado del
   diablo, cifras por duplicado, completitud, el plan contra el código, lector
   nuevo, coherencia, enganche): se podía entregar con arreglos, pero cuatro
   eran de fondo (2.2). Este documento es el tercero: lleva esos arreglos
   medidos, y antes de entregarlo lo repasaron otros siete (las cifras contra
   las medidas, la coherencia, un lector nuevo, la página y otro abogado del
   diablo). Sus correcciones están dentro.
5. **Tres rondas de medidas** sobre la propuesta, con siete piezas: una sonda
   que acuna la bola y prueba cada instante de palazo; la vela y los dones
   repetidos sobre los registros; las criaturas; variantes de mesa; un banco de
   túneles con imágenes sacadas del juego; y, al final, la noche con los dones
   que de verdad habrá, la cera, y un libro de misiones que no se cumpla solo.

Límite que hay que tener presente en cada número: **son pilotos, no personas.**
Ninguno de los cuatro acuna la bola ni elige un tiro; un quinto, que acuna, se
probó aparte (2.3). Nadie ha jugado CRIPTA con las manos y con la telemetría
delante, y por eso el primer paso del plan es que juguéis vosotros dos.

## 2. Lo que dice la medida

### 2.1 La mesa de hoy, en números [M]

Cuatro pilotos, 50 minutos cada uno, sin caza. En todo el documento se les llama
por lo que hacen: **quien no apunta** (pega cuando la bola llega), **quien apunta
regular**, **quien apunta fino** y **quien pega al azar**.

| Qué | No apunta | Apunta regular | Apunta fino | Lo que significa |
|---|---|---|---|---|
| De una pala a la siguiente | 1,4 s y un golpe | igual | 1,5 s | Contar «lo que pasa entre dos palas» no sirve de unidad: es un goteo |
| Vida de la bola (mediana · media) | 10,3 · 12,5 s | 10,1 · 12,1 s | 12,5 · 18,1 s | Corta para todos. Apuntar fino alarga la mediana un 21 % y la media un 45 % |
| Se va por el centro | 57 % | 58 % | 33 % | Más de la mitad, salvo con el fino |
| Se va por la calle izquierda · derecha | 30 · 13 % | 12 · 29 % | 51 · 16 % | La calle que importa depende de cómo se juegue |
| La campana toca cada | 20 s | 18 s | 18 s | Igual con todos |
| De armarse a tocar | 0,4-0,6 s | igual | igual | La toca el mismo raíl que la arma, el 100 % de las veces |
| Entra en el SARCÓFAGO | 0,6/min | 1,4/min | 5,7/min | Lo único que el fino hace casi diez veces más |
| Bolas que llegan a la pala derecha | 29 % | 29 % | 36 % | Con quien no apunta, la mitad que a la izquierda (58 %); con el fino, casi las mismas (41 %). El resto van a la pala del coro |

Cuatro cosas más:

- **Los braseros son la mitad de los golpes (45-49 %) y una décima parte del
  valor (6-12 %).** El racimo juega solo.
- **El saque pone entre el 20 y el 32 % de la carga de la campana.** Hoy, drenar
  y volver a sacar ayuda a tocarla.
- **Quien pega al azar gana lo mismo que quien apunta regular.** Con la campana
  nueva (3.2): 22.013 de repique por minuto el azar, 22.413 el regular, 19.661
  quien no apunta y 34.927 el fino. Solo la puntería fina separa.
- **Apuntar paga, sobre todo, por el SARCÓFAGO.** Da hasta la mitad de lo que
  saca quien apunta fino y un 15 % de lo de quien no apunta. Sin él, el fino
  sacaría 1,04 veces lo de quien no apunta, en vez de 1,8 [C, es el caso
  extremo].

La tercera es la que más pesa. CRIPTA es una mesa generosa: da mucho sin pedir
nada. Eso está bien para que el nuevo se divierta, y es justo lo que hundió el
2D («la bola se siente bien y no hay razón para jugar»). Lo que sigue intenta
que la mano importe en tres sitios: en **no perder la bola**, en **qué tiro
eliges cuando la campana está armada** y en **qué construyes**. Con pilotos lo
consigue a medias (3.3): manda la suerte de la bola; la puntería fina se nota;
la regular, no; y elegir bien el don pesa algo más que apuntar regular. Que lo
consiga con manos es lo que decide el paso 0 del plan.

### 2.2 Lo que ya se probó y no valía

El primer borrador cayó en la verificación, y el segundo salió de ella con
cuatro arreglos de fondo. Lo que enseñaron explica casi todas las decisiones de
este documento. Es el historial de lo que se descartó: si vais con prisa, se
puede saltar.

Del primero:

1. **La campana se tocaba sola.** Prometía «el experto aguanta la campana
   armada y elige». Medido: de armarse a tocar pasaban 0,4 s. No había nada que
   elegir.
2. **El multiplicador premiaba no apuntar.** Contaba raíles distintos, y la bola
   loca es la más variada: quien no apuntaba sacaba un multiplicador más alto
   que quien apuntaba fino. No separaba a nadie: lo multiplicaba todo por unos
   cinco.
3. **Dos frases que no podían ser verdad a la vez**: «el saque deja de cargar»
   y «la campana toca cada 18-20 s». Sin el saque tocaba cada 21-27 s.
4. **No se podía perder pronto.** Eran tres velas que solo apagaba la hora:
   nadie perdía antes del minuto 7 y medio.
5. **Una hora de duración fija no es justa para todos**: el fino cumplía a los
   84 s de 180 y esperaba; quien no apunta, a los 141 s.
6. **Lo que hacían las criaturas era «paga otra vez» con dibujo**, y lo de la
   BRASA saltaba solo.
7. **Costaba el doble o el triple de lo que parecía.**
8. **Pedía aprender unas 45 palabras.**

Del segundo:

9. **Las noches se habían medido con catorce dones abiertos desde el primer
   minuto, y el diseño abría seis.** Con seis, la noche era otra: quien no
   apunta veía el alba la mitad de las noches eligiendo al azar y casi todas
   eligiendo bien, y quien apunta fino se quedaba sin dones que elegir en más
   de la mitad de las suyas. Peor: abrir más dones le acortaba la noche a
   quien juega peor. Lo incremental iba hacia atrás (3.3 y 3.4).
10. **Las misiones se cumplían solas.** Ocho de las diez, en la primera noche,
    con cualquier piloto, también con el que pega al azar (3.6).
11. **El plan pedía en un paso lo que se construía en el siguiente**, y la rama
    de habilidades que pidió Fátima no estaba en ninguno (6).
12. **Decía «el alba es la medida de la mano»**, y en sus propios números quien
    pega al azar veía el alba más veces que quien apunta regular (3.3).

### 2.3 ¿Se puede apuntar? La sonda de cuna [M]

Si en CRIPTA no se pudiera apuntar, nada de lo que se ponga encima importaría.
Así que se midió aparte: una sonda que deja la bola parada en la pala, en ocho
sitios distintos, y prueba a dar el palazo en cada instante, de 4 en 4
milisegundos, apuntando adónde va la bola.

- **Sí se acuna.** Con la pala levantada antes de que llegue la bola, se queda
  en 237 de 240 ensayos y en 10 de 12 llegadas de las de verdad. Las dos que no
  son la bola rápida del carril de dentro, que el poste despide (más abajo).
  Levantar la pala al tocar no es atrapar: es un palazo.
- **Desde la pala parada, cada pala tiene sus tiros.** Sueltas la pala, la bola
  rueda hacia la punta (tarda unos 0,6 s en irse) y le pegas. El margen es
  cuánto puede variar el instante del palazo sin fallar. El acierto es lo que
  saldría con un pulso que falla con 40 ms de desviación: un supuesto [O].

| Pala | Tiro | Margen | Acierto |
|---|---|---|---|
| Izquierda | Una lápida, la que sea | 142-171 ms | 93-97 % |
| Izquierda | La lápida del centro | 63-75 ms | 66-72 % |
| Izquierda | GALERÍA | 79 ms si la bola reposa de la mitad de la pala hacia la punta; 17-21 si reposa más cerca del eje | 84 %; si no, 17-21 % |
| Izquierda | Braseros | 29-38 ms (125-142 con las lápidas tumbadas) | 38-44 % (89-93 %) |
| Izquierda | TOBOGÁN | 29-33 ms | 30-33 % |
| Derecha | CORO | 54-67 ms | 59-64 % |
| Derecha | CATACUMBA | 58-67 ms | 53-60 % |
| La del coro | SARCÓFAGO | 146-162 ms | 93-96 % |

  Las cifras son de tres cunas en cada pala de abajo y dos en la del coro (con
  la bola parada entre el primer cuarto y algo más de la mitad de la pala). Con
  la bola más cerca de la punta, una lápida cualquiera baja a unos 50 ms y la
  del centro deja de poder apuntarse.
- **Lo que no se puede apuntar**: una lápida de un lado o un escudo concretos,
  la ESCALERA, los tornos, y nada desde la otra pala (CORO y CATACUMBA desde la
  izquierda; lápidas y TOBOGÁN desde la derecha). El TOBOGÁN sale una vez de
  cada tres: eso no es apuntar.
- **Fallar por poco casi nunca drena.** Al lado del CORO está su torno; al lado
  de la lápida del centro, las otras dos. Se drena pegando demasiado pronto o
  demasiado tarde.
- **Al vuelo no hay tiro fiable.** La bola cruza la pala en 60-200 ms y el
  objetivo cambia de un palazo al siguiente. La excepción es el SARCÓFAGO desde
  la pala del coro, y encaja: es lo único que el fino hacía diez veces más.
- **No hay pase de pala a pala.** Existe en la física con una pulsación de
  12 ms, que una mano en un teclado no da. El pase de esta mesa es tirar a un
  raíl que te la devuelve a la otra pala: TOBOGÁN y CATACUMBA la dejan en la
  izquierda; la ESCALERA, en la derecha.
- **La cuna no tiene un sitio fijo.** La bola se queda donde se frena, entre el
  13 y el 86 % de la pala, y cada sitio pide otro instante: el del CORO cambia
  hasta 190 ms de una cuna a otra. Lo que no cambia es el punto de la pala en
  el que hay que pegar. Se apunta leyendo dónde está la bola, como en un
  pinball de verdad.
- **Soltar y no volver a pulsar drena siempre.**
- **Acunar no alarga la bola por sí solo.** Se probó un piloto que acuna y
  apunta desde la cuna, con un pulso que falla 30 ms. Sus tiros dan en su
  objetivo siete de cada diez veces. Pero su bola dura 16 s de media, y la de
  quien apunta fino sin acunar, 19,5 en esa misma medida (18,1 en la de 2.1):
  no es más larga, y puede que sea algo más corta (la diferencia va de 8 s
  menos a 1 s más). Lo que cambia es **a qué le da**: tres veces y media más
  lápidas y casi el doble de CATACUMBA; menos CORO. **Y saca entre un 26 y un
  42 % menos de puntos.** El porqué: solo la mitad de las cunas acaban en
  tiro, porque la bola no llega a pararse, y el rato con una pala levantada es
  un rato en que esa pala no salva nada. Dos salvedades: es poca muestra (unas
  50 bolas por caso) y depende mucho de las reglas del piloto, que en su
  versión anterior acortaba la bola con claridad.
- **Un defecto que salió de paso: el poste del carril patea.** Una bola que
  baja rápida por el carril de dentro sale despedida a la otra pala y se va por
  el centro, se haga lo que se haga. Perder así no es justo. Se arregla y se
  vuelve a medir en el paso 1.

Lo que cambia en el diseño:

1. **La cuna sirve para elegir, no para aguantar.** Quien para la bola elige a
   qué le da: lápidas con la izquierda; CORO y CATACUMBA con la derecha;
   SARCÓFAGO desde el coro. No vive más por pararla. Por eso el diseño le da a
   esa elección tres usos: coger el don que quieres (3.4), dar de comer a la
   criatura que quieres (3.5) y tocar la campana con el raíl que paga doble
   (3.2 y 3.4).
2. **Los tiros que el diseño paga más** (CORO y CATACUMBA, con el don A REBATO,
   que dobla la campanada que se toca con ellos: 3.4) **están en la pala
   derecha**, a la que con quien no apunta llega la mitad de bolas que a la
   izquierda. Llevar la bola a la derecha (la ESCALERA la deja allí) pasa a ser
   parte del juego.
3. **Parar la bola cuesta vela, y hoy no da a cambio más que elegir.** El
   piloto que acuna levanta una pala unas 30 veces por minuto, y la mitad de
   esas cunas no acaba en tiro [M]; cuánto tiempo pasa con la pala levantada no
   se midió. Si con las manos ese rato es largo, la vela castiga justo lo que
   hace quien sabe jugar. Tiene su dial (3.3), su puerta en el paso 0 (6) y sus
   preguntas (8.1 y 8.2).
4. Los pilotos de las tablas de este documento juegan sin acunar. Miden a
   alguien que no para la bola nunca.

### 2.4 Lo que la medida NO dice

- **No hay manos.** Ningún piloto de las tablas acuna la bola ni elige un tiro.
  El único que acuna (2.3) no vive más por hacerlo, y sus reglas pesan tanto
  como la mesa. Qué hace una persona (si acuna, cuánto, y si acierta el
  instante) no lo dice ninguna medida.
- **No hay nervios ni vista.** Si la vela aprieta, si se ve mientras miras la
  bola, si un don se entiende: eso se sabe jugando.
- **No había caza** en ningún registro.
- **Hay pocas noches de verdad.** Todo sale de 50 minutos de registro por
  piloto: las doscientas noches de cada caso son trozos barajados de unas
  cinco noches independientes con quien no apunta y de unas cuatro con quien
  apunta fino. Las medianas valen como orden de magnitud; los extremos, casi
  nada.
- **La mesa es de exhibición.** Con otro trazado, todo esto se rehace.

> **Nota del 4-dic.** Daniel lo dijo más claro al ver construido el paso 0:
> *«la mesa la diseñamos para una prueba visual, tiene que ser grande y rica en
> elementos, zonas, bumpers, túneles, rampas, etc. De momento, es MUY plana»*.
> O sea: **todo lo medido en este documento, y lo que salga del paso 0 sobre la
> mesa de hoy, es línea de base, no veredicto.** Dice cómo se comporta una mesa
> pequeña y generosa; no dice si el juego funciona. Lectura mía, sin decidir: la
> puerta de «aporrear contra apuntar» (apartado 6) se aplica a la mesa que vaya
> a ser la del juego; en la de hoy sirve para tener el número con el que
> compararla. El paso 0 está construido en `cripta3d/prueba/` (su `LEEME.md`
> dice cómo se juega y qué mide) y hay un primer intento de mesa grande, aparte
> y sin tocar la de hoy, en `cripta3d/grande/`.

## 3. El juego

### 3.1 La premisa y las ocho palabras

**Eres quien toca la campana de ánimas de una cripta. Tu bola es un cascabel:
no mata a los espíritus, los encierra y los hace sonar. La noche empieza con el
toque de ánimas y, si la vela aguanta, acaba al alba.**

Sale de folclore de aquí, comprobado en el informe de premisa: las campanas como
muralla contra los espíritus, el toque de ánimas que cierra el día, el sonajero
de plata con cascabeles que se colgaba a los niños contra los malos espíritus.
Lo penitencial y sangriento ya es de *Blasphemous*; lo popular y sonoro está
libre. Y el nombre del juego pasa a ser literal: les pones el cascabel a los
espíritus.

**El tono que se propone** [O]: solemne con chispa. La sala es seria (piedra,
velas, una campana que pesa) y las criaturas tienen ojos grandes y carácter. Ni
terror ni parodia. Es una pregunta para vosotros (8.1): el tono lo pone la
CALAVERA que ya os gusta, no este documento.

**Lo que se toma de Peglin y lo que no.** Dijiste que Peglin es el ejemplo
perfecto. Esto es lo que se lleva de él y lo que se deja fuera a propósito:

| De Peglin se toma | Cómo queda aquí |
|---|---|
| Acumular y descargar: el número crece dentro del tiro y cae de golpe | El repique crece y la campana lo suelta, cada 19 segundos más o menos (3.2) |
| Elegir una de tres cosas tras cada tramo, y que cambie las reglas | Los dones (3.4) |
| Builds que se disparan por cómo se combinan | Medido, y es un techo: con los tres mejores dones puestos desde el primer minuto, lo que entra se multiplica por 2,7 a quien no apunta y por 4,5 a quien apunta fino (3.4) |
| Partidas cortas que se pueden ganar, y una escalera para quien ya gana | El alba (3.3) y las NOCHES (3.6) |

| De Peglin NO se toma | Por qué |
|---|---|
| Los turnos: apuntar sin prisa y soltar | Aquí hay palas y una vela que arde. Es otro juego en las manos |
| El combate con enemigos que tienen vida | El 2D ya lo probó: «la bola se siente bien y no hay razón para jugar» |
| La bolsa de bolas distintas | Fátima: «cambiar de cascabel es MUY inútil». Un solo cascabel; cambia quién va dentro |
| El mapa de caminos | Una mesa, de momento (9) |
| «Casi sin poder permanente» | Pedisteis incremental: aquí hay cuatro cosas que no se reinician (3.6) |

Y dos avisos que vienen con el modelo [F]. La crítica que más se le hace a
Peglin es que manda el azar, y en esta mesa la bola también manda mucho (3.3).
Y Peglin tiene 117 bolas y unas 184 reliquias; esta propuesta empieza con trece
dones y tres criaturas (10).

**Las ocho palabras** [O]. El jugador aprende ocho palabras de la mesa y
ninguna más: tres en la primera hora (cascabel, campana, vela) y las ocho en la
primera noche. Fuera de la tabla quedan dos que no hay que enseñar, porque son
lo que parecen: la **noche** (la partida) y el **alba** (ganarla, al cumplir la
hora 4).

| Palabra | Qué es |
|---|---|
| **CASCABEL** | La bola |
| **CAMPANA** | Lo que cargas y tocas |
| **REPIQUE** | El número que crece mientras juegas |
| **VELA** | Lo que te queda. Es reloj y es vida |
| **ÁNIMAS** | Las luces de la hora: cuántas llevas |
| **HORA** | Cada tramo de la noche. Sin nombre: hora 1, hora 2 |
| **DON** | La regla nueva que eliges |
| **CERA** | Lo que te llevas de una noche a la siguiente |

Reglas de vocabulario, que este documento también cumple:

- Una cosa, un nombre. **Tocar** es de la campana; las palas se **pulsan**.
- **CERA** es solo lo que te llevas a casa. Dentro de la noche, la campana «le
  da vela».
- **ÁNIMAS**, para el jugador, son solo las luces de la hora. «El toque de
  ánimas» y «la campana de ánimas» son la premisa, no una regla.
- Los raíles son «raíles», y GALERÍA, TOBOGÁN, CORO y CATACUMBA son sus nombres
  propios. El **campanario** es el carril del saque, y nada más.
- Las noches de dificultad creciente son **las NOCHES** (NOCHE I, NOCHE II). No
  «la escalera»: la ESCALERA es un raíl de la mesa.
- Lo que hace una criatura se enseña, no se nombra. Los nombres de sus trucos
  son para este documento. Los de los dones son etiquetas, como las de las
  reliquias de cualquier roguelike: no hay que aprenderlas para jugar.

### 3.2 Los veinte segundos: el repique y la campana

1. **Todo lo que golpea el cascabel suma al REPIQUE.** Un solo número, a la
   vista, que se oye crecer.
2. **Entrar en un raíl carga la CAMPANA.** El saque ya no carga.
3. **Llena, se ARMA** cuando completas el raíl que la llenó. Se ve: la campana
   se balancea y las bocas de los raíles se encienden. Si fallas ese raíl,
   sigue llena y la arma el siguiente que completes.
4. **Armada, el siguiente raíl que completes la TOCA.** Vale cualquiera de los
   cuatro que pagan: GALERÍA, TOBOGÁN, CORO o CATACUMBA.
5. **Al tocar, el repique entero baja de la campana a la vela.** Es el golpe
   grande: se oye en toda la cripta.
6. **Drenar derrama la mitad del repique.** Se ve caer.
7. **Drenar no desarma la campana.** El cascabel nuevo la encuentra como
   estaba. (Hoy, sacar bola la desarma: es un cambio.)
8. **En los 4 s siguientes a un toque, la campana no carga.**
9. **La ESCALERA carga y arma, pero no toca.** El saque, ni eso.
10. **El SARCÓFAGO ni carga ni toca**, y entre dos campanadas cada visita
    repetida vale la mitad que la anterior: 5.000, 2.500, 1.250.

Es la gramática de Peglin con la campana como unidad: un ciclo de unos 19 s que
acaba en un golpe.

Medido sobre los registros [M], con la carga de cada entrada ajustada para
compensar que el saque no carga:

| | No apunta | Apunta regular | Apunta fino | Pega al azar |
|---|---|---|---|---|
| Toca cada (mediana · p90 · máximo) | 19 · 30 · 40 s | 18 · 30 · 43 s | 17 · 26 · 58 s | 21 · 36 · 66 s |
| De armada a tocar (mediana · p90) | 4,2 · 9,8 s | 3,1 · 8,9 s | 3,2 · 9,1 s | 3,7 · 12,3 s |
| Repique que suelta cada toque (mediana) | 6.340 | 6.158 | 11.310 | 7.841 |
| Derramado al drenar, de cada 100 ganados | 33 | 28 | 18 | 33 |

Lo que arregla: hay **tres o cuatro segundos con la campana armada** (antes,
medio segundo), el saque deja de ayudar, y desaparece el multiplicador que
premiaba no apuntar.

Lo que no arregla: **con la campana armada no hay nada que elegir.** Vale
cualquier raíl, así que la toca el primero que salga. Y quién saca más lo sigue
decidiendo sobre todo la bola: quien apunta fino saca 1,8 veces lo que quien no
apunta, y casi todo por el repique (el SARCÓFAGO), no por tocar más. Se midieron
cinco variantes para darle una decisión a ese momento:

| Variante | Qué pasa | Veredicto |
|---|---|---|
| Solo la tocan CORO o CATACUMBA | Quien no apunta se queda hasta dos minutos sin tocarla (19 huecos de más de 45 s en 50 min) | No |
| También la toca el SARCÓFAGO, y vale doble | El CORO arma y la bola cae al sarcófago un segundo después: vuelve a tocarse sola (44 % de los toques de quien apunta fino) | No |
| Un solo raíl encendido, que cambia en rueda; a los 15 s vale cualquiera | Con pilotos no separa (no eligen) y alarga el ciclo a 27 s | A probar con las manos |
| **Tocarla con CORO o CATACUMBA vale doble** | Quien apunta fino saca 2,2 veces lo que quien no apunta y nadie se queda sin tocar | **Sí, como don (A REBATO)** |
| **EL PRESAGIO**: cada noche, un raíl distinto la toca doble; los otros tres, normal | Sin ir a por él da un 25 % más a todos, y no alarga el ciclo. Con pilotos no separa, porque no lo buscan. Depende del raíl: la noche del CORO premia a quien apunta fino (saca 2,3 veces lo de quien no apunta) y la del TOBOGÁN, a quien no apunta (1,4). Quien consiga tocarla siempre con ese raíl saca el doble [C] | A probar con las manos |

**Interruptor para decidir jugando** (paso 2 del plan). Tres formas de cobrar
lo que haces (aquí, «motores»), diez minutos cada una; se queda una y el
interruptor se borra:

- **El de hoy**: puntos, y cuatro segundos de doble tras la campana.
- **La pala cobra**: el repique se cobra en la pala cuando pasa de 1.000. Es lo
  que recomendaba la primera medida y lo que votaron dos de los cuatro jueces;
  los otros dos lo aceptaban solo como prueba. Cobra donde miras, de 10 a 16
  veces por minuto.
- **La campana nueva**, la de arriba: un golpe grande cada 19 s. Dentro de ella
  hay una opción que se prueba en el mismo paso: el raíl encendido en rueda, o
  el PRESAGIO. El PRESAGIO es lo más barato para que haya algo que elegir con
  la campana armada, y además hace distinta cada noche. Lo que la sonda de cuna
  dice de él (2.3): el CORO y la CATACUMBA se pueden apuntar desde la pala
  derecha; la GALERÍA, según dónde repose la bola; el TOBOGÁN, no. La noche del
  TOBOGÁN sería una noche de suerte.

No se puede decidir sin las manos.

**Lo que arrastra esta elección.** No es un detalle. La vela (3.3), siete de
los trece dones (3.4) y cinco de las misiones (3.6) están hechos sobre la
campana nueva, y todo lo medido de 3.3 a 3.7 también. Si os quedáis con la
pala que cobra o con el motor de hoy, esa parte se rediseña y se vuelve a
medir antes del paso 3, y el coste del plan sube (6).

**Lo que se oye.** El repique es densidad de tintineo, no una nota que sube (eso
es lo patentado, 10). La campana pesa según lo que suelta: tres tamaños de
golpe.

### 3.3 La noche: una vela que es reloj y es vida

Dudabas entre noches de 10-20 minutos y un juego sin final fijo. La vela
contesta sin tener que elegir: cada noche tiene un final que se puede ganar,
las horas no duran un tiempo fijo, y quien ve el alba sigue jugando.

1. **La VELA es lo que te queda.** Arde sola, un segundo cada segundo. En el
   saque no arde.
2. **Se enciende con el primer toque de campana**, o sola a los 30 s del
   primer saque. Apagada no arde, y drenar no le quita nada.
3. **Drenar le arranca un trozo.** Se ve caer.
4. **Tocar la campana le da vela**: el repique entero, al precio de la hora.
5. **Cada HORA pide ÁNIMAS.** Son una fila de luces junto a la vela. Cada
   toque enciende tantas como segundos de vela vale su repique, aunque no
   quepan en la vela: lo que rebosa de la vela llena sigue contando para la
   hora. Con la fila llena, la hora está cumplida.
6. **Cada hora cuesta más que la anterior**: hace falta más repique para el
   mismo trozo de vela. Si un toque cumple la hora y sobra, lo que sobra se
   paga ya al precio de la siguiente.
7. **Al cumplir una hora** eliges un don (3.4) y la vela gana un trozo. Puede
   despertar una criatura (3.5) o una pieza de la mesa (3.6). La primera hora
   de la primera noche no se elige: el don es un regalo (3.7).
8. **Si la vela se apaga, se acaba la noche.**
9. **Cumplir la hora 4 es ver el ALBA: has ganado.** Y la noche sigue, con las
   mismas reglas, hasta que la vela se apague. No hay segunda fase.
10. **Cada hora cumplida te da CERA** para llevarte, y cada una más que la
    anterior. Se cobra cuando la vela se apaga, hayas visto el alba o no. Si
    sales antes, no cobras (3.6).

No hay vidas, ni bolas contadas, ni un segundo reloj.

**Los siete números.** La vela empieza con 170 s y no pasa de 200. Un drenaje
arranca 8 s. En la hora 1, 250 de repique son un segundo de vela: un toque
normal de quien no apunta son unos 25 s [C]. Cada hora pide 180 s ganados con
la campana, **cuesta un 60 % más que la anterior**, y cumplirla regala 20 s.
Son siete números en un fichero.

#### Lo medido [M]

Doscientas noches por caso sobre los registros, con la campana de 3.2 y los
dones de 3.4 (cuatro encendidos como mucho). En cada elección, un piloto coge
un don al azar y otro coge el que más vela le da en ese momento; una persona
quedará entre los dos.

Es la campana sin rueda y sin PRESAGIO. Si en el paso 2 se queda el PRESAGIO,
que da un 25 % más de repique a todos (3.2), el precio de las horas se vuelve
a calibrar antes del paso 3: con vez y media de repique, quien no apunta pasa
de ver el alba 12 noches de cada cien a verla 74 (más abajo).

**Con los trece dones abiertos**, que es el juego una vez abierto todo:

| | No apunta | Apunta regular | Apunta fino | Pega al azar |
|---|---|---|---|---|
| Elige al azar: dura la noche (p10 · mediana · p90) | 7,0 · 9,6 · 13,0 min | 5,9 · 10,5 · 14,8 | 8,7 · 12,8 · 16,6 | 7,7 · 11,2 · 15,4 |
| Horas que cumple (mediana · máximo) | 3 · 4 | 3 · 5 | 5 · 7 | 3 · 5 |
| Ve el alba | 12 % | 44 % | 90 % | 47 % |
| Elige bien: dura la noche | 9,0 · 13,3 · 19,0 min | 6,8 · 13,3 · 17,5 | 8,8 · 13,7 · 17,3 | 9,8 · 15,2 · 20,8 |
| Horas que cumple | 4 · 5 | 4 · 5 | 6 · 7 | 4 · 6 |
| Ve el alba | 59 % | 70 % | 95 % | 86 % |

**Las primeras noches**, con los seis dones de salida:

| | No apunta | Apunta regular | Apunta fino | Pega al azar |
|---|---|---|---|---|
| La primera, eligiendo al azar el don de la hora 1 (sin el regalo de 3.7): mediana · alba | 7,7 min · 0 % | 7,5 · 0 % | 11,8 · 67 % | 8,4 · 1 % |
| La primera, eligiendo bien (sin el regalo) | 9,1 min · 0 % | 8,5 · 2 % | 13,4 · 76 % | 11,5 · 9 % |
| **La primera, con CERERO de regalo en la hora 1**, que es lo que se propone (3.7) | 9,6 min · 0 % | 9,1 · 2 % | 13,6 · 75 % | 12,4 · 6 % |
| Las siguientes, con don al empezar (al azar) | 9,3 min · 1 % | 9,0 · 10 % | 12,8 · 80 % | 10,8 · 18 % |
| Las siguientes, eligiendo bien | 12,1 min · 6 % | 10,9 · 16 % | 14,0 · 85 % | 13,8 · 37 % |

En las primeras noches, quien no apunta cumple dos horas de mediana (tres si
elige bien, desde la segunda noche), y tres o cuatro como mucho. En la
primera, la hora 1 la cumple siempre, hacia el minuto 2 y medio. La 2 llega
hacia el minuto 5 y medio, y 18 noches de cada cien se apagan antes. A la 3
llegan 12 de cada cien, y 26 con CERERO de regalo.

**El ritmo de las horas**, ya con los trece dones y eligiendo al azar: cuántas
noches de cada cien cumplen cada hora, y en qué minuto (la mediana).

| Hora | No apunta | Apunta fino |
|---|---|---|
| 1 | 100 · minuto 2,2 | 100 · minuto 1,2 |
| 2 | 97 · minuto 4,9 | 99 · minuto 2,5 |
| 3 | 54 · minuto 8,1 | 97 · minuto 4,3 |
| 4, el alba | 12 · minuto 12,5 | 90 · minuto 6,7 |
| 5 | ninguna | 72 · minuto 9,6 |
| 6 | ninguna | 17 · minuto 12,7 |
| 7 | ninguna | 2 · minuto 16,8 |

Al principio pasa algo grande cada dos o tres minutos, y luego cada vez más
despacio: es el precio de las horas haciendo de freno. La hora 8 no la cumple
nadie.

Ninguna noche pasa de 50 minutos, en ningún caso. Tampoco con los tres mejores
dones puestos desde el primer minuto (3.4).

#### Lo que dicen esos números

- **La noche típica dura de 9 a 15 minutos, y todas se acaban.** Son medianas:
  de las noches de quien no apunta, una de cada diez dura menos de 7 minutos y
  otra de cada diez, más de 13 (o más de 19, si elige bien). Queda algo por
  debajo de los 10-20 que dijiste, y el dial es el precio de las horas (más
  abajo). «Seguir después del alba» no necesita regla aparte: el precio de las
  horas alcanza a cualquier build. Quien apunta fino y elige bien llega a la
  hora 6 de mediana y a la 7 como mucho.
- **Lo incremental va hacia delante de principio a fin, pero no en cada
  paso.** Con los seis dones de salida, quien no apunta juega 9,3 minutos y ve
  el alba una noche de cada cien. Con los trece, 9,6 minutos y doce de cada
  cien; eligiendo bien, pasa de 6 a 59. En el borrador anterior, abrirlos
  todos le empeoraba la noche (3.4), y era el fallo más serio que tenía. Pero
  por el camino hay un bache: su mejor momento llega a mitad del libro, y los
  últimos dones que se abren le bajan el alba (3.4).
- **Las primeras noches son duras para quien no apunta: no ve el alba.** Es el
  precio de lo anterior, y es un dial. Con el libro de misiones, su primer
  alba llega hacia la séptima noche (3.6). Con las horas un 50 % más caras, en
  vez de un 60 %, la primera noche sigue sin verla; desde la segunda la ve una
  noche de cada diez con los dones de salida (27 de cada cien eligiendo bien)
  y una de cada tres con todos (la tabla de abajo). Es un riesgo (10) y una
  pregunta (8.2).
- **Manda la suerte de la bola; después, apuntar fino; después, qué don
  eliges.** De lo que cambian las horas cumplidas de una noche a otra, el 55 %
  es la bola (por dónde cae), el 36 % es qué piloto juega (casi todo, apuntar
  fino o no) y el 9 % es elegir bien o mal el don. Entre quienes no apuntan
  fino, la bola es el 78 %. Y quien pega al azar sigue viendo el alba más que
  quien apunta regular (47 y 86 % frente a 44 y 70 %). **El alba no mide la
  mano**: mide la suerte de la bola y la puntería fina, que sí se nota, y algo
  la build. Es el aviso de Peglin (3.1), medido aquí.
- **Y aun así, a quien no apunta elegir le cambia la noche**: ve el alba 12
  noches de cada cien eligiendo al azar y 59 eligiendo bien. No se contradice
  con el 9 % de arriba: elegir bien le da una hora más de mediana (de tres a
  cuatro), y el alba está justo en la cuarta. Ese piloto sabe la tabla de
  memoria; una persona tardará en saberla.
- **El don del principio vale mucho cuando hay buenos dones.** Con los trece
  abiertos, empezar la noche sin él le cuesta a quien no apunta de dos a casi
  cuatro minutos, y de 11 a 53 puntos de alba (al azar y eligiendo bien; 3.6).
  Con los seis de salida pesa menos: de minuto y medio a tres minutos, y de 1
  a 6 puntos.
- **Que la vela no arda en el saque es la regla que más pesa.** El saque dura
  1,8 s y quien no apunta saca casi cinco veces por minuto: es el 14 % de su
  tiempo. Si ardiera, cada drenaje se pagaría dos veces. Sin esa regla, su
  noche dura dos minutos menos y, eligiendo bien, ve el alba 34 noches de cada
  cien en vez de 56. (Esa comparación se hizo con una versión anterior del
  piloto que elige bien: con la de las tablas, la noche entera da 59.)
- **Un drenaje es el 4 % de la vela entera.** Quien no apunta drena 4,7 veces
  por minuto: pierde 37 s de vela por minuto drenando, además de los cerca de
  50 que arden [C].
- **Dos diales, cada uno con su oficio.** Lo que cuesta drenar decide cuánto
  dura quien juega peor. Lo que sube el precio de las horas decide hasta dónde
  llega quien juega mejor.

**El dial del precio.** Mediana de la noche y alba, según cuánto más cara es
cada hora:

| | Sube | No apunta, al azar | No apunta, elige bien | Apunta fino, al azar | Apunta fino, elige bien |
|---|---|---|---|---|---|
| Seis de salida, primera noche | 50 % | 8,0 min · 0 % | 9,9 · 0 % | 13,6 · 82 % | 15,3 · 84 % |
| Seis de salida, siguientes | 50 % | 10,6 · 9 % | 13,5 · 27 % | 14,0 · 90 % | 15,0 · 91 % |
| Los trece | 50 % | 10,6 · 32 % | 14,6 · 80 % | 14,0 · 96 % | 14,9 · 98 % |
| Seis de salida, primera noche | 60 % | 7,7 · 0 % | 9,1 · 0 % | 11,8 · 67 % | 13,4 · 76 % |
| Seis de salida, siguientes | 60 % | 9,3 · 1 % | 12,1 · 6 % | 12,8 · 80 % | 14,0 · 85 % |
| Los trece | 60 % | 9,6 · 12 % | 13,3 · 59 % | 12,8 · 90 % | 13,7 · 95 % |

Se propone empezar en el 60 %: con todo abierto deja a quien no apunta un alba
difícil pero posible (12 noches de cada cien al azar y 59 eligiendo bien). A
quien apunta fino no hay precio que le quite el alba sin quitársela del todo a
quien no apunta: la ve 90 o 95 noches de cada cien, y lo que le separa es
hasta qué hora llega (la 5 o la 6 de mediana). Para él están las NOCHES (3.6).
El 50 % es la alternativa si las primeras noches resultan demasiado secas. Se
decide con vuestras partidas, no aquí.

**Una persona no es un piloto.** Los pilotos no acunan, no eligen tiro y no
cazan. Para saber cuánto se mueve la noche si una persona pierde menos bolas o
saca más, se repitió la de quien no apunta, con los trece dones, quitándole
drenajes y dándole repique:

| | Elige al azar: noche · alba | Elige bien: noche · alba |
|---|---|---|
| Como el piloto (4,7 drenajes por minuto) | 9,6 min · 12 % | 13,3 · 59 % |
| Un 20 % menos de drenajes (3,7) | 11,1 · 24 % | 15,2 · 70 % |
| Un 25 % menos (3,5) | 11,7 · 35 % | 16,4 · 79 % |
| La mitad (2,3) | 14,0 · 52 % | 19,3 · 92 % |
| Los mismos drenajes y vez y media de repique | 11,4 · 74 % | 14,9 · 97 % |
| La mitad de drenajes y vez y media de repique | 15,3 · 99 % | 19,6 · 100 % |

Lo que saca cada toque pesa más que lo que se drena. De aquí sale una puerta
del paso 0 (6): si drenáis menos de 3,7 veces por minuto, o sacáis más de vez
y cuarto del repique por minuto del piloto (cifra a ojo [O], entre las filas
de la tabla), la noche se vuelve a calibrar con vuestros números antes de
construirla.

**Sin dones**, que es lo que se jugará en el paso 3 del plan, el precio tiene
que subir menos. Con un 20 % por hora, quien no apunta juega 8,6 minutos y
cumple dos horas, y quien apunta fino juega 14,7 y cumple seis. Con el 60 %,
6,6 y 9,1 minutos, y el alba no la ve casi nadie. **El precio de las horas se
calibra con los dones puestos, no antes**: por eso el paso 3 usa el 20 % y el
paso 4 pasa al 60 %.

Lo que estos números no dicen. Hay 50 minutos de registro por piloto: unas
cinco noches independientes de quien no apunta y unas cuatro de quien apunta
fino, barajadas doscientas veces. Las medianas valen como orden de magnitud. El
alba se mueve unos siete puntos solo con repetir la cuenta, y los extremos no
dicen casi nada.

#### Por qué este modelo y no otro

Se midieron tres, cada uno con su mejor calibración, sobre los mismos
registros. Es una comparación entre modelos, no la duración de la noche: está
hecha sin dones, con un 20 % por hora y con las reglas de antes de esta ronda.

| Modelo | Noche de quien no apunta | Puede perder desde | Tiempo sin nada en juego | Quien no pulsa las palas dura |
|---|---|---|---|---|
| **La vela es reloj y vida** (este) | 6,3 min | minuto 2,3 | 0 % | 1,1 min |
| La vela es solo vida; horas de tiempo fijo con una meta | 7,0 min | minuto 3,3 | 14 % (33 % el fino) | 2,1 min |
| Tres velas que solo apaga la hora (el primer borrador) | 12,5 min | minuto 10 | 9 % (22 % el fino) | 7,5 min |

«Tiempo sin nada en juego» es jugar con la hora ya cumplida, esperando a que
acabe. Con horas de tiempo fijo, quien mejor juega es quien más espera. El
segundo modelo es el que votaron tres de los cuatro jueces, antes de que
hubiera medida, y cumple los números igual de bien. Pero su vela es, hecha la
cuenta, un contador de 25 drenajes. Es la alternativa seria si la vela que arde
os agobia (8.1).

Dos avisos sobre la vela que arde:

- **Con quien no apunta, la noche es una bajada con dientes**, no un sube y
  baja. Medido sin dones: sale con 170 de 200 y no vuelve a llenarla; cada
  toque le sube un 11 % (22 s de mediana) y cada drenaje le quita un 4 %.
  Quien apunta fino sí la llena y la vacía. Si «se me acaba» resulta agobiante
  en vez de emocionante, se ve en el paso 3.
- **La vela arde también con la bola parada en la pala**, y parar la bola es lo
  que hace quien sabe jugar (2.3). El dial: que arda a la mitad con la bola
  acunada. Roza un invariante del 2D, «mantener el flipper sigue siendo
  mantener el flipper» (7), y no se decide sin manos: el paso 0 mide cuánto
  tiempo acunáis.

#### Cuatro trampas: tres se cierran y una queda en poco

Una regla de reloj invita a buscarle las vueltas. Estas son las que salieron en
la verificación:

| La trampa | Cómo se cierra, o cuánto queda |
|---|---|
| Juntar repique con la vela apagada y no tocar la campana | La vela se enciende sola a los 30 s |
| Dejar caer la bola para elegir el don con calma en el saque | En el saque no se elige: si pierdes la bola antes de elegir, te llevas uno de los tres al azar (3.4) |
| Cumplir las horas baratas y salir a por otra noche | La cera se cobra cuando la vela se apaga, y cada hora da más que la anterior (3.6). No se cierra del todo. Medido: cortar la noche y apagar la vela drenando a propósito da hasta un 17 % más de cera por minuto que jugarla entera, contando ya el minuto y medio que se pasa dejando caer la bola. Es poco y es lo contrario de jugar, pero existe |
| Cargar el don CORREDOR con el saque | Solo cuentan los cuatro raíles que pagan |

#### Ideas sobre cuánto dura

Pediste ideas, no una elección. Son [O], y están sin medir salvo donde se
dice.

- **El alba, y después.** Es lo de arriba. Al cumplir la hora 4 la sala cambia:
  entra luz y la campana voltea. Después, cada hora de más es una apuesta: la
  vela que te queda contra el récord y la cera. (Por cera sola, a quien apunta
  fino le sale algo mejor cortar poco después del alba: es el resto de la
  trampa de arriba.)
- **Las NOCHES.** Ver el alba abre la NOCHE II, que aprieta más (3.6). Es la
  meta de quien ya ve el alba. Medido: con lo que hay hoy dan para tres
  NOCHES, no para diez, y la regla que aprieta a quien no apunta no es la que
  aprieta a quien apunta fino.
- **Con la vela llena, las ánimas suben de dos en dos.** Hoy lo que rebosa de
  la vela llena ya cuenta para la hora una vez; esto lo contaría doble. Hace
  más corta la espera de quien va sobrado, sin darle más vida.
- **LA COMPAÑA.** Con la vela baja, una procesión de luces baja por el fondo de
  la sala: un aviso que se ve sin mirar la vela. Después, y quizá como jefe del
  alba.
- **Retirarse con lo ganado.** Al cumplir una hora, dejarlo y llevarte la cera,
  o seguir. Es una decisión bonita, pero medida es la trampa de arriba: si
  retirarse cobra, dejarlo pronto da hasta 1,5 veces la cera por minuto de
  jugar la noche entera, también con la cera que crece (3.6). No, salvo que
  retirarse cueste algo.
- **La noche corta de la web**: tres horas y una tarjeta con tu resultado.

### 3.4 Lo roguelike de cada noche: los dones

Un DON es una regla nueva con un suceso que se ve y se oye. No es un porcentaje:
el 2D ya enseñó que «un modificador no es una mecánica».

- **Eliges uno de tres al cumplir cada hora**, y desde la segunda noche
  también al empezar. La excepción es la hora 1 de la primera noche, que no
  se elige: regala CERERO (3.7).
- **Llevas cuatro encendidos como mucho.** Si coges un quinto, se apaga el más
  antiguo y vuelve al saco, que son los dones abiertos que no llevas puestos:
  puede volver a salir.
- **Se ofrecen tres de los que no llevas**: la terna. Si en el saco quedan
  menos, los que queden: con los seis de salida y cuatro encendidos, a partir
  de la quinta elección se ofrecen dos.

Una noche normal son de dos a siete elecciones.

#### Los trece

«Lo que sube» es cuánta más vela entra por minuto con ese don puesto y **sin ir
a por él** [M], para quien no apunta · apunta regular · apunta fino · pega al
azar. «Lo que se ve y se oye» es propuesta [O].

**Los seis de salida.** Se entienden sin apuntar y cada uno toca una cosa
distinta:

| Don | La regla | Lo que se ve y se oye | Lo que sube |
|---|---|---|---|
| **YESCA** | Cada brasero seguido vale 100 más que el anterior, hasta 1.000. La cuenta se acaba cuando la bola llega a una pala | Los braseros se van poniendo al rojo blanco; cuando la bola llega a una pala, se apagan | +20 · +20 · +22 · +23 % |
| **OSARIO** | Cada lápida vale más cuantas más haya tumbadas en su fila; la fila entera, doble | Cada lápida tumbada deja su hueco encendido; la fila entera suena a huesos que caen | +20 · +15 · +10 · +19 % |
| **CUENCO** | El primer drenaje tras cada campanada no derrama nada | Un cuenco bajo el desagüe: lleno tras la campanada, vacío cuando lo gastas | +15 · +15 · +12 · +13 % |
| **FUELLE** | La campana pide una entrada menos | La campana tiene un cirio de carga menos | +9 · +14 · +12 · +11 % |
| **CERERO** | Cada fila de lápidas o de escudos completa le da 12 s a la vela | Un goterón de cera sube por la vela | +29 · +21 · +12 · +30 % |
| **PABILO** | La vela no arde mientras el cascabel va por un raíl | La llama se queda quieta mientras dura el raíl | +15 · +11 · +7 · +10 % |

La subida de PABILO está algo inflada: la medida cuenta el saque como raíl, y
en el saque la vela ya no arde (3.3).

**Los siete que se abren** con el libro de misiones (3.6). Son los que hacen
una build:

| Don | La regla | Lo que se ve y se oye | Lo que sube |
|---|---|---|---|
| **TRES GOLPES** | Cada tercera campanada vale triple | La tercera suena con tres badajos y baja a la vela en tres chorros | +65 · +61 · +67 · +71 % |
| **A REBATO** | Tocar la campana con el CORO o la CATACUMBA dobla lo que suelta | Con la campana armada, esas dos bocas arden; al tocarla, repica dos veces | +35 · +44 · +68 · +62 % |
| **TOQUE LIMPIO** | Tocarla sin haber drenado desde el toque anterior la dobla | Un cerco limpio alrededor de la campana, que se rompe al drenar | +20 · +28 · +57 · +26 % |
| **SEPULTURERO** | El SARCÓFAGO no mengua, y la primera visita tras cada campanada vale doble | Tras la campanada, el sarcófago queda entreabierto y con luz dentro | +8 · +20 · +56 · +27 % |
| **MECHA** | Drenar le arranca a la vela la mitad de lo normal: 4 s en vez de 8 (5 en vez de 10 en la NOCHE II, 3.6) | El trozo de vela que cae es la mitad de grande | +24 · +22 · +9 · +19 % |
| **RESCOLDO** | Tras tocar, la campana se queda con dos tercios de la carga | Dos de cada tres cirios de carga siguen encendidos | +15 · +15 · +12 · +11 % |
| **CORREDOR** | Un raíl completado menos de 4 s después de otro distinto vale doble. Solo cuentan los cuatro raíles que pagan | Al salir de un raíl, las otras tres bocas quedan encendidas 4 s | +17 · +21 · +9 · +13 % |

El libro los abre en este orden: TRES GOLPES, MECHA, TOQUE LIMPIO, A REBATO,
CORREDOR y RESCOLDO. SEPULTURERO va aparte, con el SARCÓFAGO. MECHA y CORREDOR
se abren solos; los otros cinco, con su misión (3.6).

#### Lo que salió al medir [M]

- **Las builds se disparan.** De los 286 tríos posibles, los mejores
  multiplican lo que entra por 2,7 a quien no apunta y por 4,5 a quien apunta
  fino. Es un techo: son los tres dones puestos desde el primer minuto, y en el
  juego llegan de uno en uno.

  | Trío | No apunta | Apunta regular | Apunta fino | Pega al azar |
  |---|---|---|---|---|
  | A REBATO + TOQUE LIMPIO + TRES GOLPES | ×2,64 | ×2,93 | ×4,55 | ×3,68 |
  | SEPULTURERO + A REBATO + TRES GOLPES | ×2,43 | ×2,74 | ×4,55 | ×3,61 |
  | YESCA + A REBATO + TRES GOLPES | ×2,66 | ×2,70 | ×3,44 | ×3,42 |
  | A REBATO + TRES GOLPES + FUELLE | ×2,37 | ×3,16 | ×3,11 | ×2,86 |

- **La build pesa más que la puntería, y la puntería multiplica la build.**
  Quien no apunta, con un buen trío, saca más que quien apunta fino sin dones
  (×2,7 frente a ×1,8). Es lo de las builds que se disparan, uno de los
  conceptos que dijiste que te gustan. Lo que impide que la noche se haga
  eterna es el precio de las horas (3.3). Medido con los dos primeros tríos de
  la tabla puestos desde el primer minuto: ninguna noche pasa de 50 minutos.
  Los otros dos solo se midieron así con las reglas del borrador anterior, y
  tampoco.
- **Los que multiplican cada toque se multiplican entre sí**; los que añaden
  repique o segundos solo suman. Las builds rotas son todas de «cómo tocas la
  campana», y TRES GOLPES está en casi todas. Si aburre que gane siempre la
  misma familia, se ofrece como mucho uno de esa familia en cada terna.
- **TRES GOLPES decide el alba de quien no apunta.** Con nueve dones abiertos
  (los seis de salida, A REBATO, TOQUE LIMPIO y TRES GOLPES) y eligiendo al
  azar, coge TRES GOLPES en 88 noches de cada 200. Esas noches ve el alba 55
  de cada cien; las otras, 2. Es el único don fuerte que no pide puntería.
  Tiene su lado bueno: es lo primero que abre el libro (3.6), así que la
  primera misión es la que le pone el alba a tiro a quien empieza. Con los
  seis de salida la ve una noche de cada cien; en cuanto se abre TRES GOLPES,
  17. Y su riesgo: que todas las noches buenas sean la misma. Si pasa, hay dos
  diales [O]: que la tercera campanada valga doble en vez de triple, o un
  segundo don que multiplique sin pedir puntería.
- **Solo tres premian la mano**: A REBATO, TOQUE LIMPIO y SEPULTURERO le dan a
  quien apunta fino entre 33 y 48 puntos más que a quien no apunta. Y aun así
  A REBATO le da casi lo mismo a quien pega al azar (+62 %): el CORO y la
  CATACUMBA también salen de rebote.
- **Hay dones para quien empieza.** CERERO, MECHA, OSARIO, PABILO y CORREDOR
  le dan más a quien no apunta que a quien apunta fino. CERERO y MECHA son
  además los que más le alargan la noche: con el don puesto toda la noche, de
  6,6 minutos a 9,6 y 9,4. PABILO se la alarga menos que TRES GOLPES (7,7
  frente a 8,1).
- **Pero la vela regalada no da horas.** Los segundos que dan los dones de
  vela (CERERO, MECHA y PABILO) no pagan el precio de la hora: alargan la
  noche sin llevarla más lejos. Medido con un solo don puesto toda la noche,
  quien no apunta pasa de 6,6 minutos y 1,6 horas cumplidas de media a 9,6
  minutos y 2,2 horas con CERERO; con TRES GOLPES, a 8,1 minutos y 2,6 horas.
  Si un don de vela resulta ser solo «más rato», la salida es que dé repique
  en vez de segundos [O].
- **Tocar la campana más a menudo casi no da nada por sí solo.** FUELLE y
  RESCOLDO suben entre un 9 y un 15 %: el repique es el mismo la toques cuando
  la toques. Valen junto a un don que multiplique cada toque.
- **Dos candidatos se cayeron.** TORNO («cada vuelta del torno vale más») no
  existe en la mesa: el torno da un solo suceso por pasada. CAMPANERO («el
  saque vuelve a cargar») sube entre un 2 y un 9 % y deshace la regla 2 de la
  campana.
- **Por qué cuatro encendidos.** Con tres, quien no apunta ve el alba 3 noches
  de cada cien en vez de 12, y eligiendo bien, 28 en vez de 56 (con la versión
  anterior del piloto que elige bien, como en 3.3). Con cinco o sin tope le da
  igual, y a quien apunta fino se le alarga la noche de uno a cuatro minutos
  sin ver más albas. Y con el saco corto de las primeras noches, sin tope
  quien apunta fino se queda sin dones que ofrecerle (medido con el saco del
  borrador anterior: le pasaba una noche de cada cuatro). Cuatro exvotos de
  cera, que es como cuelgan los dones que llevas (más abajo), caben además
  junto a la vela.
- **Por qué esos seis de salida.** Es la corrección más importante de esta
  ronda. Con los seis del borrador anterior (que llevaban TRES GOLPES, MECHA y
  CERERO), abrir los otros siete le bajaba el alba a quien no apunta del 46 al
  12 %, y eligiendo bien, del 98 al 59 %: los nuevos le servían menos y le
  diluían la terna. Con estos seis pasa al revés: sube del 1 al 12 %, y
  eligiendo bien, del 6 al 59 %. Lo que se abre es mejor que lo que hay. El
  precio es que las primeras noches son más duras (3.3).
- **Pero paso a paso hay un bache.** Mirando la noche de quien no apunta en
  cada punto del libro (3.6), eligiendo al azar: con los seis de salida, unos
  9 minutos y el alba una noche de cada cien; al abrirse TRES GOLPES, 9,7 y
  17; con MECHA, 11,5 y 28, que es su mejor momento; y al abrirse después
  TOQUE LIMPIO, A REBATO y CORREDOR, baja a unos 10 minutos y 18 de cada cien.
  Son dones de la mano, que le salen en la terna en lugar de MECHA o de TRES
  GOLPES. Acaba mejor que empezó, pero desde su mejor momento pierde entre uno
  y dos minutos, y entre diez y dieciséis puntos de alba: la noche final,
  medida dos veces, da 18 y 12 de cada cien. Es un aviso y no una cifra,
  porque la muestra es corta. Elegir bien no lo arregla: el bache es que lo
  bueno no sale en la terna. Las salidas [O], ninguna medida: que MECHA se
  abra más tarde, para que la subida no llegue antes que la bajada (aunque sin
  MECHA el valle puede ser más hondo); que cada terna lleve al menos uno de
  TRES GOLPES, MECHA o CERERO (cambia cómo se ofrecen los dones, y con ello
  las albas medidas); o dejarlo y avisarlo. Lo decide el medidor del repo en
  el paso 7, con una tolerancia escrita: que en ningún punto del libro la
  noche mediana de quien no apunta quede más de un minuto por debajo de la
  mejor que haya tenido antes, con mil noches por punto como mínimo. Con el
  orden de hoy no la pasaría: baja de 11,5 a 9,6 minutos.

Lo que estos números no dicen: los pilotos no cambian de plan cuando llevan un
don. Con YESCA, una persona dejaría la bola en los braseros; con A REBATO iría
al CORO. Las subidas son lo que el don da sin perseguirlo.

#### Cómo se elige, sin menú [O]

- **A tiros.** Al cumplir la hora, tres sitios se encienden con un don cada
  uno: el CORO, la CATACUMBA y la fila de lápidas. El primero al que le des es
  el que te llevas. Son los tres que la sonda de cuna (2.3) dice que se pueden
  elegir con la bola parada: el CORO y la CATACUMBA salen cinco o seis de cada
  diez veces con la pala derecha, y una lápida nueve de cada diez con la
  izquierda (con el pulso que se supuso allí). Quien no apunta se lleva el que
  salga, en unos segundos.
- **La GALERÍA y el TOBOGÁN no llevan don.** El TOBOGÁN no se puede apuntar,
  y la GALERÍA solo cuando la bola reposa de la mitad de la pala hacia la
  punta (2.3). El TOBOGÁN es además el raíl de quien no apunta: lo completa
  5,6 veces por minuto, y se llevaría el don sin querer.
- **Si la campana está armada**, el raíl que te da el don también la toca:
  pasan las dos cosas.
- **Si pierdes la bola antes de elegir**, te llevas uno de los tres al azar.
  En el saque no se elige: si no, lo cómodo sería dejar caer la bola para leer
  tranquilo.
- **Al empezar la noche**, desde la segunda, sí: los tres dones cuelgan sobre
  el carril del saque, las palas pasan de uno a otro, y sacar se lo lleva. Es
  el único sitio tranquilo para leer, y es lo más parecido a un menú que hay en
  la propuesta (7).

Lo que hay que probar con las manos (paso 4): si tres dones encendidos se
entienden con la bola en juego, y si la vela debe pararse mientras eliges.

#### Dónde se ven

Los dones que llevas cuelgan como exvotos de cera **junto a la vela, a la
altura de las palas**, uno por don y en fila: el de la izquierda es el más
antiguo, el próximo en apagarse. Junto a la campana no valen: con la bola abajo,
la cámara no la enseña [H].

### 3.5 Las criaturas

Lo que hay hoy [H]: tres criaturas enteras y con carácter (BRASA, CALAVERA,
ESPECTRO), y una caza en la que cada una se rinde de una manera. Lo que falta:
que capturarlas sirva para algo. Hoy dan puntos y, a los 4,5 s de tener las
tres, vuelven todas a la mesa.

**¿Se pueden modelar más?** Sí. Las tres están hechas por código, sin mallas de
IA: la calavera hecha con IA se probó y perdió contra la de código, que es la
que te gustó. Por cuenta sobre lo que costaron estas tres [C], una criatura
nueva son de 3.000 a 4.300 líneas, más unas 450 de conducta: de tres a cinco
tandas de trabajo (6), o dos o tres si antes se hace un kit con lo que
comparten. Con ese kit, una mesa con seis a diez criaturas es viable. **La
primera entrega va con las tres que hay**: antes de hacer más, tienen que
servir para algo.

#### La regla

1. **Capturada, vive dentro del cascabel hasta que acaba la noche.** El cascabel
   lleva un remache encendido por cada una, con su color, y cambia de timbre.
   Caben las tres.
2. **Cada una tiene SU TIRO, que le da de comer.** Tres aros. El hambre se
   dibuja donde se le da de comer, no en un panel: sobre los braseros, sobre
   las lápidas, en la boca de la catacumba.
3. **Con los tres aros llenos, su TRUCO se enciende.** El truco cambia lo que el
   cascabel PUEDE hacer. No «paga otra vez».
4. **Drenar no vacía los aros.** Lo que se puede perder es el truco ya
   encendido.
5. **Un cascabel salvado por un truco no ha drenado**: no derrama, no quita
   vela, no rompe TOQUE LIMPIO y no hace perder el truco de otra criatura.

| | Su tiro | Aros | Su truco | Cuándo salta | Se pierde si |
|---|---|---|---|---|---|
| **BRASA** | **Reventar un brasero**: el que golpeas se enciende 4 s; si bajas a una pala y vuelves a darle a uno encendido, revienta | de 1 o 2 reventones | **SE PARTE**: el cascabel se parte en dos y juegas con dos | **Lo sueltas tú**: la siguiente GALERÍA que completes lo parte | No se pierde: aguanta los drenajes, como la campana armada |
| **CALAVERA** | **Una lápida** | de 2 lápidas | **LA MANO**: si el cascabel se va por una calle de fuera, una mano de hueso lo recoge y lo deja en el carril de su pala | Sola, al irse por una calle | drenas por el centro |
| **ESPECTRO** | **Sus bocas**: CATACUMBA o GALERÍA | de 2 | **POR DEBAJO**: si el cascabel se cuela entre las palas, baja al túnel, se le ve pasar bajo la reja y sale por la catacumba, encima de la pala izquierda | Solo, al colarse por el centro | drenas por una calle de fuera |

**Por qué SE PARTE se suelta con un tiro** [O]. En el borrador anterior saltaba
solo al llenarse los aros, y los verificadores tenían razón: el jugador no
decidía nada con sus criaturas. Ahora el truco encendido espera, como la
campana armada, y lo sueltas con la GALERÍA, que acaba siempre en los braseros.
Decides cuándo jugar con dos: justo después de una campanada, para llenar el
repique entre los dos; o con la vela baja, para tener red.

Medido [M]: esperando a la GALERÍA sin perderse, el truco se usa entre el 66 y
el 93 % de las veces que saltaría solo, según el piloto y cómo se cuente el
hambre; con quien no apunta, de 0,7 a 0,8 veces por minuto. Espera encendido
unos 11 o 12 s de mediana (de 15 a 17 con quien apunta fino; una vez de cada
diez, medio minuto o más), y en ese rato el cascabel drena más de una vez. Hay
dos diales. Si con las manos tarda demasiado en salir, vale cualquier raíl que
pague: espera de 5 a 7 s y sale casi tantas veces como saltando solo. Y si
resulta demasiado fuerte, que se pierda al drenar: entonces se usa una vez de
cada tres o cuatro.

**Con dos bolas**: drenar es que caiga la última. Solo entonces se derrama, la
vela pierde su trozo y cuentan CUENCO y TOQUE LIMPIO. PABILO para la vela si
cualquiera de las dos va por un raíl. YESCA cuenta por bola. Los raíles cargan
la campana igual con una que con dos.

#### Lo medido [M]

Sobre los registros de los cuatro pilotos (50 min cada uno), con una criatura
dentro cada vez:

- **El truco queda listo cada 45-90 s** con quien no apunta, y no antes de 25 s
  con quien apunta fino. CALAVERA: seis lápidas son 64 · 100 · 88 s de mediana
  (no apunta · regular · fino). ESPECTRO: seis bocas son 80 · 41 · 77 s.
- **«Solo CATACUMBA», «CATACUMBA y GALERÍA seguidas» y «la fila entera de
  lápidas» no valen** con ningún umbral: quien no apunta tarda de 99 a 143 s
  aunque cada aro sea un solo tiro.
- **LA MANO solo en la calle derecha no servía**: salía una vez cada 12
  minutos, porque por esa calle se va entre el 13 y el 29 % de las bolas y el
  truco se perdía antes. **Con las dos calles** sale 0,32 veces por minuto con
  quien no apunta, y se usa el 47 % de las veces que se enciende.
- **POR DEBAJO funciona como está**: sale de 0,2 a 0,5 veces por minuto y se
  pierde entre el 36 y el 62 % de las veces que se enciende. Por el centro se
  va más de la mitad de las bolas de quien no apunta o apunta regular; de
  quien apunta fino, una de cada tres.
- **SE PARTE es el más fuerte**: la pareja dura de 3 a 6 s de mediana, y en ese
  rato se ingresa hasta el doble. Es un techo: son dos registros superpuestos,
  sin choques entre las bolas.
- **Salvar una bola no quita un drenaje, lo aplaza.** Por cuenta sobre la
  medida [C], los tres trucos juntos devuelven entre un 17 y un 25 % de lo que
  cuestan los drenajes. Esa cuenta es con SE PARTE saltando solo: esperando a
  la GALERÍA sale algo menos, y si además se perdiera al drenar, entre un 10 y
  un 13 % a quien no apunta. Se ven mucho y pesan poco.
- **El rebote de la calle derecha cae SIEMPRE en la CATACUMBA** (28 de 28, 40
  de 40 y 22 de 22) y la catacumba deja la bola en la pala izquierda. El de la
  izquierda, puesto a ojo, dejaba la bola en la pala derecha, y a quien no
  apunta se le perdía por el centro poco más de un segundo después, siempre.
  Por eso LA MANO no patea: deja el cascabel despacio en el carril de dentro,
  donde la sonda de cuna dice que se acuna.

De aquí sale una frase que conviene tener clara: **las criaturas cambian CÓMO
juegas, no cuánto ganas. La build la hacen los dones.** Las criaturas son lo que
se ve, lo que se colecciona y lo que crece de una noche a otra.

#### Tres avisos que salieron al medir

- **El viaje de POR DEBAJO no carga la campana, no la toca y no da de comer.**
  Si contara como un paso por la CATACUMBA, drenar por el centro tocaría la
  campana y le daría de comer al propio ESPECTRO: premiaría drenar.
- **Una captura no se puede rechazar.** Se recoge al tocar a la criatura rendida
  y se asegura en la primera pala, o sola a los 15 s. Si solo cupiera una
  dentro, la build la elegiría el último rebote. Por eso caben todas.
- **Con estos pilotos, el hambre mide el tiempo que pasa, no la puntería.**
  Quien pega al azar la llena igual que quien apunta fino. Si una persona que
  va a por las lápidas la llena en 20 s, los aros se alargan. Es un número, y
  se ajusta con vuestras partidas.

#### Cuándo aparecen

- **La primera hora de la primera noche no hay criaturas.** Cumplirla despierta
  a la BRASA. Es lo que pidió Fátima («el cascabel empieza sin monstruo en el
  tutorial, hasta que capturas tu primera mascota»), y evita que lo único con
  vida en la pantalla no sirva para nada.
- Después, **cada hora cumplida despierta a una** de las criaturas que tengas
  abiertas y no lleves dentro. Si queda una suelta sin cazar, la nueva espera:
  nunca hay dos sueltas.
- **Cazarla es un extra**: si no la cazas, sigue ahí. No cuesta nada fallar.
- **La CALAVERA y el ESPECTRO se abren con su misión** (3.6). Es el «capturar
  está bloqueado hasta que consigas X» de Fátima. Medido con el libro [M]:
  quien no apunta cumple la misión de la CALAVERA hacia su sexta noche y la
  del ESPECTRO hacia la duodécima; quien apunta fino, hacia la tercera y la
  sexta. La criatura sale a la mesa desde la noche siguiente. Mientras el
  libro de misiones no exista (hasta el paso 7 del plan), las tres están
  abiertas desde el principio.
- Con más de una abierta, el orden cambia de noche a noche. Quién llega primero
  decide cómo vas a jugar esa noche.

#### La rama (lo que pidió Fátima)

«El juego te enseña que hay rama de habilidades para ese personaje según
juegues». Cada criatura gana nudos **usándola**, y los conserva de una noche a
otra. No se compran. La rama se enseña la primera vez que capturas a la BRASA:
tres nudos dibujados sobre su brasero, el primero encendido.

| | Nudo 1 (al capturarla) | Nudo 2 | Nudo 3 |
|---|---|---|---|
| BRASA | SE PARTE | **LA LLAMA SALTA**: el brasero que revienta prende a sus vecinos | **ARDE MÁS**: lo prendido dura 6 s en vez de 4 |
| CALAVERA | LA MANO | **BOLOS**: una lápida de tiro directo tumba la fila entera y abre los braseros | **MANO FIRME**: la mano no suelta el cascabel en el carril: lo deja acunado en la pala |
| ESPECTRO | POR DEBAJO | **ECO**: la luz de tu recorrido corre otra vez por el raíl y carga la campana como una entrada | **SOMBRA**: al salir del túnel, el primer raíl que completes carga doble |

- Los dos ejemplos de Fátima son los nudos de la BRASA, cerca de la letra:
  «una llama que explota al darle a un búmper haciendo que los demás también
  les des» y «que el fuego dura más».
- **Cuánto hay que usarla.** Un nudo se gana usando el truco, y los usos se
  suman de una noche a otra. SE PARTE: 30 usos para el nudo 2 y 80 en total
  para el 3. LA MANO y POR DEBAJO: 8 y 20. Por cuenta sobre los usos por minuto
  medidos y el calendario del libro [C], contando desde la primera noche del
  juego:

  | | No apunta: nudo 2 · nudo 3 | Apunta fino: nudo 2 · nudo 3 |
  |---|---|---|
  | BRASA | noche 6 · entre la 15 y la 18 | 4 o 5 · entre la 10 y la 13 |
  | CALAVERA | 10 · 16 | 7 · 13 |
  | ESPECTRO | 17 · 25 | 11 · 17 |

  Son números de partida, y una cota baja: la cuenta supone que cada criatura
  se caza en cuanto despierta. Lo último que llena quien no apunta es la rama
  del ESPECTRO, que es la criatura que más tarde abre. La fila de la BRASA es
  con SE PARTE esperando a la GALERÍA sin perderse, y da dos cifras porque el
  hambre de la BRASA se contó de dos maneras. Si el truco se perdiera al
  drenar, los umbrales tendrían que bajar a 10 y 25 para tardar parecido (nudo
  3 entre la noche 11 y la 16).
- Los nudos 2 amplían algo que la criatura ya hacía; los 3 mejoran cómo acaba
  su truco. **Ninguno es un salvabolas para siempre.** En el borrador anterior
  dos nudos 3 eran «aguanta un drenaje más», y eso es justo el poder permanente
  que acorta el juego (3.6).
- BOLOS vale solo para las LÁPIDAS: tumbar los ESCUDOS abre la calle derecha.
- **LA LLAMA SALTA entra con la BRASA, en el paso 5 del plan.** El resto de la
  rama, con la capa de entre noches (paso 7).

Y la CALAVERA **colecciona huesos**: cada noche que la capturas le añade una
vértebra a la cola, hasta doce (hoy arrastra cinco). No hace nada. Es lo que se
enseña.

#### Lo que NO está medido [O]

- Dos bolas de verdad: los choques entre ellas, que una persona solo juega una
  a la vez, y qué hace la cámara.
- La pareja que sale de SE PARTE soltado en la GALERÍA. De eso está medido
  cuántas veces sale y cuánto espera; lo que dura la pareja y lo que ingresa
  se midió partiéndose al llenarse los aros.
- El hambre de la BRASA con «reventar un brasero». Los 45-90 s son de golpear
  braseros o completar la GALERÍA. Los reventones salen como mucho de 3 a 5,7
  por minuto, y es una cota alta: tres aros de un reventón se llenarían en
  30-60 s o más, y de dos, en 1-2 minutos o más [C].
- LA MANO y POR DEBAJO como piezas: lo medido es una patada desde la boca de la
  calle y la salida normal de la catacumba.
- Las tres dentro a la vez: se midieron de una en una.
- Si alguien que apunta llena los aros mucho antes.
- La caza estaba apagada en todos los registros.

### 3.6 Entre noches: la cripta que despierta

Es la parte incremental. Cuatro cosas no se reinician nunca, y las cuatro se
ven en la sala.

#### 1. La mesa despierta

Es lo que pidió Fátima: «que la mesa vaya evolucionando», que una pieza pase «a
desbloquearse según avanzas la run» y que «se añadan misiones relacionadas con
ese nuevo objeto». La concha gigante de su ejemplo es aquí el SARCÓFAGO.

- **Hay piezas dormidas, y despiertan en mitad de la noche.** Cuando la cera de
  toda tu vida llega al precio de una pieza, la siguiente hora que cumplas la
  despierta: suena la campanada, la losa se aparta, y juegas con ella en ese
  momento. Se queda para siempre.
- **No hay tienda ni menú entre noches.** Lo que has ganado se ve despertar
  jugando.
- **Una cosa por hora.** Si esa hora despierta una criatura, la pieza espera a
  la siguiente.
- **Las piezas que añaden un tiro traen su misión**, que entra en el libro
  (más abajo) al lado de la que tuvieras: el SARCÓFAGO trae la de SEPULTURERO.
  Las que solo ayudan, como la ESTACA, no.

| Pieza | Dormida | Despierta | Estado |
|---|---|---|---|
| **SARCÓFAGO** | Sellado con una losa a ras del brocal | Se abre: es el tiro de 5.000, y trae la misión del don SEPULTURERO | La tapa está modelada [H]. Entra en el paso 7 |
| **ESTACA** entre las palas | No está | Un poste pequeño | Medida [M], más abajo. Entra en el paso 7 |
| **Reja del túnel** | Losa lisa | Ves el cascabel pasar por debajo | Despierta con el ESPECTRO (4.1). Paso 6 |
| **Los nichos** | Vacíos | Uno por criatura, y uno por cada noche que bate un récord | Hay seis vacíos [H]. Paso 7 |
| La pasarela | No está | Un camino alto pegado al muro | Después (4.2) |
| El relicario | No está | Lo capturado, tras un vidrio de ámbar | Después (4.3) |

**Qué despierta primero** [O]. Se recomienda el SARCÓFAGO: sellado las primeras
noches, despierta hacia la cuarta (la segunda, quien apunta fino), y es la
pieza que más cambia el juego. La segunda, la ESTACA. La alternativa es al
revés, y es una pregunta (8.1). Hasta que existan la cera y el libro (paso 7),
el SARCÓFAGO está abierto: las pruebas de los pasos 0 a 6 se hacen con la mesa
de hoy.

**Dormir una pieza no puede ser cerrar un raíl** [M]. Se probó a cerrar, de uno
en uno, los cinco sitios de la mesa: con una reja que rebota, o tapando la
boca en la CATACUMBA y el SARCÓFAGO. Lo que les pasa a los drenajes:

| Cerrado | No apunta | Apunta regular | Apunta fino | Qué pasa |
|---|---|---|---|---|
| SARCÓFAGO | −4 % | +2 % | +43 % | A quien no va a por él no le cambia nada. Para quien apunta fino era su sitio seguro |
| CATACUMBA | +5 % | +17 % | +5 % | Es el camino de vuelta a la pala izquierda |
| CORO | +20 % | +9 % | +67 % | Se lleva media mesa: toda la planta alta |
| TOBOGÁN | −3 % | +17 % | −3 % | La reja devuelve la bola a la calle izquierda |
| GALERÍA | +10 % | +23 % | +37 % | Lo mismo, y peor |

Por eso casi todas las piezas de arriba **se añaden**. De la mesa de hoy solo se
puede tener cerrado el SARCÓFAGO, y con dos avisos. A quien apunta fino le sube
los drenajes mientras está sellado. Y quien no va a por él entra 0,6 veces por
minuto: su despertar se notará poco si su misión no le lleva al CORO.

**Las piezas que alargan la bola pueden dispararse juntas** [M]. A quien no
apunta casi no le suman. A quien apunta regular, la ESTACA y dos rebotes le
quitan la mitad de los drenajes, cuando por separado le quitaban un 12 y un
29 %.

| Pieza | Drenajes: no apunta · apunta regular · apunta fino |
|---|---|
| ESTACA pequeña | −9 · −12 · −12 %. Casi no se distingue del azar, que mueve un 8 % |
| ESTACA grande | Atasca la bola. No |
| Un rebote en la calle derecha | −6 · −24 · −39 % |
| ESTACA y dos rebotes, juntos | −13 % a quien no apunta; **−52 %** a quien apunta regular |

Por eso los salvabolas son de las criaturas, que se cargan y se gastan (3.5), y
no se compran para siempre. De piezas permanentes sobre el desagüe, una como
mucho: la ESTACA pequeña.

Y un aviso sobre las dos piezas de la primera entrega: a quien no apunta casi
no le cambian la noche. Al SARCÓFAGO entra poco y la ESTACA apenas se
distingue del azar. Para él, lo que la cera le da en la primera entrega son
sobre todo las velas de la sala y la misión de SEPULTURERO.

#### 2. La rama de cada criatura

Es lo que pidió Fátima: «rama de habilidades según juegues». Está en 3.5. Se
gana usando a la criatura, no con cera.

#### 3. El libro de misiones

Es lo que pediste tú, Daniel: «misiones, mejoras, desbloqueables». **Cada misión
es la llave de un don o de una criatura.** Te pide hacer una vez, a propósito,
lo que el don pagará después. Así lo roguelike crece con lo que vas sabiendo
hacer.

**Las reglas** [O]:

- **Una misión del libro a la vista cada vez**, en orden fijo. La siguiente
  aparece la noche después de cumplir la anterior. La de una pieza que haya
  despertado va aparte, al lado.
- **Cada una se cumple dentro de una sola noche.** Lo de noches distintas no
  se suma: te pide hacerlo, no esperar a que salga.
- **Si pasan dos noches sin cumplirla, pasa a su versión fácil.** Solo cuentan
  las noches en que cumples al menos la hora 1: así no sirve tirar dos noches
  a propósito.
- **Lo que abre entra desde la noche siguiente**: el don, en el saco; la
  criatura, en la mesa.
- **MECHA y CORREDOR no llevan misión.** Ocupan su sitio en el orden y se
  abren solos, la noche siguiente a cumplir la anterior. Se probó a ponérsela
  [M]. Pedir lo que MECHA paga, que es drenar y seguir, lo cumple más quien no
  apunta que quien apunta fino. Y encadenar cinco raíles, que es lo de
  CORREDOR, lo cumple quien no apunta 74 noches de cada cien, y quien apunta
  fino, ninguna.

| | La misión | Si se atasca | Lo que abre | Noche en que se cumple: no apunta · apunta fino (lo que abre entra a la siguiente) |
|---|---|---|---|---|
| 1 | Toca la campana ocho veces en un minuto y medio | Siete veces | TRES GOLPES | 3 · 1 |
| 2 | Tumba la fila de lápidas tres veces en medio minuto | En un minuto | Despierta la CALAVERA | 6 · 3 |
| 3 | Se abre sola | | MECHA | 7 · 4 |
| 4 | Toca la campana tres veces sin drenar, dos veces en la misma noche | Una vez | TOQUE LIMPIO | 10 · 5 |
| 5 | Completa la CATACUMBA cinco veces en un minuto y medio | Cuatro veces | Despierta el ESPECTRO | 12 · 6 |
| 6 | Toca la campana con el CORO o la CATACUMBA cuatro veces seguidas | Tres veces | A REBATO | 15 · 8 |
| 7 | Se abre sola | | CORREDOR | 16 · 9 |
| 8 | Toca la campana tres veces en veinte segundos | Dos veces en menos de diez segundos, dos veces en la misma noche | RESCOLDO | 18 · 10 |

Fuera del orden, sin bloquear el libro:

- **El SARCÓFAGO** despierta con la cera (más abajo): en la noche 4 de quien no
  apunta y en la 2 de quien apunta fino.
- **SEPULTURERO.** Su misión aparece la noche después de despertar el
  SARCÓFAGO: «Entra dos veces en el SARCÓFAGO entre dos campanadas». Si se
  atasca: dos veces sin drenar. Se cumple en las noches 6 y 3.
- **La NOCHE II** se abre con el primer alba: en la noche 7 de quien no
  apunta, y en la primera de quien apunta fino.

**Cuánto se tarda** [M]. Son 2.000 vidas enteras por piloto, noche a noche,
con la noche de 3.3 y eligiendo los dones al azar. Los pilotos no van a por la
misión: una persona que la lea la cumplirá antes.

| | No apunta | Apunta regular | Apunta fino | Pega al azar |
|---|---|---|---|---|
| Libro entero: noche (y entre cuáles caen ocho vidas de cada diez) | 18 (14 a 23) | 14 (11 a 17) | 10 (8 a 12) | 15 (12 a 19) |
| Horas de juego | 3,0 | 2,3 | 2,2 | 2,9 |
| Sin la versión fácil: noche | 25 | 60, y 39 vidas de cada cien no lo acaban en 80 noches | 10 | 20 |
| Noches con algo nuevo, de las 10 primeras | 6 | 8 | 8 | 7 |
| La racha más larga sin nada nuevo, en la vida mediana | 3 noches | 2 | 1 | 2 |

- **A quien empieza le pasa algo nuevo seis de sus diez primeras noches**, y
  en la mitad de las vidas no pasa más de tres seguidas sin nada (en una de
  cada diez, cinco o más). «Algo nuevo» es un paso del libro, una pieza que
  despierta, SEPULTURERO, la BRASA o el primer alba.
- **La versión fácil no es un adorno.** Sin ella, quien apunta regular se
  atasca en la misión de la CALAVERA: la cumple 2 noches de cada cien, y la
  fácil, 79. Es su punto de mira, no que no pueda; pero a alguien se le va a
  cruzar alguna misión.
- **Cada misión, en su punto del libro**: quien no apunta la cumple entre 19 y
  44 noches de cada cien, y quien apunta fino, entre 67 y 97. La de la
  CALAVERA es la excepción para quien apunta fino: 56 (quien no apunta, 20).
  No hay número que la deje bien para los dos, y la arregla la versión fácil.
- **Tres misiones no miden la mano.** Quien pega al azar cumple la del
  ESPECTRO, la de A REBATO y la de SEPULTURERO más de 90 noches de cada cien.
  Y la del ESPECTRO la cumple siempre quien apunta regular, y 70 noches de
  cada cien quien apunta fino. Con pilotos, son misiones de que la bola pase
  por allí. Se ajustan con vuestras partidas (paso 7).
- **El orden importa.** Con la CALAVERA delante de TRES GOLPES el total es el
  mismo (18 noches), y la CALAVERA se abre en la noche 3 en vez de la 6 y el
  ESPECTRO en la 8 en vez de la 12. Pero el primer alba de quien no apunta se
  va de la noche 7 a la 10: TRES GOLPES es el don que le acerca el alba (3.4).
  Se recomienda TRES GOLPES delante [O], y es una pregunta (8.2).
- **Son números de partida.** Hay unas cinco noches independientes de quien no
  apunta, y cuatro de las seis misiones solo le salen en uno de sus diez
  trozos de registro. Lo sólido es el orden entre pilotos y el tamaño (unas 3
  horas y unas 2), no cada porcentaje. Y el SARCÓFAGO sellado no está en los
  registros: las primeras noches de quien apunta fino serían algo más cortas.

#### 4. La cripta se enciende

**Cada cera que ganas, en toda tu vida, enciende una vela para siempre en la
sala.** La cripta empieza a oscuras y se va llenando de llamas, fuera del
campo de juego. Es el número que nunca baja, y se ve sin abrir nada. Es
barato: las velas de la sala ya son una sola malla repetida, y las llamas no
llevan luz propia [H]. Por eso mismo no alumbran: lo que se ve crecer son las
llamas, no la luz de la sala. Cuántas caben se cuenta en el paso 7. Quien
apunta fino gana unas 250 de cera en veinte noches [C]; si no caben tantas,
una vela pasa a valer varias de cera.

#### La cera

- **Cada hora da tanta cera como su número**: la hora 1 da 1, la 2 da 2, la 3
  da 3. Una noche que llega a la hora 3 deja 6; ver el alba, 10. Perder
  también paga.
- **Se cobra cuando la vela se apaga.** Salir a mitad de la noche, o cerrar el
  juego, la tira: no da cera ni cuenta para el libro ni para las ramas. Es la
  regla barata [O]. La alternativa es guardar la noche a medias y seguirla al
  volver, pagando un drenaje: cuesta más, y se decide en el paso 7. Si cerrar
  cobrase lo cumplido, volvería la trampa de abajo.
- **Por qué así** [M]. Con una cantidad fija por hora, lo que más cera daba por
  minuto no era jugar: era cumplir las horas baratas y dejar morir la noche.
  Cobrando al cumplir cada hora, hasta 2,3 veces más que jugarla entera;
  cobrando al apagarse, todavía hasta 1,5. Con la hora n que da n la trampa
  queda en poco, pero no desaparece. Cortar la noche y apagar la vela drenando
  a propósito da hasta un 12 % más de cera por minuto a quien no apunta y
  hasta un 17 % a quien apunta fino, contando ya el minuto y medio que se pasa
  dejando caer la bola. En sus primeras noches, lo que más le renta a quien
  apunta fino es cortar al ver el alba. Hay un dial medido: que las horas den
  1, 2, 3, 4, 7, 10 y 17 de cera lo baja al 12 %, a cambio de que quien apunta
  fino avance 3,3 veces más deprisa que quien no apunta, en vez de 2,8.
- **Cuánta sale** [M]. Quien no apunta se lleva unas 4 por noche con los dones
  de salida y 5 con los trece; quien apunta fino, 10 y 14. Quien juega mejor
  saca entre dos y tres veces más por noche, y unas dos veces más por hora de
  juego.
- **Lo que rebosa de la vela llena no es cera.** Medido: a quien apunta fino
  le rebosa 35 veces más que a quien no apunta. Sería un premio para quien ya
  va sobrado.
- La sala como sitio al que ir, con dos teclas, viene después.

**Lo que cuesta cada pieza** [M]. El SARCÓFAGO, 7 de cera de toda la vida:
despierta en la noche 4 de quien no apunta (en la 3 o la 4, ocho vidas de cada
diez) y en la 2 de quien apunta fino. Entre 7 y 9 sale la misma noche; con 12,
la 4 o la 5. La ESTACA, 30: hacia la noche 8 o 9, y la 4 de quien apunta fino.
Para lo que venga después:

| Cera de toda la vida | No apunta: noche en que la tiene | Apunta fino: noche en que la tiene |
|---|---|---|
| 25 | 6 o 7 | 2 o 3 |
| 60 | de la 13 a la 15 | de la 5 a la 7 |
| 100 | de la 21 a la 25 | de la 8 a la 11 |
| 250 | de la 50 a la 61 | de la 18 a la 26 |

La tabla es para poner precio a lo que venga después: una pieza de ese precio
despierta la noche siguiente a la que dice. Va de los trece dones abiertos (la
cifra baja) a solo los seis de salida (la alta), y está medida en la NOCHE I:
en una NOCHE que apriete sale menos cera (más abajo). Un aviso: con las dos
piezas de la primera entrega despiertas, **la cera se queda sin nada que
despertar hacia la noche 9 de quien no apunta y hacia la 4 de quien apunta
fino**, y de ahí en adelante solo enciende velas. Es el sitio natural de lo
que se añada: la pasarela, el relicario y más nichos (4.2 y 4.3).

#### Las NOCHES

Ver el alba abre la **NOCHE II**, que es más difícil. La idea de partida era
que en cada NOCHE el alba estuviera una hora más lejos. Medido, eso da para
tres NOCHES y no para diez [M]: cada hora cuesta un 60 % más que la anterior, y
la hora 8 no la cumple nadie. Con los trece dones, noches de cada cien que
verían cada alba:

| | NOCHE I (hora 4) | II (hora 5) | III (hora 6) | IV (hora 7) |
|---|---|---|---|---|
| No apunta, elige al azar | 12 | 0 | 0 | 0 |
| No apunta, elige bien | 59 | 4 | 0 | 0 |
| Apunta fino, elige al azar | 90 | 72 | 17 | 2 |
| Apunta fino, elige bien | 95 | 90 | 58 | 4 |

Una hora más es un escalón muy alto: quien acaba de ver su primer alba pasa de
verla 59 noches de cada cien a 4. Por eso se midieron también tres **reglas
que aprietan** sin mover el alba de la hora 4, cada una por separado:

| Regla | No apunta, elige bien | Apunta fino, al azar |
|---|---|---|
| Las de hoy | 13,3 min · alba 59 % | 12,8 min · alba 90 % |
| Drenar arranca 10 s en vez de 8 | 11,2 min · 37 % | 11,6 min · 88 % |
| Sin don al empezar | 9,5 min · 6 % | 13,0 min · 82 % |
| La campana pide media entrada más | 13,2 min · 52 % | 12,9 min · 92 % |
| Las tres juntas | 7,4 min · 2 % | 11,3 min · 68 % |

- **«Drenar arranca 10 s» es un escalón suave**, y «sin don al empezar», uno
  duro. Los dos aprietan sobre todo a quien no apunta: con el primero, quien
  apunta fino casi no lo nota (de 90 a 88).
- **«La campana pide más» no sirve**: cuesta más armarla, pero el repique se va
  guardando y el toque sale más gordo.
- **Propuesta** [O]: la NOCHE II es la misma noche con una regla que aprieta, y
  se ve antes de empezar (drenar arranca 10 s). La hora de más llega en la
  III. A quien apunta fino lo que le aprieta es eso, que el alba se aleje: la
  de la hora 5 la ve de 72 a 90 noches de cada cien (de 60 a 87 si además
  drenar arranca 10 s), y la de la hora 6, de 17 a 58 (de 18 a 40). Por eso
  la primera entrega debería llevar la II y la III, que son dos números en un
  fichero. De la IV en adelante no hay recorrido con lo que hay
  hoy: lo tiene que dar lo que no se reinicia (piezas, ramas, criaturas
  nuevas) o que el precio de las horas suba menos en las NOCHES altas. Se
  calibra con el medidor del repo, en el paso 7.
- **La II está medida con trece dones, y quien no apunta llega a ella con
  ocho.** La abre con su primer alba, hacia la noche 7, cuando tiene los seis
  de salida, TRES GOLPES y MECHA. Con esos ocho ve el alba de la NOCHE I 28
  noches de cada cien (3.4); en la II la vería menos, quizá la mitad [O]: no
  está medido. Tampoco lo están MECHA ni la trampa de la cera con la regla de
  la II.
- **La NOCHE se elige al empezar** [O]: quien ha abierto la II puede seguir
  jugando la I. Y una NOCHE alta no paga más por sí sola. Si aprieta, se
  cumplen menos horas y sale menos cera: quien no apunta y elige bien pasa de
  unas 10 por noche a unas 6 [C]. Para que subir compense, la cera de cada
  hora se multiplica por un número por NOCHE, que fija el medidor en el paso
  7. Las dos cosas son una pregunta (8.2).

#### El techo

Una prueba en la batería, que entra con el poder (paso 7): un piloto que no
pulsa las palas, y otro que pega al azar con retraso, con todo despierto y
todas las ramas llenas, no pasan de una hora dada. Si pasan, el poder
permanente está haciendo el trabajo de la mano.

#### Cuánto dura lo nuevo

Con los pilotos, que no buscan nada [M], y las ramas por cuenta [C]:

| | No apunta | Apunta fino |
|---|---|---|
| Despierta el SARCÓFAGO | noche 4 · media hora de juego | noche 2 · media hora |
| Primer alba, y con ella la NOCHE II | noche 7 · 1,2 horas | noche 1 · unos 12 minutos |
| El libro entero | noche 18 · 3 horas | noche 10 · 2,2 horas |
| Las tres ramas llenas | noche 25 · 4,2 horas | noche 17 · 3,7 horas |

La fila de las ramas es una cota baja: supone que cada criatura se caza nada
más despertar.

**Lo que hay que abrir en la primera entrega dura unas cuatro horas** contando
las ramas, y unas tres sin ellas (dos, quien apunta fino). Eso no es lo que se
juega un juego: los roguelikes de bola que funcionan se juegan de 7 a 15 horas
de mediana, y los pinballs de palas, de 3 a 5 [F] (10). No es un defecto de
las reglas, es el tamaño: una mesa, tres criaturas, trece dones y dos piezas.
Lo que lo alarga, de lo más barato a lo más caro:

- **Las NOCHES**, que no piden contenido: hay recorrido para tres.
- **Lo que despierte con la cera** después de la noche 9: la pasarela, el
  relicario y más nichos (4.2 y 4.3).
- **Más dones**: cada uno es una regla y una misión, y el libro crece un paso.
- **Más criaturas**, con el kit (3.5): cada una trae su truco, su rama y su
  misión.

Y un aviso: estas horas son de cosas por abrir, no de ganas de jugar. Eso solo
lo dice la prueba con ocho personas (6).

### 3.7 Las primeras noches

Una regla: **una cosa nueva cada vez. Lo que no se pueda enseñar con luz, sonido
o forma no entra en las tres primeras noches.** Tiene dos excepciones, y las
dos están abajo: el regalo de la hora 1 y el libro de misiones.

- **La vela se enciende con el primer toque de campana.** Cada noche empieza a
  oscuras y sin reloj: lo primero que haces es cargar la campana y tocarla. Ese
  es el toque de ánimas. Si a los 30 s no la has tocado, la vela se enciende
  sola.
- **Primera noche, hora 1**: solo el cascabel, la campana y la vela. No hay
  criaturas ni dones.
- **Al cumplir la hora 1**: el primer don, regalado y sin elegir, y despierta
  la BRASA. La hora 1 de la primera noche la cumple todo el mundo [M]: hacia
  el minuto 2,5 quien no apunta, y hacia el 1,4 quien apunta fino.
  **El regalo es CERERO**: es el que más le alarga la primera noche a quien no
  apunta (de 7,7 a 9,6 minutos), y le dobla las noches que llegan a la hora 3
  (de 12 de cada cien a 26). De los otros cinco, ninguno la mejora: OSARIO,
  YESCA y CUENCO la dejan más o menos igual, y PABILO y, sobre todo, FUELLE
  la empeoran (4 y 0 de cada cien llegan a la hora 3). Son dos cosas nuevas a
  la vez, el don y la BRASA: se acepta porque CERERO no pide hacer nada. Y
  está medido sin la BRASA en la mesa. Si aun así la primera noche sale seca,
  el dial es darlo al empezar: con CERERO desde el saque son 11,8 minutos, y
  70 noches de cada cien llegan a la hora 3. Rompe «la primera hora, solo el
  cascabel, la campana y la vela».
- **Al capturar a la BRASA por primera vez**: se enseña su rama, con tres nudos
  dibujados sobre su brasero y el primero encendido.
- **Desde la segunda noche**: eliges un don al empezar, en el saque.
- **Al acabar cada noche**: la hora a la que llegaste, cuántas ánimas te
  faltaron para la siguiente, la cera, la misión que tienes a la vista y las
  velas nuevas encendiéndose en la sala. Otra noche, en menos de 5 s. La
  misión es lo único de las primeras noches que hay que leer. Va en esa
  pantalla desde la primera noche, porque el calendario del libro está medido
  así; retrasarla a la cuarta lo correría todo unas tres noches [O].
- **Hacia la tercera noche** [M]: la primera misión cumplida abre TRES GOLPES.
- **Hacia la cuarta**: despierta el SARCÓFAGO. La ceremonia dura cinco segundos
  y solo pasa la noche en que algo despierta.
- **Hacia la sexta** se cumple la misión de la CALAVERA, que sale a la mesa la
  noche siguiente; **hacia la séptima**, el primer alba.
- No se habla del alba ni de las NOCHES hasta que alguien llega a la hora 3.
- **Quien ya juega al pinball lo ve todo antes** [M]: quien apunta fino ve el
  alba en su primera noche unas dos veces de cada tres (tres de cada cuatro
  con CERERO de regalo), y abre el libro entero en diez. Para él la primera
  noche no enseña: es la NOCHE I entera. Por eso las NOCHES II y III van en
  la primera entrega (3.6).
- El calendario de 3.6 se midió sin el regalo de la hora 1: con él, las
  primeras noches salen algo mejor de lo que dice.

Después, cuando haya que enseñar a jugar de verdad: **EL ENSAYO**, la misma mesa
sin vela. Marca dónde parar la bola y en qué punto de la pala pegar para cada
tiro, que es lo único que no cambia de una cuna a otra (2.3).

### 3.8 Lo que se ve y lo que se oye

Sin la cáscara no hay paneles: todo va dibujado en la sala (7). Es un riesgo
(10), y estas son las reglas para que se lea.

- **Lo que importa, a la altura de las palas.** La vela y el repique van en los
  muretes de los lados, a la altura de las palas en pantalla, que es donde se
  mira. Hoy los cirios que marcan la carga de la campana están unos 400 px más
  arriba [H]: hay que bajarlos o repartir el sitio. Se decide con una toma fija
  y jugando.
- **Las ánimas de la hora** son una fila de luces junto a la vela. Cuando la
  campana toca, suben. Sin número. Su color [O]: un blanco verdoso, de fuego
  fatuo. El ámbar ya es de los insertos (las luces del suelo) y del cascabel,
  el rojo de la BRASA y el violeta del ESPECTRO.
- **La causa y el efecto, juntos.** Cuando la campana toca, el repique baja de
  la campana a la vela con un trazo que el ojo sigue. Cuando drenas, la vela
  pierde un trozo que se ve caer.
- **Vela baja**: la llama tiembla y la sala se oscurece un punto. La música,
  cuando la haya, se queda en una sola línea.
- **La hora la da la campana**: una campanada en la hora 1, dos en la 2.
- **Las criaturas salen de su sitio**: la BRASA, de un brasero; la CALAVERA, de
  entre las lápidas; el ESPECTRO, de la boca de la catacumba.
- **Cada criatura le cambia el timbre al cascabel**, y bajo tierra el cascabel
  rueda con otro sonido.
- **Nada de voz**, como hasta ahora.
- **Con dos bolas**, la cámara sigue a la más baja. Que no pierda las palas es
  una puerta del paso 5.
- **Los nichos y las velas para siempre** necesitan su toma: desde la cámara de
  juego, hoy el mueble tapa los nichos [H].

## 4. Túneles y alturas: cómo se hacen y cómo quedan

Preguntaste si los túneles quedarían chulos. **Uno sí, y hay una forma concreta
que funciona.** Es un juicio de arte [O], no una medida. Sale de un banco de
pruebas montado sobre la escena real de CRIPTA, con sus luces, sus criaturas y
su cámara de juego: siete variantes y dos rondas. Entre una y otra, un crítico de
arte tumbó media primera ronda y pidió arreglos concretos. Todas las tomas están
sacadas del juego. El repo no se ha tocado.

![La mesa entera desde la cámara de juego, con la reja del túnel en la calle izquierda: el cascabel pasa encendido por debajo y una vena de ascua sube desde la reja](../cascabel-rumbo/pagina/img/tunel_juego.jpg)

![De cerca: la reja con su cerco de sillares, el cascabel encendido en el canal, la brasa y los huesos](../cascabel-rumbo/pagina/img/tunel_cerca.jpg)

![La misma reja sin bola: se ve un canal rojizo con huesos, no un agujero](../cascabel-rumbo/pagina/img/tunel_sin_bola.jpg)

### 4.1 El túnel que funciona: la reja a lo largo de un borde

- **Una rendija en la losa, con reja de hierro y cerco de sillares**, pegada a
  una banda y **en el sentido de la mirada**. Debajo, un canal con un lecho de
  brasa, una calavera y tres huesos.
- **El cascabel pasa encendido** a 0,10 por debajo de la losa, y su luz pinta
  el canal de ámbar. Se le encuentra a la primera en las cuatro tomas de juego.
- **Un rescoldo permanente** en el fondo. Sin bola se ve un canal rojizo, y no
  un hueco negro.
- **Una vena de ascua** tallada en la losa sale del cerco y sube hacia la boca
  por la que el cascabel vuelve. Es roja, no ámbar, para que no se confunda con
  las flechas doradas de los insertos, que son las luces del suelo. De cerca
  se sigue bien. A la distancia de
  juego es un hilo de 2 px: hay que ensancharla y apartarla de la BRASA, que es
  de su mismo color.

![La vena de ascua: un hilo rojo que sale de la reja y sube, alejándose de la pala, hacia la BRASA y la salida de la CATACUMBA](../cascabel-rumbo/pagina/img/tunel_vena.jpg)

Las notas, de 1 a 5. Las de la primera ronda las puso el crítico; las de la
segunda son del propio banco mirando sus capturas, y el crítico ya avisó de que
el banco se puntúa con generosidad.

| Variante | Queda chulo | Se lee | Veredicto |
|---|---|---|---|
| **Reja a lo largo de un borde** | 4 → 5 | 4 → 4 | **Se mete.** Es lo que se enseña |
| Vena de ascua desde la reja | — → 4 | — → 3 | Se mete junto a la reja, más ancha |
| Respiraderos sueltos con vena, por el centro | 2 → 3 | 2 → 2 | No. Salen negros en mitad del campo y la vena queda bajo los raíles |
| Rosetón de vidrio de ámbar | 3 → 4 | 2 → 3 | Como trofeo (4.3), no como túnel |
| La sombra de la bola en alto | 2 → 3 | 2 → 3 | Es un arreglo, no una pieza (4.2) |
| Pasarela alta pegada al muro | 2 → 3 | 3 → 3 | Ahora no (4.2) |
| Sótano jugable bajo un cristal | 2 | 1 | No. Un rectángulo oscuro con grano |

Tres números que salen del banco:

| Qué | Número | Por qué |
|---|---|---|
| Hondura de este túnel | **−0,10** | A −0,05 el canal es tan poco hondo que no parece un túnel |
| Rendija a lo largo | El cascabel se ve hasta −0,36 | La mirada entra por la rendija |
| Rendija de través | A −0,20 solo asoma; a −0,36 desaparece | El canto de la losa tapa la bola |

Lo que NO funciona, para no volver a probarlo:

| Variante | Qué pasa |
|---|---|
| Lamparillas en cadena sobre la losa, sin enseñar la bola | A la distancia de juego son monedas de 4 px, y se confunden con los insertos |
| Ventana de vidrio para seguir la bola | La bola bajo el vidrio es una mota. Vale como relicario, no como túnel |
| Reja de través en el centro | Parece una rejilla de calefacción, y encima del desagüe le dice al jugador «aquí se cae» |
| Sótano jugable bajo un cristal | Cinco luces más, y choca con «las dos plantas no se comunican por gravedad» |

**Cómo se construye.** El túnel de la CATACUMBA ya existe en la simulación (la
bola entra por una boca y sale por otra). Lo nuevo es esto, y la mitad no es de
dibujo:

- **En la simulación** (`cripta3d/mesa_cripta.gd`): la bola que se cuela entre
  las palas, en vez de drenar, entra en una rampa subterránea nueva que va del
  desagüe a la salida de la CATACUMBA. Hoy el desagüe lo decide
  `sim/mesa.gd` (`_actualizar_estado`), y hay que desviarlo solo cuando el truco
  del ESPECTRO está listo. Es una rampa como las demás: tiene que pasar la
  sonda de rampas, y caerse de ella tiene que ser el mismo suceso que caerse
  de cualquier otra (`Mesa.bola_cayo`), que es un invariante del 2D (7).
- `cripta3d/mundo/suelo_losa.gdshader`: una lista de huecos (`huecos[]`) en
  los que la losa deja de pintarse (`discard`). Pocas líneas, pero es el
  sombreador que más tarda en compilar en la web: se mide antes de publicar
  (10).
- `cripta3d/mundo/suelo.gd`: rellena `huecos[]` desde la mesa.
- `cripta3d/mundo/bola.gd`: hoy la bola deja de dibujarse por debajo de la
  losa. Bajo tierra se dibuja sin halo ni chispas, con su luz encima, **y la
  bola y su luz pasan a una capa de bajo tierra**. Si no, la cámara del reflejo
  la pinta delante de todo.
- `cripta3d/mundo_cripta.gd`: esa capa se les quita a todas las luces del
  juego. Sin eso, las antorchas alumbran el canal a través del suelo y todo
  sale gris. Y `H_TUNEL` (−0,36) es de todos los túneles: el −0,10 es solo para
  este.
- Un módulo nuevo con el cerco, la reja, la garganta y el lecho de brasa. Cero
  luces nuevas para la bola (alumbra la suya); una roja y corta para el
  rescoldo.

Dos cosas sin resolver, que son de diseño y no de arte:

- **El trayecto está sin dibujar.** El banco puso la reja en la calle
  izquierda, y el truco del ESPECTRO recoge la bola en el centro. Falta decidir
  por dónde va el canal del desagüe a la reja y de la reja a la salida.
- **La salida tiene que verse junto a la pala.** Si el túnel es bueno para el
  jugador, tiene que saber dónde va a aparecer el cascabel antes de que
  aparezca. La vena de ascua es para eso, y a 2 px no llega.

Una avería sin cerrar que deja el banco: **en mitad del campo, una pieza nueva
puede salir negra.** Los respiraderos del centro salieron negros en seis
lanzadas, y no es el material, ni la capa, ni el tamaño de la malla, ni el
número de luces; el mismo cerco y la misma reja, junto a la banda, salen bien.
Antes de llevar nada al centro de la mesa hay que poner una caja blanca en ese
sitio y mirar si le llega luz. Es otra razón para que el túnel vaya pegado a un
borde.

**Para qué sirve en el juego.** Es el truco del ESPECTRO (3.5): el cascabel que
se cuela entre las palas no se pierde. Baja, se le ve pasar bajo la reja y sale
por la CATACUMBA, encima de la pala izquierda. El desagüe se convierte en la
boca de un túnel que se ve. Antes de que el ESPECTRO despierte, ahí hay una losa
lisa.

### 4.2 Las alturas

![La pasarela de roble con barandilla de latón, pegada al muro, con el cascabel encima](../cascabel-rumbo/pagina/img/adarve.jpg)

Hablasteis de «alturas más altas en la mesa». Lo que dice el banco:

- **La altura que funciona ya está en la mesa: el coro.** Desde la cámara de
  juego se distinguen tres niveles (la losa, el coro y una pasarela a 0,70),
  pero el tercero dice poco: una franja oscura arriba a la izquierda.
- **Lo alto, pegado a un muro. Nunca en el centro.** La cámara mira casi de
  frente desde el pie de la mesa. Una pasarela que cruce el campo tapa una
  franja de 24 px justo delante de las lápidas. Una tribuna maciza de 85×70 px
  junto a la rosa de los vientos tapaba media rosa y el carril de dentro
  derecho, y parecía un cajón de embalaje. Se probó y no se enseña.
- **La pasarela pegada al muro queda bien de cerca**: roble oscuro, barandilla
  de latón, pilares de sillar. Tapa un 0,3 % del cuadro y ninguna diana. Pero
  cuesta como una pieza de mesa (plataforma, rampa de subida, cámara) y **hoy no
  tiene un tiro que la pida.** Una pasarela sin motivo de juego es un adorno
  caro. Queda para cuando haga falta un sitio alto que jugar (5).
- **La sombra de la bola en alto es un arreglo pequeño y vale la pena.** La
  sombra ya se pone a la altura del suelo que pisa la bola, si ese suelo es una
  plataforma de la mesa; lo que pasaba es que se pintaba casi entera debajo de
  la bola y no se veía. Más ancha, corrida hacia el jugador y recortada en el
  canto, la bola se apoya en las tablas en vez de flotar. Una tarde de trabajo.

### 4.3 El relicario

![El rosetón de ámbar: la CALAVERA entera tras el vidrio, con el cascabel pasando por debajo](../cascabel-rumbo/pagina/img/relicario.jpg)

La ventana de vidrio no sirve para seguir la bola, pero como **relicario** es la
idea con más carácter del banco: un rosetón de piedra y plomo en la losa, con el
vidrio de color miel, y dentro lo que has capturado. En la toma está la CALAVERA
del juego tal cual, a escala 0,6. De cerca es un relicario; a la distancia de
juego, un medallón de unos 50 px. Es adorno y trofeo, de la familia de los
nichos. Los nichos entran en el paso 7 (3.6); el relicario, después de la
primera entrega. Dos avisos: el orden de las transparencias (el
halo, las chispas y el ESPECTRO tienen que pintarse por encima del vidrio) y que
el grano del vidrio puede hervir a la resolución de la web.

## 5. Catálogo de ideas

Todas las ideas que han salido, las vuestras y las nuevas, con lo que se hace
con cada una. **ENTRA** es la primera entrega, y dice en qué paso del plan (6).
**DESPUÉS** lleva su motivo. **NO**, también.

### Lo que pedisteis y dónde está

| Lo que pedisteis | Dónde |
|---|---|
| Adictivo, como Peglin: acumular y descargar | 3.2: el repique y la campana |
| Roguelike: builds que se disparan | 3.4: los dones, con los tríos medidos |
| Incremental: poder permanente, coleccionar y completar | 3.6: la cripta que despierta, la rama, las velas |
| Misiones, mejoras, desbloqueables | 3.6: el libro de misiones, de una en una |
| Monstruos capturables que tocan la mecánica | 3.5: su tiro, su hambre y su truco |
| Si es viable modelar más monstruos | 3.5: sí, por código. Antes, que sirvan los tres que hay |
| La bola de cascabel | Ya lo es [H]. Ahora suena y cambia con quien lleva dentro (3.5 y 3.8) |
| Túneles: cómo se hacen y si quedan chulos | 4, con imágenes sacadas del juego |
| Alturas más altas | 4.2: de momento, solo el coro. La pasarela, cuando tenga un tiro que la pida |
| Que la mesa evolucione y traiga misiones (Fátima) | 3.6: las piezas despiertan en mitad de la noche |
| Empezar sin monstruo, captura bloqueada, rama de habilidades (Fátima) | 3.5 y 3.7 |
| Un solo cascabel (Fátima) | No hay Preparación ni bolsa de cascabeles (7) |
| Frenético (Fátima) | Se mide en el paso 0 (6). Hay una tensión que conviene saber: el diseño invita a parar la bola para elegir tiro, y es una pregunta (8.2) |
| Noches de 10-20 minutos, o sin final fijo | 3.3: las dos cosas. Un final que se gana, el alba, y seguir después hasta que la vela se apague. Con pilotos, la noche típica sale de 9 a 15 minutos: algo por debajo de lo que dijiste |
| Escritorio y web de escaparate | 6, al final |
| «Primero que enganche» | 6: pasos con puerta, y una prueba pequeña antes de construir la capa de entre noches |
| Ideas que se puedan desarrollar de verdad | Cada una dice con qué ficheros se hace y lo que cuesta (4 y 6) |

### Las que ya teníais

| Idea | Estado | Motivo |
|---|---|---|
| Monstruos capturables que tocan la mecánica | ENTRA: la BRASA en el paso 5, las otras dos en el 6 | Es lo que se ve y se colecciona; lo que más pesa son los dones (3.5) |
| Una bola que es un cascabel | ENTRA: ya está | Ya lo es en CRIPTA [H]: ranura, remaches y brillo del color de quien va dentro |
| Túneles que se vean | ENTRA en el paso 6, después de la primera prueba | 4, con imágenes |
| Alturas más altas | DESPUÉS | De momento, solo el coro. Lo alto va pegado a un muro, nunca en el centro (4.2) |
| La mesa que evoluciona y trae misiones (Fátima) | ENTRA en el paso 7, con dos piezas | El SARCÓFAGO y la ESTACA; la reja del túnel despierta con el ESPECTRO (3.6) |
| Empezar sin monstruo; captura bloqueada hasta X (Fátima) | ENTRA: sin monstruo, en el paso 5; la captura bloqueada, en el 7 | La primera hora de la primera noche no hay criatura. La CALAVERA y el ESPECTRO piden su misión (3.5) |
| Rama de habilidades por criatura (Fátima) | ENTRA en los pasos 5 a 7 | El nudo 1 con cada criatura; LA LLAMA SALTA en el paso 5; el resto en el paso 7 |
| «Una llama que explota al darle a un búmper» y «que el fuego dure más» (Fátima) | ENTRA: la primera en el paso 5, la segunda en el 7 | Son los nudos 2 y 3 de la BRASA |
| Nueve cascabeles y cuatro palas de Preparación | NO | Fátima: «cambiar de cascabel es MUY inútil» |
| Combate con enemigo, vida y reloj | NO | Probado con gente en el 2D: no daba razón para jugar |
| Reliquias como bolsa de porcentajes | NO | «Un modificador no es una mecánica». Los dones son reglas con suceso |
| Incremental puro, de los que crecen solos | NO como columna, y es una pregunta (8.1) | Los que funcionan viven en dos pantallas y duran de tres a cinco horas (9). Aquí lo incremental es lo que no se reinicia y se ve en la sala |

### Las del dossier

El dossier de la investigación numeró veintiocho ideas, de la I-01 a la I-28.

| Idea | Estado | Motivo |
|---|---|---|
| I-01 La tirada: cobrar al volver a la pala | NO como unidad | Medido: 1,4 s y un golpe. Su cobro en la pala, con umbral, es el segundo motor del interruptor (3.2) |
| I-02 La pala cobra, la campana multiplica | NO | La campana no multiplica en ningún motor: el multiplicador premiaba no apuntar (2.2) |
| I-03 Cargar y cobrar en una boca | NO | Medido: del 45 al 73 % de las bolas no cobra nunca |
| I-04 Bolsa de cascabeles | NO | Una cola de bolas no se lee en 3 s, y es cambiar de cascabel |
| I-05 Efecto de pasajera por sucesos | ENTRA, cambiada, en los pasos 5 y 6 | El truco cambia lo que la bola puede hacer; no «paga otra vez» |
| I-06 Zócalos vivos en la mesa | DESPUÉS | Los cuerpos solo saben leer el estado de la caza: pide un estado nuevo en tres cuerpos |
| I-07 Evocar: cargar con su tiro y soltar | ENTRA en los pasos 5 y 6 | Es el hambre de tres aros y el truco |
| I-08 Primero enemiga, luego tuya | DESPUÉS | Con un jefe del alba, que se captura a la segunda victoria |
| I-09 Madurar y fundir | Madurar ENTRA: es la rama. Fundir, DESPUÉS [O] | Fundir pide al menos seis criaturas |
| I-10 Aquelarre: multibola con una criatura por bola | DESPUÉS | Como fiesta del alba; pide tres capturas en una noche |
| I-11 Las mejoras son piezas que se ven | ENTRA en el paso 7 | La cripta que despierta (3.6) |
| I-12 La noche | ENTRA en el paso 3 | Con horas que no duran un tiempo fijo (3.3) |
| I-13 La vela, reloj y vida a la vez | ENTRA en el paso 3 | Es el centro de la propuesta (3.3) |
| I-14 La cripta que crece: la sala como sitio al que ir | ENTRA por partes, en el paso 7 | Primero sin tienda: las piezas despiertan dentro de la noche. La sala con dos teclas, después |
| I-15 Elegir entre tres sin menú | ENTRA en el paso 4 | A tiros (3.4) |
| I-16 Mesa que evoluciona | ENTRA con dos piezas, en el paso 7 | 3.6 |
| I-17 Túneles que se ven | ENTRA en el paso 6 | 4 |
| I-18 Sótano jugable y campanario en espiral | Sótano, NO. Torre, DESPUÉS | El sótano bajo un cristal no se lee, y choca con «las dos plantas no se comunican por gravedad» (4.1). La torre, cuando haga falta un tiro alto |
| I-19 Rejilla de tres por tres cascabeles | NO por ahora | Con tres criaturas está vacía. Su papel lo hacen los nichos |
| I-20 Altar del sarcófago: comprar lo que parpadea | DESPUÉS | Quien no apunta entra en el SARCÓFAGO 0,6 veces por minuto: una tienda ahí sería solo para quien apunta |
| I-21 La fila del jefe | DESPUÉS | Con el alba como jefe |
| I-22 La cripta de la semana | DESPUÉS, y decidid (8.1) | Es barata (una semilla), pero PROPÓSITO decía «nada de misiones diarias» |
| I-23 La calavera de tu derrota | ENTRA la mitad, en el paso 7 | Cada noche que bate un récord deja su calavera en un nicho, con la hora alcanzada. Que vuelva como ánima capturable, después |
| I-24 Rayos X del sepulturero | NO hace falta | Si el túnel se ve por la reja, sobra |
| I-25 Refundir la campana: prestigio | DESPUÉS | No tiene sentido hasta que haya un techo que alcanzar |
| I-26 Horas canónicas | ENTRA sin nombres, en el paso 3 | Hora 1, hora 2. Los nombres antiguos no se ordenan solos en la cabeza |
| I-27 Cascabeles de material | Solo aspecto y timbre | Con regla propia sería otra vez cambiar de cascabel |
| I-28 Telemetría y medidor de cadencia | ENTRA en el paso 0 | Es el paso 0, con la cadencia dentro: ningún hueco de más de 10 s entre dos sucesos que pagan |

### Las de las cinco propuestas

Lo que merecía la pena salvar de las propuestas que no se han elegido (9).

| Idea | Estado | Motivo |
|---|---|---|
| Autotest del poder (A2): un piloto que juega mal, con todo comprado, no pasa de una hora dada | ENTRA con el poder, en el paso 7 | Es la única barrera contra el poder que trivializa (3.6) |
| La CALAVERA colecciona huesos (A3): su espinazo crece | ENTRA con su rama, en el paso 7 | Es coleccionar que se ve, y es su carácter |
| Rama con dos caminos por criatura, y poder desaprender (A3) | DESPUÉS | La rama de la primera entrega es una línea de tres nudos. Elegir camino tiene sentido cuando la línea ya enganche |
| Perder también paga (A4) | ENTRA en el paso 7 | Cada hora cumplida da cera cuando la vela se apaga, hayas visto el alba o no (3.6) |
| Elegir por CUÁNDO sueltas el saque (A4) | NO por ahora | Hoy el saque es automático y sale siempre igual: 1,8 s. El don del principio de la noche se elige con las palas (3.4). Si el saque pesa (es del 10 al 15 % del tiempo), esta es la primera idea para darle algo que hacer |
| Combos con nombre (A4): TOBOGÁN, CORO y TOBOGÁN sin parar | NO | Los raíles no se pueden apuntar a voluntad (2.3): a quien no apunta le saldrían por azar. Y son palabras que aprender |
| «Menos del 5 % del tiempo sin bola en juego» (A4) | ENTRA como criterio, sin contar el saque | 6 |
| La noche dura más que la anterior (A5) | ENTRA como puerta del paso 7 | Es como se siente lo incremental. Hoy no se cumple en cada paso: hay un bache (3.4) |
| BARRIDA: el golpe que rompe el juego (A5) | DESPUÉS | Como suceso del alba |
| El silencio de 3-4 s tras drenar (A5) | NO | Choca con «frenético» y con una vela que arde |
| Diana encendida con crítico (A1) | DESPUÉS | Como don |

### Las que salen de esta propuesta

| Idea | Estado | Dónde | ¿Ya estaba? |
|---|---|---|---|
| La vela que es reloj y vida, con horas que no duran un tiempo fijo | ENTRA en el paso 3 | 3.3 | La vela, sí (I-13). Las horas sin duración fija, no |
| La campana que se arma, y otro tiro que la toca | A PRUEBA en el paso 2, contra otros dos motores. Si se queda, de ella cuelgan la vela y los dones | 3.2 | La campana está en CRIPTA; armarla y tocarla con otro tiro, no |
| EL PRESAGIO: cada noche, un raíl distinto toca la campana doble | A PRUEBA en el paso 2 | 3.2 | No |
| Las misiones son las llaves, de una en una y con ayuda | ENTRA en el paso 7 | 3.6 | No |
| SE PARTE se suelta con un tiro, como la campana armada | ENTRA en el paso 5 | 3.5 | No |
| LA MANO recoge el cascabel de la calle y lo deja en el carril de su pala | ENTRA en el paso 6 | 3.5 | No |
| El ESPECTRO convierte el desagüe en la boca de un túnel que se ve | ENTRA en el paso 6 | 3.5 y 4 | No |
| Las piezas despiertan en mitad de la noche, con la campanada de una hora | ENTRA en el paso 7 | 3.6 | No |
| La cripta se enciende: una vela para siempre por cada cera ganada en toda tu vida | ENTRA en el paso 7 | 3.6 | No |
| La hora n da n de cera, y se cobra al apagarse la vela | ENTRA en el paso 7 | 3.6 | No: salió de medir la trampa de abandonar |
| Las NOCHES: cada una añade una regla que aprieta o una hora más | La II y la III ENTRAN en el paso 7. El resto, DESPUÉS: medido, dan para tres | 3.6 | No |
| El alba como fiesta y como apuesta | DESPUÉS | 3.3 | No |
| La sombra de la bola en alto, más ancha y corrida hacia el jugador | ENTRA en el paso 6, con el túnel | 4.2 | No: salió del banco de túneles |
| El relicario de ámbar con lo capturado | DESPUÉS | 4.3 | No: salió del banco de túneles |
| EL ENSAYO: la mesa sin vela, para aprender a acunar y a apuntar | DESPUÉS | 3.7 | No |
| El eco de tu mejor noche: una marca en la vela a la altura de tu récord | DESPUÉS | — | No |
| Retirarse con lo ganado | NO, salvo que retirarse cueste algo: medido, es la trampa de abandonar | 3.3 | Sí: informe de lo que engancha |
| Otra sala de la misma cripta como segunda mesa | DESPUÉS | 9 | Sí: era una pregunta del dossier |
| LA COMPAÑA como aviso de vela baja y como jefe del alba | DESPUÉS | 3.3 | Sí: informe de la premisa |
| La web de escaparate es una noche corta | DESPUÉS | 6 | Sí: informe de plataforma |

## 6. La primera entrega, por pasos con puerta

Tres reglas:

- **Cada paso acaba en algo que se juega o se mide**, y en una condición escrita
  para seguir o cortar.
- **Lo primero que se enseña fuera es pequeño**: tres personas, antes de
  construir la capa de entre noches. Si ninguna pide otra noche, se para ahí.
- **Un fichero, un escritor.** `cripta_3d.gd`, `mundo_cripta.gd`,
  `mesa_cripta.gd` y `caza.gd` los toca casi todo: cada uno tiene dueño fijo en
  cada tanda.

Una **tanda** es un encargo de trabajo de principio a fin: construir una pieza,
o criticarla. Las críticas cuentan como tandas propias. Los costes son
estimaciones [C] sobre lo que costó CRIPTA: 37.225 líneas en unas 50 tandas.
Eso son unas 745 líneas por tanda, porque casi todo era arte hecho en
paralelo; para reglas con calibración se supone menos, de 300 a 430 [O].

| # | Paso | Qué se construye | Líneas · tandas | Puerta |
|---|---|---|---|---|
| 0 | **Manos y telemetría** | `cripta3d/telemetria.gd`, con los mismos sucesos que usó la medida: vida de cada bola, por dónde se va, tiempo con la bola acunada, tiros desde la cuna, raíles, campana, cadencia, y si está puesto el piloto. Se lanza desde el editor. Jugáis 20 min cada uno, y una prueba de tres veces 5 min de cada forma, alternando: apuntando, y aporreando sin mirar | 170-400 · 1-1,5 | La tabla de abajo |
| 1 | **Separar de ÓRBITA y sacar las reglas** | **En una frase:** se separa el código de CRIPTA del de la otra mesa de prueba y se sacan las reglas a ficheros que se prueban solos; no cambia nada de lo que se juega. En detalle: copiar (no mover) lo que CRIPTA hereda de ÓRBITA: `mesa_orbita` → `cripta3d/nucleo/mesa_base.gd`, `caza_orbita` → `cripta3d/caza/caza.gd`, `criatura.gd`. Las reglas como lógica pura: `reglas.gd`, `campana.gd` (la campana sale entera de `sim/`) y `contador.gd`, que cuenta tiros por clave y servirá a misiones y ramas. `tests/prueba_cripta.gd` con doce pruebas, y su línea en la integración continua. El arreglo del poste que patea (2.3), con la sonda de cuna antes y después. La lista de lo que se lleva y lo que se tira del 2D (7) | 650-1.100 · 2-3 | Las sondas imprimen lo mismo antes y después, salvo el poste. La gira de tomas no cambia. Las dos baterías en verde |
| 2 | **El motor, con interruptor** | Los tres motores de 3.2 y, dentro de la campana nueva, la rueda o el PRESAGIO. El repique a la vista. Sonido de campana y de tintineo | 600-1.100 · 2-2,5 | Jugáis 10 min cada motor. **Se queda UNO y el interruptor se borra.** Si no es la campana nueva, se corta aquí, y la vela, los dones y las misiones se rediseñan y se vuelven a medir antes del paso 3 (3.2) |
| 3 | **La noche** | `noche.gd`: vela, horas, ánimas, final y pantalla de fin, y otra noche en menos de 5 s. `tests/medir_noche.gd`, con los pilotos dentro del repo. La vela dibujada en la mesa. Guardado con ruta propia, versión de esquema y contador de noches | 1.000-1.700 · 3-4 | Todavía no hay dones, así que se prueba con las horas un 20 % más caras cada una, y no un 60 %. El medidor da con los pilotos lo mismo que la medida de fuera: quien no apunta juega unos 8,6 minutos y cumple dos horas; quien apunta fino, 14,7 y seis (3.3). Ninguna noche pasa de 50 minutos. Tres noches cada uno: «¿en qué momento te pusiste nervioso?» |
| 4 | **Los dones** | La elección a tiros, los exvotos, los seis dones de salida y tres más, que van abiertos hasta que exista el libro de misiones: A REBATO y TOQUE LIMPIO, que premian la mano, y TRES GOLPES, que es el que dispara las builds | 900-1.300 · 2,5-3 | Lo que hace cada don se entiende por lo que se ve y se oye, sin leer nada: lo juzgáis vosotros y lo confirma la prueba pequeña. El medidor confirma que ninguno es inútil ni rompe, y que con los nueve la noche de quien no apunta no es más corta que con los seis de salida |
| 5 | **La BRASA** | La captura se queda (hoy la caza la devuelve a los 4,5 s). Bloqueada hasta cumplir la primera hora. Los tres aros. SE PARTE: partir la bola de verdad y saber qué bola va a qué pala. Un remache por criatura. La rama a la vista y su nudo 2 | 1.050-2.000 · 3-3,5 | Lo que hace la BRASA se entiende sin leer nada. Al menos un truco por noche con quien no apunta. Con dos bolas, las palas están en plano en todos los fotogramas de una toma fija |
| — | **Prueba pequeña: tres personas de fuera** | Modo prueba: fuera las teclas de andamio (R da bola gratis, T pone el piloto), y una pausa y una salida mínimas | 200-400 · 1 | Criterios de abajo |
| 6 | **CALAVERA y ESPECTRO, y el túnel que se ve** | LA MANO, POR DEBAJO, la reja del túnel con el cascabel encendido (4.1) y el sonido bajo tierra. Y el arreglo de la sombra de la bola en alto (4.2) | 1.500-2.600 · 4-6 | Cada pieza con física pasa su sonda, de una en una. Cada truco se lee sin texto |
| 7 | **La cripta que despierta** | La cera. El SARCÓFAGO sellado y la ESTACA. Las velas para siempre, contando cuántas caben. Los nichos de récord, con su toma fija. El libro de misiones y los dones que abre. El resto de la rama y la cola de la CALAVERA. Las NOCHES II y III. Qué pasa al salir a mitad de una noche. La prueba del techo y la del bache | 1.800-3.000 · 5-7 | La quinta noche llega más lejos que la primera. En ningún punto del libro la noche de quien no apunta queda más de un minuto por debajo de la mejor anterior (3.4). El piloto del techo no pasa de su hora (3.6) |
| 8 | **Para dar fuera** | **En una frase:** lo que le falta a CRIPTA para ser un programa que se le puede dar a alguien. En detalle: preset de Windows (hoy solo hay web), escena de arranque propia, salida y pausa de verdad, calidad gráfica que se ajusta sola al equipo también en escritorio, lo que falte de sonido | 500-1.000 · 2-3 | Arranca y va fluido en dos equipos que no sean los vuestros |
| — | **Prueba con ocho personas** | | | Criterios de abajo |

**Hasta la prueba pequeña: de 4.600 a 8.000 líneas y de 15 a 19 tandas. Todo:
de 8.400 a 14.600 líneas y de 26 a 35 tandas.** Para situarlo [C]: la primera
entrega entera es entre la mitad y siete décimas de las tandas que costó
CRIPTA (en líneas, entre algo menos de un cuarto y dos quintos), y hasta la
prueba pequeña,
un tercio. Si cada tanda gasta lo que las de CRIPTA, son de 8 a 13 millones de
tokens. CRIPTA se hizo en dos días de reloj porque iba en paralelo; aquí el
calendario lo marcan vuestras pruebas, no las tandas. El primer borrador no
ponía precio; al contarlo salió entre el doble y el triple de lo que parecía.

Fuera de esa cuenta quedan: la web de escaparate (la noche corta son 200-400
líneas y una tanda, más arreglar la carga), la música, las NOCHES más allá de la
III, EL ENSAYO, LA COMPAÑA y el mando.

**Si queréis una señal de fuera antes**, la noche sola (pasos 0 a 3: de 8 a 11
tandas, o de 9 a 12 con el modo prueba) se puede enseñar a dos o tres personas.
Mide si hay nervios. No mide si engancha, porque todavía no hay nada que elegir
ni que capturar.

**Con medio presupuesto**: lo que hay hasta la prueba pequeña (pasos 0 a 5 y el
modo prueba). Se pierden el túnel, dos criaturas y toda la capa de entre
noches. La prueba mide entonces si el bucle y una criatura enganchan, no si
alguien vuelve otro día.

### La puerta del paso 0

Es el paso que puede parar todo lo demás, y casi no construye nada.

| Se mira | Si sale esto | Se hace esto |
|---|---|---|
| ¿Alguien dice «no veo la bola»? | Una sola vez | Se arregla la luz antes de nada |
| Vida de la bola de una persona (mediana) | Menos de 8 s | Se recalibra la vela antes del paso 3 |
| Drenajes por minuto, y repique por minuto | Menos de 3,7 drenajes por minuto (el piloto que no apunta, 4,7), o más de vez y cuarto del repique de ese piloto [O] | Se repite la medida de la noche con vuestros números y se sube el precio de las horas o lo que cuesta drenar (3.3) |
| Aporreando sin mirar, frente a apuntando (cada persona consigo misma) | Aporrear saca más del 70 % de lo que saca apuntando | **Se para el rumbo y se rediseña la mesa.** Ningún sistema de encima lo arregla. Si el resultado cae cerca del umbral, entre el 60 y el 80 %, no se decide con esa prueba: se repite, y se decide con las dos juntas |
| Cada cuánto toca la campana una persona | Menos de una vez cada 30 s | El ciclo de la campana no sirve de unidad: se revisa el motor antes del paso 2 |
| Tiempo con la bola acunada | Más del 20 % | Se os pregunta si la vela debe arder a la mitad con la bola acunada (8.2). Roza un invariante del 2D: mantener la pala no hace nada más (7) |
| Lo que saca quien acuna, frente a quien no | Acunar no alarga la bola ni da más | La mesa no paga acunar. Se decide si se le paga (8.1) antes del paso 3 |
| Frenético: el hueco entre dos sucesos que pagan | Algún hueco de más de 10 s | Se mira dónde se para el juego. Con pilotos: medio segundo de mediana y 7 s como mucho. La campana no entra en esta cuenta: toca cada 17-21 s por diseño |

Con los pilotos, la puerta de aporrear está en el filo [M]: pegar al azar saca
el 98 % de lo que saca apuntar regular, y el 63 % de lo que saca apuntar fino.
Por eso la prueba se hace tres veces de cada forma y tiene una franja de duda:
con una sola partida de 5 minutos decidiría la suerte de la bola. Con
personas, cada una se compara consigo misma: lo que saca aporreando frente a
lo que saca apuntando.

### Criterios de las pruebas con gente

Prueba pequeña (tres personas, hasta tres noches cada una):

- **SÍ**: dos de tres empiezan una tercera noche sin que se lo pidas y juegan
  más de 25 minutos; y dos de tres cuentan qué hacía la BRASA sin decir «daba
  más puntos».
- **Dudoso**: lo hace uno de tres. Se prueba con tres personas más antes de
  decidir.
- **NO**: ninguno pide otra, o los tres hablan de números y no de lo que
  pasaba. **Se para.**
- Lo que esta prueba no mide: si alguien vuelve otro día.
- **Por qué lleva nueve dones, con TRES GOLPES** [M]. En la prueba pequeña no
  hay nada entre noches: ni cera, ni libro, ni piezas. Con ocho dones (sin
  TRES GOLPES), quien no apunta no ve el alba la primera noche y la ve 4 de
  cada cien después, 19 eligiendo bien. Con nueve, la primera noche la ve 3
  de cada cien (14 eligiendo bien), y después 25 y 62. Está medido sin el
  regalo de la hora 1. Es más blanda que el juego con los trece dones, donde
  son 12 y 59, y mucho más que sus primeras noches, donde son 1 y 6. Se
  propone así a propósito [O]: la prueba que puede parar el rumbo tiene que
  enseñar el bucle en su mejor versión, y si ni así piden otra noche, la
  respuesta es clara. Lo secas que sean las primeras noches de verdad se
  juzga con la capa de entre noches, en el paso 7.
- **TRES GOLPES, a la vista.** Con nueve dones, el alba de quien no apunta
  depende de si coge TRES GOLPES: 55 noches de cada cien frente a 2 (3.4). En
  la prueba va en la primera terna de cada noche; o, como poco, la telemetría
  apunta si salió.

Prueba con ocho:

- **SÍ**: seis de ocho empiezan una tercera noche sin pedírselo; seis de ocho
  cuentan lo que hacía su criatura; cuatro de ocho vuelven a abrirlo otro día;
  la quinta noche llega más lejos que la primera; menos del 5 % del tiempo sin
  bola en juego, sin contar el saque; nadie dice «no veo la bola».
- **Dudoso**: repiten cuatro o cinco de ocho. Se mira qué paró a los demás
  antes de seguir.
- **NO**: tres o menos repiten; quien no juega al pinball pierde su tercera
  noche en menos de 3 minutos; más de un tercio de las horas las cumple la mesa
  sola (la telemetría separa el golpe apuntado del que sale del racimo); la
  mitad describe los dones como porcentajes.

### Lo que falta y nadie había contado [H]

Sale de leer el código de CRIPTA. Cada cosa está ya dentro del coste de su
paso, salvo la música y el mando.

- **Pausa y salida.** CRIPTA solo se cierra con Alt+F4. Añadir una salida rompe
  la prueba que dice que solo `vista_mesa.gd` sale del juego (7).
- **El guardado pisa al del 2D.** Los dos proyectos se llaman «Cascabel» y
  comparten carpeta de usuario y ruta de guardado.
- **No hay sonido de campana**: suena el de una rampa. Y CRIPTA no tiene
  música.
- **No hay ni una prueba de CRIPTA** en la batería, y la integración continua
  solo mira la del 2D.
- **La caza no sabe empezar de cero** ni guardar una captura.
- **Sacar bola desarma hoy la campana**: la regla 7 de 3.2 es un cambio en
  `sim/`.
- **Partir la bola**: hoy la bola extra entra por el carril del saque, y el
  cascabel se tiñe de un solo color.
- **El SARCÓFAGO sellado**: su tapa está modelada pero apoyada en el rincón, y
  el platillo que traga la bola no se puede apagar.
- **Los nichos** quedan tapados por el mueble desde la cámara de juego, y los
  exvotos junto a la campana no se ven con la bola abajo. Por eso van donde van
  (3.4 y 3.6).
- **Las luces**: las llamas de las velas no alumbran, y cada malla admite ocho
  luces como mucho. Las velas para siempre son llamas sin luz propia.
- **La calidad gráfica que se ajusta sola al equipo solo existe en web**, y
  la web arranca con el piloto puesto.
- **El mando**: la entrada lee teclas a pelo. Son 40-80 líneas, y se hacen si
  el juego sale a Steam.

### Plataforma

- **Escritorio primero.** Es lo que dijiste, y es donde CRIPTA va a unos 140
  fotogramas por segundo con sombras, en tu equipo [M].
- **La web es el escaparate**: una sola noche corta que acaba en una tarjeta.
  Hoy tarda 43 s en cargar la primera vez y va sin sombras. Eso se arregla
  cuando haya algo que enseñar, no antes.
- **Se sigue en el renderizador de compatibilidad** hasta que el bucle
  enganche. Godot 4.8 trae ahí los decals, pero no se sube de versión en mitad
  de la primera entrega.
- **Steam**: si acaba ahí, el próximo Next Fest es del 14 al 21 de junio de
  2027 y cada juego va una sola vez. No es una decisión de ahora: dijiste
  «primero que enganche».

## 7. Lo que se reabre de lo decidido en el 2D

Los invariantes del 2D están en `CLAUDE.md`, `PROPÓSITO.md` y `CAZA.md`. No se
reabren sin que lo digáis. Esta es la lista de los que toca la propuesta,
separando lo que ya pediste tú, Daniel, de lo que añade el documento. Está
repasada contra la lista de `CLAUDE.md`, invariante por invariante.

**Lo reabre el propio encargo** (solo falta que lo confirméis):

| Decisión del 2D | Qué pasa |
|---|---|
| El sistema operativo falso, su historia y el pixelart | Caen. El juego se sigue llamando Cascabel |
| Los invariantes de la cáscara: marcos de nueve trozos, escalado por enteros, sin gestor de ventanas, la criatura delante de la cáscara, hojas de fotogramas por catálogo | Caen con ella: no hay cáscara |
| «Los desbloqueos NO dan poder» y «nada de árbol de mejoras permanente» (PROPÓSITO §10) | Poder permanente sí, y con techo: la rama de cada criatura, las piezas que despiertan y los dones que abre el libro. No es poco: abrir los trece lleva el alba de quien no apunta de 1 noche de cada cien a 12. Una prueba de la batería lo vigila (3.6) |
| «La criatura de dentro es solo aspecto» | La criatura cambia lo que la bola puede hacer |

**Lo reabre esta propuesta.** Cada fila es una decisión vuestra: las preguntas
de confirmar de 8.1 las recogen todas.

| Decisión del 2D | Qué se propone | Por qué |
|---|---|---|
| El combate: enemigo con vida, su reloj, el mapa del run, las reliquias y sus ganchos | No se llevan. En su sitio van la vela, las horas y los dones (8.1) | El 2D se probó con gente: «la bola se siente bien y no hay razón para jugar» |
| «La caza es un bonus» (y `CAZA.md`: «lo cazado no te hace ganar este run») | Fallar una caza sigue sin costar nada. Pero lo cazado deja de ser solo material de desbloqueo: ayuda esa misma noche y crece de noche en noche. El precio que la hacía cara, el reloj del enemigo, lo pone ahora la vela | Pediste que los monstruos «toquen la mecánica» |
| «Los enemigos normales viven fuera del campo de juego» | Las criaturas están en el campo, como ya pasa en CRIPTA | Son lo que se caza |
| «El HUD no va encima de la mesa» | Se da la vuelta: la vela, el repique, las ánimas y los dones van dibujados en la propia sala y sobre las piezas (3.8) | Sin cáscara no hay paneles. El riesgo es que no se lea (10) |
| «La recompensa no saca de la mesa» y «la tele dice siempre qué toca» | El don se coge en la mesa, a tiros: se cumple mejor que antes. No hay tele. Lo único que saca de la mesa es la pantalla de fin de la noche | No hay cáscara donde poner la tele |
| «La cámara sigue a la bola más baja, y no hay zoom» | Lo primero se mantiene. Lo segundo ya no se cumple: CRIPTA se acerca cuando la bola baja, y la razón del invariante (el escalado entero del pixelart) ha caído | Es lo que hay en la prueba |
| «Mantener el flipper sigue siendo mantener el flipper» | Se mantiene. Lo roza una sola cosa, y solo si la pedís: el dial «la vela arde a la mitad con la bola acunada» (3.3) le daría un efecto al gesto. Se os pregunta si el paso 0 dice que acunáis más de la quinta parte del tiempo (6) | Parar la bola cuesta vela |
| «Solo `VistaMesa.salir()` sale del juego» | CRIPTA de escritorio necesita su pausa y su salida. En la web, sin máquina que apagar, hay que decidir qué hace salir. Una prueba de la batería busca `.quit` en todo el proyecto | Sin esto no se puede dar a nadie |
| La Preparación (nueve cascabeles y cuatro palas) | Desaparece. Un solo cascabel; lo que cambia es quién va dentro | Fátima: «cambiar de cascabel es MUY inútil» |
| TILT como pantalla de derrota | La derrota se dice «se apaga la vela». TILT queda como palabra de la máquina, no como cartel | El jugador nuevo no la entiende; decididlo vosotros |
| Las capas de altura, que hoy solo usa la planta alta | El túnel del ESPECTRO sería un segundo uso bajo tierra; la pasarela, si llega, un tercero | Una máscara mal puesta deja a la bola atravesando una pared: se prueba con la sonda |

**No se reabre, se traduce**:

- «No hay cuenta de bolas: hay vida, y drenar cuesta vida». Sigue siendo
  verdad. La vida es la VELA, y la vela es tiempo.
- «Una rampa se cobra al completarla». La campana se **carga** al entrar en un
  raíl, llegues o no (ya es así en CRIPTA), y se **toca** al completarlo.
- «Un modificador no es una mecánica». Cada don es una regla con su suceso,
  que se ve y se oye (3.4). Los que no lo consigan se caen.
- «Nada de menús para elegir mejora». El don se coge a tiros, con la bola en
  juego. Hay un matiz que os toca juzgar: al empezar la noche, con la bola
  todavía en el saque, las palas pasan de un don a otro y sacar se lo lleva.
  Se hace con las palas y sin sacar a nadie de la mesa, pero es lo más
  parecido a un menú que hay en la propuesta.
- «Las reliquias se ganan jugando, no por ganar el combate». No hay reliquias
  ni combate, pero la idea sigue: el don se gana cumpliendo una hora, con la
  bola en juego.

**Se mantienen tal cual**: dos teclas y el saque; mesas diseñadas a mano; nunca
el radio de la bola; las rampas son curvas y todas las que suben se pueden
fallar; caerse de una plataforma y caerse de una rampa son el mismo suceso
(vale también para el túnel nuevo, 4.1); con multibola, drenar es que caiga la
última; las dos plantas no se comunican por gravedad; el ancho fijo de la
mesa; nada de voz.

**No les afecta la propuesta.** Son de la geometría y la física de la mesa del
2D, o de su música. La propuesta no mueve ninguna pieza de la mesa de CRIPTA,
y donde CRIPTA tenga la pieza siguen valiendo: el racimo con dos braseros en
la cara por la que entra la bola; las dos plantas son mesas, con sus palas, y
la de arriba no es una copia de la de abajo; una rejilla de pines se come la
energía; las franjas de fuera de las bandas son carril; todo lo que se cuente
cuenta las dos plantas (vale para el contador nuevo de misiones y dones, paso
1); el regreso no tiene boca y el umbral no traga con multibola; la cuesta
cobra altura, y una rampa con cuesta es energía; la música se pregunta cada
fotograma, cuando CRIPTA la tenga.

**Qué se lleva y qué se tira del código del 2D** (se concreta en el paso 1). Se
lleva: la simulación de la mesa, el guardado atómico, el patrón de pruebas de la
batería y los estados, si un don los pide. Se tira: el combate, el run, el mapa,
las reliquias, la Preparación y las misiones del 2D, que dependían del combate.

## 8. Lo que os toca decidir y probar

Hay tres clases de preguntas. Las primeras se contestan hablando, antes del
paso 1; el paso 0, que es jugar y medir, puede ir ya. Las segundas se contestan
jugando, y cada una tiene su prueba y su paso. Las terceras no las puede
contestar ninguna medida.

Valen de cualquiera de los dos.

### 8.1 Para decidir hablando, antes del paso 1

**Para confirmar.** La propuesta entera se apoya en estas siete. Si alguna es
que no, cambia el documento.

| # | Pregunta | Recomendación | Por qué |
|---|---|---|---|
| 1 | ¿Confirmáis lo que el encargo reabre? Fuera el sistema operativo falso y el pixelart; poder permanente, con techo; la criatura deja de ser solo aspecto | Sí a las tres | Es lo que pediste, Daniel; solo falta decirlo (7) |
| 2 | ¿Se quedan también fuera el combate, el mapa del run y las reliquias con sus ganchos? | Sí. En su sitio van la vela, las horas y los dones | El 2D se probó con gente: «la bola se siente bien y no hay razón para jugar» |
| 3 | ¿Os vale la premisa? Quien toca la campana de ánimas, y un cascabel que encierra espíritus y los hace sonar | Sí | Sale de folclore de aquí, nadie lo ocupa, y hace literal el nombre del juego (3.1) |
| 4 | ¿Una sola mesa, de momento? | Sí | Una mesa nueva en el mismo mundo son de 9.000 a 12.000 líneas. Primero, una que enganche |
| 5 | ¿La caza deja de ser solo un bonus? | Sí, y sin castigo: fallar una caza no cuesta nada | Sin eso los monstruos no pueden «tocar la mecánica» |
| 6 | ¿TILT sigue siendo el cartel de derrota? | No: «se apaga la vela» | Quien no juega al pinball no la entiende. La palabra es vuestra |
| 7 | ¿Dais por reabiertas las demás del apartado 7? Las criaturas en el campo; el HUD dibujado en la sala; sin tele, el don se coge en la mesa; la cámara que se acerca; una salida propia de CRIPTA; sin Preparación; las capas de altura usadas bajo tierra | Sí a todas | Cada una sale de quitar la cáscara o de pedir que los monstruos toquen la mecánica (7). Si alguna es que no, decid cuál y se rehace esa parte |

**Para decidir.** Aquí hay más de una respuesta buena.

| # | Pregunta | Recomendación | Por qué, y la alternativa |
|---|---|---|---|
| 8 | ¿Qué tono? | Solemne con chispa: una sala seria y unas criaturas con ojos grandes | Lo marca la CALAVERA que ya os gusta. La alternativa es más oscuro, y eso ya es de *Blasphemous* |
| 9 | ¿Caben todas las criaturas capturadas en el cascabel, o solo una? | Todas | Una captura no se puede rechazar: si cupiera una, la build la elegiría el último rebote |
| 10 | ¿Noche con final o sin final? | Las dos: un alba que se puede ganar, y después seguir | 3.3. No hace falta elegir |
| 11 | «Que la mesa vaya evolucionando según avanzas la run» (Fátima): ¿dentro de una noche, o de una noche a otra? ¿Y sin tienda? | Las dos a la vez, y sin tienda: la pieza despierta en mitad de una noche, sola, cuando llegas a su precio, y se queda para siempre | Así se ve despertar jugando, y no en un menú entre noches. Fátima habló también de «compra de desbloqueos»: aquí la cera no se gasta ni se elige qué comprar. Si queréis elegirlo, cambia 3.6 |
| 12 | ¿Qué despierta primero: el SARCÓFAGO o la ESTACA? | El SARCÓFAGO | Es lo que más cambia el juego y trae una misión clara. La ESTACA casi no se nota en la medida. La alternativa es empezar por la ESTACA, que ayuda a quien empieza (3.6) |
| 13 | ¿La cuna es para elegir, o también para aguantar? | Para elegir, de momento. Lo que la mesa pague por acunar se decide con el paso 0 | Medido: acunar no alarga la bola (2.3). Si queréis que acunar sea la habilidad que el juego premia, la mesa tiene que pagarlo: que la vela arda a la mitad con la bola acunada, o un rebaje en la pala para que la bola se pare antes y siempre en el mismo sitio. Lo primero roza «mantener el flipper sigue siendo mantener el flipper» (7) |
| 14 | ¿Cuántos dones se llevan encendidos a la vez? | Cuatro | Medido (3.4): con tres, quien no apunta casi no ve el alba. Con cinco o sin tope no gana nada, y a quien apunta fino se le alarga la noche sin llegar más lejos. Y cuatro exvotos caben junto a la vela |
| 15 | ¿La vela es reloj y vida, o solo vida? | Reloj y vida, y se revisa en el paso 3 | 3.3. «Solo vida, con horas de duración fija» cumple los números igual de bien y es la alternativa seria si la vela que arde agobia |
| 16 | ¿Quiénes prueban? Tres personas primero y ocho después | Que al menos dos no jueguen al pinball | Uno de los criterios para parar es que quien no juega al pinball pierda su tercera noche en menos de 3 minutos (6) |
| 17 | ¿Una cripta de la semana, igual para todos? | Después | Es barata, pero PROPÓSITO decía «nada de misiones diarias» |
| 18 | ¿Queréis además una capa de incremental puro, de los que crecen solos? Dijiste que te gusta, Daniel | No como columna, de momento | Aquí lo incremental es lo que no se reinicia y se ve en la sala (3.6). Uno puro pide otra pantalla y otro ritmo (9). Si lo queréis, se diseña aparte, después de la prueba pequeña |

### 8.2 Para decidir jugando

| # | Pregunta | Recomendación | La prueba que lo decide |
|---|---|---|---|
| 19 | ¿Cuál de los tres motores? El de hoy, la pala que cobra, o la campana que se arma | La campana que se arma | Paso 2: diez minutos cada uno. Se queda uno. Si no es la campana que se arma, la vela, los dones y las misiones se rediseñan y se vuelven a medir (3.2) |
| 20 | Con la campana armada, ¿hay algo que elegir? La rueda, el PRESAGIO, o nada | El PRESAGIO | Paso 2, en la misma sesión. Si se queda, el precio de las horas se vuelve a calibrar (3.3) |
| 21 | ¿Qué cuesta drenar? | Un trozo de vela (8 s, el 4 %) y la mitad del repique | Paso 3: «¿en qué momento te pusiste nervioso?» |
| 22 | ¿La vela arde con la bola parada en la pala? | Que arda, salvo que acunéis más del 20 % del tiempo (va con la pregunta 13) | El paso 0 lo mide; el paso 3 lo confirma |
| 23 | ¿Cuánto dura una noche de las vuestras, y cuánto cuesta ver el alba? | Empezar con cada hora un 60 % más cara que la anterior: noches típicas de 9 a 15 minutos y un alba difícil las primeras noches. Si salen secas, un 50 % (3.3) | Pasos 3 y 4, y la prueba pequeña. Son siete números en un fichero |
| 24 | ¿El don se elige a tiros, con la bola en juego? | Sí. Y al empezar la noche, en el saque | Paso 4: si tres dones encendidos se entienden jugando, y si la vela debe pararse mientras eliges |
| 25 | ¿Se ve la vela mientras miras la bola? | A la altura de las palas, en los muretes | Una toma fija y una pasada jugando. Las dos averías de cámara del 2D se cazaron así, con la batería en verde |
| 26 | ¿SE PARTE se suelta con la GALERÍA, o con cualquier raíl? ¿Y aguanta los drenajes? | Con la GALERÍA, y aguanta | Paso 5. Medido con pilotos: espera unos 11 s. Si tarda demasiado en salir, cualquier raíl; si resulta demasiado fuerte, que se pierda al drenar (3.5) |
| 27 | ¿Despierta una estaca entre las palas? | La pequeña sí. La grande no: atasca la bola | Paso 7, con su medida |
| 28 | ¿Las misiones, de una en una? | Sí, y con ayuda tras dos noches sin cumplirla | Paso 7. Medido con pilotos: el libro entero son 18 noches para quien no apunta y 10 para quien apunta fino; sin la ayuda, 25, y quien apunta regular se atasca (3.6). Con vosotros: si una misión pasa tres noches a la vista sin que nadie vaya a por ella, sobra o está mal escrita |
| 29 | ¿Qué abre primero el libro: TRES GOLPES o la CALAVERA? | TRES GOLPES | Paso 7. Medido: el total no cambia. Con TRES GOLPES delante, quien no apunta ve su primer alba hacia la noche 7. Con la CALAVERA delante la ve hacia la 10, pero cumple la misión de la CALAVERA en la noche 3 y la del ESPECTRO en la 8, en vez de la 6 y la 12 |
| 30 | ¿La NOCHE se elige al empezar? ¿Y una NOCHE alta da más cera? | Sí a las dos | Paso 7. El medidor fija cuánto más da (3.6). Con vosotros: si quien ha abierto la II vuelve a la I porque le renta más, el número está mal |
| 31 | ¿Es frenético? Fátima lo pidió, y el diseño invita a parar la bola para elegir tiro | Medirlo antes de discutirlo | Paso 0: el tiempo con la bola acunada y el hueco entre dos sucesos que pagan. Prueba pequeña: si alguien dice «es lento» o «espero mucho», no lo es |

### 8.3 Lo que solo saben las manos

Ninguna medida de este documento lo contesta. Todas tienen su sitio en el plan.

- **Si en CRIPTA se puede apuntar a propósito.** La sonda dice qué tiros
  existen y cuánto margen tienen. Que vuestras manos los encuentren es otra
  cosa. Paso 0.
- **Si acunar compensa.** El piloto que acuna no vive más y gana menos. Una
  persona puede acunar solo cuando la bola llega lenta. Paso 0.
- **Si la vela pone nervioso o agobia.** Paso 3.
- **Si un don se entiende sin leerlo.** Paso 4.
- **Si dos bolas se pueden jugar** o son un borrón. Paso 5.
- **Si el túnel se sigue con la vista** mientras juegas. Paso 6.
- **Si después de dos noches apetece una tercera.** La prueba pequeña.
- **Si alguien vuelve otro día.** La prueba con ocho.

## 9. Otros rumbos que se han considerado

Las cinco propuestas del panel, con la nota de los cuatro jueces (sobre 10 cada
uno) y lo que se ha quedado de cada una.

| Propuesta | ¿engancha? | ¿se construye? | ¿con palas? | ¿es lo pedido? | suma |
|---|---|---|---|---|---|
| A3 Bestiario | 6 | 8 | 5 | 8 | 27 |
| A2 La cripta que despierta | 7 | 5 | 6 | 5 | 23 |
| A5 Toque de ánimas | 8 | 6 | 3 | 6 | 23 |
| A4 Pinball de verdad | 4 | 3 | 8 | 3 | 18 |
| A1 Peglin con palas | 5 | 4 | 4 | 4 | 17 |

La suma engaña un poco: cada juez miraba una cosa, y dos de ellos habrían
elegido otra propuesta (el de «engancha», A5; el de «con palas», A4). Por eso
la propuesta no es A3 a secas.

- **A1, Peglin con palas.** La bola es el tiro de Peglin: lo que hace desde
  que sale de una pala hasta que vuelve a una se suma y se cobra al volver, y
  llevas un rosario de cascabeles con criatura. **Por qué no**: medido, entre
  pala y pala pasan 1,4 s y un solo golpe. Cobrar en cada pala es un goteo (22
  cobros por minuto, y de un cuarto a dos quintos son de 300 puntos o menos). Y
  cobrar en una boca escasea: entre el 45 y el 73 % de las bolas no cobra
  nunca. **Lo que se queda**: acumular y descargar, con la campana como unidad
  (unos 19 s); y «la pala cobra con umbral» como uno de los tres motores que
  probaréis con las manos.
- **A2, La cripta que despierta.** Un incremental: la mesa empieza dormida y la
  despiertas pieza a pieza con lo que ganas. **Por qué no como columna**: el
  juez de «engancha» dijo que ahí «lo roguelike es casi solo el nombre», y es
  la más cara de equivocarse. **Lo que se queda**: toda la capa de entre
  noches.
- **A3, Bestiario.** Cazas criaturas, viven en el cascabel y hacen cosas. Es la
  base de esta propuesta. **Lo que se cambia**: lo que hacían era «paga otra
  vez» con dibujo. Ahora cada criatura cambia lo que la bola puede hacer, y lo
  que más pesa en la noche son los dones, no las criaturas (3.5).
- **A4, Pinball de verdad.** Reglas de máquina moderna: modos, encender y
  arrancar, y unas seis horas de cosas por abrir, según su propia cuenta. Es
  la que mejor trata las palas y la que menos se parece a lo que pedisteis.
  **Lo que se queda**: que encender no es arrancar (la campana armada, el
  truco de la BRASA), las reglas como lógica pura con pruebas, y que perder
  también pague.
- **A5, Toque de ánimas.** Sin puntos: una procesión de ánimas baja por el
  campo y tu bola las apaga. Es la que más nervios promete y la peor para las
  palas: castiga acunar y premia la bola loca. **Lo que se queda**: el toque
  de ánimas, que la tensión se VEA, que drenar cueste tiempo, que la noche dure
  más que la anterior, y su método de empezar por la prueba barata que puede
  matar la idea. Un aviso: **la vela de este documento hereda su
  defecto**, porque arde también con la bola parada en la pala. Por eso lleva
  su dial (3.3) y por eso «la vela es solo vida» sigue siendo la alternativa
  seria.

Rumbos que se han descartado antes de llegar a propuesta:

- **Quitar las palas** (lo que hacen Peglin, Nubby's o BALL x PIT, que son los
  que venden). CRIPTA ya es un pinball con palas que se siente bien, y capturar
  criaturas con palas y quedártelas es justo el hueco que nadie ocupa. El
  aviso que viene con esto: «pinball con palas y roguelike» es una etiqueta
  saturada y sin éxitos; lo que hay libre es la combinación, no la etiqueta.
- **Varias mesas desde el principio.** Una mesa nueva en el mismo mundo cuesta
  entre 9.000 y 12.000 líneas. Primero una que enganche (8.1).
- **Combate con enemigo y vida**, como en el 2D. Ya se probó con gente: «la
  bola se siente bien y no hay razón para jugar». No se lleva (8.1).
- **Un incremental puro**, de los que crecen solos o a ritmo largo. Los que
  funcionan viven en dos pantallas y duran de tres a cinco horas. Aquí lo
  incremental es lo que no se reinicia y se ve en la sala (3.6), no una
  segunda pantalla. Dijiste que el concepto te gusta, Daniel: es una pregunta
  (8.1).

## 10. Riesgos, de mayor a menor

**Los que pueden parar el rumbo**

1. **Que la mesa juegue sola.** Quien pega al azar gana lo mismo que quien
   apunta regular, y ve el alba más veces (3.3). Si con manos pasa igual,
   ningún sistema de encima lo arregla: es lo del 2D con un número más grande.
   Lo decide el paso 0, antes de construir nada. Con los pilotos esa puerta
   está en el filo: pegar al azar saca el 98 % de lo que saca apuntar regular,
   y el 63 % de lo que saca apuntar fino (6).
2. **Que mande el azar.** De lo que cambia una noche a otra, más de la mitad es
   la bola (3.3). Es la crítica que más se le hace a Peglin, y aquí está
   medida. Lo que lo compensa: la cuna para elegir, los dones que premian la
   mano y la red que dan las criaturas. Se ve en la prueba pequeña: si los tres
   hablan de suerte, es esto.
3. **Que acunar no pague.** El piloto que acuna no vive más y saca menos (2.3),
   y la vela arde mientras la bola está parada. Si con las manos pasa igual, el
   juego castiga justo lo que hace quien sabe. Tiene dos diales (que la vela
   arda a la mitad con la bola acunada; un rebaje en la pala) y una pregunta
   (8.1).
4. **Que la bola de una persona no se parezca a la de los pilotos.** Toda la
   calibración sale de bolas de 10 a 12 s y de 4,7 drenajes por minuto. Con un
   20 % menos de drenajes, la noche ya se sale de lo previsto (3.3). Son siete
   números en un fichero, pero hay que saberlo pronto: paso 0.
5. **Que las primeras noches sean secas.** Con los dones de salida, quien no
   apunta no ve el alba, y su primera noche dura unos 10 minutos con CERERO de
   regalo, y menos de 8 sin él si coge el don al azar (9 eligiendo bien). Su
   primer alba llega hacia la séptima noche, con algo más de una hora de
   juego (3.6). Es el precio de que abrir dones
   mejore la noche. La prueba pequeña no lo dice: lleva nueve dones y es más
   blanda (6). Lo dicen el paso 7 y la prueba con ocho. Si ahí las primeras
   noches no pasan de la hora 2 y nadie pide otra, el primer dial es el precio
   de las horas, y el segundo, qué dones van de salida (3.3 y 3.4).
6. **Que el reloj agobie.** «Se me acaba» puede ser emoción o puede ser
   agobio, y con quien no apunta la vela es una bajada con dientes. La
   alternativa seria está medida: la vela solo como vida, con horas de tiempo
   fijo (3.3). Se ve en el paso 3.
7. **Que no se vea.** CRIPTA es penumbra, «no veo la bola» es la queja que más
   se repite en el género, y sin cáscara todo lo que antes iba en paneles va
   dibujado en la sala (3.8). Cada cosa nueva que brille pasa una toma fija y
   una pasada jugando antes de darse por buena.

**Los que cuestan tiempo o gracia**

8. **Que lo nuevo se acabe pronto.** Una mesa, tres criaturas y trece dones;
   Peglin tiene 117 bolas y unas 184 reliquias [F]. Medido el libro, y las
   ramas por cuenta [M y C]: lo que hay que abrir en la primera entrega le
   dura unas 4 horas a quien no apunta y casi 4 a quien apunta fino; sin las
   ramas, 3 y 2 (3.6). Y eso es lo que tarda en abrirse, no lo que se juega:
   los roguelikes de bola que funcionan se juegan de 7 a 15 horas de mediana,
   y los pinballs de palas, de 3 a 5 [F]. Lo que sostiene después son las
   NOCHES y lo que se añada, y lo que abarata añadir es el kit de criaturas
   (3.5).
9. **Que lo incremental vuelva a ir hacia atrás.** Ya pasó una vez: en el
   borrador anterior, abrir dones le acortaba la noche a quien juega peor
   (3.4). El reparto de ahora lo evita entre el principio y el final, pero no
   en cada paso: a mitad del libro, cuando se abren los dones de la mano,
   quien no apunta pierde entre uno y dos minutos de noche, y de diez a
   dieciséis puntos de alba (3.4). Es un equilibrio entre trece números. Por
   eso el medidor del repo lleva una comprobación con tolerancia escrita, en
   el paso 7: en ningún punto del libro la noche de quien no apunta puede
   quedar más de un minuto por debajo de la mejor anterior. Con el orden de
   hoy, esa comprobación sale en rojo.
10. **Que el poder permanente quite la gracia.** Las piezas que alargan la bola
    pueden dispararse juntas (3.6). Se vigila con la prueba del techo y con
    una regla: de piezas permanentes sobre el desagüe, una como mucho.
11. **Que la primera entrega se alargue.** Son de 26 a 35 tandas (6), y el
    primer borrador costaba el doble o el triple de lo que parecía. Va por
    puertas, y la primera prueba con gente llega antes de la capa de entre
    noches.
12. **Que dos bolas sean un borrón.** SE PARTE es el truco más fuerte y el
    menos medido: dos registros superpuestos no chocan, una persona juega una
    bola a la vez y la cámara sigue a la más baja. Es una puerta del paso 5.
13. **Que las NOCHES no den recorrido.** Medido, dan para tres. La II aprieta
    a quien no apunta y casi nada a quien apunta fino, y está medida con más
    dones de los que tendrá quien llegue a ella (3.6). Falta decidir cuánta
    cera de más da cada una. Se calibran en el paso 7.
14. **Que alguien le encuentre la vuelta a la cera.** La trampa de cortar la
    noche no se cierra del todo: dejarla morir a propósito da hasta un 17 %
    más de cera por minuto (3.6). Es poco y es aburrido, pero quien optimiza
    lo encontrará. Hay un dial medido.

**Los pequeños, que conviene saber**

15. **El túnel tiene dos cabos sueltos**: el trayecto del canal está sin
    dibujar, y una pieza nueva en mitad del campo puede salir negra (4.1). Por
    eso va pegado a un borde.
16. **El suelo en la web.** El sombreador de la losa es el que más tarda en
    compilar: 13,7 s, que bajaron a 7,5. El hueco del túnel le añade trabajo,
    y se mide antes de publicar.
17. **El tono que sube.** Hay una patente del tono que sube con cada golpe (la
    de Peggle, US8128476) [F]. Según Google Patents seguiría viva hasta hacia
    2030; no se han leído las reivindicaciones. No se copia: aquí sube la
    densidad del tintineo, no la nota.
18. **Hay pocas noches de verdad en las medidas**: unas cinco de quien no
    apunta. Todo lo de 3.3 y 3.6 es un orden de magnitud hasta que el medidor
    del repo (paso 3) lo repita con horas de registro.
19. **La etiqueta está saturada.** «Pinball con palas y roguelike» tiene más de
    40 fichas en Steam y ningún éxito [F]. Lo que hay libre es la combinación
    (capturar criaturas con palas y quedártelas), no la etiqueta. No es un
    riesgo de ahora: dijiste «primero que enganche».

## Apéndice: dónde está cada cosa

Toda la investigación está en `C:\dev\cascabel-rumbo\`, fuera de los dos
repos (las capturas no pueden ir dentro). Nada de lo que hay allí es fuente de
verdad para el juego: es el porqué de este documento.

| Carpeta | Qué hay |
|---|---|
| `informes\` | `00_DOSSIER.md` (el resumen de todo lo de abajo, con vuestras citas literales) y los trece informes con su revisión: `i1_mecanicas`, `i2_legado`, `i3_coste`, `e1_panorama`, `e2_adiccion`, `e3_criaturas`, `e4_mecanismos`, `e5_reglas`, `e6_tuneles`, `e7_ia3d`, `e8_plataforma`, `e9_ficcion`, `e10_peglin` |
| `propuestas\` | Las cinco propuestas (`propuesta_a1` … `a5`) y los cuatro veredictos (`veredicto_j1` … `j4`) |
| `borradores\` | El primer borrador y los seis informes que se conservan de los siete verificadores que lo tumbaron (`viab_*`); la especificación que se midió (`recomposicion_v2.md`); el segundo borrador y sus ocho informes de verificación (`verif2_*`, con sus guiones en `verif2_aux\`); el repaso final de este documento (`verif3_*`) y el de la página ilustrada contra él (`verif4_*`); y este documento por partes, con su ensamblador (`v3_partes\`) |
| `medidas\tirada\` | La mesa de hoy: guion de Godot, registros de los cuatro pilotos y análisis |
| `medidas\vela\` | La campana nueva, la vela, los quince dones candidatos y las builds. `RESULTADOS.md` |
| `medidas\ronda3\` | La noche con los dones que de verdad habrá (`NOCHE3.md`) y las misiones, el calendario, las ramas, el presagio, la cadencia y el saque (`MISIONES3.md`) |
| `medidas\ronda3b\` | El libro de misiones y su calendario con la noche definitiva (`MISIONES3B.md`), y la cera: qué da cada hora, cuánto cuesta cada pieza, el ritmo de las horas y las NOCHES (`CERA3B.md`). Y la última medida, hecha en el repaso final: SE PARTE esperando a la GALERÍA sin perderse (`r5_separte_out.md`) y cómo le cambia la rama a la BRASA (`r5_ramas_separte_out.md`) |
| `medidas\cuna\` | La sonda de cuna: si se acuna, qué se puede apuntar y con qué margen. `RESULTADOS.md` y `datos\mapa.md` |
| `medidas\criaturas\` | El tiro, el hambre y el truco de cada criatura. `RESULTADOS.md` |
| `medidas\variantes\` | Estaca, rebotes en las calles, el saque fuera de la campana, piezas dormidas. `RESULTADOS.md` |
| `tuneles\` | El banco de túneles y alturas: `INFORME.md` (las dos rondas), `CRITICA.md`, el guion y las tomas |
| `pagina\` | La página ilustrada de este documento y sus imágenes. `abrir.html` se abre con doble clic. En `fuentes\`, los trozos de los que se monta |

En la raíz de esa carpeta hay una copia de este documento y un `LEEME.md`. Las
imágenes de este documento están en `pagina\img\` de esa carpeta, y sus rutas
están escritas para leerlo desde `C:\dev\tilt-os-3d\RUMBO.md`. En la copia de
`C:\dev\cascabel-rumbo\` las rutas van ya cambiadas.

Cómo se repite una medida: los guiones de Godot se lanzan desde fuera del repo
con `cripta3d/herramientas/godot3d.py crudo … --script <guion>`; los de Python,
con `python -I <guion>`. Cada informe dice los suyos. Los de Python llevan
escrita la ruta de la carpeta temporal donde se hicieron: para repetirlos hay
que cambiarla por la de `C:\dev\cascabel-rumbo\`.
