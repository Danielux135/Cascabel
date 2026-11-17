# Prompts para la MÚSICA — la banda sonora que la máquina nunca recibió

> **EL 23-AGO ESTE DOCUMENTO CAMBIÓ DE PLANTEAMIENTO ENTERO, y lo cambió
> Daniel: *"en vez de hacer loops o puentes, vamos cambiando de canciones"*.**
> Ya no se recortan bucles. Cada momento del juego tiene una **lista de
> canciones**, y un reproductor dentro de la cáscara las va encadenando. Lo que
> eso da está en §14, y lo que eso mata —el bloque R, el bloque L y los
> puentes— está en §11 y §13. **Si vas a generar, ve a §12.**

> **Y hay un documento hermano: `prompts_canciones.md`.** Aquello son
> piezas-archivo: ficheros que están en el disco de la máquina y que el jugador
> abre. **La frontera entre los dos documentos se ha estrechado hoy**, porque
> desde que hay reproductor las dos categorías viven en la misma carpeta y en
> la misma ventana. Lo que las sigue separando es una línea: **una
> pieza-archivo puede RESOLVER; una pieza de juego termina pero no resuelve.**
> La única música de este juego a la que se le permite cerrar es la que ya
> estaba cerrada antes de que llegaras.

Hoy el juego tiene ocho piezas sonando, recortadas como bucles. Esto es lo que
las sustituye.

> **Antes de generar nada, la decisión que lo cambia todo:** esto **no es un
> chiptune de NES**. `DISEÑO.md` §4 dice que la mazmorra corre dentro de un
> sistema operativo viejo, y `CONTEXTO.md` fija la cáscara en un Windows XP de
> 2002. La música de una NES es de 1985 y de otra máquina. **Lo que sonaría en
> ESTA máquina es música de tracker y síntesis FM de tarjeta de sonido**, que
> además es exactamente lo que habría usado alguien programando un RPG en su
> casa en aquella época. Es la diferencia entre "genérico" y "de este juego".

---

## 1. El concepto, en una frase

`DISEÑO.md` §3: alguien intentó convertir una máquina de pinball en un juego de
rol, lo dejó a medias y se fue.

> **La banda sonora es una de las cosas que dejó a medias.**

No es "música oscura de mazmorra". Es **una máquina intentando reproducir una
banda sonora que nunca recibió del todo**: bucles un compás más cortos de lo que
deberían, instrumentos que son claramente un marcador de posición, una melodía
que empieza y no resuelve porque quien la escribía paró ahí.

Eso es lo oscuro y lo misterioso de verdad, y es lo que no da un prompt de
"dark dungeon music": **no da miedo, da mal**. Algo va mal y nadie lo explica.
Es la misma regla que la premisa —cero cinemáticas, cero guion— aplicada al
oído.

De ahí salen tres reglas que gobiernan todos los prompts de abajo:

1. **Suena a hardware barato**, no a orquesta. FM de OPL3, módulos de tracker,
   parches de MIDI general cutres. Un juego de fantasía que no podía pagarse
   instrumentos de verdad.
2. **Nada resuelve.** Ni una cadencia, ni un clímax, ni un final que cierre.
   **Ojo, que esta regla ha sobrevivido al cambio de planteamiento y las otras
   dos que iban con ella no.** Antes se pedía por mecánica —una pieza que
   resuelve no se puede cortar en bucle— y hoy se pide porque es lo que el
   juego cuenta. Una canción de la lista **termina**, y termina sin cerrar.
3. **Todo está un poco desafinado.** El reloj de la máquina no va fino. Es el
   detalle que convierte "retro" en "algo aquí no funciona".

### La paleta de sonido es la paleta de color

`CONTEXTO.md` fija 33 colores y una regla: *el violeta arcano es el único color
mágico, con cuentagotas*. La banda sonora se construye igual.

| Familia de color | Qué es en sonido |
|---|---|
| neutros · piedra | drones graves de FM, ruido filtrado, zumbido de ventilador |
| tierra | cuerdas MIDI baratas y desafinadas, maderas graves |
| oro · cobre | campanas, metales FM, pulsados secos |
| verdes · azules | pads sostenidos, nada que llame la atención |
| **arcano `6B3F9E`** | **UN solo sonido bonito**: un coro lejano desafinado. **Con cuentagotas.** |

**Y con listas, esta regla se vuelve más difícil de cumplir, no menos.** Antes
había diez piezas y el coro arcano cabía en dos; ahora hay dieciocho canciones
y la tentación de meterlo "en una de cada lista" lo convierte en el sonido
normal del juego. Va en `recuperado` sí o sí, y en `jefe_proceso` como mucho.

---

## 2. YA NO SE CORTAN BUCLES: SE ENCADENAN CANCIONES

Suno está entrenado con canciones, y una canción termina. Este documento se
pasó tres tandas peleando contra eso. **La decisión del 23-ago es dejar de
pelear**: si Suno hace canciones, el juego reproduce canciones.

### 2.1 Qué costaba el bucle, y por qué era una pelea perdida

Está medido y no es una impresión:

- **Ninguna de las catorce tomas contenía un bucle.** Autocorrelación a
  distancia de bucle —20, 40, 60, 80 s— entre −0,23 y +0,05 en todas menos
  una. El bloque L se cumplía con **un groove constante encima de música que
  avanza y no vuelve nunca** (§11).
- **Por eso ningún corte convencía.** Un corte largo empalma dos sitios
  distintos de una pieza que avanza, y las métricas decían que sí porque
  miraban ventanas de cuatro segundos.
- **Y el arreglo tenía su propio precio.** El bloque R pedía la misma frase de
  ocho compases dieciséis veces con el deslizador al máximo, o sea **ocho
  minutos de material del que se usaban treinta segundos**. Y ahí apareció el
  aviso que cierra la discusión, de Daniel oyéndolas: **las tomas largas se
  vuelven locas** — cambian de estilo a mitad y se ponen a cantar, que es el
  invariante de "ninguna pieza lleva voz" roto por el propio método.

