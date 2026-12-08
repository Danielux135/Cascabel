# UNA NOCHE

**«Que no se apague la vela.»** La primera demo del juego que propone
`RUMBO.md`, montada sobre la mesa grande (CRIPTA MAYOR). Es la **etapa 1** de
tres: aquí están la vela, la campana, las horas, el alba, el final de la noche y
«otra noche» enseguida. No están todavía los dones (elegir una mejora al cumplir
cada hora) ni la BRASA que parte la bola: van después de que la juguéis.

Es un **boceto para decidir jugando**. No cierra nada del juego 2D ni de las
mesas que ya había: vive en su carpeta y no cambia ninguna.

**Ya se ha jugado** (7-dic: Daniel dos noches y Fátima una) **y preguntado**
(8-dic). Lo que salió está en `ESTADO.md`, apartado UNA NOCHE: se siente bien
jugar, pero el sistema no se entiende sin que te lo expliquen y a la noche le
falta propósito. Todo lo que sigue en este manual está escrito antes de jugarla.

## Cómo se abre

Doble clic en **`cripta3d\una_noche\JUGAR_UNA_NOCHE.bat`**.

O desde PowerShell:

```powershell
& "C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64.exe" --path C:\dev\tilt-os-3d res://cripta3d/una_noche/una_noche.tscn
```

Se sale con **Alt + F4**. Lo jugado queda guardado.

## Cómo se juega

Al entrar pregunta quién juega: **D** Daniel, **F** Fátima, **O** invitado.
**ENTER** repite la última persona.

