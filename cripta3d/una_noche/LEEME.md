# UNA NOCHE

La primera demo del juego que propone `RUMBO.md`, montada sobre la mesa grande
(CRIPTA MAYOR). La idea cabe en una frase: **que no se apague la vela**. Esa frase
ya no sale en la pantalla: la portada dice ahora el gesto y la meta (ver «El texto
de la portada»). Es la **etapa 1** de tres: aquí están la vela, la campana, las
horas, el alba, el final de la noche y «otra noche» enseguida. No están todavía los
dones (elegir una mejora al cumplir cada hora) ni la BRASA que parte la bola: se
replantean después de lo jugado (apartado UNA NOCHE de `ESTADO.md`). El 18-dic se
añadieron, apagadas y sin jugar, las «mejoras» de la propuesta elegida el 10-dic, que
ocupan el sitio de los dones: se ganan en la mesa, no se eligen en un menú.

Es un **boceto para decidir jugando**. No cierra nada del juego 2D ni de las
mesas que ya había: vive en su carpeta y no cambia ninguna.

**Ya se ha jugado** (7-dic: Daniel dos noches y Fátima una) **y preguntado**
(8-dic). Lo que salió está en `ESTADO.md`, apartado UNA NOCHE (7-dic): se siente
bien jugar, pero el sistema no se entiende sin que te lo expliquen y a la noche le
falta propósito.

**La noche del 10 al 11 de diciembre se cambió, sin jugarla, lo que Daniel eligió
con eso** (apartado UNA NOCHE (11-dic) de `ESTADO.md`):

- La **portada** dice qué hacer y qué se gana, con un texto que se cambia con el
  Bloc de notas.
- La **campana baja al suelo**: un disco de luz delante de las palas, en cada
  piso. Se vacía, se llena, arde cuando está lista y, al sonar, su oro corre a la
  vela.
- Con la campana lista **arden las flechas de entrada** de los raíles que la tocan.
- El **ALTAR toca la campana y paga 1500**. La escalera del centro (la
  ESCALINATA) deja de tocarla.
- Se quitan de la pantalla las pistas de la campana, el letrero de la campana, los
  «+N s» de la vela y la campanilla dibujada junto al cirio.
- La campana **suena distinto** (quince sonidos nuevos) y **la mesa también** (26
  sonidos nuevos: cada pieza suena a lo suyo, y de fondo hay aire de sala y llama).
- Hay un **acceso nuevo para ver el alba** (`VER_EL_ALBA.bat`).

Cada cosa lleva su interruptor en `numeros.cfg` (el texto de la portada, en
`portada.txt`), salvo la flecha del ALTAR, que siempre está. **Todo lo de arriba está
construido y comprobado con programas, pero nadie lo ha visto moverse ni lo ha
oído.** Lo que se mueve no se juzga en una foto, y el examen que se hizo con fotos
(más abajo) no lo cubre. Las mejoras y los tres sitios nuevos de la cripta **no
están**: la orden era parar después de la portada y el disco.

**La mañana del 11-dic**, también sin jugar ni oír, se arreglaron defectos pequeños
y se añadieron dos opciones de dibujo: quitar o apagar la campana grande de bronce,
y escribir CAMPANA en el suelo. De serie dejan todo como estaba. Una noche normal
se juega y suena igual que antes. Está en «Lo que cambió la
mañana del 11-dic», dentro de «Los números».

**La tarde del 17-dic**, otra vez sin jugar ni oír, se añadieron **siete líneas
nuevas a `numeros.cfg`, todas apagadas de serie**: dos en `[ayuda]`
(`espera_portada`, `mejores_de_ahora`) y cinco en `[sonido]` (`agache_hora`,
`aire_calla_al_final`, `primera_bola_suena`, `dianas_sueltas`,
`campanada_por_valor`). Cada una deja probar «la otra manera» de una pregunta que
estaba abierta (35, 42, 43, 45, 46, 47 y 48), sin que nadie decida por vosotros.
Además, el aviso de `campana_grande` mal escrita ya dice qué valores valen, y el
de una línea que no se entiende dice si va «true o false» o un número. **Con todo de
serie el juego se juega y suena igual que el que ya tenéis**: se comparó una noche
de 10 minutos sin manos sonido a sonido, 16 noches enteras y una sesión a
teclazos de 11 minutos. Lo único que cambia es lo que se escribe: la huella de los
números y siete renglones más en la cabecera de lo que se graba, y la frase de
algunos avisos del fichero de números mal escrito (ver «Lo que cambió el 17-dic»). Lo repasaron tres revisores y un juez: diez
hallazgos, ninguno grave; los que había que arreglar se arreglaron, tres se
quedaron como preguntas (50, 51 y 52) y uno como nota. Hay también una medida de dificultad
(«Lo medido antes de que juguéis»).

**El 18-dic**, otra vez sin jugar ni oír, se añadieron **las mejoras**, apagadas de
serie: con la primera campanada se encienden tres sitios de la mesa (y con cada hora, los de las mejoras que queden), y
el primero que completes te da su mejora. Son nueve líneas nuevas en el apartado
`[mejoras]` de `numeros.cfg`. **Apagadas, la noche es la de siempre** (se comparó con lo
grabado anoche). Qué hacen, cómo se prueban y qué no está, en «Lo que cambió el 18-dic»,
dentro de «Los números»; sus preguntas son la 60 a la 82.

**El 21-dic Daniel jugó una noche con las mejoras encendidas** (2 min 58 s; la dejó por la
pausa). **El 22-dic se siguió construyendo, sin jugar ni oír, y todo apagado de serie:**
las mejoras se leen, se ven y suenan; hay cuatro más; al perder la bola se ve lo que se
pierde; la pausa y el final cuentan la partida; y hay un «libro» con misiones y cera que
se queda de una noche para otra. Está en «Lo que cambió el 22-dic», dentro de «Los
números»; sus preguntas son la 83 a la 144. **El 23-dic de madrugada** se hizo un examen
con fotos (lectores automáticos que no saben nada del juego) y se cambiaron los textos que
no se entendían; está en «Lo que se ha comprobado sin manos», y sus preguntas son de la 145
a la 167.

**El 23-dic por la noche** se siguió, otra vez apagado y sin jugar: está en «Lo que cambió el
23-dic», y su principio se lee en diez minutos. Sus preguntas son la 168 a la 198.

## Cómo se abre

