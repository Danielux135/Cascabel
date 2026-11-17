---
name: musica-sonido
description: "Invariantes y trampas de Cascabel sobre audio: música (NodoMusica, musica.py, prompts_musica_gen.py, assets/prompts_musica.md, tomas de Suno, listas de canciones, BPM, empalmes, OGG) y efectos (NodoSonido, sonidos.py, sonidos_pruebas.py, el banco de prototipos, reimportar wav). Cárgala antes de tocar render/nodo_musica.gd, render/nodo_sonido.gd o esos scripts, antes de escribir un prompt de Suno, de medir o elegir una toma, y antes de diseñar o enganchar un sonido."
---

# Música y sonido

Texto movido LITERAL desde `CLAUDE.md` el 17-nov-2026: cada entrada conserva sus
medidas y las citas de Daniel y Fátima, que es lo que vale. Aquí no se resume.

- **Los invariantes son decisiones cerradas.** No se reabren sin que Daniel o
  Fátima lo pidan.
- **Una trampa nueva de este tema se escribe AQUÍ**, con su medida y su cita, y
  no en `CLAUDE.md`. Si es un invariante nuevo, además lleva su línea allí.
- Donde un texto diga "está en `CLAUDE.md`" o "ver Trampas", ahora es una de
  estas skills: el índice está en `CLAUDE.md`.

Vecinas: `gdscript-bateria` (una señal que nadie escucha es un evento mudo) y `export-web` (en web el audio arranca distinto: `WEB.md`).

## Los dos scripts de sonido y el banco

Se generan, no se dibujan ni se editan a mano:

| Script | Qué hace |
|---|---|
| `python3 sonidos.py` | los sonidos sintetizados (y luego hay que reimportar) |
| `python3 sonidos_pruebas.py` | **el banco de prototipos**: sonidos que aún no dispara nadie, en `assets/sonido_pruebas/`. Ver abajo |

**`sonidos.py` y `sonidos_pruebas.py` están separados por un candado, no por
orden.** La batería falla si el juego pide un wav que no existe Y si existe un wav
que el juego no pide: un wav generado y sin enganchar es un evento mudo esperando,
que es la avería que abrió la tanda 0h2. Eso deja sin sitio a lo que hay que **oír
antes de construir**, y ese sitio es el banco. La regla: **un sonido vive en el
banco mientras no exista la cosa que lo dispara; el día que exista, su receta se
MUEVE a `sonidos.py` y su ajuste a `nodo_sonido.gd`, en el mismo commit.** Nunca
antes, nunca en los dos sitios.

## Invariantes

- **NINGUNA pieza de audio del juego lleva voz.** Decisión de Fátima (19-ago):
  se probó con voz —letra en castellano, muestra de 8 bits, tarareo, locutor—
  en las piezas-archivo de `MUSICA/` (`assets/prompts_canciones.md`) y se
  descartó por completo. La categoría de piezas-archivo se mantiene —siguen
  siendo ficheros que el jugador encuentra y abre, no bucles de fondo—, pero
  **instrumental, no vocals** va en todos los prompts sin excepción, igual que
  en `prompts_musica.md`. Si un candidato de Suno sale con voz, muestra vocal
  o algo que se le parezca, se descarta y se regenera: no se recorta la voz
  después.

- **LA MÚSICA SE PREGUNTA CADA FOTOGRAMA, NO SE ENCIENDE AL CAMBIAR DE
  PANTALLA.** `VistaMesa._musica_que_toca()` mira el estado y dice qué toca;
  `NodoMusica.poner` con lo que ya suena no hace nada. La otra forma —que cada
  sitio que cambia de pantalla ponga su pieza al pasar— es la avería de la caza
  que cruzaba de un combate al siguiente: **un estado que se enciende en un
  sitio y hay que acordarse de apagar en otro acaba puesto donde no toca**.
  Preguntando, no hay nada que se quede encendido, y el orden de los casos ES
  la prioridad. Las dos únicas que mandan sobre eso son las que TERMINAN,
  `arranque` y `tilt`: mientras suenan no se dejan pisar, porque si no el
  escritorio se come al arranque en el primer fotograma.

## Trampas de música

### LA MÚSICA NO SE LOOPEA: SE ENCADENAN CANCIONES (ago-2026)

