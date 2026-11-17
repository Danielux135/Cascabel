---
name: animacion-sprites
description: "Invariantes y trampas de Cascabel sobre animación por fotogramas: cortar, estabilizar y pulir una tira con anim.py, revisar.py, el mapa de movimiento, HojaAnimada.CATALOGO, Reproductor y sus cadencias, y el retrato criatura+cáscara. Cárgala antes de tocar anim.py, render/hoja_animada.gd o render/reproductor.gd, antes de cortar o integrar una hoja de animación (cr_brasa, cr_calavera...), y cuando una animación hierva, tiemble, cojee o salga en blanco."
---

# Animación de sprites y `anim.py`

Texto movido LITERAL desde `CLAUDE.md` el 17-nov-2026: cada entrada conserva sus
medidas y las citas de Daniel y Fátima, que es lo que vale. Aquí no se resume.

- **Los invariantes son decisiones cerradas.** No se reabren sin que Daniel o
  Fátima lo pidan.
- **Una trampa nueva de este tema se escribe AQUÍ**, con su medida y su cita, y
  no en `CLAUDE.md`. Si es un invariante nuevo, además lleva su línea allí.
- Donde un texto diga "está en `CLAUDE.md`" o "ver Trampas", ahora es una de
  estas skills: el índice está en `CLAUDE.md`.

Vecina: `arte-sprites-ia` (prompts, recorte del magenta, paleta, legibilidad a 64 px). Casi siempre hacen falta las dos.

## Invariantes

- **LA CRIATURA VA DELANTE DE LA CÁSCARA, y eso NO es indiferente.** En el
  retrato de 64 de la preparación se dibuja primero la cáscara y encima la
  criatura: así las manos de `cr_calavera` se agarran al borde de la ranura y
  las dos capas se leen como UN bicho asomándose. Al revés la cáscara la tapa
  **entera** y lo que queda es una bola con una ranura negra — el bicho
  desaparece y no da ningún error. Mirado en un mosaico de las dos criaturas
  contra tres cáscaras antes de escribir la línea, que es lo que costó dos
  minutos y habría costado una sesión al revés.

- **Una hoja de fotogramas se pide por CATÁLOGO y la batería sujeta el candado.**
  `HojaAnimada.CATALOGO` dice qué carpetas y qué filas pide el juego, igual que
  `NodoSonido.AJUSTES` con los wav, y hay dos pruebas que comprueban que no
  queda ni una carpeta ni un PNG en disco fuera de la tabla. Es literalmente la
  avería que abrió la tanda 7: `cr_brasa` y `cr_calavera` llevaban cortadas,
  limpias y con sus ocho fotogramas **sin que las cargara nadie**.

## Trampas

### Un generador NO sabe repetir un dibujo ocho veces (ago-2026)

Y por eso hay una parte que no se arregla con prompts. La segunda hoja de
`cr_calavera` pedía *"everything else must be pixel-identical in all eight
cells"* y aun así **el 20-42 % de los píxeles cambia entre fotogramas, con la
silueta bailando entre 377 y 1.841 px**. A 64 px eso no se lee como animación,
se lee como que el sprite hierve.

**Descartado antes de culpar al arte:** que fuera el recorte. Se cortó a paso
uniforme entero en vez de por centroide y sale igual, 49 % contra 51 %. El
temblor viene de la hoja.

Se arregla en la herramienta, no pidiendo otra hoja. `anim.py --estabilizar`
(por defecto):

- Calcula el fotograma **MODA** — el color más repetido de cada píxel a lo largo
  del bucle. Ese es el dibujo que el generador intentaba repetir.
- Cada fotograma conserva solo los píxeles que se apartan mucho de la moda; el
  resto vuelve a ella. El movimiento de verdad se aparta mucho y sobrevive; el
  ruido de redibujado se aparta poco y desaparece.
- **Moda y no media**, porque son entradas de una paleta de 33 y promediar
  inventaría colores que no están.