Hay **cinco accesos**, todos con doble clic, en `cripta3d\una_noche\`. Los dos de siempre:

- **`JUGAR_UNA_NOCHE.bat`**: la noche de verdad. El alba es en la cuarta hora y
  los números son los de `numeros.cfg`.
- **`VER_EL_ALBA.bat`**: para ver cómo amanece sin tener que ganarlo. Es la misma
  demo, pero el alba llega al cumplir la **primera** hora (con jugadores
  automáticos, la primera hora se cumple a los 2 minutos el bueno y a los 3 el
  torpe). Lo hace con una **copia** de `numeros.cfg` en la carpeta temporal
  (`%TEMP%\numeros_alba_de_prueba.cfg`) con una sola línea cambiada,
  `horas_alba = 1`. El `numeros.cfg` de verdad no se toca nunca.

Qué hay que saber de `VER_EL_ALBA.bat`:

- **Cambiar `numeros.cfg` con el juego abierto no vale** con este acceso: el juego
  lee la copia. Para que un cambio valga, cerrad el juego y volved a abrir el
  acceso (la copia se saca de nuevo cada vez, con los números del día).
- Si no puede preparar la copia, lo dice y **no abre el juego** (así no se juega
  con una copia vieja). Si en `numeros.cfg` no encuentra la línea de
  `horas_alba`, lo dice con un ejemplo (`horas_alba = 4`, en el apartado
  `[horas]`). La línea vale también con espacios delante.
- Si `numeros.cfg` tiene un error, la portada lo dice y pide **corregir el
  fichero, cerrar el juego (Alt + F4) y volver a abrir el acceso**: corregir y
  volver a elegir quién juega no sirve aquí, porque la copia no cambia.
- Al amanecer la noche sigue hasta que se apague la vela (`alba_termina = false`),
  y el cartel del final dice «Cumpliste la primera hora» (y «y N más» si cumpliste más).
- **Lo que se juega con él queda grabado donde siempre** (`C:\dev\cascabel-prueba\`,
  ver «Dónde queda lo jugado»), con los números de la copia: la hoja de
  resultados separa las noches por su código de números (la portada no las
  separa: ver «Lo que se deja como está»). Pero **cuenta como una
  noche más de esa persona**: gasta una de sus tres noches con pistas, marca que
  vio el alba y pasa a ser «la última» que jugó. Es una pregunta abierta (abajo).

Lo que se escriba detrás del nombre del acceso se le pasa al juego: con
`JUGAR_UNA_NOCHE.bat` se escribe con los dos guiones delante
(`JUGAR_UNA_NOCHE.bat -- --persona=DANIEL`); con `VER_EL_ALBA.bat`, **sin** ellos
(`VER_EL_ALBA.bat --persona=DANIEL`) y sin `--numeros=`, que ya lleva el suyo. Lo
que se usa a mano: `--persona=` (quién juega), `--portada=RUTA` (otro texto de
portada), `--numeros=RUTA` (otro fichero de números), `--registro=CARPETA` (dónde
se graba) y `--sin-pausa-foco`.

O desde PowerShell:

```powershell
& "C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64.exe" --path C:\dev\tilt-os-3d res://cripta3d/una_noche/una_noche.tscn
```

Se sale con **Alt + F4**. Lo jugado queda guardado.

**Los otros tres**, dos del 22-dic y uno del 23 (también en `cripta3d\una_noche\`, con doble clic).
Como `VER_EL_ALBA.bat`, abren el juego con una **copia** de `numeros.cfg` en la carpeta
temporal: el fichero de verdad no se toca, lo que se cambie en él con el juego abierto no
vale (hay que cerrar y volver a abrir el acceso), y lo jugado se graba donde siempre. Si
les falta una línea en `numeros.cfg`, lo dicen y no abren. Lo que se escriba detrás va sin
los dos guiones (`JUGAR_LO_NUEVO.bat --persona=DANIEL`).

- **`JUGAR_LO_NUEVO.bat`**: todo lo nuevo encendido. Las siete mejoras, sus letreros, su
  sonido, la pausa y el final que cuentan la partida, lo que se pierde al perder la bola y
  el libro (misiones, cera y velas). **Desde el 23-dic**, además: la cera despierta cosas,
  subir por la ESCALINATA tiene premio, las pistas de las primeras noches (salen siempre) y
  las frases y luces más claras.
- **`VER_LAS_MEJORAS_NUEVAS.bat`**: para ver las cuatro mejoras nuevas sin tener que
  ganarlas. Apaga las tres de antes (braseros, lápidas y vela) y **no** lleva el libro. La
  primera oferta trae fuelle, pabilo y cuenco; los tres golpes salen en el sitio del
  fuelle cuando ya lo lleváis, en la oferta siguiente (la de cumplir una hora).
- **`JUGAR_CON_TODO_DESPIERTO.bat`** (del 23-dic): lo mismo que `JUGAR_LO_NUEVO.bat`, como
  si ya tuvierais 25 de cera: los cuatro despertares puestos desde la primera noche. Para
  verlos sin ganarlos. Esa cera es prestada: no se guarda.

**Qué se ve en una noche corta** (como la del 21-dic, de unos 3 minutos). Con
`JUGAR_LO_NUEVO.bat` veréis la misión junto a la vela, la cera si cumplís la primera hora,
y de las mejoras nuevas **casi nada**: con el libro, tres de las cuatro (fuelle, pabilo y
tres golpes) no salen hasta ganarlas con una misión, y el cuenco va detrás de la de las
lápidas. **Para verlas, `VER_LAS_MEJORAS_NUEVAS.bat`.**

**Si el parche del 22-dic** (el paquete de cambios que se mete en vuestra carpeta; no os
toca a vosotros) **se pasa a mano**, hay que hacer una cosa más: trae 13 sonidos
nuevos, y un sonido nuevo **no suena (y no da error)** hasta que Godot lo registra. Hay
que lanzar una vez, en la carpeta del juego, `python cripta3d/herramientas/godot3d.py
importar`, o abrir el proyecto con el editor de Godot. La herramienta que pasa el parche
lo hace sola.

## Cómo se juega

Al entrar pregunta quién juega: **D** Daniel, **F** Fátima, **O** invitado.
**ENTER** repite la última persona. Encima de la lista, la portada dice el gesto y
la meta (ver «El texto de la portada»).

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
mejor noche). El cartel de la pausa lo dice. Si la ventana pierde el foco, la
noche se pone en pausa sola.

Al apagarse la vela sale el cartel de la noche: **ENTER** empieza otra enseguida
y **ESC** vuelve a la portada.

## La noche, en ocho frases

1. La **vela** es el tiempo que queda. Empieza apagada, con la sala en penumbra:
   se enciende con el primer toque de campana, o sola a los 30 s de juego (el
   rato que la bola espera a que la lancéis no cuenta).
2. Encendida, arde sola; solo se para mientras la bola espera en el carril de
   salida o sube por el CAMPANARIO. Perder la bola derrama la mitad del repique
   que llevabas y, si la vela ya está encendida, le quema 4 s (antes de
   encenderse no le quema nada).
3. Todo lo que golpea la bola suma **repique** (el número grande de abajo a la
   derecha).
4. Los raíles cargan la **campana**, que se ve en el suelo como un disco de luz.
   Llena, se arma (queda **lista**) al completar ese raíl; y lista, la **toca** el
   siguiente raíl que completes. Hoy la tocan cinco: GALERÍA, TOBOGÁN, CORO,
   CATACUMBA y ALTAR. La ESCALINATA (la escalera del centro) y la ESCALERA
   (por donde la bola baja del CORO) la cargan y la arman, pero no la tocan.
5. Al tocarla, el repique se gasta y se convierte en segundos de vela: el oro del
   disco corre a la vela.
6. Cada 180 s ganados así se cumple una **hora**: se reparten en seis **ánimas**
   (las llamas azules). Cada hora cumplida regala 20 s y hace la siguiente más
   cara.
7. La cuarta hora es el **alba**: has ganado. La noche sigue hasta que la vela
   se apaga.
8. Cuando se apaga, se acabó: el cartel dice cuánto duró, cuántas horas
   cumpliste y cuál es tu mejor noche.

## Qué se mira en la pantalla

**La campana, en el suelo.** Hay **un disco de luz en cada piso**, delante de las
palas: el de la nave entre las dos palas de abajo, y uno más pequeño delante de
las palas del ÁBSIDE. Los dos enseñan lo mismo. Es luz pintada: la bola pasa por
encima y no pasa nada; no hay nada nuevo con lo que choque. Cada bola apaga la luz
del disco a su alrededor para poder leerse encima. Sus estados:

- **vacío**: tres aros de bronce apagado y un punto en medio (el badajo);
- **cargando**: el oro va llenando los aros con cada entrada a un raíl, con un
  destello en cada entrada;
- **lleno**: los tres aros de oro; todavía hay que completar ese raíl para que
  quede lista;
- **lista (armada)**: arde. El relleno se vuelve ascua con llamas que suben, los
  aros y el punto se encienden, late algo más de una vez por segundo y echa
  lenguas por el borde. Es lo más claro del suelo, pero se siguen viendo los aros;
- **al sonar**: una onda se lleva el oro y queda un rescoldo que se apaga mientras
  suena la campana;
- **el oro que corre a la vela**: al tocar, una tira de oro sale del disco hacia el
  cirio. Sale del disco del piso donde está la bola; si ese no se ve en pantalla,
  del otro; y si ninguno se ve, de la campana grande de la sala (si esa tampoco se
  ve, no sale la tira).

**Las flechas de entrada.** Con la campana lista **arden** (color de ascua, laten
a la vez que el disco) solo las flechas de los raíles que la tocan: GALERÍA,
TOBOGÁN, CORO, CATACUMBA y ALTAR. Las de los que no la tocan se quedan como
siempre. **El ALTAR tiene flecha nueva**, pegada a su boca en el ÁBSIDE (antes no
tenía); la ESCALINATA y la ESCALERA no tienen. Al sonar la campana se apagan en un
tercio de segundo.

Abajo a la izquierda hay un **candelero**, siempre en el mismo sitio:

- el **cirio** grande es la vela: cuanto más alto, más queda. Sin llama, aún no
  se ha encendido; si la llama tiembla, queda poca; si echa humo, se ha apagado
  (la franja más oscura de su tercio de abajo es solo sombra: no marca nada);
- las **llamas azules** de la fila de abajo son las ánimas: con seis se cumple
  una hora (las que faltan son solo un puntito en su copa);
- las **velitas** de la repisa son las horas. Están desde el principio, una por
  cada hora anterior al alba (hoy, tres): **grises y sin llama hasta que se
  cumple la suya**, y encendidas después. La del alba, más alta y rosada,
  aparece apagada al cumplir la penúltima hora y se enciende al amanecer.

**La campanilla que colgaba junto al cirio ya no está** (`[sala] campanilla =
false`): la campana se lee en el suelo. A la derecha de la pantalla salen «HORA 1
CUMPLIDA» y, al amanecer, «ALBA».

**Lo que ya no sale** (cada cosa vuelve con su interruptor, ver «Los números»):

- las **cinco pistas de la campana** de las primeras noches (los raíles cargan,
  armada y quién la toca, el toque, la bola perdida y las ánimas);
- el bloque **CAMPANA MAYOR** de abajo a la izquierda, con la barra, las frases y
  el nombre del raíl en el que está la bola;
- los **«+N s»** de cada toque (por ejemplo «+16 s») y los **«−4 s»** de cada bola
  perdida;
- la campanilla del candelero.

**Lo que se queda:** el número grande del repique; «HORA n CUMPLIDA» y «ALBA»; la
pista **«MANTÉN ESPACIO PARA LANZAR LA BOLA»** (cuando la bola lleva 3 s esperando
en el carril sin cargar el lanzador; solo en las tres primeras noches de cada
persona, y el invitado la ve siempre); y el aviso **«SI CUMPLES LA PRÓXIMA HORA,
AMANECE»**, que sale una vez por noche al cumplir la hora de antes del alba, en
todas las noches de cada persona (no solo en las tres primeras). No sale si la
noche no llega a esa hora, ni si un mismo toque cumple de golpe esa hora y el
alba, ni con `VER_EL_ALBA.bat` (con el alba en la primera hora no hay hora de
antes).

La **sala** también avisa: se va oscureciendo cuando quedan menos de 45 s de
vela, se calienta al amanecer y se queda a oscuras cuando la vela se apaga. Con la
sala oscura el disco y el candelero se compensan para seguir viéndose.

**En tres cámaras de la tecla C (RASANTE, CORO y PLAZA) el candelero no tiene
sitio**: taparía la mesa. Ahí, mientras se juega y en la pausa, sale en su lugar
el panel plano: la vela en segundos a la izquierda, y la hora y las ánimas a la
derecha. En la portada y al acabar la noche se ve el candelero en todas las
cámaras. **Ese panel plano sigue con los textos de antes** (ver «Lo que se deja
como está»).

**Ojo: la vela ya no está en un rincón de la sala.** Se construyó así y no se
leía (la cámara sigue a la bola, y la vela salía pequeña, tumbada y cada vez en
un sitio). Ahora es el mismo objeto, con su llama, pero va pegado a la pantalla.
Es una de las preguntas de abajo. Cómo se veía antes está guardado fuera de la
carpeta del juego, en `C:\dev\cascabel-rumbo\una_noche\vela_en_la_sala\` (con
capturas); volver a aquello sería trabajo, no un interruptor.

**Lo del 22-dic, apagado de serie** (cada cosa con su línea; ver «Lo que cambió el
22-dic»):

- **Junto a la vela**: al coger una mejora, su nombre y qué hace (5 s); «+12 s» o «NO CABE
  MÁS VELA» cuando una fila da vela; «NO SE GASTA VELA» mientras el pabilo la guarda; «+2 DE
  CERA» al cumplir una hora; y, con el libro, la
  misión que más cerca está («MISIÓN · 2 DE 3») y, al cumplirla, «MISIÓN CUMPLIDA».
- **En el suelo**: junto a cada sitio encendido, la frase de su mejora; el cuenco, debajo
  del hueco entre las palas; las chispas que caen al perder la bola.
- **Encima del número del repique**: al perder la bola, «BOLA PERDIDA: SE VA LA
  MITAD» (la parte del repique que se ha ido) o, si el cuenco lo ha salvado, «EL CUENCO
  GUARDA TU REPIQUE».
- **En el candelero**: hasta cuatro fichas de color, que laten cuando su mejora hace algo,
  y la llama que se queda quieta con el pabilo.
- **En la sala**, a la derecha de la mesa: las velas de la cera ganada.

## Qué se oye

**Nadie lo ha oído todavía**, ni lo de la campana ni lo de la mesa: está
comprobado con números, no con oídos. Hay dos interruptores en `[sonido]`, los dos
en `true` de serie: `cripta` (la campana) y `mesa_cripta` (la mesa, que **necesita**
`cripta = true`; sin él no hace nada, ver «Los números»). Con `cripta = false`
suena todo como el 7-dic.

### La campana (`cripta = true`)

| Cuando… | Suena… |
|---|---|
| un raíl carga la campana | un golpe de bronce apagado, siempre igual (antes, un tintín que subía de tono) |
| la campana queda lista | el tintín de siempre; y mientras siga lista y nadie la toque, **lo repite cada 8 s**, más flojo. Calla con la bola en el carril o subiendo por el campanario |
| entras con ella lista en un raíl que la toca | una soga que se tensa; si ese raíl se falla, una soga que resbala y un golpe de piedra |
| suena la campana | la campanada de siempre; mientras arranca, **los golpes de la mesa bajan** (casi un segundo en total) |
| la vela gana segundos | medio segundo después, un chorro de cascabeles, en tres tallas según lo que da el toque. **La talla de la campanada y la del chorro van por los segundos que de verdad entran en la vela**: lo que pasa del tope (200 s) se pierde, y entonces suenan más chicos de lo que vale el toque |
| un golpe suma repique | de 1 a 5 granos de cascabel encima, según el repique que llevas (cortes en 1500, 3000, 5000 y 8000), nunca más seguidos que cada 0,25 s |
| pierdes la bola | un pozo, además de la gota de cera de siempre si la vela ya está encendida (antes de encenderse, la gota no suena); y el repique que se derrama suena a cascabeles que caen, en tres tallas (por debajo de 300 no suena) |

La hora, el alba y la vela suenan como el 7-dic. Los quince sonidos nuevos de la
campana los genera `herramientas/sonidos_cripta.py`: sin voz y sin azar, salen
iguales cada vez.

### La mesa (`cripta = true` y `mesa_cripta = true`)

Cada pieza suena **a lo suyo** (piedra, hierro, madera, soga), sin notas (con
`braseros_afinados = true` los braseros y los incensarios llevan cada uno la suya).
Lo que sonaba heredado del juego 2D en la mesa **se calla**, y en su lugar suena
esto:

| Cuando… | Suena… |
|---|---|
| un **brasero** de la nave (los bumpers, las setas redondas, de abajo) | un cuenco de hierro con chispas |
| un **incensario** del ÁBSIDE (los bumpers de arriba) | una cadenilla y un cuenco pequeño; más flojo que el brasero |
| una **lápida**, un **escudo** o un **exvoto** | piedra, chapa y hojalata, cortos, cada uno el suyo |
| un **banco completo** (de lápidas, de escudos o de exvotos) | una losa que se arrastra y cae; la misma para los tres bancos |
| el **sarcófago** y el **relicario** | la losa grande con toda la sala, y cristal con metal fino |
| una **goma**, un **poste**, un **torno** | una soga tensa, un tic mínimo y muy flojo, y una carraca de madera |
| soltar el **lanzador**; salir una **bola nueva** | un golpe de madera; un cascabel flojo (la primera bola de cada noche sale sin él) |
| **entrar en un raíl** | piedra, igual en todos; el **saque** (el CAMPANARIO) suena a soga que sube, y los **sumideros** a un trago por un caño de piedra |
| **caerse de un raíl** | aire y un golpe de piedra al final |
| **pulsar una pala** | una palanca de madera, muy floja |
| de fondo, siempre | el **aire de la sala**: un rumor sin nota, muy flojo, en bucle de 16 s |
| de fondo, con la vela encendida | la **llama**: aleteo y chasquidos de mecha, en bucle de 10 s |
| **completar un raíl que da puntos** | nada (así se decidió el 10-dic) |

Qué hay que saber:

- **Dos reglas contra el barullo.** (1) La misma pieza (este brasero, aquel poste)
  no repite antes de 70 milésimas de segundo. **Las dianas no van cada una por su
  lado**: las de un mismo banco (lápidas, escudos o exvotos) cuentan como una sola
  pieza, así que dos dianas distintas del banco en menos de 70 milésimas suenan
  una vez. (2) En una décima de segundo no
  empiezan más golpes de la mesa que el tope (`tope_rafaga`, de serie 3); los que
  pasan de ahí no suenan. **La campana, la vela y entrar en un raíl (con el saque y
  los sumideros) no se saltan nunca** y no cuentan para el tope. Caerse de un raíl
  sí cuenta, y por tanto puede saltarse. La pala guarda sus 70 milésimas, pero no
  cuenta para el tope de la décima.
- **Cuando arranca una campanada** bajan los golpes de la mesa, los raíles y la
  pala (el agache de la campana). El aire y la llama no bajan. **Al cumplir una
  hora y al amanecer, no**: el golpe de la hora y el alba no bajan la mesa; las
  campanadas que cuentan la hora, que llegan después, sí. (`agache_hora = true` lo
  cambia: ver abajo.)
- **En la portada no suena nada** (la mesa juega sola y en silencio). **En la
  pausa**, todo se para donde iba, el aire y la llama también. **El aire sigue
  sonando con el cartel del final** (`aire_calla_al_final = true` lo apaga, ver
  abajo); la llama no (sin vela, no hay llama).
- Un raíl fallado **sin** la soga tensa no suena a nada propio: lo de antes se
  calla y no hay otro en su lugar (con la soga tensa suena la soga que resbala, de
  la campana).
- Los 26 sonidos nuevos de la mesa los genera `herramientas/sonidos_cripta.py`,
  igual que los de la campana (sin voz y sin azar). Uno solo no es síntesis: el de
  la bola nueva lee un cascabel del banco de pruebas del 2D.

### Cinco maneras más de oír la mesa (17-dic, apagadas)

Nadie las ha oído. Las cinco están en `[sonido]`, vienen en `false` y **de serie no
cambian nada de lo que suena** (una noche de 10 minutos sin manos suena igual, sonido
a sonido). Cada una es «la otra manera» de una pregunta abierta; las cinco
necesitan `cripta = true`, salvo una que se dice abajo. Con `cripta = false` todo
sigue como el 7-dic.

- **`agache_hora`** (pregunta 47): encendida, el golpe de la hora cumplida y el del
  alba también bajan la mesa (los golpes, la entrada a los raíles y la pala; el aire
  y la llama no), igual que una campanada: lo que diga `agache_db`, casi un segundo.
  Apagada, solo bajan con las campanadas.
- **`aire_calla_al_final`** (pregunta 35): encendida, cuando sale el cartel del
  final el aire de la sala se apaga poco a poco, en un segundo, y vuelve entero al
  empezar otra noche. Necesita también `mesa_cripta = true`. Durante la sala a
  oscuras de antes del cartel sigue sonando. Apagada, el aire sigue con el cartel,
  como hoy.
- **`primera_bola_suena`** (pregunta 46): encendida, la primera bola de cada noche
  suena al salir, con el mismo cascabel flojo que las que salen después de perder
  una. Necesita `mesa_cripta = true`. Apagada, la primera sale callada.
- **`dianas_sueltas`** (pregunta 45): encendida, cada diana de un banco guarda sus 70
  milésimas por su lado, y dos dianas distintas seguidas suenan las dos. Ojo: puede
  hacer que el sonido de banco completo se pierda (pregunta 50). Necesita
  `mesa_cripta = true`.
- **`campanada_por_valor`** (pregunta 48): encendida, con la vela casi llena la
  campanada y los cascabeles suenan por lo que vale el toque, no por los segundos
  que caben. La vela gana lo mismo y no cambia nada de lo que se ve: solo lo que
  suena. **La campanada cambia también con `cripta = false`**; los cascabeles solo
  suenan con `cripta = true`.

### Las mejoras y las misiones (22-dic, apagadas)

Trece sonidos nuevos, **ninguno oído**: están hechos con fórmulas (sin voz y sin nada
descargado) y medidos con programas. Se encienden con `[sonido] mejoras = true`, y su
volumen es `mejoras_db`. Sin mejoras y sin misiones, con la línea en `true` no cambia
nada de lo que suena.

| Cuando… | Suena… (según está hecho) |
|---|---|
| se encienden los sitios de una oferta (1,2 s después, para que la campanada no lo tape) | tres llamas que prenden, cada una con su nota |
| se coge una mejora | un cierre de hierro y un acorde de bronce |
| un brasero seguido, con su mejora | el hierro del brasero cantando, un poco más agudo cada vez, hasta el décimo |
| una fila entera de lápidas, con su mejora | huesos secos que caen sobre la losa |
| una fila da vela | una gota que sube de tono; si no cabe, dos toques sordos |
| una misión cumplida | la hoja del libro, el sello y dos campanillas |
| cera ganada al cumplir una hora | una gota dura en un platillo, una por cada cera (seis como mucho) |
| la tercera campanada de «tres golpes» | tres golpes de badajo. **No suenan si ese mismo toque cumple una hora o trae el alba** |
| el cuenco se llena o se gasta | gotas que suben y el cuenco que canta; o gotas que bajan y el cuenco tapado |
| el fuelle carga de más | un soplido corto de cuero |
| el pabilo empieza a guardar la vela | la llama que se encoge |

## El texto de la portada

Lo primero que se lee al abrir el juego, encima de las mejores noches, vive en
**`cripta3d\una_noche\portada.txt`**. De serie, desde el 11-dic por la tarde (la eligió
Daniel entre las que mejor entendieron los lectores de prueba; es la pregunta 41):

> Mete la bola por los raíles para que suene la campana.
>
> Cada campanada alarga la vela, que se gasta sola: si se apaga, se acabó la noche.
>
> Hacen falta varias campanadas para cada hora. A la cuarta hora, amanece.

Para cambiarlo, se abre con el Bloc de notas (la propia cabecera del fichero lo
explica) y se guarda. Vale al volver a la portada, sin cerrar el juego. Lo que hay
que saber:

- **Cada línea es un párrafo**, en su orden. Salen **tres como mucho**, y cada una
  se recorta con «…» pasadas unas **180 letras**.
- **`{hora}`** (en minúsculas y sin espacios) se cambia solo por «primera»,
  «segunda», «cuarta»… según `horas_alba` de `numeros.cfg`: así el texto sigue
  diciendo la verdad si se cambia ese número.
- Las líneas que empiezan por `;` son notas y no salen, ni las líneas en blanco.
- **Guardadlo como UTF-8**, que es lo que hace el Bloc de notas si no se le dice
  otra cosa. Con otra codificación las tildes salen rotas.
- Si el fichero falta, está vacío o no se puede leer, sale la frase corta de antes,
  que el juego lleva dentro («Mete la bola por los raíles. Cada campanada da vela. A
  la cuarta hora, amanece.»): la portada nunca se queda sin texto.
- **Mirad la portada después de cambiarla**: el recorte cuenta letras, no sitio.
  Con tres líneas largas, las mejores noches debajo y un aviso de error, el cartel
  se sale por abajo (ver «Lo que se deja como está»).
- Para probar **otro texto sin tocar el de verdad**, `--portada=RUTA` detrás del
  acceso (`JUGAR_UNA_NOCHE.bat -- --portada=C:\ruta\otra.txt`).
- Para volver a la portada del 7-dic, dos líneas: «Que no se apague la vela.» y
  «Si cumples la {hora} hora, amanece.».
- Para volver a la de la noche del 11-dic, una línea: «Mete la bola por los raíles.
  Cada campanada da vela. A la {hora} hora, amanece.».

## Los números

Todos están en un solo fichero, **`cripta3d\una_noche\numeros.cfg`**, que se
abre con el Bloc de notas. Cada número lleva encima qué es y entre qué valores
tiene sentido probarlo. Se puede cambiar **con el juego abierto**: guardad el
fichero y vale desde la noche siguiente (salvo con `VER_EL_ALBA.bat`, que lee su
copia). **Todas las claves son obligatorias** (menos las de las listas de raíles):
si falta una, el juego lo dice y no empieza la noche.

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

### Lo que cambió el 11-dic

Los interruptores nuevos, con su valor de serie y lo que pasa al cambiarlos:

| Apartado y clave | De serie | Al cambiarlo |
|---|---|---|
| `[tocan]` `altar` | `true` | `false`: el ALTAR carga y arma la campana, pero no la toca (como el 7-dic) |
| `[pagan]` `altar` | `1500` | `0`: completar el ALTAR no da repique (como el 7-dic). Probar entre 0 y 3000 |
| `[tocan]` `escalinata` | `false` | `true`: la ESCALINATA vuelve a tocar la campana (sigue sin tener flecha que arda) |
| `[ayuda]` `pistas_campana` | `false` | `true`: vuelven las cinco pistas de la campana en las primeras noches, como el 7-dic. Cuántas noches las ven lo sigue mandando `pistas_noches` |
| `[ayuda]` `pistas_noches` | `3` | cuántas noches de cada persona salen las pistas que quedan (la de lanzar). `0`: ninguna de esas; el aviso del alba no depende de esto |
| `[pantalla]` `letrero_campana` | `false` | `true`: vuelve el bloque CAMPANA MAYOR (barra, frases y nombre del raíl) |
| `[pantalla]` `segundos_vela` | `false` | `true`: vuelven los «+N s» y «−4 s» junto al candelero |
| `[sala]` `disco` | `true` | `false`: ningún disco, y vuelve el resplandor de antes bajo la campana grande |
| `[sala]` `bocas_arden` | `true` | `false`: las flechas de antes, que corren todas con la campana lista. La flecha del ALTAR se queda |
| `[sala]` `campanilla` | `false` | `true`: vuelve la campanilla junto al cirio, con su inclinación y sus chispas |
| `[horas]` `horas_alba` | `4` | la hora que es el alba (de 1 a 6). `VER_EL_ALBA.bat` lo pone a 1 en su copia |

Del sonido, **solo las siete de la campana y las seis de la mesa** (el apartado
`[sonido]` tiene más claves, y cada una lleva su comentario en el fichero). Los
volúmenes van en decibelios: 0 = como salen, más es más fuerte, menos es más flojo.
Fuera del rango que se dice, el fichero se rechaza con el aviso de siempre.

| Clave de `[sonido]` | De serie | Qué es |
|---|---|---|
| `cripta` | `true` | interruptor general. `false`: todos los sonidos (campana **y mesa**) como el 7-dic, y las otras doce de esta tabla no hacen nada |
| `llamada_cada_s` | `8.0` | cada cuántos segundos repite su tintín la campana lista. `0`: no repite; si no es 0, desde 1. Probar entre 5 y 15 |
| `llamada_db` | `-6.0` | cuánto más flojo suena ese tintín repetido que el primero (decibelios, entre −60 y 12). Probar entre −12 y 0 |
| `llamada_arriba` | `true` | `false`: con la bola en el piso de arriba no repite |
| `latido_en_saque` | `true` | `false`: el latido de vela baja calla con la bola en el carril o subiendo por el campanario (la vela no arde mientras tanto) |
| `ensena_db` | `0.0` | volumen del golpe de carga, la soga, el raíl fallado, los cascabeles, el pozo y el derrame. Probar entre −6 y 6 |
| `agache_db` | `-8.0` | cuánto bajan los golpes de la mesa mientras arranca una campanada. `0`: no bajan. Entre −60 y 0. Probar entre −12 y 0 |
| `mesa_cripta` | `true` | interruptor de **la mesa**: `true` o `false`. `false`: los golpes de la mesa suenan como antes de este paso (como el 7-dic) y las otras cinco de la mesa no hacen nada. **Necesita `cripta = true`**: con `cripta = false` no hace nada, valga lo que valga (ver la receta de abajo) |
| `braseros_afinados` | `false` | `true` o `false`. `true`: los braseros y los incensarios suenan con nota, cada uno una de tres (re, la y fa los braseros; sol, re y do, más agudas, los incensarios; se reparten por el número de la pieza, y vuelta a empezar), siempre igual. `false`: sin nota, con un poco de tono al azar |
| `mesa_db` | `0.0` | volumen de los golpes de la mesa **y de entrar en los raíles**. Entre −60 y 12. Probar entre −6 y 6 |
| `pala_db` | `0.0` | volumen de la palanca al pulsar las palas (con el jugador automático suena unas 42 veces por minuto). Entre −60 y 12. Probar entre −12 y 3 |
| `sala_db` | `0.0` | volumen del aire de la sala y de la llama. Entre −60 y 12. Probar entre −12 y 6 |
| `tope_rafaga` | `3` | cuántos golpes de la mesa como mucho empiezan en una décima de segundo (los que pasan no suenan; la campana, la vela y entrar en los raíles no cuentan). Un **número entero** (sin decimales: `2.5` se rechaza): `0` o desde `2`. `0`: sin ese tope, y siguen valiendo las 70 milésimas de cada pieza. `1` se rechaza: con 1, el banco completo no sonaría nunca. Probar entre 2 y 5 |

**Volver de golpe a la demo del 7-dic:** `disco = false`, `bocas_arden = false`,
`campanilla = true`, `letrero_campana = true`, `segundos_vela = true`,
`pistas_campana = true`, `[tocan] altar = false`, `[tocan] escalinata = true`,
`[pagan] altar = 0` y `[sonido] cripta = false`; y en `portada.txt`, las dos
líneas de antes. **No vuelve del todo igual**: la flecha del ALTAR se queda, y el
cartel del final ya no dice «Cumpliste las 1 horas» cuando el alba es en la
primera hora. **Del sonido basta `cripta = false`**: apaga la campana y la mesa, y
`mesa_cripta` ya no importa.

**Qué suena con cada combinación de `cripta` y `mesa_cripta`** (lo sostiene
`sonido_noche.gd`, y la comprobación del sonido prueba las cuatro):

| `cripta` | `mesa_cripta` | Qué suena |
|---|---|---|
| `false` | `false` | todo como el 7-dic |
| `false` | `true` | **lo mismo que la fila de arriba**: sin `cripta`, `mesa_cripta` no hace nada. Ni los golpes nuevos, ni el aire, ni la llama; la mesa suena como el 7-dic |
| `true` | `false` | la campana nueva (sus quince sonidos y el agache), con la mesa como el 7-dic: los golpes de antes y **sin** aire ni llama |
| `true` | `true` | todo lo nuevo: la campana y la mesa |

Para dejar **solo la mesa** como el 7-dic y la campana nueva: `cripta = true` y
`mesa_cripta = false`. No hay forma de tener la mesa nueva con la campana de antes.

Cosas que seguramente queráis probar:

| Para… | Cambia |
|---|---|
| **ver el alba sin ganarla** | abrir con `VER_EL_ALBA.bat` (o `horas_alba = 1` y luego dejarlo en 4) |
| noches más largas o más cortas | `precio_hora_1` (más alto, noche más corta) o `inicial` (no puede pasar de `tope`, que hoy es 200: para empezar con más, subid los dos) |
| que perder la bola duela más o menos | `por_drenaje` y `derrame` |
| que el ALTAR deje de tocar la campana | en `[tocan]`, `altar = false` (y `altar = 0` en `[pagan]`) |
| que la escalera del centro vuelva a tocarla | en `[tocan]`, `escalinata = true` |
| que ver el alba acabe la noche | `alba_termina = true` |
| ver los segundos de vela con número | `segundos_vela = true` (los «+N s» junto al candelero) o `vela_2d = true` (el panel plano en vez del candelero) |
| campanadas más fuertes o más flojas | `campanas_db` |
| apagar el disco o las flechas que arden | `disco = false` o `bocas_arden = false` |
| oír la demo sin los sonidos nuevos, de la campana ni de la mesa | `[sonido] cripta = false` |
| oír la campana nueva con la mesa como el 7-dic | `[sonido] mesa_cripta = false` |
| golpes de la mesa y raíles más fuertes o más flojos | `mesa_db` (la pala, `pala_db`; el aire y la llama, `sala_db`) |
| menos o más golpes seguidos en la mesa | `tope_rafaga` (más bajo, menos golpes; desde 2, o `0` para quitar ese tope) |
| que braseros e incensarios suenen con nota | `braseros_afinados = true` |

### Lo que cambió la mañana del 11-dic

Hecho sin jugar ni oír, en una copia aparte de la carpeta de jugar. **En una noche
normal no cambia nada de lo que se juega ni de lo que suena**: lo que se arregló
son casos raros o avisos del fichero de números.

**Defectos arreglados** (los encontró una revisión que leía el código, y los
arregló otro agente):

- Si la vela se apagaba justo después de un toque (o al perder la bola justo
  después de tocar), en el cartel del final **la campana grande se quedaba
  volteando** y el rescoldo del disco, encendido. Ahora la campana se va parando
  sola y el rescoldo se apaga.
- Si la vela se apagaba en el medio segundo que espera el chorro de cascabeles,
  **el chorro sonaba con la vela ya apagada**. Ahora no suena.
- Después de cambiar `numeros.cfg`, **el candelero de la portada seguía con los
  números de antes** (por ejemplo, la vela con la que se empieza). Ahora los toma
  al volver a la portada.
- Con muchos sonidos de la campana seguidos (cargas, pozo, derrame), **uno podía
  cortar un chorro de cascabeles a medias**. Ahora usan primero un hueco libre y,
  si no queda ninguno, cortan el sonido que está más a punto de acabar (en el caso
  que se encontró, una carga), no el chorro.
- Con `VER_EL_ALBA.bat` y un error en `numeros.cfg`, **la portada mandaba
  corregir y volver a elegir**, y eso no podía funcionar. Ahora dice que hay que
  cerrar el juego y volver a abrir el acceso (ver «Cómo se abre»).
- `VER_EL_ALBA.bat` **no abría** si la línea de `horas_alba` llevaba espacios
  delante. Ahora abre, y si no encuentra la línea, lo dice con un ejemplo.
- Dos avisos del fichero de números **proponían un arreglo que tampoco valía**: en
  `[tocan]` proponían un número donde va `true` o `false`, y «Escríbelo así»
  proponía a veces un número fuera de lo que admite esa línea. Ahora proponen un
  ejemplo que vale.
- Los comentarios de `numeros.cfg` que ya no decían la verdad con lo de serie
  (`subida`, `toque_mediano_s`, `esquila_db`, `llamada_arriba`, `tope_rafaga`,
  `lanzadera` de `[carga]`, los volúmenes, `pala_db` y `pistas_noches`) están
  puestos al día. El de `pala_db` dice ahora que, con el jugador automático, la
  pala suena unas 42 veces por minuto (antes decía 70), y el de `pistas_noches`,
  que el aviso del alba no depende de él (antes decía que sale siempre).

**Lo que ahora rechaza el fichero de números** (con el aviso de siempre):

- `tope_rafaga = 1`: con 1, el banco completo no sonaría nunca. Vale `0` (sin
  tope) o desde `2`.
- Los volúmenes (`campanas_db`, `esquila_db`, `vela_db`, `llamada_db`,
  `ensena_db`, `mesa_db`, `pala_db` y `sala_db`): **como mucho +12** (antes, +24;
  más fuerte, el sonido se rompe). `agache_db` sigue entre −60 y 0.

**Dos opciones nuevas en `[sala]`, para probar.** El examen con fotos de la noche
dijo que nadie leía el disco del suelo como la campana: los lectores señalaban la
campana grande de bronce. Estas dos opciones sirven para probar si se lee mejor
sin ella o con la palabra escrita. De serie dejan todo como estaba.

| Clave de `[sala]` | De serie | Qué hace cada valor |
|---|---|---|
| `campana_grande` | `2` | `2`: la campana grande de bronce, entera, como siempre. `1`: apagada: sigue en su sitio, pero quieta, oscura y sin brillo; al tocar no echa su onda dorada, y de ella no sale el oro que corre a la vela. `0`: fuera: no se ve la campana ni lo que echa al tocar, y tampoco sale de ella el oro (la viga de la que colgaba se queda, porque de ella cuelgan los tirantes de los raíles). Con 1 y con 0, y `disco = false`, tampoco se enciende el resplandor de debajo de la campana. Un número entero: 0, 1 o 2 |
| `rotulo_campana` | `false` | `true`: la palabra CAMPANA grabada en el suelo junto a cada disco (en la nave, debajo del disco, entre las puntas de las palas; en el ábside, encima del suyo). Va con el disco: con `disco = false` no sale. `false`: no está |

Las dos **solo cambian lo que se ve**: la partida, las reglas y el sonido son los
mismos. Ojo con una cosa: **añadir una opción a `numeros.cfg` cambia la huella de
los números** (el código con el que la hoja de resultados agrupa las noches). Así
que la hoja pone aparte las noches de antes y las de después de este cambio,
aunque se juegue con los mismos números (ver «Dónde queda lo jugado»). Y un
`numeros.cfg` viejo, sin estas dos líneas, ya no vale si se le pasa al juego con
`--numeros=`: dice «falta la línea «campana_grande» en [sala]».

**El repaso a la contra arregló cuatro cosas de estas dos opciones** (cada una
con su comprobación, que vio fallar antes del arreglo):

- Con `campana_grande = 1`, vista desde arriba, quedaban **tres aros oscuros
  flotando** donde estaba la campana. Ahora se esconden. Lo miró en una foto
  desde arriba: antes, tres aros negros; ahora, nada.
- Con `disco = false`, el rótulo escribía CAMPANA junto a nada. **Ahora, sin
  disco, no hay rótulo.**
- De serie se creaban los dos letreros escondidos y se cargaba su letra. **Ahora
  no se crea nada** hasta la primera vez que se enciende (y sigue encendiéndose
  si se cambia `numeros.cfg` con el juego abierto).
- Los comentarios de `numeros.cfg` (`campana_grande` y `rotulo_campana`) y de los
  ficheros de la campana dicen ahora lo que hace el código.

Y añadió una comprobación que faltaba: que con `campana_grande = 1` el golpe del
badajo no eche la onda ni el destello. **No arregló** una cosa pequeña: con
`campana_grande = -1`, `1.5` o `si`, el aviso del fichero no dice qué valores
valen. (Se arregló el 17-dic: ver «Lo que cambió el 17-dic».)

Además, los ficheros de la demo ya no entran en el paquete de la web 3D (donde la
demo no se abre): una línea de `export_presets.cfg`.

Quién lo comprobó y cómo: el agente que hizo los arreglos vio fallar cada
comprobación nueva rompiendo el juego a propósito, salvo dos (la del candelero de
la portada y la del pie con `VER_EL_ALBA.bat`). Después, el repaso a la contra
hizo 17 roturas a propósito, una por cada arreglo de la mañana (esas dos
incluidas) y por cada cosa de la campana: 16 se cazaron a la primera, y la que no
(el badajo con la campana apagada) se caza ahora con la comprobación nueva. Con
todo de serie, una tanda de seis noches del jugador automático sale **igual campo
a campo** que anoche; solo cambia la huella (de `8e7eafd4` a `4bcd0393`). Al final,
las seis comprobaciones, todas con 0 fallos: reglas 800.324, sonido 318, escena
475, batería 647 de 647, disco 109 y bocas 160 (la de la escena y la batería, con
su «1 con ERROR» de siempre, a propósito). El agente de los textos y el repaso
ensayaron `VER_EL_ALBA.bat` sobre copias, con un Godot falso que solo apunta lo
que recibe; el doble clic de verdad, no. **Nadie ha jugado ni oído nada de esto**;
de lo que se ve, solo hay fotos fijas.

**Los últimos arreglos** (después de una segunda mirada a todo lo de la mañana):
lo que para la campana grande en el cartel del final se hacía antes de apuntar
los dos últimos renglones de la grabación (`n_fin` y `tramo_fin`), y esos dos
decían «la campana no suena» cuando aún sonaba. Ahora se hace justo después de
apuntarlos: la campana se sigue parando igual, y la grabación sale como anoche. Lo demás son huecos de las
comprobaciones, ya tapados: los ocho volúmenes que no pueden pasar de 12, uno a
uno; que `VER_EL_ALBA.bat` lleve la misma expresión que ensaya la prueba (también
con la línea de `horas_alba` sangrada) y el nombre de copia que reconoce el juego;
el pie con esa copia, comparado con su texto escrito a mano; el tinte de la
campana entera, escrito a mano; que el `numeros.cfg` de verdad traiga
`campana_grande = 2` y `rotulo_campana = false`; y que al volver a la portada se
tome también la espera del cartel. Cada comprobación nueva se vio fallar una vez,
rompiendo a propósito lo que mira.

**La frase de la portada es otra** desde el 11-dic por la tarde: Daniel eligió la M2,
la que mejor entendieron los lectores de prueba (pregunta 41). Es lo único de la
mañana que cambia lo que se ve con todo de serie. Tiene tres renglones en vez de
uno. Ninguna persona la ha leído todavía en el juego: solo lectores de prueba, con
la frase sola, y hay una foto de la portada con ella.

### Lo que cambió el 17-dic

Hecho sin jugar ni oír, en la misma copia aparte. **Con todo de serie el juego es
el mismo que el que tenéis**: se juega igual y suena igual (cómo se comprobó, en «Lo
que se ha comprobado sin manos»). Lo único que cambia con todo de serie es lo que
se escribe: la huella de los números y siete renglones más en la cabecera de lo que
se graba, y la frase de algunos avisos del fichero de números mal escrito (más abajo).

**Siete líneas nuevas en `numeros.cfg`, todas apagadas de serie.** Cada una sale
de una pregunta que estaba abierta, para poder probar las dos maneras jugando. No
decide nada: el valor de serie es el de siempre. **Son obligatorias, como todas**: un
`numeros.cfg` guardado de antes no vale con el juego nuevo (pregunta 52).

| Apartado y clave | De serie | Encendida, hace | Responde a |
|---|---|---|---|
| `[ayuda]` `espera_portada` | `0.0` | un número de segundos (entre 0 y 5; probar entre 0,5 y 2). Desde que se llega a la portada, durante esos segundos **no hacen caso D, F, O ni ENTER**: así quien se sienta y prueba la pala derecha no empieza sin querer una noche como DANIEL. Vale cada vez que se llega a la portada: al abrir el juego, al acabar una noche y al dejarla. No se ve nada distinto mientras espera. ESC, P, C, G, H y Alt + F4 hacen lo de siempre. Cuenta **desde que se llega**: no se vuelve a empezar con cada pulsación. Si además sale el aviso de un fichero mal escrito, corren las dos esperas a la vez (esta y la `espera` de `[fin]`) y hay que pasar las dos | 42 (y 53) |
| `[ayuda]` `mejores_de_ahora` | `false` | `true`: la portada cuenta, para la mejor noche de cada persona, **solo las noches jugadas con los mismos números que hay ahora** en el fichero. Encender o apagar esta línea no cuenta como cambiar números. Con `true`, cada número que se cambie deja la portada sin mejores noches hasta que se juegue otra, y las noches de antes de esta opción (también las del 7-dic) no cuentan nunca. No cambia el «JUGAR COMO…» de ENTER, las pistas de las primeras noches ni el cartel del final | 43 (y 44, 51 y 54) |
| `[sonido]` `agache_hora` | `false` | `true`: el golpe de la hora cumplida y el del alba bajan la mesa igual que una campanada | 47 (y 58) |
| `[sonido]` `aire_calla_al_final` | `false` | `true`: al salir el cartel del final, el aire de la sala se apaga en un segundo, y vuelve al empezar otra noche | 35 (y 55 y 56) |
| `[sonido]` `primera_bola_suena` | `false` | `true`: la primera bola de cada noche suena al salir | 46 |
| `[sonido]` `dianas_sueltas` | `false` | `true`: cada diana de un banco suena por su lado | 45 (y 50) |
| `[sonido]` `campanada_por_valor` | `false` | `true`: con la vela casi llena, la campanada y los cascabeles suenan por lo que vale el toque | 48 (y 57) |

Las cinco de `[sonido]` están detrás de `tope_rafaga` en el fichero, y las dos de
`[ayuda]` detrás de `vela_2d`; cada una lleva su comentario. Qué suena con
cada una de sonido, en «Qué se oye». Nadie ha visto la espera con la carga real del
juego al abrir (ver «Lo que no está comprobado»).

**El aviso de `campana_grande` ahora dice qué vale.** Detrás de cualquier error de
esa línea (`-1`, `1.5`, `si`, `true`…) sale «Vale 0, 1 o 2: 2, la campana grande
entera; 1, apagada; 0, fuera.». Con `3` ya lo decía y no se repite. Es lo que la
mañana del 11-dic dejó sin arreglar.

**El aviso de una línea que no se entiende, también.** Antes decía siempre «Ahí va un
número (con punto en los decimales) o true / false», aunque la línea fuera de sí o
no (donde un número no vale) o de número (donde no vale true / false). Ahora dice
«Ahí va true o false.» en las líneas de sí o no y «Ahí va un número (con punto en los
decimales).» en las de número; la frase de antes solo queda si el juego no sabe de
qué es la línea. **Es lo único que dice distinto el juego con todo de serie**: se
comparó con 2.214 ficheros de números mal escritos de todas las maneras y cambia la
frase de 148 avisos (los 10 de `campana_grande`, 94 de número y 44 de sí o no). En
otros 138 solo cambia el número de línea (114) o la lista de líneas que nombran (24),
porque el fichero tiene ahora más líneas; los otros 1.928 salen iguales.
Con una pega pequeña (pregunta 59): en las líneas que piden un número **entero** la
frase nueva también dice «con punto en los decimales».

**Lo que se graba y la huella.** La cabecera de cada grabación apunta todos los
números con que se jugó, así que lleva siete renglones más, uno por línea nueva. Y
**las siete líneas cambian la huella de los números** (de `4bcd0393` a `84940653`
con los de serie), como cualquier opción que se añade (pregunta 44): la hoja de
resultados pone aparte las noches de antes y las de después, aunque se juegue igual.

**Los comentarios.** Los de `dianas_sueltas` y `espera_portada` dicen ahora lo que
hace el código (el primero avisa de que el banco completo se puede perder; el
segundo, de cómo corren las dos esperas). Ningún valor cambia.

**Probar cada una** (en el Bloc de notas, guardar y jugar; de una en una, para saber
qué se oye): `espera_portada = 1.0`, `mejores_de_ahora = true`, `agache_hora = true`,
`aire_calla_al_final = true`, `primera_bola_suena = true`, `dianas_sueltas = true`,
`campanada_por_valor = true`. Para volver: `0.0` y `false`.

### Lo que cambió el 18-dic: las mejoras (apagadas)

Hecho el 18-dic por la mañana, sin nadie delante y en la misma copia aparte. **Las
mejoras vienen apagadas** (`[mejoras] encendidas = false` en `numeros.cfg`) y, apagadas,
la noche es la de siempre. Son la segunda mitad del primer paso de la propuesta que
eligió Daniel el 10-dic (la primera mitad, la campana en el suelo, es de la noche del 10
al 11). **Nadie las ha jugado ni visto moverse, y no suenan a nada nuevo.**

**Lo que pasa encendidas.** En `numeros.cfg`, apartado `[mejoras]`, `encendidas =
true` (vale desde la noche siguiente):

1. Con la primera campanada de la noche se abre una **oferta**: se encienden tres
   sitios de la mesa, cada uno con una mejora. El raíl del CORO da la de los braseros,
   la CATACUMBA da la de la vela y la fila de LÁPIDAS (las tres de abajo) da la de las
   lápidas.
2. **El primero que completes se lleva su mejora** y los otros dos se apagan. Completar
   es entero: el raíl de punta a punta (entrar y caerse no vale), o las tres lápidas
   tumbadas. Si ya había lápidas tumbadas al abrirse la oferta, faltan menos. Los
   ESCUDOS y los EXVOTOS no son sitio.
3. El raíl que da la campanada no se lleva la oferta que esa campanada abre: hay que
   volver a completar un sitio encendido.
4. Con la campana lista, el raíl que se lleva la mejora también toca la campana: pasan
   las dos cosas.
5. Con cada hora cumplida, otra oferta con las mejoras que queden: la primera es entre
   tres sitios, la segunda entre dos y la tercera ya no elige (un sitio, y hay que
   acertarlo). Después no hay más. Si se cumple una hora con una oferta abierta, la
   nueva espera y se abre en cuanto cojas la de ahora. El alba, con `[horas]
   alba_termina = false` (lo de serie), cuenta como cualquier otra hora: si quedan
   mejoras, trae su oferta y la noche sigue.
6. Si pierdes la bola con sitios encendidos, siguen encendidos. La pausa tampoco los
   apaga.
7. Una mejora empieza a valer en el golpe siguiente al que te la da. Al acabar la noche
   (se apaga la vela, llega el alba con `alba_termina = true` o dejas la noche con ESC)
   los sitios se apagan y la oferta que esperaba se pierde; lo que ya habías cogido se
   sigue viendo junto a la vela en el cartel del final. La noche siguiente empieza sin
   nada.

**Las tres mejoras:**

- **Braseros:** cada brasero de abajo que das seguido vale 100 más que el anterior (100,
  200, 300…), hasta 1.000. «Seguido» es sin que la bola choque con una pala (aunque no la mováis: basta que caiga sobre ella con algo de fuerza) y sin perderla.
  La cuenta empieza al coger la mejora: los braseros de antes no cuentan. Los
  incensarios de arriba pagan lo de siempre y no cortan la cuenta.
- **Lápidas:** cada lápida vale más cuantas más haya ya tumbadas en su fila (250, 500 y
  750), y la fila entera el doble (5.000 en vez de 2.500). Los escudos no cambian.
- **Vela:** cada fila completa de lápidas o de escudos da 12 segundos de vela, sin pasar
  del tope. Esos segundos no acercan la hora. Los exvotos de arriba no dan. Con la vela
  llena no entra nada.

**Lo que se ve.** Son luces lisas de color, sin dibujo ni letras; la bola no choca con
ellas. Cada mejora tiene su color y ninguno es dorado, para no confundirse con las
bocas que arden cuando la campana está lista: braseros, rojo carmesí; lápidas, verde;
vela, lila.

1. **Los sitios encendidos**: un aro de luz en el suelo alrededor de la flecha del CORO
   y de la CATACUMBA, y un charco al pie de cada una de las tres lápidas. Laten una vez
   cada dos segundos. Al coger una mejora, se apagan las otras.
2. **La mejora que llevas**: una ficha redonda de luz de su color junto a la vela, a la
   derecha del cirio, en fila (la primera que cogiste, a la izquierda).
3. **Los braseros** (con su mejora): con cada brasero seguido, bajo los tres de abajo
   se enciende un charco que va del rojo al blanco, y sus brasas brillan más. A los diez
   seguidos, blanco del todo. Cuando la bola choca con una pala o se pierde, se apaga.
4. **Los huecos de las lápidas** (con su mejora): cada lápida tumbada deja su hueco
   encendido en verde mientras está tumbada.
5. **La gota** (con la mejora de la vela): cuando una fila os da sus segundos, una gota
   lila sube por el cirio, del plato a la punta, en poco más de un segundo.

Los colores, los tamaños y el latido no tienen líneas en `numeros.cfg`: están al
principio de `cripta3d/una_noche/mundo/mejoras.gd`, cada uno con su explicación.

**Cómo se prueba jugando:**

1. Poner `encendidas = true`, guardar y empezar una noche.
2. Llenar y tocar la campana una vez. Tienen que salir el aro rojo carmesí del CORO (en las fotos se ve más bien rosa), el aro lila
   de la CATACUMBA y los tres charcos verdes de las lápidas. Mirad si se ven desde la
   vista de jugar y si se distinguen de las flechas que arden con la campana lista.
3. Completar uno de los tres. Las otras luces se apagan y sale la ficha junto a la vela.
4. Con la de los braseros: dad a los braseros de seguido y mirad el charco pasar de rojo
   a blanco; cuando la bola vuelva a chocar con una pala, mirad que se apaga.
5. Con la de las lápidas: tumbad lápidas y mirad el hueco verde; la tercera y la fila
   tienen que sumar mucho más.
6. Con la de la vela: completad una fila de lápidas o de escudos y mirad subir la gota.
7. Para probar una sola mejora, dejad `encendidas = true` y poned a `false` las otras
   dos líneas (`braseros`, `lapidas`, `vela`): las ofertas solo traen esa.
8. Al acabar, `encendidas = false`.

**Las nueve líneas de `[mejoras]`.** Como todas, tienen que estar las nueve en el
fichero (pregunta 52).

| Línea | De serie | Qué hace | Se puede poner |
|---|---|---|---|
| `encendidas` | `false` | el interruptor: apagada, la noche de siempre | true o false |
| `braseros` | `true` | `false`: la de los braseros no sale en las ofertas | true o false |
| `lapidas` | `true` | `false`: la de las lápidas no sale | true o false |
| `vela` | `true` | `false`: la de la vela no sale | true o false |
| `mas_brasero` | `100` | cuánto más vale cada brasero seguido que el anterior | 0 a 1000 |
| `tope_brasero` | `1000` | lo más que vale un brasero seguido (nunca baja de lo que vale un brasero normal) | 100 a 10000 |
| `paso_lapida` | `1.0` | cuánto más vale cada lápida por cada una ya tumbada en su fila | 0 a 5 |
| `fila_doble` | `2.0` | por cuánto se multiplica la fila entera de lápidas | 1 a 5 |
| `vela_fila` | `12.0` | segundos de vela por cada fila completa | 0 a 60 |

Con `mas_brasero = 0`, con `paso_lapida = 0` y `fila_doble = 1`, o con `vela_fila = 0`,
esa mejora se ofrece y se ve, pero no da nada. Con `encendidas = false`, las otras
ocho líneas no cambian la noche, pero tienen que estar bien escritas (una mal escrita no
deja empezar) y cuentan para la huella de los números.

Con las mejoras encendidas, la grabación de cada noche lleva dos renglones nuevos: uno
al abrirse cada oferta y otro al coger cada mejora (cuál, en qué sitio y de qué oferta).
Apagadas, no.

**Lo que cambia aunque estén apagadas.** La noche se juega y suena igual: se comparó con
lo que se grabó anoche con el código de antes. Una noche de 10 minutos sin manos: los
2.013 sonidos y los 11.092 cambios de volumen o tono, iguales uno por uno. 16 noches
enteras de los jugadores automáticos (6 bien jugadas y 10 mal): las 16 iguales, dato a
dato (26 datos por noche). Los 6.718 sucesos de la noche grabada, iguales (solo
cambian los 60 renglones de la hora del reloj de pared). Y las tres noches grabadas de
anoche, repetidas con las reglas nuevas: 0 diferencias. Esto se hizo sobre el primer
punto de control. Después de los arreglos se repitió lo gordo con el código del juego
que se entrega (la noche de 10 minutos sin manos, las 16 noches, una sesión entera a
teclazos de 40.302 fotogramas y la noche grabada de anoche): todo igual otra vez.
Solo cambian tres cosas, que no tocan el juego:

1. **La huella de los números** pasa de `84940653` a `f66dfc42`. La hoja de resultados
   pone aparte las noches jugadas con el parche, aunque se juegue igual; y con
   `mejores_de_ahora` encendido, las mejores noches de la portada empiezan de cero.
2. **Cada noche grabada lleva nueve renglones más** al principio (los números de las
   mejoras).
3. **Un fichero de números sin el apartado `[mejoras]` no deja empezar.** El aviso dice
   las nueve líneas que faltan, pero no qué valor poner. El `numeros.cfg` del parche ya
   las trae. Pasa con cualquier otro fichero que se use con `--numeros=`; para jugar
   como antes basta añadirle las nueve líneas con `encendidas = false`.

Las grabaciones de antes se siguen pudiendo repetir y comprobar. Apagadas, el juego hace
un poco más de trabajo que antes, que no se nota (dos apuntes por golpe, una llamada
vacía por golpe de pala y, en cada fotograma, una llamada al dibujo de las mejoras que
mira dos datos y sale); está leído en el código, el tiempo no se ha medido. Y se probaron 28 ficheros
de números con `[mejoras]` tocado: los 26 mal escritos (texto por número, fuera de rango, líneas
repetidas, de más o de menos) se rechazan, todos, con un aviso que dice qué línea está mal; los otros dos (el de serie y uno raro pero válido) se aceptan.

**Lo que dicen las medidas** (las tres, de un programa o de lectores que no son
personas; ninguna es una mano):

- **¿Se pueden apuntar los tres sitios?** Un programa movió la mesa grande con la bola
  parada en la pala. Sí se pueden, **cada uno desde una sola pala**. El CORO, solo
  desde la derecha, con 56 milésimas de segundo de margen (unos 6 fotogramas de la
  física). La CATACUMBA, solo desde la derecha, 60 milésimas. Una LÁPIDA, solo desde la
  izquierda, 150 milésimas (fácil). La fila ENTERA de lápidas casi nunca cae de un tiro:
  lo mínimo son dos, y repitiendo el mismo tiro sale en dos o tres más o menos la
  mitad de las veces; la última, si es de un lado, tiene entre 33 y 108 milésimas. Con
  la bola en la pala izquierda solo hay una mejora a la que apuntar (las lápidas). Sale
  casi igual que lo que midió el rumbo el 3-dic en la mesa pequeña. **Esto es un
  programa, no una mano**: no mide el error de una mano de verdad, ni que la bola pare
  siempre en el mismo punto de la pala, ni que se vea dónde ha parado, ni los tiros al
  vuelo. Informe: `C:\dev\cascabel-rumbo\mejoras_18dic\apuntar\INFORME.md`.
- **¿Se entiende mirando?** Tres lectores (un modelo, no personas) que no sabían nada
  miraron las diez capturas. Los tres vieron los tres sitios encendidos y dijeron que la
  mesa les proponía ir ahí; los tres unieron por el color las fichas de junto a la vela
  con los sitios. **Ninguno supo decir qué hace cada mejora.** Lo más flojo: la gota de
  la vela (dos «ni idea») y el cambio de los braseros («muy pequeño», dos de tres).
  **Esto es un programa, no una mano**, con dos pegas: los nombres de los ficheros daban
  pistas, y son fotos quietas y elegidas. No sustituye a que lo miréis jugando. Salió
  además que los dos agujeros del suelo, que se ven teñidos de rojo y de morado, se
  confunden con las luces de la oferta. Ese brillo no lo ponen las mejoras: sale
  también sin oferta, y en una captura de anoche, con el código de antes, los agujeros
  ya se ven con brillo morado. Por qué el de la izquierda sale rojo en las capturas de
  hoy no se ha mirado.
  Resultado: `C:\dev\cascabel-rumbo\mejoras_18dic\examen_fotos\RESULTADO.md`.
- **¿Qué les pasa a los jugadores automáticos con las mejoras encendidas?** Las mismas
  16 noches de la medida de anoche (6 del que juega bien y 10 del que juega mal), ahora
  con las tres mejoras encendidas y los números de serie:
  - **El que juega bien**: la noche pasa de 15,5 a **18,7 minutos** (la del medio de las
    seis; antes iban de 14,5 a 16,0 y ahora de 17,2 a 21,3) y cumple **5 horas en vez de
    4, en las 6 noches**. Las 6 siguen viendo el alba. Coge la primera mejora a los 0,9
    minutos la del medio (la que más tarda, 1,8) y acaba las 6 noches con las tres.
  - **El que juega mal**: la del medio, de 8,8 a **10,1 minutos** (antes iban de 6,4 a
    10,7; ahora de 7,6 a 15,4). Las 10 noches duran más; cumple más horas en 6 de las 10 y menos en ninguna;
    ve el alba en 1 de 10 (antes, en ninguna). Coge la primera mejora en las 10 noches,
    a los 1,1 minutos la del medio (la que más tarda, 2,1): **antes de los 2 minutos en 9
    de 10**, que es justo lo que pedía la propuesta. Acaba con las tres en 7 noches y con
    dos en 3 (la que se queda sin coger es siempre la de la CATACUMBA).
  - **Qué sitio se lleva la primera.** Al que juega bien: la CATACUMBA 3 veces, las
    LÁPIDAS 2 y el CORO 1. Al que juega mal: las LÁPIDAS 5, la CATACUMBA 4 y el CORO 1.
    La propuesta pedía que ningún sitio se llevara más de la mitad: las lápidas se
    llevan justo la mitad en el que juega mal. **El CORO casi nunca es la primera** (1
    de 6 y 1 de 10).

  **Esto es un programa, no una mano**, y son pocas noches: con 6 y con 10, los números
  bailan. Lo que sí dice es que las mejoras, con estos números, **alargan la noche**
  (pregunta 82): al que juega bien le dan una hora más siempre. No dice si eso gusta, ni
  si se entiende. Los datos: `C:\dev\cascabel-rumbo\mejoras_18dic\medida\`.

  **Cada mejora por separado** (medido el 18-dic a mediodía, después de escribir lo de
  arriba: las mismas 16 noches con solo esa mejora en las ofertas; la noche del medio y
  las horas que cumple):

  | | El que juega bien (6 noches) | El que juega mal (10 noches) |
  |---|---|---|
  | Apagadas | 15,5 min · 4 horas | 8,8 min · 2 horas |
  | Solo la de la vela | 18,4 min · 5 horas | 10,6 min · 2 horas |
  | Solo la de las lápidas | 16,1 min · 4 horas | 8,9 min · 2 horas |
  | Solo la de los braseros | 15,9 min · 4 horas en tres noches y 5 en tres | 9,0 min · 2 horas |
  | Las tres | 18,7 min · 5 horas | 10,1 min · 2 horas |

  O sea: **lo que alarga la noche es la mejora de la vela**. Las otras dos mueven la
  noche del medio unas décimas de minuto, menos de lo que bailan los números (alguna
  noche suelta sube hasta 2 minutos, y con la de los braseros dos noches salen más
  cortas). Esta medida mira cuánto dura la noche y cuántas horas se cumplen, no los
  puntos. Ninguna rompe la noche: la más larga de todas dura 21,3 minutos (con las
  tres) y el alba se ve las mismas veces. Con un solo sitio encendido, el que juega mal
  coge la mejora antes de los 2 minutos en 7 de 10 noches (la vela), 8 de 10 (las
  lápidas) y 6 de 10 (los braseros); el que juega bien, en 5, 2 y 2 de 6.

**Lo que se deja como está, sabiéndolo** (lo encontró una revisión; lo de la pausa está leído en el código, no visto; lo que tenía arreglo se arregló, y esto queda):

- Al completar la fila de lápidas con la mejora de las lápidas, los tres huecos se ven
  encendidos medio segundo, hasta que la mesa levanta la fila.
- Las luces de los sitios siguen latiendo con el juego en pausa.
- Los segundos de la mejora de la vela no salen escritos en pantalla (pregunta 81).
- La gota sube igual entren los 12 segundos o uno solo.
- La cuenta de braseros seguidos se corta cuando la bola choca con una pala con algo de
  fuerza (la mováis o no), no cuando se posa en ella despacio o se queda parada
  (pregunta 65). En una noche de 5 minutos no hubo ningún
  brasero contado de más por eso (33 braseros, 6 paradas); no está descartado en otras.

**Lo que NO está:**

- **El 18-dic nadie las había jugado ni visto moverse** (Daniel jugó una noche con ellas
  el 21-dic). Lo que se veía estaba juzgado sobre diez fotos quietas. Con la vela en 2D un programa jugó dos noches en la escena de verdad
  sin un error, pero cómo se ve (sin fichas y sin gota) y las cámaras que no enseñan el
  candelero solo están leídos en el código, no vistos. Dejar la noche con ESC lo mira una comprobación nueva
  de la escena; a mano, nadie lo ha visto.
- **Sin sonido**: ni al encenderse los sitios, ni al coger una mejora, ni lo que hace
  cada una (pregunta 70).
- **Luces lisas, sin figura.** La propuesta hablaba de figuras de cera (pregunta 71).
- **No se dice en ningún sitio qué hace cada mejora**, ni en la portada ni al cogerla
  (pregunta 69).
- Las otras maneras de la propuesta no están construidas, van como pregunta: la primera
  mejora regalada o los sitios encendidos desde el primer segundo (61); al perder la
  bola, una al azar (62); repartir al azar qué mejora da cada sitio (60).
- La «puerta» de la propuesta (que el disco del suelo se lea como campana) no se pasó
  en el examen con fotos del 11-dic y sigue sin juzgarla una persona.

### Lo que cambió el 22-dic

Hecho la noche del 22 al 23-dic, sin nadie delante y en la misma copia aparte, después de
que Daniel pidiera seguir («Puedes seguir desarrollando todo lo que puedas?»). **Todo
viene apagado**, y apagado la demo se juega, se ve y suena como antes, tengáis las mejoras
encendidas o no (salvo tres arreglos de dibujo de las mejoras, que no tienen línea).
**Cuando se construyó, nadie lo había jugado ni oído** (el 23-dic hay ya
una noche de casi 3 minutos con todo ello encendido, dejada a medias: sin horas, sin cera y sin
que saliera ninguna de las cuatro mejoras nuevas). Nadie ha decidido diseño por
vosotros: donde había que elegir, se hizo lo más barato y va como pregunta (83 a 167).

Varias cosas que el apartado del 18-dic daba por no hechas ya tienen una manera
construida: qué hace cada mejora se dice (`letrero`), suenan (`[sonido] mejoras`), los
segundos de vela salen escritos (`se_nota`), y tres defectos de dibujo están arreglados, sin línea: los
huecos de lápida que seguían encendidos medio segundo después de caer la última; las luces
de las mejoras y la gota de cera, que seguían moviéndose en la pausa; y la gota de cera, que
seguía subiendo en la portada si se dejaba la noche con ella a medio subir. Con las mejoras
encendidas y todo lo nuevo apagado, eso es lo único que cambia.

**Cómo se enciende:** con `JUGAR_LO_NUEVO.bat` (todo), o cambiando las líneas sueltas de
`numeros.cfg` (abajo). Para las cuatro mejoras nuevas, `VER_LAS_MEJORAS_NUEVAS.bat`.

**Lo que se lee, se ve y suena de las mejoras:**

- **Qué hace cada una** (`[mejoras] letrero`). Con `1`, al coger una sale junto a la vela
  su nombre, en su color, y su frase, durante 5 s. Con `2`, además, con una oferta abierta
  se escribe en el suelo la frase de cada sitio encendido.
- **Se nota** (`se_nota = true`): junto a la vela, «+12 s» con lo que de verdad ha
  entrado, o «NO CABE MÁS VELA» si no cabía (menos de medio segundo; hasta el examen con
  fotos decía «VELA LLENA», y los tres lectores entendieron lo contrario); la gota sube más
  grande cuanto más da; los braseros se encienden más desde el segundo seguido; y las fichas
  de color laten cuando su mejora hace algo (las de las cuatro nuevas laten siempre). Y dos
  letreros de las mejoras nuevas: «NO SE GASTA VELA», junto a la vela, mientras el PABILO la
  guarda (aguanta tres décimas al salir del raíl y se funde, para no parpadear entre dos
  raíles seguidos; hasta el segundo examen con fotos decía «LA VELA NO ARDE», y a los tres
  lectores, sola, les sonaba a «se ha apagado»); y «EL CUENCO GUARDA TU REPIQUE», 3 s encima del número del repique,
  cuando el CUENCO salva una bola que llevaba repique.
- **Suenan** (`[sonido] mejoras = true`): ver «Qué se oye».

**Lo que se pierde al perder la bola** (`[sala] derrame_visible = true`): saltan chispas de
oro de la campana del suelo y se van por el hueco entre las palas, más cuantas más
perdáis, en los dos pisos; y encima del número grande del repique se lee 3 s, en rojo,
qué parte se ha ido: «BOLA PERDIDA: SE VA LA MITAD» (con otro `[campana] derrame`, «SE VA
UNA PARTE» o «SE VA TODO»; es la misma palabra que usa la pausa). Hasta el segundo examen
con fotos decía la cifra («BOLA PERDIDA: −5.561») y, encima de un «5.561» (lo que queda,
que es la otra mitad), ningún lector supo cuál era lo perdido y cuál lo que quedaba. Las
chispas van con el disco (`disco = false` no tiene chispas); el letrero sale igual.
(Con `[ayuda] mas_claro = true`, las frases más claras, otra: ver el 23-dic.)

**La pausa y el final cuentan la partida:**

- `[ayuda] pausa_explica = true`: la pausa dice las mejoras que lleváis y qué hace cada
  una; qué es el repique («El repique (el número grande) lo sumas con cada golpe. Al tocar
  la campana se convierte en vela; si pierdes la bola, se va la mitad.»; el final cambia con
  `derrame`: «se va una parte», «se va todo», o nada si no se pierde; con el CUENCO lleno
  dice «el cuenco te lo guarda»; y con la vela en el panel plano —las vistas RASANTE, CORO y
  PLAZA, o `vela_2d`— no dice «(el número grande)», porque ahí el número más grande es el
  de los segundos de vela); las ánimas que faltan para la hora y quién las enciende
  («Para la primera hora faltan 2 de las 6 ánimas (las llamas azules): las enciende la
  campana.»); y qué toca ahora, en una frase. Si la pausa va muy llena (cuatro mejoras, tres
  misiones de las largas y la campana sonando) y no cabe todo, se quita lo menos que haga falta:
  primero se prueba a quitar solo lo de quién enciende las ánimas; si ni así cabe, eso se
  deja y se quita el párrafo del repique; y solo si tampoco, las dos cosas. **Con las misiones
  de serie y lo de serie en `dejar_cobra`, el caso más lleno cabe entero** (513 px de 528,
  medido con cuatro mejoras, las tres misiones a falta de una y la campana sonando). Se llega
  a quitar una cosa con `dejar_cobra = false`, porque la opción de ESC ocupa un renglón más
  (se va lo de las ánimas; o el repique, si ya se ha visto el alba), o con misiones más
  largas que las de serie, hasta las 55 letras que se admiten (se va el repique). Hasta el
  cuarto repaso se quitaban las dos cosas, y sobraba sitio. Lo que toca ahora va en
  mayúsculas (por ejemplo «LA
  CAMPANA ESTÁ LISTA: ENTRA POR UNA FLECHA QUE ARDE», «HAY UNA MEJORA ENCENDIDA: COMPLETA
  UNO DE LOS SITIOS CON LUZ», «LA CAMPANA ESTÁ SONANDO: CUANDO CALLE, LLÉNALA POR LOS
  RAÍLES» o «LLENA LA CAMPANA METIENDO LA BOLA POR LOS RAÍLES»).
- `[fin] cuenta_mejoras = true`: el cartel del final nombra las mejoras cogidas y las que
  no; y al dejar la noche (ESC en la pausa) sale un cartel corto, «NOCHE A MEDIAS», antes
  de la portada. Dice «Como la dejas a medias, no cuenta para tu mejor noche.» ESC (o
  ENTER) lleva a la portada.

**Las cuatro mejoras nuevas** (cada una con su línea en `[mejoras]`, en `false`):

| Mejora | Frase en pantalla (con los números de serie) | Qué hace | Cómo se ve |
|---|---|---|---|
| CUENCO (celeste) | «PERDER 1 BOLA NO TE QUITA REPIQUE» | se llena al cogerlo y con cada campanada; la primera bola perdida no quita nada a la campana (la vela sí paga). Se gasta aunque la campana esté vacía | un cuenco bajo el hueco de las palas: con oro si está lleno, vacío si se ha gastado |
| FUELLE (rosa) | «CAMPANA LLENA CON 1 RAÍL MENOS» | la campana se llena con `fuelle_menos` entradas menos (1,6 pasa a 0,6; nunca menos de 0,5) | un soplo que entra en la campana del suelo |
| PABILO (blanco frío) | «BOLA EN UN RAÍL: NO SE GASTA VELA» | la vela no arde desde que la bola entra en un raíl hasta que lo completa, lo falla o se pierde; 8 s como mucho. El saque y los sumideros no cuentan | la llama se queda chica, gris azulada y quieta |
| TRES GOLPES (verde lima) | «CADA 3 CAMPANADAS, REPIQUE TRIPLE» | de cada tres campanadas, la tercera cuenta su repique `tercera_vale` veces (con 3, da el triple de vela y de ánimas). La que te la da no cuenta | tres marcas sobre su ficha y, a la tercera, una onda en la campana |

Las tres de antes, con sus frases: **BRASEROS** «CADA BRASERO SEGUIDO VALE 100 MÁS»,
**LÁPIDAS** «CADA LÁPIDA VALE MÁS Y LA FILA ×2» y **VELA** «FILA DE LÁPIDAS O ESCUDOS:
+12 S» (los exvotos no dan vela).
(Con `[ayuda] mas_claro = true`, las frases más claras, BRASEROS y VELA dicen otra: ver el
23-dic.)

**Sitio y orden de salida.** Cada sitio ofrece una mejora cada vez, siempre en este orden,
y la siguiente no sale hasta que lleváis la de delante:

- **CORO**: braseros, fuelle, tres golpes.
- **CATACUMBA**: vela, pabilo.
- **Fila de LÁPIDAS**: lápidas, cuenco.

**Caben cuatro** por noche; con cuatro cogidas ya no hay más ofertas. Como una noche de una
hora solo trae dos ofertas, las nuevas tardan en salir (pregunta 118).

**El libro** (`[libro] encendido = true`): misiones con premio y cera que se queda de una
noche para otra, **cada persona lo suyo**.

- Cada hora cumplida da tanta cera como su número (la primera, 1; la segunda, 2…).
- Las misiones están en orden en `misiones.cfg`. Se ven tres a la vez (`a_la_vista`, o
  una), las tres primeras sin cumplir. **Cada noche se cobra una**, la primera que
  cumpláis; las otras siguen ahí. El premio de cera entra al momento; el de una mejora, la
  noche siguiente, y esa mejora sale la primera de su sitio.
- **Versión fácil:** tras 2 noches (`facil_tras`) sin cumplir **ninguna**, las que quedan
  piden menos. Solo cuentan las noches con la primera hora cumplida.

| Misión | Versión fácil | Premio |
|---|---|---|
| TOCA LA CAMPANA 3 VECES EN MEDIO MINUTO | en 45 segundos | mejora TRES GOLPES |
| TUMBA 3 FILAS ENTERAS EN 40 SEGUNDOS | en un minuto | 3 de cera |
| TOCA LA CAMPANA 3 VECES SIN PERDER LA BOLA | 2 veces | 3 de cera |
| CUMPLE 1 HORA ANTES DE 3 MINUTOS | antes de 3 minutos y medio | mejora PABILO |
| COMPLETA 16 RAÍLES EN UN MINUTO | 14 raíles | mejora FUELLE |
| 12 BRASEROS SIN TOCAR PALA NI PERDER LA BOLA | 10 braseros | 4 de cera |
| CUMPLE 3 HORAS | 2 horas | 6 de cera |

- El **cuenco** no es premio de ninguna: sale desde la primera noche. La primera noche hay
  cuatro mejoras (braseros, vela, lápidas y cuenco); las otras tres se ganan.
- **Las velas que se quedan encendidas**: una velita por cada cera ganada en toda la vida, a
  la derecha de la mesa; desde 41, cirios gordos de a 5 al fondo; caben 104 (360 de cera).
  Con la bola en el piso de arriba no se ven las 40 primeras.
- **INVITADO** es cualquiera que pase: hoy todos los invitados comparten un libro.
- **Al dejar la noche a medias**, con `dejar_cobra = true` (de serie) os quedáis con la
  cera y la misión que ya habíais ganado; con `false` solo se cobran si la noche acaba
  porque se apaga la vela, y la pausa lo avisa. Con el libro, el cartel corto sale siempre.
- **Dónde se lee**: junto a la vela (`linea = true`; ahí sale una sola, la que lleváis más
  avanzada: «MISIÓN · 1 DE 3» y debajo lo que pide), en la pausa (las misiones con lo que
  lleváis y su premio, como «Toca la campana 3 veces en medio minuto · 2 de 3 · mejora TRES
  GOLPES» o «Tumba 3 filas enteras en 40 segundos · 1 de 3 · 3 de cera», y «Cera de esta
  noche: N.»), en el cartel del final (la cumplida y su premio, o
  lo que faltó, como «te faltó 1 campanada»; lo que espera la próxima noche, por ejemplo
  «Las otras dos siguen para la próxima noche.» o «Misión nueva para la próxima noche: …»;
  y «Cera de esta noche: N. En total: N.», seguido, hasta tener 40 de cera, de «La cera no
  se gasta: cada una es una vela que se queda encendida en la sala.») y en la portada (las
  misiones de quien jugó la última vez, con su premio y su cera). Con un aviso de
  error en el cartel (números o misiones mal escritos) no se explica la cera, quepa o no: ese
  sitio es del aviso. Y si aun así el cartel no cabe en la pantalla (pasa con el aviso y las
  frases más largas), se quitan los nombres de las misiones de la próxima noche («La próxima
  noche una es más fácil.», «Para la próxima noche siguen 2 de ellas.», «Hay misiones nuevas
  para la próxima noche.»). Sin aviso, el más lleno que se ha medido cabe entero (492 px de
  528); si alguno no cupiera, se quitaría primero lo de la cera y después los nombres. Nunca
  queda una frase a medias. Y si el
  fichero de las misiones está mal escrito, el cartel no promete nada para la próxima noche:
  la mejora ganada se dice así, «Has ganado la mejora TRES GOLPES.»

**`misiones.cfg`** (junto a `numeros.cfg`) se abre con el Bloc de notas: cada misión tiene
un nombre, una clase, cuánto pide, su versión fácil y su premio; la cabecera del fichero lo
explica. No cambiéis el nombre de una misión que alguien ya haya cumplido. Si está mal
escrito, el juego lo dice donde dice los errores de los números, con la línea, y como con
ellos **no empieza a la primera**: avisa, y si volvéis a pulsar se juega sin libro (lo ya
ganado no se pierde: vuelve al arreglar el fichero). Con los dos ficheros mal sale un solo
aviso. Una misión cuyo premio es una mejora apagada, o una que ya tenéis, se salta.

**Las 18 líneas nuevas de `numeros.cfg`.** Todas tienen que estar en el fichero; un
`numeros.cfg` guardado de antes **no deja empezar** hasta que se añaden (al pasar el parche
se conserva vuestro `encendidas = true`). La huella de los números pasa de `f66dfc42` a
`c8ef3075`, y cada grabación lleva más renglones en la cabecera.

| Línea | De serie | Qué hace |
|---|---|---|
| `[mejoras] letrero` | `0` | 0 nada; 1 la frase junto a la vela al coger; 2 además en el suelo de cada sitio |
| `[mejoras] se_nota` | `false` | se nota más lo que dan (+12 s, gota, braseros, fichas) |
| `[mejoras] cuenco` | `false` | la mejora del cuenco sale en las ofertas |
| `[mejoras] fuelle` | `false` | la del fuelle |
| `[mejoras] pabilo` | `false` | la del pabilo |
| `[mejoras] tres_golpes` | `false` | la de los tres golpes |
| `[mejoras] fuelle_menos` | `1.0` | entradas de menos que pide la campana con el fuelle (0 a 2) |
| `[mejoras] tercera_vale` | `3.0` | por cuánto se multiplica cada tercera campanada (1 a 5) |
| `[sonido] mejoras` | `false` | los sonidos de las mejoras y del libro |
| `[sonido] mejoras_db` | `0.0` | su volumen (-60 a 12) |
| `[ayuda] pausa_explica` | `false` | la pausa cuenta cómo vais y qué toca |
| `[fin] cuenta_mejoras` | `false` | el final nombra las mejoras; al dejar la noche, cartel corto |
| `[sala] derrame_visible` | `false` | se ve caer lo que se pierde |
| `[libro] encendido` | `false` | misiones y cera |
| `[libro] a_la_vista` | `3` | cuántas misiones se ven: 1 o 3 |
| `[libro] dejar_cobra` | `true` | dejar la noche a medias cobra lo ganado |
| `[libro] facil_tras` | `2` | noches sin cumplir ninguna para que pidan menos (0 nunca) |
| `[libro] linea` | `true` | la misión se lee junto a la vela mientras se juega |

### Lo que cambió el 23-dic

**Si solo tenéis diez minutos, leed esto.**

- **Qué hay:** la cera (lo que se queda de una noche para otra) despierta cosas; si subís por la
  ESCALINATA (la escalera del centro), arriba vale el triple un rato; las primeras noches salen
  pistas que explican el juego; y varias frases, luces y letras son más claras.
- **Dos palabras:** el **repique** es el número grande de abajo a la derecha (lo sumáis con cada
  golpe y, al tocar la campana, se convierte en vela). El **ÁBSIDE** es el piso de arriba.
- **Todo viene apagado de serie:** si abrís el juego de siempre, no sale nada de esto. Se
  enciende con los dos accesos de abajo.
- **Cómo se abre:** en la carpeta del juego, `C:\dev\tilt-os-3d\cripta3d\una_noche\`, doble clic
  en `JUGAR_CON_TODO_DESPIERTO.bat`, para ver qué hace cada cosa. Palas con **A** y **D**, bola
  con **ESPACIO** (mantenido), salir con **Alt + F4**.
- **Después, dos o tres noches con `JUGAR_LO_NUEVO.bat`.** Con todo ya despierto no queda nada
  por despertar, y no salen «TE FALTAN N DE CERA PARA: …» ni «LA CERA HA DESPERTADO: …». Las
  preguntas 168 y 198 se contestan con este segundo, y la 171 cuando llevéis varias noches con él.
- **Vuestra cera:** la prestada del primer acceso no se guarda; la que ganéis jugando, con
  cualquiera de los dos, sí. Cuánta tenéis lo dice la portada (la pantalla del principio), junto
  al nombre. Para comparar con el juego sin nada de esto, `JUGAR_UNA_NOCHE.bat`.
- **Tres preguntas para empezar:** la **168** (¿la cera os da ganas de jugar otra noche?), la
  **175** (¿el aro de la ESCALINATA sobra?) y la **180** (¿se entiende el juego con las
  pistas?). Contestad de palabra o en el chat, diciendo el número.
- **Lo que dicen las pruebas con un jugador automático** (un programa que juega solo): con la cera
  despierta y el triple, al que juega bien la noche le dura casi dos minutos más; el triple solo
  casi no pesa.

**Por qué.** El 23-dic Daniel preguntó: «Puedes seguir trabajando sin mi opinión?». Se siguió
con lo que habíais dicho que faltaba: que no se entendían las mejoras, que no apetecía jugar
otra y que subir no tenía premio. **Nadie ha jugado ni oído nada de lo del 23.** Donde había
que elegir, se ha elegido lo más barato de deshacer y va como pregunta (de la 168 a la 198).

**Cómo se enciende.** Con los dos accesos (con `JUGAR_LO_NUEVO.bat` se despierta lo que alcance
vuestra cera; sin nada de cera, la primera noche no hay nada despierto), o línea a línea en
`numeros.cfg`, el fichero de ajustes, que se abre con el Bloc de notas (la tabla está al final
de este apartado). No hay ningún sonido nuevo.

#### La cera despierta cosas

| Cera | Qué despierta |
|---|---|
| 1 | La campana empieza medio llena |
| 5 | Empezáis con 1 ánima (una de las llamas azules) encendida |
| 12 | La primera campanada vale doble |
| 25 | Cada hora cumplida da 10 s más de vela |

- Cuenta la cera de toda la vida de quien juega, y no se gasta. Lo que ganéis esta noche
  empieza a valer en la siguiente. Hace falta el libro, que son las misiones y la cera
  (`[libro] encendido = true`).
- La cera sale de las grabaciones, los ficheros que el juego guarda de cada noche en
  `C:\dev\cascabel-prueba\`: si se borran o se mueven, baja, y algo puede volver a dormirse. Si
  el fichero de las misiones (`misiones.cfg`) está mal escrito no despierta nada, ni con la cera
  prestada.
- La campana medio llena y el ánima las tenéis al empezar la noche: perder la bola no las quita.
  La primera campanada vale doble aunque suelte poco; si no tiene repique que soltar, no dobla
  nada, y esa ya ha sido la primera.
- Los 10 s entran siempre, porque **la vela crece 10 s con cada hora** (también en la del
  alba) y al acabar la noche vuelve a su tamaño. No se ve más alta.
- **Lo que se lee:**
  - Al empezar, «ESTA NOCHE, POR TU CERA» y debajo, 5 s, solo lo que más cera pide.
  - Jugando, «CAMPANADA DOBLE» y «+10 s POR TU CERA» (al invitado, «POR LA CERA»).
  - Al final, «LA CERA HA DESPERTADO: …» o «TE FALTAN N DE CERA PARA: …», y en la portada lo que
    falta, si cabe.
  - La pausa, con `pausa_explica` (la línea que hace que la pausa cuente cómo vais), lo cuenta
    todo solo si cabe: con todo despierto, con tres mejoras cogidas ya no cabe (con menos cera
    aguanta alguna más).
- Si la vela se ve pintada plana en vez de en 3D (pasa con las cámaras RASANTE, CORO y PLAZA,
  que se cambian con la **C**, o con la línea `vela_2d`, que la pone así siempre), el «= N s»
  de junto al repique no cuenta ni el doble ni los 10 s.

**Medido con el jugador automático** (no es una persona; 18 noches por cada caso):

- Los 10 s entran todos (sumando las 18 noches, 490 de 490 con el que juega mal y 1.030 de
  1.030 con el que juega bien). Antes de que la vela creciera entraban 318 de 480 y 397 de
  1.010. No se puede decir que den horas de más.
- Solo con las cuatro cosas despiertas, al que juega bien la noche le dura 1,5 minutos más (en 17
  de las 18 noches; justo en el límite que nos habíamos puesto), con más puntos y campanadas.
  Sumando además el triple de arriba, casi 2 minutos más. Al que juega mal solo se le nota en los
  puntos; en minutos y horas la diferencia es tan pequeña que puede ser casualidad.
- ¿Cuándo llega? El que juega mal llega a 1 de cera al acabar la primera noche; a 5, entre la
  primera y la tercera; a 12, entre la segunda y la cuarta; y a 25, hacia la quinta (entre la
  cuarta y la séptima), según qué noches toquen. El que juega bien, a 1, 5 y 12 en la primera y
  a 25 en la segunda. Es orientativo: en el juego las misiones cambian al cumplirlas, y la
  cuenta usa las mismas cada noche.

#### Subir por la ESCALINATA tiene premio

- Al completarla se enciende el ÁBSIDE y cinco piezas de arriba suman **el triple**: los
  INCENSARIOS (los bumpers), los EXVOTOS (las dianas que se tumban), el TORNO (el molinete),
  el RELICARIO (el hoyo que atrapa la bola) y el ALTAR (su raíl). Las gomas y los postes de
  arriba, no.
- Dura hasta que la bola baja por un SUMIDERO (los túneles de los lados que la devuelven
  abajo), se pierde, sale otra o acaba la noche. El lanzamiento, que deja la bola arriba, no
  enciende nada.
- **Cómo se ve:**
  - Un aro ámbar marca la entrada de la ESCALINATA. Solo sale con la bola abajo, sin mejora
    ofrecida y sin la campana lista.
  - Arriba se encienden las piezas que valen triple, y encima del repique se lee «ARRIBA VALE
    TRIPLE» (con la bola perdida, ahí sale su aviso). Suena como la vela al prenderse, más agudo.
- En la pausa, con el ÁBSIDE encendido y una mejora ofrecida: «HAY UNA MEJORA ENCENDIDA ABAJO:
  COMPLETA UNO DE LOS SITIOS CON LUZ DE COLOR».
- Por lo que medimos el 11-dic probando tiros con un programa, esa entrada casi no se puede
  apuntar. Es un premio de cuando sale.

**Medido con el jugador automático** (no apunta; 18 noches por cada caso):

- Por noche lo intenta unas 9 a 11 veces y sube unas 3. El ÁBSIDE queda encendido 12 s (el
  que juega mal) o 31 a 35 s (el que juega bien): un 5 % del tiempo que la bola pasa arriba.
- Lo que pone el triple es entre el 1,3 y el 3 % de los puntos. No se ve ningún segundo de
  vela de más.
- No se ve que fallar la ESCALINATA cueste bolas de más (tampoco que las ahorre). Solo se ha
  medido el triple; el doble y el cuádruple, no.

#### Las pistas de las primeras noches

Salen arriba, de una en una, cada una una vez por noche y sin parar el juego: de 2 a 3,4 s en
pantalla y al menos 7 s desde que sale una hasta la siguiente (la de lanzar y el aviso del
alba, 4 s). Sustituyen a las cinco viejas de la campana (línea `pistas_campana`). **Encendidas
a mano (`pistas_guia = true`), salen hasta que cada persona acaba tres noches** (las que dejáis
a medias no cuentan; al invitado, siempre). **Con `JUGAR_LO_NUEVO.bat` y
`JUGAR_CON_TODO_DESPIERTO.bat` salen siempre.**

| Cuándo | Qué dice |
|---|---|
| Al sumar repique | «CADA GOLPE SUMA REPIQUE: EL NÚMERO GRANDE» |
| La campana empieza a llenarse | «LOS RAÍLES LLENAN LA CAMPANA: EL CÍRCULO DEL SUELO» |
| Campana lista | «CAMPANA LISTA: ENTRA POR UNA FLECHA QUE ARDE» |
| Primera oferta | «ELIGE UNA MEJORA CON LA BOLA: LAS OTRAS SE APAGAN» (con un solo sitio: «COMPLETA EL SITIO CON LUZ Y GANAS UNA MEJORA») |
| 15 s sin coger ninguna | «COMPLETA UN SITIO CON LUZ Y TE LLEVAS SU MEJORA» |
| Desde la segunda campanada | «LA CAMPANA HA CAMBIADO TU REPIQUE POR VELA» |
| Desde la tercera, con ánimas | «6 LLAMAS AZULES (ÁNIMAS) CUMPLEN UNA HORA» |
| Desde la cuarta, sin haber subido | «ARRIBA VALE TRIPLE SI SUBES POR LA ESCALINATA» |
| Al cumplir una hora | «HORA CUMPLIDA: TE DA VELA Y ELIGES OTRA MEJORA» (o solo una de las dos) |
| Al perder la bola, con la vela ya encendida | «CADA BOLA PERDIDA QUEMA VELA» (si no está puesto `mas_claro` o `derrame_visible`, puede decir «PERDER LA BOLA QUITA REPIQUE Y QUEMA VELA») |
| Al ganar cera con una hora | «CADA HORA DA CERA, QUE SE QUEDA PARA SIEMPRE» (o que ayuda la próxima noche) |

Lo de «desde la segunda, la tercera o la cuarta campanada» es con las mejoras encendidas, como
con los dos accesos de jugar; sin ellas, una antes. Si lo que pide una pista ya está hecho, la
pista se quita. En la pausa no corren.

#### Más claro: frases, luces y letras

Se enciende con la línea `[ayuda] mas_claro`. La frase de la bola perdida pide además `[sala]
derrame_visible = true`.

| Antes | Ahora |
|---|---|
| «CADA BRASERO SEGUIDO VALE 100 MÁS» | «SIN TOCAR PALA, CADA BRASERO +100» |
| «FILA DE LÁPIDAS O ESCUDOS: +12 S» | «CADA FILA ENTERA DE ABAJO: +12 S» |
| Al coger la VELA, ninguna señal en el suelo | Las tres LÁPIDAS y los tres ESCUDOS se encienden en lila (blanco con el borde lila) 6 s. Si hay otra mejora ofrecida, no salen |
| «BOLA PERDIDA: SE VA LA MITAD» | «PIERDES MEDIO REPIQUE» (o TODO EL, o PARTE DEL) |
| «MISIÓN · 1 DE 3» | «MISIÓN · LLEVAS 1 DE 3», y «llevas 1 de 3» en la pausa, si cabe (con dos mejoras o más, a veces no) |
| Las frases del suelo de LÁPIDAS y CORO, casi una encima de otra | La de las LÁPIDAS, pegada a ellas; la del CORO, más abajo, a la izquierda de su aro |
| Las luces de mejora junto a la vela, sin nombre | Cada una con su letra: B braseros, V vela, L lápidas, C cuenco, F fuelle, P pabilo, T tres golpes |

#### Las líneas

Nueve líneas nuevas en `numeros.cfg`. Al pasar esto a vuestra carpeta se ponen solas, apagadas:
no tenéis que hacer nada. Solo si usáis un `numeros.cfg` guardado de antes, el juego dice la primera
que falta y cuántas más hay, y no empieza hasta que se añaden.

| Línea | De serie | Qué hace |
|---|---|---|
| `[libro] despertares` | `false` | la cera despierta cosas |
| `[libro] cera_prestada` | `0` | cera de más solo para decidir qué está despierto: no se guarda |
| `[libro] despierta_campana` | `1` | con cuánta cera empieza la campana medio llena |
| `[libro] despierta_anima` | `5` | con cuánta, 1 ánima encendida |
| `[libro] despierta_doble` | `12` | con cuánta, la primera campanada doble |
| `[libro] despierta_regalo` | `25` | con cuánta, 10 s más por hora |
| `[sala] subir_vale` | `1.0` | por cuánto se multiplica lo de arriba tras subir (1 nada; hasta 5) |
| `[ayuda] pistas_guia` | `false` | las pistas nuevas |
| `[ayuda] mas_claro` | `false` | las frases, luces y letras más claras |

En cuántas noches salen las pistas lo manda `[ayuda] pistas_noches` (ya estaba; de serie `3`,
con los dos accesos de jugar `99`).

La «huella» de los números es un código que resume los ajustes; la hoja de resultados separa las
noches por él. De serie pasa de `c8ef3075` a `acdd06d2`. Vuestro `encendidas = true` (las
mejoras) se conserva: por eso en vuestra carpeta pasa de `7da3c0af` a `f1ba37ce`. Cada acceso
tiene su huella: con `mejores_de_ahora = true` (la portada solo cuenta las noches con los
ajustes de ahora) no se mezclan. La cera **ganada** con todo despierto se guarda; la prestada, no.

## Dónde queda lo jugado

En la misma carpeta que la prueba de manos, **`C:\dev\cascabel-prueba\`**: un
fichero por sesión y persona. La hoja de resultados tiene un apartado
**UNA NOCHE** con cada noche (cuánto duró, horas, toques, bolas perdidas):
doble clic en `cripta3d\prueba\VER_RESULTADOS.bat`.

La hoja agrupa las noches por la **huella** de los números: un código que sale de
todos los valores de `numeros.cfg`. Cambiar un número la cambia, y **añadir una
opción nueva también**, aunque solo cambie el dibujo: por eso la hoja pone aparte
las noches de antes y las de después de la mañana del 11-dic, aunque se jueguen
con los mismos números. La portada y el cartel del final no miran la huella (ver
«Lo que se deja como está»).

**El 17-dic pasó otra vez**: las siete líneas nuevas cambian la huella y, además,
cada grabación lleva en su cabecera siete renglones más (uno por línea nueva, por
ejemplo `# n.sonido.agache_hora=0`). Lo que se ve y se oye es lo mismo (la sesión a
teclazos dio todo igual en eso), pero **las grabaciones no salen «iguales salvo la
huella»**: quien las compare a pelo, o una herramienta que lea la cabecera entera,
verá esos siete renglones. Con `mejores_de_ahora = true`, la portada solo cuenta
las noches con la huella de ahora (ver «Lo que cambió el 17-dic»).