**Decisión de Daniel (23-ago):** *"en vez de hacer loops o puentes, vamos
cambiando de canciones"*. Cada momento del juego tiene una LISTA y un
reproductor de la cáscara las encadena. Es lo que hace que las cuatro trampas
de música de abajo sigan siendo verdad y ya no lleven al mismo sitio: **léelas
como el porqué, no como el método.**

Lo que lo tumbó no es que el bucle no funcionara, es **lo que costaba**. El
arreglo medido —repetir la misma sección dieciséis veces— exigía el deslizador
de duración al máximo, y ahí es donde una toma se desmadra: cambia de estilo y
**se pone a cantar**, que es el invariante de que ninguna pieza lleva voz roto
por el propio remedio. Un arreglo cuyo precio es romper un invariante no es un
arreglo.

**Y de ahí sale una regla que no es de música:** cuando el remedio de un
problema medido empieza a pedir condiciones extremas, lo que hay que volver a
mirar es el PLANTEAMIENTO, no el remedio. Es la hermana de *"un objetivo
numérico escrito antes de jugar nada es una hipótesis, no un criterio"*.

**Y la avería que destapó la decisión, que es de prompts y no de bucles: UN
PROMPT QUE SE CONTRADICE A SÍ MISMO ELIGE POR TI.** El de `combate` pedía
`driving` y `relentless` a la vez que `patient menace`, `sustained low drone` e
`hypnotic`; ganó la mitad lenta y salió una pieza de combate con cara de jefe.
Es la misma familia que *"en un prompt con imagen de referencia gana el texto"*,
pero sin imagen: **texto contra texto, y no avisa** — la toma sale bien hecha, y
lo que está mal es que es de otra pieza. De ahí sale que **el tempo se pida con
palabras también en las que no son rápidas**: `around 96 BPM` no impide que una
toma salga a medio tiempo, y hasta hoy eso solo se hacía en `caza`, que era la
única que se sabía que fallaba. Fallaba igual en la que suena el 80 % de la
partida.

Lo que sobrevive entero y hay que seguir haciendo: **el timbre común pegado a
todos los prompts** (con listas trabaja el doble: es lo único que impide que
seis canciones de combate suenen a seis juegos), **medir el archivo en vez de
fiarse del prompt**, y **generar varias tomas de golpe con el mismo prompt**.
Con intentos infinitos eso no se relaja: lo que cambia no es el prompt, es
cuántas tiras antes de elegir.

### EL BPM QUE PEDISTE EN EL PROMPT ES UNA HIPÓTESIS (ago-2026)

`prompts_musica.md` §2 pega a todos los prompts un bloque que dice `exactly NN
BPM`, y explica por qué es lo primero que hay que exigir: **sin tempo fijo no
hay rejilla de compases, y sin rejilla no hay dónde cortar**. Todo correcto. Lo
que no dice es que Suno lo obedece a medias.

Medidas las catorce tomas, **cinco de las siete piezas salieron a un tempo que
no es el que se pidió**. `caza` pedía 120 y las dos tomas dieron 83,4 y 80,7;
`recuperado` pedía 56 y su toma buena va a 136. Y como el compás sale del BPM,
cortar con el número del prompt es cortar FUERA de frontera de compás — o sea
exactamente el clic que el bloque L existía para evitar.

**La regla: el BPM de un prompt es lo que se pidió, no lo que hay.** Se mide
sobre el archivo antes de cortar nada, y lo medido manda. Es la misma familia
que "un parámetro de tacto se mide contra lo que la mesa PRODUCE": el número
escrito es la hipótesis y el material es el dato.

**Y el corolario, que es de dónde salió esto:** el detector confunde el pulso
con el medio pulso constantemente —`jefe` salió a 52,7 contra 108 pedidos, que
es la mitad justa— así que el doble y la mitad cuentan como el mismo tempo. Un
detector que no lo contemple marca como incumplidas piezas que están bien.

### Un bucle no se juzga oyéndolo: se juzga en el EMPALME (ago-2026)
*Vale para el empalme entre dos canciones seguidas igual que valía para el
cierre de un bucle: lo que decide es dónde caen los golpes, no el timbre.*


La primera versión de `musica.py` puntuaba el corte comparando el espectro
medio del final con el del principio, y dio **de 0,94 a 0,99 en las catorce
tomas**: una medida que no separa nada. La causa está escrita en el propio
documento que la pedía — §2 pide piezas PLANAS, "cualquier trozo suena como
cualquier otro"—, así que el timbre medio es el mismo en toda la pieza y no
dice nada del corte.

