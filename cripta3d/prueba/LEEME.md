# La prueba de CRIPTA

Una escena para **jugar CRIPTA con las manos y que el juego apunte solo lo que
pasa**, y una hoja que dice después, en llano, qué ha salido.

Existe porque `RUMBO.md` propone construir un juego nuevo encima de esta mesa
(la noche, la vela, la campana), y todos sus números salen de jugadores
automáticos. Antes de construir nada hay que saber tres cosas que solo se saben
con personas jugando:

1. **Si en esta mesa apuntar sirve de algo.** Si quien le da a las palas sin
   mirar saca casi lo mismo que quien apunta, no hay juego que montar encima:
   se para y se rediseña la mesa. Es lo único de esta prueba que puede parar el
   rumbo entero.
2. **Cuánto dura la bola en vuestras manos** y cada cuánto toca la campana. La
   vela de la noche está calculada para un jugador automático; si jugáis
   distinto, se recalcula con vuestros números.
3. **Si la noche, tal como está pensada, se entiende y apetece.** Es un boceto.

`RUMBO.md` llama a esto «el paso 0» (lo que va antes del primer paso de
construir) y a lo de que el juego apunte lo que pasa, «telemetría». Aquí no
hace falta ninguna de las dos palabras.

## Cómo se abre

Doble clic en **`cripta3d\prueba\JUGAR.bat`**. Al cerrar el juego (Alt + F4) se
abre sola la hoja de resultados.

O desde PowerShell:

```powershell
& "C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64.exe" --path C:\dev\tilt-os-3d res://cripta3d/prueba/prueba.tscn
```

```powershell
python C:\dev\tilt-os-3d\cripta3d\herramientas\resultados.py --abrir
```

La hoja sola, sin jugar: doble clic en `VER_RESULTADOS.bat`.

## Qué se juega

Al entrar pregunta quién juega (**D** Daniel, **F** Fátima, **O** otra persona)
y qué:

| | Cuánto | Qué hay que hacer | Para qué |
|---|---|---|---|
| **1 · A MI AIRE** | 20 min | Jugar como siempre. Sin criaturas. | Cuánto dura la bola, por dónde se pierde, cada cuánto toca la campana, cuánto se para la bola en la pala. |
| **2 · APUNTAR CONTRA APORREAR** | 6 tramos de 5 min | Se alternan: un tramo jugando lo mejor que se sepa, y otro **sin mirar la pantalla**, dándole a las dos palas sin parar. El juego saca la bola solo en los dos. | Si apuntar da más que no apuntar. |
| **3 · LA NOCHE** | unos 10 min cada una | El boceto del juego nuevo. Lo explica el cartel antes de empezar. | Si se entiende, si apetece, y cuánto dura de verdad. |
| **4 · MESA LIBRE** | lo que se quiera | CRIPTA como siempre. | Nada: no se apunta. |

Todo se puede dejar a medias (**P** pausa, **ESC** dejarlo): lo jugado hasta ahí
vale. Y se puede repetir: cada vez es un fichero nuevo y la hoja los junta por
persona.

**Lo más útil, por este orden:** el 2 (los dos, cada uno su sesión), después el
1, después unas cuantas noches. El 2 conviene hacerlo descansado y con alguien
al lado que avise cuando acaba el tramo de no mirar (también suena un aviso).

Mientras se juega un tramo:

- **B** — «no veo la bola». Apunta dónde estaba y con qué cámara. Con una sola
  vez basta para que la hoja lo ponga en rojo: antes que nada se arregla la luz.
  También vale decirlo de palabra.
- **P** pausa · **ESC** dejarlo · **C** cambia la cámara · **H** ayuda (mientras
  se mide enseña solo las teclas que valen aquí).
- No van **R** (bola nueva), **M** (bola extra), **T** (jugador automático) ni
  **1 2 3** (criaturas): se mide la mesa sola y con las manos.

### LA NOCHE, en seis frases

La **vela** es el tiempo que queda. Empieza apagada: se enciende con el primer
toque de campana, o sola a los 30 s de juego. Encendida arde sola (con la bola
en el saque, no), y perder la bola le arranca 8 s y derrama media campana.
Todo lo que golpea la bola suma **repique**; los raíles cargan la **campana**,
que llena se arma al completar ese raíl, y la **toca** el siguiente que se
complete de estos cuatro: GALERÍA, TOBOGÁN, CORO o CATACUMBA (la ESCALERA carga
y arma pero no toca; el saque ni carga). Al tocarla, el repique entero baja a
la vela. Cada **hora** pide 180 s ganados así y cada una cuesta un 20 % más que
la anterior. La cuarta es el **alba**: has ganado, y la noche sigue hasta que
la vela se apaga. El SARCÓFAGO vale 5.000 la primera vez y la mitad cada visita
siguiente, hasta el próximo toque de campana.