### 2.2 Qué entra en su sitio

**Una canción de dos minutos que empieza, pasa y acaba.** Cuando acaba, el
reproductor pone la siguiente de la lista. Lo que hay que pedirle a Suno ya no
es que repita: es que **entre y salga limpia**, que es el bloque F, y eso sí lo
sabe hacer.

Las tres capas de antes se quedan en una y media:

| capa | antes | ahora |
|---|---|---|
| **el prompt** | bloques R y L peleando por que no cierre | bloque F: entra en frío y acaba sin resolver |
| **el recorte** | buscar el ciclo de 20-90 s y cortar en compás | **no hay recorte.** La canción se usa entera |
| **Godot** | `Loop` sobre el recurso, tabla de duraciones | **no hay bucle.** El reproductor encadena (§14) |

Lo que se conserva del método viejo, y hay que conservarlo:

- **El desvanecido de 5-10 ms en las dos puntas**, para que no chasquee. Ahora
  es más importante, no menos: hay un empalme cada dos minutos y son de verdad.
- **Medir el archivo, no fiarse del prompt.** `El BPM del prompt es una
  hipótesis` sigue en `CLAUDE.md` y sigue siendo verdad.
- **El límite de 1000 caracteres del campo de estilo**, que no avisa.

### 2.3 El techo de duración, que es nuevo y es el que más se va a olvidar

**Se genera a 2 minutos, y nunca más de 3.** Al revés que en la tanda anterior,
donde el deslizador iba al máximo.

La razón es la avería que abrió esta tanda: **a partir de cierto largo la toma
se desmadra** —cambia de estilo, mete instrumentos que no estaban, se pone a
cantar—. El número exacto no lo sabemos, y por eso está escrito como lo que es:
una cota conservadora. **Cuando haya diez tomas medidas, este número se cambia
por el medido**, igual que se hizo con el largo de los bucles.

Y lo que hay que medir para eso no es la duración: es **la deriva**. Comparar
el timbre del primer tercio con el del último dice si la toma se ha ido de
sitio. Es la misma medida de espectro medio que en la tanda anterior no
separaba nada —porque las piezas eran planas a propósito— y que aquí sirve
justo para lo contrario: hoy queremos que la canción tenga forma, así que lo
que se busca no es que cambie, es **cuánto**. Va en `musica.py` cuando haya
material.

**Y el detector de voz, que ya no es un lujo.** El invariante dice que ninguna
pieza del juego lleva voz, y la manera de romperlo que ha aparecido es una toma
larga que se arranca a cantar en el minuto cuatro. Un candado que solo vive en
la oreja de quien revisa es un candado que un día no está.

---

## 3. La regla de mezcla que nadie recuerda hasta que es tarde

Los efectos de `sonidos.py` son ondas cuadradas cuantizadas y **suenan
constantemente**: un bumper es 520→150 Hz, un target 900→620 Hz, el flipper es
ruido filtrado a 2600 Hz. O sea que **la banda de 150 Hz a 1 kHz está ocupada y
está ocupada todo el rato.**

Si la música pone ahí su melodía, cada bola es un barrizal.

- **En el prompt:** pedir que no haya melodía de rango medio, y que lo melódico
  viva en el bajo profundo o en campanas agudas.
- **En el archivo, que es donde de verdad se arregla:** un corte ancho y suave
  de 3-4 dB entre 400 y 1200 Hz en la pista de música. Suno no obedece
  instrucciones de frecuencia, así que esto se hace en el editor, no pidiéndolo.
- **En Godot:** bus de música por debajo del de efectos, y la música agachándose
  un par de dB durante el multibola. Los dos buses ya están.

Es la razón por la que las cuatro de `combate` piden explícitamente **no llevar
melodía**. No son piezas incompletas: son piezas que dejan sitio.

### Y de aquí sale el reparto que ordena todos los prompts nuevos

Ahora que una canción PUEDE tener forma, hay que decidir cuál la tiene. El
criterio no es el gusto, es esta sección:

> **Si la pieza suena con la bola encima, es PLANA (bloque P). Si suena con la
> mesa parada o en un momento acotado, puede ser una canción (bloque V).**

| momento | bloque | por qué |
|---|---|---|
| `combate`, `jefe` | **P** | minutos de bola en pantalla; un crescendo tapa el golpe justo cuando importa |
| `mapa`, `escritorio` | **P** | no pasa nada y no puede parecer que va a pasar |
| `caza` | **V** | es un bonus acotado por reloj: una canción que empieza, aprieta y se acaba ES el modo |
| `tienda`, `recuperado` | **V** | mesa parada, y son los dos únicos momentos cálidos |

**Que `caza` lleve V es la única fila discutible**, porque suena con la bola
encima. Va así porque el modo dura lo que dura `caza_tiempo` y no minutos, y
porque lo que la caza tiene que dar es prisa: una pieza plana no la da.

---

## 4. Las piezas, una por una

**Aquí está QUÉ CUENTA cada una. Los prompts enteros están en §12 y los genera
un script**, así que este apartado ya no lleva prompts en línea: dos versiones
del mismo prompt en el mismo documento es la avería que este repo lleva
apuntada media docena de veces.

### 0. Antes de nada: generar UNA y convertirla en Persona

Genera una de `combate` hasta que el timbre te guste de verdad —no la melodía,
el **timbre**— y guárdala como **Persona**. Todas las demás se generan desde
ahí.

**Y con listas esto pasa de recomendable a obligatorio.** Antes eran diez
piezas y sin Persona sonaban a diez juegos; ahora son dieciocho canciones que
además se oyen **una detrás de otra**, o sea que la falta de cohesión ya no es
una impresión difusa: es un corte audible cada dos minutos.