Lo que distingue un bucle que cierra de uno que no es **dónde caen los golpes**,
y eso es tiempo. Midiendo la correlación de la envolvente de onsets entre lo que
viene DESPUÉS del final y lo que viene DESPUÉS del inicio, la misma tabla se
abre de **−0,15 a 0,91**. Es la avería de `sonidos.py` otra vez —"una medida de
timbre que ignora el tiempo no sirve para decidir si dos sonidos se confunden"—
y esta vez en la costura en vez de en el timbre.

**Y probado y descartado:** repartir el peso según la fuerza del pulso, para las
piezas ambientales donde la costura por golpes no mediría. La fuerza de pulso
sale de 0,645 a 0,897 en las catorce, o sea que no separa ambientales de
rítmicas: era un mando que no tocaba nada. La contradice además el dato que iba
a proteger — si en `escritorio` no hubiera nada que correlacionar, sus dos tomas
darían las dos cerca de cero, y dan +0,855 y −0,152.

**Lo que sí hace falta es el mosaico**, que aquí es de oído: `musica.py mosaico`
saca cada bucle repetido tres veces, porque el empalme solo existe cuando el
archivo vuelve a empezar. Es lo mismo que montar el mosaico 6×6 antes de copiar
una hoja de nueve trozos al repo.

### PEDIR "REPETITIVO" NO PIDE QUE LA SECCIÓN VUELVA (ago-2026)
*El remedio que sale de aquí —el bloque R— está muerto; el diagnóstico no.
Sigue explicando por qué ningún corte convencía, y de ahí salió la decisión de
dejar de cortar.*


*La causa de que ninguno de los ocho bucles acabe de convencer, y estuvo
escondida detrás de cuatro métricas en verde.*

`prompts_musica.md` §2 pega a todos los prompts un bloque L con `minimal
variation, repetitive ostinato, no build, no climax`. Suno lo obedeció — y aun
así **ninguna de las catorce tomas contiene un bucle**. Medida la
autocorrelación a distancia de bucle, o sea 20, 40, 60 y 80 segundos:

| toma | 20 s | 40 s | 60 s | 80 s |
|---|---|---|---|---|
| `combate_b` | −0,00 | +0,05 | −0,02 | −0,02 |
| `caza_a` | −0,18 | −0,07 | −0,00 | — |
| `mapa_a` | +0,04 | +0,01 | −0,03 | +0,01 |

Cero en todas. Y sin embargo **a escala de COMPÁS la repetición es altísima**:
el groove de `caza` se parece a sí mismo 0,80 cada 2,88 s. O sea que el bloque L
se cumple perfectamente con **un groove constante encima de música que avanza y
no vuelve nunca**. "Repetitivo" describe la textura; no dice nada de la forma.

De ahí sale la avería entera: **un corte largo empalma dos sitios distintos de
una pieza que avanza**. Por eso `caza` suena mal cortada teniendo sus cuatro
criterios en verde —costura 0,844, nivel 0,976, plana a 1,7 dB, armonía
0,991—: los cuatro miran ventanas de cuatro segundos, y a cuatro segundos el
groove SÍ es el mismo. Lo que no casa es la música, que a los treinta segundos
ya está en otro sitio.