Lo que este boceto **no** tiene: criaturas, mejoras entre horas, sonidos
propios, ni rótulos definitivos. Y la campana de la noche no es la de la mesa
de hoy (hoy se arma al llenarse y la carga también el saque).

## Dónde queda lo apuntado

En `C:\dev\cascabel-prueba\` (la carpeta hermana del repo; fuera de él a
propósito). Un fichero `.csv` por sesión:
`20261204-093512_DANIEL_duelo.csv`. No hay que abrirlos: la hoja los lee.

`RESULTADOS.html` y `RESULTADOS.md` se escriben en esa misma carpeta.

**Eso vale para lo que se juega con las manos** (el `.bat`, o Godot abierto a
mano). Lo que lanza `godot3d.py` (comprobaciones y capturas) graba en una carpeta
de paso del sistema (la variable `CASCABEL_REGISTRO_AUTOMATICO`), no en la de las
partidas de verdad; con `--registro=` se elige otra.

## Qué dice la hoja

Para cada persona, con un color y con qué se haría en cada caso:

| Pregunta | Qué enciende el aviso |
|---|---|
| ¿Sirve de algo apuntar? | Aporreando se saca más del 70 % de lo que se saca apuntando (entre el 60 y el 80 % con una sola sesión no se decide: se repite otro día y se juntan). **Es la que puede parar el rumbo.** Ojo con leerla fina: con el MISMO jugador automático en los seis tramos, que debería dar 100 %, salió 92 %. Tres pares de 5 minutos bailan solos unos 8-10 puntos, y por eso la hoja pone en ámbar todo lo que caiga cerca de un corte: a menos de 10 puntos con una sesión entera (verde hasta el 50 %, rojo desde el 90 %), a menos de 12 con solo dos pares de tramos y a menos de 7 con dos sesiones enteras. El color se decide con la cifra entera que se enseña, no con sus decimales. Con menos de dos tramos completos de cada forma, o con menos de 8 minutos jugados de cada una, no le pone color: dice que todavía no hay datos. |
| ¿Cuánto dura la bola? | Menos de 8 s de mediana: la vela habría que recalcularla. |
| ¿Se pierden las bolas previstas? | Menos de 3,7 por minuto, o más de 24.576 de repique por minuto: jugáis mejor que el jugador automático con el que se calculó la noche. |
| ¿Cada cuánto toca la campana? | Más de 30 s entre toques: la campana no sirve de unidad del juego. |
| ¿Se para la bola en la pala? | Más del 20 % del tiempo: pregunta abierta de si la vela debería arder a la mitad con la bola parada. |
| ¿Sirve de algo pararla? | Si parar no alarga la bola ni da más. |
| ¿Hay ratos muertos? | Más de 10 s sin que nada pague y sin la bola parada. |
| ¿Se perdió de vista la bola? | Una sola vez. |
| LA NOCHE | Cuánto duró cada una, horas cumplidas, si se vio el alba. |

«Lo que se saca» es el **repique que baja de la campana por minuto**, con las
reglas nuevas, calculado sobre lo que pasó en la partida. En A MI AIRE y en los
tramos se juega la mesa de hoy (su campana de hoy, sus puntos de hoy); las
reglas nuevas se llevan por dentro, sin enseñarse, solo para poder dar esa
cifra.

Los jugadores automáticos con los que se compara, medidos en esta misma mesa:
el que no apunta pierde la bola a los 10,3 s (mediana), 4,7 bolas por minuto,
toca la campana cada 19 s y le bajan 19.661 de repique por minuto; su noche
dura 8,6 min y cumple 2 horas. Dentro de la escena, sin manos, tres noches
seguidas duraron 5,9 · 6,9 · 8,4 min y cumplieron 1 · 2 · 3 horas.

**Lo que esta prueba NO dice.** La mesa de hoy se hizo para probar el aspecto
en 3D, no como mesa definitiva: tiene pocas piezas y pocas zonas. Lo que se
mida en ella es la **línea de base** con la que comparar una mesa más rica, no
un veredicto sobre el juego. La hoja trae un apartado, «Qué usa la bola de la
mesa», que cuenta qué piezas hay, cuánto se usa cada una y por dónde pasa el
tiempo la bola: es lo que hay que mirar al rediseñarla.

## La mesa grande

Hay un intento de mesa más grande y con más cosas (dos plantas: la nave de
siempre y, encima, EL ÁBSIDE con sus propias palas). Está aparte, en
`cripta3d\grande\`, y no cambia nada de lo de arriba. La misma prueba sobre
esa mesa: doble clic en **`cripta3d\prueba\JUGAR_MESA_GRANDE.bat`**. Sus
sesiones se guardan marcadas (`# mesa=grande`) y la hoja no las mezcla con las
de la mesa de hoy. Qué tiene y qué le falta: `cripta3d\grande\LEEME.md`.