| Tecla | Qué hace |
|---|---|
| **A** / **D** (o las flechas; también Mayús para la izquierda y Ctrl para la derecha) | las palas |
| **ESPACIO**, mantenido | lanza la bola (con un toque corto sube un poco y vuelve) |
| **P** o **ESC** | pausa |
| **C** | cambia la cámara |
| **G** | calidad de los gráficos |
| **H** | ayuda |
| **F12** | guarda una foto de la pantalla (en `%APPDATA%\Godot\app_userdata\Cascabel\`) |
| **Alt + F4** | salir |

**Ojo con ESC:** la primera vez pausa; dentro de la pausa, **ENTER** o **P**
siguen jugando y **ESC deja la noche** (queda apuntada, pero no cuenta para la
mejor noche). El cartel de la pausa lo dice.

Al apagarse la vela sale el cartel de la noche: **ENTER** empieza otra enseguida
y **ESC** vuelve a la portada.

## La noche, en ocho frases

1. La **vela** es el tiempo que queda. Empieza apagada, con la sala en penumbra:
   se enciende con el primer toque de campana, o sola a los 30 s de juego (el
   rato que la bola espera a que la lancéis no cuenta).
2. Encendida, arde sola; solo se para mientras la bola espera en el carril de
   salida o sube por el CAMPANARIO. Perder la bola le quema 4 s y derrama la
   mitad del repique que llevabas.
3. Todo lo que golpea la bola suma **repique** (el número grande de abajo a la
   derecha).
4. Los raíles cargan la **campana**. Llena, se arma al completar ese raíl; y
   armada, la **toca** el siguiente raíl que completes. Hoy la tocan cinco:
   GALERÍA, TOBOGÁN, CORO, CATACUMBA y ESCALINATA. El ALTAR y la ESCALERA la
   cargan y la arman, pero no la tocan.
5. Al tocarla, el repique se gasta y se convierte en segundos de vela.
6. Cada 180 s ganados así se cumple una **hora**: se reparten en seis **ánimas**
   (las llamas azules). Cada hora cumplida regala 20 s y hace la siguiente más
   cara.
7. La cuarta hora es el **alba**: has ganado. La noche sigue hasta que la vela
   se apaga.
8. Cuando se apaga, se acabó: el cartel dice cuánto duró, cuántas horas
   cumpliste y cuál es tu mejor noche.

## Qué se mira en la pantalla

Abajo a la izquierda hay un **candelero**, siempre en el mismo sitio:

- el **cirio** grande es la vela: cuanto más alto, más queda. Sin llama, aún no
  se ha encendido; si la llama tiembla, queda poca; si echa humo, se ha apagado
  (la franja más oscura de su tercio de abajo es solo sombra: no marca nada);
- las **llamas azules** de la fila de abajo son las ánimas: con seis se cumple
  una hora (las que faltan son solo un puntito en su copa);
- las **velitas** de la repisa son las horas. Están desde el principio, una por
  cada hora anterior al alba (hoy, tres): **grises y sin llama hasta que se
  cumple la suya**, y encendidas después. La del alba, más alta y rosada,
  aparece apagada al cumplir la penúltima hora y se enciende al amanecer;
- la **campanilla** que cuelga junto al cirio es la campana: quieta y oscura en
  reposo; se inclina al cargarse; llena, se pone dorada; armada, se pone clara,
  tiembla y suelta chispas; y al tocar, voltea.

Justo encima del candelero salen, con número, los segundos que gana la vela con
cada toque («+16 s») y los que pierde con cada bola («−4 s»). A la derecha de
la pantalla salen «HORA 1 CUMPLIDA» y, al amanecer, «ALBA».

Debajo, el bloque **CAMPANA MAYOR** dice lo mismo con letras y, mientras la bola
va por un raíl, el nombre de ese raíl y lo que hace («GALERÍA · LA TOCA»).

La **sala** también avisa: se va oscureciendo cuando quedan menos de 45 s de
vela, se calienta al amanecer y se queda a oscuras cuando la vela se apaga.

Las tres primeras noches de cada persona salen unas **pistas** arriba, una vez
cada una. El invitado las ve siempre.

**En tres cámaras de la tecla C (RASANTE, CORO y PLAZA) el candelero no tiene
sitio**: taparía la mesa. Ahí, mientras se juega y en la pausa, sale en su lugar
el panel plano: la vela en segundos a la izquierda, y la hora y las ánimas a la
derecha. En la portada y al acabar la noche se ve el candelero en todas las
cámaras.

**Ojo: la vela ya no está en un rincón de la sala.** Se construyó así y no se
leía (la cámara sigue a la bola, y la vela salía pequeña, tumbada y cada vez en
un sitio). Ahora es el mismo objeto, con su llama, pero va pegado a la pantalla.
Es una de las preguntas de abajo. Cómo se veía antes está guardado fuera de la
carpeta del juego, en `C:\dev\cascabel-rumbo\una_noche\vela_en_la_sala\` (con
capturas); volver a aquello sería trabajo, no un interruptor.

## Los números

Todos están en un solo fichero, **`cripta3d\una_noche\numeros.cfg`**, que se
abre con el Bloc de notas. Cada número lleva encima qué es y entre qué valores
tiene sentido probarlo. Se puede cambiar **con el juego abierto**: guardad el
fichero y vale desde la noche siguiente.

Si algo queda mal escrito, el juego no se rompe y **lo dice antes de empezar la
noche**: al elegir quién juega en la portada, o al pulsar ENTER en el cartel del
final, la noche no empieza y el cartel dice lo primero que encuentra mal y cómo
corregirlo. Corregidlo, guardad y volved a pulsar. Si volvéis a pulsar sin
corregirlo, la noche empieza con los últimos números buenos (los de antes del
cambio), y el cartel del final lo recuerda. Ojo: si el fichero ya tenía un error
que habíais leído, una errata nueva puede no avisar (el tercer detalle de
abajo).

Cuatro detalles de ese aviso:

- Para que no se salte sin querer, un aviso recién salido no hace caso a las
  pulsaciones seguidas: tiene que llevar medio segundo a la vista sin que pulséis
  ENTER ni la tecla de quien juega (es el `espera` del apartado `[fin]` del
  fichero), y entonces vuelven a valer. Da igual dónde salga: en el cartel del
  final, en la portada al elegir quién juega, o en la portada nada más llegar a
  ella (con ESC desde el cartel del final, o al dejar una noche a medias). ESC,
  para volver a la portada, no espera al aviso.
- Un aviso que ya habéis leído no vuelve a frenar mientras siga saliendo el
  mismo, letra por letra: si lo habéis tenido delante ese medio segundo (porque
  la noche anterior ya se empezó así, o porque volvéis a la portada después de
  leerlo en el cartel del final), la noche empieza a la primera, con los últimos
  números buenos. Vuelve a frenar cuando el aviso cambia; y también si corregís
  el fichero, empezáis una noche con él ya bien y más tarde vuelve a quedar mal,
  aunque sea con la misma errata.
- **Mientras el fichero tenga un error no vale ningún cambio**, tampoco los que
  estén bien escritos: se juega con los últimos números buenos hasta que el
  fichero entero se lea bien. Y el aviso solo enseña lo primero que encuentra
  mal (a veces con un «y 2 errores más» detrás): si afináis otro número, o se
  cuela otra errata, puede seguir saliendo el mismo aviso y la noche empezar sin
  frenarse. Si un cambio no se nota, mirad si la portada o el cartel del final
  siguen diciendo que el fichero tiene un error. Y al corregir una errata puede
  salir la siguiente.
- Si el fichero ya estaba mal al abrir el juego, no hay números buenos con los
  que seguir: la portada lo dice y no deja jugar hasta corregirlo.

Cosas que seguramente queráis probar:

| Para… | Cambia |
|---|---|
| **ver el alba sin ganarla** | `horas_alba = 1` (y luego dejarlo en 4) |
| noches más largas o más cortas | `precio_hora_1` (más alto, noche más corta) o `inicial` (no puede pasar de `tope`, que hoy es 200: para empezar con más, subid los dos) |
| que perder la bola duela más o menos | `por_drenaje` y `derrame` |
| que la campana toque más a menudo | en `[tocan]`, `altar = true` |
| que ver el alba acabe la noche | `alba_termina = true` |
| ver los segundos de vela con número | `vela_2d = true` (sale el panel plano en vez del candelero) |
| campanadas más fuertes o más flojas | `campanas_db` |

## Dónde queda lo jugado

En la misma carpeta que la prueba de manos, **`C:\dev\cascabel-prueba\`**: un
fichero por sesión y persona. La hoja de resultados tiene un apartado
**UNA NOCHE** con cada noche (cuánto duró, horas, toques, bolas perdidas):
doble clic en `cripta3d\prueba\VER_RESULTADOS.bat`.

Una noche dejada a medias (pausa y ESC) queda apuntada, pero no cuenta para la
mejor noche.

## Qué queremos saber

Lo decidís jugando, los dos. Cada número se cambia en `numeros.cfg`.

**La vela**
1. El candelero: ¿sabéis **de reojo** cuánta vela queda, cuántas ánimas lleváis
   y cuántas horas? ¿O hay que pararse a mirarlo? ¿Os despistan los braseros y
   las antorchas de la sala?
2. La vela va pegada a la pantalla, no en la sala. ¿Os vale así, o la queréis
   dentro de la sala aunque se lea peor?
3. ¿Echáis de menos ver los segundos con número? (`vela_2d = true`; es el mismo
   panel que sale en las cámaras RASANTE, CORO y PLAZA.)
4. La sala se oscurece desde que quedan 45 s. ¿Avisa a tiempo, o molesta para
   jugar? Y al acabar, ¿se ve bien el candelero apagado?

**La campana**
5. ¿Se entiende la campana sin leer nada? ¿Se distingue llena de armada? ¿Sabéis
   de reojo cuánto le falta para llenarse, o solo cuándo está armada?
6. Toca cada 35 s más o menos, y casi la mitad de las veces la toca la GALERÍA.
   ¿Se hace esperar? ¿Se nota que es siempre el mismo raíl? (`altar = true`)
7. Hoy el ALTAR y la ESCALERA no tocan la campana (la pista de ARMADA lo dice).
   ¿Sabéis qué raíles la tocan? ¿Os liáis con los nombres (ESCALERA y ESCALINATA
   se llaman casi igual)?
8. Arriba, en el ÁBSIDE, se carga la campana pero no se toca, y casi todas las
   piezas valen la mitad (el torno vale igual). ¿Subir merece la pena, o arriba
   sobra?

**La noche**
9. Tres noches cada uno: ¿en qué momento os pusisteis nerviosos?
10. ¿Cuánto os dura una noche, y se hace corta o larga? (`precio_hora_1`)
11. Perder una bola quema vela y derrama medio repique. ¿Duele lo justo, poco o
    demasiado? (`por_drenaje`, `derrame`)
12. El alba: ¿la habéis visto? Al amanecer, ¿la noche debería acabar ahí, como
    premio, o seguir como ahora? (`alba_termina`)
13. Al acabar la noche, ¿empezáis otra enseguida, o algo os frena?

**El sonido**
14. ¿Se oyen las campanadas de la hora por encima de la mesa? ¿Se cuentan? ¿Se
    distingue la campanada chica de la grande? (`campanas_db`,
    `toque_mediano_s`, `toque_grande_s`)

## Lo medido antes de que juguéis

Sin manos: dos jugadores automáticos y las seis bolas que Daniel jugó en la
prueba, sorteadas mil veces. **Lo que diga jugar manda sobre todo esto.**

| | Automático bueno | Automático torpe | Las 6 bolas de Daniel |
|---|---|---|---|
| Dura la noche | 13 min | 8 min y medio | 7 min |
| Horas cumplidas | 3 casi siempre | 1 o 2 | 1 (en 3 de cada 4 noches) |
| Ve el alba | 1 de cada 7 noches | nunca | nunca |
| La campana toca | cada 36 s | cada 34 s | cada 39 s |
| Bolas perdidas por minuto | 2 | 5 | 5 |

Lo que **no** se sabe:

- **Cómo la juega una persona.** No hay ni una noche de la demo jugada a mano.
- **La columna de Daniel sale de 6 bolas y 68 segundos.** Quitando una sola
  bola, la noche va de 4 minutos y medio a casi 8. Es una pista, no una medida.
- **Si la campana toca lo bastante.** Se buscaba un toque cada 15–30 s y sale
  cada 34–39. No se arregla con los números de la vela; se acerca con
  `altar = true` (cada 27 s el automático bueno y cada 32 el torpe, medido con
  los números de partida). Decidís vosotros.
- **Si la GALERÍA se come la campana.** Los automáticos dan con ella casi la
  mitad de los toques (se buscaba que ningún raíl pasara del 40 %). Con las seis
  bolas de Daniel da el 35 %, por detrás de la CATACUMBA.

Para llegar ahí se cambiaron tres números respecto a los de partida: `subida`
(de 1.5 a 1.35: con 1.5 no veía el alba nadie) y los dos cortes del tamaño de
las campanadas (de 8 y 20 a 17 y 31: antes casi todas sonaban «grandes»). El
detalle, con sus tablas, está fuera de la carpeta del juego, en
`C:\dev\cascabel-rumbo\una_noche\calibracion\calibracion.txt`.

## Lo que se ha comprobado sin manos

- **Un examen de lectura.** Tres lectores que no sabían nada miraron 18 capturas
  y dijeron qué leían. La vela (encendida, apagada, cuánta queda), las ánimas y
  las horas **se leen de reojo**. **La campanilla a medio cargar, no**: armada y
  tocando se distinguen; quieta, cargando y llena se confunden sin el letrero.
  Una foto no enseña el temblor, las chispas ni el sonido, así que no se ha
  retocado: es la pregunta 5.
- **Una noche entera de 10 minutos** sin nada escrito encima del candelero, sin
  la bola por detrás de él y sin saltos de luz.
- **1.929 ficheros de números rotos de todas las maneras**: ninguno cuelga el
  juego; los que no valen se rechazan diciendo la línea y cómo se arregla.
- **Las mesas de siempre no cambian**: comparadas en captura con el código de
  antes, salen iguales (0 píxeles distintos, quitando dos rótulos animados que
  ya cambian solos entre dos partidas iguales).

## Lo que no está comprobado

- **Nadie ha oído nada.** Los sonidos están medidos (cuándo suenan, su volumen),
  no escuchados.
- **Si va fluido**, sin medir: había otro juego abierto en el equipo cada vez.
  El candelero pesa poco: le añade muy poco trabajo a la tarjeta gráfica.
- **El doble clic y el Alt + F4 de verdad**: comprobados con programas de
  prueba, no con la mano.
- **Que se entienda y apetezca**: eso es jugar.

## Lo que se deja como está, sabiéndolo

- **Pantallas que no sean 16:9.** En 4:3 y en 16:10 el candelero pisa la pared
  izquierda de la mesa cuando la cámara sube al ÁBSIDE.
- **Los braseros y las antorchas de la sala** compiten de reojo con las llamas
  del candelero (lo dijeron los tres lectores). La sala es la de la mesa grande
  y no se ha tocado.
- **En las tres cámaras con panel plano el repique sale dos veces** (en el panel
  y en el número grande).
- **Con `vela_2d = true`**, en la portada y al acabar la noche no se ve ni el
  panel ni el candelero: el panel solo existe mientras se juega.
- **Los mensajes de error del fichero de números** dicen la línea y cómo se
  arregla, pero con ficheros muy raros (dos líneas juntadas en una, una nota de
  cientos de letras entre corchetes) el consejo cojea o el cartel de la portada
  se sale de la pantalla. La lista entera está en el apartado 14.6 de
  `C:\dev\cascabel-rumbo\una_noche\contrato.md` (el documento que cuenta lo que
  se prometió y lo que se encontró en cada revisión).
- **Al empezar otra noche la luz vuelve de golpe**, sin fundido.
- **La campana grande de la sala**, armada o tocando, se ve como un recorte
  blanco, no como bronce.
- **`horas_alba` va de 1 a 6**, y con 6 las velitas de la repisa se pisan un
  poco (se cuentan por las llamas). Con 4, el valor de hoy, hay hueco.
- **No se exporta a la web.**

## Para quien toque el código

Todo vive en `cripta3d/una_noche/`. Hereda de la prueba de manos de la mesa
grande y no la toca:

| Fichero | Qué es |
|---|---|
| `una_noche.tscn` · `una_noche.gd` | la escena: portada, pistas, pies de la campana, fin (hereda de `grande/prueba_grande.gd`) |
| `reglas_noche.gd` | las reglas de la noche con los números del fichero (hereda de `prueba/noche.gd`) |
| `numeros.cfg` · `numeros.gd` | los números, y quien los lee y los rechaza si están mal |
| `mundo_noche.gd` · `mundo/candelero.gd` | la luz de la sala y el candelero colgado de la cámara (hereda de `grande/mundo_grande.gd`) |
| `sonido_noche.gd` · `sonido/` | campanadas, horas, alba, cera y vela; los `.wav` salen de `herramientas/sonidos_noche.py` |
| `records.gd` | la mejor noche de cada uno, leída de las grabaciones |
| `ver_sala.tscn` | para mirar el candelero en cada estado sin jugar |
| `sonda_reglas.gd` · `sonda_una_noche.gd` · `herramientas/probar_sonido.gd` | las comprobaciones |
| `sonda_noches.gd` · `repetir.gd` | noches enteras sin dibujar (para medir) y repetir una noche grabada |

Fuera de la carpeta se tocan tres ficheros, y con sus valores por defecto no
cambian nada de lo de siempre: `cripta3d/marcador.gd` (cinco variables: cuatro
quitan la caza, el sello de lugar, la lista corta de teclas y las cuentas de la
ayuda, y una cambia el rótulo de debajo de la cifra grande),
`cripta3d/prueba/pantalla_prueba.gd` (dónde salen los destellos de la vela) y
`cripta3d/herramientas/resultados.py` (el apartado UNA NOCHE de la hoja).

Comprobarlo todo, desde `C:\dev\tilt-os-3d`. Son cuatro órdenes, una detrás de
otra (Godot corre de uno en uno), y el 7-dic dieron 800.261 comprobaciones la de
reglas, 63 la del sonido, 381 la de la escena y 647 de 647 la batería, todas con
0 fallos:

```powershell
python -X utf8 cripta3d/herramientas/godot3d.py guion res://cripta3d/una_noche/sonda_reglas.gd --tiempo 900 --lineas 0
```

```powershell
python -X utf8 cripta3d/herramientas/godot3d.py guion res://cripta3d/una_noche/herramientas/probar_sonido.gd --tiempo 900 --lineas 0
```

```powershell
python -X utf8 cripta3d/herramientas/godot3d.py crudo --tiempo 1200 --lineas 0 -- --path C:/dev/tilt-os-3d --windowed --fixed-fps 60 --script res://cripta3d/una_noche/sonda_una_noche.gd -- --numeros=C:/dev/cascabel-rumbo/una_noche/sonda/numeros_sonda.cfg --registro=C:/dev/cascabel-rumbo/una_noche/sonda/grab --sin-pausa-foco
```

```powershell
python -X utf8 cripta3d/herramientas/godot3d.py guion res://tests/prueba_sim.gd --tiempo 900 --lineas 0
```

Cuatro cosas que conviene saber antes de lanzarlas:

- **La sonda de la escena solo juega en su carpeta.** Exige `--numeros=` y
  `--registro=` dentro de `C:/dev/cascabel-rumbo/una_noche/sonda/`, y escribe ahí
  sus propios números: no usa `numeros.cfg`. Su único ERROR, el de
  «no_es_carpeta», lo provoca ella a propósito. La batería también acaba con
  «1 con ERROR», y también es a propósito: «Parse JSON failed» sale de la prueba
  que lee un guardado roto («un guardado ilegible no revienta y se declara»).
- **La sonda de la escena puede dar, muy de vez en cuando, un fallo suelto que no
  es del juego**: «(19) en la NAVE (bola abajo false)…». Espera hasta 60 s a que
  el jugador automático baje la bola a la nave, y alguna vez no baja (el 7-dic
  salió una sola vez en las 138 pasadas guardadas que ya traían esa
  comprobación: en 1 de las 25 hechas con el juego sin romper a propósito). Si
  sale solo ese, se vuelve a lanzar.
- **Si se afina un número en `numeros.cfg`, la sonda de reglas se pone en rojo**
  en «cada ejemplo…»: comprueba que el ejemplo que proponen los mensajes de
  error coincide con el fichero. No es un fallo del juego: cuando el número
  nuevo se queda, se cambia su ejemplo en `EJEMPLOS` de `numeros.gd`.
- **Nunca `--capturas=`** a esta escena: es de la mesa de siempre, enciende el
  piloto y guarda dentro del repo.

Lo que se prometió, lo que encontró cada revisión y lo que se decidió después
está en `C:\dev\cascabel-rumbo\una_noche\contrato.md` (el apartado 14 manda).
Las trampas que costaron tiempo están en la skill `prueba-3d`.

Los sitios de lo que viene: los **dones** (etapa 2) se enganchan en
`una_noche.gd::_al_cumplir_hora(n)`, que hoy está vacía; la **BRASA** (etapa 3),
donde la demo apaga las criaturas.