Una noche dejada a medias (pausa y ESC) queda apuntada, pero no cuenta para la
mejor noche.

**El 22-dic** la cabecera de cada grabación gana un renglón por cada una de las 18 líneas
nuevas, y la huella cambia otra vez. Con lo nuevo encendido se apuntan además: el reparto
de las mejoras de la noche (si el libro cierra alguna), y con el libro, las misiones que
había a la vista y lo que pedía cada una, la cera que ya se traía, cada misión cumplida y
cada cera ganada. **No hay fichero de partida guardada aparte: el libro (cera, misiones
cumplidas, mejoras abiertas) se saca de estas grabaciones, persona a persona.** Borrar o
mover grabaciones quita lo ganado en ellas. Las noches automáticas no cuentan.

**El 23-dic** la huella cambia otra vez y la cabecera gana los nueve renglones de las líneas
nuevas; con ellas apagadas, no sale nada más de nuevo en una grabación. Cuando la cera
despierta la campana medio llena, se apunta además un renglón `carga` al empezar.

**Eso es solo lo que se juega con las manos** (el doble clic del `.bat`, o Godot
abierto a mano). Lo que lanza `godot3d.py` (las comprobaciones y las capturas) lo
graba en una carpeta de paso del sistema, `cascabel-automatico` dentro de la
carpeta temporal, no aquí. Con `--registro=` cada lanzada puede elegir su carpeta.