- **Y nunca borra tinta**: solo devuelve a la moda un píxel opaco en los dos
  sitios. Sin esa condición se comía las chispas sueltas de `cr_brasa`, que solo
  salen en uno o dos fotogramas y son arte. Un píxel que aparece o desaparece es
  movimiento por definición.

Medido: la calavera pasa de 578 a 333 px de cambio por fotograma y el 87 % de la
tinta vuelve a la moda; la llama conserva su movimiento (68 %).

### El mapa de movimiento: contar píxeles no basta, hay que ver DÓNDE

La hoja mala de `cr_calavera` cambiaba entre 867 y 1.293 px por fotograma —
números buenísimos, iguales que los de la hoja buena de `cr_brasa`. Y estaba
mal: se movía el cráneo entero en vez de solo las cuencas.

`anim.py` saca `_movimiento.png`: pinta encima del primer fotograma qué píxeles
cambian a lo largo del bucle. En `cr_brasa` se enciende el borde de la llama y el
centro se queda oscuro; en la calavera se enciende **todo, mandíbula incluida**.

**Se mira contra lo que pedía el prompt.** Si se ilumina algo que debía estar
quieto, la hoja se vuelve a generar. Es de la misma familia que el mosaico antes
de integrar: la comprobación que el ojo no hace solo.

### Una tira de animación no se corta en rejilla fija (ago-2026)

`procesar.py --tira N` parte la hoja entera en N columnas iguales, y eso da por
hecho que el generador centró cada fotograma en su columna. **No lo hace.**
Medido sobre la hoja de `cr_brasa`: las bases de las llamas caen a 15,6 / 9,1 /
7,2 / 6,8 / 4,1 / 0,1 / −4,0 / −9,3 px del centro de su celda — **24,9 px de
recorrido, 7,5 px a tamaño 64**. Un baile visible.

Ojo, que `--tira` sigue siendo mejor que el recorte por silueta, que saca cada
fotograma con la caja de su propio dibujo. El problema es que arregla la mitad.

Lo correcto está en **`anim.py`**: ventana vertical común anclada al suelo,
horizontal por el **centroide de la base** de cada fotograma (el 25 % inferior de
la tinta), y **una sola escala** sacada del fotograma más alto. Centrar por la
caja entera tampoco vale: se llevaría por delante el movimiento de las puntas,
que es justo lo que se ha pedido dibujar.

**Y una tira se comprueba contando cuánto cambia cada fotograma respecto al
siguiente.** Ocho copias con un píxel movido no dan error y no se ven hasta que
están en el juego. En `cr_brasa`: de 440 a 1.159 px de 4.096.

### El halo del fondo se vuelve VIOLETA ARCANO al cuantizar (ago-2026)

La hoja de `cr_brasa` salió con 61 px de arcano en una criatura de fuego, y
`CONTEXTO.md` reserva ese violeta para lo mágico y lo pide con cuentagotas.

No lo dibujó la IA: **el fondo magenta no acaba de golpe**. Deja un borde a 315°
de tono con el fondo a 299,8°, y `procesar.py` corta a 14°, así que el halo
sobrevive como dibujo y al cuantizar cae en el violeta.

**Ensanchar el margen de tono NO lo arregla:** de 14° a 28° el arcano baja de
5.585 px a 833 y se come 5.943 px de llama. El halo degrada hasta el rojo y no
hay corte limpio.

Lo que lo arregla: **sacar los dos violetas de la paleta al cuantizar** una hoja
que no lleva magia. El halo cae al rojo más cercano, que es lo que debe ser el
borde de una llama. `anim.py` lo hace por defecto; `--con-arcano` lo devuelve
para `cr_espectro` y `cr_sombra`.

*Y una hipótesis que se probó y era falsa, anotada para que no se vuelva a
intentar: sangrar el color del objeto sobre el fondo antes de reducir, por si
`Image.BOX` metía magenta en el borde al promediar RGB y alfa por separado.
Cambia **0 px** — el umbral de alfa a 128 tira esos píxeles antes de que
lleguen.*

### La cura de una criatura es la avería de la otra (ago-2026)