### El bloque T — timbre común

**Se pega al principio de todos los prompts.**

> 1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound
> Blaster timbres, tracker module music, cheap General MIDI patches,
> Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz,
> dark and cold

### El bloque F — las dos fronteras · *sustituye al bloque L*

**Se pega al final de todos los prompts de lista.** Es lo que hace que una
canción se pueda encadenar con la siguiente.

> starts immediately with the arrangement already playing, no fade in, no long
> intro, ends within two bars of the last phrase, short natural decay, no long
> fade out, no final cadence, the ending is unresolved

Las tres que trabajan:

- **`no fade in, no long intro`** — es lo único que sobrevive entero del bloque
  L. Una intro de veinte segundos de pad es veinte segundos de nada cada vez
  que cambia la canción.
- **`ends within two bars of the last phrase`** — sin esto, Suno cierra con
  cola larga y el empalme se convierte en un silencio.
- **`no final cadence, unresolved`** — la regla 2 de §1. La canción acaba, no
  cierra. Es lo que separa una pieza de juego de una pieza-archivo.

### Los bloques P y V — plana o con forma

Salen del reparto de §3 y son excluyentes: cada prompt lleva uno.

> **P:** flat and even dynamics from start to finish, no build, no climax, no
> drop, single key, no modulation
>
> **V:** one clear musical idea that develops over the piece and then stops

**El V hay que decirlo, no dejarlo en blanco.** Quitar el P no basta: sin
permiso explícito, el resto del prompt —lleno de `dry`, `mechanical`,
`patient`— da una pieza que tampoco va a ningún sitio.

---

### 1. `combate` — la mesa · lista de 4

Suena el 80 % de la partida. Es donde una lista de una sola canción se nota
antes, y es la semilla de la Persona.

Los cuatro huecos, y lo que hace cada uno: la **neutra** (la que se oye
siempre, y por eso la que menos puede llamar la atención), la **percusiva**
(sin notas tenidas, la que mejor aguanta un multibola), la de **campanas** (la
que hace que se note que la lista cambió) y la **averiada**.

**Y el prompt viejo se salía de tempo, que es lo que abrió esta tanda.** Pedía
`driving` y `relentless` a la vez que `patient menace` y `hypnotic`, y de esas
dos mitades ganó la lenta — o sea que **una pieza de combate salió con cara de
jefe**. Las cuatro llevan ahora palabras de tempo además del número, y `patient
menace` se ha mudado a `jefe_peso`, que es donde describe lo que se quiere. La
regla que sale: **`around NN BPM` no impide que una toma salga a medio tiempo;
lo que lo impide son las palabras**, y eso vale para las lentas igual que para
`caza`.

**`combate_averia` era `combate_corrupto` de §8**, que se montaba quitándole
capas por stems. Como miembro de la lista no cuesta ningún stem y se puede
reservar para los actos II y III, que es donde estaba pensada.

### 2. `escritorio` — el escritorio y el menú de Inicio · lista de 2

Lo primero que se oye al abrir el juego. La máquina en reposo, con algo
corriendo que no debería.

**Que casi no haya música es la decisión, no una carencia.** Un escritorio con
melodía suena a menú de juego; un escritorio con un zumbido y una campana cada
diez segundos suena a máquina encendida sola.

### 3. `recuperado` — la carpeta RECUPERADO y `chkdsk` · **una sola, y no es lista**

La pieza importante del documento. Es la recompensa de `PROPÓSITO.md` §2, y es
lo que se oye justo después de perder un run.

**La melodía que se corta a la mitad es el juego entero en cuatro compases.** Es
la única pieza de verdad bonita, y es donde va el coro arcano. Que la única
belleza del juego esté en la pantalla que sale al perder es todo el diseño de
`PROPÓSITO.md` dicho sin una línea de texto.

**No se baraja con nada, y eso es una decisión de §14:** una pieza que sale
sorteada de una lista deja de ser LA pieza.

### 4. `jefe` — los tres jefes · lista de 3

`no heroism, no triumph` es la línea que más trabaja en las tres. Un tema de
jefe épico convierte al bicho en un rival; aquí es un proceso que no se deja
matar.

**Y una de las tres ya existe sin haberse pedido:** `jefe_peso` es la toma que
salió de un prompt de **`combate`** y que Daniel describió como *"muy chill de
tempo, pero bastante badass"*. Su prompt en §12 está escrito **a posteriori**
para poder repetirla, y lleva dentro `patient menace` — la palabra que la
produjo cuando estaba en el prompt donde no tocaba (§12.1).

### 5. `mapa` — la ventana del explorador · lista de 3

Entre combates, eligiendo rama. Anticipación fría. Es la lista más corta de
tiempo en pantalla, así que sus tres son variaciones de lo mismo y no tres
cosas distintas.

### 6. `caza` — el modo de caza de la zona alta · lista de 3

`DISEÑO.md` §5: el reloj del enemigo sigue corriendo mientras estás arriba. La
música tiene que dar prisa.

**Las tres van rápidas de verdad, y el número de BPM no lo consigue.** Las dos
tomas anteriores pidieron `exactly 120` y salieron a 83,4 y 80,7. El tempo se
pide con subdivisión y con género —`double-time feel`, `sixteenth note hi
hats`, `chase`— y el número solo orienta. Por debajo de 110 medidos, la toma no
sirve para la caza aunque suene bien: se le busca otro hueco o se tira.

### 6b. La CAPTURA — tres puntadas y dos estados · *añadido con `CAZA.md`*

`caza` cubre **una** de las cuatro fases de `CAZA.md` §2: el acoso. Las otras
tres piden sonido y **ninguna es una pieza nueva** — dos eran stems de `caza` y
tres son puntadas de tres segundos.