## Qué queremos saber

Lo decidís jugando, los dos. Cada número se cambia en `numeros.cfg`.

**La campana en el suelo (esto es lo nuevo)**
1. Sin que nadie os lo explique: ¿se entiende que el círculo del suelo **es la
   campana**? En el examen con fotos, ninguno de los seis lectores lo dijo. ¿Y que
   está **lista**? Los lectores lo vieron comparando dos fotos, pero con una sola no
   lo decía nadie. (Para eso están las fotos de
   `C:\dev\cascabel-rumbo\noche_11dic\examen\para_ensenar\`: tres personas que no
   hayan visto el juego.)
2. Vacío son aros con un punto en medio. ¿Os parece una diana, que invita a darle
   con la bola? ¿Se entiende que **no** hay que darle? El examen no lo contestó
   (solo se preguntó a dos, con el círculo vacío).
3. Lista, ¿se nota bastante que está lista, o se confunde con «a medias»? Ahora
   arde en color crema y ascua, con llamas, y ya no se queda en una mancha blanca.
4. **La bola encima del disco**: ¿se lee bien? Cada bola apaga la luz a su
   alrededor y se ve como un hueco oscuro, grande. ¿Os vale, o preferís un hueco
   más pequeño aunque la bola se lea algo peor? (`SOMBRA_FUERZA` de `mundo/disco.gd`.)
5. El tamaño del disco, y el de arriba: más pequeño que el de abajo y más pegado a
   la escalinata. ¿Estorba a las palas o a la escalinata? ¿Os gusta el de arriba
   como está ahora, o el de antes (algo más grande)? ¿Se lee el de arriba cuando
   está vacío? Se hizo 1,5 veces más fuerte que el de abajo para que se leyera:
   ¿ya parece una pieza?
6. **Lo que se mueve**: ¿se ve cómo se llena el oro con cada entrada, el latido
   de la campana lista, la onda al sonar y el oro que corre a la vela? ¿Se entiende
   que **la campanada da vela**?
7. Las **flechas que arden**: ¿se entiende que son por donde hay que meter la
   bola? ¿Se ve cuál arde y cuál no, en las seis cámaras? ¿El charco encendido
   parece ascua? ¿Os sirve la flecha nueva del ALTAR, o preferís otra cosa?
8. Con la noche acabada y la campana lista, el disco y las flechas siguen
   ardiendo en la sala a oscuras. ¿Molesta?

**La portada y lo que ya no se escribe**
9. Leed la frase de la portada sola. Es nueva desde el 11-dic por la tarde: «Mete la
   bola por los raíles para que suene la campana. / Cada campanada alarga la vela,
   que se gasta sola: si se apaga, se acabó la noche. / Hacen falta varias
   campanadas para cada hora. A la cuarta hora, amanece.» ¿Qué haríais? Con la de
   antes («Mete la bola por los raíles. Cada campanada da vela. A la cuarta hora,
   amanece.»), en el examen nadie entendió «da vela», y nadie leyó «la cuarta hora»
   como un tiempo que aguantar (salvo una frase suelta de un lector, que enseguida
   lo convirtió en cuatro rondas). Con la nueva, de 12 lectores (programas, no
   personas, y con la frase sola) 12 entendieron qué hacer con la bola, 11 la vela,
   10 cómo se gana, 7 qué da la campanada y 6 las horas; 7 preguntaron cuántas son
   «varias» y 3 leyeron «varias campanadas seguidas». ¿Se entiende jugando? ¿La
   cambiáis? (`portada.txt`; las otras, en la pregunta 41.)
10. Sin las pistas de la campana, el letrero ni los «+N s»: ¿os falta alguno? ¿Se
    entiende qué hay que hacer sin leer nada? (`pistas_campana`, `letrero_campana`,
    `segundos_vela`.)
11. En las cámaras RASANTE, CORO y PLAZA el panel plano sigue diciendo «TOCA LA
    CAMPANA YA» y «¡TÓCALA!». ¿Hay que esconderlo o cambiarlo?

**La vela**
12. El candelero: ¿sabéis **de reojo** cuánta vela queda, cuántas ánimas lleváis
    y cuántas horas? ¿O hay que pararse a mirarlo? ¿Os despistan los braseros y
    las antorchas de la sala?
13. La vela va pegada a la pantalla, no en la sala. ¿Os vale así, o la queréis
    dentro de la sala aunque se lea peor?
14. La sala se oscurece desde que quedan 45 s. ¿Avisa a tiempo, o molesta para
    jugar? Y al acabar, ¿se ve bien el candelero apagado?

**Los raíles y la campana**
15. Con el ALTAR tocando, el jugador automático bueno ve el alba casi siempre y
    el ALTAR da 4 de cada 10 toques. ¿Se os hace fácil? ¿Se nota que el ALTAR lo
    hace todo? ¿La noche se hace corta o larga? (`animas_por_hora`,
    `precio_hora_1`.) Si se os hace fácil, lo medido sin manos dice que **el número
    que mueve el alba sin alargar la noche es `subida`**, no `animas_por_hora`: ver
    «Lo medido antes de que juguéis» (17-dic). Si se cambia, y cuánto, lo decidís
    vosotros.
16. La ESCALINATA ya no toca la campana, y no tiene flecha. ¿La echáis de menos, o
    no os habíais dado cuenta?
17. Hoy el ALTAR (arriba, en el ÁBSIDE) toca, y la ESCALINATA y la ESCALERA no.
    ¿Sabéis qué raíles la tocan? ¿Os liáis con los nombres (ESCALERA y ESCALINATA
    se llaman casi igual)? ¿Subir al ÁBSIDE merece la pena ahora? Arriba casi todas
    las piezas valen la mitad (el torno vale igual).

**La noche**
18. Tres noches cada uno: ¿en qué momento os pusisteis nerviosos?
19. ¿Cuánto os dura una noche, y se hace corta o larga? (`precio_hora_1`)
20. Perder una bola quema vela y derrama medio repique. ¿Duele lo justo, poco o
    demasiado? (`por_drenaje`, `derrame`)
21. El alba: ¿la habéis visto? Al amanecer, ¿la noche debería acabar ahí, como
    premio, o seguir como ahora? (`alba_termina`) Si usáis `VER_EL_ALBA.bat`, ¿os
    vale que cuente como una noche más, o debería grabarse aparte?
22. Al acabar la noche, ¿empezáis otra enseguida, o algo os frena?

**El sonido** (nadie ha oído nada de lo nuevo)
23. ¿Se oye la campana lista, con su tintín repetido cada 8 s? ¿Os avisa o cansa?
    (`llamada_cada_s`, `llamada_db`) ¿Y el golpe de carga: se distingue del tintín?
    Sale unas 8 veces por minuto con el jugador automático.
24. ¿Se oye la soga al entrar con la campana lista en un raíl que la toca? ¿Y al
    fallar el raíl, suena bien la soga con el golpe de piedra, junto al sonido de
    la mesa?
25. El chorro de cascabeles a la vela y los granos del repique (de 1 a 5): ¿se oyen
    y dan idea de que el repique crece, o son ruido? Un toque que cumple la hora no
    lleva chorro, ¿lo echáis de menos?
26. Perder la bola: ¿el pozo y los cascabeles que caen se oyen a la vez, bien
    juntos? ¿O molestan?
27. Cuando arranca la campanada, los golpes de la mesa, la entrada a los raíles y
    la pala bajan casi un segundo (el aire y la llama no). ¿Se nota como hueco para
    que se oiga la campana, o suena a corte? (`agache_db`.) (En la web no se puede
    oír: la demo no se exporta.)
28. ¿Se oyen las campanadas de la hora por encima de la mesa? ¿Se cuentan? ¿Se
    distingue la campanada chica de la grande? (`campanas_db`, `toque_mediano_s`,
    `toque_grande_s`)

**El sonido de la mesa** (nadie lo ha oído; se contesta jugando y oyendo, y vale
cualquiera de los dos)
29. ¿Se distinguen las piezas de oído? Braseros (hierro), incensarios (cuenco
    pequeño), lápidas (piedra), escudos (chapa), exvotos (hojalata), sarcófago,
    relicario, gomas, postes y torno: ¿cada una suena a lo suyo, o hay unas que se
    confunden? ¿Pegan con una cripta?
30. Braseros e incensarios: sin nota (de serie) o con una nota cada uno
    (`braseros_afinados = true`). ¿Cuál preferís? Con nota, ¿suena a música o a
    ruido cuando caen muchos seguidos?
31. Las gomas, los postes, el torno, el lanzador y la bola nueva no sonaban antes.
    ¿Se echaban de menos? ¿Alguno sobra o cansa?
32. ¿Hay barullo cuando caen muchos golpes seguidos, o se oye claro? ¿Se nota que
    falta alguno? El jugador automático hace sonar cuatro o cinco veces más
    incensarios que braseros (juega mucho en el ÁBSIDE), y casi todo lo que el tope
    se salta son incensarios. Con el tope en 3, la regla de la décima de segundo
    quita solo 8 golpes más en 10 minutos de esa noche; ¿probamos con 2?
    (`tope_rafaga`.)
33. El banco completo suena a una losa que se arrastra, la misma en los tres bancos:
    ¿vale, o cada banco pide la suya? Y la pala suena a una palanca de madera, muy
    floja, en cada pulsación: ¿se oye, falta, cansa? (`pala_db`.) Hay otro
    borrador de los dos para oírlos, en
    `C:\dev\cascabel-rumbo\noche_11dic\sonido\mesa\alternativas\`
    (`banco_completo__c.wav` y `pala_pulsar__c.wav`).
34. Entrar en un raíl suena a piedra, igual en todos (el saque, a soga; los
    sumideros, a caño), y caerse de él tiene su sonido. ¿Ayuda a saber dónde estás,
    o se confunde con los golpes de la mesa? Completar un raíl que da puntos ya no
    suena, y fallar un raíl sin la soga tensa tampoco: ¿se echa de menos?
    (`mesa_db`.)
35. El aire de la sala y la llama, de fondo: ¿se oyen, dan ambiente o cansan? ¿Se
    nota el salto cuando el bucle vuelve a empezar (16 s el aire, 10 s la llama)?
    El aire sigue sonando con el cartel del final: ¿debe callar? (`sala_db`.)
    **Para probar las dos maneras:** `[sonido] aire_calla_al_final = false` (de
    serie: sigue sonando) o `= true` (se apaga en un segundo al salir el cartel y
    vuelve al empezar otra noche; necesita `cripta` y `mesa_cripta` en `true`). Ver
    también las preguntas 55 y 56.
36. Casi todas las piezas varían un poco de tono cada vez; el sarcófago, el
    relicario, el banco completo, el lanzador, la bola nueva y los afinados suenan
    siempre igual. ¿Suena vivo, o se oye repetido? ¿Se nota?
37. La hora se quedó como el 7-dic. Sumada al tintín, la soga y la entrada a un
    raíl, pasa un poco de 0 dB (según la cuenta, sin oírlo). Cuando suena la hora
    con la mesa a la vez, ¿se oye sucio, saturado o cortado? Si es así, ¿se baja la
    hora? (`campanas_db`.)
38. Completar un banco: ¿su sonido debe oírse siempre, como los de la campana y los
    raíles, aunque caigan muchos golpes a la vez? Hoy cuenta para el tope como un
    golpe más: con el tope de serie (3) **casi siempre** suena (el 17-dic se vio que
    «siempre» no es del todo cierto: dos golpes distintos y la diana que lo completa,
    todo en una décima de segundo, también lo saltan; es mucho más raro, pero
    pasa). Con el tope en 1 no sonaba nunca (la diana que lo completa llega en el
    mismo instante y se queda el sitio), y por eso desde el 11-dic por la mañana el
    fichero ya no admite 1. Con `dianas_sueltas = true` es más fácil que se pierda:
    ver la pregunta 50.
39. Si pulsáis las dos palas a la vez suena un solo clic, no dos. ¿Se nota? ¿Debe
    sonar cada pala?

**Lo que salió la mañana del 11-dic** (nadie lo ha jugado ni oído)
40. **La campana grande de bronce**: ¿entera (`campana_grande = 2`, la de serie),
    apagada (`1`) o fuera (`0`)? ¿Y la palabra CAMPANA en el suelo, sí o no
    (`rotulo_campana`)? Probadlo jugando. Con `0`, ¿os vale que la viga de madera
    se quede colgando sin campana? Con `1`, ¿se echa de menos que la campana se
    mueva y brille al tocar, o el toque queda bien así de apagado? En un examen con
    fotos de esta mañana (cuatro lectores por manera, programas, no personas), sin
    la campana grande algunos más dijeron que el disco es la campana (5 de 8,
    contra 1 de 8 con ella), pero con tan pocos lectores eso no se distingue de la
    suerte (ver «Lo medido antes de que juguéis»).
41. **La frase de la portada**: Daniel eligió el 11-dic la **M2**, y es la que
    lleva ya `portada.txt`. ¿Os vale jugando, o preferís otra de las tres que mejor
    entendieron 96 lectores (agentes, no personas)? Las tres caben en la portada;
    los textos, listos para copiar a `portada.txt`, están en
    `C:\dev\cascabel-rumbo\manana_11dic\frases\portadas\`.
    - **La de antes**: «Mete la bola por los raíles. Cada campanada da vela. A la
      cuarta hora, amanece.» (ninguno de 8 lectores la entendió).
    - **M2**, la puesta y la que mejor se entendió: «Mete la bola por los raíles para que suene
      la campana. / Cada campanada alarga la vela, que se gasta sola: si se apaga,
      se acabó la noche. / Hacen falta varias campanadas para cada hora. A la
      {hora} hora, amanece.»
    - **M7**, la única que dice que perder la bola cuesta vela: «Mete la bola por
      los raíles para que suene la campana: cada campanada alarga la vela. / Si
      pierdes la bola, pierdes vela; si la vela se apaga, se acabó la noche. /
      Cada hora pide varias campanadas. A la {hora} hora, amanece.»
    - **M1**, la más corta, sin horas: «La vela se gasta sola: si se apaga, se
      acabó la noche. / Mete la bola por los raíles para que suene la campana. /
      Cada campanada alarga la vela y acerca el alba.»
42. **La tecla D de la portada** es a la vez «jugar como DANIEL» y la pala
    derecha: quien se sienta y prueba la pala empieza una noche como DANIEL. ¿Se
    deja así, se espera medio segundo al llegar a la portada, o se cambian las
    teclas de las personas (por ejemplo 1, 2 y 3)? **Para probar «esperar medio
    segundo» (y más):** `[ayuda] espera_portada = 0.0` (de serie: no espera) o, por
    ejemplo, `= 0.5` o `= 1.0` (entre 0 y 5; probar entre 0,5 y 2). Durante esos
    segundos no hacen caso D, F, O ni ENTER, cada vez que se llega a la portada;
    no se ve nada distinto. Cambiar las teclas de las personas no está hecho.
43. **Las mejores noches de la portada** mezclan noches jugadas con números
    distintos (las del 7-dic, con la campana de entonces, cuentan igual que las de
    hoy). ¿Se dejan así, se cuentan solo las jugadas con los números de ahora
    (y entonces cada número que se afine vacía la portada), o se marcan las de
    otros números? **Para probar «solo las de ahora»:** `[ayuda]
    mejores_de_ahora = false` (de serie: cuentan todas) o `= true` (solo las jugadas
    con los números que hay ahora; hoy, con las siete líneas nuevas, no cuenta
    ninguna de antes, tampoco las del 7-dic, hasta que se juegue otra). Marcar las de
    otros números no está hecho. Mirad también las preguntas 51 y 54.
44. **La huella de los números** cambia al añadir una opción, aunque solo cambie
    el dibujo, y la hoja de resultados separa las noches por ella. ¿Debe cambiar
    en ese caso, o solo cuando cambia algo que se juega? **Lo que nadie había mirado
    (17-dic):** la huella cuenta TODOS los números, también los que no cambian lo
    que se juega. Con `mejores_de_ahora = true`, subir un volumen (`sala_db`),
    encender una opción de sonido o poner `espera_portada` deja la portada sin
    mejores noches, aunque se juegue igual. Las siete líneas nuevas de hoy ya la
    cambiaron (de `4bcd0393` a `84940653`). Hoy es: todo cuenta. Ver la pregunta 54.
45. **Cada diana con su sonido**: hoy las tres dianas de un banco cuentan como una
    pieza para las 70 milésimas, y dos seguidas suenan una vez. ¿Se deja así, o
    cada diana suena por su lado (en una ráfaga de dianas sonaría alguna más)?
    **Para probar las dos maneras:** `[sonido] dianas_sueltas = false` (de serie: las
    tres dianas cuentan como una) o `= true` (cada una por su lado; necesita
    `cripta` y `mesa_cripta`). Ojo con lo que trae: pregunta 50.
46. **La primera bola de cada noche** sale sin su cascabel de «bola nueva» (las
    que salen después de perder una, sí lo llevan). ¿Que suene también la primera,
    o se deja? **Para probar las dos maneras:** `[sonido] primera_bola_suena = false`
    (de serie: la primera sale callada) o `= true` (suena con el mismo cascabel
    flojo; necesita `cripta` y `mesa_cripta`).
47. **Al cumplir una hora y al amanecer** la mesa no baja de volumen (solo baja con
    las campanadas). ¿Debe bajar también con el golpe de la hora y con el alba, que
    son de lo más fuerte de la noche? **Para probar las dos maneras:** `[sonido]
    agache_hora = false` (de serie: no baja) o `= true` (baja lo mismo que con una
    campanada, casi un segundo; necesita `cripta`). Ver también la pregunta 58.
48. **La campanada y el chorro con la vela casi llena** suenan por los segundos que
    caben en la vela, no por lo que vale el toque (con la vela en 195 s, un toque
    bueno suena chico). ¿Se deja, o que suenen por lo que vale el toque? **Para probar
    las dos maneras:** `[sonido] campanada_por_valor = false` (de serie: por lo que
    cabe) o `= true` (por lo que vale el toque; la vela gana lo mismo, solo cambia
    lo que suena). Ver también la pregunta 57.
49. **La palabra CAMPANA del suelo** (`rotulo_campana = true`): ¿se lee bien de
    tamaño y de color (letra oscura, como grabada en la piedra)? ¿Está bien
    puesta, debajo del disco en la mesa de abajo y encima en la de arriba?

**Lo que salió la tarde del 17-dic** (nadie lo ha jugado ni oído; salen de los diez
hallazgos del juez y de lo que dejaron apuntado quienes hicieron las opciones y los
revisores. Las opciones que se pueden probar están en «Lo que cambió el 17-dic»)
50. **Las dianas sueltas y la losa del banco completo.** Con `dianas_sueltas = true`
    cada diana gasta su propio sitio en el tope de golpes (`tope_rafaga`, de serie
    3 por décima de segundo). Si las tres dianas de un banco caen casi a la vez, ya
    han sonado tres golpes y **la losa de «banco completo», que llega justo detrás,
    se salta**. Se vio con el juego: tres «lápida» y el banco completo, saltado; y
    con una goma delante, igual. ¿Qué preferís? (a) que la losa suene siempre,
    como la campana; (b) que con esa opción las dianas que caen juntas gasten un
    solo sitio, como ahora; (c) dejarlo así, y decirlo. **Hoy es (c)**: el
    comentario de la línea ya lo avisa. (Va con las preguntas 38 y 45.)
51. **El cartel del final y la portada con `mejores_de_ahora = true`.** La portada
    cuenta solo las noches de ahora, pero el cartel del final («Tu mejor noche»,
    «NUEVA MEJOR NOCHE») sigue comparando con todas. Se vio: «Tu mejor noche: 1 hora,
    11:24» en el cartel y, un momento después, la portada diciendo «DANIEL · NINGUNA
    HORA · 0:05». ¿El cartel debe contar también solo las noches de ahora? (a) sí,
    las dos igual; (b) no, como hoy. **Hoy es (b)**, y el comentario de la línea lo
    dice.
52. **Un `numeros.cfg` guardado de antes.** Ahora le faltan siete líneas y el juego
    no deja empezar hasta que se añaden: el aviso enseña la primera y, al corregirla,
    sale la siguiente (la portada dice «y 6 errores más»), así que hay que corregir,
    guardar y volver a elegir quién juega siete veces (no hace falta cerrar el
    juego: al elegir quién juega se vuelve a leer el fichero). No afecta a quien coja el `numeros.cfg` nuevo
    (`VER_EL_ALBA.bat` tampoco). ¿(a) se deja, que avisa claro y obliga a coger el
    fichero nuevo; o (b) preferís que una línea que falte de estas opciones apagadas
    valga como apagada? **Hoy es (a)**, la regla de siempre de «todas las claves son
    obligatorias».
53. **La espera al llegar a la portada** (`espera_portada`): ¿vale que cuente desde que
    se llega (como está), o que se vuelva a empezar con cada pulsación, como la del
    aviso de error? Con lo segundo, quien machaca la D no entra nunca hasta que
    para. **Hoy: cuenta desde que se llega.** Y una pequeña: las dos líneas nuevas
    están en `[ayuda]`; ¿estaría alguna mejor en `[fin]`?
54. **Qué números deben contar en la huella cuando `mejores_de_ahora` está
    encendida** (va con la 44). Hoy cuentan todos, así que con la opción encendida
    cambiar un volumen, encender una opción de sonido o poner `espera_portada` vacía
    la portada de mejores noches aunque se juegue igual. ¿(a) se deja, todos
    cuentan; o (b) se sacan de la cuenta los números que no cambian lo que se juega
    (volúmenes, opciones de sonido, la espera)? Se puede dejar una línea fuera de la
    huella, como ya se hizo con `mejores_de_ahora`, pero no se ha hecho sin
    preguntar. Y una segunda: con `true`, hoy
    **ninguna noche de antes cuenta**, ni las del 7-dic: ¿se acepta así?
    **Hoy: (a).**
55. **El fundido del aire** (`aire_calla_al_final`) dura **1 segundo fijo, escrito en
    el código** (no está en `numeros.cfg`) y se eligió sin oír. Si lo probáis:
    ¿1 s es poco, justo o largo? ¿Se saca a `numeros.cfg` para afinarlo? ¿Y debe
    empezar ya con la sala a oscuras, cuando se apaga la vela, en vez de con el
    cartel? **Hoy: 1 s, y empieza con el cartel** (como dice la pregunta 35).
56. **La llama corta de golpe** cuando se apaga la vela, sin fundido (ya era así).
    ¿Se le pone también un fundido? La opción `aire_calla_al_final` no la toca.
    **Hoy: corta de golpe.**
57. **`campanada_por_valor` con la vela ya llena.** Si la vela está en su tope, el
    toque no le mete nada y hoy suena una campanada chica y sin chorro; con la opción,
    la campanada y el chorro suenan por lo que valía el toque. ¿Es eso lo que
    queréis, o con la vela llena debería sonar otra cosa? Y: la opción cambia la
    campanada **también con `cripta = false`** (el sonido del 7-dic). ¿Debe valer
    solo con `cripta = true`? **Hoy, apagada: por lo que entra.**
58. **`agache_hora` con el alba.** El alba suena unos 4 o 5 segundos y el agache
    dura casi uno (0,8 s), igual que con una campanada. ¿Basta, o con la hora y el
    alba debería durar más? **Hoy, apagada: no baja con la hora ni el alba.**
59. **El aviso de las líneas de número entero** (`horas_alba`, `pistas_noches`,
    `tope_rafaga`, `campana_grande`…): la frase nueva dice «Ahí va un número (con
    punto en los decimales)» aunque ahí no van decimales; el aviso que sigue sí dice
    «entero». ¿Se cambia esa frase para las líneas de entero? **Hoy: se queda.**

**Las mejoras (18-dic, apagadas; se cuentan en «Lo que cambió el 18-dic»)**
Ninguna hace falta contestarla para probar: las mejoras vienen apagadas, y
encendidas hacen en cada punto lo que pone «Hoy». Las que se miran con los ojos
(68, 69, 71, 75 y 76) solo se saben jugando.
60. **¿Qué mejora da cada sitio?** Hoy: siempre la misma. El raíl del CORO da la de los braseros, la CATACUMBA da la
    de la vela y la fila de LÁPIDAS da la de las lápidas. Está fijo en el programa: no
    hay línea para cambiarlo.
    (a) Así, siempre igual. (b) Que cada noche se repartan al azar.
    Ojo: la mejora que vaya en las lápidas será casi siempre la primera que cojáis (en
    vuestras noches del 7-dic, la fila de lápidas habría sido el primer sitio completo
    5 veces de 7).
61. **¿Cuándo llega la primera mejora?** Hoy: con la primera campanada de la noche se encienden los tres sitios; después,
    con cada hora cumplida, los que queden. Esto lo puso quien coordina para empezar:
    ninguno de los dos lo ha elegido todavía.
    (a) Así. (b) Como decía el rumbo: la primera se regala al cumplir la primera hora y
    se elige desde la segunda. (c) Los tres sitios encendidos desde el primer segundo.
    (Es la pregunta 3 de la propuesta, que quedó sin contestar.)
62. **Si pierdes la bola con los sitios encendidos…**: Hoy: esperan encendidos. Con la bola esperando en el saque la vela no arde, así que
    se puede mirar con calma qué hay encendido.
    (a) Así. (b) Como decía el rumbo: te toca una al azar, para que no convenga dejar
    caer la bola y mirar con calma.
63. **Si cumples una hora y aún no has cogido la mejora de antes…**: Hoy: la nueva espera, y sus sitios se encienden en cuanto coges la de ahora.
    (a) Así. (b) La nueva se pierde (y puede que no lleguéis a coger las tres).
64. **La última mejora (cuando ya solo queda una):** Hoy: se enciende su sitio y hay que acertarlo, como las otras.
    (a) Así. (b) Te la llevas sin más al cumplir la hora.
65. **La de los braseros: ¿qué cuenta como «seguido»?** Hoy: cada brasero de abajo vale 100 más que el anterior, hasta 1.000, y la cuenta
    vuelve a empezar cuando la bola choca con una pala (la mováis o no) o cuando la bola se pierde. Si la bola llega despacio a la pala y se queda parada, la cuenta sigue hasta que la golpeéis. Los de
    arriba (los incensarios) ni cuentan ni cortan la cuenta. El rumbo decía «cuando la
    bola llega a una pala».
    (a) Así. (b) Que corte también en cuanto la bola se pare en la pala (se apagarían
    antes los braseros; lo que valen sería casi siempre lo mismo). (c) Que cuenten
    también los de arriba.
    Los números son las líneas `mas_brasero` y `tope_brasero`.
66. **La de las lápidas: ¿cuánto más vale cada una?** Hoy: la primera lápida que se tumba de la fila vale lo normal (250), la segunda el
    doble y la tercera el triple, y la fila entera vale el doble (5.000). Los escudos
    de la derecha no cambian. El rumbo no daba cifras: son una propuesta.
    (a) Así. (b) Otra cantidad: la línea `paso_lapida` para cada lápida y `fila_doble`
    para la fila entera. (c) Que valga también para los escudos.
67. **La de la vela: ¿esos 12 segundos acercan la hora?** Hoy: no. Cada fila completa de lápidas o de escudos alarga la vela 12 segundos
    (sin pasar de su tope), pero la hora solo la acercan las campanadas.
    (a) Así. (b) Que también cuenten para la hora.
68. **¿Cómo se distingue un sitio con mejora de una entrada con la campana lista?** Las dos cosas encienden el coro y la catacumba. Hoy: con la campana lista arde la
    flecha de la entrada (crema y ascua); la mejora es una mancha de luz de otro color
    en el suelo, que late despacio.
    (a) Se distingue. (b) Se confunde: hay que cambiarlo.
    Esto solo se sabe mirándolo.
69. **¿Hay que decir en algún sitio qué hace cada mejora?** Hoy: en ninguno. Se ve lo que hace (braseros al rojo blanco, huecos de lápida
    encendidos, una gota que sube por la vela) y nada más. La portada tampoco habla de
    mejoras.
    (a) Así, se descubre jugando. (b) Dos o tres palabras al cogerla. (c) Que la
    portada diga que hay mejoras.
70. **¿Deberían sonar?** Hoy: coger una mejora y lo que hace cada una no suenan a nada nuevo. El rumbo
    decía que cada mejora tiene que verse y oírse.
    (a) Así por ahora. (b) Un sonido al cogerla. (c) Un sonido también para lo que hace
    cada una (el rumbo proponía «huesos que caen» para la fila de lápidas).
71. **Las figuras.** Hoy: luces lisas (manchas de color), sin figura. La propuesta decía figuras de
    cera y avisaba de que se podían recortar para salir antes.
    (a) Valen las luces. (b) Hacen falta figuras.
72. **El raíl que hace sonar la campana y enciende los sitios, ¿se lleva ya la mejora?** Hoy: no. Si la primera campanada la das por el coro, el coro se enciende pero hay
    que volver a completarlo (o completar otro sitio) para llevarse la mejora.
    (a) Así. (b) Que ese mismo acierto ya se la lleve.
73. **La mejora, ¿vale ya en el acierto que te la da?** Hoy: no, empieza en el siguiente. La fila de lápidas que te da la de las lápidas
    se paga como siempre.
    (a) Así. (b) Que valga ya en ese acierto.
74. **La fila de lápidas a medias.** Hoy: cuenta. Si al encenderse los sitios ya había lápidas tumbadas, faltan menos
    para llevarse la mejora. Por eso las lápidas se la llevan casi siempre.
    (a) Así. (b) Que la fila se levante entera al encenderse los sitios (más justo
    para los otros dos; sobre vuestras noches, la primera mejora de Fátima habría
    llegado al 4:23 en vez de al 2:14). (c) Cambiar el tercer sitio por otro.
75. **La mejora que llevas, ¿se ve en todas las cámaras?** Hoy: se ve junto a la vela del candelero. En las cámaras que no enseñan el
    candelero, y con la vela en 2D (`[ayuda] vela_2d = true`), no se ve en ningún sitio. (Esto está leído en el código, no visto.)
    (a) Vale así. (b) Hay que enseñarla también ahí.
76. **Las fichas junto a la vela solo cambian de color.** ¿Se sabe qué mejora lleváis mirándolas? (a) Sí. (b) No: hace falta figura o letra.
    Esto solo se sabe mirándolo.
77. **La cuenta de braseros, ¿empieza al coger la mejora?** Hoy: sí. Los braseros que llevaras seguidos antes de cogerla no cuentan.
    (a) Así. (b) Que cuenten los de antes.
78. **Con la vela llena, la de la vela no puede dar nada.** Hoy: la fila no da segundos si no caben, y entonces la gota no sube. Si cabe solo
    una parte (un segundo de los doce), la gota sube igual que si entraran los doce.
    (a) Así. (b) Que lo que no quepa se guarde para cuando haya sitio.
79. **Los tres sitios no cuestan lo mismo, y cada uno se apunta desde una sola pala.** Medido con la bola parada en la pala (un programa, no una mano): el coro y la
    catacumba salen de un tiro, pero solo desde la pala derecha y con poco margen (unas
    6 centésimas de segundo); a una lápida es fácil darle, pero solo desde la pala
    izquierda, y tumbar la fila ENTERA pide dos o tres tiros. Con la bola en la pala
    izquierda solo hay una mejora a la que apuntar.
    (a) Vale así. (b) Que para la de las lápidas baste con tumbar UNA (el rumbo decía
    «el primero al que le des»). (c) Cambiar algún sitio.
    La medida entera: `C:\dev\cascabel-rumbo\mejoras_18dic\apuntar\INFORME.md`.
80. **Lo que solo dirán vuestras manos.** ¿Se entiende que se elige dándole con la bola? ¿Se entiende qué hace cada mejora
    por lo que se ve? ¿Debería pararse la vela mientras hay sitios encendidos? Una
    prueba que propone la propuesta: cinco minutos «ve a por esta» y cinco «a tu
    aire», y decir si se nota la diferencia.
81. **Los segundos de la mejora de la vela, ¿se escriben en pantalla?** Hoy: no. Cuando una fila os da sus segundos solo sube la gota por la vela; no sale
    un «+12 s» como sale el «−4 s» al perder la bola. Y con la vela en 2D
    (`[ayuda] vela_2d = true`) no se ve ni la gota. (Lo de la vela en 2D está leído en el código, no visto.)
    (a) Así. (b) Que salga escrito.
82. **Las mejoras alargan la noche. ¿Lo queréis así?** Con los jugadores automáticos (un
    programa, no una mano) y las tres mejoras encendidas, la noche del medio del que
    juega bien pasa de 15,5 a 18,7 minutos y cumple una hora más en las 6 noches; la del
    que juega mal, de 8,8 a 10,1 minutos.
    (a) Así: que una mejora se note en que la noche dura más. (b) Que no la alarguen: se
    ajustan los números hasta que la noche dure lo de antes. (c) Lo decidimos después de
    jugarlas.

**Lo que salió el 22-dic** (preguntado antes de que lo jugarais). Entre corchetes, lo que está
puesto hoy. Cada una se cambia en una línea de `numeros.cfg` o de `misiones.cfg`, o es un
número fijo en el programa que se dice. Ninguna hace falta para probar. Las preguntas 69,
70 y 81 de arriba tienen ya una manera construida, apagada.

*Las de fondo:*
83. ¿La mesa grande es la mesa del juego? (sigue sin contestar; lo de esta noche casi no
    depende de ella)
84. ¿Qué os pareció la noche del 21-dic con las mejoras, y por qué se dejó a los tres
    minutos?
85. Dejar la noche a medias, ¿debe dar algo? [sí: la cera ganada hasta ahí se cobra,
    `[libro] dejar_cobra = true`, porque todas las noches de verdad menos una se han dejado
    a medias; el rumbo decía que no]
86. ¿Una misión a la vista o tres? [tres, `[libro] a_la_vista = 3`]
87. ¿Qué mejoras abre el libro? [tres se ganan con misiones: TRES GOLPES (3 campanadas en
    medio minuto), PABILO (la primera hora antes de 3 minutos) y FUELLE (16 raíles en un
    minuto); el CUENCO sale desde la primera noche. La propuesta decía «una de las que abre
    el libro»: aquí son tres, y la primera noche hay justo cuatro (braseros, vela, lápidas y
    cuenco).]
88. ¿Las mejoras se ofrecen siempre en el mismo orden en cada sitio, o al azar? [orden
    fijo: CORO braseros, fuelle, tres golpes; CATACUMBA vela, pabilo; LÁPIDAS lápidas,
    cuenco]
89. ¿Cuatro mejoras por noche son las que caben? [4; es un número fijo en el programa,
    `CABEN`, en `mejoras_noche.gd`]
90. La vela no aprieta al principio: en la noche del 21-dic (3 minutos, con mejoras) nunca
    bajó de 160 s de 200. En las tres del 7-dic, sin mejoras, sí bajó: a 157 en la que se
    dejó a los 3:37, a 86 en la que se dejó a los 9 minutos, y la tercera se apagó a los
    11:24. ¿Se baja? [no se ha tocado. Medido con jugadores automáticos: con 100 s de salida
    y tope 140 (hoy 170 y 200) se ve el fondo de la vela antes y ninguno se queda sin su
    primera hora; por debajo ya se castiga al que empieza. Riesgo: con eso, la tercera noche
    del 7-dic se habría apagado a los 4:53 sin ninguna hora.]

*Lo que hace cada mejora nueva:*
91. FUELLE: ¿la campana pide una entrada menos (1,6 pasa a 0,6: una entrada buena la llena
    sola) o media (1,1)? [`fuelle_menos = 1.0`]
92. CUENCO, su frase: [«PERDER 1 BOLA NO TE QUITA REPIQUE»; antes era «LA PRIMERA BOLA
    PERDIDA NO DERRAMA», que no decía qué se derrama]. Es una bola por cada campanada, no una
    por noche: ¿se entiende? ¿Se entiende que el repique es el número grande de abajo a la
    derecha?
93. CUENCO: ¿se gasta aunque la campana esté vacía? [sí]
94. PABILO: al fallar un raíl la bola vuelve por él y ahí la vela ya arde; ¿debe guardar
    también esa vuelta? [no] ¿Y en los desagües de los lados? [no]

*Lo que se oye (nadie ha oído nada de esto):*
95. ¿Coger cualquier mejora suena igual, o cada una con su sonido? [igual]
96. La oferta suena 1,2 s después de encenderse las luces, para que la campanada no la
    tape: ¿se entiende o llega tarde?
97. Los braseros seguidos suben un semitono cada uno: ¿se nota, o tiene que subir más?

*Lo que se ve:*
98. Los letreros del suelo, ¿se leen jugando? (el de las lápidas es el más pequeño: 13 px
    de alto a 1920×1080)
99. ¿Los braseros brillan demasiado con diez seguidos? (el charco sale blanco)
100. Las chispas al perder la bola, ¿se entienden como «he perdido repique» o parecen un
     premio? (En el examen con fotos no lo entendió ninguno de los tres lectores; desde el
     23-dic sale además «BOLA PERDIDA: SE VA LA MITAD»: es la 155.)
101. Las velas que se quedan encendidas prenden a la derecha de la mesa mientras se juega:
     ¿se nota y gusta, o distrae?
102. Con la bola en el piso de arriba no se ve ninguna de las 40 primeras velas: ¿hace falta
     que se vean algunas también desde arriba?
103. Desde 41 de cera, cirios gordos de a 5: ¿bien, o antes, o de otro tanto? [dos números
     fijos al principio de `mundo/velas_sala.gd`: `CHICAS = 40`, `CERA_DE_CIRIO = 5`]

*Lo que se lee:*
104. La frase de la mejora recién cogida está 5 s junto a la vela: ¿bastan para leerla
     jugando? [`LETRERO_DURA`, número fijo en `una_noche.gd`]
105. El cartel corto al dejar la noche («NOCHE A MEDIAS»), ¿ayuda o estorba?
106. Con la campana lista y una mejora encendida a la vez, ¿qué dice primero la pausa?
     [la campana]

*El libro (las reglas menudas):*
107. La noche en que cobras una misión, ¿las otras que tenías a la vista cuentan como «sin
     cumplir» (y se vuelven fáciles antes)? [NO, cambiado esta noche: contando así, al que
     juega bien le salían en fácil misiones que cumple 9 de cada 10 noches.]
108. Una misión cuyo premio es una mejora apagada en `numeros.cfg`: [se salta y sale la
     siguiente] o sale igual y da cera.
109. «Completa raíles»: ¿cuenta también la escalera por la que se baja sola? [sí, cuentan
     los siete]
110. «Tumba filas»: ¿valen las tres filas (lápidas, escudos y exvotos)? [sí]
111. «La primera hora antes de 3 minutos»: ¿tiempo de la noche entera, con la bola en el
     saque también? [sí]
112. INVITADO es cualquiera que pase: ¿su libro? (a) uno compartido por todos los invitados
     [lo que hay]; (b) empieza de cero cada noche; (c) los invitados juegan sin libro.
113. Las noches de `VER_EL_ALBA.bat`, ¿cuentan para el libro? [sí]

*Tras medir y repasar:*
114. El libro de salida son siete misiones, medidas con jugadores automáticos y con
     vuestras cuatro noches: 3 campanadas en medio minuto, 3 filas enteras en 40 s, 3
     campanadas sin perder la bola, la primera hora antes de 3 minutos, 16 raíles en un
     minuto, 12 braseros sin tocar pala ni perder la bola y 3 horas. ¿Alguna os parece
     imposible, regalada o aburrida? [`misiones.cfg`; las de antes se cumplían solo con jugar]
115. La mejora VELA da 12 s por cada fila entera de LÁPIDAS o de ESCUDOS; los EXVOTOS de
     arriba no dan (a Daniel le pasó el 21). ¿Deberían dar también? [no; la frase decía
     «CADA FILA ENTERA» y era mentira: ahora dice «FILA DE LÁPIDAS O ESCUDOS: +12 S»]
116. FUELLE, su frase: [«CAMPANA LLENA CON 1 RAÍL MENOS»; antes «LA CAMPANA PIDE 1 ENTRADA
     MENOS»]. ¿Se entiende?
117. La misión de los braseros: [«12 BRASEROS SIN TOCAR PALA NI PERDER LA BOLA»]. Pulsar la
     pala sin darle a la bola no corta la cuenta. ¿Se entiende que lo que no puede tocar la
     pala es la bola, y que si la perdéis empezáis de cero? Si no, decidnos cómo lo
     diríais (caben 44 letras).
118. Con las siete encendidas, las nuevas no salen en la primera oferta: van detrás de las
     de siempre en su sitio (el CUENCO detrás de las lápidas; el FUELLE detrás de los
     braseros; los TRES GOLPES detrás del fuelle; el PABILO detrás de la vela). En una noche
     de una hora solo hay dos ofertas. ¿Está bien así, o las nuevas deberían salir antes?
     [orden fijo; para ver una sola se apagan las de delante en `numeros.cfg`, y con el
     libro, la que se gana sale la primera la noche siguiente]
119. Cada hora pide más que la anterior (`subida`, hoy 1,35): con las mejoras, 1,45 o 1,50
     no hacen raro llegar al alba (el que juega bien sigue llegando 11 o 12 noches de 12).
     ¿Se sube? [no se ha tocado]
120. Dejar la noche a medias da menos cera por minuto que jugarla entera (medido): no hace
     falta castigarlo. Pero al que juega bien le sale un poco más a cuenta parar al llegar
     al alba que seguir, porque después de la quinta hora ya no hay cera. ¿Importa?

*Ver y oír las mejoras nuevas, el libro en el juego y lo medido:*
121. TRES GOLPES es el premio de la primera misión y es, con diferencia, la mejora más
     fuerte: ella sola da más horas que las tres de siempre juntas (al jugador automático que
     juega mal, de 1,7 a 3,1 horas; llega al alba 5 noches de 18 en vez de 0). ¿Os gusta que
     el primer premio se note tanto, o preferís el doble en vez del triple?
     [`tercera_vale = 3.0`; con 2.0 da 2,5 horas al que juega mal, parecido a las tres de
     siempre juntas (2,3), y llega al alba 1 noche de 18]
122. Sin el libro, TRES GOLPES casi nunca sale (es la tercera de su sitio) y al que juega
     bien casi nunca le toca el CUENCO. ¿Está bien que haya mejoras raras, o se baraja el
     orden? [orden fijo]
123. FUELLE hace sonar la campana más a menudo (cada 24 s en vez de cada 32) pero más
     floja, y la noche dura casi lo mismo. ¿Apetece como premio? [`fuelle_menos = 1.0`; a
     0.5 casi no hace nada]
124. La cera la dan casi toda las horas (las misiones ponen una décima parte). ¿Deberían
     pesar más las misiones? [cera de misión: 3, 3, 4 y 6]
125. La misión junto a la vela, ¿siempre a la vista o solo unos segundos al empezar y cada
     vez que avanza? [siempre]
126. «MISIÓN CUMPLIDA» sale a la izquierda, junto a la vela, 4,5 s. ¿Se ve jugando, o mejor
     arriba en el centro, donde los avisos? [junto a la vela]
127. En la portada salen las misiones y la cera de quien jugó la última vez. ¿O la cera de
     todos, y las misiones al empezar la noche? [de quien jugó la última vez]
128. Al dejar la noche a medias con el libro puesto sale siempre un cartel corto (lo que te
     llevas o lo que pierdes). ¿Bien, o directo a la portada? [sale siempre]
129. El CUENCO se dibuja lleno de oro bajo las palas y se vacía al gastarse. ¿Se entiende
     que «te guarda una bola»? Si la bola que apaga la vela se pierde con el cuenco lleno, el
     oro se va sin destello (ya no hay noche que salvar). ¿Bien así?
130. PABILO: mientras la bola va por un raíl, la llama de la vela se queda chica y quieta.
     ¿Se nota y se entiende como «la vela no se gasta»? (En el examen con fotos se leyó al
     revés: «la vela se apaga». Desde el 23-dic sale además el letrero «NO SE GASTA VELA»:
     es la 157.)
131. TRES GOLPES: tres marcas junto a la vela (encima de su ficha), y la tercera campanada
     suelta una onda en la campana y suena distinto; si ese mismo toque cumple una hora o
     trae el alba, su sonido propio no suena (ya suenan los otros). ¿Las marcas, junto a la
     vela o junto a la campana? [junto a la vela]
132. FUELLE: cada vez que actúa hay un soplo que se ve y se oye. Sonando la campana más a
     menudo, ¿cansa?
133. Cuando la vela está casi llena y una fila mete menos de medio segundo, se ve y se lee
     «NO CABE MÁS VELA» (antes «VELA LLENA»; es la 154). ¿De acuerdo con el medio segundo?
     [número fijo en `mejoras_noche.gd`]
134. Una misión se vuelve fácil tras dos noches sin cumplir NINGUNA; ¿o cada misión por su
     cuenta, aunque esa noche cobraras otra? [ninguna; `facil_tras = 2`]
135. La cera que da una misión no suena con sus gotas (solo suena la misión); la de las
     horas sí. ¿Debería sonar también?
136. En la misión de «la primera hora antes de 3 minutos», la línea junto a la vela dice el
     tiempo que queda, no lo que llevas de hora. ¿Se entiende?
137. `VER_LAS_MEJORAS_NUEVAS.bat` lleva el libro apagado (con el libro, tres de las cuatro
     nuevas están cerradas hasta ganarlas y no se verían). Por eso esas noches no cuentan
     para el libro: ni cumplen misiones, ni dan cera, ni encienden velas. ¿Bien así? [sí:
     solo cuentan las noches jugadas con el libro encendido]

*De la última tanda:*
138. Si dejáis una noche y empezáis otra muy deprisa, un letrero de la anterior («HORA 1
     CUMPLIDA», «+16 s») puede verse un momento en la nueva. Ya pasaba antes de esta noche.
     (a) se deja [lo que hay]; (b) se borra al empezar.
139. Con cientos de noches guardadas, la portada tardará como medio segundo en salir (casi
     todo es leer las mejores noches, que es de antes; el libro añade un segundo una sola
     vez, al abrir el juego). (a) se deja [lo que hay]; (b) se arregla.
140. El CUENCO se gasta con la primera bola perdida aunque la campana esté vacía, y entonces
     se ve y suena igual que cuando sí salva algo. ¿Bien, o que en ese caso no se gaste, o
     se gaste callado? [se gasta y se nota igual]
141. Cada campanada rellena el CUENCO y suena su sonido; si esa campanada cumple una hora,
     suena a la vez que el de la hora. Solo se sabe oyéndolo: ¿se pisan?
142. La primera vez que un equipo dibuja las luces de una oferta (las de las mejoras de
     siempre), el juego se para entre un cuarto de segundo y un segundo, con la bola en
     juego. Pasa una sola vez por equipo, y en el de Daniel ya debería haber pasado. Las
     mejoras nuevas tenían lo mismo (el cuenco paraba el juego hasta 3 s la primera vez) y
     esta noche se les ha quitado. ¿Se lo quitamos también a las de siempre? [no se ha
     tocado: es de lo que ya habíais jugado, y cambiarlo mueve cuándo se crean esas luces,
     no lo que se ve]
143. Si el fichero de las misiones está mal escrito, la noche no empieza a la primera: el
     juego lo dice y, si volvéis a pulsar, se juega sin misiones. (a) Así [lo que hay];
     (b) que no deje jugar hasta arreglarlo.
144. «La cera no se gasta: cada una es una vela que se queda encendida en la sala.» sale en
     el cartel del final y en el de dejar la noche hasta tener 40 de cera (no cuando el
     cartel lleva un aviso de error). (a) Así [lo que hay]; (b) solo las primeras noches;
     (c) no hace falta.

*Del examen con fotos y de los últimos textos (23-dic; lo que entendieron los lectores está
en «Lo que se ha comprobado sin manos»):*
145. **La palabra REPIQUE no la entendió ninguno de los tres lectores** del primer examen
     («supongo que es la puntuación», «no sé si son puntos, combo o algo que se pierde»).
     Ahora lo explica la pausa. ¿Se dice también en la portada? Es la frase que eligió
     Daniel y no se ha tocado. Propuesta, detrás de «Cada campanada alarga la vela…»: «Cada
     golpe suma repique, el número grande: al tocar la campana se convierte en vela.» [no
     tocada]
     (23-dic: ya hay una manera hecha, apagada: `[ayuda] pistas_guia = true`,
     las pistas nuevas; ver la 180)
146. **La cera: los tres lectores supieron qué es y los tres escribieron «ni idea» de para
     qué sirve.** Hoy no sirve más que para verse (las velas que se quedan en la sala), y
     dos de los tres se quedaron esperando un uso. (a) Así, y que el juego lo diga claro [lo
     que hay: «La cera no se gasta: cada una es una vela…»]; (b) que se pueda gastar en algo
     (habría que decidir en qué).
     (23-dic: ya hay una manera hecha, apagada: `[libro] despertares = true`,
     la cera despierta cosas; ver la 168)
147. BRASEROS dice «CADA BRASERO SEGUIDO VALE 100 MÁS» y nadie entendió que tocar la pala
     corta la cuenta. ¿Se cambia a «SIN TOCAR PALA, CADA BRASERO +100»? [no tocada: es una
     frase del 18-dic, de lo que ya habéis jugado]
     (23-dic: ya hay una manera hecha, apagada: `[ayuda] mas_claro = true`,
     frases y luces más claras; ver la 183)
148. Los «escudos» de la mejora VELA no los encontró nadie (están en la pared derecha, de
     canto y a oscuras). (a) nada [lo que hay]; (b) que se enciendan un momento, con las
     lápidas, al coger VELA; (c) otra frase.
     (23-dic: ya hay una manera hecha, apagada: `[ayuda] mas_claro = true`,
     frases y luces más claras; ver la 186)
149. Las frases de la oferta se amontonan en el suelo: la de las lápidas y la de los braseros
     salen una encima de otra y lejos de su sitio, y los tres lectores se quejaron. ¿Se
     separan y se agrandan? ¿Y un «ELIGE UNA» mientras la oferta está abierta? (ninguno supo
     que al coger una se apagan las otras) [no tocado: es del 18-dic]
     (23-dic: ya hay una manera hecha, apagada: `[ayuda] mas_claro = true`,
     frases y luces más claras; ver la 187. Lo de «elige una», con las pistas, `[ayuda] pistas_guia = true`: la
     180)
150. El premio de cada misión sale en la portada, en la pausa y al cumplirla. ¿También
     jugando, en el letrero de junto a la vela (un renglón más)? [no: no cabe sin tapar la
     sala]
151. Las fichas de color de junto a la vela no llevan nombre y hay colores que se confunden:
     el rojo de BRASEROS con el rosa del FUELLE y, al encenderse, el azul del CUENCO se ve
     casi blanco, como el PABILO. (a) nada [lo que hay]; (b) otros colores; (c) una letra en
     cada ficha.
     (23-dic: ya hay una manera hecha, apagada: `[ayuda] mas_claro = true`,
     frases y luces más claras; ver la 195)
152. El soplo del FUELLE: en foto no lo entendió nadie (con una pregunta mal hecha). Miradlo
     jugando: ¿se entiende que está llenando la campana?
153. TRES GOLPES dice ahora «CADA 3 CAMPANADAS, REPIQUE TRIPLE» (antes «CADA TERCERA
     CAMPANADA VALE TRIPLE», y los tres preguntaban «triple de qué»). ¿Se entiende? [con
     `tercera_vale = 2` dice «REPIQUE DOBLE»; con otro número, «REPIQUE ×2,5»] En el segundo
     examen los tres entendieron «a la tercera, por tres», pero ninguno estaba seguro de qué
     se triplica (¿lo acumulado, lo que da ese toque, lo de después?). Es el repique de esa
     campanada, o sea, la vela y las ánimas que da. (a) Así [lo que hay]; (b) «CADA 3
     CAMPANADAS, TRIPLE DE VELA».
154. «NO CABE MÁS VELA» (antes «VELA LLENA», que los tres leyeron al revés: «me la han
     rellenado entera»). ¿Bien?
155. «BOLA PERDIDA: SE VA LA MITAD» sale 3 s encima del número del repique, en rojo (va
     con `derrame_visible`, como las chispas). ¿Se lee como un aviso, o como un castigo de
     más? Hasta el segundo examen decía la cifra («BOLA PERDIDA: −5.561») y, encima del
     «5.561» que queda, nadie supo cuál era cuál. Con el de ahora, en el tercer examen los
     tres lectores supieron que se va la mitad del repique, y en el cuarto (ocho lectores)
     todos acertaron cuánto había antes y cuánto queda, pero dudando: ninguno está seguro de
     si el número de debajo es de antes o de después de quitar la mitad (es de después: es lo
     que queda), y los ocho preguntan «la mitad de qué» («REPIQUE» está debajo, en pequeño).
     Se probó «QUEDA LA MITAD» con cuatro de ellos y no gana. Jugando el número se ve bajar,
     y eso las fotos no lo enseñan: miradlo. (a) Así [lo que hay]; (b) nombrar el repique:
     «BOLA PERDIDA: SE VA MEDIO REPIQUE» (más largo: con la vela en el panel plano no cabe en
     un renglón y habría que achicar la letra); (c) con la cifra, en dos renglones: «BOLA
     PERDIDA» y debajo «SE VA LA MITAD: −5.561».
     (23-dic: ya hay una manera hecha, apagada: `[ayuda] mas_claro = true`,
     frases y luces más claras; ver la 184)
156. «EL CUENCO GUARDA TU REPIQUE» sale en el mismo sitio cuando el cuenco salva una bola que
     llevaba repique (va con `se_nota`). ¿Ayuda, o es demasiado letrero? Ningún lector supo
     que el cuenco se vuelve a llenar con cada campanada: no lo dice ningún texto (su frase
     es «PERDER 1 BOLA NO TE QUITA REPIQUE»). ¿Hace falta decirlo?
157. «NO SE GASTA VELA» sale junto a la vela cada vez que la bola va por un raíl con el
     PABILO (va con `se_nota`), en letra más pequeña que «+12 s» para no tapar el fuego de
     la pared, y aguanta tres décimas al salir del raíl para no parpadear. ¿Se lee jugando?
     ¿Ayuda o cansa? (Hasta el segundo examen decía «LA VELA NO ARDE», que sola sonaba a
     «se ha apagado»; la frase de la mejora cambió igual.) En el tercer examen, vista sola,
     los tres lectores entendieron seguros que el tiempo se para y que es bueno; lo que el
     letrero no dice es por qué, y ninguno lo supo seguro hasta ver la pausa. (a) Así [lo que
     hay: el porqué lo dicen la frase al coger la mejora y la pausa]; (b) en dos renglones,
     «BOLA EN UN RAÍL:» y debajo «NO SE GASTA VELA» (sin probar: ese sitio está medido para
     un renglón).
158. El círculo del suelo es la campana llenándose, y nada lo dice («deduzco que es la carga
     de la campana, pero nada lo dice»). Hay una línea de antes, apagada, que le pone
     rótulo: `[sala] rotulo_campana`. ¿La probáis encendida?
     (23-dic: ya hay una manera hecha, apagada: `[ayuda] pistas_guia = true`,
     las pistas nuevas; ver la 180)
159. Si se pausa justo después de un aviso, el aviso se queda detrás del cartel de la pausa
     y se lee cortado («+1 DE CER»). (a) se deja [lo que hay]; (b) se esconde mientras dura
     la pausa.
160. Cuando la pausa no cabe entera se quita lo menos que haga falta: lo de quién enciende
     las ánimas, o qué es el repique. Con las misiones de serie y lo de serie en
     `dejar_cobra` cabe siempre entera; se quita algo con `dejar_cobra = false` o con
     misiones más largas que las de serie. (a) Así [lo que hay]; (b) letra más pequeña en la
     pausa, para que quepa siempre todo.
     (23-dic: con lo nuevo encendido ya no cabe siempre entera, ni con las misiones de serie)
161. Con un aviso de error, el cartel del final no dice qué es la cera (nunca, quepa o
     no); y con el aviso y las frases más largas tampoco nombra las misiones de la próxima
     noche (dice «La próxima noche una es más fácil.» a secas). (a) Así [lo que hay];
     (b) letra más pequeña; (c) que la cera se explique también con el aviso cuando quepa.
162. En la pausa, con el cuenco lleno, el párrafo del repique acaba en «…; si pierdes la
     bola, el cuenco te lo guarda.», y los tres lectores dudaron de si es siempre o una
     sola vez («parece decir que siempre te lo guarda, y eso choca con la mejora»). Con el
     cuenco gastado dice «…; si pierdes la bola, se va la mitad.». (a) Así [lo que hay];
     (b) «…el cuenco te lo guarda una vez.» (habría que medir que la pausa más llena sigue
     cabiendo).
163. Las ánimas, en la pausa: «Para la primera hora faltan 4 de las 6 ánimas (las llamas
     azules): las enciende la campana.» Ya se entiende quién las enciende, pero ningún
     lector supo qué es una «hora» ni qué pasa al cumplirla (con el libro da cera; la
     cuarta es el alba). ¿Se dice en la pausa, o en la portada? [no tocado: «hora» es
     palabra del 7-dic]
     (23-dic: ya hay una manera hecha, apagada: `[ayuda] pistas_guia = true`,
     las pistas nuevas; ver la 180)
164. La cera, en el cartel del final: «La cera no se gasta: cada una es una vela que se queda
     encendida en la sala.» Entienden que no se gasta, pero «cada una» les suena raro y
     siguen sin saber si sirve para algo más (no sirve: es la 146). Los tres creen que la
     dan solo las misiones, y la dan sobre todo las horas. Otra frase posible: «Cada punto
     de cera es una vela que se queda encendida en la sala: es un recuerdo, no se gasta.»
     (23-dic: ya hay una manera hecha de que sirva, apagada: `[libro] despertares = true`,
     la cera despierta cosas; ver la 168)
165. Perder la bola quema además vela (4 s de serie, `[vela] por_drenaje`; también con el
     cuenco). Hoy lo dicen la gota que cae en el cirio, su sonido y, una sola vez, la pista
     «CADA BOLA PERDIDA QUEMA VELA»; el «−4 s» de junto a la vela está apagado de serie
     (`[pantalla] segundos_vela`). Un lector, ante la foto: «No veo que la vela haya
     perdido nada.» (a) Así [lo que hay]; (b) un «−4 s» junto a la vela solo al perder la
     bola.
     (23-dic: ya hay una manera hecha, apagada: `[ayuda] pistas_guia = true`,
     las pistas nuevas; ver la 180)
166. «LLENA LA CAMPANA» (lo que toca ahora, en la pausa) y «TOCA LA CAMPANA» (las
     misiones): los tres lectores del tercer examen dudaron de si es lo mismo («no sé si
     meter la bola por un raíl es tocarla o solo llenarla»). No lo es: primero se llena por
     los raíles y, ya lista, se toca entrando por una flecha que arde. ¿Hace falta que la
     pausa lo diga? [no tocado: son frases del 22-dic y de antes]
167. En la pausa, cada misión acaba en lo que lleváis y su premio («… · 1 de 3 · mejora
     TRES GOLPES»). Dos de los tres lectores del tercer examen leyeron «1 de 3» como el
     número de la misión, y a dos les faltó saber qué hace la mejora del premio. (a) Así
     [lo que hay]; (b) «llevas 1 de 3» (algo más largo: habría que medir la pausa más
     llena); (c) decir también qué hace la mejora (en la pausa más llena no cabe).
     (23-dic: ya hay una manera hecha, apagada: `[ayuda] mas_claro = true`,
     frases y luces más claras; ver la 185)

**Lo que salió el 23-dic** (nadie lo ha jugado ni oído). Jugad primero una vez con
`JUGAR_CON_TODO_DESPIERTO.bat` y luego dos o tres noches con `JUGAR_LO_NUEVO.bat`; las que
dicen «es opinión» no se pueden probar. Entre corchetes, lo que está puesto hoy de serie;
`JUGAR_LO_NUEVO.bat` y `JUGAR_CON_TODO_DESPIERTO.bat` lo encienden todo.

*Las de fondo:*

168. ¿Que la cera despierte cosas os da ganas de jugar otra noche? Contestadla después de dos o
     tres noches con `JUGAR_LO_NUEVO.bat`, que usa vuestra cera. [de serie no despierta nada:
     `[libro] despertares = false`, la línea que hace que la cera despierte cosas]
169. Las cosas despiertan siempre en el mismo orden. ¿Lo preferís así, o elegir entre tres con la
     bola, en la mesa? Es opinión: elegir no está hecho y no se puede probar. [orden fijo; elegir
     habría que programarlo]
170. Con 25 de cera, cada hora cumplida os da 10 s más de vela, aunque la vela esté llena. ¿Está
     bien así? Se ve con `JUGAR_CON_TODO_DESPIERTO.bat`: al cumplir una hora sale «+10 s POR TU
     CERA». [Para que entren siempre, la vela crece por dentro (no se ve más alta) y vuelve a su
     tamaño al acabar la noche. Antes, con la vela llena, se perdían: con el jugador automático
     entraban 318 de 480 s jugando mal y 397 de 1.010 jugando bien; ahora, todos. Cambiarlo pide
     programarlo]
171. ¿Las cosas despiertan pronto o tarde? Contestadla después de varias noches con
     `JUGAR_LO_NUEVO.bat` (con la cera prestada no se puede saber). Con el automático, el que juega
     mal tiene la última desde la sexta noche y el que juega bien, desde la tercera (es
     orientativo; lo ganado vale desde la noche siguiente). [con cuánta cera despierta cada cosa,
     en el apartado `[libro]`:
     `despierta_campana = 1` (la campana medio llena), `despierta_anima = 5` (1 ánima),
     `despierta_doble = 12` (la primera campanada doble), `despierta_regalo = 25` (10 s más por
     hora)]
172. El letrero del principio («ESTA NOCHE, POR TU CERA»), ¿cada noche, o solo la primera tras
     despertar algo? Ahora sale cada noche, 5 s: después de verlo unas cuantas, decid si cansa.
     [cada noche, 5 s; lo otro no está hecho]
173. ¿Notáis la primera campanada doble, o hace falta que suene distinta o que se vea el número
     doblarse? [se lee «CAMPANADA DOBLE»; suena como todas]
174. Cuando subáis por la ESCALINATA y arriba se lea «ARRIBA VALE TRIPLE», ¿merece la pena haber
     subido? Si no, ¿cuánto debería valer? Con el automático, el triple pone entre el 1,3 y el 3 %
     de los puntos y no da vela de más que se vea. [`[sala] subir_vale` (por cuánto se multiplica
     lo de arriba) = 1.0 de serie, o sea nada; con los dos accesos de jugar, 3; admite hasta 5]
175. El aro ámbar de la entrada de la ESCALINATA (la escalera del centro), ¿lo dejamos, o lo
     quitamos y subir queda como premio de cuando sale? Fijaos al jugar en si os hace tirar ahí y
     perder la bola (con el automático no se ve que fallarla cueste bolas de más, pero él no
     apunta). El aro no se puede apagar por separado. [ámbar, late cada 2 s; no sale con una
     mejora ofrecida ni con la campana lista]
176. Subir da solo puntos. ¿Debería dar algo más (cargar la campana, por ejemplo)? Es opinión.
     [solo puntos; más habría que programarlo]
177. ¿Se entiende por qué unas veces arriba vale triple y otras no, o parece un fallo? Si no
     llegasteis a subir por la ESCALINATA, decidlo. [solo lo enciende subir por la ESCALINATA, no
     el lanzamiento; se apaga al bajar, al perder la bola o al salir otra. El automático lo tiene
     encendido un 5 % del tiempo que pasa arriba]
178. Al completar la ESCALINATA suena lo mismo que cuando se prende la vela, pero más agudo.
     ¿Vale, o se confunde con la vela prendiéndose? [fijo del programa]
179. «ARRIBA VALE TRIPLE», encima del número del repique: ¿se entiende que habla del piso de
     arriba? [así; la otra frase posible es «AQUÍ ARRIBA VALE TRIPLE»]

*Lo que se lee:*

180. Con las pistas de las primeras noches, ¿se entiende el juego? [`[ayuda] pistas_guia` (las
     pistas nuevas) = `false` de serie; son once]
181. ¿Las pistas vuelven cada noche hasta que acabéis tres, o cada una solo la primera vez? Con
     los dos accesos de jugar salen todas las noches: decid si molesta que se repitan.
     (a) cada noche [lo que hay: `[ayuda] pistas_noches` (en cuántas noches salen) = 3; con los
     accesos, 99: siempre]; (b) solo la primera vez de cada persona [no hecho: habría que
     guardarlo].
182. ¿Da tiempo a leer las pistas con la bola en juego? [de 2 a 3,4 s en pantalla y 7 s desde
     que sale una hasta la siguiente; fijo del programa]
183. Con los accesos, la mejora de los braseros dice «SIN TOCAR PALA, CADA BRASERO +100» (antes,
     «CADA BRASERO SEGUIDO VALE 100 MÁS»). ¿Se entiende que tocar la pala corta la cuenta? [la
     frase nueva va con `[ayuda] mas_claro` (frases, luces y letras más claras), apagada de serie]
184. Al perder la bola caben en un renglón la causa o lo que se pierde, no las dos. ¿Qué
     preferís? Con los accesos leéis la (b). (a) «BOLA PERDIDA: SE VA LA MITAD» [la de antes: sale
     con `derrame_visible` (se ve caer lo que se pierde) y sin `mas_claro`; de serie no sale
     ninguna]; (b) «PIERDES MEDIO REPIQUE» [con `derrame_visible = true` y `mas_claro = true`];
     (c) las dos cosas en dos renglones [no hecho].
185. Con los accesos se lee «MISIÓN · LLEVAS 1 DE 3»: ¿ya no se confunde con el número de la
     misión? [con el libro (misiones y cera) encendido y sin `mas_claro` dice «MISIÓN · 1 DE 3»;
     de serie no hay misiones]

*Lo que se ve:*

186. Al coger la VELA, las lápidas y los escudos se encienden en lila. ¿Habéis encontrado los
     escudos? Si al cogerla había otra mejora ofrecida, las luces no salen: decidlo. [`[ayuda]
     mas_claro = false` de serie: sin luces]
187. Las frases que salen en el suelo junto a las LÁPIDAS y el CORO, ¿se leen mejor, sin
     taparse una a otra? (Antes salían casi una encima de otra.) [con `letrero = 2` y
     `mas_claro = false`, donde siempre; de serie no salen]

*Para probar:*

188. ¿Por dónde preferís empezar: con todo despierto, o ganando la cera desde donde la tengáis?
     Contestadla después de haber probado los dos. [`JUGAR_CON_TODO_DESPIERTO.bat` (25 de cera
     prestada) / `JUGAR_LO_NUEVO.bat` (la vuestra); `[libro] cera_prestada` (cera de más, que no
     se guarda) = 0 de serie]

*Las que salieron al construirlo:*

189. Los despertares (lo que la cera despierta) son cuatro: campana medio llena, un ánima,
     primera campanada doble y 10 s por hora. ¿Estos, u otros (empezar con una mejora puesta, que
     quepan cinco mejoras)? [estos cuatro; lo que da cada uno está fijo en el programa; con cuánta
     cera llega cada uno sí se puede cambiar: las líneas de la 171]
190. El letrero del principio dice solo lo que más cera pide. ¿Que diga todo lo despierto?
     [solo eso; lo demás, en la pausa si cabe]
191. ¿Sobra o falta alguna pista? [once]
192. ¿Hace falta un aviso escrito cuando queda poca vela? Fijaos alguna noche en el final, con la
     vela muy baja. [no hay: la sala se va oscureciendo desde 45 s y por debajo de 20 s suena un
     latido cada 5 s]
193. Cuando la pista nombra la ESCALINATA, ¿sabéis cuál es? [la frase no la señala; a la vez
     hay un aro ámbar en su entrada, pero a la vista hay más de un aro]
194. Las luces lila de la VELA, ¿bastan 6 segundos? [6 s; fijo del programa]
195. Las letras en las luces de junto a la vela (B braseros, V vela, L lápidas, C cuenco,
     F fuelle, P pabilo, T tres golpes), ¿ayudan a saber qué mejoras lleváis? [`mas_claro =
     false` de serie: luces sin letra]
196. Con el ÁBSIDE encendido sale un aro en la entrada del ALTAR (el raíl de arriba), pegado al
     círculo de la campana del piso de arriba. Los dos son dorados y redondos. ¿Se confunden?
     [los dos así]
197. La campana medio llena invita a tocarla pronto y la primera campanada doble, a esperar.
     ¿Os molesta que tiren cada una para un lado? [las dos a la vez desde 12 de cera]
198. En la portada, «TE FALTAN N DE CERA PARA: …» va del mismo color que las misiones. ¿La
     veis? Se mira con `JUGAR_LO_NUEVO.bat` (con todo despierto no sale). [mismo color]

## Lo medido antes de que juguéis

Sin manos, con dos jugadores automáticos (un bueno y un torpe). **Son programas,
no personas: lo que diga jugar manda sobre todo esto.** «Antes» son los números del
7-dic; «hoy», con el ALTAR tocando y pagando 1500 y la ESCALINATA sin tocar. El
bueno, 30 noches; el torpe, 10 (con tan pocas, el torpe baila: con 20 noches del
7-dic salía 8,4 min).

| | Bueno, antes | Bueno, hoy | Torpe, antes | Torpe, hoy |
|---|---|---|---|---|
| La campana toca cada | 35,9 s | 27,6 s | 34,7 s | 32,2 s |
| Dura la noche (mediana) | 12,9 min | 14,7 min | 7,3 min | 8,8 min |
| Horas cumplidas (mediana) | 3 | 4 | 1 | 2 |
| Ve el alba | 13 % | 97 % | 0 % | 0 % |
| Quién da más toques | GALERÍA, 46 % | ALTAR, 40 % | — | — |
| Bolas perdidas por minuto | 2 | 2 | 5 | 5 |

- **La hora se queda en 180 s** (`animas_por_hora`): Daniel dijo que el tiempo no le
  parece ni mucho ni poco.
- **Con el ALTAR tocando, el bueno ve el alba casi siempre** (97 %; antes 13 %). El
  objetivo del 7-dic era que la viera un 20 % como mucho. Quitar la ESCALINATA casi
  no cambia nada: daba el 1 o el 2 % de los toques.
- **Un toque cada 15–30 s** era lo que se buscaba: el bueno entra (27,6 s), el
  torpe no (32,2 s). Se buscaba también que ningún raíl diera más del 40 % de los
  toques: la GALERÍA baja al 18 %, pero el ALTAR da el 40 %, justo en el tope.
- La columna de las **seis bolas de Daniel** del 7-dic (7 min la noche, 1 hora,
  nunca alba, un toque cada 39 s) **no se ha vuelto a calcular** con el ALTAR
  tocando. Sale de 6 bolas y 68 segundos: es una pista, no una medida.
- **Cómo la juega una persona** sigue sin saberse: no hay ni una noche de la demo
  jugada a mano con lo nuevo.
- Los tres números que se cambiaron el 7-dic respecto a los de partida siguen: `subida`
  (de 1.5 a 1.35) y los dos cortes del tamaño de las campanadas (de 8 y 20 a 17 y
  31). El detalle del 7-dic, con sus tablas, está fuera de la carpeta del juego, en
  `C:\dev\cascabel-rumbo\una_noche\calibracion\calibracion.txt`; el de esta noche,
  en `C:\dev\cascabel-rumbo\noche_11dic\paso0\medida\`.

**Si se os hace fácil, ¿qué número tocar?** (17-dic. **No se ha cambiado ningún número
del juego**: es información. Misma sonda y mismos jugadores automáticos que arriba,
con las mismas semillas; cada fila cambia UNA sola línea de `numeros.cfg` y deja lo
demás de serie. Detalle en `C:\dev\cascabel-rumbo\tarde_17dic\dificultad\RESULTADOS.md`,
en su apartado «Lo medido por la noche». La tabla la saca, sin abrir Godot,
`python -X utf8 C:\dev\cascabel-rumbo\tarde_17dic\cierre\tabla_dificultad.py`; se
leyó la del 17-dic con la medida ya terminada.) «Entre» es el margen del 95 %: con
tan pocas noches, el porcentaje de verdad puede estar en cualquier punto de ese
tramo.

| Lo que se cambia | Noches del bueno | El bueno ve el alba | Entre | Su noche dura | El torpe: noche · horas · noches sin ninguna hora |
|---|---|---|---|---|---|
| Nada (de serie: `animas_por_hora = 180`, `subida = 1.35`, el ALTAR paga 1500) | 30 | **29 de 30** | 83–100 % | 14,7 min | 8,8 min · 2 · 0 de 10 |
| `animas_por_hora = 300` | 24 | **16 de 24** | 45–84 % | 20,1 min | 9,5 min · 1 · 2 de 10 |
| `animas_por_hora = 360` | 12 | **6 de 12** | 21–79 % | 22,8 min | sin medir |
| `subida = 1.45` | 24 | **15 de 24** | 41–81 % | 13,4 min | 8,4 min · 2 · 0 de 10 |
| `subida = 1.47` | 24 | **10 de 24** | 22–63 % | 12,9 min | 8,4 min · 2 · 0 de 10 |
| `subida = 1.5` | 24 | **3 de 24** | 3–32 % | 12,6 min | sin medir |
| `[pagan] altar = 750` (el ALTAR paga la mitad) | 12 | **10 de 12** | 52–98 % | 14,7 min | 8,0 min · 1,5 · 0 de 10 |
| `[carga] altar = 0.5` (el ALTAR carga la campana la mitad) | 12 | **10 de 12** | 52–98 % | 14,3 min | sin medir |
| `precio_hora_1 = 210` | 12 | **8 de 12** | 35–90 % | 14,2 min | sin medir |

- **Si se quiere más difícil, el número que lo mueve es `subida`** (apartado
  `[horas]`), **no `animas_por_hora`**. Con `subida = 1.45` el bueno ve el alba 15 noches de 24, con
  1.47 solo 10 y con 1.5 solo 3, y la noche dura casi lo mismo (de 13,4 a 12,6 min).
  Al torpe no le cambia (medido con 1.45 y 1.47). «Una noche de cada dos» queda entre
  1.45 y 1.47; «una de cada cinco» queda entre 1.47 y 1.5, más cerca de 1.5 (3 de 24
  es una de cada ocho). **1.48 y 1.49 no están medidos.** El comentario de `subida`
  en `numeros.cfg` dice lo mismo (1.45, 1.47 y 1.5).
- **Por qué no `animas_por_hora`**: subirlo no llega a una de cada cinco (con 300, el
  bueno ve el alba 16 de 24; con 360, 6 de 12, las mismas noches que con 300) y lo que
  hace es **alargar la noche** (de 15 a 20 y 23 minutos). Y **al torpe le hace daño**:
  con 300, 2 de sus 10 noches acaban sin cumplir ni una hora (de serie, ninguna). La
  explicación más probable (razonada con las reglas, no medida aparte): si cada hora
  pide más, el precio del repique tarda más en subir, la vela gana
  más segundos y la noche se alarga a la par. Lo que decide si se llega al alba es si,
  a los precios de las horas 3 y 4, la campana da más vela de la que se quema, y eso
  lo mueve `subida` (o `precio_hora_1`).
- **El bloque de noches pesa**: con 1.47, 3 de 12 en las noches 0 a 11 y 7 de 12 en
  las 12 a 23; con 1.5, 0 de 12 y 3 de 12. Por eso las filas de 24 noches usan las
  mismas en todas.
- **Tocar el ALTAR casi no mueve el alba**: pagando la mitad, o cargando la campana la
  mitad, el bueno la ve 10 de 12 noches. Con el ALTAR pagando la mitad, el torpe baja
  un poco (1,5 horas de mediana en vez de 2).
- **`precio_hora_1 = 210`** (en vez de 180): 8 de 12, y la noche dura lo mismo. En esas
  mismas 12 noches (de la 0 a la 11), `subida = 1.45` también da 8 de 12; con tan pocas
  noches no se puede decir cuál de los dos mueve más el alba.
- **Lo que esta medida NO dice.** (1) El jugador automático **no es una persona**: no
  apunta (el ALTAR casi no se puede apuntar a mano y el bueno saca de él 4 de cada 10
  toques), no aprende de una noche a otra y no se cansa; una persona puede quedar muy
  por encima o muy por debajo. (2) **Con 12 o 24 noches los porcentajes bailan**: «15 de
  24» puede ser de verdad entre el 41 % y el 81 % (la columna «Entre»). (3) **Sigue sin
  medir**: el torpe con 360, con 1.5, con el ALTAR cargando la mitad y con
  `precio_hora_1 = 210`; los valores entre 1.47 y 1.5; y **ninguna noche jugada a mano
  con los números de hoy**.

**¿Se puede apuntar?** (11-dic por la mañana, con la bola parada en la pala.
Es un jugador de programa con el error de tiempo de una persona, no una persona;
detalle en `C:\dev\cascabel-rumbo\manana_11dic\apuntar\RESULTADOS.md`):

- **Abajo, sí, y se puede elegir**: desde la pala izquierda, darle a una LÁPIDA
  (88–97 % de las veces); desde la derecha, el CORO (59–64 %) o la CATACUMBA
  (53–60 %), cada uno con su momento.
- **Arriba, en el ÁBSIDE, casi solo se apuntan los INCENSARIOS** (99–100 %).
- **El ALTAR casi no**: desde la izquierda, 17–21 %; desde la derecha, desde donde
  la bola se para de verdad, falla siempre. Solo con la bola puesta a mano en la
  mitad de fuera de la pala derecha sale el 68–84 %, y ahí no suele pararse.
- Uno de cada siete tiros al CORO acaba en la boca de la ESCALINATA.

**La campana grande, de cuatro maneras, en fotos** (11-dic por la mañana;
detalle en `C:\dev\cascabel-rumbo\manana_11dic\examen2\RESULTADO.md`, ya
comprobado a la contra). Los lectores son **programas, no personas**: 16, cuatro
por manera, y cada uno vio una sola manera, en fotos fijas. Cuántos creen que el
disco del suelo es la campana (y entre paréntesis, contando también a quien lo
dice como suposición): **A, entera, 0 de 4 (1)**; **B, apagada, 1 de 4 (1)**;
**C, fuera, 2 de 4 (3)**; **D, fuera y con «CAMPANA» escrito, 3 de 4 (3)**. Sin
la campana, 5 de 8 (6); con ella, 1 de 8 (2). **Esa diferencia no es firme**:
aunque diera igual la manera, saldría por suerte unas 12 o 13 veces de cada 100.
La palabra escrita ayuda poco: los cuatro de D la ven, pero solo uno la usa para
señalar el disco. Y **ninguna manera quita las ganas de darle con la bola a
algo**: a los cuatro que se les dijo «la campana está lista», los cuatro le
darían (a la campana en A y B; al disco o al mosaico del suelo en C y D).

**El disco, medido en dos noches sin manos** (84.002 fotogramas, a 1920×1080, con la
bola de un jugador automático): el disco de la nave mide unos 290 × 225 px en
pantalla y está entero a la vista el 97 % del tiempo que se ve; el del ÁBSIDE, 214
× 180 px. La bola lo tapa como mucho un 4 % (nave) o un 7 % (ábside), y las palas
algo menos. La bola está encima del disco el 2,5 % del tiempo en la nave y el 6,2 %
en el ÁBSIDE, en ráfagas de unos 0,08 s. En ningún estado sale negro. Tiempo en
cada estado: cargando 48 %, lista 20 %, vacía 12 %, rescoldo 12 %. **Después de los
arreglos**: lista ya no se quema (el 15 % del disco a plena luz, antes el 96 %), y
la bola encima se distingue casi igual que sin disco (de −4 % a 0 % de media; lo
peor, −9 %; antes llegaba a −80 %). Esa última cifra es con la bola parada: una
bola real cruza el disco en unos cinco fotogramas. **Coste**: el disco no se nota
en milisegundos por fotograma (queda por debajo del ruido); las flechas con
material propio, de 0,1 a 0,2 ms.

**El sonido de la mesa, medido en una noche de 10 minutos sin manos** (con el
jugador automático y las mismas semillas; lo del pico está **calculado**, sumando los
`.wav`, sin la compresión del juego: **no oído**):

- **Sonidos por minuto:** 201 (el 7-dic, 211). Los que más: la pala (42,5), los
  incensarios (33,6), entrar en un raíl (13), los braseros (7), los postes (5,1) y
  el torno (5).
- **Lo que el tope se salta:** 200 golpes en los 10 minutos: 184 incensarios, 11
  braseros, 3 de los bancos y 2 de la pala. Sin la regla de la décima de segundo
  (`tope_rafaga = 0`) serían 192: casi todo lo quita la regla de las 70 milésimas.
- **El peor segundo** pasa de 40 sonidos (37 de bumpers) a 14.
- **El pico de la mezcla** (en dBFS, decibelios contra el máximo que cabe) pasa de
  +3,85, en un racimo de bumpers del 7-dic (26 o 27 décimas de segundo por encima
  de 0), a +0,33 en **una sola décima**, con tope y sin él. Ese resto **es el
  sonido de la hora** (el de siempre, el del 7-dic, a +1 dB) junto con el tintín, la soga y un raíl; en
  esa misma décima el 7-dic daba +1,44. Sin la hora, el pico es −1,52, y la mesa
  nueva sola llega a −4,93. No se ha bajado ningún nivel.

### Lo medido el 22-dic (misiones y mejoras nuevas)

**Son programas, no personas.** 18 noches del que juega mal y 12 del que juega bien (las
mismas bolas en todas las filas), más una noche sin tocar las palas y vuestras cuatro
noches de verdad. **Son pocas:** un «3 de cada 10» del que juega mal puede ser entre 1 y
5; las comparaciones entre filas son más de fiar que cada número suelto. Los automáticos
**no apuntan** a los sitios ni a las misiones: quien vaya a por algo lo cogerá más. La
medida de las mejoras es de la madrugada del 23-dic; lo arreglado después no está en ella.

**Las misiones** (noches de cada diez en que se cumple cada una; «mal / bien», las tres
mejoras de antes encendidas):

| Misión | Normal | Versión fácil | Con las siete |
|---|---|---|---|
| 3 campanadas en medio minuto | 2,8 / 9,2 | 9,4 / 10 | 4,4 / 9,2 |
| 3 filas en 40 s | 3,3 / 8,3 | 6,7 / 10 | 3,3 / 8,3 |
| 3 campanadas sin perder la bola | 0,6 / 9,2 | 6,7 / 10 | 0,6 / 10 |
| 1 hora antes de 3 minutos | 2,8 / 10 | 6,1 / 10 | 2,8 / 10 |
| 16 raíles en un minuto | 2,2 / 9,2 | 7,2 / 10 | 2,2 / 9,2 |
| 12 braseros | 4,4 / 6,7 | 7,2 / 8,3 | 5,0 / 6,7 |
| 3 horas | 3,9 / 10 | 8,9 / 10 | 5,0 / 10 |

- **Sin tocar las palas no se cumple ninguna** misión ni se coge nada.
- La primera noche de alguien nuevo cobra alguna misión 8 de 18 (mal; hacia el minuto 4) y
  12 de 12 (bien; hacia el minuto 2:30).
- Las misiones de salida se eligieron así porque las primeras que se probaron (4
  campanadas en minuto y medio, coger 2 mejoras) se cumplían casi siempre, jugara quien
  jugara.

**Las mejoras nuevas, cada una sola** (llevada desde el primer segundo; minutos de la noche
del medio y horas de media):

| | Mal | Bien |
|---|---|---|
| Ninguna | 8,8 min · 1,7 | 14,8 min · 4,0 |
| Las tres de antes, con sus ofertas | 10,2 · 2,3 | 18,2 · 4,9 |
| CUENCO | 9,1 · 1,9 | 16,0 · 4,8 |
| PABILO | 9,6 · 1,9 | 16,8 · 4,5 |
| TRES GOLPES | 11,4 · 3,1 | 17,1 · 5,9 |
| FUELLE | 9,7 · 2,1 | 15,4 · 4,5 |

- **TRES GOLPES es la más fuerte con diferencia** (ella sola, más horas que las tres de antes
  juntas, aunque va con ventaja: está puesta desde el principio). Ninguna desboca la noche.
- El fuelle hace sonar la campana más a menudo (cada 24 s en vez de 32 al que juega mal)
  pero más floja. El pabilo guarda unos 40 s de vela por noche al que juega mal y 75 al que
  juega bien.
- Con las siete encendidas y sin libro, TRES GOLPES casi no sale (menos de 1 noche de cada
  10 al que juega mal) y al que juega bien casi nunca le toca el CUENCO. En los tres primeros
  minutos, casi nadie coge una de las nuevas.
- **La cera viene casi toda de las horas** (las misiones, una décima parte). La primera
  noche: unas 5 de cera el que juega mal y 18 el que juega bien.
- **Vela más corta** (medido sin cambiar nada): con 100 s de salida y 140 de tope se ve el
  fondo de la vela antes sin que nadie se quede sin su primera hora (pregunta 90).

El detalle, en `C:\dev\cascabel-rumbo\sigue_22dic\b2\INFORME.md` (misiones) y
`sigue_22dic\med\INFORME.md` (mejoras).

## Lo que se ha comprobado sin manos

**Lo del 23-dic:**

- **Las comprobaciones sobre lo que se entrega**, todas a 0 fallos: reglas 800.921, sonido 474,
  escena 1.092, batería 647 de 647, disco 146, bocas 160, libro 506, vista 756, velas 79 y
  nuevas 170. (Después solo han cambiado los accesos y este manual.)
- **Con todo lo nuevo apagado, igual que el 22-dic:** fotos, piezas de la escena, textos,
  sonidos, grabaciones (salvo los renglones de más de la cabecera) y reglas.
- **Noches grabadas y vueltas a jugar** desde su grabación, con lo nuevo encendido: salen sin
  diferencias.
- **Los accesos:** el lector de los números da por buena la copia que prepara cada uno, y el de
  todo despierto es el otro más la cera prestada. Con una línea mal escrita, el acceso lo dice
  y no abre.
- **Examen con fotos** (cuatro lectores automáticos; no han jugado). No supieron cómo se sube,
  cuál es la ESCALINATA ni por qué arriba unas veces vale triple y otras no, y echaron en
  falta un aviso de vela baja. Algunos textos se cambiaron después; lo demás va en las
  preguntas.

**Lo del 22-dic (apagado; lo de antes sigue debajo):**

- **Las comprobaciones sobre lo que se entrega** (23-dic, de 06:21 a 06:33), todas a 0
  fallos. Cuántas son cada una: reglas 800.651, sonido 474, escena 765, batería 647 de 647,
  disco 146, bocas 160, libro 451, vista 408, velas 79 y nuevas 121.
- **Cuatro comprobaciones nuevas:** *libro* mira las misiones, la cera, lo que queda entre
  noches y el fichero de las misiones mal escrito; *vista*, los letreros del suelo, lo que
  «se nota» y las chispas; *velas*, que las velas de la cera se ven en su sitio y sin tapar
  nada; *nuevas*, el cuenco, el pabilo, los tres golpes, el fuelle y las fichas.
- **Con todo apagado, igual que antes:**

  - **De serie** (todo lo nuevo apagado, que es como viene): igual que el juego del 18-dic
    en todo lo que se ha comparado. Lo que se graba (3 grabaciones, 1.167 renglones, uno a
    uno), lo que se ve (57 fotos de 1920×1080; lo más que cambia un punto es 3 de 255, que
    es lo que ya cambia de una pasada a otra del mismo código), las 648 piezas de la escena
    y sus valores, los textos, lo que se manda sonar (786 avisos: cuál, cuándo, tono y
    volumen), los 70 ficheros de sonido que se cargan y 300 noches de reglas al azar.
  - **Con `encendidas = true` y nada más** (como lo tiene Daniel): se juega, se graba, se
    lee y suena igual (1.176 renglones grabados, los mismos 786 avisos, 300 noches al
    azar). **Se ve distinto en tres detalles**, y son tres arreglos de dibujo que van sin
    línea en `numeros.cfg`: las luces verdes de los huecos de lápida ya no siguen encendidas
    medio segundo después de tirar la tercera; en la pausa, las luces de las mejoras y la
    gota de cera se quedan quietas (antes latían y la gota seguía subiendo); y si se deja la
    noche con la gota a medio subir, ya no sigue subiendo en la portada. La comparación
    saca 32 renglones distintos y los 32 son de esos tres arreglos: nuevo, ninguno.
  - Las cuentas fijas de las reglas (120.651, 0 fallos) y vuestras cuatro noches de verdad
    repetidas dan lo mismo en los dos casos.
  - Medido sobre el mismo código que se entrega (23-dic, de 06:22 a 06:29). La comparación
    se vio fallar antes rompiendo una copia a propósito: siete cambios pequeños a la vez (una
    letra de la pausa, un sonido de más, el disco un 7 % más oscuro…) y los cantó todos.
  - Lo que no mira: el sonido que sale de verdad por los altavoces (se compara lo que se
    manda sonar), lo que pasa entre foto y foto, y los tiempos. El detalle está en
    `C:\dev\cascabel-rumbo\sigue_22dic\apagado\INFORME.md`.

- **El examen con fotos** (lectores que no son personas, que no saben nada del juego):

  - **El primero** (27 fotos, tres lectores): qué hace cada mejora lo acertaron los tres en
    las siete, con la frase delante (el 18-dic, ninguno en tres de ellas). Lo que no se
    entendía: qué es el repique (ninguno seguro), qué se pierde con la bola (ninguno),
    «VELA LLENA» (los tres, al revés), «triple de qué» en TRES GOLPES, cómo se encienden
    las ánimas, para qué sirve la cera, el soplo del FUELLE, dónde están los escudos, las
    frases amontonadas del suelo y dos pares de colores que se confunden. Lo que era texto
    nuevo se cambió esa misma noche; lo demás son las preguntas 145 a 161.
  - **El segundo** (7 fotos de los textos cambiados, otros tres lectores): los nueve textos
    van a mejor y ninguno se entendió al revés. El repique en la pausa, de ninguno a los
    tres seguros; «NO CABE MÁS VELA», los tres (ya nadie lo lee al revés); el premio de
    cada misión y «las enciende la campana», los tres seguros. Quedaron dos: «BOLA PERDIDA:
    −5.561» encima de un «5.561» (nadie supo cuánto quedaba) y «LA VELA NO ARDE» (sola
    suena a «se ha apagado»). Se cambiaron después por «BOLA PERDIDA: SE VA LA MITAD» y
    «NO SE GASTA VELA». Lo demás que dudaron son las preguntas 153, 156 y 162 a 165.
  - **El tercero** (3 fotos: esos dos letreros y la pausa; otros tres lectores, una foto
    detrás de otra): «NO SE GASTA VELA», vista sola, la entienden los tres y seguros (el
    tiempo se para y es bueno; ya nadie lee «se ha apagado»); el porqué no lo sabe ninguno
    seguro hasta ver la pausa. «BOLA PERDIDA: SE VA LA MITAD»: los tres saben que se va la
    mitad del repique (antes, ninguno), pero del número de debajo no está seguro nadie. La
    frase de la pausa, los tres seguros.
  - **El cuarto** (una sola foto y ocho lectores: cuatro con «SE VA LA MITAD» y cuatro con
    «QUEDA LA MITAD», con las mismas preguntas y sin darles a elegir): iguales. Con los dos
    letreros, los cuatro aciertan cuánto había antes y cuánto queda, y con los dos lo dicen
    dudando. «QUEDA» quita parte de una duda (si el número es de antes o de después) y trae
    otra (dos piensan que la mitad podría ser de las bolas). Se queda «SE VA LA MITAD». Lo
    que preguntan los ocho es «la mitad de qué». Son las preguntas 155, 157, 166 y 167.
  - Para lo que valen: son fotos quietas y sin prisa (jugando, los letreros de encima del
    repique duran 3 s, y el número se ve bajar), los lectores se parecen mucho entre sí, y
    no sustituyen a que lo juguéis. Los resultados enteros están en
    `C:\dev\cascabel-rumbo\sigue_22dic\examen\RESULTADO.md`, y lo mismo en las carpetas
    `examen2`, `examen3` y `examen4`.

- Cada regla nueva tiene su comprobación, y las comprobaciones nuevas se vieron fallar
  rompiendo el juego a propósito en copias aparte, salvo unas pocas que se dicen en los
  informes. Se repasó todo a la contra tres veces: 43 pegas confirmadas en la primera
  vuelta, 9 en la segunda (dos de ellas a medias) y 2 leves en la tercera. Todas están
  arregladas, cada una con su comprobación. Y una cuarta vez, sobre los últimos textos: diez
  pegas, ninguna grave. Tres eran del juego: la pausa llena quitaba más de lo que hacía
  falta y «el número grande» no lo es con el panel plano (arregladas las dos), y un letrero
  que puede irse de golpe (se deja: está abajo, en «Lo que se deja como está»). Seis eran
  de las comprobaciones (casos que faltaban o que no podían fallar: puestos, y vistos fallar
  rompiendo el juego en una copia) y una de este manual. Y una quinta, corta, sobre esos
  arreglos: nada en el juego. Faltaba una comprobación (de las cuatro cosas que la pausa
  puede quitar, una no salía en ningún caso) y se puso, junto con otra nueva que mira la
  pausa con las siete misiones de serie; las dos se vieron fallar en una copia rota a
  propósito.
- Vuestras cuatro noches de verdad, repetidas con las reglas nuevas: una diferencia, y es de
  antes de esta tanda (la noche del 7-dic de las 21:52 se apaga 17 s antes al repetirla; ya
  pasaba con el código del 18-dic, causa sin cerrar).

**Lo de las mejoras, 18-dic (apagadas; lo de antes sigue debajo):**

- **Las seis comprobaciones**, sobre lo que se entrega (18-dic, de 12:01 a 12:15), con
  0 fallos: reglas 800.439, sonido 375, escena 512, batería 647 de 647, disco 146 y
  bocas 160.
- **Apagadas, la noche es la de siempre.** Comparada con lo que se grabó anoche con
  el código de antes: una noche de 10 minutos sin manos (2.013 sonidos y 11.092
  cambios de volumen o tono, iguales uno por uno), 16 noches enteras de los jugadores
  automáticos (las 16 iguales, 26 datos por noche), los 6.718 sucesos de la noche
  grabada y las tres noches grabadas de anoche repetidas con las reglas nuevas (0
  diferencias). 28 ficheros de números con `[mejoras]` tocado: los 26 mal escritos se
  rechazan, con el aviso y la línea, y los dos válidos se aceptan. Lo hizo un revisor
  aparte sobre el primer punto de control
  (`C:\dev\cascabel-rumbo\mejoras_18dic\revision\apagado\`). Después de los arreglos,
  quien coordina repitió la comparación con el código del juego que se entrega: la
  noche sin manos (14.970 líneas de sonido, iguales), las 16 noches (iguales salvo la
  huella), una sesión entera a teclazos (40.302 fotogramas; 14.374 de 14.374 líneas de
  sonido, y en las grabaciones solo cambian los nueve renglones de los números de las
  mejoras y la línea de la huella; la comparación deja aparte, además, la línea del azar
  del sonido del primer fotograma) y la noche grabada de anoche repetida (0
  diferencias). Salidas:
  `C:\dev\cascabel-rumbo\mejoras_18dic\cierre\tras_foto2.txt` y `final.txt`.
- **Encendidas**, otro revisor: dos noches seguidas en la escena de verdad con el
  jugador automático, 0 errores, 6 ofertas y 5 mejoras apuntadas en la grabación; el
  número de piezas en pantalla no crece de una noche a otra y la noche siguiente
  empieza sin heredar nada. Esta revisión fue antes de los últimos arreglos. **Después
  de los arreglos**: otras cuatro noches en la escena de verdad (dos con los números de
  serie y dos con la vela en 2D), cortadas a los 5 minutos: 0 errores, las mismas 664
  piezas en pantalla en todas las tomas, y cada noche acaba sin oferta abierta. Y las
  tres grabaciones encendidas (seis noches), repetidas con las reglas solas, que ahora
  comparan también las ofertas y las mejoras: 0 diferencias (6 ofertas y 5 mejoras en
  cada una). Esa comparación se vio fallar con el código roto a propósito (un sitio que
  da otra mejora): 57 diferencias.
- **Los jugadores automáticos con las mejoras encendidas** (16 noches): en «Lo que
  cambió el 18-dic», «Lo que dicen las medidas».
- **Los arreglos de después de esa revisión** llevan comprobaciones nuevas en las
  reglas y en la escena. Se vieron fallar con el código de antes los tres de las
  reglas (la cuenta de braseros al coger la mejora, la gota con la vela llena, el fin
  de la noche con una oferta abierta) y, en la escena de verdad, el de las luces que se
  quedaban detrás del cartel del final (4 luces con el código de antes; ninguna con el
  de ahora, con el cartel ya puesto). Justo al acabar la noche sí se ve todavía, a
  veces, un sitio: el programa que vigila la escena lo vio en dos de las cuatro noches
  de arriba. Para saber cuánto dura se contó fotograma a fotograma en otras tres noches
  (acaban por el tope de tiempo del jugador automático; 0 errores): en la que acabó con
  una oferta abierta, un sitio siguió a la vista un fotograma (lo que tarda el dibujo
  en ponerse al día) y ninguno de los 54 siguientes. Con el código roto a propósito se vieron fallar «otra noche no hereda»,
  «apagarlas entre dos noches deja la noche de siempre» y «encenderlas entre dos noches
  funciona»; y en la escena, otras seis de sus doce comprobaciones nuevas (los
  renglones de la grabación, que otra noche no herede, que al apagarlas no queden ni
  mejoras ni luces). **La comprobación de «apagadas = lo de antes»** de las reglas
  compara ahora con una referencia sacada del código de antes de las mejoras (240
  noches de 400 sucesos; el código de ahora, apagado, da exactamente lo mismo), y se
  vio fallar con tres roturas a propósito de lo que es común a jugar con y sin mejoras
  (un golpe que paga de más, una bola perdida que quema de más y un toque que cuenta de
  más). **La cuenta de lápidas
  tumbadas de las reglas, contra la mesa de verdad**: 149 golpes mirados en 4 noches,
  0 desajustes (solo se separa durante el medio segundo que tarda la fila en
  levantarse).
- **Apuntar y el examen con fotos**: en «Lo que cambió el 18-dic», con lo que miden
  y sus pegas (un programa, no una mano).

**Lo de la tarde del 17-dic (lo de antes sigue debajo):**

- **Las seis comprobaciones, con 0 fallos, tras añadir las siete líneas y arreglar lo
  que encontró la revisión**: reglas 800.357, sonido 375, escena 500, batería 647 de
  647, disco 109 y bocas 160. Las lanzó el agente de los arreglos de 22:34 a 22:42
  (salidas en `C:\dev\cascabel-rumbo\tarde_17dic\arreglos\seis\`); la escena y la batería
  sacan además su «1 con ERROR» de siempre, a propósito. Se volvieron a lanzar aparte
  de 22:46 a 22:56, ya con todos los arreglos, y otra vez al final, de 23:50 a 23:57,
  sobre lo que se entrega (con el manual escrito y los últimos comentarios del código
  en su sitio): las dos veces, las mismas cuentas con 0 fallos
  (`C:\dev\cascabel-rumbo\tarde_17dic\cierre\seis_punto2.txt` y
  `C:\dev\cascabel-rumbo\tarde_17dic\cierre\seis_punto3.txt`). Cuánto crecieron: reglas
  +33 sobre las 800.324 de la mañana, sonido +57 (de 318) y escena +25 (de 475).
- **Con todo de serie, lo nuevo suena y juega igual que lo subido.** Se comprobó el
  17-dic, primero con la copia tal como estaba antes de los arreglos de la
  revisión (que solo tocan avisos, comentarios y pruebas):
  una **noche de 10 minutos sin manos**, con las mismas semillas, comparada línea a
  línea (14.971 líneas cada una): los 2.013 sonidos, los 11.092 cambios de volumen,
  tono y flujo de cada reproductor, las 6 llamadas y la partida de cada segundo (601
  líneas) **salen iguales**, y las 14.970 líneas sin la del azar del fotograma 1
  (que baila entre dos lanzadas del mismo código) también. Y **16 noches enteras**
  (6 del jugador bueno y 10 del torpe) con las mismas semillas: **iguales campo a
  campo** (26 campos por noche), salvo la huella (de `4bcd0393` a `84940653`).
  Se repitió todo ya con los arreglos puestos (la noche de 10 minutos y las 16
  noches, acabado a las 23:20) y otra vez al final, sobre lo que se entrega (acabado
  a las 00:15 del 18-dic): las dos veces salió lo mismo, «RESULTADO: TODO IGUAL»
  (`C:\dev\cascabel-rumbo\tarde_17dic\cierre\cadena_a_punto2.txt` y
  `C:\dev\cascabel-rumbo\tarde_17dic\cierre\cadena_a_punto3.txt`).
- **Una sesión a teclazos de 11 minutos** (40.302 fotogramas): la misma lanzada dos
  veces en lo subido y una en lo nuevo, comparadas línea a línea. Pisa la portada al
  abrir, A y D desde el primer fotograma, una noche como DANIEL con las palas a
  ritmo fijo, la pausa y la vuelta, dejar la noche, ENTER en la portada, dos finales
  de vela con teclas durante la espera del cartel, ENTER para otra noche seguida,
  ESC a la portada, el alba con `alba_termina` en `false` y en `true`, 53 bolas
  perdidas, y una pasada con `cripta = false` y otra con `mesa_cripta = false`. Lo
  subido contra sí mismo da 0 diferencias (salvo el tono de un sonido en el
  fotograma 1, que se sortea antes de poder sembrar el azar). **Lo subido contra lo
  nuevo: las 14.374 líneas de lo que se ve y se oye, todas iguales.** Lo único
  distinto está en la cabecera de las grabaciones: además de la huella, cada una
  lleva **siete renglones más** (uno por línea nueva, por ejemplo
  `# n.sonido.agache_hora=0`): 42 líneas, de 7 por 6 grabaciones, con una sola causa.
  Por eso **no se puede decir que las grabaciones salen iguales salvo la huella**.
  Se repitió ya con los arreglos puestos (acabada a las 23:26) y otra vez al final,
  sobre lo que se entrega (acabada a las 00:21 del 18-dic): las dos veces, las 14.374 líneas iguales
  y los mismos siete renglones de más
  (`C:\dev\cascabel-rumbo\tarde_17dic\cierre\sesion_punto2.txt` y
  `C:\dev\cascabel-rumbo\tarde_17dic\cierre\sesion_punto3.txt`).
  Lo que esta sesión no pisa, abajo en «Lo que no está comprobado».
- **Lo repasaron tres revisores a la contra y un juez.** Uno miraba lo de serie (que
  no cambie nada), otro las opciones encendidas (que hagan lo que dicen) y otro las
  comprobaciones nuevas (que se pongan en rojo cuando algo se rompe). Encontraron
  **diez hallazgos, el juez los confirmó los diez y ninguno es grave**: tres medios
  (dos comprobaciones que no vigilaban lo que decían y una opción que pierde un
  sonido) y siete leves. Lo hecho con ellos:
  - Dos comprobaciones del sonido **leían líneas comentadas** del código: con la
    línea buena comentada seguían en verde. El juez lo repitió con tres roturas a la
    vez y las dos sondas dieron 375 y 491 comprobaciones con 0 fallos. Ya no leen los
    comentarios: con dos de esas roturas, 2 fallos.
  - Las tres sondas que se pueden lanzar con una copia rota del código (para ver que
    se ponen en rojo sin tocar el juego) paran en rojo, con «no sé qué sustituir»,
    si no entienden qué copia se les da (antes seguían sin avisar y probaban el juego
    de verdad). Visto en las tres.
  - La comprobación de las reglas mira ahora que el `numeros.cfg` de verdad trae las
    cinco de `[sonido]` en `false` (visto en rojo rompiéndolo).
  - **Nuevo bloque (28) de la sonda de la escena**: de serie la primera bola sale
    callada y la que sale tras perder una suena; de serie el aire sigue con el
    cartel del final, y con `aire_calla_al_final` suena, se funde con el cartel, a
    1,2 s ha callado y con ENTER vuelve. Visto en rojo con copias rotas (con
    imitaciones: ver «Lo que no está comprobado»).
  - El aviso de una línea que no se entiende (arriba, en «Lo que cambió el 17-dic»).
  - Una sospecha que el juez apuntó aparte, sin probarla y fuera de los diez
    hallazgos (que, si se rompiera la parte del código que decide si el aire calla con
    el cartel, la prueba del sonido seguiría en verde), **no era verdad**: con una
    copia rota justo ahí la prueba sale en rojo (375 comprobaciones, 1 fallo).
  - Quedan tres como preguntas (50, 51 y 52) y uno como nota: el aviso más largo del
    fichero de números ocupa 464 de los 528 px que caben en el cartel (antes, 445).
    Cabe, pero cada línea nueva de `[sonido]` lo hará crecer.
- **Cada opción encendida, vista con el juego** por el revisor de las encendidas
  (con guiones suyos, sin ventana ni sonido): la espera con D a los 0,48 y 1,96 s
  tragada y a los 2,03 s empieza (con `espera_portada = 2`); la espera tras dejar una
  noche; con el fichero roto delante; las mejores noches solo con la huella de ahora
  (y la noche dejada desde la pausa no cuenta); el aire baja y se para al segundo con
  el cartel, y ENTER lo devuelve entero; la primera bola suena al empezar, una sola
  vez, también con ENTER; la hora y el alba agachan la mesa (y la campanada de
  después lo vuelve a empezar, sin sumarse); `campanada_por_valor` con la vela casi
  llena suena grande (vela en 199 de 200, toque de 40 s), y con la vela ya en el tope y un
  toque de 20 s, mediana. Con todo encendido a la vez y con
  claves raras, ninguna lanzada dio ERROR ni se colgó ni dejó una partida sin grabar.
  **Esto es sin oír y sin ver**: dice qué se dispara, no cómo suena.

- **Las seis comprobaciones, en verde, con el último código de la noche
  (`63114fc`)**, cada una con 0 fallos: reglas, 800.287 comprobaciones; sonido,
  313; escena, 463; batería, 647 de 647; disco, 71; bocas, 160. (Con los golpes
  de la mesa recién hechos, `fcf461a`, eran 312 y 460 en sonido y escena; con el
  sonido de la campana, `47e8b50`, eran 800.279, 180 y 449 en reglas, sonido y
  escena; el 7-dic eran cuatro: 800.261, 63, 381 y 647.) La orden exacta de cada
  una, más abajo.
- **Cada comprobación nueva se vio fallar** rompiendo el juego a propósito, en una
  copia fuera del repo (el disco, las flechas, el sonido de la campana y el de la
  mesa, de una en una). **Salvo una rotura que no caza nadie**: un latido del
  sonido mal enganchado en `una_noche.gd`. Del sonido de la mesa fueron 19 roturas
  y las 19 se cazaron (15 por la comprobación del sonido y 4 por la de la escena:
  el tope ignorado, los 70 ms quitados, un bucle que no se para o que arranca en
  cada fotograma, callar el 2D sin el interruptor, un nivel cambiado, la sala que
  no se pregunta, la llama siempre encendida, un tope que no llega, un lanzador
  sin sonido…). Dos arreglos salieron de ahí: la rotura de poner tono al azar al
  sarcófago no la cazaba nadie (la prueba leía la cifra del propio código; ahora va
  escrita a mano), y la comprobación de la llama fallaba 1 vez de 5 en el
  fotograma en que cambia la vela (ese fotograma ya no cuenta). Después, el repaso
  a la contra hizo otras quince (diez contra la comprobación del sonido y cinco,
  juntas en una sola lanzada, contra la de la escena) y se cazaron todas menos una:
  un nombre de golpe mal escrito en `una_noche.gd` («tornoo») dejaba mudo el torno
  con todo en verde. Ahora la comprobación del sonido lee de la escena los nombres
  que pide y mira que existan.
- **El seguro de las grabaciones** (lo que lanza `godot3d.py` no graba en la
  carpeta de las partidas de verdad): la comprobación de la escena mira que con
  la variable `CASCABEL_REGISTRO_AUTOMATICO` la carpeta por defecto es la suya, que
  sin ella es la de siempre, y que la variable queda como estaba, sin crear ni
  escribir nada. Con `prueba/telemetria.gd` roto en una copia, falla.
- **La mesa se juega igual**: dos noches con las mismas semillas, jugadas con el
  código de antes de la portada, el disco y las flechas (con el ALTAR ya tocando) y
  con el del commit `1edb564`, salen idénticas en los 25 campos de la grabación. Solo
  dos noches y solo el jugador bueno. Los arreglos del disco (`4c10dc5`) vinieron
  después y no se volvieron a comparar así; el sonido sí, aparte (abajo). Y dos
  noches con los números de serie sin manos, con 0 errores.
- **El sonido no cambia la partida**: con `cripta = true` y con `false`, la misma
  noche da las mismas 601 fotos. Y con `false` suena exactamente lo del 7-dic (una
  noche sin manos de 10 min, mismas semillas: los 1.614 sonidos y los 1.641
  cambios de reproductor, iguales).
- **Con `mesa_cripta = false` la mesa suena como antes de este paso**: la misma
  noche de 10 minutos sin manos y con las mismas semillas, con el código de antes
  (`47e8b50`) y con el de `fcf461a`, da líneas idénticas: 5.144 con `cripta = false`
  y 15.236 con `cripta = true` y `mesa_cripta = false`. Esas líneas llevan la lista
  de sonidos, el volumen y el tono de cada reproductor, el azar del sonido y la
  partida. Con `cripta = false` y `mesa_cripta = true` también suena el 7-dic: lo
  mira la comprobación del sonido. El repaso a la contra lo repitió contra el
  código del propio 7-dic (`882ec9d`), con todos los interruptores como entonces:
  5.234 líneas iguales.
- **El sonido de la mesa no cambia la partida**: con la mesa de cripta apagada,
  encendida y sin tope (`tope_rafaga = 0`), la misma noche da las mismas 601 fotos
  en las tres comparaciones, y el fichero de la noche sale igual campo a campo,
  salvo las 60 filas de reloj real.
- **Los sonidos de la mesa**: los 26 cargan, duran lo previsto, van a su nivel
  (escrito a mano en la comprobación) y los dos bucles quedan importados como
  bucle. El guion que los genera, lanzado a una carpeta aparte, saca los 41
  `.wav` de los pasos 2 y 4 (15 y 26) idénticos byte a byte a los del juego, y no
  toca los once de siempre. Una noche jugada por el piloto con la mesa de cripta
  mira que suenan la pala, la entrada a un raíl y el lanzador, que no suena ningún
  golpe del 2D, que el aire suena toda la noche a su volumen y la llama solo con la
  vela encendida, y que ni en la portada ni sin la mesa de cripta suena nada de lo
  nuevo.
- **El disco**, fotograma a fotograma en dos noches enteras sin manos (los números
  están arriba); el coste, medido.
- **Las mesas de siempre se ven igual que antes de la noche** (sobre `fcf461a`).
  Las mismas 25 fotos que se sacaron antes de empezar (14 tomas fijas de la cripta
  de siempre y las cuatro escenas a 1920×1080), dos pasadas, comparadas punto a
  punto por programa. En las seis tomas donde no se mueve nada no cambia nada (de
  0 a 9 puntos de dos millones, de un solo nivel de 255: lo mismo que entre dos
  pasadas del mismo código). En las demás, la diferencia es la de sus llamas,
  criaturas y rótulos, del tamaño de siempre. **Hay un cambio que se repite y que
  no se ve:** en las dos tomas que miran a la campana, 2 y 24 puntos cambian un
  nivel de 255, siempre los mismos. No se ha encontrado de dónde sale: lo único
  que se tocó fuera de la carpeta de la demo (ver «Para quien toque el código»)
  no dibuja nada. Está todo en `C:\dev\cascabel-rumbo\noche_11dic\cripta\despues\RESULTADO.md`.
- **Un examen con fotos** (11-dic), tal como lo deja `C:\dev\cascabel-rumbo\noche_11dic\examen\COMPROBACION.md`.
  Seis lectores, **agentes que no sabían nada del juego, no personas**, vieron
  **fotos fijas** (cada uno 4 o 5 de las 7) y contestaron qué veían. Lo que dice:
  1) ninguno dice que el círculo del suelo sea la campana; los cinco que dicen
  dónde está señalan la campana de bronce del borde de arriba; en la mesa de
  arriba, cuatro nombran el círculo como único candidato, pero ninguno lo cree
  campana. 2) «Lista» se entiende comparando dos fotos (arde entero y brillan las
  flechas), pero la pregunta ya avisaba de que una estaba lista; con una sola foto
  nadie dice el estado. 3) Con una flecha encendida, cinco de seis la ligan con
  por dónde entrar. 4) «Da vela» no lo entiende ninguno de los seis; tres leen «la
  cuarta hora» como cuatro campanadas. **Lo que NO dice**: qué haría una persona,
  si ayudaría ver lo que se mueve, ni si alguien creería que hay que darle con la
  bola al círculo listo. Además, la pregunta decía «la campana» y eso empuja a
  buscar algo con esa forma. Las fotos y las preguntas están listas para
  enseñárselas a **tres personas de verdad**, en `C:\dev\cascabel-rumbo\noche_11dic\examen\para_ensenar\`.
- **Del 7-dic, sin repetir esta noche:** un examen de lectura del candelero (la
  vela, las ánimas y las horas se leen de reojo; la campanilla a medio cargar, no:
  era la pregunta 5 de entonces); una noche entera de 10 minutos sin nada escrito
  encima del candelero; 1.929 ficheros de números rotos de todas las maneras, sin
  un cuelgue.

## Lo que no está comprobado

**Lo del 23-dic:**

- **Nadie ha jugado ni oído nada**: ni si la cera da ganas, ni si las pistas se entienden, ni
  cómo suena el ÁBSIDE al encenderse.
- Las fotos, solo a 1920×1080. Las frases y las letras nuevas no se han mirado en otros
  tamaños ni, las letras, con otras cámaras.
- Las medidas son de un jugador automático y de noches sueltas: la cera se puso de golpe, no
  ganada noche a noche. Se hicieron con el código de la madrugada; con el final solo se han
  comprobado iguales tres de ellas. El doble y el cuádruple arriba no se han medido, ni por
  separado la campana, el ánima y los 10 s.
- Noches con las pistas jugadas hasta el alba.

**Lo del 22-dic:**

- **Cuando se construyó, nadie lo había jugado ni oído** (ni las mejoras nuevas, ni el libro,
  ni los 13 sonidos nuevos, que solo estaban medidos). El 23-dic hay ya una noche de casi 3
  minutos con ello encendido, dejada a medias (sin horas, sin cera y sin que saliera ninguna de
  las cuatro mejoras nuevas); de lo que se vio y se oyó en ella no hay nada apuntado. Las sondas mueven las mejoras con la bola clavada y sucesos puestos a
  mano.
- El cuenco solo se ha mirado en algunas cámaras (se lee en la de jugar y en la de arriba; en
  la rasante apenas asoma el borde; en las de CORO, PLAZA y CRIATURA queda fuera). Los
  letreros del suelo, a 1920×1080. Las velas no se han mirado con otras cámaras, gráficos MEDIA
  o BAJA, ni en el navegador.
- No se ha medido cuánto dura el libro entero jugando noche tras noche (solo simulado), ni las
  cuatro noches de verdad con las mejoras nuevas.
- **El parón de la primera vez.** La primera vez que un equipo dibuja una luz nueva, el juego
  se para un momento (medido con el equipo cargado: el cuenco, de 0,3 a 3 s; el soplo del
  fuelle, 0,4 s). A las cuatro mejoras nuevas se les ha quitado: lo suyo se prepara escondido
  al empezar la noche en que pueden salir, y el parón cae en la carga. **Las luces de las
  mejoras de siempre lo siguen teniendo** (de 0,25 a 1 s, al abrirse la primera oferta, una
  sola vez por equipo; pregunta 142). Ningún programa mira ese tiempo: se midió a mano, y no
  con el equipo libre ni en el navegador.
- Las comprobaciones de que la pausa y la portada caben en su peor caso (487 y 508 de 528 px)
  no se vieron fallar; la misma medida sí falló en otras pantallas.
- Si el juego se cierra justo entre cumplir una hora y apuntar su cera, esa cera se pierde (de
  1 a 6). El corte igual entre una misión y su cera sí está arreglado.

**Lo de antes:**

- **Las mejoras (18-dic): el 18-dic nadie las había jugado, visto moverse ni oído** (Daniel
  jugó una noche con ellas el 21). Lo que se ve
  está juzgado sobre diez fotos quietas y por tres lectores que no son personas. La
  vela en 2D corrió dos noches en la escena de verdad sin un error (un programa); cómo
  se ve, y las cámaras que no enseñan el candelero, solo están leídos en el código.
  Dejar la noche con ESC lo mira una comprobación nueva de la escena, pero nadie lo
  ha visto. Apuntar los tres sitios se midió con un programa: no se sabe cuánto falla
  una mano de verdad. El trabajo extra que hace el juego con las mejoras apagadas está
  leído, no medido en tiempo. Dos comprobaciones nuevas de las reglas (que un primer
  toque que es el alba no abre oferta, y que con `alba_termina = false` el alba la
  abre) no fallan con el código de antes, porque ya era cierto: valen para que no se
  rompa, no se vieron en rojo. De las doce comprobaciones nuevas de la escena, cinco no
  se vieron en rojo: tres miran la oferta (que con las mejoras encendidas la noche
  empieza con ellas, que el primer toque abre la oferta y se ve, y que el CORO da la de
  los braseros; eso lo vigilan también las de las reglas, y esas sí se vieron) y dos no
  tienen que ver con la oferta (que la grabación de una noche apagada no lleve
  renglones de mejoras, y que las grabaciones de prueba se borren al acabar). **Dejar
  la noche con ESC**: su
  comprobación pasa, pero pasa también con el código de antes de los arreglos, porque
  al volver a la portada las reglas se ponen a cero; o sea, con ESC la oferta ya se
  apagaba, y las líneas que se añadieron en `una_noche.gd` para cerrar la oferta acabe
  como acabe la noche no las vigila ninguna de las seis. Donde cuentan es cuando la
  noche acaba por el tope de tiempo (solo pasa con el jugador automático), y ahí lo
  único que hay es la cuenta de fotogramas de arriba, que no se repitió con el código
  de antes. Y la
  comprobación «apagadas después de una noche encendida, ni una luz» no vigila que el
  dibujo esconda lo que quedara de la noche anterior (esa noche se deja sin haber
  cogido nada); sí cae si las mejoras siguen vivas.
- **Nadie ha jugado, visto moverse ni oído lo nuevo.** El latido, el oro que se
  llena y el que corre a la vela, la onda, el temblor de las flechas y todos los
  sonidos de la campana están comprobados con números, no con ojos ni oídos. **Lo
  que se mueve no se juzga en una foto.**
- **Los sonidos de antes** (campanadas, hora, alba, vela) sí los oyó Daniel el
  7-dic. **Los quince nuevos de la campana y los 26 de la mesa, nadie.** Tampoco se
  ha probado en la web si bajar la mesa mientras suena la campana da chasquidos.
- **Del sonido de la mesa, nadie ha oído** ni si las piezas se distinguen unas de
  otras, ni cómo suena el barullo con el tope, ni si **se nota el empalme** del
  aire y de la llama cuando el bucle vuelve a empezar (la comprobación mide que el
  final enlaza con el principio, no que se oiga bien). **No se ha probado en la
  web** ni el sonido de la mesa ni los dos bucles.
- **Las mesas de siempre, jugadas**: se han comparado en foto fija (está arriba,
  en lo comprobado), pero nadie las ha jugado después de la noche.
- **Si va fluido**, sin medir en una partida entera: la medida de coste son
  milisegundos por fotograma en capturas, con la tarjeta de Daniel, y a veces con
  otros programas abiertos. No se ha medido en el navegador.
- **La vela baja de verdad.** En las dos noches medidas la vela nunca bajó de unos 59 s
  (la sala empieza a oscurecerse por debajo de 45 s): el disco y las flechas con la
  sala oscura se miraron con la vela puesta a mano a 8 s y a 3 s, en fotos.
- **La multibola con la sombra de la bola**: solo se mira que las otras tres bolas
  valgan 0.
- **El doble clic y el Alt + F4 de verdad**, y `VER_EL_ALBA.bat` con doble clic:
  comprobados con programas de prueba, no con la mano.
- **Que se entienda y apetezca**: eso es jugar.
- **Lo de la mañana del 11-dic**: nadie ha visto la campana grande apagada o
  fuera, ni el rótulo, moviéndose (hay fotos fijas: la campana apagada vista desde
  arriba y el rótulo con la campana fuera); tampoco con la cámara viajando entre
  la mesa de abajo y la de arriba. Nadie ha visto ni oído los arreglos (la campana
  que se para en el cartel del final está comprobada con números, no en pantalla).
  La grabación de esa noche (la campana aún sonando en sus dos últimos renglones)
  está comprobada cuando la vela se consume; cuando se acaba al perder la bola
  justo después de un toque, no (pasa por el mismo sitio del código).
- **Los cinco huecos de las comprobaciones del sonido, que el 11-dic quedaron
  apuntados, se taparon el 17-dic** en la comprobación del sonido
  (`probar_sonido.gd`): (1) la llama suena justo
  con la vela encendida jugando y calla al apagarse, en el cartel y en la portada;
  (2) `llamada_arriba = false` se juzga (la bola en el ÁBSIDE no llama, y con `true`
  sí); (3) cada pieza suena con su golpe (brasero e incensario con y sin nota, gomas,
  poste, dianas de cada banco, torno, sarcófago y relicario, entrar en cada uno de
  los 10 raíles; y el lanzador y la bola nueva, leyendo el código); (4) la hora y el alba con el sonido de
  cripta (un toque que cumple la hora da «hora» y las campanadas por dar, sin
  campanada suelta ni chorro; al alba se corta la cola; con la vela apagada antes del
  medio segundo el chorro no suena); (5) «repite a los 2 s» ya no acepta que llegue
  antes (cae entre los fotogramas 119 y 121). Cada una se vio en rojo con una copia
  rota. **Lo que sigue flojo, y conviene saberlo:** la prueba **lee el texto del
  código** de lo que la escena pide cada fotograma (las partes del código que corren
  en cada fotograma no se corren de verdad: se leen los argumentos, se evalúan con la noche y la bola
  puestas a mano y se pasan al sonido). Si alguien reescribe esas llamadas de una
  forma que lee lo mismo pero se escribe distinto (una variable local, otro nombre
  para el sonido), la prueba se pone en rojo **sin que el juego esté mal**. Las
  señales de un toque se emiten a mano, en el orden que dice el comentario, no en el
  orden real de las reglas. El lanzador no tiene señal y solo se mira leyendo el
  código. El «NO COMPROBADO» del bloque (23) de la sonda de la escena sigue saliendo
  como dato, no como fallo. Cómo se pensaron, en
  `C:\dev\cascabel-rumbo\manana_11dic\revision\D6_veredictos.md`.

**Lo de la tarde del 17-dic:**

- **Nadie ha jugado ni oído nada de esto**, ni siquiera lo de serie: desde el 7-dic
  nadie ha jugado ni oído nada. Ni las siete líneas encendidas, ni la espera de la
  portada, ni el fundido del aire (1 s, elegido sin oír), ni cómo suena el agache con
  la hora, la primera bola, las dianas sueltas o la campanada por valor. Lo de arriba
  dice qué se dispara y cuándo, no cómo suena ni si se lee bien.
- **Lo que dejó sin mirar quien hizo cada cosa:**
  - La **espera de la portada**: Alt + F4 durante la espera solo está leído en el
    código; no se probó abrir el juego de verdad con `espera_portada` mayor que 0 (la
    sonda prueba el mismo camino, pero no un arranque nuevo con su carga: si el
    primer fotograma tarda mucho, ese tiempo cuenta como espera, y no se midió);
    tampoco abrirlo con el fichero roto. Dos de las comprobaciones de limpieza de esa
    parte (las carpetas fabricadas «se han borrado») no se vieron fallar.
  - **`mejores_de_ahora`**: el cartel del final («Tu mejor noche» y «NUEVA MEJOR
    NOCHE») sigue contando todas las noches y no tiene comprobación propia. Ninguna
    comprobación juega una noche con la opción encendida y mira que cuenta en la
    portada: usa grabaciones fabricadas con la huella que calcula la propia sonda.
    Con `VER_EL_ALBA.bat`, por lo que se lee en el código, sus noches llevan la
    huella de su copia del fichero y no salen en la portada normal con la opción
    encendida, y al revés: no se ha jugado.
  - **El sonido**: `agache_hora`, `dianas_sueltas` y `campanada_por_valor` solo están
    comprobadas con la escena suelta y las señales emitidas a mano; en la noche del
    bloque (24) van encendidas 25 s con el piloto, pero ahí solo se mira que lleguen
    al sonido. El fundido del aire llega ahora hasta el cartel en el bloque (28), pero
    no en una noche jugada por el piloto. La primera bola tras ENTER en el cartel no
    se miró aparte (pasa por el mismo sitio). Cuatro comprobaciones del sonido no se
    vieron fallar (la de `agache_db = 0` con el alba y tres guardas de que la escena
    carga, de que hay un banco con dos dianas y de que el dato del aire se puede
    evaluar), y la de la pausa solo se vio fallar porque faltaba el fundido, no
    rompiendo la pausa. La noche sin manos de 10 minutos no llega al alba ni al
    cartel del final.
  - **`mesa_cripta = false` sola**, con la noche sin manos y las opciones encendidas:
    preparada y no lanzada.
- **Lo que dejaron sin mirar los revisores** (todo leído, no jugado): del cartel del
  final, la pausa, el alba (con `alba_termina` en `false` y en `true`), dejar una
  noche, la primera bola, `cripta` y `mesa_cripta` en `false` y `campana_grande` 0, 1
  y 2, el revisor de lo de serie solo leyó el código y razonó que lo nuevo no los
  toca; Godot solo lo vio en lo que pisan las noches sin manos y la sesión a
  teclazos. Lo que el juego saca de las partidas de verdad (las mejores noches) se
  comparó solo con las que hay (una sola noche acabada) y con una carpeta vacía. El
  alto del cartel con el aviso más largo es una cuenta (464 de 528 px), no píxeles
  mirados. El revisor de las comprobaciones no rompió el código que lee el fichero
  de números (los avisos nuevos, la huella) y el que lee las mejores noches solo una
  vez: se fió de lo que ya había visto fallar quien hizo la
  portada.
- **Lo que el juez mandó apuntar**: (1) **el alto del cartel con el aviso más largo**:
  mide 464 de 528 px (antes 445); ninguna comprobación vigila ese alto con el peor
  aviso, y cada línea nueva de `[sonido]` o `[ayuda]` lo alarga. (2) Que de serie la
  primera bola salga callada **solo lo vigilaba la comparación con lo subido**; el
  bloque (28) de la sonda de la escena ya lo mira de serie, aunque se vio en rojo con
  una imitación, no con la línea tal cual. El juez no repitió con Godot lo de las
  dianas, el cartel, el aviso, la espera ni el fichero viejo: se fió del revisor y
  del código.
- **Lo que no cubre la sesión a teclazos**: ninguna opción encendida (no mira si
  cada una hace lo que dice su comentario); el fichero de números mal escrito (el
  aviso y sus esperas); F12, G y Alt + F4; el cierre con la noche a medias; la pausa al
  perder el foco (la sesión se lanza con esa pausa apagada); dos ENTER seguidas en la
  portada; la carpeta en la que no se puede escribir. El sonido se mira por lo que
  pide la escena (nombres, flujo, volumen, tono), no por lo que sale por el altavoz,
  ni por si un reproductor está sonando; lo que se ve, por los textos que la escena
  da a la pantalla, no por capturas. El alba y los toques salen con el piloto
  encendido desde el guion, dentro de una noche a mano. Las teclas van con espacios
  fijos, no con todas las combinaciones de tiempos.
- **Una rotura que solo se vio con una imitación**: en la sonda de la escena, la
  rotura de «bola nueva tras perder una» y la del fundido del aire se hicieron con un
  guion hijo, no quitando la línea tal cual (un hijo no puede quitar una línea de
  dentro). La de la bola nueva tal cual la ve la comprobación del sonido; la del
  fundido tal cual, solo el bloque (28). Y el aviso nuevo de las líneas que no se
  entienden no se vio fallar con el código de antes: lo sujetan los casos exactos y
  la comparación de los 2.214 avisos.
- **En la web no se probó nada de esto** (la demo no se exporta).

## Lo que se deja como está, sabiéndolo

**Lo del 23-dic:**

- **Perder la bola con `mas_claro`** dice qué se pierde, no por qué: las dos cosas no caben en
  un renglón (pregunta 184).
- **La pista de la ESCALINATA no dice cuál es** (pregunta 193).
- **La pausa deja de contar lo despierto** en cuanto se llevan unas pocas mejoras, y el
  letrero del principio solo dice una cosa: alguna noche, lo demás no se lee en ningún sitio.
- **«El toque más grande dio N s de vela»**, al final, suma los 10 s de la cera si ese toque
  cumplió una hora: puede decir 10 s más que la campanada que visteis.
- **La vela crecida no se ve más alta.**
- **Con `segundos_vela = true`** (de serie apagado), una campanada con la vela llena escribe
  «+0 s» en grande debajo de «+10 s POR TU CERA»; y si los avisos junto a la vela se juntan,
  uno puede tapar a otro un par de segundos o hacerle esperar.
- **Con `mas_claro`, la letra de la frase del CORO** en el suelo es algo más pequeña.

**Lo del 22-dic:**

- **Con `vela_2d = true`** no se ven las fichas, las marcas de los tres golpes ni la llama
  quieta del pabilo.
- **El cuenco que se llena en un toque de hora** suena encima de las campanadas, y **gastado
  con la campana vacía** también celebra (preguntas 140 y 141).
- **Los letreros que flotan** («+16 s», «HORA 1 CUMPLIDA») pueden verse un momento en la noche
  siguiente si se empieza muy deprisa; ya pasaba antes (pregunta 138).
- **Con cientos de noches guardadas** la portada tarda cerca de medio segundo en salir (casi
  todo es de antes) y el libro añade cerca de un segundo una sola vez al abrir el juego
  (pregunta 139).
- **El parón de la primera oferta** en un equipo que nunca ha dibujado sus luces (pregunta 142).
- **La cera que da una misión** no suena con sus gotas (pregunta 135).
- **Con un tope de braseros puesto a medias** (p. ej. 150) la frase promete «cada brasero
  seguido vale más» aunque a partir del segundo ya no suba; con el de serie (1.000) no pasa.
- **Dos grabaciones iguales letra por letra cuentan una vez** para el libro; si una copia se
  hizo a media partida y la original siguió creciendo, puede contar dos veces.
- **«NO SE GASTA VELA» puede irse de golpe**, sin fundirse, si justo al completar el raíl el
  letrero de la misión de debajo crece un renglón. Solo puede pasar con la última misión
  («CUMPLE 3 HORAS», la única de un renglón) a la vista y otra que la adelante en ese
  momento. Lo encontró el cuarto repaso leyendo el código; no se ha visto.
- **Un aviso que baja de golpe** (es de antes de esta tanda): con `[pantalla] segundos_vela
  = true` y el libro, cuando se va un «+16 s» que tenía encima un «+1 DE CERA», este baja
  50 px de golpe. Leído en el código; la comprobación de los avisos no mira ese fotograma, y
  ahora lo dice.

**Lo de antes:**

- **El panel plano de RASANTE, CORO y PLAZA** (que sale en lugar del candelero)
  sigue con los textos de antes: «TOCA LA CAMPANA YA», «¡TÓCALA!», «LA ENCIENDE LA
  CAMPANA», «HA BAJADO A LA VELA», «REPIQUE» y «ÁNIMAS DE LA HORA». Es un fichero
  compartido con las otras mesas y no se ha tocado. Es la pregunta 11.
- **La portada se sale del cartel por abajo con tres líneas largas.** Con tres
  líneas de unas 178 letras, cuatro personas con su mejor noche y el aviso de un
  error del fichero, el texto mide 717–803 px de los 540 que hay. **La de serie
  cabe, con menos sitio que antes**: con la frase nueva (11-dic por la tarde) mide
  373 px con una persona con su mejor noche y 425 con las tres (con la frase corta
  de antes, 295). Con las tres personas y, además, el aviso de un error de
  `numeros.cfg` de tres renglones, 511: cabe justo (medido, con foto:
  `C:\dev\cascabel-rumbo\manana_11dic\frase_m2\portada_3p_con_error.png`); con
  un aviso de cinco renglones o más se saldría. Y una palabra de 400 letras sin
  espacios se sale por la derecha. Sale de que el recorte cuenta letras y no sitio.
- Dos detalles más del texto de la portada: `{HORA}` en mayúsculas no se cambia por
  la hora, y un fichero guardado en ANSI o en UTF-16 sale con las tildes rotas.
- **La sombra de la bola en el disco es grande** (se lee como un hueco oscuro
  blando alrededor de la bola). Es un número (`SOMBRA_*` arriba de `mundo/disco.gd`)
  y se pregunta (pregunta 4). Va un fotograma tarde cuando la cámara se mueve.
- **En el ÁBSIDE el disco queda apretado**: con el disco de antes, la escalinata
  cruzaba el tercio de abajo y la boca del ALTAR quedaba pisada. Se movió y se
  achicó el disco para despejar la boca del ALTAR, y ahora queda más pegado a la
  escalinata; no se ha vuelto a medir cuánto la tapa.
- **Con la noche acabada y la campana lista**, el disco y las flechas siguen
  ardiendo en la sala a oscuras.
- **La flecha del ALTAR siempre está**, también con `bocas_arden = false`.
- **La ESCALINATA no tiene flecha**: con `escalinata = true` vuelve a tocar y sus
  bombillas suben un poco al armarse la campana, pero eso no se aprecia, y las
  flechas encendidas de al lado (el CORO) engañan más que ayudan.
- **En la vista PLAZA no se ve el oro que corre a la vela** (el cirio no está en
  plano; sin averiguar).
- **El hueco de 0,25 s entre granos y los 0,4 + 0,4 s del agache** se eligieron sin
  oírlos; son parte de las preguntas del sonido.
- **El jugador automático no es una persona**: en las pruebas, la carga de la
  campana suena unas 8 veces por minuto (la propuesta de sonido esperaba 4); con
  una persona puede ser otra cosa.
- **El aire de la sala sigue sonando con el cartel del final** (la llama no). Es la
  pregunta 35.
- **Con varias bolas a la vez, el estado de la soga es uno solo**: el raíl en que se
  tensó la soga se guarda en una sola variable (`_soga_en`), y con varias bolas se
  puede perder el sonido del raíl fallado. No se tocó la multibola.
- **Hay cuatro o cinco veces más incensarios que braseros** con el jugador
  automático (juega mucho en el ÁBSIDE), y casi todo lo que el tope se salta son
  incensarios. Con una persona puede ser otra cosa (pregunta 32).
- **El sonido de la hora, que se dejó como el 7-dic, sigue pasando de 0 dB** cuando se suma al
  tintín, la soga y un raíl (+0,33 dBFS, en una décima). No lo empeora la mesa nueva,
  y no se bajó nada: es la pregunta 37.
- **Se eligieron sin oírlas**, además del hueco y el agache de arriba: la losa para
  el banco completo y la palanca para la pala (los borradores A; los C, de
  alternativa); y el tono al azar de las piezas donde el borrador no daba cifra (el
  del sonido de hoy al que sustituyen).
- **La pala no cuenta para el tope de la décima (sí guarda sus 70 milésimas), y
  `mesa_db` mueve también los raíles.** Lo decidió quien construyó el sonido de
  noche, sin poder preguntar. Las preguntas 33 y 34 piden cómo suenan la pala y los
  raíles, no esta decisión.
- **Con la mesa de cripta, fallar un raíl sin la soga tensa no suena** (el sonido
  de antes se calla y no hay otro). Lo mismo pasaría con la caza (el «platillo» de
  la criatura que se esconde se callaría, y su «caída» sonaría como caerse de un
  raíl), pero la caza está apagada en la demo y no se ha probado.
- **Las dos palas pulsadas a la vez dan un solo clic** (es la misma pieza para la
  regla de las 70 milésimas). Es la pregunta 39.
- **Las dianas de un banco comparten las 70 milésimas**: dos dianas distintas del
  mismo banco, muy seguidas, suenan una vez. Es la pregunta 45.
- **La primera bola de cada noche sale sin su «bola nueva»**. Es la pregunta 46.
- **En la hora y el alba la mesa no baja de volumen** (solo con las campanadas).
  Es la pregunta 47.
- **Con la vela casi llena, la campanada y el chorro suenan más chicos** de lo que
  vale el toque. Es la pregunta 48.
- **La única fila de mejores noches de la portada** es una noche de Fátima del
  7-dic grabada como DANIEL (1 hora, 11 min 24 s; la portada pone «DANIEL · 1
  HORA · 11:24»). Es una partida de verdad: no la toca
  un agente. Si queréis, se puede cambiar el nombre en la cabecera de ese fichero
  de `C:\dev\cascabel-prueba\`, o apartarlo.
- **En la portada, la D es «jugar como DANIEL» y también la pala derecha**: quien
  prueba la pala ahí empieza una noche como DANIEL. Fátima empieza con la F. Es
  la pregunta 42.
- **Las mejores noches mezclan noches jugadas con números distintos**: la portada
  y el cartel del final no miran la huella. Es la pregunta 43.
- **Con `campana_grande = -1`, `1.5` o `si`**, el fichero se rechaza, pero el aviso
  no decía qué valores valen (con `3` sí lo decía: «2 es la campana entera, 1
  apagada y 0 fuera»). **Arreglado el 17-dic**: ahora todos dicen «Vale 0, 1 o 2…». Al
  arreglarlo se tocó la frase de otros avisos (ver «Lo que cambió el 17-dic»).
- **Un `numeros.cfg` de antes de la mañana del 11-dic**, sin las dos líneas nuevas
  de `[sala]`, no vale con `--numeros=` («falta la línea»). Con lo del 17-dic, **un
  `numeros.cfg` de antes de hoy** también deja de valer: le faltan las siete líneas
  nuevas, el aviso enseña la primera («y 6 errores más») y hay que añadirlas de una
  en una. Es la pregunta 52. La huella es la pregunta 44.
- **Pantallas que no sean 16:9.** En 4:3 y en 16:10 el candelero pisa la pared
  izquierda de la mesa cuando la cámara sube al ÁBSIDE.
- **Los braseros y las antorchas de la sala** compiten de reojo con las llamas
  del candelero (lo dijeron los tres lectores). La sala es la de la mesa grande y
  no se ha tocado.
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
- **La campana grande de la sala.** Con el disco puesto, el resplandor de debajo de
  ella ya no se enciende (la frase de antes decía que, armada o tocando, se veía
  como un recorte blanco, no como bronce): no se ha vuelto a mirar si ahora se ve
  bronce. En las fotos del examen, los cinco lectores que dicen dónde está la campana
  señalan esa, la grande de bronce, y no el disco del suelo. Desde la mañana del
  11-dic se puede apagar o quitar con `campana_grande` (pregunta 40).
- **`horas_alba` va de 1 a 6**, y con 6 las velitas de la repisa se pisan un
  poco (se cuentan por las llamas). Con 4, el valor de hoy, hay hueco.
- **Las siete líneas nuevas del 17-dic** (todas apagadas de serie, ver «Lo que cambió
  el 17-dic») dejan **cosas sabidas**:
  - **El fundido del aire dura 1 s, fijo en el código**, no en `numeros.cfg`
    (pregunta 55). La llama sigue cortando de golpe al apagarse la vela (pregunta 56).
  - **Con `dianas_sueltas`, el banco completo se puede perder** si las tres dianas
    caen en una décima (pregunta 50). El comentario de la línea ya lo dice.
  - **`mejores_de_ahora` solo afecta a la portada**: el cartel del final sigue
    comparando con todas las noches (pregunta 51). Con `true`, hoy no cuenta ninguna
    noche de antes (pregunta 54).
  - **`espera_portada` cuenta desde que se llega**, no se reabre con cada pulsación
    (pregunta 53); con el aviso de un fichero mal escrito corren las dos esperas a la
    vez y hay que pasar las dos.
  - **`campanada_por_valor` cambia la campanada también con `cripta = false`**
    (pregunta 57); **`agache_hora` dura lo mismo con el alba que con una campanada**
    (pregunta 58).
  - **El aviso de las líneas de número entero dice «con punto en los decimales»**
    aunque ahí no van decimales (pregunta 59).
  - **Las grabaciones llevan siete renglones más en la cabecera** y la huella
    cambió (pregunta 44): no son «iguales salvo la huella».
  - **El aviso más largo del fichero de números ocupa 464 de los 528 px** del cartel
    (antes 445): cabe, con menos margen; ninguna comprobación vigila ese alto.
  - **Cartel de la portada con un fichero de números de antes**: enseña el primer
    error y «y 6 errores más» (pregunta 52).
- **No se exporta a la web.**

## Para quien toque el código

Todo vive en `cripta3d/una_noche/`. Hereda de la prueba de manos de la mesa
grande y no la toca:

| Fichero | Qué es |
|---|---|
| `una_noche.tscn` · `una_noche.gd` | la escena: portada (`_leer_portada`, `--portada=`), pistas, interruptores de pantalla, pies de la campana, fin (hereda de `grande/prueba_grande.gd`). Para el sonido de la mesa: `_aplicar_numeros` (los seis números), `_conectar_prueba` (conecta cada señal de la mesa con su golpe), `_golpe_mesa`, `_sonar_bumper` (brasero abajo, incensario arriba), `_sonar_entrada`, `_physics_process` (lanzador y bola nueva, que no tienen señal) y `_process` (pregunta cada fotograma por el aire y la llama) |
| `portada.txt` | el texto de la portada: una línea es un párrafo, `{hora}`, notas con `;`; se relee con `numeros.cfg` |
| `reglas_noche.gd` | las reglas de la noche con los números del fichero (hereda de `prueba/noche.gd`) |
| `numeros.cfg` · `numeros.gd` | los números, y quien los lee y los rechaza si están mal. Los números de **tacto del disco** NO están aquí: van arriba de `mundo/disco.gd`, cada uno con su comentario (sitio y tamaño, tiempos, brillos, armada, sombra de la bola, `TOPE_LUZ`). Los de **cómo arde una flecha**, arriba de `mundo/railes.gd` |
| `mundo_noche.gd` · `mundo/candelero.gd` | la luz de la sala y el candelero colgado de la cámara (hereda de `grande/mundo_grande.gd`). `mundo_noche.gd` mira primero los módulos de `una_noche/mundo/` y les pasa la noche y los números (`enchufar_noche`, `interruptor`) |
| `mundo/disco.gd` · `mundo/disco.gdshader` | **la campana del suelo**: un plano por piso, con un solo material que suma luz, sin luces de Godot ni nada con lo que choque la bola |
| `mundo/railes.gd` | **las flechas que arden** y la flecha del ALTAR: hereda de `cripta3d/mundo/railes.gd` (que comparten las otras mesas y no se toca) y le da su propio material a cada flecha |
| `mundo/atrezzo.gd` | hereda del de la mesa grande; con `[sala] disco = true` el resplandor de debajo de la campana grande no se enciende. Con `[sala] campana_grande` (mañana del 11-dic) la deja entera, apagada o fuera (`_aplicar_nivel`; apagada, tampoco echa onda ni destello con el golpe del badajo, y desde arriba esconde sus aros). `mundo/candelero.gd` le pregunta `campana_luce()` para sacar o no el oro que corre a la vela |
| `mundo/efectos.gd` · `mundo/rotulo.gd` | (mañana del 11-dic) el primero hereda los efectos de siempre y, con `campana_grande` en 1 o 0, quita el aro dorado del tañido; el segundo es la palabra CAMPANA del suelo (`[sala] rotulo_campana`, y solo con `[sala] disco = true`). De serie no crea nada: los letreros y su letra se crean la primera vez que se enciende (`creados()` dice cuántos hay) |
| `sonido_noche.gd` · `sonido/` | campanadas, horas, alba, cera y vela; con `[sonido] cripta` lo que enseña la campana (quince sonidos); y con `cripta` y `mesa_cripta` los golpes de la mesa (26 sonidos). Los `.wav` salen de `herramientas/sonidos_noche.py` (los once de siempre) y de `herramientas/sonidos_cripta.py`, que **genera los pasos 2 y 4: 41 sonidos** (15 de la campana y 26 de la mesa) y no toca los once de siempre. Dentro de `sonido_noche.gd`: las tablas están arriba (`MESA_CRIPTA` los 26 nombres, `CALLADOS_MESA` lo del 2D que se calla, `CAMBIOS_MESA` lo del 2D que cambia de nombre, `AJUSTES_MESA` el nivel, el tono al azar y el grupo de cada uno, `BRASEROS_AFINADOS` e `INCENSARIOS_AFINADOS`); el tope es `PIEZA_HUECO_S` (70 ms), `RAFAGA_S` (la décima) y `_pasa_el_tope`; `reproducir` decide qué se calla y qué cambia (`if cripta and mesa_cripta`); `golpe_mesa` es por donde piden los golpes con nombre; `mirar_sala` lleva el aire y la llama |
| `records.gd` | la mejor noche de cada uno, leída de las grabaciones |
| `ver_sala.tscn` | para mirar el candelero, el disco y las flechas en cada estado sin jugar (opciones en la cabecera de `ver_sala.gd`) |
| `sonda_reglas.gd` · `sonda_una_noche.gd` · `sonda_disco.gd` · `sonda_bocas.gd` · `herramientas/probar_sonido.gd` | las comprobaciones (la sexta, la batería, es `tests/prueba_sim.gd`). El sonido de la mesa lo prueban `probar_sonido.gd` (los 26, el tope, los bucles y las cuatro combinaciones de `cripta` y `mesa_cripta`) y el **bloque (24)** de `sonda_una_noche.gd`, que juega una noche con la mesa de cripta encendida; la base de esa sonda lleva `mesa_cripta = false` |
| `sonda_noches.gd` · `repetir.gd` | noches enteras sin dibujar (para medir) y repetir una noche grabada |
| `JUGAR_UNA_NOCHE.bat` · `VER_EL_ALBA.bat` | los dos accesos de siempre; el segundo prepara una copia de `numeros.cfg` con `horas_alba = 1`. Los otros tres, en «Cómo se abre» |

**Lo que añadió el 17-dic** (siete líneas de `numeros.cfg`, apagadas; cada una se
enchufó en los cinco sitios de siempre: `numeros.cfg`, `CERRADAS` y `EJEMPLOS` de
`numeros.gd`, `PARTIDA` y `TODO_DISTINTO` de `sonda_reglas.gd`, la `BASE` de
`sonda_una_noche.gd` y el código que la usa):

- `numeros.gd`: `huella_con(cambios)` calcula la huella con unas líneas cambiadas
  (`mejores_de_ahora` no entra en la huella: valen la huella con ella en `false` y en
  `true`); `LO_QUE_VALE` dice qué valores valen (también para `campana_grande`);
  `_tipo_de(apartado, nombre)` solo mira de qué tipo es la línea, para que
  `_linea_mala` diga «Ahí va true o false.» o «Ahí va un número (con punto en los
  decimales).» (la frase de antes solo si no se sabe el tipo).
- `records.gd`: `Records.leer(carpeta, huellas)`. Sin huellas, como siempre. Con
  huellas, además, `personas_ahora`: solo las grabaciones cuya línea `# huella=` está
  en la lista; las que no llevan huella no cuentan.