## Opciones

Detrás de `--` (con el `.bat`: `JUGAR.bat -- --min-aire=10`):

| | |
|---|---|
| `--min-aire=20` | minutos de A MI AIRE |
| `--min-tramo=5` · `--tramos=6` | los tramos de APUNTAR CONTRA APORREAR |
| `--empieza=apuntar` | con qué empieza (si no, alterna de una sesión a la siguiente de la misma persona) |
| `--k=1.2` | cuánto más cuesta cada hora de la noche que la anterior |
| `--persona=FÁTIMA` · `--nombres=DANIEL,FÁTIMA` | |
| `--registro=<carpeta>` | dónde se guarda |
| `--auto=aire:2,duelo:1,noche:2` | sin manos: juega el jugador automático. Los ficheros salen marcados y la hoja los pone aparte |

## Cómo está hecho

| Fichero | Qué es |
|---|---|
| `prueba.gd` · `prueba.tscn` | La escena. **Hereda** de `cripta_3d.gd` sin tocarla: le añade los carteles, los tramos y el apuntar. |
| `mesa_prueba.gd` | La mesa de CRIPTA con dos cosas encima: dice lo limpia que ha sido cada entrada a un raíl, y —solo en la noche— se aparta de la campana para que la lleven las reglas nuevas. Con eso apagado es `mesa_cripta.gd` coma por coma (lo comprueba `sonda_noche.gd`). |
| `noche.gd` | Las reglas nuevas, como lógica pura: repique, campana, vela, horas, alba. |
| `telemetria.gd` | La grabadora: escribe el fichero. |
| `pantalla_prueba.gd` | Lo que se ve encima de la mesa: carteles, el tiempo del tramo y el panel de la noche. |
| `sonda_noche.gd` | Comprueba las reglas (42 casos) y juega noches con el jugador automático, sin ventana. |
| `banco_pantalla.gd/.tscn` | Enseña cada estado de la pantalla y lo captura. |
| `../herramientas/resultados.py` | La hoja. Solo Python, sin instalar nada. |

`cripta_3d.gd` tiene tres ganchos para esto (`_nueva_mesa`, `_nuevo_mundo` y
`_decidir_saque`) que en la escena de siempre no hacen nada: la mesa y el mundo
son los suyos y el saque lo da la barra espaciadora. Y `marcador.gd` deja
cambiar el pie de la campana y las teclas de la ayuda (por defecto, los de
siempre): en LA NOCHE la campana no dice «TODO VALE DOBLE», y mientras se mide
la ayuda enseña solo las teclas que valen.

Comprobarlo todo sin manos (desde `C:\dev\tilt-os-3d`):

    python cripta3d/herramientas/godot3d.py guion res://cripta3d/prueba/sonda_noche.gd --tiempo 900 --lineas 120 -- --noches=40
    python cripta3d/herramientas/godot3d.py escena res://cripta3d/prueba/prueba.tscn --fotogramas 40000 --tiempo 900 --lineas 30 -- --registro=<carpeta de paso> --auto=aire:5,duelo:1
    python cripta3d/herramientas/resultados.py <carpeta de paso>

### El fichero de una sesión

UTF-8, separado por `;`, con una cabecera de renglones `# clave=valor`. En la
cabecera va también la mesa entera, para que la hoja pueda dibujarla sin saber
nada de ella: `# mesa=cripta` (o `grande`), `# campo=x0;y0;x1;y1` (la caja del
campo, en px de mesa) y un renglón `# pieza=tipo;x1;y1;x2;y2;extra` por pieza
(`pared`, `bumper`, `sling`, `poste`, `diana`, `pala`, `torno`, `platillo`,
`rail` con sus dos bocas y su nombre, `cubierta` con sus vértices). Una pieza
puede llevar detrás un séptimo campo con su nombre (`…;INCENSARIOS`): así la
mesa grande separa en la hoja sus piezas nuevas de las viejas. Y una mesa con
zonas las dice con `# zona=nombre;x0;y0;x1;y1`; sin ellas, la hoja parte el
tablero en tercios. Los ficheros de antes del 4-dic por la mañana no traen nada
de esto y la hoja los lee igual.