**Y aquí el cambio de planteamiento sí toca algo.** Los dos estados salían de
separar `caza` en stems, y con una lista de tres eso significa tres juegos de
stems. **Se resuelve al revés: son ajustes del reproductor, no material nuevo.**

| Fase | Qué suena | Cómo |
|---|---|---|
| **Rastro** — aún no la ves | la canción de caza **filtrada**, sin agudos | filtro en el bus, no stem |
| **Acoso** — la estás acorralando | la canción entera | ya está |
| **Regreso** — bajas con ella dentro | la canción **agachada**, y la puntada encima | ducking |

Ese último es el que hace el trabajo: **al capturar, el reloj deja de oírse.**
La prisa se acaba y lo que queda es lo que llevas. Si además drenas, lo pierdes.

#### `captura_cierre.wav` — se rinde, se abre la ventana · 2 s

> a sudden hush, the ticking stops dead, one low detuned FM bell struck once and
> left ringing, air pressure dropping, 2 seconds, unresolved, nothing triumphant

**Lo importante es que PARA**, no que suene. Después de 20 s de tic nervioso, el
silencio es el aviso de que hay ventana. Es la misma idea que el silencio detrás
de `tilt`.

#### `captura_hecha.wav` — la criatura entra en el cascabel · 3 s

> the first three notes of a detuned music box phrase, warm and fragile, then a
> soft heavy latch closing over them, 3 seconds, do not finish the phrase

**Y aquí está la única idea de este apartado que vale la pena defender:** esas
tres notas son **el principio de `recuperado`**, la pieza de la carpeta. O sea
que la primera vez que oyes esa melodía es al capturar, se corta, y **solo suena
entera cuando abres `RECUPERADO/` y ves el fichero**. La recompensa se promete
con el oído en la mesa y se paga en la cáscara, sin una línea de texto.

Se recorta de `recuperado`: no es una generación nueva.

#### `captura_perdida.wav` — drenas bajando y se escapa · 2 s

> the same music box phrase cut off by a hard digital dropout mid-note, one
> descending detuned tone, then room tone, 2 seconds, no resolution, no impact
> hit

**Sin golpe.** La tentación es un porrazo, y un porrazo dice "has fallado un
tiro". Lo que ha pasado es peor y más callado: se ha ido.

#### La regla que las tres comparten

**Ninguna se pisa con la música, porque la música se agacha mientras suenan.**
Tres puntadas encima de un ostinato rápido no se oyen. Es el mismo ducking que
§3 pide para el multibola.

### 7. `tienda` — tienda y descanso · lista de 2

El único momento cálido del juego. Y aun así, mal.

**Si suena del todo bien, se rompe el tono del juego.** El descanso compite con
mejorar (`DISEÑO.md` §12): que la música sea acogedora y esté desafinada dice
eso mejor que un número.

**Sigue sin entrar en el juego**, porque no hay tienda ni descanso con pantalla:
es el invariante del banco de sonidos. Se genera cuando haya dónde ponerla.

### 8. `combate_corrupto` — actos II y III

**Ya no existe como pieza aparte.** Es `combate_averia`, el cuarto hueco de la
lista de combate (§12.1). Los actos II y III no cambian de música: cambian de
**probabilidad** — a partir del acto II, la averiada deja de ser una más y pasa
a salir siempre.

Es más barato que los stems y hace lo mismo, con una ventaja: el jugador ya la
ha oído antes de que el juego se rompa, así que reconoce lo que está pasando.

### 9. `tilt.wav` — la derrota · NO es lista

Cuatro o cinco segundos. Aquí no se pega el bloque F: esto sí termina de verdad.
El silencio después es parte del efecto. La pantalla azul de TILT no lleva
música de fondo.

### 10. `arranque.wav` — el arranque del sistema · NO es lista

Tres o cuatro segundos, al abrir el juego, antes del escritorio.

**Es la pieza más corta y la que más veces se va a oír.** Cuatro notas que casi
son bonitas y una última que no encaja: el juego entero, antes del menú.

---

## 5. Qué hacer, en orden

1. **Una de `combate`**, hasta que el timbre esté bien. Guardarla como Persona.
   **Todo lo demás sale de ahí**, y con dieciocho canciones eso ya no es un
   consejo.
2. **Las otras tres de `combate`**, desde la Persona. Con cuatro en la lista ya
   se puede oír si el encadenado funciona, que es la pregunta que abre esta
   tanda y no se puede contestar con una sola.
3. **El reproductor de la cáscara** (§14). Va aquí y no al final: hasta que no
   encadene de verdad, todo lo demás son suposiciones sobre cómo suena.
4. **`caza`**, las tres, midiendo el tempo antes de aceptar ninguna.
5. **`jefe`**, empezando por `jefe_peso`, que es la que ya sabemos que sale.
6. **`mapa` y `escritorio`.**
7. **`recuperado` no se toca** hasta que algo la supere de verdad.
8. **`tienda`** cuando haya tienda.

**Piloto de una antes de generar dieciocho.** Mete las cuatro de combate en el
juego y juega tres combates antes de generar la quinta: la mitad de las
decisiones de este documento solo se pueden juzgar con una bola en pantalla.

---

## 11. EL BLOQUE R, Y POR QUÉ HA MUERTO

*Se conserva porque la medida que lo justificaba sigue siendo verdad, y porque
es lo que explica por qué el planteamiento nuevo no es un capricho.*

El bloque L pedía `minimal variation, repetitive ostinato` y Suno lo obedecía.
Aun así, **ninguna de las catorce tomas contenía un bucle**. Medida la
autocorrelación a distancia de bucle:

| toma | dura | 20 s | 40 s | 60 s | 80 s |
|---|---|---|---|---|---|
| `combate_b` | 141 s | −0,00 | +0,05 | −0,02 | −0,02 |
| `caza_a` | 62 s | −0,18 | −0,07 | −0,00 | — |
| `mapa_a` | 147 s | +0,04 | +0,01 | −0,03 | +0,01 |
| `recuperado_a` | 129 s | −0,05 | −0,04 | −0,02 | +0,01 |
| `escritorio_a` | 83 s | **+0,44** | +0,26 | +0,09 | 0,00 |

A escala de COMPÁS la repetición era altísima —el groove de `caza` se parece a
sí mismo 0,80 cada 2,88 s— pero **la sección no vuelve nunca**. O sea que
"repetitivo" describe la textura y no dice nada de la forma.

El bloque R se escribió para arreglarlo:

> the exact same 8-bar phrase repeated identically for the entire duration, at
> least sixteen times, no fills, no turnarounds, the arrangement is frozen

**Y no llegó a probarse, porque el planteamiento cambió antes.** Lo que lo tumbó
no es que fuera falso: es lo que costaba. Para que cupieran dieciséis
repeticiones había que poner el deslizador al máximo, y **ocho minutos de toma
es justo donde Suno se desmadra** — cambia de estilo y se pone a cantar. El
arreglo del bucle pedía exactamente la condición que rompe el invariante de que
ninguna pieza lleva voz.

**Lo que queda vivo de esta sección, y es mucho:**

- **Una medida de empalme no puede certificar un corte si el material no se
  repite.** Vale igual para el encadenado de §14: cuando dos canciones seguidas
  no casan, no es el empalme, es que son dos canciones.
- **Cada generación es una tirada nueva, no una edición de la anterior.** Con
  intentos infinitos esto no se relaja, se aprieta: lo que cambia no es el
  prompt, es cuántas tiras antes de elegir.

---

## 12. Los prompts, ENTEROS

Cada uno es UN bloque para copiar y pegar entero. Llevan dentro el
bloque T, el cuerpo, el P o el V, el F y la cola: no hay que
componer nada ni pegar nada delante.

**Los genera `prompts_musica_gen.py`**, y por eso esta sección no
se edita a mano: montar cinco bloques veinte veces son veinte
ocasiones de que a uno le falte una línea, y una línea que falta no
da error — da una toma que no sirve y no se sabe por qué hasta
medirla.

**Y ninguno pasa de 1000 caracteres, que es lo que acepta el campo
de estilo de Suno.** No avisa cuando te pasas: se queda con los
primeros mil y tira el resto. Ahora sobra sitio —el bloque R y el L
juntos ocupaban 480 caracteres— y por eso los cuerpos son más
largos que antes: una canción con forma necesita más dicho que un
bucle de ocho compases. El generador comprueba el límite y falla en
vez de escribir.

### Los ajustes de la interfaz de Suno, que no van en el texto

| mando | valor | por qué |
|---|---|---|
| **Letra** | `Instrumental` | `no vocals` en el texto no basta: se cuela un "ah" de fondo. Es invariante — ninguna pieza del juego lleva voz. |
| **Duración** | **2 minutos, y nunca más de 3** | **Al revés que en la tanda anterior, y lo cambió Daniel oyéndolas:** *"se vuelven locas a partir de X minutos: cambia el estilo, se pone a cantar"*. El deslizador al máximo era para que cupieran dieciséis repeticiones de la sección, y ya no hay sección que repetir. |
| **Influencia del estilo** | alta | El prompt son cinco bloques de restricciones; bajarla es pedirle que las ignore. |
| **Rareza** | media-baja | Antes iba baja porque se buscaba que repitiera. Ahora se busca una canción, así que un poco de carácter ayuda — pero no tanto como para que se salga del bloque T. |

**Y se generan VARIAS TOMAS DE GOLPE con el mismo prompt**, sin
ajustar entre tirada y tirada. Es la lección de `CLAUDE.md` sobre
las hojas de animación y vale igual aquí: cada generación es una
tirada nueva, no una edición de la anterior. **Con intentos
infinitos, lo que cambia no es el prompt: es cuántas tiras antes de
elegir.**

### 12.1 `combate` — 4 canciones, 2 de salida

**La lista que más se oye, con diferencia.** Suena el 80 % de la partida, así que es donde una lista de una sola canción se nota antes. Las cuatro llevan el bloque P: son las únicas que suenan con la bola encima durante minutos.

**EL PROMPT VIEJO LLEVABA DENTRO UNA CONTRADICCIÓN DE TEMPO, Y GANÓ LA MITAD LENTA.** Lo destapó una toma que Daniel describió así: *"ha salido como si fuese un boss, muy chill de tempo, pero bastante badass"*, siendo las anteriores de combate más movidas. El cuerpo pedía `driving` y `relentless` a la vez que `patient menace`, `one sustained low drone` e `hypnotic` — y de esas dos mitades, la lenta es la que describe un jefe. **`patient menace` se ha ido a `jefe_peso`**, que es donde dice lo que se quiere.

**Y de ahí sale que las cuatro lleven palabras de tempo**, no solo el número: `around 96 BPM` no impide que salga a medio tiempo. Hasta hoy eso solo se hacía en `caza`, porque era la única que se sabía que fallaba — **y fallaba igual en la que suena el 80 % de la partida.**

**Y `combate_averia` ya no es un stem.** Era `combate_corrupto` de §4.8, que se montaba quitándole capas a la de combate; como miembro de la lista no cuesta ningún stem y además se puede reservar para los actos II y III, que es donde estaba pensada.