- `una_noche.gd`: la espera de la portada (`_t_portada` se reinicia en `_ir_a_quien`,
  que es por donde pasan abrir, acabar y dejar la noche; `_tecla_tragada` mira las
  dos esperas y se llama siempre); `_clave_diana` (la clave de las 70 milésimas:
  `diana@K` o `banco@N`); `_segundos_de_oido` (la cuenta de la campanada por valor,
  usada en `_al_tocar`); `_aire_de_sala` (primer dato de `mirar_sala`); la primera
  bola, en `_preparar_mesa` (que la sirve sin pasar por `_pide_bola`).
- `sonido_noche.gd`: las cinco variables nuevas, `AGACHAN_CON_HORA` (`hora` y `alba`) y
  **`FUNDIDO_AIRE_S` (1 s, fijo en el código)**. Ojo: `mirar_sala(aire = false)` ahora
  **funde** el aire en 1 s en vez de cortarlo, para cualquiera que la llame; en el
  juego hay una sola llamada (`una_noche.gd`) y de serie siempre pasa `true`.
- `reglas_noche.gd::aplicar` copia en `_otros` todas las claves de `[sonido]`, `[fin]`,
  `[ayuda]`, `[pantalla]` y `[sala]`, y `cabecera()` las escribe todas: de ahí los
  siete renglones más en cada grabación.