Después, cada renglón es un suceso:

    t;tramo;tipo;a;b;c;campana

`t` son segundos de juego desde que empezó la sesión (no corre en los carteles
ni en pausa); `tramo` es `aire`, `apuntar1`…, `aporrear1`…, `noche1`…;
`campana` vale 1 si la campana que se ve estaba sonando.

| tipo | a | b | c |
|---|---|---|---|
| `tramo_ini` | `aire` · `apuntar` · `aporrear` · `noche` | segundos previstos (0 = sin límite) | |
| `tramo_fin` | `tiempo` · `vela` · `abandono` · `cierre` | segundos jugados | puntos del marcador de hoy |
| `saque` | | | |
| `lanza` | fuerza 0..1 (uno por lanzamiento; un toque flojo que no saca la bola también cuenta, y la hoja se queda con el último antes de entrar al CAMPANARIO) | | |
| `drena` | `izq` · `centro` · `der` (por dónde cruzó la bola la altura de las palas, no por dónde cayó) | | |
| `pos` | x de la bola | y | dónde: `t` tablero · `a` cubierta alta · `r` raíl · `p` platillo · `s` carril de saque (cada 0,25 s de juego) |
| `bumper` · `sling` · `poste` | x del golpe | y | |
| `diana` | banco | x del golpe | y |
| `banco` (el banco entero, tirado) | banco | | |
| `torno` | índice | | |
| `r_in` | raíl | velocidad de entrada | (velocidad / escape)² |
| `r_out` · `r_fail` · `r_dev` | raíl (`r_out` llega al final · `r_fail` se queda corta · `r_dev` sale por donde entró; una entrada que se queda corta escribe los dos, `r_fail` y un momento después `r_dev`, y la hoja los cuenta como una) | | |
| `plat_in` · `plat_out` | índice (el SARCÓFAGO) | | |
| `carga` | fracción | armada 0/1 | |
| `toca` · `toca_fin` | | | |
| `pala` | `izq` · `der` | 1 pulsa · 0 suelta | `h` persona · `p` jugador automático |
| `toque` | fuerza con que la bola golpea una pala | x del golpe | y |
| `cuna` | 1 empieza · 0 acaba (la bola parada en una pala levantada) | | |
| `tiro_cuna` | `izq` · `der` (palazo de ese lado hasta 1,5 s después de una cuna) | | |
| `caida` · `busqueda` | | | |
| `no_veo` | x de la bola | y | cámara |
| `pausa` | 1 · 0 | | |
| `reloj` | ms de reloj de pared desde que empezó la sesión (cada 10 s de juego) | | |
| `n_arma` | raíl | | |
| `n_toca` | raíl | repique que baja | segundos que gana la vela |
| `n_derrama` | repique perdido al drenar | | |
| `n_luz` · `n_hora` · `n_alba` | · número de hora · | | |
| `n_vela` | vela | repique | ánimas (cada 5 s) |
| `n_fin` | segundos que duró | horas cumplidas | 1 si vio el alba (solo si la vela se apagó: una noche dejada a medias no lo escribe) |

Los raíles: `lanzadera` CAMPANARIO (el saque), `orbita` GALERÍA, `cometa`
TOBOGÁN, `estacion` CORO, `gusano` CATACUMBA, `bajada` ESCALERA. En la mesa
grande, además, `escalinata` ESCALINATA, `altar` ALTAR y los dos SUMIDEROS
(`sumidero_izq`, `sumidero_der`). **Un SUMIDERO no tiene boca**: la bola cae en
él sola al rodar por encima, así que el fichero trae su `r_out` y ningún
`r_in`. La hoja cuenta cada salida como una caída y lo dice en la tabla («la
bola cae sola»).

`carga`, `toca` y `toca_fin` son de la campana **que se ve**: la de hoy en A MI
AIRE y en los tramos, la nueva en la noche. `n_arma`, `n_toca` y `n_derrama`
son de las reglas nuevas y salen **siempre**, también cuando se llevan por
dentro; `n_luz`, `n_hora`, `n_alba`, `n_vela` y `n_fin`, solo en la noche.