**`combate_maquina`** — 96 BPM · plana · steady mid-tempo groove, constant eighth note pulse, never slows down

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, driving dungeon crawler groove, low FM bass ostinato repeating every two bars, tight dry tracker drums, dark minor mode, one sustained low drone underneath, no lead melody at all, melodic movement only in the deep bass and in occasional high metallic bells, relentless, mechanical, insistent, always moving forward, flat and even dynamics from start to finish, no build, no climax, no drop, single key, no modulation, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 96 BPM, steady mid-tempo groove, constant eighth note pulse, never slows down, instrumental, no vocals
```

**`combate_taller`** — 92 BPM · plana · steady mid-tempo groove, constant eighth note pulse, never slows down

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, almost no sustained notes, dry tracker percussion and a short muted FM bass playing a two bar pattern, metal hits and anvil sounds used as drums, industrial workshop, machinery running unattended at a constant speed, sparse, spacious, room for something else to happen on top, flat and even dynamics from start to finish, no build, no climax, no drop, single key, no modulation, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 92 BPM, steady mid-tempo groove, constant eighth note pulse, never slows down, instrumental, no vocals
```

**`combate_campanas`** — 100 BPM · plana · steady mid-tempo groove, constant eighth note pulse, never slows down

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, high detuned FM bells and metallic plucks playing a cold repeating figure over a very deep sub bass, wide space between the low and the high with nothing in the middle, glassy, brittle, cold, no drums except a dry insistent ticking pulse, flat and even dynamics from start to finish, no build, no climax, no drop, single key, no modulation, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 100 BPM, steady mid-tempo groove, constant eighth note pulse, never slows down, instrumental, no vocals
```

**`combate_averia`** — 96 BPM · plana · steady mid-tempo groove, constant eighth note pulse, never slows down

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, the same dungeon groove but the machine is failing, pitch drifting slightly flat and back, stuttering repeated notes, bit crushed, channels dropping out and coming back, tape wobble, digital dropouts, the music itself is breaking down while it plays, flat and even dynamics from start to finish, no build, no climax, no drop, single key, no modulation, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 96 BPM, steady mid-tempo groove, constant eighth note pulse, never slows down, instrumental, no vocals
```

### 12.2 `caza` — 3 canciones, 1 de salida

**Las tres van rápidas, y el número de BPM no lo consigue.** Las dos tomas anteriores pidieron `exactly 120` y salieron a 83,4 y 80,7. Por eso el tempo va pedido con subdivisión y con género —`double-time feel`, `sixteenth note hi hats`, `chase`— y el número solo orienta. **Se mide antes de aceptar una toma**: por debajo de 110 no sirve para la caza aunque suene bien.

**Ojo, que el problema de tempo de `caza` es SUYO y es viejo**: sale de sus dos tomas medidas, no de la toma lenta que abrió esta tanda —esa era de `combate`, §12.1—. Que las dos piezas fallen por lo mismo es justamente lo que dice que el número de BPM no basta en ninguna.

**`caza_robo`** — 130 BPM · con forma · double-time feel, fast driving sixteenth note pulse, urgent chase tempo

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, nervous fast ostinato on high plucked FM, an audible ticking clock underneath getting slightly ahead of the beat, thin and exposed arrangement, greedy, unsafe, the feeling of stealing time, it should have stopped by now, one clear musical idea that develops over the piece and then stops, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 130 BPM, double-time feel, fast driving sixteenth note pulse, urgent chase tempo, instrumental, no vocals
```

**`caza_persecucion`** — 140 BPM · con forma · fast breakbeat, busy sixteenth note hi hats, frantic tempo

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, frantic tracker chase music, busy dry breakbeat drums, a short FM arpeggio running up and down without stopping, one alarm-like high tone repeating, breathless, no room to think, one clear musical idea that develops over the piece and then stops, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 140 BPM, fast breakbeat, busy sixteenth note hi hats, frantic tempo, instrumental, no vocals
```

**`caza_cepo`** — 126 BPM · con forma · fast and insistent, driving eighth note pulse

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, a fast mechanical pulse like a mechanism winding tighter, detuned FM stabs on the offbeat, a low tone rising very slowly underneath the whole piece, closing in, the trap is being set and it is not on you, one clear musical idea that develops over the piece and then stops, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 126 BPM, fast and insistent, driving eighth note pulse, instrumental, no vocals
```

### 12.3 `jefe` — 3 canciones, 1 de salida

**`jefe_peso` es la toma de COMBATE que salió lenta**, con su prompt escrito a posteriori para poder repetirla — y lleva dentro `patient menace`, que es la palabra que la produjo cuando estaba donde no tocaba. Es el caso al derecho de la regla de `CLAUDE.md` sobre no iterar generaciones: si sale algo bueno que no era lo que pedías, el trabajo es encontrarle su sitio, no volver a tirar.

**`jefe_proceso`** — 108 BPM · plana

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, boss theme, heavy detuned FM brass stabs, tritone interval, relentless sixteenth note bass, dry mechanical drums, one distant choir pad far back in the mix, oppressive and inevitable, no heroism, no triumph, no victory, the feeling of a process that cannot be killed, flat and even dynamics from start to finish, no build, no climax, no drop, single key, no modulation, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 108 BPM, instrumental, no vocals
```

**`jefe_peso`** — 76 BPM · plana · slow, heavy, half-time feel, unhurried

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, slow and heavy, enormous detuned FM bass hits landing far apart, a long low drone between them, dry cavernous drums played sparingly, confident and unhurried, something far bigger than you taking its time, patient menace, menacing swagger, no heroism, no triumph, flat and even dynamics from start to finish, no build, no climax, no drop, single key, no modulation, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 76 BPM, slow, heavy, half-time feel, unhurried, instrumental, no vocals
```

**`jefe_bucle_roto`** — 112 BPM · plana

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, a boss theme assembled from a pattern that keeps restarting one beat too early, detuned FM brass and metal, dry hard drums, the phrase never completes before it begins again, claustrophobic, wrong, no heroism, no triumph, flat and even dynamics from start to finish, no build, no climax, no drop, single key, no modulation, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 112 BPM, instrumental, no vocals
```

### 12.4 `mapa` — 3 canciones, 1 de salida