- **`--sustituir=` en las tres sondas, cada una con su formato** (para ver que
  fallan sin romper la copia): `sonda_disco.gd` y `herramientas/probar_sonido.gd`
  usan `--sustituir=res://ruta/del/guion.gd=C:/copia_rota.gd` (la del sonido, solo
  con `res://cripta3d/una_noche/una_noche.gd`); `sonda_una_noche.gd` usa
  `--sustituir=C:/copia_rota.gd`, un guion que herede de `una_noche.gd`. Cualquier
  otra cosa para la sonda en rojo con «no sé qué sustituir» (se vio en las tres). **Con
  esa opción, la sonda de la escena monta la escena desde el guion (`guion.new()`) y
  no desde el fichero de escena.** Que una opción mal escrita para en rojo lo dicen ya
  las cabeceras de `probar_sonido.gd` y `sonda_una_noche.gd`; lo del guion, la de
  `sonda_una_noche.gd`.
- `herramientas/probar_sonido.gd`: la sección `_escena()` monta `una_noche.gd` sin
  meterla en el árbol, con una mesa de verdad y una pantalla suelta, y le llama
  `_conectar_prueba()`; los argumentos que la escena pide cada fotograma se **leen del
  texto de `_process`** y se evalúan en un guion hijo (por eso `_codigo_escena()` lo
  entrega sin comentarios, con `_sin_comentarios()`, que va línea a línea y no conoce
  los textos de triples comillas de varias líneas: a 17-dic `una_noche.gd` no tiene
  ninguno). `_opciones()` lleva las 33 de las cinco opciones.