**La regla: para que haya bucle hay que pedir la REPETICIÓN DE LA SECCIÓN, en
compases y con número.** El bloque R de §11 lo dice así — *"the exact same
8-bar phrase repeated identically at least eight times"*, más `no fills, no
turnarounds` (el relleno de batería al cerrar frase es la forma estándar de que
dos repeticiones no sean idénticas) y `the arrangement is frozen` (Suno mete y
saca capas por su cuenta).

**Y el corolario que vale para toda esta lista: una medida de empalme no puede
certificar un corte si el material no se repite.** Sirve para descartar los
malos y nada más. Cuando las cuatro métricas dicen que sí y la oreja dice que
no, lo que hay que poner en duda es si están midiendo la escala correcta —
aquí, cuatro segundos contra treinta.

### Concatenar OGG con `-c copy` no concatena nada (ago-2026)

El mosaico de audio —cada bucle repetido tres veces, para oír el empalme— se
montaba con `ffmpeg -f concat -c copy`. **Y los catorce salieron rotos:** sonaba
un ciclo y se quedaba pillado. Lo cazó Daniel oyéndolos.

Ogg no se concatena copiando. Lo que queda son tres bitstreams ENCADENADOS, cada
uno con su serial y sus tiempos empezando de cero, y el reproductor toca el
primero y para. La cabecera lo cantaba: `combate_b_x3` declaraba 102 s con 120 s
dentro. Se arregla reencodificando (`-c:a libvorbis`).

**Lo que lo hace peor que un bug normal: el fallo se disfraza de lo que la
herramienta iba a medir.** Un mosaico de bucles que se queda pillado se lee como
"el bucle no cierra", que es exactamente el juicio que se estaba pidiendo. Es de
la misma familia que el resto de esta lista —algo que no da error y miente sobre
otra cosa— y por eso ahora se comprueba: **un archivo de audio generado se mide
decodificándolo entero, no leyendo su cabecera**, porque la cabecera es justo lo
que sale mal.

### Un bucle no dura lo que dice el documento: dura lo que da la pieza (ago-2026)
*Ya no se cortan bucles, así que el largo lo pone la canción entera. Lo que
sigue vivo es el criterio: **no metas la duración en la puntuación**, elige
entre los que cumplen y deja que el material decida el largo.*


`prompts_musica.md` §2 pedía ciclos de 20 a 40 s, y las ocho piezas se cortaron
así. Daniel las oyó: *"me parecen muy cortos"*. Subido el techo a 90 s, **la
medida le da la razón en unas y se la quita en otras**, que es lo que hace que
esto valga la pena escribirlo:

| pieza | 20-40 s | hasta 90 s |
|---|---|---|
| `recuperado` | 0,182 | **0,740** a 68 s — y CAMBIA DE TOMA |
| `jefe` | 0,686 | **0,795** a 62 s |
| `mapa` | **0,905** | 0,647 a 68 s |
| `combate` | **0,891** | nada mejor, y su toma dura 141 s |

O sea que **el largo bueno es una propiedad de la música, no un número del
documento**. `recuperado` es el caso que lo explica: su prompt pide frases
largas que no resuelven, así que a 34 s el corte caía a media frase y ninguna de
sus dos tomas cerraba; con sitio para una frase entera, la toma que se había
descartado por "no repetirse" pasa a ser la buena.

**Y el criterio que salió de ahí, que es lo reutilizable:** no se mete la
duración en la puntuación —sumar segundos y correlaciones obliga a inventarse
una escala entre cosas que no se parecen— sino que se elige **el corte más largo
de entre los que cierran casi tan bien como el mejor**. Las piezas que no dan
más de sí se quedan cortas ellas solas, sin escribirlo en ningún sitio.

**Ojo con filtrar por un solo criterio:** la primera versión de esa regla miraba
solo la costura y eligió para `caza` y `tienda` cortes con **12 dB de salto de
volumen** en el empalme. Un bucle que casa de golpes y da un bajonazo en cada
vuelta es peor que un clic. Cuando un criterio compuesto se sustituye por uno
simple, hay que volver a mirar qué se quedó fuera.

## Trampas de sonido

### Un sonido descendente más no se distingue: mira la FORMA, no el tono

Al diseñar el sonido de caerse, la mesa ya tenía tres sonidos que bajan de tono
(`drenaje`, `platillo`, `rampa_salida`) y dos graves sucios (`ataque`,
`rampa_fuerte`). El primer candidato salió al **0,98 de parecido espectral** con
`rampa_fuerte`.

Lo que lo arregló no fue mover frecuencias: fue **la envolvente**. Los seis
sonidos viejos tienen el pico de energía en el primer instante —se APAGAN—;
una caída **termina en un golpe**, porque hay suelo. Con el impacto retrasado
130 ms, el pico cae en el tramo 5 de 10 y es el único del juego, con
`rampa_fallada`, que llega tarde. De ahí el parámetro `retardo` de `sonidos.py`.

**Y ojo con el método**: el 0,98 contra `rampa_fuerte` era un espejismo del
espectro medio, que promedia el tiempo — o sea justo lo único que los separaba.
Comparados en los primeros 100 ms, donde el oído decide, el parecido cae a 0,74
contra otro sonido distinto. **Una medida de timbre que ignora el tiempo no
sirve para decidir si dos sonidos se confunden.**

- **Regenerar un wav no basta: hay que reimportarlo.** Godot sirve la copia
  de `.godot/imported/`, así que tras `python sonidos.py` el juego y las
  pruebas siguen oyendo el sonido viejo. Hay que lanzar
  `Godot ... --headless --path C:\dev\tilt-os --import` antes de probar.