**`mapa_calculo`** — 84 BPM · plana

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, cold minimal arpeggio on a hollow FM patch, mechanical ticking pulse, one low cheap MIDI string pad, no melody, calculating, waiting, faint dread, nothing threatening yet, flat and even dynamics from start to finish, no build, no climax, no drop, single key, no modulation, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 84 BPM, instrumental, no vocals
```

**`mapa_espera`** — 72 BPM · plana

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, almost ambient, one cheap MIDI string pad holding an unresolved chord, a slow mechanical tick, faint disk activity in the background, no arpeggio, no melody, the machine is idle and thinking about something, flat and even dynamics from start to finish, no build, no climax, no drop, single key, no modulation, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 72 BPM, instrumental, no vocals
```

**`mapa_ramas`** — 88 BPM · plana

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, two cold FM arpeggios in different registers that never line up with each other, dry ticking pulse underneath, no melody, indecision, two paths, neither is good, flat and even dynamics from start to finish, no build, no climax, no drop, single key, no modulation, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 88 BPM, instrumental, no vocals
```

### 12.5 `escritorio` — 2 canciones, 1 de salida

**`escritorio_reposo`** — 60 BPM · plana

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, sparse dark ambient, almost silent, a single slow detuned FM bell every four bars, deep sub drone, distant hard drive seek noise and fan hum used as percussion, one unresolved minor second held too long, vast empty room, patient, waiting, nothing is happening and that is wrong, flat and even dynamics from start to finish, no build, no climax, no drop, single key, no modulation, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 60 BPM, instrumental, no vocals
```

**`escritorio_ventilador`** — 56 BPM · plana

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, the sound of a machine left on overnight, deep sub drone, fan hum, occasional distant relay click, one very faint detuned FM tone appearing and disappearing, almost no music at all, empty, cold, nobody is here, flat and even dynamics from start to finish, no build, no climax, no drop, single key, no modulation, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 56 BPM, instrumental, no vocals
```

### 12.6 `tienda` — 2 canciones, 1 de salida

**`tienda_refugio`** — 70 BPM · con forma

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, warm but wrong, slow detuned music box, one cheap MIDI harp, major key that keeps sliding flat, comforting and not quite right, very sparse, too much reverb for such a small room, safe for now, one clear musical idea that develops over the piece and then stops, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 70 BPM, instrumental, no vocals
```

**`tienda_trato`** — 66 BPM · con forma

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, a slow lopsided waltz on a cheap MIDI harpsichord, one warm pad underneath, friendly on the surface and slightly off underneath, the tuning drifts flat every few bars, small room, low ceiling, someone is being nice to you for a reason, one clear musical idea that develops over the piece and then stops, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 66 BPM, instrumental, no vocals
```

### 12.7 `recuperado` — 1 canción

**La única que no es una lista, y es una decisión.** Si se baraja con otras deja de ser LA pieza. Suena entera, con la mesa parada, detrás de la carpeta `RECUPERADO/`, y es la única del juego a la que se le permite ser bonita.

**Y es la que menos falta hace regenerar:** la toma que hay funciona a 68 s. No se tira hasta que algo la supere de verdad, que es la regla de `CLAUDE.md`: si una tanda no supera a lo que ya está, no entra.

**`recuperado`** — 56 BPM · con forma

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, fragile and beautiful, a single unfinished melody on a detuned music box, one distant detuned choir pad, long silences between phrases, the melody stops mid-phrase and starts over from the beginning, never reaching its final note, melancholy, tender, something was here and is not here now, one clear musical idea that develops over the piece and then stops, starts immediately with the arrangement already playing, no fade in, no long intro, ends within two bars of the last phrase, short natural decay, no long fade out, no final cadence, the ending is unresolved, around 56 BPM, instrumental, no vocals
```

### 12.8 Las dos que terminan y nunca fueron bucle

No llevan F —su final ES la pieza—, ni P ni V, y aquí la
duración va al MÍNIMO. Son las mismas de siempre: no las toca el
cambio de bucles a listas porque nunca fueron un bucle.