- `sonda_una_noche.gd`: los bloques (26) y (27) (la espera y las mejores noches de
  ahora) y el (28) (de serie, la primera bola y el aire con el cartel; y con
  `aire_calla_al_final`).

**Lo que añadió el 18-dic** (las mejoras, apagadas; nueve líneas en `[mejoras]` de
`numeros.cfg`, enchufadas en los mismos cinco sitios que las del 17-dic):

- **`mejoras_noche.gd`** (nuevo): las reglas de las mejoras, sin escena. La oferta, los
  sitios, qué se coge, la cuenta de braseros seguidos y de lápidas, la vela. Solo existe
  con `encendidas = true`: `reglas_noche.gd` crea una en `aplicar()` y le cuenta los
  sucesos; apagadas, `mejoras` es `null` y nada de esto corre. `cerrar()` apaga las luces y
  vacía la cola al acabar la noche.
- **`mundo/mejoras.gd`** (nuevo): lo que se ve. Solo dibuja: lee el estado y no lo cambia.
  Apagadas, `actualizar` sale en su primera línea y no crea ningún nodo. Los colores, los
  tamaños y el latido están arriba, con su explicación. `mundo_noche.gd` lo carga como
  los demás módulos.
- Tocados: `reglas_noche.gd` (crea las mejoras, `_apagar`, `_dar_vela`), `una_noche.gd`
  (`_conectar_mejoras`, los renglones `n_oferta` y `n_mejora`, `_acabar_tramo` cierra la
  oferta, la pala avisa con `toca_pala()`), `numeros.gd`, `repetir.gd` (el suceso `toque`
  y el banco del golpe) y las sondas.