`anim.py` saca los violetas de la paleta al cuantizar para que el halo del fondo
magenta caiga al ROJO, que es lo que debe ser el borde de una llama. En una
criatura de HUESO ese mismo halo cae al rojo y deja **un punto de sangre entre el
cráneo y la mano** — 25 px, y Daniel lo vio a la primera.

Y no es sal: viene en grupos de 3 y 4 px, así que tienen vecinos de su color y un
filtro de píxeles sueltos no los toca (medido: de 25 baja a 24). Lo que lo
arregla es la paleta, con `--fuera 8C2E2E,C74A3C`: quitando los rojos, el halo
cae al tono de hueso más cercano. **De 25 px a 0.**

**La regla: un arreglo de color escrito para una criatura hay que volver a
juzgarlo en la siguiente.** El mecanismo de `--con-arcano` ya lo decía a medias;
ahora es general.

*(Y de la misma tanda, dos arreglos más de `anim.py`, cada uno de un fallo real:
**el recorte por tramo**, porque la ventana cuadrada se calcula con el ALTO y en
un bicho más alto que ancha su celda se trae un trozo del fotograma vecino —
salía como barritas flotando a los lados—; y **`--contorno`**, que pinta todo el
perímetro con el tono más oscuro del sprite, porque al generador se le olvida
entre el 29 % y el 45 % del borde.)*

### Post-procesar sí arregla lo mecánico (y no, lo mal dibujado)

*Matiza la regla que quedó escrita demasiado ancha tras la v2.*

- **NO se arregla con un script lo MAL DIBUJADO**: un personaje equivocado, diez
  dedos que no caben en la celda, una pose que no es. Ahí se regenera.
- **SÍ se arregla lo MECÁNICO**: tonos de más, un contorno que se redibuja, una
  silueta que tiembla. Son fallos de repetición, y una máquina repite mejor que
  un generador.

`anim.py --pulir 3` hace las tres cosas: silueta por mayoría de los fotogramas,
contorno duro al color más oscuro de la paleta, y cuerpo reducido a los N tonos
más usados. La v3 de `cr_calavera` pasó de 7 tonos / 85 % de reflejo parpadeando
/ 27 manchas sueltas a **3 tonos / 34 % / cero manchas**, y de no pasar la
batería a pasarla entera. **Sin generar otra hoja.**

No se le pasa a un bicho cuya gracia sea el degradado o el parpadeo, como la
llama de `cr_brasa`.

### Una cadencia de animación se juzga contra la PANTALLA, no contra el reloj (ago-2026)

Dos cosas del reproductor de fotogramas que no dan ningún error y las dos se
ven como "la animación va rara":

1. **La cadencia tiene que dividir a 60 sin resto.** Con una que no divide, el
   reproductor gasta unos fotogramas en 3 ticks y otros en 4, y a ocho
   fotogramas de bucle eso se lee como un cojeo. Es la rejilla de píxeles, pero
   en el tiempo. 10 → 6 ticks, 20 → 3, 15 → 4, 12 → 5. Hay una prueba.
2. **Y el acumulador se RESTA, nunca se pone a cero.** Poner a cero pierde el
   sobrante de cada fotograma, y con delta de 60 Hz eso no se nota —la cadencia
   divide a 60 justo para eso—, así que **hay que medirlo en una pantalla que no
   sea de 60**: a 144 Hz un fotograma de 10 fps cuesta 14,4 ticks y poniendo a
   cero cuesta 15, o sea **96 fotogramas en diez segundos en vez de 100**. La
   animación un 4 % más lenta solo en las pantallas rápidas, y sin un error.

Y la tercera, que es de la misma familia que el resto de esta lista: **un estado
que la hoja no tiene no puede dejar el sprite en blanco.** Hoy ninguna criatura
trae `golpe`, así que `Reproductor` se cae a `idle` y guarda en `estado_pedido`
lo que se le pidió — la diferencia se ve en una prueba en vez de descubrirse
jugando con un bicho invisible.