**`arranque`**

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, a short startup chime for a fake operating system, four notes on a warm detuned FM pad, rising, the last note is slightly out of tune and held a beat too long, then silence, 4 seconds, instrumental, no vocals
```

**`tilt`**

```
1990s PC dungeon crawler soundtrack, OPL3 FM synthesis, Adlib and Sound Blaster timbres, tracker module music, cheap General MIDI patches, Roland SC-55, detuned, hollow metallic tones, dry and close, lo-fi 22 kHz, dark and cold, abrupt system failure sting, descending detuned FM tones collapsing into each other, one low hit, hard digital cut to absolute silence, dead air after, 5 seconds, no music, no resolution, instrumental, no vocals
```

---

## 13. LOS PUENTES — archivados, y por qué

*Idea de Daniel (21-ago), tumbada por Daniel (23-ago) con el cambio de
planteamiento: "en vez de hacer loops o puentes, vamos cambiando de canciones".*

Un puente era un sonido de dos segundos —un disco duro arrancando, un pitido de
placa— que sonaba ENCIMA del cruce entre dos piezas. No para casar tono ni
tempo, que no se le puede encargar a un generador, sino para **dar permiso al
oído**: si algo pasa por delante en el momento del cambio, deja de oírse como un
corte y pasa a oírse como un evento. La ficción lo regalaba: esto es un sistema
operativo, y cambiar de música es cambiar de programa.

**Por qué se archivan y no se hacen:**

- **Dentro de un momento ya no hay costura que tapar.** El empalme que peor
  sonaba era el del bucle sobre sí mismo, y ese ha desaparecido: una canción
  acaba y empieza otra.
- **Entre momentos sigue habiendo cambio**, y ahí el cruce de 0,8 s de
  `NodoMusica` ya funciona. Si molesta cuando el reproductor esté montado,
  esto se reabre: el diseño está entero y los cuatro prompts estaban escritos.
- **Y hay una vía que no cuesta ninguna generación**, por si se reabre: un
  puente dura dos segundos y hay tomas guardadas en `Desktop/Musica`. La cola
  de cualquiera —el trozo que se tira— ya es material de puente con el timbre
  garantizado, porque ES la banda sonora.

      ffmpeg -ss <segundo> -t 2 -i <toma>.ogg -af "afade=t=out:st=1.9:d=0.1" puente.ogg

**Los cuatro que harían falta, si se reabre:** `puente_entrar` (mapa → mesa),
`puente_salir` (mesa → mapa), `puente_caza` (el único que es un premio) y
`puente_ventana`. Cuatro y no nueve, porque **un puente no describe de dónde
vienes: describe qué acaba de pasar.**

---

## 14. EL REPRODUCTOR, LAS LISTAS Y LOS DESBLOQUEABLES

Lo que abre el cambio de planteamiento, y es más de lo que costaba.

### 14.1 El reproductor vive en la cáscara, y eso no es un adorno

`prompts_canciones.md` ya decía que las piezas-archivo van *"en `MUSICA/`, una
carpeta del escritorio falso, con su reproductor cutre"*. **Ese reproductor pasa
de ser el sitio donde se abren cuatro curiosidades a ser el sistema de música
del juego entero.**

Lo que hace, y es todo:

- **Encadena.** Cuando una canción acaba, pone la siguiente de la lista del
  momento. Baraja sin repetir hasta agotar la lista, para que dos runs seguidos
  no empiecen igual.
- **Se pregunta el momento cada fotograma**, no se enciende al cambiar de
  pantalla. Es el invariante que ya está en `CLAUDE.md` y no cambia: lo único
  que cambia es que ahora la respuesta es una lista, no una pieza.
- **Y se puede abrir.** Es una ventana del sistema operativo falso con la lista
  de ficheros, y el jugador puede poner la que quiera. Eso es lo que convierte
  el catálogo en algo que se mira.

**Dos avisos de este repo que le caen encima directos:**

1. **Un identificador no es un rótulo.** La clave es `combate_averia` y **eso no
   es lo que se dibuja en la ventana**. Cada canción necesita su nombre de
   fichero de ficción, y esa es una decisión de la tanda del reproductor, no de
   esta. Aquí solo van las claves.
2. **El `width` de `draw_string` recorta.** Una lista de dieciocho nombres
   dentro de una ventana es exactamente la forma en que aparecieron "Direc" y
   los cuarenta y un nombres de reliquia cortados.

### 14.2 Cuántas canciones, y cuántas de salida

| momento | lista | de salida | por qué ese número |
|---|---|---|---|
| `combate` | 4 | 2 | el 80 % de la partida: es donde antes se notaba la repetición |
| `caza` | 3 | 1 | se ve dos veces por run, así que una tercera ya es sorpresa |
| `jefe` | 3 | 1 | tres jefes, y que cada uno tenga la suya es gratis |
| `mapa` | 3 | 1 | poco tiempo en pantalla, pero muchas veces |
| `escritorio` | 2 | 1 | casi silencio: dos ya son variedad |
| `tienda` | 2 | 1 | cuando haya tienda |
| `recuperado` | **1** | 1 | **no se baraja**: si sale sorteada deja de ser LA pieza |

**Total: 18 canciones, 8 de salida.** O sea que **más de la mitad de la banda
sonora es desbloqueable**, y esa proporción es la decisión: si solo se
desbloquearan dos o tres, sería un adorno.

### 14.3 Los desbloqueables, y la trampa que traen

Cada canción que no está de salida es un fichero que aparece en `MUSICA/`. Se
gana jugando, y en la ficción es lo mismo que `RECUPERADO/`: **un fragmento
rescatado de la memoria antes de que el reinicio lo borre** (`PROPÓSITO.md` §2).

Lo que hay que decidir al escribir cada hueco, y por eso está aquí y no en la
tanda del reproductor:

> **La primera de cada lista es la que se oye siempre, así que es la que MENOS
> puede llamar la atención. Las desbloqueables son las raras y las bonitas.**

Es lo contrario de lo que pide el instinto —la tentación es poner la mejor de
salida— y es lo que hace que desbloquear se note. Por eso `combate_maquina` es
la neutra y `combate_campanas` y `combate_averia` van detrás de un desbloqueo.

**Y la trampa, que es de la familia del modificador que no es una mecánica:**
un desbloqueable de música **no cambia ningún número**, así que no puede
diagnosticarse por balance ni verse en una prueba. Si no se oye que ha entrado
una canción nueva, no ha entrado. **Que aparezca un fichero en `MUSICA/` es la
mitad del trabajo; la otra mitad es que suene ese día.**

### 14.4 Lo que hay que tocar en `NodoMusica`

Hoy `PIEZAS` es una tabla de ocho filas con `db`, `bucle` y `segundos`, y es un
**candado**: la batería comprueba que no hay ni un OGG fuera de la tabla ni una
fila sin archivo. Eso se conserva tal cual —es la misma avería del wav generado
y sin enganchar— y por debajo cambia:

- **`bucle` deja de ser verdad en casi todas.** Solo las dos que terminan la
  siguen usando, y ahora la usan al revés: son las únicas que NO encadenan.
- **`segundos` sigue siendo el candado del recorte** aunque ya no haya recorte:
  una canción que se sube mal al repo sigue sin dar error.
- **Entra la lista.** El momento deja de nombrar una pieza y pasa a nombrar un
  grupo, y `_musica_que_toca()` devuelve el grupo.
- **Y entra el estado de desbloqueo**, que es del guardado, no de la mesa.

**El cruce de 0,8 s se queda para los cambios de momento**, y **no se usa entre
canciones de la misma lista**: ahí una acaba y otra empieza, que es justamente
lo que se ha comprado con todo esto.