- **Opciones nuevas de `sonda_noches.gd`** (solo de las pruebas, no del juego, no están en
  `numeros.cfg`): `--con-mejora=braseros|lapidas|vela` (con `encendidas = true`, esa
  mejora puesta desde el primer segundo y sin ofertas, para medir cada una por separado;
  el resumen lo avisa con una línea «OJO»; al juntar ficheros de datos, las noches con
  una mejora puesta no pisan a las normales) y `--vigilar-lapidas` (en cada golpe de
  lápida compara la cuenta de las reglas con las lápidas que la mesa tiene tumbadas).
- **`repetir.gd --cruzar`** compara también cada oferta y cada mejora cogida con lo que
  apuntó la grabación (renglones `n_oferta` y `n_mejora`), y escribe esas diferencias
  delante de las demás. No compara cuándo se apagan los sitios que pierden.
- **La comprobación «apagadas = lo de antes»** de `sonda_reglas.gd`
  (`_casos_referencia_congelada`) juega 240 noches de 400 sucesos y compara su resumen
  con `REFERENCIA_ANTES`, que se sacó con el código de antes de las mejoras. Esa
  constante solo se cambia si alguien cambia las reglas de la noche a propósito; el
  comentario de encima dice cómo volver a sacarla.
- **Tres cosas que un repaso dejó dichas y no se tocaron**: `vela_apagada` sale antes de
  que se cierre la oferta (quien escuche esa señal ve todavía los sitios encendidos); al
  dejar la noche con ESC las reglas no quedan terminadas: la oferta está cerrada porque
  al volver a la portada las reglas se ponen a cero, y no se vuelve a abrir porque la
  escena deja de mandar casi todos los sucesos (el golpe de pala sí sigue llegando
  detrás de la portada, y hoy solo pone a cero la cuenta de braseros; un suceso nuevo
  que se conecte a las reglas tiene que mirar `_jugando()`); y una grabación puede llevar el renglón de una oferta
  que no llegó a verse (se abre y la noche acaba en el mismo golpe).

**Lo que añadió el 22-dic** (18 líneas, apagadas):

- **Ficheros nuevos:** `libro_noche.gd` (las reglas del libro, sin escena), `progreso.gd` (lo
  que queda entre noches, sacado de las grabaciones), `misiones.cfg` (la lista),
  `mundo/velas_sala.gd` (las velas de la cera), `mundo/mejoras_nuevas.gd` (cuenco, pabilo,
  tres golpes, fuelle), los accesos `JUGAR_LO_NUEVO.bat` y `VER_LAS_MEJORAS_NUEVAS.bat`, las
  comprobaciones `sonda_libro.gd`, `sonda_vista.gd`, `sonda_velas.gd` y `sonda_nuevas.gd`, y
  13 `.wav` en `sonido/`, que genera `herramientas/sonidos_cripta.py`.
- **Un sonido nuevo hay que registrarlo con Godot** (`python
  cripta3d/herramientas/godot3d.py importar`, o abrir el proyecto con el editor): sin eso no
  suena y no da error (`sonido_noche.gd` mira si existe).
- **Las reglas:** `mejoras_noche.gd` tiene los nombres, colores, frases, el reparto por sitio
  (`LISTA_DE_SITIO`), `CABEN`, `CABE_S` y `no_cabe` (el único corte de «no cabe», que usan el
  texto, el dibujo y el sonido), `sin_coger()` y la señal `mejora_actua`. `reglas_noche.gd`
  crea el libro solo con `[libro] encendido = true` y tiene un solo sitio para empezar una
  noche, `empezar_con(estado)`, que usan la escena, `repetir.gd` y `sonda_noches.gd`.
  Al acabar o dejar la noche, la escena llama a `dejar()` antes de cerrar el tramo.
- **Cómo se añade una misión:** un bloque más en `misiones.cfg` (nombre, clase, cuánto pide,
  versión fácil y premio `cera` o `mejora`); las clases están en su cabecera. La frase la
  compone `libro_noche.gd` y con su avance no puede pasar de 55 letras (`RENGLON_MAX`, lo mira
  `sonda_libro.gd`).
- **Cómo se añade una mejora:** su nombre, color, frase y sitio en `mejoras_noche.gd`; su
  regla ahí y en `reglas_noche.gd`; su dibujo en `mundo/` (`mejoras.gd` o
  `mejoras_nuevas.gd`); su sonido en `sonido_noche.gd::mejora_actua`; su línea en `[mejoras]`
  (los cinco sitios de siempre) y, si puede ser premio, en la lista de premios de
  `libro_noche.gd`. Las frases caben en 34 letras.
- **Opciones nuevas de `sonda_noches.gd`** (solo de pruebas): `--misiones=`, `--cumplidas=`,
  `--faciles=`, y con el libro encendido en `--numeros=` dice qué misiones había, cuál se
  cumplió y cuándo, y la cera.
- **Cuatro órdenes más**, además de las seis de abajo (en la escena, con ventana; creando antes
  las carpetas): `guion res://cripta3d/una_noche/sonda_libro.gd` (con `godot3d.py`, como la de
  las reglas); y con `godot3d.py crudo --tiempo 900 --lineas 0 -- --path C:/dev/tilt-os-3d
  --windowed --fixed-fps 60 --script res://cripta3d/una_noche/`, `sonda_vista.gd` y
  `sonda_nuevas.gd` (con `-- --registro=CARPETA --sin-pausa-foco`) y `sonda_velas.gd` (con
  `-- --sin-marcador`). La prueba entera de las reglas tarda unos 12 minutos
  (`--secuencias=300` la acorta).

Fuera de la carpeta se tocan estos ficheros, y con sus valores por defecto no
cambian nada de lo de siempre: `cripta3d/marcador.gd` (seis variables: cuatro
quitan la caza, el sello de lugar, la lista corta de teclas y las cuentas de la
ayuda; una cambia el rótulo de debajo de la cifra grande, y `con_campana` quita el
bloque de la campana), `cripta3d/prueba/pantalla_prueba.gd` (dónde salen los
destellos de la vela), `cripta3d/herramientas/resultados.py` (el apartado UNA NOCHE
de la hoja), `cripta3d/herramientas/godot3d.py` (lanza Godot mudo y con la variable
`CASCABEL_REGISTRO_AUTOMATICO`) y `cripta3d/prueba/telemetria.gd` (usa esa variable
para elegir la carpeta de grabación por defecto). La mañana del 11-dic se añadió
`export_presets.cfg`: el paquete «Web 3D» deja fuera `cripta3d/una_noche/*`.

Comprobarlo todo, desde `C:\dev\tilt-os-3d`. Son **seis órdenes, una detrás de
otra** (Godot corre de uno en uno), en este orden. Con el código del commit
`63114fc` dieron, todas con 0 fallos: reglas 800.287 comprobaciones, sonido 313,
escena 463, batería 647 de 647, disco 71 y bocas 160. (La de la escena y la
batería acaban con «1 con ERROR», a propósito: ver los detalles de abajo.) Con lo
de la mañana del 11-dic, dieron, todas con 0 fallos: reglas
800.324, sonido 318, escena 475, batería 647 de 647, disco 109 y bocas 160. Con lo
del 17-dic (de 23:50 a 23:57), también todas con 0 fallos: reglas 800.357, sonido 375,
escena 500, batería 647 de 647, disco 109 y bocas 160. **Con lo del 18-dic (las
mejoras, apagadas), la última vez** (de 12:01 a 12:15, sobre lo que se entrega), todas
con 0 fallos: **reglas 800.439, sonido 375, escena 512, batería 647 de 647, disco 146
y bocas 160**. (Cuando las cuentas cambien, hay que cambiarlas aquí.)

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

```powershell
python -X utf8 cripta3d/herramientas/godot3d.py crudo --tiempo 1200 --lineas 0 -- --path C:/dev/tilt-os-3d --windowed --fixed-fps 60 --script res://cripta3d/una_noche/sonda_disco.gd -- --registro=C:/dev/cascabel-rumbo/una_noche/sonda_disco --sin-pausa-foco
```

```powershell
python -X utf8 cripta3d/herramientas/godot3d.py crudo --tiempo 1200 --lineas 0 -- --path C:/dev/tilt-os-3d --windowed --fixed-fps 60 --script res://cripta3d/una_noche/sonda_bocas.gd -- --numeros=C:/dev/cascabel-rumbo/una_noche/sonda_bocas/numeros_bocas.cfg --registro=C:/dev/cascabel-rumbo/una_noche/sonda_bocas/grab --sin-pausa-foco
```

Cosas que conviene saber antes de lanzarlas:

- **La sonda de la escena solo juega en su carpeta.** Exige `--numeros=` y
  `--registro=` dentro de `C:/dev/cascabel-rumbo/una_noche/sonda/`, y escribe ahí
  sus propios números: no usa `numeros.cfg`. Esos números son los del 7-dic: la
  mayoría de sus bloques (del 1 al 21) juegan con ellos, y lo de hoy lo prueban
  los bloques (22), para las pantallas y las flechas, (23), para los sonidos de
  la campana, y (24), para los de la mesa (su base lleva `mesa_cripta = false`; el
  bloque juega una noche con ella encendida). Del 17-dic: (26) y (27), la espera de
  la portada y las mejores noches de ahora, y (28), la primera bola y el aire con el
  cartel del final, de serie y con la opción. La base lleva también las siete
  líneas nuevas, apagadas. Con `--sustituir=` (su formato, arriba) carga una copia
  rota para ver que se pone en rojo. Su único ERROR, el de «no_es_carpeta», lo provoca ella a propósito.
  La batería también acaba con «1 con ERROR», y también es a propósito: «Parse JSON
  failed» sale de la prueba que lee un guardado roto («un guardado ilegible no
  revienta y se declara»).
- **Las sondas del disco y de las bocas, con `--registro=` fuera del repo**, de una
  carpeta que exista (creadla antes, por ejemplo con `New-Item -ItemType Directory
  -Force C:/dev/cascabel-rumbo/una_noche/sonda_disco, C:/dev/cascabel-rumbo/una_noche/sonda_bocas`).
  La de las bocas necesita también `--numeros=` fuera del repo: ahí escribe una
  copia de `numeros.cfg` con otro `[tocan]` y otro `bocas_arden`. La del disco
  acepta `--sustituir=` y la de las bocas `--railes=`, para cargar una copia rota de
  un módulo y ver que fallan.
- **La sonda de la escena puede dar, muy de vez en cuando, un fallo suelto que no
  es del juego**: «(19) en la NAVE (bola abajo false)…». Espera hasta 60 s a que
  el jugador automático baje la bola a la nave, y alguna vez no baja (el 7-dic
  salió una sola vez en las 138 pasadas guardadas que ya traían esa
  comprobación: en 1 de las 25 hechas con el juego sin romper a propósito). **El
  17-dic se volvió a ver una vez**, en una de las cuatro pasadas enteras de la escena
  de la tarde, y en esa pasada la sonda jugaba con un guion roto a propósito
  (cargado con `--sustituir=`; la copia no estaba tocada); no salió en la pasada
  limpia ni en las seis. Si sale solo ese, se vuelve a lanzar.
- **Si se afina un número en `numeros.cfg`, la sonda de reglas se pone en rojo**
  en «cada ejemplo…»: comprueba que el ejemplo que proponen los mensajes de
  error coincide con el fichero. No es un fallo del juego: cuando el número
  nuevo se queda, se cambia su ejemplo en `EJEMPLOS` de `numeros.gd`.
- **Nunca `--capturas=`** a esta escena: es de la mesa de siempre, enciende el
  piloto y guarda dentro del repo. La demo tiene `--mis-capturas=` en su sonda y
  `ver_sala.tscn` tiene `--sala-capturas=`.
- **Todo lo que lance la demo sin manos lleva `--registro=` a una carpeta propia**,
  fuera de `C:\dev\cascabel-prueba\`. `godot3d.py` ya pone una carpeta de paso
  (`CASCABEL_REGISTRO_AUTOMATICO`) por si se olvida, pero con `--visible` no lo
  hace. Nació de que, esta noche, 19 grabaciones de un segundo de guiones de
  captura cayeron entre las partidas de verdad.

Lo que se prometió, lo que encontró cada revisión y lo que se decidió después
está en `C:\dev\cascabel-rumbo\una_noche\contrato.md` (el apartado 14 manda).
Las trampas que costaron tiempo están en la skill `prueba-3d`. Lo que se hizo la
noche del 11-dic, con sus informes, sus medidas y el examen con fotos, está en
`C:\dev\cascabel-rumbo\noche_11dic\` (empezad por `bitacora.md`).

Los sitios de lo que viene: los **dones** (etapa 2) se enganchan en
`una_noche.gd::_al_cumplir_hora(n)`, que hoy está vacía; la **BRASA** (etapa 3),
donde la demo apaga las criaturas.
